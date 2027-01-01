-- The bars and the warning text, drawn with the game's own casting bar art.
-- Every item hangs on one group frame, so all of them move together. An item with
-- its own saved position is split off and moves alone.
local _, PL = ...

local Bars = { list = {} }
PL.Bars = Bars

local GLOSS = "Interface\\TargetingFrame\\UI-StatusBar"
local WIDTH, HEIGHT = 240, 14
local GROUP_Y = -175 -- the group's first place, below the middle of the screen
local COLORS = {
    green = { 0.25, 0.75, 0.30 }, red = { 0.85, 0.20, 0.15 }, amber = { 0.95, 0.65, 0.10 },
    blue = { 0.15, 0.35, 0.90 }, brightBlue = { 0.35, 0.65, 1.00 }, brown = { 0.55, 0.33, 0.13 },
    gray = { 0.45, 0.45, 0.45 },
}

Bars.GLOSS, Bars.COLORS, Bars.WIDTH = GLOSS, COLORS, WIDTH

local function texture(parent, layer, color, alpha)
    local t = parent:CreateTexture(nil, layer)
    t:SetTexture(GLOSS)
    if color then t:SetVertexColor(color[1], color[2], color[3], alpha or 1) end
    return t
end
Bars.texture = texture

-- The metal frame and dark background of the game's casting bar.
local function dress(f, top)
    f.back = f:CreateTexture(nil, "BACKGROUND")
    f.back:SetAtlas("ui-castingbar-background")
    f.back:SetPoint("TOPLEFT", -1, 1)
    f.back:SetPoint("BOTTOMRIGHT", 1, -1)
    f.border = (top or f.top):CreateTexture(nil, "ARTWORK")
    f.border:SetAtlas("ui-castingbar-frame")
    f.border:SetPoint("TOPLEFT", f, "TOPLEFT", -2, 2)
    f.border:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 2, -2)
end
Bars.dressBar = dress

-- A box that looks like the game's own tooltips.
function Bars.box(f)
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    box:SetAllPoints()
    box:SetFrameLevel(f:GetFrameLevel())
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    box:SetBackdropColor(0.05, 0.05, 0.09, 0.9)
    box:SetBackdropBorderColor(0.6, 0.6, 0.6)
end

-- Text and frame art sit on their own frame so that they stay above the bar.
local function addTop(f)
    f.top = CreateFrame("Frame", nil, f)
    f.top:SetAllPoints()
    f.top:SetFrameLevel(f:GetFrameLevel() + 5)
    f.text = f.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.text:SetPoint("CENTER")
end

local function savePosition(f)
    local point, _, relative, x, y = f:GetPoint(1)
    PL.db.positions[f.key] = { point, relative, x, y }
end

local moving -- the item or the group that follows the mouse now

local function stopMoving()
    if not moving then return end
    moving:StopMovingOrSizing()
    savePosition(moving)
    moving = nil
end

local function showLabel(f)
    f.shownText = nil -- the suggestions are drawn again after moving
    for _, l in ipairs(f.lines or {}) do
        l.head:Hide()
        l.detail:Hide()
    end
    for _, tab in ipairs(f.tabs or {}) do tab:Hide() end
    f.text:SetText(f.label .. (PL.db.positions[f.key] and " (on its own)" or ""))
end

local function splitOff(f)
    local x, y = f:GetCenter()
    local middleX, middleY = UIParent:GetCenter()
    if f.anchor == "TOP" then y = f:GetTop() end
    PL.db.positions[f.key] = { f.anchor or "CENTER", "CENTER", x - middleX, y - middleY }
    Bars.place(f)
end

-- Splits an item off where it is now, or puts it back in its place in the group.
local function toggleSplit(f)
    stopMoving()
    if PL.db.positions[f.key] then
        PL.db.positions[f.key] = nil
        Bars.place(f)
    else
        splitOff(f)
    end
    showLabel(f)
end

local function create(key, label, x, y, width, height)
    local f = CreateFrame("Frame", "PackLeader_" .. key, UIParent)
    f.key, f.label, f.defaultX, f.defaultY = key, label, x, y
    f:SetSize(width, height)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function()
        moving = PL.db.positions[key] and f or Bars.group
        moving:StartMoving()
    end)
    f:SetScript("OnDragStop", stopMoving)
    f:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then toggleSplit(f) end
    end)
    addTop(f)
    f:Hide()
    Bars.list[#Bars.list + 1] = f
    Bars[key] = f
    return f
end

Bars.new = create

local function addFill(f)
    f.fill = CreateFrame("StatusBar", nil, f)
    f.fill:SetAllPoints()
    f.fill:SetStatusBarTexture(GLOSS)
    f.fill:SetMinMaxValues(0, 1)
end

local function fill(f, value, color, text)
    f.fill:SetValue(value)
    f.fill:SetStatusBarColor(color[1], color[2], color[3])
    f.text:SetText(text)
end

function Bars.place(f)
    local p = PL.db.positions[f.key]
    f:ClearAllPoints()
    if p then
        f:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    elseif f == Bars.group then
        f:SetPoint("CENTER", UIParent, "CENTER", 0, GROUP_Y)
    else
        f:SetPoint(f.anchor or "CENTER", Bars.group, "CENTER", f.defaultX, f.defaultY)
    end
end

function Bars.placeAll()
    Bars.place(Bars.group)
    for _, f in ipairs(Bars.list) do Bars.place(f) end
end

-- onDismiss: called when the player right-clicks a warning
function Bars.create(onDismiss)
    local g = CreateFrame("Frame", "PackLeader_group", UIParent)
    g.key = "group"
    g:SetSize(WIDTH, 120)
    g:SetMovable(true)
    g:SetClampedToScreen(true)
    Bars.group = g

    local a = create("aggro", "Aggro", 0, 45, WIDTH, HEIGHT)
    a.tint = texture(a, "BORDER", COLORS.gray, 0.45)
    a.tint:SetAllPoints()
    dress(a)

    -- One short bar for each hawk, side by side
    local h = create("hawk", "Hawks", 0, 63, WIDTH, HEIGHT)
    h.places = {}
    for i = 1, PL.Hawks.MAX do
        local b = CreateFrame("Frame", nil, h)
        b:SetSize((WIDTH - 6) / PL.Hawks.MAX, HEIGHT)
        b:SetPoint("LEFT", (i - 1) * (WIDTH + 6) / PL.Hawks.MAX, 0)
        addTop(b)
        addFill(b)
        dress(b)
        h.places[i] = b
    end

    local r = create("range", "Distance", 0, 27, WIDTH, HEIGHT)
    dress(r)
    local R = PL.Range
    local unit = WIDTH / R.SCALE
    r.unit = unit
    -- The whole bar takes the color of the zone; the band shows where the target is.
    r.tint = texture(r, "BORDER", COLORS.gray, 0.45)
    r.tint:SetAllPoints()
    r.band = texture(r, "ARTWORK")
    r.band:SetHeight(HEIGHT)
    -- Thin lines mark both ends of the dead zone.
    for _, yards in ipairs({ R.MELEE, R.MIN_SHOT }) do
        local line = texture(r, "OVERLAY", { 1, 1, 1 }, 0.8)
        line:SetPoint("TOP", r, "TOPLEFT", yards * unit, 0)
        line:SetSize(1, HEIGHT)
    end

    local s = create("shot", "Auto shot", 0, 9, WIDTH, HEIGHT)
    addFill(s)
    dress(s)
    s.mark = texture(s.top, "OVERLAY", { 1, 1, 1 })
    s.mark:SetSize(2, HEIGHT + 4)

    local m = create("mana", "5-second rule", 0, -9, WIDTH, HEIGHT)
    addFill(m)
    dress(m)

    -- Warnings are plain large text; the box shows only while moving it.
    local w = create("warnings", "Warnings", 0, 335, 340, 60)
    dress(w)
    w.text:SetFontObject("GameFontNormalLarge")
    w.text:SetTextColor(1, 0.3, 0.2)
    w.border:Hide()
    w.back:Hide()
    -- Outside a fight the text itself can be dragged and dismissed, without "Move items".
    local hit = CreateFrame("Frame", nil, w)
    hit:SetPoint("CENTER")
    hit:EnableMouse(true)
    hit:RegisterForDrag("LeftButton")
    hit:SetScript("OnDragStart", function()
        if not PL.db.positions.warnings then splitOff(w) end
        moving = w
        w:StartMoving()
    end)
    hit:SetScript("OnDragStop", stopMoving)
    hit:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then onDismiss() end
    end)
    hit:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Drag to move. Right-click to dismiss.")
        GameTooltip:Show()
    end)
    hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    hit:SetScript("OnHide", function()
        if moving == w then stopMoving() end
        GameTooltip:Hide()
    end)
    hit:Hide()
    w.hit = hit

    -- The aggro sign over the enemy. It follows the enemy's name plate.
    local e = CreateFrame("Frame", "PackLeader_enemy", UIParent)
    e:SetSize(84, 12)
    addTop(e)
    e.tint = texture(e, "BORDER", COLORS.gray)
    e.tint:SetAllPoints()
    dress(e)
    e:Hide()
    Bars.enemy = e
    Bars.placeAll()
end

-- canTouch: outside a fight. In a fight the text must not catch any clicks.
function Bars.showWarnings(list, canTouch)
    local w = Bars.warnings
    w.text:SetText(table.concat(list, "\n"))
    w.hit:SetSize((w.text:GetStringWidth() or 0) + 12, (w.text:GetStringHeight() or 0) + 8)
    w.hit:SetShown(canTouch)
end

function Bars.showHawks(left)
    for i, b in ipairs(Bars.hawk.places) do
        b:SetShown(left[i] > 0)
        fill(b, left[i] / PL.Hawks.LASTS, COLORS.amber, ("Hawk %d"):format(math.ceil(left[i])))
    end
end

local ZONES = {
    melee = { "Melee", COLORS.brown }, dead = { "DEAD ZONE", COLORS.red },
    close = { "Too close to shoot", COLORS.red }, range = { "%d-%d yd", COLORS.green },
    far = { "Too far", COLORS.gray },
}

local function tint(f, color) f.tint:SetVertexColor(color[1], color[2], color[3], 0.45) end

function Bars.showRange(zone)
    local f = Bars.range
    if not zone.name then
        tint(f, COLORS.gray)
        f.band:Hide()
        f.text:SetText("?")
        return
    end
    local look = ZONES[zone.name]
    tint(f, look[2])
    f.band:ClearAllPoints()
    f.band:SetPoint("TOPLEFT", zone.from * f.unit, 0)
    f.band:SetWidth((zone.to - zone.from) * f.unit)
    f.band:SetVertexColor(look[2][1], look[2][2], look[2][3], 1)
    f.band:Show()
    f.text:SetText(look[1]:format(zone.from, zone.to))
end

local HOLDERS = {
    you = { "ON YOU", COLORS.red, 1, "ON YOU" },
    close = { "Careful: you are about to pull", COLORS.amber, 0.8, "CAREFUL" },
    pet = { "Your pet has it", COLORS.green, 0.6, "PET" },
    other = { "Someone else has it", COLORS.blue, 0.7, "OTHER" },
    unknown = { "?", COLORS.gray, 0.45 },
}

function Bars.showAggro(holder)
    local look = HOLDERS[holder]
    Bars.aggro.tint:SetVertexColor(look[2][1], look[2][2], look[2][3], look[3])
    Bars.aggro.text:SetText(look[1])
end

-- plate: the enemy's name plate. Without one, or without a fight, the sign is hidden.
function Bars.showEnemy(holder, plate)
    local e, look = Bars.enemy, HOLDERS[holder]
    if not plate or not look or not look[4] then return e:Hide() end
    if e.plate ~= plate then
        e:ClearAllPoints()
        e.plate = plate
        -- The game may refuse to attach to some name plates.
        e.attached = pcall(e.SetPoint, e, "BOTTOM", plate, "TOP", 0, 4)
    end
    e.tint:SetVertexColor(look[2][1], look[2][2], look[2][3], 1)
    e.text:SetText(look[4])
    e:SetShown(e.attached)
end

local SHOT_COLORS = { move = COLORS.green, stand = COLORS.red, late = COLORS.amber }

function Bars.showShot(state)
    local f = Bars.shot
    f.mark:ClearAllPoints()
    f.mark:SetPoint("CENTER", f, "LEFT", state.mark * WIDTH, 0)
    f.mark:Show()
    fill(f, state.progress, SHOT_COLORS[state.phase], state.remaining > 0 and ("%.1f"):format(state.remaining) or "")
end

function Bars.showMana(state)
    if state.phase == "wait" then
        fill(Bars.mana, state.progress, COLORS.blue, ("%.1f"):format(state.remaining))
    else
        fill(Bars.mana, 1, COLORS.brightBlue, "Regenerating")
    end
end

-- What the bars say when there is nothing to show and the player wants them on the screen always.
Bars.IDLE = { range = "Distance: no target", shot = "Auto shot", mana = "5-second rule", aggro = "Aggro: no fight" }

function Bars.showIdle(key)
    local f = Bars[key]
    if f.band then f.band:Hide() end
    if f.tint then tint(f, COLORS.gray) end
    if f.mark then f.mark:Hide() end
    if f.fill then f.fill:SetValue(0) end
    f.text:SetText(Bars.IDLE[key])
end

function Bars.setUnlocked(unlocked)
    stopMoving()
    Bars.warnings.hit:Hide()
    for _, b in ipairs(Bars.hawk.places) do b:SetShown(not unlocked) end
    Bars.warnings.border:SetShown(unlocked)
    Bars.warnings.back:SetShown(unlocked)
    for _, f in ipairs(Bars.list) do
        f:EnableMouse(unlocked)
        if unlocked then
            showLabel(f)
            f:SetShown(not PL.db.off[f.key])
        end
    end
end
