# Taller 6 · Unificación paso a paso

Número de control: 22100215  
Equipo: E02

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general`. |
| 2 | No | Los términos cotizacion tienen distinta aridad (2 y 3). |
| 3 | Sí | La cabeza es `X = a` y la cola es `R = [b, c]`. |
| 4 | No | Tras emparejar dos elementos quedan las colas `[]` y `[c]`. |
| 5 | Sí | `Colombia = colombia`. La mayúscula inicial identifica la variable. |
| 6 | No | El primer argumento liga X a a. En el segundo, a y b son átomos distintos. |
| 7 | Sí | El primer argumento liga X con Y. El segundo liga Y con a, así que ambas variables valen a. |
| 8 | Sí | `Id = 'EMB-2'` y `T = 950150`. La variable anónima acepta el primer importe. |
| 9 | No | T tendría que valer 1 y 2 en el mismo término. |
| 10 | No | El patrón necesita una cabeza y la lista vacía carece de ella. |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

1. En el orden del archivo, la primera cláusula tiene el criterio `a_partir_de`. Su cabeza falla al intentar unificar ese átomo con `mas_de`, así que su cuerpo queda sin evaluar.
2. La segunda cabeza acepta `mas_de`. Tanto Peso como Umbral quedan ligados a 8000. La variable anónima acepta el porcentaje 5.
3. El cuerpo comprueba `8000 > 8000`, que falla. Se agotaron las cláusulas y Prolog responde `false.`.
