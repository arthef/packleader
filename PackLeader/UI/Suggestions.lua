-- The small suggestions window. It is shown only outside a fight, and only when there
-- is something to suggest.
local _, PL = ...

local Bars = PL.Bars
local WIDTH, TITLE_SPACE, MARGIN = Bars.WIDTH, 24, 9

function Bars.createSuggestions(onDismiss)
    local f = Bars.new("suggestions", "Suggestions", 0, -72, WIDTH, 60)
    f.anchor = "TOP" -- it grows downward
    Bars.box(f)
    local title = f.top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", MARGIN, -8)
    title:SetText("Suggestions")
    f.text:ClearAllPoints()
    f.text:SetPoint("TOPLEFT", MARGIN, -TITLE_SPACE)
    f.text:SetWidth(WIDTH - 2 * MARGIN)
    f.text:SetJustifyH("LEFT")
    f.text:SetSpacing(3)
    local close = CreateFrame("Button", nil, f.top, "UIPanelCloseButton")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", -3, -3)
    close:SetScript("OnClick", onDismiss)
    f.close = close
    Bars.place(f)
end

function Bars.showSuggestions(list)
    local f, lines = Bars.suggestions, {}
    for i, s in ipairs(list) do lines[i] = "- " .. s.text end
    local text = table.concat(lines, "\n")
    if f.shownText == text then return end
    f.shownText = text
    f.text:SetText(text)
    f:SetHeight(TITLE_SPACE + (f.text:GetStringHeight() or 0) + MARGIN)
end
