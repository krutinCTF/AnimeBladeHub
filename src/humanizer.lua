-- src/humanizer.lua
local Humanizer = {}
local Utils

local function boxMuller(mean, std)
    local u1 = math.max(math.random(), 1e-7)
    local u2 = math.random()
    local z0 = math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2)
    return mean + z0 * std
end

function Humanizer.bind(u)
    Utils = u
end

function Humanizer.reactionDelay(meanMs, stdMs)
    local ms = boxMuller(meanMs or 36, stdMs or 10)
    return Utils.clamp(ms, 8, 90) / 1000
end

function Humanizer.rollAccuracy(percent)
    return math.random(1, 100) <= percent
end

function Humanizer.jitterCooldown(base)
    return base * (math.random(930, 1070) / 1000)
end

return Humanizer
