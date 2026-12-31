---
name: modelos
description: Oficio del flujo de juegos. Crea y comprueba modelos 3D (silueta, proporciones, escala, apoyo, choque y cantidad de triángulos).
---

# Modelos

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
1. **Medidas primero.** Tamaño, lugar y giro de cada objeto salen de `Assets/Art/<zona>/layout.json`; las del personaje, de `Assets/Art/Characters/player.json`. Una puerta mide unos 2 m, una mesa 0.75 a 0.9 m, y el personaje de la plantilla 1.2 m.
2. **Silueta antes que detalle.** Cada objeto se reconoce por su contorno, visto desde la cámara del juego. Exagera la parte que lo define (el ala del sombrero, las púas, el asa) y quita lo que no se ve desde ahí.
3. **Dónde se cambia.** El personaje está en `build_character` de `Tools/blender/build.py`. Un objeto nuevo con más forma que una caja, un cilindro o una esfera se arma ahí con varias piezas de `solid` y `join`.
4. **Origen en el centro de la base**, mirando a +Z. `join` ya lo deja así: el objeto se apoya en el suelo y gira sobre su centro.
5. **Choque simple.** Unity usa una caja con el `size` de `layout.json`. Si el modelo sobresale mucho o deja un hueco por donde se debería pasar, cambia el `size` o divide el objeto en dos.
6. **Órdenes:** `python Tools/blender/run.py character`, `preview`, `sample` o `models`, con `--zone <zona>` y `--version v1`. `--only <mesh>` hace uno solo.

## Cómo comprobarlo
`models` y `character` escriben por cada modelo sus medidas en metros y sus triángulos: esa línea es la evidencia.

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `modelos/silueta` | Captura del juego | Cada objeto importante se reconoce sin leer su nombre y sin acercarse | Exagera su rasgo principal o separa su color del fondo |
| `modelos/proporciones` | Dibujo o diseño aprobado al lado, con `Tools/compare.py` | Cabeza, cuerpo y objetos guardan la relación aprobada | Cambia `player.json` o el `size` |
| `modelos/escala` | Medidas escritas al exportar | Difieren menos de 5 % del `size`, y el personaje de su `height` | Corrige las piezas en `build.py` |
| `modelos/apoyo` | Captura `start` y prueba `ThePlayerWalks` | Nada flota ni se hunde, y lo que gira lo hace sobre su centro | Revisa el origen y la altura de `position` |
| `modelos/choque` | `run.py check` y las dos partidas del bot | Se llega a todo, y nadie atraviesa ni choca con aire | Ajusta `size` o divide el objeto |
| `modelos/triangulos` | Triángulos escritos al exportar | Hasta 5 000 por objeto, 20 000 el personaje y 300 000 la sala entera (metas del curso) | Quita detalle que la cámara no ve |
