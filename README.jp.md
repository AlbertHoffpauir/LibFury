# LibFury

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | **日本語** | [简体中文](README.zh.md)

**ウェブサイト:** ガイド、動画、更新情報。[toolset.furyous.me](https://toolset.furyous.me/addons/libfury.html) (英語)

*英語版READMEの機械翻訳です。内容が異なる場合は英語版が優先されます。*

このライブラリのコードは、私の設計と指示に基づき、AIコーディングアシスタント(AnthropicのClaude)の助けを借りて書かれました。公開前に、自分のギルドと自分のキャラクターでゲーム内テストを行い、保守も私が行っています。問題があればコメントでお知らせください。

Furyのアドオンの共有ライブラリです。すべてに共通するものを、1か所にまとめて持っています:

- **見た目:** Fury Night の色とフォント、ウィンドウのヘッダー、タブ、ボタン、テキストボックス、マウスオーバーのヒント、そしてFuryのテーマとESOのテーマの選択。
- **設定とガイド:** 検索ボックス付きの設定ウィンドウ、設定ボックス、そしてどのFuryアドオンも初回に開く「ここから開始」ガイド。
- **戦闘:** Tank、Healer、DPS Toolset に共通のもの: ボックスの入ったバトルHUD、ローテーションバー、資格カード付きのテスト、ゲームの戦闘イベントを読む1つの読み取り機能。
- **銀行での装備セット:** Fury's Quality of Life と Fury's Armory Toolset のための、装備セット、携帯キット、グループの1つのリスト。
- **自動招待:** コードで招待。Fury's Quality of Life と Fury's Guild Toolset で共通の1つの設定。
- **ステルスモード:** すべてのFuryアドオンで名前とゴールドを隠す1つのスイッチ。
- **細かなもの:** 数値、日付と時刻、チャット行、確認ポップアップ、「Furyのその他のアドオン」、Fury's Command Center での各アドオンの場所。

ダウンロード: [ESOUI](https://www.esoui.com/downloads/info5161-LibFury.html)、または Minion で **LibFury** を検索。

単体では使いません。Furyのアドオンが必要とするのでインストールしてください: Minionで LibFury を検索します。単体では、ステルスモードをオンにするまで画面に何も追加しません。

**必要なもの:** [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6以降)。votan、Sharlikran、Dack 作のライブラリです。裏の処理をフレームに分散させ、フレームごとにコンピューターに余裕がある分だけ行います。Minionで LibAsync を検索してください。これがないと、LibFury とすべてのFuryアドオンは読み込まれません。

## ステルスモード

授業、配信、画面共有のためのスイッチです。オンの間、Furyのアドオンはすべて、リストに入れたアカウントとキャラクターを「Hidden」と表示(または一覧から除外)し、ゴールドの額を•••と表示します。画面上部近くに「Stealth on」バッジが出るので常にわかります。ドラッグで移動できます。最初はオフです。

- スイッチ: 操作 > キー割り当て > Fury's Addons のキー、`/fstealth` (または `/furystealth`)、`/fury stealth`、または Fury's Command Center の設定 > ステルスモード。
- リストとスイッチはあなたのPCにだけ、`SavedVariables/LibFury.lua` に保存されます。
- 対象はFuryのアドオンだけです。ゲーム自身のウィンドウやほかのアドオンは、これまでどおりに表示します。

## 銀行での装備セット

Fury's Quality of Life と Fury's Armory Toolset は、装備セット、携帯キット、グループの1つのリストを共有し、ここにPCごとに1つ保存します。銀行や収納チェストの横の小さなウィンドウで、セットを着る、セットやキットをバッグに取り出す、または収納することができます。バッグや銀行の部位を右クリックすると、セットに追加できます ([LibCustomMenu](https://www.esoui.com/downloads/info1146-LibCustomMenu.html) が必要)。装備キー1〜5は、操作 > Fury's Addons にあります。

- 携帯キット: バッグに入れるための、いくつでも、どの枠でもよい部位の組み合わせ。その場で入れ替える育成用キットに便利です。
- グループ: 一緒に着る複数の装備セット。または「持ち運びのみ」にして、まとめて取り出し、まとめて収納します。

2026年12月まで、どのFuryアドオンもこのコードのコピーをそれぞれ持っていました。ライブラリを1つにすることで、修正がすべてのFuryアドオンに一度に届きます。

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

Shared fight reader (since 2026.12.21.01): `LibFury.Fight.On(owner, feed, fn)` and `LibFury.Fight.Off(owner, feed)` hand one game event to every Fury addon that wants it (feeds: fight, combat, slotUsed, death, bars, worn, playerHeal, playerHit, castBegin, playerEffect, groupEffect, ultimate, stamina, magicka, stunned, reticle, hitOnPlayer, playerDamage, petDamage; the list is in Fight.lua). The game event is registered only while someone is subscribed. `LibFury.Fight.Buffs(tag)` reads a unit's buffs once per 100 ms for all addons.

ライセンス: PolyForm Noncommercial 1.0.0。

Auto invite (2026.12.13.04): `LibFury.Invite` is invite by code, once for every addon that shows it. `Invite:AddHost({ name, active = fn, chat = fn(text, kind), open = fn })`, `Invite:Panel(MyAddon.Theme, parent, "MyAddonInvitePanel", { wide = true } or { buttons = true })`, `Invite:SetEventSource(fn)` for a pasted event's `{ title, size, minCP }`, `Invite:Tile(FurysCommandCenter, menuName)` for the Command Center tile, and `Invite:IsOn()`, `Invite:Toggle()`, `Invite:Code()`. Settings are saved in LibFury_Saved, once per PC.

Gear (2026.12.22.03): `LibFury.Gear` holds gear sets, carry kits and groups in LibFury_Saved.gear. `Gear:AddHost({ name, T, active = fn, chat = fn(text), wear = fn(kind, id), busy = fn, full = { text, tip, fn }, shows = { ... }, changed = fn })`, `Gear:HostChanged()`, `Gear.Store(seed)` (copies an older home of the list once), `Gear.TakeOut`, `Gear.StoreGear`, `Gear.Wear`, `Gear.Edit(kind, id)`, `Gear.SetOpt("side" | "bagSide" | "menu", on)`.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
