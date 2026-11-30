# Taller 6 · Unificación paso a paso

Número de control: 22100199  
Equipo: E02

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general`. |
| 2 | No | Tienen el mismo nombre, pero uno tiene 2 argumentos y el otro 3 (regla 3). |
| 3 | Sí | `X = a` (cabeza) y `R = [b, c]` (cola). |
| 4 | No | `[X, Y]` pide exactamente 2 elementos y `[a, b, c]` tiene 3. |
| 5 | Sí | `Colombia = colombia`. `Colombia` es variable por empezar con mayúscula. |
| 6 | No | `X` se liga primero a `a`, y luego `a` no puede unificar con `b`. |
| 7 | Sí | `X = a` y `Y = a`. `X` se liga con `Y` y luego `Y` toma el valor `a`. |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150`. El `_` ignora el primer número. |
| 9 | No | `T` toma el valor `1` primero y luego no puede unificar con `2`. |
| 10 | No | `[C \| R]` ocupa mínimo un elemento, así que no coincide con la lista vacía `[]`. |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta:
Prolog lee de arriba hacia abajo, así que prueba primero la cláusula que tiene `a_partir_de`.

Qué pasa en su cabeza:
Falla directo porque el átomo `a_partir_de` no coincide con `mas_de` (regla 1), entonces no entra al cuerpo.

Segunda cláusula:
Pasa a probar la segunda cláusula que tiene `mas_de`.

Qué pasa en su cabeza y en su cuerpo:
La cabeza sí unifica (`Peso = 8000`, `Umbral = 8000`, `_` ignora el `5` y `mas_de` coincide). Ya en el cuerpo evalúa `8000 > 8000`, pero da falso.

Respuesta final de Prolog:
Como ya no hay más cláusulas para intentar, responde `false.`.