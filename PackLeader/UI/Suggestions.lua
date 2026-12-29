-- The small suggestions window. It is shown only outside a fight, and only when there
-- is something to suggest.
local _, PL = ...

local Bars = PL.Bars
local WIDTH, TITLE_SPACE, MARGIN, GAP = Bars.WIDTH, 26, 9, 7

function Bars.createSuggestions(onDismiss)
    local f = Bars.new("suggestions", "Suggestions", 0, -72, WIDTH, 60)
    f.anchor = "TOP" -- it grows downward
    Bars.box(f)
    local title = f.top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", MARGIN, -8)
    title:SetText("Suggestions")
    f.lines = {}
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

function Bars.showSuggestions(list)
    local f, plain = Bars.suggestions, {}
    for i, s in ipairs(list) do plain[i] = s.head .. (s.detail and ": " .. s.detail or "") end
    local text = table.concat(plain, "\n")
    if f.shownText == text then return end
    f.shownText = text
    f.text:SetText("")
    local y = TITLE_SPACE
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
