# Informe del Proyecto: Two Dots
**Lógica para Cs. de la Computación — 2026**  
Morena Kisner, Melisa Rodriguez Sanchez y Aitana Granada Lacassagne


## Introducción

Este informe describe la implementación parcial del juego TwoDots, empleando Prolog como motor de lógica y React como capa de presentación. La separación entre ambos es el eje central del diseño: Prolog recibe un estado del tablero y devuelve el estado siguiente; React retiene ese estado, lo renderiza y maneja la interacción del usuario. La comunicación se realiza a través de **Pengines**, que permite ejecutar consultas Prolog desde JavaScript de forma asíncrona.


## Arquitectura general

El único punto de entrada desde la UI es el predicado `connect/4`, que recibe la grilla actual, el número de columnas y el camino seleccionado por el jugador, y devuelve una lista de **efectos**: pares `(grilla, info)` que React aplica secuencialmente para producir la animación de la jugada.

Cada efecto lleva una grilla intermedia y metadatos asociados —logros alcanzados, gravedad, estado final—, lo que le permite a React renderizar cada fase por separado en lugar de saltar directamente al estado final.

Del lado de React, el componente `Game` mantiene el estado completo de la partida: la grilla, los movimientos restantes, los objetivos, el camino en curso y un flag `waiting`. Este flag bloquea la interacción mientras Prolog procesa y React anima, evitando jugadas superpuestas. La grilla se serializa como término Prolog directamente en la query string, aprovechando que la representación de listas de ambos lenguajes es compatible.


## Lógica del juego en Prolog

### Flujo de `connect/4`

El predicado orquesta todas las fases de una jugada en orden fijo:

1. Se determina el color del camino.
2. Se evalúa si el camino forma una figura cerrada. Si es así, se eliminan todos los puntos de ese color en la grilla; si no, solo se eliminan los índices del camino.
3. Si la figura es cerrada y tiene longitud ≥ 9, se calculan las celdas encerradas y se marcan como bombas.
4. Se expande el agua hacia los huecos generados.
5. Se cuentan los logros del turno.
6. Se aplica la gravedad y se generan nuevos puntos.
7. Se verifica la condición de victoria.

El resultado es una lista de efectos que React consume uno a uno, aplicando cada grilla intermedia con un intervalo de tiempo entre ellas para producir la animación.

### Representación de la grilla

Toda la grilla es una lista unidimensional. Cada celda es a su vez una lista que puede contener un color, un obstáculo, agua, color con agua, bomba, o estar vacía. Esta representación uniforme basada en **modificadores** dentro de la celda permite que todos los predicados —eliminación, gravedad, generación de puntos— traten el agua y las bombas como casos adicionales sin cambiar su estructura base. El mapeo entre índice lineal y coordenadas (fila, columna) se abstrae en un único predicado auxiliar reutilizado en toda la lógica.

### Figuras cerradas

`es_figura_cerrada` verifica dos condiciones: que el camino tenga al menos 5 elementos, y que el último índice del recorrido ya aparezca en algún punto anterior. Esto es suficiente para detectar cualquier lazo válido —cuadrado mínimo o forma arbitraria.

Cuando se confirma la figura, la eliminación por color recorre toda la grilla distinguiendo tres casos: celdas con solo el color objetivo (se vacían), celdas con ese color y agua (se preserva el agua), y el resto (no se tocan).

### Gravedad

La gravedad opera columna por columna. Para cada una se extraen las celdas en orden, se separan los puntos que deben caer de los obstáculos —que quedan fijos—, y se reconstruye la columna poniendo los puntos al fondo y generando puntos nuevos al principio.

Los obstáculos actúan como pisos: cada segmento entre obstáculos se procesa de forma independiente. Las celdas con agua heredan el modificador `~` al recibir un nuevo punto, manteniendo la consistencia del nivel.

### Bombas

Cuando se cierra una figura de longitud ≥ 9, los puntos interiores se marcan como bombas. Para calcular el interior, se obtiene el bounding box del camino y se toman todos los índices dentro de ese rectángulo que no pertenezcan al perímetro.

La explosión no ocurre en el mismo turno en que se generan las bombas, sino después de la primera gravedad del turno siguiente. Esta separación es intencional: permite que React muestre la grilla con las bombas visibles antes de procesarlas. `indices_a_destruir` unifica los índices del área 3×3 de todas las bombas antes de destruir, para no procesar la misma celda dos veces cuando los radios se solapan.

Un turno con bombas produce **cinco efectos** en lugar de tres: eliminación del camino, primera caída (donde las bombas son visibles), explosión, segunda caída y estado final.

### Agua

La expansión del agua usa un BFS. El punto de partida son las "semillas": celdas eliminadas en ese turno que ya tenían agua o tienen un vecino ortogonal con agua. Desde ahí el agua se propaga en cadena, pero únicamente hacia índices que estén en el conjunto de celdas eliminadas de ese turno —no hacia cualquier celda vacía del tablero.

La condición de victoria para niveles con agua es que todas las celdas (salvo obstáculos) contengan el modificador de agua, verificado con negación por falla al final de cada turno.

### Objetivos y detección de fin de juego

`count_achieved` compara la grilla antes y después de la jugada para contabilizar los puntos eliminados por color y las celdas de agua ganadas. Cuando hay bombas, `count_achieved_bombas` hace lo mismo sobre el par de grillas antes y después de la explosión, para que los puntos destruidos por el área de efecto también descuenten de los objetivos.

Del lado de React, cada efecto que llega con información de logros se procesa restando esos valores del objeto `objectives`, asegurando que no baje de cero. Los objetivos se rastrean enteramente en React; Prolog solo reporta cuánto se eliminó en cada paso.

La detección de victoria y derrota se evalúa al terminar la animación de cada jugada. La condición de derrota requiere explícitamente que la animación haya terminado (`!waiting`), para no declarar derrota mientras todavía se están aplicando los efectos de la última jugada —situación que ocurriría si el jugador completa los objetivos exactamente en el último movimiento.

### Selección de niveles

El menú de selección almacena el nivel elegido en un estado de React (`levelId`). La inicialización del juego queda suspendida hasta que el usuario elige un nivel, momento en que se construye la query dinámicamente consultando el predicado `level` correspondiente en Prolog. Si Prolog no encuentra el nivel, React limpia `levelId` y vuelve al menú sin corromper el estado. Al terminar una partida, un overlay bloquea el tablero y ofrece volver al menú, lo que reinicia el ciclo limpiando grilla y nivel seleccionado.


## Aspectos positivos de la resolución

**Separación limpia de responsabilidades.** Prolog nunca recuerda estado entre turnos: recibe la grilla completa, la transforma y devuelve efectos. React nunca implementa lógica de juego: solo aplica lo que Prolog le dice. Esto permitió desarrollar y testear el motor Prolog de forma completamente independiente de la interfaz.

**Representación uniforme de modificadores.** Modelar agua, bombas y obstáculos como elementos adicionales dentro de la lista de cada celda hizo que la mayoría de los predicados solo necesitaran casos extra en su pattern matching, sin cambiar su estructura base.

**La lista de efectos como protocolo de animación.** Devolver múltiples estados intermedios desde Prolog —en lugar de solo el estado final— delegó en React la responsabilidad de animar cada fase, con un contrato simple: un efecto por fotograma, aplicado con delay fijo.


## Desafíos encontrados

**Sincronización de la animación.** Para que React pudiera mostrar la desaparición de puntos antes de la caída fue necesario que Prolog devolviera dos versiones de la grilla en la misma respuesta. No era un requerimiento obvio al principio; surgió al notar que sin esa separación la animación saltaba directamente al estado final.

**Negación por falla en figuras cerradas.** Al calcular los interiores de una figura cerrada, fue necesario excluir explícitamente los índices del perímetro usando negación por falla. Sin eso, los propios índices del camino se incluían como interiores y se convertían erróneamente en bombas.

**Alcance de la expansión del agua.** El agua no puede propagarse hacia cualquier celda vacía del tablero, solo hacia las eliminadas en ese turno. La solución fue pasar la lista de índices eliminados como conjunto válido de expansión en el BFS, en lugar de buscar celdas vacías adyacentes al agua.

**Visibilidad de las bombas antes de explotar.** Si la conversión y la explosión ocurrieran en el mismo paso, el jugador nunca vería las bombas. La solución fue separar ambas fases con una gravedad intermedia, produciendo cinco efectos en lugar de tres para que React tenga un fotograma donde las bombas son visibles.


## Casos de prueba

### Caso 1 — Conexión simple y gravedad

Verificación básica: conectar puntos del mismo color, que desaparezcan y que los de arriba caigan correctamente.

| Antes | Después |
|-------|---------|
| ![](casos_testeo/conexion_simple_antes.jpeg) | ![](casos_testeo/conexion_simple_despues.jpeg) |

### Caso 2 — Figura cerrada y eliminación global

Cerrar un rectángulo o lazo y verificar que se eliminan todos los puntos del color, incluyendo los que no forman parte del camino.

| Antes | Después |
|-------|---------|
| ![](casos_testeo/figura_cerrada_antes.jpeg) | ![](casos_testeo/figura_cerrada_despues.jpeg) |

### Caso 3 — Ciclo con interiores y bombas

Cerrar una figura de longitud ≥ 9 que encierre puntos, y verificar que esos puntos se conviertan en bombas y exploten correctamente en el turno siguiente.

| Antes | Después |
|-------|---------|
| ![](casos_testeo/bomba_antes.jpeg) | ![](casos_testeo/bomba_despues.jpeg) |

### Caso 4 — Obstáculos

Verificar que los puntos caen "a través" de los obstáculos: los obstáculos no se mueven y los puntos por encima de ellos caen hasta el primer espacio disponible debajo.

| Antes | Después |
|-------|---------|
| ![](casos_testeo/gravedad_antes.jpeg) | ![](casos_testeo/gravedad_despues.jpeg) |

### Caso 5 — Condición de victoria (agua y colores)

Llevar el agua a todas las celdas del tablero y verificar que el juego reconoce la victoria.

| Antes | Después |
|-------|---------|
| ![](casos_testeo/ganar_antes.jpeg) | ![](casos_testeo/ganar_después.jpeg) |

### Caso 6 — Sin movimientos restantes

Gastar todos los movimientos disponibles sin cumplir los objetivos y verificar que se pierde el nivel.

| Caso |
|------|
| ![](casos_testeo/no_mas_movimientos.jpeg) |