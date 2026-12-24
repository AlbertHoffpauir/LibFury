-- "All role toolsets": the first box on the settings pages of Fury's Tank, Healer and DPS Toolset. A change
-- there goes to every one of them that is installed.

local L = LibFury
local Roles = L.Roles

local MIXED = -1                 -- the drop-down's value when the boxes are not all set the same

-- The parts that more than one role has, by the start of their saved field; a toolset where a part has
-- other fields says so in o.fields. A part a toolset does not have is left out there.
local PARTS = {
    { "alerts", SI_LIBFURY_ALERTS }, { "live", SI_LIBFURY_LIVE_TITLE }, { "deb", SI_LIBFURY_BOX_DEBUFFS },
    { "sets", SI_LIBFURY_BOX_SETS }, { "keep", SI_LIBFURY_KEEP_TITLE }, { "trk", SI_LIBFURY_TRK_TITLE },
}

local function Refresh() Roles.Refresh() end

-- The saved fields of a part in the toolset with settings o; the first is its main switch.
function Roles.Fields(o, part) return o.fields and o.fields[part] or { part .. "On" } end

-- A part is one or more saved fields. Off turns off only the last one: Tank keeps two parts in one Timers box.
local function PartRule(part)
    local function Fields(o) return Roles.Fields(o, part) end
    local function AllOn(sv, fields)
        for _, field in ipairs(fields) do
            if sv[field] ~= true then return false end
        end
        return true
    end
    return {
        Has = function(A, o)
            local fields = Fields(o)
            return A.defaults[fields[#fields]] ~= nil
        end,
        Get = function(A, o) return AllOn(A.SV(), Fields(o)) end,
        Set = function(A, o, on)
            local sv, fields = A.SV(), Fields(o)
            for _, field in ipairs(on and fields or {}) do sv[field] = true end
            if not on then sv[fields[#fields]] = false end
        end,
        Start = function(A, o) return AllOn(A.defaults, Fields(o)) end,
    }
end

-- fn(sv, field) for that field of every box of a toolset ("CombatOnly" -> alertsCombatOnly, ...).
local function EachField(A, o, ending, fn)
    for _, key in ipairs(o.boxes) do fn(A.SV(), key .. ending) end
end
local function EachBox(ending, fn)
    Roles.Each(function(A, o) EachField(A, o, ending, fn) end)
end

local COMBAT = {
    Get = function(A, o)
        local on = true
        EachField(A, o, "CombatOnly", function(sv, field) on = on and sv[field] == true end)
        return on
    end,
    Set = function(A, o, on) EachField(A, o, "CombatOnly", function(sv, field) sv[field] = on end) end,
}

local PLACES = {
    Get = function(_, o) return Roles.Places.On(o.key) end,
    Set = function(A, _, on)
        if on then Roles.Places.Join(A) else Roles.Places.Leave(A) end
    end,
}

-- A list of the installed roles to tick, in place of a switch. The rule says for one toolset: Has (it has the
-- thing; left out = yes), Get and Set (on or off there), Start (what a new install has; left out = off).
local function RolesToTick(own, rule, name, tip)
    local function Each(fn)
        Roles.Each(function(A, o)
            if not rule.Has or rule.Has(A, o) then fn(A, o) end
        end)
    end
    local function Ticked(On)
        local list = {}
        Each(function(A, o)
            if On(A, o) then list[#list + 1] = o.key end
        end)
        return list
    end

    local option = { type = "dropdown", name = name, tooltip = tip, choices = {}, choicesValues = {},
        multiSelect = true, multiSelectNames = true, multiSelectNoSelectionText = GetString(SI_LIBFURY_GEAR_NONE),
        getFunc = function() return Ticked(rule.Get) end,
        -- "Defaults" on this settings page is about this toolset: the other roles stay as they are.
        default = function()
            return Ticked(function(A, o)
                if A ~= own then return rule.Get(A, o) end
                return rule.Start ~= nil and rule.Start(A, o)
            end)
        end }

    -- Only a role whose tick changed is touched, this page's own toolset first.
    function option.setFunc(list)
        local ticked = {}
        for _, key in ipairs(list) do ticked[key] = true end
        local function Apply(A, o)
            local on = ticked[o.key] == true
            if on ~= rule.Get(A, o) then rule.Set(A, o, on) end
        end
        Each(function(A, o)
            if A == own then Apply(A, o) end
        end)
        Each(Apply)
        Refresh()
    end

    -- Once every addon is loaded.
    function option.Fill()
        ZO_ClearNumericallyIndexedTable(option.choices)
        ZO_ClearNumericallyIndexedTable(option.choicesValues)
        Each(function(_, o)
            table.insert(option.choices, Roles.Name(o.key))
            table.insert(option.choicesValues, o.key)
        end)
        return option
    end
    return option
end

local function PartTip(name) return string.format(GetString(SI_LIBFURY_ALL_PART_TIP), name) end

-- The switch of a shared part in the toolset's own box becomes the same list when two or more roles have the part.
-- Start here keeps the switch: it is about this toolset.
local function SwitchToList(A, o, part, name)
    local fields = Roles.Fields(o, part)
    local switch = A.WalkOption(fields[1])
    if #fields > 1 or not switch or switch.type ~= "checkbox" then return end
    local list = RolesToTick(A, PartRule(part), switch.name, switch.tooltip .. "\n\n" .. PartTip(name)).Fill()
    if #list.choices < 2 then return end
    list.disabled = switch.disabled
    A.Option(fields[1], ZO_ShallowTableCopy(switch))
    ZO_ClearTable(switch)
    for key, value in pairs(list) do switch[key] = value end
end

local function AfterFight(o)
    local function Get()
        local first, same = nil, true
        EachBox("Stay", function(sv, field)
            if first == nil then first = sv[field] or false end
            same = same and (sv[field] or false) == first
        end)
        if same then return first end
        return MIXED
    end
    local option = Roles.StayOption(o.slash, Get, function(stay)
        if stay == MIXED then return end
        EachBox("Stay", function(sv, field) sv[field] = stay end)
        Refresh()
    end)
    table.insert(option.choices, GetString(SI_LIBFURY_ALL_MIXED))
    table.insert(option.choicesValues, MIXED)
    return option
end

local function PlayerNames()
    local names = { GetString(SI_LIBFURY_AT_ACCOUNT), GetString(SI_LIBFURY_CHARACTER), GetString(SI_LIBFURY_ALL_MIXED) }
    return { type = "dropdown", name = GetString(SI_LIBFURY_SHOW_PLAYERS_AS), tooltip = GetString(SI_LIBFURY_SHOW_PLAYERS_AS_TIP),
        choices = names, choicesValues = { "account", "character", "mixed" }, default = "account",
        getFunc = function()
            local first, same = nil, true
            Roles.Each(function(A)
                local as = A.SV().namesAs
                first = first or as
                same = same and (as == nil or as == first)
            end)
            return same and first or "mixed"
        end,
        setFunc = function(value)
            if value == "mixed" then return end
            Roles.Each(function(A)
                if A.defaults.namesAs then A.SV().namesAs = value end
            end)
            Refresh()
        end }
end

local function FirstPlaces(A)
    Roles.Each(function(other) other.FirstPlaces() end)
    A.TakeSpots()
    Refresh()
    A.Msg(GetString(SI_LIBFURY_ALL_PLACES_BACK))
end

local function PlaceButtons(A)
    local yes, tip = GetString(SI_LIBFURY_TOOL_RESET_PLACES), GetString(SI_LIBFURY_ALL_RESET_TIP)
    return { type = "button", name = GetString(SI_LIBFURY_TOOL_MOVE), tooltip = GetString(SI_LIBFURY_TOOL_MOVE_TIP), width = "half",
            func = function() A.Theme.StartMoving(A.OpenSettings) end },
        { type = "button", name = yes, tooltip = tip, width = "half",
            func = function() A.Theme.Confirm(yes, tip, yes, function() FirstPlaces(A) end) end }
end

function Roles.AllBox(A, o)
    local lists, box = {}, nil
    local function List(rule, name, tip)
        lists[#lists + 1] = RolesToTick(A, rule, name, tip)
        return lists[#lists]
    end
    local function PartList(part, id)
        local name = GetString(id)
        return List(PartRule(part), name, PartTip(name))
    end

    function A.SamePlaces() return List(PLACES, GetString(SI_LIBFURY_PLACES_SAME), GetString(SI_LIBFURY_PLACES_SAME_TIP)).Fill() end

    function A.RolesBox()
        local shows = { heading = GetString(SI_LIBFURY_WHAT_IT_SHOWS) }
        for _, part in ipairs(PARTS) do shows[#shows + 1] = PartList(part[1], part[2]) end
        box = A.OptionBox(GetString(SI_LIBFURY_ROLES_BOX), GetString(SI_LIBFURY_ROLES_BOX_TIP), {
            { { type = "description", text = GetString(SI_LIBFURY_ROLES_BOX_TEXT) } },
            { heading = GetString(SI_LIBFURY_TOOL_WHEN),
              { type = "checkbox", name = GetString(SI_LIBFURY_FOLLOW_ROLE), tooltip = GetString(SI_LIBFURY_FOLLOW_ROLE_TIP),
                default = true, getFunc = Roles.Follow, setFunc = Roles.SetFollow },
              List(COMBAT, GetString(SI_LIBFURY_W_ONLY_IN_COMBAT), GetString(SI_LIBFURY_ALL_COMBAT_TIP)), AfterFight(o) },
            shows,
            { heading = GetString(SI_LIBFURY_FIGHTS),
              PartList("fights", SI_LIBFURY_KEEP_FIGHTS), PartList("bossOnly", SI_LIBFURY_BOSS_ONLY), PlayerNames() },
            { heading = GetString(SI_LIBFURY_PLACES), A.SamePlaces(), PlaceButtons(A) },
        }, nil, true)
        return box
    end

    -- Called when every addon is loaded: which roles there are to tick. With one toolset the box has nothing to add.
    function A.RolesReady()
        if Roles.Count() > 1 then
            for _, list in ipairs(lists) do list.Fill() end
            for _, part in ipairs(PARTS) do SwitchToList(A, o, part[1], GetString(part[2])) end
            SwitchToList(A, o, "fights", GetString(SI_LIBFURY_KEEP_FIGHTS))
            SwitchToList(A, o, "bossOnly", GetString(SI_LIBFURY_BOSS_ONLY))
            return
        end
        for i, option in ipairs(A.settingsOptions) do
            if option == box then table.remove(A.settingsOptions, i) end
        end
    end
end
