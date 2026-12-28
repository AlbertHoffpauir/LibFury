# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | **简体中文**

**网站：** 指南、视频和更新内容。[toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html)（英文）

*英文 README 的机器翻译。如有出入，以英文原文为准。*

本库的代码是在 AI 编程助手（Anthropic 的 Claude）的协助下，按照我的设计和指示编写的。每个版本发布前，我都会在自己的公会和角色上进行游戏内测试，并负责维护。如有任何问题，请在评论中反馈。

Fury 插件的共享库。它把所有插件的共同部分集中在一处：Fury Night 外观（颜色、字体、窗口标题栏、标签页、“从这里开始”页面、按钮、文本框、提示、设置框和设置窗口）、数字、日期和时间、聊天消息、确认弹窗、“More from Fury”，以及每个插件在 Fury's Command Center 中的位置。

当前版本：见 [README.md](README.md)。

下载：[ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html)，或在 Minion 中搜索 **LibFury**。

它不单独使用。因为 Fury 的插件需要它，所以请安装：在 Minion 中搜索 LibFury。单独安装时，在你开启隐身模式之前，它不会在屏幕上添加任何东西。

## 隐身模式

一个用于教学、直播和屏幕共享的开关。开启时，每个 Fury 插件都会把你列表中的账号和角色显示为“Hidden”（或从列表中隐藏），并把金币数额显示为 •••。屏幕顶部附近会显示“Stealth on”标记，让你随时知道；拖动即可移动。初始为关闭。

- 开关：控制 > 按键绑定 > Fury's Addons 中的按键、`/furystealth`、`/fury stealth`，或 Fury's Command Center 设置 > 隐身模式。
- 你的隐藏列表和开关只保存在你的电脑上，在 `SavedVariables/LibFury.lua` 中。
- 它只作用于 Fury 的插件。游戏自身的窗口和其他插件照常显示。

2026 年 12 月之前，每个 Fury 插件都带着这段代码的副本。只用一个库，意味着一次修复就能同时到达所有 Fury 插件。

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

许可证：PolyForm Noncommercial 1.0.0。

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
