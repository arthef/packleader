-- The small suggestions window. It is shown only outside a fight, and only when there
-- is something to suggest.
local _, PL = ...

local Bars = PL.Bars
local WIDTH, TITLE_SPACE, TAB_SPACE, MARGIN, GAP = Bars.WIDTH, 26, 22, 9, 7

function Bars.createSuggestions(onDismiss, onTab)
    local f = Bars.new("suggestions", "Suggestions", 0, -72, WIDTH, 60)
    f.anchor = "TOP" -- it grows downward
    Bars.box(f)
    local title = f.top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", MARGIN, -8)
    title:SetText("Suggestions")
    f.lines, f.tabs, f.onTab = {}, {}, onTab
    local close = CreateFrame("Button", nil, f.top, "UIPanelCloseButton")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", -3, -3)
    close:SetScript("OnClick", onDismiss)
    f.close = close
    Bars.place(f)
end

local function lineText(f, font, r, g, b)
    local t = f.top:CreateFontString(nil, "OVERLAY", font)
    t:SetWidth(WIDTH - 2 * MARGIN)
    t:SetJustifyH("LEFT")
    t:SetTextColor(r, g, b)
    return t
end

-- Each suggestion is a headline with small gray details below it. The headline is yellow
-- for what is still to be done, and green for what only has to be taught to the pet.
local TO_DO, READY = { 1, 0.9, 0.2 }, { 0.3, 0.9, 0.35 }

local function line(f, i)
    if not f.lines[i] then
        f.lines[i] = {
            head = lineText(f, "GameFontNormal", unpack(TO_DO)),
            detail = lineText(f, "GameFontHighlightSmall", 0.68, 0.68, 0.68),
        }
    end
    return f.lines[i]
end

-- One small tab for each pet: a click shows that pet, a right-click removes it.
local function tabButton(f, i)
    if f.tabs[i] then return f.tabs[i] end
    local b = CreateFrame("Button", nil, f.top)
    b:SetHeight(18)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b.back = b:CreateTexture(nil, "BACKGROUND")
    b.back:SetAllPoints()
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.text:SetPoint("LEFT", 3, 0)
    b.text:SetPoint("RIGHT", -3, 0)
    b.text:SetWordWrap(false)
    b:SetScript("OnClick", function(self, button)
        GameTooltip:Hide()
        f.onTab(self.pet, button == "RightButton")
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(self.pet .. "\nRight-click removes this tab.")
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.tabs[i] = b
    return b
end

-- With one pet there is nothing to choose, so there are no tabs.
local function showTabs(f, names, chosen)
    local count = #names > 1 and #names or 0
    local width = (WIDTH - 2 * MARGIN) / math.max(count, 1)
    for i = 1, count do
        local b = tabButton(f, i)
        local on = names[i] == chosen
        b.pet = names[i]
        b.text:SetText(names[i])
        b.text:SetTextColor(unpack(on and { 1, 0.82, 0 } or { 0.6, 0.6, 0.6 }))
        b.back:SetColorTexture(1, 0.82, 0, on and 0.18 or 0.05)
        b:SetPoint("TOPLEFT", MARGIN + (i - 1) * width, -TITLE_SPACE)
        b:SetWidth(width - 2)
        b:Show()
    end
    for i = count + 1, #f.tabs do f.tabs[i]:Hide() end
    return count > 0
end

local NOTHING = { { head = "Nothing new for this pet" } }

function Bars.showSuggestions(list, tabs, chosen)
    local f, plain = Bars.suggestions, {}
    if not list[1] then list = NOTHING end
    for i, s in ipairs(list) do plain[i] = s.head .. (s.detail and ": " .. s.detail or "") end
    local text = table.concat(plain, "\n")
    local state = text .. "\n" .. table.concat(tabs, "\n") .. "\n" .. (chosen or "")
    if f.shownText == text and f.shownState == state then return end
    f.shownText, f.shownState = text, state
    f.text:SetText("")
    local y = TITLE_SPACE + (showTabs(f, tabs, chosen) and TAB_SPACE or 0)
    for i, s in ipairs(list) do
        local l = line(f, i)
        l.head:SetPoint("TOPLEFT", MARGIN, -y)
        l.head:SetTextColor(unpack(s.ready and READY or TO_DO))
        l.head:SetText(s.head)
        l.head:Show()
        y = y + (l.head:GetStringHeight() or 0) + 2
        l.detail:SetPoint("TOPLEFT", MARGIN, -y)
        l.detail:SetText(s.detail or "")
        l.detail:SetShown(s.detail ~= nil)
        y = y + (s.detail and l.detail:GetStringHeight() or 0) + GAP
    end
    for i = #list + 1, #f.lines do
        f.lines[i].head:Hide()
        f.lines[i].detail:Hide()
    end
    f:SetHeight(y - GAP + MARGIN)
end
