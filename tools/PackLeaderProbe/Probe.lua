-- PackLeader Probe: records which game data an add-on can read, in and out of combat.
-- It changes nothing in the game. Results are saved when you log out or type /reload.

local AUTO_SHOT = 75
local ASPECTS = { hawk = 13165, cheetah = 5118, pack = 13159 }
local MELEE_SPELLS = { wingClip = 2974, raptorStrike = 2973 }
local MAX_LOG = 400

local db, frame, statusText
local seen = {} -- steps observed in this session

local function isSecret(v)
    return type(issecretvalue) == "function" and issecretvalue(v) or false
end

-- A printable description of a value that never touches a hidden value.
local function describe(v)
    if isSecret(v) then return "SECRET" end
    if type(v) == "table" then
        if type(issecrettable) == "function" and issecrettable(v) then return "SECRET TABLE" end
        return "table"
    end
    return tostring(v)
end

-- Calls fn safely and describes everything it returns.
local function try(fn, ...)
    if type(fn) ~= "function" then return "MISSING" end
    local r = { pcall(fn, ...) }
    if not r[1] then
        return "ERROR " .. (isSecret(r[2]) and "SECRET" or tostring(r[2]):sub(1, 120))
    end
    local last = 1
    for i = 2, 12 do if isSecret(r[i]) or r[i] ~= nil then last = i end end
    if last == 1 then return "nil" end
    local out = {}
    for i = 2, last do out[#out + 1] = describe(r[i]) end
    return table.concat(out, ", ")
end

local function kindOf(text)
    if text:find("SECRET", 1, true) then return "hidden" end
    if text:find("^ERROR") then return "error" end
    if text == "MISSING" then return "missing" end
    if text == "nil" then return "empty" end
    return "readable"
end

local function context()
    local where = "world"
    if type(IsInInstance) == "function" then
        local ok, inside, kind = pcall(IsInInstance)
        if ok and not isSecret(inside) and inside then where = isSecret(kind) and "instance" or tostring(kind) end
    end
    return (InCombatLockdown() and "combat" or "calm") .. "/" .. where
end

local function record(name, text)
    local ctx = context()
    local test = db.results[name] or {}
    db.results[name] = test
    local byKind = test[ctx] or {}
    test[ctx] = byKind
    local kind = kindOf(text)
    local e = byKind[kind] or { count = 0, first = text }
    e.count, e.last = e.count + 1, text
    byKind[kind] = e
    return kind
end

local function addLog(name, text)
    local log = db.logs[name] or {}
    db.logs[name] = log
    if #log >= MAX_LOG then table.remove(log, 1) end
    log[#log + 1] = string.format("%.2f %s %s", GetTime(), context(), text)
end

local function ns(tbl, key) return type(tbl) == "table" and tbl[key] or nil end

local lastRange
local function readTarget()
    if not UnitExists("target") then return end
    record("target.canAttack", try(UnitCanAttack, "player", "target"))
    local parts = { "shot=" .. try(ns(C_Spell, "IsSpellInRange"), AUTO_SHOT, "target") }
    record("range.autoShot", parts[1]:sub(6))
    for name, id in pairs(MELEE_SPELLS) do
        local v = try(ns(C_Spell, "IsSpellInRange"), id, "target")
        record("range." .. name, v)
        parts[#parts + 1] = name .. "=" .. v
    end
    for i = 1, 4 do
        local v = try(CheckInteractDistance, "target", i)
        record("range.interact" .. i, v)
        parts[#parts + 1] = "i" .. i .. "=" .. v
    end
    local text = table.concat(parts, " ")
    if text ~= lastRange then
        lastRange = text
        addLog("range", text)
        seen.range = (seen.range or 0) + 1
    end
    record("aggro.targetIsMe", try(UnitIsUnit, "targettarget", "player"))
    record("aggro.targetIsPet", try(UnitIsUnit, "targettarget", "pet"))
    record("aggro.targetTargetExists", try(UnitExists, "targettarget"))
    local mine = try(UnitThreatSituation, "player", "target")
    record("aggro.myThreat", mine)
    record("aggro.petThreat", try(UnitThreatSituation, "pet", "target"))
    if InCombatLockdown() then
        if mine == "3" or mine == "2" then seen.aggroMe = true end
        if mine == "0" or mine == "1" then seen.aggroOther = true end
        if kindOf(mine) == "hidden" then seen.aggroMe, seen.aggroOther = true, true end
    end
end

local function readAspects()
    for name, id in pairs(ASPECTS) do
        local v = try(function()
            local aura = C_UnitAuras.GetPlayerAuraBySpellID(id)
            if isSecret(aura) then return aura end
            if aura == nil then return "not active" end
            return "active", aura.name
        end)
        record("aspect." .. name, v)
        record("aspect." .. name .. ".secrecy", try(ns(C_Secrets, "GetSpellAuraSecrecy"), id))
        record("aspect." .. name .. ".hiddenNow", try(ns(C_Secrets, "ShouldSpellAuraBeSecret"), id))
    end
    record("aspect.shapeshiftForm", try(GetShapeshiftForm))
    record("auras.hiddenNow", try(ns(C_Secrets, "ShouldAurasBeSecret")))
    -- Names of all buffs. Finds aspects whose spell id differs from the ones above.
    local names = {}
    for i = 1, 40 do
        local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok then names[#names + 1] = "ERROR" break end
        if isSecret(aura) then names[#names + 1] = "SECRET" break end
        if aura == nil then break end
        local okName, text = pcall(function() return describe(aura.name) .. ":" .. describe(aura.spellId) end)
        names[#names + 1] = okName and text or "ERROR"
    end
    record("auras.buffNames", #names > 0 and table.concat(names, "; ") or "none")
end

local growlState
local function readPet()
    record("pet.exists", try(UnitExists, "pet"))
    local ok, has = pcall(UnitExists, "pet")
    if not ok or isSecret(has) or not has then return end
    record("pet.level", try(UnitLevel, "pet"))
    record("pet.experience", try(GetPetExperience))
    record("pet.happiness", try(ns(C_PetInfo, "GetPetHappiness")))
    record("pet.loyalty", try(ns(C_PetInfo, "GetPetLoyalty")))
    record("pet.trainingPoints", try(ns(C_PetInfo, "GetPetTrainingPoints")))
    record("pet.foodTypes", try(ns(C_PetInfo, "GetPetFoodTypes")))
    for i = 1, 10 do
        local okInfo, name = pcall(GetPetActionInfo, i)
        if okInfo and not isSecret(name) and name == "Growl" then
            local text = try(GetPetActionInfo, i)
            record("pet.growl", text)
            if growlState and growlState ~= text then seen.growl = true end
            growlState = text
        end
    end
end

local function readPlayer()
    record("ammo.count", try(GetInventoryItemCount, "player", 0))
    record("ammo.itemID", try(GetInventoryItemID, "player", 0))
    record("shot.rangedDamage", try(UnitRangedDamage, "player"))
    record("shot.active", try(ns(C_Spell, "IsAutoRepeatSpell"), AUTO_SHOT))
    record("shot.speed", try(GetUnitSpeed, "player"))
end

-- Can an add-on see mana, and when it starts to come back after a cast?
local function readMana()
    record("mana.current", try(UnitPower, "player", 0))
    record("mana.max", try(UnitPowerMax, "player", 0))
    record("mana.hiddenNow", try(ns(C_Secrets, "ShouldUnitPowerBeSecret"), "player", 0))
    record("mana.regen", try(GetManaRegen))
    record("mana.powerRegen", try(GetPowerRegen))
end

-- What the pet's food list says about each item in the bags. Out of combat only.
local function readFood()
    if InCombatLockdown() or not ns(C_PetInfo, "CanPetEatItem") or not C_Container then return end
    local foods = 0
    for bag = 0, 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id then
                local v = try(C_PetInfo.CanPetEatItem, id)
                if v:find("^true") then foods = foods + 1 end
                record("pet.canEatItem", v)
            end
        end
    end
    record("pet.foodInBags", tostring(foods))
end

local STEPS = {
    { "Walk toward an enemy, from far away until you touch it", function() return (seen.range or 0) >= 4 end },
    { "Fire 10 auto shots, moving between some of them", function() return (seen.shots or 0) >= 10 end },
    { "In combat, change to Cheetah and back to Hawk", function() return (seen.aspectCasts or 0) >= 2 end },
    { "Turn Growl autocast off and on again", function() return seen.growl end },
    { "Let your pet hold the enemy, then pull it to you", function() return seen.aggroMe and seen.aggroOther end },
    { "Cast a spell that costs mana, then wait 10 seconds", function() return seen.manaWait end },
    { "Optional: fight once inside a dungeon", function() return seen.dungeon end },
}

local function updateWindow()
    if not statusText then return end
    local lines = {}
    for i, step in ipairs(STEPS) do
        lines[i] = (step[2]() and "|cff40ff40done|r  " or "|cffffd100to do|r  ") .. step[1]
    end
    lines[#lines + 1] = "\nWhen finished, type /reload to save the results."
    statusText:SetText(table.concat(lines, "\n"))
end

local function createWindow()
    frame = CreateFrame("Frame", "PackLeaderProbeFrame", UIParent, "BackdropTemplate")
    frame:SetSize(400, 185)
    frame:SetPoint("TOP", 0, -140)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        frame:SetBackdropColor(0, 0, 0, 0.75)
    end
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -8)
    title:SetText("PackLeader Probe (/plp hides or shows this)")
    statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusText:SetPoint("TOPLEFT", 12, -30)
    statusText:SetWidth(376)
    statusText:SetJustifyH("LEFT")
end

local function sample()
    readTarget()
    readAspects()
    readPet()
    readPlayer()
    readMana()
    if seen.lastManaCast and GetTime() - seen.lastManaCast >= 10 then seen.manaWait = true end
    if InCombatLockdown() and context() ~= "combat/world" then seen.dungeon = true end
    updateWindow()
end

local events = CreateFrame("Frame")
local handlers = {}

function handlers.PLAYER_LOGIN()
    local _, class = UnitClass("player")
    if class ~= "HUNTER" then
        print("PackLeader Probe: this character is not a hunter, so nothing is recorded.")
        return
    end
    local version, build, _, interface = GetBuildInfo()
    -- Earlier runs are kept, so a later login cannot erase results. A second run
    -- with loadedRuns = 0 means the client did not load saved variables.
    local saved = type(PackLeaderProbeDB) == "table" and PackLeaderProbeDB or {}
    saved.runs = saved.runs or {}
    db = {
        probe = "0.2.0", loadedRuns = #saved.runs, results = {}, logs = {},
        client = string.format("%s build %s interface %s", tostring(version), tostring(build), tostring(interface)),
        playerLevel = try(UnitLevel, "player"),
        autoShotInfo = try(function()
            local s = C_Spell.GetSpellInfo(AUTO_SHOT)
            return s.name, s.minRange, s.maxRange
        end),
    }
    table.insert(saved.runs, db)
    if #saved.runs > 5 then table.remove(saved.runs, 1) end
    PackLeaderProbeDB = saved
    createWindow()
    readFood()
    C_Timer.NewTicker(0.25, function()
        local ok, err = pcall(sample)
        if not ok then record("probe.failure", "ERROR " .. describe(err)) end
    end)
end

function handlers.PLAYER_SWING(...)
    local text = try(function(...) return ... end, ...)
    record("shot.swingEvent", text)
    addLog("swing", text .. " | speed " .. try(GetUnitSpeed, "player"))
end

function handlers.UNIT_SPELLCAST_SUCCEEDED(_, _, spellID)
    record("cast.playerSpellID", describe(spellID))
    if isSecret(spellID) then return end
    local cost = try(function()
        local costs = C_Spell.GetSpellPowerCost(spellID)
        if isSecret(costs) then return costs end
        for _, c in ipairs(costs or {}) do
            if isSecret(c.type) or c.type == 0 then return c.cost end
        end
        return "no mana"
    end)
    record("mana.spellCost", cost)
    addLog("cast", tostring(spellID) .. " " .. try(ns(C_Spell, "GetSpellName"), spellID) .. " | mana cost " .. cost)
    if cost ~= "no mana" and cost ~= "0" and kindOf(cost) ~= "error" then seen.lastManaCast = GetTime() end
    if spellID == AUTO_SHOT then seen.shots = (seen.shots or 0) + 1 end
    local ok, name = pcall(ns(C_Spell, "GetSpellName") or tostring, spellID)
    if ok and not isSecret(name) and type(name) == "string" and name:find("^Aspect") and InCombatLockdown() then
        seen.aspectCasts = (seen.aspectCasts or 0) + 1
    end
end

function handlers.UNIT_POWER_UPDATE(_, power)
    if isSecret(power) then return addLog("mana", "event with hidden type") end
    if power == "MANA" then addLog("mana", try(UnitPower, "player", 0)) end
end

events:SetScript("OnEvent", function(_, event, ...)
    if event ~= "PLAYER_LOGIN" and not db then return end
    local ok, err = pcall(handlers[event], ...)
    if not ok and db then record("probe.failure", "ERROR " .. describe(err)) end
end)
events:RegisterEvent("PLAYER_LOGIN")
-- An unknown event name raises an error on this client, so register it safely.
pcall(events.RegisterEvent, events, "PLAYER_SWING")
events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")

SLASH_PACKLEADERPROBE1 = "/plp"
SlashCmdList.PACKLEADERPROBE = function()
    if frame then frame:SetShown(not frame:IsShown()) end
end
