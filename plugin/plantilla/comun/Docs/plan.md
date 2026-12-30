# Plan

Cada criterio se marca con una prueba: una imagen, un número o el resultado de una orden. Sin prueba, sigue pendiente.

## Primera sala

| Criterio | Cómo se comprueba | Prueba | Estado |
| --- | --- | --- | --- |
| El bot gana la sala | `Tools/unity.ps1 -Action level` | | pendiente |
| Se ve lo que se pidió | captura del bot | | pendiente |
| La persona jugó y le gusta | su respuesta | | pendiente |

## Nivel 5

| Criterio | Cómo se comprueba | Prueba | Estado |
| --- | --- | --- | --- |
| Las pruebas automáticas pasan | `Tools/unity.ps1 -Action test` | | pendiente |
| El bot puede perder | `Tools/unity.ps1 -Action autopilot -Bot lose` | | pendiente |
| El juego va fluido (60 imágenes por segundo) | `-Action autopilot -Measure` | | pendiente |
| La revisión de calidad está hecha | `Docs/revision.md` | | pendiente |

## Tamaño y duración

Una zona nueva no debe ser más chica ni más corta que la anterior, salvo que la persona lo decida.

| Zona | Tamaño en metros (ancho x fondo) | Segundos del bot | Fecha |
| --- | --- | --- | --- |
