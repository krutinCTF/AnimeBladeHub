-- src/opsec.lua
local Players = game:GetService("Players")

local OpSec = {}

local function xorStr(s, key)
    local out = {}
    for i = 1, #s do
        out[i] = string.char(bit32.bxor(string.byte(s, i), key))
    end
    return table.concat(out)
end

function OpSec.decode(s, key)
    return xorStr(s, key or 42)
end

function OpSec.init(Config)
    -- 1. Клиентский перехват Kick/Disconnect (только локально, серверный бан всё равно прилетит)
    if Config.HookKick then
        pcall(function()
            local mt = getrawmetatable(game)
            if not mt then return end
            local old = mt.__namecall
            setreadonly(mt, false)
            mt.__namecall = newcclosure(function(self, ...)
                local method = getnamecallmethod()
                local kickName = OpSec.decode("\x2a\x2b\x39\x29", 42) -- "Kick"
                local discName = OpSec.decode("\x3e\x29\x39\x29\x29\x2b\x2d\x2f", 42) -- "Disconnect"
                if method == kickName or method == discName then
                    if self == game or self == Players.LocalPlayer then
                        -- Логируем попытку кика, но не даём прервать поток
                        return nil
                    end
                end
                return old(self, ...)
            end)
            setreadonly(mt, true)
        end)
    end

    -- 2. Маскировка PlayerGui
    task.spawn(function()
        while task.wait(3) do
            local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
            if not pg then continue end
            for _, child in ipairs(pg:GetChildren()) do
                if child:IsA("ScreenGui") and child.Name ~= "CoreGui" and not child.Name:find("CoreGui_") then
                    -- Не трогаем стандартные
                    if child.Name ~= "Chat" and child.Name ~= "TouchGui" and child.Name ~= "BubbleChat" then
                        pcall(function()
                            child.Name = Config.GuiMaskPrefix .. tostring(math.random(1000, 9999))
                        end)
                    end
                end
            end
        end
    end)
end

return OpSec
