# Operación Abastecimiento

Juego 2D en Godot 4.4 y GDScript. Llevá un botiquín y una batería de radio de la Base A a la Base B. Podés sumar raciones o agua para ganar puntos. Cada kilo adicional reduce la velocidad.

## Jugar

- **Windows x64.** Extraé el ZIP de la demo y abrí `Operacion-Abastecimiento.exe`. Dejá el archivo `.pck` junto al ejecutable.
- **Desde Godot.** Importá `project.godot` con Godot 4.4.1 y presioná **F5**.
- **Inicio.** Hacé clic en **Comenzar partida**. El militar dispara al aire y sale corriendo antes de que abra la misión.
- **Entrada a las bases.** Ubicate dentro del círculo amarillo y presioná **E** o hacé clic en **Entrar (E)**. En la Base A abrís el depósito; en la Base B entregás las provisiones. Al comenzar, el militar camina solo hasta la Base A.
- **Depósito.** Hay dos unidades de cada provisión. Hacé clic en una unidad del estante para guardarla. Para devolverla, hacé doble clic en la unidad dentro de la mochila. Llevá al menos un botiquín y una batería, con un máximo de 10 kg.
- **Salida.** Tocá **Comenzar misión** y esperá el **3, 2, 1… ¡CORRÉ!**. Usá **WASD** o las **flechas** para moverte y **Esc** para pausar o continuar.

## Los tres tramos

1. **Base A a Base B.** Entregá el botiquín y la batería. Los círculos amarillos marcan impactos y a mitad de camino se hace de noche.
2. **Base B a Base A.** Volvé de noche con la mochila vacía, esquivando las bombas de los círculos amarillos y los drones con haces verdes. Si entrás en la zona verde del suelo, aparece un círculo rosa más grande. Salí de él antes del impacto.
3. **Base A a Base B.** Cargá lo que falta y salí de nuevo. Además de los drones verdes, hay un guardia de negro con una linterna blanca. Si entrás en su zona iluminada, otro soldado te sigue. Si te alcanza, perdés todas las vidas. La misión termina cuando la Base B recibió al menos una unidad de cada tipo entre ambas entregas.

Las tres vidas se comparten entre los tramos. El resultado suma los puntos de las unidades que llegaron a la Base B y el tiempo de los tres recorridos.

Las superbombas de los drones impactan 1 segundo después de la detección.

Dos de cada tres bombardeos anticipan la posición del soldado según su movimiento.
Los drones también apuntan hacia donde está corriendo al detectarlo. Los círculos
quedan fijos al aparecer: frená, retrocedé o cambiá de dirección para esquivarlos.
Los haces verdes barren desde el borde superior hasta el inferior; en el último
tramo se mueven más rápido. Los bombardeos se repiten cada 2,15 / 1,90 / 1,70 segundos
según el tramo, conservando el aviso normal de 1,45 segundos y las tres vidas.

El mapa mide 4950 píxeles de ancho. La música de acción retro a 132 BPM suena durante los recorridos,
se pausa con la partida y se detiene al ingresar a una base. Los botones y la
carga de provisiones tienen un clic breve. Las detecciones y explosiones se
escuchan cerca del soldado, con volumen según la distancia y una espera entre
efectos para evitar la acumulación de ruido. La detección de un dron dispara una
alarma breve; la persecución repite esa advertencia con un tono más grave cada
1,8 segundos. La alarma se pausa con la partida y se cancela al terminar el recorrido.

La victoria final muestra **¡HAS GANADO!** en grande antes de abrir las estadísticas.
Las pantallas finales permiten volver a intentar o regresar al menú principal.
Al ganar suena una fanfarria de victoria; al perder, una melodía de derrota.
Ambas duran tres segundos y se reproducen una sola vez. Volver al menú o reiniciar
detiene la melodía final, y la siguiente misión recupera la música de acción.

| Carga | Velocidad | Puntos al entregar |
|---|---:|---:|
| Botiquín y batería, 7 kg | 210 px/s | 70 |
| Pedido y raciones, 9 kg | 180 px/s | 90 |
| Pedido y agua, 10 kg | 165 px/s | 100 |

## Leer el código

El juego abre en `escenas/inicio.tscn`. El botón de inicio abre `escenas/mision.tscn`. Los scripts están en español.

| Archivo | Responsabilidad |
|---|---|
| `mision.gd` | Coordina la llegada, el depósito, la cuenta regresiva, el recorrido, la pausa y el resultado. |
| `inventario.gd` | Define las provisiones y calcula el peso, la velocidad y los puntos. |
| `jugador.gd` | Mueve al personaje, resuelve sus colisiones y registra las vidas. |
| `mapa.gd` | Define las bases, el terreno y los obstáculos. |
| `peligros.gd` | Dibuja los avisos y emite una señal cuando ocurre un impacto. |
| `interfaz.gd` | Muestra la entrada, la cuenta regresiva, los indicadores y el resultado. |
| `deposito.gd` | Muestra los estantes y la mochila. Procesa los clics para guardar y devolver unidades. |
| `drones.gd` | Dibuja las patrullas nocturnas y emite una señal si el personaje entra en el haz. |
| `guardia.gd` | Controla la linterna blanca y hace que el perseguidor siga el rastro del jugador. |
| `sonido.gd` | Autoload que reproduce música, clics y amenazas cercanas en tres canales. |

## Versión web

[Jugar en el navegador](https://operacion-abastecimiento.restfulwasp32.chatgpt.site)

El perfil **Web** exporta el mismo juego para navegador, con Compatibility y un
solo hilo. Necesita la plantilla `web_nothreads_release.zip` de Godot 4.4.1.

```powershell
New-Item -ItemType Directory -Path publicacion-web/dist -Force
godot --headless --path . --export-release "Web" publicacion-web/dist/index.html
python web/preparar_web.py
```

La plantilla de carga en español está en `web/plantilla.html`. El preparador
comprime el motor para el alojamiento y genera un ZIP portable en
`dist/Operacion-Abastecimiento-Web.zip`. El directorio `publicacion-web/` es la
copia de publicación; el código de Godot y sus reglas siguen en este proyecto.

## Arte

Los scripts `arte_mapa.gd`, `arte_jugador.gd` y `arte_interfaz.gd` dibujan el pixel art del nivel, la animación del personaje y los íconos. La fuente Pixelify Sans se distribuye con su licencia en `assets/PixelifySans-OFL.txt`. [Fuente y licencia](https://github.com/google/fonts/tree/main/ofl/pixelifysans)

La música y los efectos de `assets/sonidos/` son síntesis original del proyecto.
Se pueden regenerar con `python herramientas/generar_sonidos.py` (requiere NumPy).

El fondo `assets/atardecer.png` se generó con la herramienta integrada de imágenes. La captura adjunta sirvió como referencia de estilo. Prompt utilizado:

> Generate a new raster game background asset, using the attached retro beach game screenshot only as a style reference for crisp 1990s 16-bit arcade beat-em-up pixel art, slightly elevated 2.5D side view, chunky square pixels, dark outlines, bold clusters, warm peach and lilac sunset palette. Original subject: a peaceful arid military supply outpost in fictional hills at dusk. A wide landscape image with ONLY backdrop scenery: warm broad bands of peach sunset sky, a few stair-stepped clouds, two or three bands of lavender and navy mountains, scattered small radio relay silhouettes and sparse desert trees on the distant skyline, and a horizontal dark ground band along the bottom. Art direct it as a horizontally repeating scrolling distant background for a 2D game. All scenery at distant scale and the foreground game floor will be drawn separately. Put the mountain base/horizon near the bottom. Edges left and right similar for seamless tiling. Pixel blocks like an authentic ~384px wide game asset displayed enlarged nearest-neighbor; no smooth gradients, no blur, no dithering noise, no typography or logos, no characters or UI. Wide horizontal composition, colorful but subdued enough behind sprites.

## Verificar y exportar

Desde la raíz del proyecto, con Godot disponible como `godot` en la terminal:

```powershell
godot --headless --path . --fixed-fps 60 --script res://pruebas/prueba_mision.gd
godot --headless --path . --script res://pruebas/prueba_dificultad.gd
```

La prueba de misión verifica los tres tramos esquivando los avisos, el inventario entre entregas, la transición a la noche y la detección de los drones. También comprueba la entrada con E dentro y fuera de los círculos, la carga con un clic, el sobrepeso, la cuenta regresiva, la pausa, la derrota y el reinicio. El audio se verifica por cercanía, espera entre efectos y cambios de estado de la música. La prueba de dificultad comprueba que correr derecho por los bordes recibe impactos, que una maniobra tras 0,3 segundos permite esquivar la superbomba incluso con 10 kg, y que los drones vigilan ambos extremos del camino.

Para generar la demo, instalá las plantillas de exportación de la misma versión de Godot y elegí el perfil **Windows** en **Proyecto → Exportar**. Entregá el ejecutable y el archivo `.pck` juntos. [Documentación de exportación de Godot](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_windows.html)
