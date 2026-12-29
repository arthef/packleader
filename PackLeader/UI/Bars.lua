-- The bars and the warning text. Each one is a movable box.
local _, PL = ...

local Bars = { list = {} }
PL.Bars = Bars

local WHITE = "Interface\\Buttons\\WHITE8X8"
local COLORS = {
    green = { 0.25, 0.75, 0.30 }, red = { 0.85, 0.20, 0.15 }, amber = { 0.95, 0.65, 0.10 },
    blue = { 0.15, 0.35, 0.90 }, brightBlue = { 0.35, 0.65, 1.00 }, brown = { 0.55, 0.33, 0.13 },
    gray = { 0.45, 0.45, 0.45 },
}

Bars.WHITE, Bars.COLORS = WHITE, COLORS

local function texture(parent, layer, color, alpha)
    local t = parent:CreateTexture(nil, layer)
    t:SetTexture(WHITE)
    if color then t:SetVertexColor(color[1], color[2], color[3], alpha or 1) end
    return t
end
Bars.texture = texture

local function create(key, label, x, y, width, height)
    local f = CreateFrame("Frame", "PackLeader_" .. key, UIParent)
    f.key, f.label, f.defaultX, f.defaultY = key, label, x, y
    f:SetSize(width, height)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relative, px, py = self:GetPoint(1)
        PL.db.positions[key] = { point, relative, px, py }
    end)
    local border = texture(f, "BACKGROUND", { 0, 0, 0 }, 0.8)
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    f.border = border
    -- Text sits on its own frame so that it stays above the bar.
    f.top = CreateFrame("Frame", nil, f)
    f.top:SetAllPoints()
    f.top:SetFrameLevel(f:GetFrameLevel() + 5)
    f.text = f.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.text:SetPoint("CENTER")
    f:Hide()
    Bars.list[#Bars.list + 1] = f
    Bars[key] = f
    return f
end

Bars.new = create

local function addFill(f)
    f.fill = CreateFrame("StatusBar", nil, f)
    f.fill:SetAllPoints()
    f.fill:SetStatusBarTexture(WHITE)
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
    else
        f:SetPoint("CENTER", UIParent, "CENTER", f.defaultX, f.defaultY)
    end
end

function Bars.create()
    local r = create("range", "Distance", 0, -150, 240, 16)
    local R = PL.Range
    local unit = 240 / R.SCALE
    r.unit = unit
    -- The whole bar takes the color of the zone; the band shows where the target is.
    r.tint = texture(r, "BORDER", COLORS.gray, 0.45)
    r.tint:SetAllPoints()
    r.band = texture(r, "ARTWORK")
    r.band:SetHeight(16)
    -- Thin lines mark both ends of the dead zone.
    for _, yards in ipairs({ R.MELEE, R.MIN_SHOT }) do
        local line = texture(r, "OVERLAY", { 1, 1, 1 }, 0.8)
        line:SetPoint("TOP", r, "TOPLEFT", yards * unit, 0)
        line:SetSize(1, 16)
    end

    local s = create("shot", "Auto shot", 0, -172, 240, 12)
    addFill(s)
    s.mark = texture(s.top, "OVERLAY", { 1, 1, 1 })
    s.mark:SetSize(2, 16)

    addFill(create("mana", "5-second rule", 0, -190, 240, 8))
    local a = create("aggro", "Aggro", 0, -130, 240, 14)
    a.tint = texture(a, "BORDER", COLORS.gray, 0.45)
    a.tint:SetAllPoints()
    -- Warnings are plain large text; the box shows only while moving it.
    local w = create("warnings", "Warnings", 0, 160, 340, 60)
    w.text:SetFontObject("GameFontNormalLarge")
    w.text:SetTextColor(1, 0.3, 0.2)
    w.border:Hide()
    for _, f in ipairs(Bars.list) do Bars.place(f) end
end

function Bars.showWarnings(list) Bars.warnings.text:SetText(table.concat(list, "\n")) end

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
    you = { "ON YOU", COLORS.red, 1 }, close = { "Careful: you are about to pull", COLORS.amber, 0.8 },
    pet = { "Your pet has it", COLORS.green, 0.45 }, other = { "Someone else has it", COLORS.blue, 0.6 },
    unknown = { "?", COLORS.gray, 0.45 },
}

function Bars.showAggro(holder)
    local look = HOLDERS[holder]
    Bars.aggro.tint:SetVertexColor(look[2][1], look[2][2], look[2][3], look[3])
    Bars.aggro.text:SetText(look[1])
end

local SHOT_COLORS = { move = COLORS.green, stand = COLORS.red, late = COLORS.amber }

function Bars.showShot(state)
    local f = Bars.shot
    f.mark:ClearAllPoints()
    f.mark:SetPoint("CENTER", f, "LEFT", state.mark * 240, 0)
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
    Bars.warnings.border:SetShown(unlocked)
    for _, f in ipairs(Bars.list) do
        f:EnableMouse(unlocked)
        if unlocked then
            f.text:SetText(f.label)
            f:SetShown(not PL.db.off[f.key])
        end
    end
end
