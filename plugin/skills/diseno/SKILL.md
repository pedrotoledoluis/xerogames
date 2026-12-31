---
name: diseno
description: Etapa 4 del flujo de juegos, el nivel 2. Prepara una imagen del personaje y otra de la sala, las aprueba la persona con un sí, y las lleva al juego con sonido básico.
---

# Etapa 4: Diseño (nivel 2)

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

El personaje y la sala con su aspecto, y sonido básico. En Unity necesita Blender; si falta, usa la skill `preparar`.

## 1. Imágenes
1. **Personaje:** ajusta `Assets/Art/Characters/player.json` con la skill `modelos` y ejecuta `python Tools/blender/run.py character --version v1`.
2. **Sala:** ajusta `Assets/Art/Room01/layout.json`, con `texturas` para lo que más se ve y `luces` para la luz. Después `python Tools/blender/run.py check` y `python Tools/blender/run.py preview --zone Room01 --version v1`.
3. Mira las imágenes de `Docs/diseno/`. Corrige lo que no sea lo que se pidió, sin más vueltas.
4. Si hay un dibujo o `Docs/estilo.md`, compáralo una vez con `python Tools/compare.py <original> <imagen>`.

Un generador de imágenes se usa solo si la persona lo pide y ya sabe cuánto cuesta.

## 2. Un solo sí
Por pasos: abre las dos imágenes en su pantalla con `Start-Process` y pregunta "¿Te gustan así?". Si pide cambios, hazlos con `--version v2`. Con el sí, anota la aprobación y protege esas imágenes. En modo completo, sigue sin preguntar.

## 3. Al juego
1. `python Tools/blender/run.py models --zone Room01` crea los modelos.
2. Sonidos básicos con la skill `sonido`: acción, ganar, perder y ambiente. Los que ya trae el juego sirven.
3. `powershell -NoProfile -ExecutionPolicy Bypass -File Tools/unity.ps1 -Action level`
4. Abre `Docs/capturas/Room01-win-start.png` y compárala con la imagen aprobada. Si se parece y el bot ganó, terminaste.

Guarda el avance y di solo: "Ya puedes probarlo. ¿Qué te parece el juego?". Cuando le guste, protege también `Assets/Art/Room01/**` y `Assets/Art/Characters/**`.
