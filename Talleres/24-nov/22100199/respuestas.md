# Taller 8 · Actualización perdida

Número de control: 22100199  
Equipo: E02

Los dos procesos leyeron `0` porque la prueba los detuvo justo después de consultar el valor y antes de que pudieran actualizarlo. Una vez que el test recibió el aviso de ambos y los dejó avanzar, los dos partieron de `0` y guardaron un `1`, haciendo que se perdiera una de las sumas.

Con la corrección, el GenServer queda como el único dueño del estado del contador. Los demás procesos ya no modifican el valor por su cuenta, sino que le mandan peticiones y él las procesa de una en una: primero cambia el total de `0` a `1` y luego de `1` a `2`.

    Contador inicial = 0

    Proceso 1      lee 0 ─── espera ─── guarda 1
    Proceso 2      lee 0 ─── espera ─────────────── guarda 1
    Prueba                   los libera
                                                   total final = 1

Enlace al commit de la prueba:
https://github.com/IngridHdz12/cotizador-e02/commit/fa48a4251317e0e86d4fd7c1a06fb1befbfb1822