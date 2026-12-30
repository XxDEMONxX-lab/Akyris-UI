--[[
    Akyris UI — Theme Engine
    6 handcrafted palettes with live reactive property binding so changing theme
    or accent color updates every visible surface smoothly in real time.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")

local Themes = {}

Themes.Presets = {
    ["Obsidian Glass"] = {
        Name = "Obsidian Glass",
        Accent = Color3.fromRGB(139, 92, 246),      -- Electric Violet
        AccentSecondary = Color3.fromRGB(56, 189, 248), -- Ice Cyan
        AccentHover = Color3.fromRGB(157, 118, 250),
        AccentDark = Color3.fromRGB(76, 48, 150),

        Background = Color3.fromRGB(10, 11, 16),
        Sidebar = Color3.fromRGB(13, 15, 22),
        Topbar = Color3.fromRGB(14, 16, 24),
        Surface = Color3.fromRGB(19, 22, 32),
        SurfaceElevated = Color3.fromRGB(25, 29, 42),
        SurfaceHover = Color3.fromRGB(32, 37, 54),
        Input = Color3.fromRGB(14, 16, 24),

        Border = Color3.fromRGB(255, 255, 255),
        BorderTransparency = 0.90,
        BorderStrongTransparency = 0.78,

        Text = Color3.fromRGB(244, 246, 252),
        TextMuted = Color3.fromRGB(156, 164, 188),
        TextDim = Color3.fromRGB(104, 112, 138),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(248, 113, 113),
        Info = Color3.fromRGB(96, 165, 250),

        GlassTransparency = 0.08,
        GlowTransparency = 0.82,
    },

    ["Cyber Violet"] = {
        Name = "Cyber Violet",
        Accent = Color3.fromRGB(217, 70, 239),
        AccentSecondary = Color3.fromRGB(129, 140, 248),
        AccentHover = Color3.fromRGB(232, 105, 248),
        AccentDark = Color3.fromRGB(112, 26, 117),

        Background = Color3.fromRGB(12, 9, 19),
        Sidebar = Color3.fromRGB(16, 12, 25),
        Topbar = Color3.fromRGB(18, 13, 28),
        Surface = Color3.fromRGB(24, 18, 37),
        SurfaceElevated = Color3.fromRGB(33, 24, 50),
        SurfaceHover = Color3.fromRGB(43, 31, 64),
        Input = Color3.fromRGB(16, 12, 25),

        Border = Color3.fromRGB(232, 180, 255),
        BorderTransparency = 0.88,
        BorderStrongTransparency = 0.74,

        Text = Color3.fromRGB(248, 244, 255),
        TextMuted = Color3.fromRGB(172, 156, 198),
        TextDim = Color3.fromRGB(116, 98, 144),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(251, 113, 133),
        Info = Color3.fromRGB(129, 140, 248),

        GlassTransparency = 0.07,
        GlowTransparency = 0.79,
    },

    ["Midnight Ocean"] = {
        Name = "Midnight Ocean",
        Accent = Color3.fromRGB(56, 189, 248),
        AccentSecondary = Color3.fromRGB(45, 212, 191),
        AccentHover = Color3.fromRGB(98, 206, 252),
        AccentDark = Color3.fromRGB(14, 90, 130),

        Background = Color3.fromRGB(8, 13, 20),
        Sidebar = Color3.fromRGB(11, 17, 27),
        Topbar = Color3.fromRGB(12, 19, 30),
        Surface = Color3.fromRGB(16, 25, 38),
        SurfaceElevated = Color3.fromRGB(22, 34, 51),
        SurfaceHover = Color3.fromRGB(28, 43, 64),
        Input = Color3.fromRGB(11, 18, 28),

        Border = Color3.fromRGB(186, 230, 253),
        BorderTransparency = 0.89,
        BorderStrongTransparency = 0.76,

        Text = Color3.fromRGB(240, 249, 255),
        TextMuted = Color3.fromRGB(148, 174, 196),
        TextDim = Color3.fromRGB(94, 120, 144),

        Success = Color3.fromRGB(45, 212, 191),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(248, 113, 113),
        Info = Color3.fromRGB(56, 189, 248),

        GlassTransparency = 0.08,
        GlowTransparency = 0.81,
    },

    ["Emerald Frost"] = {
        Name = "Emerald Frost",
        Accent = Color3.fromRGB(16, 185, 129),
        AccentSecondary = Color3.fromRGB(45, 212, 191),
        AccentHover = Color3.fromRGB(52, 211, 153),
        AccentDark = Color3.fromRGB(6, 95, 70),

        Background = Color3.fromRGB(9, 14, 13),
        Sidebar = Color3.fromRGB(12, 19, 17),
        Topbar = Color3.fromRGB(13, 21, 19),
        Surface = Color3.fromRGB(18, 28, 25),
        SurfaceElevated = Color3.fromRGB(24, 37, 33),
        SurfaceHover = Color3.fromRGB(31, 47, 42),
        Input = Color3.fromRGB(12, 20, 18),

        Border = Color3.fromRGB(167, 243, 208),
        BorderTransparency = 0.90,
        BorderStrongTransparency = 0.78,

        Text = Color3.fromRGB(236, 253, 245),
        TextMuted = Color3.fromRGB(148, 178, 168),
        TextDim = Color3.fromRGB(94, 126, 115),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(248, 113, 113),
        Info = Color3.fromRGB(56, 189, 248),

        GlassTransparency = 0.08,
        GlowTransparency = 0.82,
    },

    ["Crimson Core"] = {
        Name = "Crimson Core",
        Accent = Color3.fromRGB(244, 63, 94),
        AccentSecondary = Color3.fromRGB(251, 146, 60),
        AccentHover = Color3.fromRGB(251, 113, 133),
        AccentDark = Color3.fromRGB(136, 19, 55),

        Background = Color3.fromRGB(14, 10, 12),
        Sidebar = Color3.fromRGB(19, 13, 16),
        Topbar = Color3.fromRGB(21, 14, 18),
        Surface = Color3.fromRGB(28, 19, 23),
        SurfaceElevated = Color3.fromRGB(37, 25, 31),
        SurfaceHover = Color3.fromRGB(48, 32, 40),
        Input = Color3.fromRGB(19, 13, 16),

        Border = Color3.fromRGB(254, 205, 211),
        BorderTransparency = 0.90,
        BorderStrongTransparency = 0.76,

        Text = Color3.fromRGB(255, 241, 242),
        TextMuted = Color3.fromRGB(186, 156, 164),
        TextDim = Color3.fromRGB(130, 98, 108),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
        Info = Color3.fromRGB(96, 165, 250),

        GlassTransparency = 0.08,
        GlowTransparency = 0.81,
    },

    ["Solar Light"] = {
        Name = "Solar Light",
        Accent = Color3.fromRGB(99, 102, 241),
        AccentSecondary = Color3.fromRGB(14, 165, 233),
        AccentHover = Color3.fromRGB(129, 140, 248),
        AccentDark = Color3.fromRGB(67, 56, 202),

        Background = Color3.fromRGB(244, 246, 251),
        Sidebar = Color3.fromRGB(235, 239, 247),
        Topbar = Color3.fromRGB(250, 251, 254),
        Surface = Color3.fromRGB(255, 255, 255),
        SurfaceElevated = Color3.fromRGB(241, 244, 251),
        SurfaceHover = Color3.fromRGB(228, 233, 245),
        Input = Color3.fromRGB(241, 244, 250),

        Border = Color3.fromRGB(15, 23, 42),
        BorderTransparency = 0.88,
        BorderStrongTransparency = 0.78,

        Text = Color3.fromRGB(15, 23, 42),
        TextMuted = Color3.fromRGB(71, 85, 105),
        TextDim = Color3.fromRGB(100, 116, 139),

        Success = Color3.fromRGB(16, 185, 129),
        Warning = Color3.fromRGB(217, 119, 6),
        Danger = Color3.fromRGB(225, 29, 72),
        Info = Color3.fromRGB(37, 99, 235),

        GlassTransparency = 0.05,
        GlowTransparency = 0.88,
    },
}

Themes.Order = {
    "Obsidian Glass",
    "Cyber Violet",
    "Midnight Ocean",
    "Emerald Frost",
    "Crimson Core",
    "Solar Light",
}

function Themes.CreateManager(initialTheme)
    local manager = {
        Current = {},
        Name = "Obsidian Glass",
        _bindings = {},
        _listeners = {},
        OnChanged = Services.Signal.new(),
    }

    local base = Themes.Presets[initialTheme] or Themes.Presets["Obsidian Glass"]
    if type(initialTheme) == "table" then
        base = initialTheme
        manager.Name = initialTheme.Name or "Custom"
    else
        manager.Name = base.Name
    end

    for k, v in pairs(base) do
        manager.Current[k] = v
    end

    -- Bind an instance property to a theme token key (updates live!)
    function manager:Bind(instance, prop, tokenKey, transformFn)
        if not instance then
            return instance
        end
        local value = self.Current[tokenKey]
        if transformFn then
            value = transformFn(value, self.Current)
        end
        pcall(function()
            instance[prop] = value
        end)
        table.insert(self._bindings, {
            instance = instance,
            prop = prop,
            tokenKey = tokenKey,
            transform = transformFn,
        })
        return instance
    end

    -- Register a custom callback triggered whenever theme or accent changes
    function manager:Listen(fn)
        table.insert(self._listeners, fn)
        pcall(fn, self.Current)
        return fn
    end

    function manager:Apply(animate)
        local dead = {}
        for i, b in ipairs(self._bindings) do
            if not b.instance or not b.instance.Parent then
                -- Keep bindings for elements that may be temporarily hidden, prune only Destroyed
                local ok = pcall(function()
                    return b.instance.ClassName
                end)
                if not ok then
                    table.insert(dead, i)
                end
            end
        end
        for i = #dead, 1, -1 do
            table.remove(self._bindings, dead[i])
        end

        for _, b in ipairs(self._bindings) do
            local val = self.Current[b.tokenKey]
            if b.transform then
                val = b.transform(val, self.Current)
            end
            if val ~= nil then
                if animate and (typeof(val) == "Color3" or typeof(val) == "number") then
                    Animation.Tween(b.instance, { [b.prop] = val }, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                else
                    pcall(function()
                        b.instance[b.prop] = val
                    end)
                end
            end
        end

        for _, fn in ipairs(self._listeners) do
            task.spawn(pcall, fn, self.Current)
        end
        self.OnChanged:Fire(self.Current, self.Name)
    end

    function manager:SetTheme(themeOrName, animate)
        local preset
        if type(themeOrName) == "string" then
            preset = Themes.Presets[themeOrName]
            if not preset then
                return false
            end
            self.Name = preset.Name
        elseif type(themeOrName) == "table" then
            preset = themeOrName
            self.Name = themeOrName.Name or "Custom"
        else
            return false
        end

        local fallback = Themes.Presets["Obsidian Glass"]
        for k, v in pairs(fallback) do
            self.Current[k] = preset[k] ~= nil and preset[k] or v
        end
        self:Apply(animate ~= false)
        return true
    end

    function manager:SetAccent(color, secondary)
        if typeof(color) ~= "Color3" then
            return
        end
        self.Current.Accent = color
        local h, s, v = color:ToHSV()
        self.Current.AccentHover = Color3.fromHSV(h, math.clamp(s * 0.88, 0, 1), math.clamp(v * 1.12, 0, 1))
        self.Current.AccentDark = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.45, 0, 1))
        if typeof(secondary) == "Color3" then
            self.Current.AccentSecondary = secondary
        else
            self.Current.AccentSecondary = Color3.fromHSV((h + 0.14) % 1, math.clamp(s * 0.9, 0, 1), math.clamp(v * 1.05, 0, 1))
        end
        self:Apply(true)
    end

    function manager:SetTransparency(value)
        self.Current.GlassTransparency = Services.Clamp(tonumber(value) or 0.08, 0, 0.45)
        self:Apply(false)
    end

    function manager:Destroy()
        table.clear(self._bindings)
        table.clear(self._listeners)
        self.OnChanged:Destroy()
    end

    return manager
end

return Themes
