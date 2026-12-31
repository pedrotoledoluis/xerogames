---
name: publicar
description: Etapa 6 del flujo de juegos, el nivel 5. Hace la revisión completa de calidad y rendimiento, prepara la versión final, la página y los créditos, y deja que la persona publique.
---

# Etapa 6: Publicar (nivel 5)

**Tecnología:** si `Docs/estado.md` dice navegador o Unreal, lee antes `${CLAUDE_PLUGIN_ROOT}/tecnologias/navegador.md` o `unreal.md`: manda sobre lo que aquí es de Unity. Si no dice nada, es Unity.

## Terminado
1. Usa la skill `revisar` para el juego completo. Es la única revisión completa del flujo.
2. **Créditos:** todo lo que hay en `Assets` figura en `Docs/creditos.md`, como pide `sonido/licencias`. Lo que no se pueda aclarar, se reemplaza.
3. `powershell -NoProfile -ExecutionPolicy Bypass -File Tools/unity.ps1 -Action level`. Esa versión para jugar no lleva el bot.
4. Di solo: "Ya puedes probarlo. ¿Qué te parece el juego?".

## Publicar, solo si la persona quiere
1. Comprime `Builds/Windows` en `Builds/<juego>-windows.zip`, sin las carpetas que terminan en `DoNotShip` o `BackUpThisFolder_ButDontShipItWithYourGame`.
2. Escribe `Docs/pagina.md`: título, una frase, descripción corta, controles, idiomas, requisitos, créditos y tres a cinco capturas reales. No prometas lo que el juego no tiene. Si la tienda pregunta por el uso de IA, la respuesta es verdadera. Si simula apuestas, lee "Reglas de tiendas y edad" en la guía `casino`.
3. Muestra la página y pregunta si está bien.
4. Abre la página de la tienda. La persona inicia sesión, acepta los términos, pone el precio, sube el archivo y pulsa publicar. Recomienda dejarla primero en privado.
5. Anota la dirección en `Docs/estado.md`.
