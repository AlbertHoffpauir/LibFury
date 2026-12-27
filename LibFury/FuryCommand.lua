-- /fury without the Command Center, and one welcome line for several new addons.

local L = LibFury
local Inner = L.inner

-- /fury without a host: lists the installed Fury addons; "/fury ledger" opens the one with
-- that word in its name. Set once you are in the world, only with two or more Fury addons and
-- only when no addon (the Command Center) took the command.
local FURY_TAG_COLOR = ZO_ColorDef:New("A08CFF")   -- the [Fury] tag when no theme is set
local function FurySay(text)
    local T = L.themes[1]
    local tag = T and T.TAG and (T.TAG .. "[Fury]|r") or FURY_TAG_COLOR:Colorize("[Fury]")
    CHAT_ROUTER:AddSystemMessage(tag .. " " .. text)
end

local function FurySlash(text)
    local word = zo_strlower(zo_strtrim(text or ""))
    if word == "stealth" then L:ToggleStealth() return end
    local list = L:Installed()
    if word == "move" and list[1] then list[1].theme.StartMoving() return end
    if word ~= "" and word ~= "help" then
        for _, entry in ipairs(list) do
            if zo_plainstrfind(zo_strlower(entry.chat), word) then entry.open() return end
        end
        FurySay(string.format(GetString(SI_LIBFURY_FURY_NO_MATCH), word))
    end
    FurySay(GetString(SI_LIBFURY_FURY_LIST))
    for _, entry in ipairs(list) do FurySay("  " .. entry.name) end
end
Inner.FurySay, Inner.FurySlash = FurySay, FurySlash

-- The welcome line (T.Welcome). One new addon: its own line, as before. Several in one login:
-- one line that names them, in place of one line each.
local welcomes, welcomeTurn = {}, 0

function L:QueueWelcome(T, name, text)
    welcomes[#welcomes + 1] = { T = T, name = name, text = text }
    welcomeTurn = welcomeTurn + 1
    local turn = welcomeTurn
    zo_callLater(function()
        if turn ~= welcomeTurn then return end   -- another one came in: its timer prints them all
        local list = welcomes
        welcomes = {}
        local stealth = L:IsStealth()
        local shown = {}
        for _, w in ipairs(list) do
            if not (stealth and L:IsPrivate(w.name)) then shown[#shown + 1] = w end
        end
        if #shown == 0 then return end
        if #shown == 1 then
            shown[1].T.Chat(shown[1].text, nil, "minor")
            return
        end
        table.sort(shown, function(a, b) return a.name < b.name end)
        local names = {}
        for i, w in ipairs(shown) do names[i] = w.name end
        shown[1].T.ChatAs("Fury", string.format(GetString(SI_LIBFURY_WELCOME_MANY), table.concat(names, ", ")), nil, "minor")
    end, 2500)
end
