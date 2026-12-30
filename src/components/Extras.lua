--[[
    Akyris Hub UI — Extra Telemetry & Navigation Components (Private / Internal)
    Provides ProgressBar (spring gradient bar), StatCard (live KPI tile),
    and Segmented control (sliding pill selector).
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")
local Helpers = require("components/Helpers")

local Extras = {}

--------------------------------------------------------------------------------
-- PROGRESS BAR (Spring-animated gradient telemetry bar)
--------------------------------------------------------------------------------
function Extras.AddProgressBar(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local maxVal = math.max(0.0001, tonumber(options.Max) or 100)
    local value = Services.Clamp(tonumber(options.Value or options.Default) or 0, 0, maxVal)
    local suffix = tostring(options.Suffix or "")
    local showPercent = options.ShowPercent ~= false
    local customColor = options.Color

    local card = Services.Create("Frame", {
        Name = "ProgressBar_" .. tostring(options.Name or "Progress"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 48),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
        Services.Padding(9, 12, 10, 12),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")
    Services.Stroke(t.Border, 1, t.BorderTransparency).Parent = card

    local top = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Parent = card,
    })

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -90, 1, 0),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Progress"),
        TextSize = 12,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = top,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    local function formatReadout(v, m, override)
        if override ~= nil then
            return tostring(override)
        end
        if showPercent then
            return string.format("%d%%", math.floor((v / m) * 100 + 0.5))
        end
        return tostring(Services.Round(v, 1)) .. " / " .. tostring(Services.Round(m, 1)) .. suffix
    end

    local readout = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.fromOffset(88, 16),
        Font = Enum.Font.GothamBold,
        Text = formatReadout(value, maxVal, options.Text),
        TextSize = 11,
        TextColor3 = customColor or t.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = top,
    })
    if not customColor then
        themeMgr:Bind(readout, "TextColor3", "Accent")
    end

    local track = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 7),
        BackgroundColor3 = t.Input,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = card,
    }, {
        Services.Corner(99),
    })
    themeMgr:Bind(track, "BackgroundColor3", "Input")

    local initPct = Services.Clamp(value / maxVal, 0, 1)
    local fill = Services.Create("Frame", {
        Size = UDim2.fromScale(initPct, 1),
        BackgroundColor3 = customColor or t.Accent,
        BorderSizePixel = 0,
        Parent = track,
    }, {
        Services.Corner(99),
    })

    if not customColor then
        fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        local grad = Services.Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, t.Accent),
                ColorSequenceKeypoint.new(0.5, t.AccentSecondary),
                ColorSequenceKeypoint.new(1, t.AccentTertiary or t.AccentSecondary),
            }),
            Parent = fill,
        })
        themeMgr:Listen(function(cur)
            fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, cur.Accent),
                ColorSequenceKeypoint.new(0.5, cur.AccentSecondary),
                ColorSequenceKeypoint.new(1, cur.AccentTertiary or cur.AccentSecondary),
            })
        end)
    end

    local spring = Animation.Spring.new(initPct, 280, 26, function(p)
        fill.Size = UDim2.fromScale(Services.Clamp(p, 0, 1), 1)
    end)
    ctx.Maid:Give(spring)

    local api = {
        Instance = card,
        Get = function() return value, maxVal end,
        Set = function(_, newVal, newMax, customText)
            if newMax ~= nil then
                maxVal = math.max(0.0001, tonumber(newMax) or maxVal)
            end
            value = Services.Clamp(tonumber(newVal) or 0, 0, maxVal)
            readout.Text = formatReadout(value, maxVal, customText)
            spring:SetTarget(value / maxVal)
        end,
        SetColor = function(_, col)
            if typeof(col) == "Color3" then
                fill.BackgroundColor3 = col
                readout.TextColor3 = col
            end
        end,
        SetVisible = function(_, vis)
            card.Visible = vis ~= false
        end,
    }

    Helpers.RegisterElement(ctx, {
        Name = options.Name or "Progress Bar",
        Description = "Live progress indicator",
        Frame = card,
        Flag = options.Flag,
        Value = value,
        Tooltip = options.Tooltip,
        DependsOn = options.DependsOn,
        API = api,
    })
    return api
end

--------------------------------------------------------------------------------
-- STAT CARD (Live KPI Telemetry Card)
--------------------------------------------------------------------------------
function Extras.AddStatCard(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local accentCol = options.Color or t.Accent

    local card = Services.Create("Frame", {
        Name = "StatCard_" .. tostring(options.Name or "Stat"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 62),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
        Services.Padding(10, 12, 10, 12),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")
    Services.Stroke(t.Border, 1, t.BorderTransparency).Parent = card

    local leftOffset = 0
    if options.Icon then
        local iconBox = Services.Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(36, 36),
            BackgroundColor3 = accentCol,
            BackgroundTransparency = 0.85,
            Parent = card,
        }, {
            Services.Corner(9),
        })
        Services.Stroke(accentCol, 1, 0.65).Parent = iconBox
        local ico = Icons.Render(iconBox, options.Icon, accentCol, 16, 3)
        if not options.Color then
            themeMgr:Bind(iconBox, "BackgroundColor3", "Accent")
            if ico and ico:IsA("TextLabel") then
                themeMgr:Bind(ico, "TextColor3", "Accent")
            end
        end
        leftOffset = 48
    end

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(leftOffset, 2),
        Size = UDim2.new(1, -leftOffset - 64, 0, 14),
        Font = Enum.Font.GothamMedium,
        Text = tostring(options.Name or "Metric"),
        TextSize = 11,
        TextColor3 = t.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "TextDim")

    local valLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(leftOffset, 18),
        Size = UDim2.new(1, -leftOffset - 64, 0, 24),
        Font = Enum.Font.GothamBold,
        Text = tostring(options.Value or "0"),
        TextSize = 20,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    themeMgr:Bind(valLabel, "TextColor3", "Text")

    local deltaBadge = Services.Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = options.DeltaColor or t.Success,
        BackgroundTransparency = 0.84,
        Font = Enum.Font.GothamBold,
        Text = options.Delta and tostring(options.Delta) or "",
        TextSize = 10,
        TextColor3 = options.DeltaColor or t.Success,
        Visible = options.Delta ~= nil and options.Delta ~= "",
        Parent = card,
    }, {
        Services.Corner(6),
        Services.Padding(0, 7, 0, 7),
    })

    local api = {
        Instance = card,
        Set = function(_, newValue, newDelta, deltaColor)
            if newValue ~= nil then
                valLabel.Text = tostring(newValue)
            end
            if newDelta ~= nil then
                deltaBadge.Text = tostring(newDelta)
                deltaBadge.Visible = newDelta ~= ""
                if deltaColor then
                    deltaBadge.BackgroundColor3 = deltaColor
                    deltaBadge.TextColor3 = deltaColor
                end
            end
        end,
        SetTitle = function(_, txt)
            titleLabel.Text = tostring(txt or "")
        end,
        SetVisible = function(_, vis)
            card.Visible = vis ~= false
        end,
    }

    Helpers.RegisterElement(ctx, {
        Name = options.Name or "Stat Card",
        Description = "Live KPI readout",
        Frame = card,
        Flag = options.Flag,
        Value = options.Value,
        Tooltip = options.Tooltip,
        DependsOn = options.DependsOn,
        API = api,
    })
    return api
end

--------------------------------------------------------------------------------
-- SEGMENTED CONTROL (Animated sliding pill selector)
--------------------------------------------------------------------------------
function Extras.AddSegmented(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local items = table.clone(options.Options or { "Option A", "Option B" })
    if #items == 0 then
        items = { "Default" }
    end
    local count = #items
    local selectedIdx = 1
    if options.Default ~= nil then
        for i, item in ipairs(items) do
            if tostring(item) == tostring(options.Default) or i == options.Default then
                selectedIdx = i
                break
            end
        end
    end
    local value = tostring(items[selectedIdx])

    local hasTitle = options.Name and options.Name ~= ""
    local wrap = Services.Create("Frame", {
        Name = "Segmented_" .. tostring(options.Name or "Seg"),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, hasTitle and 56 or 34),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    })

    if hasTitle then
        local titleLbl = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Font = Enum.Font.GothamSemibold,
            Text = tostring(options.Name),
            TextSize = 12,
            TextColor3 = t.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = wrap,
        })
        themeMgr:Bind(titleLbl, "TextColor3", "Text")
    end

    local track = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = t.Input,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = wrap,
    }, {
        Services.Corner(9),
        Services.Padding(3, 3, 3, 3),
    })
    themeMgr:Bind(track, "BackgroundColor3", "Input")
    Services.Stroke(t.Border, 1, 0.90).Parent = track

    local pill = Services.Create("Frame", {
        Name = "ActivePill",
        Size = UDim2.new(1 / count, 0, 1, 0),
        Position = UDim2.fromScale((selectedIdx - 1) / count, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = track,
    }, {
        Services.Corner(7),
    })
    local segGrad = Services.Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Accent),
            ColorSequenceKeypoint.new(0.5, t.AccentSecondary),
            ColorSequenceKeypoint.new(1, t.AccentTertiary or t.AccentSecondary),
        }),
        Parent = pill,
    })
    themeMgr:Listen(function(cur)
        segGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, cur.Accent),
            ColorSequenceKeypoint.new(0.5, cur.AccentSecondary),
            ColorSequenceKeypoint.new(1, cur.AccentTertiary or cur.AccentSecondary),
        })
    end)

    local pillSpring = Animation.Spring.new((selectedIdx - 1) / count, 380, 28, function(xScale)
        pill.Position = UDim2.fromScale(xScale, 0)
    end)
    ctx.Maid:Give(pillSpring)

    local btns = {}
    local function updateVisuals(silent)
        local cur = themeMgr.Current
        for i, b in ipairs(btns) do
            Animation.Tween(b, {
                TextColor3 = (i == selectedIdx) and Color3.fromRGB(255, 255, 255) or cur.TextMuted,
            }, "Fast")
        end
        pillSpring:SetTarget((selectedIdx - 1) / count)
        value = tostring(items[selectedIdx])
        Helpers.EmitFlag(ctx, options.Flag, value)
        if not silent then
            Services.SpawnCallback(options.Callback, ctx.OnError, value, selectedIdx)
        end
    end

    for i, item in ipairs(items) do
        local btn = Services.Create("TextButton", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale((i - 1) / count, 0),
            Size = UDim2.new(1 / count, 0, 1, 0),
            Font = Enum.Font.GothamSemibold,
            Text = tostring(item),
            TextSize = 11,
            TextColor3 = (i == selectedIdx) and Color3.fromRGB(255, 255, 255) or t.TextMuted,
            AutoButtonColor = false,
            ZIndex = 3,
            Parent = track,
        })
        btn.MouseButton1Click:Connect(function()
            if selectedIdx ~= i then
                selectedIdx = i
                updateVisuals(false)
            end
        end)
        table.insert(btns, btn)
    end

    themeMgr:Listen(function(cur)
        for i, b in ipairs(btns) do
            b.TextColor3 = (i == selectedIdx) and Color3.fromRGB(255, 255, 255) or cur.TextMuted
        end
    end)

    local api = {
        Instance = wrap,
        Get = function() return value, selectedIdx end,
        Set = function(_, valOrIdx, silent)
            for i, item in ipairs(items) do
                if tostring(item) == tostring(valOrIdx) or i == valOrIdx then
                    selectedIdx = i
                    updateVisuals(silent)
                    return
                end
            end
        end,
        SetVisible = function(_, vis)
            wrap.Visible = vis ~= false
        end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "Segmented",
            Get = function() return value end,
            Set = function(v, silent) api:Set(v, silent) end,
        })
    end

    Helpers.RegisterElement(ctx, {
        Name = options.Name or "Segmented",
        Description = table.concat(items, " / "),
        Frame = wrap,
        Flag = options.Flag,
        Value = value,
        Tooltip = options.Tooltip,
        DependsOn = options.DependsOn,
        API = api,
    })
    return api
end

return Extras
