-- Timers for the hawks from Summon Hawk. The game tells add-ons about the cast only, so each
-- timer starts with a cast and runs for as long as the spell says.
local _, PL = ...

local Hawks = {}
Hawks.__index = Hawks
PL.Hawks = Hawks

Hawks.LASTS, Hawks.MAX = 18, 2

function Hawks.new() return setmetatable({ ends = {} }, Hawks) end

-- A new hawk takes a free place, or the place of the hawk that leaves first. The others keep theirs.
function Hawks:called(now)
    local place = 1
    for i = 2, Hawks.MAX do
        if math.max(self.ends[i] or 0, now) < math.max(self.ends[place] or 0, now) then place = i end
    end
    self.ends[place] = now + Hawks.LASTS
end

-- Seconds left for each place (0 when it is free), or nil without a hawk.
function Hawks:state(now)
    local left, any = {}, false
    for i = 1, Hawks.MAX do
        left[i] = math.max((self.ends[i] or 0) - now, 0)
        any = any or left[i] > 0
    end
    return any and left or nil
end
