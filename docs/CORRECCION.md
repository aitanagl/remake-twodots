### Nota: 95

### ⚙️ Funcionalidad

#### 📌 Grilla de puntos de colores conectables
- ✅ OK. Al conectar puntos desaparecen.

#### 📌 Caída por gravedad y generación de nuevos puntos
- ✅ OK. Puntos por encima caen correctamente.
- ✅ OK. Se generan nuevos puntos correctamente.

#### 📌 Objetivos de la partida
- ✅ OK. Se reflejan los objetivos correctamente.

#### 📌 Formas cerradas (cuadrado o lazo cerrado)
- ✅ OK. Se eliminan correctamente todos los puntos de ese color en lazos cerrados.

#### 📌 Conversión a bombas al cerrar forma con contenido interno
- ❌ Aparecen bombas extra en formas no rectangulares (i.e una P o una Q).
- ❌ Los puntos dentro y del mismo color del lazo son eliminados en vez de convertirse en bombas.

#### 📌 Comportamiento de bombas
- ✅ OK. Bombas eliminan correctamente area 3x3.

#### 📌 Espacios / obstáculos
- ✅ OK. Obstaculos no caen por gravedad.
- ✅ OK. Obstaculos permiten paso de otros puntos por gravedad.

#### 📌 Mecánica de agua
- ✅ OK. El agua se extiende correctamente.

#### 📌 Finalización del juego
- ✅ OK. Al cumplir objetivos, finaliza el juego.
- ✅ OK. Al no quedar mas movimientos, finaliza el juego.
- ➖ Al no quedar jugadas posibles[no haya 2 puntos para conectar], NO finaliza el juego.

#### 🚀 Extras
- ➖ La animacion de caida no es intuitiva, si cae un punto nuevo sobre uno viejo del mismo color no aplica la animacion y confunde.
- ➕ Permite jugar 5 niveles.
- ➕ Usa BFS agua.

### 📚 Documentación
- ✅ OK. Secciones cortas y concisas.
- ✅ OK. 6 casos de prueba.
- ➖ Seccion "Aspectos positivos de la resolución" no aporta informacion relevante, y hablar sobre aspectos positivos hace referencia mas a una correccion que a una explicacion/documentacion.
