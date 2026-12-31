# Unreal Engine 5 y Tripo: avanzado, en prueba

**Este camino no se ejecutó todavía.** Sale de la documentación oficial de Epic y de Tripo. Díselo a la persona una vez, al elegirlo: "Es el camino avanzado y está en prueba: puede fallar o tardar mucho más". Nunca digas que algo funciona sin haberlo visto en esta PC. Manda sobre lo que las skills dicen de Unity.

## Antes de instalar
1. La revisión de programas con `-Tech unreal` mira memoria, tarjeta gráfica, disco y si Unreal está. Epic [recomienda](https://dev.epicgames.com/documentation/en-us/unreal-engine/hardware-and-software-specifications-for-unreal-engine) 32 GB de memoria y 8 GB en la tarjeta gráfica. No publica un número para el disco: la ventana de instalación lo muestra. El curso pide 100 GB libres como margen.
2. Si algo no llega, dilo claro y recomienda Unity: "Tu PC no llega a lo que Unreal pide. Te recomiendo Unity". Sigue con Unreal solo si la persona insiste.
3. La persona instala el [Epic Games Launcher y Unreal](https://dev.epicgames.com/documentation/en-us/unreal-engine/install-unreal-engine), entra con su cuenta y acepta la [licencia](https://www.unrealengine.com/license). Que quite las plataformas que no use para ocupar menos.
4. Visual Studio hace falta solo para escribir C++. Empieza con Blueprints, sin C++.

## Etapas
| Etapa | En Unreal |
| --- | --- |
| 1. Preparar | Lo anterior. El juego se crea con `-Tech unreal`, y el proyecto va en `Unreal/` |
| 3. Primera sala | La persona crea en Unreal un proyecto **Third Person**, Blueprint, dentro de `Unreal/`. Con esa base ya se camina. Arma terreno y edificios con cajas simples, una acción y un final |
| 4. Diseño | Primero la forma de todo con cajas; el detalle, después. Una captura del editor se aprueba con un sí |
| 5. Ampliar | Un sistema por vez, guardando cada uno |
| 6. Publicar | Empaquetar para Windows |

No hay jugador automático ni prueba sin ventanas ya hecha. Comprueba lo que puedas con las órdenes de abajo; lo demás lo prueba la persona, y se anota como "sin comprobar".

## Órdenes oficiales
`UE` es la carpeta de Unreal que mostró la revisión. No las ejecutes con el editor abierto en el mismo proyecto.
- **Script de Python sin ventana** ([guía](https://dev.epicgames.com/documentation/unreal-engine/scripting-the-unreal-editor-using-python)): `& "UE\Engine\Binaries\Win64\UnrealEditor-Cmd.exe" "<juego>\Unreal\<Proyecto>.uproject" -run=pythonscript -script="<archivo.py>"`. Sirve para importar modelos y colocar objetos.
- **Empaquetar** ([guía](https://dev.epicgames.com/documentation/unreal-engine/build-operations-cooking-packaging-deploying-and-running-projects-in-unreal-engine)): `& "UE\Engine\Build\BatchFiles\RunUAT.bat" BuildCookRun -project="<ruta .uproject>" -platform=Win64 -configuration=Shipping -build -cook -stage -pak -archive -archivedirectory="<juego>\Builds"`. Mira qué necesita antes de prometer un tiempo.

## Tripo (opcional)
Convierte una imagen o un texto en un modelo 3D. Sin Tripo, los modelos se hacen en Blender o con las piezas de Unreal.
- **Camino normal:** la persona crea su cuenta en [Tripo](https://www.tripo3d.ai), hace el modelo, lo exporta como FBX o GLB y lo deja en `Modelos/`. Desde ahí lo importas.
- **Claves:** nunca pidas una clave en el chat ni la escribas en el juego. Si hace falta, la persona la pone en su propia herramienta.
- **Créditos:** antes de cada modelo pagado, di cuánto cuesta y espera el sí.
- **Conexión automática:** la [oficial](https://github.com/VAST-AI-Research/tripo-mcp) está en fase alfa y pasa por Blender. No la instales por tu cuenta.
- **Antes de publicar o vender:** las páginas de Tripo no coinciden sobre los modelos del plan gratis. La de [precios](https://www.tripo3d.ai/product-doc/studio/getting-started/pricing-credits) dice que no son para uso comercial; el [centro legal](https://studio.tripo3d.ai/sitehost-legal/legal-center/) dice que son públicos y que cualquiera los puede usar, también para vender. Díselo así, y recomienda modelos de un plan de pago o propios. Anota en `Docs/creditos.md` el plan y la fecha de cada modelo.
- No subas imágenes con personajes o marcas de otros.

## Oficios
| Skill | En Unreal |
| --- | --- |
| `modelos` | Escala en centímetros. Baja los triángulos de lo que se repite. Revisa escala, origen y choque de cada modelo importado |
| `texturas` y `luces` | Lumen y Nanite piden una tarjeta reciente: mira la tabla de requisitos de Epic. Si va lento, son lo primero que se apaga |
| `animaciones` | La velocidad de caminar, trotar y correr sale de la animación: metros por paso multiplicados por pasos por segundo. Si no coinciden, los pies patinan |
| `jugabilidad` | Un acompañante camina a tu ritmo y acelera cuando queda atrás, en vez de aparecer de golpe |
| `sonido`, `interfaz`, `historia` | La misma idea, con las herramientas de Unreal |
| `rendimiento` | `stat fps` y `stat unit` en la consola del juego. Meta: 60 o más |
