-- Tracks the time between auto shots.
local _, PL = ...

local Shot = {}
Shot.__index = Shot
PL.Shot = Shot

-- The hunter must stand still for the last part of each cycle.
Shot.WINDUP = 0.5
-- How long a late shot is shown before the bar gives up and hides.
Shot.GIVE_UP = 3

function Shot.new() return setmetatable({}, Shot) end

function Shot:fired(now, duration)
    if type(duration) ~= "number" or duration <= 0 then return end
    self.start, self.duration = now, duration
end

function Shot:stop() self.start = nil end

-- nil when idle; otherwise progress and mark from 0 to 1, and a phase:
-- "move" (free to move), "stand" (stand still), "late" (the shot is overdue)
function Shot:state(now)
    if not self.start then return nil end
    local elapsed = now - self.start
    if elapsed > self.duration + Shot.GIVE_UP then
        self.start = nil
        return nil
    end
    local free = math.max(self.duration - Shot.WINDUP, 0)
    local phase = elapsed < free and "move" or elapsed <= self.duration and "stand" or "late"
    return {
        phase = phase,
        progress = math.min(elapsed / self.duration, 1),
        mark = free / self.duration,
        remaining = self.duration - elapsed,
    }
end
