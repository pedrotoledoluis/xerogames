---
name: revisar
description: Revisión completa de calidad del nivel 5, o de una parte del juego cuando la persona lo pide. Hace las comprobaciones y deja una sola tabla en Docs/revision.md.
---

# Revisar

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

Esta skill no repite cómo se comprueba cada cosa: eso está en "Cómo comprobarlo" de cada skill de oficio. Aquí se elige, se hace y se anota.

## 1. Elegir
- **Nivel 5:** `modelos`, `texturas`, `luces`, `animaciones`, `sonido`, `interfaz`, `jugabilidad` y `rendimiento`, más `historia` si hay textos de historia, en todas las zonas.
- **La persona pide revisar algo** ("¿las luces están bien?"): solo la skill de ese oficio.
- **Niveles 1 a 4:** no uses esta skill. Basta con que el bot gane y se vea lo que se pidió.

Primero van las de "Comprobaciones que más importan" en la guía del tipo (skill `tipos-de-juego`). Lee las skills de a una.

En el nivel 5 escribe las pruebas automáticas que falten (`base-comun.md`) y reúne la evidencia una vez, con `Tools/unity.ps1`: `-Action test`, `-Action autopilot -Bot win`, `-Bot lose`, y `-Bot win -Measure` para la fluidez.

## 2. Comprobar
Una sola pasada, reutilizando las capturas y los informes que ya sirven para varias. Un resultado solo puede ser:
- **bien:** hay evidencia de esta versión del juego (archivo, número o prueba) y cumple.
- **mal:** hay evidencia y no cumple. Se escribe qué corregir.
- **sin comprobar:** no hay evidencia, falta un programa o hace falta que la persona mire, juegue o escuche. Se escribe qué falta.

Nunca pongas "bien" sin evidencia, ni por parecer probable, ni porque antes estaba bien y el juego cambió.

## 3. Anotar
Todo va en la única tabla de `Docs/revision.md`: fecha, zona, criterio (`luces/exposicion`), resultado, evidencia, qué corregir y vuelta. Reemplaza la fila si vuelves a revisar el mismo criterio de la misma zona, y suma 1 a la vuelta.

## 4. Corregir
1. Corrige lo que está mal, empezando por lo que impide jugar, y vuelve a comprobar ese criterio y los que la corrección pudo cambiar.
2. **Tres intentos distintos como máximo por criterio.** Si sigue mal, deja la versión más simple que se juegue bien, anótalo en `Docs/pendientes.md` y sigue. No preguntes.
3. No le leas la tabla a la persona. Si algo importante quedó mal, dilo en una línea.
