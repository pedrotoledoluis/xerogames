# Carrera

**Estado:** con base jugable en navegador. Sin base jugable en Unity ni en Unreal: ahí parte de la base común y de esta guía.

## Qué lo hace divertido
Sentir la velocidad y ganar por poco. Los rivales están siempre a la vista, y un turbo bien usado cambia el puesto.

## Cámara y controles
- Cámara detrás del corredor, que se abre un poco al ir más rápido.
- Girar con A y D, flechas o palanca. Turbo con E o espacio. Se acelera solo: una cosa menos que aprender.

## Circuito principal
Elegir por dónde pasar, tomar los impulsos, esquivar las rocas y guardar el turbo para adelantar.

## Primera sala jugable
Un camino de 1200 metros con curvas suaves, tres rivales, seis impulsos y doce rocas. Dura unos 40 segundos. Se gana al llegar primero.

## Sistemas que hacen falta
- En el navegador ya están: camino a partir de puntos, girar, turbo, impulsos, rocas, pasto que frena, rivales, orden y cuenta 3-2-1.
- En Unity o Unreal hay que construirlos. El camino se guarda como una línea, y cada corredor como metros recorridos y metros al costado.
- El orden se calcula en un solo lugar. El puesto grande, la lista y el resultado lo leen de ahí.

## Datos que se ajustan
- En `src/game/data.json`: puntos del camino (`line`), ancho, meta, velocidad de cada uno, turbo, impulsos y rocas.
- Jugador 27 m/s; rivales entre 25 y 27. Cerca del final se ayudan poco: 3 m/s como máximo.

## Qué tiene que demostrar el bot
- `win`: llega primero esquivando rocas y usando el turbo.
- `lose`: sin tocar los controles llega, pero último.
- En cada cuadro, el puesto y la lista dicen lo mismo.

## Comprobaciones que más importan
`jugabilidad/dificultad`, `jugabilidad/controles`, `jugabilidad/respuesta`, `interfaz/lectura`, `rendimiento/fluidez`, `animaciones/pies`.

## Ideas para después
- Elegir corredor, cada uno con algo propio.
- Rampas y atajos.
- Otro camino, o varias vueltas.

## Qué no entra en esta versión
- Carreras en línea.
- Choques con daño y física de autos realista.
- Autos o marcas que ya existen.
