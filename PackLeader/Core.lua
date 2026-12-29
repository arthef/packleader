-- Start-up, events, and the update loop.
local _, PL = ...

local AUTO_SHOT, RANGED_SWING, RANGE_INTERVAL = 75, 2, 0.1
local WARNING_INTERVAL, DEFAULT_AMMO_LIMIT = 0.25, 200
-- The game reports wrong ammo and pet data for a moment after a loading screen.
local LOADING_PAUSE = 5
-- During development the three bars stay visible. Set to false for the release.
PL.ALWAYS_SHOW = true

local Read, Bars = PL.Read, PL.Bars
local shot, mana = PL.Shot.new(), PL.Mana.new()
local aspect = PL.Aspect.new()
local unlocked, sinceRange, sinceWarnings, readyAt = false, 0, 0, 0

local function say(text) print("|cff40bf4dPackLeader|r: " .. text) end

local function display(key, state, draw)
    local idle = state == nil and PL.ALWAYS_SHOW and Bars.IDLE[key] ~= nil
    local show = (state ~= nil or idle) and not PL.db.off[key]
    if show and idle then Bars.showIdle(key) elseif show then draw(state) end
    Bars[key]:SetShown(show)
end

local function updateRange()
    -- An empty table means there is a target but the game gives no range.
    local zone = Read.hasEnemyTarget() and (PL.Range.zone(Read.targetRange()) or {}) or nil
    display("range", zone, Bars.showRange)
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

local function update(_, elapsed)
    if unlocked then return end
    local now = GetTime()
    display("shot", shot:state(now), Bars.showShot)
    display("mana", mana:state(now), Bars.showMana)
    sinceRange = sinceRange + elapsed
    if sinceRange >= RANGE_INTERVAL then
        sinceRange = 0
        updateRange()
    end
    sinceWarnings = sinceWarnings + elapsed
    if sinceWarnings >= WARNING_INTERVAL then
        sinceWarnings = 0
        updateWarnings(now)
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
function handlers.PLAYER_ENTERING_WORLD() readyAt = GetTime() + LOADING_PAUSE end

local NAMES = { distance = "range", shot = "shot", mana = "mana", warnings = "warnings" }

local function command(input)
    local word, value = (input or ""):lower():match("^%s*(%S*)%s*(%S*)")
    if word == "move" then
        unlocked = not unlocked
        Bars.setUnlocked(unlocked)
        say(unlocked and "drag the boxes where you want them, then type /packleader move again." or "locked.")
    elseif word == "reset" then
        PL.db.positions = {}
        for _, f in ipairs(Bars.list) do Bars.place(f) end
        say("everything is back in its first place.")
    elseif word == "ammo" then
        local limit = value:match("^%d+$") and tonumber(value)
        if limit then PL.db.ammoLimit = limit end
        say("the ammo warning starts below " .. PL.db.ammoLimit .. ".")
    elseif NAMES[word] then
        local key = NAMES[word]
        PL.db.off[key] = not PL.db.off[key] or nil
        if unlocked then Bars.setUnlocked(true) end
        say(word .. (word == "warnings" and " are " or " bar is ") .. (PL.db.off[key] and "off." or "on."))
    else
        say("/packleader move, reset, ammo 200, or turn on and off: distance, shot, mana, warnings.")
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
    Bars.create()
    -- An unknown event name raises an error on this client, so register safely.
    for _, name in ipairs({ "PLAYER_SWING", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD", "PLAYER_ENTERING_WORLD" }) do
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
