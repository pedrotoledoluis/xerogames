# Fútbol

**Estado:** sin base jugable. Parte de la base común y de esta guía.

## Qué lo hace divertido
Llegar justo a la pelota y meter un gol que se siente tuyo. Reglas que todos conocen y partidos cortos.

## Cámara y controles
- Cámara alta que sigue a la pelota con suavidad y muestra los dos arcos si la cancha es chica.
- Moverse; acción para patear, más fuerte si se mantiene; segunda acción para correr. Mantener un botón necesita una interfaz propia del tipo.

## Circuito principal
Quitar la pelota, avanzar, esquivar, patear, celebrar y volver al centro, hasta que termine el tiempo.

## Primera sala jugable
Cancha de 20 por 12 metros con paredes: tú contra un rival y un arquero simple. Gana quien tenga más goles en dos minutos. El empate se decide con el siguiente gol.

## Sistemas que hacen falta
- Pelota con física de Unity, y reglas aparte para gol, marcador y tiempo.
- Conducir: la pelota va cerca del pie sin quedar pegada.
- Patear con dirección y fuerza.
- Rival con tres decisiones: buscar la pelota, avanzar o volver a su arco. Arquero que se mueve sobre una línea.
- Saque del medio después de cada gol.

## Datos que se ajustan
- Duración 120 s.
- Fuerza del pase y del tiro, y rebote y freno de la pelota.
- Velocidad tuya 5 m/s y del rival 4.2.
- Demora del rival para reaccionar 0.3 s, que es la dificultad.

## Qué tiene que demostrar el bot
- `win`: mete al menos un gol y termina arriba.
- `lose`: se queda quieto y el rival le gana.
- Pruebas: la pelota cuenta una sola vez por gol, el tiempo se detiene en la pausa y la pelota nunca queda fuera de la cancha.

## Comprobaciones que más importan
`jugabilidad/controles`, `jugabilidad/dificultad`, `animaciones/momento-del-golpe` al patear, `rendimiento/tirones`, `interfaz/lectura` del marcador, `sonido/disparo` del gol.

## Ideas para después
- Dos contra dos, con un compañero sencillo.
- Un torneo corto.
- Tiros con efecto.

## Qué no entra en esta versión
- Once contra once, tarjetas, fuera de juego y tácticas.
- Equipos, camisetas, escudos, estadios o jugadores reales.
- Jugar con otra persona.
