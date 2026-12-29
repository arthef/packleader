-- Remembers the hunter's aspect. Buffs cannot be read in combat, so in combat
-- this follows the hunter's own casts. Canceling an aspect by hand in combat
-- goes unnoticed until combat ends.
local _, PL = ...

local Aspect = {}
Aspect.__index = Aspect
PL.Aspect = Aspect

function Aspect.new() return setmetatable({}, Aspect) end

-- name is a key such as "hawk", or "none"; nil when the game gave no answer
function Aspect:seen(name) if name then self.current = name end end
function Aspect:cast(name) if name then self.current = name end end
function Aspect:lost() self.current = "none" end
