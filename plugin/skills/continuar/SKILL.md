---
name: continuar
description: Entrada del flujo para crear juegos. Lee en qué nivel y etapa está el juego y sigue desde ahí. Úsala cuando la persona diga "quiero hacer un juego", "empecemos", "continuemos con mi juego", "jugar" o pregunte qué falta.
---

# Continuar

1. Lee `${CLAUDE_PLUGIN_ROOT}/reglas-comunes.md` (está dos carpetas arriba de la de este archivo).
2. Busca el juego con una sola orden, sin bucles ni variables: `ls -d trabajo/*/Docs/estado.md Docs/estado.md`. Si no aparece nada, mira una vez en las carpetas de arriba.
   - Ninguno: usa la skill `preparar`.
   - Uno: sigue con ese.
   - Varios: pregunta con cuál, por su nombre, y actualiza su `Docs/estado.md`.
3. Lee su `Docs/estado.md`, y con qué tecnología se hace. Si no la dice, es Unity. Si "Orden en curso" no dice "ninguna", el trabajo se cortó: mira `git status`, complétalo y repite esa orden. No lo descartes.
4. **Si quiere jugar**, desde la carpeta del juego ejecuta `powershell -NoProfile -ExecutionPolicy Bypass -File Tools/unity.ps1 -Action play`, o `node Tools/game.mjs play` si es de navegador, y no expliques nada más.
5. Si el nivel está listo y espera su opinión, pregunta solo: "¿Qué te parece el juego?". Con su respuesta:
   - Pide un cambio: hazlo en el mismo nivel, y al terminar vuelve a "Ya puedes probarlo. ¿Qué te parece el juego?".
   - Le gusta: pregunta "¿Subimos al nivel 2, cambiamos algo o lo dejamos aquí?", con el número que toca. Si lo deja, usa el mensaje de cierre.
6. En otro caso sigue con la skill de la etapa, sin esperar:

| Etapa | Skill | Termina cuando |
| --- | --- | --- |
| 1. Preparar | `preparar` | Programas listos y juego creado |
| 2. Idea | `idea` | La persona dijo que sí a la idea |
| 3. Primera sala jugable | `primera-sala` | Nivel 1: se abre, se juega y termina |
| 4. Diseño | `diseno` | Nivel 2: el personaje y la sala aprobados, dentro del juego |
| 5. Ampliar | `ampliar` | Niveles 3 y 4 |
| 6. Publicar | `publicar` | Nivel 5: revisado, y publicado si la persona quiere |

Las etapas llaman a las skills de oficio (`modelos`, `texturas`, `luces`, `animaciones`, `sonido`, `historia`, `interfaz`, `jugabilidad`, `rendimiento`) y a `tipos-de-juego`. Carga cada una solo al usarla. `revisar` es del nivel 5, o de cuando la persona pide revisar algo.

Si la persona quiere saltar un paso, volver atrás o cambiar la forma de trabajo, hazlo y anótalo en `Docs/estado.md`.

## Juegos de versiones anteriores
Todos son de Unity y siguen igual que antes: no les preguntes la tecnología.

Manda la lista de etapas de su propio `Docs/estado.md`: antes "Diseño" era la 3 y "Primera sala" la 4. No la reordenes ni copies archivos nuevos encima. Agrega "Nivel" y "Forma de trabajo: por pasos": con la primera sala aprobada, nivel 2; si no, nivel 1. Si su `Tools/unity.ps1` no tiene `level`, usa `autopilot -Bot win` y después `build`: ahí el bot sí se ve en pantalla, así que avisa en una línea.
