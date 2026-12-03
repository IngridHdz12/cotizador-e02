defmodule Cotizador.Contador do
  @moduledoc "Contador cuyo total pertenece a un único proceso."

  use GenServer

  def nuevo do
    {:ok, pid} = GenServer.start_link(__MODULE__, 0)
    pid
  end

  def total(contador), do: GenServer.call(contador, :total)

  def incrementar(contador, despues_de_leer \\ fn -> :ok end) do
    despues_de_leer.()
    GenServer.call(contador, :incrementar)
  end

  @impl true
  def init(total_inicial), do: {:ok, total_inicial}

  @impl true
  def handle_call(:total, _origen, total) do
    {:reply, total, total}
  end

  def handle_call(:incrementar, _origen, total) do
    {:reply, :ok, total + 1}
  end
end
