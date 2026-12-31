---
name: luces
description: Oficio del flujo de juegos. Ilumina y comprueba una sala (exposición, sombras, reflejos, brillos, niebla o rayos de luz y zonas oscuras que se puedan leer).
---

# Luces

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Cómo hacerlo
1. **Orden:** luz ambiente (`ambient`), una luz principal que marque adónde ir y una de relleno, todas en `layout.json`. Una luz cálida y una fría dan profundidad sin costo.
2. **Oscuro no es negro.** El miedo se logra con contraste, no escondiendo el peligro. Cambia de a un número y compara dos capturas.
3. **Sombras:** cada luz `Point` con sombra dibuja la escena en seis direcciones. Pon sombra a una o dos por sala; las demás, sin sombra, en `BuildLights` de `Assets/Game/Editor/SceneBuilder.cs`.
4. **Brillo en los bordes (bloom) y tono:** la cámara de la plantilla no aplica efectos finales, y el perfil trae el bloom en 0. Para usarlos: agrega `Unity.RenderPipelines.Core.Runtime` y `Unity.RenderPipelines.Universal.Runtime` a `Game.Editor.asmdef`, activa `renderPostProcessing` en `GetUniversalAdditionalCameraData()` dentro de `BuildCamera`, y sube la intensidad del bloom de `Assets/Settings/DefaultVolumeProfile.asset` a 0.2 o 0.4. Tonos disponibles: Neutral, ACES y AgX. La exposición es fija: URP no la ajusta sola.
5. **Reflejos:** un `ReflectionProbe` fijo por sala es barato. URP 6.7 también trae reflejos de pantalla, que cuestan más: solo si hay agua o metal que se mire mucho.

### Niebla y rayos de luz
URP en Unity 6.7 **no trae luz volumétrica ni niebla por zonas**: la [tabla oficial](https://docs.unity.com/en-us/engine/6000.7/manual/render-pipelines/choose-a-render-pipeline/feature-comparison) solo marca niebla lineal, exponencial y exponencial cuadrada. Dilo a la persona si su referencia la usa. Alternativa barata, en este orden:
1. Niebla general: `RenderSettings.fog`, con `fogColor` parecido al fondo y densidad baja. Da distancia, pero no dibuja rayos.
2. Rayo fingido: un cono sin tapas, con un material `Universal Render Pipeline/Unlit` transparente y aditivo de 5 a 10 % de opacidad, bajo la lámpara o la ventana. No recibe sombras y se nota si la cámara entra en él.
3. Polvo: un sistema de partículas pequeño, de hasta 50, dentro del cono.

Un paquete de terceros es otra opción, pero hay que revisar licencia, precio y versión, y la persona decide.

## Cómo comprobarlo
Mide la captura `start` con `python Tools/measure.py image <captura>`. Los porcentajes son metas del curso: un cuadro muy oscuro a propósito puede salirse si la persona lo decide.

| Criterio | Evidencia | Pasa si | Si falla |
| --- | --- | --- | --- |
| `luces/exposicion` | Medida de la imagen | Casi negro menos de 25 % y quemado menos de 2 % | Sube `ambient` o baja `intensity` |
| `luces/sombras` | Captura y número de luces con sombra | Cada objeto tiene sombra pegada a su base, sin rayas ni parpadeo, y hay como máximo 2 luces `Point` con sombra | Cambia qué luz proyecta sombra |
| `luces/reflejos` | Captura de metal, agua o vidrio, si hay | Refleja la sala y no un cielo que no existe | Agrega un `ReflectionProbe` |
| `luces/brillos` | Captura de la salida, los premios y las lámparas | Lo que brilla llama la atención sin borrar su forma | Baja `glow` o la intensidad del bloom |
| `luces/niebla` | Captura con y sin ella | Suma ambiente y se siguen viendo personaje, peligro y salida | Baja la densidad o la opacidad |
| `luces/zonas-oscuras` | Medida con `--area` alrededor del peligro, un objeto y la salida | En los tres lugares el brillo medio pasa de 25 y se distinguen del fondo | Agrega una luz pequeña o aclara el borde |
