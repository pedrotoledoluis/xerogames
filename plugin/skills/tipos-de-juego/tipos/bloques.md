# Mundo de bloques

**Estado:** sin base jugable. Parte de la base común y de esta guía.

## Qué lo hace divertido
Cambiar el mundo con las manos: cavar, juntar y levantar algo propio.

## Cámara y controles
- Primera persona, o cámara detrás del personaje. Es distinta de la base común, así que se construye primero.
- Moverse, mirar con el ratón, saltar, cavar con la acción y colocar con la segunda. Una fila de bloques para elegir.

## Circuito principal
Cavar, guardar bloques, elegir uno, construir y llegar a un lugar que antes no se alcanzaba.

## Primera sala jugable
Una isla de 24 por 24 bloques y 12 de alto, con tres materiales. Hay que construir una escalera o un puente hasta una bandera. Se gana al tocarla y se pierde al caer de la isla tres veces.

## Sistemas que hacen falta
- Mundo guardado como cubos, con reglas y pruebas para quitar y poner.
- Malla por secciones de 8 por 8 que solo dibuja las caras visibles. Un objeto de Unity por cubo no sirve: la fluidez se cae.
- Rayo desde la cámara para saber qué bloque se mira, con un borde que lo marca.
- Fila de materiales con cantidades.
- Guardar los cambios del mundo.

## Datos que se ajustan
- Tamaño del bloque 1 m y de la isla.
- Segundos para cavar cada material: tierra 0.4, madera 0.8, piedra 1.2.
- Alcance 4 m y altura del salto 1.1 m.
- Colores y textura de cada material.

## Qué tiene que demostrar el bot
- `win`: junta bloques, coloca los necesarios y llega a la bandera.
- `lose`: cae tres veces.
- Pruebas: no se coloca un bloque donde está el personaje, quitar y poner deja el mundo igual, y cambiar un bloque rehace una sección y no todas.

## Comprobaciones que más importan
`rendimiento/fluidez`, `rendimiento/tirones` al cavar, `texturas/resolucion`, `texturas/repeticion`, `modelos/escala`, `jugabilidad/controles`. **Aspecto parejo:** todos los bloques comparten tamaño, píxeles por metro, brillo y paleta.

## Ideas para después
- Agua sencilla.
- Cuevas y una noche con peligro.
- Recetas para crear herramientas.

## Qué no entra en esta versión
- Mundo sin fin.
- Líquidos que fluyen, circuitos o electricidad.
- Copiar texturas, criaturas o sonidos de un juego conocido.
