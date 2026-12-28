# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | **Русский** | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Сайт:** руководства, видео и новости. [toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (на английском)

*Машинный перевод английского README. При расхождениях действует английский оригинал.*

Код этой библиотеки написан с помощью ИИ-ассистента для программирования (Claude от Anthropic) по моим замыслам и указаниям. Я проверяю каждую версию в игре в своих гильдиях и на своих персонажах перед выпуском и сопровождаю её. Пожалуйста, сообщайте о любых проблемах в комментариях.

Общая библиотека аддонов Fury. Она один раз содержит то, что у них общее: оформление Fury Night (цвета, шрифты, заголовок окна, вкладки, страница «Начать здесь», кнопки, текстовые поля, подсказки, блоки настроек и окно настроек), числа, даты и время, строки чата, окна подтверждения, «More from Fury» и место каждого аддона в Fury's Command Center.

Текущая версия: см. [README.md](README.md).

Скачать: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html) или найдите **LibFury** в Minion.

Сама по себе она не используется. Установите её, потому что она нужна аддону Fury: в Minion найдите LibFury. Сама по себе она ничего не добавляет на экран, пока вы не включите режим скрытности.

## Режим скрытности

Один переключатель для занятий, стримов и показа экрана. Пока он включён, каждый аддон Fury пишет учётные записи и персонажей из вашего списка как «Скрыто» (или убирает их из списков), а суммы золота как •••. Значок «Скрытность вкл.» у верхнего края экрана всегда напоминает об этом; перетащите его, чтобы передвинуть. Сначала он выключен.

- Переключатель: клавиша в Управление > Настройка > Fury's Addons, `/furystealth`, `/fury stealth` или настройки Fury's Command Center > Режим скрытности.
- Ваш список и переключатель хранятся только на вашем ПК, в `SavedVariables/LibFury.lua`.
- Он действует только на аддоны Fury. Окна игры и другие аддоны показывают то, что показывают.

До декабря 2026 года каждый аддон Fury нёс свою копию этого кода. Одна библиотека значит, что исправление сразу доходит до всех аддонов Fury.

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

Лицензия: PolyForm Noncommercial 1.0.0.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
