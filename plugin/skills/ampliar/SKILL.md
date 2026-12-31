---
name: ampliar
description: Etapa 5 del flujo de juegos, los niveles 3 y 4. Mejora texturas, luces, animaciones y menús, y después agrega contenido, detalle e historia, de a una cosa por vez.
---

# Etapa 5: Ampliar (niveles 3 y 4)

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

Cada cambio es pequeño, se guarda y deja el juego jugable. Termina siempre con `powershell -NoProfile -ExecutionPolicy Bypass -File Tools/unity.ps1 -Action level`. Si el bot gana y la captura muestra lo que se pidió, sigue con lo próximo.

## Nivel 3: Medio
Una pasada por cada oficio, en este orden, cargando cada skill al llegar: `texturas`, `luces`, `animaciones`, `interfaz`. Solo sobre lo que ya existe.

## Nivel 4: Pro
1. Elige con la persona, en una pregunta, qué agregar: otra zona, otro sistema o más historia. Propón lo primero de "Ideas para después" (`Docs/pendientes.md` y la guía en `tipos-de-juego`).
2. **Zona nueva:** crea `Assets/Art/<Zona>/layout.json` (nombre como `Room02`) y el texto `zone.<Zona>` en todos los idiomas, con una sola cosa nueva respecto de la anterior y sin ser más chica. Repite `modelos`, y usa `-Zone <Zona>` en la orden final. Las zonas se eligen con Tab; pasar solo de una a otra todavía no existe.
3. **Sistema nuevo:** con `base-comun.md` de `tipos-de-juego` y la skill `jugabilidad`.
4. **Historia y sonido propio:** skills `historia` y `sonido`.
5. Si cambiaste algo que comparten las zonas, ejecuta también el bot en las anteriores.

Al empezar una zona, protege en `Docs/aprobado.md` las que ya le gustaron a la persona.

Al terminar el nivel di solo: "Ya puedes probarlo. ¿Qué te parece el juego?".
