-- Places: "Same places in every role". With it on, the boxes that show the same thing in Fury's Tank, Healer
-- and DPS Toolset share one place and size (a spot), so moving one moves the others. Off by default.

local L = LibFury
local Roles, RoleBox = L.Roles, L.RoleBox

local Places = {}
Roles.Places = Places

-- The boxes that share a spot, by the start of their saved fields. A toolset whose box has another name
-- says so in its o.spots.
local SAME = { alerts = "alerts", keep = "keep", grid = "grid", deb = "deb", sets = "sets", live = "live", trk = "trk" }

function Places.On() return L.sv ~= nil and L.sv.places ~= nil and L.sv.places.on == true end

-- The shared spots start where the boxes of toolset A are now; a box only the others have brings its own.
function Places.Start(A)
    L.sv.places = { on = true, spots = {} }
    A.TakeSpots()
    Roles.Refresh()
end

function Places.Set(on, A)
    if on then
        Places.Start(A)
    elseif L.sv.places then
        L.sv.places.on = false
        Roles.Refresh()
    end
end

-- The places of toolset A: A.PlaceOf(key) and what the settings page needs.
function Places.Add(A, o)
    local made = {}

    -- A character on "This character only" keeps its own places too.
    local function Linked() return Places.On() and not A.chars.IsOwn() end

    local function New(key)
        local rule = o.spots and o.spots[key] or { name = SAME[key] }
        local name, kind = rule.name, "spot." .. tostring(rule.name)
        if name then
            RoleBox.Want(kind, o.key, function()
                local sv = A.SV()
                return sv[key .. "On"] == true and (sv.moving == true or A.WhenOk(key))
            end)
        end
        return RoleBox.Place(A.SV, { key .. "X", key .. "Y", key .. "Scale" }, {
            low = rule.low, high = rule.high, corner = rule.corner,
            Spot = function(place)
                if not name or not Linked() then return nil end
                local spots = L.sv.places.spots
                spots[name] = spots[name] or place.Own()
                return spots[name]
            end,
            Moved = function() Roles.Refresh(o.key) end,
            -- Boxes in one spot would cover each other: only the one of your role shows.
            Yields = function() return name ~= nil and Linked() and not RoleBox.Mine(kind, o.key) end,
        })
    end

    function A.PlaceOf(key)
        made[key] = made[key] or New(key)
        return made[key]
    end

    function A.TakeSpots()
        if not Linked() then return end
        for _, key in ipairs(o.places) do
            local rule = o.spots and o.spots[key]
            local name = rule and rule.name or SAME[key]
            if name then L.sv.places.spots[name] = A.PlaceOf(key).Own() end
        end
    end
end
