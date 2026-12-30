--[[
    Akyris Hub UI — Active Keybinds HUD Overlay (Private / Internal)
    Sleek draggable floating glass panel displaying every active Toggle/Hold
    keybind in real time.
]]

local Services = require("core/Services")
local Icons = require("core/Icons")
local DragResize = require("features/DragResize")

local KeybindHUD = {}

function KeybindHUD.CreateManager(screenGui, themeMgr, maid, initialVisible)
    local mgr = {
        _entries = {}, -- id -> { Name, Key, Mode, Active, Row }
        _visible = initialVisible == true,
    }

    local panel = Services.Create("Frame", {
        Name = "AkyrisKeybindHUD",
        Position = UDim2.fromOffset(20, 148),
        Size = UDim2.fromOffset(210, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = themeMgr.Current.Background,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Visible = mgr._visible,
        ZIndex = 740,
        Parent = screenGui,
    }, {
        Services.Corner(12),
    })
    themeMgr:Bind(panel, "BackgroundColor3", "Background")

    local stroke = Services.Stroke(themeMgr.Current.Border, 1, 0.84)
    stroke.Parent = panel
    themeMgr:Bind(stroke, "Color", "Border")

    local header = Services.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = themeMgr.Current.Topbar,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = 741,
        Parent = panel,
    }, {
        Services.Corner(12),
        Services.Padding(0, 10, 0, 10),
        Services.ListLayout(7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
    })
    themeMgr:Bind(header, "BackgroundColor3", "Topbar")

    local icoWrap = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(14, 14),
        LayoutOrder = 1,
        ZIndex = 742,
        Parent = header,
    })
    Icons.BuildLogo(icoWrap, themeMgr.Current.Accent, themeMgr.Current.AccentSecondary, 16, nil, themeMgr.Current.AccentTertiary)

    local hTitle = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -24, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = "Keybinds",
        TextSize = 12,
        TextColor3 = themeMgr.Current.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 2,
        ZIndex = 742,
        Parent = header,
    })
    themeMgr:Bind(hTitle, "TextColor3", "Text")

    local list = Services.Create("Frame", {
        Name = "Rows",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 32),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 741,
        Parent = panel,
    }, {
        Services.Padding(4, 10, 10, 10),
        Services.ListLayout(5, Enum.FillDirection.Vertical),
    })

    local emptyLabel = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        Font = Enum.Font.Gotham,
        Text = "No active keybinds",
        TextSize = 11,
        TextColor3 = themeMgr.Current.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = true,
        ZIndex = 742,
        Parent = list,
    })
    themeMgr:Bind(emptyLabel, "TextColor3", "TextDim")

    DragResize.MakeDraggable(panel, header, { Clamp = true, Smooth = true }, maid)
    if maid then
        maid:Give(panel)
    end

    local function formatKey(k)
        if typeof(k) == "EnumItem" then
            if k == Enum.KeyCode.None then
                return "—"
            end
            return k.Name
                :gsub("RightControl", "RCtrl")
                :gsub("LeftControl", "LCtrl")
                :gsub("RightShift", "RShift")
                :gsub("LeftShift", "LShift")
                :gsub("MouseButton", "MB")
        end
        return tostring(k or "—")
    end

    local function refreshVisibility()
        local anyActive = false
        for _, entry in pairs(mgr._entries) do
            if entry.Active and entry.Key ~= Enum.KeyCode.None then
                anyActive = true
                break
            end
        end
        emptyLabel.Visible = not anyActive
    end

    function mgr:Register(id, name, key, mode, active)
        if self._entries[id] then
            self:Update(id, key, active, name)
            return
        end

        local row = Services.Create("Frame", {
            Name = "KB_" .. tostring(id),
            BackgroundColor3 = themeMgr.Current.Surface,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 24),
            Visible = active == true and key ~= Enum.KeyCode.None,
            ZIndex = 742,
            Parent = list,
        }, {
            Services.Corner(6),
            Services.Padding(0, 8, 0, 8),
        })
        themeMgr:Bind(row, "BackgroundColor3", "Surface")

        local nameLbl = Services.Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -56, 1, 0),
            Font = Enum.Font.GothamMedium,
            Text = tostring(name),
            TextSize = 11,
            TextColor3 = themeMgr.Current.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 743,
            Parent = row,
        })
        themeMgr:Bind(nameLbl, "TextColor3", "Text")

        local keyLbl = Services.Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = themeMgr.Current.Accent,
            BackgroundTransparency = 0.80,
            Font = Enum.Font.GothamBold,
            Text = formatKey(key),
            TextSize = 10,
            TextColor3 = themeMgr.Current.Accent,
            ZIndex = 743,
            Parent = row,
        }, {
            Services.Corner(4),
            Services.Padding(0, 5, 0, 5),
        })
        themeMgr:Bind(keyLbl, "BackgroundColor3", "Accent")
        themeMgr:Bind(keyLbl, "TextColor3", "Accent")

        self._entries[id] = {
            Name = name,
            Key = key,
            Mode = mode or "Toggle",
            Active = active == true,
            Row = row,
            NameLabel = nameLbl,
            KeyLabel = keyLbl,
        }
        refreshVisibility()
    end

    function mgr:Update(id, key, active, name)
        local entry = self._entries[id]
        if not entry then
            return
        end
        if name ~= nil then
            entry.Name = name
            entry.NameLabel.Text = tostring(name)
        end
        if key ~= nil then
            entry.Key = key
            entry.KeyLabel.Text = formatKey(key)
        end
        if active ~= nil then
            entry.Active = active == true
        end
        entry.Row.Visible = entry.Active and entry.Key ~= Enum.KeyCode.None
        refreshVisibility()
    end

    function mgr:SetVisible(state)
        self._visible = state == true
        panel.Visible = self._visible
    end

    function mgr:IsVisible()
        return self._visible
    end

    return mgr
end

return KeybindHUD
