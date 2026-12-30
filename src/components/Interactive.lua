--[[
    Akyris Hub UI — Interactive Components (Private / Internal)
    Provides Slider (smooth scrub + floating tooltip + editable box), Dropdown
    (single & multi-select + live search + Refresh), Input, Keybind (wired to
    KeybindHUD), and HSV ColorPicker (with optional Alpha bar & preset swatches).
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")
local Helpers = require("components/Helpers")

local Interactive = {}
local UIS = Services.UserInputService

local function registerElement(ctx, meta)
    Helpers.RegisterElement(ctx, meta)
end

local function isPointerDown(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

--------------------------------------------------------------------------------
-- SLIDER
--------------------------------------------------------------------------------
function Interactive.AddSlider(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local minVal = tonumber(options.Min) or 0
    local maxVal = tonumber(options.Max) or 100
    if maxVal <= minVal then
        maxVal = minVal + 1
    end
    local increment = tonumber(options.Increment or options.Step) or 1
    local suffix = tostring(options.Suffix or "")
    local decimals = 0
    do
        local incStr = tostring(increment)
        local dot = incStr:find("%.")
        if dot then
            decimals = #incStr - dot
        end
    end

    local function snap(v)
        v = Services.Clamp(v, minVal, maxVal)
        local stepped = math.floor((v - minVal) / increment + 0.5) * increment + minVal
        return Services.Clamp(Services.Round(stepped, decimals), minVal, maxVal)
    end

    local value = snap(tonumber(options.Default) or minVal)

    local card = Services.Create("Frame", {
        Name = "Slider_" .. tostring(options.Name or "Slider"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 58),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
        Services.Padding(10, 12, 10, 12),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")
    local stroke = Services.Stroke(t.Border, 1, t.BorderTransparency)
    stroke.Parent = card
    themeMgr:Bind(stroke, "Color", "Border")

    local topRow = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        Parent = card,
    })

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -86, 1, 0),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Slider"),
        TextSize = 13,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = topRow,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    local valBox = Services.Create("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(72, 22),
        BackgroundColor3 = t.Input,
        Font = Enum.Font.GothamBold,
        Text = tostring(value) .. suffix,
        TextSize = 11,
        TextColor3 = t.Accent,
        ClearTextOnFocus = false,
        Parent = topRow,
    }, {
        Services.Corner(6),
    })
    themeMgr:Bind(valBox, "BackgroundColor3", "Input")
    themeMgr:Bind(valBox, "TextColor3", "Accent")
    local valStroke = Services.Stroke(t.Border, 1, 0.88)
    valStroke.Parent = valBox

    -- Interactive track area
    local hitArea = Services.Create("TextButton", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 2),
        Size = UDim2.new(1, 0, 0, 20),
        Text = "",
        AutoButtonColor = false,
        Parent = card,
    })

    local track = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = t.Input,
        BorderSizePixel = 0,
        Parent = hitArea,
    }, {
        Services.Corner(99),
    })
    themeMgr:Bind(track, "BackgroundColor3", "Input")

    local initialPct = (value - minVal) / (maxVal - minVal)
    local fill = Services.Create("Frame", {
        Size = UDim2.fromScale(initialPct, 1),
        BackgroundColor3 = t.Accent,
        BorderSizePixel = 0,
        Parent = track,
    }, {
        Services.Corner(99),
    })
    local fillGrad = Services.Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Accent),
            ColorSequenceKeypoint.new(0.5, t.AccentSecondary),
            ColorSequenceKeypoint.new(1, t.AccentTertiary or t.AccentSecondary),
        }),
        Parent = fill,
    })
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    themeMgr:Listen(function(cur)
        fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        fillGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, cur.Accent),
            ColorSequenceKeypoint.new(0.5, cur.AccentSecondary),
            ColorSequenceKeypoint.new(1, cur.AccentTertiary or cur.AccentSecondary),
        })
    end)

    local thumb = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(initialPct, 0.5),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = track,
    }, {
        Services.Corner(99),
    })
    local thumbStroke = Services.Stroke(t.Accent, 2, 0.15)
    thumbStroke.Parent = thumb
    themeMgr:Bind(thumbStroke, "Color", "Accent")

    -- Floating pill tooltip while scrubbing
    local tooltip = Services.Create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(initialPct, 0, 0, -10),
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = t.Accent,
        BackgroundTransparency = 1,
        TextTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = tostring(value) .. suffix,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        ZIndex = 20,
        Parent = track,
    }, {
        Services.Corner(6),
        Services.Padding(0, 7, 0, 7),
    })
    themeMgr:Bind(tooltip, "BackgroundColor3", "Accent")

    local pctSpring = Animation.Spring.new(initialPct, 420, 32, function(p)
        p = Services.Clamp(p, 0, 1)
        fill.Size = UDim2.fromScale(p, 1)
        thumb.Position = UDim2.fromScale(p, 0.5)
        tooltip.Position = UDim2.new(p, 0, 0, -10)
    end)
    ctx.Maid:Give(pctSpring)

    local function setValue(raw, silent, animated)
        local nv = snap(raw)
        local changed = nv ~= value
        value = nv
        local pct = (value - minVal) / (maxVal - minVal)
        valBox.Text = tostring(value) .. suffix
        tooltip.Text = tostring(value) .. suffix
        if animated ~= false then
            pctSpring:SetTarget(pct)
        else
            pctSpring:Snap(pct)
        end
        Helpers.EmitFlag(ctx, options.Flag, value)
        if not silent and changed then
            Services.SpawnCallback(options.Callback, ctx.OnError, value)
        end
    end

    local dragging = false
    local function updateFromX(posX)
        local absX = track.AbsolutePosition.X
        local absW = math.max(1, track.AbsoluteSize.X)
        local pct = Services.Clamp((posX - absX) / absW, 0, 1)
        setValue(minVal + pct * (maxVal - minVal), false, true)
    end

    hitArea.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            dragging = true
            Animation.Tween(thumb, { Size = UDim2.fromOffset(17, 17) }, "Fast")
            Animation.Tween(tooltip, { BackgroundTransparency = 0.05, TextTransparency = 0 }, "Fast")
            Animation.Tween(stroke, { Transparency = themeMgr.Current.BorderStrongTransparency }, "Fast")
            updateFromX(input.Position.X)
        end
    end)

    ctx.Maid:Connect(UIS.InputChanged, function(input)
        if dragging and isPointerMove(input) then
            updateFromX(input.Position.X)
        end
    end)

    ctx.Maid:Connect(UIS.InputEnded, function(input)
        if dragging and isPointerDown(input) then
            dragging = false
            Animation.Tween(thumb, { Size = UDim2.fromOffset(14, 14) }, "Fast")
            Animation.Tween(tooltip, { BackgroundTransparency = 1, TextTransparency = 1 }, 0.22)
            Animation.Tween(stroke, { Transparency = themeMgr.Current.BorderTransparency }, "Fast")
        end
    end)

    valBox.Focused:Connect(function()
        Animation.Tween(valStroke, { Color = themeMgr.Current.Accent, Transparency = 0.2 }, "Fast")
        valBox.Text = tostring(value)
    end)

    valBox.FocusLost:Connect(function()
        Animation.Tween(valStroke, { Color = themeMgr.Current.Border, Transparency = 0.88 }, "Fast")
        local parsed = tonumber((valBox.Text:gsub("[^%d%.%-]", "")))
        if parsed then
            setValue(parsed, false, true)
        else
            valBox.Text = tostring(value) .. suffix
        end
    end)

    local api = {
        Instance = card,
        Get = function() return value end,
        Set = function(_, v, silent) setValue(tonumber(v) or minVal, silent, true) end,
        SetMinMax = function(_, nMin, nMax)
            minVal = tonumber(nMin) or minVal
            maxVal = tonumber(nMax) or maxVal
            setValue(value, true, true)
        end,
        SetVisible = function(_, v) card.Visible = v ~= false end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "Slider",
            Get = function() return value end,
            Set = function(v, silent) setValue(tonumber(v) or minVal, silent, false) end,
        })
    end

    registerElement(ctx, {
        Name = options.Name or "Slider",
        Description = options.Description or (tostring(minVal) .. " - " .. tostring(maxVal)),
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
-- DROPDOWN (Single & Multi-Select + Live Search)
--------------------------------------------------------------------------------
function Interactive.AddDropdown(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local items = table.clone(options.Options or options.Items or {})
    local multi = options.Multi == true
    local searchable = options.Searchable ~= false and #items > 5
    local expanded = false

    local selected = {}
    if multi then
        if type(options.Default) == "table" then
            for _, v in ipairs(options.Default) do
                selected[tostring(v)] = true
            end
        end
    else
        if options.Default ~= nil then
            selected = tostring(options.Default)
        elseif #items > 0 and not options.AllowEmpty then
            selected = tostring(items[1])
        else
            selected = ""
        end
    end

    local function formatDisplay()
        if multi then
            local list = {}
            for _, item in ipairs(items) do
                if selected[tostring(item)] then
                    table.insert(list, tostring(item))
                end
            end
            if #list == 0 then
                return options.Placeholder or "None selected"
            elseif #list <= 2 then
                return table.concat(list, ", ")
            else
                return list[1] .. ", " .. list[2] .. " +" .. tostring(#list - 2)
            end
        else
            return selected ~= "" and selected or (options.Placeholder or "Select...")
        end
    end

    local card = Services.Create("Frame", {
        Name = "Dropdown_" .. tostring(options.Name or "Dropdown"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 44),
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

    local headerBtn = Services.Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 44),
        Text = "",
        AutoButtonColor = false,
        Parent = card,
    })

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(0.48, -12, 1, 0),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Dropdown"),
        TextSize = 13,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = headerBtn,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    local valueLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -34, 0.5, 0),
        Size = UDim2.new(0.50, -34, 0, 22),
        Font = Enum.Font.GothamMedium,
        Text = formatDisplay(),
        TextSize = 12,
        TextColor3 = t.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = headerBtn,
    })
    themeMgr:Bind(valueLabel, "TextColor3", "TextMuted")

    local chevBox = Services.Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        Parent = headerBtn,
    })
    local chevHolder, chevArms = Icons.BuildChevron(chevBox, t.TextDim, 11, "down")
    for _, arm in ipairs(chevArms) do
        themeMgr:Bind(arm, "BackgroundColor3", "TextDim")
    end

    local body = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 44),
        Size = UDim2.new(1, 0, 1, -44),
        Parent = card,
    }, {
        Services.Padding(0, 8, 8, 8),
    })

    local searchQuery = ""
    local searchBox = nil
    local listTop = 0

    if searchable then
        local sWrap = Services.Create("Frame", {
            BackgroundColor3 = t.Input,
            Size = UDim2.new(1, 0, 0, 28),
            Position = UDim2.fromOffset(0, 0),
            Parent = body,
        }, {
            Services.Corner(7),
            Services.Padding(0, 8, 0, 8),
        })
        themeMgr:Bind(sWrap, "BackgroundColor3", "Input")
        Services.Stroke(t.Border, 1, 0.90).Parent = sWrap
        searchBox = Services.Create("TextBox", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Font = Enum.Font.Gotham,
            PlaceholderText = "Search options...",
            PlaceholderColor3 = t.TextDim,
            Text = "",
            TextSize = 11,
            TextColor3 = t.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            Parent = sWrap,
        })
        themeMgr:Bind(searchBox, "TextColor3", "Text")
        listTop = 34
    end

    local scroll = Services.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, listTop),
        Size = UDim2.new(1, 0, 1, -listTop),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = t.Accent,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = body,
    }, {
        Services.ListLayout(4, Enum.FillDirection.Vertical),
    })
    themeMgr:Bind(scroll, "ScrollBarImageColor3", "Accent")

    local heightSpring = Animation.Spring.new(44, 340, 30, function(h)
        card.Size = UDim2.new(1, 0, 0, math.floor(h + 0.5))
    end)
    ctx.Maid:Give(heightSpring)

    local function computeExpandedHeight(visibleCount)
        local rowH = 30
        local gap = 4
        local listH = math.min(math.max(1, visibleCount) * (rowH + gap), 166)
        return 44 + listTop + listH + 8
    end

    local optionButtons = {}
    local function getVisibleCount()
        local c = 0
        for _, entry in ipairs(optionButtons) do
            if entry.btn.Visible then
                c += 1
            end
        end
        return c
    end

    local function updateSelectionVisuals()
        local cur = themeMgr.Current
        for _, entry in ipairs(optionButtons) do
            local isSel = multi and (selected[entry.label] == true) or (selected == entry.label)
            entry.check.Visible = isSel
            Animation.Tween(entry.btn, {
                BackgroundColor3 = isSel and cur.Accent or cur.Input,
                BackgroundTransparency = isSel and 0.80 or 0.25,
            }, "Fast")
            entry.txt.TextColor3 = isSel and cur.Text or cur.TextMuted
        end
        valueLabel.Text = formatDisplay()
    end

    local function emitSelection(silent)
        Helpers.EmitFlag(ctx, options.Flag, multi and table.clone(selected) or selected)
        if not silent then
            if multi then
                local arr = {}
                for _, item in ipairs(items) do
                    if selected[tostring(item)] then
                        table.insert(arr, item)
                    end
                end
                Services.SpawnCallback(options.Callback, ctx.OnError, arr, selected)
            else
                Services.SpawnCallback(options.Callback, ctx.OnError, selected)
            end
        end
    end

    local function rebuildOptions()
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
        table.clear(optionButtons)
        local cur = themeMgr.Current

        for idx, rawItem in ipairs(items) do
            local label = tostring(rawItem)
            local isSel = multi and (selected[label] == true) or (selected == label)

            local optBtn = Services.Create("TextButton", {
                Name = "Opt_" .. idx,
                BackgroundColor3 = isSel and cur.Accent or cur.Input,
                BackgroundTransparency = isSel and 0.80 or 0.25,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -2, 0, 30),
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = idx,
                Parent = scroll,
            }, {
                Services.Corner(7),
            })

            local optTxt = Services.Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -34, 1, 0),
                Font = Enum.Font.GothamMedium,
                Text = label,
                TextSize = 12,
                TextColor3 = isSel and cur.Text or cur.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = optBtn,
            })

            local checkBox = Services.Create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -9, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                Visible = isSel,
                Parent = optBtn,
            })
            Icons.BuildCheck(checkBox, cur.Accent, 11)

            optBtn.MouseButton1Click:Connect(function()
                if multi then
                    selected[label] = not selected[label] or nil
                    updateSelectionVisuals()
                    emitSelection(false)
                else
                    selected = label
                    updateSelectionVisuals()
                    emitSelection(false)
                    expanded = false
                    heightSpring:SetTarget(44)
                    Animation.Tween(chevHolder, { Rotation = 0 }, "Fast")
                    Animation.Tween(stroke, { Transparency = themeMgr.Current.BorderTransparency }, "Fast")
                end
            end)

            table.insert(optionButtons, {
                btn = optBtn,
                txt = optTxt,
                check = checkBox,
                label = label,
            })
        end
    end

    rebuildOptions()

    if searchBox then
        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            searchQuery = string.lower(searchBox.Text)
            for _, entry in ipairs(optionButtons) do
                entry.btn.Visible = (searchQuery == "") or (string.lower(entry.label):find(searchQuery, 1, true) ~= nil)
            end
            if expanded then
                heightSpring:SetTarget(computeExpandedHeight(getVisibleCount()))
            end
        end)
    end

    local function closeDropdown()
        if not expanded then return end
        expanded = false
        heightSpring:SetTarget(44)
        Animation.Tween(chevHolder, { Rotation = 0 }, "Fast")
        Animation.Tween(stroke, { Transparency = themeMgr.Current.BorderTransparency }, "Fast")
        if ctx.DropdownController and ctx.DropdownController.Active == closeDropdown then
            ctx.DropdownController.Active = nil
        end
    end

    headerBtn.MouseButton1Click:Connect(function()
        if expanded then
            closeDropdown()
        else
            if ctx.DropdownController and ctx.DropdownController.Active and ctx.DropdownController.Active ~= closeDropdown then
                pcall(ctx.DropdownController.Active)
            end
            expanded = true
            if ctx.DropdownController then
                ctx.DropdownController.Active = closeDropdown
            end
            heightSpring:SetTarget(computeExpandedHeight(getVisibleCount()))
            Animation.Tween(chevHolder, { Rotation = 180 }, "Fast")
            Animation.Tween(stroke, { Transparency = themeMgr.Current.BorderStrongTransparency }, "Fast")
        end
    end)

    ctx.Maid:Connect(UIS.InputBegan, function(input)
        if not expanded or not isPointerDown(input) then return end
        local p = input.Position
        local ap, as = card.AbsolutePosition, card.AbsoluteSize
        if p.X < ap.X or p.X > ap.X + as.X or p.Y < ap.Y or p.Y > ap.Y + as.Y then
            closeDropdown()
        end
    end)

    themeMgr:Listen(function()
        updateSelectionVisuals()
    end)

    local api = {
        Instance = card,
        Get = function()
            if multi then
                local arr = {}
                for _, item in ipairs(items) do
                    if selected[tostring(item)] then
                        table.insert(arr, item)
                    end
                end
                return arr
            end
            return selected
        end,
        Set = function(_, val, silent)
            if multi then
                selected = {}
                if type(val) == "table" then
                    for k, v in pairs(val) do
                        if type(k) == "number" then
                            selected[tostring(v)] = true
                        elseif v == true then
                            selected[tostring(k)] = true
                        end
                    end
                end
            else
                selected = tostring(val or "")
            end
            updateSelectionVisuals()
            emitSelection(silent)
        end,
        Refresh = function(_, newItems, keepSelection)
            items = table.clone(newItems or {})
            if not keepSelection then
                selected = multi and {} or (items[1] and tostring(items[1]) or "")
            end
            rebuildOptions()
            valueLabel.Text = formatDisplay()
            if expanded then
                heightSpring:SetTarget(computeExpandedHeight(getVisibleCount()))
            end
        end,
        SetVisible = function(_, v) card.Visible = v ~= false end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "Dropdown",
            Get = function() return multi and selected or selected end,
            Set = function(v, silent) api:Set(v, silent) end,
        })
    end

    registerElement(ctx, {
        Name = options.Name or "Dropdown",
        Description = options.Description or "Select option",
        Frame = card,
        Flag = options.Flag,
        Value = multi and table.clone(selected) or selected,
        Tooltip = options.Tooltip,
        DependsOn = options.DependsOn,
        API = api,
    })
    return api
end

--------------------------------------------------------------------------------
-- INPUT BOX
--------------------------------------------------------------------------------
function Interactive.AddInput(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local value = tostring(options.Default or "")
    local numericOnly = options.Numeric == true
    local fireOnChange = options.OnChange == true

    local card = Services.Create("Frame", {
        Name = "Input_" .. tostring(options.Name or "Input"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 62),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
        Services.Padding(9, 12, 9, 12),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")
    local stroke = Services.Stroke(t.Border, 1, t.BorderTransparency)
    stroke.Parent = card
    themeMgr:Bind(stroke, "Color", "Border")

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Input"),
        TextSize = 12,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    local boxWrap = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = t.Input,
        Parent = card,
    }, {
        Services.Corner(7),
        Services.Padding(0, 9, 0, 9),
    })
    themeMgr:Bind(boxWrap, "BackgroundColor3", "Input")
    local boxStroke = Services.Stroke(t.Border, 1, 0.88)
    boxStroke.Parent = boxWrap

    local box = Services.Create("TextBox", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.Gotham,
        PlaceholderText = options.Placeholder or "Type here...",
        PlaceholderColor3 = t.TextDim,
        Text = value,
        TextSize = 12,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = options.ClearOnFocus == true,
        Parent = boxWrap,
    })
    themeMgr:Bind(box, "TextColor3", "Text")
    themeMgr:Bind(box, "PlaceholderColor3", "TextDim")

    local function setValue(text, silent)
        local str = tostring(text or "")
        if numericOnly then
            str = str:gsub("[^%d%.%-]", "")
        end
        value = str
        box.Text = str
        Helpers.EmitFlag(ctx, options.Flag, value)
        if not silent then
            Services.SpawnCallback(options.Callback, ctx.OnError, value)
        end
    end

    box.Focused:Connect(function()
        Animation.Tween(boxStroke, { Color = themeMgr.Current.Accent, Transparency = 0.2 }, "Fast")
    end)

    if fireOnChange then
        box:GetPropertyChangedSignal("Text"):Connect(function()
            if numericOnly then
                local cleaned = box.Text:gsub("[^%d%.%-]", "")
                if cleaned ~= box.Text then
                    box.Text = cleaned
                end
            end
            value = box.Text
            Services.SpawnCallback(options.Callback, ctx.OnError, value)
        end)
    end

    box.FocusLost:Connect(function(enterPressed)
        Animation.Tween(boxStroke, { Color = themeMgr.Current.Border, Transparency = 0.88 }, "Fast")
        if not fireOnChange then
            if options.EnterOnly and not enterPressed then
                return
            end
            setValue(box.Text, false)
        end
    end)

    local api = {
        Instance = card,
        Get = function() return value end,
        Set = function(_, txt, silent) setValue(txt, silent) end,
        SetVisible = function(_, v) card.Visible = v ~= false end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "Input",
            Get = function() return value end,
            Set = function(v, silent) setValue(v, silent) end,
        })
    end

    registerElement(ctx, {
        Name = options.Name or "Input",
        Description = options.Placeholder or "Text input",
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
-- KEYBIND RECORDER (Keyboard + Mouse + Toggle / Hold / Always)
--------------------------------------------------------------------------------
function Interactive.AddKeybind(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local bound = options.Default or Enum.KeyCode.None
    local mode = options.Mode or "Toggle" -- Toggle | Hold | Always
    local listening = false
    local activeState = false

    local function keyName(k)
        if typeof(k) == "EnumItem" then
            if k == Enum.KeyCode.None then
                return "None"
            end
            return k.Name:gsub("RightControl", "RCtrl"):gsub("LeftControl", "LCtrl"):gsub("RightShift", "RShift"):gsub("LeftShift", "LShift")
        end
        return tostring(k or "None")
    end

    local card = Services.Create("Frame", {
        Name = "Keybind_" .. tostring(options.Name or "Keybind"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 40),
        LayoutOrder = ctx.NextOrder(),
        Parent = container,
    }, {
        Services.Corner(10),
        Services.Padding(0, 12, 0, 12),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")
    Services.Stroke(t.Border, 1, t.BorderTransparency).Parent = card

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -96, 1, 0),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Keybind"),
        TextSize = 13,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    local keyBtn = Services.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = t.Input,
        Font = Enum.Font.GothamBold,
        Text = keyName(bound),
        TextSize = 11,
        TextColor3 = t.Accent,
        AutoButtonColor = false,
        Parent = card,
    }, {
        Services.Corner(6),
        Services.Padding(0, 10, 0, 10),
    })
    themeMgr:Bind(keyBtn, "BackgroundColor3", "Input")
    themeMgr:Bind(keyBtn, "TextColor3", "Accent")
    local keyStroke = Services.Stroke(t.Border, 1, 0.85)
    keyStroke.Parent = keyBtn

    local hudId = tostring(options.Flag or (options.Name or "Keybind")) .. "_kb"
    if ctx.KeybindHUD then
        ctx.KeybindHUD:Register(hudId, options.Name or "Keybind", bound, mode, activeState)
    end

    local function setKey(newKey, silent)
        bound = newKey or Enum.KeyCode.None
        keyBtn.Text = keyName(bound)
        Helpers.EmitFlag(ctx, options.Flag, bound)
        if ctx.KeybindHUD then
            ctx.KeybindHUD:Update(hudId, bound, activeState)
        end
        if not silent then
            Services.SpawnCallback(options.ChangedCallback, ctx.OnError, bound)
        end
    end

    keyBtn.MouseButton1Click:Connect(function()
        if listening then
            return
        end
        listening = true
        keyBtn.Text = "..."
        Animation.Tween(keyStroke, { Color = themeMgr.Current.Accent, Transparency = 0.1 }, "Fast")
    end)

    ctx.Maid:Connect(UIS.InputBegan, function(input, gameProcessed)
        if listening then
            if input.KeyCode == Enum.KeyCode.Escape then
                listening = false
                keyBtn.Text = keyName(bound)
                Animation.Tween(keyStroke, { Color = themeMgr.Current.Border, Transparency = 0.85 }, "Fast")
                return
            end
            if input.KeyCode == Enum.KeyCode.Backspace then
                listening = false
                setKey(Enum.KeyCode.None, false)
                Animation.Tween(keyStroke, { Color = themeMgr.Current.Border, Transparency = 0.85 }, "Fast")
                return
            end
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                listening = false
                setKey(input.KeyCode, false)
                Animation.Tween(keyStroke, { Color = themeMgr.Current.Border, Transparency = 0.85 }, "Fast")
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
                listening = false
                setKey(input.UserInputType, false)
                Animation.Tween(keyStroke, { Color = themeMgr.Current.Border, Transparency = 0.85 }, "Fast")
            end
            return
        end

        if gameProcessed or bound == Enum.KeyCode.None then
            return
        end
        local matched = (input.KeyCode == bound) or (input.UserInputType == bound)
        if matched then
            if mode == "Hold" then
                activeState = true
                if ctx.KeybindHUD then ctx.KeybindHUD:Update(hudId, bound, true) end
                Services.SpawnCallback(options.Callback, ctx.OnError, true)
            elseif mode == "Always" then
                Services.SpawnCallback(options.Callback, ctx.OnError, true)
            else
                activeState = not activeState
                if ctx.KeybindHUD then ctx.KeybindHUD:Update(hudId, bound, activeState) end
                Services.SpawnCallback(options.Callback, ctx.OnError, activeState)
            end
        end
    end)

    ctx.Maid:Connect(UIS.InputEnded, function(input)
        if mode == "Hold" and bound ~= Enum.KeyCode.None then
            if input.KeyCode == bound or input.UserInputType == bound then
                if activeState then
                    activeState = false
                    if ctx.KeybindHUD then ctx.KeybindHUD:Update(hudId, bound, false) end
                    Services.SpawnCallback(options.Callback, ctx.OnError, false)
                end
            end
        end
    end)

    local api = {
        Instance = card,
        Get = function() return bound end,
        Set = function(_, k, silent) setKey(k, silent) end,
        IsActive = function() return activeState end,
        SetVisible = function(_, v) card.Visible = v ~= false end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "Keybind",
            Get = function() return bound end,
            Set = function(v, silent) setKey(v, silent) end,
        })
    end

    registerElement(ctx, {
        Name = options.Name or "Keybind",
        Description = "Bind key (" .. mode .. ")",
        Frame = card,
        Flag = options.Flag,
        Value = bound,
        Tooltip = options.Tooltip,
        DependsOn = options.DependsOn,
        API = api,
    })
    return api
end

--------------------------------------------------------------------------------
-- COLOR PICKER (HSV SV-Square + Hue Bar + Hex Input + Rainbow Toggle)
--------------------------------------------------------------------------------
function Interactive.AddColorPicker(container, ctx, options)
    options = options or {}
    local themeMgr = ctx.Theme
    local t = themeMgr.Current
    local color = typeof(options.Default) == "Color3" and options.Default or Color3.fromRGB(139, 92, 246)
    local hasAlpha = options.Alpha == true
    local alpha = Services.Clamp(tonumber(options.DefaultAlpha) or 1, 0, 1)
    local presetColors = options.Presets or {
        Color3.fromRGB(139, 92, 246),
        Color3.fromRGB(56, 189, 248),
        Color3.fromRGB(52, 211, 153),
        Color3.fromRGB(251, 191, 36),
        Color3.fromRGB(244, 63, 94),
        Color3.fromRGB(217, 70, 239),
        Color3.fromRGB(255, 255, 255),
    }
    local h, s, v = color:ToHSV()
    local expanded = false
    local rainbow = false
    local expandedH = hasAlpha and 262 or 236

    local card = Services.Create("Frame", {
        Name = "ColorPicker_" .. tostring(options.Name or "Color"),
        BackgroundColor3 = t.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 40),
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

    local headerBtn = Services.Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 40),
        Text = "",
        AutoButtonColor = false,
        Parent = card,
    })

    local titleLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -120, 1, 0),
        Font = Enum.Font.GothamSemibold,
        Text = tostring(options.Name or "Color"),
        TextSize = 13,
        TextColor3 = t.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = headerBtn,
    })
    themeMgr:Bind(titleLabel, "TextColor3", "Text")

    local hexBadge = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -50, 0.5, 0),
        Size = UDim2.fromOffset(62, 18),
        Font = Enum.Font.GothamMedium,
        Text = Services.ColorToHex(color),
        TextSize = 11,
        TextColor3 = t.TextDim,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = headerBtn,
    })
    themeMgr:Bind(hexBadge, "TextColor3", "TextDim")

    local swatch = Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(30, 18),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Parent = headerBtn,
    }, {
        Services.Corner(6),
    })
    Services.Stroke(Color3.fromRGB(255, 255, 255), 1, 0.72).Parent = swatch

    -- Expanded picker body
    local body = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 40),
        Size = UDim2.new(1, 0, 0, expandedH - 40),
        Parent = card,
    }, {
        Services.Padding(2, 12, 12, 12),
    })

    -- Saturation/Value square (pure layered UIGradient, zero external image needed!)
    local svSquare = Services.Create("TextButton", {
        Size = UDim2.new(1, -28, 0, 114),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = body,
    }, {
        Services.Corner(8),
    })

    -- White horizontal gradient (saturation)
    Services.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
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

    -- Black vertical gradient (value)
    Services.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 2,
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
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = color,
        ZIndex = 4,
        Parent = svSquare,
    }, {
        Services.Corner(99),
    })
    Services.Stroke(Color3.fromRGB(255, 255, 255), 2, 0).Parent = svCursor

    -- Hue slider bar
    local hueBar = Services.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 18, 0, 114),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        Parent = body,
    }, {
        Services.Corner(8),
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
        Size = UDim2.new(1, 4, 0, 5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Parent = hueBar,
    }, {
        Services.Corner(3),
    })

    -- Bottom row: Hex input + Rainbow toggle
    local bottomRow = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 124),
        Size = UDim2.new(1, 0, 0, 28),
        Parent = body,
    })

    local hexInput = Services.Create("TextBox", {
        Size = UDim2.new(0.58, -4, 1, 0),
        BackgroundColor3 = t.Input,
        Font = Enum.Font.GothamSemibold,
        Text = Services.ColorToHex(color),
        PlaceholderText = "#8B5CF6",
        TextSize = 11,
        TextColor3 = t.Text,
        ClearTextOnFocus = false,
        Parent = bottomRow,
    }, {
        Services.Corner(7),
    })
    themeMgr:Bind(hexInput, "BackgroundColor3", "Input")
    themeMgr:Bind(hexInput, "TextColor3", "Text")
    Services.Stroke(t.Border, 1, 0.88).Parent = hexInput

    local rbBtn = Services.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0.42, -4, 1, 0),
        BackgroundColor3 = t.Input,
        Font = Enum.Font.GothamSemibold,
        Text = "Rainbow",
        TextSize = 11,
        TextColor3 = t.TextMuted,
        AutoButtonColor = false,
        Parent = bottomRow,
    }, {
        Services.Corner(7),
    })
    Services.Stroke(t.Border, 1, 0.88).Parent = rbBtn

    local heightSpring = Animation.Spring.new(40, 340, 30, function(ht)
        card.Size = UDim2.new(1, 0, 0, math.floor(ht + 0.5))
    end)
    ctx.Maid:Give(heightSpring)

    local function applyColor(silent)
        color = Color3.fromHSV(h, s, v)
        local hex = Services.ColorToHex(color)
        swatch.BackgroundColor3 = color
        svSquare.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.fromScale(s, 1 - v)
        svCursor.BackgroundColor3 = color
        hueCursor.Position = UDim2.new(0.5, 0, h, 0)
        hexBadge.Text = hex
        hexInput.Text = hex
        Helpers.EmitFlag(ctx, options.Flag, color)
        if not silent then
            Services.SpawnCallback(options.Callback, ctx.OnError, color)
        end
    end

    local dragSV, dragHue = false, false
    local function updateSV(pos)
        local ap = svSquare.AbsolutePosition
        local as = svSquare.AbsoluteSize
        s = Services.Clamp((pos.X - ap.X) / math.max(1, as.X), 0, 1)
        v = 1 - Services.Clamp((pos.Y - ap.Y) / math.max(1, as.Y), 0, 1)
        applyColor(false)
    end
    local function updateHue(pos)
        local ap = hueBar.AbsolutePosition
        local as = hueBar.AbsoluteSize
        h = Services.Clamp((pos.Y - ap.Y) / math.max(1, as.Y), 0, 1)
        applyColor(false)
    end

    svSquare.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            rainbow = false
            dragSV = true
            updateSV(input.Position)
        end
    end)
    hueBar.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            rainbow = false
            dragHue = true
            updateHue(input.Position)
        end
    end)
    ctx.Maid:Connect(UIS.InputChanged, function(input)
        if isPointerMove(input) then
            if dragSV then updateSV(input.Position) end
            if dragHue then updateHue(input.Position) end
        end
    end)
    ctx.Maid:Connect(UIS.InputEnded, function(input)
        if isPointerDown(input) then
            dragSV = false
            dragHue = false
        end
    end)

    hexInput.FocusLost:Connect(function()
        local parsed = Services.HexToColor(hexInput.Text)
        if parsed then
            rainbow = false
            h, s, v = parsed:ToHSV()
            applyColor(false)
        else
            hexInput.Text = Services.ColorToHex(color)
        end
    end)

    local rainbowConn = nil
    rbBtn.MouseButton1Click:Connect(function()
        rainbow = not rainbow
        rbBtn.TextColor3 = rainbow and themeMgr.Current.Accent or themeMgr.Current.TextMuted
        rbBtn.Text = rainbow and "Rainbow ✓" or "Rainbow"
        if rainbow and not rainbowConn and Services.RunService then
            rainbowConn = Services.RunService.Heartbeat:Connect(function(dt)
                if not rainbow then
                    if rainbowConn then
                        rainbowConn:Disconnect()
                        rainbowConn = nil
                    end
                    return
                end
                h = (h + dt * 0.22) % 1
                applyColor(false)
            end)
            ctx.Maid:Give(rainbowConn)
        end
    end)

    -- Preset swatches strip
    local presetRow = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, hasAlpha and 182 or 158),
        Size = UDim2.new(1, 0, 0, 20),
        Parent = body,
    }, {
        Services.ListLayout(6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    for idx, pCol in ipairs(presetColors) do
        local dot = Services.Create("TextButton", {
            BackgroundColor3 = pCol,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = idx,
            Parent = presetRow,
        }, {
            Services.Corner(99),
        })
        Services.Stroke(Color3.fromRGB(255, 255, 255), 1, 0.72).Parent = dot
        dot.MouseButton1Click:Connect(function()
            rainbow = false
            h, s, v = pCol:ToHSV()
            applyColor(false)
        end)
    end

    -- Optional Alpha / Opacity bar
    local alphaFill, alphaThumb
    if hasAlpha then
        local alphaBar = Services.Create("TextButton", {
            Position = UDim2.fromOffset(0, 158),
            Size = UDim2.new(1, 0, 0, 14),
            BackgroundColor3 = t.Input,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = body,
        }, {
            Services.Corner(99),
        })
        alphaFill = Services.Create("Frame", {
            Size = UDim2.fromScale(alpha, 1),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Parent = alphaBar,
        }, {
            Services.Corner(99),
        })
        alphaThumb = Services.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(alpha, 0.5),
            Size = UDim2.fromOffset(10, 14),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = alphaBar,
        }, {
            Services.Corner(4),
        })
        local dragAlpha = false
        local function updateAlpha(pos)
            local ap = alphaBar.AbsolutePosition
            local as = alphaBar.AbsoluteSize
            alpha = Services.Clamp((pos.X - ap.X) / math.max(1, as.X), 0, 1)
            alphaFill.Size = UDim2.fromScale(alpha, 1)
            alphaFill.BackgroundColor3 = color
            alphaThumb.Position = UDim2.fromScale(alpha, 0.5)
            swatch.BackgroundTransparency = 1 - alpha
            Services.SpawnCallback(options.Callback, ctx.OnError, color, alpha)
        end
        alphaBar.InputBegan:Connect(function(inp)
            if isPointerDown(inp) then
                dragAlpha = true
                updateAlpha(inp.Position)
            end
        end)
        ctx.Maid:Connect(UIS.InputChanged, function(inp)
            if dragAlpha and isPointerMove(inp) then updateAlpha(inp.Position) end
        end)
        ctx.Maid:Connect(UIS.InputEnded, function(inp)
            if isPointerDown(inp) then dragAlpha = false end
        end)
    end

    headerBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        heightSpring:SetTarget(expanded and expandedH or 40)
        Animation.Tween(stroke, { Transparency = expanded and themeMgr.Current.BorderStrongTransparency or themeMgr.Current.BorderTransparency }, "Fast")
    end)

    local api = {
        Instance = card,
        Get = function() return color, alpha end,
        GetAlpha = function() return alpha end,
        SetAlpha = function(_, a, silent)
            alpha = Services.Clamp(tonumber(a) or 1, 0, 1)
            swatch.BackgroundTransparency = 1 - alpha
            if not silent then
                Services.SpawnCallback(options.Callback, ctx.OnError, color, alpha)
            end
        end,
        Set = function(_, newColor, silent)
            if typeof(newColor) == "Color3" then
                h, s, v = newColor:ToHSV()
                applyColor(silent)
            end
        end,
        SetVisible = function(_, vis) card.Visible = vis ~= false end,
    }

    if options.Flag and ctx.Config then
        ctx.Config:Register(options.Flag, {
            Type = "ColorPicker",
            Get = function()
                if hasAlpha then
                    return { __type = "Color3A", color = color, alpha = alpha }
                end
                return color
            end,
            Set = function(c, silent)
                if type(c) == "table" and c.__type == "Color3A" then
                    if typeof(c.color) == "Color3" then
                        api:Set(c.color, silent)
                    end
                    if c.alpha ~= nil then
                        api:SetAlpha(c.alpha, silent)
                    end
                else
                    api:Set(c, silent)
                end
            end,
        })
    end

    registerElement(ctx, {
        Name = options.Name or "Color",
        Description = "Color picker",
        Frame = card,
        Flag = options.Flag,
        Value = color,
        Tooltip = options.Tooltip,
        DependsOn = options.DependsOn,
        API = api,
    })
    return api
end

return Interactive
