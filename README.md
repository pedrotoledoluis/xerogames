# XeroGames

Crea tu propio juego conversando con Claude. Tú decides; Claude construye con Unity y Blender. No necesitas saber programar.

Hace falta una PC con Windows 10 u 11, la [aplicación de Claude](https://claude.com/download) con un plan de pago y varios gigas libres. Unity, Blender, Python y Git no hacen falta todavía: Claude te ayuda a instalarlos.

## Instalar

En la aplicación de Claude, una sola vez:

1. En la barra lateral abre **Plugins**. Si ves **Customize**, entra ahí y después en **Plugins**.
2. Pulsa **Add** y elige **Add marketplace**.
3. Pega `pedrotoledoluis/xerogames`.
4. Elige **xerogames** y pulsa **Add**.
5. Cierra la aplicación por completo y vuelve a abrirla.

## Empezar

1. Crea en tu PC una carpeta vacía, por ejemplo `Mis juegos`.
2. En la aplicación abre la pestaña **Code** y empieza una sesión nueva en tu PC (**Local**, no **Cloud**), con esa carpeta como carpeta del proyecto.
3. Escribe: **quiero hacer un juego**.

Para jugar, escribe: **jugar**. Para seguir otro día, abre la misma carpeta en **Code** y escribe: **continuemos con mi juego**.

Usa siempre la pestaña **Code**: ahí Claude trabaja en tu PC y puede usar Unity y Blender. En un chat normal o en Cowork, no.

## Cómo se trabaja

Al empezar, Claude te pregunta de qué trata tu juego y cómo prefieres hacerlo. Puedes cambiarlo cuando quieras.

- **Por pasos** (recomendado): cada nivel termina en algo que se abre y se juega. Juegas, y decides si subes, cambias algo o lo dejas ahí.
- **Completo:** cuentas todo al principio y Claude construye el juego entero sin detenerse en cada nivel.

| Nivel | Qué tiene | Etapas |
| --- | --- | --- |
| 1. Súper simple | Formas simples, una sala, una acción y un final | 1 Preparar, 2 Idea, 3 Primera sala |
| 2. Básico | Tu personaje y tu sala con su aspecto, y sonido básico | 4 Diseño |
| 3. Medio | Mejores texturas, luces, animaciones y menús | 5 Ampliar |
| 4. Pro | Más contenido, detalle e historia | 5 Ampliar |
| 5. Terminado | Revisado, optimizado y listo para publicar | 6 Publicar |

Encima del lugar donde escribes, una franja dice en qué nivel y etapa estás y qué se espera de ti.

Sirve para juegos de **un jugador en Windows**. Hay guías para acción, sigilo, granja, mundo de bloques, casino de fantasía, fútbol y mazmorra. Acción es la única que empieza con una sala que ya se juega; las otras tardan más.

## Tu permiso

El trabajo normal dentro de tu juego no pide permiso. Claude sí te pregunta antes de **borrar algo fuera de tu juego, publicar, subir, pagar o instalar**. Lo que ya te gustó no cambia si no lo pides. [Qué cubren estos controles y qué no](plugin/hooks/README.md).

El plugin trae programas pequeños que corren en tu PC con tus permisos. Instala solo copias que vengan de alguien de confianza.

## Actualizar

En **Plugins**, busca actualizaciones de `xerogames` con **Check for updates**, o activa **Sync automatically**. Después empieza una sesión nueva. Tus juegos no se tocan.

## Si algo falla

- **Claude no conoce el flujo en la pestaña Code:** cierra la aplicación por completo, ábrela y empieza otra sesión. Si dice `Run /reload-plugins to activate`, escribe `/reload-plugins`.
- **Sigue sin aparecer:** instálalo desde la terminal de Windows, con [Claude Code](https://code.claude.com/docs/en/setup) instalado:

  ```
  claude plugin marketplace add pedrotoledoluis/xerogames
  claude plugin install xerogames@xerogames
  ```
- **No aparece la franja:** actualiza la aplicación. Hace falta Claude Code 2.1.323 o más nuevo.
- **Claude no encuentra un programa recién instalado:** cierra la aplicación por completo y vuelve a abrirla.
- **Llegaste al límite de uso:** cuando se renueve, escribe "continuemos con mi juego". Sigue donde quedó.
