--[[
    Akyris UI — Toast Notification Engine
    Spring-animated glassmorphic notifications with severity accents, progress
    bars, click-to-dismiss, optional action button, and max-stack pruning.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")

local Notify = {}

local TYPE_META = {
    info = { Token = "Info", Icon = "info", Label = "INFO" },
    success = { Token = "Success", Icon = "check", Label = "SUCCESS" },
    warning = { Token = "Warning", Icon = "warning", Label = "WARNING" },
    warn = { Token = "Warning", Icon = "warning", Label = "WARNING" },
    error = { Token = "Danger", Icon = "error", Label = "ERROR" },
    danger = { Token = "Danger", Icon = "error", Label = "ERROR" },
}

function Notify.CreateManager(screenGui, themeManager, maid)
    local mgr = {
        _active = {},
        _maxStack = 5,
    }

    local container = Services.Create("Frame", {
        Name = "AkyrisNotifications",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, -20),
        Size = UDim2.new(0, 324, 1, -40),
        ZIndex = 900,
        Parent = screenGui,
    }, {
        Services.Create("UIListLayout", {
            Padding = UDim.new(0, 10),
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })

    if maid then
        maid:Give(container)
    end

    local counter = 0

    function mgr:Push(options)
        if type(options) == "string" then
            options = { Content = options }
        end
        options = options or {}

        local title = options.Title or "Akyris Hub"
        local content = options.Content or options.Description or options.Message or ""
        local duration = tonumber(options.Duration) or 4.2
        local nType = string.lower(tostring(options.Type or "info"))
        local meta = TYPE_META[nType] or TYPE_META.info
        local theme = themeManager.Current
        local accentColor = options.Color or theme[meta.Token] or theme.Accent

        counter += 1

        -- Prune oldest notification if stack limit exceeded
        if #self._active >= self._maxStack then
            local oldest = self._active[1]
            if oldest and oldest.Dismiss then
                oldest.Dismiss()
            end
        end

        local slot = Services.Create("Frame", {
            Name = "ToastSlot_" .. counter,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = counter,
            ClipsDescendants = false,
            ZIndex = 901,
            Parent = container,
        })

        local hasAction = type(options.Action) == "table" and type(options.Action.Callback) == "function"

        local card = Services.Create("Frame", {
            Name = "Card",
            AnchorPoint = Vector2.new(0, 0),
            Position = UDim2.fromOffset(360, 0), -- starts offscreen right for spring slide-in
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.SurfaceElevated,
            BackgroundTransparency = 0.06,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 902,
            Parent = slot,
        }, {
            Services.Corner(12),
        })

        local stroke = Services.Stroke(theme.Border, 1, 0.84)
        stroke.Parent = card

        -- Soft top glass sheen gradient
        Services.Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 220, 235)),
            }),
            Rotation = 90,
            Parent = card,
        })

        -- Colored left accent bar
        Services.Create("Frame", {
            Name = "AccentBar",
            BackgroundColor3 = accentColor,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 3, 1, -18),
            Position = UDim2.fromOffset(0, 9),
            ZIndex = 904,
            Parent = card,
        }, {
            Services.Corner(4),
        })

        -- Main content area
        local body = Services.Create("Frame", {
            Name = "Body",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 903,
            Parent = card,
        }, {
            Services.Padding(12, 12, 14, 14),
            Services.ListLayout(10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top),
        })

        -- Icon badge
        local iconBox = Services.Create("Frame", {
            Name = "IconBox",
            BackgroundColor3 = accentColor,
            BackgroundTransparency = 0.84,
            Size = UDim2.fromOffset(30, 30),
            LayoutOrder = 1,
            ZIndex = 904,
            Parent = body,
        }, {
            Services.Corner(8),
        })
        Services.Stroke(accentColor, 1, 0.65).Parent = iconBox
        Icons.Render(iconBox, options.Icon or meta.Icon, accentColor, 14, 905)

        -- Text column
        local textCol = Services.Create("Frame", {
            Name = "TextCol",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -66, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 2,
            ZIndex = 904,
            Parent = body,
        }, {
            Services.ListLayout(3, Enum.FillDirection.Vertical),
        })

        Services.Create("TextLabel", {
            Name = "Title",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 16),
            Font = Enum.Font.GothamBold,
            Text = tostring(title),
            TextSize = 13,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = 1,
            ZIndex = 904,
            Parent = textCol,
        })

        if content ~= "" then
            Services.Create("TextLabel", {
                Name = "Content",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Font = Enum.Font.Gotham,
                Text = tostring(content),
                TextSize = 12,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                RichText = true,
                LayoutOrder = 2,
                ZIndex = 904,
                Parent = textCol,
            })
        end

        local dismissed = false
        local record = {}

        local function dismiss()
            if dismissed then
                return
            end
            dismissed = true
            for i, item in ipairs(self._active) do
                if item == record then
                    table.remove(self._active, i)
                    break
                end
            end
            Animation.Tween(card, {
                Position = UDim2.fromOffset(370, 0),
                BackgroundTransparency = 1,
            }, 0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            Animation.Tween(stroke, { Transparency = 1 }, 0.2)
            task.delay(0.26, function()
                if slot and slot.Parent then
                    slot:Destroy()
                end
            end)
        end

        record.Dismiss = dismiss
        table.insert(self._active, record)

        if hasAction then
            local actionBtn = Services.Create("TextButton", {
                Name = "ActionBtn",
                BackgroundColor3 = accentColor,
                BackgroundTransparency = 0.82,
                Size = UDim2.fromOffset(0, 24),
                AutomaticSize = Enum.AutomaticSize.X,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(options.Action.Text or "Action"),
                TextSize = 11,
                TextColor3 = accentColor,
                AutoButtonColor = false,
                LayoutOrder = 3,
                ZIndex = 905,
                Parent = textCol,
            }, {
                Services.Corner(6),
                Services.Padding(0, 10, 0, 10),
            })
            Services.Stroke(accentColor, 1, 0.55).Parent = actionBtn
            actionBtn.MouseButton1Click:Connect(function()
                Services.SpawnCallback(options.Action.Callback)
                dismiss()
            end)
        end

        -- Close button
        local closeBtn = Services.Create("TextButton", {
            Name = "CloseBtn",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(22, 22),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = 3,
            ZIndex = 905,
            Parent = body,
        })
        Icons.BuildClose(closeBtn, theme.TextDim, 10)
        closeBtn.MouseButton1Click:Connect(dismiss)

        -- Bottom countdown progress bar
        local progressTrack = Services.Create("Frame", {
            Name = "ProgressTrack",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = theme.Border,
            BackgroundTransparency = 0.92,
            BorderSizePixel = 0,
            ZIndex = 904,
            Parent = card,
        })
        local progressFill = Services.Create("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = accentColor,
            BorderSizePixel = 0,
            ZIndex = 905,
            Parent = progressTrack,
        })

        -- Spring slide-in
        local slideSpring = Animation.Spring.new(360, 280, 26, function(x)
            if card and card.Parent and not dismissed then
                card.Position = UDim2.fromOffset(math.floor(x + 0.5), 0)
            end
        end)
        slideSpring:SetTarget(0)

        -- Allow clicking card to dismiss smoothly
        local clickArea = Services.Create("TextButton", {
            Name = "DismissOverlay",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            ZIndex = 902,
            Parent = card,
        })
        clickArea.MouseButton1Click:Connect(dismiss)

        -- Start countdown
        if duration > 0 then
            Animation.Tween(progressFill, {
                Size = UDim2.fromScale(0, 1),
            }, duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
            task.delay(duration, dismiss)
        else
            progressTrack.Visible = false
        end

        return record
    end

    function mgr:ClearAll()
        local snapshot = table.clone(self._active)
        for _, item in ipairs(snapshot) do
            if item.Dismiss then
                item.Dismiss()
            end
        end
    end

    return mgr
end

return Notify
