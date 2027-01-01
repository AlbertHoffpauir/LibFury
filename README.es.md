# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | **Español** | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Sitio web:** guías, vídeos y novedades. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (en inglés)

*Traducción automática del README en inglés. Si hay diferencias, vale el original en inglés.*

El código de esta biblioteca se escribió con la ayuda de un asistente de programación con IA (Claude de Anthropic), a partir de mis diseños e instrucciones. Pruebo cada versión en el juego en mis propios gremios y con mis propios personajes antes de publicarla, y la mantengo. Por favor, informa de cualquier problema en los comentarios.

La biblioteca compartida de los addons de Fury. Contiene, una sola vez, lo que todos tienen en común:

- **El aspecto:** los colores y fuentes de Fury Night, el encabezado de ventana, pestañas, botones, cuadros de texto, ayudas emergentes, y la elección entre el tema de Fury y el tema de ESO.
- **Ajustes y guías:** la ventana de ajustes con su cuadro de búsqueda, las casillas de ajustes, y la guía Empieza aquí que cada addon de Fury abre la primera vez.
- **Combates:** lo que comparten Tank, Healer y DPS Toolset: el Battle HUD con sus cuadros, la barra de rotación, los exámenes con su tarjeta de cualificación, y un solo lector para los eventos de combate del juego.
- **Conjuntos en el banco:** una sola lista de conjuntos, kits de transporte y grupos para Fury's Quality of Life y Fury's Armory Toolset.
- **Invitación automática:** invitar por código, un solo ajuste para Fury's Quality of Life y Fury's Guild Toolset.
- **Modo sigilo:** un interruptor que oculta nombres y oro en cada addon de Fury.
- **Cosas pequeñas:** números, fechas y horas, líneas de chat, ventanas de confirmación, «Más de Fury» y el sitio de cada addon en Fury's Command Center.

Descarga: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), o en Minion busca **LibFury**.

No se usa por sí sola. Instálala porque un addon de Fury la necesita: en Minion, busca LibFury. Por sí sola no añade nada a tu pantalla hasta que activas el Modo sigilo.

**Requiere:** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 o posterior), una biblioteca de votan, Sharlikran y Dack. Reparte el trabajo de fondo entre fotogramas, tanto en cada fotograma como tiempo tenga tu ordenador. En Minion, busca LibAsync. Sin ella, LibFury y todos los addons de Fury no se cargan.

## Modo sigilo

Un interruptor para clases, streams y compartir pantalla. Mientras está activado, cada addon de Fury escribe las cuentas y personajes de tu lista como «Hidden» (o los quita de las listas) y las cantidades de oro como •••. Una insignia «Stealth on» cerca de la parte superior de la pantalla te lo recuerda siempre; arrástrala para moverla. Empieza desactivado.

- Interruptor: una tecla en Controles > Asignación de teclas > Fury's Addons, `/fstealth` (o `/furystealth`), `/fury stealth`, o ajustes de Fury's Command Center > Modo sigilo.
- Tu lista y el interruptor se guardan solo en tu PC, en `SavedVariables/LibFury.lua`.
- Solo cubre los addons de Fury. Las ventanas del juego y los demás addons siguen mostrando lo que muestran.

## Conjuntos en el banco

Fury's Quality of Life y Fury's Armory Toolset comparten una sola lista de conjuntos, kits de transporte y grupos, guardada aquí una vez por PC. Una pequeña ventana junto al banco o un cofre de almacenamiento te deja Llevar un conjunto, Sacar un conjunto o un kit a tu bolsa, o Guardarlo de nuevo. Haz clic derecho en una pieza de tu bolsa o banco para añadirla a un conjunto (necesita [LibCustomMenu](https://www.esoui.com/downloads/info1146-LibCustomMenu.html)). Las teclas de equipo 1 a 5 están en Controles > Fury's Addons.

- Kit de transporte: cualquier número de piezas en cualquier hueco, para tu bolsa. Útil para un kit de entrenamiento que cambias sobre la marcha.
- Grupo: varios conjuntos puestos juntos, o «Solo transporte» para sacarlos y guardarlos juntos.

Hasta diciembre de 2026 cada addon de Fury llevaba su propia copia de este código. Una sola biblioteca significa que un arreglo llega a todos los addons de Fury a la vez.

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

Shared fight reader (since 2026.12.21.01): `LibFury.Fight.On(owner, feed, fn)` and `LibFury.Fight.Off(owner, feed)` hand one game event to every Fury addon that wants it (feeds: fight, combat, slotUsed, death, bars, worn, playerHeal, playerHit, castBegin, playerEffect, groupEffect, ultimate, stamina, magicka, stunned, reticle, hitOnPlayer, playerDamage, petDamage; the list is in Fight.lua). The game event is registered only while someone is subscribed. `LibFury.Fight.Buffs(tag)` reads a unit's buffs once per 100 ms for all addons.

Licencia: PolyForm Noncommercial 1.0.0.

Auto invite (2026.12.13.04): `LibFury.Invite` is invite by code, once for every addon that shows it. `Invite:AddHost({ name, active = fn, chat = fn(text, kind), open = fn })`, `Invite:Panel(MyAddon.Theme, parent, "MyAddonInvitePanel", { wide = true } or { buttons = true })`, `Invite:SetEventSource(fn)` for a pasted event's `{ title, size, minCP }`, `Invite:Tile(FurysCommandCenter, menuName)` for the Command Center tile, and `Invite:IsOn()`, `Invite:Toggle()`, `Invite:Code()`. Settings are saved in LibFury_Saved, once per PC.

Gear (2026.12.22.03): `LibFury.Gear` holds gear sets, carry kits and groups in LibFury_Saved.gear. `Gear:AddHost({ name, T, active = fn, chat = fn(text), wear = fn(kind, id), busy = fn, full = { text, tip, fn }, shows = { ... }, changed = fn })`, `Gear:HostChanged()`, `Gear.Store(seed)` (copies an older home of the list once), `Gear.TakeOut`, `Gear.StoreGear`, `Gear.Wear`, `Gear.Edit(kind, id)`, `Gear.SetOpt("side" | "bagSide" | "menu", on)`.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
