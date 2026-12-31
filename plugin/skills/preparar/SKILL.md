---
name: preparar
description: Etapa 1 del flujo de juegos. Pregunta qué juego quiere la persona y con qué tecnología (navegador, Unity o Unreal), revisa solo los programas que esa necesita, ayuda a instalarlos y crea el juego.
---

# Etapa 1: Preparar

Lee `${CLAUDE_PLUGIN_ROOT}/reglas-comunes.md` (está dos carpetas arriba de la de este archivo) si todavía no lo hiciste.

## 1. Dos preguntas
Una por mensaje. Si la persona ya respondió alguna, sáltala. Mientras responde, no hagas nada más.

> ¿Qué juego quieres hacer? Con una frase alcanza.

Reduce la idea a una acción y un final, elige una tecnología y pregunta, con tu recomendación primero:

> Haré [quién] que [acción] para [final]. Te recomiendo **[opción]**, porque [motivo en una línea]. ¿Empiezo así, o prefieres otra?
> - **Navegador:** se abre como una página, sin instalar Unity, y es fácil de compartir.
> - **Unity:** para juegos de PC más grandes, por ejemplo para Steam.
> - **Unreal:** el aspecto más espectacular. Avanzado, en prueba, y pide una PC potente.
> - **Elige por mí.**

Cómo recomendar:
- Corto, liviano, de una partida rápida o para compartir: **navegador**.
- Mundo grande, muchos lugares o personajes, historia larga, Steam: **Unity**. Ante la duda en un juego grande, Unity.
- **Unreal** solo si pide un aspecto de cine y acepta lo que cuesta. Nunca con "elige por mí".

Cualquier respuesta que no cambie la idea es también el sí para empezar: no lo pidas otra vez. "Completo" (todo seguido, sin parar en cada nivel) solo si la persona lo pide.

## 2. Programas
1. `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/check-prereqs.ps1" -Tech <navegador|unity|unreal>`
2. Si no falta nada, no lo menciones. Pide solo lo de esa lista, un programa a la vez. Abre su página con el mismo script y `-Open`: `git`, `node`, `edge`, `python`, `blender`, `unityhub`, `unity` o `unreal`, y di en una línea dónde hacer clic. La persona instala y acepta las licencias.
   - **Navegador:** Git, Node.js, y Chrome o Edge. **Nunca pidas Unity, Blender ni Python.**
   - **Unity:** Git, Python y Unity para el nivel 1; Blender, al llegar al nivel 2. En Unity Hub, iniciar sesión, activar la licencia y agregar la versión 6.7 LTS (figura como 6000.7). En Python, marcar "Add python.exe to PATH".
   - **Unreal:** lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/unreal.md`. Si a la PC le falta algo, recomienda Unity.
   - Al terminar de instalar, hay que cerrar la aplicación por completo y volver a abrirla para que reconozca los programas.
3. ffmpeg, solo si la persona da un video.

## 3. Crear el juego
1. Pon tú el nombre, según la idea. Se puede cambiar después.
2. Elige el tipo con la skill `tipos-de-juego` y ejecuta, en la carpeta que la persona abrió:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/new-game.ps1" -Name "<nombre>" -Type <tipo> -Tech <navegador|unity|unreal>`
   Crea `trabajo/<juego>` y anota la tecnología en `Docs/estado.md`. Si ya existe, usa otro nombre.
3. Desde ahora trabaja dentro de esa carpeta y sigue con la skill `idea`.
