---
name: texturas
description: Oficio del flujo de juegos. Crea y comprueba texturas y materiales (resolución, repetición, costuras, relieve, brillo y coherencia con el estilo).
---

# Texturas

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
1. Lee la paleta y los materiales de `Docs/estilo.md`, si tiene referencia. Pocas texturas repetidas se ven mejor que muchas distintas.
2. Las texturas son dibujos grises que se multiplican por el color del objeto: `wood`, `cloth` y `stone`, en `Tools/blender/textures.py`. Se piden con `"texture"` en `layout.json` y `"bodyTexture"` en `player.json`. Para otra, agrega una función y súmala a `PATTERNS`.
3. Una imagen cubre un metro. Con 256 píxeles por metro alcanza para una cámara alejada; si la cámara se acerca, sube `SIZE` a 512 o 1024 para todas, no para una sola.
4. **Relieve y brillo (opcional).** La plantilla todavía no usa mapas de relieve ni de brillo: todo el material brilla igual (`_Smoothness`, 0.25). Si la muestra lo necesita:
   - Brillo: da a `Paint`, en `Assets/Game/Editor/SceneBuilder.cs`, un valor según la textura. Madera seca 0.2, piedra mojada o metal 0.6 o más.
   - Relieve: escribe `T_<nombre>_Normal.png`, que Unity ya importa como relieve, y en `Paint` ponlo en `_BumpMap` con la palabra clave `_NORMALMAP`.
5. `Paint` guarda cada material en `Assets/Game/Generated` y no lo vuelve a hacer. Si cambias cómo se pinta, borra esa carpeta y vuelve a preparar el juego.

## Cómo comprobarlo

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `texturas/resolucion` | `SIZE` de `textures.py` y captura a tamaño real | Todas tienen los mismos píxeles por metro y ninguna se ve borrosa desde la cámara | Sube `SIZE` para todas |
| `texturas/repeticion` | Prueba `test_layout.py` y captura del suelo o la pared más grande | No se ven bordes entre repeticiones ni un dibujo que salte a la vista | Usa `noise`, que cierra sin costura, o baja el contraste |
| `texturas/estiradas` | Captura cercana (`run.py sample`) | La veta mantiene su ancho en todas las caras | Revisa `unwrap` y que la escala se aplique antes |
| `texturas/relieve-brillo` | Captura con la luz de la sala | Cada material refleja como lo que es. Sin mapas, basta con que el brillo sea creíble | Ajusta `_Smoothness` o agrega el relieve |
| `texturas/faltantes` | Capturas y `Logs/scene.log` | No hay nada rosado, blanco sin querer ni avisos de textura que falta | Ejecuta `models` y vuelve a generar la escena |
| `texturas/estilo` | Captura al lado de la muestra aprobada o del fotograma de `Docs/estilo.md` | Color, material y nivel de detalle coinciden | Corrige el color en `layout.json` y anótalo en "Comparaciones" |
