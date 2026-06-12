# Informe del Proyecto: Two Dots

**Lógica para Cs. de la Computación — 2026**
Morena Kisner, Melisa Rodriguez Sanchez y Aitana Granada Lacassagne


## Introducción

En el siguiente informe se detalla el proceso de implementación parcial del juego TwoDots como proyecto de la materia Lógica para Cs. de la Computación, empleando Prolog y React como caso de estudio sobre la separación de responsabilidades entre el motor de inferencia y la capa de presentación.

Prolog permite modelar las reglas del juego como transformaciones de estado, facilitando la validación del motor independientemente de la interfaz. Por otro lado, React encapsula el estado de la UI y gestiona la capa de interacción dirigida por eventos.


## Arquitectura general

La idea central del proyecto es mantener una separación clara entre lógica y presentación. Prolog se encarga de recibir el estado actual del tablero y devolver el estado siguiente, mientras que React retiene ese estado y se ocupa de renderizarlo. La comunicación entre ambos lados se realiza a través de **Pengines**.

El flujo de cada jugada es el siguiente:

1. React envía la grilla actual y el camino seleccionado.
2. Prolog computa lo que corresponde y devuelve una lista de efectos con los estados resultantes.
3. React aplica los efectos secuencialmente para animar la jugada.

El predicado `connect/4` es el único punto de entrada desde la UI. Recibe la grilla, el número de columnas y el camino jugado, y devuelve tres efectos:

- **Grid1**: con los logros alcanzados en esa jugada (para actualizar los objetivos).
- **Grid2**: con la gravedad ya aplicada y los huecos rellenados.
- **Estado final**: `win` o `continue`.

Esta distinción entre Grid1 y Grid2 le permite a React animar la desaparición de los puntos antes de que caigan los nuevos, aportando una noción de gravedad.


## Lógica del juego en Prolog


### Flujo de `connect/4`

El orden de las operaciones dentro de `connect/4` es:

1. Se determina el color del camino con `path_color`.
2. Se evalúa si el camino forma una figura cerrada (`es_figura_cerrada`). Si es así, se eliminan todos los puntos de ese color de la grilla (`eliminar_color_completo`); si no, solo se eliminan los índices del camino (`remove_path`).
3. Si la figura es cerrada y tiene longitud ≥ 9, se calculan los índices de los puntos interiores y se convierten en bombas.
4. Se expande el agua.
5. Se cuentan los logros del turno.
6. Se aplica la gravedad y se generan nuevos puntos.
7. Se verifica la condición de victoria.


### Figuras cerradas

`es_figura_cerrada` verifica que el camino tenga al menos 5 elementos y que el último índice ya aparezca en algún punto anterior del recorrido. Esto es suficiente para detectar cualquier figura cerrada válida: tanto un cuadrado mínimo como un lazo de forma arbitraria.


### Eliminación por color

Cuando se detecta una figura cerrada, `eliminar_color_completo` recorre toda la grilla y vacía cada celda que contenga el color indicado, sin importar si formaba parte del camino. Las celdas con agua (`[Color, ~]`) se preservan como `[~]`, ya que el agua no desaparece con los puntos.


### Gravedad

La gravedad opera columna por columna. Para cada una se extraen las celdas en orden, se separan los puntos que deben caer de los que no (como los obstáculos, que quedan fijos), y se reconstruye la columna poniendo los puntos al fondo y generando puntos nuevos al principio.

Los obstáculos (`[-]`) interrumpen el proceso: los puntos caen hasta el primer obstáculo disponible, como si fuera un nuevo piso. Si hay un espacio vacío debajo de un obstáculo, los puntos por encima de él lo "atraviesan" y ocupan esa celda. Si una celda tenía agua, el punto nuevo que ocupa ese lugar también la hereda.


### Coordenadas en lista plana

Toda la grilla se representa como una lista unidimensional. El mapeo de índice a (fila, columna) es constante:

```
Fila = Idx // NumCols
Col  = Idx mod NumCols
```

Este cálculo aparece en varios predicados (`indices_interiores`, `vecinos`, etc.) y fue abstraído en `idx_a_fila_col` para evitar repetición.


### Bombas

Cuando se detecta una figura cerrada de longitud ≥ 9, los puntos encerrados dentro del área delimitada por el camino se convierten en bombas. Para determinar qué celdas son "interiores", se calcula el bounding box del camino y se toman todos los índices dentro de ese rectángulo que no pertenezcan al perímetro.

Las bombas se representan como un modificador dentro de la celda: `[bomba]` o `[bomba, ~]` si la celda también tenía agua.

La explosión ocurre automáticamente al inicio del turno siguiente, luego de la primera gravedad. Cada bomba destruye todas las celdas en un radio 3×3, con dos excepciones: los obstáculos no se ven afectados, y las celdas con agua pierden el punto pero conservan el agua. Si varias bombas tienen áreas solapadas, los índices se unifican antes de destruir para no procesar la misma celda dos veces.

Un turno con bombas produce una secuencia de **cinco efectos** en lugar de tres, dándole a React los fotogramas necesarios para animar cada fase:

1. Eliminación del camino
2. Primera caída
3. Explosión
4. Segunda caída
5. Estado final

El principal desafío fue coordinar el orden de las fases para que las bombas aparezcan en pantalla antes de explotar. La solución fue separar explícitamente la fase de conversión a bomba (al cerrar la figura) de la fase de explosión (después de la primera gravedad), permitiendo que React renderice las bombas visibles antes de procesarlas.


### Agua

El agua se representa como un modificador dentro de la celda: `[Color, ~]` para una celda con punto y agua, y `[~]` para una celda con solo agua. Esta representación permite que la lógica de eliminación, gravedad y generación de nuevos puntos respete el agua de forma consistente.

La mecánica de expansión funciona por **contagio mediante BFS**. Al eliminar puntos en un turno, se identifican los huecos que tocan agua —porque la celda misma la tenía o porque algún vecino ortogonal la tiene— y se los toma como semillas. Desde esas semillas el agua se propaga en cadena hacia los demás huecos adyacentes generados en el mismo turno. El resultado es que el agua se expande únicamente hacia los espacios que el jugador liberó, y solo si están conectados al agua existente.

La condición de victoria para niveles con agua es que todas las celdas del tablero (salvo los obstáculos) tengan agua.

El principal desafío fue definir correctamente el alcance de la expansión: el agua solo debe moverse hacia celdas eliminadas en ese turno, no hacia cualquier celda vacía del tablero. Esto requirió pasar explícitamente la lista de índices eliminados como conjunto de celdas válidas para el contagio.


### Objetivos y estado del juego

`count_achieved` compara la grilla antes y después de cada jugada para contar cuántos puntos de cada color fueron eliminados y cuántas celdas de agua nuevas aparecieron. Cuando hay bombas, `count_achieved_bombas` realiza la misma comparación sobre la grilla antes y después de la explosión.

Los objetivos se rastrean enteramente del lado de **React**. Al iniciar el nivel, `Game` consulta el predicado `level` y construye un objeto `objectives` donde cada clave es un color o el símbolo de agua, y el valor es la cantidad que queda por eliminar. Cada vez que llega un efecto con información `achieved`, React resta los logros acumulados y se asegura de no bajar de cero con `Math.max`.

La condición de victoria se evalúa al finalizar la animación de cada jugada: si todos los valores de `objectives` llegaron a cero, el juego pasa al estado `won`. La derrota se detecta cuando el contador de movimientos llega a cero, la animación terminó (`!waiting`) y los objetivos aún no se completaron. Separar estas verificaciones de `waiting` fue importante para evitar que el juego declare derrota mientras se están aplicando los efectos de la última jugada.


## Desafíos encontrados

**Sincronización de la animación.** Que React pudiera animar la desaparición de puntos antes de la caída requirió que Prolog devolviera dos versiones de la grilla en la misma respuesta. No era un requerimiento obvio al principio del diseño.

**Negación por falla en figuras cerradas.** Para `indices_interiores` fue necesario usar `\+ member(Idx, Path)` para excluir del conjunto de "interiores" los propios índices del perímetro. Es un detalle pequeño que generó resultados incorrectos hasta que fue identificado.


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

Cerrar una figura de longitud ≥ 9 que encierre puntos, y verificar que esos puntos se conviertan en bombas correctamente.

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