---
name: idea
description: Etapa 2 del flujo de juegos. Convierte una frase, un cuento, dibujos o un video en lo que se va a construir, y lo confirma con un solo sí.
---

# Etapa 2: Idea

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

Lee `${CLAUDE_PLUGIN_ROOT}/reglas-comunes.md` si todavía no lo hiciste.

## Por pasos: una frase y un solo sí
1. Con la frase alcanza. No hagas entrevista: lo que falte lo decides tú.
2. Reduce la idea a una sala, **una acción** y un final. Lo demás va a "Ideas para después" en `Docs/pendientes.md`.
3. Si la persona ya dijo que sí al elegir la tecnología, no preguntes otra vez. Si no, dilo en una frase: "Haré [quién] que [acción] para [final]. ¿Empiezo?".
4. Con el sí, completa solo "El juego en una frase" y "La primera sala" de `Docs/alcance.md`, anota la aprobación y sigue con la skill `primera-sala`.

## Completo: todo al principio
1. Pide en un solo mensaje lo que falte: historia, personajes, salas, cómo se gana y se pierde, estilo, duración e idiomas. Di que puede dejar en blanco lo que quiera.
2. Completa `Docs/alcance.md` y `Docs/plan.md`, con lo que supusiste marcado. Cuéntalo en cinco líneas como máximo y pregunta: "¿Es esto lo que quieres?".
3. Con el sí, anota la aprobación y construye los niveles 1 a 5 seguidos.

## Si la persona trae material
Nunca lo exijas. Guarda siempre el original.
- **Cuento o dictado:** completo y sin cambios en `Docs/idea/cuento.md`. Usa la skill `historia` para elegir la primera escena.
- **Dibujos o imágenes:** cópialos en `Docs/idea/dibujos/`. Di qué crees que es cada uno para que solo corrija. Sirven desde el nivel 2.
- **Video:** en `Docs/idea/videos/`. No puedes verlo ni oírlo: saca fotogramas con `python Tools/frames.py <video>` y escribe en `Docs/estilo.md`, en una página, colores, formas, luz, cámara y movimiento, con 4 a 6 fotogramas. Los valores a ojo llevan "aprox.". Necesita ffmpeg; si falta, pide capturas.
- Anota cada imagen y video en `Docs/creditos.md`. Lo que no hizo la persona es solo referencia de estilo: nunca entra en el juego ni se prometen resultados idénticos.

## Límites de esta versión
Un jugador, en una PC con Windows, sin conexión. Si pide juego en línea, cuentas, celular o consola, dilo en una línea, anótalo en "Fuera de esta versión" de `Docs/alcance.md` y ofrece la parte que sí se puede. Si usa un personaje o una marca que ya existe, propón uno propio.
