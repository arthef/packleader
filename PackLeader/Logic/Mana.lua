-- The 5-second rule: normal mana regeneration starts 5 seconds after the last
-- mana use. The game hides the amount of mana, so this follows the hunter's own
-- casts. The game still announces each mana change, and stops when mana is full.
local _, PL = ...

local Mana = {}
Mana.__index = Mana
PL.Mana = Mana

Mana.RULE = 5
-- Mana changes arrive about every 2 seconds until mana is full.
Mana.QUIET = 3

function Mana.new() return setmetatable({}, Mana) end

function Mana:used(now) self.start, self.changed = now, now end

function Mana:change(now) self.changed = now end

-- nil when there is nothing to show; otherwise phase "wait" or "regen"
function Mana:state(now)
    if not self.start then return nil end
    local elapsed = now - self.start
    if elapsed < Mana.RULE then
        return { phase = "wait", progress = elapsed / Mana.RULE, remaining = Mana.RULE - elapsed }
    end
    if now - math.max(self.changed, self.start + Mana.RULE) > Mana.QUIET then
        self.start = nil
        return nil
    end
    return { phase = "regen", progress = 1, remaining = 0 }
end
