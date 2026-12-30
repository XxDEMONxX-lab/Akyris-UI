--[[
    Akyris Hub UI — Key System Gate Modal (Private / Internal)
    Sleek glassmorphic authentication card shown before the main window.
    Supports static key list, custom verification callback (e.g. HTTP API),
    remember-key persistence, attempt counter, shake feedback, and Get Key button.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")

local KeySystem = {}

function KeySystem.ClearSavedKey(fileName)
    local path = "AkyrisHub/" .. tostring(fileName or "AkyrisHubKey"):gsub("[^%w%-%_]", "") .. ".key"
    if type(delfile) == "function" and type(isfile) == "function" then
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            pcall(delfile, path)
            return true
        end
    end
    return false
end

function KeySystem.Prompt(screenGui, themeManager, options, notifyMgr)
    options = options or {}
    local theme = themeManager.Current
    local keys = options.Keys or options.Key or {}
    if type(keys) == "string" then
        keys = { keys }
    end
    local saveKey = options.SaveKey ~= false
    local fileName = options.FileName or "AkyrisHubKey"
    local maxAttempts = tonumber(options.MaxAttempts) or 5
    local verifyFn = options.Verify -- optional function(inputKey) -> bool, msg
    local keyLink = options.KeyLink or options.GetKeyUrl

    local storagePath = "AkyrisHub/" .. tostring(fileName):gsub("[^%w%-%_]", "") .. ".key"

    local function checkKey(candidate)
        local trimmed = Services.Trim(candidate)
        if trimmed == "" then
            return false, "Please enter a valid key."
        end
        if type(verifyFn) == "function" then
            local ok, valid, msg = pcall(verifyFn, trimmed)
            if not ok then
                return false, "Verification error: " .. tostring(valid)
            end
            return valid == true, msg or (valid and "Key accepted!" or "Invalid key.")
        end
        for _, k in ipairs(keys) do
            if tostring(k) == trimmed then
                return true, "Key verified!"
            end
        end
        return false, "Invalid key. Try again."
    end

    -- Check cached key first
    if saveKey and type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, storagePath)
        if ok and exists then
            local rOk, saved = pcall(readfile, storagePath)
            if rOk and type(saved) == "string" then
                local valid = checkKey(saved)
                if valid then
                    return true
                end
            end
        end
    end

    -- Full-screen dimmed backdrop
    local overlay = Services.Create("Frame", {
        Name = "AkyrisKeySystem",
        BackgroundColor3 = Color3.fromRGB(4, 5, 10),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 950,
        Parent = screenGui,
    })
    Animation.Tween(overlay, { BackgroundTransparency = 0.42 }, "Smooth")

    local card = Services.Create("Frame", {
        Name = "KeyCard",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(400, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 951,
        Parent = overlay,
    }, {
        Services.Corner(16),
    })

    local cardScale = Services.Create("UIScale", { Scale = 0.90, Parent = card })
    Services.Stroke(theme.Border, 1, 0.84).Parent = card

    -- Ambient glow top gradient strip
    Services.Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 3),
        ZIndex = 953,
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

    local inner = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 952,
        Parent = card,
    }, {
        Services.Padding(24, 24, 22, 24),
        Services.ListLayout(14, Enum.FillDirection.Vertical),
    })

    -- Header
    local header = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 42),
        LayoutOrder = 1,
        ZIndex = 952,
        Parent = inner,
    }, {
        Services.ListLayout(12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    local logoWrap = Services.Create("Frame", {
        BackgroundColor3 = theme.SurfaceElevated,
        Size = UDim2.fromOffset(38, 38),
        ZIndex = 953,
        Parent = header,
    }, {
        Services.Corner(10),
    })
    Services.Stroke(theme.Accent, 1, 0.58).Parent = logoWrap
    Icons.BuildLogo(logoWrap, theme.Accent, theme.AccentSecondary, 30, options.Logo, theme.AccentTertiary)

    local titleCol = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -52, 0, 38),
        ZIndex = 953,
        Parent = header,
    }, {
        Services.ListLayout(2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = options.Title or "Akyris Key System",
        TextSize = 17,
        TextColor3 = theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 953,
        Parent = titleCol,
    })

    Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        Font = Enum.Font.Gotham,
        Text = options.Subtitle or "Enter your access key to continue",
        TextSize = 12,
        TextColor3 = theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 953,
        Parent = titleCol,
    })

    if options.Note and options.Note ~= "" then
        local noteBox = Services.Create("Frame", {
            BackgroundColor3 = theme.Surface,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 2,
            ZIndex = 952,
            Parent = inner,
        }, {
            Services.Corner(10),
            Services.Padding(10, 12, 10, 12),
        })
        Services.Stroke(theme.Border, 1, 0.92).Parent = noteBox
        Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Gotham,
            Text = tostring(options.Note),
            TextSize = 12,
            TextColor3 = theme.TextMuted,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 953,
            Parent = noteBox,
        })
    end

    -- Input box
    local inputWrap = Services.Create("Frame", {
        BackgroundColor3 = theme.Input,
        Size = UDim2.new(1, 0, 0, 42),
        LayoutOrder = 3,
        ZIndex = 952,
        Parent = inner,
    }, {
        Services.Corner(10),
        Services.Padding(0, 12, 0, 12),
    })
    local inputStroke = Services.Stroke(theme.Border, 1, 0.84)
    inputStroke.Parent = inputWrap

    local keyBox = Services.Create("TextBox", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamMedium,
        PlaceholderText = options.Placeholder or "Paste your key here...",
        PlaceholderColor3 = theme.TextDim,
        Text = "",
        TextSize = 13,
        TextColor3 = theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 953,
        Parent = inputWrap,
    })

    keyBox.Focused:Connect(function()
        Animation.Tween(inputStroke, { Color = theme.Accent, Transparency = 0.25 }, "Fast")
    end)
    keyBox.FocusLost:Connect(function()
        Animation.Tween(inputStroke, { Color = theme.Border, Transparency = 0.84 }, "Fast")
    end)

    local statusLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamMedium,
        Text = "",
        TextSize = 12,
        TextColor3 = theme.Danger,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = false,
        LayoutOrder = 4,
        ZIndex = 953,
        Parent = inner,
    })

    local btnRow = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        LayoutOrder = 5,
        ZIndex = 952,
        Parent = inner,
    }, {
        Services.ListLayout(10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    local hasLink = keyLink and keyLink ~= ""
    local verifyBtn = Services.Create("TextButton", {
        BackgroundColor3 = theme.Accent,
        Size = hasLink and UDim2.new(0.62, -5, 1, 0) or UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = "Verify Key",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
        ClipsDescendants = true,
        ZIndex = 953,
        Parent = btnRow,
    }, {
        Services.Corner(10),
    })

    if hasLink then
        local getKeyBtn = Services.Create("TextButton", {
            BackgroundColor3 = theme.SurfaceElevated,
            Size = UDim2.new(0.38, -5, 1, 0),
            Font = Enum.Font.GothamSemibold,
            Text = "Get Key",
            TextSize = 13,
            TextColor3 = theme.Text,
            AutoButtonColor = false,
            ClipsDescendants = true,
            ZIndex = 953,
            Parent = btnRow,
        }, {
            Services.Corner(10),
        })
        Services.Stroke(theme.Border, 1, 0.86).Parent = getKeyBtn
        getKeyBtn.MouseButton1Click:Connect(function()
            local copied = Services.CopyToClipboard(keyLink)
            statusLabel.Visible = true
            statusLabel.TextColor3 = theme.Info
            statusLabel.Text = copied and "Key link copied to clipboard!" or ("Link: " .. tostring(keyLink))
            if notifyMgr then
                notifyMgr:Push({
                    Title = "Key Link",
                    Content = copied and "Copied key link to clipboard." or tostring(keyLink),
                    Type = "info",
                    Duration = 3,
                })
            end
        end)
    end

    -- Pop open card
    local popSpring = Animation.Spring.new(0.90, 300, 22, function(s)
        cardScale.Scale = s
    end)
    popSpring:SetTarget(1)

    -- Blocking coroutine result
    local done = false
    local authorized = false
    local attempts = 0

    local function finish(success)
        if done then
            return
        end
        done = true
        authorized = success
        Animation.Tween(cardScale, { Scale = 0.92 }, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        Animation.Tween(overlay, { BackgroundTransparency = 1 }, 0.24)
        Animation.Tween(card, { BackgroundTransparency = 1 }, 0.22)
        task.wait(0.26)
        popSpring:Destroy()
        if overlay and overlay.Parent then
            overlay:Destroy()
        end
    end

    local function submit()
        local candidate = keyBox.Text
        verifyBtn.Text = "Verifying..."
        local ok, msg = checkKey(candidate)
        if ok then
            statusLabel.Visible = true
            statusLabel.TextColor3 = theme.Success
            statusLabel.Text = msg or "Access granted!"
            verifyBtn.Text = "Verified ✓"
            Animation.Tween(verifyBtn, { BackgroundColor3 = theme.Success }, "Fast")
            if saveKey and type(writefile) == "function" then
                if type(isfolder) == "function" and type(makefolder) == "function" then
                    pcall(function()
                        if not isfolder("AkyrisHub") then
                            makefolder("AkyrisHub")
                        end
                    end)
                end
                pcall(writefile, storagePath, Services.Trim(candidate))
            end
            task.delay(0.38, function()
                finish(true)
            end)
        else
            attempts += 1
            verifyBtn.Text = "Verify Key"
            statusLabel.Visible = true
            statusLabel.TextColor3 = theme.Danger
            local remaining = maxAttempts - attempts
            statusLabel.Text = string.format("%s (%d attempt%s left)", tostring(msg), math.max(0, remaining), remaining == 1 and "" or "s")
            Animation.Shake(card, 9, 0.36)
            Animation.Tween(inputStroke, { Color = theme.Danger, Transparency = 0.1 }, "Fast")
            if attempts >= maxAttempts then
                task.delay(0.6, function()
                    finish(false)
                end)
            end
        end
    end

    verifyBtn.MouseButton1Click:Connect(function()
        Animation.Ripple(verifyBtn, nil, Color3.fromRGB(255, 255, 255), 0.72)
        submit()
    end)
    keyBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            submit()
        end
    end)

    -- Wait until resolved (yields safely in Roblox Lua)
    while not done do
        task.wait(0.05)
    end

    return authorized
end

return KeySystem
