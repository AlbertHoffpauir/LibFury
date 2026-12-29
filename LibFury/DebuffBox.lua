-- Enemy debuffs: the Major and Minor ones from anyone, yours, and Off Balance with its wait. Each can be ticked.

local L = LibFury
local Roles, Hud = L.Roles, L.Roles.Pieces
local FR, S = L.Fight, L.Roles.Skills

local TICK = 250

local function Say(id, ...) return string.format(GetString(id), ...) end
local function Seconds(left) return Say(SI_LIBFURY_SECONDS_SHORT, math.ceil(left)) end

local DEBUFF_ROWS, DEBUFF_LATE = 18, 3
local OFF_BALANCE, OFF_BALANCE_IMMUNE_ID, OFF_BALANCE_IMMUNE = "Off Balance", 134599, "Off Balance Immunity"

-- The boss and what is under your crosshair.
local function Enemies()
    local list = {}
    if DoesUnitExist("boss1") and not IsUnitDead("boss1") then list[1] = { "boss1", SI_LIBFURY_BOX_BOSS } end
    if DoesUnitExist("reticleover") and IsUnitAttackable("reticleover") and not IsUnitDead("reticleover")
        and not (list[1] and AreUnitsEqual("reticleover", "boss1")) then
        list[#list + 1] = { "reticleover", SI_LIBFURY_BOX_TARGET }
    end
    return list
end

-- The debuffs to tick: each Major and Minor one from anyone, Off Balance, and all of yours. A new or an old install
-- starts with every one ticked.
local OFF_KEY, MINE_KEY = "offBalance", "mine"
local DEB_LINES = { { key = MINE_KEY, name = SI_LIBFURY_DEB_MINE, tip = SI_LIBFURY_DEB_MINE_TIP } }
for _, effect in ipairs(Roles.EFFECTS) do
    if effect[3] then DEB_LINES[#DEB_LINES + 1] = { key = effect[1], name = Roles.Effect(effect[1]) } end
end
DEB_LINES[#DEB_LINES + 1] = { key = OFF_KEY, name = SI_LIBFURY_OFF_BALANCE }
local DEB_START = {}
for i, line in ipairs(DEB_LINES) do DEB_START[i] = line.key end

-- The line a debuff belongs to, by its name in the game client, or nil.
local debKeys
local function DebuffKey(name)
    if not debKeys then
        debKeys = { [OFF_BALANCE] = OFF_KEY }
        for i = 2, #DEB_LINES - 1 do debKeys[Hud.Text(DEB_LINES[i].name)] = DEB_LINES[i].key end
    end
    return debKeys[name]
end

-- Draw(R, own, On): own = names of debuffs your bars give, listed as off while they are missing; On(key) = is that
-- line ticked.
function Hud.DebuffDrawer(T)
    local mine, fightAt = {}, 0  -- enemy name -> your debuffs seen on it in this fight

    local function Read(tag, On)
        local list, byName, now = {}, {}, GetFrameTimeSeconds()
        local immune
        for _, e in ipairs(FR.Buffs(tag)) do
            local left = e.ending - now
            if e.id == OFF_BALANCE_IMMUNE_ID or e.name == OFF_BALANCE_IMMUNE then
                immune = left
            elseif e.effectType == BUFF_EFFECT_TYPE_DEBUFF and (On(DebuffKey(e.name)) or e.byMe and On(MINE_KEY)) then
                local entry = byName[e.name]
                if not entry then
                    entry = { name = e.name, left = left }
                    byName[e.name], list[#list + 1] = entry, entry
                end
                entry.mine, entry.left = entry.mine or e.byMe, math.max(entry.left, left)
            end
        end
        return list, byName, immune
    end

    local function Seen(name)
        local startMs = FR.StartMs() or 0
        if startMs ~= fightAt then mine, fightAt = {}, startMs end
        mine[name] = mine[name] or {}
        return mine[name]
    end

    -- The effects in names that are not on the enemy now: listed as off.
    local function AddGone(list, byName, names)
        for gone in pairs(names) do
            if not byName[gone] then
                byName[gone] = true
                list[#list + 1] = { name = gone, off = true }
            end
        end
    end

    return function(R, own, On)
        local enemies = Enemies()
        for _, enemy in ipairs(enemies) do
            local name = zo_strformat(SI_UNIT_NAME, GetUnitName(enemy[1]))
            R.Head(Say(enemy[2], name))
            local list, byName, immune = Read(enemy[1], On)
            local seen = Seen(name)
            for _, entry in ipairs(list) do
                if entry.mine then seen[entry.name] = true end
            end
            if On(MINE_KEY) then
                AddGone(list, byName, own)
                AddGone(list, byName, seen)
            end
            table.sort(list, function(a, b) return a.name < b.name end)
            for _, entry in ipairs(list) do
                if R.Count() >= DEBUFF_ROWS then return true end
                if entry.off then
                    R.Add(entry.name, GetString(SI_LIBFURY_OFF), { color = T.BAD })
                else
                    local timed = entry.left > 0 and entry.left < 100
                    local color = timed and entry.left < DEBUFF_LATE and T.WARN or entry.mine and T.GOOD or T.TEXT
                    R.Add(entry.name, timed and Seconds(entry.left) or "+", { color = color })
                end
            end
            if On(OFF_KEY) and immune and immune > 0 then
                R.Add(Say(SI_LIBFURY_EFFECT_IMMUNE, OFF_BALANCE), Seconds(immune), { color = T.MUTED })
            end
            if #list == 0 and not immune then R.Add(GetString(SI_LIBFURY_BOX_NO_DEBUFFS)) end
        end
        return #enemies > 0
    end
end

local barDebuffs, barsRead
local function BarDebuffs()
    local bars = S.Cached()
    if bars == barsRead then return barDebuffs end
    barDebuffs, barsRead = {}, bars
    for _, row in ipairs(bars.rows) do
        if row.kind == "debuff" then barDebuffs[row.name] = true end
    end
    return barDebuffs
end

local debBox = {
    key = "deb", title = SI_LIBFURY_BOX_DEBUFFS, tip = SI_LIBFURY_DEB_TIP, lines = DEB_LINES, first = { -640, -330 },
    start = { tank = DEB_START, healer = DEB_START, dps = DEB_START },
}

function debBox.Make(A, piece)
    local Draw
    local function On(key) return key ~= nil and A.LineOn("deb", key) end
    A.RowBox(piece, TICK, function(R)
        Draw = Draw or Hud.DebuffDrawer(A.Theme)
        return Draw(R, BarDebuffs(), On)
    end)
end

Hud.Add(debBox)
