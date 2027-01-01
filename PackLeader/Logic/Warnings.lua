-- Decides which warnings apply. Unknown data (nil) never causes a warning.
local _, PL = ...

local Warnings = {}
PL.Warnings = Warnings

-- s: dungeon, leftDungeon, growl (autocast true or false), combat, aspect,
--    knowsHawk, ammo, ammoLimit, hidden (keys of warnings that the player dismissed)
-- Returns the texts, and the keys of those that can be dismissed.
function Warnings.list(s)
    local out, keys = {}, {}
    local function warn(text, key)
        if key and s.hidden and s.hidden[key] then return end
        out[#out + 1], keys[#keys + 1] = text, key
    end
    if s.dungeon and s.growl then
        warn("Growl is ON in a dungeon", "growl")
    elseif s.dungeon == false and s.leftDungeon and s.growl == false then
        warn("Growl is still OFF", "growlOff")
    end
    if s.combat and s.aspect then
        if s.aspect == "cheetah" then
            warn("Aspect of the Cheetah in combat")
        elseif s.aspect == "pack" then
            warn("Aspect of the Pack in combat")
        elseif s.aspect ~= "hawk" and s.knowsHawk then
            warn("Aspect of the Hawk is not active")
        end
    end
    if s.ammoLimit == 0 then
        return out, keys -- turned off
    elseif s.ammo == 0 then
        warn("No ammo", "noAmmo")
    elseif s.ammo and s.ammo < s.ammoLimit then
        warn("Low ammo: " .. s.ammo, "lowAmmo")
    end
    return out, keys
end
