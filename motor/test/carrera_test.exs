defmodule Cotizador.CarreraTest do
  use ExUnit.Case, async: true

  alias Cotizador.Contador

  test "dos incrementos concurrentes dejan el total en 2" do
    contador = Contador.nuevo()
    prueba = self()

    despues_de_leer = fn ->
      send(prueba, {:leyo, self()})

      receive do
        :continuar -> :ok
      after
        5_000 -> raise "El proceso no recibió permiso para continuar"
      end
    end

    primero = Task.async(fn -> Contador.incrementar(contador, despues_de_leer) end)
    segundo = Task.async(fn -> Contador.incrementar(contador, despues_de_leer) end)

    pid_primero = primero.pid
    pid_segundo = segundo.pid
    assert_receive {:leyo, ^pid_primero}, 2_000
    assert_receive {:leyo, ^pid_segundo}, 2_000

    send(pid_primero, :continuar)
    send(pid_segundo, :continuar)
    Task.await(primero, 5_000)
    Task.await(segundo, 5_000)

    assert Contador.total(contador) == 2
  end
end
