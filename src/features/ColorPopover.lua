--[[
    Akyris Hub UI — Floating HSV+Alpha ColorPicker Popover (Private / Internal)
    v1.0 — Exclusively for Akyris Hub Roblox Lua scripts (not for public).
    Singleton floating popover anchored cleanly beside inline toggle swatches.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")

local ColorPopover = {}
local UIS = Services.UserInputService

local function isDown(inp)
    return inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch
end

local function isMove(inp)
    return inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch
end

function ColorPopover.CreateManager(screenGui, themeMgr, maid)
    local mgr = {}

    local card = Services.Create("Frame", {
        Name = "AkyrisColorPopover",
        Size = UDim2.fromOffset(220, 214),
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 940,
        Parent = screenGui,
    }, {
        Services.Corner(12),
        Services.Padding(10, 10, 10, 10),
    })
    themeMgr:Bind(card, "BackgroundColor3", "Surface")
    local stroke = Services.Stroke(themeMgr.Current.Accent, 1, 0.55)
    stroke.Parent = card
    themeMgr:Bind(stroke, "Color", "Accent")

    local h, s, v, alpha = 0.72, 0.62, 0.96, 1
    local currentCallback = nil
    local currentAnchor = nil
    local dragSV, dragHue, dragAlpha = false, false, false

    -- SV square
    local svSquare = Services.Create("TextButton", {
        Size = UDim2.new(1, -24, 0, 118),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 941,
        Parent = card,
    }, {
        Services.Corner(8),
    })

    Services.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 942,
        Parent = svSquare,
    }, {
        Services.Corner(8),
        Services.Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }),
    })

    Services.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 943,
        Parent = svSquare,
    }, {
        Services.Corner(8),
        Services.Create("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
        }),
    })

    local svCursor = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(s, 1 - v),
        Size = UDim2.fromOffset(11, 11),
        BackgroundColor3 = Color3.fromHSV(h, s, v),
        ZIndex = 944,
        Parent = svSquare,
    }, {
        Services.Corner(99),
    })
    Services.Stroke(Color3.fromRGB(255, 255, 255), 2, 0).Parent = svCursor

    -- Hue bar
    local hueBar = Services.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 16, 0, 118),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 941,
        Parent = card,
    }, {
        Services.Corner(7),
        Services.Create("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
            }),
        }),
    })
    local hueCursor = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, h, 0),
        Size = UDim2.new(1, 4, 0, 4),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 942,
        Parent = hueBar,
    }, { Services.Corner(3) })

    -- Alpha bar
    local alphaBar = Services.Create("TextButton", {
        Position = UDim2.fromOffset(0, 126),
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundColor3 = themeMgr.Current.Input,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 941,
        Parent = card,
    }, { Services.Corner(99) })
    local alphaFill = Services.Create("Frame", {
        Size = UDim2.fromScale(alpha, 1),
        BackgroundColor3 = Color3.fromHSV(h, s, v),
        BorderSizePixel = 0,
        ZIndex = 942,
        Parent = alphaBar,
    }, { Services.Corner(99) })
    local alphaThumb = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(alpha, 0.5),
        Size = UDim2.fromOffset(9, 12),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 943,
        Parent = alphaBar,
    }, { Services.Corner(3) })

    -- Hex box + close button
    local bottom = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 146),
        Size = UDim2.new(1, 0, 0, 26),
        ZIndex = 941,
        Parent = card,
    })
    local hexBox = Services.Create("TextBox", {
        Size = UDim2.new(1, -56, 1, 0),
        BackgroundColor3 = themeMgr.Current.Input,
        Font = Enum.Font.GothamBold,
        Text = "#8B5CF6",
        TextSize = 11,
        TextColor3 = themeMgr.Current.Text,
        ClearTextOnFocus = false,
        ZIndex = 942,
        Parent = bottom,
    }, { Services.Corner(6) })
    Services.Stroke(themeMgr.Current.Border, 1, 0.88).Parent = hexBox

    local doneBtn = Services.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.fromOffset(50, 26),
        BackgroundColor3 = themeMgr.Current.Accent,
        Font = Enum.Font.GothamBold,
        Text = "Done",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
        ZIndex = 942,
        Parent = bottom,
    }, { Services.Corner(6) })
    themeMgr:Bind(doneBtn, "BackgroundColor3", "Accent")

    -- Quick preset dots
    local presetRow = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 178),
        Size = UDim2.new(1, 0, 0, 16),
        ZIndex = 941,
        Parent = card,
    }, {
        Services.ListLayout(6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    local presets = {
        Color3.fromRGB(139, 92, 246),
        Color3.fromRGB(56, 189, 248),
        Color3.fromRGB(52, 211, 153),
        Color3.fromRGB(251, 191, 36),
        Color3.fromRGB(244, 63, 94),
        Color3.fromRGB(217, 70, 239),
        Color3.fromRGB(255, 255, 255),
    }

    local function syncVisuals(emit)
        local c = Color3.fromHSV(h, s, v)
        svSquare.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.fromScale(s, 1 - v)
        svCursor.BackgroundColor3 = c
        hueCursor.Position = UDim2.new(0.5, 0, h, 0)
        alphaFill.Size = UDim2.fromScale(alpha, 1)
        alphaFill.BackgroundColor3 = c
        alphaThumb.Position = UDim2.fromScale(alpha, 0.5)
        hexBox.Text = Services.ColorToHex(c)
        if emit and type(currentCallback) == "function" then
            pcall(currentCallback, c, alpha)
        end
    end

    for i, pCol in ipairs(presets) do
        local dot = Services.Create("TextButton", {
            BackgroundColor3 = pCol,
            Size = UDim2.fromOffset(15, 15),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = i,
            ZIndex = 942,
            Parent = presetRow,
        }, { Services.Corner(99) })
        Services.Stroke(Color3.fromRGB(255, 255, 255), 1, 0.65).Parent = dot
        dot.MouseButton1Click:Connect(function()
            h, s, v = pCol:ToHSV()
            syncVisuals(true)
        end)
    end

    local function updateSV(pos)
        local ap, as = svSquare.AbsolutePosition, svSquare.AbsoluteSize
        s = Services.Clamp((pos.X - ap.X) / math.max(1, as.X), 0, 1)
        v = 1 - Services.Clamp((pos.Y - ap.Y) / math.max(1, as.Y), 0, 1)
        syncVisuals(true)
    end
    local function updateHue(pos)
        local ap, as = hueBar.AbsolutePosition, hueBar.AbsoluteSize
        h = Services.Clamp((pos.Y - ap.Y) / math.max(1, as.Y), 0, 1)
        syncVisuals(true)
    end
    local function updateAlpha(pos)
        local ap, as = alphaBar.AbsolutePosition, alphaBar.AbsoluteSize
        alpha = Services.Clamp((pos.X - ap.X) / math.max(1, as.X), 0, 1)
        syncVisuals(true)
    end

    svSquare.InputBegan:Connect(function(i) if isDown(i) then dragSV = true updateSV(i.Position) end end)
    hueBar.InputBegan:Connect(function(i) if isDown(i) then dragHue = true updateHue(i.Position) end end)
    alphaBar.InputBegan:Connect(function(i) if isDown(i) then dragAlpha = true updateAlpha(i.Position) end end)

    if UIS then
        maid:Connect(UIS.InputChanged, function(i)
            if isMove(i) then
                if dragSV then updateSV(i.Position) end
                if dragHue then updateHue(i.Position) end
                if dragAlpha then updateAlpha(i.Position) end
            end
        end)
        maid:Connect(UIS.InputEnded, function(i)
            if isDown(i) then
                dragSV, dragHue, dragAlpha = false, false, false
            end
        end)
        maid:Connect(UIS.InputBegan, function(i)
            if card.Visible and isDown(i) then
                local p = i.Position
                local ap, as = card.AbsolutePosition, card.AbsoluteSize
                local insideCard = p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
                local insideAnchor = false
                if currentAnchor and currentAnchor.AbsolutePosition then
                    local aa, az = currentAnchor.AbsolutePosition, currentAnchor.AbsoluteSize
                    insideAnchor = p.X >= aa.X and p.X <= aa.X + az.X and p.Y >= aa.Y and p.Y <= aa.Y + az.Y
                end
                if not insideCard and not insideAnchor then
                    mgr:Close()
                end
            end
        end)
    end

    hexBox.FocusLost:Connect(function()
        local parsed = Services.HexToColor(hexBox.Text)
        if parsed then
            h, s, v = parsed:ToHSV()
            syncVisuals(true)
        else
            hexBox.Text = Services.ColorToHex(Color3.fromHSV(h, s, v))
        end
    end)

    doneBtn.MouseButton1Click:Connect(function()
        mgr:Close()
    end)

    function mgr:Open(anchor, initialColor, initialAlpha, onChanged)
        if card.Visible and currentAnchor == anchor then
            self:Close()
            return
        end
        currentAnchor = anchor
        currentCallback = onChanged
        if typeof(initialColor) == "Color3" then
            h, s, v = initialColor:ToHSV()
        end
        alpha = Services.Clamp(tonumber(initialAlpha) or 1, 0, 1)
        syncVisuals(false)

        local vp = Services.GetViewportSize()
        local ap = anchor and anchor.AbsolutePosition or Vector2.new(vp.X * 0.5, vp.Y * 0.5)
        local az = anchor and anchor.AbsoluteSize or Vector2.new(20, 20)
        local x = ap.X - 220 - 8
        if x < 12 then
            x = math.min(vp.X - 232, ap.X + az.X + 8)
        end
        local y = Services.Clamp(ap.Y - 12, 12, math.max(12, vp.Y - 226))
        card.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
        card.Visible = true
        card.BackgroundTransparency = 0.25
        Animation.Tween(card, { BackgroundTransparency = 0.03 }, 0.16)
    end

    function mgr:Close()
        card.Visible = false
        currentAnchor = nil
        currentCallback = nil
        dragSV, dragHue, dragAlpha = false, false, false
    end

    function mgr:IsOpen()
        return card.Visible
    end

    maid:Give(card)
    return mgr
end

return ColorPopover
