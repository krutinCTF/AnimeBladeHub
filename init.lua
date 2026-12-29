-- init.lua
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local BASE = "https://raw.githubusercontent.com/krutinCTF/AnimeBladeHub/main/src/"

local function req(file)
    local src = game:HttpGet(BASE .. file)
    local fn, err = loadstring(src, "=" .. file)
    if not fn then error("Compile " .. file .. ": " .. tostring(err)) end
    return fn()
end

local Config  = req("config.lua")
local Utils   = req("utils.lua")
local Human   = req("humanizer.lua")
local Predict = req("predict.lua")
local OpSec   = req("opsec.lua")
local Parry   = req("parry.lua")
local Visuals = req("visuals.lua")
local UI      = req("ui.lua")

-- ОПСЕК: не создаём GUI мгновенно, ждём рандомную паузу
task.spawn(function()
    task.wait(math.random(180, 350) / 100)
    if not LP or not LP.Parent then return end

    OpSec.init(Config)

    local ctx = {
        Config = Config,
        Utils = Utils,
        Human = Human,
        Predict = Predict,
        LP = LP
    }

    Visuals.init(ctx)
    Parry.init(ctx)
    UI.init(ctx, Parry, Visuals, Config)

    RunService.Heartbeat:Connect(function(dt)
        if Parry and Parry.step then
            pcall(Parry.step, dt)
        end
    end)

    RunService.RenderStepped:Connect(function()
        pcall(Visuals.render)
    end)

    -- Сброс кэша при респавне
    LP.CharacterAdded:Connect(function()
        task.wait(0.2)
        if Parry and Parry.reset then Parry.reset() end
    end)
end)
