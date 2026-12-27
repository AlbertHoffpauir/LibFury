-- Travel: who you could jump to and what a wayshrine costs, for the addons that take you to a trader.

local L = LibFury

-- What wayshrine travel costs right now (the game charges the same for any wayshrine).
function L.TravelCost()
    for nodeIndex = 1, GetNumFastTravelNodes() do
        local known, _, _, _, _, _, poiType = GetFastTravelNodeInfo(nodeIndex)
        if known and poiType == POI_TYPE_WAYSHRINE then return GetRecallCost(nodeIndex) end
    end
    return nil
end

-- Everyone online you could jump to, with the zone they stand in: group members, then
-- guildmates, then friends. Each person once.
function L.OnlinePeople()
    local me, people, seen = GetDisplayName(), {}, {}
    local function Add(kind, name, key, zoneId)
        if key and key ~= "" and key ~= me and not seen[key] then
            seen[key] = true
            people[#people + 1] = { kind = kind, name = name, key = key, zoneId = zoneId }
        end
    end
    for i = 1, GetGroupSize() do
        local tag = GetGroupUnitTagByIndex(i)
        if tag and IsUnitOnline(tag) and not AreUnitsEqual(tag, "player") then
            Add("group", GetUnitName(tag), GetUnitDisplayName(tag), GetZoneId(GetUnitZoneIndex(tag)))
        end
    end
    for g = 1, GetNumGuilds() do
        local guildId = GetGuildId(g)
        for i = 1, GetNumGuildMembers(guildId) do
            local name, _, _, status = GetGuildMemberInfo(guildId, i)
            if status ~= PLAYER_STATUS_OFFLINE then
                local _, _, _, _, _, _, _, zoneId = GetGuildMemberCharacterInfo(guildId, i)
                Add("guild", name, name, zoneId)
            end
        end
    end
    for i = 1, GetNumFriends() do
        local name, _, status = GetFriendInfo(i)
        if status ~= PLAYER_STATUS_OFFLINE then
            local _, _, _, _, _, _, _, zoneId = GetFriendCharacterInfo(i)
            Add("friend", name, name, zoneId)
        end
    end
    return people
end
