-- src/config.lua
local Config = {
    -- Парри
    AutoParry = true,
    AutoSpam = false,
    ParryMode = "Hybrid", -- "Remote", "Keypress", "Hybrid"
    Humanizer = true,
    ClashAssist = true,
    ParryAccuracy = 86,
    ReactionMean = 36,
    ReactionStd = 10,
    SafetyFactor = 1.34,
    MinRadius = 7.5,
    MaxRadius = 25.0,
    Cooldown = 0.11,
    CurveGuard = true,
    CurveThreshold = 18,

    -- Auto Spam
    SpamRateMin = 10,
    SpamRateMax = 15,

    -- Визуал
    ESP_Ball = true,
    ESP_Tracer = true,
    ESP_Players = false,
    ESP_Distance = true,
    HUD_Enabled = true,
    MaxESP_Dist = 900,

    Theme = {
        Pink   = Color3.fromRGB(255, 95, 175),
        Purple = Color3.fromRGB(165, 85, 255),
        Cyan   = Color3.fromRGB(95, 200, 255),
        Dark   = Color3.fromRGB(14, 12, 22),
        Text   = Color3.fromRGB(255, 245, 255),
        Green  = Color3.fromRGB(100, 255, 150)
    },

    -- OPSEC
    GuiMaskPrefix = "CoreGui_",
    RandomizeStrings = true,
    HookKick = true
}

return Config
