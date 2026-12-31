# Acción

**Estado:** con base jugable en Unity y en navegador. La base trae juntar objetos, un peligro que patrulla, vida y salida. **Atacar no está hecho**: si la idea es pelear, es el primer sistema que se agrega.

## Qué lo hace divertido
La tensión de leer al enemigo y actuar a tiempo. Un buen golpe se ve, se oye y se siente justo: si te dan, sabes por qué.

## Cámara y controles
- Cámara fija inclinada, que muestra toda la sala.
- WASD, flechas o palanca para moverse. Acción (E, clic o botón oeste) para atacar, cuando se agregue.

## Circuito principal
Ver el peligro, acercarse, esquivar su ataque, golpear o recoger, y abrirse paso hasta la salida.

## Primera sala jugable
Una sala de unos 10 por 8 metros, tres objetos y un enemigo que patrulla. Con los tres objetos se abre la salida. Si la idea es pelear: el mismo enemigo, con tres puntos de vida, un ataque con aviso y uno tuyo.

## Sistemas que hacen falta
- Ya están: juntar, vida con un momento de protección, patrulla y salida.
- Por hacer si hay pelea: ataque con alcance y pausa, vida del enemigo, aviso antes de golpear, y perseguir cuando te ve.
- Por hacer si hay varios: oleadas con un máximo de enemigos a la vez.

## Datos que se ajustan
- En `ActionConfig`: vida 3, protección 1.5 s, velocidad del peligro 1.6 m/s, distancias de golpe y de recoger.
- Para pelear: daño, alcance 1.2 m, pausa entre golpes 0.5 s, aviso del enemigo 0.4 s y su vida.

## Qué tiene que demostrar el bot
- `win`: junta todo y sale. Si hay pelea, vence al menos a un enemigo usando el ataque.
- `lose`: se deja golpear hasta quedarse sin vida.
- Las reglas de daño tienen pruebas propias.

## Comprobaciones que más importan
`jugabilidad/perder`, `jugabilidad/respuesta`, `animaciones/momento-del-golpe`, `animaciones/completas`, `luces/zonas-oscuras`, `sonido/disparo`.

## Ideas para después
- Otro enemigo con un ritmo distinto.
- Un ataque cargado o a distancia.
- Un jefe con dos momentos.

## Qué no entra en esta versión
- Combos largos, muchas armas o árboles de habilidades.
- Hordas de cientos de enemigos.
- Sangre realista: sube la clasificación por edad.
