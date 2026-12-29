-- Picks the food for the feed button.
local _, PL = ...

local Food = { MAX_BELOW = 5 } -- food further below the pet's level makes it less happy
PL.Food = Food

local function better(a, b)
    if a.good ~= b.good then return a.good end
    -- Good food: use up the lowest level first. Only weak food: take the strongest.
    if a.level ~= b.level then return (a.level < b.level) == a.good end
    return a.count < b.count
end

-- foods: { bag, slot, item, level, count }. Returns the best one and how many of it
-- are in the bags, or nil without food.
function Food.pick(foods, petLevel)
    local best
    for _, f in ipairs(foods) do
        f.good = f.level >= (petLevel or 0) - Food.MAX_BELOW
        if not best or better(f, best) then best = f end
    end
    if not best then return nil end
    local total = 0
    for _, f in ipairs(foods) do
        if f.item == best.item then total = total + f.count end
    end
    return best, total
end
