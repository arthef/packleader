-- Start-up, events, and the update loop.
local _, PL = ...

local AUTO_SHOT, RANGED_SWING, RANGE_INTERVAL = 75, 2, 0.1
local WARNING_INTERVAL, FOOD_INTERVAL, SUGGESTION_INTERVAL, DEFAULT_AMMO_LIMIT = 0.25, 1, 1, 200
-- The game reports wrong ammo and pet data for a moment after a loading screen.
local LOADING_PAUSE = 5

local Read, Bars = PL.Read, PL.Bars
local shot, mana = PL.Shot.new(), PL.Mana.new()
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

local function updateWarnings(now)
    if now < readyAt then return Bars.warnings:Hide() end
    aspect:seen(Read.activeAspect())
    local dungeon, growl = Read.inDungeon(), Read.growlAutocast()
    -- After a dungeon, remind until Growl is on again.
    if dungeon then PL.db.leftDungeon = true elseif dungeon == false and growl then PL.db.leftDungeon = nil end
    local list = {}
    if not Read.isDead() then
        list = PL.Warnings.list({
            dungeon = dungeon, leftDungeon = PL.db.leftDungeon, growl = growl,
            combat = Read.inCombat(), aspect = aspect.current, knowsHawk = Read.knowsHawk(),
            ammo = Read.ammo(), ammoLimit = PL.db.ammoLimit,
        })
    end
    display("warnings", list[1] and list, Bars.showWarnings)
end

local trainerOpen, emptyReads, suggested, nextSuggestions = false, 0, {}, 0

-- Remembers the list in an open Beast Training or hunter trainer window.
local function rememberTrainer(pet)
    if not trainerOpen then return end
    local kind, raw = Read.trainerList()
    if not kind then return end
    -- The list is empty for a moment while the window opens and closes.
    emptyReads = raw[1] and 0 or emptyReads + 1
    if emptyReads == 1 then return end
    if kind == "hunter" then
        PL.db.trainerList = PL.Suggestions.remember(raw, Read.hunterLevel())
    elseif kind == "petTrainer" then
        PL.db.petTrainerList = PL.Suggestions.remember(raw, Read.hunterLevel())
    elseif pet then
        PL.db.petLists[pet.name] = PL.Suggestions.remember(raw, pet.level, Read.petPoints())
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

local tameRanks = {}

local function updateSuggestions(now)
    -- Outside a fight once a second is enough; a fight hides the window at once.
    if now < nextSuggestions and Read.inCombat() == false then return end
    nextSuggestions = now + SUGGESTION_INTERVAL
    local list
    if now >= readyAt and Read.inCombat() == false and not Read.isDead() then
        local pet, name = Read.pet(), Read.petName()
        if pet then pet = name and { name = name, level = pet.level, family = Read.petFamily() } or nil end
        rememberTrainer(pet)
        local petList, petKnown = pet and PL.db.petLists[pet.name], pet and Read.petKnown()
        -- Taming needs the pet to be away, so remember for which pet the beasts are.
        if pet and petList and petKnown and pet.family then
            PL.db.tameFor = { name = pet.name, level = pet.level, family = pet.family, known = petKnown }
        end
        local tameFor = PL.db.tameFor
        if pet and petList and not (petKnown and pet.family) then tameFor = nil end
        rememberLearned(tameRanks)
        local missing = tameFor and Read.isEnglish() and PL.Beasts.missing(tameFor, tameFor.known,
            PL.db.petLists[tameFor.name], Read.hunterLevel(), PL.db.learned)
        tameRanks = {}
        for _, m in ipairs(missing or {}) do tameRanks[m.name] = m.rank end
        list = PL.Suggestions.list({
            pet = pet, petPoints = pet and Read.petPoints(), petList = petList, petKnown = petKnown,
            missing = missing or nil, tameFor = tameFor and tameFor.name, hunterKnown = Read.hunterKnown(),
            hunterLevel = Read.hunterLevel(), trainerList = PL.db.trainerList,
            petTrainerList = PL.db.petTrainerList, talentPoints = Read.talentPoints(),
        }, PL.db.dismissed)
    end
    suggested = list or {}
    display("suggestions", suggested[1] and suggested, Bars.showSuggestions)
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

local function update(_, elapsed)
    if unlocked then return end
    local now = GetTime()
    -- Only during a fight, unless the player wants them always. The distance bar needs an enemy target instead, so it helps before the first shot.
    local active = PL.db.alwaysShow or Read.inCombat() ~= false
    display("shot", active and shot:state(now) or nil, Bars.showShot)
    -- The 5 seconds of the last cast in a fight run on after it, and so does their bar.
    local rule = mana:state(now)
    manaRunsOn = active or manaRunsOn and rule ~= nil and rule.phase == "wait"
    display("mana", manaRunsOn and rule or nil, Bars.showMana)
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
    elseif word == "always" then
        actions.setAlwaysShow(not actions.alwaysShow())
        say("the bars show " .. (actions.alwaysShow() and "always." or "only during a fight."))
    elseif NAMES[word] then
        local key, label = NAMES[word][1], NAMES[word][2]
        actions.setOn(key, not actions.isOn(key))
        say(label .. (actions.isOn(key) and "on." or "off."))
    else
        say("/packleader opens the settings. Or type /packleader move, reset, always, ammo 200, or turn on and off: "
            .. "distance, shot, mana, aggro, enemy, pet, warnings, suggestions.")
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
    Bars.create()
    Bars.createSuggestions(dismiss)
    -- The commands still work if this client refuses the settings page.
    if not pcall(PL.Options.create, actions) then PL.Options.id = nil end
    -- An unknown event name raises an error on this client, so register safely.
    for _, name in ipairs({ "PLAYER_SWING", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD", "PLAYER_ENTERING_WORLD",
        "PLAYER_REGEN_DISABLED", "TRAINER_SHOW", "TRAINER_CLOSED",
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
