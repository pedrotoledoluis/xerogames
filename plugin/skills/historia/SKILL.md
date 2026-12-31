---
name: historia
description: Oficio del flujo de juegos. Convierte el cuento de la persona en trama, diálogos y textos de misión, y comprueba voz, coherencia y tiempo de lectura sin cambiar su historia.
---

# Historia

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

La historia es de la persona. No cambies nombres, motivos, hechos ni final sin preguntarle. Lo que haga falta para que funcione como juego se propone aparte, con el motivo.

## Cómo hacerlo
1. **Ordenar un dictado.** Escribe `Docs/idea/cuento-ordenado.md`: los hechos en orden, sin repeticiones y con "(supuesto)" donde algo no quedó claro. El original sigue intacto en `cuento.md`.
2. **Trama de juego.** Tres preguntas: qué quiere el personaje, qué se lo impide y qué cambia al final. Cada sala muestra un paso de esa trama con algo que se ve o se hace, no solo con texto.
3. **Una escena primero.** Un cuento entero no cabe en una sala. Elige la escena que muestre mejor cómo se juega; las otras quedan como "después".
4. **Voz.** Anota en `Docs/idea/cuento-ordenado.md` una línea por personaje: cómo habla y qué nunca diría. Si la persona ya le dio una frase, úsala tal cual.
5. **Textos de misión.** Verbo y objeto: "Junta las tres llaves". El motivo va antes, en una frase.
6. **En pantalla.** Todos van en `Assets/Game/Text`, con la misma clave en cada idioma. Un cartel, hasta dos líneas; un diálogo, de a una frase. Quien juega puede avanzar o saltar.
7. **Traducción.** Traduce el sentido y la voz, no palabra por palabra.

## Cómo comprobarlo

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `historia/fiel` | Tabla: parte del cuento y dónde aparece | Nombres, hechos y final coinciden con `cuento.md`, y lo agregado figura como propuesta aceptada | Vuelve al original o pregunta |
| `historia/trama` | Una frase por sala | Cada sala responde qué quiere, qué lo impide y qué cambia | Quita la sala o dale un motivo |
| `historia/voz` | Lista de frases por personaje | Se sabe quién habla sin leer el nombre | Reescribe con su línea de voz |
| `historia/mision` | Textos de misión, y la respuesta a "¿Qué creíste que había que hacer?" | La persona lo explica bien sin ayuda | Cambia el texto o la señal |
| `historia/tiempo` | Palabras divididas por segundos en pantalla | Como máximo 3 palabras por segundo, o quien juega avanza cuando quiere | Acorta el texto o déjalo más tiempo |
| `historia/idiomas` | Prueba `EveryLanguageHasTheSameKeys` | Pasa, y ningún texto se sale de su lugar | Completa la clave o acorta |
