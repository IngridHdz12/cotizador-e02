Taller 9 - Elegir el modelo correcto

Número de control: 22100199
Equipo: E02

Escenario 1: Agregar un recargo

Comparación de los tres enfoques:
- Funciones puras (motor/lib/cotizador.ex): Hay que agregar el nuevo tipo a @tipos y meterlo en el mapa reglas.recargo, aunque las funciones que calculan no se modifican.
- Reglas declarativas (reglas/variante.pl): Solo se agrega una línea nueva con recargo(tipo, pct, fija). y listo, no se toca nada en cotizador.pl.
- Procesos concurrentes (GenServer / Task): No tiene sentido usarlo aquí porque un recargo es solo un dato fijo; meter procesos nada más complicaría el código sin necesidad.

Enfoque elegido: Reglas declarativas.

Justificación: Como las tarifas y recargos están separados de las reglas que hacen el cálculo, agregar un tipo de carga nuevo es nada más poner un hecho más en variante.pl sin arriesgarnos a descomponer el motor.

Limitación: Si el nuevo recargo necesitara hacer cálculos más complejos o pedir datos externos en tiempo real (por ejemplo consultar un tipo de cambio), dejarlo solo como un dato fijo ya no alcanza y tocaría modificar el motor.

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

Limitación: Levantar y coordinar muchos procesos cuesta un poco de tiempo y memoria; si cada cotización es una cuenta muy rápida en memoria, abrir 1,000 tareas puede tardar casi lo mismo que hacerlo normal, y aparte hay que poner un límite (max_concurrency) para no saturar la compu.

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