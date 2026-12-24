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

    -- Fights. shows and opens = more options for its two groups; the rest = more groups.
    function A.FightsBox(shows, opens, ...)
        local off = A.Off("fightsOn")
        local first = { heading = GetString(SI_LIBFURY_WHAT_IT_SHOWS),
            A.Switch("fightsOn", GetString(SI_LIBFURY_KEEP_FIGHTS), GetString(SI_LIBFURY_KEEP_FIGHTS_TIP)),
            A.Fights.PartsOption(),
            A.Switch("fightsBossOnly", GetString(SI_LIBFURY_BOSS_ONLY), GetString(SI_LIBFURY_BOSS_ONLY_TIP), off),
            A.RoleSwitch("fights", off, SI_LIBFURY_FIGHTS_ONLY_TIP),
            A.Slider("fightsMinSeconds", GetString(SI_LIBFURY_MIN_SECONDS), GetString(SI_LIBFURY_MIN_SECONDS_TIP), 5, 120, 5, off),
            A.Slider("fightsMax", GetString(SI_LIBFURY_MOST_FIGHTS), GetString(SI_LIBFURY_MOST_FIGHTS_TIP), 1, 30, 1, off) }
        for _, option in ipairs(shows or {}) do first[#first + 1] = option end
        local after = { heading = GetString(SI_LIBFURY_TOOL_WHEN),
            A.Switch("fightsOpen", GetString(SI_LIBFURY_OPEN_AFTER), GetString(SI_LIBFURY_OPEN_AFTER_TIP), off),
            A.Switch("encounterLog", GetString(SI_LIBFURY_LOG_SWITCH), GetString(SI_LIBFURY_LOG_SWITCH_TIP)) }
        for _, option in ipairs(opens or {}) do after[#after + 1] = option end
        local clean = Button(SI_LIBFURY_W_DELETE_ALL_FIGHTS, GetString(SI_LIBFURY_DELETE_FIGHTS_TIP), function()
            A.SV().fights = {}
            A.RefreshPage("fights")
        end)
        clean.isDangerous, clean.warning = true, clean.tooltip
        after[#after + 1] = clean
        return A.OptionBox(GetString(SI_LIBFURY_FIGHTS), GetString(o.fightsTip), { first, after, ... }, "fightsOn")
    end

    -- "Show players as": the names of others in this toolset's windows.
    function A.NamesOption()
        return A.Choice("namesAs", GetString(SI_LIBFURY_SHOW_PLAYERS_AS), GetString(SI_LIBFURY_SHOW_PLAYERS_AS_TIP),
            { GetString(SI_LIBFURY_AT_ACCOUNT), GetString(SI_LIBFURY_CHARACTER) }, { "account", "character" })
    end

    function A.PlacesBox()
        return A.OptionBox(GetString(SI_LIBFURY_PLACES), GetString(SI_LIBFURY_PLACES_TIP), { { A.PlaceButtons() }, A.BoxLook({ o.key }) })
    end
    function A.CharactersBox()
        return A.OptionBox(GetString(SI_LIBFURY_W_CHARACTERS), GetString(SI_LIBFURY_CHAR_BOX_TIP), { A.chars.Controls() })
    end

    -- The whole page. more = an option of the toolset's own in "Where are you?"; the rest = its own boxes.
    function A.PageOptions(intro, more, ...)
        local page = { A.TopOptions(intro) }
        local boxes = { A.StepsBox(more), A.CharactersBox(), A.PlacesBox(), ... }
        for _, box in ipairs(A.HudBoxes()) do boxes[#boxes + 1] = box end
        for _, box in ipairs(boxes) do page[#page + 1] = box end
        return page
    end
end
