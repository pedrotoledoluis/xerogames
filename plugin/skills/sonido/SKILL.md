---
name: sonido
description: Oficio del flujo de juegos. Crea y comprueba efectos, ambiente, música, volúmenes y licencias. El agente no oye, así que mide y pide a la persona que escuche.
---

# Sonido

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

**No puedes oír.** Puedes medir niveles, comprobar cuándo suena algo y revisar licencias. Si suena bien, lo dice la persona.

## Cómo hacerlo
1. `python Tools/audio/synthesize.py` crea `pickup`, `hit`, `win`, `lose` y `ambience` en `Assets/Game/Audio`. Cambia las recetas para acercarlas al estilo: más grave asusta, más agudo y corto alegra.
2. Un sonido nuevo es otro `.wav` en esa carpeta. Al generar la escena queda disponible, y el código lo pide por su nombre: `room.Play("nombre")`.
3. **Una acción, un sonido.** Suena todo lo que la persona provoca y todo lo que la amenaza. Lo que se repite mucho, como los pasos, va más bajo y con dos o tres variantes.
4. **Ambiente y música** se repiten sin corte y quedan por debajo de los efectos. La plantilla tiene un solo canal de fondo: si quieres las dos cosas, mézclalas en un archivo o agrega otro `AudioSource`.
5. Los volúmenes están en `Assets/Game/Config/Game.asset`: `effects` 0.8 y `background` 0.35.
6. **Material ajeno:** antes de copiarlo, anota en `Docs/creditos.md` autor, página y licencia. Si la licencia no permite publicar o no está clara, no se usa.

## Cómo comprobarlo
`python Tools/measure.py sound Assets/Game/Audio` da duración, pico, nivel medio, muestras cortadas y salto al repetir.

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `sonido/efectos` | Lista de acciones del juego y su `.wav` | Cada acción importante tiene sonido y su archivo existe | Crea el que falta |
| `sonido/disparo` | Prueba, o lectura del código que llama a `Play` | Suena una vez, en el momento de la acción | Muévelo al lugar del cambio de estado |
| `sonido/niveles` | Medida | 0 muestras cortadas, pico entre -12 y -1 dB, y efectos con niveles medios a menos de 6 dB entre sí | Cambia `peak` en la receta |
| `sonido/repeticion` | Medida del ambiente o la música | Salto al repetir menor que 2 % | Haz que cada onda complete vueltas enteras |
| `sonido/equilibrio` | Respuesta de la persona | Dice que oye los efectos por encima del fondo y que nada molesta | Ajusta `effects` y `background` |
| `sonido/licencias` | `Docs/creditos.md` comparado con la carpeta | Cada archivo ajeno tiene autor, página y licencia que permite publicar | Quítalo hasta aclararlo |

Para el equilibrio pregunta: "¿Escuchaste bien los golpes y los premios? ¿Algo suena muy fuerte o molesta?". Sin esa respuesta, el resultado es "sin comprobar".
