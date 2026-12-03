# Taller 8 · De condicionales a despacho

Equipo: E02

Ambas tareas leyeron 0 porque cada una se detuvo justo después de leer el contador, antes de escribir. La prueba esperó un aviso de cada tarea y luego liberó a las dos. Así, en cada ejecución, ambas partieron de 0 y escribieron 1, por lo que se perdió un incremento.

Después de la corrección, el GenServer es el único proceso que guarda y actualiza el total. Las tareas le piden que incremente el contador y él atiende una petición a la vez: con la primera pasa de 0 a 1 y con la segunda, de 1 a 2.
cd.

Mi dibujo:
Contador original, total inicial = 0

Proceso A      lee 0 ─── espera ─── escribe 1
Proceso B      lee 0 ─── espera ─────────────── escribe 1
Prueba                    libera a ambos
                                                total final = 1


Enlace al commit de la prueba:
https://github.com/IngridHdz12/cotizador-e02/commit/fa48a4251317e0e86d4fd7c1a06fb1befbfb1822
