---
name: tipos-de-juego
description: Índice de los tipos de juego del curso (acción, carrera, sigilo, granja, bloques, casino, fútbol y mazmorra). Ayuda a elegir uno y carga solo la guía de ese tipo.
---

# Tipos de juego

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

Lee solo el archivo del tipo elegido. No abras los otros "por si acaso".

| Tipo | Elígelo si la idea habla de | Base jugable en Unity | En navegador | Guía |
| --- | --- | --- | --- | --- |
| `accion` | Enfrentar o esquivar monstruos, zombis o fantasmas | Sí: juntar, esquivar y salir. Atacar todavía no está | Sí | [accion.md](tipos/accion.md) |
| `carrera` | Correr, girar y llegar primero | No | Sí | [carrera.md](tipos/carrera.md) |
| `sigilo` | Cruzar un lugar sin que te vean | No | No | [sigilo.md](tipos/sigilo.md) |
| `granja` | Sembrar, cuidar, cosechar y ver pasar los días | No | No | [granja.md](tipos/granja.md) |
| `bloques` | Cavar, colocar y construir con cubos | No | No | [bloques.md](tipos/bloques.md) |
| `casino` | Ruleta y máquina de palanca con dinero inventado | No | No | [casino.md](tipos/casino.md) |
| `futbol` | Pelota, arcos, rivales y marcador | No | No | [futbol.md](tipos/futbol.md) |
| `mazmorra` | Explorar salas, subir de nivel y vencer a un jefe | No | No | [mazmorra.md](tipos/mazmorra.md) |

"No" quiere decir que el juego parte de la **base común**: caminar por una sala, menú, pausa, idiomas, sonido, bot y capturas. Lo propio del tipo se construye con [base-comun.md](base-comun.md) y tarda más. En navegador parte de `accion`, y Unreal todavía no tiene ninguna base.

## Elegir
1. Elige tú, según la idea, sin preguntar.
2. **Para llegar rápido al nivel 1:** si la acción se puede contar como juntar o tocar cosas y llegar a un final, usa `accion` aunque la idea sea de otro tipo, y cambia solo datos y textos. Lo propio del otro tipo se agrega desde el nivel 2, con su guía. Anótalo en `Docs/decisions.md`.
3. En otro caso, usa el tipo con el circuito más parecido y construye una sola acción.
4. El tipo va en `new-game.ps1 -Type <tipo>`. Un juego de Unity creado sin tipo lo recibe con:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/set-type.ps1" -Game "trabajo/<juego>" -Type <tipo>`

El tipo es un punto de partida: la persona puede cambiar cualquier parte cuando quiera, y se anota en `Docs/decisions.md`.

## Reglas para todos
- Los juegos conocidos sirven solo para hablar del género. Nombres, personajes, música, logotipos e historia son originales.
- Un jugador y en la misma PC. No prometas juego en línea. Las reglas van separadas de los controles y de la pantalla, lo que permitiría estudiarlo algún día.
- Sin pagos reales de ningún tipo.
- La primera sala lleva solo lo que su guía pide. Lo demás va a "Ideas para después".
