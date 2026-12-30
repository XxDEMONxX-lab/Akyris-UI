--[[
    Akyris UI — Basic Components
    Provides Section (collapsible glass card), Label, Divider, Paragraph (with
    optional Copy button & badge), Button (ripple + Primary/Secondary/Danger +
    HoldToConfirm), and Toggle (spring pill switch + optional inline badge).
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")

local Basic = {}

-- Helper to wrap every element with Flag / Visibility / Search Index metadata
local function registerElement(ctx, meta)
    table.insert(ctx.SearchIndex, {
        Name = meta.Name or "",
        Description = meta.Description or "",
        Tab = ctx.Tab,
        Frame = meta.Frame,
        Section = ctx.SectionName or "",
    })
    if meta.Flag and meta.Flag ~= "" then
        if ctx.Elements then
            ctx.Elements[meta.Flag] = meta.API
        end
        if ctx.Flags and meta.Value ~= nil then
            ctx.Flags[meta.Flag] = meta.Value
        end
    end
end

-- Helper for subtle glass card hover border/background response
local function attachHover(frame, themeMgr, baseToken, hoverToken, stroke)
    local hovered = false
    frame.MouseEnter:Connect(function()
        hovered = true
        local t = themeMgr.Current
        if hoverToken then
            Animation.Tween(frame, { BackgroundColor3 = t[hoverToken] }, "Fast")
        end
        if stroke then
            Animation.Tween(stroke, { Transparency = t.BorderStrongTransparency }, "Fast")
        end
    end)
    frame.MouseLeave:Connect(function()
        hovered = false
        local t = themeMgr.Current
        if baseToken then
            Animation.Tween(frame, { BackgroundColor3 = t[baseToken] }, "Fast")
        end
        if stroke then
            Animation.Tween(stroke, { Transparency = t.BorderTransparency }, "Fast")
        end
    end)
    return function()
        return hovered
    end
end

function Basic.AddLabel(container, ctx, options)
    if type(options) == "string" then
        options = { Text = options }
    end
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current

    local row = Services.Create("Frame", {
        Name = "Label",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Padding(2, 4, 2, 4),
        Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    if options.Icon then
        local iconHolder = Services.Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(16, 16),
            LayoutOrder = 1,
            Parent = row,
        })
        local ico = Icons.Render(iconHolder, options.Icon, options.Color or t.Accent, 13, 3)
        if ico and not options.Color then
            if ico:IsA("TextLabel") then
                themeMgr:Bind(ico, "TextColor3", "Accent")
            elseif ico:IsA("ImageLabel") then
                themeMgr:Bind(ico, "ImageColor3", "Accent")
            end
        end
    end

    local lbl = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, options.Icon and -24 or 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = options.Bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        Text = tostring(options.Text or ""),
        TextSize = options.Size or 12,
        TextColor3 = options.Color or t.TextMuted,
        TextXAlignment = options.Align or Enum.TextXAlignment.Left,
        TextWrapped = true,
        RichText = true,
        LayoutOrder = 2,
        Parent = row,
    })

    if not options.Color then
        themeMgr:Bind(lbl, "TextColor3", options.Bold and "Text" or "TextMuted")
    end

    local api = {
        Instance = row,
        Set = function(_, newText, newColor)
            lbl.Text = tostring(newText or "")
            if newColor then
                lbl.TextColor3 = newColor
            end
        end,
        SetVisible = function(_, visible)
            row.Visible = visible ~= false
        end,
    }
    return api
end

function Basic.AddDivider(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current

    local wrap = Services.Create("Frame", {
        Name = "Divider",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, options.Text and 18 or 10),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    })

    if options.Text and options.Text ~= "" then
        Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center).Parent = wrap
        local left = Services.Create("Frame", {
            BackgroundColor3 = t.Border,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            Size = UDim2.new(0.28, 0, 0, 1),
            LayoutOrder = 1,
            Parent = wrap,
        })
        themeMgr:Bind(left, "BackgroundColor3", "Border")
        local txt = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            Font = Enum.Font.GothamSemibold,
            Text = string.upper(tostring(options.Text)),
            TextSize = 10,
            TextColor3 = t.TextDim,
            LayoutOrder = 2,
            Parent = wrap,
        })
        themeMgr:Bind(txt, "TextColor3", "TextDim")
        local right = Services.Create("Frame", {
            BackgroundColor3 = t.Border,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            Size = UDim2.new(0.28, 0, 0, 1),
            LayoutOrder = 3,
            Parent = wrap,
        })
        themeMgr:Bind(right, "BackgroundColor3", "Border")
    else
        local line = Services.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundColor3 = t.Border,
            BackgroundTransparency = 0.90,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            Parent = wrap,
        })
        themeMgr:Bind(line, "BackgroundColor3", "Border")
    end

    return {
        Instance = wrap,
        SetVisible = function(_, v)
            wrap.Visible = v ~= false
        end,
    }
end

function Basic.AddParagraph(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current

    local card = Services.Create("Frame", {
        Name = "Paragraph",
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
        Services.Padding(11, 12, 11, 12),
        Services.ListLayout(5, Enum.FillDirection.Vertical),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")
    local stroke = Services.Stroke(t.Border, 1, t.BorderTransparency)
    stroke.Parent = card
    themeMgr:Bind(stroke, "Color", "Border")

    local headerRow = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        LayoutOrder = 1,
        Parent = card,
    })

    local title = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, options.CopyText and -56 or -6, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = tostring(options.Title or "Info"),
        TextSize = 13,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = headerRow,
    })
    themeMgr:Bind(title, "TextColor3", "Text")

    if options.Badge then
        local badge = Services.Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = t.Accent,
            BackgroundTransparency = 0.82,
            Font = Enum.Font.GothamBold,
            Text = tostring(options.Badge),
            TextSize = 10,
            TextColor3 = t.Accent,
            Parent = headerRow,
        }, {
            Services.Corner(5),
            Services.Padding(0, 6, 0, 6),
        })
        themeMgr:Bind(badge, "BackgroundColor3", "Accent")
        themeMgr:Bind(badge, "TextColor3", "Accent")
    elseif options.CopyText then
        local copyBtn = Services.Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(48, 20),
            BackgroundColor3 = t.SurfaceHover,
            Font = Enum.Font.GothamSemibold,
            Text = "Copy",
            TextSize = 10,
            TextColor3 = t.TextMuted,
            AutoButtonColor = false,
            Parent = headerRow,
        }, {
            Services.Corner(6),
        })
        themeMgr:Bind(copyBtn, "BackgroundColor3", "SurfaceHover")
        themeMgr:Bind(copyBtn, "TextColor3", "TextMuted")
        copyBtn.MouseButton1Click:Connect(function()
            local ok = Services.CopyToClipboard(options.CopyText)
            copyBtn.Text = ok and "Copied" or "Done"
            if ctx.Notify then
                ctx.Notify:Push({
                    Title = "Copied",
                    Content = tostring(options.Title or "Text") .. " copied to clipboard.",
                    Type = "success",
                    Duration = 2.4,
                })
            end
            task.delay(1.4, function()
                if copyBtn and copyBtn.Parent then
                    copyBtn.Text = "Copy"
                end
            end)
        end)
    end

    local body = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.Gotham,
        Text = tostring(options.Content or options.Description or ""),
        TextSize = 12,
        TextColor3 = t.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        RichText = true,
        LayoutOrder = 2,
        Parent = card,
    })
    themeMgr:Bind(body, "TextColor3", "TextMuted")

    local api = {
        Instance = card,
        Set = function(_, newOpts)
            if type(newOpts) == "string" then
                body.Text = newOpts
            elseif type(newOpts) == "table" then
                if newOpts.Title ~= nil then
                    title.Text = tostring(newOpts.Title)
                end
                if newOpts.Content ~= nil then
                    body.Text = tostring(newOpts.Content)
                end
            end
        end,
        SetVisible = function(_, v)
            card.Visible = v ~= false
        end,
    }

    registerElement(ctx, {
        Name = options.Title or "Paragraph",
        Description = options.Content or "",
        Frame = card,
        API = api,
    })
    return api
end

function Basic.AddButton(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local style = string.lower(tostring(options.Style or "default")) -- default | primary | danger | success
    local hasDesc = options.Description and options.Description ~= ""
    local holdDuration = tonumber(options.HoldDuration) or 0
    local locked = options.Locked == true

    local bgToken = "SurfaceElevated"
    local bgHoverToken = "SurfaceHover"
    local txtColor = t.Text
    if style == "primary" or style == "accent" then
        bgToken = "Accent"
        bgHoverToken = "AccentHover"
        txtColor = Color3.fromRGB(255, 255, 255)
    elseif style == "danger" or style == "error" then
        bgToken = "Danger"
        bgHoverToken = "Danger"
        txtColor = Color3.fromRGB(255, 255, 255)
    elseif style == "success" then
        bgToken = "Success"
        bgHoverToken = "Success"
        txtColor = Color3.fromRGB(255, 255, 255)
    end

    local btn = Services.Create("TextButton", {
        Name = "Button_" .. tostring(options.Name or "Btn"),
        BackgroundColor3 = t[bgToken],
        BackgroundTransparency = (style == "danger" or style == "success") and 0.14 or 0,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, hasDesc and 52 or 38),
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = true,
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
    })
    themeMgr:Bind(btn, "BackgroundColor3", bgToken)

    local stroke = Services.Stroke(
        style == "default" and t.Border or Color3.fromRGB(255, 255, 255),
        1,
        style == "default" and t.BorderTransparency or 0.78
    )
    stroke.Parent = btn
    if style == "default" then
        themeMgr:Bind(stroke, "Color", "Border")
    end

    -- Hold-to-confirm progress fill
    local holdFill = nil
    if holdDuration > 0 then
        holdFill = Services.Create("Frame", {
            Name = "HoldFill",
            BackgroundColor3 = style == "default" and t.Accent or Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.72,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(0, 1),
            ZIndex = 2,
            Parent = btn,
        })
    end

    local content = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 3,
        Parent = btn,
    }, {
        Services.Padding(0, 12, 0, 12),
    })

    local leftOffset = 0
    if options.Icon then
        local iconBox = Services.Create("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 4,
            Parent = content,
        })
        local ico = Icons.Render(iconBox, options.Icon, style == "default" and t.Accent or txtColor, 14, 4)
        if ico and style == "default" then
            if ico:IsA("TextLabel") then
                themeMgr:Bind(ico, "TextColor3", "Accent")
            elseif ico:IsA("ImageLabel") then
                themeMgr:Bind(ico, "ImageColor3", "Accent")
            end
        end
        leftOffset = 26
    end

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, leftOffset, 0, hasDesc and 9 or 0),
        Size = UDim2.new(1, -leftOffset - 26, 0, hasDesc and 17 or 38),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Button"),
        TextSize = 13,
        TextColor3 = txtColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = content,
    })
    if style == "default" then
        themeMgr:Bind(titleLabel, "TextColor3", "Text")
    end

    local descLabel = nil
    if hasDesc then
        descLabel = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, leftOffset, 0, 27),
            Size = UDim2.new(1, -leftOffset - 26, 0, 15),
            Font = Enum.Font.Gotham,
            Text = tostring(options.Description),
            TextSize = 11,
            TextColor3 = style == "default" and t.TextDim or Color3.fromRGB(240, 240, 250),
            TextTransparency = style == "default" and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
            Parent = content,
        })
        if style == "default" then
            themeMgr:Bind(descLabel, "TextColor3", "TextDim")
        end
    end

    -- Right subtle action chevron
    local rightBox = Services.Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        ZIndex = 4,
        Parent = content,
    })
    local _, chevArms = Icons.BuildChevron(rightBox, style == "default" and t.TextDim or Color3.fromRGB(255, 255, 255), 11, "right")
    if style == "default" then
        for _, arm in ipairs(chevArms) do
            themeMgr:Bind(arm, "BackgroundColor3", "TextDim")
        end
    end

    -- Hover / press scale feel
    local btnScale = Services.Create("UIScale", { Scale = 1, Parent = btn })
    attachHover(btn, themeMgr, bgToken, bgHoverToken, style == "default" and stroke or nil)

    local holding = false
    local holdToken = 0

    local function fireCallback(inputPos)
        if locked then
            return
        end
        Animation.Ripple(btn, inputPos, style == "default" and themeMgr.Current.Accent or Color3.fromRGB(255, 255, 255), 0.78)
        Animation.Tween(btnScale, { Scale = 0.98 }, 0.07)
        task.delay(0.08, function()
            if btnScale and btnScale.Parent then
                Animation.Tween(btnScale, { Scale = 1 }, 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end
        end)
        Services.SpawnCallback(options.Callback, ctx.OnError)
    end

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if locked then
                return
            end
            if holdDuration > 0 and holdFill then
                holding = true
                holdToken += 1
                local myToken = holdToken
                Animation.Tween(holdFill, { Size = UDim2.fromScale(1, 1) }, holdDuration, Enum.EasingStyle.Linear)
                task.delay(holdDuration, function()
                    if holding and holdToken == myToken then
                        holding = false
                        holdFill.Size = UDim2.fromScale(0, 1)
                        fireCallback(input.Position)
                    end
                end)
            end
        end
    end)

    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if holdDuration > 0 and holdFill and holding then
                holding = false
                holdToken += 1
                Animation.Tween(holdFill, { Size = UDim2.fromScale(0, 1) }, 0.18)
            end
        end
    end)

    btn.MouseButton1Click:Connect(function()
        if holdDuration <= 0 then
            fireCallback(nil)
        end
    end)

    local api = {
        Instance = btn,
        SetText = function(_, txt)
            titleLabel.Text = tostring(txt or "")
        end,
        SetDescription = function(_, txt)
            if descLabel then
                descLabel.Text = tostring(txt or "")
            end
        end,
        SetLocked = function(_, state)
            locked = state == true
            btn.BackgroundTransparency = locked and 0.55 or 0
        end,
        SetVisible = function(_, v)
            btn.Visible = v ~= false
        end,
        Trigger = function()
            fireCallback(nil)
        end,
    }

    registerElement(ctx, {
        Name = options.Name or "Button",
        Description = options.Description or "",
        Frame = btn,
        Flag = options.Flag,
        API = api,
    })
    return api
end

function Basic.AddToggle(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local value = options.Default == true
    local locked = options.Locked == true
    local hasDesc = options.Description and options.Description ~= ""

    local card = Services.Create("TextButton", {
        Name = "Toggle_" .. tostring(options.Name or "Toggle"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, hasDesc and 54 or 40),
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = true,
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")

    local stroke = Services.Stroke(t.Border, 1, t.BorderTransparency)
    stroke.Parent = card
    themeMgr:Bind(stroke, "Color", "Border")

    local content = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 3,
        Parent = card,
    }, {
        Services.Padding(0, 12, 0, 12),
    })

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, hasDesc and 9 or 0),
        Size = UDim2.new(1, -56, 0, hasDesc and 17 or 40),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Toggle"),
        TextSize = 13,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = content,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    if hasDesc then
        local descLabel = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 28),
            Size = UDim2.new(1, -56, 0, 15),
            Font = Enum.Font.Gotham,
            Text = tostring(options.Description),
            TextSize = 11,
            TextColor3 = t.TextDim,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
            Parent = content,
        })
        themeMgr:Bind(descLabel, "TextColor3", "TextDim")
    end

    -- Soft glow halo behind switch when ON
    local glow = Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 3, 0.5, 0),
        Size = UDim2.fromOffset(48, 28),
        BackgroundColor3 = t.Accent,
        BackgroundTransparency = value and 0.80 or 1,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = content,
    }, {
        Services.Corner(99),
    })

    -- Pill switch track
    local track = Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(42, 22),
        BackgroundColor3 = value and t.Accent or t.Input,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = content,
    }, {
        Services.Corner(99),
    })
    local trackStroke = Services.Stroke(value and t.Accent or t.Border, 1, value and 0.45 or 0.85)
    trackStroke.Parent = track

    -- Spring-animated circular knob
    local knob = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, value and 22 or 3, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = value and Color3.fromRGB(255, 255, 255) or t.TextMuted,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = track,
    }, {
        Services.Corner(99),
    })

    local knobSpring = Animation.Spring.new(value and 22 or 3, 380, 26, function(x)
        knob.Position = UDim2.new(0, math.floor(x + 0.5), 0.5, 0)
    end)
    ctx.Maid:Give(knobSpring)

    local function renderState(animated)
        local cur = themeMgr.Current
        local targetX = value and 22 or 3
        local targetTrack = value and cur.Accent or cur.Input
        local targetKnob = value and Color3.fromRGB(255, 255, 255) or cur.TextMuted
        local targetStroke = value and cur.Accent or cur.Border
        local targetStrokeTrans = value and 0.4 or 0.85
        local targetGlowTrans = value and 0.80 or 1

        glow.BackgroundColor3 = cur.Accent

        if animated then
            knobSpring:SetTarget(targetX)
            Animation.Tween(track, { BackgroundColor3 = targetTrack }, 0.22)
            Animation.Tween(knob, { BackgroundColor3 = targetKnob }, 0.20)
            Animation.Tween(trackStroke, { Color = targetStroke, Transparency = targetStrokeTrans }, 0.20)
            Animation.Tween(glow, { BackgroundTransparency = targetGlowTrans }, 0.24)
            -- Subtle squash-and-stretch impulse
            Animation.Tween(knob, { Size = UDim2.fromOffset(20, 14) }, 0.08)
            task.delay(0.09, function()
                if knob and knob.Parent then
                    Animation.Tween(knob, { Size = UDim2.fromOffset(16, 16) }, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                end
            end)
        else
            knobSpring:Snap(targetX)
            track.BackgroundColor3 = targetTrack
            knob.BackgroundColor3 = targetKnob
            trackStroke.Color = targetStroke
            trackStroke.Transparency = targetStrokeTrans
            glow.BackgroundTransparency = targetGlowTrans
        end
    end

    themeMgr:Listen(function()
        renderState(false)
    end)

    attachHover(card, themeMgr, "SurfaceElevated", "SurfaceHover", stroke)

    local function setValue(newVal, silent, animated)
        local b = newVal == true
        value = b
        renderState(animated ~= false)
        if ctx.Flags and options.Flag then
            ctx.Flags[options.Flag] = value
        end
        if not silent then
            Services.SpawnCallback(options.Callback, ctx.OnError, value)
        end
    end

    card.MouseButton1Click:Connect(function()
        if locked then
            return
        end
        Animation.Ripple(card, nil, themeMgr.Current.Accent, 0.84)
        setValue(not value, false, true)
    end)

    local api = {
        Instance = card,
        Value = value,
        Get = function()
            return value
        end,
        Set = function(_, newVal, silent)
            setValue(newVal, silent, true)
        end,
        Toggle = function(_, silent)
            setValue(not value, silent, true)
        end,
        SetLocked = function(_, state)
            locked = state == true
            card.BackgroundTransparency = locked and 0.5 or 0
        end,
        SetVisible = function(_, v)
            card.Visible = v ~= false
        end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "Toggle",
            Get = function() return value end,
            Set = function(v, silent) setValue(v, silent, false) end,
        })
    end

    registerElement(ctx, {
        Name = options.Name or "Toggle",
        Description = options.Description or "",
        Frame = card,
        Flag = options.Flag,
        Value = value,
        API = api,
    })

    if value and options.FireDefault then
        Services.SpawnCallback(options.Callback, ctx.OnError, value)
    end

    return api
end

return Basic
