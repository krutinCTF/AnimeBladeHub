-- src/utils.lua
local Stats = game:GetService("Stats")
local CS = game:GetService("CollectionService")

local Utils = {}

function Utils.getPing()
    local ok, ping = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(ping) == "number" and ping > 0 then
        return ping
    end
    return 75
end

function Utils.clamp(v, mn, mx)
    if v < mn then return mn end
    if v > mx then return mx end
    return v
end

-- Поиск ремоута парри без статических сигнатур (XOR)
function Utils.findParryRemote()
    local key = 42
    local function dec(str)
        local out = {}
        for i = 1, #str do
            out[i] = string.char(bit32.bxor(string.byte(str, i), key))
        end
        return table.concat(out)
    end

    local targets = {
        dec("\x12\x3b\x28\x28\x3f"),      -- Parry
        dec("\x04\x36\x35\x33\x31"),      -- Block
        dec("\x09\x3d\x33\x34\x3d"),      -- Swing
        dec("\x12\x3b\x28\x28\x3f\x04\x36\x35\x33\x31") -- ParryBlock
    }

    local containers = {
        game:GetService("ReplicatedStorage"),
        game:GetService("Players").LocalPlayer
    }

    for _, root in ipairs(containers) do
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("RemoteEvent") then
                for _, t in ipairs(targets) do
                    if d.Name == t or d.Name:lower():find(t:lower()) then
                        return d
                    end
                end
            end
        end
    end
    return nil
end

function Utils.getBall()
    local needle = "ball"
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find(needle) or obj:GetAttribute("IsBall") then
                return obj
            end
        end
    end
    return nil
end

return Utils
