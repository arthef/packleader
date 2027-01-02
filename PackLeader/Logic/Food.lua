-- Picks the food for the feed button, and the ammo to buy.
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

local Ammo = {}
PL.Ammo = Ammo

-- What to buy to fill the quiver, or to have "target" pieces of good ammo if that is more.
-- shop: { index, item, name, level, needs, pack, price, left, stack }, where needs is the hunter level,
-- pack is how many come at once, and left is the number of packs in stock (nil: no limit).
-- bags: { item, level, needs, count, quiver }. Weaker ammo than the shop's best does not count.
-- freeSlots: empty slots in the quiver or ammo pouch; nil when it should not be filled.
-- Returns the ammo and the number of packs, or nil when there is nothing to buy.
function Ammo.plan(shop, bags, freeSlots, target, hunterLevel, money)
    local best
    for _, a in ipairs(shop) do
        if a.needs <= hunterLevel and a.pack > 0 and a.price > 0 and (not best or a.level > best.level
            or a.level == best.level and a.price / a.pack < best.price / best.pack) then best = a end
    end
    if not best then return nil end
    local have, room = 0, (freeSlots or 0) * best.stack
    for _, b in ipairs(bags) do
        if b.level >= best.level and b.needs <= hunterLevel then have = have + b.count end
        if freeSlots and b.quiver and b.item == best.item then room = room + math.max(best.stack - b.count, 0) end
    end
    -- Only full packs that fit
    local packs = math.min(math.floor(math.max(room, target - have) / best.pack), math.floor(money / best.price), best.left or math.huge)
    if packs < 1 then return nil end
    return best, packs
end
