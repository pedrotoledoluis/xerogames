# XeroGames

Crea tu propio juego conversando. Tú decides; el asistente construye. No necesitas saber programar. Funciona en la aplicación de **Claude** y en **Codex**.

![Nivel 1 de una carrera en el navegador](ejemplos/carrera.jpg)

Hace falta una PC con Windows 10 o 11 y un plan de pago de Claude o de ChatGPT. Lo demás se instala después, y solo lo que tu juego necesite.

## Instalar en Claude

En la [aplicación de Claude](https://claude.com/download), una sola vez:

1. En la barra lateral abre **Plugins**. Si ves **Customize**, entra ahí y después en **Plugins**.
2. Pulsa **Add** y elige **Add marketplace**.
3. Pega `pedrotoledoluis/xerogames`.
4. Elige **xerogames** y pulsa **Add**.
5. Cierra la aplicación por completo y vuelve a abrirla.

Después abre la pestaña **Code** y empieza una sesión nueva en tu PC (**Local**, no **Cloud**), en una carpeta vacía tuya. En un chat normal o en Cowork no puede construir tu juego.

## Instalar en Codex

En la aplicación de escritorio de ChatGPT, que trae Codex, una sola vez:

1. En esta página pulsa **Code** y **Download ZIP**, y descomprime el archivo en tu PC. Tiene que quedar `plugin` adentro, junto a este archivo.
2. En Codex, abre esa carpeta como proyecto. Cierra la aplicación por completo y vuelve a abrirla.
3. Abre **Plugins**, elige **XeroGames** como origen, entra en `xerogames` y pulsa el botón **+**.
4. Abre **Settings > Hooks**, revisa los de `xerogames` y acéptalos. Son los controles que cuidan tu juego: **sin este paso no funcionan**, y el asistente se detiene y te lo recuerda.

Después empieza un chat nuevo en Codex, en tu PC, en una carpeta vacía tuya.

## Empezar

Escribe: **quiero hacer un juego**. Te hará dos preguntas: qué juego quieres y con qué hacerlo.

| Opción | Para qué sirve | Qué instala |
| --- | --- | --- |
| **Navegador** | Juegos cortos o livianos. Se abre con doble clic y es fácil de compartir | Git y Node.js |
| **Unity** | Juegos de PC más grandes, por ejemplo para Steam | Git, Python, Unity y Blender |
| **Unreal** | El aspecto más espectacular. **Avanzado, en prueba**: pide una PC potente y todavía no se probó de principio a fin | Unreal Engine 5 |

Si no sabes, responde **elige por mí**.

Para seguir otro día, abre la misma carpeta y escribe: **continuemos con mi juego**. Para jugar, escribe: **jugar**.

## Cómo se trabaja

El juego crece por niveles, y cada uno termina en algo que se abre y se juega. Después decides si subes, cambias algo o lo dejas ahí. Si prefieres contarlo todo al principio y que se construya entero, dilo: **hazlo completo**.

| Nivel | Qué tiene | Etapas |
| --- | --- | --- |
| 1. Súper simple | Formas simples, una sala, una acción y un final | 1 Preparar, 2 Idea, 3 Primera sala |
| 2. Básico | Tu personaje y tu sala con su aspecto, y sonido básico | 4 Diseño |
| 3. Medio | Mejores texturas, luces, animaciones y menús | 5 Ampliar |
| 4. Pro | Más contenido, detalle e historia | 5 Ampliar |
| 5. Terminado | Revisado, optimizado y listo para publicar | 6 Publicar |

En Claude, una franja encima de donde escribes dice en qué nivel y etapa estás y qué se espera de ti. En Codex, esa línea llega al final del mensaje.

Sirve para juegos de **un jugador en Windows**. Hay guías para acción, carrera, sigilo, granja, mundo de bloques, casino de fantasía, fútbol y mazmorra. Empiezan con algo que ya se juega: acción (navegador y Unity) y carrera (navegador). Las otras tardan más.

## Tu permiso

El trabajo normal dentro de tu juego no pide permiso. Lo que ya te gustó no cambia si no lo pides. Borrar algo fuera de tu juego, publicar, subir, pagar o instalar programas lo decides tú: Claude te pregunta, y Codex lo bloquea para que lo hagas tú. [Qué cubren estos controles y qué no](plugin/hooks/README.md).

El plugin trae programas pequeños que corren en tu PC con tus permisos. Instala solo copias que vengan de alguien de confianza.

## Actualizar

- **Claude:** en **Plugins**, abre `xerogames`, abre su menú y elige **Check for updates**. Después cierra la aplicación, ábrela y empieza una sesión nueva.
- **Codex:** descarga el ZIP otra vez y reemplaza la carpeta anterior por la nueva. Cierra y abre la aplicación. En **Plugins**, quita `xerogames` y vuelve a agregarlo. Después acepta otra vez los controles en **Settings > Hooks**.

Tus juegos no se tocan. Los que ya tenías siguen en Unity, igual que antes.

## Si algo falla

- **No conoce el flujo:** cierra la aplicación por completo, ábrela y empieza otra sesión. En Claude, si dice `Run /reload-plugins to activate`, escribe `/reload-plugins`.
- **Sigue sin aparecer en Claude:** instálalo desde la terminal de Windows, con [Claude Code](https://code.claude.com/docs/en/setup) instalado:

  ```
  claude plugin marketplace add pedrotoledoluis/xerogames
  claude plugin install xerogames@xerogames
  ```
- **No aparece la franja en Claude:** escribe `/status`. Hace falta Claude Code 2.1.323 o más nuevo; si es anterior, actualiza la aplicación.
- **No encuentra un programa recién instalado:** cierra la aplicación por completo y vuelve a abrirla.
- **Llegaste al límite de uso:** cuando se renueve, escribe "continuemos con mi juego". Sigue donde quedó.
