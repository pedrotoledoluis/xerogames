# Mazmorra

**Estado:** sin base jugable. Parte de la base común y de esta guía.

## Qué lo hace divertido
Crecer. Entras débil, eliges mejoras y vuelves a la puerta que antes te ganaba. Cada sala sorprende con otro paisaje.

## Cámara y controles
- Cámara fija inclinada, una por sala.
- Moverse; acción para atacar; segunda acción para el poder.

## Circuito principal
Entrar en una sala, vencer monstruos, recoger el botín, subir de nivel, elegir una mejora y abrir la puerta siguiente, hasta el jefe.

## Primera sala jugable
Una sola sala de 12 por 10 metros con dos monstruos iguales, un ataque, un poder, un cofre y la puerta. Al vencerlos subes al nivel 2 y eliges entre dos mejoras. El jefe y los otros paisajes son zonas del nivel 4 del curso.

## Sistemas que hacen falta
- Ataque y vida de enemigos: lo mismo que pide `accion` si hay pelea. Hazlo primero.
- Experiencia, niveles y mejora entre dos opciones.
- Un poder con espera.
- Botín con probabilidades y semilla fija.
- Pasar de una sala a la siguiente conservando vida, nivel y objetos. No existe en la base común.
- Jefe con dos momentos y avisos claros.

## Datos que se ajustan
- Vida, daño y velocidad de cada monstruo.
- Experiencia por nivel: 10, 25, 45.
- Espera del poder 6 s.
- Tabla de botín.
- Paleta y luz de cada paisaje: bosque, hielo, ruinas o fuego.

## Qué tiene que demostrar el bot
- `win`: vence a los monstruos, sube de nivel, elige una mejora y sale.
- `lose`: pelea sin esquivar y cae.
- Pruebas: subir de nivel aplica la mejora una vez, el botín respeta su tabla y pasar de sala conserva el progreso.
- Con el juego completo, llega al jefe y le gana con un nivel esperado.

## Comprobaciones que más importan
`jugabilidad/dificultad` en cada sala, `jugabilidad/respuesta`, `animaciones/momento-del-golpe`, `luces/zonas-oscuras`, `texturas/estilo` para que cada paisaje sea distinto y del mismo juego, `historia/mision`.

## Ideas para después
- Tres paisajes, uno por zona.
- Armas con efectos.
- Un personaje que vende o cuenta la historia.

## Qué no entra en esta versión
- Mazmorras infinitas creadas al azar.
- Varias clases de personaje.
- Decenas de armas o misiones secundarias.
- Grupo de compañeros.
