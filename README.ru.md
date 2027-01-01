# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | **Русский** | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Сайт:** руководства, видео и новости. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (на английском)

*Машинный перевод английского README. При расхождениях действует английский оригинал.*

Код этой библиотеки написан с помощью ИИ-ассистента для программирования (Claude от Anthropic) по моим замыслам и указаниям. Я проверяю каждую версию в игре в своих гильдиях и на своих персонажах перед выпуском и сопровождаю её. Пожалуйста, сообщайте о любых проблемах в комментариях.

Общая библиотека аддонов Fury. В ней один раз лежит то, что у них всех общее:

- **Внешний вид:** цвета и шрифты Fury Night, заголовок окна, вкладки, кнопки, поля ввода, подсказки при наведении и выбор между темой Fury и темой ESO.
- **Настройки и гиды:** окно настроек с полем поиска, блоки настроек и гид «Начать здесь», который каждый аддон Fury открывает в первый раз.
- **Бои:** то, что общее у Tank, Healer и DPS Toolset: Battle HUD с его окнами, панель ротации, тесты с квалификационной карточкой и одно чтение боевых событий игры.
- **Комплекты в банке:** один список комплектов, наборов для сумки и групп для Fury's Quality of Life и Fury's Armory Toolset.
- **Автоприглашение:** приглашение по коду, одна настройка для Fury's Quality of Life и Fury's Guild Toolset.
- **Режим скрытности:** один переключатель, который скрывает имена и золото в каждом аддоне Fury.
- **Мелочи:** числа, даты и время, строки чата, окна подтверждения, «Ещё от Fury» и место каждого аддона в Fury's Command Center.

Загрузка: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html), или найдите **LibFury** в Minion.

Сама по себе она не используется. Установите её, потому что она нужна аддону Fury: найдите LibFury в Minion. Сама по себе она ничего не добавляет на экран, пока вы не включите режим скрытности.

**Требуется:** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 или новее), библиотека авторов votan, Sharlikran и Dack. Она распределяет фоновую работу по кадрам, в каждом кадре столько, на сколько у вашего компьютера есть время. Найдите LibAsync в Minion. Без неё LibFury и все аддоны Fury не загрузятся.

## Режим скрытности

Один переключатель для занятий, стримов и показа экрана. Пока он включён, каждый аддон Fury пишет учётные записи и персонажей из вашего списка как «Скрыто» (или убирает их из списков), а суммы золота как •••. Значок «Скрытность вкл.» у верхнего края экрана всегда напоминает об этом; перетащите его, чтобы передвинуть. Сначала он выключен.

- Переключатель: клавиша в «Управление > Назначение клавиш > Fury's Addons», `/fstealth` (или `/furystealth`), `/fury stealth` или настройки Fury's Command Center > Режим скрытности.
- Ваш список и переключатель хранятся только на вашем ПК, в `SavedVariables/LibFury.lua`.
- Он действует только на аддоны Fury. Окна самой игры и другие аддоны по-прежнему показывают то, что показывают.

## Комплекты в банке

Fury's Quality of Life и Fury's Armory Toolset пользуются одним списком комплектов, наборов для сумки и групп, который хранится здесь один раз на компьютер. Небольшое окно рядом с банком или сундуком для хранения позволяет надеть комплект, взять комплект или набор в сумку или убрать его обратно. Щёлкните правой кнопкой по предмету в сумке или банке, чтобы добавить его в комплект (нужна [LibCustomMenu](https://www.esoui.com/downloads/info1146-LibCustomMenu.html)). Клавиши снаряжения 1–5 находятся в «Управление > Fury's Addons».

- Набор для сумки: любое число предметов в любых ячейках, для вашей сумки. Удобно для тренировочного набора, который вы меняете на ходу.
- Группа: несколько комплектов, которые носятся вместе, или «Только носить», чтобы доставать и убирать их вместе.

До декабря 2026 года каждый аддон Fury носил свою копию этого кода. Одна библиотека значит, что исправление доходит до всех аддонов Fury сразу.

## Самопроверка

Введите `/fcheck` (или `/furycheck`) в чате, чтобы проверить весь набор. Команда перечисляет LibFury и все ваши аддоны Fury с версиями и сообщает, какие выключены, какие не загрузились и чего им не хватает: библиотека не установлена, выключена или слишком старая.

## Для авторов аддонов

Каждый аддон один раз при загрузке запрашивает свой набор помощников:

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

Текстура окна — Worn.dds в той же папке, что и значок. Каждый вызов получает свой набор, названный по аддону, так что аддоны никогда не мешают друг другу. Строка манифеста: `## DependsOn: LibFury>=101`.

Режим скрытности для вашего аддона: `MyAddon.Theme.Stealth()` говорит, включён ли он, `Theme.Secret(text)` даёт ••• вместо суммы золота, `Theme.Scrub(text)` пишет скрытые имена как «Скрыто», а `Theme.OnStealth(fn)` вызывает вас при смене переключателя. Добавьте `private = true` в таблицу выше для аддона, который должен оставаться закрытым и молчать в режиме скрытности.

Shared fight reader (since 2026.12.21.01): `LibFury.Fight.On(owner, feed, fn)` and `LibFury.Fight.Off(owner, feed)` hand one game event to every Fury addon that wants it (feeds: fight, combat, slotUsed, death, bars, worn, playerHeal, playerHit, castBegin, playerEffect, groupEffect, ultimate, stamina, magicka, stunned, reticle, hitOnPlayer, playerDamage, petDamage; the list is in Fight.lua). The game event is registered only while someone is subscribed. `LibFury.Fight.Buffs(tag)` reads a unit's buffs once per 100 ms for all addons.

Лицензия: PolyForm Noncommercial 1.0.0.

Auto invite (2026.12.13.04): `LibFury.Invite` is invite by code, once for every addon that shows it. `Invite:AddHost({ name, active = fn, chat = fn(text, kind), open = fn })`, `Invite:Panel(MyAddon.Theme, parent, "MyAddonInvitePanel", { wide = true } or { buttons = true })`, `Invite:SetEventSource(fn)` for a pasted event's `{ title, size, minCP }`, `Invite:Tile(FurysCommandCenter, menuName)` for the Command Center tile, and `Invite:IsOn()`, `Invite:Toggle()`, `Invite:Code()`. Settings are saved in LibFury_Saved, once per PC.

Gear (2026.12.22.03): `LibFury.Gear` holds gear sets, carry kits and groups in LibFury_Saved.gear. `Gear:AddHost({ name, T, active = fn, chat = fn(text), wear = fn(kind, id), busy = fn, full = { text, tip, fn }, shows = { ... }, changed = fn })`, `Gear:HostChanged()`, `Gear.Store(seed)` (copies an older home of the list once), `Gear.TakeOut`, `Gear.StoreGear`, `Gear.Wear`, `Gear.Edit(kind, id)`, `Gear.SetOpt("side" | "bagSide" | "menu", on)`.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
