# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | **简体中文**

**网站：** 指南、视频和更新内容。[toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html)（英文）

*英文 README 的机器翻译。如有出入，以英文原文为准。*

本库的代码是在 AI 编程助手（Anthropic 的 Claude）的协助下，按照我的设计和指示编写的。每个版本发布前，我都会在自己的公会和角色上进行游戏内测试，并负责维护。如有任何问题，请在评论中反馈。

Fury 插件的共用库。它们共有的东西在这里只存一份：

- **外观：**Fury Night 的颜色和字体、窗口标题栏、标签页、按钮、文本框、悬停提示，以及在 Fury 主题和 ESO 主题之间的选择。
- **设置和向导：**带搜索框的设置窗口、设置框，以及每个 Fury 插件第一次都会打开的“从这里开始”向导。
- **战斗：**Tank、Healer 和 DPS Toolset 共用的部分：带各个框的战斗HUD、循环条、带资格卡的测试，以及读取游戏战斗事件的同一个读取器。
- **银行装备组：**Fury's Quality of Life 和 Fury's Armory Toolset 共用的一份装备组、携带套装和组合的列表。
- **自动邀请：**代码邀请，Fury's Quality of Life 和 Fury's Guild Toolset 共用一项设置。
- **隐身模式：**一个开关，在每个 Fury 插件里隐藏名字和金币。
- **小东西：**数字、日期和时间、聊天行、确认弹窗、“Fury 的更多插件”，以及每个插件在 Fury's Command Center 里的位置。

下载：[ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html)，或在 Minion 中搜索 **LibFury**。

它不单独使用。安装它是因为某个 Fury 插件需要它：在 Minion 中搜索 LibFury。单独使用时，在你打开隐身模式之前，它不会在屏幕上添加任何东西。

**需要：**[LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html)（3.1.6 或更新），作者 votan、Sharlikran 和 Dack 的库。它把后台工作分摊到各帧，每帧做多少取决于你的电脑有多少空闲时间。在 Minion 中搜索 LibAsync。没有它，LibFury 和所有 Fury 插件都无法加载。

## 隐身模式

一个用于教学、直播和屏幕共享的开关。开启时，每个 Fury 插件都会把你列表中的账号和角色显示为“Hidden”（或从列表中隐藏），并把金币数额显示为 •••。屏幕顶部附近会显示“Stealth on”标记，让你随时知道；拖动即可移动。初始为关闭。

- 开关：控制 > 按键绑定 > Fury's Addons 里的一个按键、`/fstealth`（或 `/furystealth`）、`/fury stealth`，或 Fury's Command Center 设置 > 隐身模式。
- 你的隐藏列表和开关只保存在你的电脑上，在 `SavedVariables/LibFury.lua` 中。
- 它只作用于 Fury 的插件。游戏自带的窗口和其他插件仍然照常显示。

## 银行装备组

Fury's Quality of Life 和 Fury's Armory Toolset 共用一份装备组、携带套装和组合的列表，保存在这里，每台电脑一份。银行或储物箱旁边的小窗口让你穿上一个装备组、把装备组或携带套装取出到背包，或把它存放回去。右键点击背包或银行里的一个部件，可以把它加入装备组（需要 [LibCustomMenu](https://www.esoui.com/downloads/info1146-LibCustomMenu.html)）。装备键 1 到 5 在 控制 > Fury's Addons 里。

- 携带套装：任意数量的部件、任意栏位，放在背包里用。适合随手更换的练级套装。
- 一组：几个一起穿的装备组，或选“仅携带”，把它们一起取出、一起存放。

在 2026 年 12 月之前，每个 Fury 插件都带着这段代码的一份副本。用一个库意味着一次修复能同时到达所有 Fury 插件。

## 自检

在聊天中输入 `/fcheck`（或 `/furycheck`）即可检测整套插件。它会列出 LibFury 和你安装的每个 Fury 插件及其版本，并说明哪些已关闭、哪些未加载，以及它们缺少什么：未安装、已关闭或版本过旧的库。

## 给插件作者

每个插件在加载时请求一次自己的一套辅助函数：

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

窗口纹理是与图标同一文件夹中的 Worn.dds。每次调用都会得到以该插件命名的独立一套，因此插件之间互不干扰。清单行：`## DependsOn: LibFury>=101`。

为你的插件使用隐身模式：`MyAddon.Theme.Stealth()` 返回是否开启，`Theme.Secret(text)` 用 ••• 代替金币数额，`Theme.Scrub(text)` 把隐藏的名字写成“Hidden”，`Theme.OnStealth(fn)` 在开关改变时调用你。若插件在隐身模式下应保持关闭和安静，请在上表中加入 `private = true`。

Shared fight reader (since 2026.12.21.01): `LibFury.Fight.On(owner, feed, fn)` and `LibFury.Fight.Off(owner, feed)` hand one game event to every Fury addon that wants it (feeds: fight, combat, slotUsed, death, bars, worn, playerHeal, playerHit, castBegin, playerEffect, groupEffect, ultimate, stamina, magicka, stunned, reticle, hitOnPlayer, playerDamage, petDamage; the list is in Fight.lua). The game event is registered only while someone is subscribed. `LibFury.Fight.Buffs(tag)` reads a unit's buffs once per 100 ms for all addons.

许可证：PolyForm Noncommercial 1.0.0。

Auto invite (2026.12.13.04): `LibFury.Invite` is invite by code, once for every addon that shows it. `Invite:AddHost({ name, active = fn, chat = fn(text, kind), open = fn })`, `Invite:Panel(MyAddon.Theme, parent, "MyAddonInvitePanel", { wide = true } or { buttons = true })`, `Invite:SetEventSource(fn)` for a pasted event's `{ title, size, minCP }`, `Invite:Tile(FurysCommandCenter, menuName)` for the Command Center tile, and `Invite:IsOn()`, `Invite:Toggle()`, `Invite:Code()`. Settings are saved in LibFury_Saved, once per PC.

Gear (2026.12.22.03): `LibFury.Gear` holds gear sets, carry kits and groups in LibFury_Saved.gear. `Gear:AddHost({ name, T, active = fn, chat = fn(text), wear = fn(kind, id), busy = fn, full = { text, tip, fn }, shows = { ... }, changed = fn })`, `Gear:HostChanged()`, `Gear.Store(seed)` (copies an older home of the list once), `Gear.TakeOut`, `Gear.StoreGear`, `Gear.Wear`, `Gear.Edit(kind, id)`, `Gear.SetOpt("side" | "bagSide" | "menu", on)`.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
