# Navegador (Three.js, WebGL)

El juego es un solo archivo, `dist/juego.html`, que se abre con doble clic y no usa internet. Vale para todas las etapas y manda sobre lo que las skills dicen de Unity: **nunca pidas Unity**. Blender y Python son opcionales.

## Órdenes
Desde la carpeta del juego. `JUEGO` significa `node Tools/game.mjs`.

| Orden | Qué hace |
| --- | --- |
| `JUEGO level` | Arma el juego, lo gana con el jugador automático sin mostrar ventanas ni hacer ruido, y deja capturas en `Docs/capturas`. Es la que cierra cada paso |
| `JUEGO play` | Abre el juego para la persona |
| `JUEGO bot --lose` | El jugador automático pierde. `--burst=2` saca 12 capturas seguidas desde el segundo 2 |
| `JUEGO measure` | Cuadros por segundo a 1920 x 1080, en `Docs/capturas/fluidez.json` |
| `JUEGO test` | Pruebas de las reglas |

La primera vez baja tres piezas (`three`, `esbuild`, `playwright-core`) dentro de la carpeta del juego. Es parte del permiso del inicio: no preguntes. Si hace falta otra, `npm install <nombre>` en esa misma carpeta.

## Dónde va cada cosa
- `src/game/data.json`: medidas, lugares, colores y números. `src/game/texts.json`: textos de cada idioma.
- `src/game/rules.js`: reglas, sin nada de imagen. Reciben tiempo y teclas; avisan con `say('hit')`, que también es el nombre del sonido.
- `src/game/view.js`: dibuja lo que dicen las reglas. `src/game/bot.js`: el jugador automático.
- `src/engine` y `src/main.js`: base común. Se tocan solo para mejorar todos los juegos.
- **Un dato, una fuente.** Todo lo que se ve escrito sale de una sola respuesta de `rules.hud()`. En una carrera, el puesto y la lista salen de `rules.order`: no los calcules por separado.

## Etapas
| Etapa | En el navegador |
| --- | --- |
| 1. Preparar | Hacen falta Git, Node.js y Chrome o Edge |
| 3. Primera sala | Si el tipo tiene base (`accion`, `carrera`), cambia solo `data.json` y `texts.json`. Si no, parte de `accion` y cambia una regla en `rules.js`, su dibujo y su bot. Termina con `JUEGO level` y mira `win-start.png` |
| 4. Diseño | Las imágenes para aprobar son capturas del propio juego: aplica el aspecto, ejecuta `JUEGO level` y muestra `win-start.png` y `win-middle.png` |
| 5. Ampliar | Otra zona es otro conjunto de datos en `src/game` y una forma de elegirlo |
| 6. Publicar | Pruebas, `bot --lose` y `measure`. Se publica `dist/juego.html`: itch.io acepta ese archivo solo ([guía oficial](https://itch.io/docs/creators/html5)) |

## Oficios
| Skill | En el navegador |
| --- | --- |
| `modelos` | `src/engine/shapes.js`: `box`, `ball`, `post`, `figure`, y `many` para repetir sin costo. Un modelo `.glb` de Blender o de la persona va en `assets/`, se importa y se abre con `model(bytes)`. El frente es -Z |
| `texturas` | Imágenes de `assets/`, importadas, de 1024 como máximo. Van dentro del archivo: cuida el peso |
| `luces` | Colores en `look` de `data.json`; sol, cielo y niebla en `src/engine/picture.js`. Una sola luz con sombra |
| `animaciones` | En `view.js`. Los pasos siguen a la distancia recorrida, no al tiempo. Mira `--burst` |
| `sonido` | Recetas en `src/engine/sound.js`, sin archivos. Empieza con la primera tecla: el navegador no deja antes |
| `interfaz` | `src/index.html`, `src/style.css` y `texts.json`. Los controles, en `title.body` |
| `jugabilidad` | `rules.js`, `data.json` y sus pruebas en `tests/` |
| `rendimiento` | Baja sola en cuatro pasos (`LEVELS` en `picture.js`). Prueba cada uno con `measure --level=0` a `3`. Meta: 60 o más |
| `historia` | Textos en `texts.json` |

## Límites
Para juegos cortos o livianos. Un mundo grande, muchos personajes con detalle o una salida en Steam piden Unity: dilo en una línea si la idea crece hasta ahí.
