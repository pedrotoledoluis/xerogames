---
name: preparar
description: Etapa 1 del flujo de juegos. Pregunta la idea y la forma de trabajo, revisa Unity, Blender, Python y Git, ayuda a instalar lo que falte y crea el juego.
---

# Etapa 1: Preparar

Lee `${CLAUDE_PLUGIN_ROOT}/reglas-comunes.md` si todavía no lo hiciste.

## 1. Un solo mensaje
Si la persona ya contó su idea, no la preguntes otra vez. Mientras responde, no hagas nada más:

> ¿De qué trata tu juego? Con una frase alcanza. ¿Prefieres hacerlo **por pasos**, jugando desde el primer nivel (recomendado), o **completo**, contándome todo ahora?

Si no elige, es "por pasos".

## 2. Programas
1. `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/check-prereqs.ps1"`
2. Si no falta nada, no lo menciones. Si falta algo, pide un programa a la vez, en este orden: Git, Python, Blender, Unity Hub, Unity. Abre su página con el mismo script y `-Open git`, `python`, `blender`, `unityhub` o `unity`, y di en una línea dónde hacer clic. La persona instala y acepta las licencias.
   - Python: marcar "Add python.exe to PATH".
   - Unity: en Unity Hub, iniciar sesión, activar la licencia y agregar la versión 6.7 LTS (figura como 6000.7).
   - Al terminar de instalar, hay que cerrar Claude por completo y volver a abrirlo para que reconozca los programas.
3. Para el nivel 1 bastan Git, Python y Unity. Blender se pide al llegar al nivel 2. ffmpeg, solo si la persona da un video.

## 3. Crear el juego
1. Pon tú el nombre, según la idea. Se puede cambiar después.
2. Elige el tipo con la skill `tipos-de-juego` y ejecuta, en la carpeta que la persona abrió:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/new-game.ps1" -Name "<nombre>" -Type <tipo>`
   Crea `trabajo/<juego>`. Si ya existe, usa otro nombre.
3. Desde ahora trabaja dentro de esa carpeta. Anota la forma de trabajo en `Docs/estado.md` y sigue con la skill `idea`.
