-- Decides what the suggestions window lists. The ability lists are the ones that the
-- game showed last in the Beast Training window and at a hunter trainer.
local _, PL = ...

local Suggestions = { MAX_NAMES = 4 }
PL.Suggestions = Suggestions

-- Keeps what is not learned yet. raw: { name, rank, level, cost, kind }, where kind is the
-- game's "available", "unavailable", or "used". An ability that is unavailable although the
-- level and the points are enough needs something else, so it is not suggested.
function Suggestions.remember(raw, level, points)
    local list = {}
    for _, a in ipairs(raw) do
        if a.kind ~= "used" then
            local enough = a.level <= (level or 0) and (not points or a.cost <= points)
            list[#list + 1] = {
                name = a.name, rank = a.rank, level = a.level, cost = a.cost,
                blocked = a.kind == "unavailable" and enough or nil,
            }
        end
    end
    return list
end

-- The names that can be learned now, with only the highest rank of each.
local function learnable(list, level, points)
    local best, order = {}, {}
    for _, a in ipairs(list) do
        if not a.blocked and level and a.level <= level and (not points or a.cost <= points) then
            if not best[a.name] then order[#order + 1] = a.name end
            if not best[a.name] or a.level > best[a.name].level then best[a.name] = a end
        end
    end
    local names = {}
    for i, name in ipairs(order) do
        local rank = best[name].rank
        names[i] = name .. (rank and rank ~= "" and " (" .. rank .. ")" or "")
    end
    return names
end

local function join(names)
    local shown = {}
    for i = 1, math.min(#names, Suggestions.MAX_NAMES) do shown[i] = names[i] end
    local more = #names - #shown
    return table.concat(shown, ", ") .. (more > 0 and " and " .. more .. " more" or "")
end

-- s: pet { name, level }, petPoints, petList, hunterLevel, trainerList, talentPoints.
-- Returns { id, text } entries. The id changes when there is something new.
function Suggestions.list(s, dismissed)
    local out = {}
    local function suggest(id, text)
        if not dismissed[id] then out[#out + 1] = { id = id, text = text } end
    end
    if s.talentPoints and s.talentPoints > 0 then
        suggest("talents " .. s.talentPoints,
            s.talentPoints == 1 and "1 unspent talent point" or s.talentPoints .. " unspent talent points")
    end
    if s.pet and s.petPoints then
        if s.petList then
            local names = learnable(s.petList, s.pet.level, s.petPoints)
            if names[1] then
                suggest("pet " .. s.pet.name .. table.concat(names, ","), s.pet.name .. " can learn: " .. join(names))
            end
        elseif s.petPoints > 0 then
            suggest("look " .. s.pet.name, "Open Beast Training once to see what " .. s.pet.name .. " can learn")
        end
    end
    if s.trainerList then
        local names = learnable(s.trainerList, s.hunterLevel)
        if names[1] then
            suggest("trainer " .. table.concat(names, ","), "New at the hunter trainer: " .. join(names))
        end
    else
        suggest("visit", "Visit a hunter trainer once to get told about new spells")
    end
    return out
end
