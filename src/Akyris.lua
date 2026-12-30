--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║                       AKYRIS HUB UI                          ║
    ║        Private Internal Roblox Luau UI Library               ║
    ║            Exclusively for Akyris Hub (Not Public)           ║
    ║                      Version 1.0                           ║
    ╚══════════════════════════════════════════════════════════════╝
]]

local Services = require("core/Services")
local Animation = require("core/Animation")
local Icons = require("core/Icons")
local Themes = require("core/Themes")
local DragResize = require("features/DragResize")
local Config = require("features/Config")
local Notify = require("features/Notify")
local KeySystem = require("features/KeySystem")
local Tooltip = require("features/Tooltip")
local KeybindHUD = require("features/KeybindHUD")
local Loader = require("features/Loader")
local ColorPopover = require("features/ColorPopover")
local Basic = require("components/Basic")
local Interactive = require("components/Interactive")
local Extras = require("components/Extras")

local Akyris = {
    Version = "1.0",
    Themes = Themes.Presets,
    ThemeOrder = Themes.Order,
    ColorPresets = Themes.ColorPresets,
    ColorOrder = Themes.ColorOrder,
    Flags = {},
    Elements = {},
}

local UIS = Services.UserInputService
local RunService = Services.RunService
local Lighting = Services.Lighting

local function getGlobalStore()
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" then
            return env
        end
    end
    return _G
end

function Akyris:CreateWindow(options)
    options = options or {}

    -- Clean up previous singleton instance on script re-execution
    if options.Singleton ~= false then
        local store = getGlobalStore()
        if store._AKYRIS_UI_ACTIVE and type(store._AKYRIS_UI_ACTIVE.Destroy) == "function" then
            pcall(function()
                store._AKYRIS_UI_ACTIVE:Destroy()
            end)
        end
    end

    local maid = Services.Maid.new()
    local themeMgr = Themes.CreateManager(options.Theme or "Obsidian Glass")
    maid:Give(themeMgr)

    local configFolder = options.ConfigFolder or ("AkyrisHub/" .. tostring(options.Name or "Hub"):gsub("[^%w%-%_]", ""))
    local configMgr = Config.new(configFolder)

    local titleText = tostring(options.Name or options.Title or "Akyris Hub")
    local subtitleText = tostring(options.Subtitle or ("v" .. Akyris.Version))
    local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
    local useBlur = options.Blur ~= false
    local singleton = options.Singleton ~= false
    local defaultSize = options.Size or Vector2.new(760, 500)
    local isMobile = Services.IsMobile()

    -- Root ScreenGui
    local screenGui = Services.Create("ScreenGui", {
        Name = Services.RandomName("AkyrisUI_"),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = options.DisplayOrder or 200,
    })
    Services.ProtectGui(screenGui)
    local guiParent = Services.GetGuiParent()
    if guiParent then
        screenGui.Parent = guiParent
    end
    maid:Give(screenGui)

    local notifyMgr = Notify.CreateManager(screenGui, themeMgr, maid)
    local tooltipMgr = Tooltip.CreateManager(screenGui, themeMgr, maid)
    local keybindHUD = KeybindHUD.CreateManager(screenGui, themeMgr, maid, options.KeybindHUD == true)
    local colorPopover = ColorPopover.CreateManager(screenGui, themeMgr, maid)
    local dropdownController = { Active = nil }
    local flagChanged = Services.Signal.new()
    maid:Give(flagChanged)

    -- Optional animated splash loader before window appears
    if type(options.Loader) == "table" and options.Loader.Enabled ~= false then
        Loader.Show(screenGui, themeMgr, options.Loader)
    elseif options.Loader == true then
        Loader.Show(screenGui, themeMgr, { Title = titleText, Subtitle = subtitleText })
    end

    -- Optional Key System Gate
    if type(options.KeySystem) == "table" and options.KeySystem.Enabled ~= false then
        local ok = KeySystem.Prompt(screenGui, themeMgr, options.KeySystem, notifyMgr)
        if not ok then
            maid:Clean()
            return nil
        end
    end

    -- Optional Screen Blur Effect
    local blurEffect = nil
    if useBlur and Lighting then
        local ok, blur = pcall(function()
            return Services.Create("BlurEffect", {
                Name = "AkyrisBlur",
                Size = 0,
                Enabled = true,
                Parent = Lighting,
            })
        end)
        if ok and blur then
            blurEffect = blur
            maid:Give(blurEffect)
        end
    end

    -- Error handler isolated to toast notifications
    local function onCallbackError(err)
        if options.ShowErrors ~= false then
            notifyMgr:Push({
                Title = "Callback Error",
                Content = tostring(err):sub(1, 140),
                Type = "error",
                Duration = 4.5,
            })
        end
    end

    local flags = Akyris.Flags
    local elements = Akyris.Elements
    local searchIndex = {}
    local tabs = {}
    local activeTab = nil
    local windowVisible = true
    local minimized = false
    local destroyed = false

    local Window = {
        Name = titleText,
        Flags = flags,
        Elements = elements,
        Theme = themeMgr,
        Config = configMgr,
        NotifyManager = notifyMgr,
        TooltipManager = tooltipMgr,
        KeybindHUD = keybindHUD,
        OnFlagChanged = flagChanged,
        ScreenGui = screenGui,
        OnDestroy = Services.Signal.new(),
    }
    maid:Give(Window.OnDestroy)

    -- Responsive viewport scaling
    local vp = Services.GetViewportSize()
    local targetW = math.min(defaultSize.X, math.max(520, vp.X - 48))
    local targetH = math.min(defaultSize.Y, math.max(360, vp.Y - 64))
    local autoScale = isMobile and math.clamp(math.min(vp.X / 840, vp.Y / 560), 0.72, 1.0) or 1.0
    local userScale = tonumber(options.Scale) or autoScale

    -- Outer Shadow & Window Shell
    local shell = Services.Create("Frame", {
        Name = "AkyrisWindow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(targetW, targetH),
        BackgroundTransparency = 1,
        ZIndex = 10,
        Parent = screenGui,
    })

    local windowScale = Services.Create("UIScale", {
        Scale = userScale * 0.90,
        Parent = shell,
    })

    -- Ambient outer glow frame (subtle halo)
    local ambientShadow = Services.Create("Frame", {
        Name = "AmbientGlow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 4),
        Size = UDim2.new(1, 22, 1, 22),
        BackgroundColor3 = themeMgr.Current.Accent,
        BackgroundTransparency = 0.90,
        BorderSizePixel = 0,
        ZIndex = 8,
        Parent = shell,
    }, {
        Services.Corner(22),
    })
    themeMgr:Bind(ambientShadow, "BackgroundColor3", "Accent")

    local softShadow = Services.Create("Frame", {
        Name = "DropShadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 8),
        Size = UDim2.new(1, 10, 1, 10),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 9,
        Parent = shell,
    }, {
        Services.Corner(18),
    })

    -- Main Glass Container
    local main = Services.Create("Frame", {
        Name = "MainFrame",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = themeMgr.Current.Background,
        BackgroundTransparency = themeMgr.Current.GlassTransparency,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10,
        Parent = shell,
    }, {
        Services.Corner(16),
    })
    themeMgr:Bind(main, "BackgroundColor3", "Background")
    themeMgr:Bind(main, "BackgroundTransparency", "GlassTransparency")

    local mainStroke = Services.Stroke(themeMgr.Current.Border, 1, themeMgr.Current.BorderStrongTransparency)
    mainStroke.Parent = main
    themeMgr:Bind(mainStroke, "Color", "Border")

    -- Subtle specular top edge sheen
    local topSheen = Services.Create("Frame", {
        Name = "TopSheen",
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 20,
        Parent = main,
    })
    local topSheenGrad = Services.Create("UIGradient", {
        Color = Themes.GradientSequence(themeMgr.Current),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.5, 0.0),
            NumberSequenceKeypoint.new(1, 0.85),
        }),
        Parent = topSheen,
    })
    themeMgr:Listen(function(cur)
        topSheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        topSheenGrad.Color = Themes.GradientSequence(cur)
    end)

    -- Living ambient glass orbs inside background
    local orbLayer = Services.Create("Frame", {
        Name = "AmbientOrbs",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 10,
        Parent = main,
    })
    local orb1 = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.18, 0.22),
        Size = UDim2.fromOffset(290, 290),
        BackgroundColor3 = themeMgr.Current.Accent,
        BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = orbLayer,
    }, { Services.Corner(999) })
    local orb2 = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.84, 0.78),
        Size = UDim2.fromOffset(260, 260),
        BackgroundColor3 = themeMgr.Current.AccentSecondary,
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = orbLayer,
    }, { Services.Corner(999) })
    local orb3 = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.55, 0.14),
        Size = UDim2.fromOffset(220, 220),
        BackgroundColor3 = themeMgr.Current.AccentTertiary or themeMgr.Current.AccentSecondary,
        BackgroundTransparency = 0.95,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = orbLayer,
    }, { Services.Corner(999) })
    themeMgr:Bind(orb1, "BackgroundColor3", "Accent")
    themeMgr:Bind(orb2, "BackgroundColor3", "AccentSecondary")
    themeMgr:Bind(orb3, "BackgroundColor3", "AccentTertiary")

    local ambientEnabled = options.AmbientGlow ~= false
    local orbTime = 0
    if RunService and RunService.RenderStepped then
        maid:Connect(RunService.RenderStepped, function(dt)
            if not windowVisible or minimized or not ambientEnabled then
                return
            end
            orbTime += dt * 0.45
            orb1.Position = UDim2.fromScale(0.18 + math.sin(orbTime) * 0.05, 0.22 + math.cos(orbTime * 0.8) * 0.05)
            orb2.Position = UDim2.fromScale(0.82 + math.cos(orbTime * 0.9) * 0.05, 0.76 + math.sin(orbTime * 0.7) * 0.05)
            orb3.Position = UDim2.fromScale(0.54 + math.sin(orbTime * 0.65) * 0.08, 0.18 + math.cos(orbTime * 1.05) * 0.05)
        end)
    end

    ----------------------------------------------------------------------------
    -- TOPBAR
    ----------------------------------------------------------------------------
    local topbarH = 50
    local topbar = Services.Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, topbarH),
        BackgroundColor3 = themeMgr.Current.Topbar,
        BackgroundTransparency = 0.28,
        BorderSizePixel = 0,
        ZIndex = 15,
        Parent = main,
    })
    themeMgr:Bind(topbar, "BackgroundColor3", "Topbar")

    local topbarSep = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = themeMgr.Current.Border,
        BackgroundTransparency = 0.91,
        BorderSizePixel = 0,
        ZIndex = 16,
        Parent = topbar,
    })
    themeMgr:Bind(topbarSep, "BackgroundColor3", "Border")

    -- Brand block (left)
    local brand = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0, 260, 1, 0),
        ZIndex = 16,
        Parent = topbar,
    }, {
        Services.ListLayout(10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    local logoBox = Services.Create("Frame", {
        BackgroundColor3 = themeMgr.Current.SurfaceElevated,
        Size = UDim2.fromOffset(30, 30),
        LayoutOrder = 1,
        ZIndex = 17,
        Parent = brand,
    }, {
        Services.Corner(8),
    })
    themeMgr:Bind(logoBox, "BackgroundColor3", "SurfaceElevated")
    local logoStroke = Services.Stroke(themeMgr.Current.Accent, 1, 0.62)
    logoStroke.Parent = logoBox
    themeMgr:Bind(logoStroke, "Color", "Accent")
    local _, logoOuter = Icons.BuildLogo(logoBox, themeMgr.Current.Accent, themeMgr.Current.AccentSecondary, 24, options.Logo, themeMgr.Current.AccentTertiary)
    themeMgr:Bind(logoOuter, "BackgroundColor3", "Accent")

    local titleWrap = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        LayoutOrder = 2,
        ZIndex = 17,
        Parent = brand,
    }, {
        Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })

    local winTitle = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 22),
        AutomaticSize = Enum.AutomaticSize.X,
        Font = Enum.Font.GothamBold,
        Text = titleText,
        TextSize = 15,
        TextColor3 = themeMgr.Current.Text,
        ZIndex = 17,
        Parent = titleWrap,
    })
    themeMgr:Bind(winTitle, "TextColor3", "Text")

    local subPill = Services.Create("TextLabel", {
        BackgroundColor3 = themeMgr.Current.Accent,
        BackgroundTransparency = 0.84,
        Size = UDim2.fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X,
        Font = Enum.Font.GothamBold,
        Text = subtitleText,
        TextSize = 10,
        TextColor3 = themeMgr.Current.Accent,
        ZIndex = 17,
        Parent = titleWrap,
    }, {
        Services.Corner(6),
        Services.Padding(0, 7, 0, 7),
    })
    themeMgr:Bind(subPill, "BackgroundColor3", "Accent")
    themeMgr:Bind(subPill, "TextColor3", "Accent")

    -- Topbar Right Controls
    local controls = Services.Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(240, 30),
        ZIndex = 17,
        Parent = topbar,
    }, {
        Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
    })

    -- Command Palette Trigger Pill
    local cmdTrigger = Services.Create("TextButton", {
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.15,
        Size = UDim2.fromOffset(122, 28),
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 1,
        ZIndex = 17,
        Parent = controls,
    }, {
        Services.Corner(8),
    })
    themeMgr:Bind(cmdTrigger, "BackgroundColor3", "Surface")
    Services.Stroke(themeMgr.Current.Border, 1, 0.88).Parent = cmdTrigger

    local cmdIconBox = Services.Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 9, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        ZIndex = 18,
        Parent = cmdTrigger,
    })
    Icons.BuildSearch(cmdIconBox, themeMgr.Current.TextDim, 11)

    local cmdText = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(28, 0),
        Size = UDim2.new(1, -64, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = "Search",
        TextSize = 11,
        TextColor3 = themeMgr.Current.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 18,
        Parent = cmdTrigger,
    })
    themeMgr:Bind(cmdText, "TextColor3", "TextDim")

    local kbdHint = Services.Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(30, 17),
        BackgroundColor3 = themeMgr.Current.Input,
        Font = Enum.Font.GothamBold,
        Text = "⌘K",
        TextSize = 9,
        TextColor3 = themeMgr.Current.TextMuted,
        ZIndex = 18,
        Parent = cmdTrigger,
    }, { Services.Corner(5) })
    themeMgr:Bind(kbdHint, "BackgroundColor3", "Input")
    themeMgr:Bind(kbdHint, "TextColor3", "TextMuted")

    -- Minimize Button
    local minBtn = Services.Create("TextButton", {
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.25,
        Size = UDim2.fromOffset(28, 28),
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 2,
        ZIndex = 17,
        Parent = controls,
    }, {
        Services.Corner(8),
    })
    themeMgr:Bind(minBtn, "BackgroundColor3", "Surface")
    Services.Stroke(themeMgr.Current.Border, 1, 0.89).Parent = minBtn
    local _, minBars = Icons.BuildMinimize(minBtn, themeMgr.Current.TextMuted, 11)
    for _, b in ipairs(minBars) do
        themeMgr:Bind(b, "BackgroundColor3", "TextMuted")
    end

    -- Close Button
    local closeBtn = Services.Create("TextButton", {
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.25,
        Size = UDim2.fromOffset(28, 28),
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 3,
        ZIndex = 17,
        Parent = controls,
    }, {
        Services.Corner(8),
    })
    themeMgr:Bind(closeBtn, "BackgroundColor3", "Surface")
    Services.Stroke(themeMgr.Current.Border, 1, 0.89).Parent = closeBtn
    local _, closeArms = Icons.BuildClose(closeBtn, themeMgr.Current.TextMuted, 11)
    for _, a in ipairs(closeArms) do
        themeMgr:Bind(a, "BackgroundColor3", "TextMuted")
    end
    closeBtn.MouseEnter:Connect(function()
        Animation.Tween(closeBtn, { BackgroundColor3 = themeMgr.Current.Danger, BackgroundTransparency = 0.15 }, "Fast")
        for _, a in ipairs(closeArms) do
            Animation.Tween(a, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) }, "Fast")
        end
    end)
    closeBtn.MouseLeave:Connect(function()
        Animation.Tween(closeBtn, { BackgroundColor3 = themeMgr.Current.Surface, BackgroundTransparency = 0.25 }, "Fast")
        for _, a in ipairs(closeArms) do
            Animation.Tween(a, { BackgroundColor3 = themeMgr.Current.TextMuted }, "Fast")
        end
    end)

    ----------------------------------------------------------------------------
    -- SIDEBAR + ACTIVE SLIDING PILL
    ----------------------------------------------------------------------------
    local sidebarW = 190
    local sidebar = Services.Create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, topbarH),
        Size = UDim2.new(0, sidebarW, 1, -topbarH),
        BackgroundColor3 = themeMgr.Current.Sidebar,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = main,
    })
    themeMgr:Bind(sidebar, "BackgroundColor3", "Sidebar")

    local sidebarSep = Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = themeMgr.Current.Border,
        BackgroundTransparency = 0.91,
        BorderSizePixel = 0,
        ZIndex = 13,
        Parent = sidebar,
    })
    themeMgr:Bind(sidebarSep, "BackgroundColor3", "Border")

    -- Collapsible sidebar rail toggle button
    local sidebarCollapsed = false
    local categories = {}
    local railBtn = Services.Create("TextButton", {
        Name = "RailToggle",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 8),
        Size = UDim2.fromOffset(24, 22),
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.25,
        Font = Enum.Font.GothamBold,
        Text = "«",
        TextSize = 13,
        TextColor3 = themeMgr.Current.TextDim,
        AutoButtonColor = false,
        ZIndex = 16,
        Parent = sidebar,
    }, {
        Services.Corner(6),
    })
    themeMgr:Bind(railBtn, "BackgroundColor3", "Surface")
    themeMgr:Bind(railBtn, "TextColor3", "TextDim")
    tooltipMgr:Attach(railBtn, function()
        return sidebarCollapsed and "Expand sidebar" or "Collapse sidebar"
    end)

    -- Tab list area
    local tabScroll = Services.Create("ScrollingFrame", {
        Name = "TabList",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 1, -96),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = themeMgr.Current.Accent,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 13,
        Parent = sidebar,
    }, {
        Services.Padding(2, 10, 10, 10),
        Services.ListLayout(4, Enum.FillDirection.Vertical),
    })
    themeMgr:Bind(tabScroll, "ScrollBarImageColor3", "Accent")

    -- Floating spring-driven sliding active indicator bar
    local activeBar = Services.Create("Frame", {
        Name = "ActiveTabBar",
        Position = UDim2.fromOffset(4, 18),
        Size = UDim2.fromOffset(3, 20),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 15,
        Parent = sidebar,
    }, {
        Services.Corner(99),
    })
    Themes.ApplyGradient(activeBar, themeMgr, 90)

    local activeBarSpring = Animation.Spring.new(18, 360, 28, function(y)
        activeBar.Position = UDim2.fromOffset(4, math.floor(y + 0.5))
    end)
    maid:Give(activeBarSpring)

    -- Bottom player profile card
    local lp = Services.GetLocalPlayer()
    local profileCard = Services.Create("Frame", {
        Name = "ProfileCard",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10),
        Size = UDim2.new(1, -20, 0, 48),
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 14,
        Parent = sidebar,
    }, {
        Services.Corner(10),
    })
    themeMgr:Bind(profileCard, "BackgroundColor3", "Surface")
    Services.Stroke(themeMgr.Current.Border, 1, 0.90).Parent = profileCard

    local avatar = Services.Create("ImageLabel", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = themeMgr.Current.SurfaceElevated,
        BorderSizePixel = 0,
        Image = "",
        ZIndex = 15,
        Parent = profileCard,
    }, {
        Services.Corner(99),
    })
    Services.Stroke(themeMgr.Current.Accent, 1, 0.55).Parent = avatar

    -- Online pulse dot
    Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 1, 1, 1),
        Size = UDim2.fromOffset(9, 9),
        BackgroundColor3 = themeMgr.Current.Success,
        BorderSizePixel = 0,
        ZIndex = 16,
        Parent = avatar,
    }, {
        Services.Corner(99),
    })

    if lp and Services.Players then
        task.spawn(function()
            local ok, thumb = pcall(function()
                return Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and thumb and avatar and avatar.Parent then
                avatar.Image = thumb
            end
        end)
    end

    local pName = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(48, 8),
        Size = UDim2.new(1, -54, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = lp and lp.DisplayName or "Akyris User",
        TextSize = 12,
        TextColor3 = themeMgr.Current.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 15,
        Parent = profileCard,
    })
    themeMgr:Bind(pName, "TextColor3", "Text")

    local pHandle = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(48, 25),
        Size = UDim2.new(1, -54, 0, 14),
        Font = Enum.Font.Gotham,
        Text = lp and ("@" .. lp.Name) or "Akyris Hub Internal",
        TextSize = 10,
        TextColor3 = themeMgr.Current.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 15,
        Parent = profileCard,
    })
    themeMgr:Bind(pHandle, "TextColor3", "TextDim")

    ----------------------------------------------------------------------------
    -- MAIN CONTENT HOST
    ----------------------------------------------------------------------------
    local contentHost = Services.Create("Frame", {
        Name = "ContentHost",
        Position = UDim2.fromOffset(sidebarW, topbarH),
        Size = UDim2.new(1, -sidebarW, 1, -topbarH),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 12,
        Parent = main,
    })

    local railSpring = Animation.Spring.new(sidebarW, 340, 30, function(w)
        local wi = math.floor(w + 0.5)
        sidebar.Size = UDim2.new(0, wi, 1, -topbarH)
        contentHost.Position = UDim2.fromOffset(wi, topbarH)
        contentHost.Size = UDim2.new(1, -wi, 1, -topbarH)
    end)
    maid:Give(railSpring)

    local function applySidebarCollapsed(collapsed)
        sidebarCollapsed = collapsed == true
        railBtn.Text = sidebarCollapsed and "»" or "«"
        railSpring:SetTarget(sidebarCollapsed and 58 or sidebarW)
        for _, cat in ipairs(categories) do
            cat.Visible = not sidebarCollapsed
        end
        for _, tb in ipairs(tabs) do
            tb._title.Visible = not sidebarCollapsed
            if tb._hasBadge then
                tb._badge.Visible = not sidebarCollapsed
            end
        end
        pName.Visible = not sidebarCollapsed
        pHandle.Visible = not sidebarCollapsed
        profileCard.Size = sidebarCollapsed and UDim2.new(1, -12, 0, 48) or UDim2.new(1, -20, 0, 48)
        profileCard.Position = sidebarCollapsed and UDim2.new(0, 6, 1, -10) or UDim2.new(0, 10, 1, -10)
    end

    railBtn.MouseButton1Click:Connect(function()
        applySidebarCollapsed(not sidebarCollapsed)
    end)

    -- Subtle resize corner grip
    local resizeGrip = Services.Create("TextButton", {
        Name = "ResizeGrip",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 30,
        Parent = main,
    })
    Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -4, 1, -4),
        Size = UDim2.fromOffset(10, 2),
        Rotation = -45,
        BackgroundColor3 = themeMgr.Current.TextDim,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 31,
        Parent = resizeGrip,
    }, { Services.Corner(2) })
    Services.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -3, 1, -7),
        Size = UDim2.fromOffset(5, 2),
        Rotation = -45,
        BackgroundColor3 = themeMgr.Current.TextDim,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 31,
        Parent = resizeGrip,
    }, { Services.Corner(2) })

    local dragCtrl = DragResize.MakeDraggable(shell, topbar, { Clamp = true, Smooth = true }, maid)
    DragResize.MakeResizable(shell, resizeGrip, {
        MinSize = Vector2.new(540, 360),
        MaxSize = Vector2.new(1160, 780),
    }, maid)

    ----------------------------------------------------------------------------
    -- FLOATING MINIMIZED PILL (Desktop & Mobile friendly)
    ----------------------------------------------------------------------------
    local miniPill = Services.Create("TextButton", {
        Name = "AkyrisMiniPill",
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(24, 90),
        Size = UDim2.fromOffset(0, 40),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = themeMgr.Current.Background,
        BackgroundTransparency = 0.08,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 800,
        Parent = screenGui,
    }, {
        Services.Corner(99),
        Services.Padding(0, 14, 0, 10),
        Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })
    themeMgr:Bind(miniPill, "BackgroundColor3", "Background")
    local miniStroke = Services.Stroke(themeMgr.Current.Accent, 1, 0.35)
    miniStroke.Parent = miniPill
    themeMgr:Bind(miniStroke, "Color", "Accent")

    local miniLogoWrap = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(22, 22),
        LayoutOrder = 1,
        ZIndex = 801,
        Parent = miniPill,
    })
    Icons.BuildLogo(miniLogoWrap, themeMgr.Current.Accent, themeMgr.Current.AccentSecondary, 22, options.Logo, themeMgr.Current.AccentTertiary)

    local miniText = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        Font = Enum.Font.GothamBold,
        Text = titleText,
        TextSize = 13,
        TextColor3 = themeMgr.Current.Text,
        LayoutOrder = 2,
        ZIndex = 801,
        Parent = miniPill,
    })
    themeMgr:Bind(miniText, "TextColor3", "Text")

    local miniDragged = false
    DragResize.MakeDraggable(miniPill, miniPill, {
        Clamp = true,
        Smooth = true,
        OnDragStart = function() miniDragged = false end,
        OnDragEnd = function() end,
    }, maid)
    local miniDownPos = nil
    miniPill.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            miniDownPos = inp.Position
        end
    end)
    miniPill.InputEnded:Connect(function(inp)
        if miniDownPos and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            miniDragged = (inp.Position - miniDownPos).Magnitude > 6
            miniDownPos = nil
        end
    end)

    ----------------------------------------------------------------------------
    -- LIVE WATERMARK BAR
    ----------------------------------------------------------------------------
    local watermarkVisible = options.Watermark == true
    local watermark = Services.Create("Frame", {
        Name = "AkyrisWatermark",
        Position = UDim2.fromOffset(20, 18),
        Size = UDim2.fromOffset(0, 32),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = themeMgr.Current.Background,
        BackgroundTransparency = 0.14,
        BorderSizePixel = 0,
        Visible = watermarkVisible,
        ZIndex = 750,
        Parent = screenGui,
    }, {
        Services.Corner(10),
        Services.Padding(0, 12, 0, 10),
        Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })
    themeMgr:Bind(watermark, "BackgroundColor3", "Background")
    local wmStroke = Services.Stroke(themeMgr.Current.Border, 1, 0.84)
    wmStroke.Parent = watermark
    themeMgr:Bind(wmStroke, "Color", "Border")

    local wmLogo = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16),
        LayoutOrder = 1,
        ZIndex = 751,
        Parent = watermark,
    })
    Icons.BuildLogo(wmLogo, themeMgr.Current.Accent, themeMgr.Current.AccentSecondary, 18, options.Logo, themeMgr.Current.AccentTertiary)

    local wmLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        Font = Enum.Font.GothamSemibold,
        Text = titleText .. "  •  60 FPS  •  0 ms",
        TextSize = 11,
        TextColor3 = themeMgr.Current.Text,
        RichText = true,
        LayoutOrder = 2,
        ZIndex = 751,
        Parent = watermark,
    })
    themeMgr:Bind(wmLabel, "TextColor3", "Text")

    DragResize.MakeDraggable(watermark, watermark, { Clamp = true, Smooth = true }, maid)

    -- Lightweight FPS / Ping / Clock updater
    local frames = 0
    local fpsAcc = 0
    local currentFps = 60
    if RunService and RunService.RenderStepped then
        maid:Connect(RunService.RenderStepped, function(dt)
            if not watermarkVisible then
                return
            end
            frames += 1
            fpsAcc += dt
            if fpsAcc >= 0.5 then
                currentFps = math.floor(frames / fpsAcc + 0.5)
                frames = 0
                fpsAcc = 0
                local ping = 0
                if Services.Stats then
                    pcall(function()
                        ping = math.floor(Services.Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
                    end)
                end
                local clockStr = os.date and os.date("%H:%M") or ""
                wmLabel.Text = string.format(
                    "<b>%s</b>  <font color='#8892b0'>•</font>  %d FPS  <font color='#8892b0'>•</font>  %d ms%s",
                    titleText,
                    currentFps,
                    ping,
                    clockStr ~= "" and ("  <font color='#8892b0'>•</font>  " .. clockStr) or ""
                )
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- COMMAND PALETTE (Ctrl+K Spotlight Search)
    ----------------------------------------------------------------------------
    local paletteOpen = false
    local paletteOverlay = Services.Create("Frame", {
        Name = "CommandPalette",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(4, 6, 12),
        BackgroundTransparency = 0.45,
        Visible = false,
        ZIndex = 600,
        Parent = main,
    }, {
        Services.Corner(16),
    })

    local paletteCard = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 62),
        Size = UDim2.new(0, 440, 0, 320),
        BackgroundColor3 = themeMgr.Current.Surface,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 601,
        Parent = paletteOverlay,
    }, {
        Services.Corner(14),
    })
    themeMgr:Bind(paletteCard, "BackgroundColor3", "Surface")
    Services.Stroke(themeMgr.Current.Accent, 1, 0.55).Parent = paletteCard

    local palSearchWrap = Services.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundTransparency = 1,
        ZIndex = 602,
        Parent = paletteCard,
    }, {
        Services.Padding(0, 14, 0, 14),
    })
    local palInput = Services.Create("TextBox", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -24, 1, 0),
        Font = Enum.Font.GothamMedium,
        PlaceholderText = "Jump to any feature, toggle, slider, or tab...",
        PlaceholderColor3 = themeMgr.Current.TextDim,
        Text = "",
        TextSize = 13,
        TextColor3 = themeMgr.Current.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 603,
        Parent = palSearchWrap,
    })
    themeMgr:Bind(palInput, "TextColor3", "Text")

    Services.Create("Frame", {
        Position = UDim2.fromOffset(0, 46),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = themeMgr.Current.Border,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 602,
        Parent = paletteCard,
    })

    local palList = Services.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 50),
        Size = UDim2.new(1, 0, 1, -54),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = themeMgr.Current.Accent,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 602,
        Parent = paletteCard,
    }, {
        Services.Padding(6, 10, 10, 10),
        Services.ListLayout(4, Enum.FillDirection.Vertical),
    })

    local selectTab -- forward declared

    local function closePalette()
        if not paletteOpen then
            return
        end
        paletteOpen = false
        Animation.Tween(paletteOverlay, { BackgroundTransparency = 1 }, 0.16)
        task.delay(0.16, function()
            if not paletteOpen then
                paletteOverlay.Visible = false
            end
        end)
    end

    local function renderPaletteResults(query)
        for _, child in ipairs(palList:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
        local q = string.lower(Services.Trim(query or ""))
        local shown = 0
        local t = themeMgr.Current

        for _, entry in ipairs(searchIndex) do
            local haystack = string.lower(entry.Name .. " " .. entry.Description .. " " .. entry.Section .. " " .. (entry.Tab and entry.Tab.Name or ""))
            if q == "" or haystack:find(q, 1, true) then
                shown += 1
                if shown > 24 then
                    break
                end
                local row = Services.Create("TextButton", {
                    BackgroundColor3 = t.SurfaceElevated,
                    BackgroundTransparency = 0.35,
                    Size = UDim2.new(1, 0, 0, 42),
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = shown,
                    ZIndex = 603,
                    Parent = palList,
                }, {
                    Services.Corner(9),
                    Services.Padding(0, 12, 0, 12),
                })

                Services.Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 5),
                    Size = UDim2.new(1, -90, 0, 16),
                    Font = Enum.Font.GothamSemibold,
                    Text = entry.Name,
                    TextSize = 12,
                    TextColor3 = t.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 604,
                    Parent = row,
                })

                Services.Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 22),
                    Size = UDim2.new(1, -90, 0, 14),
                    Font = Enum.Font.Gotham,
                    Text = entry.Section ~= "" and entry.Section or entry.Description,
                    TextSize = 10,
                    TextColor3 = t.TextDim,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 604,
                    Parent = row,
                })

                Services.Create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.fromScale(1, 0.5),
                    Size = UDim2.fromOffset(0, 19),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = t.Accent,
                    BackgroundTransparency = 0.84,
                    Font = Enum.Font.GothamBold,
                    Text = entry.Tab and entry.Tab.Name or "Tab",
                    TextSize = 10,
                    TextColor3 = t.Accent,
                    ZIndex = 604,
                    Parent = row,
                }, {
                    Services.Corner(6),
                    Services.Padding(0, 7, 0, 7),
                })

                row.MouseEnter:Connect(function()
                    Animation.Tween(row, { BackgroundTransparency = 0, BackgroundColor3 = t.SurfaceHover }, "Fast")
                end)
                row.MouseLeave:Connect(function()
                    Animation.Tween(row, { BackgroundTransparency = 0.35, BackgroundColor3 = t.SurfaceElevated }, "Fast")
                end)
                row.MouseButton1Click:Connect(function()
                    closePalette()
                    if entry.Tab and selectTab then
                        selectTab(entry.Tab)
                    end
                    if entry.Frame then
                        task.delay(0.14, function()
                            -- Smoothly auto-scroll target tab page to bring element into view
                            local page = entry.Tab and entry.Tab._page
                            if page and entry.Frame.AbsolutePosition and page.AbsolutePosition then
                                local targetY = math.max(0, page.CanvasPosition.Y + (entry.Frame.AbsolutePosition.Y - page.AbsolutePosition.Y) - 80)
                                Animation.Tween(page, { CanvasPosition = Vector2.new(0, targetY) }, 0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                            end
                            task.delay(0.10, function()
                                Animation.PulseHighlight(entry.Frame, themeMgr.Current.Accent)
                            end)
                        end)
                    end
                end)
            end
        end
    end

    local function openPalette()
        paletteOpen = true
        paletteOverlay.Visible = true
        paletteOverlay.BackgroundTransparency = 1
        Animation.Tween(paletteOverlay, { BackgroundTransparency = 0.45 }, "Fast")
        palInput.Text = ""
        renderPaletteResults("")
        task.defer(function()
            if palInput and palInput.Parent then
                palInput:CaptureFocus()
            end
        end)
    end

    palInput:GetPropertyChangedSignal("Text"):Connect(function()
        if paletteOpen then
            renderPaletteResults(palInput.Text)
        end
    end)

    cmdTrigger.MouseButton1Click:Connect(openPalette)
    paletteOverlay.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            local p = inp.Position
            local ap = paletteCard.AbsolutePosition
            local as = paletteCard.AbsoluteSize
            if p.X < ap.X or p.X > ap.X + as.X or p.Y < ap.Y or p.Y > ap.Y + as.Y then
                closePalette()
            end
        end
    end)

    ----------------------------------------------------------------------------
    -- WINDOW VISIBILITY / MINIMIZE / BLUR
    ----------------------------------------------------------------------------
    local function setBlur(active)
        if blurEffect and blurEffect.Parent then
            Animation.Tween(blurEffect, { Size = active and 10 or 0 }, 0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        end
    end

    function Window:SetVisible(state)
        windowVisible = state == true
        if windowVisible then
            minimized = false
            miniPill.Visible = false
            shell.Visible = true
            Animation.Tween(windowScale, { Scale = userScale }, 0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            setBlur(true)
        else
            closePalette()
            Animation.Tween(windowScale, { Scale = userScale * 0.90 }, 0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            setBlur(false)
            task.delay(0.20, function()
                if not windowVisible then
                    shell.Visible = false
                end
            end)
        end
    end

    function Window:Minimize()
        minimized = true
        windowVisible = false
        closePalette()
        setBlur(false)
        Animation.Tween(windowScale, { Scale = userScale * 0.88 }, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        task.delay(0.18, function()
            if minimized then
                shell.Visible = false
                miniPill.Visible = true
            end
        end)
    end

    function Window:Restore()
        self:SetVisible(true)
    end

    function Window:Toggle()
        self:SetVisible(not windowVisible)
    end

    function Window:SetScale(scale)
        userScale = Services.Clamp(tonumber(scale) or 1, 0.72, 1.35)
        if windowVisible then
            Animation.Tween(windowScale, { Scale = userScale }, 0.2)
        end
    end

    function Window:SetWatermark(visible)
        watermarkVisible = visible == true
        watermark.Visible = watermarkVisible
    end

    function Window:SetAmbientGlow(enabled)
        ambientEnabled = enabled == true
        orbLayer.Visible = ambientEnabled
    end

    function Window:SetKeybindHUD(visible)
        keybindHUD:SetVisible(visible == true)
    end

    function Window:SetSidebarCollapsed(collapsed)
        applySidebarCollapsed(collapsed == true)
    end

    -- Responsive Mobile Bottom Tab Dock (auto-activates when viewport width < 700)
    local mobileDock = Services.Create("Frame", {
        Name = "AkyrisMobileDock",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -8),
        Size = UDim2.new(1, -20, 0, 44),
        BackgroundColor3 = themeMgr.Current.Sidebar,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
        Parent = main,
    }, {
        Services.Corner(12),
        Services.Padding(0, 8, 0, 8),
        Services.ListLayout(6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
    })
    themeMgr:Bind(mobileDock, "BackgroundColor3", "Sidebar")
    Services.Stroke(themeMgr.Current.Border, 1, 0.84).Parent = mobileDock

    local mobileDockMode = false
    local function applyResponsiveLayout()
        local curVp = Services.GetViewportSize()
        local wantDock = (curVp.X < 700) or options.MobileDock == true
        if wantDock == mobileDockMode then return end
        mobileDockMode = wantDock
        if mobileDockMode then
            sidebar.Visible = false
            mobileDock.Visible = true
            contentHost.Position = UDim2.fromOffset(0, topbarH)
            contentHost.Size = UDim2.new(1, 0, 1, -topbarH - 56)
        else
            mobileDock.Visible = false
            sidebar.Visible = true
            local wi = sidebarCollapsed and 58 or sidebarW
            contentHost.Position = UDim2.fromOffset(wi, topbarH)
            contentHost.Size = UDim2.new(1, -wi, 1, -topbarH)
        end
    end
    Window.ApplyResponsiveLayout = applyResponsiveLayout
    if workspace and workspace.CurrentCamera and workspace.CurrentCamera.GetPropertyChangedSignal then
        pcall(function()
            maid:Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), applyResponsiveLayout)
        end)
    end

    function Window:Notify(opts)
        return notifyMgr:Push(opts)
    end

    function Window:Dialog(opts)
        opts = opts or {}
        local t = themeMgr.Current
        local dOverlay = Services.Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 1,
            ZIndex = 700,
            Parent = main,
        }, {
            Services.Corner(16),
        })
        Animation.Tween(dOverlay, { BackgroundTransparency = 0.45 }, "Fast")

        local dCard = Services.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(360, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = t.Surface,
            BorderSizePixel = 0,
            ZIndex = 701,
            Parent = dOverlay,
        }, {
            Services.Corner(14),
            Services.Padding(20, 20, 18, 20),
            Services.ListLayout(12, Enum.FillDirection.Vertical),
        })
        Services.Stroke(t.Border, 1, 0.80).Parent = dCard
        local dScale = Services.Create("UIScale", { Scale = 0.90, Parent = dCard })
        Animation.Tween(dScale, { Scale = 1 }, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

        Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Font = Enum.Font.GothamBold,
            Text = tostring(opts.Title or "Confirm"),
            TextSize = 16,
            TextColor3 = t.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 702,
            Parent = dCard,
        })

        Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Gotham,
            Text = tostring(opts.Content or ""),
            TextSize = 12,
            TextColor3 = t.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            RichText = true,
            LayoutOrder = 2,
            ZIndex = 702,
            Parent = dCard,
        })

        local btnRow = Services.Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 34),
            LayoutOrder = 3,
            ZIndex = 702,
            Parent = dCard,
        }, {
            Services.ListLayout(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
        })

        local function closeDialog()
            Animation.Tween(dScale, { Scale = 0.92 }, 0.16)
            Animation.Tween(dOverlay, { BackgroundTransparency = 1 }, 0.18)
            task.delay(0.18, function()
                if dOverlay and dOverlay.Parent then
                    dOverlay:Destroy()
                end
            end)
        end

        local buttons = opts.Buttons or {
            { Text = "OK", Style = "primary" },
        }
        for i, bDef in ipairs(buttons) do
            local st = string.lower(tostring(bDef.Style or "default"))
            local bg = st == "primary" and t.Accent or (st == "danger" and t.Danger or t.SurfaceElevated)
            local btn = Services.Create("TextButton", {
                BackgroundColor3 = bg,
                Size = UDim2.fromOffset(0, 32),
                AutomaticSize = Enum.AutomaticSize.X,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(bDef.Text or "Button"),
                TextSize = 12,
                TextColor3 = st == "default" and t.Text or Color3.fromRGB(255, 255, 255),
                AutoButtonColor = false,
                LayoutOrder = i,
                ZIndex = 703,
                Parent = btnRow,
            }, {
                Services.Corner(8),
                Services.Padding(0, 14, 0, 14),
            })
            btn.MouseButton1Click:Connect(function()
                closeDialog()
                Services.SpawnCallback(bDef.Callback, onCallbackError)
            end)
        end
    end

    minBtn.MouseButton1Click:Connect(function()
        Window:Minimize()
    end)
    miniPill.MouseButton1Click:Connect(function()
        if not miniDragged then
            Window:Restore()
        end
    end)
    closeBtn.MouseButton1Click:Connect(function()
        Window:Minimize()
    end)

    -- Global keybind handler (Toggle UI + Ctrl+K Command Palette + Esc)
    maid:Connect(UIS.InputBegan, function(input, gameProcessed)
        if input.KeyCode == Enum.KeyCode.Escape and paletteOpen then
            closePalette()
            return
        end
        if input.KeyCode == Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
            if windowVisible then
                if paletteOpen then
                    closePalette()
                else
                    openPalette()
                end
            end
            return
        end
        if not gameProcessed and toggleKey ~= Enum.KeyCode.None and input.KeyCode == toggleKey then
            Window:Toggle()
        end
    end)

    ----------------------------------------------------------------------------
    -- TABS & SECTIONS
    ----------------------------------------------------------------------------
    local navOrder = 0
    local function nextNavOrder()
        navOrder += 1
        return navOrder
    end

    function Window:AddCategory(text)
        local lbl = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Font = Enum.Font.GothamBold,
            Text = string.upper(tostring(text or "")),
            TextSize = 10,
            TextColor3 = themeMgr.Current.TextDim,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = nextNavOrder(),
            ZIndex = 14,
            Parent = tabScroll,
        }, {
            Services.Padding(6, 0, 0, 8),
        })
        themeMgr:Bind(lbl, "TextColor3", "TextDim")
        table.insert(categories, lbl)
        return lbl
    end

    selectTab = function(targetTab)
        if activeTab == targetTab or not targetTab then
            return
        end
        local prev = activeTab
        activeTab = targetTab

        for _, tb in ipairs(tabs) do
            local isAct = tb == targetTab
            local t = themeMgr.Current
            Animation.Tween(tb._button, {
                BackgroundColor3 = isAct and t.Accent or t.Surface,
                BackgroundTransparency = isAct and 0.84 or 1,
            }, "Fast")
            Animation.Tween(tb._title, {
                TextColor3 = isAct and t.Text or t.TextMuted,
            }, "Fast")
            if tb._icon then
                if tb._icon:IsA("TextLabel") then
                    Animation.Tween(tb._icon, { TextColor3 = isAct and t.Accent or t.TextDim }, "Fast")
                elseif tb._icon:IsA("ImageLabel") then
                    Animation.Tween(tb._icon, { ImageColor3 = isAct and t.Accent or t.TextDim }, "Fast")
                end
            end
        end

        -- Glide the spring active indicator bar
        activeBar.Visible = true
        task.defer(function()
            if targetTab._button and targetTab._button.Parent then
                local relY = targetTab._button.AbsolutePosition.Y - sidebar.AbsolutePosition.Y + 8
                activeBarSpring:SetTarget(relY)
            end
        end)

        -- Cross-slide page transition
        if prev then
            prev._page.Visible = false
        end
        targetTab._page.Visible = true
        targetTab._page.Position = UDim2.fromOffset(0, 12)
        Animation.Tween(targetTab._page, { Position = UDim2.fromOffset(0, 0) }, 0.26, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
    end

    function Window:AddTab(tabOpts)
        if type(tabOpts) == "string" then
            tabOpts = { Name = tabOpts }
        end
        tabOpts = tabOpts or {}
        local tabName = tostring(tabOpts.Name or ("Tab " .. tostring(#tabs + 1)))
        local columns = tonumber(tabOpts.Columns) or 2
        if isMobile then
            columns = 1
        end

        local tabBtn = Services.Create("TextButton", {
            Name = "Tab_" .. tabName,
            BackgroundColor3 = themeMgr.Current.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 36),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = nextNavOrder(),
            ZIndex = 14,
            Parent = tabScroll,
        }, {
            Services.Corner(9),
        })

        local iconHolder = Services.Create("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 15,
            Parent = tabBtn,
        })
        local tabIcon = Icons.Render(iconHolder, tabOpts.Icon or "diamond", themeMgr.Current.TextDim, 14, 15)

        local tabTitle = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(34, 0),
            Size = UDim2.new(1, -68, 1, 0),
            Font = Enum.Font.GothamSemibold,
            Text = tabName,
            TextSize = 13,
            TextColor3 = themeMgr.Current.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 15,
            Parent = tabBtn,
        })

        local badge = Services.Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(0, 17),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = themeMgr.Current.Accent,
            BackgroundTransparency = 0.80,
            Font = Enum.Font.GothamBold,
            Text = tabOpts.Badge and tostring(tabOpts.Badge) or "",
            TextSize = 9,
            TextColor3 = themeMgr.Current.Accent,
            Visible = tabOpts.Badge ~= nil,
            ZIndex = 15,
            Parent = tabBtn,
        }, {
            Services.Corner(99),
            Services.Padding(0, 6, 0, 6),
        })
        themeMgr:Bind(badge, "BackgroundColor3", "Accent")
        themeMgr:Bind(badge, "TextColor3", "Accent")

        -- Tab Page Scroll
        local page = Services.Create("ScrollingFrame", {
            Name = "Page_" .. tabName,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = themeMgr.Current.Accent,
            BorderSizePixel = 0,
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 13,
            Parent = contentHost,
        }, {
            Services.Padding(16, 16, 20, 16),
        })
        themeMgr:Bind(page, "ScrollBarImageColor3", "Accent")

        -- Optional page header
        local headerH = 0
        if tabOpts.Title or tabOpts.Description then
            headerH = tabOpts.Description and 48 or 30
            local pHeader = Services.Create("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, headerH),
                ZIndex = 14,
                Parent = page,
            })
            local hTitle = Services.Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 22),
                Font = Enum.Font.GothamBold,
                Text = tostring(tabOpts.Title or tabName),
                TextSize = 18,
                TextColor3 = themeMgr.Current.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 14,
                Parent = pHeader,
            })
            themeMgr:Bind(hTitle, "TextColor3", "Text")
            if tabOpts.Description then
                local hDesc = Services.Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 23),
                    Size = UDim2.new(1, 0, 0, 16),
                    Font = Enum.Font.Gotham,
                    Text = tostring(tabOpts.Description),
                    TextSize = 12,
                    TextColor3 = themeMgr.Current.TextDim,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 14,
                    Parent = pHeader,
                })
                themeMgr:Bind(hDesc, "TextColor3", "TextDim")
            end
        end

        local colsWrap = Services.Create("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, headerH),
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 13,
            Parent = page,
        })

        local leftCol = Services.Create("Frame", {
            Name = "LeftColumn",
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = columns == 2 and UDim2.new(0.5, -6, 0, 0) or UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 13,
            Parent = colsWrap,
        }, {
            Services.ListLayout(12, Enum.FillDirection.Vertical),
        })

        local rightCol = nil
        if columns == 2 then
            rightCol = Services.Create("Frame", {
                Name = "RightColumn",
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0.5, -6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                ZIndex = 13,
                Parent = colsWrap,
            }, {
                Services.ListLayout(12, Enum.FillDirection.Vertical),
            })
        end

        local Tab = {
            Name = tabName,
            _button = tabBtn,
            _title = tabTitle,
            _icon = tabIcon,
            _badge = badge,
            _hasBadge = tabOpts.Badge ~= nil,
            _page = page,
            _sectionCount = 0,
            _defaultSection = nil,
        }

        tabBtn.MouseEnter:Connect(function()
            if activeTab ~= Tab then
                Animation.Tween(tabBtn, { BackgroundColor3 = themeMgr.Current.Surface, BackgroundTransparency = 0.45 }, "Fast")
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if activeTab ~= Tab then
                Animation.Tween(tabBtn, { BackgroundTransparency = 1 }, "Fast")
            end
        end)
        tabBtn.MouseButton1Click:Connect(function()
            selectTab(Tab)
        end)

        themeMgr:Listen(function(cur)
            local isAct = activeTab == Tab
            tabBtn.BackgroundColor3 = isAct and cur.Accent or cur.Surface
            tabBtn.BackgroundTransparency = isAct and 0.84 or 1
            tabTitle.TextColor3 = isAct and cur.Text or cur.TextMuted
            if tabIcon then
                if tabIcon:IsA("TextLabel") then
                    tabIcon.TextColor3 = isAct and cur.Accent or cur.TextDim
                elseif tabIcon:IsA("ImageLabel") then
                    tabIcon.ImageColor3 = isAct and cur.Accent or cur.TextDim
                end
            end
        end)

        tooltipMgr:Attach(tabBtn, function()
            return sidebarCollapsed and tabName or nil
        end)

        function Tab:SetBadge(val)
            if val == nil or val == "" then
                self._hasBadge = false
                badge.Visible = false
            else
                self._hasBadge = true
                badge.Text = tostring(val)
                badge.Visible = not sidebarCollapsed
            end
        end

        function Tab:Select()
            selectTab(self)
        end

        function Tab:AddSection(secOpts)
            if type(secOpts) == "string" then
                secOpts = { Name = secOpts }
            end
            secOpts = secOpts or {}
            local secName = tostring(secOpts.Name or "Section")
            self._sectionCount += 1

            local side = secOpts.Side
            local parentCol = leftCol
            if columns == 2 then
                if side == "Right" or side == "right" or side == 2 then
                    parentCol = rightCol
                elseif side == "Left" or side == "left" or side == 1 then
                    parentCol = leftCol
                else
                    parentCol = (self._sectionCount % 2 == 0) and rightCol or leftCol
                end
            end

            local card = Services.Create("Frame", {
                Name = "Section_" .. secName,
                BackgroundColor3 = themeMgr.Current.Surface,
                BackgroundTransparency = 0.12,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._sectionCount,
                ClipsDescendants = true,
                ZIndex = 14,
                Parent = parentCol,
            }, {
                Services.Corner(12),
            })
            themeMgr:Bind(card, "BackgroundColor3", "Surface")
            local secStroke = Services.Stroke(themeMgr.Current.Border, 1, themeMgr.Current.BorderTransparency)
            secStroke.Parent = card
            themeMgr:Bind(secStroke, "Color", "Border")

            local collapsed = secOpts.Collapsed == true
            local collapsible = secOpts.Collapsible == true

            local secHeader = Services.Create("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 38),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 15,
                Parent = card,
            })

            local accentDot = Services.Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(4, 14),
                BackgroundColor3 = themeMgr.Current.Accent,
                BorderSizePixel = 0,
                ZIndex = 16,
                Parent = secHeader,
            }, { Services.Corner(4) })
            themeMgr:Bind(accentDot, "BackgroundColor3", "Accent")

            local secTitle = Services.Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(24, 0),
                Size = UDim2.new(1, -56, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = secName,
                TextSize = 13,
                TextColor3 = themeMgr.Current.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 16,
                Parent = secHeader,
            })
            themeMgr:Bind(secTitle, "TextColor3", "Text")

            local chevHolder = nil
            if collapsible then
                local chevWrap = Services.Create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -12, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundTransparency = 1,
                    ZIndex = 16,
                    Parent = secHeader,
                })
                chevHolder = Icons.BuildChevron(chevWrap, themeMgr.Current.TextDim, 10, collapsed and "right" or "down")
            end

            local secBody = Services.Create("Frame", {
                Name = "Items",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 36),
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Visible = not collapsed,
                ZIndex = 15,
                Parent = card,
            }, {
                Services.Padding(2, 12, 12, 12),
                Services.ListLayout(8, Enum.FillDirection.Vertical),
            })

            if collapsible then
                secHeader.MouseButton1Click:Connect(function()
                    collapsed = not collapsed
                    secBody.Visible = not collapsed
                    if chevHolder then
                        Animation.Tween(chevHolder, { Rotation = collapsed and -90 or 0 }, "Fast")
                    end
                end)
            end

            local itemOrder = 0
            local ctx = {
                Tab = Tab,
                SectionName = secName,
                Theme = themeMgr,
                Config = configMgr,
                Flags = flags,
                Elements = elements,
                FlagChanged = flagChanged,
                Tooltip = tooltipMgr,
                KeybindHUD = keybindHUD,
                ColorPopover = colorPopover,
                DropdownController = dropdownController,
                Notify = notifyMgr,
                Maid = maid,
                SearchIndex = searchIndex,
                OnError = onCallbackError,
                NextOrder = function()
                    itemOrder += 1
                    return itemOrder
                end,
            }

            local Section = {
                Name = secName,
                Instance = card,
            }

            function Section:AddLabel(o) return Basic.AddLabel(secBody, ctx, o) end
            function Section:AddDivider(o) return Basic.AddDivider(secBody, ctx, o) end
            function Section:AddParagraph(o) return Basic.AddParagraph(secBody, ctx, o) end
            function Section:AddButton(o) return Basic.AddButton(secBody, ctx, o) end
            function Section:AddToggle(o) return Basic.AddToggle(secBody, ctx, o) end
            function Section:AddSlider(o) return Interactive.AddSlider(secBody, ctx, o) end
            function Section:AddDropdown(o) return Interactive.AddDropdown(secBody, ctx, o) end
            function Section:AddInput(o) return Interactive.AddInput(secBody, ctx, o) end
            function Section:AddKeybind(o) return Interactive.AddKeybind(secBody, ctx, o) end
            function Section:AddColorPicker(o) return Interactive.AddColorPicker(secBody, ctx, o) end
            function Section:AddProgressBar(o) return Extras.AddProgressBar(secBody, ctx, o) end
            function Section:AddStatCard(o) return Extras.AddStatCard(secBody, ctx, o) end
            function Section:AddSegmented(o) return Extras.AddSegmented(secBody, ctx, o) end

            return Section
        end

        -- Full Sub-Tabs inside a Tab (swaps entire dual-column section views smoothly)
        function Tab:AddSubTabs(subOpts)
            subOpts = subOpts or {}
            local names = subOpts.Tabs or subOpts.Options or { "General", "Advanced" }
            local bar = Services.Create("Frame", {
                Name = "SubTabBar",
                BackgroundColor3 = themeMgr.Current.Input,
                Size = UDim2.new(1, 0, 0, 34),
                ZIndex = 15,
                Parent = leftCol,
            }, {
                Services.Corner(9),
                Services.Padding(3, 3, 3, 3),
            })
            themeMgr:Bind(bar, "BackgroundColor3", "Input")
            Services.Stroke(themeMgr.Current.Border, 1, 0.90).Parent = bar

            local count = math.max(1, #names)
            local subPill = Services.Create("Frame", {
                Size = UDim2.new(1 / count, 0, 1, 0),
                Position = UDim2.fromScale(0, 0),
                BackgroundColor3 = themeMgr.Current.Accent,
                ZIndex = 16,
                Parent = bar,
            }, { Services.Corner(7) })
            themeMgr:Bind(subPill, "BackgroundColor3", "Accent")
            local subSpring = Animation.Spring.new(0, 380, 28, function(xs)
                subPill.Position = UDim2.fromScale(xs, 0)
            end)
            maid:Give(subSpring)

            local subWrap = Services.Create("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                ZIndex = 14,
                Parent = leftCol,
            })

            local subBtns = {}
            local subPages = {}
            local subAPIs = {}
            local activeIdx = 1

            local function selectSub(idx)
                activeIdx = idx
                subSpring:SetTarget((idx - 1) / count)
                for i, b in ipairs(subBtns) do
                    Animation.Tween(b, { TextColor3 = i == idx and Color3.fromRGB(255, 255, 255) or themeMgr.Current.TextMuted }, "Fast")
                end
                for i, pg in ipairs(subPages) do
                    pg.Visible = (i == idx)
                end
            end

            for i, sName in ipairs(names) do
                local btn = Services.Create("TextButton", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale((i - 1) / count, 0),
                    Size = UDim2.new(1 / count, 0, 1, 0),
                    Font = Enum.Font.GothamSemibold,
                    Text = tostring(sName),
                    TextSize = 11,
                    TextColor3 = i == 1 and Color3.fromRGB(255, 255, 255) or themeMgr.Current.TextMuted,
                    AutoButtonColor = false,
                    ZIndex = 17,
                    Parent = bar,
                })
                table.insert(subBtns, btn)

                local subBody = Services.Create("Frame", {
                    Name = "SubPage_" .. tostring(sName),
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Visible = (i == 1),
                    ZIndex = 14,
                    Parent = subWrap,
                }, {
                    Services.ListLayout(8, Enum.FillDirection.Vertical),
                })
                table.insert(subPages, subBody)

                local subOrder = 0
                local subCtx = {
                    Tab = Tab,
                    SectionName = tabName .. " / " .. tostring(sName),
                    Theme = themeMgr,
                    Config = configMgr,
                    Flags = flags,
                    Elements = elements,
                    FlagChanged = flagChanged,
                    Tooltip = tooltipMgr,
                    KeybindHUD = keybindHUD,
                    ColorPopover = colorPopover,
                    DropdownController = dropdownController,
                    Notify = notifyMgr,
                    Maid = maid,
                    SearchIndex = searchIndex,
                    OnError = onCallbackError,
                    NextOrder = function() subOrder += 1 return subOrder end,
                }
                local subAPI = {
                    Name = tostring(sName),
                    Select = function() selectSub(i) end,
                    AddLabel = function(_, o) return Basic.AddLabel(subBody, subCtx, o) end,
                    AddDivider = function(_, o) return Basic.AddDivider(subBody, subCtx, o) end,
                    AddParagraph = function(_, o) return Basic.AddParagraph(subBody, subCtx, o) end,
                    AddButton = function(_, o) return Basic.AddButton(subBody, subCtx, o) end,
                    AddToggle = function(_, o) return Basic.AddToggle(subBody, subCtx, o) end,
                    AddSlider = function(_, o) return Interactive.AddSlider(subBody, subCtx, o) end,
                    AddDropdown = function(_, o) return Interactive.AddDropdown(subBody, subCtx, o) end,
                    AddInput = function(_, o) return Interactive.AddInput(subBody, subCtx, o) end,
                    AddKeybind = function(_, o) return Interactive.AddKeybind(subBody, subCtx, o) end,
                    AddColorPicker = function(_, o) return Interactive.AddColorPicker(subBody, subCtx, o) end,
                    AddProgressBar = function(_, o) return Extras.AddProgressBar(subBody, subCtx, o) end,
                    AddStatCard = function(_, o) return Extras.AddStatCard(subBody, subCtx, o) end,
                    AddSegmented = function(_, o) return Extras.AddSegmented(subBody, subCtx, o) end,
                }
                subAPIs[tostring(sName)] = subAPI
                subAPIs[i] = subAPI

                btn.MouseButton1Click:Connect(function() selectSub(i) end)
            end

            return subAPIs
        end

        -- Direct Tab:AddX shortcuts delegate to a default section seamlessly
        local function ensureDefaultSection()
            if not Tab._defaultSection then
                Tab._defaultSection = Tab:AddSection({ Name = tabOpts.DefaultSectionName or tabName, Side = "Left" })
            end
            return Tab._defaultSection
        end

        function Tab:AddLabel(o) return ensureDefaultSection():AddLabel(o) end
        function Tab:AddDivider(o) return ensureDefaultSection():AddDivider(o) end
        function Tab:AddParagraph(o) return ensureDefaultSection():AddParagraph(o) end
        function Tab:AddButton(o) return ensureDefaultSection():AddButton(o) end
        function Tab:AddToggle(o) return ensureDefaultSection():AddToggle(o) end
        function Tab:AddSlider(o) return ensureDefaultSection():AddSlider(o) end
        function Tab:AddDropdown(o) return ensureDefaultSection():AddDropdown(o) end
        function Tab:AddInput(o) return ensureDefaultSection():AddInput(o) end
        function Tab:AddKeybind(o) return ensureDefaultSection():AddKeybind(o) end
        function Tab:AddColorPicker(o) return ensureDefaultSection():AddColorPicker(o) end
        function Tab:AddProgressBar(o) return ensureDefaultSection():AddProgressBar(o) end
        function Tab:AddStatCard(o) return ensureDefaultSection():AddStatCard(o) end
        function Tab:AddSegmented(o) return ensureDefaultSection():AddSegmented(o) end

        -- Sync icon button into Mobile Bottom Dock
        local dockBtn = Services.Create("TextButton", {
            BackgroundColor3 = themeMgr.Current.Accent,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(36, 32),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 41,
            Parent = mobileDock,
        }, { Services.Corner(8) })
        Icons.Render(dockBtn, tabOpts.Icon or "diamond", themeMgr.Current.TextMuted, 15, 42)
        dockBtn.MouseButton1Click:Connect(function()
            selectTab(Tab)
        end)
        Tab._dockBtn = dockBtn

        table.insert(tabs, Tab)
        if #tabs == 1 then
            selectTab(Tab)
        end
        return Tab
    end

    ----------------------------------------------------------------------------
    -- BUILT-IN ONE-LINE SETTINGS & CONFIGS TAB
    ----------------------------------------------------------------------------
    function Window:AddSettingsTab(tabName)
        local sTab = self:AddTab({
            Name = tabName or "Settings",
            Icon = "settings",
            Title = "Settings & Customization",
            Description = "Live themes, glass effects, keybinds, and JSON configs.",
        })

        local themeSec = sTab:AddSection({ Name = "Appearance", Side = "Left" })
        themeSec:AddDropdown({
            Name = "Theme Preset",
            Options = Themes.Order,
            Default = themeMgr.Name,
            Flag = "_AkyrisTheme",
            Callback = function(selected)
                themeMgr:SetTheme(selected, true)
            end,
        })
        themeSec:AddDropdown({
            Name = "Gradient Color (" .. tostring(#Themes.ColorOrder) .. ")",
            Options = Themes.ColorOrder,
            Default = Themes.ColorOrder[1],
            Searchable = true,
            Flag = "_AkyrisColorPreset",
            Tooltip = "Search across 54 handcrafted 3-stop gradient palettes",
            Callback = function(selected)
                themeMgr:SetColorPreset(selected)
            end,
        })
        themeSec:AddColorPicker({
            Name = "Custom Accent",
            Default = themeMgr.Current.Accent,
            Flag = "_AkyrisAccent",
            Callback = function(col)
                themeMgr:SetAccent(col)
            end,
        })
        themeSec:AddSlider({
            Name = "Glass Transparency",
            Min = 0,
            Max = 0.4,
            Increment = 0.01,
            Default = themeMgr.Current.GlassTransparency,
            Flag = "_AkyrisGlass",
            Callback = function(v)
                themeMgr:SetTransparency(v)
            end,
        })
        themeSec:AddSlider({
            Name = "UI Scale",
            Min = 0.75,
            Max = 1.30,
            Increment = 0.05,
            Default = Services.Round(userScale, 2),
            Suffix = "x",
            Flag = "_AkyrisScale",
            Callback = function(v)
                Window:SetScale(v)
            end,
        })
        themeSec:AddToggle({
            Name = "Ambient Glass Glow",
            Description = "Soft animated gradient orbs inside shell",
            Default = ambientEnabled,
            Flag = "_AkyrisAmbient",
            Callback = function(v)
                Window:SetAmbientGlow(v)
            end,
        })
        themeSec:AddToggle({
            Name = "Show Watermark",
            Description = "Floating FPS, ping, and clock bar",
            Default = watermarkVisible,
            Flag = "_AkyrisWatermark",
            Callback = function(v)
                Window:SetWatermark(v)
            end,
        })
        themeSec:AddToggle({
            Name = "Show Keybinds HUD",
            Description = "Floating overlay of active keybinds",
            Default = keybindHUD:IsVisible(),
            Flag = "_AkyrisKeybindHUD",
            Callback = function(v)
                Window:SetKeybindHUD(v)
            end,
        })
        themeSec:AddKeybind({
            Name = "Toggle Menu Key",
            Default = toggleKey,
            Flag = "_AkyrisToggleKey",
            ChangedCallback = function(k)
                toggleKey = k
            end,
        })

        local cfgSec = sTab:AddSection({ Name = "Config Manager", Side = "Right" })
        local cfgName = "default"
        local selectedCfg = ""

        cfgSec:AddInput({
            Name = "Config Name",
            Placeholder = "e.g. legit, rage, visual",
            Default = "default",
            Callback = function(txt)
                cfgName = txt ~= "" and txt or "default"
            end,
        })

        local cfgDropdown = cfgSec:AddDropdown({
            Name = "Saved Configs",
            Options = configMgr:List(),
            Placeholder = "No saved configs yet",
            AllowEmpty = true,
            Searchable = true,
            Callback = function(sel)
                selectedCfg = sel
                if sel ~= "" then
                    cfgName = sel
                end
            end,
        })

        local function refreshCfgList()
            local list = configMgr:List()
            cfgDropdown:Refresh(list, false)
        end

        cfgSec:AddButton({
            Name = "Save Config",
            Style = "primary",
            Icon = "save",
            Callback = function()
                local ok, name = configMgr:Save(cfgName)
                refreshCfgList()
                notifyMgr:Push({
                    Title = ok and "Config Saved" or "Save Failed",
                    Content = ok and ("Saved '" .. tostring(name) .. "' successfully.") or tostring(name),
                    Type = ok and "success" or "error",
                    Duration = 3,
                })
            end,
        })

        cfgSec:AddButton({
            Name = "Load Selected Config",
            Icon = "load",
            Callback = function()
                local target = selectedCfg ~= "" and selectedCfg or cfgName
                local ok, info = configMgr:Load(target)
                notifyMgr:Push({
                    Title = ok and "Config Loaded" or "Load Failed",
                    Content = ok and ("Applied " .. tostring(info) .. " settings from '" .. target .. "'.") or tostring(info),
                    Type = ok and "success" or "error",
                    Duration = 3,
                })
            end,
        })

        cfgSec:AddButton({
            Name = "Set as Auto-Load",
            Icon = "zap",
            Callback = function()
                local target = selectedCfg ~= "" and selectedCfg or cfgName
                local ok, name = configMgr:SetAutoLoad(target)
                notifyMgr:Push({
                    Title = "Auto-Load Updated",
                    Content = ok and ("'" .. name .. "' will load automatically.") or "Failed to set auto-load.",
                    Type = "info",
                    Duration = 3,
                })
            end,
        })

        cfgSec:AddButton({
            Name = "Export JSON to Clipboard",
            Icon = "copy",
            Callback = function()
                local ok = configMgr:ExportToClipboard()
                notifyMgr:Push({
                    Title = "Export Config",
                    Content = ok and "Copied JSON config to clipboard." or "Clipboard API unavailable in this environment.",
                    Type = ok and "success" or "warning",
                    Duration = 3,
                })
            end,
        })
        cfgSec:AddButton({
            Name = "Import JSON from Clipboard",
            Icon = "load",
            Callback = function()
                local ok, info = configMgr:ImportFromClipboard()
                notifyMgr:Push({
                    Title = ok and "Config Imported" or "Import Failed",
                    Content = ok and ("Applied " .. tostring(info) .. " settings from clipboard.") or tostring(info),
                    Type = ok and "success" or "error",
                    Duration = 3,
                })
            end,
        })

        cfgSec:AddButton({
            Name = "Reset to Defaults",
            Description = "Restores all hub settings to default values",
            Icon = "refresh",
            Callback = function()
                Window:Dialog({
                    Title = "Reset All Settings?",
                    Content = "Every registered Akyris Hub flag will be restored to its default value.",
                    Buttons = {
                        { Text = "Cancel", Style = "default" },
                        {
                            Text = "Reset",
                            Style = "danger",
                            Callback = function()
                                local ok, count = configMgr:ResetToDefaults(false)
                                notifyMgr:Push({
                                    Title = "Defaults Restored",
                                    Content = string.format("Reset %d settings back to default.", count or 0),
                                    Type = ok and "info" or "error",
                                    Duration = 3,
                                })
                            end,
                        },
                    },
                })
            end,
        })

        cfgSec:AddButton({
            Name = "Delete Config",
            Style = "danger",
            Icon = "trash",
            Callback = function()
                local target = selectedCfg ~= "" and selectedCfg or cfgName
                local ok, name = configMgr:Delete(target)
                refreshCfgList()
                notifyMgr:Push({
                    Title = ok and "Config Deleted" or "Delete Failed",
                    Content = ok and ("Removed '" .. tostring(name) .. "'.") or tostring(name),
                    Type = ok and "warning" or "error",
                    Duration = 3,
                })
            end,
        })

        local sysSec = sTab:AddSection({ Name = "Session", Side = "Left" })
        sysSec:AddButton({
            Name = "Hold to Unload Akyris Hub",
            Description = "Cleanly disconnects all listeners & removes UI",
            Style = "danger",
            HoldDuration = 1.0,
            Icon = "power",
            Callback = function()
                Window:Destroy()
            end,
        })

        return sTab
    end

    ----------------------------------------------------------------------------
    -- BUILT-IN ONE-LINE CHANGELOG / UPDATE LOG TAB
    ----------------------------------------------------------------------------
    function Window:AddChangelogTab(entries, tabName)
        entries = entries or {
            {
                Version = "v1.0",
                Date = "Internal Release",
                Badge = "LATEST",
                Notes = {
                    "Initial private Akyris Hub UI framework (v1.0)",
                    "Damped spring physics, 6 live themes, Ctrl+K Command Palette",
                    "Inline Toggle Keybind & floating HSV+Alpha ColorPicker popover",
                    "Reactive DependsOn visibility, Keybinds HUD, collapsible sidebar rail",
                    "Sub-Tabs, ProgressBar, StatCard, Segmented, Splash Loader & Mobile Dock",
                    "JSON Config Manager with Alpha persistence, Import/Export & Reset",
                },
            },
        }
        local cTab = self:AddTab({
            Name = tabName or "Changelog",
            Icon = "clock",
            Title = "Akyris Hub Changelog",
            Description = "Internal release notes and module status.",
            Columns = 1,
        })
        for _, entry in ipairs(entries) do
            local sec = cTab:AddSection({ Name = tostring(entry.Version or "v1.0") .. (entry.Date and ("  —  " .. tostring(entry.Date)) or "") })
            local bodyLines = {}
            for _, line in ipairs(entry.Notes or {}) do
                table.insert(bodyLines, "• " .. tostring(line))
            end
            sec:AddParagraph({
                Title = entry.Title or "Changes",
                Badge = entry.Badge,
                Content = table.concat(bodyLines, "\n"),
            })
        end
        return cTab
    end

    function Window:Destroy()
        if destroyed then
            return
        end
        destroyed = true
        self.OnDestroy:Fire()
        setBlur(false)
        local store = getGlobalStore()
        if store._AKYRIS_UI_ACTIVE == self then
            store._AKYRIS_UI_ACTIVE = nil
        end
        maid:Clean()
        Animation.StopAll()
    end

    function Window:GetFlag(flag)
        return flags[flag]
    end

    function Window:LoadAutoConfig()
        local autoName = configMgr:GetAutoLoad()
        if autoName then
            local ok, count = configMgr:Load(autoName)
            if ok then
                notifyMgr:Push({
                    Title = "Auto-Loaded Config",
                    Content = string.format("Loaded '%s' (%d settings).", autoName, count or 0),
                    Type = "info",
                    Duration = 3.2,
                })
            end
        end
    end

    -- Register active singleton
    if singleton then
        getGlobalStore()._AKYRIS_UI_ACTIVE = Window
    end

    -- Smooth entrance animation!
    windowScale.Scale = userScale * 0.89
    Animation.Tween(windowScale, { Scale = userScale }, 0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    setBlur(true)

    -- Expose drag controller helper
    Window.SetPosition = function(_, pos, instant)
        dragCtrl.SetPosition(pos, instant)
    end

    applyResponsiveLayout()
    return Window
end

function Akyris:ShowLoader(opts)
    local parent = Services.GetGuiParent()
    if not parent then return end
    local sg = Services.Create("ScreenGui", {
        Name = Services.RandomName("AkyrisLoader_"),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 250,
        Parent = parent,
    })
    local tm = Themes.CreateManager((opts and opts.Theme) or "Obsidian Glass")
    Loader.Show(sg, tm, opts)
    tm:Destroy()
    sg:Destroy()
end

function Akyris:Notify(opts)
    local store = getGlobalStore()
    if store._AKYRIS_UI_ACTIVE then
        return store._AKYRIS_UI_ACTIVE:Notify(opts)
    end
    return nil
end

function Akyris:Unload()
    local store = getGlobalStore()
    if store._AKYRIS_UI_ACTIVE then
        store._AKYRIS_UI_ACTIVE:Destroy()
    end
end

return Akyris
