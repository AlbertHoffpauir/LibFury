-- Places: in the roles you tick, the boxes that show the same thing in Fury's Tank, Healer and DPS Toolset share one
-- place and size (a spot), so moving one moves the others. No role is ticked by default.

local L = LibFury
local Roles, RoleBox = L.Roles, L.RoleBox

local Places = {}
Roles.Places = Places

-- The boxes that share a spot, by the start of their saved fields. A toolset whose box has another name
-- says so in its o.spots.
local SAME = { alerts = "alerts", keep = "keep", grid = "grid", deb = "deb", sets = "sets", live = "live", trk = "trk" }

-- Where a new install and Reset places put such a box, from the middle of the screen to its own middle: the same in
-- every role, because only the boxes of your role show.
local FIRST = { alerts = { 0, -400 }, grid = { 740, -290 }, keep = { 740, 40 }, trk = { 740, 350 },
    deb = { -510, -200 }, sets = { -510, 0 }, live = { -510, 200 } }
local HALF_W, HALF_H = 130, 50   -- half of the usual size of a box, for one placed by its top left corner

-- Does the toolset "tank", "healer" or "dps" share its places.
function Places.On(key)
    local places = L.sv and L.sv.places
    return places ~= nil and places.roles[key] == true
end

-- The first toolset to join brings its places, the next ones take them. A box only one of them has brings its own.
function Places.Join(A)
    local places = L.sv.places
    if places and next(places.roles) then
        places.roles[A.about.key] = true
        return
    end
    L.sv.places = { roles = { [A.about.key] = true }, spots = {} }
    A.TakeSpots()
end
function Places.Leave(A) L.sv.places.roles[A.about.key] = nil end

-- The places of toolset A: A.PlaceOf(key) and what the settings page needs.
function Places.Add(A, o)
    local made = {}

    for _, key in ipairs(o.places) do
        local rule = o.spots and o.spots[key]
        local first = FIRST[rule and rule.name or SAME[key]]
        if first then
            local corner = rule and rule.corner
            A.defaults[key .. "X"] = first[1] - (corner and HALF_W or 0)
            A.defaults[key .. "Y"] = first[2] - (corner and HALF_H or 0)
        end
    end

    -- A character on "This character only" keeps its own places too.
    local function Linked() return Places.On(o.key) and not A.chars.IsOwn() end

    local function New(key)
        local rule = o.spots and o.spots[key] or { name = SAME[key] }
        local name, kind = rule.name, "spot." .. tostring(rule.name)
        if name then
            RoleBox.Want(kind, o.key, function()
                local sv = A.SV()
                return Linked() and sv[key .. "On"] == true and (sv.moving == true or A.WhenOk(key))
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
