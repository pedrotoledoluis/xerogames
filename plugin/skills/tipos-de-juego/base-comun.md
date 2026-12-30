# Construir sobre la base común

Léelo solo si el tipo no tiene base jugable, o para agregar un sistema a uno que sí la tiene. Los archivos comunes no se tocan: un tipo suma los suyos en carpetas con su nombre en inglés (`Farm`, `Stealth`).

| Qué se agrega | Dónde, dentro de `Assets/Game` | Ejemplo en el tipo `accion` |
| --- | --- | --- |
| Reglas, sin nada de Unity | `Scripts/Core/<Tipo>` | `RoomRules` |
| Modo: une reglas y escena. Deriva de `RoomMode` | `Scripts/<Tipo>` | `ActionMode` |
| Números que se ajustan | `Scripts/<Tipo>`, un `ScriptableObject` | `ActionConfig` |
| Quién arma la sala. Deriva de `ModeBuilder` y se encuentra solo | `Editor/<Tipo>` | `ActionModeBuilder` |
| Cómo juega el bot. Deriva de `BotPlan` y se registra | `Autopilot/<Tipo>` | `ActionPlan` |
| Clases de objeto de `layout.json`: si son sólidas, cuántas hacen falta y si hay que llegar a ellas | `Kinds/<tipo>.json` | `action.json` |
| Textos, en todos los idiomas | `Text/*.txt` | `hud.items` |
| Pruebas | `Tests/EditMode/<Tipo>` y `Tests/PlayMode/<Tipo>` | `RoomRulesTests`, `ActionRoomTests` |

El ejemplo completo está en la carpeta `plantilla/tipos/accion` del plugin, dos niveles arriba de `skills/tipos-de-juego`. Solo se lee: ábrelo antes de escribir, porque muestra cada pieza conectada.

## Pasos hasta una sala jugable
En el nivel 1 construye una sola acción y un final. El resto de "Primera sala jugable" de la guía se agrega desde el nivel 2. Las pruebas y perder son del nivel 5, salvo que perder sea parte de la idea.

1. **Sala:** clases en `Kinds/<tipo>.json` y objetos en `layout.json`. `python Tools/blender/run.py check` dice "bien".
2. **Reglas:** una clase en `Scripts/Core/<Tipo>` con `RoomOutcome Outcome`. Recibe números y devuelve resultados; el azar usa `System.Random` con semilla fija.
3. **Modo, números y armado:** crea las reglas en `Begin`, avanza en `Step`, y escribe `Hud` y `Hint`. Agrega sus textos en todos los idiomas, y las teclas nuevas en `title.help`.
4. **Bot:** un plan que gana. `Tools/unity.ps1 -Action level` arma la sala, compila y lo comprueba todo junto.

## Pruebas (nivel 5)
- Reglas en `Tests/EditMode/<Tipo>`. Sala en `Tests/PlayMode/<Tipo>`: deriva de `RoomTestBase` y usa `Teleport` e `Input`. Una pulsación es `Input.PressUse()` o `Input.PressAlt()`, y dura un solo cuadro. `Tools/unity.ps1 -Action test`.
- El bot también pierde: `-Action autopilot -Bot lose`.

## Lo que suele fallar
- **Nombre de los números:** `SceneBuilder.Config<T>($"{layout.zone}_<Tipo>")`. Con el nombre de la zona solo, reemplazaría los números comunes de esa sala.
- **Colores que cambian al jugar:** `SceneBuilder.Paint` solo existe en el editor. El `ModeBuilder` prepara los materiales y se los da al modo, como hace la salida con `openMaterial`.
- **Lo que se mueve o se pisa** no es `solid`: el bot dibuja su mapa una sola vez.
- **Inicio:** deja unos 2 metros libres entre `spawn` y el fondo de la sala. Una prueba común camina hacia ahí.
- **Botones del bot:** pon `UsePressed` y `AltPressed` en verdadero o falso en cada `Step`. Cada pulsación dura un cuadro. Para otra pulsación, vuelve antes a falso.
- **Partidas largas:** el bot se rinde a los 120 segundos. El plan puede cambiar `TimeLimit`, pero es mejor que la primera sala dure menos.
- **Más de una clase con `min`:** cada zona del juego tiene que cumplirlo, también las que se agreguen después.

## Otras piezas
- **Controles:** `IGameInput` ya tiene mover, con pulsaciones y no con botones mantenidos: acción (`UsePressed`: E, clic o botón oeste) y segunda acción (`AltPressed`: Q, clic derecho o botón superior derecho). Si hace falta otro, crea una interfaz propia del tipo, para que el bot también pueda usarlo. No leas el teclado desde las reglas.
- **Cámara o movimiento distintos:** el modo reemplaza `Move` y mueve su cámara en `Step`. La sala, el piso y las paredes siguen saliendo de `layout.json`.
- **Datos propios de la sala:** el `ModeBuilder` puede leer campos nuevos desde `layout.source`.
- **Sonidos propios:** otro archivo en `Tools/audio` que use `synthesize.py`.
- **Dos tipos juntos:** con más de un `ModeBuilder`, cada `layout.json` dice el suyo en `"mode"`.
- **Sin salida o sin derrota:** está permitido. El bot dice que no se puede perder hasta que `CanLose` sea verdadero.
- **Guardar la partida** no existe en la base común. Los tipos que lo necesitan lo suman como sistema propio.
