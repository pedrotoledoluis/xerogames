---
name: animaciones
description: Oficio del flujo de juegos. Hace y comprueba movimiento de personajes (quieto, caminar, atacar, recibir golpe y morir), con fotogramas seguidos.
---

# Animaciones

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
1. **Sin esqueleto, lo normal en la plantilla:** el personaje es una pieza y `BodyMotion` calcula altura, inclinación, balanceo y estiramiento. Ya existen quieto, caminar, recibir golpe y ganar. **Atacar y morir no existen todavía.** Agrégalos en `Scripts/Core/BodyMotion.cs` con su prueba, y sus números en `GameConfig`.
2. **Partes de un golpe:** aviso (0.2 a 0.4 s en un enemigo, para poder esquivar), golpe (0.05 a 0.1 s) y vuelta (0.2 a 0.4 s). El daño y el sonido ocurren en el golpe, no al pulsar el botón.
3. **Morir:** cae en 0.5 a 0.8 s y se queda quieto. El final aparece después, no encima.
4. **Pies:** los pasos por segundo siguen a la velocidad real. Si cambias `playerSpeed`, ajusta `StepsPerSecond`.
5. **Esqueleto (mejora opcional):** solo si la persona quiere más detalle, porque multiplica el trabajo. Se arma en Blender, se exporta con `bake_anim=True` y reemplaza a `PlayerMotion`. La colisión no cambia.

## Cómo comprobarlo
Una imagen suelta no muestra movimiento. Pide doce capturas seguidas, separadas por 1/12 de segundo, desde el segundo de partida que quieras mirar:

`powershell -NoProfile -ExecutionPolicy Bypass -File Tools/unity.ps1 -Action autopilot -Bot win -Burst 2`

Quedan en `Docs/capturas/<zona>-win-frame-01.png` a `12`. Para ver un golpe usa `-Bot lose`. Mira todas, en orden. También sirve un video corto que grabe la persona, con `Tools/frames.py`.

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `animaciones/completas` | Fotogramas de cada una | Existen las que usa este juego: quieto, caminar, atacar, golpe y morir | Haz la que falta, o anota que este juego no la usa |
| `animaciones/pies` | Fotogramas de caminar | El pie apoyado no patina a simple vista | Iguala pasos y velocidad |
| `animaciones/transiciones` | Fotogramas del cambio | Ningún salto de postura entre dos fotogramas | Mezcla en 0.1 a 0.2 s |
| `animaciones/repeticion` | Fotogramas de un ciclo entero | El último enlaza con el primero | Iguala inicio y final |
| `animaciones/atraviesa` | Los mismos fotogramas | El cuerpo no se hunde en el suelo ni entra en muebles, y la ropa no se cruza | Baja los grados o aleja la pieza |
| `animaciones/momento-del-golpe` | Prueba automática del momento, y fotograma del contacto | Daño, sonido y contacto ocurren con menos de 0.1 s de diferencia | Mueve el daño al momento del contacto |
