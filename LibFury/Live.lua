-- Battle Box: a small box with your numbers as the fight goes, one line per number, in a column or a strip.
-- Healer and DPS Toolset draw theirs with it; Tank's own has more lines. Saved as live... for all of them.

local L = LibFury
local Roles = L.Roles

local TICK = 500
local ROW_H, PAD, GAP = 20, 8, 18
local VALUE_W, VALUE_GAP = 48, 6

-- lines: { saved field, name, tip, value(numbers) } each. Read(numbers) brings the numbers up to date in a
-- fight; after it they stay as they are. tip = what the box is for in this role, for its settings.
function Roles.BattleBox(A, tip, lines, numbers, Read)
    local name = A.name .. "_Live"
    local b
    local rows = {}
    local start = { liveLook = "column", liveX = -510, liveY = 200 }
    for _, line in ipairs(lines) do start[line[1]] = true end
    Roles.BoxDefaults(A, "live", start)

    local function Build()
        local T = A.Theme
        b = A.MakeBox(name, "live")
        for i, line in ipairs(lines) do
            local text = GetString(line[2])
            local row = { key = line[1], value = line[4] }
            row.label = A.Label(name .. "Name" .. i, b.box, 15, T.SUB)
            row.label:SetText(text)
            row.number = A.Label(name .. "Value" .. i, b.box, 15, T.TEXT, TEXT_ALIGN_RIGHT)
            row.number:SetDimensions(VALUE_W, ROW_H)
            row.width = math.ceil(T.TextWidth(row.label, text)) + 2
            row.label:SetDimensions(row.width, ROW_H)
            row.label:SetMaxLineCount(1)
            rows[i] = row
        end
        return b
    end

    local function PlaceRow(row, x, y, labelWidth)
        row.label:ClearAnchors()
        row.label:SetAnchor(TOPLEFT, b.box, TOPLEFT, x, y)
        row.number:ClearAnchors()
        row.number:SetAnchor(TOPLEFT, b.box, TOPLEFT, x + labelWidth + VALUE_GAP, y)
    end

    -- Puts the lines you turned on under each other (column) or side by side (strip).
    local function Layout()
        local sv = A.SV()
        local shown, widest = {}, 0
        for _, row in ipairs(rows) do
            local on = sv[row.key] == true
            row.label:SetHidden(not on)
            row.number:SetHidden(not on)
            if on then
                shown[#shown + 1] = row
                widest = math.max(widest, row.width)
            end
        end
        b.count = #shown
        if sv.liveLook == "strip" then
            local x = PAD
            for _, row in ipairs(shown) do
                PlaceRow(row, x, PAD, row.width)
                x = x + row.width + VALUE_GAP + VALUE_W + GAP
            end
            b.win:SetDimensions(math.max(x - GAP, VALUE_W) + PAD, PAD * 2 + ROW_H)
            return
        end
        for i, row in ipairs(shown) do PlaceRow(row, PAD, PAD + (i - 1) * ROW_H, widest) end
        b.win:SetDimensions(PAD * 2 + widest + VALUE_GAP + VALUE_W, PAD * 2 + math.max(#shown, 1) * ROW_H)
    end

    local function Update()
        -- A box that cannot show does no reading and no drawing.
        if not A.SV().moving and not A.WhenOk("live") then
            b.Show(false)
            return
        end
        -- The fight is over 3 seconds after you leave combat; those seconds do not count.
        if IsUnitInCombat("player") then Read(numbers) end
        for _, row in ipairs(rows) do row.number:SetText(row.value(numbers)) end
        b.Show(b.count > 0)
    end

    A.LiveBox("live", TICK, Build, Update, function()
        if b then Layout() end
    end)
    -- Its box on the settings page, and its step in Start here.
    function A.BattleBoxSettings()
        local off = A.Off("liveOn")
        local shows = { heading = GetString(SI_LIBFURY_WHAT_IT_SHOWS),
            A.Switch("liveOn", GetString(SI_LIBFURY_LIVE_SHOW), GetString(SI_LIBFURY_LIVE_SHOW_TIP)) }
        for _, line in ipairs(lines) do
            shows[#shows + 1] = A.Switch(line[1], GetString(line[2]), GetString(line[3]), off)
        end
        local look = A.Choice("liveLook", GetString(SI_LIBFURY_LAYOUT), GetString(SI_LIBFURY_LIVE_LOOK_TIP),
            { GetString(SI_LIBFURY_LIVE_LOOK_COLUMN), GetString(SI_LIBFURY_LIVE_LOOK_STRIP) }, { "column", "strip" }, off)
        return A.OptionBox(GetString(SI_LIBFURY_LIVE_TITLE), GetString(tip), { shows, A.When("live"), A.Look("live", look) }, "liveOn")
    end
    function A.BattleBoxStep()
        local fields = {}
        for i, line in ipairs(lines) do fields[i] = line[1] end
        fields[#fields + 1] = "liveLook"
        return A.Walk.Step(SI_LIBFURY_LIVE_TITLE, tip, A.Walk.Box("live", unpack(fields)))
    end
end
