# LibFury

[English](README.md) | **Deutsch** | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Website:** Anleitungen, Videos und Neuigkeiten. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (Englisch)

*Maschinelle Übersetzung des englischen README. Bei Abweichungen gilt das englische Original.*

Der Code dieser Bibliothek wurde mit Hilfe eines KI-Programmierassistenten (Claude von Anthropic) nach meinen Entwürfen und Anweisungen geschrieben. Ich teste jede Version im Spiel in meinen eigenen Gilden und mit meinen eigenen Charakteren, bevor sie erscheint, und ich pflege sie. Bitte melde jedes Problem in den Kommentaren.

Die gemeinsame Bibliothek von Furys Addons. Sie enthält einmal, was alle gemeinsam haben: den Fury-Night-Look (Farben, Schriften, Fensterkopf, Reiter, Seite „Hier starten“, Knöpfe, Textfelder, Tooltips, Einstellungsboxen und das Einstellungsfenster), Zahlen, Daten und Uhrzeiten, Chatzeilen, Bestätigungsfenster, „More from Fury“ und den Platz jedes Addons in Fury's Command Center.

Aktuelle Version: siehe [README.md](README.md).

Download: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), oder in Minion nach **LibFury** suchen.

Man benutzt sie nicht allein. Installiere sie, weil ein Fury-Addon sie braucht: In Minion nach LibFury suchen. Allein zeigt sie nichts auf deinem Bildschirm, bis du den Tarnmodus einschaltest.

## Tarnmodus

Ein Schalter für Kurse, Streams und Bildschirmfreigabe. Solange er an ist, schreibt jedes Fury-Addon die Accounts und Charaktere auf deiner Liste als „Hidden“ (oder lässt sie aus Listen weg) und Goldbeträge als •••. Ein Abzeichen „Stealth on“ oben am Bildschirm zeigt es dir immer an; zieh es, um es zu verschieben. Er startet ausgeschaltet.

- Schalter: eine Taste unter Steuerung > Tastenbelegung > Fury's Addons, `/furystealth`, `/fury stealth` oder Einstellungen von Fury's Command Center > Tarnmodus.
- Deine Liste und der Schalter werden nur auf deinem PC gespeichert, in `SavedVariables/LibFury.lua`.
- Er gilt nur für Furys Addons. Die Fenster des Spiels und andere Addons zeigen weiterhin, was sie zeigen.

Bis Dezember 2026 trug jedes Fury-Addon seine eigene Kopie dieses Codes. Eine Bibliothek heißt: Eine Korrektur erreicht alle Fury-Addons auf einmal.

## Selbsttest

Tippe `/fcheck` (oder `/furycheck`) in den Chat, um das ganze Set zu prüfen. Es listet LibFury und jedes deiner Fury-Addons mit Version auf und sagt, welche ausgeschaltet sind, welche nicht geladen wurden und was ihnen fehlt: eine Bibliothek, die nicht installiert, ausgeschaltet oder zu alt ist.

## Für Addon-Autoren

Jedes Addon fordert beim Laden einmal seinen eigenen Satz Hilfsfunktionen an:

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

Die Fenstertextur ist Worn.dds im selben Ordner wie das Symbol. Jeder Aufruf bekommt seinen eigenen Satz, nach dem Addon benannt, damit sich Addons nie in die Quere kommen. Manifestzeile: `## DependsOn: LibFury>=101`.

Tarnmodus für dein Addon: `MyAddon.Theme.Stealth()` sagt, ob er an ist, `Theme.Secret(text)` gibt ••• statt eines Goldbetrags, `Theme.Scrub(text)` schreibt versteckte Namen als „Hidden“, und `Theme.OnStealth(fn)` ruft dich auf, wenn sich der Schalter ändert. Füge `private = true` zur Tabelle oben hinzu für ein Addon, das im Tarnmodus geschlossen und still bleiben soll.

Lizenz: PolyForm Noncommercial 1.0.0.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
