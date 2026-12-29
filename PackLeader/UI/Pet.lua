-- The pet panel. The feed button is a protected button, so the game does not let
-- add-ons show, hide, move, or change it during a fight. Core.lua respects that.
local _, PL = ...

local Bars = PL.Bars
local FEED_PET = 6991
local WIDTH, HEIGHT = 200, 34
local MOODS = {
    { "Unhappy", "ffd93326", Bars.COLORS.red },
    { "Content", "fff2a61a", Bars.COLORS.amber },
    { "Happy", "ff40bf4d", Bars.COLORS.green },
}

function Bars.createPet()
    local f = Bars.new("pet", "Pet", 0, -222, WIDTH, HEIGHT)
    f.text:ClearAllPoints()
    f.text:SetPoint("TOPLEFT", 4, -5)
    f.fill = CreateFrame("StatusBar", nil, f)
    f.fill:SetStatusBarTexture(Bars.WHITE)
    f.fill:SetMinMaxValues(0, 1)
    f.fill:SetPoint("BOTTOMLEFT", 3, 3)
    f.fill:SetSize(WIDTH - HEIGHT - 6, 12)
    f.xp = f.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.xp:SetPoint("CENTER", f.fill, "CENTER")

    local b = CreateFrame("Button", "PackLeader_feed", f, "SecureActionButtonTemplate")
    b:SetSize(HEIGHT - 4, HEIGHT - 4)
    b:SetPoint("RIGHT", -2, 0)
    b:RegisterForClicks("LeftButtonUp")
    -- Without this, the game's "cast on key down" setting makes it ignore the click.
    b:SetAttribute("useOnKeyDown", false)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    b.mood = Bars.texture(b, "BACKGROUND", Bars.COLORS.gray)
    b.mood:SetAllPoints()
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2)
    b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.text:SetPoint("BOTTOM", 0, 3)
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
    b.text:SetText(food and tostring(count) or "No food")
end

function Bars.showPet(pet, fighting)
    local f = Bars.pet
    local mood = MOODS[pet.happiness]
    f.feed.icon:SetDesaturated(fighting or not f.feed.food)
    local color = mood and mood[3] or Bars.COLORS.gray
    f.feed.mood:SetVertexColor(color[1], color[2], color[3], 1)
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
