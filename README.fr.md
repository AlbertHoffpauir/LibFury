# LibFury

[English](README.md) | [Deutsch](README.de.md) | **Français** | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Site web :** guides, vidéos et nouveautés. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (en anglais)

*Traduction automatique du README anglais. En cas de différence, l'original anglais fait foi.*

Le code de cette bibliothèque a été écrit avec l'aide d'un assistant de programmation IA (Claude d'Anthropic), à partir de mes conceptions et instructions. Je teste chaque version en jeu dans mes propres guildes et sur mes propres personnages avant sa sortie, et je la maintiens. Merci de signaler tout problème dans les commentaires.

La bibliothèque commune des addons de Fury. Elle contient une seule fois ce qu'ils ont tous en commun : le style Fury Night (couleurs, polices, en-tête de fenêtre, onglets, page « Commencer ici », boutons, zones de texte, infobulles, boîtes de paramètres et fenêtre de paramètres), nombres, dates et heures, lignes de discussion, fenêtres de confirmation, « More from Fury » et la place de chaque addon dans Fury's Command Center.

Version actuelle : voir [README.md](README.md).

Téléchargement : [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), ou dans Minion, cherchez **LibFury**.

On ne l'utilise pas seule. Installez-la parce qu'un addon de Fury en a besoin : dans Minion, cherchez LibFury. Seule, elle n'ajoute rien à l'écran tant que vous n'activez pas le mode furtif.

## Mode furtif

Un interrupteur pour les cours, les streams et le partage d'écran. Tant qu'il est activé, chaque addon de Fury écrit les comptes et personnages de votre liste comme « Hidden » (ou les retire des listes) et les montants d'or comme •••. Un badge « Stealth on » près du haut de l'écran vous le rappelle toujours ; faites-le glisser pour le déplacer. Il démarre désactivé.

- Interrupteur : une touche dans Commandes > Raccourcis > Fury's Addons, `/furystealth`, `/fury stealth`, ou paramètres de Fury's Command Center > Mode furtif.
- Votre liste et l'interrupteur sont enregistrés uniquement sur votre PC, dans `SavedVariables/LibFury.lua`.
- Il ne concerne que les addons de Fury. Les fenêtres du jeu et les autres addons affichent toujours ce qu'ils affichent.

Jusqu'en décembre 2026, chaque addon de Fury avait sa propre copie de ce code. Une seule bibliothèque signifie qu'une correction atteint tous les addons de Fury d'un coup.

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

Licence : PolyForm Noncommercial 1.0.0.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
