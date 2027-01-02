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

local SUMMON_HAWK = 1293241 -- rank 1; all ranks share the name
function Read.isHawk(spellID)
    local name = visible(spellID) and call(C_Spell.GetSpellName, spellID)
    return name ~= nil and name == call(C_Spell.GetSpellName, SUMMON_HAWK)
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

function Read.inCombat() return flag(InCombatLockdown) end
function Read.isDead() return flag(UnitIsDeadOrGhost, "player") end

-- true in a dungeon or raid, false elsewhere, nil when unknown
function Read.inDungeon()
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or visible(inside) == nil then return nil end
    kind = visible(kind)
    if inside and kind == nil then return nil end
    return (inside and (kind == "party" or kind == "raid")) and true or false
end

-- Aspects are matched by name, because each rank has its own spell id.
local ASPECT_IDS = { hawk = 13165, cheetah = 5118, pack = 13159, monkey = 13163, beast = 13161, wild = 20043 }
local HAWK_RANKS = { 13165, 14318, 14319, 14320, 14321, 14322, 25296 }
local GROWL = 2649
local aspectByName

local function aspectKey(name)
    if type(name) ~= "string" then return nil end
    if not aspectByName or not next(aspectByName) then
        aspectByName = {}
        for key, id in pairs(ASPECT_IDS) do
            local known = call(C_Spell.GetSpellName, id)
            if known then aspectByName[known] = key end
        end
    end
    return aspectByName[name]
end

function Read.aspectOfSpell(spellID)
    if visible(spellID) == nil then return nil end
    return aspectKey(call(C_Spell.GetSpellName, spellID))
end

-- The active aspect, "none", or nil when buffs cannot be read (in combat).
function Read.activeAspect()
    if flag(C_Secrets and C_Secrets.ShouldAurasBeSecret) or Read.inCombat() then return nil end
    for i = 1, 40 do
        local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok or (aura ~= nil and visible(aura) == nil) then return nil end
        if aura == nil then return "none" end
        local key = aspectKey(visible(aura.name))
        -- Another hunter's Aspect of the Pack is not ours to turn off.
        local source = visible(aura.sourceUnit)
        if key and (source == nil or source == "player") then return key end
    end
    return "none"
end

function Read.knowsHawk()
    local known = C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell
    for _, id in ipairs(HAWK_RANKS) do
        if flag(known, id) then return true end
    end
    return false
end

-- true or false for Growl's autocast, nil without a pet that has Growl
function Read.growlAutocast()
    if not flag(UnitExists, "pet") or flag(UnitIsDead, "pet") then return nil end
    local growl = call(C_Spell.GetSpellName, GROWL)
    if not growl then return nil end
    for slot = 1, 10 do
        local ok, name, _, _, _, allowed, enabled = pcall(GetPetActionInfo, slot)
        if ok and visible(name) == growl then
            if not visible(allowed) then return nil end
            return visible(enabled) and true or false
        end
    end
    return nil
end

local RANGED_SLOT, WEAPON, PROJECTILE = 18, 2, 6
-- The kind of ammo for each kind of weapon: arrows for bows and crossbows, bullets for guns
local AMMO_FOR = { [2] = 2, [18] = 2, [3] = 3 }
-- The kind of bag that holds only this ammo: quivers and ammo pouches, as the game numbers them
local BAG_FOR = { [2] = 1, [3] = 2 }

-- Item class and kind, as the game numbers them
local function itemKind(item)
    local ok, _, _, _, _, _, class, kind = pcall(C_Item.GetItemInfoInstant, item)
    if ok then return visible(class), visible(kind) end
end

-- Item level, the hunter level it needs, and how many fit in one slot, or nil while the game still loads the item
local function itemLevels(item)
    local ok, _, _, _, level, needs, _, _, stack = pcall(C_Item.GetItemInfo, item)
    level, needs, stack = ok and visible(level), ok and visible(needs), ok and visible(stack)
    if level and needs and stack then return level, needs, stack end
end

-- The ammo for the hunter's weapon that the open shop sells, the ammo in the bags, and the
-- number of empty slots in quivers or ammo pouches for it.
-- nil while the game still loads something; an empty shop list when there is nothing to buy.
function Read.ammoShop()
    local weapon = call(GetInventoryItemID, "player", RANGED_SLOT)
    local class, kind = itemKind(weapon)
    local fits = class == WEAPON and AMMO_FOR[kind]
    if not fits then return {}, {}, 0 end
    local function isAmmo(item)
        local c, k = itemKind(item)
        return c == PROJECTILE and k == fits
    end
    local shop, bags, freeSlots = {}, {}, 0
    for i = 1, call(GetMerchantNumItems) or 0 do
        local item = call(GetMerchantItemID, i)
        if not item then return nil end
        if isAmmo(item) then
            local info, level, needs, stack = call(C_MerchantFrame.GetItemInfo, i), itemLevels(item)
            if not info or not level then return nil end
            local left = visible(info.numAvailable) or 0
            if visible(info.hasExtendedCost) == false then
                shop[#shop + 1] = {
                    index = i, item = item, name = visible(info.name) or "ammo", level = level, needs = needs,
                    pack = visible(info.stackCount) or 0, price = visible(info.price) or 0, left = left >= 0 and left or nil,
                    stack = stack,
                }
            end
        end
    end
    if not shop[1] then return shop, bags, 0 end
    for bag = 0, 4 do
        local ok, free, family = pcall(C_Container.GetContainerNumFreeSlots, bag)
        local quiver = ok and visible(family) == BAG_FOR[fits]
        if quiver then freeSlots = freeSlots + (visible(free) or 0) end
        for slot = 1, call(C_Container.GetContainerNumSlots, bag) or 0 do
            local item = call(C_Container.GetContainerItemID, bag, slot)
            if item and isAmmo(item) then
                local info, level, needs = call(C_Container.GetContainerItemInfo, bag, slot), itemLevels(item)
                local count = info and visible(info.stackCount)
                if not count or not level then return nil end
                bags[#bags + 1] = { item = item, level = level, needs = needs, count = count, quiver = quiver }
            end
        end
    end
    return shop, bags, freeSlots
end

function Read.money() return call(GetMoney) end
function Read.equippedAmmo() return call(GetInventoryItemID, "player", 0) end

-- Arrows or bullets left. An empty ammo slot counts as 0.
function Read.ammo()
    local ok, item = pcall(GetInventoryItemID, "player", 0)
    if not ok or (item ~= nil and visible(item) == nil) then return nil end
    if item == nil then return 0 end
    return call(GetInventoryItemCount, "player", 0)
end

-- 0 to 3, false when the unit is not fighting the target, nil when hidden
function Read.threat(unit)
    if unit == "pet" and flag(UnitExists, "pet") == false then return false end
    local ok, v = pcall(UnitThreatSituation, unit, "target")
    if not ok then return nil end
    if v == nil then return false end
    return visible(v)
end

-- The living hunter pet, or nil.
-- evenDead: also a dead pet, which still has its level and abilities.
function Read.pet(evenDead)
    if not flag(UnitExists, "pet") or not evenDead and flag(UnitIsDead, "pet") then return nil end
    local happiness = call(C_PetInfo.GetPetHappiness)
    if not happiness and not flag(UnitIsDead, "pet") then return nil end
    local ok, xp, xpMax = pcall(GetPetExperience)
    return {
        level = call(UnitLevel, "pet"), hunterLevel = call(UnitLevel, "player"), happiness = happiness,
        xp = ok and visible(xp) or nil, xpMax = ok and visible(xpMax) or nil,
    }
end

-- Everything in the bags that the pet eats.
function Read.petFood()
    local foods = {}
    for bag = 0, 4 do
        for slot = 1, call(C_Container.GetContainerNumSlots, bag) or 0 do
            local item = call(C_Container.GetContainerItemID, bag, slot)
            if item and flag(C_PetInfo.CanPetEatItem, item) then
                local info = call(C_Container.GetContainerItemInfo, bag, slot)
                local ok, _, _, _, level = pcall(C_Item.GetItemInfo, item)
                foods[#foods + 1] = {
                    bag = bag, slot = slot, item = item, level = ok and visible(level) or 0,
                    count = type(info) == "table" and visible(info.stackCount) or 1,
                }
            end
        end
    end
    return foods
end

function Read.itemIcon(item) return call(C_Item.GetItemIconByID, item) end

-- The name plate over the target, or nil when there is none on the screen.
function Read.targetPlate()
    return C_NamePlate and call(C_NamePlate.GetNamePlateForUnit, "target") or nil
end

local BEAST_TRAINING, TRAINER = 3, 0
-- A trainer that lists one of these is a hunter trainer: Raptor Strike, Hunter's Mark,
-- Arcane Shot, Serpent Sting, Aspect of the Hawk, Multi-Shot, Mend Pet.
local HUNTER_SPELLS = { 2973, 1130, 3044, 1978, 13165, 2643, 136 }

-- What the open window lists, and which one it is: "pet" (Beast Training), "hunter" (hunter
-- trainer), or "petTrainer" (recognized by abilities that the pet has). nil for other trainers.
-- For "pet" also whether the window's filter hides something that can be taught.
function Read.trainerList()
    local kind, count = call(C_Trainer and C_Trainer.GetTrainerType), call(GetNumTrainerServices)
    if (kind ~= BEAST_TRAINING and kind ~= TRAINER) or not count then return nil end
    local isHunter = {}
    for _, id in ipairs(HUNTER_SPELLS) do
        local name = call(C_Spell.GetSpellName, id)
        if name then isHunter[name] = true end
    end
    local isPets = kind == TRAINER and Read.petKnown() or {}
    local growl = call(C_Spell.GetSpellName, GROWL)
    if growl then isPets[growl] = 0 end
    local list, hunter, petTrainer = {}, false, false
    for i = 1, count do
        local ok, name, state, _, level, rank = pcall(GetTrainerServiceInfo, i)
        name, state = ok and visible(name), visible(state)
        if not name then return nil end -- names still loading; ask again
        hunter, petTrainer = hunter or isHunter[name], petTrainer or isPets[name]
        if state == "available" or state == "unavailable" or state == "used" then
            list[#list + 1] = {
                name = name, rank = visible(rank), level = visible(level) or 0, kind = state,
                cost = call(GetTrainerServiceCost, i) or 0,
            }
        end
    end
    if kind == BEAST_TRAINING then
        local function hides(filter) return call(GetTrainerServiceTypeFilter, filter) == false end
        return "pet", list, hides("available") or hides("unavailable")
    end
    if hunter then return "hunter", list end
    if petTrainer then return "petTrainer", list end
    return nil
end

function Read.petFamily() return call(UnitCreatureFamily, "pet") end

-- The name and rank number of a spell. The rank is 0 while the game still loads it.
function Read.spellRank(id)
    return call(C_Spell.GetSpellName, id), PL.Suggestions.rankNumber(call(C_Spell.GetSpellSubtext, id))
end

-- The spell id in the chat line "You have learned a new spell: [Bite]", or nil.
function Read.learnedInChat(text)
    text = visible(text)
    if type(text) ~= "string" then return nil end
    for _, format in ipairs({ ERR_LEARN_SPELL_S or "", ERR_LEARN_ABILITY_S or "", ERR_LEARN_PASSIVE_S or "" }) do
        local start = format:match("^(.-)%%")
        if start and start ~= "" and text:sub(1, #start) == start then return tonumber(text:match("|Hspell:(%d+)")) end
    end
end

-- The built-in beast list has English names only.
function Read.isEnglish()
    local locale = call(GetLocale)
    return locale == "enUS" or locale == "enGB"
end

-- nil also while the game does not know the name yet
function Read.petName()
    local name = call(UnitName, "pet")
    return name ~= UNKNOWNOBJECT and name or nil
end

-- The names of all pets the hunter owns, as a set: the current one and the ones in the stable.
-- Only at a stable master, because the game may not know the stable elsewhere. nil when not sure.
function Read.ownedPets()
    if not flag(C_StableInfo and C_StableInfo.IsAtStableMaster) then return nil end
    local names = {}
    for slot = 1, Constants.PetConsts.NUM_PET_SLOTS_HUNTER do
        local ok, info = pcall(C_StableInfo.GetStablePetInfo, slot)
        -- An empty first slot can also mean that the pet is only dismissed.
        if not ok or slot == 1 and info == nil then return nil end
        if info ~= nil then
            info = visible(info)
            local name = info and visible(info.name)
            if not name then return nil end
            names[name] = true
        end
    end
    return next(names) and names or nil
end

-- Training points that the pet has left
function Read.petPoints()
    local ok, total, used = pcall(C_PetInfo.GetPetTrainingPoints)
    total, used = ok and visible(total), visible(used)
    return total and used and math.max(total - used, 0) or nil
end

function Read.talentPoints()
    local ok, _, class, spec = pcall(C_ClassTalents and C_ClassTalents.HasUnspentTalentPoints)
    if not ok then return nil end
    class, spec = visible(class), visible(spec)
    return (class or spec) and (class or 0) + (spec or 0) or nil
end

-- The professions of the hunter: { name, line, skill, max }, where line is the game's id.
function Read.professions()
    local out = {}
    local found = { pcall(GetProfessions) }
    for i = 2, found[1] and 6 or 1 do
        local index = visible(found[i])
        if index then
            local ok, name, _, skill, max, _, _, line = pcall(GetProfessionInfo, index)
            name, skill, max, line = ok and visible(name), visible(skill), visible(max), visible(line)
            if name and skill and max and max > 0 then
                out[#out + 1] = { name = name, line = line or 0, skill = skill, max = max }
            end
        end
    end
    return out
end

function Read.faction() return call(UnitFactionGroup, "player") end

function Read.hunterLevel() return call(UnitLevel, "player") end

-- Adds the spells in these spell book slots to known: name = highest rank number.
local function addKnown(known, bank, first, last)
    for slot = first, last do
        local kind = call(C_SpellBook.GetSpellBookItemType, slot, bank)
        local ok, name, rank = pcall(C_SpellBook.GetSpellBookItemName, slot, bank)
        name = ok and visible(name)
        if name and kind ~= Enum.SpellBookItemType.FutureSpell then
            known[name] = math.max(known[name] or 0, PL.Suggestions.rankNumber(visible(rank)))
        end
    end
end

function Read.petKnown()
    local count = call(C_SpellBook.HasPetSpells)
    if not count then return nil end
    local known = {}
    addKnown(known, Enum.SpellBookSpellBank.Pet, 1, count)
    -- A dead pet without abilities means that the game does not show them now.
    if not next(known) and flag(UnitIsDead, "pet") then return nil end
    return known
end

function Read.hunterKnown()
    local lines = call(C_SpellBook.GetNumSpellBookSkillLines)
    if not lines then return nil end
    local known = {}
    for i = 1, lines do
        local line = call(C_SpellBook.GetSpellBookSkillLineInfo, i)
        local first, count = line and visible(line.itemIndexOffset), line and visible(line.numSpellBookItems)
        if first and count then addKnown(known, Enum.SpellBookSpellBank.Player, first + 1, first + count) end
    end
    return next(known) and known or nil
end
