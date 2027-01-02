# LibFury: code notes

Longer explanations of how the code works. They used to sit in the code as comments;
the code keeps a short line and the full text lives here. Grouped by file, in file order.

## Chart.lua

Above `local LF = LibFury`:

```text
LibFury - chart kit (.09: a text with a width stays on one line)
One way to draw a chart in every Fury addon: bars, lines, marks and labels on a canvas, in the
addon's own theme colors. A canvas keeps the controls it made and uses them again on the next
draw, so redrawing costs no new controls. Nothing here runs until an addon makes a canvas.

  local chart = LibFury.Chart.New(name, parent, T)    T = the addon's theme (LibFury:New)
  chart.control                                        the canvas; anchor and size it yourself
  chart:Clear()                                        hide everything before a new draw
  chart:Rect(x, y, w, h, color, alpha, tip)            a filled box; tip = hover text or nil
  chart:Frame(x, y, w, h, color, alpha, tip)           an empty box (four thin sides)
  chart:Line(x1, y1, x2, y2, color, thickness, alpha)  a straight line at any angle
  chart:Text(x, y, text, opts)                         opts = { font, color, align, width, lines, tip }
                                                       align "left" (default), "center", "right":
                                                       which part of the text sits on x
  chart:Mark(shape, x, y, size, color, tip)            centered on x, y. Shapes: "square", "open"
                                                       (empty square), "up", "down" (triangles),
                                                       "check"
  chart:Grid(box, min, max, step, fmt, vertical)       value lines with labels; returns a function
                                                       value -> pixel (y, or x when vertical)
  chart:Columns(box, scale, items, opts)               upright bars: items = { { value, tick, label,
                                                       sub, top, topColor, tip, alpha } }; tick draws a
                                                       line across the bar at another value
  chart:Rows(box, scale, items, opts)                  the same lying down, a row per item
  chart:Path(points, color, thickness, dot, tips)      points = { { x, y }, ... } joined by lines,
                                                       with a square of `dot` pixels on each
  LibFury.Chart.Short(n)                               1,234,567 -> "1.23M", 285,004 -> "285k"

box = { x, y, w, h } inside the canvas. Colors are ZO_ColorDef (T.BLUE, T.GOOD ...).
Marks have different shapes on purpose: a chart must read without telling two colors apart.

Rule for this file: only add. Functions and fields that an addon uses are never changed or removed.
```

## Fight.lua

Above `local LF = LibFury`:

```text
LibFury - shared fight reader (more feeds)
Fury's toolsets ask the game for the same fight facts. This reader asks once and hands the
answer to every addon that wants it, so two toolsets turned on cost about the same as one.
It only listens while some addon is subscribed to a feed: when every feature that needs a feed
is off, the game event is unregistered and nothing runs.

  LibFury.Fight.On(owner, feed, fn)    subscribe; fn gets the game event's own arguments
  LibFury.Fight.Off(owner, feed)       unsubscribe (the last one out unregisters the event)
  LibFury.Fight.Buffs(tag)             the unit's buffs and debuffs, read at most once per
                                       100 ms for all addons together (see READ_MS)
  LibFury.Fight.InFight()              true from your first combat until 3 s out of combat
  LibFury.Fight.BossName()             in a fight: the first boss that joined it, or nil; else the first boss unit
  LibFury.Fight.KeepWhole(on)          on = no fight is cut at a boss (a Qualification test runs)

Feeds (a feed's arguments are the game event's, after the event code):
  combat        EVENT_PLAYER_COMBAT_STATE (inCombat)
  fight         Fury's fight bounds: fn("start", startMs) and fn("end", startMs, endMs); the end
                comes 3 s after you leave combat (endMs is when you left). A reader that subscribes
                while a fight is running gets its "start" right away. fn("end", startMs, endMs, true) = a boss
                joined trash: the "start" of the boss's fight follows two frames later, dated endMs
  slotUsed      EVENT_ACTION_SLOT_ABILITY_USED (slot). Slot 1 is a light attack. Slot 2 is NOT always a heavy attack:
                in the Dec 27, 2026 recordings 147 of 211 were bashes and 9 did nothing. Use "heavy"
  heavy         a heavy attack of yours (no arguments): the slot 2 press after one began, or one that hits or misses.
                Matches the recordings: every heavy attack that hit once, no bash
  death         EVENT_UNIT_DEATH_STATE_CHANGED (unitTag, isDead)
  bars          EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED
  worn          EVENT_INVENTORY_SINGLE_SLOT_UPDATE, worn gear only
  playerHeal    EVENT_COMBAT_EVENT: your heals (heal, critical heal, heal over time ticks)
  playerHit     EVENT_COMBAT_EVENT: every result you are the source of
  cooldowns     EVENT_ACTION_UPDATE_COOLDOWNS (no arguments)
  cast          a skill of yours that went off: slot, bar, ability id, slot name. slotUsed comes with every press
                (also of a skill that waits, or never goes off); cast waits for the pause all skills share to start
  castBegin     EVENT_COMBAT_EVENT: ACTION_RESULT_BEGIN (anyone starting a cast)
  castStopped   fn(slot, bar, id, name): the cast just told on "cast" did not go off after all. Comes only to
                readers of "cast", at most 500 ms after it. Seen in the game (Dec 27, 2026 recording): the shared
                pause begins, 75 ms later the game answers ACTION_RESULT_STAGGERED with isError, naming the skill,
                and no ACTION_RESULT_BEGIN follows; the charges stay. Stun, interrupt and the like are read the
                same way but were not seen yet. A skill that began and is cut short later stays a cast.
                THE OPENER: the cast that starts a fight comes right after the fight's "start", with a fifth
                value, the time of its press (ms). Seen in the game (Dec 27, 2026 recording and encounter log): a
                skill pressed outside a fight goes off, its first hit lands, and only 88 ms after that hit the game
                says "in combat", so without this the fight's readers miss that cast. While somebody reads "fight"
                and no fight runs, the last skill pressed is kept, and whether damage of yours with its name
                followed (instant skills send no ACTION_RESULT_BEGIN, so the hit is the proof). A fight starting
                within 1.5 s of such a press gets it. A press that hit nothing is no opener.
  pressOut      fn(slot, bar, id, name): a skill pressed outside a fight, while somebody reads "fight". Charges.lua
                notes the charges held then, for the opener.
  openingHit    fn(what playerDamage gives): your hits that started the fight (up to 500 ms before the game says "in
                combat"), told once, right after "start" and the opener. Nobody who reads playerDamage gets them twice:
                only who wants them reads this feed. Found Jan 2, 2027 against the encounter log: 0.3 to 0.8% of a
                dummy fight's damage was missing. Hits of pets before the fight are not in it.
  ownDone       EVENT_COMBAT_EVENT: all you are the source of that is no error. Registered only outside a fight.
  playerEffect  EVENT_EFFECT_CHANGED on you
  groupEffect   EVENT_EFFECT_CHANGED on group members (group1 to group12)
  ownEffect     EVENT_EFFECT_CHANGED on you and your group, only effects that you gave
  absorbed      EVENT_COMBAT_EVENT: damage any shield absorbed. The skill id is the shield's, the source is the attacker
  shieldGiven   damage one of your shields absorbed: fn(amount, skill id, target name). The owner is found by your
                effect with that skill id on that unit (ownEffect)
  ultimate      EVENT_POWER_UPDATE: your ultimate
  stamina       EVENT_POWER_UPDATE: your stamina          (with all below)
  magicka       EVENT_POWER_UPDATE: your magicka
  stunned       EVENT_PLAYER_STUNNED_STATE_CHANGED (stunned)
  reticle       EVENT_RETICLE_TARGET_CHANGED
  hitOnPlayer   EVENT_COMBAT_EVENT: what lands on you: damage (normal, critical, blocked, over
                time, shielded) and heals (normal, critical, over time)
  statusGiven   EVENT_COMBAT_EVENT: one of the eight status effects (FR.STATUS) you put on a unit
  playerDamage  EVENT_COMBAT_EVENT: the damage you deal (normal, critical, blocked, over time,
                shielded)
  petDamage     EVENT_COMBAT_EVENT: the same, dealt by your pets

Rule for this file: only add. Feeds and fields that an addon uses are never changed or removed.
```

Where a boss's fight begins:

- A boss has joined when it lives and has lost health or is in combat itself (IsUnitInCombat on its unit). One that only
  stands there has neither. Looked at 5 times a second, only in a fight that has no boss yet.
- 5 s of trash or more: the trash ends and the boss's fight starts. Less: one fight, it was a boss pull.
- Once a boss is in, nothing cuts the fight until 3 s out of combat. So two bosses without a pause between them are one.
- When every boss of the fight is dead (IsUnitDead on its unit; one that is only gone still lives) "fightBreak" tells
  fn(true, ms, true): the numbers wait, alerts and rows go on. A boss that fights again gives fn(false, ms, true). The
  time between the two counts in the fight's length, what happened in it does not. If combat ends while they wait, the fight's "end" is dated at the
  death, and its fifth argument is when you left combat (Share.lua needs that: last messages come after it).
- Two frames between "end" and "start": Tank Toolset finishes its record one frame after "end" and reads the shared
  numbers then.
- Carried over: Now.lua the timers of your skills and the last 5 seconds on you, Taunts.lua the running taunts (each counts
  as one taunt of the new fight). Share.lua leaves out totals that began more than 5.5 s before the boss.

Above `for i = 1, #list do`:

```text
A reader may unsubscribe (or subscribe) inside its own callback. FR.On
and FR.Off now put a NEW list in order[feed] instead of changing this one, so the list
fetched above never shifts under the loop and no copy is needed per event. A reader that
left mid-event is skipped by the `if fn` check; one that joined gets the next event.
```

Above `local cache = {}      -- tag -> { at = ms, list = {...} }`:

```text
Buffs(tag): one read of a unit's effects shared by every addon in the same 100 ms.
Each entry: name (as the game shows it), raw (the game's own string), started, ending (seconds,
GetGameTimeSeconds clock), slot, stacks, icon, buffType, effectType, abilityType, statusType,
id (ability id), canClickOff, byMe (you cast it). The tables are reused on the next read:
read what you need now, don't keep them.
```

## Gear.lua

Above `local L = LibFury`:

```text
LibFury: gear sets, carry kits and groups for every Fury addon.
Albert ("Take a look at XL Gear Banker. Can we do that with Armory Toolset sets and Groups?",
then "I would like this in QoL ... I don't want people to have to get the whole armory addon
just for this feature", and picked "Move it into LibFury"): the gear sets and groups that were
Fury's Armory Toolset's own live here now, with their bank moves and the side window at the
bank, so Fury's Quality of Life shows them without the Armory Toolset. Both addons read and
change the same list, kept once per PC in LibFury_Saved.gear.
  gear set   a name plus pieces, one per slot, that you wear together.
  carry kit a set that holds any
             number of pieces in any slots. You take it out of the bank into your bag and put
             it back; it is never worn as a whole.
  group      a list of gear sets worn together (Set 1, Set 2...). "Carry only" lets its sets
             share slots: such a group is taken out and stored, never worn.
Take out moves pieces from the open bank or storage chest into your bag; Store moves them back
(pieces you wear come off first, after a question). Wear puts a set or group on. Right-click a
piece in your bag, bank or chest to add it to a set (needs LibCustomMenu). Gear keys 1 to 5
(Controls) wear, take out or store whatever you gave them.
An addon that shows it:
  LibFury.Gear:AddHost({ name =, T =, active = function() return on end, chat = function(text) end,
      wear = function(kind, id) end,   -- optional: the addon wears sets itself (Armory Toolset)
      busy = function() end,           -- optional: true while the addon moves gear itself
      full = { text =, tip =, fn = },  -- optional: a button in the side window's title bar
      shows = { { id =, label =, rows = fn(items), gear = fn(id), detail = fn(id), act = fn(id), actText = } },
      changed = function() end })      -- optional: after a set or group changed
  LibFury.Gear:HostChanged()           after a host's active changes
  LibFury.Gear.Store(seed)             the saved list; seed = an older home of it, copied once
```

Above `local function Saved()`:

```text
Saved data
  LibFury_Saved.gear = { sets = { [id] = set }, nextSet, groups = { [id] = group }, nextGroup,
    opts = { side, bagSide, menu, show, spot, bagSpot, size, last, keys = { [n] = { kind, id } } },
    chests = { [account] = { [bag] = { name, items = { { u, link } } } } } }
  set   = { id, name, kind, slots, gear = { { e, u, link } }, tags, at, kit }
  group = { id, name, list = { set id, ... }, tags, at, carry }
```

Above `function G.Store(seed)`:

```text
seed: the table an addon kept its sets in before (Fury's Armory Toolset's gearSets). It is
copied once, while LibFury has none of its own yet; the addon's copy stays as a backup.
The seed counts only while LibFury's list is still empty (another addon may have asked for the
list first, before any set was made).
```

Above `function G.GearPlan(target, items)`:

```text
One entry per piece: { g = the piece, src, item, near }.
  src "worn" on, in its slot; "later" worn in another slot; "bag"; "open" (the bank or chest
  open now); "bank" (closed); "chest" (opened earlier, closed now); "missing".
  near = true: no exact copy anywhere, so one with another enchant or quality is used.
An exact copy counts as the piece; each copy is used once. The second result is every copy
that was looked at. items: what G.OwnedItems() gave (nil: read now, with the bank).
target.noNear: exact copies only.
```

## GearMoves.lua

Above `local SEND_MS, AT_ONCE, ANSWER_MS, SETTLE_MS = 40, 5, 3000, 300`:

```text
Until 2026.12.31.04 one piece moved at a time and each waited for the game's answer, so a swap
cost one trip to the server per piece. Now up to AT_ONCE pieces are on their way, a new one every
SEND_MS (25 a second at most). The game's message limit is a leaky bucket (a short burst is fine,
a long stream is not) and its size is not published, so both numbers are kept low on purpose.
dest(taken) must skip the slots in taken: pieces already sent are headed there.
A piece that left its slot but is not seen in its new one counts as arrived after SETTLE_MS.
moves = { { bag, slot, u } }, each(n) after every piece that arrived,
alive() says whether the run is still wanted.
```

G.EquipAll (one piece a frame) came from the Armory Toolset, which uses it from here. TakeOff goes
one piece at a time: the game picks the bag slot itself there, so two at once could want the same one.

## The library's own files: LibFury.lua, Theme*, Settings* and the rest

LibFury.lua was one file of 5,800 lines until December 2026. Its files load right after it, in this order (each one may use the ones before it while it loads):

- `LibFury.lua`: Texts, numbers, fonts, the lists of addons, and LibFury:New, which runs every part for an addon.
- `Controls.lua`: The handlers of LibFury's own control templates (Gear.xml): grips, buttons and rows.
- `Prebuild.lua`: Work done ahead of time or a little later: windows built before they are first opened, and jobs that wait until you have arrived.
- `ThemeChoice.lua`: Which theme each Fury addon uses, and whether opening one window closes the others.
- `ThemeColors.lua`: The colors of an addon's helpers: Fury Night, or the game's own in the ESO theme.
- `ThemeFonts.lua`: The fonts of an addon's helpers (ESO's own faces only), and the ESO theme for controls made in XML.
- `ThemePaint.lua`: Drawing: plain rectangles, fades, and the worn, soft-edged panel behind every Fury window.
- `ThemeButtons.lua`: Buttons: the flat Fury Night ones, and the game's stone ones in the ESO theme.
- `ThemeResize.lua`: Windows you can resize: T.Resizable puts grips on a window's edges and corners, T.KeepSize also remembers the size.
- `ThemeEdit.lua`: Text boxes in Fury Night, and T.SkinAll for whole windows made in XML.
- `ThemeWindow.lua`: A Fury window: its frame and title, its place in front, its fade, the Start here and settings buttons, tabs, and the text an empty list shows.
- `ThemeFloating.lua`: What sits over the game world: the look of a floating panel (T.Hud) and the big alerts (T.Alert, T.Note).
- `ThemeTips.lua`: Hover tips.
- `ThemeNumbers.lua`: Numbers, gold, dates and times: the same way in every Fury addon.
- `ThemeChat.lua`: Chat lines and notices, and how much of them shows.
- `ThemeConfirm.lua`: Confirm pop-up: a title, a text, a button that does it and Cancel.
- `ThemeBoxes.lua`: The settings page in the game's menu (LibAddonMenu): every feature in a box that opens and closes, sorted, and the page's own title.
- `ThemeMore.lua`: More from Fury: the other public Fury addons, in the same words everywhere, and what they do together.
- `SettingsWords.lua`: The settings window, part 1: what an option list says.
- `SettingsRows.lua`: The settings window, part 2: one row of a page.
- `SettingsPage.lua`: The settings window, part 3: a whole page: notes, recaps, words and headings, what the feature does, and its rows (SettingsRows.lua).
- `SettingsMenu.lua`: The settings window, part 4: the left side: the search box, the Jump to links and the menu with one line per page.
- `SettingsKinds.lua`: The settings window, part 6: kinds of help (opts.kinds): one page of short rows per kind, the choices that repeat as small buttons on every row, the picked row's other settings on a card on the right, "Only what is on". A click on a small button also picks its row (ChipUp), so its card opens. A button, auto, show or alert column that is the only small button of its row says On or Off at the row's end (PLAIN, ShownAs). The small buttons stand in columns while all of a kind's columns fit in half the row; otherwise NewRow packs each row's own buttons at its end and keeps NAME_MIN for the name. Also T.ToggleOf (a small button for a list with one "off" choice or for Chat lines), T.KindOptions (the same kinds as a LibAddonMenu list) and T.DoorOption (the big button on top of the game's settings page). The role toolsets get theirs in Toolset.lua (BoxWindow: the page's boxes plus A.hudBoxes under a Battle HUD group heading; A.OpenSettings shows it). T.BoxDoor(options, opts) is what an addon calls: it makes the window on first open (T.BoxWindow) and puts T.DoorOption first on the list. A box marked furyRows (on its heading or submenu) becomes a kind of its own, a row per tick box, the rest on the card of a first row named like the box. opts.onHide runs when the window closes. T.BoxKinds(options, opts) makes kinds from a boxed option list (T.Boxes): a group heading starts a kind, each box is a row; On = a check box marked furyOn (or the first one when it equals the box's state; furyOn = false forbids it), Chat = its T.ChatLines list, furyChip = <column key from opts.columns> for an addon's own small button; opts.kind names the kind of a page without group headings, opts.text / opts.texts[kind title] its intro; Chat messages, Theme, One window at a time, a box marked furyRest and plain headings come back as rest. T.BoxWindow(options, opts) = the window made from that on first Show. A kind is { title, text, columns = { { key, title, long } }, rows = { { title, tip, chips = { [key] = check box option }, controls = { options }, state } } }.
- `SettingsWalk.lua`: The settings window, part 5: the same pages as a first-time walkthrough, one step at a time, with Back, Next and Skip.
- `SettingsWindow.lua`: The settings window: makes it and opens it.
- `ThemeGuide.lua`: Start here guides: the parts a guide's steps are made of, and T.WalkAway, which puts a guide away and brings it back.
- `ThemeLists.lua`: Lists: one way to filter, search, sort and pick rows in every Fury list.
- `ThemeCenterPanel.lua`: The panel for players without the Command Center.
- `ThemePieces.lua`: Window pieces several addons draw the same way: T.PanelFrame and T.PopupWindow (a pop-up and its frame), T.KeyCatcher (Enter and Esc), T.CopySource (the hidden box a copy is taken from), T.Glow, T.DropButton.
- `ThemeAddon.lua`: What each addon needs beside its windows: the Theme box, slash commands, saved settings, the way back to the game, and its place in Fury's Command Center.
- `MoveWindows.lua`: Move my windows: one screen to place every Fury window.
- `Roster.lua`: Your characters, one list for every Fury addon.
- `Stealth.lua`: Stealth mode: one switch for classes, streams and screen sharing.
- `ChatLevels.lua`: Chat messages levels, saved once per PC.
- `KeysPage.lua`: The "Fury's Addons" page in the game's Controls menu.
- `JumpIcons.lua`: The installed Fury addons, and the row of their icons in a window's title bar for when there is no Command Center to draw it.
- `FuryCommand.lua`: /fury without the Command Center, and one welcome line for several new addons.
- `AlertStack.lua`: The alert stack: the alerts of every Fury addon in one place.
- `SelfCheck.lua`: /fcheck, a self-test of the whole set.
- `Login.lua`: What LibFury does once at add-on loaded and once when you arrive in the world.
- `Travel.lua`: Travel: who you could jump to and what a wayshrine costs, for the addons that take you to a trader.
- `TraderWeeks.lua`: Guild trader weeks: L.TraderWeeks.Anchor / StartOf (when a week begins) and CountGold (one line of bank gold history added to a week).
- `ListWindow.lua`: What a window with tabs and long lists needs: L.ListWindow.Tabs (for zo_mixin), FooterButtons, Rows, LooksNumeric, PlainWidth, HeaderSort, ShownLine, ExportParts.
- `LookQueue.lua`: Putting a saved look back on, one collectible at a time: L.Look.Queue, and Title, PickTitle, ActiveHidden.

How they fit together:

```text
LibFury:New(cfg) makes an addon's set of helpers, T (the addon's Theme table). Each Theme and Settings
file adds its helpers with LibFury.inner.AddPart(function(T, K) ... end); the parts run in load order for
every addon, so a part may use what an earlier part put on T. K = what the parts share about that addon:
cfg, CHAT, GLYPH, MENU_NAME, PRIVATE, MenuOpen, MenuSettings, ADDON_NAME, and a few helpers of the parts.
LibFury.inner is for LibFury's own files: an addon must never use it, so what is in it may change.
In the settings window's files W = one window (T, sw, opts, win ...), P = the page being built.
ThemeAddon.lua hands the addon to the Command Center, so it runs after the parts the Command Center uses.
```

## LibFury.lua

Above `LibFury = {}`:

```text
LibFury: the shared library of Fury's addons.

Everything the Fury addons share lives here, once: the Fury Night look (colors, fonts, window
header, tabs, Start here page, buttons, text boxes, hover tips, settings boxes and the settings
window), numbers, dates and times, chat lines, the welcome line, saved settings, confirm
pop-ups, "More from Fury" and each addon's place in Fury's Command Center.

Until December 2026 each addon carried its own copy of this code (Theme.lua). Now each addon
asks for its own set of these helpers once, while it loads:

  LibFury:New({
      addon    = MyAddon,                     -- the addon's own table; the helpers go to MyAddon.Theme
      chat     = "My Addon",                  -- the name in front of its chat lines
      menuName = "Fury's My Addon",           -- its name in Fury's Command Center
      icon     = "MyAddon/Art/Icon.dds",      -- its icon
      open     = function() ... end,          -- opens its window
      settings = function() ... end,          -- opens its settings
      isMenu   = true,                        -- only for Fury's Command Center itself
      private  = true,                        -- hidden while Stealth mode is on
  })

Each call gets its own set, named after that addon, so the addons never get in each other's
way: it works exactly as the copies did. The library keeps no saved settings of its own.
Stealth mode: one switch for classes, streams and screen sharing. See
Stealth.lua.
The Fury sidebar comes from Fury's Command Center, which is optional: without it there is no
sidebar, no /fury and no title-bar icons, and the addons work as before.

License: PolyForm Noncommercial 1.0.0.
```

Above `L.texts = {}`:

```text
An addon's texts live
in one table here instead of one global string id per text. The addon's lang/strings.lua calls
LibFury:AddTexts("MyAddon", { KEY = "English text" }) and its lang/<xx>.lua calls it again with
the same keys, which replaces them. The code reads them with
  local S = LibFury:Texts("MyAddon")   ...   S.KEY
LibFury:Texts("LibFury") also gives LibFury's own texts (S.W_GEAR = the SI_LIBFURY_W_GEAR text),
so an addon needs none of LibFury's globals. LibFury's old LIBFURY_* ids all stay (only added).
A key with no text shows its own name, as the game shows an unknown string id.
Keybind names (SI_BINDING_NAME_*) stay string ids: the game finds them by name.
```

Above `local NUM_GROUP, NUM_DECIMAL = GetString(SI_DIGIT_GROUP_SEPARATOR), GetString(SI_DIGIT_DECIMAL_SEPAR`:

```text
Numbers with the marks of the game's
language. L.Num(n) is the game's ZO_CommaDelimitNumber with the game's own grouping mark
(12,345 in English, 12.345 in German). L.English(text) turns a text with such numbers back to
the English marks, for code that sorts by or reads a number out of a cell: never read a shown
number without it. Texts another player's addon may read back (guild notes) stay English.
```

Above `function L:SetHost(host)`:

```text
The library no longer looks for any addon by name. An addon that wants to list the
others (Fury's Command Center does) hands itself over here while it loads. `host` needs:
  host:Register(entry)        called once per addon, with its { name, glyph, open, settings, private }
  host:TitleIcons(win, opts)  draws the other addons' icons in a window's title bar
  host.Clock24()              true when times are written on a 24-hour clock
```

## Prebuild.lua

Above `do`:

```text
Windows built ahead of time, a
little at a time. L.Prebuild(steps) takes a list of functions that build one window, in order.
Once the game has settled after a loading screen (10 s), LibFury runs one step every 100 ms
while you are out of combat, so the window is ready before you first open it. It returns
`finish`: call it where the window used to be built; it runs every step not run yet, so a
window opened early is still whole. Each step runs once.
A step may answer true to be run again, so a long job is done in small
pieces (one row, a few hundred entries) instead of in one heavy step. Keep each call small. Its own timer, not a LibAsync task:
one step per tick and a pause in combat, where LibAsync would run several steps in one frame.
Only added:
  L.Prebuild(steps, key)   key = a text that names the window ("FurysTankTools.page"), or a
      table { key = , order = }. A window with a key is made ahead only when this character
      opened it in the last 7 days; the returned `finish` notes the opening, so call it where
      the window really opens. Lower order runs first (5 when not given); within one order the
      window opened last comes first. Without a key everything is as before.
  L.AfterLogin(fn, order)  one shared line for the work an addon does right after arriving:
      from 1 s after the loading screen one job runs per tick, lowest order first, never in a
      fight; fn may answer true to be called again. The made-ahead steps wait until it is empty.
Cheap steps no longer hold the line: a tick runs steps until 2 ms are used (a heavy step is
still alone in its tick). The timer only runs once you are in the world (it was registered
while files loaded), and the loading-screen listener is registered at add-on loaded.
```

Above `L.clickedAt = -100000`:

```text
True when the player just asked for what is
happening: a mouse click in the last 1.5 s while no chat line is being typed, or a slash
command typed right now (the game's DoCommand is on the call stack). T.Confirm takes the
keyboard only then; any other pop-up is answered with the mouse, or with Enter and Esc after a
click on it. The click time is noted at add-on loaded (EVENT_GLOBAL_MOUSE_DOWN).
```

## ThemeChoice.lua

Above `local function LookSaved()`:

```text
The theme.
"fury" = Fury's theme (Fury Night, as before), "eso" = ESO theme (the game's own look). Saved
once per PC in LibFury_Saved.look: `all` for every Fury addon (Fury's Command Center shows that
switch), `per[name]` for one addon (each addon's own Theme box; none = the same as all). A
theme is read when an addon loads, so a change shows after a reload of the UI.
```

Above `local function WindowsSaved()`:

```text
One window at a time. Saved once per PC in LibFury_Saved.windows:
`all` = "close" for every Fury addon (nothing saved = keep the others open, as before),
`per[name]` = "close" or "keep" for one addon (none = the same as all). The addon whose main
window opens decides. A main window is one that carries the title bar icons (T.TitleIcons).
Pop-ups, copy windows and panels over the game never close. Nothing is hooked until one of
these is set to "close".
```

## ThemeFonts.lua

Above `function T.ThemeXml(addonName, xmlLook, rowLook, look)`:

```text
The ESO theme for controls an addon made in XML (labels, text boxes, lines).
Fury's theme keeps the XML look. xmlLook = { { controlName, font, colorKey }, ... } is done
once the addon has loaded; rowLook[template] = { { childName, font, colorKey }, ... } is done
by the returned function, once per row made from that template. look is optional: an
addon's own function(control, font, colorKey, alpha) in place of the plain one.
```

## ThemePaint.lua

Above `local WORN = "LibFury/Art/Worn.dds"`:

```text
The window background (look "E"): no frame line. The panel color fades out into the
game over its last pixels on every side, and a worn, grainy texture of our own lies over it.
It reaches SOFT_OUT pixels past the window and is solid from SOFT_IN pixels inside it.
One copy of the window texture, in the library (each addon carried its own before).
```

## ThemeButtons.lua

Above `local function C(hex) return ZO_ColorDef:New(hex) end`:

```text
Buttons: flat Fury Night buttons in place of the game's stone ones. kind:
  "normal"  dark with an indigo edge, lavender text (most buttons)
  "main"    violet with dark text (the one thing a window is for: Yes, Start, Send)
  "danger"  dark red edge and text (kick, delete, blacklist)
They light up under the mouse. Works on any CT_BUTTON with text, ZO_DefaultButton included.
The fill runs from a lighter top to a darker bottom, the edge is faint
and brightens under the mouse.
```

Above `local FIT_MIN = 13`:

```text
Text wider than
the room it has gets a smaller size of the same font, down to 13, instead of being cut
off. Longer words in other languages are the usual cause. Text that fits is not touched,
so English looks the same as before.
  T.FitFont(control, font, room): a label or a button; font is its normal font; room in
  UI units. Sets the font that fits and returns it.
Every Fury button (T.Button, T.SkinButton) fits its text by itself: when its text or width
changes and each time it shows. Nothing that was here changed (only added).
```

Above `local function SkinnedEnter(self)`:

```text
A Fury-skinned T.Button keeps its tip in
button.furyButtonTip and shows it from the hover-light handlers it already has, instead of two
more handlers per button (each SetHandler is costly when a window is first built). It acts as
T.Tip did: if an addon later gives the button its own unnamed OnMouseEnter/OnMouseExit (or calls
T.Tip on it), that handler wins and this tip stays quiet, as when it replaced T.Tip's handler.
```

## ThemeResize.lua

Above `local GRIP_OUT, GRIP_IN = Inner.SOFT_OUT, 0`:

```text
T.Resizable(win, opts) lets a window be
resized by dragging its edges and corners, like Fury's Guild Toolset 1.34.59. The faded
backdrop reaches past the window's own edge, so the grips sit on the edge you see, in the
faded border outside the window's own bounds (see below), with the game's resize mouse pointer.
  opts.minW, opts.minH   smallest size (default: the window's size now, its old fixed size)
  opts.sides             "both" (default), "width" or "height"
  opts.get()             the saved size { w =, h = } or nil (nil opens at the smallest size)
  opts.save(w, h)        saves the size when you let go
  opts.moved()           saves the position (dragging the left or top edge moves the window)
  opts.onSize()          lays the contents out again: a few times a second while you drag,
                         and once more when you let go
Returns a handle: handle:Fit() puts the saved size back inside the screen (call it before
showing the window: the UI scale changes the screen size); handle:SetMinHeight(h).
The grips sat 6 pixels inside the window, across the top of the title bar, so a drag
by the title bar started a resize.
The edge you see is the faded backdrop, SOFT_OUT pixels OUTSIDE the window's own
bounds, and the game only sends the mouse to a window's children inside those bounds: the
part of a grip that reached outside never worked, so the only place that resized was the
strip inside the real corner. The grips now belong to a frame window of their own that is
GRIP_OUT pixels larger than the window on every side. The frame itself lets the mouse
through; only its grips, in the faded border, take it. Nothing reaches inside the window.
The grips are made the first time the window shows.
```

## ThemeEdit.lua

Above `function T.SkinAll(control, kinds)`:

```text
A whole window at once: every text button under `control` gets the Fury Night look
and every text box its dark field, for windows whose buttons are made in XML. Buttons with no
text (close, gear, check boxes) and tabs are left alone. `kinds` is optional:
{ [button] = "main" or "danger" } for the buttons that aren't "normal".
```

## ThemeWindow.lua

Above `local TOP_BASE = 20`:

```text
The window you just opened is in front of every other Fury window, whichever addon
it belongs to. One list for all the addons (it lives on the library, not on one addon's
copy of T): the open windows in the order they were shown, numbered upward from
TOP_BASE. Only open windows are counted, so the numbers stay far below 140, where the game
puts its tooltips and dropdown lists (ZO_HIGH_TIER_TOOLTIPS).
```

Above `T.WINDOW_TIER = DT_LOW`:

```text
The game draws in three tiers, and a higher tier is always drawn over a lower
one; clicking only changes the order inside a tier. The game's own windows (inventory, guild
roster, mail) are LOW; its pop-ups (ZO_Dialogs) and the chat box are MEDIUM; menus, dropdown
lists and tooltips are HIGH. Fury windows were HIGH, so they covered every game pop-up.
Now they sit in the game windows' tier, and Fury's own pop-ups in the game pop-ups' place.
```

Above `function T.Window(win, opts)`:

```text
Window frame: opaque indigo-edged panel, title glow, accent line, glyph, Prose Antique title.
Call once after the XML is loaded. Options (all optional):
  bg     name of the Backdrop child (default "Bg")
  title  name of the title Label child (default "Title")
  bar    height of the title area, where the violet line goes (default 46)
  center true for a centered title (no glyph, title stays where the XML put it)
  font   title font (default T.FONT_TITLE)
  plain  true for colors and title font only: no glow, line or glyph (alerts and dialogs)
  small  true for a small window: a lower title bar, smaller title and glyph
  still  true for no fade when it opens
```

Above `T.VERSION_COLOR = "|c" .. T.HEX.MUTED`:

```text
The same window header in every Fury addon, as in the Guild Toolset:
  [glyph] Title  v1.2.3  [Start here]  . . .  [search]  [gear]  [X]
The version sits right after the title in muted violet, Start here right after the version,
the settings gear left of the close button, and every one of them has a hover tip.
```

## ThemeFloating.lua

Above `T.HUD_ALPHA = 0.85`:

```text
Floating panels: one look for every panel that sits over the game world (meters,
lists, trackers, markers). local hud = T.Hud(name, box) draws, behind everything else in
`box`: a thin indigo frame, the panel color at 85%, and the same 2 px violet top line the
windows have. hud.Set(back, moving) then says what shows:
  back    the frame and fill show (false for a panel that is only icons or text);
  moving  the panel is unlocked: the frame turns violet, the fill always shows, and
          "Unlocked: drag to move" stands above it. The same in every addon.
The pieces do not overlap each other and all sit on the lowest level, so whatever the addon
draws in the box is on top of them.
```

Above `T.ALERT_FADE_MS = 250`:

```text
Big on-screen alerts: one line of Prose Antique 40 with an outline over a soft
violet wash, a short line under it colored by how urgent it is, an optional smaller second
line, and a quick fade out. T.Alert(text, level, ms, sub): level is "info" (violet, the
default), "good", "warn" or "bad"; ms is how long it stays (900 if left out). A later alert
replaces an earlier one. The mouse goes straight through it. Sounds are the addon's own.
```

Above `function T.Alert(text, level, ms, sub, tint)`:

```text
In combat the screen tint is left off, so the fight stays clear; `tint` true keeps
it (the Tank Toolset Qualification test, which is meant to show mid-fight).
The alerts of every Fury addon share one stack (LibFury:PushAlert): the newest on
top, three lines at most, each with its addon's icon and name. An addon's later alert still
replaces its own earlier one. Before, each addon drew its own alert at the same spot.
```

## ThemeTips.lua

Above `local function TipEnter(self)`:

```text
A hover tip on any control. `tip` is a text, or a function that returns one when the mouse comes in.
The tip is kept on the control and shown by one shared
handler (control.libFuryTip). Calling T.Tip again on the same control (a list redrawn) only changes the text, with
no new handlers, unless something else took the control's mouse-over handlers since.
```

## ThemeNumbers.lua

Above `T.COIN = "|t16:16:EsoUI/Art/currency/currency_gold.dds|t"`:

```text
Numbers, gold, dates and times: the same way in every Fury addon.
  T.Num(12345)      "12,345"
  T.Short(1234567)  "1.23M" (below 10,000 the whole number, then 12.3k, then 1.23M)
  T.Gold(12345)     "12,345" in gold with the gold coin after it
  T.Time(ts)        "3:05 PM", or "15:05" when Fury's Command Center is set to a 24-hour clock
  T.Date(ts)        "Dec 2" this year, "Dec 2, 2025" other years
  T.DateTime(ts)    "Dec 2 3:05 PM"
  T.Ago(ts)         "just now", "5 min ago", "3 h ago", "2 days ago", then the date
The clock is chosen once, in Fury's Command Center settings; without it, 12-hour.
```

Above `function T.Fmt(format, ...)`:

```text
String.format, then every
decimal point between two digits becomes the decimal mark of the game's language
(12.5 in English, 12,5 in German). Use it wherever a text holds %.1f or %.2f.
Only the %.1f / %.2f numbers themselves get the mark, so a text that
already holds a grouped number (12.345 in German) is left as it is.
```

Above `local dateWords`:

```text
os.date with the game's own day and month names in every client language.
 English output is exactly os.date's. %A/%B come from the
game (SI_GREGORIANCALENDAR...), %a/%b from SI_LIBFURY_DAYS_SHORT/MONTHS_SHORT,
%p from SI_LIBFURY_AM/PM. Other codes go to os.date as they are.
```

## ThemeChat.lua

Above `T.PRIVATE = PRIVATE`:

```text
Stealth mode, the same in every addon. All of it does nothing while Stealth is off.
  T.Stealth()          true while Stealth mode is on
  T.HiddenAccount(n)   true when `n` (an @name, or text that starts with one) is hidden now
  T.Account(n)         `n`, or "Hidden" while it is hidden
  T.Scrub(text)        text with every hidden account and character written as "Hidden"
  T.Secret(text)       `text`, or the mask while gold amounts are hidden (for gold written
                       without T.Gold)
  T.OnStealth(fn)      fn(on) runs each time Stealth mode is turned on or off
```

Above `function T.ChatLevel(feature)`:

```text
Chat: every line an addon prints starts with its name in violet, "[Guild Toolset] text".
Chat messages levels. A line with a `kind` ("imp" for important, "minor") follows
the player's level for its feature, then for this addon, then for all Fury addons
(All / Important only / None). A line without a kind (the answer to a command you typed or a
button you clicked) always shows. With "Important notices as pop-ups" on, an important line
also shows as a small pop-up. `feature` is a short id the addon picks ("food", "bank").
kind "alert" is an important line that the addon already shows on screen itself (no pop-up).
```

## ThemeConfirm.lua

Above `local confirmNames, confirmCount = {}, 0`:

```text
Confirm pop-up: a title, a text, a button that does it and Cancel. Nothing that reloads the
UI, logs out or can't be undone runs without one. `yes` is the text on the first button
(default "Confirm"); onNo is optional and runs on Cancel. Drawn in Fury Night colors,
Enter answers yes and Esc cancels; kind "danger" paints the yes button red (kick, delete).
In gamepad mode the game's own pop-up is used, as before.
```

## ThemeBoxes.lua

Above `local BOX_TIP = GetString(SI_LIBFURY_CLICK_TO_OPEN_OR_CLOSE_THIS)`:

```text
Settings boxes (from the Guild Toolset): every feature sits in its own box that
opens and closes (a LibAddonMenu submenu, closed at first). Each header starts a box that holds
the controls under it, up to the next header; a header with sub = true stays inside the box as
a small heading. A section that already is a box stays one, and a header with no controls under
it stays a plain heading. What comes before the first header stays open, on top.
  Boxes are sorted A to Z. A plain heading splits the page: boxes are sorted on each side of
  it, never across it. fixed = true on a header or box keeps that one where it is. Pass
  keepOrder = true when the order matters for the whole page (steps you do in order).
  state = function() return true/false end on a header or box adds "on" or "off" to its name.
  group = true on a header makes it a group heading: it stays a plain heading and the
  boxes under it, up to the next group heading, are sorted A to Z among themselves.
Only where the controls sit changes: the saved settings stay the same.
```

Above `function T.AddonSwitch(name, parent, before, min)`:

```text
The settings page's own title: the addon's glyph in violet and its name in the same
Prose Antique as the windows. Call it with the panel LibAddonMenu's RegisterAddonPanel returned.
A drop-down with the installed Fury addons that have settings, A to Z; picking
one opens its settings. `before` runs first (closes the window the drop-down is in). Hidden
while fewer than two addons are listed. Fill it again with button.Fill().
```

## ThemeMore.lua

Above `local TOGETHER = {`:

```text
Adds the section to the end of a LibAddonMenu options list: the lines, and a button per addon
that opens its ESOUI page (the game asks before it opens a web page).
"Better together", the box above More from Fury: what this addon and each other
Fury addon add to each other, with a ticked box when both are installed. Only links that
work today are listed. An addon with no ESOUI page yet is only listed once it is installed.
```

## SettingsRows.lua

Above `if W.walk and option.type == "checkbox" and (Suggested(option) or`:

```text
"suggested" after the name, in a walkthrough only. A word, not a color alone.
Set before the row is measured, so a name that wraps gets its full height.
A suggestion that can change is measured with the word on it, so the
row is tall enough either way; the check box's refresh sets the real text.
```

## SettingsMenu.lua

Above `local MENU_FIRST = 16`:

```text
The menu rows you see first are made at once, the rest (below the fold) a few
per frame. Before, every row was made in the click that opened the window.
The rest are made one row per step by a LibAsync task, which does as many steps in
a frame as this computer has time for. A row made that way stays hidden until the
last one is made; Filter then lays them all out.
```

Above `local function JumpLink(W, parent, text`:

```text
A menu with 3 or more group headings
gets a "Jump to" row under the search box, one text link per group, the same look as the
Jump to row on the game's settings page. A click scrolls the menu so that group's
heading sits at the top. A search that hides the group is cleared first.
```

## SettingsWindow.lua

Above `function T.SettingsWindow(options, opts)`:

```text
Settings window: the addon's whole settings page in a Fury window of its own, with a
menu on the left. Built from the same option list LibAddonMenu shows (after T.Boxes and
T.MoreOptions), so the two always hold the same settings and change the same saved values.
Every box is one entry in the menu; clicking one shows its settings on the right. Entries keep
the order of the page (A to Z, fixed ones where they are). An entry whose header has `state`
says "On" or "Off" in words beside its name. A search box on top keeps only the entries whose
text, settings, tips or notes hold the words typed.
  local sw = T.SettingsWindow(options, { panel = panel, title = ..., version = ... })
  sw:Show(), sw:Hide(), sw:Toggle()
panel: the LibAddonMenu panel, so its page redraws after a change made here.
start: what a Start here button in the title bar opens (no button without it).
The window as the addon's main window (Start here and settings in one):
about: { ["Box name"] = { { title = "..." (optional), lines = { "...", ... } }, ... } } puts what
  the feature does on top of its page, its settings under it, and leaves out the settings
  page's own untitled notes and "What it does" notes, so nothing is said twice.
overview: { intro = "...", sections = { { title = "...", lines = {...} }, ... } } adds an
  "Overview" entry at the top of the menu.
gear, gearTip: the gear left of the close button (normally the game's settings page).
Supported option types: checkbox, slider, dropdown, editbox, button (width "half" pairs up),
description (with title), header (a small heading inside an entry) and submenu (an entry).
Steps = { { title, note, intro, controls = { options as above } }, ... } turns the
window into a first-time walkthrough instead: one step at a time, no menu, with Back, Next
and Skip at the bottom. note = a line in the warning color at the top of that step;
intro = plain words under it. A description whose text is a function is refreshed with
the step. onDone() runs when the walkthrough closes (Close, Skip, the X, Esc or sw:Hide()).
sw:Show(1) opens it on step 1, or for a new player (T.OpenGuide) on the step they stopped at.
A Start here guide (dots = true) also has:
dots: one dot per step under the title bar, a click goes there. Skip ends the guide for good (T.GuideDone), the X and Esc keep the step.
video: a link; Watch the intro video is then the last button of the first and the last step.
step.idea: the big line under the title. note is then a quiet line at the bottom.
option.hint: a small line under a check box, slider, list, edit box or button (walkthrough only).
  A button with a hint stands on its own line.
description color = "GOOD" (a theme color's name). type "recap", rows() = { { label, on }, ... }: what is
  on and off, in two columns; always the same rows.
title, note, idea and hint may be a text, a string id or a function.
T.WalkAway(sw, open, window): puts the guide away for a button that opens something, and brings it back
  on the same step when open's back() is called or when window (a control, or a function that returns
  the open one) closes. When it closes because you go to another game screen, the guide stays away.
  onDone does not run while it is away.
T.Guide: Text, List, Word, Know, Heads, Remember, Welcome(title, idea, will, more), Recap(steps).
  Recap lists every check box of the steps; recap = false on an option leaves it out, a text is its
  short name.
```

New players and Start here (ThemeGuide.lua; Albert, Dec 2026: only for new installs):
T.KeepGuide(isNew), once the addon's saved settings are there, says that it has a guide. isNew starts
`T.saved.furyGuide = { step, steps, title }`. It is there until the last step has been shown or "I know my way
around" (T.GuideDone). Who had the addon before has none, so nothing changes for them. An addon without a
guide never calls it.
While it is there: every T.StartButton is bright with a soft light and says "Continue: step 2 of 7" after step 1
(T.KeepStart does that for a button made another way), and the settings window has a row on top, when its
opts.start is a function. "I know my way around" is in that row; Skip in the guide does the same. Everything under the title bar hangs on W.frame, which starts lower while the row shows.
The bright button keeps one width, because the addon icons in the title bar are counted once, from its right end.
To see it: `/script LibFury:NewGuides()`, then /reloadui.

## ThemeLists.lua

Above `T.ARROW = "  |t14:14:EsoUI/Art/Miscellaneous/list_sortDown.dds|t"`:

```text
The Lists part sits above the Command Center's early way out below, so the
Command Center gets these helpers too (its Inbox uses them).
Lists: one way to filter, search, sort and select in every Fury list.
Taken from Fury's Guild Toolset 2026.12.11.08.
Everything here is new: nothing an addon already used was changed.

Drop-downs. A filter is a button that reads "Label: value" with an arrow and opens a menu;
the pick is marked with a ticked box, never by color alone. choices = { { id =, label =,
text = (optional: the menu line, e.g. with a count) }, ... }, "All" first, then A to Z.
  local drop = T.DropDown(name, parent)
  T.SetDrop(drop, { prefix = "Guild: ", choices = list, value = saved, tip = "...",
                    multi = true, onPick = function(value) saved = value; Refresh() end })
With multi = true several lines can be ticked: value is then the first choice's id ("All")
or a set { [id] = true }. T.IsPicked(value, id, allId) answers for both kinds of value, so
a saved single pick from an older build keeps working.
T.LayoutBar(bar, left, right) puts filters on the left and actions on the right.
T.SearchBox(...) is the search box with its X; T.SearchRows and T.SortRows do the work.
T.Selection() keeps rows picked with Ctrl-click and Shift-click, by key (an @name), and
T.Paced runs an action on several of them one at a time.
```

Above `function T.ShowChoices(anchor, choices, value, onPick, opts)`:

```text
Opens the menu under `anchor`. opts.allId: the "All" choice (default: the first one).
onPick(value) gets the id, or for opts.multi the new pick.
With opts.multi every line is one of the game's own menu check boxes, and
those do not close the menu: tick as many as you like, click anywhere else to close it.
(Before, the menu closed after each tick and was meant to come back by itself; it did not.)
```

Above `function T.SortRows(rows, getValue, descending)`:

```text
A sorted copy of rows. getValue(row) gives the cell (text or number). Empty cells go last
either way, and rows that tie keep their order.
Only
added: getValue may give a second answer, the cell's own sort value (a time stamp for a
date or an "ago" text, a level for a word). When it is there and the cell isn't empty, the
rows sort by it: a number as a number, a text as a text.
```

Above `T.SELECT_ON = PICK_ON`:

```text
Rows picked with the mouse. Ctrl-click adds or removes one row; Shift-click takes every
row from the last one clicked to this one. Rows are kept by key (an @name), so the
selection stays while the list is scrolled, sorted or searched.
  local sel = T.Selection()
  if sel:Click(key, keysInTheOrderShown) then Redraw() end   -- true: Ctrl or Shift was held
```

## ThemeAddon.lua

Above `function T.SlashWord(word)`:

```text
The same words after every Fury
command: settings, start, help, move. An addon calls T.SlashWord for a word it doesn't
know itself: `if T.SlashWord(word) then return end`. "move" opens Move my windows;
"settings", "options" and "config" open the addon's settings (cfg.settings). Returns true
when it did something.
```

Above `function T.SavedVars(svName)`:

```text
Saved settings, the standard way: call it in the addon's EVENT_ADD_ON_LOADED (never before) with
the name from the manifest's ## SavedVariables line. One set for the whole PC, as before.
Builds up to November 2026 kept their settings at the top of the file: they are moved into
place the first time, so nothing is lost. The second result is true on a brand-new install.
```

Above `function T.BackToGame()`:

```text
These helpers sit above the Command Center's early return below, so the
Command Center gets them too (they were after it: CC's T had no BackToGame or AddMover).
Back to the game. After a pick in a menu on the HUD, or once a chat box an
addon filled is sent or dropped, the cursor goes away and you play on, as when you close a
window. It uses the game's own check: nothing happens while a window, a menu screen or the
chat box is open, so a pick made in a window keeps the cursor. Without this the game often
left the cursor up, because it only puts it away when the mouse is over no window at all.
```

Above `function T.AddMover(set) L:AddMover(ADDON_NAME, set) end`:

```text
Move my windows: one screen for every Fury window on the game screen, shared
by all Fury addons. See LibFury:AddMover in MoveWindows.lua.
  T.AddMover(set)     once while the addon loads; set(on) unlocks (true) or locks (false)
                      every window this addon has on the game screen
  T.StartMoving(back) the "Move my windows" button; back() runs after Done or Esc
  T.IsMoving()        true while that screen is up
```

Above `local MENU_ENTRY = { name = MENU_NAME, glyph = GLYPH, open = MenuOpen, settings = MenuSettings, priv`:

```text
Fury's Command Center (FurysCommandCenter) lists the installed Fury addons. It is optional:
 this addon puts itself on it when it is installed, and nothing here runs when it
is not. The retired Fury's Addons Menu is no longer looked for. The addon's own tiles for
the Command Center are registered in its own file, not here.
```

Above `function T.TitleIcons(win, rightOf, start, reserve)`:

```text
The other installed Fury addons as a row of small icons in a window's title bar, between its
name and its version. `rightOf` is the leftmost control on the right side of the title bar,
`reserve` extra width to keep free left of it, `start` the Start here button when T.StartButton
did not make it. Call it after T.SetTitle. The Command Center draws them when it is installed;
without it the library draws them itself (before, the title stayed as it was).
```

## MoveWindows.lua

Above `L.movers = {}     -- { id, set } per addon, in load order`:

```text
Move my windows

One screen to place every Fury window on the game screen against each other, whichever addon
it belongs to. Each addon hands over its windows once while it loads (T.AddMover). Any addon's
"Move my windows" button (T.StartMoving) closes the menus, puts up the game screen with the
cursor (the game's own "hudui"), unlocks the windows of every addon and shows a banner with
Done. Done, Esc or the cursor key lock them all where they are, then back() runs, so the
settings you came from open again. An open Tank, Healer or DPS Toolset window closes first (Roles.StepAside) and comes back too. Opening another menu instead (inventory, map...) only locks
them. An addon can add its own button to the banner (LibFury:AddMoveButton).
```

Above `local savedHidesAutomatically`:

```text
Cause, in the game's own scene manager (ingamescenemanager.lua): leaving a menu for the cursor
screen ("hudui", the base scene while the cursor is on) counts as going back to the game, so
ConsiderExitingUIMode turns the cursor off and shows "hud". The click's mouse-up over the empty
screen does the same (OnGlobalMouseUp). Both only happen while hudUISceneHidesAutomatically is
true, the switch the game itself turns off for screens that must keep the cursor (housing
editor). So it is off while the move screen is up and back as it was after. Only the flag is
set: no scene is shown from here, nothing watches or repeats.
```

Above `local function TakeKey()`:

```text
The game handles Esc and the cursor
key on the game screen in more than one way, and some of them never close "hudui" the normal
way, so the screen could end half way. Now Esc and the cursor keys are taken first while the
screen is up: one press locks every window, Fury's and the game's, and goes back to the
settings you came from (as Done does). Esc still closes an open pop-up first.
Only the key presses are taken. The .01 watcher on the plain game screen
("hud") put the cursor screen back from inside the game's own scene change, which started the
same change again, over and over (call depth error, then Error 318 from the cursor calls).
Never show a scene from inside a scene's StateChange callback.
```

## Roster.lua

Above `local Chars = {}`:

```text
Characters, one list for every Fury addon.
The game only tells an addon about the characters of the account you are on. The library reads
that list once at login and keeps it in its saved settings, so every Fury addon reads the same
list, and the characters of your other accounts are known from their last login on this PC.
  LibFury.Chars.List(account)   the characters of "@account" (yours when left out), in the
                                game's order: { { id = "<character id>", name =, gender =,
                                level =, classId =, raceId =, alliance = }, ... }. Read only.
  LibFury.Chars.Accounts()      every "@account" seen on this PC, A to Z
  LibFury.Chars.Find(id)        that character's entry and its "@account", or nil
  LibFury.Chars.Name(id)        its name, or nil
Rule for this part: only add.
```

## Stealth.lua

Above `L.MASK = "•••"`:

```text
Stealth mode

For classes, streams and screen sharing: one switch that, in every Fury addon at once,
  - hides the addons that asked for it (LibFury:New{ private = true }): their windows close and
    won't open, their chat lines and alerts stay quiet, and Fury's Command Center leaves them
    off its strip, title bars, Bridge and inbox;
  - writes the accounts and characters you list ("Hidden accounts") as "Hidden", or leaves
    them out of lists;
  - writes gold amounts as ••• (unless you turn that part off).
A small "Stealth on" badge stays on screen while it is on. The switch: its key (Controls >
Keybindings > Fury's Addons), /furystealth, /fury stealth and the Command Center's settings.
What you list is kept only in this library's saved settings, on your PC.
Off means off: until Stealth is first turned on, nothing here is built and nothing runs.
```

## KeysPage.lua

Above `local KEYS_PAGE = "Fury's Addons"`:

```text
A "Fury's Addons" page in the game menu's Controls, next to Keybindings
(and Addon Keybinds, when libAddonKeybinds is installed). It shows every keybinding category whose
name starts with "Fury's ", each under its own heading, and those categories leave the other
pages. Built the way libAddonKeybinds builds its page: one more Controls panel that shows the
game's own keybindings list, filtered.
```

## JumpIcons.lua

Above `local JUMP_ICON, JUMP_GAP = 30, 2`:

```text
Jump icons: the other Fury addons as small icons between a window's name and its version,
built the first time the window shows. Left-click opens the addon, right-click its settings.
  [glyph] Title  [icons]  v1.2.3  [Start here]  . . .  [search]  [gear]  [X]
opts as for a host's TitleIcons: skip, label, version, rightOf, reserve, start.
```

Above `-- The installed Fury addons, A to Z`:

```text
One product

What used to need Fury's Command Center, or was done once per addon, for any two or more Fury
addons: the row of jump icons in a title bar, /fury, one welcome line and one stack of alerts.
The Command Center stays the upgrade (strip, Bridge, inbox, tiles): with it installed, the
icons and /fury are its own, as before.
```

## AlertStack.lua

Above `local ALERT_ID = "LibFuryAlerts"`:

```text
The alert stack (T.Alert): the alerts of every Fury addon in one place, the newest on top at
full size, up to three lines, each with its addon's icon and name. Older lines sit lower,
smaller and fainter; a fourth alert pushes the oldest out; an addon's new alert replaces its
own earlier one. One position for all, moved in Move my windows. The mouse goes through it.
```

## SelfCheck.lua

Above `local function CheckVersion(n)`:

```text
/fcheck, a self-test of the whole set. Lists LibFury and every Fury
addon in the AddOns folder with its version, and says which are turned off, which did not load,
and what each of those is missing (a library that is not installed, turned off, or too old).
"Loaded, but did not start" = the game loaded it but it never called LibFury:New, which is what
a Lua error in its first lines looks like. In Stealth mode the private addons are left out.
LibFury:Check() returns the rows and the number of problems for an addon that wants to show them.
```

## Invite.lua

Above `local I = { hosts = {}, panels = {}, watchers = {} }`:

```text
Auto invite: invite by code, once, for every Fury addon.

Anyone who types your code in a chat you listen in (your guilds, officer chats with their
guild, and public chat if you tick it), or whispers it to you, gets a group invite while you
lead the group or are solo. Fill to says how far it goes. Until now this lived in Fury's Guild
Toolset (Events, "Auto group"); it moved here so Fury's Quality of Life can show it too
without the Toolset. Both show the same panel and share one setting and one listener.

An addon that shows it:
  LibFury.Invite:AddHost({ name = "Guild Toolset", active = function() return on end,
      chat = function(text, kind) ... end, open = function() ... end })
    active  true while that addon's Auto invite is turned on (its setting)
    chat    prints one line as that addon (kind "minor" or nil); the first active host prints
    open    shows that addon's Auto invite page (the Command Center tile uses the first one)
  LibFury.Invite:HostChanged()        call after a host's active changes
  LibFury.Invite:SetEventSource(fn)   fn() -> nil or { title =, size =, minCP = }: a pasted
                                      event (Guild Toolset); adds "The event's group" to Fill to
  LibFury.Invite:Seed(t)              first-time settings from an older home (Guild Toolset)
  LibFury.Invite:Panel(T, parent, name, opts)   builds the panel with that addon's look
  LibFury.Invite:OnChange(fn)         fn() after any change (tab titles and the like)
Settings are kept in LibFury_Saved.invite, once per PC. Being on is never saved: it starts
turned off at every login and /reloadui, and turns off when you leave the group.
```

Above `local function Ads()`:

```text
Code ad: the line Copy code ad puts in the chat box. {code} is swapped for the code.
More than one. Saved in .ads (a list, in the order made) and .adPick
(the one Copy code ad uses). The one older .ad becomes Ad 1; .ad itself is left as it was.
Ad(), AdText() and SetAd() work on the picked ad, as before (only added).
```

Above `local GEAR = "EsoUI/Art/ChatWindow/chat_options_%s.dds"`:

```text
The game's Group page: one button at the top right while Auto invite is turned
on in an addon. Click turns Auto invite on or off; the gear opens Auto invite. It is a top-level
control of our own, only anchored to the game's list and shown with its fragment: nothing is
parented to or changed in the game's window.
```

## Ready.lua

Above `local R = {}`:

```text
"Before the pull", one Command Center tile
for the role toolsets (Healer, Tank), registered by the first one that asks. It lights only out
of combat while you wait in the group finder, or while you are in a group inside a dungeon or
trial, and names what is missing: food or drink, a mundus stone, empty skill slots on a bar you
use, empty champion slots. Anywhere else it stays dark and costs a combat check.
```

Above `local XP_BUFFS = {`:

```text
Buffs that raise experience gained last as long as food and some come from a
drink, but they are not food. The game's ability ids for: Psijic Ambrosia, experience scroll,
anniversary cake, the three Crown experience scrolls, Mythic Aetherial Ambrosia, Aetherial
Ambrosia, and the Jester's Festival experience pie.
```

## Roles.lua

Above `function Roles.Pick(fights, from, to, field)`:

```text
One fight, every side. A toolset may give Register a `fight` function:
  def.fight(from, to)  the lines (texts) of its own saved fight whose END time stamp lies
                       between from and to (seconds, GetTimeStamp), or nil when it has none.
  LibFury.Roles.Pick(fights, from, to, field)   the record in a list whose rec[field] lies in
                       that window, the closest to its middle; nil when none does.
  LibFury.Roles.Sides(role, stamp)     for the fight a toolset is showing (the time stamp of
                       its end): what the OTHER installed toolsets saved about the same
                       fight, as { { role =, title =, lines = { ... } }, ... }.
```

Above `function Roles.OpenFight(stamp, seconds)`:

```text
  def.open(from, to)   opens that toolset's Fights tab on its saved fight in the window; true
                       when it had one.
  LibFury.Roles.OpenFight(stamp, seconds)   opens the report of the fight that ended at that
                       time stamp, in the toolset of your role first; true when one toolset
                       had it. When the caller only has the fight's start, it gives the
                       length in seconds too and the search widens by it. For another
                       addon's "open this fight" link.
  LibFury.Roles.Build()   the name of the Armory Toolset build that is loaded now, or nil
                       (Armory Toolset is optional).
```

Above `local ROLE_LETTER = { tank = "T", healer = "H", dps = "D" }`:

```text
  def.card()           this toolset's newest Qualification Card of the account that is logged
                       in: { tier = 1..3, time = stamp, code = "...", verify = "/fdps verify" },
                       or nil when there is none.
  LibFury.Roles.CardLines(T)   with two or more toolsets here: a title and one line of text for
                       each installed role (its level, date and the check command), for the
                       Test tab of every toolset: { title = "...", lines = { ... } }. Else nil.
One check code for all roles: the newest card of each role in one code,
"T:code/H:code/D:code". Every role toolset's verify command takes it; a part whose toolset is
not installed says so. def.check(code, account) -> the text that toolset shows for one code.
```

Above `function L.Clock(ms)`:

```text
The plumbing of the qualification tests
was written out three times, once in each role toolset. It lives here once now. Each toolset
keeps what is its own: its key, what it packs into a code, its checks and its card.

  LibFury.Clock(ms)                      "m:ss"
  LibFury.Roles.TrimCards(cards, field, keep)
                       cards = newest first. Cards marked with `field` always stay; of the
                       rest, the `keep` newest stay.
  LibFury.Roles.Code(key)                the verify code of one toolset. key is that toolset's
                       own secret word, so the codes of old cards stay valid. Returns
    .Minutes(time)       minutes since 2026-01-01 00:00 UTC, 22 bits
    .Time(minutes)       the other way
    .Make(a, number, account)   a = the toolset's own packed number (under 2^40). Gives
                         "XXXXXX-XXXXXX-XXXXXX": a, the card number, the account, a check.
    .Read(code, account) -> a, number   or   nil, "length" | "letter" | "mismatch"
```

Above `local Roles = { order = { "tank", "healer", "dps" }, list = {}, rows = {} }`:

```text
Role toolsets: Fury's Tank, Healer and DPS Toolset tell the library that they
are here, so two or three of them can act as one.
  LibFury.Roles.Register(role, def)   role = "tank", "healer" or "dps"
                                      def = { show = function() end, hide = function() end,
                                              refresh = function() end }
  LibFury.Roles.Row(T, win, role)     a row of role tabs on top of a toolset's window, made only
                                      when two or more toolsets are here: a click on another role
                                      puts this window away and opens that toolset's window.
                                      "Follow my group role" sits at its end.
  LibFury.Roles.Follow()              true when "Follow my group role" is on and two or more
                                      toolsets are here: every toolset then shows its boxes only
                                      while your group role is its role.
Rule for this part: only add.
```

## Characters.lua

Above `local CHAR_SKIP = { charSettings = true, version = true, dataVersion = true, moving = true }`:

```text
Characters: "All characters" or "This character only" for an addon's settings,
one piece for every addon that offers the choice.
  local sv, chars = LibFury.Characters(T, shared, { title = "Fury's DPS Toolset",
                        keep = { "cards" }, panel = function() return settingsPanel end })
  shared = what T.SavedVars gave. sv = this character's own copy when it picked "This character
  only", else shared. keep = tables that stay shared whatever is picked. Call it once, when
  the settings load, before the defaults are filled in.
  chars.IsOwn(), chars.Set(true/false) and chars.CopyToAll() ask first; Set reloads the UI.
  chars.Controls() = the two settings rows (drop-down and "Copy to all characters").
Rule for this part: only add.
```

## RoleBox.lua

Above `local RoleBox = { want = {}, claims = {} }`:

```text
Role boxes: the Enemy debuffs box and the Set timers box of Fury's role
toolsets, drawn by this one piece, and shown once however many toolsets have them on.
  local Refresh = LibFury.RoleBox.Debuffs(cfg)     local Refresh = LibFury.RoleBox.Sets(cfg)
  cfg = { name = control name, role = "tank"/"healer"/"dps", T = the addon's Theme,
          on = function() -> the box's switch,  when = function() -> its "when it shows" rules,
          moving = function() -> boxes are being moved,
          makeBox = function(name) -> { win, box, Place(), Show(shown) },
          label = function(name, parent, size, color, align) -> label,
          own = function() -> { [debuff name] = true } your bars give (Debuffs, optional),
          sets = function() -> { { name =, cd = seconds or nil }, ... } (Sets, optional: read
                 here from your worn sets when the addon gives none) }
  Refresh() builds the box the first time its switch is on, and listens only while it is on.
  LibFury.RoleBox.Claim(kind, role, fn)   an addon with its own box of that kind ("debuffs",
          "sets", "heavy"): while fn() is true, that box is the one shown.
  LibFury.RoleBox.Mine(kind, role)        true when this role's box is the one to show: a
          claimed box first, then the toolset of your group role, then tank, healer, dps.
  LibFury.RoleBox.SizeGrip(T, win, o)     a corner to drag while a box is being moved; o = { low, high,
          step, get = function() -> size, set = function(size), topLeft = true when the box keeps its
          top left corner instead of its middle }. Show it with grip:SetHidden(not moving).
Rule for this part: only add.
```

## Compare.lua

Above `local Compare = { rows = {} }`:

```text
Compare gear: save your numbers, change gear, see what changed. The same
part on the Setup check tab of every role toolset, with the numbers that role looks at.
  LibFury.Compare.Fill({ T = Theme, L = the tab's line list (Add, and Control for the buttons),
      role = "healer"/"dps", name = control name, parent = the control the buttons sit in,
      get = function() -> the saved numbers or nil,  set = function(saved or nil),
      redraw = function() })
  LibFury.Compare.Read(role) -> { { key, name, value, pct }, ... }   the numbers now
Names come from the game's own character sheet, so they need no translation.
Rule for this part: only add.
```

## RoleTest.lua

The Qualification test, its cards and their codes, once for Tank, Healer and DPS Toolset:

```text
  local Q = LibFury.RoleTest.New(A, o)
A = the toolset's own table: A.Theme, A.SV(), A.Msg(text), and with o.tick also A.Fight.Refresh(),
    A.ShowPage(tab), A.HidePage(), A.RefreshPage(tab).
o = what differs per toolset:
  name       start of every control name and of the timer's name
  command    slash command for the texts ("/fheal")
  key        key of the card codes (LibFury.Roles.Code); never change it, old codes would stop matching
  cards, count, kept, boxPos   names in the saved data: the list, the counter, the mark on a kept
             card, the place of the small box
  sizes, pack(card)    how many values each packed number can have, and the numbers of a card in that
             order. The second one is always the level (1 Basic, 2 Advanced, 3 Expert).
  says(...)  the lines a code stands for, from those numbers
  checks     { { ok(), yes, no, fail }, ... } what must be true before and during a test
             (RoleTest.House(no), RoleTest.ALONE, RoleTest.Log(no))
  tick(run)  looked at twice a second while a test runs; run = { armedAt } plus whatever the toolset adds
  elapsed(run)   seconds since the fight began
  soFar(run)     the test ended early (Stop or a fail): what it counted, read just before the test lets go of the
             fight. { ms, tier (0 = below Basic, nil = say nothing), effects = { { name, pct } }, Draw(lines), rec },
             or nil when the clock never started. The Test tab shows it; no card is made.
  texts      { started, waiting, stopped, failed, failedShort, notPassed, title, noCards } text ids
  width, buttons { { key, text, width, tip, click(card) }, ... }   the card window
  fill(lines, card, win)    writes the card
  discord(out, card)        adds the toolset's lines to the Discord post
  drawn      the drawn card (RoleCard.lua). With it, ShowCard opens the drawn card and the window o.fill writes is its
             page 2. { brand, spec(card), tips = { page1, page2, list, copy, close } text ids, copy(card) in place of
             the shared Discord post, page2 = { has(card), show(card, index, x, y) -> true when shown, hide(),
             center() } for a page 2 of the toolset's own }
             spec(card) gives { where, tiles = { { head, value, note } x 3 }, rowsHead, rows = up to 8 of { name, icon,
             share 0 to 1 (bar; also the value when there is no text), text, level 2 bright / 1 plain / 0 dim },
             valueWidth, rowsNote, why, checks (left out: the yes texts of o.checks) }
Without o.tick only the cards and codes are set up (Tank Toolset runs its own test).
What comes back: Start, Stop, Cancel, Fail(why), NotPassed(lines, rec), Passed(card, text), CanStart,
Running, Run, LastRecord; AddChecks(lines), AddResult(lines, more) for the Test tab; Cards, KeptCount,
ToggleKept(card) -> false when there is no room, TrimCards, AddCard(card), CheckText(code, account),
Verify(args); ShowCard(index), ShowLastCard, FillCard, AddHead, AddLevel, AddCode, ShowText, ShowBox,
HideBox, CopyCard(card); with o.drawn also ShowPage(1 or 2).
Rule for this part: only add.
```

## Text.lua

One set of text helpers for every addon. `Text.Clean(raw)` = a name from the game, formatted and
remembered (names repeat, so each is formatted once). `Text.Plain(text)` = without color codes.
`Text.Bare(text)` = without colors, icons and links, on one line (for searches and copied text).
`Text.Words(id)` = the words of a text id that lists them with commas; `Text.HasWord(low, id)` = one of
them is in the lower-case text `low`. Gear.lua keeps its own Clean: item names are read once and must
not fill the memory.

## Fight.lua: the enemy to read

`Fight.Target()` = the first living boss, or else a living enemy under the crosshair that can be
attacked. Tank, Healer and DPS Toolset all read this one, so they always look at the same enemy.
`Fight.BossNamed(name)` finds the boss unit by its cleaned name. `Fight.BOSSES` = "boss1" and up.

## Loadout.lua

What you wear and slot, read once for every Fury addon. Lists that come back are shared: read them,
don't change them.

```text
  Slot(slot, bar)   the ability on a slot, 0 when empty; a scribed skill gives its real ability
  EachSkill(fn)     fn(id, slot, bar) for each slotted ability, front bar first
  Key(fresh)        a text that is new when bars, worn gear, weapon enchants or skill points changed; in combat
                    it is read once a second, or now with fresh = true
  Cached(read)      a function that keeps what read() gave until Key() is new
  Sets()            your worn sets: { id, name, names, worn, least, max, all, perfected, bonuses, active,
                    timed, cd }
  Weapons()         { bar, slot, link, enchant, poison } per worn weapon
  GearCounts()      { total, notGold, under, noEnchant, noTrait }
  Stars()           your champion stars { id, name, tree }, and their trees
  Mundus()          the names of your mundus boons, and their ability ids
  BARS, WORN        the two bars; the 14 worn slots
```

How a set is counted: body and jewelry plus the better of the two bars (`worn`), a two-handed weapon is
two pieces, perfected and normal pieces count together. `least` is the count on the worse bar.
`all` and `perfected` hold the pieces as { body, front, back }. `names` has every name the pieces carry.
A bonus is { need, text, low, perfected, active, every, lasts }: `active` = you reach it, `every` and
`lasts` = the seconds in "for N seconds, once every M seconds" (English set text only). `timed` = a
reached bonus runs on a timer; `cd` = its cooldown when the text gives one.
Food is LibFury.Ready.Food().

## Fight.lua: effects on a unit

One read of a unit's effects serves every reader for 100 ms (the enemy under the crosshair: for that
frame), so the parts of a toolset don't each walk the game's list.

`Fight.Buffs(tag)` = the list: { name, raw, id, byMe, started, ending, stacks, icon, effectType,
abilityType, ... }. Its tables are filled again at the next read: read them, don't keep them.
`Fight.Names(tag, plain)` = { [name] = true }, a new table at each read, so it may be kept. `plain` =
written as set names are ("<<1>>"); in most languages both are the same.
`Fight.Find(tag, ids, mine)` = the newest effect with an id in `ids`; `mine` = only your own.

## Fight.lua: one fight, kept fights, loops

`fightBreak` feed: `fn(out, ms)`. `true` = you left combat, `false` = you were back within 3 s and the
same fight goes on. A third `true` = the last boss died, or one came back. For parts that stop counting during a break. Subscribe to `fight` as well: the
break is only told while someone reads the fight. The order is start, (true, false) ..., true, end.

`Fight.BossName()` = the first boss unit's name, or nil. `Fight.Record(rec, ms, zone, boss)` puts what
every kept fight starts with into rec: ended (GetTimeStamp), ms, zone, boss, build (the name of the
build you play). `Fight.Keep(list, rec, most, pinned)` puts it on top of a saved list and drops the
oldest past `most`; `Fight.Trim` does only the dropping. `pinned(rec)` true = never dropped, not counted.

`Fight.Every(ms, fn)` = a switch: `switch(true)` runs fn every ms, `switch(false)` stops it; switching it
to what it already is does nothing. All loops of all toolsets share one game timer, and there is none
while no loop is on. It looks once a frame which loops are due and runs them until a millisecond is used
up; the others go first in the next frame. So boxes that take long are spread over frames, and boxes
that return at once cost nothing extra. A loop may switch itself or others from inside its own function.
A loop that stops with an error does not stop the others.
A frame in which no loop is due costs one comparison (`soonest`). A box that is not made yet, because your role
doesn't need it, has no loop of its own: it asks for your role once a second (Toolset.lua, `ROLE_MS`).

RoleBox.Ahead(name, Make): the rows, bars and grid cells a role box needs are remembered as counts
(LibFury_Saved.boxParts, name -> most parts used) and made through L.Prebuild after a login, out of combat.
A box that needs more than ever before still makes the rest while drawing, and remembers it.

## Toolset.lua

The frame of Tank, Healer and DPS Toolset: everything the three do the same way. A main file fills its
own table A (name, version, title, Theme, defaults) and calls `LibFury.Roles.Toolset(A, o)`, which adds
the functions below to A, reads the saved settings when the addon loads, and starts the parts.

```text
o = what differs per toolset:
  key, role        "tank" / "healer" / "dps" (LibFury.Roles) and the game's role number
  short            the short name in texts ("Tank Toolset")
  slash, longSlash the two slash commands
  saved, cards     what T.SavedVars needs; the name of the card list, which all characters share
  only             ending of the saved "Only when my group role is ..." fields ("TankOnly")
  test, testTip, fightsTip   text ids: the name of the test ("Tank test"), its tip, the tip of the Fights button
  boxes, places    keys of the boxes with an "After a fight" choice; keys of everything Move my boxes places
  spots            { key = { name, low, high, corner } } for a box that shares a place under another name or
                   has its own size limits (Places.lua)
  fields           { part = { saved fields } } for a shared part with other fields than <part>On (AllRoles.lua)
  trkSound()       the sound of a tracker that drops
  video               a link: Watch the intro video in Start here (none: no button)
  steps, stepPicked   "Where are you?": { key, name, text, on = { fields it suggests } } three times;
                   what to draw again after a pick
  guide            { intro, sections, extra(win) } of "What each part does"; LibFury numbers the sections and
                   puts "The same in every role" before the last one
  alpha            { text, url } while the addon is still being tested
  fight, open, check   what the other role toolsets may ask (Roles.Register)
  help, commands   lines of the help list (text ids); { word = function(rest) } for words only it has
  prepare(shared, newInstall)   the saved table before "This character only" is looked at
  upgrade(sv)      old settings brought to today's fields
  loaded()         after the settings are there, before the settings page is made
  activated(first) at the first login screen; first = a new install
  heldChanged      what to draw when a box starts or stops staying up (else everything)

What A gets:
  about                        = o
  SV, Msg, Label, Bar, NewWindow, ShowWindow, Lines    settings, chat line, look
  OnRefresh(fn), RefreshAll    fn runs once after the load (one part per step) and at every settings change
  IsRole, RoleOk(field)        your role; may a part with this "only when" field run
  WhenOk(key, fighting)        may the box show now. Held(key): it only shows because it stays up
  MakeBox(name, key)           a box with the X, at its place
  HeldX(key, name, box)        the X alone, for a box made another way. CloseBoxes(), WatchHeld()
  LiveBox(key, ms, Build, Fill, Also)   a box drawn every ms while <key>On is on; Build runs the first time it is on in
                               your role, so until then Also(on) has no box
  PlaceOf(key)                 where a box is and how big (RoleBox.Place), its own place or a shared spot
  FirstPlaces, TakeSpots       the first places again; the shared spots start where this toolset's boxes are
  SetMoving, ToggleMove, ResetPlaces
  PickStep, StepSuggests, InAStep
  ShowGuide, HideGuide, ToggleGuide, ShowStart, ShowAlpha, ShowWalkthrough
  RunCommand(args), KnowsCommand(word)   the slash command; /frole uses both
  Option, Switch, Slider, SizeSlider, Choice, StayChoice, RoleSwitch, Off, When, Look, OptionBox,
  PlaceButtons, StepButtons, OpenSettings, WalkOption(field)   the settings page; A.SettingsPage() returns its boxes
  Walk                         what Start here is made of (W.Welcome, W.Step, W.Box, ...); A.WALK = { where, steps }
  Walk.Guide(def)              the seven steps every role has, made from def (texts in lang, boxes by key); returns A.WALK
  Trk                          its trackers (Trackers.lua)
  Check, NoFights              the parts of Setup, Learn and Fights every role has (Check.lua)
  TopOptions, StepsBox, BoxSwitch, PartBox, DebuffsBox, SetsBox, FightsBox, NamesOption, PlacesBox, CharactersBox
                               the settings boxes every role has (Options.lua)
  RolesBox, RolesReady, SamePlaces, AddLogSwitches   "All role toolsets" (AllRoles.lua)
What A must have itself: SettingsPage, WALK, and ShowPage, HidePage, TogglePage, RefreshPage(tab), which
Roles.Page makes for Healer and DPS Toolset. Tank's page is its own; it uses Roles.Tabs for the tabs.
```

The box rule, the same for every box: `<key>On`, `<key>CombatOnly`, `<key><only>` and `<key>Stay`.
Stay counts only together with CombatOnly: false = hide with the fight, 1 to 10 = stay up that many
minutes, true = stay up until the X, the close word or the next fight.

Names: a word two role toolsets use (a box, a tab, a heading, a switch) is a text of LibFury, with %s for the
role or the addon where one belongs in it. The release check (suite.py gate) fails a role toolset that has a
text of its own with the same words.

## Page.lua, Check.lua, Options.lua

Page.lua: `Roles.Page(A, def)` is the window: tabs, Overview, the buttons at the bottom, the pin. def = { card(card),
buttons }, both optional. The tabs Setup, Fights, Test
and Learn are drawn by A.Setup.Fill, A.Fights.Fill, A.Test.Fill and A.Learn.Fill, Trackers by A.Trk.Fill.
Check.lua: Gear, Compare, Ready, Text and Learn. Options.lua: the settings boxes.

`L.PageSearch(T, panel)` in Options.lua is the search box on every Fury settings page; T.StylePanel adds it once
LibAddonMenu has made the page. LibAddonMenu hangs every row under the one before it, so a row can't just be hidden:
the rows are read from LibAddonMenu's own list (panel.controlsToRefresh) at the first letter, and after each search the shown ones are hung under each other
again. A box is opened the way LibAddonMenu does it (box.open + box.animation). Boxes the search opened close again,
boxes the player opened stay open. The page is emptied of its search when it closes.

## Hud.lua and the boxes

The HUD of Tank, Healer and DPS Toolset. Every box is a piece, written once, and every toolset (a role) can show it.
`Hud.Add(piece)`, also `Roles.Pieces.Add`, puts a box in the list. A piece:

- key: the start of its saved fields (`key .. "On"`, `"X"`, `"Y"`, `"Scale"`, `"Lines"`, `"CombatOnly"`, ...); title, tip: text ids.
- first = { x, y }: its first place, from the middle of the screen, the same in every role, so like boxes sit on top of
  each other and only the one of your role shows. middle = true for a box that grows from its middle.
- lines: what it can show. A line is { key, name, tip, role = the role it was made for or nil, needs = parts of the
  fight counter }. What a line does depends on the box: value(T, A, now) gives a text and a color word, Draw adds rows,
  Find adds alerts. start = { tank = { line keys }, ... }: the lines ticked on a new install.
- needs: parts of the counter the box itself wants. defaults: more saved fields. walk: its settings that are also in
  Start here. low, high: the limits of its size.
- piece.Make(A, piece, o) builds it for one toolset, piece.Settings(A, off) gives { shows, look, groups }.

The settings, the Roles list ("Show it in"), the "Lines for" lists, Start here, the guide and Reset places all walk this
list, so a new box or line needs nothing else in a toolset. Write the functions after the table (`function box.Make`):
the code checker reads `Make = function(` in a table as a global.

`Roles.Hud(A, o)` adds the saved fields when a toolset starts, `Roles.HudParts(A, o)` makes the boxes. A box is built the
first time it is on in your role (or while boxes are moved), so a login makes none for the roles you don't play. The outline (L.sv.glow) is drawn by RoleBox.Glow around the box of the role. Its halo is T.Halo (ThemePaint.lua), eight pieces of Art/Soft.dds; the soft sides of a floating panel use the same picture. Reason: on Albert's PC (Jan 1 2027) every fade made with SetVertexColors on a texture without a picture showed at full strength, cause not found.

Whose settings: every option of a box belongs to the toolset whose page it is on. Until 24.07 `Share()` wrote each
change to the other two toolsets as well (a tank's "Only in boss fights" went with the healer's). A switch that makes
sense for all of them becomes a list of roles instead (`SwitchToList` in AllRoles.lua, once two toolsets are there),
so the page shows which roles it touches. The defaults of such a list, and of what the first box sets for every role,
keep the other roles as they are: the game's Defaults key is about one toolset. `roleList` marks a list whose closed
drop-down names its roles on LibAddonMenu's page too (T.StylePanel).

Lists with ticks on LibAddonMenu's page: after every change LibAddonMenu calls UpdateValue and SetEnabled on each list
again, and the game closes an open drop-down on both. `KeepOpen` (T.StylePanel) skips the call while the list already
shows the saved picks and is already on or off. Every Fury settings page gets it, Quality of Life's Traits to keep too.

The boxes: Alerts.lua (Alerts, Target warning, Combat warning: the same finders, `A.FindAlerts(box, now)`), DebuffBox.lua
(Enemy debuffs), Boxes.lua (Set timers, Group buffs, Meter, Resources and horn, Rhythm, Taunt list), Missing.lua (Missing your buffs), Keep.lua (What you keep up), Live.lua (Battle
Box), Trackers.lua (Your trackers). RoleBox.Debuffs and RoleBox.Sets are kept for the toolset versions before the shared boxes.

Target warning: the game does not tell addons who a mob is attacking. "In the fight" means the game says the mob is in
combat, or it has lost health. A taunt immune mob shows nothing.
Combat warning: the game sends its tips only when its own setting is on (Settings > Combat > Active Combat Tips). While
the box shows them, the game's own small tip is not shown.
Alerts, cleanse: a timed debuff with a status type (poison, disease, magic and the like) on a group member.
Set timers: the cooldown comes from the set's own text ("once every N seconds"); without that text a line shows how long
ago the set fired, or the shortest gap seen between two procs.

`Roles.Trackers(A, o)` parts: A.Trk is the box, the tab, what is read in a fight and the settings. The effects seen in the
last fight are one list for all roles (L.sv.trkSeen); the trackers are saved per toolset (sv.trackers).
A tracker's sound is its own (t.soundKey, a key of Hud.Sounds; Hud.SOUND when left out): TrackersTab.lua SetSound draws
the drop-down while t.sound is on, and ticking or picking plays it.
A tracker's triggers: the first is t.trig / t.trigIcon / t.trigSide, further ones are t.more = { { trig, icon, side } }
(TrackersTab.lua PickTrigger always writes a new t.more). TR.TriggerNow(t, skills) returns the state and icon of the one
with the most time left. In the box a row is the effect's own (bar and seconds); the trigger is an icon and seconds
after them, in a box TRIG_BOX_W wide.

### More lines: MeterLines.lua, ResourceLines.lua, AlertLines.lua

They load before the boxes and hand over lists (`Hud.METER_MORE`, `Hud.RES_MORE`, `Hud.ALERTS_MORE`) that Boxes.lua and
Alerts.lua add to their own. Fields of a line: `role` (whose own line it is), `also` (a second such role), `late` (everyone's,
but after the role's own). Every line can be ticked in every role.

Critical damage: `GetAdvancedStatValue(ADVANCED_STAT_DISPLAY_TYPE_CRITICAL_DAMAGE)` leaves out the 50% every character
has. MEASURED on a dummy (Dec 2026): it said 32 while critical hits did about 2.07 times a normal one, which is
1 + 0.50 + 0.32 + what was on the target. So `Roles.CritWithBase` adds the 50, and the cap (`Roles.CRIT_CAP`, 125) is compared with
the sum. NOT measured: that critical healing leaves it out too; the Meter's line assumes it.

## Now.lua

The numbers of the fight you are in, counted once for every box of every role. `Now.User(fn)`: fn(Want) says which parts
a toolset needs (`Want("taunts")`, `"levels"`, `"keep"`, `"healing"`, `"casts"`, ...); with no part wanted, nothing listens. The game's
overheal number and the synergies you take are read here too. After a fight the last numbers stay until the next one.

Hits blocked: the game sends a blocked hit with a value of 0 when a shield took all of it, so these are counted before the
values are looked at. Whether an attack can be blocked is not told to addons. An attack counts from the first time you block
it (kept until you log out or reload); its earlier hits in the same fight are added then.

## Charges.lua

Effects you build up and then spend on a skill. `KINDS` lists them with the ids of their effect on you: Crux 184220,
Seething Fury 122658 (Molten Whip 20805), Bound Armaments 203447 (skill 24165), Grim Focus 122585, 122586, 122587
(skills 61902, 61919, 61927; the last fires at 4). The same ids Quality of Life's stack tracker uses.

Which skills have to do with Crux is not listed: a skill whose own text names the effect (`GetAbilityName(184220)`)
does. Which of them spend it: in English the text says "consume"; in every language a skill is learned as a spender
the first time charges go down around its cast. Until then its casts wait in `maybe` and are counted when it is learned.
A skill whose text has the number 33 in the game's number color, and that spends, does damage per charge (`gain`).

The game tells the effect's change and the cast in no fixed order, so charges that fall up to 400 ms before a cast or
800 ms after it were spent by it. A fade is looked at one frame later, because an effect can fade and come back to
change its count. A fade within half a second of the effect's own end ran out. Nothing counts while you are dead.

Damage lost: the hits that carry the cast's name are added up until the next such cast; a cast with n of f charges did
(1 + gain x n) and a full one would have done (1 + gain x f). The time it takes to make a charge is not counted.
Corpses of the Necromancer are no effect and can't be read. Power Lash (Flame Lash) is not in: its id is not confirmed.

What held charges are worth (`Gives`): a slotted skill or bought class passive whose text has a sentence with "active
Crux" ("per active Crux", "for each active Crux") counts the Crux you hold; the first percent of that sentence is its
rate, and the sentence itself is shown under the line. English only: the other languages' words are not known here.
Each such effect is its own multiplier on damage taken, so it is shown alone and not added into Defense.lua.

`Charges.TakenLess()` gives Defense.lua what the held charges cut from damage taken right now (the `Gives` entries
whose sentence says "damage taken"): the part of a hit left, and the list with each value. Defense.Read keeps them as
`otherLeft` and `others`; Taken and ActiveLeft multiply by `otherLeft`.

`Charges.Report()` is what `Fight.Record` puts in `rec.charges`: per kind { key, name, full, most, looks, sum, cap,
expired, expiries, total, by = { { name, n, weak, zero, dmg, lost, at = { casts with 0, 1, 2... charges } } },
gives = { { name, rate, text } } }.
`Charges.Fixes(Add, T, rec.charges, role)` adds the lines of "What to fix"; `Charges.Draw(R, T)` is the line of What you
keep up, read from the effects on you, so it also shows outside a fight.

## Skills.lua

What your slotted skills and worn sets give, read from the game's own skill and set text, so there is no list of skills
or sets. Major and Minor effects are found by their names in the game client's language; the other words looked for
(heal, group, synergy...) are the MATCH_* texts. From both bars: heals over time, buffs for the group, debuffs, synergies
(up 20 seconds after each cast, the game's own wait for each player), sets that reach the group or the boss, effects of 8
seconds or longer, the finisher and the health it names, the cost of the most expensive ultimate, weapon enchants with
their cooldown (4 seconds, shorter by the Infused trait's own number) and poisons (a poison takes the enchant's place).
An effect counts as up when it is on you or on the boss and you cast it, or, for effects that never land on you, for the
skill's own duration after your cast.

Who gets a buff (Dec 30, 2026): `S.OnlyYours(text)` reads each sentence for effects that only you get (English only).
row.givers = the skills and sets that give it to the group, sk.yours = something in use gives it to you alone.
`S.ForOthers(sk, row, now, target)` is for the tests: a buff given both ways counts only from a cast of the group skill,
for that skill's duration (Revealing Flare's Major Protection hides a group ultimate's). The boxes still show every row.
A worn set that helps "group members not wearing" it (Lucent Echoes) never puts a buff on you. `S.SetsForOthers()` finds
them, `S.HelpsOthers(set)` says whether one works now (pieces on the bar you hold, health above the % its text names), and
`S.Up` marks its row up then, so the boxes, the kept fights and the Healer test agree. The Tank test asks both itself.

## Fights.lua

The Fights tab of every toolset: one list of kept fights, the row of buttons (Keep, Name, Post, Delete), and the parts a
toolset adds with A.Fights.parts. A role can show the parts of another role ("Parts of a fight"): then that toolset reads
the fight too, by the rules of the toolset that keeps it. Fights are found again by the time they ended.

## Defense.lua

Your mitigation: resistance and the cap, block, the champion stars and the Major and Minor effects, for the Meter, the
Setup check and the Tank test.

Every part is its own multiplier (2026.12.27.13). Measured in an encounter log of Dec 6 2026: with Major Protection up,
Minor Protection cuts a hit by exactly 5% more (5342 to 5075, 3002 to 2852); added together it would be 5.6% or more. The
10% every player character has comes from the game's patch notes (Update 29, hard coded in Update 45). It is always on, so
no fight can show it. Aegis works against the monsters of dungeons, trials and arenas only: the page and the meter count
it everywhere, ActiveLeft ("If base only") only there. s.protection and s.aegis are plain sums; use the ...Left values.

Above `local CP_STARS = {`:

```text
Champion points: the defensive stars you have points in. The value of each comes from the
game's own text for that star at your points (the number before the last "%"), never from a
table here. A slottable star only counts while it is slotted. A star whose text says it works
against players only is not counted (this page is about PvE).
  kind physical / spell: that damage type only;  hit: every direct single-target hit from a
  mob, like the 100,000 hit below;  area / overtime: area or damage-over-time attacks only (not
  in the 100,000 hit);  stat: already inside your resistance or crit resistance numbers.
Found by the star's id, which is the same in every game language (ids read from
the game with GetChampionSkillId, 2026-12-21). By English name none was found on a German,
French, Spanish, Russian, Japanese or Chinese client, so every number left the stars out.
```

Above `local CP_WAIT = 10000          -- ms between two safety reads out of combat`:

```text
Your champion points are read when they can have changed, not every 2 seconds:
when you commit points or change the champion bar, load an Armory build or arrive somewhere,
and every 10 seconds out of combat as a safety net. Never during a fight (the game does not
let you change them in combat).
```

## Taunts.lua

The taunts of you and the other tanks, for the Taunt list, the Battle Box, Alerts, the Tank report and the Tank test.
The game sends an event when an effect starts, refreshes or ends on any unit, with that unit's id and name. It listens
only for the Taunt effect, the Taunt Counter and Taunt Immunity. How long a taunt lasts, the stacks and the immunity come
from the game each time, so a game change needs no update here.
Area taunts may put a taunt effect with an id of its own on the mobs. An effect of yours that the game marks as a taunt
(ability type "set target") with an id not known yet is learned and kept (L.sv.taunts).

Above `local fight = { startMs = 0, endMs = nil, taunts = 0, misses = 0, mobs = {} }`:

```text
Fight summary for the tank page (Page.lua) and the Battle Box, kept only while "Track fights for
the page" or the Battle Box is on.
One entry per mob you taunted in the fight: when you first taunted it, how long your taunt was
up, how often it dropped early and how often the mob went immune.
```

Above `local function Recalc(entry, now, from, minDrop)`:

```text
The clock of a mob is paused while your taunt is down on it and there is a reason it
is not yours to hold (entry.why): the boss is away, another tank holds it, you are dead, or
 it is taunt immune.
Paused time is not counted as taunt time missed (awayMs/awayAt) and is not a drop. Call this
after anything changes: a reason, or your taunt going up or down.
from: when the pause really began (may be earlier than now). minDrop: the time your taunt was
down before the pause is listed as a drop only when it is at least this long.
```

Above `local AWAY_AFTER_MS = 15000`:

```text
Some bosses leave the fight for a while (a phase) and come back, and some stay on the
boss bar while they are gone. The sign that works for all of them: nobody can hurt a boss that
is away, so its health stands still.
Once a second, for each boss you taunted: when its health has not changed for
AWAY_AFTER_MS, it has not hit you since its health last changed, and your taunt is down, it is
away from the moment its health stopped (or your taunt ended, if that was later). That time is
not counted as taunt time missed and is not a drop. A shorter stop is a lull in the fight and
counts as usual. When its health moves again or it hits you, it is back, and its taunt is down
until you taunt it.
```

Above `local function OnCounter(_, changeType, _, _, _, _, _, stackCount, _, _, _, _, _, unitName, unitId)`:

```text
The taunt counter stays on a living mob for a while after a taunt ends, and when another tank
taunts it, it goes up. When a mob dies, all its effects end at once: the counter ends together
with the taunt. That is the death signal that works for any mob, also one that is not under
your crosshair and not a boss.
```

Above `local entry = fight.mobs[unitId]`:

```text
For a boss, the fight summary marks it died only when the game says so
(boss bar or crosshair here, or the death event). The counter guess alone also
fires when a boss leaves for a phase or the group wipes.
Other mobs keep the guess, since some vanish with no death event.
```

## Places.lua

L.sv.places = { roles = { tank = true, ... }, spots = { name = { x, y, size } } }. In the ticked roles a box
takes its place and size from the spot of its name instead of its own saved fields, which stay as they were,
so an unticked role is back in its own places. A spot is always the top left corner, because the boxes differ
in size. The first role to join gives the spots their places. A character on "This character only" is never
linked. Two boxes in one spot would cover each other: RoleBox.Want and RoleBox.Mine let the one of your
role show (Yields).

## AllRoles.lua

The first settings box. A part is one or more saved fields (o.fields); a list of roles has a rule { Has, Get,
Set, Start } that says for one toolset whether it has the thing and turns it on or off there. The choices are
filled in at the first login screen (A.RolesReady), when it is known which toolsets are installed; then the
switch of a shared part in a toolset's own box becomes the same list. Start here keeps the plain switch.

## BattleHud.lua, BattleHudCard.lua, BattleHudScreen.lua

Battle HUD is one window for every role toolset that is installed: `Roles.BattleHud.Show(A)` (A.ShowBattleHud, the
`hud` word of each slash command, a button on the Overview tab and in the first settings box). It is made the first
time it opens, in the theme of the toolset that opened it. Nothing in it has saved fields of its own: it reads and
writes the same fields the settings pages do, so both always agree.

- The shelf (BattleHud.lua): every piece of Hud.pieces in three groups by what it is for (`piece.group` 1 to 3, or
  GROUP_OF by key; a piece that names none lands in the last), A to Z inside a group. Find keeps the boxes whose name,
  tip or one line has the word.
- Role icons (`B.Chips`): one icon for each of Roles.order, shown only for an installed toolset. `frame.Set(rule, what)`
  gives them a rule { Has, Get, Set } for one toolset: `B.FieldRule(field)` for an on/off field, `B.LineRule(key, line)`
  for a line of a box. A click sets it, then Roles.Refresh() and B.Redraw().
- The card (BattleHudCard.lua): the selected piece in the role you look at (`B.view`): Show it in, Only in combat, its
  size (the same place.SetSize as the settings slider) and its lines in the order of A.HudLines. What else a box can do
  is still on the settings page ("More options").
- The picture (BattleHudScreen.lua): GuiRoot scaled down. A mark for every box that is on in the role you look at, at
  place.TopLeft and the real size of the box (its window when it was made, else a guess from the ticked lines). A drag
  ends in `place.MoveTo(x, y, w, h)` (RoleBox.Place), which saves like a drag of the box itself, shared spots included.
  The marks come from the LibFuryOnDragControl template (mouse down, up and hidden).
- More options: the HUD boxes are no longer on the settings page (Options.lua A.PageOptions keeps them in
  `A.hudBoxes`, in the order of Hud.pieces). The card's button shows the box's controls as a one-page
  T.SettingsWindow (`opts.name` = its own window name, `opts.plain` = no step line, no website button); closing it
  (opts.onDone) opens Battle HUD again.
- Three ways of an alert: the pieces `alerts`, `warn` and `cross` share the shelf row of `alerts` (`B.WAYS`,
  `B.RowOf(key)`). `B.sel` is still the real piece; the card shows the three as rows in the place of "Show it in".
- A piece inside another box: `piece.Inside(A)` true = no box and no mark of its own (Rhythm with `rhythmInLive`:
  Live.lua adds `rhythmBox.Rows`). `piece.choice = { field, name, tip }` is one extra row with role icons on the card.
- Start here uses it: `B.Kits.Ask(A, index)` asks and turns a kit on, `B.Window()` is the window once opened (step
  two of W.Guide in Toolset.lua; Start here has seven steps, the third is "Rotation bar", made there by Rotation()).
- Rules and kits (BattleHudRules.lua): `B.Kits` is the block on top of the shelf, hidden while Find has a word. Its
  drop-down lists A.STEPS of the role you look at; a pick asks (T.Confirm) and then sets every field of that step and
  the steps before it to true, and sv.step. It never sets anything to false. `B.Rules` is a second scroll at the card's
  place, shown while `B.sel == "rules"` (the card hides when B.sel is no piece). Its rows come from AllRoles.lua:
  `Roles.SharedRules()` ({ name, tip, rule } for the role icons), `Roles.SharedAfterFight(o)` and
  `Roles.SharedNames()` (the settings page's own drop-down options, shown with T.DropDown).

## The rotation bar: the Rotation*.lua files

One more box of the HUD (key `rot`, so every role toolset has it), off at first. It never picks skills: it puts the ones
on your bars in the order they are due. Each file has one job:

- RotationOrder.lua decides, asks the game nothing and draws nothing. `Rot.Pick(setup, state, at)` = the next skill and
  why; `Rot.Ahead` plays that forward to get the coming casts. The order: heal when low, a resource
  builder when dry, a toggle that is off, your opener, buffs before the
  pull, what runs out within a second, ultimate, full charges, execute, a charge builder while
  the spender has too few charges, the first spammable (or a builder without one), a heavy attack when nothing can be paid. In the execute only the execute skill and the ones marked "also" count.
  When that skill needs a bar swap, a timed skill of the bar you are on that runs out within `groupMs` goes first (saved
  `rotGroup`, seconds, 0 = off), but never with more than a third of its time left: two short ones would keep you there.
- RotationJobs.lua: the first guess of a skill's job, what a job can't be, your saved setup, the opener's steps.
- RotationLight.lua: was there a light attack before a skill: hit, no hit, dropped (pushed out) or not pressed.
- RotationWolf.lua: the third bar (HOTBAR_CATEGORY_WEREWOLF). `Wolf.Skills()` gives its skills like `Track.Skills()`, with a
  first job by ability id (FIRST, 18 skills; an unknown one is guessed from its text). The slot's id changes: Pounce
  is Carnage within 7 m (NEAR), the ultimate is Rampage at a full Fury bar. `Wolf.KeyOf` gives the one they are kept
  under. `skill.shut` = the ultimate would turn you back: never asked for. Its setup is `saved.wolf` inside your
  setup, `own` in it = settings the werewolf has alone. `D.Setup(wolf)` picks; without wolf it is the bar you are on.
- `Track.Away()`: on any other bar (Volendrung, a quest's) the box hides. With every change of the kind of bar the last
  skill, the light attack and the lock are forgotten, so no time counts as lost.
- RotationTrack.lua reads the game into `state`, at most every 100 ms, only while a bar is on.
- RotationHold.lua: the three switches that drop a key press. The game's ZO_ActionBar_CanUseActionSlots is hooked the
  first time one is on. The game does not say which key it is asked for; the call's own trail has its name.
- `Rot.Card` = the cards and the SWAP tile for a strip drawn elsewhere (DPS Replay.lua); `Track.Potion` also tells drankAt.
- RotationPreview.lua: a made-up fight for the Preview button.
- RotationBar.lua draws (a key is written in the largest of BIG_SIZES that fits the icon; a bar swap is a
  tile that moves what comes after it to the right, since a swap takes no time of its own), RotationBox.lua ties it together (`A.Rotation`), RotationOptions.lua has the settings and the
  edges to drag, RotationSetup.lua, RotationSkills.lua and RotationGroups.lua are the My skills window (`Rot.Show(A)`).

The synergy and the potion (`Track.Extras`, off at first) are { what, name, icon, at, key, before }: they stand before
coming cast number `before` and, like a bar swap, cost no time. Albert, Dec 28, 2026: a potion can be drunk at any time,
even in a channel (Jan 1, 2027: not in the first second after a skill, the game refuses it: of 23 in his kept fights
none went off within 0.75 s of a cast, so `at` waits for that and `due` keeps its place); a synergy can be pressed during a skill and goes off when it ends; then light attack, then skill.

setup: { skills = { skill }, opener = { skill }, byKey, first ("dot", "buff" or nil), executeShare, ultAt (a number or
"off"), chargesAt, groupMs, healAt, beforePull }.
skill: { key = ability id, name, icon, where = { [bar] = slot }, job, dur (ms, 0 = no timer), ownDur (the game's), busyMs
(until the next skill can go off), line (its own execute share), cost (ultimate), charge = { key, full, most }, builds =
{ key, most }, also, free (never held back), ground, corpse (its text speaks of one),
onCorpse ("Only with a corpse up", saved.corpse[key]: counts only on the bar you are on and while state.dark[key] is not true) }.
A resource builder has refill = { pool ("any", "magicka", "stamina"), share }, a toggle is any skill with that job: toggle = true only
means the game marks it as one, for the first guess. It is on when its slot says so or its effect runs on you.
state: { now, combat, magicka and stamina (shares), on = { [key] = true } (toggles), bar, onlyBar (a one-bar build), ends = { [key] = ms }, charges = { [kind] = n }, ult, share (enemy
health), fall (share lost per ms), low, immune, broke = { [key] = true } (can't be cast now), dry (a skill you cast all the time can't be paid: only then a heavy
attack is asked for), opener (step), since (when you could cast, while you are
late: `Rot.Next` chooses for that moment, so the skill shown does not change while you reach for its key) }. onlyBar waits 3 s, because the game reports a locked bar after every swap too.
A cast mark: { skill, at, bar, lost (ms with nothing going), light, bash, swap, step }.
Saved, in rotSetups: by = { [all, a character id, or the ids on both bars] = { jobs, order, also, free, seconds, opener,
fresh } }, order (oldest first, 40 at most), last (a new one starts as a copy of it).

Measured (recordings, Dec 28, 2026): the wait all skills share is 1000 ms, and a cast or channel longer than that adds
its own time. A light attack does not start it. A skill pressed up to about 0.19 s early goes off when the wait ends.
A Crux from Cephaliarch's Flail shows 0.45 to 0.5 s after the key, so charges count from the cast for up to 0.9 s (ChargesOf).
A light attack pressed more than about 0.1 s before the shared wait ends is dropped when the skill's key follows, and a
skill goes off 0.1 s after its light attack at the earliest (nine kept fights, Dec 29, 2026: 143 such presses, 139
dropped). So the skill is at the line 50 ms early (rotEarly), with the light attack mark on its front edge.
Not measured: the drawing cost, immunity on every boss, corpses, gamepad.

Fight.lua feeds for it: `playerMiss` (your hits that missed, were dodged, parried, reflected or met an immune enemy) and
`bash`. Charges.lua: `Ch.SpendBy(id)`, `Ch.BuildBy(id)`, `Ch.Held(kind)`.
A piece can have a window of its own: `Open(A)`, `openName`, `openTip` put a button on its Battle HUD card.

## RoleBox.lua, boxes under each other

Every box of RoleBox.Frame takes part, except the ones that stay on their middle (piece.middle: crosshair, warning). From
the top down, a box that is covered by one above it, with at least half of the narrower one's width, goes 4 px under it.
Only the anchor changes, never the saved place. Down at once, up again after 2 s with room. Arrange runs when a box
changes its size or place, comes or goes, not with every redraw.

## Share.lua

Each player's own totals of a fight, sent to the group by whoever turned `shareOn` on. Only who shares reads it. Sent every
5 seconds in a fight, and once more when it is over (`last`).

The message, 96 bits, in this order. Every client must declare it the same way, so nothing here may move:

| Field | Bits | What |
|---|---|---|
| version | 3 | 1 |
| role | 2 | 0 tank, 1 healer, 2 damage dealer, 3 free |
| last | 1 | the fight is over for the sender |
| seconds | 12 | what the totals are about |
| a, b, c | 22 each | totals in steps of 100, up to 419 million |
| spare | 12 | for later: a later version may only use these bits |

- Tank: a = damage taken, b = taunt uptime x milliseconds of the fight. Healer: a = healing, b = shields, c = overheal.
  Damage dealer: a = damage, b = damage on bosses, seconds since the first hit.
- `minValue = 0` has to be given: with a number of bits and a maximum alone, LibGroupBroadcast moves the lowest value.
- Totals, not rates: a lost message costs nothing, the next one has it all.
- Someone who dies out of combat and comes back starts from zero. The reader adds what they had before.
- LibGroupCombatStats: `RegisterAddon(name, {})` only reads; naming HPS or DPS starts sending, and only a reload ends it.
  Its `overheal` is healing with the overheal in it. It has no shields. It is read whenever a box or the Fights tab shows
  the group, also with the switch off. A damage dealer who has it does not send our message as well. A healer does: its
  whole thousands a second are too coarse for landed healing.
- Both libraries are optional. The message id must stand as LibFury's in the list on the ESOUI wiki (LibGroupBroadcast IDs).
