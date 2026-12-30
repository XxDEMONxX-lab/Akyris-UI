--[[
    Akyris UI — Animation & Spring Physics Engine
    Real damped harmonic oscillator springs (zero idle CPU), smooth tweens,
    glass click ripples, and hover sheen micro-interactions.
]]

local Services = require("core/Services")

local Animation = {}
local TweenService = Services.TweenService
local RunService = Services.RunService

-- Active spring registry driven by a single RenderStepped connection
local activeSprings = {}
local springConn = nil
local springCount = 0

local function lerpColor(a, b, t)
    return Color3.new(
        a.R + (b.R - a.R) * t,
        a.G + (b.G - a.G) * t,
        a.B + (b.B - a.B) * t
    )
end

local function stepScalar(pos, vel, target, stiffness, damping, dt)
    local force = (target - pos) * stiffness
    local accel = force - vel * damping
    vel = vel + accel * dt
    pos = pos + vel * dt
    local settled = math.abs(target - pos) < 0.001 and math.abs(vel) < 0.005
    if settled then
        return target, 0, true
    end
    return pos, vel, false
end

local function ensureSpringLoop()
    if springConn or not RunService then
        return
    end
    local event = RunService.RenderStepped or RunService.Heartbeat
    springConn = event:Connect(function(dt)
        dt = math.min(dt or (1 / 60), 0.05)
        for spring in pairs(activeSprings) do
            if spring._destroyed then
                activeSprings[spring] = nil
                springCount = math.max(0, springCount - 1)
            else
                local done = spring:_step(dt)
                if done then
                    activeSprings[spring] = nil
                    springCount = math.max(0, springCount - 1)
                end
            end
        end
        if springCount <= 0 and springConn then
            springConn:Disconnect()
            springConn = nil
        end
    end)
end

-- Spring class supporting number, UDim2, Vector2, Color3
local Spring = {}
Spring.__index = Spring

function Spring.new(initial, stiffness, damping, onUpdate)
    local self = setmetatable({
        _stiffness = stiffness or 260,
        _damping = damping or 26,
        _onUpdate = onUpdate,
        _destroyed = false,
        _kind = typeof(initial),
    }, Spring)

    if self._kind == "number" then
        self._pos = { initial }
        self._vel = { 0 }
        self._target = { initial }
    elseif self._kind == "Vector2" then
        self._pos = { initial.X, initial.Y }
        self._vel = { 0, 0 }
        self._target = { initial.X, initial.Y }
    elseif self._kind == "UDim2" then
        self._pos = { initial.X.Scale, initial.X.Offset, initial.Y.Scale, initial.Y.Offset }
        self._vel = { 0, 0, 0, 0 }
        self._target = { initial.X.Scale, initial.X.Offset, initial.Y.Scale, initial.Y.Offset }
    elseif self._kind == "Color3" then
        self._pos = { initial.R, initial.G, initial.B }
        self._vel = { 0, 0, 0 }
        self._target = { initial.R, initial.G, initial.B }
    else
        self._pos = { 0 }
        self._vel = { 0 }
        self._target = { 0 }
    end

    return self
end

function Spring:_pack()
    local p = self._pos
    if self._kind == "number" then
        return p[1]
    elseif self._kind == "Vector2" then
        return Vector2.new(p[1], p[2])
    elseif self._kind == "UDim2" then
        return UDim2.new(p[1], math.floor(p[2] + 0.5), p[3], math.floor(p[4] + 0.5))
    elseif self._kind == "Color3" then
        return Color3.new(
            math.clamp(p[1], 0, 1),
            math.clamp(p[2], 0, 1),
            math.clamp(p[3], 0, 1)
        )
    end
    return p[1]
end

function Spring:_step(dt)
    local allSettled = true
    local substeps = 2
    local sdt = dt / substeps
    for _ = 1, substeps do
        allSettled = true
        for i = 1, #self._pos do
            local np, nv, settled = stepScalar(
                self._pos[i],
                self._vel[i],
                self._target[i],
                self._stiffness,
                self._damping,
                sdt
            )
            self._pos[i] = np
            self._vel[i] = nv
            if not settled then
                allSettled = false
            end
        end
    end
    if self._onUpdate then
        self._onUpdate(self:_pack())
    end
    return allSettled
end

function Spring:SetTarget(target, stiffness, damping)
    if self._destroyed then
        return
    end
    if stiffness then
        self._stiffness = stiffness
    end
    if damping then
        self._damping = damping
    end
    if self._kind == "number" then
        self._target[1] = target
    elseif self._kind == "Vector2" then
        self._target[1], self._target[2] = target.X, target.Y
    elseif self._kind == "UDim2" then
        self._target[1], self._target[2], self._target[3], self._target[4] =
            target.X.Scale, target.X.Offset, target.Y.Scale, target.Y.Offset
    elseif self._kind == "Color3" then
        self._target[1], self._target[2], self._target[3] = target.R, target.G, target.B
    end
    if not activeSprings[self] then
        activeSprings[self] = true
        springCount += 1
        ensureSpringLoop()
    end
end

function Spring:Snap(value)
    if self._destroyed then
        return
    end
    if self._kind == "number" then
        self._pos[1], self._target[1], self._vel[1] = value, value, 0
    elseif self._kind == "Vector2" then
        self._pos[1], self._pos[2] = value.X, value.Y
        self._target[1], self._target[2] = value.X, value.Y
        self._vel[1], self._vel[2] = 0, 0
    elseif self._kind == "UDim2" then
        self._pos[1], self._pos[2], self._pos[3], self._pos[4] =
            value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset
        self._target[1], self._target[2], self._target[3], self._target[4] =
            value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset
        self._vel[1], self._vel[2], self._vel[3], self._vel[4] = 0, 0, 0, 0
    elseif self._kind == "Color3" then
        self._pos[1], self._pos[2], self._pos[3] = value.R, value.G, value.B
        self._target[1], self._target[2], self._target[3] = value.R, value.G, value.B
        self._vel[1], self._vel[2], self._vel[3] = 0, 0, 0
    end
    if activeSprings[self] then
        activeSprings[self] = nil
        springCount = math.max(0, springCount - 1)
    end
    if self._onUpdate then
        self._onUpdate(self:_pack())
    end
end

function Spring:Impulse(vel)
    if self._destroyed then
        return
    end
    if self._kind == "number" then
        self._vel[1] += vel
    elseif self._kind == "Vector2" then
        self._vel[1] += vel.X
        self._vel[2] += vel.Y
    end
    if not activeSprings[self] then
        activeSprings[self] = true
        springCount += 1
        ensureSpringLoop()
    end
end

function Spring:Destroy()
    self._destroyed = true
    if activeSprings[self] then
        activeSprings[self] = nil
        springCount = math.max(0, springCount - 1)
    end
end

Animation.Spring = Spring
Animation.LerpColor = lerpColor

-- Preset tween curves tuned for silky Akyris motion
Animation.Presets = {
    Fast = { 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out },
    Smooth = { 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out },
    Silky = { 0.36, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out },
    Pop = { 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out },
    Exit = { 0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.In },
    Linear = { 0.20, Enum.EasingStyle.Linear, Enum.EasingDirection.Out },
}

function Animation.Tween(obj, props, durationOrPreset, style, direction)
    if not obj or not TweenService then
        return nil
    end
    local dur, st, dir
    if type(durationOrPreset) == "string" and Animation.Presets[durationOrPreset] then
        local p = Animation.Presets[durationOrPreset]
        dur, st, dir = p[1], p[2], p[3]
    else
        dur = durationOrPreset or 0.22
        st = style or Enum.EasingStyle.Quint
        dir = direction or Enum.EasingDirection.Out
    end
    local info = TweenInfo.new(dur, st, dir)
    local ok, tween = pcall(function()
        return TweenService:Create(obj, info, props)
    end)
    if ok and tween then
        tween:Play()
        return tween
    end
    return nil
end

-- Fluid glass ripple originating from the exact click/tap position
function Animation.Ripple(parent, inputPos, color, transparency)
    if not parent then
        return
    end
    local absPos = parent.AbsolutePosition
    local absSize = parent.AbsoluteSize
    local maxDim = math.max(absSize.X, absSize.Y, 60) * 2.2

    local rx, ry
    if inputPos then
        rx = inputPos.X - absPos.X
        ry = inputPos.Y - absPos.Y
    else
        rx = absSize.X * 0.5
        ry = absSize.Y * 0.5
    end

    local wave = Services.Create("Frame", {
        Name = "_AkyrisRipple",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(rx, ry),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = color or Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = transparency or 0.80,
        BorderSizePixel = 0,
        ZIndex = (parent.ZIndex or 1) + 4,
        Parent = parent,
    }, {
        Services.Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
    })

    local tween = Animation.Tween(wave, {
        Size = UDim2.fromOffset(maxDim, maxDim),
        BackgroundTransparency = 1,
    }, 0.52, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

    if tween then
        tween.Completed:Once(function()
            wave:Destroy()
        end)
    else
        task.delay(0.55, function()
            wave:Destroy()
        end)
    end
end

-- Subtle horizontal shake animation (used on invalid key / validation error)
function Animation.Shake(guiObject, amplitude, duration)
    if not guiObject then
        return
    end
    amplitude = amplitude or 8
    duration = duration or 0.36
    local orig = guiObject.Position
    task.spawn(function()
        local elapsed = 0
        local conn
        local event = RunService and (RunService.RenderStepped or RunService.Heartbeat)
        if not event then
            return
        end
        conn = event:Connect(function(dt)
            elapsed += dt
            if elapsed >= duration then
                guiObject.Position = orig
                conn:Disconnect()
                return
            end
            local progress = elapsed / duration
            local decay = 1 - progress
            local offsetX = math.sin(progress * math.pi * 6) * amplitude * decay
            guiObject.Position = UDim2.new(orig.X.Scale, orig.X.Offset + offsetX, orig.Y.Scale, orig.Y.Offset)
        end)
    end)
end

-- Pulse highlight ring (used when jumping to an element from Command Palette)
function Animation.PulseHighlight(guiObject, accentColor)
    if not guiObject then
        return
    end
    local stroke = Services.Create("UIStroke", {
        Color = accentColor or Color3.fromRGB(139, 92, 246),
        Thickness = 2,
        Transparency = 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = guiObject,
    })
    local tw = Animation.Tween(stroke, {
        Thickness = 3.5,
        Transparency = 0.1,
    }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    task.delay(0.32, function()
        if stroke and stroke.Parent then
            local tw2 = Animation.Tween(stroke, {
                Thickness = 1,
                Transparency = 1,
            }, 0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
            if tw2 then
                tw2.Completed:Once(function()
                    stroke:Destroy()
                end)
            else
                stroke:Destroy()
            end
        end
    end)
    return tw
end

function Animation.StopAll()
    for spring in pairs(activeSprings) do
        spring._destroyed = true
        activeSprings[spring] = nil
    end
    springCount = 0
    if springConn then
        springConn:Disconnect()
        springConn = nil
    end
end

return Animation
