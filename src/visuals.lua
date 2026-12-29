-- src/visuals.lua
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local Visuals = {}

local Config, Utils, LP
local ballBox, ballTracer, hudLabel = nil, nil, nil
local hasDrawing = false

local function initDrawing()
    hasDrawing = (typeof(Drawing) == "table" or typeof(Drawing) == "userdata")
    if hasDrawing then
        ballBox = Drawing.new("Square")
        ballBox.Thickness = 2
        ballBox.Filled = false
        ballBox.Visible = false
        ballBox.Color = Config.Theme.Pink

        ballTracer = Drawing.new("Line")
        ballTracer.Thickness = 1
        ballTracer.Visible = false
        ballTracer.Color = Config.Theme.Purple

        hudLabel = Drawing.new("Text")
        hudLabel.Size = 14
        hudLabel.Outline = true
        hudLabel.Visible = false
        hudLabel.Color = Config.Theme.Cyan
    end
end

function Visuals.init(ctx)
    Config = ctx.Config
    Utils = ctx.Utils
    LP = ctx.LP
    initDrawing()
end

function Visuals.render()
    if not Config then return end

    local ball = Utils.getBall()
    if not ball then
        if hasDrawing then
            if ballBox then ballBox.Visible = false end
            if ballTracer then ballTracer.Visible = false end
            if hudLabel then hudLabel.Visible = false end
        end
        return
    end

    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local dist = hrp and (ball.Position - hrp.Position).Magnitude or 0
    if dist > Config.MaxESP_Dist then
        if hasDrawing and ballBox then ballBox.Visible = false end
        return
    end

    local screen, onScreen = Camera:WorldToViewportPoint(ball.Position)
    if not onScreen then
        if hasDrawing and ballBox then ballBox.Visible = false end
        return
    end

    if hasDrawing then
        if ballBox and Config.ESP_Ball then
            local size = math.clamp(900 / math.max(dist, 5), 14, 70)
            ballBox.Size = Vector2.new(size, size)
            ballBox.Position = Vector2.new(screen.X - size / 2, screen.Y - size / 2)
            ballBox.Visible = true
        elseif ballBox then
            ballBox.Visible = false
        end

        if ballTracer and Config.ESP_Tracer then
            ballTracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            ballTracer.To = Vector2.new(screen.X, screen.Y)
            ballTracer.Visible = true
        elseif ballTracer then
            ballTracer.Visible = false
        end

        if hudLabel and Config.HUD_Enabled then
            local speed = ball.AssemblyLinearVelocity.Magnitude
            hudLabel.Text = string.format("Ball: %.0f st/s | Dist: %.0f | Ping: %.0f ms", speed, dist, Utils.getPing())
            hudLabel.Position = Vector2.new(screen.X + 40, screen.Y - 20)
            hudLabel.Visible = true
        elseif hudLabel then
            hudLabel.Visible = false
        end
    end
end

return Visuals
