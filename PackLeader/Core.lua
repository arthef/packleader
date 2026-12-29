-- Start-up, events, and the update loop.
local _, PL = ...

local AUTO_SHOT, RANGED_SWING, RANGE_INTERVAL = 75, 2, 0.1
local Read, Bars = PL.Read, PL.Bars
local shot, mana = PL.Shot.new(), PL.Mana.new()
local unlocked, sinceRange = false, 0

local function say(text) print("|cff40bf4dPackLeader|r: " .. text) end

local function display(key, state, draw)
    local show = state ~= nil and not PL.db.off[key]
    if show then draw(state) end
    Bars[key]:SetShown(show)
end

local function updateRange()
    local show = Read.hasEnemyTarget() and not PL.db.off.range
    if show then Bars.showRange(PL.Range.zone(Read.targetRange())) end
    Bars.range:SetShown(show)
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
end

local handlers = {}

function handlers.PLAYER_SWING(duration, swingType)
    if Read.visible(swingType) == RANGED_SWING then shot:fired(GetTime(), Read.visible(duration)) end
end

function handlers.UNIT_SPELLCAST_SUCCEEDED(_, _, spellID)
    if Read.visible(spellID) == AUTO_SHOT then return end
    local cost = Read.manaCost(spellID)
    if cost and cost > 0 then mana:used(GetTime()) end
end

function handlers.UNIT_POWER_UPDATE(_, power)
    if Read.visible(power) == "MANA" then mana:change(GetTime()) end
end

function handlers.PLAYER_TARGET_CHANGED() sinceRange = RANGE_INTERVAL end
function handlers.PLAYER_DEAD() shot:stop() end

local NAMES = { distance = "range", shot = "shot", mana = "mana" }

local function command(input)
    local word = (input or ""):lower():match("^%s*(%S*)")
    if word == "move" then
        unlocked = not unlocked
        Bars.setUnlocked(unlocked)
        say(unlocked and "drag the bars where you want them, then type /packleader move again." or "bars locked.")
    elseif word == "reset" then
        PL.db.positions = {}
        for _, f in ipairs(Bars.list) do Bars.place(f) end
        say("bars are back in their first places.")
    elseif NAMES[word] then
        local key = NAMES[word]
        PL.db.off[key] = not PL.db.off[key] or nil
        if unlocked then Bars.setUnlocked(true) end
        say(word .. " bar is " .. (PL.db.off[key] and "off." or "on."))
    else
        say("/packleader move, reset, distance, shot, or mana. The last three turn a bar on or off.")
    end
end

local events = CreateFrame("Frame")

local function start()
    if not Read.isHunter() then return end
    PackLeaderDB = type(PackLeaderDB) == "table" and PackLeaderDB or {}
    PL.db = PackLeaderDB
    PL.db.positions = PL.db.positions or {}
    PL.db.off = PL.db.off or {}
    Bars.create()
    -- An unknown event name raises an error on this client, so register safely.
    for _, name in ipairs({ "PLAYER_SWING", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD" }) do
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
