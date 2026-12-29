-- The only place that asks the game for data. A value the game hides comes back
-- as nil here, so the rest of the add-on never touches a hidden value.
local _, PL = ...

local AUTO_SHOT, WING_CLIP, MANA = 75, 2974, 0
local INTERACT_28_YARDS, INTERACT_10_YARDS = 1, 3

local Read = {}
PL.Read = Read

local function visible(v)
    if type(issecretvalue) == "function" and issecretvalue(v) then return nil end
    return v
end
Read.visible = visible

local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok then return nil end
    return visible(v)
end

-- true, false, or nil when the game gives no answer
local function flag(fn, ...)
    local v = call(fn, ...)
    if v == nil then return nil end
    return v ~= false and v ~= 0
end

function Read.isHunter()
    local ok, _, class = pcall(UnitClass, "player")
    return ok and visible(class) == "HUNTER"
end

function Read.hasEnemyTarget()
    return flag(UnitExists, "target") == true
        and flag(UnitCanAttack, "player", "target") == true
        and flag(UnitIsDead, "target") ~= true
end

function Read.targetRange()
    return {
        shot = flag(C_Spell.IsSpellInRange, AUTO_SHOT, "target"),
        melee = flag(C_Spell.IsSpellInRange, WING_CLIP, "target"),
        within28 = flag(CheckInteractDistance, "target", INTERACT_28_YARDS),
        within10 = flag(CheckInteractDistance, "target", INTERACT_10_YARDS),
    }
end

-- Mana cost of a spell, 0 when it costs none, nil when unknown.
function Read.manaCost(spellID)
    if visible(spellID) == nil then return nil end
    local costs = call(C_Spell.GetSpellPowerCost, spellID)
    if type(costs) ~= "table" then return nil end
    for _, c in ipairs(costs) do
        if visible(c.type) == MANA then return visible(c.cost) end
    end
    return 0
end
