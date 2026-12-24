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

-- fn(sv, fields) for every toolset that has the part.
local function EachPart(part, fn)
    Roles.Each(function(A, o)
        local fields = Roles.Fields(o, part)
        if A.defaults[fields[#fields]] ~= nil then fn(A.SV(), fields) end
    end)
end

-- One switch for a part: on when it is on in every toolset that has it.
local function PartSwitch(part, name, tip)
    return { type = "checkbox", name = name, tooltip = tip, default = false,
        getFunc = function()
            local found, on = false, true
            EachPart(part, function(sv, fields)
                found = true
                for _, field in ipairs(fields) do on = on and sv[field] == true end
            end)
            return found and on
        end,
        -- Off turns off the last field only: Tank keeps two parts in one Timers box.
        setFunc = function(value)
            EachPart(part, function(sv, fields)
                for _, field in ipairs(value and fields or {}) do sv[field] = true end
                if not value then sv[fields[#fields]] = false end
            end)
            Refresh()
        end }
end

-- fn(sv, field) for that field of every box of every toolset ("CombatOnly" -> alertsCombatOnly, ...).
local function EachBox(ending, fn)
    Roles.Each(function(A, o)
        for _, key in ipairs(o.boxes) do fn(A.SV(), key .. ending) end
    end)
end

local function CombatOnly()
    return { type = "checkbox", name = GetString(SI_LIBFURY_W_ONLY_IN_COMBAT), tooltip = GetString(SI_LIBFURY_ALL_COMBAT_TIP),
        default = false,
        getFunc = function()
            local on = true
            EachBox("CombatOnly", function(sv, field) on = on and sv[field] == true end)
            return on
        end,
        setFunc = function(value)
            EachBox("CombatOnly", function(sv, field) sv[field] = value end)
            Refresh()
        end }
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
    function A.SamePlaces()
        return { type = "checkbox", name = GetString(SI_LIBFURY_PLACES_SAME), tooltip = GetString(SI_LIBFURY_PLACES_SAME_TIP),
            default = false, getFunc = Roles.Places.On, setFunc = function(on) Roles.Places.Set(on, A) end }
    end

    local box
    function A.RolesBox()
        local shows = { heading = GetString(SI_LIBFURY_WHAT_IT_SHOWS) }
        for _, part in ipairs(PARTS) do
            local name = GetString(part[2])
            shows[#shows + 1] = PartSwitch(part[1], name, string.format(GetString(SI_LIBFURY_ALL_PART_TIP), name))
        end
        box = A.OptionBox(GetString(SI_LIBFURY_ROLES_BOX), GetString(SI_LIBFURY_ROLES_BOX_TIP), {
            { { type = "description", text = GetString(SI_LIBFURY_ROLES_BOX_TEXT) } },
            { heading = GetString(SI_LIBFURY_TOOL_WHEN),
              { type = "checkbox", name = GetString(SI_LIBFURY_FOLLOW_ROLE), tooltip = GetString(SI_LIBFURY_FOLLOW_ROLE_TIP),
                default = true, getFunc = Roles.Follow, setFunc = Roles.SetFollow },
              CombatOnly(), AfterFight(o) },
            shows,
            { heading = GetString(SI_LIBFURY_FIGHTS),
              PartSwitch("fights", GetString(SI_LIBFURY_KEEP_FIGHTS), GetString(SI_LIBFURY_KEEP_FIGHTS_TIP)),
              PartSwitch("bossOnly", GetString(SI_LIBFURY_BOSS_ONLY), GetString(SI_LIBFURY_BOSS_ONLY_TIP)),
              PlayerNames() },
            { heading = GetString(SI_LIBFURY_PLACES), A.SamePlaces(), PlaceButtons(A) },
        }, nil, true)
        return box
    end

    -- With one role toolset the box has nothing to add. Called when every addon is loaded.
    function A.DropRolesBox()
        if Roles.Count() > 1 then return end
        for i, option in ipairs(A.settingsOptions) do
            if option == box then table.remove(A.settingsOptions, i) end
        end
    end
end
