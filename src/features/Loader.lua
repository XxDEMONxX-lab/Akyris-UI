--[[
    Akyris Hub UI — Animated Splash / Hub Loader (Private / Internal)
    v1.0 — Exclusively for Akyris Hub Roblox Lua scripts (not for public).
    Sleek pre-window glass loader with pulsing prism emblem, live step status,
    and smooth spring-animated progress bar before fading into the main hub.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")

local Loader = {}

function Loader.Show(screenGui, themeMgr, options)
    options = options or {}
    local theme = themeMgr.Current
    local title = tostring(options.Title or "Akyris Hub")
    local subtitle = tostring(options.Subtitle or "v1.0")
    local steps = options.Steps or {
        "Initializing Akyris Hub core...",
        "Detecting game environment...",
        "Loading saved configuration...",
        "Ready to launch.",
    }
    local stepDelay = tonumber(options.StepDelay) or 0.35

    local overlay = Services.Create("Frame", {
        Name = "AkyrisLoader",
        BackgroundColor3 = Color3.fromRGB(5, 6, 11),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 960,
        Parent = screenGui,
    })
    Animation.Tween(overlay, { BackgroundTransparency = 0.25 }, 0.28)

    local card = Services.Create("Frame", {
        Name = "LoaderCard",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(340, 176),
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 961,
        Parent = overlay,
    }, {
        Services.Corner(16),
    })

    local cardScale = Services.Create("UIScale", { Scale = 0.88, Parent = card })
    Services.Stroke(theme.Border, 1, 0.82).Parent = card

    -- Top gradient sheen
    Services.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 3),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 963,
        Parent = card,
    }, {
        Services.Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, theme.Accent),
                ColorSequenceKeypoint.new(0.5, theme.AccentSecondary),
                ColorSequenceKeypoint.new(1, theme.AccentTertiary or theme.AccentSecondary),
            }),
        }),
    })

    local logoBox = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 22),
        Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = theme.SurfaceElevated,
        ZIndex = 962,
        Parent = card,
    }, {
        Services.Corner(12),
    })
    Services.Stroke(theme.Accent, 1, 0.55).Parent = logoBox
    local logoHolder = Icons.BuildLogo(logoBox, theme.Accent, theme.AccentSecondary, 36, options.Logo, theme.AccentTertiary)

    Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 76),
        Size = UDim2.new(1, 0, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = title .. "  " .. subtitle,
        TextSize = 16,
        TextColor3 = theme.Text,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 962,
        Parent = card,
    })

    local statusLbl = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(18, 102),
        Size = UDim2.new(1, -36, 0, 18),
        Font = Enum.Font.Gotham,
        Text = steps[1] or "Loading...",
        TextSize = 11,
        TextColor3 = theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 962,
        Parent = card,
    })

    local track = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 134),
        Size = UDim2.new(1, -48, 0, 6),
        BackgroundColor3 = theme.Input,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 962,
        Parent = card,
    }, {
        Services.Corner(99),
    })

    local fill = Services.Create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 963,
        Parent = track,
    }, {
        Services.Corner(99),
        Services.Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, theme.Accent),
                ColorSequenceKeypoint.new(0.5, theme.AccentSecondary),
                ColorSequenceKeypoint.new(1, theme.AccentTertiary or theme.AccentSecondary),
            }),
        }),
    })

    local pctLbl = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 146),
        Size = UDim2.new(1, 0, 0, 14),
        Font = Enum.Font.GothamBold,
        Text = "0%",
        TextSize = 10,
        TextColor3 = theme.TextDim,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 962,
        Parent = card,
    })

    Animation.Tween(cardScale, { Scale = 1 }, 0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    -- Subtle emblem spin pulse
    local spinConn = nil
    if Services.RunService and Services.RunService.RenderStepped then
        local t = 0
        spinConn = Services.RunService.RenderStepped:Connect(function(dt)
            t += dt
            if logoHolder and logoHolder.Parent then
                logoHolder.Rotation = math.sin(t * 2.2) * 10
            end
        end)
    end

    local total = math.max(1, #steps)
    for i, item in ipairs(steps) do
        local labelText = type(item) == "table" and tostring(item.Text or "Loading...") or tostring(item)
        statusLbl.Text = labelText
        if type(item) == "table" and type(item.Callback) == "function" then
            pcall(item.Callback)
        end
        local pct = i / total
        Animation.Tween(fill, { Size = UDim2.fromScale(pct, 1) }, math.max(0.14, stepDelay * 0.85))
        pctLbl.Text = string.format("%d%%", math.floor(pct * 100 + 0.5))
        task.wait(stepDelay)
    end

    if spinConn then
        spinConn:Disconnect()
    end

    Animation.Tween(cardScale, { Scale = 0.92 }, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    Animation.Tween(card, { BackgroundTransparency = 1 }, 0.22)
    Animation.Tween(overlay, { BackgroundTransparency = 1 }, 0.24)
    task.wait(0.24)
    if overlay and overlay.Parent then
        overlay:Destroy()
    end
end

return Loader
