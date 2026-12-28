# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | **日本語** | [简体中文](README.zh.md)

**ウェブサイト:** ガイド、動画、更新情報。[toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (英語)

*英語版READMEの機械翻訳です。内容が異なる場合は英語版が優先されます。*

このライブラリのコードは、私の設計と指示に基づき、AIコーディングアシスタント(AnthropicのClaude)の助けを借りて書かれました。公開前に、自分のギルドと自分のキャラクターでゲーム内テストを行い、保守も私が行っています。問題があればコメントでお知らせください。

Furyのアドオン共通ライブラリです。すべてのアドオンに共通するものを1か所にまとめています: Fury Nightの見た目(色、フォント、ウィンドウのヘッダー、タブ、「ここから開始」ページ、ボタン、テキストボックス、ツールチップ、設定ボックス、設定ウィンドウ)、数値・日付・時刻、チャット行、確認画面、「More from Fury」、そしてFury's Command Centerでの各アドオンの場所。

現在のバージョン: [README.md](README.md) を参照。

ダウンロード: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html)、またはMinionで **LibFury** を検索。

単体では使いません。Furyのアドオンが必要とするのでインストールしてください: Minionで LibFury を検索。単体では、ステルスモードをオンにするまで画面に何も追加しません。

## ステルスモード

授業、配信、画面共有のためのスイッチです。オンの間、Furyのアドオンはすべて、リストに入れたアカウントとキャラクターを「Hidden」と表示(または一覧から除外)し、ゴールドの額を•••と表示します。画面上部近くに「Stealth on」バッジが出るので常にわかります。ドラッグで移動できます。最初はオフです。

- スイッチ: 操作 > キー割り当て > Fury's Addons のキー、`/furystealth`、`/fury stealth`、またはFury's Command Centerの設定 > ステルスモード。
- リストとスイッチはあなたのPCにだけ、`SavedVariables/LibFury.lua` に保存されます。
- 対象はFuryのアドオンだけです。ゲーム本体のウィンドウや他のアドオンはそのまま表示します。

2026年12月まで、Furyの各アドオンはこのコードのコピーをそれぞれ持っていました。ライブラリを1つにすることで、修正がすべてのFuryアドオンに一度に届きます。

## セルフテスト

チャットで `/fcheck`（または `/furycheck`）と入力すると、セット全体をテストします。LibFury とお持ちの Fury アドオンをバージョン付きで一覧表示し、オフのもの、読み込まれなかったもの、そして不足しているもの（未インストール、オフ、または古すぎるライブラリ）を知らせます。

## アドオン作者向け

各アドオンは読み込み時に一度、自分用のヘルパー一式を要求します:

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

ウィンドウのテクスチャは、アイコンと同じフォルダのWorn.ddsです。呼び出しごとにそのアドオン名の一式が作られるので、アドオン同士が干渉することはありません。マニフェスト行: `## DependsOn: LibFury>=101`。

あなたのアドオンでのステルスモード: `MyAddon.Theme.Stealth()` はオンかどうかを返し、`Theme.Secret(text)` はゴールド額の代わりに•••を返し、`Theme.Scrub(text)` は隠す名前を「Hidden」と書き、`Theme.OnStealth(fn)` はスイッチが変わると呼び出します。ステルスモード中は閉じたまま静かにしておきたいアドオンでは、上の表に `private = true` を追加してください。

ライセンス: PolyForm Noncommercial 1.0.0。

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
