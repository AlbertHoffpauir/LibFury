# LibFury

[English](README.md) | [Deutsch](README.de.md) | **Français** | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Site web :** guides, vidéos et nouveautés. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (en anglais)

*Traduction automatique du README anglais. En cas de différence, l'original anglais fait foi.*

Le code de cette bibliothèque a été écrit avec l'aide d'un assistant de programmation IA (Claude d'Anthropic), à partir de mes conceptions et instructions. Je teste chaque version en jeu dans mes propres guildes et sur mes propres personnages avant sa sortie, et je la maintiens. Merci de signaler tout problème dans les commentaires.

La bibliothèque partagée des addons Fury. Elle contient, une seule fois, ce qu'ils ont tous en commun :

- **L'apparence :** les couleurs et polices de Fury Night, l'en-tête de fenêtre, les onglets, les boutons, les champs de texte, les infos-bulles, et le choix entre le thème de Fury et le thème d'ESO.
- **Réglages et guides :** la fenêtre de réglages avec son champ de recherche, les cases de réglages, et le guide Commencer ici que chaque addon Fury ouvre la première fois.
- **Combats :** ce que partagent Tank, Healer et DPS Toolset : le Battle HUD avec ses cadres, la barre de rotation, les tests avec leur carte de qualification, et un lecteur unique pour les événements de combat du jeu.
- **Ensembles à la banque :** une seule liste d'ensembles, de kits de transport et de groupes pour Fury's Quality of Life et Fury's Armory Toolset.
- **Invitation auto :** l'invitation par code, un seul réglage pour Fury's Quality of Life et Fury's Guild Toolset.
- **Mode furtif :** un interrupteur qui masque les noms et l'or dans chaque addon Fury.
- **Petites choses :** nombres, dates et heures, lignes de discussion, fenêtres de confirmation, « Plus de Fury » et la place de chaque addon dans Fury's Command Center.

Téléchargement : [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), ou dans Minion cherchez **LibFury**.

On ne l'utilise pas seule. Installez-la parce qu'un addon Fury en a besoin : dans Minion, cherchez LibFury. Seule, elle n'ajoute rien à votre écran tant que vous n'activez pas le Mode furtif.

**Nécessite :** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 ou plus récente), une bibliothèque de votan, Sharlikran et Dack. Elle répartit le travail de fond sur les images, autant par image que votre ordinateur a de temps. Dans Minion, cherchez LibAsync. Sans elle, LibFury et tous les addons Fury ne se chargent pas.

## Mode furtif

Un interrupteur pour les cours, les streams et le partage d'écran. Tant qu'il est activé, chaque addon de Fury écrit les comptes et personnages de votre liste comme « Hidden » (ou les retire des listes) et les montants d'or comme •••. Un badge « Stealth on » près du haut de l'écran vous le rappelle toujours ; faites-le glisser pour le déplacer. Il démarre désactivé.

- Interrupteur : une touche dans Commandes > Raccourcis clavier > Fury's Addons, `/fstealth` (ou `/furystealth`), `/fury stealth`, ou réglages de Fury's Command Center > Mode furtif.
- Votre liste et l'interrupteur sont enregistrés uniquement sur votre PC, dans `SavedVariables/LibFury.lua`.
- Il ne couvre que les addons de Fury. Les fenêtres du jeu et les autres addons montrent toujours ce qu'ils montrent.

## Ensembles à la banque

Fury's Quality of Life et Fury's Armory Toolset partagent une seule liste d'ensembles, de kits de transport et de groupes, gardée ici une fois par PC. Une petite fenêtre à côté de la banque ou d'un coffre de stockage vous laisse Porter un ensemble, Sortir un ensemble ou un kit dans votre sac, ou le Ranger. Faites un clic droit sur une pièce dans votre sac ou votre banque pour l'ajouter à un ensemble (nécessite [LibCustomMenu](https://www.esoui.com/downloads/info1146-LibCustomMenu.html)). Les touches d'équipement 1 à 5 sont dans Commandes > Fury's Addons.

- Kit de transport : n'importe quel nombre de pièces dans n'importe quels emplacements, pour votre sac. Pratique pour un kit d'entraînement que vous changez à la volée.
- Groupe : plusieurs ensembles portés ensemble, ou « Transport seulement » pour les sortir et les ranger ensemble.

Jusqu'en décembre 2026, chaque addon Fury portait sa propre copie de ce code. Une seule bibliothèque signifie qu'une correction atteint tous les addons Fury d'un coup.

## Autotest

Tapez `/fcheck` (ou `/furycheck`) dans le chat pour tester tout l'ensemble. La commande liste LibFury et chacun de vos addons Fury avec sa version, et indique lesquels sont désactivés, lesquels n'ont pas été chargés et ce qui leur manque : une bibliothèque non installée, désactivée ou trop ancienne.

## Pour les auteurs d'addons

Chaque addon demande une fois son propre jeu d'outils pendant son chargement :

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

La texture de fenêtre est Worn.dds, dans le même dossier que l'icône. Chaque appel reçoit son propre jeu, nommé d'après l'addon, pour que les addons ne se gênent jamais. Ligne de manifeste : `## DependsOn: LibFury>=101`.

Mode furtif pour votre addon : `MyAddon.Theme.Stealth()` dit s'il est activé, `Theme.Secret(text)` donne ••• à la place d'un montant d'or, `Theme.Scrub(text)` écrit les noms cachés comme « Hidden », et `Theme.OnStealth(fn)` vous appelle quand l'interrupteur change. Ajoutez `private = true` au tableau ci-dessus pour un addon qui doit rester fermé et silencieux en mode furtif.

Shared fight reader (since 2026.12.21.01): `LibFury.Fight.On(owner, feed, fn)` and `LibFury.Fight.Off(owner, feed)` hand one game event to every Fury addon that wants it (feeds: fight, combat, slotUsed, death, bars, worn, playerHeal, playerHit, castBegin, playerEffect, groupEffect, ultimate, stamina, magicka, stunned, reticle, hitOnPlayer, playerDamage, petDamage; the list is in Fight.lua). The game event is registered only while someone is subscribed. `LibFury.Fight.Buffs(tag)` reads a unit's buffs once per 100 ms for all addons.

Licence : PolyForm Noncommercial 1.0.0.

Auto invite (2026.12.13.04): `LibFury.Invite` is invite by code, once for every addon that shows it. `Invite:AddHost({ name, active = fn, chat = fn(text, kind), open = fn })`, `Invite:Panel(MyAddon.Theme, parent, "MyAddonInvitePanel", { wide = true } or { buttons = true })`, `Invite:SetEventSource(fn)` for a pasted event's `{ title, size, minCP }`, `Invite:Tile(FurysCommandCenter, menuName)` for the Command Center tile, and `Invite:IsOn()`, `Invite:Toggle()`, `Invite:Code()`. Settings are saved in LibFury_Saved, once per PC.

Gear (2026.12.22.03): `LibFury.Gear` holds gear sets, carry kits and groups in LibFury_Saved.gear. `Gear:AddHost({ name, T, active = fn, chat = fn(text), wear = fn(kind, id), busy = fn, full = { text, tip, fn }, shows = { ... }, changed = fn })`, `Gear:HostChanged()`, `Gear.Store(seed)` (copies an older home of the list once), `Gear.TakeOut`, `Gear.StoreGear`, `Gear.Wear`, `Gear.Edit(kind, id)`, `Gear.SetOpt("side" | "bagSide" | "menu", on)`.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
