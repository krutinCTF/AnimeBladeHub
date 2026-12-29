-- loader.lua
local BASE = "https://raw.githubusercontent.com/krutinCTF/AnimeBladeHub/main/"

local function fetch(url)
    local ok, res = pcall(function()
        if syn and syn.request then
            return syn.request({Url = url, Method = "GET"}).Body
        elseif request then
            return request({Url = url, Method = "GET"}).Body
        elseif http_request then
            return http_request({Url = url, Method = "GET"}).Body
        end
        return game:HttpGet(url)
    end)
    return ok and res or nil
end

local function compile(name, src)
    if not src then
        warn("[ABH] No source: " .. name)
        return nil
    end
    local fn, err = loadstring(src, "=" .. name)
    if not fn then
        warn("[ABH] Compile fail " .. name .. ": " .. tostring(err))
        return nil
    end
    local ok, mod = pcall(fn)
    if not ok then
        warn("[ABH] Run fail " .. name .. ": " .. tostring(mod))
        return nil
    end
    return mod
end

local src = fetch(BASE .. "init.lua")
compile("init.lua", src)
