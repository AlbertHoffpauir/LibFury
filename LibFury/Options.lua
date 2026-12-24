-- The parts of a role toolset's settings page that every role has: the buttons at the top, "Where are you?", a box
-- per part, Fights and Places.

local L = LibFury
local Roles = L.Roles

function Roles.Options(A, o)
    local function Button(name, tip, onClick)
        return { type = "button", name = GetString(name), tooltip = tip, width = "half", func = onClick }
    end

    -- The start of the page: what the addon does, then the buttons.
    function A.TopOptions(intro)
        local move, reset = A.PlaceButtons()
        return { type = "description", text = GetString(intro) },
            Button(SI_LIBFURY_START_HERE, string.format(GetString(SI_LIBFURY_START_HERE_TIP), A.title), function() A.ShowWalkthrough() end),
            Button(SI_LIBFURY_FIGHTS, GetString(o.fightsTip), function() A.ShowPage("fights") end),
            move, reset,
            Button(o.test, GetString(o.testTip), function() A.ShowPage("test") end)
    end

    -- "Where are you as a healer?", first on the page. more = an option of the toolset's own.
    function A.StepsBox(more)
        local steps = A.StepButtons()
        steps[#steps + 1] = more
        return A.OptionBox(GetString(A.WALK.where), GetString(SI_LIBFURY_STEPS_TIP), { steps }, nil, true)
    end

    -- The switch of a box on the screen. title = the name of the box.
    function A.BoxSwitch(key, title, tip)
        return A.Switch(key .. "On", string.format(GetString(SI_LIBFURY_SHOW_BOX), GetString(title)), GetString(tip))
    end

    -- The box of a part that has its own box on the screen, by the start of its saved fields: its switch, the
    -- options in `shows`, more groups, when it shows and its look.
    function A.PartBox(key, title, tip, shows, ...)
        local first = { heading = GetString(SI_LIBFURY_WHAT_IT_SHOWS), A.BoxSwitch(key, title, tip) }
        for _, option in ipairs(shows or {}) do first[#first + 1] = option end
        local groups = { first, ... }
        groups[#groups + 1] = A.When(key)
        groups[#groups + 1] = A.Look(key)
        return A.OptionBox(GetString(title), GetString(tip), groups, key .. "On")
    end

    -- Enemy debuffs and set timers are the same box in every role.
    function A.DebuffsBox() return A.PartBox("deb", SI_LIBFURY_BOX_DEBUFFS, SI_LIBFURY_DEB_TIP) end
    function A.SetsBox() return A.PartBox("sets", SI_LIBFURY_BOX_SETS, SI_LIBFURY_SETS_TIP) end

    -- Fights. key = the start of the saved fields; shows and opens = more options for its two groups; the rest = more
    -- groups.
    function A.FightsBox(key, shows, opens, ...)
        local off = A.Off(key .. "On")
        local first = { heading = GetString(SI_LIBFURY_WHAT_IT_SHOWS),
            A.Switch(key .. "On", GetString(SI_LIBFURY_KEEP_FIGHTS), GetString(SI_LIBFURY_KEEP_FIGHTS_TIP)),
            A.Switch(key .. "BossOnly", GetString(SI_LIBFURY_BOSS_ONLY), GetString(SI_LIBFURY_BOSS_ONLY_TIP), off),
            A.RoleSwitch(key, off, SI_LIBFURY_FIGHTS_ONLY_TIP),
            A.Slider(key .. "MinSeconds", GetString(SI_LIBFURY_MIN_SECONDS), GetString(SI_LIBFURY_MIN_SECONDS_TIP), 5, 120, 5, off) }
        for _, option in ipairs(shows or {}) do first[#first + 1] = option end
        local after = { heading = GetString(SI_LIBFURY_TOOL_WHEN),
            A.Switch(key .. "Open", GetString(SI_LIBFURY_OPEN_AFTER), GetString(SI_LIBFURY_OPEN_AFTER_TIP), off) }
        for _, option in ipairs(opens or {}) do after[#after + 1] = option end
        local clean = Button(SI_LIBFURY_W_DELETE_ALL_FIGHTS, GetString(SI_LIBFURY_DELETE_FIGHTS_TIP), function()
            A.SV().fights = {}
            A.RefreshPage("fights")
        end)
        clean.isDangerous, clean.warning = true, clean.tooltip
        after[#after + 1] = clean
        return A.OptionBox(GetString(SI_LIBFURY_FIGHTS), GetString(o.fightsTip), { first, after, ... }, key .. "On")
    end

    -- "Show players as": the names of others in this toolset's windows.
    function A.NamesOption()
        return A.Choice("namesAs", GetString(SI_LIBFURY_SHOW_PLAYERS_AS), GetString(SI_LIBFURY_SHOW_PLAYERS_AS_TIP),
            { GetString(SI_LIBFURY_AT_ACCOUNT), GetString(SI_LIBFURY_CHARACTER) }, { "account", "character" })
    end

    function A.PlacesBox()
        return A.OptionBox(GetString(SI_LIBFURY_PLACES), GetString(SI_LIBFURY_PLACES_TIP), { { A.PlaceButtons() } })
    end
    function A.CharactersBox()
        return A.OptionBox(GetString(SI_LIBFURY_W_CHARACTERS), GetString(SI_LIBFURY_CHAR_BOX_TIP), { A.chars.Controls() })
    end
end
