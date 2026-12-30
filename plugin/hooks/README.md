# Controles

Tres piezas, ya terminadas. Durante un juego nadie las edita: lo que cambia está en `Docs/` de cada juego.

| Pieza | Cuándo actúa | Qué hace |
| --- | --- | --- |
| `guard.ps1` | Antes de cada acción de Claude | Permite el trabajo normal sin preguntar y pregunta lo peligroso |
| `approved.ps1` | Al terminar cada turno | Compara lo aprobado con su copia y lo devuelve a su lugar si cambió sin que lo pidieras |
| `stage-strip/` | Mientras la sesión está abierta | Dibuja el nivel, la etapa y qué se espera de ti, leyendo `Docs/estado.md` |

## Qué decide `guard.ps1`

| Acción | Respuesta |
| --- | --- |
| Crear, cambiar o borrar archivos dentro de un juego, scripts del flujo, Unity, Blender, Python y Git local | Pasa sin preguntar |
| Borrar fuera de un juego, un juego entero o el historial de Git | Te pregunta |
| Publicar, subir o enviar datos, incluido `git push` | Te pregunta |
| Usar un servicio conectado que pueda gastar, publicar o borrar | Te pregunta |
| Instalar programas, tocar tu cuenta o ejecutar órdenes ocultas | Te pregunta |
| Cambiar los ajustes de Claude o este plugin | Te pregunta |
| Aceptar términos o licencias por ti, o editar a mano una escena `.unity` | Lo impide |
| Algo que no conoce | Decide Claude Code, como siempre |

En una sesión que se salta los permisos (`bypassPermissions` o `dontAsk`), lo que preguntaría queda bloqueado. Si el control falla por dentro, la acción también. Donde no hay PowerShell de Windows, como en Cowork, el control no puede correr y Claude pregunta como siempre.

Actúa solo en la carpeta del curso, que es la que tiene `trabajo/.xerogames`, y con los scripts del propio plugin. En tus otros proyectos no hace nada.

## Preguntas que ningún plugin puede evitar

- La confianza en la carpeta, si Claude Code la pide la primera vez.
- Las reglas que tú o tu organización hayan puesto para preguntar o prohibir.
- Los borrados que Claude Code considera peligrosos en cualquier modo, como los que dependen de una variable.
- Los avisos de Windows al instalar un programa.

## Qué no puede ver

Es un cinturón de seguridad, no una caja fuerte.

- **Lo que hace un programa por dentro.** Si Claude escribe un script que borra o envía y luego lo ejecuta, solo se ve "ejecutar un script". Lo mismo con el código dentro de Unity o de Blender.
- **Órdenes disfrazadas a propósito**, por ejemplo un nombre armado por partes.
- **Compras en una página web** que tú abras.
- **Otras extensiones** que aprueben permisos por ti.

Guarda una copia de tu juego en otro disco, y no dejes claves en esta carpeta.

## Lo aprobado

`Docs/aprobado.md` tiene una línea por archivo en "Archivos protegidos". La primera vez que aparece, `approved.ps1` guarda una copia en `.git/xerogames-approved` del juego. Una línea con otro texto, como una versión nueva, es otra aprobación. Los `.meta` de Unity no cuentan.
