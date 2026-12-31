--[[
    Akyris Hub UI v1.0 — Minimal Game Module Template (Private — Akyris Hub Only)
    Universal executor-safe loader (zero readfile required).
    Duplicate this file to start a new Akyris Hub game script quickly.
]]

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
    Theme = "Obsidian Glass", -- 64 presets searchable inside Settings
    ToggleKey = Enum.KeyCode.RightShift,
    Watermark = true,
    KeybindHUD = false,
    Blur = true,
    AmbientGlow = true,
    ConfigFolder = "AkyrisHub/GameName",
    Loader = { Enabled = true, Title = "Akyris Hub", Subtitle = "v1.0", StepDelay = 0.22 },
})

if not Window then return end

Window:AddCategory("Main")
local MainTab = Window:AddTab({ Name = "Main", Icon = "dashboard", Title = "Game Module", Description = "Akyris Hub v1.0" })
local Sec = MainTab:AddSection({ Name = "Features", Side = "Left" })

Sec:AddToggle({
    Name = "Auto Feature",
    Default = false,
    Flag = "AutoFeature",
    Callback = function(state)
        -- Put feature logic here
    end,
})

Window:AddCategory("System")
Window:AddSettingsTab("Settings")
Window:LoadAutoConfig()

Window:Notify({ Title = "Akyris Hub", Content = "Loaded successfully.", Type = "success", Duration = 3 })
