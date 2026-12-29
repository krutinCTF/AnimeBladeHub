-- src/parry.lua
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Parry = {}

local Config, Utils, Human, Predict, LP
local parryRemote = nil
local lastParry = 0
local cachedBall = nil
local nextBallScan = 0
local spamAccum = 0

local function scanBall()
    cachedBall = Utils.getBall()
end

function Parry.init(ctx)
    Config = ctx.Config
    Utils = ctx.Utils
    Human = ctx.Human
    Predict = ctx.Predict
    LP = ctx.LP
    Human.bind(Utils)
    parryRemote = Utils.findParryRemote()
end

function Parry.reset()
    cachedBall = nil
    parryRemote = Utils.findParryRemote()
end

function Parry.fire()
    local mode = Config.ParryMode
    if mode == "Remote" or mode == "Hybrid" then
        if parryRemote then
            pcall(function() parryRemote:FireServer() end)
            return
        end
    end
    if mode == "Keypress" or mode == "Hybrid" then
        local vim = game:GetService("VirtualInputManager")
        if vim then
            pcall(function()
                vim:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                task.wait(0.02)
                vim:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            end)
        end
    end
end

function Parry.step(dt)
    if not Config or not Config.AutoParry then return end

    local now = tick()
    if now >= nextBallScan then
        nextBallScan = now + 0.1
        scanBall()
    end

    local ball = cachedBall
    if not ball or not ball.Parent then return end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local ping = Utils.getPing()
    local data = Predict.compute(ball, hrp, ping, Config.SafetyFactor)
    if not data then return end

    local dist = (data.position - hrp.Position).Magnitude
    if dist <= data.radius then
        if now - lastParry < Config.Cooldown then return end

        if Config.Humanizer and not Human.rollAccuracy(Config.ParryAccuracy) then
            lastParry = now - Config.Cooldown + 0.04
            return
        end

        local delay = Config.Humanizer and Human.reactionDelay(Config.ReactionMean, Config.ReactionStd) or 0.01
        lastParry = now

        task.delay(delay, function()
            Parry.fire()
        end)
    end

    if Config.AutoSpam then
        spamAccum = spamAccum + dt
        local rate = math.random(Config.SpamRateMin, Config.SpamRateMax)
        if spamAccum >= (1 / rate) then
            spamAccum = 0
            Parry.fire()
        end
    end
end

return Parry
