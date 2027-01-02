-- Start-up, events, and the update loop.
local _, PL = ...

local AUTO_SHOT, RANGED_SWING, RANGE_INTERVAL = 75, 2, 0.1
local WARNING_INTERVAL, FOOD_INTERVAL, SUGGESTION_INTERVAL, DEFAULT_AMMO_LIMIT = 0.25, 1, 1, 200
-- The game reports wrong ammo and pet data for a moment after a loading screen.
local LOADING_PAUSE = 5

local Read, Bars = PL.Read, PL.Bars
local shot, mana, hawks = PL.Shot.new(), PL.Mana.new(), PL.Hawks.new()
local aspect = PL.Aspect.new()
local unlocked, sinceRange, sinceWarnings, sinceFood, readyAt = false, 0, 0, FOOD_INTERVAL, 0

local function say(text) print("|cff40bf4dPackLeader|r: " .. text) end

local function display(key, state, draw)
    local idle = state == nil and PL.db.alwaysShow and Bars.IDLE[key] ~= nil
    local show = (state ~= nil or idle == true) and not PL.db.off[key]
    if show and idle then Bars.showIdle(key) elseif show then draw(state) end
    Bars[key]:SetShown(show)
end

local function updateRange()
    -- An empty table means there is a target but the game gives no range.
    local zone = Read.hasEnemyTarget() and (PL.Range.zone(Read.targetRange()) or {}) or nil
    display("range", zone, Bars.showRange)
    local holder = zone and PL.Aggro.holder(Read.threat("player"), Read.threat("pet")) or nil
    display("aggro", holder, Bars.showAggro)
    Bars.showEnemy(not PL.db.off.enemy and holder or nil, holder and Read.targetPlate())
end

-- The panel holds a protected button: create, show, hide, and set it only out of combat.
local function updatePet(now, elapsed)
    local fighting = Read.inCombat() ~= false
    if not Bars.pet then
        if fighting then return end
        Bars.createPet()
    end
    local pet = now >= readyAt and Read.pet() or nil
    if fighting then
        if Bars.pet:IsShown() then Bars.showPet(pet or { gone = true }, true) end
        return
    end
    sinceFood = sinceFood + elapsed
    if pet and sinceFood >= FOOD_INTERVAL then
        sinceFood = 0
        local food, count = PL.Food.pick(Read.petFood(), pet.level)
        Bars.setFood(food, count, food and Read.itemIcon(food.item))
    end
    display("pet", pet, Bars.showPet)
end

local dismissable = {} -- keys of the warnings on the screen that can be dismissed

local function updateWarnings(now)
    if now < readyAt then return Bars.warnings:Hide() end
    aspect:seen(Read.activeAspect())
    local dungeon, growl = Read.inDungeon(), Read.growlAutocast()
    -- After a dungeon, remind until Growl is on again.
    if dungeon then PL.db.leftDungeon = true elseif dungeon == false and growl then PL.db.leftDungeon = nil end
    -- A dismissed Growl warning stays away for this dungeon run, also when the hunter runs back as a ghost.
    local hidden, ammo, dead = PL.db.hidden, Read.ammo(), Read.isDead()
    if dungeon == false and not dead then hidden.growl = nil end
    if ammo and ammo >= PL.db.ammoLimit then hidden.lowAmmo, hidden.noAmmo = nil, nil end
    local list = {}
    dismissable = {}
    if not dead then
        list, dismissable = PL.Warnings.list({
            dungeon = dungeon, leftDungeon = PL.db.leftDungeon, growl = growl,
            combat = Read.inCombat(), aspect = aspect.current, knowsHawk = Read.knowsHawk(),
            ammo = ammo, ammoLimit = PL.db.ammoLimit, hidden = hidden,
        })
    end
    local canTouch = Read.inCombat() == false
    display("warnings", list[1] and list, function(texts) Bars.showWarnings(texts, canTouch) end)
end

local function dismissWarnings()
    for _, key in ipairs(dismissable) do
        -- The reminder after a dungeon comes back only after the next one.
        if key == "growlOff" then PL.db.leftDungeon = nil else PL.db.hidden[key] = true end
        if key == "growl" then say("no Growl warning until you leave this dungeon.") end
    end
    sinceWarnings = WARNING_INTERVAL
end

local trainerOpen, emptyReads, suggested, nextSuggestions = false, 0, {}, 0

-- Beast Training lists only what the hunter can teach, so that holds for every other pet too.
local function rememberRanks(list)
    for _, a in ipairs(list) do
        if PL.Beasts.isAbility(a.name) then
            PL.db.hunterRanks[a.name .. " " .. PL.Suggestions.rankNumber(a.rank)] = true
        end
    end
end

-- Remembers the list in an open Beast Training or hunter trainer window.
local function rememberTrainer(pet)
    if not trainerOpen then return end
    local kind, raw, partial = Read.trainerList()
    if not kind then return end
    -- The list is empty for a moment while the window opens and closes.
    emptyReads = raw[1] and 0 or emptyReads + 1
    if emptyReads == 1 then return end
    if kind == "hunter" then
        PL.db.trainerList = PL.Suggestions.remember(raw, Read.hunterLevel())
    elseif kind == "petTrainer" then
        PL.db.petTrainerList = PL.Suggestions.remember(raw, Read.hunterLevel())
    elseif pet and (raw[1] or not PL.db.petLists[pet.name]) then
        rememberRanks(raw)
        if partial and PL.db.petLists[pet.name] then return end
        PL.db.petLists[pet.name] = PL.Suggestions.remember(raw, pet.level, pet.points)
    end
end

-- Spells the hunter just learned, by id, with the number of tries to read their rank.
local justLearned, RANK_TRIES = {}, 5

local function learnedSpell(id)
    if id then justLearned[id] = justLearned[id] or 0 end
end

-- Keeps the pet abilities among them. suggestedRanks: what the window told to tame for; it
-- stands in for a rank that the game does not give.
local function rememberLearned(suggestedRanks)
    for id, tries in pairs(justLearned) do
        local name, rank = Read.spellRank(id)
        justLearned[id] = tries + 1 < RANK_TRIES and tries + 1 or nil
        if name and rank == 0 and not justLearned[id] then rank = suggestedRanks[name] or 0 end
        if name and rank > 0 then
            justLearned[id] = nil
            if PL.Beasts.isAbility(name) then
                PL.db.learned[name] = math.max(PL.db.learned[name] or 0, rank)
            end
        end
    end
end

local MAX_TABS = 4
local tameRanks = {}

local function forgetPet(name)
    PL.db.pets[name], PL.db.petLists[name] = nil, nil
    if PL.db.tab == name then PL.db.tab = nil end
end

-- New pets are named after their family, so a second "Bear" would get the first one's list.
local function forgetOtherWithSameName(pet)
    local old = pet and PL.db.pets[pet.name]
    if old and pet.family and pet.level and (pet.family ~= old.family or pet.level < old.level) then
        PL.db.pets[pet.name], PL.db.petLists[pet.name] = nil, nil
    end
end

-- Remembers each pet, so that a beast tamed only to learn from it does not replace the hunter's own pet.
local function rememberPet(pet)
    if pet and pet.family and pet.level and pet.known then
        local old = PL.db.pets[pet.name]
        PL.db.pets[pet.name] = {
            name = pet.name, level = pet.level, family = pet.family, known = pet.known, points = pet.points,
            order = old and old.order or time(),
        }
    end
    -- A stable master shows which pets are left.
    local owned = Read.ownedPets()
    if owned and (not pet or owned[pet.name]) then
        for name in pairs(PL.db.pets) do
            if not owned[name] then forgetPet(name) end
        end
    end
end

-- The names of the pets with a tab, oldest first. The chosen tab stays in front until the
-- player picks another, also while another pet is out.
local function petTabs(pet)
    local names = {}
    for name in pairs(PL.db.pets) do names[#names + 1] = name end
    table.sort(names, function(a, b)
        local x, y = PL.db.pets[a].order, PL.db.pets[b].order
        if x ~= y then return x < y end
        return a < b
    end)
    if #names > MAX_TABS then
        for i, name in ipairs(names) do
            if name ~= PL.db.tab and not (pet and pet.name == name) then
                forgetPet(name)
                table.remove(names, i)
                break
            end
        end
    end
    if not PL.db.pets[PL.db.tab or ""] then
        PL.db.tab = pet and PL.db.pets[pet.name] and pet.name or names[1]
    end
    return names
end

-- What one pet still can learn. The pet that is out is read now, so hidden data gives no claims.
local function suggestFor(pet, general)
    local s = {}
    for key, value in pairs(general) do s[key] = value end
    if pet then
        s.pet, s.petPoints, s.petKnown, s.petList = pet, pet.points, pet.known, PL.db.petLists[pet.name]
        if Read.isEnglish() then
            s.missing = PL.Beasts.missing(pet, pet.known, s.petList, s.hunterLevel, PL.db.learned, PL.db.hunterRanks)
        end
    end
    return PL.Suggestions.list(s, PL.db.dismissed), s.missing or {}
end

local function updateSuggestions(now)
    -- Outside a fight once a second is enough; a fight hides the window at once.
    if now < nextSuggestions and Read.inCombat() == false then return end
    nextSuggestions = now + SUGGESTION_INTERVAL
    suggested = {}
    if now < readyAt or Read.inCombat() ~= false or Read.isDead() then return Bars.suggestions:Hide() end
    local pet, name = Read.pet(true), Read.petName()
    pet = pet and name and {
        name = name, level = pet.level, family = Read.petFamily(), known = Read.petKnown(), points = Read.petPoints(),
    } or nil
    forgetOtherWithSameName(pet)
    rememberTrainer(pet)
    rememberPet(pet)
    rememberLearned(tameRanks)
    local tabs, general = petTabs(pet), {
        hunterLevel = Read.hunterLevel(), hunterKnown = Read.hunterKnown(), trainerList = PL.db.trainerList,
        petTrainerList = PL.db.petTrainerList, talentPoints = Read.talentPoints(),
        professions = Read.professions(), faction = Read.isEnglish() and Read.faction() or nil,
    }
    tameRanks = {}
    local shown = nil
    for _, tab in ipairs(tabs) do
        local list, missing = suggestFor(pet and pet.name == tab and pet or PL.db.pets[tab], general)
        for _, m in ipairs(missing) do tameRanks[m.name] = math.max(tameRanks[m.name] or 0, m.rank) end
        for _, s in ipairs(list) do suggested[#suggested + 1] = s end
        if tab == PL.db.tab then shown = list end
    end
    if not shown then -- no pet is remembered yet
        shown = suggestFor(pet, general)
        suggested = shown
    end
    display("suggestions", suggested[1] and shown, function(list) Bars.showSuggestions(list, tabs, PL.db.tab) end)
end

local function pickTab(name, forget)
    if unlocked then return end
    if forget then
        forgetPet(name)
        say(name .. " is off the suggestions. It comes back when you call it.")
    else
        PL.db.tab = name
    end
    nextSuggestions = 0
end

local function dismiss()
    if unlocked then return end
    for _, s in ipairs(suggested) do
        for _, id in ipairs(s.ids) do PL.db.dismissed[id] = true end
    end
    Bars.suggestions:Hide()
    say("closed. Suggestions come back when there is something new.")
end

local manaRunsOn = false

-- Buys ammo in an open shop, once for each visit. The game may load the items for a moment first.
local SHOP_TRIES, SHOP_INTERVAL, SHOP_PAUSE = 10, 0.3, 3
local shopTries, nextShop = 0, 0

local function buyAmmo(now)
    if shopTries == 0 or now < nextShop then return end
    shopTries, nextShop = shopTries - 1, now + SHOP_INTERVAL
    local shop, bags, freeSlots = Read.ammoShop()
    local level, money = Read.hunterLevel(), Read.money()
    if not shop or not level or not money then return end
    shopTries = 0
    local ammo, packs = PL.Ammo.plan(shop, bags, not PL.db.noFill and freeSlots or nil, PL.db.buyAmmo or 0, level, money)
    if not ammo then return end
    nextShop = now + SHOP_PAUSE -- new ammo takes a moment to reach the bags
    -- Without a number the game sells one pack.
    for _ = 1, packs do
        if not pcall(BuyMerchantItem, ammo.index) then return say("the game did not let me buy ammo.") end
    end
    say("buying " .. packs * ammo.pack .. " " .. ammo.name .. "."
        .. (Read.equippedAmmo() ~= ammo.item and " Put it in your ammo slot to use it." or ""))
end

local function update(_, elapsed)
    if unlocked then return end
    local now = GetTime()
    buyAmmo(now)
    -- Only during a fight, unless the player wants them always. The distance bar needs an enemy target instead, so it helps before the first shot.
    local active = PL.db.alwaysShow or Read.inCombat() ~= false
    display("shot", active and shot:state(now) or nil, Bars.showShot)
    -- The 5 seconds of the last cast in a fight run on after it, and so does their bar.
    local rule = mana:state(now)
    manaRunsOn = active or manaRunsOn and rule ~= nil and rule.phase == "wait"
    display("mana", manaRunsOn and rule or nil, Bars.showMana)
    display("hawk", hawks:state(now), Bars.showHawks)
    sinceRange = sinceRange + elapsed
    if sinceRange >= RANGE_INTERVAL then
        sinceRange = 0
        updateRange()
    end
    sinceWarnings = sinceWarnings + elapsed
    if sinceWarnings >= WARNING_INTERVAL then
        updatePet(now, sinceWarnings)
        sinceWarnings = 0
        updateWarnings(now)
        updateSuggestions(now)
    end
end

local handlers = {}

function handlers.PLAYER_SWING(duration, swingType)
    if Read.visible(swingType) == RANGED_SWING then shot:fired(GetTime(), Read.visible(duration)) end
end

function handlers.UNIT_SPELLCAST_SUCCEEDED(_, _, spellID)
    if Read.visible(spellID) == AUTO_SHOT then return end
    aspect:cast(Read.aspectOfSpell(spellID))
    if Read.isHawk(spellID) then hawks:called(GetTime()) end
    local cost = Read.manaCost(spellID)
    if cost and cost > 0 then mana:used(GetTime()) end
end

function handlers.UNIT_POWER_UPDATE(_, power)
    if Read.visible(power) == "MANA" then mana:change(GetTime()) end
end

function handlers.PLAYER_TARGET_CHANGED() sinceRange = RANGE_INTERVAL end
function handlers.PLAYER_DEAD()
    shot:stop()
    aspect:lost()
end
-- Both can tell that taming a beast taught the hunter something.
function handlers.LEARNED_SPELL_IN_SKILL_LINE(id) learnedSpell(Read.visible(id)) end
function handlers.CHAT_MSG_SYSTEM(text) learnedSpell(Read.learnedInChat(text)) end
function handlers.TRAINER_SHOW() trainerOpen, emptyReads = true, 0 end
function handlers.TRAINER_CLOSED() trainerOpen = false end
function handlers.MERCHANT_SHOW() shopTries = (PL.db.buyAmmo or not PL.db.noFill) and SHOP_TRIES or 0 end
function handlers.MERCHANT_CLOSED() shopTries = 0 end
function handlers.PLAYER_ENTERING_WORLD() readyAt = GetTime() + LOADING_PAUSE end

local function setUnlocked(on)
    unlocked = on
    Bars.setUnlocked(on)
end

-- Fires just before a fight locks the pet panel.
function handlers.PLAYER_REGEN_DISABLED()
    if not unlocked then return end
    setUnlocked(false)
    say("locked, because a fight started.")
end

local NAMES = {
    distance = { "range", "distance bar is " }, shot = { "shot", "shot bar is " }, mana = { "mana", "mana bar is " },
    hawk = { "hawk", "hawk timers are " },
    aggro = { "aggro", "aggro bar is " }, enemy = { "enemy", "aggro sign over the enemy is " },
    pet = { "pet", "pet panel is " }, warnings = { "warnings", "warnings are " },
    suggestions = { "suggestions", "suggestions are " },
}

local actions = {}

function actions.isOn(key) return not PL.db.off[key] end

function actions.setOn(key, on)
    PL.db.off[key] = not on or nil
    if key == "suggestions" then PL.db.dismissed = {} end
    if unlocked then Bars.setUnlocked(true) end
end

function actions.alwaysShow() return PL.db.alwaysShow == true end
function actions.setAlwaysShow(on) PL.db.alwaysShow = on or nil end

function actions.ammo() return PL.db.ammoLimit end
function actions.setAmmo(limit) PL.db.ammoLimit = limit end

function actions.fillQuiver() return not PL.db.noFill end
function actions.setFillQuiver(on) PL.db.noFill = not on or nil end

function actions.buyAmmo() return PL.db.buyAmmo or 0 end
function actions.setBuyAmmo(target) PL.db.buyAmmo = target > 0 and target or nil end

function actions.move()
    if Read.inCombat() ~= false then return say("not during a fight.") end
    setUnlocked(not unlocked)
    say(unlocked and "drag any item to move all of them. Right-click an item to move it "
        .. "on its own, and again to put it back. Type /packleader move when you are done." or "locked.")
end

function actions.reset()
    if Read.inCombat() ~= false then return say("not during a fight.") end
    PL.db.positions = {}
    Bars.placeAll()
    if unlocked then Bars.setUnlocked(true) end
    say("everything is back in its first place.")
end

local function command(input)
    local word, value = (input or ""):lower():match("^%s*(%S*)%s*(%S*)")
    if word == "" and PL.Options.id then
        if Read.inCombat() ~= false then return say("not during a fight.") end
        Settings.OpenToCategory(PL.Options.id)
    elseif word == "move" or word == "reset" then
        actions[word]()
    elseif word == "ammo" then
        local limit = value:match("^%d+$") and tonumber(value)
        if limit then actions.setAmmo(limit) end
        say("the ammo warning starts below " .. PL.db.ammoLimit .. ".")
    elseif word == "buy" then
        local target = value:match("^%d+$") and tonumber(value)
        if target then actions.setBuyAmmo(target) end
        say(actions.buyAmmo() > 0 and "shops fill your ammo up to " .. actions.buyAmmo() .. "." or "no extra ammo.")
    elseif word == "fill" then
        actions.setFillQuiver(not actions.fillQuiver())
        say("filling the quiver or ammo pouch is " .. (actions.fillQuiver() and "on." or "off."))
    elseif word == "always" then
        actions.setAlwaysShow(not actions.alwaysShow())
        say("the bars show " .. (actions.alwaysShow() and "always." or "only during a fight."))
    elseif NAMES[word] then
        local key, label = NAMES[word][1], NAMES[word][2]
        actions.setOn(key, not actions.isOn(key))
        say(label .. (actions.isOn(key) and "on." or "off."))
    else
        say("/packleader opens the settings. Or type /packleader move, reset, always, ammo 200, fill, buy 1000, or turn on and off: "
            .. "distance, shot, mana, hawk, aggro, enemy, pet, warnings, suggestions.")
    end
end

local events = CreateFrame("Frame")

local function start()
    if not Read.isHunter() then return end
    PackLeaderDB = type(PackLeaderDB) == "table" and PackLeaderDB or {}
    PL.db = PackLeaderDB
    PL.db.positions = PL.db.positions or {}
    PL.db.off = PL.db.off or {}
    PL.db.ammoLimit = PL.db.ammoLimit or DEFAULT_AMMO_LIMIT
    readyAt = GetTime() + LOADING_PAUSE
    PL.db.petLists = PL.db.petLists or {}
    PL.db.dismissed = PL.db.dismissed or {}
    PL.db.learned = PL.db.learned or {}
    PL.db.pets = PL.db.pets or {}
    if not PL.db.hunterRanks then -- new in 0.9.1: start with the lists that are known already
        PL.db.hunterRanks = {}
        for _, list in pairs(PL.db.petLists) do rememberRanks(list) end
    end
    PL.db.tameFor = nil -- from 0.8.3 and earlier, which knew only one pet
    PL.db.hidden = PL.db.hidden or {}
    Bars.create(dismissWarnings)
    Bars.createSuggestions(dismiss, pickTab)
    -- The commands still work if this client refuses the settings page.
    if not pcall(PL.Options.create, actions) then PL.Options.id = nil end
    -- An unknown event name raises an error on this client, so register safely.
    for _, name in ipairs({ "PLAYER_SWING", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD", "PLAYER_ENTERING_WORLD",
        "PLAYER_REGEN_DISABLED", "TRAINER_SHOW", "TRAINER_CLOSED", "MERCHANT_SHOW", "MERCHANT_CLOSED",
        "LEARNED_SPELL_IN_SKILL_LINE", "CHAT_MSG_SYSTEM" }) do
        pcall(events.RegisterEvent, events, name)
    end
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
    events:SetScript("OnUpdate", update)
    SLASH_PACKLEADER1 = "/packleader"
    SlashCmdList.PACKLEADER = command
end

events:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_LOGIN" then return start() end
    handlers[event](...)
end)
events:RegisterEvent("PLAYER_LOGIN")
