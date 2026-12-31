---
name: primera-sala
description: Etapa 3 del flujo de juegos, el nivel 1. Construye en unos 15 minutos una sala con formas simples, una acción y un final, comprueba con el bot que se puede ganar y se detiene.
---

# Etapa 3: Primera sala (nivel 1)

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

Meta: 15 minutos o menos. Formas simples, una sala, una acción y un final. Sin Blender, sin imágenes que aprobar, sin arte ni sonidos nuevos.

1. Lee solo la parte "Primera sala jugable" de la guía del tipo (skill `tipos-de-juego`) y toma lo mínimo: una acción y cómo termina.
2. **Si el tipo tiene base jugable** (`accion` en Unity; `accion` y `carrera` en navegador), ya se puede jugar. Cambia solo datos:
   - `Assets/Art/Room01/layout.json`: dónde está cada cosa y sus colores. Compruébalo con `python Tools/blender/run.py check`.
   - `Assets/Game/Text/*.txt`: título, controles e indicaciones con las palabras de esta idea.
3. **Si falta la acción**, agrégala con `base-comun.md` de `tipos-de-juego`: una regla, un modo, un armado y un plan del bot que gane. Nada más; las pruebas automáticas y perder se agregan después.
4. Los controles tienen que estar en la pantalla de inicio (`title.help`).
5. Ejecuta, en segundo plano:
   `powershell -NoProfile -ExecutionPolicy Bypass -File Tools/unity.ps1 -Action level`
   Prepara el juego, lo gana con el bot sin mostrar ventanas y lo deja listo para jugar. La primera vez tarda varios minutos.
6. Si falla, lee `Logs/level.log`, corrige y repite. Si Unity pide licencia, que la persona abra Unity Hub.
7. Mira una sola captura, `Docs/capturas/Room01-win-start.png`: se ve la sala y el personaje. Si es así, terminaste. Si se ve feo pero se entiende, también: el aspecto es del nivel 2.

Guarda el avance, marca la etapa y di solo: "Ya puedes probarlo. ¿Qué te parece el juego?". Lo que sigue está en `continuar`.

Si la dificultad o las reglas no son lo que pidió la persona, usa la skill `jugabilidad`.
