--[[
    Akyris UI — Core Services, Signal, Maid, Instance Builder & Utilities
    Executor-safe, Studio-safe, zero external dependencies.
]]

local Services = {}

local function safeCloneRef(service)
    if typeof(cloneref) == "function" then
        local ok, cloned = pcall(cloneref, service)
        if ok and cloned then
            return cloned
        end
    end
    return service
end

function Services.Get(name)
    local ok, svc = pcall(game.GetService, game, name)
    if ok and svc then
        return safeCloneRef(svc)
    end
    return nil
end

Services.Players = Services.Get("Players")
Services.TweenService = Services.Get("TweenService")
Services.UserInputService = Services.Get("UserInputService")
Services.RunService = Services.Get("RunService")
Services.HttpService = Services.Get("HttpService")
Services.Lighting = Services.Get("Lighting")
Services.TextService = Services.Get("TextService")
Services.GuiService = Services.Get("GuiService")
Services.CoreGui = Services.Get("CoreGui")
Services.Stats = Services.Get("Stats")

function Services.GetLocalPlayer()
    return Services.Players and Services.Players.LocalPlayer or nil
end

function Services.GetGuiParent()
    -- Priority: gethui() -> CoreGui (if accessible) -> PlayerGui
    if typeof(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            return hui
        end
    end
    if Services.CoreGui then
        local ok = pcall(function()
            local probe = Instance.new("Folder")
            probe.Name = "_AkyrisProbe"
            probe.Parent = Services.CoreGui
            probe:Destroy()
        end)
        if ok then
            return Services.CoreGui
        end
    end
    local lp = Services.GetLocalPlayer()
    if lp then
        return lp:WaitForChild("PlayerGui", 5) or lp:FindFirstChildOfClass("PlayerGui")
    end
    return nil
end

function Services.ProtectGui(gui)
    if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, gui)
    elseif typeof(protect_gui) == "function" then
        pcall(protect_gui, gui)
    end
end

function Services.IsMobile()
    local uis = Services.UserInputService
    if not uis then
        return false
    end
    return uis.TouchEnabled and not uis.KeyboardEnabled
end

function Services.GetViewportSize()
    local cam = workspace and workspace.CurrentCamera
    if cam then
        return cam.ViewportSize
    end
    return Vector2.new(1280, 720)
end

function Services.SafeCall(fn, errHandler, ...)
    if type(fn) ~= "function" then
        return true
    end
    local args = { ... }
    local ok, res = xpcall(function()
        return fn(table.unpack(args))
    end, function(err)
        return tostring(err)
    end)
    if not ok then
        warn("[Akyris UI] Callback error: " .. tostring(res))
        if type(errHandler) == "function" then
            pcall(errHandler, res)
        end
    end
    return ok, res
end

function Services.SpawnCallback(fn, errHandler, ...)
    if type(fn) ~= "function" then
        return
    end
    local args = { ... }
    task.spawn(function()
        Services.SafeCall(fn, errHandler, table.unpack(args))
    end)
end

function Services.CopyToClipboard(text)
    local str = tostring(text or "")
    local copyFn = setclipboard or toclipboard or (typeof(syn) == "table" and syn.write_clipboard)
    if type(copyFn) == "function" then
        local ok = pcall(copyFn, str)
        return ok
    end
    return false
end

function Services.RandomName(prefix)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local out = { prefix or "Akyris_" }
    for i = 1, 10 do
        local idx = math.random(1, #chars)
        out[i + 1] = string.sub(chars, idx, idx)
    end
    return table.concat(out)
end

function Services.Round(num, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(num * mult + 0.5) / mult
end

function Services.Clamp(val, minVal, maxVal)
    if val < minVal then
        return minVal
    elseif val > maxVal then
        return maxVal
    end
    return val
end

function Services.ColorToHex(color)
    local r = math.clamp(math.floor(color.R * 255 + 0.5), 0, 255)
    local g = math.clamp(math.floor(color.G * 255 + 0.5), 0, 255)
    local b = math.clamp(math.floor(color.B * 255 + 0.5), 0, 255)
    return string.format("#%02X%02X%02X", r, g, b)
end

function Services.HexToColor(hex)
    if type(hex) ~= "string" then
        return nil
    end
    local clean = hex:gsub("#", ""):gsub("%s+", "")
    if #clean == 3 then
        clean = clean:sub(1, 1):rep(2) .. clean:sub(2, 2):rep(2) .. clean:sub(3, 3):rep(2)
    end
    if #clean ~= 6 or not clean:match("^[0-9a-fA-F]+$") then
        return nil
    end
    local r = tonumber(clean:sub(1, 2), 16)
    local g = tonumber(clean:sub(3, 4), 16)
    local b = tonumber(clean:sub(5, 6), 16)
    return Color3.fromRGB(r, g, b)
end

function Services.Trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function Services.DeepCopy(tbl)
    if type(tbl) ~= "table" then
        return tbl
    end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = Services.DeepCopy(v)
    end
    return copy
end

-- Lightweight Signal class
local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({
        _listeners = {},
        _destroyed = false,
    }, Signal)
end

function Signal:Connect(fn)
    local listener = {
        fn = fn,
        connected = true,
    }
    table.insert(self._listeners, listener)
    return {
        Connected = true,
        Disconnect = function(conn)
            if not listener.connected then
                return
            end
            listener.connected = false
            conn.Connected = false
            for i, item in ipairs(self._listeners) do
                if item == listener then
                    table.remove(self._listeners, i)
                    break
                end
            end
        end,
    }
end

function Signal:Once(fn)
    local conn
    conn = self:Connect(function(...)
        conn:Disconnect()
        fn(...)
    end)
    return conn
end

function Signal:Fire(...)
    if self._destroyed then
        return
    end
    local snapshot = table.clone(self._listeners)
    for _, listener in ipairs(snapshot) do
        if listener.connected then
            task.spawn(listener.fn, ...)
        end
    end
end

function Signal:Destroy()
    self._destroyed = true
    table.clear(self._listeners)
end

Services.Signal = Signal

-- Maid / Janitor cleanup tracker
local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({
        _tasks = {},
    }, Maid)
end

function Maid:Give(taskItem)
    table.insert(self._tasks, taskItem)
    return taskItem
end

function Maid:Connect(rbxSignal, fn)
    local conn = rbxSignal:Connect(fn)
    self:Give(conn)
    return conn
end

function Maid:Clean()
    local tasks = self._tasks
    self._tasks = {}
    for i = #tasks, 1, -1 do
        local item = tasks[i]
        local t = typeof(item)
        if t == "RBXScriptConnection" then
            pcall(function()
                item:Disconnect()
            end)
        elseif t == "Instance" then
            pcall(function()
                item:Destroy()
            end)
        elseif type(item) == "function" then
            pcall(item)
        elseif type(item) == "table" then
            if type(item.Disconnect) == "function" then
                pcall(item.Disconnect, item)
            elseif type(item.Destroy) == "function" then
                pcall(item.Destroy, item)
            elseif type(item.Clean) == "function" then
                pcall(item.Clean, item)
            elseif type(item.Cancel) == "function" then
                pcall(item.Cancel, item)
            end
        end
    end
end

Services.Maid = Maid

-- Declarative UI Instance Builder
function Services.Create(className, props, children)
    local inst = Instance.new(className)
    local parent = nil
    if type(props) == "table" then
        for k, v in pairs(props) do
            if k == "Parent" then
                parent = v
            else
                pcall(function()
                    inst[k] = v
                end)
            end
        end
    end
    if type(children) == "table" then
        for _, child in ipairs(children) do
            if typeof(child) == "Instance" then
                child.Parent = inst
            end
        end
    end
    if parent ~= nil then
        inst.Parent = parent
    end
    return inst
end

function Services.Corner(radius)
    return Services.Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
    })
end

function Services.Padding(top, right, bottom, left)
    if right == nil then
        right, bottom, left = top, top, top
    elseif bottom == nil then
        bottom, left = top, right
    end
    return Services.Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
    })
end

function Services.Stroke(color, thickness, transparency, applyMode)
    return Services.Create("UIStroke", {
        Color = color or Color3.fromRGB(255, 255, 255),
        Thickness = thickness or 1,
        Transparency = transparency or 0.85,
        ApplyStrokeMode = applyMode or Enum.ApplyStrokeMode.Border,
    })
end

function Services.ListLayout(padding, direction, hAlign, vAlign, sortOrder)
    return Services.Create("UIListLayout", {
        Padding = UDim.new(0, padding or 6),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
        VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
        SortOrder = sortOrder or Enum.SortOrder.LayoutOrder,
    })
end

return Services
