# Granja

**Estado:** sin base jugable. Parte de la base común y de esta guía.

## Qué lo hace divertido
Cuidar algo y verlo crecer. Cada día deja un pequeño logro y una razón para jugar uno más.

## Cámara y controles
- Cámara fija inclinada, un poco más alta que en acción.
- Moverse; acción sobre la casilla, la cama o el pozo más cercano, a menos de 1 m. El juego hace lo que toca: sembrar si está vacía, regar si está seca, cosechar si creció. Elegir herramienta queda para después.

## Circuito principal
Sembrar, regar, dormir, ver qué creció, cosechar, vender y comprar más semillas. Las plagas y el zorro obligan a decidir qué se cuida primero.

## Primera sala jugable
Un terreno de 12 por 10 metros con 12 casillas, un pozo y una cama. Las paredes son una cerca baja (`wallHeight` 0.8) y no hay salida. Las semillas alcanzan y la planta tarda dos días. Se gana al cosechar seis plantas y se pierde si termina el quinto día sin ellas.

Se construye en este orden, y con el primer punto ya se puede jugar:
1. Sembrar, regar, dormir, cosechar, ganar y perder.
2. Día y noche: la luz baja con las horas, y el día termina al dormir o al llegar la noche.
3. El zorro: viene la segunda noche, antes de amanecer, y se lleva una planta crecida si no te acercas.

## Sistemas que hacen falta
- Casillas con estados: vacía, seca, regada, crecida y perdida. En `Kinds/farm.json`: `plot` (sin choque, `min` 1, `reach` 0.7), `well` y `bed` (sólidos, `reach` 1.2).
- Agua: el pozo llena una regadera de seis usos.
- Días: dormir avanza uno solo, hace crecer lo regado y seca todas las casillas.
- Reloj con día y noche: el modo cambia la luz ambiente y las lámparas.
- Zorro: camina hasta la planta y huye si te acercas a 2 m.

## Datos que se ajustan
- Duración del día 60 s en la primera sala.
- Días hasta crecer 2, y días sin agua antes de perderse 2.
- Usos de la regadera 6, cosechas para ganar 6 y días 5.
- Noche en que viene el zorro 2.

## Qué tiene que demostrar el bot
- `win`: siembra seis, riega, duerme, vuelve a regar, duerme y cosecha seis. Cuando exista el zorro, además lo aleja.
- `lose`: duerme cinco veces sin sembrar. No espera a que pase el día.
- Pruebas: una planta regada crece, una seca se pierde y dormir avanza un solo día. El azar usa una semilla fija.

## Comprobaciones que más importan
`jugabilidad/objetivo`, `luces/exposicion` de día y de noche, `texturas/repeticion` del suelo, `interfaz/lectura` del día, el agua y las cosechas, `sonido/equilibrio`.

## Ideas para después
- Monedas, cajón de venta y precio de las semillas.
- Plaga: marca una planta y hay un día para quitarla.
- Guardar al dormir: hace falta cuando la partida dure más de una sesión.
- Elegir herramienta con la segunda acción.
- Más cultivos y estaciones.
- Animales.
- Vecinos con pedidos, y una casa que se mejora.

## Qué no entra en esta versión
- Pueblo grande con rutinas para cada vecino.
- Pesca, minería o cocina en la primera versión.
- Reloj que avanza con el juego cerrado.
