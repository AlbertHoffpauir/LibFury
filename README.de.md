# LibFury

[English](README.md) | **Deutsch** | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Website:** Anleitungen, Videos und Neuigkeiten. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (Englisch)

*Maschinelle Übersetzung des englischen README. Bei Abweichungen gilt das englische Original.*

Der Code dieser Bibliothek wurde mit Hilfe eines KI-Programmierassistenten (Claude von Anthropic) nach meinen Entwürfen und Anweisungen geschrieben. Ich teste jede Version im Spiel in meinen eigenen Gilden und mit meinen eigenen Charakteren, bevor sie erscheint, und ich pflege sie. Bitte melde jedes Problem in den Kommentaren.

Die gemeinsame Bibliothek der Fury-Addons. Sie enthält einmal, was alle gemeinsam haben:

- **Das Aussehen:** die Farben und Schriften von Fury Night, Fensterkopf, Reiter, Knöpfe, Textfelder, Hinweise beim Überfahren, und die Wahl zwischen Furys Thema und dem ESO-Thema.
- **Einstellungen und Anleitungen:** das Einstellungsfenster mit seinem Suchfeld, die Einstellungskästen und die Anleitung Hier starten, die jedes Fury-Addon beim ersten Mal öffnet.
- **Kämpfe:** was Tank, Healer und DPS Toolset teilen: das Battle HUD mit seinen Boxen, die Rotationsleiste, die Tests mit ihrer Qualifikationskarte und ein Leser für die Kampfereignisse des Spiels.
- **Ausrüstungssets an der Bank:** eine Liste von Ausrüstungssets, Tragesets und Gruppen für Fury's Quality of Life und Fury's Armory Toolset.
- **Auto-Einladung:** Einladen per Code, eine Einstellung für Fury's Quality of Life und Fury's Guild Toolset.
- **Tarnmodus:** ein Schalter, der Namen und Gold in jedem Fury-Addon verbirgt.
- **Kleinigkeiten:** Zahlen, Daten und Zeiten, Chatzeilen, Bestätigungs-Pop-ups, „Mehr von Fury“ und der Platz jedes Addons im Fury's Command Center.

Download: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), oder suche in Minion nach **LibFury**.

Man benutzt sie nicht allein. Installiere sie, weil ein Fury-Addon sie braucht: Suche in Minion nach LibFury. Für sich allein fügt sie deinem Bildschirm nichts hinzu, bis du den Tarnmodus einschaltest.

**Benötigt:** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 oder neuer), eine Bibliothek von votan, Sharlikran und Dack. Sie verteilt Hintergrundarbeit über Frames, pro Frame so viel, wie dein Computer Zeit hat. Suche in Minion nach LibAsync. Ohne sie laden LibFury und alle Fury-Addons nicht.

## Tarnmodus

Ein Schalter für Kurse, Streams und Bildschirmfreigabe. Solange er an ist, schreibt jedes Fury-Addon die Accounts und Charaktere auf deiner Liste als „Hidden“ (oder lässt sie aus Listen weg) und Goldbeträge als •••. Ein Abzeichen „Stealth on“ oben am Bildschirm zeigt es dir immer an; zieh es, um es zu verschieben. Er startet ausgeschaltet.

- Schalter: eine Taste unter Steuerung > Tastenbelegung > Fury's Addons, `/fstealth` (oder `/furystealth`), `/fury stealth`, oder Einstellungen von Fury's Command Center > Tarnmodus.
- Deine Liste und der Schalter werden nur auf deinem PC gespeichert, in `SavedVariables/LibFury.lua`.
- Er gilt nur für Furys Addons. Die Fenster des Spiels und andere Addons zeigen weiter, was sie zeigen.

## Ausrüstungssets an der Bank

Fury's Quality of Life und Fury's Armory Toolset teilen eine Liste von Ausrüstungssets, Tragesets und Gruppen, die hier einmal pro PC liegt. Ein kleines Fenster neben der Bank oder einer Lagertruhe lässt dich ein Set Tragen, ein Set oder Trageset in deine Tasche Herausnehmen oder wieder Einlagern. Rechtsklicke ein Teil in Tasche oder Bank, um es einem Set hinzuzufügen (braucht [LibCustomMenu](https://www.esoui.com/downloads/info1146-LibCustomMenu.html)). Die Ausrüstungstasten 1 bis 5 liegen unter Steuerung > Fury's Addons.

- Trageset: beliebig viele Teile in beliebigen Plätzen, für deine Tasche. Praktisch für ein Trainingsset, das du im Vorbeigehen wechselst.
- Gruppe: mehrere Ausrüstungssets, die zusammen getragen werden, oder „Nur tragen“, um sie zusammen herauszunehmen und einzulagern.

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

Shared fight reader (since 2026.12.21.01): `LibFury.Fight.On(owner, feed, fn)` and `LibFury.Fight.Off(owner, feed)` hand one game event to every Fury addon that wants it (feeds: fight, combat, slotUsed, death, bars, worn, playerHeal, playerHit, castBegin, playerEffect, groupEffect, ultimate, stamina, magicka, stunned, reticle, hitOnPlayer, playerDamage, petDamage; the list is in Fight.lua). The game event is registered only while someone is subscribed. `LibFury.Fight.Buffs(tag)` reads a unit's buffs once per 100 ms for all addons.

Lizenz: PolyForm Noncommercial 1.0.0.

Auto invite (2026.12.13.04): `LibFury.Invite` is invite by code, once for every addon that shows it. `Invite:AddHost({ name, active = fn, chat = fn(text, kind), open = fn })`, `Invite:Panel(MyAddon.Theme, parent, "MyAddonInvitePanel", { wide = true } or { buttons = true })`, `Invite:SetEventSource(fn)` for a pasted event's `{ title, size, minCP }`, `Invite:Tile(FurysCommandCenter, menuName)` for the Command Center tile, and `Invite:IsOn()`, `Invite:Toggle()`, `Invite:Code()`. Settings are saved in LibFury_Saved, once per PC.

Gear (2026.12.22.03): `LibFury.Gear` holds gear sets, carry kits and groups in LibFury_Saved.gear. `Gear:AddHost({ name, T, active = fn, chat = fn(text), wear = fn(kind, id), busy = fn, full = { text, tip, fn }, shows = { ... }, changed = fn })`, `Gear:HostChanged()`, `Gear.Store(seed)` (copies an older home of the list once), `Gear.TakeOut`, `Gear.StoreGear`, `Gear.Wear`, `Gear.Edit(kind, id)`, `Gear.SetOpt("side" | "bagSide" | "menu", on)`.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
