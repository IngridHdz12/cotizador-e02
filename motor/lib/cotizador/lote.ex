defmodule Cotizador.Lote do
  @moduledoc "Cotiza cada embarque en su propio proceso y resume en orden de entrada."

  def resumen(embarques, reglas) do
    embarques
    |> Task.async_stream(
      fn embarque -> {embarque, Cotizador.cotizar(embarque, reglas)} end,
      ordered: true,
      max_concurrency: System.schedulers_online()
    )
    |> Stream.map(fn
      {:ok, resultado} -> resultado
      {:exit, motivo} -> exit(motivo)
    end)
    |> Cotizador.resumir_resultados()
  end
end
