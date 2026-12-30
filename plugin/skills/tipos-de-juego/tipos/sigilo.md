# Sigilo

**Estado:** sin base jugable. Parte de la base común y de esta guía.

## Qué lo hace divertido
Estar cerca del peligro sin que te vea. La gracia es observar, planear y cruzar justo a tiempo.

## Cámara y controles
- Cámara fija inclinada: se tiene que ver hacia dónde mira cada guardián.
- Moverse; la segunda acción cambia entre paso normal y despacio, que no hace ruido. Es una pulsación, no un botón mantenido: el modo reemplaza `Move` y le pasa a `room.player.Step` la dirección multiplicada.

## Circuito principal
Observar la ronda, elegir el momento, cruzar hasta el siguiente escondite y seguir. Si te ven, tienes un instante para escapar.

## Primera sala jugable
Un pasillo ancho de 12 por 8 metros con cuatro muebles altos, un guardián que va y viene, un objeto que buscar y la salida. Se gana al salir con el objeto y se pierde si te alcanzan o te ven dos segundos seguidos.

Se construye en este orden, y con el primer punto ya se puede jugar:
1. Guardián que va y viene, su vista, el objeto, la salida, ganar y perder.
2. Sospecha que sube y baja, con sus tres estados.
3. Ruido al caminar normal.

## Sistemas que hacen falta
- Clases en `Kinds/stealth.json`: `guard` (sin choque, con `"vectors": ["patrol"]`), `loot` (`min` 1, `reach` 0.7) y `exit` como en `action.json`. Los muebles son `prop`, de 1.6 m de alto o más.
- Vista del guardián: distancia y ángulo van en una regla con pruebas. Si un mueble tapa la vista lo averigua el modo con `Physics.Linecast` a 1 m de altura contra los muebles, y se lo pasa a la regla como verdadero o falso.
- Medidor de sospecha que sube si te ve y baja si te escondes.
- Tres estados: ronda, sospecha y alerta. Cada uno se distingue por color, forma y sonido.
- Ruido: correr se oye a cierta distancia.

## Datos que se ajustan
- Distancia de vista 5 m y ángulo 70°.
- Segundos hasta la alerta 2, y segundos para calmarse 3.
- Velocidad del guardián 1.4 m/s; del personaje 3.2 normal y 1.6 despacio.
- Alcance del ruido 3 m.

## Qué tiene que demostrar el bot
- `win`: espera detrás de los muebles y llega sin ninguna alerta.
- `lose`: camina de frente hacia el guardián y lo atrapan.
- Pruebas: no ve por la espalda, ni más lejos de su distancia, ni si algo lo tapa. En la sala, con el personaje detrás de un mueble.

## Comprobaciones que más importan
`luces/zonas-oscuras`, `luces/exposicion`, `jugabilidad/objetivo`, `jugabilidad/perder`, `sonido/disparo`, `interfaz/lectura` del medidor.

## Ideas para después
- Distraer con un ruido.
- Dos guardianes con rondas que se cruzan.
- Luces que se pueden apagar.

## Qué no entra en esta versión
- Guardianes que se coordinan o recuerdan.
- Varios pisos.
- Disfraces.
