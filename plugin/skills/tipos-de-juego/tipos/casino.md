# Casino de fantasía

**Estado:** sin base jugable. Parte de la base común y de esta guía.

## Qué lo hace divertido
La espera antes del resultado. El gusto está en la palanca, el giro, las luces y el sonido, no en ganar plata.

## Cámara y controles
- Cámara fija frente a cada juego y una vista de la sala para elegir.
- Elegir con las direcciones, apostar con la acción y tirar de la palanca o soltar la bola con confirmar.

## Circuito principal
Elegir juego, apostar fichas inventadas, ver girar, cobrar o perder, y decidir si se sigue hasta alcanzar la meta de la noche.

## Primera sala jugable
Una sala con una ruleta y una máquina de palanca. Empiezas con 100 fichas y ganas la noche con 200. Sin fichas termina la partida y se empieza de nuevo gratis.

## Sistemas que hacen falta
- Azar en una regla separada, con semilla fija para las pruebas.
- Ruleta: apuestas a rojo o negro, par o impar y número, con su pago. La bola se detiene donde la regla ya decidió.
- Máquina: tres rodillos, tabla de premios y palanca.
- Fichas que solo existen en la partida, y un límite de apuesta.
- Pantalla que muestra las probabilidades reales.

## Datos que se ajustan
- Fichas iniciales 100, meta 200 y apuesta de 1 a 20.
- Tabla de pagos y peso de cada símbolo.
- Duración del giro: 4 s la ruleta y 2 s los rodillos.
- Devolución media calculada, por ejemplo 95 %.

## Qué tiene que demostrar el bot
- `win`: con una semilla conocida llega a 200 fichas.
- `lose`: con otra se queda sin fichas y puede volver a empezar.
- Pruebas: 100 000 tiradas dan la devolución escrita con 1 % de diferencia, nunca hay fichas negativas y cada apuesta paga lo que dice la tabla.

## Comprobaciones que más importan
`jugabilidad/objetivo`, `interfaz/lectura`, `interfaz/contraste`, `luces/brillos`, `sonido/niveles`, `animaciones/transiciones` del giro. **Además:** ninguna pantalla ofrece comprar, y lo que muestra la ruleta coincide siempre con la regla.

## Ideas para después
- Otro juego de mesa con reglas simples.
- Una historia: juntar fichas para salvar el teatro del barrio.
- Decorar la sala con premios.

## Qué no entra en esta versión
- Dinero real, compras, publicidad de apuestas o enlaces a casinos.
- Fichas o premios que se puedan cambiar, vender, regalar o retirar.
- Cajas de premios pagadas.
- "Casi ganas" falsos: el resultado mostrado es el que salió.

## Reglas de tiendas y edad
Consultadas el 29 de diciembre de 2026. Cambian: ábrelas otra vez antes de publicar. Esto no es asesoría legal.

**Díselo a la persona, en una línea, al confirmar la idea:** aunque el dinero sea inventado, en varios lugares este juego será solo para adultos.

- **Europa (PEGI):** simular juegos que normalmente se hacen en casinos lleva [PEGI 18](https://www.pegi.info/what-do-the-labels-mean).
- **Australia:** apostar de forma simulada tiene un mínimo de [R 18+](https://www.classification.gov.au/classification-ratings/new-classifications-for-gambling-content-video-games) desde el 22 de septiembre de 2024. Sus reglas no permiten premios que se cambien por dinero real.
- **Estados Unidos y Canadá (ESRB):** corresponde el aviso ["Simulated Gambling"](https://www.esrb.org/ratings-guide/), apostar sin dinero real. La edad la decide ESRB.
- **itch.io:** no permite vender fichas u otros bienes digitales que se canjeen por dinero o premios, ni concursos con premio en dinero para compradores ([guía de calidad](https://itch.io/docs/creators/quality-guidelines)). No encontramos ahí una regla sobre apuestas simuladas sin dinero: pregúntale a su soporte si hay duda.
- **Steam:** su [lista de contenido no permitido](https://partner.steamgames.com/doc/gettingstarted/onboarding) no nombra las apuestas simuladas, pero exige cumplir la ley de cada país donde se ofrece y prohíbe intercambiar criptomonedas o NFT. Las edades salen de su [cuestionario](https://partner.steamgames.com/doc/gettingstarted/contentsurvey), que hay que responder con la verdad.
- **App Store y Google Play** quedan fuera de esta versión, que es para Windows. Si algún día se estudia: Apple pone [13+ si las apuestas simuladas son poco frecuentes y 18+ si son frecuentes](https://developer.apple.com/help/app-store-connect/reference/age-ratings), y Google separa sus [reglas de dinero real y de anuncios de apuestas](https://support.google.com/googleplay/android-developer/answer/9877032).
