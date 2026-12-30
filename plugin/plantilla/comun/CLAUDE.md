# __GAME_NAME__

Juego hecho con Unity 6.7 LTS y Blender 5.2. La persona dueña del juego no programa: háblale en español simple.

Antes de trabajar lee `Docs/estado.md`. Para seguir el proceso usa la skill `continuar` del flujo.

- Reglas del juego sin Unity: `Assets/Game/Scripts/Core`. Lo demás del juego: `Assets/Game/Scripts`.
- Lo propio del tipo de juego va en subcarpetas con su nombre, como `Scripts/Action`. Lo que está fuera de ellas es la base común y no se cambia para agregar un tipo.
- Los números que se ajustan van en `Assets/Game/Config`, y los textos en `Assets/Game/Text`, un archivo por idioma.
- `Assets/Art/<zona>/layout.json` es el acuerdo entre arte y juego. Blender y Unity leen el mismo archivo. Las clases de objeto permitidas están en `Assets/Game/Kinds`.
- `Tools/unity.ps1 -Action level` arma las escenas, prepara el juego y lo comprueba sin mostrar ventanas. No edites archivos `.unity`.
- Lo que figura en `Docs/aprobado.md` solo cambia si la persona lo pide.
- Código, nombres y comentarios en inglés.
