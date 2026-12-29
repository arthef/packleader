-- Turns the game's range checks into a zone and an estimated distance band.
-- The game gives no exact distance to add-ons.
local _, PL = ...

local Range = { SCALE = 40, MELEE = 5, MIN_SHOT = 8, MAX_SHOT = 35 }
PL.Range = Range

local function zone(name, from, to) return { name = name, from = from, to = to } end

-- r has shot, melee, within28, within10: true, false, or nil when unknown
function Range.zone(r)
    if r.shot then
        if r.within10 then return zone("range", 8, 10) end
        if r.within28 then return zone("range", 8, 28) end
        if r.within28 == false then return zone("range", 28, 35) end
        return zone("range", 8, 35)
    end
    if r.melee then return zone("melee", 0, 5) end
    if r.shot == nil or r.within28 == nil then return nil end
    if not r.within28 then return zone("far", 35, Range.SCALE) end
    -- Too close to shoot. Without a melee check the two close zones look the same.
    if r.melee == nil then return zone("close", 0, 8) end
    return zone("dead", 5, 8)
end
