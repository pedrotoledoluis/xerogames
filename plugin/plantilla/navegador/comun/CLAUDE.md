# __GAME_NAME__

Juego para el navegador, hecho con Three.js. La persona dueña del juego no programa: háblale en español simple.

Antes de trabajar lee `Docs/estado.md`. Para seguir el proceso usa la skill `continuar` del flujo.

- `src/game` es este juego: `data.json` (medidas, colores y números), `texts.json` (textos de cada idioma), `rules.js` (reglas, sin nada de imagen), `view.js` (dibuja lo que dicen las reglas) y `bot.js` (jugador automático).
- `src/engine` y `src/main.js` son la base común: teclas, cámara, luces, sonido, calidad, menús y pausa.
- `node Tools/game.mjs level` arma `dist/juego.html`, lo gana con el jugador automático sin mostrar ventanas y deja capturas en `Docs/capturas`.
- Todo lo que dice la pantalla sale de una sola respuesta de `rules.hud()`. No calcules el mismo dato en dos lugares.
- Lo que figura en `Docs/aprobado.md` solo cambia si la persona lo pide.
- Código, nombres y comentarios en inglés.
