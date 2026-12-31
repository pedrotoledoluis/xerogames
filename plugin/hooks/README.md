# Controles

Tres piezas, ya terminadas. Durante un juego nadie las edita: lo que cambia está en `Docs/` de cada juego.

| Pieza | Cuándo actúa | Qué hace |
| --- | --- | --- |
| `guard.ps1` | Antes de cada acción del asistente | Permite el trabajo normal sin preguntar y pregunta lo peligroso |
| `approved.ps1` | Al terminar cada turno | Compara lo aprobado con su copia y lo devuelve a su lugar si cambió sin que lo pidieras |
| `stage-strip/` | Mientras la sesión está abierta | Dibuja el nivel, la etapa y qué se espera de ti, leyendo `Docs/estado.md`. Solo en Claude |

## Qué decide `guard.ps1`

| Acción | Respuesta |
| --- | --- |
| Crear, cambiar o borrar archivos dentro de un juego, scripts del flujo, Unity, Blender, Python, Node y Git local. También las piezas de npm dentro del juego | Pasa sin preguntar |
| Borrar fuera de un juego, un juego entero o el historial de Git | Te pregunta |
| Publicar, subir o enviar datos, incluido `git push` | Te pregunta |
| Usar un servicio conectado que pueda gastar, publicar o borrar | Te pregunta |
| Instalar programas, tocar tu cuenta o ejecutar órdenes ocultas | Te pregunta |
| Cambiar los ajustes de la aplicación o este plugin | Te pregunta |
| Aceptar términos o licencias por ti, o editar a mano una escena `.unity` | Lo impide |
| Algo que no conoce | Decide la aplicación, como siempre |

En una sesión que se salta los permisos (`bypassPermissions` o `dontAsk`), lo que preguntaría queda bloqueado. Si el control falla por dentro, la acción también. Donde no hay PowerShell de Windows, como en Cowork, el control no puede correr y Claude pregunta como siempre.

Actúa solo en la carpeta del curso, que es la que tiene `trabajo/.xerogames`, y con los scripts del propio plugin. En tus otros proyectos no hace nada.

## En Codex

`hooks.json` es para Claude y `codex.json` para Codex. Los dos usan `guard.ps1` y `approved.ps1`, con las mismas reglas.

| | Claude | Codex |
| --- | --- | --- |
| Trabajo normal | Pasa sin preguntar | Pasa. Si Codex iba a pedir permiso, se aprueba solo |
| Lo peligroso | Te pregunta | **Queda bloqueado** y lo haces tú: Codex todavía no deja que un control pregunte |
| Lo aprobado | Vuelve a su lugar | Igual |
| Franja de etapas | Sí | No: la línea va al final del mensaje |
| Activación | Al instalar | Hay que aceptar los controles en **Settings > Hooks**, y otra vez en cada versión |

Si no se aceptaron, Codex los salta sin avisar. Por eso las reglas del curso piden una señal que solo ellos dan al empezar la sesión, y sin ella el asistente se detiene.

El manifiesto de Codex es `.codex-plugin/plugin.json`. La documentación prefiere un `plugin.json` en la raíz, pero la versión 0.162.0-alpha.17.2 de Codex instala ese formato y **no carga sus controles**. Prueba otra vez antes de cambiarlo.

## Preguntas que ningún plugin puede evitar

- La confianza en la carpeta, si Claude Code la pide la primera vez.
- Las reglas que tú o tu organización hayan puesto para preguntar o prohibir.
- Los borrados que Claude Code considera peligrosos en cualquier modo, como los que dependen de una variable.
- Los avisos de Windows al instalar un programa.

## Qué no puede ver

Es un cinturón de seguridad, no una caja fuerte.

- **Lo que hace un programa por dentro.** Si el asistente escribe un script que borra o envía y luego lo ejecuta, solo se ve "ejecutar un script". Lo mismo con el código dentro de Unity o de Blender.
- **Órdenes disfrazadas a propósito**, por ejemplo un nombre armado por partes.
- **Compras en una página web** que tú abras.
- **Otras extensiones** que aprueben permisos por ti.

Guarda una copia de tu juego en otro disco, y no dejes claves en esta carpeta.

## Lo aprobado

`Docs/aprobado.md` tiene una línea por archivo en "Archivos protegidos". La primera vez que aparece, `approved.ps1` guarda una copia en `.git/xerogames-approved` del juego. Una línea con otro texto, como una versión nueva, es otra aprobación. Los `.meta` de Unity no cuentan.
