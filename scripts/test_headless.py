#!/usr/bin/env python3
"""Headless mock-Roblox runtime test runner for Akyris Hub UI (v1.0)."""

from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent.parent
BUNDLE = ROOT / "AkyrisUI.min.lua"

MOCK_PREFIX = r"""
local function makeSignal()
    local listeners = {}
    local sig = {}
    function sig:Connect(fn)
        local conn = { Connected = true }
        table.insert(listeners, { fn = fn, conn = conn })
        function conn:Disconnect() self.Connected = false end
        return conn
    end
    function sig:Once(fn)
        local c
        c = self:Connect(function(...) c:Disconnect() fn(...) end)
        return c
    end
    function sig:Fire(...)
        for _, l in ipairs(table.clone(listeners)) do
            if l.conn.Connected then l.fn(...) end
        end
    end
    return sig
end
local function mockTypeof(v)
    if type(v) == "table" and v.__typeof then return v.__typeof end
    return type(v)
end
local Vector2MT = {}
Vector2MT.__index = function(s, k)
    if k == "Magnitude" then return math.sqrt(s.X*s.X + s.Y*s.Y) end
    return rawget(Vector2MT, k)
end
Vector2MT.__sub = function(a,b) return setmetatable({__typeof="Vector2", X=a.X-b.X, Y=a.Y-b.Y}, Vector2MT) end
Vector2MT.__add = function(a,b) return setmetatable({__typeof="Vector2", X=a.X+b.X, Y=a.Y+b.Y}, Vector2MT) end
local Vector2 = { new = function(x,y) return setmetatable({__typeof="Vector2", X=x or 0, Y=y or 0}, Vector2MT) end }
local Color3MT = {}
Color3MT.__index = Color3MT
function Color3MT:ToHSV()
    local r,g,b = self.R, self.G, self.B
    local mx,mn = math.max(r,g,b), math.min(r,g,b)
    local d = mx - mn
    local h = 0
    if d ~= 0 then
        if mx == r then h = ((g-b)/d)%6 elseif mx == g then h = (b-r)/d+2 else h = (r-g)/d+4 end
        h = h/6
    end
    return h, mx==0 and 0 or d/mx, mx
end
local Color3 = {}
Color3.new = function(r,g,b) return setmetatable({__typeof="Color3", R=r or 0, G=g or 0, B=b or 0}, Color3MT) end
Color3.fromRGB = function(r,g,b) return Color3.new((r or 0)/255,(g or 0)/255,(b or 0)/255) end
Color3.fromHSV = function(h,s,v)
    h=(h%1)*6 local i=math.floor(h) local f=h-i local p=v*(1-s) local q=v*(1-s*f) local t=v*(1-s*(1-f))
    if i==0 then return Color3.new(v,t,p) elseif i==1 then return Color3.new(q,v,p)
    elseif i==2 then return Color3.new(p,v,t) elseif i==3 then return Color3.new(p,q,v)
    elseif i==4 then return Color3.new(t,p,v) else return Color3.new(v,p,q) end
end
local UDim = { new = function(s,o) return {__typeof="UDim", Scale=s or 0, Offset=o or 0} end }
local UDim2 = {
    new = function(sx,ox,sy,oy) return {__typeof="UDim2", X=UDim.new(sx,ox), Y=UDim.new(sy,oy)} end,
    fromOffset = function(ox,oy) return {__typeof="UDim2", X=UDim.new(0,ox), Y=UDim.new(0,oy)} end,
    fromScale = function(sx,sy) return {__typeof="UDim2", X=UDim.new(sx,0), Y=UDim.new(sy,0)} end,
}
local Enum = setmetatable({}, { __index = function(_,en) return setmetatable({}, { __index = function(_,it) return {__typeof="EnumItem", EnumType=en, Name=it} end }) end })
local ColorSequenceKeypoint = { new = function(t,c) return {Time=t,Value=c} end }
local ColorSequence = { new = function(k) return {Keypoints=k} end }
local NumberSequenceKeypoint = { new = function(t,v) return {Time=t,Value=v} end }
local NumberSequence = { new = function(k) return {Keypoints=k} end }
local TweenInfo = { new = function(...) return {...} end }
local instances = 0
local function newInstance(cn)
    instances += 1
    local props = { ClassName=cn, Name=cn, AbsolutePosition=Vector2.new(100,100), AbsoluteSize=Vector2.new(200,40), Position=UDim2.fromOffset(0,0), Size=UDim2.fromOffset(100,30), AnchorPoint=Vector2.new(0,0), Visible=true, ZIndex=1, Text="", BackgroundTransparency=0, BackgroundColor3=Color3.new(0,0,0), ImageColor3=Color3.new(1,1,1), TextColor3=Color3.new(1,1,1), Color=Color3.new(1,1,1), Transparency=0, Thickness=1, Rotation=0, Scale=1, CanvasPosition=Vector2.new(0,0) }
    local ch, ps, es = {}, {}, { InputBegan=makeSignal(), InputChanged=makeSignal(), InputEnded=makeSignal(), MouseButton1Click=makeSignal(), MouseEnter=makeSignal(), MouseLeave=makeSignal(), Focused=makeSignal(), FocusLost=makeSignal() }
    local obj
    obj = setmetatable({__typeof="Instance", __children=ch}, {
        __index = function(_, k)
            if es[k] then return es[k] end
            if k == "GetChildren" then return function() return table.clone(ch) end end
            if k == "FindFirstChildOfClass" then return function(_,n) for _,c in ipairs(ch) do if c.ClassName==n then return c end end return nil end end
            if k == "WaitForChild" then return function() return newInstance("PlayerGui") end end
            if k == "IsA" then return function(_,n) return props.ClassName==n or n=="GuiObject" or n=="Instance" end end
            if k == "GetPropertyChangedSignal" then return function(_,p) ps[p]=ps[p] or makeSignal() return ps[p] end end
            if k == "CaptureFocus" then return function() end end
            if k == "Destroy" then return function() props.Parent=nil for _,c in ipairs(table.clone(ch)) do c:Destroy() end table.clear(ch) end end
            return props[k]
        end,
        __newindex = function(_, k, v)
            if k == "Parent" then props.Parent=v if v and type(v)=="table" and v.__children then table.insert(v.__children, obj) end return end
            props[k]=v if ps[k] then ps[k]:Fire() end
        end,
    })
    return obj
end
local Instance = { new = newInstance }
local renderStepped, heartbeat, inputBegan, inputChanged, inputEnded = makeSignal(), makeSignal(), makeSignal(), makeSignal(), makeSignal()
local services = {
    Players = { LocalPlayer={UserId=1, Name="Demon", DisplayName="Demon"}, GetUserThumbnailAsync=function() return "rbxthumb://ok" end },
    TweenService = { Create=function(_,o,_,pr) local c=makeSignal() return { Play=function() for k,v in pairs(pr) do pcall(function() o[k]=v end) end c:Fire() end, Cancel=function() end, Completed=c } end },
    UserInputService = { TouchEnabled=false, KeyboardEnabled=true, InputBegan=inputBegan, InputChanged=inputChanged, InputEnded=inputEnded, IsKeyDown=function() return false end, GetMouseLocation=function() return Vector2.new(300,300) end },
    RunService = { RenderStepped=renderStepped, Heartbeat=heartbeat },
    HttpService = {
        JSONEncode = function(_,tbl) return '{"flags":{"SpeedEnabled":false,"WalkSpeed":66}}' end,
        JSONDecode = function(_,str)
            return {
                flags = {
                    SpeedEnabled = false,
                    WalkSpeed = 66,
                    FillCol = { __type = "Color3A", r = 0.2, g = 0.8, b = 0.9, a = 0.45 },
                }
            }
        end,
    },
    Lighting = newInstance("Lighting"),
    CoreGui = newInstance("CoreGui"),
    Stats = { Network={ ServerStatsItem={ ["Data Ping"]={ GetValue=function() return 38 end } } } },
}
local game = { GetService = function(_, n) return services[n] or newInstance(n) end }
local workspace = { CurrentCamera = { ViewportSize = Vector2.new(1280, 720), GetPropertyChangedSignal = function() return makeSignal() end } }
local task = { spawn=function(fn,...) fn(...) end, defer=function(fn,...) fn(...) end, delay=function() end, wait=function() end }
local typeof = mockTypeof
local warn = function(...) error("Unexpected warning: " .. tostring(...)) end
local _G = {}
local function loadAkyris()
"""

TEST_BODY = r"""
end
local Akyris = loadAkyris()
assert(Akyris.Version == "1.0", "Expected Version 1.0, got: " .. tostring(Akyris.Version))

-- Exercise Loader + Window creation
local win = Akyris:CreateWindow({
    Name = "Akyris Hub",
    Subtitle = "v1.0",
    Theme = "Obsidian Glass",
    Watermark = true,
    KeybindHUD = true,
    Loader = { Enabled = true, Steps = { "Boot...", "Ready." }, StepDelay = 0.01 },
})
assert(win ~= nil, "Window must be created")

local flagEvents = 0
win.OnFlagChanged:Connect(function() flagEvents += 1 end)

local tab = win:AddTab({ Name = "Main", Icon = "dashboard", Badge = "v1.0" })
local sec = tab:AddSection({ Name = "Core", Side = "Left" })

-- Sub-Tabs
local subs = tab:AddSubTabs({ Tabs = { "General", "Advanced" } })
subs.General:AddToggle({ Name = "SubToggle", Default = false, Flag = "SubFlag" })
subs.Advanced:AddSlider({ Name = "SubSlider", Min = 0, Max = 10, Default = 5, Flag = "SubSliderFlag" })
subs.Advanced.Select()

-- Extras
local stat = sec:AddStatCard({ Name = "FPS", Value = "144", Delta = "LIVE", Icon = "clock" })
stat:Set("165", "+21")
local prog = sec:AddProgressBar({ Name = "Goal", Value = 40, Max = 100 })
prog:Set(80, 100)
local seg = sec:AddSegmented({ Name = "Mode", Options = { "Legit", "Semi", "Max" }, Default = "Legit", Flag = "ModeSeg" })
seg:Set("Max")
assert(seg:Get() == "Max", "Segmented failed")

-- Toggle + Inline Keybind + Inline ColorPicker (floating popover!) + DependsOn
local spTgl = sec:AddToggle({ Name = "Speed", Default = false, Flag = "SpeedEnabled", Tooltip = "Speed boost" })
local iKB = spTgl:AddKeybind({ Default = Enum.KeyCode.G, Flag = "SpeedKey" })
local iCP = spTgl:AddColorPicker({ Default = Color3.fromRGB(56, 189, 248), DefaultAlpha = 0.8, Flag = "SpeedCol" })
assert(iKB:Get().Name == "G", "Inline keybind failed")
local ic, ia = iCP:Get()
assert(ia == 0.8 and ic ~= nil, "Inline color picker failed")

local wsSlider = sec:AddSlider({ Name = "WalkSpeed", Min = 16, Max = 120, Default = 32, Flag = "WalkSpeed", DependsOn = { Flag = "SpeedEnabled", Value = true } })
assert(wsSlider.Instance.Visible == false, "DependsOn initial hide failed")
spTgl:Set(true)
assert(wsSlider.Instance.Visible == true, "DependsOn reveal failed")

-- ColorPicker with Alpha + Config Color3A round-trip!
local acp = sec:AddColorPicker({ Name = "Fill", Default = Color3.fromRGB(139, 92, 246), Alpha = true, DefaultAlpha = 0.9, Flag = "FillCol" })
local okImp, cnt = win.Config:Import('{"flags":{"WalkSpeed":66,"FillCol":{"__type":"Color3A","r":0.2,"g":0.8,"b":0.9,"a":0.45}}}')
assert(okImp and cnt >= 2, "Config:Import failed")
assert(wsSlider:Get() == 66, "WalkSpeed import mismatch")
local fCol, fAlpha = acp:Get()
assert(math.abs(fAlpha - 0.45) < 0.01, "Alpha restore mismatch: " .. tostring(fAlpha))

-- Config ResetToDefaults
local okRst, rstCount = win.Config:ResetToDefaults(true)
assert(okRst and rstCount > 0 and wsSlider:Get() == 32, "ResetToDefaults failed")

-- Dropdown auto-close coordinator
local dd1 = sec:AddDropdown({ Name = "D1", Options = { "A", "B" }, Default = "A" })
local dd2 = sec:AddDropdown({ Name = "D2", Options = { "X", "Y" }, Default = "X" })
assert(dd1:Get() == "A" and dd2:Get() == "X", "Dropdown failed")

-- Verify 64 full solid-accent theme presets and removal of gradient ColorPresets
assert(#Akyris.ThemeOrder == 64, "Expected 64 themes, got " .. tostring(#Akyris.ThemeOrder))
assert(Akyris.ColorPresets == nil, "ColorPresets should be removed")
assert(Akyris.ColorOrder == nil, "ColorOrder should be removed")
assert(win.Theme.SetColorPreset == nil, "SetColorPreset should be removed")
for _, tn in ipairs(Akyris.ThemeOrder) do
    assert(win.Theme:SetTheme(tn, true), "Theme failed: " .. tn)
    assert(win.Theme.Current.Accent ~= nil, "Missing Accent in " .. tn)
    assert(win.Theme.Current.AccentSecondary == nil, "Unexpected AccentSecondary in " .. tn)
    assert(win.Theme.Current.AccentTertiary == nil, "Unexpected AccentTertiary in " .. tn)
end
win.Theme:SetAccent(Color3.fromRGB(236, 72, 153))
assert(win.Theme.Current.AccentSecondary == nil and win.Theme.Current.AccentTertiary == nil, "SetAccent should stay solid")

-- Sidebar Rail, Mobile Dock resize check, Settings, Changelog
win:SetSidebarCollapsed(true)
win:SetSidebarCollapsed(false)
workspace.CurrentCamera.ViewportSize = Vector2.new(600, 800)
win.ApplyResponsiveLayout()
workspace.CurrentCamera.ViewportSize = Vector2.new(1280, 720)
win.ApplyResponsiveLayout()
win:AddChangelogTab()
win:AddSettingsTab("Settings")
win:Notify({ Title = "Akyris Hub", Content = "v1.0 ok", Type = "success", Duration = 2 })
win:Dialog({ Title = "Confirm", Content = "ok", Buttons = { { Text = "OK", Style = "primary" } } })

for i = 1, 8 do renderStepped:Fire(0.05) end
assert(flagEvents > 0, "OnFlagChanged never fired")
win:Destroy()
print("ALL AKYRIS HUB v1.0 TESTS PASSED! Instances: " .. instances .. " | Flag events: " .. flagEvents)
"""


def main() -> int:
    luau_bin = sys.argv[1] if len(sys.argv) > 1 else "/tmp/luau-bin/luau"
    bundle = BUNDLE.read_text(encoding="utf-8")
    with tempfile.NamedTemporaryFile("w", suffix=".luau", delete=False, encoding="utf-8") as tmp:
        tmp.write(MOCK_PREFIX + bundle + TEST_BODY)
        tmp_path = tmp.name
    try:
        res = subprocess.run([luau_bin, tmp_path], check=False)
        return res.returncode
    finally:
        Path(tmp_path).unlink(missing_ok=True)


if __name__ == "__main__":
    raise SystemExit(main())
