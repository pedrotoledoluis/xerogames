---
name: rendimiento
description: Oficio del flujo de juegos. Mide y mejora la fluidez, la memoria, el tiempo de carga y el tamaño del juego.
---

# Rendimiento

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
Mide antes de cambiar, cambia una sola cosa y vuelve a medir. Sin un número antes y otro después, no es una mejora.

Qué suele costar más, en orden:
1. Luces `Point` con sombra: deja una o dos por sala (skill `luces`).
2. Efectos de pantalla completa y resolución: baja `m_RenderScale` en `Assets/Settings/PC_RPAsset.asset` de 1 a 0.85.
3. Muchos objetos con materiales distintos: repite `color` y `texture`, que así comparten material.
4. Triángulos que la cámara no ve (skill `modelos`).
5. Trabajo de código en cada cuadro: buscar objetos o crear listas dentro de `Step`.
6. Tamaño y carga: texturas y música más grandes de lo que se nota.

## Cómo comprobarlo
`Tools/unity.ps1 -Action autopilot -Bot win` juega dos veces. **Vale el informe que termina en `pantalla`**: no saca capturas y usa la resolución real. Cierra antes lo que use la tarjeta gráfica. La orden escribe también la memoria máxima. Anota el modelo de la PC: el número no sirve para otra.

| Criterio | Evidencia | Pasa si (metas del curso) | Si falla |
| --- | --- | --- | --- |
| `rendimiento/fluidez` | `averageFps` y `screenWidth` por `screenHeight` | 60 o más a la resolución de la pantalla | Sigue la lista, de arriba abajo |
| `rendimiento/tirones` | `slowestFrameMs` | Menos de 50 | Busca qué se crea o carga en ese momento |
| `rendimiento/memoria` | Línea "Memoria máxima" | Menos de 2 000 MB | Reduce texturas y sonidos |
| `rendimiento/carga` | `loadSeconds` | Menos de 15 | Reduce la primera escena |
| `rendimiento/tamano` | Tamaño de `Builds/Windows`, sin las carpetas que no se publican | Menos de 500 MB | Mira en `Logs/build.log` qué archivos pesan más |

En una PC más débil que la de la persona, el resultado es "sin comprobar" hasta probarlo ahí. No prometas requisitos que no mediste.
