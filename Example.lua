--[[
    Akyris UI — Full Showcase Example
    Demonstrates every component, live theme switching, Command Palette (Ctrl+K),
    notifications, dialogs, watermark, key system (optional), and Config Manager.
]]

local Akyris = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/XxDEMONxX-lab/Akyris-UI/main/AkyrisUI.lua"
))()

local Window = Akyris:CreateWindow({
    Name = "Akyris UI",
    Subtitle = "v2.0",
    Theme = "Obsidian Glass", -- Obsidian Glass | Cyber Violet | Midnight Ocean | Emerald Frost | Crimson Core | Solar Light
    Size = Vector2.new(780, 520),
    ToggleKey = Enum.KeyCode.RightShift,
    Watermark = true,
    Blur = true,
    AmbientGlow = true,
    ConfigFolder = "AkyrisUI/Showcase",
    -- Optional Key System (set Enabled = true to preview!)
    KeySystem = {
        Enabled = false,
        Title = "Akyris Access",
        Subtitle = "Enter demo key to launch hub",
        Note = "Demo Key: AKYRIS-2026",
        Keys = { "AKYRIS-2026" },
        SaveKey = true,
        KeyLink = "https://github.com/XxDEMONxX-lab/Akyris-UI",
    },
})

if not Window then
    return
end

-- Sidebar categories keep large scripts crystal-clear
Window:AddCategory("Main")

local HomeTab = Window:AddTab({
    Name = "Dashboard",
    Icon = "dashboard",
    Title = "Welcome to Akyris UI",
    Description = "Press Ctrl+K to search any feature, or RightShift to toggle the menu.",
    Badge = "NEW",
})

local InfoSec = HomeTab:AddSection({ Name = "Overview", Side = "Left" })
InfoSec:AddParagraph({
    Title = "Glassmorphic Engine",
    Badge = "v2.0",
    Content = "Powered by a real <b>damped spring physics engine</b> that automatically sleeps at idle for <b>0% background CPU usage</b>.",
})
InfoSec:AddParagraph({
    Title = "Repository",
    Content = "Copy the raw loadstring URL to share or deploy Akyris UI anywhere.",
    CopyText = "https://raw.githubusercontent.com/XxDEMONxX-lab/Akyris-UI/main/AkyrisUI.lua",
})

local QuickSec = HomeTab:AddSection({ Name = "Quick Actions", Side = "Right" })
QuickSec:AddButton({
    Name = "Launch Toast Notification",
    Description = "Spring slide-in glass alert with countdown bar",
    Style = "primary",
    Icon = "bell",
    Callback = function()
        Window:Notify({
            Title = "Akyris Ready",
            Content = "All modules initialized smoothly with <b>zero errors</b>.",
            Type = "success",
            Duration = 4,
            Action = {
                Text = "Nice!",
                Callback = function()
                    Window:Notify({
                        Title = "Action Triggered",
                        Content = "Notification action button works seamlessly.",
                        Type = "info",
                        Duration = 2.5,
                    })
                end,
            },
        })
    end,
})

QuickSec:AddButton({
    Name = "Open Confirmation Dialog",
    Description = "Animated blurred modal with custom actions",
    Icon = "layers",
    Callback = function()
        Window:Dialog({
            Title = "Reset Workspace?",
            Content = "This demonstrates Akyris UI's spring-animated modal dialog overlay.",
            Buttons = {
                { Text = "Cancel", Style = "default" },
                {
                    Text = "Confirm",
                    Style = "primary",
                    Callback = function()
                        Window:Notify({
                            Title = "Confirmed",
                            Content = "Dialog callback executed!",
                            Type = "success",
                            Duration = 3,
                        })
                    end,
                },
            },
        })
    end,
})

QuickSec:AddButton({
    Name = "Hold to Trigger Danger Action",
    Description = "Hold for 1.2s to confirm safely",
    Style = "danger",
    HoldDuration = 1.2,
    Icon = "shield",
    Callback = function()
        Window:Notify({
            Title = "Confirmed",
            Content = "Hold-to-confirm action completed!",
            Type = "warning",
            Duration = 3,
        })
    end,
})

--------------------------------------------------------------------------------
Window:AddCategory("Modules")

local PlayerTab = Window:AddTab({
    Name = "Player",
    Icon = "player",
    Title = "Player Controls",
    Description = "Smooth spring toggles, sliders with editable input boxes, and keybinds.",
})

local MoveSec = PlayerTab:AddSection({ Name = "Movement", Side = "Left", Collapsible = true })
MoveSec:AddToggle({
    Name = "Speed Boost",
    Description = "Applies custom WalkSpeed smoothly",
    Default = false,
    Flag = "SpeedEnabled",
    Callback = function(state)
        Window:Notify({
            Title = "Speed Boost",
            Content = state and "Enabled" or "Disabled",
            Type = state and "success" or "info",
            Duration = 2,
        })
    end,
})
MoveSec:AddSlider({
    Name = "Walk Speed",
    Min = 16,
    Max = 150,
    Increment = 1,
    Default = 24,
    Suffix = " ws",
    Flag = "WalkSpeed",
    Callback = function(val)
        -- Connect to Humanoid.WalkSpeed here
    end,
})
MoveSec:AddSlider({
    Name = "Jump Power",
    Min = 50,
    Max = 200,
    Increment = 2.5,
    Default = 50,
    Flag = "JumpPower",
    Callback = function(val) end,
})
MoveSec:AddKeybind({
    Name = "Fly Toggle Key",
    Default = Enum.KeyCode.F,
    Mode = "Toggle",
    Flag = "FlyKey",
    Callback = function(active)
        Window:Notify({
            Title = "Fly Keybind",
            Content = active and "Fly ON" or "Fly OFF",
            Type = "info",
            Duration = 1.8,
        })
    end,
})

local FilterSec = PlayerTab:AddSection({ Name = "Targeting & Filters", Side = "Right" })
FilterSec:AddDropdown({
    Name = "Target Priority",
    Options = { "Closest", "Lowest Health", "Highest Threat", "Crosshair FOV", "Random" },
    Default = "Closest",
    Flag = "TargetPriority",
    Callback = function(val) end,
})
FilterSec:AddDropdown({
    Name = "Ignore List (Searchable)",
    Options = { "Teammates", "Friends", "ForceField", "Ragdolled", "Invisible", "NPCs", "Bosses", "Vehicles" },
    Multi = true,
    Default = { "Teammates", "ForceField" },
    Flag = "IgnoreFlags",
    Callback = function(selectedList) end,
})
FilterSec:AddInput({
    Name = "Custom Target Name",
    Placeholder = "Enter username...",
    Flag = "CustomTarget",
    Callback = function(txt) end,
})

local VisualsTab = Window:AddTab({
    Name = "Visuals",
    Icon = "eye",
    Title = "Visuals & Color Engine",
    Description = "Built-in HSV square color pickers with hex input & rainbow mode.",
})

local ColorSec = VisualsTab:AddSection({ Name = "Highlight Colors", Side = "Left" })
ColorSec:AddColorPicker({
    Name = "Primary ESP Color",
    Default = Color3.fromRGB(139, 92, 246),
    Flag = "EspPrimary",
    Callback = function(col) end,
})
ColorSec:AddColorPicker({
    Name = "Tracer Accent",
    Default = Color3.fromRGB(56, 189, 248),
    Flag = "TracerColor",
    Callback = function(col) end,
})

local StyleSec = VisualsTab:AddSection({ Name = "Overlays", Side = "Right" })
StyleSec:AddToggle({ Name = "Box Overlay", Default = true, Flag = "EspBox" })
StyleSec:AddToggle({ Name = "Name Tags", Default = true, Flag = "EspNames" })
StyleSec:AddToggle({ Name = "Health Bar", Default = false, Flag = "EspHealth" })
StyleSec:AddDivider({ Text = "Style" })
StyleSec:AddSlider({
    Name = "Render Distance",
    Min = 100,
    Max = 2500,
    Increment = 50,
    Default = 1000,
    Suffix = "m",
    Flag = "RenderDist",
})

--------------------------------------------------------------------------------
Window:AddCategory("System")

-- Built-in one-line Settings & Config Manager tab!
Window:AddSettingsTab("Settings")

-- Auto-load saved config if user configured one
Window:LoadAutoConfig()

Window:Notify({
    Title = "Akyris UI Loaded",
    Content = "Welcome! Press <b>Ctrl+K</b> for Command Palette or <b>RightShift</b> to toggle.",
    Type = "success",
    Duration = 5,
})
