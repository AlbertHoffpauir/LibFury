-- Role boxes: the Enemy debuffs box and the Set timers box of Fury's role toolsets, drawn by this one
-- piece, and shown once however many toolsets have them on.

local L = LibFury

local RoleBox = { want = {}, claims = {} }
L.RoleBox = RoleBox
local BOX_ROLES = { "tank", "healer", "dps" }
local BOX_LFG = { tank = LFG_ROLE_TANK, healer = LFG_ROLE_HEAL, dps = LFG_ROLE_DPS }

function RoleBox.Claim(kind, role, fn)
    RoleBox.claims[kind] = RoleBox.claims[kind] or {}
    RoleBox.claims[kind][role] = fn
end

local function Wants(kind, role)
    local list = RoleBox.want[kind]
    local fn = list and list[role]
    return fn ~= nil and fn() == true
end

function RoleBox.Mine(kind, role)
    local claims = RoleBox.claims[kind]
    if claims then
        for _, key in ipairs(BOX_ROLES) do
            if claims[key] and claims[key]() == true then return key == role end
        end
    end
    local mine = L.Roles.Selected()
    for _, key in ipairs(BOX_ROLES) do
        if BOX_LFG[key] == mine and Wants(kind, key) then return key == role end
    end
    for _, key in ipairs(BOX_ROLES) do
        if Wants(kind, key) then return key == role end
    end
    return true
end

-- fn() says whether the toolset of `role` would show its box of this kind now (Mine picks one of them).
function RoleBox.Want(kind, role, fn)
    RoleBox.want[kind] = RoleBox.want[kind] or {}
    RoleBox.want[kind][role] = fn
end

local function Want(kind, cfg)
    RoleBox.Want(kind, cfg.role, function() return cfg.on() == true and cfg.when() == true end)
end

local BOX_ROW_H, BOX_W, BOX_PAD, BOX_TICK = 20, 260, 6, 250

local function BoxRows(cfg, b, count, timeW)
    local rows = {}
    for i = 1, count do
        local row = {}
        row.name = cfg.label(cfg.name .. "Name" .. i, b.box, 15, cfg.T.TEXT)
        row.name:SetAnchor(TOPLEFT, b.box, TOPLEFT, BOX_PAD, BOX_PAD + (i - 1) * BOX_ROW_H)
        row.name:SetDimensions(BOX_W - BOX_PAD * 2 - timeW, BOX_ROW_H)
        row.name:SetMaxLineCount(1)
        row.time = cfg.label(cfg.name .. "Time" .. i, b.box, 15, cfg.T.TEXT, TEXT_ALIGN_RIGHT)
        row.time:SetAnchor(TOPRIGHT, b.box, TOPRIGHT, -BOX_PAD, BOX_PAD + (i - 1) * BOX_ROW_H)
        row.time:SetDimensions(timeW, BOX_ROW_H)
        rows[i] = row
    end
    b.win:SetWidth(BOX_W)
    return rows
end

local function HideRows(rows, from)
    for i = from, #rows do
        rows[i].name:SetHidden(true)
        rows[i].time:SetHidden(true)
    end
end

-- The Major and Minor debuffs the game names, by one ability id each (the name comes from the
-- game client, so it is in the player's language).
local DEBUFF_IDS = { 53881, 61742, 106754, 79717, 61725, 61723, 145977, 145975, 147643, 79069, 88606, 26220,
    79907, 79117, 140699 }
local debuffNames
function RoleBox.DebuffNames()
    if not debuffNames then
        debuffNames = {}
        for _, id in ipairs(DEBUFF_IDS) do
            local name = zo_strformat(SI_ABILITY_NAME, GetAbilityName(id))
            if name ~= "" then debuffNames[name] = true end
        end
    end
    return debuffNames
end

function RoleBox.Debuffs(cfg)
    local MAX, LOW = 16, 3
    local b, rows
    Want("debuffs", cfg)

    local function Read(tag, own, now)
        local list, seen = {}, {}
        local known = RoleBox.DebuffNames()
        for _, e in ipairs(L.Fight.Buffs(tag)) do
            if e.effectType == BUFF_EFFECT_TYPE_DEBUFF and (known[e.name] or e.byMe) then
                local entry = seen[e.name]
                local left = e.ending - now
                if not entry then
                    entry = { name = e.name, left = left, mine = e.byMe }
                    seen[e.name] = entry
                    list[#list + 1] = entry
                end
                if e.byMe then entry.mine = true end
                if left > entry.left then entry.left = left end
            end
        end
        for name in pairs(own) do
            if not seen[name] then list[#list + 1] = { name = name, gone = true } end
        end
        table.sort(list, function(a, c) return a.name < c.name end)
        return list
    end

    local function Update()
        local T = cfg.T
        local now = GetFrameTimeSeconds()
        local moving = cfg.moving()
        -- A box that cannot show does no reading at all.
        local may = cfg.when() and RoleBox.Mine("debuffs", cfg.role)
        if not may and not moving then
            b.Show(false)
            return
        end
        local enemies = {}
        if DoesUnitExist("boss1") and not IsUnitDead("boss1") then
            enemies[#enemies + 1] = { "boss1", SI_LIBFURY_BOX_BOSS }
        end
        if DoesUnitExist("reticleover") and IsUnitAttackable("reticleover") and not IsUnitDead("reticleover")
            and not (enemies[1] and AreUnitsEqual("reticleover", "boss1")) then
            enemies[#enemies + 1] = { "reticleover", SI_LIBFURY_BOX_TARGET }
        end
        local show = #enemies > 0 and may
        if not show and not moving then
            b.Show(false)
            return
        end
        local own = cfg.own and cfg.own() or {}
        local n = 0
        local function Line(text, time, color, timeColor)
            if n >= MAX then return end
            n = n + 1
            rows[n].name:SetText(text)
            T.Paint(rows[n].name, color)
            rows[n].time:SetText(time or "")
            T.Paint(rows[n].time, timeColor or color)
            rows[n].name:SetHidden(false)
            rows[n].time:SetHidden(false)
        end
        for _, enemy in ipairs(enemies) do
            Line(string.format(GetString(enemy[2]), zo_strformat(SI_UNIT_NAME, GetUnitName(enemy[1]))), nil, T.BLUE)
            local list = Read(enemy[1], own, now)
            if #list == 0 then Line(GetString(SI_LIBFURY_BOX_NO_DEBUFFS), nil, T.SUB) end
            for _, entry in ipairs(list) do
                if entry.gone then
                    Line(entry.name, "x", T.BAD)
                else
                    local color = entry.mine and T.GOOD or T.TEXT
                    local time = (entry.left > 0 and entry.left < 100) and string.format("%ds", math.floor(entry.left)) or "+"
                    Line(entry.name, time, color, (entry.left > 0 and entry.left < LOW) and T.GOLD or color)
                end
            end
        end
        if n == 0 and moving then Line(GetString(SI_LIBFURY_BOX_DEBUFFS), nil, T.SUB) end
        HideRows(rows, n + 1)
        b.win:SetHeight(BOX_PAD * 2 + math.max(n, 1) * BOX_ROW_H)
        b.Show(show == true)
    end

    local Loop = L.Fight.Every(BOX_TICK, Update)
    return function()
        local want = cfg.on() == true
        if want and not b then
            b = cfg.makeBox(cfg.name)
            rows = BoxRows(cfg, b, MAX, 44)
        end
        if b then b.Place() end
        Loop(want)
        if b then
            if want then Update() else b.Show(false) end
        end
    end
end

-- Your worn sets whose bonus runs on a timer: { name, cd } (cd only from English set text).
function RoleBox.WornTimedSets()
    local list = {}
    for _, set in ipairs(L.Loadout.Sets()) do
        if set.timed then list[#list + 1] = { name = set.name, cd = set.cd } end
    end
    return list
end

function RoleBox.Sets(cfg)
    local MAX = 8
    local b, rows
    local looping = false
    local worn, dirty = {}, true
    local byName, fired = {}, {}
    Want("sets", cfg)

    local function Scan()
        worn, byName = {}, {}
        for _, set in ipairs(cfg.sets and cfg.sets() or RoleBox.WornTimedSets()) do
            worn[#worn + 1] = set
            byName[set.name] = set
        end
    end

    local function Seen(raw)
        if not raw or raw == "" then return end
        local name = L.Text.Clean(raw)
        if byName[name] then fired[name] = GetFrameTimeSeconds() end
    end

    local function SetLine(set, at, now, T)
        if set.cd and at then
            local left = at + set.cd - now
            if left <= 0 then return GetString(SI_LIBFURY_BOX_SET_READY), T.GOOD end
            return string.format(GetString(SI_LIBFURY_BOX_SET_IN), math.ceil(left)), T.SUB
        elseif at then
            return string.format(GetString(SI_LIBFURY_BOX_SET_AGO), math.floor(now - at)), T.TEXT
        end
        return GetString(SI_LIBFURY_BOX_SET_NOT_SEEN), T.SUB
    end

    local function Update()
        local T = cfg.T
        if dirty then
            dirty = false
            Scan()
        end
        local now = GetFrameTimeSeconds()
        local moving = cfg.moving()
        -- A box that cannot show writes no rows.
        local show = #worn > 0 and cfg.when() and RoleBox.Mine("sets", cfg.role)
        if not show and not moving then
            b.Show(false)
            return
        end
        local n = 0
        for _, set in ipairs(worn) do
            if n < MAX then
                n = n + 1
                local text, color = SetLine(set, fired[set.name], now, T)
                rows[n].name:SetText(set.name)
                rows[n].time:SetText(text)
                T.Paint(rows[n].name, T.TEXT)
                T.Paint(rows[n].time, color)
                rows[n].name:SetHidden(false)
                rows[n].time:SetHidden(false)
            end
        end
        if n == 0 and moving then
            n = 1
            rows[1].name:SetText(GetString(SI_LIBFURY_BOX_SETS))
            rows[1].time:SetText("")
            T.Paint(rows[1].name, T.SUB)
            rows[1].name:SetHidden(false)
            rows[1].time:SetHidden(false)
        end
        HideRows(rows, n + 1)
        b.win:SetHeight(BOX_PAD * 2 + math.max(n, 1) * BOX_ROW_H)
        b.Show(show)
    end

    -- Through the shared fight reader (one game event for every Fury addon that reads it).
    local FEEDS = {
        -- A used weapon charge and armour wear also come as a worn-slot update. They change no set, so
        -- they no longer start a new scan.
        worn = function(_, _, _, _, reason)
            if reason ~= INVENTORY_UPDATE_REASON_ITEM_CHARGE and reason ~= INVENTORY_UPDATE_REASON_DURABILITY_CHANGE then
                dirty = true
            end
        end,
        bars = function() dirty = true end,
        playerHit = function(_, _, abilityName) Seen(abilityName) end,
        playerEffect = function(changeType, _, effectName, _, _, _, _, _, _, _, _, _, _, _, _, sourceType)
            if changeType == EFFECT_RESULT_GAINED and sourceType == COMBAT_UNIT_TYPE_PLAYER then
                Seen(effectName)
            end
        end,
    }

    local Loop = L.Fight.Every(BOX_TICK, Update)
    return function()
        local want = cfg.on() == true
        if want and not b then
            b = cfg.makeBox(cfg.name)
            rows = BoxRows(cfg, b, MAX, 70)
        end
        if b then b.Place() end
        if want and not looping then
            looping = true
            dirty = true
            Loop(true)
            for feed, fn in pairs(FEEDS) do L.Fight.On(cfg.name, feed, fn) end
        elseif not want and looping then
            looping = false
            Loop(false)
            for feed in pairs(FEEDS) do L.Fight.Off(cfg.name, feed) end
        end
        if b then
            if want then Update() else b.Show(false) end
        end
    end
end

-- The pieces a role toolset's own boxes and windows are made of. T is the addon's theme; Saved()
-- returns its saved table.
function RoleBox.Label(T, name, parent, size, color, align)
    local label = WINDOW_MANAGER:CreateControl(name, parent, CT_LABEL)
    label:SetFont(T.Font("$(ANTIQUE_FONT)|" .. (size or 16) .. "|soft-shadow-thin"))
    label:SetColor((color or T.TEXT):UnpackRGBA())
    label:SetHorizontalAlignment(align or TEXT_ALIGN_LEFT)
    return label
end

-- A bar: a dim back and a fill. bar.Set(share, color, aim); aim = a thin mark at that share.
function RoleBox.Bar(T, name, parent, w, h)
    local bar = { w = w }
    bar.back = T.Rect(name .. "Back", parent, T.STRIPE, DL_CONTROLS, 1)
    bar.back:SetDimensions(w, h)
    bar.fill = T.Rect(name .. "Fill", parent, T.GOOD, DL_CONTROLS, 2)
    bar.fill:SetHeight(h)
    bar.fill:SetAnchor(TOPLEFT, bar.back, TOPLEFT, 0, 0)
    local function SetAim(aim)
        if not bar.tick then
            if not aim then return end
            bar.tick = T.Rect(name .. "Tick", parent, T.TEXT, DL_CONTROLS, 3)
            bar.tick:SetDimensions(2, h + 6)
        end
        bar.tick:SetHidden(aim == nil)
        if not aim then return end
        bar.tick:ClearAnchors()
        bar.tick:SetAnchor(LEFT, bar.back, LEFT, zo_round(bar.w * aim), 0)
    end
    function bar.Set(share, color, aim)
        share = zo_clamp(share or 0, 0, 1)
        bar.fill:SetWidth(math.max(1, zo_round(bar.w * share)))
        bar.fill:SetHidden(share <= 0)
        if color then T.Paint(bar.fill, color) end
        SetAim(aim)
    end
    function bar.SetHidden(hidden)
        bar.back:SetHidden(hidden)
        bar.fill:SetHidden(hidden)
        if hidden then SetAim(nil) end
    end
    return bar
end

-- The corner you drag to size a box while it is being moved. o: low, high and step of the size,
-- get() and set(size); topLeft = true (or a function that says so) when the box keeps its top left
-- corner, else its middle. The caller shows it while moving (grip:SetHidden).
function RoleBox.SizeGrip(T, win, o)
    local name = win:GetName() .. "FurySizeGrip"
    local grip = WINDOW_MANAGER:CreateControl(name, win, CT_CONTROL)
    grip:SetDimensions(16, 16)
    grip:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, 0, 0)
    grip:SetDrawLayer(DL_OVERLAY)
    grip:SetMouseEnabled(true)
    grip:SetHidden(true)
    T.Rect(name .. "Fill", grip, T.VIOLET, DL_OVERLAY, 5):SetAnchorFill(grip)
    T.Tip(grip, GetString(SI_LIBFURY_SIZE_GRIP_TIP))
    local drag   -- while dragging: the fixed point, the size at the start and the mouse's way from the point

    local function Away(x, y)
        local mx, my = GetUIMousePosition()
        return (mx - x) + (my - y)
    end
    local function Follow()
        local size = drag.size * Away(drag.x, drag.y) / drag.away
        size = zo_clamp(zo_round(size / o.step) * o.step, o.low, o.high)
        if size ~= o.get() then o.set(size) end
    end
    local function Stop()
        if not drag then return end
        drag = nil
        EVENT_MANAGER:UnregisterForUpdate(name)
        WINDOW_MANAGER:SetMouseCursor(MOUSE_CURSOR_DO_NOT_CARE)
    end

    grip:SetHandler("OnMouseDown", function(_, button)
        if button ~= MOUSE_BUTTON_INDEX_LEFT then return end
        local x, y = win:GetCenter()
        local corner = o.topLeft
        if type(corner) == "function" then corner = corner() end
        if corner then x, y = win:GetLeft(), win:GetTop() end
        drag = { x = x, y = y, size = o.get(), away = zo_max(Away(x, y), 10) }
        EVENT_MANAGER:RegisterForUpdate(name, 0, Follow)
    end)
    grip:SetHandler("OnMouseUp", Stop)
    grip:SetHandler("OnEffectivelyHidden", Stop)
    grip:SetHandler("OnMouseEnter", function() WINDOW_MANAGER:SetMouseCursor(MOUSE_CURSOR_RESIZE_NWSE) end, "FuryGrip")
    grip:SetHandler("OnMouseExit", function()
        if not drag then WINDOW_MANAGER:SetMouseCursor(MOUSE_CURSOR_DO_NOT_CARE) end
    end, "FuryGrip")
    return grip
end

-- Where a box is and how big, in Saved(): keys = { x, y, scale }, from the middle of the screen to the
-- middle of the box. rule (LibFury/Places.lua makes it): low and high of the size, corner = true for its top
-- left corner, Spot() = a place more boxes share or nil, Moved() after a change of it, Yields().
function RoleBox.Place(Saved, keys, rule)
    local p = { low = rule.low or 50, high = rule.high or 150 }
    local function Spot() return rule.Spot and rule.Spot(p) end

    function p.Corner() return rule.corner == true or Spot() ~= nil end
    function p.Yields() return rule.Yields ~= nil and rule.Yields() end

    function p.Size()
        local spot = Spot()
        return zo_clamp(spot and spot.size or Saved()[keys[3]] or 100, p.low, p.high)
    end
    function p.SetSize(size)
        local spot = Spot()
        if not spot then
            Saved()[keys[3]] = size
            return
        end
        spot.size = size
        rule.Moved()
    end

    -- Puts the box in its place.
    function p.Anchor(win)
        local spot, sv = Spot(), Saved()
        p.win = win
        win:ClearAnchors()
        win:SetAnchor(p.Corner() and TOPLEFT or CENTER, GuiRoot, CENTER, spot and spot.x or sv[keys[1]], spot and spot.y or sv[keys[2]])
    end

    -- After a drag.
    function p.Save(win)
        local spot, sv = Spot(), Saved()
        local x, y = win:GetCenter()
        if p.Corner() then x, y = win:GetLeft(), win:GetTop() end
        local cx, cy = GuiRoot:GetCenter()
        x, y = zo_round(x - cx), zo_round(y - cy)
        if not spot then
            sv[keys[1]], sv[keys[2]] = x, y
            return
        end
        spot.x, spot.y = x, y
        rule.Moved()
    end

    -- Its own place as a shared one: always the top left corner, because the boxes differ in size.
    function p.Own()
        local sv = Saved()
        local x, y, size = sv[keys[1]], sv[keys[2]], sv[keys[3]] or 100
        if rule.corner then return { x = x, y = y, size = size } end
        local w, h = 260, 100     -- a box that was not made yet: about the usual size
        if p.win then w, h = p.win:GetDimensions() end
        return { x = zo_round(x - w * size / 200), y = zo_round(y - h * size / 200), size = size }
    end
    return p
end

-- A box on the HUD that remembers its place and size: b.Place(), b.Show(shown).
function RoleBox.Frame(T, name, Saved, xKey, yKey, scaleKey, place)
    local b = {}
    place = place or RoleBox.Place(Saved, { xKey, yKey, scaleKey }, {})
    local win = WINDOW_MANAGER:CreateTopLevelWindow(name)
    win:SetClampedToScreen(true)
    win:SetDimensions(200, 40)
    win:SetHandler("OnMoveStop", place.Save)
    local box = WINDOW_MANAGER:CreateControl(name .. "Box", win, CT_CONTROL)
    box:SetAnchorFill(win)
    b.win, b.box = win, box
    b.hud = T.Hud(name, box)
    local fragment = ZO_HUDFadeSceneFragment:New(win)
    HUD_SCENE:AddFragment(fragment)
    HUD_UI_SCENE:AddFragment(fragment)
    function b.Place()
        win:SetScale(place.Size() / 100)
        place.Anchor(win)
    end
    local grip = RoleBox.SizeGrip(T, win, { low = place.low, high = place.high, step = 5, get = place.Size, topLeft = place.Corner,
        set = function(size)
            place.SetSize(size)
            b.Place()
        end })
    function b.Show(shown)
        local yields = place.Yields()
        local moving = Saved().moving == true and not yields
        grip:SetHidden(not moving)
        win:SetMouseEnabled(moving)
        win:SetMovable(moving)
        b.hud.Set(true, moving)
        box:SetHidden(yields or not (shown or moving))
    end
    b.Place()
    return b
end

-- Lines of text (RoleBox.Lines) inside a page that draws the rest itself, `width` wide. Draw(y, Fill) puts them y
-- under the top, filled by Fill(lines), and returns where they end.
function RoleBox.View(T, parent, name, width)
    local view = { child = WINDOW_MANAGER:CreateControl(name, parent, CT_CONTROL), lineWidth = width, lineCount = 0 }
    view.child:SetWidth(width)
    function view:GetName() return name end
    function view.Hide() view.child:SetHidden(true) end
    function view.Draw(y, Fill)
        view.child:ClearAnchors()
        view.child:SetAnchor(TOPLEFT, parent, TOPLEFT, 0, y)
        view.child:SetHidden(false)
        local lines = RoleBox.Lines(T, view)
        Fill(lines)
        lines.Done()
        local height = lines.Height()
        view.child:SetHeight(height)
        return y + height
    end
    return view
end

-- A Fury window with a title and a close button; Esc closes it. With `scroll`, win.child is a
-- scrolling body that ends `scroll` above the bottom.
function RoleBox.Window(T, name, w, h, title, scroll)
    local win = WINDOW_MANAGER:CreateTopLevelWindow(name)
    win:SetDimensions(w, h)
    win:SetAnchor(CENTER, GuiRoot, CENTER, 0, 0)
    win:SetMouseEnabled(true)
    win:SetMovable(true)
    win:SetClampedToScreen(true)
    win:SetHidden(true)
    local bg = WINDOW_MANAGER:CreateControl(name .. "Bg", win, CT_BACKDROP)
    bg:SetAnchorFill(win)
    local label = RoleBox.Label(T, name .. "Title", win, 26, T.TEXT)
    label:SetFont(T.Font(T.FONT_TITLE))
    label:SetAnchor(TOPLEFT, win, TOPLEFT, 20, 14)
    label:SetText(title)
    local close = WINDOW_MANAGER:CreateControlFromVirtual(name .. "Close", win, "ZO_CloseButton")
    close:SetAnchor(TOPRIGHT, win, TOPRIGHT, -12, 12)
    close:SetHandler("OnClicked", function() SCENE_MANAGER:HideTopLevel(win) end)
    T.Window(win)
    SCENE_MANAGER:RegisterTopLevel(win, false)
    if scroll then
        local body = WINDOW_MANAGER:CreateControlFromVirtual(name .. "Body", win, "ZO_ScrollContainer")
        body:SetAnchor(TOPLEFT, win, TOPLEFT, 20, 62)
        body:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -16, -(scroll or 20))
        win.child = body:GetNamedChild("ScrollChild")
        win.lineWidth = w - 64
        win.lineCount = 0
    end
    return win
end

-- Shows a window in front of the other Fury windows.
function RoleBox.Show(T, win)
    if win:IsHidden() then SCENE_MANAGER:ShowTopLevel(win) end
    T.OnTop(win)
end

local LINE_COLOR = { title = "BLUE", sub = "SUB", good = "GOOD", bad = "BAD", warn = "WARN", link = "BLUE" }

local function OpenLink(label, button, upInside)
    if not (upInside and button == MOUSE_BUTTON_INDEX_LEFT and label.furyUrl) then return end
    RequestOpenUnsafeURL(label.furyUrl)
end

-- Fills a RoleBox.Window's scrolling body from the top: lines.Add(text, kind, gap, url) for a text
-- (kind = a name in LINE_COLOR or nil, url = the line opens a page), lines.Control(control, gap) for a
-- control of your own, and lines.Done() to hide what an earlier fill left over.
function RoleBox.Lines(T, win)
    local prefix = win:GetName() .. "Line"
    local index, previous = 0, nil
    local lines, placed = { win = win }, {}
    win.extras = win.extras or {}
    win.lineRun = (win.lineRun or 0) + 1

    local function Place(control, gap)
        control:SetHidden(false)
        control:ClearAnchors()
        if previous then
            control:SetAnchor(TOPLEFT, previous, BOTTOMLEFT, 0, gap)
        else
            control:SetAnchor(TOPLEFT, win.child, TOPLEFT, 0, 0)
        end
        placed[#placed + 1] = { control, previous and gap or 0 }
        previous = control
    end

    function lines.Control(control, gap)
        Place(control, gap or 8)
        win.extras[control] = index
        control.furyLineRun = win.lineRun
    end

    function lines.Add(text, kind, gap, url)
        index = index + 1
        local label = WINDOW_MANAGER:GetControlByName(prefix .. index)
            or WINDOW_MANAGER:CreateControl(prefix .. index, win.child, CT_LABEL)
        label:SetWidth(win.lineWidth)
        label:SetFont(T.Font(kind == "title" and T.FONT_SECTION or L.FONT_18))
        T.Paint(label, T[LINE_COLOR[url and "link" or kind] or "TEXT"])
        label:SetText(text)
        if url and not label.furyUrl then label:SetHandler("OnMouseUp", OpenLink, "FuryOpenLink") end
        label.furyUrl = url
        label:SetMouseEnabled(url ~= nil)
        Place(label, gap or (kind == "title" and 16 or 4))
    end

    -- From the top of the first line to the bottom of the last one. Added up: the game places the controls
    -- only after this frame.
    function lines.Height()
        local height = 0
        for _, line in ipairs(placed) do
            local control = line[1]
            height = height + line[2] + (control:GetType() == CT_LABEL and control:GetTextHeight() or control:GetHeight())
        end
        return height
    end

    function lines.Done()
        for control in pairs(win.extras) do
            if control.furyLineRun ~= win.lineRun then control:SetHidden(true) end
        end
        for i = index + 1, win.lineCount do
            WINDOW_MANAGER:GetControlByName(prefix .. i):SetHidden(true)
        end
        win.lineCount = math.max(win.lineCount, index)
    end
    return lines
end

-- A window with a text to copy or to read. Returns its Show(title, hint, text, selectable): with
-- selectable the text is marked, ready for Ctrl+C.
function RoleBox.TextWindow(T, name)
    local win = RoleBox.Window(T, name, 640, 520, "")
    local hintLabel = RoleBox.Label(T, name .. "Hint", win, 16, T.SUB)
    hintLabel:SetDimensions(600, 0)
    hintLabel:SetAnchor(TOPLEFT, win, TOPLEFT, 20, 60)
    local back = WINDOW_MANAGER:CreateControlFromVirtual(name .. "BoxBg", win, "ZO_MultiLineEditBackdrop_Keyboard")
    back:SetAnchor(TOPLEFT, hintLabel, BOTTOMLEFT, 0, 8)
    back:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -20, -60)
    local box = WINDOW_MANAGER:CreateControlFromVirtual(name .. "Box", back, "ZO_DefaultEditMultiLineForBackdrop")
    box:SetFont(T.Font(T.FONT_BODY))
    box:SetMultiLine(true)
    box:SetNewLineEnabled(true)
    box:SetMaxInputChars(20000)
    T.SkinEdit(back, box)
    local function SelectAll()
        box:TakeFocus()
        box:SelectAll()
    end
    local select = T.Button(name .. "Select", win, GetString(SI_LIBFURY_W_SELECT_ALL), SelectAll,
        GetString(SI_LIBFURY_W_SELECTS_ALL_THE_TEXT_THEN_PRESS))
    select:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -20, -18)
    T.KeepSize(win)
    return function(title, hint, text, selectable)
        win:GetNamedChild("Title"):SetText(title)
        hintLabel:SetText(hint)
        box:SetText(text)
        select:SetHidden(not selectable)
        RoleBox.Show(T, win)
        if selectable then SelectAll() end
    end
end
