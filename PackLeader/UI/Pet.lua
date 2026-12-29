-- The pet panel. The feed button is a protected button, so the game does not let
-- add-ons show, hide, move, or change it during a fight. Core.lua respects that.
local _, PL = ...

local Bars = PL.Bars
local FEED_PET = 6991
local WIDTH, HEIGHT, BUTTON = Bars.WIDTH, 44, 34
local BAR_WIDTH = WIDTH - BUTTON - 18
local MOODS = {
    { "Unhappy", "ffff4d40", "UI-PetMad" },
    { "Content", "fff2a61a", "UI-PetNeutral" },
    { "Happy", "ff40d94d", "UI-PetHappiness" },
}

function Bars.createPet()
    local f = Bars.new("pet", "Pet", 0, -43, WIDTH, HEIGHT)
    -- The box looks like the game's own tooltips.
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    box:SetAllPoints()
    box:SetFrameLevel(f:GetFrameLevel())
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    box:SetBackdropColor(0.05, 0.05, 0.09, 0.9)
    box:SetBackdropBorderColor(0.6, 0.6, 0.6)
    f.mood = f.top:CreateTexture(nil, "ARTWORK")
    f.mood:SetSize(16, 16)
    f.mood:SetPoint("TOPLEFT", 7, -6)
    f.text:ClearAllPoints()
    f.text:SetPoint("LEFT", f.mood, "RIGHT", 5, 0)

    local xp = CreateFrame("Frame", nil, f)
    xp:SetSize(BAR_WIDTH, 10)
    xp:SetPoint("BOTTOMLEFT", 8, 8)
    f.fill = CreateFrame("StatusBar", nil, xp)
    f.fill:SetAllPoints()
    f.fill:SetStatusBarTexture(Bars.GLOSS)
    f.fill:SetMinMaxValues(0, 1)
    Bars.dressBar(xp, f.top)
    f.xp = f.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.xp:SetPoint("CENTER", f.fill, "CENTER")

    local b = CreateFrame("Button", "PackLeader_feed", f, "SecureActionButtonTemplate")
    b:SetSize(BUTTON, BUTTON)
    b:SetPoint("RIGHT", -5, 0)
    b:RegisterForClicks("LeftButtonUp")
    -- Without this, the game's "cast on key down" setting makes it ignore the click.
    b:SetAttribute("useOnKeyDown", false)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    -- The frame around the game's own action buttons.
    b.ring = b:CreateTexture(nil, "OVERLAY")
    b.ring:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    b.ring:SetPoint("TOPLEFT", -BUTTON * 0.39, BUTTON * 0.39)
    b.ring:SetPoint("BOTTOMRIGHT", BUTTON * 0.41, -BUTTON * 0.41)
    b.text = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    b.text:SetPoint("BOTTOMRIGHT", -2, 2)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.food then
            GameTooltip:SetBagItem(self.food.bag, self.food.slot)
        else
            GameTooltip:SetText("No food for this pet in your bags")
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.feed = b
    Bars.place(f)
end

-- Only out of combat. The game casts Feed Pet and then uses this bag slot on it.
function Bars.setFood(food, count, icon)
    local b = Bars.pet.feed
    b.food = food
    b:SetAttribute("type", food and "spell" or nil)
    b:SetAttribute("spell", FEED_PET)
    b:SetAttribute("target-bag", food and food.bag or nil)
    b:SetAttribute("target-slot", food and food.slot or nil)
    b.icon:SetTexture(icon or "Interface\\Icons\\Ability_Hunter_BeastTraining")
    b.text:SetText(food and tostring(count) or "None")
end

function Bars.showPet(pet, fighting)
    local f = Bars.pet
    local mood = MOODS[pet.happiness]
    f.feed.icon:SetDesaturated(fighting or not f.feed.food)
    f.mood:SetShown(mood ~= nil)
    if mood then f.mood:SetAtlas(mood[3]) end
    if pet.gone then
        f.text:SetText("No pet")
        f.fill:SetValue(0)
        f.xp:SetText("")
        return
    end
    f.text:SetText(("Level %s  %s"):format(pet.level or "?", mood and ("|c%s%s|r"):format(mood[2], mood[1]) or ""))
    if pet.level and pet.level == pet.hunterLevel then
        -- A pet cannot pass its hunter's level.
        f.fill:SetValue(1)
        f.fill:SetStatusBarColor(0.45, 0.45, 0.45)
        f.xp:SetText("Your level")
    elseif pet.xp and pet.xpMax and pet.xpMax > 0 then
        f.fill:SetValue(pet.xp / pet.xpMax)
        f.fill:SetStatusBarColor(0.45, 0.25, 0.75)
        f.xp:SetText(("XP %d%%"):format(math.floor(100 * pet.xp / pet.xpMax)))
    else
        f.fill:SetValue(0)
        f.xp:SetText("XP ?")
    end
end
