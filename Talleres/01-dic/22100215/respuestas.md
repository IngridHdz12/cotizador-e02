Taller 9 - Elegir el modelo correcto

Número de control: 22100215
Equipo: E02

Escenario 1: Agregar un recargo

Comparación de los tres enfoques:
- Funciones puras (motor/lib/cotizador.ex): Hay que agregar el nuevo tipo a @tipos y meterlo en el mapa reglas.recargo, aunque las funciones que calculan no se modifican.
- Reglas declarativas (reglas/variante.pl): Solo se agrega una línea nueva con recargo(tipo, pct, fija). y listo, no se toca nada en cotizador.pl.
- Procesos concurrentes (GenServer / Task): No tiene sentido usarlo aquí porque un recargo es solo un dato fijo; meter procesos nada más complicaría el código sin necesidad.

Enfoque elegido: Elegiría reglas declarativas.

Justificación: Porque el porcentaje y la cuota fija pueden cambiar sin modificar la fórmula que los aplica.

Limitación. Si el importe también dependiera de la distancia, tendría que ampliar la regla de cálculo para considerar ese dato.

Comparación. Con funciones puras, actualizaría el mapa de tarifas y, si la carga es nueva, revisaría @tipos. En Prolog, el recargo se expresa como un hecho. Usar procesos añadiría coordinación a un cálculo sencillo.

Ejemplo de mi repositorio (reglas/variante.pl):
```prolog
% Cada recargo es un hecho; agregar uno nuevo no modifica cotizador.pl
recargo(general, 0, 0).
recargo(refrigerada, 10, 25000).
recargo(peligrosa, 25, 50000).
recargo(sobredimensionada, 40, 150000).
```

---

Escenario 2: Procesar mil embarques conservando el orden de los rechazos

Comparación de los tres enfoques:
- Funciones puras (Cotizador.resumen/2): Va revisando embarque por embarque con Enum.map y Enum.reduce sin mutar variables, y al final voltea la lista de rechazos (voltear_rechazados/1), pero todo corre en un solo proceso y va de uno en uno.
- Reglas declarativas (resumen/2 en Prolog): Recorre la lista con recursión de cabeza y cola manteniendo el orden de llegada, pero también va de uno en uno y tarda más cuando son lotes muy grandes.
- Procesos concurrentes (Task.async_stream/3): Reparte los 1,000 embarques entre varios procesos al mismo tiempo y, usando ordered: true, los va juntando en el mismo orden en que entraron.

Enfoque elegido: Procesos concurrentes (con Task.async_stream/3).

Justificación: Aprovecha todos los núcleos de la compu para ejecutar Cotizador.cotizar/2 en paralelo sobre los 1,000 embarques sin que se pisen los datos entre sí porque son inmutables, y con ordered: true nos aseguramos de que los rechazos salgan exactamente en el mismo orden en que venían.

Limitación: Una tarea lenta puede retrasar la entrega de resultados posteriores. Usaría max_concurrency para limitar las tareas activas y mediría si se gana tiempo frente al recorrido secuencial.

Comparación. El motor funcional recorre la lista y al final invierte los rechazos. Prolog conserva el orden mediante recursión. Con procesos, varias cotizaciones pueden avanzar al mismo tiempo.

Ejemplo de mi repositorio (motor/lib/cotizador.ex):
```elixir
# Así lo tenemos ahorita secuencial en motor/lib/cotizador.ex:
def resumen(lote, reglas) do
  lote
  |> Enum.map(fn embarque -> {embarque, cotizar(embarque, reglas)} end)
  |> Enum.reduce(
    %{cotizados: 0, rechazados: [], total: 0, por_puente: %{comercio_mundial: 0, colombia: 0}},
    &acumular_resumen/2
  )
  |> voltear_rechazados()
end

# Para 1,000 embarques en paralelo manteniendo el orden:
lote
|> Task.async_stream(fn embarque -> {embarque, Cotizador.cotizar(embarque, reglas)} end, ordered: true)
|> Enum.map(fn {:ok, resultado} -> resultado end)
```