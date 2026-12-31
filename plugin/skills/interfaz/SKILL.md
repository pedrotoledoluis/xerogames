---
name: interfaz
description: Oficio del flujo de juegos. Hace y comprueba textos, contraste, menús, pausa, controles y resoluciones de pantalla.
---

# Interfaz

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
1. `RoomController.OnGUI` dibuja todo sobre una pantalla de 720 de alto y la agranda según la ventana: 24 para el texto y 48 para los títulos. No bajes de 20.
2. Cada tipo de juego escribe su línea de arriba con `Hud` y la de abajo con `Hint`. Arriba, lo que cambia y hay que vigilar; abajo, qué hacer ahora. Lo demás sobra.
3. **Texto sobre la escena:** ponle un fondo oscuro semitransparente o un borde. Sin eso, el contraste cambia con cada sala.
4. **Menús:** inicio, lista de zonas, pausa y final. Toda pantalla dice cómo seguir y cómo volver.
5. **Controles:** se muestran en el inicio y en la pausa, con teclado y mando. Si agregas una tecla, actualiza `title.help` en todos los idiomas.
6. No uses solo el color para avisar: súmale una forma, un texto o un sonido.

## Cómo comprobarlo
Captura el juego en 1280x720, 1920x1080 y una pantalla ancha (2560x1080) o antigua (1024x768). Para cambiar el tamaño, abre `Builds\Autopilot\Game.exe` con `-screen-width`, `-screen-height` y `-screen-fullscreen 0`, además de los datos del bot.

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `interfaz/lectura` | Capturas `title`, `start` y `end` | Todo se lee a la distancia normal y nada queda cortado | Agranda o acorta |
| `interfaz/contraste` | `python Tools/measure.py contrast <texto> <fondo>`, con el color de fondo menos favorable | 4.5 a 1 o más, y 3 a 1 en títulos ([WCAG 2](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)) | Oscurece el fondo del texto |
| `interfaz/menus` | Recorrido de cada pantalla | De todas se puede seguir y volver | Agrega la salida que falta |
| `interfaz/pausa` | Prueba `ThePauseStopsTheRoom` | La sala se detiene y sigue igual al volver | Mueve lo que avanzó a `Step` del modo |
| `interfaz/controles` | Captura del inicio y lista de `GameInput` | Todas las teclas que se usan están escritas, y ninguna de más | Corrige `title.help` |
| `interfaz/resoluciones` | Una captura por tamaño | Nada se sale, se encima ni tapa al personaje | Ancla el texto al borde que corresponde |
