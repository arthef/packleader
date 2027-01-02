-- PackLeader Probe: the test tool for PackLeader. It shows what to test in the
-- current version, and records which game data an add-on can read.
-- It changes nothing in the game. Results are saved when you log out or type /reload.

-- WHAT TO TEST: update this list with every test version of PackLeader.
-- Each line: the text, and a check that turns it green by itself. Without a check, the player
-- clicks the line when it is done. saw(bar, text): PackLeader showed this text.
local TEST_VERSION = "0.9.8"
local saw
local TASKS = {
    { "Options: \"Always show the bars\" keeps all four bars on the screen",
        function() return saw("aggro", "Aggro: no fight") end },
    { "With it off and out of a fight: no shot, mana, or aggro bar" },
    { "With an enemy target: the distance bar shows, also before the fight",
        function() return saw("range", "yd") end },
    { "In a fight: the shot and mana bars appear; the shot bar goes away after it" },
    { "The 5-second bar stays after a fight until the 5 seconds are up" },
    { "Beasts to tame have coordinates, and the beasts are around there" },
    { "Your pets have tabs in the suggestions once two of them were out" },
    { "Tame a beast: your own pet's suggestions stay, and the beast gets a tab" },
    { "Click a tab: it shows that pet. Right-click removes the tab" },
    { "Release the beast and open the stable: its tab goes away" },
    { "A new pet: what you already know is green, not \"Tame for\"" },
    { "Tame one and learn it: its line turns green and says \"Learned\"",
        function() return saw("suggestions", "Learned ") end },
    { "Teach it to your pet with Beast Training: the line goes away" },
    { "A profession that is ready for its next rank is in the suggestions",
        function() return saw("suggestions", ": learn ") end },
    { "Options: \"Show the test list\" hides and shows this list, also after /reload" },
    { "Open an ammo shop: it fills your quiver or ammo pouch with the best ammo you can use" },
    { "Options: with \"Buy ammo up to\", it buys more than the quiver holds" },
    { "Close and open the shop again: it buys nothing more" },
    { "Summon Hawk: a timer shows, and the hawk leaves when it ends" },
    { "Two hawks at the same time: each one has its own timer" },
    { "In a dungeon: right-click the Growl warning. It stays away for this run" },
    { "Outside a fight: drag a warning. It moves on its own and stays there" },
    { "Play an hour, with a dungeon: no error windows" },
    { "In a group, for example a dungeon: the aggro bar says when someone else has the target",
        function() return IsInGroup() and saw("aggro", "Someone else has it") end },
}

local AUTO_SHOT = 75
local ASPECTS = { hawk = 13165, cheetah = 5118, pack = 13159 }
local MELEE_SPELLS = { wingClip = 2974, raptorStrike = 2973 }
local MAX_LOG = 400

local db, frame, note, checklist
local rows = {}
local texts = {} -- what PackLeader has shown so far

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
    end
    record("aggro.targetIsMe", try(UnitIsUnit, "targettarget", "player"))
    record("aggro.targetIsPet", try(UnitIsUnit, "targettarget", "pet"))
    record("aggro.targetTargetExists", try(UnitExists, "targettarget"))
    record("aggro.myThreat", try(UnitThreatSituation, "player", "target"))
    record("aggro.petThreat", try(UnitThreatSituation, "pet", "target"))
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

local function readPet()
    record("pet.exists", try(UnitExists, "pet"))
    local ok, has = pcall(UnitExists, "pet")
    if not ok or isSecret(has) or not has then return end
    record("pet.dead", try(UnitIsDead, "pet"))
    record("pet.name", try(function() -- only what kind of answer it is, never the name
        local name = UnitName("pet")
        return isSecret(name) and "hidden" or name == nil and "none" or name == UNKNOWNOBJECT and "unknown" or "known"
    end))
    record("pet.spellCount", try(ns(C_SpellBook, "HasPetSpells")))
    record("pet.atStable", try(ns(C_StableInfo, "IsAtStableMaster")))
    record("pet.family", try(UnitCreatureFamily, "pet"))
    record("pet.level", try(UnitLevel, "pet"))
    record("pet.experience", try(GetPetExperience))
    record("pet.happiness", try(ns(C_PetInfo, "GetPetHappiness")))
    record("pet.loyalty", try(ns(C_PetInfo, "GetPetLoyalty")))
    record("pet.trainingPoints", try(ns(C_PetInfo, "GetPetTrainingPoints")))
    record("pet.foodTypes", try(ns(C_PetInfo, "GetPetFoodTypes")))
    for i = 1, 10 do
        local okInfo, name = pcall(GetPetActionInfo, i)
        if okInfo and not isSecret(name) and name == "Growl" then
            record("pet.growl", try(GetPetActionInfo, i))
        end
    end
end

local function readPlayer()
    record("ammo.count", try(GetInventoryItemCount, "player", 0))
    record("ammo.itemID", try(GetInventoryItemID, "player", 0))
    for bag = 0, 4 do record("ammo.bag" .. bag, try(ns(C_Container, "GetContainerNumFreeSlots"), bag)) end -- free slots, kind of bag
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
                if v:find("^true") then
                    foods = foods + 1
                    record("pet.foodItem", tostring(id))
                end
                record("pet.canEatItem", v)
            end
        end
    end
    record("pet.foodInBags", tostring(foods))
end

-- In a group: what the aggro bar says, and the threat behind it, at each change
local lastAggro
local function readGroupAggro()
    if not IsInGroup() then return end
    local f = PackLeader_aggro
    local text = (f and f:IsShown() and f.text:GetText() or "no bar") .. " | me " .. try(UnitThreatSituation, "player", "target")
        .. " | pet " .. try(UnitThreatSituation, "pet", "target")
    if text ~= lastAggro then addLog("aggro", text) end
    lastAggro = text
end

-- The bars and warnings that PackLeader shows right now, by name.
local function readPackLeader()
    readGroupAggro()
    record("hawk.totem", try(GetTotemInfo, 1))
    for _, key in ipairs({ "range", "shot", "mana", "warnings", "aggro", "enemy", "pet", "feed", "suggestions" }) do
        local f = _G["PackLeader_" .. key]
        local text = f and f:IsShown() and (f.shownText or f.text and f.text:GetText()) or ""
        texts[key] = texts[key] or {}
        if key == "suggestions" and text ~= "" and not texts[key][text] then addLog(key, text) end
        if text ~= "" then texts[key][text] = true end
    end
end

function saw(key, part)
    for text in pairs(texts[key] or {}) do
        if text:find(part, 1, true) then return true end
    end
    return false
end

local LOOK = { done = "|cff40ff40done|r", problem = "|cffff4040problem|r" }

local function updateWindow()
    local installed = try(ns(C_AddOns, "GetAddOnMetadata"), "PackLeader", "Version")
    for i, task in ipairs(TASKS) do
        if not checklist.status[i] and task[2] and task[2]() then checklist.status[i] = "done" end
        rows[i].text:SetText((LOOK[checklist.status[i]] or "|cffffd100to do|r") .. "  " .. task[1])
    end
    note:SetText(installed == TEST_VERSION and "Click: done. Right-click: problem. Click again to undo. Type /reload to save."
        or "|cffff4040This list is for " .. TEST_VERSION .. ", but PackLeader is " .. installed .. ".|r")
end

-- A click marks a line as done and a right-click as a problem. The same click again undoes it.
local function clicked(i, button)
    local mark = button == "RightButton" and "problem" or "done"
    checklist.status[i] = checklist.status[i] ~= mark and mark or nil
    if not checklist.status[i] then texts = {} end
    updateWindow()
end

local function createWindow()
    frame = CreateFrame("Frame", "PackLeaderProbeFrame", UIParent, "BackdropTemplate")
    frame:SetSize(470, 62 + #TASKS * 18)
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
    title:SetText("Test PackLeader " .. TEST_VERSION .. " (/plp hides or shows this)")
    for i = 1, #TASKS do
        local row = CreateFrame("Button", nil, frame)
        row:SetSize(450, 18)
        row:SetPoint("TOPLEFT", 10, -12 - i * 18)
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT")
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnClick", function(_, button) clicked(i, button) end)
        rows[i] = row
    end
    note = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    note:SetPoint("BOTTOM", 0, 8)
end

-- What the Beast Training window (or a trainer) lists, and which spells the pet has.
-- Read once per window and again when the list or the training points change.
local lastTrainer
local function readTrainer()
    if not (ClassTrainerFrame and ClassTrainerFrame:IsShown()) then lastTrainer = nil return end
    local kind = try(ns(C_Trainer, "GetTrainerType"))
    local ok, count = pcall(GetNumTrainerServices)
    if not ok or isSecret(count) or not count or count == 0 then return end
    local key = kind .. "/" .. count .. "/" .. try(ns(C_PetInfo, "GetPetTrainingPoints"))
    if key == lastTrainer then return end
    lastTrainer = key
    local list = { key = key, services = {}, petSpells = {}, filters = {} }
    for _, filter in ipairs({ "available", "unavailable", "used" }) do
        list.filters[filter] = try(GetTrainerServiceTypeFilter, filter)
    end
    for i = 1, count do
        list.services[i] = try(GetTrainerServiceInfo, i) .. " | cost " .. try(GetTrainerServiceCost, i)
            .. " | needs " .. try(GetTrainerServiceAbilityReq, i, 1)
    end
    local okPet, spells = pcall(ns(C_SpellBook, "HasPetSpells") or error)
    if okPet and not isSecret(spells) then
        for i = 1, spells or 0 do
            list.petSpells[i] = try(C_SpellBook.GetSpellBookItemName, i, Enum.SpellBookSpellBank.Pet)
        end
    end
    db.trainers = db.trainers or {}
    db.trainers[kind .. "/" .. try(UnitName, "npc")] = list
end

-- Skill, maximum, and id of each profession
local function readProfessions()
    local slots = { pcall(GetProfessions) }
    for i = 2, slots[1] and 6 or 1 do
        if slots[i] then record("profession." .. (i - 1), try(GetProfessionInfo, slots[i])) end
    end
end

local function sample()
    readProfessions()
    readTrainer()
    readTarget()
    readAspects()
    readPet()
    readPlayer()
    readMana()
    readPackLeader()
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
        probe = "0.9.9", loadedRuns = #saved.runs, results = {}, logs = {},
        client = string.format("%s build %s interface %s", tostring(version), tostring(build), tostring(interface)),
        playerLevel = try(UnitLevel, "player"),
        autoShotInfo = try(function()
            local s = C_Spell.GetSpellInfo(AUTO_SHOT)
            return s.name, s.minRange, s.maxRange
        end),
    }
    table.insert(saved.runs, db)
    if #saved.runs > 5 then table.remove(saved.runs, 1) end
    checklist = type(saved.checklist) == "table" and saved.checklist or {}
    if checklist.version ~= TEST_VERSION then
        -- A new version keeps what is done, when the line is still the same.
        local done, status = {}, {}
        for i, text in pairs(checklist.tasks or {}) do done[text] = (checklist.status or {})[i] == "done" end
        for i, task in ipairs(TASKS) do status[i] = done[task[1]] and "done" or nil end
        checklist = { version = TEST_VERSION, status = status }
    end
    saved.checklist = checklist
    checklist.tasks = {}
    for i, task in ipairs(TASKS) do checklist.tasks[i] = task[1] end
    PackLeaderProbeDB = saved
    createWindow()
    frame:SetShown(saved.shown == true)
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
end

function handlers.UNIT_POWER_UPDATE(_, power)
    if isSecret(power) then return addLog("mana", "event with hidden type") end
    if power == "MANA" then addLog("mana", try(UnitPower, "player", 0)) end
end

-- How the game tells that a tamed beast taught something
function handlers.LEARNED_SPELL_IN_SKILL_LINE(id)
    addLog("learned", "event " .. describe(id) .. " " .. try(ns(C_Spell, "GetSpellName"), id)
        .. " | " .. try(ns(C_Spell, "GetSpellSubtext"), id))
end

function handlers.CHAT_MSG_SYSTEM(text)
    if isSecret(text) then return addLog("learned", "chat line is hidden") end
    local id = text:match("|Hspell:(%d+)")
    if id then addLog("learned", "chat " .. text:gsub("|", "!") .. " | " .. try(ns(C_Spell, "GetSpellSubtext"), tonumber(id))) end
end

events:SetScript("OnEvent", function(_, event, ...)
    if event ~= "PLAYER_LOGIN" and not db then return end
    local ok, err = pcall(handlers[event], ...)
    if not ok and db then record("probe.failure", "ERROR " .. describe(err)) end
end)
events:RegisterEvent("PLAYER_LOGIN")
-- An unknown event name raises an error on this client, so register it safely.
for _, name in ipairs({ "PLAYER_SWING", "LEARNED_SPELL_IN_SKILL_LINE", "CHAT_MSG_SYSTEM" }) do
    pcall(events.RegisterEvent, events, name)
end
events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")

-- For the checkbox in PackLeader's settings. The list is hidden until the player turns it on.
PackLeaderProbe = {}
function PackLeaderProbe.isShown() return frame ~= nil and frame:IsShown() end
function PackLeaderProbe.setShown(on)
    if not frame then return end
    PackLeaderProbeDB.shown = on or nil
    frame:SetShown(on)
end

SLASH_PACKLEADERPROBE1 = "/plp"
SlashCmdList.PACKLEADERPROBE = function()
    PackLeaderProbe.setShown(not PackLeaderProbe.isShown())
end
