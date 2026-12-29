-- src/predict.lua
local Predict = {}

local lastBall, lastVel = nil, Vector3.zero

local function solveInterceptTime(relPos, relVel, relAccel)
    local a = 0.5 * relAccel
    local b = relVel
    local c = -relPos

    if math.abs(a) < 1e-5 then
        if math.abs(b) < 1e-5 then return nil end
        local t = c / b
        return (t > 0) and t or nil
    end

    local disc = b * b - 4 * a * c
    if disc < 0 then return nil end
    local sq = math.sqrt(disc)
    local t1 = (-b + sq) / (2 * a)
    local t2 = (-b - sq) / (2 * a)

    if t1 > 0 and t2 > 0 then return math.min(t1, t2) end
    if t1 > 0 then return t1 end
    if t2 > 0 then return t2 end
    return nil
end

function Predict.compute(ball, hrp, pingMs, safety)
    if not ball or not hrp then return nil end

    local pos = ball.Position
    local vel = ball.AssemblyLinearVelocity
    local accelVec = Vector3.zero

    local lv = ball:FindFirstChildOfClass("LinearVelocity")
    if lv and lv.VectorVelocity then
        accelVec = lv.VectorVelocity * 0.15
    end

    local relPos = pos - hrp.Position
    local pingSec = (pingMs or 70) / 1000
    local speed = vel.Magnitude

    local futurePos = pos + vel * pingSec + accelVec * (0.5 * pingSec * pingSec)

    local dir = (speed > 1) and vel.Unit or relPos.Unit
    local relVelScalar = vel:Dot(dir)
    local relPosScalar = (-relPos):Dot(dir)
    local relAccelScalar = accelVec:Dot(dir)

    local interceptT = solveInterceptTime(relPosScalar, relVelScalar, relAccelScalar)
    local predictedPos = futurePos

    if interceptT and interceptT > 0 and interceptT < 0.6 then
        predictedPos = pos + vel * interceptT + accelVec * (0.5 * interceptT * interceptT)
    end

    predictedPos = predictedPos + vel * 0.055 -- субпакетный буфер

    local curveFactor = 1.0
    if lastBall == ball then
        local dv = (vel - lastVel).Magnitude
        if dv > 18 then curveFactor = 0.78 end
    end
    lastBall, lastVel = ball, vel

    local reach = speed * pingSec * 0.5 * (safety or 1.34)
    local radius = math.clamp(reach + 4.0, 7.5, 25.0) * curveFactor

    return {
        position = predictedPos,
        radius = radius,
        speed = speed,
        curveFactor = curveFactor,
        eta = interceptT or pingSec
    }
end

return Predict
