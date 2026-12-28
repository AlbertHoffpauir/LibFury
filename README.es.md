# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | **Español** | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Sitio web:** guías, vídeos y novedades. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (en inglés)

*Traducción automática del README en inglés. Si hay diferencias, vale el original en inglés.*

El código de esta biblioteca se escribió con la ayuda de un asistente de programación con IA (Claude de Anthropic), a partir de mis diseños e instrucciones. Pruebo cada versión en el juego en mis propios gremios y con mis propios personajes antes de publicarla, y la mantengo. Por favor, informa de cualquier problema en los comentarios.

La biblioteca compartida de los addons de Fury. Guarda una sola vez lo que todos tienen en común: el aspecto Fury Night (colores, fuentes, cabecera de ventana, pestañas, página «Empieza aquí», botones, cuadros de texto, descripciones emergentes, cajas de ajustes y la ventana de ajustes), números, fechas y horas, líneas de chat, ventanas de confirmación, «More from Fury» y el lugar de cada addon en Fury's Command Center.

Versión actual: ver [README.md](README.md).

Descarga: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), o en Minion busca **LibFury**.

No se usa sola. Instálala porque un addon de Fury la necesita: en Minion, busca LibFury. Sola no añade nada a tu pantalla hasta que activas el modo sigilo.

## Modo sigilo

Un interruptor para clases, streams y compartir pantalla. Mientras está activado, cada addon de Fury escribe las cuentas y personajes de tu lista como «Hidden» (o los quita de las listas) y las cantidades de oro como •••. Una insignia «Stealth on» cerca de la parte superior de la pantalla te lo recuerda siempre; arrástrala para moverla. Empieza desactivado.

- Interruptor: una tecla en Controles > Asignación de teclas > Fury's Addons, `/furystealth`, `/fury stealth`, o ajustes de Fury's Command Center > Modo sigilo.
- Tu lista y el interruptor se guardan solo en tu PC, en `SavedVariables/LibFury.lua`.
- Solo afecta a los addons de Fury. Las ventanas del juego y otros addons siguen mostrando lo que muestran.

Hasta diciembre de 2026, cada addon de Fury llevaba su propia copia de este código. Una sola biblioteca significa que una corrección llega a todos los addons de Fury a la vez.

## Autocomprobación

Escribe `/fcheck` (o `/furycheck`) en el chat para comprobar todo el conjunto. Lista LibFury y cada addon de Fury que tengas con su versión, y dice cuáles están desactivados, cuáles no se cargaron y qué les falta: una biblioteca que no está instalada, está desactivada o es demasiado antigua.

## Para autores de addons

Cada addon pide una vez su propio juego de herramientas mientras carga:

```lua
LibFury:New({
    addon    = MyAddon,                  -- helpers go to MyAddon.Theme
    chat     = "My Addon",               -- name before its chat lines
    menuName = "Fury's My Addon",        -- its name in Fury's Command Center
    icon     = "MyAddon/Art/Icon.dds",   -- its icon
    open     = function() end,           -- opens its window
    settings = function() end,           -- opens its settings
})
```

La textura de la ventana es Worn.dds, en la misma carpeta que el icono. Cada llamada recibe su propio juego, con el nombre de ese addon, para que los addons nunca se estorben. Línea del manifiesto: `## DependsOn: LibFury>=101`.

Modo sigilo para tu addon: `MyAddon.Theme.Stealth()` dice si está activado, `Theme.Secret(text)` da ••• en lugar de una cantidad de oro, `Theme.Scrub(text)` escribe los nombres ocultos como «Hidden», y `Theme.OnStealth(fn)` te llama cuando cambia el interruptor. Añade `private = true` a la tabla de arriba para un addon que deba quedarse cerrado y en silencio con el modo sigilo activado.

Licencia: PolyForm Noncommercial 1.0.0.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
