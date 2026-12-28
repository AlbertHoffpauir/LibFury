-- The rotation bar: which of your own skills comes next, and the ones after it. Only the order is decided in this
-- file: it asks the game nothing and draws nothing. The fields of setup and state are in docs/CODE-NOTES.md.

local Roles = LibFury.Roles
local Rot = {}
Roles.Rotation = Rot

local DUE_MS = 1000             -- a timed skill comes up when this much of its time is left
local HEAVY_MS = 1500           -- how wide a heavy attack is drawn
local EXECUTE_SHARE = 0.25      -- an execute starts here when neither you nor the skill's text says so
local MOST = 24                 -- never look further ahead than this many casts

Rot.HEAVY = { key = "heavy", heavy = true, busyMs = HEAVY_MS, where = {} }

local TIMED = { dot = true, buff = true }

-- The first skill with this job that may be used now.
local function FirstOf(setup, job, May)
    for _, skill in ipairs(setup.skills) do
        if skill.job == job and May(skill) then return skill end
    end
end

-- Is the enemy low enough for your execute skill at this moment?
function Rot.InExecute(setup, state, at)
    local share = state.share
    if not share then return false end
    share = share - (state.fall or 0) * math.max(0, at - state.now)
    for _, skill in ipairs(setup.skills) do
        if skill.job == "execute" then
            local line = setup.executeShare or skill.line or EXECUTE_SHARE
            return share <= line
        end
    end
    return false
end

-- The timed skill that runs out soonest, once it is due. The kind you put first wins over the time left.
local function Due(setup, state, at, May)
    local best, bestLeft, bestFirst
    for _, skill in ipairs(setup.skills) do
        local left = (state.ends[skill.key] or 0) - at
        if TIMED[skill.job] and left <= DUE_MS and May(skill) then
            local first = skill.job == setup.first
            local better = not best or (first and not bestFirst) or (first == bestFirst and left < bestLeft)
            if better then best, bestLeft, bestFirst = skill, left, first end
        end
    end
    return best
end

local function UltReady(setup, state, skill)
    if setup.ultAt == "off" then return false end
    return state.ult >= math.max(skill.cost or 0, setup.ultAt or 0)
end

local function ChargesFull(setup, state, skill)
    local charge = skill.charge
    return charge ~= nil and (state.charges[charge.key] or 0) >= (setup.chargesAt or charge.full)
end

-- Before the fight: only the buffs that don't run.
local function BeforeFight(setup, state, at, May)
    if not setup.beforePull then return nil end
    return Due(setup, state, at, function(skill) return skill.job == "buff" and May(skill) end)
end

-- The next skill at a moment. state.low = your health is under your line; state.opener = the place in your opener.
function Rot.Pick(setup, state, at)
    local function Usable(skill)
        if state.onlyBar and not skill.where[state.onlyBar] then return false end
        return not (state.broke and state.broke[skill.key])
    end
    local heal = state.low and FirstOf(setup, "heal", Usable)
    if heal then return heal, "heal" end
    local step = setup.opener[state.opener]
    if step and Usable(step) then return step, "opener" end
    if not state.combat then return BeforeFight(setup, state, at, Usable), "before" end
    local executing = Rot.InExecute(setup, state, at)
    local function May(skill) return Usable(skill) and (not executing or skill.also == true) end
    local due = Due(setup, state, at, May)
    if due then return due, "due" end
    local ult = FirstOf(setup, "ult", function(skill) return May(skill) and UltReady(setup, state, skill) end)
    if ult then return ult, "ult" end
    local spender = FirstOf(setup, "charge", function(skill) return May(skill) and ChargesFull(setup, state, skill) end)
    if spender then return spender, "charge" end
    local execute = executing and FirstOf(setup, "execute", Usable)
    if execute then return execute, "execute" end
    local filler = FirstOf(setup, "spam", May)
    if filler then return filler, "spam" end
    return state.broke and next(state.broke) and Rot.HEAVY or nil, "heavy"
end

-- What a cast changes, as far as it can be known ahead.
local function After(state, skill, at, why)
    if why == "heal" then state.low = false end
    if why == "opener" then state.opener = state.opener + 1 end
    if skill.dur and skill.dur > 0 then state.ends[skill.key] = at + skill.dur end
    if skill.job == "ult" then state.ult = 0 end
    if skill.charge then state.charges[skill.charge.key] = 0 end
    local builds = skill.builds
    if builds then
        state.charges[builds.key] = math.min(builds.most, (state.charges[builds.key] or 0) + (builds.count or 1))
    end
    state.combat = state.combat or why ~= "before"
    state.broke = nil           -- what you can pay later is not known
end

local function CopyOf(list)
    local copy = {}
    for key, value in pairs(list) do copy[key] = value end
    return copy
end

-- The bar a skill is cast from: the one you are on when it is there too.
function Rot.BarOf(skill, bar)
    if skill.heavy or skill.where[bar] then return bar end
    return (next(skill.where))
end

-- The next casts from `at` until `untilMs`: { { skill, at, why, bar, swap, step } }, times in ms.
-- A stretch with nothing to cast is left out: the next timed skill then stands where it is due.
function Rot.Ahead(setup, state, at, untilMs)
    local sim = CopyOf(state)
    sim.ends, sim.charges = CopyOf(state.ends), CopyOf(state.charges)
    local list, bar = {}, state.bar
    for _ = 1, MOST do
        if at > untilMs then break end
        local skill, why = Rot.Pick(setup, sim, at)
        if skill then
            local from = Rot.BarOf(skill, bar)
            list[#list + 1] = { skill = skill, at = at, why = why, bar = from, swap = from ~= bar,
                step = why == "opener" and sim.opener or nil }
            bar = from
            After(sim, skill, at, why)
            at = at + skill.busyMs
        else
            at = Rot.NextDue(setup, sim, at)
            if not at then break end
        end
    end
    return list
end

-- When the next timed skill comes up, or nil. In the execute only the skills you added count.
function Rot.NextDue(setup, state, at)
    local executing = state.combat and Rot.InExecute(setup, state, at)
    local soonest
    for _, skill in ipairs(setup.skills) do
        local counts = TIMED[skill.job] and (not executing or skill.also)
            and (state.combat or (setup.beforePull and skill.job == "buff"))
            and not (state.onlyBar and not skill.where[state.onlyBar])
        local due = counts and (state.ends[skill.key] or 0) - DUE_MS
        if due and due > at and due < (soonest or math.huge) then soonest = due end
    end
    return soonest
end

-- May this key be held back? The skill that is next, and what must always work, never is.
local ALWAYS = { ult = true, heal = true, never = true }
function Rot.NotDue(setup, state, skill, at)
    if ALWAYS[skill.job] or skill.free then return false end
    local up = Rot.Pick(setup, state, at)
    return up ~= nil and not up.heavy and up.key ~= skill.key
end
