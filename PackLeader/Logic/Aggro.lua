-- Tells who the target is attacking, from the threat state of hunter and pet.
local _, PL = ...

local Aggro = {}
PL.Aggro = Aggro

local ATTACKED = 2 -- the game's states 2 and 3 mean "is being attacked"

-- mine, pets: 0 to 3, false when not in this fight, nil when the game hides it.
-- Returns "you", "pet", "close" (you are about to pull), "other", "unknown", or nil without a fight.
function Aggro.holder(mine, pets)
    if mine and mine >= ATTACKED then return "you" end
    if pets and pets >= ATTACKED then return mine == 1 and "close" or "pet" end
    if mine == nil or pets == nil then return "unknown" end
    if mine == 1 then return "close" end
    if mine or pets then return "other" end
    return nil
end
