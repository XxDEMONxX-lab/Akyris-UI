--[[
    Akyris Hub UI — Theme Engine (Private / Internal)
    64 handcrafted full theme presets with clean solid accent colors and
    matching tinted surfaces. Live reactive binding updates every element smoothly.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")

local Themes = {}

local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function scaleColor(c, mult, add)
    add = add or 0
    return Color3.new(
        math.clamp(c.R * mult + add, 0, 1),
        math.clamp(c.G * mult + add, 0, 1),
        math.clamp(c.B * mult + add, 0, 1)
    )
end

local function makeTheme(name, accent, base, borderTint, isLight)
    local h, s, v = accent:ToHSV()
    local accentHover = Color3.fromHSV(h, math.clamp(s * 0.88, 0, 1), math.clamp(v * 1.12, 0, 1))
    local accentDark = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.45, 0, 1))

    if isLight then
        return {
            Name = name,
            Accent = accent,
            AccentHover = accentHover,
            AccentDark = accentDark,

            Background = base,
            Sidebar = scaleColor(base, 0.96),
            Topbar = scaleColor(base, 1.0, 0.025),
            Surface = rgb(255, 255, 255),
            SurfaceElevated = scaleColor(base, 0.98),
            SurfaceHover = scaleColor(base, 0.93),
            Input = scaleColor(base, 0.95),

            Border = borderTint or rgb(15, 23, 42),
            BorderTransparency = 0.88,
            BorderStrongTransparency = 0.78,

            Text = rgb(15, 23, 42),
            TextMuted = rgb(71, 85, 105),
            TextDim = rgb(100, 116, 139),

            Success = rgb(16, 185, 129),
            Warning = rgb(217, 119, 6),
            Danger = rgb(225, 29, 72),
            Info = rgb(37, 99, 235),

            GlassTransparency = 0.05,
            GlowTransparency = 0.88,
        }
    end

    return {
        Name = name,
        Accent = accent,
        AccentHover = accentHover,
        AccentDark = accentDark,

        Background = base,
        Sidebar = scaleColor(base, 1.0, 0.014),
        Topbar = scaleColor(base, 1.0, 0.020),
        Surface = scaleColor(base, 1.0, 0.036),
        SurfaceElevated = scaleColor(base, 1.0, 0.062),
        SurfaceHover = scaleColor(base, 1.0, 0.092),
        Input = scaleColor(base, 1.0, 0.018),

        Border = borderTint or rgb(255, 255, 255),
        BorderTransparency = 0.90,
        BorderStrongTransparency = 0.76,

        Text = rgb(244, 246, 252),
        TextMuted = rgb(158, 168, 192),
        TextDim = rgb(106, 115, 140),

        Success = rgb(52, 211, 153),
        Warning = rgb(251, 191, 36),
        Danger = rgb(248, 113, 113),
        Info = rgb(96, 165, 250),

        GlassTransparency = 0.08,
        GlowTransparency = 0.82,
    }
end

-- 64 handcrafted full theme presets (Original 10 + 54 additional presets)
local _themeDefs = {
    -- Core Originals (10)
    { "Obsidian Glass",   rgb(139, 92, 246),  rgb(10, 11, 16),   rgb(255, 255, 255), false },
    { "Aurora Prism",     rgb(99, 102, 241),  rgb(8, 12, 18),    rgb(165, 243, 252), false },
    { "Cyber Violet",     rgb(217, 70, 239),  rgb(12, 9, 19),    rgb(232, 180, 255), false },
    { "Sunset Vapor",     rgb(251, 113, 133), rgb(15, 10, 16),   rgb(253, 186, 116), false },
    { "Neon Tokyo",       rgb(236, 72, 153),  rgb(9, 8, 17),     rgb(249, 168, 212), false },
    { "Royal Gold",       rgb(251, 191, 36),  rgb(13, 11, 9),    rgb(253, 230, 138), false },
    { "Midnight Ocean",   rgb(56, 189, 248),  rgb(8, 13, 20),    rgb(186, 230, 253), false },
    { "Emerald Frost",    rgb(16, 185, 129),  rgb(9, 14, 13),    rgb(167, 243, 208), false },
    { "Crimson Core",     rgb(244, 63, 94),   rgb(14, 10, 12),   rgb(254, 205, 211), false },
    { "Solar Light",      rgb(99, 102, 241),  rgb(244, 246, 251), rgb(15, 23, 42),   true  },

    -- Violets & Purples (7)
    { "Electric Violet",  rgb(124, 58, 237),  rgb(11, 9, 18),    rgb(196, 181, 253), false },
    { "Amethyst Haze",    rgb(168, 85, 247),  rgb(14, 10, 22),   rgb(216, 180, 254), false },
    { "Royal Purple",     rgb(147, 51, 234),  rgb(13, 8, 20),    rgb(233, 213, 255), false },
    { "Grape Soda",       rgb(162, 28, 175),  rgb(15, 9, 19),    rgb(240, 171, 252), false },
    { "Lavender Mist",    rgb(196, 181, 253), rgb(13, 12, 21),   rgb(221, 214, 254), false },
    { "Phantom Indigo",   rgb(79, 70, 229),   rgb(9, 10, 20),    rgb(165, 180, 252), false },
    { "Midnight Plum",    rgb(107, 33, 168),  rgb(12, 7, 15),    rgb(216, 180, 254), false },

    -- Blues & Cyans (7)
    { "Ice Cyan",         rgb(34, 211, 238),  rgb(7, 13, 18),    rgb(165, 243, 252), false },
    { "Sapphire Glow",    rgb(37, 99, 235),   rgb(8, 11, 22),    rgb(147, 197, 253), false },
    { "Cobalt Wave",      rgb(29, 78, 216),   rgb(7, 10, 20),    rgb(191, 219, 254), false },
    { "Arctic Sky",       rgb(125, 211, 252), rgb(9, 14, 21),    rgb(224, 242, 254), false },
    { "Deep Azure",       rgb(2, 132, 199),   rgb(7, 12, 19),    rgb(186, 230, 253), false },
    { "Frost Glacier",    rgb(103, 232, 249), rgb(9, 15, 20),    rgb(207, 250, 254), false },
    { "Cerulean Pulse",   rgb(14, 165, 233),  rgb(8, 13, 19),    rgb(125, 211, 252), false },

    -- Greens & Emeralds (6)
    { "Jade Matrix",      rgb(5, 150, 105),   rgb(7, 14, 12),    rgb(110, 231, 183), false },
    { "Venom Lime",       rgb(132, 204, 22),  rgb(10, 14, 8),    rgb(217, 249, 157), false },
    { "Forest Glow",      rgb(22, 163, 74),   rgb(8, 14, 10),    rgb(134, 239, 172), false },
    { "Teal Lagoon",      rgb(20, 184, 166),  rgb(7, 14, 15),    rgb(153, 246, 228), false },
    { "Cyber Acid",       rgb(163, 230, 53),  rgb(11, 15, 9),    rgb(217, 249, 157), false },
    { "Seafoam Breeze",   rgb(110, 231, 183), rgb(8, 15, 14),    rgb(167, 243, 208), false },

    -- Golds, Ambers & Oranges (6)
    { "Liquid Gold",      rgb(234, 179, 8),   rgb(14, 12, 8),    rgb(254, 240, 138), false },
    { "Solar Flare",      rgb(249, 115, 22),  rgb(15, 10, 8),    rgb(253, 186, 116), false },
    { "Tangerine Glow",   rgb(251, 146, 60),  rgb(15, 11, 9),    rgb(254, 215, 170), false },
    { "Honey Amber",      rgb(245, 158, 11),  rgb(14, 11, 7),    rgb(253, 230, 138), false },
    { "Molten Copper",    rgb(234, 88, 12),   rgb(16, 10, 8),    rgb(253, 186, 116), false },
    { "Peach Sunset",     rgb(253, 186, 116), rgb(16, 11, 12),   rgb(254, 215, 170), false },

    -- Reds, Roses & Pinks (7)
    { "Ruby Flame",       rgb(225, 29, 72),   rgb(15, 8, 11),    rgb(253, 164, 175), false },
    { "Blood Moon",       rgb(185, 28, 28),   rgb(14, 7, 8),     rgb(252, 165, 165), false },
    { "Sakura Pink",      rgb(244, 114, 182), rgb(15, 10, 14),   rgb(251, 207, 232), false },
    { "Hot Magenta",      rgb(236, 72, 153),  rgb(15, 8, 14),    rgb(249, 168, 212), false },
    { "Coral Blush",      rgb(248, 113, 113), rgb(15, 10, 11),   rgb(254, 202, 202), false },
    { "Flamingo Neon",    rgb(249, 100, 175), rgb(16, 9, 15),    rgb(251, 207, 232), false },
    { "Velvet Rose",      rgb(190, 18, 60),   rgb(14, 7, 10),    rgb(253, 164, 175), false },

    -- Iconic Dev & Aesthetic Palettes (9)
    { "Dracula",          rgb(189, 147, 249), rgb(19, 20, 28),   rgb(248, 248, 242), false },
    { "Tokyo Night",      rgb(122, 162, 247), rgb(14, 15, 24),   rgb(192, 202, 245), false },
    { "Nord Frost",       rgb(136, 192, 208), rgb(18, 22, 29),   rgb(216, 222, 233), false },
    { "Catppuccin Mocha", rgb(203, 166, 247), rgb(17, 17, 27),   rgb(205, 214, 244), false },
    { "Gruvbox Dark",     rgb(250, 189, 47),  rgb(20, 18, 16),   rgb(235, 219, 178), false },
    { "Monokai Pro",      rgb(255, 97, 136),  rgb(19, 17, 19),   rgb(252, 252, 250), false },
    { "Synthwave 84",     rgb(255, 126, 219), rgb(18, 12, 28),   rgb(255, 176, 230), false },
    { "One Dark",         rgb(97, 175, 239),  rgb(18, 20, 25),   rgb(171, 178, 191), false },
    { "Everforest",       rgb(167, 192, 128), rgb(19, 23, 21),   rgb(211, 198, 170), false },

    -- OLED, Stealth & Monochrome (6)
    { "OLED Void",        rgb(255, 255, 255), rgb(4, 4, 6),      rgb(255, 255, 255), false },
    { "Carbon Slate",     rgb(148, 163, 184), rgb(12, 14, 18),   rgb(226, 232, 240), false },
    { "Platinum Frost",   rgb(226, 232, 240), rgb(13, 15, 20),   rgb(248, 250, 252), false },
    { "Obsidian Ember",   rgb(239, 68, 68),   rgb(9, 9, 11),     rgb(252, 165, 165), false },
    { "Phantom Gray",     rgb(161, 161, 170), rgb(11, 11, 13),   rgb(228, 228, 231), false },
    { "Void Eclipse",     rgb(99, 102, 241),  rgb(5, 6, 10),     rgb(165, 180, 252), false },

    -- Bright Light & Pastel Themes (6)
    { "Snow Drift",       rgb(59, 130, 246),  rgb(247, 249, 252), rgb(15, 23, 42),   true  },
    { "Rose Quartz",      rgb(225, 29, 72),   rgb(253, 242, 245), rgb(76, 5, 25),    true  },
    { "Mint Cream",       rgb(16, 185, 129),  rgb(240, 252, 247), rgb(6, 78, 59),    true  },
    { "Cotton Candy",     rgb(219, 39, 119),  rgb(252, 244, 250), rgb(80, 7, 36),    true  },
    { "Sky Pastel",       rgb(2, 132, 199),   rgb(240, 248, 255), rgb(12, 74, 110),  true  },
    { "Pearl Opal",       rgb(124, 58, 237),  rgb(246, 244, 252), rgb(46, 16, 101),  true  },
}

Themes.Presets = {}
Themes.Order = {}
for _, def in ipairs(_themeDefs) do
    local t = makeTheme(def[1], def[2], def[3], def[4], def[5])
    Themes.Presets[def[1]] = t
    table.insert(Themes.Order, def[1])
end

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

    function manager:SetAccent(color)
        if typeof(color) ~= "Color3" then
            return
        end
        self.Current.Accent = color
        local h, s, v = color:ToHSV()
        self.Current.AccentHover = Color3.fromHSV(h, math.clamp(s * 0.88, 0, 1), math.clamp(v * 1.12, 0, 1))
        self.Current.AccentDark = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.45, 0, 1))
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
