---
name: jugabilidad
description: Oficio del flujo de juegos. Diseña y comprueba si se entiende el objetivo, la dificultad, los controles, la respuesta del juego y que se pueda ganar y perder.
---

# Jugabilidad

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
1. **Una regla por vez.** Escribe la regla y su prueba en `Scripts/Core/<Tipo>`, conéctala en el modo y pon sus números en `Config`. Las reglas no leen el teclado ni dibujan: así se prueban solas.
2. **Objetivo a la vista.** En los primeros diez segundos se ve qué juntar, vencer o alcanzar, y adónde ir.
3. **Enseñar sin manual.** La primera vez que aparece algo nuevo, el error cuesta poco. Después se combina con lo anterior.
4. **Respuesta.** Cada acción cambia algo en menos de 0.1 s: movimiento, sonido o luz. Si algo no se puede hacer, también se avisa.
5. **Dificultad en números.** Cambia de a uno (velocidad, vida, distancia, tiempo) y anota antes y después. Sube un poco por zona, no todo junto.
6. **Perder enseña.** Se entiende por qué se perdió y se vuelve a jugar en menos de 5 segundos.
7. **Comodidad.** Personaje de 3 a 5 m/s en una sala. Un toque corto mueve poco y soltar detiene.

## Cómo comprobarlo
Pide a la persona que juegue sin explicarle el objetivo, y mírala o pregúntale después.

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `jugabilidad/objetivo` | Respuesta a "¿Qué creíste que había que hacer?" | Coincide con el objetivo real | Corrige primero la señal y después el texto |
| `jugabilidad/ganar` | Informe del bot `win` | `reached` es `true`, sin errores | Revisa reglas, distancias y camino |
| `jugabilidad/perder` | Informe del bot `lose` | `reached` es `true`. Si el tipo no tiene derrota, está decidido y anotado | Sube el riesgo o acorta la protección |
| `jugabilidad/dificultad` | Intentos de la persona y vida que quedó en `details` | Gana entre el primer intento y el quinto, y no sin riesgo | Cambia un número y repite |
| `jugabilidad/controles` | Respuesta de la persona, con teclado y con mando si tiene | Nadie pregunta con qué tecla ni choca por culpa del control | Ajusta velocidad y giro |
| `jugabilidad/respuesta` | Fotogramas seguidos (skill `animaciones`) y lista de sonidos | Cada acción se ve y se oye | Agrega lo que falta |
