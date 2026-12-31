--[[
    Akyris Hub UI v1.0 — Internal Showcase Script (Private — Akyris Hub Only)
    Roblox Lua / Luau only. Demonstrates every v1.0 feature:
      • Animated Splash / Hub Loader
      • Inline Toggle Keybind & floating HSV+Alpha ColorPicker Popover
      • Reactive DependsOn visibility & global OnFlagChanged
      • Full Tab Sub-Tabs (swappable section views)
      • Floating Active Keybinds HUD & Collapsible Icon-Only Sidebar Rail
      • Auto-close click-outside Dropdowns
      • Responsive Mobile Bottom Tab Dock (< 700px width)
      • ProgressBar, StatCard, Segmented control, Hover Tooltips
      • Command Palette (Ctrl+K) with smooth auto-scroll & pulse highlight
      • JSON Config Save/Load/Auto-Load/Export/Import/Alpha/Reset to Defaults
      • Built-in ChangelogTab & SettingsTab
]]

-- Universal loader across all Roblox executors (zero readfile required!)
-- Note: Since XxDEMONxX-lab/Akyris-UI is private, point UI_URL to your private/authenticated endpoint.
local UI_URL = "https://raw.githubusercontent.com/XxDEMONxX-lab/Akyris-UI/main/AkyrisUI.min.lua"

local function loadAkyris(url)
    local ok, source = pcall(function() return game:HttpGet(url) end)
    if not ok or type(source) ~= "string" or #source == 0 then
        local req = request or http_request or (type(syn) == "table" and syn.request) or (type(fluxus) == "table" and fluxus.request)
        if type(req) == "function" then
            local rOk, res = pcall(req, { Url = url, Method = "GET" })
            if rOk and type(res) == "table" and type(res.Body) == "string" then
                source = res.Body
            end
        end
    end
    assert(type(source) == "string" and #source > 0, "[Akyris Hub] Failed to fetch UI source.")
    local chunk, err = loadstring(source)
    assert(type(chunk) == "function", "[Akyris Hub] Compile error: " .. tostring(err))
    return chunk()
end

local Akyris = loadAkyris(UI_URL)

local Window = Akyris:CreateWindow({
    Name = "Akyris Hub",
    Subtitle = "v1.0",
    Theme = "Obsidian Glass", -- 64 full theme presets (Obsidian Glass, Dracula, Tokyo Night, Nord Frost, Catppuccin Mocha, Solar Light, etc.)
    Size = Vector2.new(790, 525),
    ToggleKey = Enum.KeyCode.RightShift,
    Watermark = true,
    KeybindHUD = true,
    Blur = true,
    AmbientGlow = true,
    ConfigFolder = "AkyrisHub/InternalDemo",
    Loader = {
        Enabled = true,
        Title = "Akyris Hub",
        Subtitle = "v1.0",
        StepDelay = 0.28,
        Steps = {
            "Initializing Akyris Hub core...",
            "Detecting game environment...",
            "Loading saved configuration...",
            "Ready.",
        },
    },
})

if not Window then
    return
end

Window:AddCategory("Hub")

local HomeTab = Window:AddTab({
    Name = "Dashboard",
    Icon = "dashboard",
    Title = "Akyris Hub",
    Description = "Internal Roblox Luau engine — Ctrl+K to search, « to collapse sidebar.",
    Badge = "v1.0",
})

local StatsSec = HomeTab:AddSection({ Name = "Session Telemetry", Side = "Left" })
StatsSec:AddStatCard({
    Name = "Session Uptime",
    Value = "00:14:22",
    Delta = "LIVE",
    Icon = "clock",
})
local Progress = StatsSec:AddProgressBar({
    Name = "Farm Goal Progress",
    Value = 68,
    Max = 100,
    ShowPercent = true,
    Tooltip = "Live progress bar with damped spring fill animation",
})

local ActionsSec = HomeTab:AddSection({ Name = "Quick Actions", Side = "Right" })
ActionsSec:AddButton({
    Name = "Advance Progress +10%",
    Style = "primary",
    Icon = "zap",
    Tooltip = "Increments the spring ProgressBar live",
    Callback = function()
        local cur, mx = Progress:Get()
        Progress:Set((cur + 10) > mx and 0 or (cur + 10), mx)
    end,
})
ActionsSec:AddButton({
    Name = "Send Test Toast",
    Icon = "bell",
    Callback = function()
        Window:Notify({
            Title = "Akyris Hub",
            Content = "Internal modules loaded cleanly.",
            Type = "success",
            Duration = 3.5,
        })
    end,
})
ActionsSec:AddButton({
    Name = "Hold to Confirm Reset",
    Style = "danger",
    HoldDuration = 1.0,
    Icon = "shield",
    Callback = function()
        Progress:Set(0, 100)
        Window:Notify({ Title = "Reset", Content = "Progress reset to 0%.", Type = "warning", Duration = 2.5 })
    end,
})

Window:AddCategory("Modules")

local PlayerTab = Window:AddTab({
    Name = "Player",
    Icon = "player",
    Title = "Player Controls",
    Description = "Sub-tabs, inline keybind pills, and reactive DependsOn visibility.",
})

-- Full Sub-Tabs inside a Tab!
local Sub = PlayerTab:AddSubTabs({ Tabs = { "Movement", "Misc" } })
local SpeedToggle = Sub.Movement:AddToggle({
    Name = "Speed Boost",
    Description = "Reveals WalkSpeed slider when enabled",
    Default = true,
    Flag = "SpeedEnabled",
    Tooltip = "Toggle custom WalkSpeed & auto-reveal slider below",
})
SpeedToggle:AddKeybind({ Default = Enum.KeyCode.G, Mode = "Toggle", Flag = "SpeedKey" })

Sub.Movement:AddSlider({
    Name = "Walk Speed",
    Min = 16,
    Max = 150,
    Increment = 1,
    Default = 32,
    Suffix = " ws",
    Flag = "WalkSpeed",
    DependsOn = { Flag = "SpeedEnabled", Value = true },
    Tooltip = "Hidden automatically whenever Speed Boost is OFF",
})
Sub.Misc:AddToggle({ Name = "Anti-AFK", Default = true, Flag = "AntiAFK" })
Sub.Misc:AddToggle({ Name = "Auto-Reconnect", Default = false, Flag = "AutoReconnect" })

local ModeSec = PlayerTab:AddSection({ Name = "Targeting Mode", Side = "Right" })
ModeSec:AddSegmented({
    Name = "Priority Mode",
    Options = { "Legit", "Semi", "Max" },
    Default = "Legit",
    Flag = "PriorityMode",
})
ModeSec:AddDropdown({
    Name = "Ignore List",
    Options = { "Teammates", "Friends", "ForceField", "Ragdolled", "Invisible", "NPCs", "Bosses" },
    Multi = true,
    Default = { "Teammates" },
    Flag = "IgnoreFlags",
})

local VisualsTab = Window:AddTab({
    Name = "Visuals",
    Icon = "eye",
    Title = "Visuals & Color Engine",
    Description = "Floating HSV+Alpha popovers & JSON Alpha persistence.",
})

local EspSec = VisualsTab:AddSection({ Name = "Overlays", Side = "Left" })
local BoxToggle = EspSec:AddToggle({ Name = "Box Overlay", Default = true, Flag = "EspBox" })
BoxToggle:AddColorPicker({ Default = Color3.fromRGB(139, 92, 246), DefaultAlpha = 0.9, Flag = "EspBoxColor" })

local TracerToggle = EspSec:AddToggle({ Name = "Tracers", Default = false, Flag = "EspTracers" })
TracerToggle:AddColorPicker({ Default = Color3.fromRGB(56, 189, 248), DefaultAlpha = 0.75, Flag = "TracerColor" })
TracerToggle:AddKeybind({ Default = Enum.KeyCode.V, Mode = "Toggle", Flag = "TracerKey" })

local ColorSec = VisualsTab:AddSection({ Name = "Full Color Picker", Side = "Right" })
ColorSec:AddColorPicker({
    Name = "Highlight Fill (HSV + Alpha)",
    Default = Color3.fromRGB(139, 92, 246),
    Alpha = true,
    DefaultAlpha = 0.75,
    Flag = "HighlightFill",
    Callback = function(col, alpha)
        -- Persists color + alpha automatically in JSON configs!
    end,
})

Window:AddCategory("System")
Window:AddChangelogTab()
Window:AddSettingsTab("Settings")
Window:LoadAutoConfig()

Window:Notify({
    Title = "Akyris Hub v1.0 Ready",
    Content = "Press <b>Ctrl+K</b> for Command Palette or <b>RightShift</b> to toggle.",
    Type = "success",
    Duration = 4,
})
