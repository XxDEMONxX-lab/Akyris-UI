--[[
    Akyris Hub UI — Theme & Multi-Stop Gradient Engine (Private / Internal)
    10 handcrafted palettes with 3-stop aurora gradients (Accent → Secondary → Tertiary)
    and live reactive binding so theme/accent switches re-tint every surface & gradient.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")

local Themes = {}

function Themes.GradientSequence(theme)
    local a1 = theme.Accent or Color3.fromRGB(139, 92, 246)
    local a2 = theme.AccentSecondary or Color3.fromRGB(56, 189, 248)
    local a3 = theme.AccentTertiary or a2
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, a1),
        ColorSequenceKeypoint.new(0.5, a2),
        ColorSequenceKeypoint.new(1, a3),
    })
end

function Themes.ApplyGradient(instance, themeMgr, rotation)
    if not instance or not themeMgr then
        return nil
    end
    local grad = Services.Create("UIGradient", {
        Color = Themes.GradientSequence(themeMgr.Current),
        Rotation = rotation or 0,
        Parent = instance,
    })
    themeMgr:Listen(function(cur)
        if grad and grad.Parent then
            grad.Color = Themes.GradientSequence(cur)
        end
    end)
    return grad
end

Themes.Presets = {
    ["Obsidian Glass"] = {
        Name = "Obsidian Glass",
        Accent = Color3.fromRGB(139, 92, 246),          -- Electric Violet
        AccentSecondary = Color3.fromRGB(56, 189, 248), -- Ice Cyan
        AccentTertiary = Color3.fromRGB(236, 72, 153),  -- Orchid Pink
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

    ["Aurora Prism"] = {
        Name = "Aurora Prism",
        Accent = Color3.fromRGB(99, 102, 241),          -- Electric Indigo
        AccentSecondary = Color3.fromRGB(34, 211, 238), -- Neon Cyan
        AccentTertiary = Color3.fromRGB(52, 211, 153),  -- Mint Emerald
        AccentHover = Color3.fromRGB(129, 140, 248),
        AccentDark = Color3.fromRGB(55, 48, 163),

        Background = Color3.fromRGB(8, 12, 18),
        Sidebar = Color3.fromRGB(11, 16, 25),
        Topbar = Color3.fromRGB(12, 18, 28),
        Surface = Color3.fromRGB(16, 23, 36),
        SurfaceElevated = Color3.fromRGB(22, 31, 48),
        SurfaceHover = Color3.fromRGB(29, 41, 62),
        Input = Color3.fromRGB(11, 17, 26),

        Border = Color3.fromRGB(165, 243, 252),
        BorderTransparency = 0.89,
        BorderStrongTransparency = 0.75,

        Text = Color3.fromRGB(240, 253, 255),
        TextMuted = Color3.fromRGB(152, 178, 200),
        TextDim = Color3.fromRGB(96, 124, 148),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(251, 113, 133),
        Info = Color3.fromRGB(34, 211, 238),

        GlassTransparency = 0.08,
        GlowTransparency = 0.80,
    },

    ["Cyber Violet"] = {
        Name = "Cyber Violet",
        Accent = Color3.fromRGB(217, 70, 239),          -- Neon Fuchsia
        AccentSecondary = Color3.fromRGB(129, 140, 248),-- Indigo Pulse
        AccentTertiary = Color3.fromRGB(56, 189, 248),  -- Electric Sky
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

    ["Sunset Vapor"] = {
        Name = "Sunset Vapor",
        Accent = Color3.fromRGB(251, 113, 133),         -- Coral Pink
        AccentSecondary = Color3.fromRGB(245, 158, 11), -- Warm Amber
        AccentTertiary = Color3.fromRGB(168, 85, 247),  -- Violet Dusk
        AccentHover = Color3.fromRGB(253, 144, 160),
        AccentDark = Color3.fromRGB(136, 19, 55),

        Background = Color3.fromRGB(15, 10, 16),
        Sidebar = Color3.fromRGB(20, 14, 22),
        Topbar = Color3.fromRGB(22, 15, 24),
        Surface = Color3.fromRGB(29, 20, 32),
        SurfaceElevated = Color3.fromRGB(39, 26, 42),
        SurfaceHover = Color3.fromRGB(50, 34, 54),
        Input = Color3.fromRGB(20, 13, 21),

        Border = Color3.fromRGB(253, 186, 116),
        BorderTransparency = 0.89,
        BorderStrongTransparency = 0.75,

        Text = Color3.fromRGB(255, 245, 240),
        TextMuted = Color3.fromRGB(196, 164, 172),
        TextDim = Color3.fromRGB(136, 104, 116),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
        Info = Color3.fromRGB(168, 85, 247),

        GlassTransparency = 0.07,
        GlowTransparency = 0.79,
    },

    ["Neon Tokyo"] = {
        Name = "Neon Tokyo",
        Accent = Color3.fromRGB(236, 72, 153),          -- Hot Magenta
        AccentSecondary = Color3.fromRGB(139, 92, 246), -- Electric Purple
        AccentTertiary = Color3.fromRGB(6, 182, 212),   -- Cyber Cyan
        AccentHover = Color3.fromRGB(244, 114, 182),
        AccentDark = Color3.fromRGB(131, 24, 67),

        Background = Color3.fromRGB(9, 8, 17),
        Sidebar = Color3.fromRGB(13, 11, 24),
        Topbar = Color3.fromRGB(15, 12, 27),
        Surface = Color3.fromRGB(21, 17, 36),
        SurfaceElevated = Color3.fromRGB(29, 23, 49),
        SurfaceHover = Color3.fromRGB(39, 31, 64),
        Input = Color3.fromRGB(13, 11, 24),

        Border = Color3.fromRGB(249, 168, 212),
        BorderTransparency = 0.88,
        BorderStrongTransparency = 0.73,

        Text = Color3.fromRGB(253, 242, 248),
        TextMuted = Color3.fromRGB(178, 158, 206),
        TextDim = Color3.fromRGB(118, 98, 148),

        Success = Color3.fromRGB(45, 212, 191),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
        Info = Color3.fromRGB(6, 182, 212),

        GlassTransparency = 0.07,
        GlowTransparency = 0.77,
    },

    ["Royal Gold"] = {
        Name = "Royal Gold",
        Accent = Color3.fromRGB(251, 191, 36),          -- Rich Gold
        AccentSecondary = Color3.fromRGB(249, 115, 22), -- Molten Amber
        AccentTertiary = Color3.fromRGB(225, 29, 72),   -- Ruby Crimson
        AccentHover = Color3.fromRGB(252, 211, 77),
        AccentDark = Color3.fromRGB(146, 64, 14),

        Background = Color3.fromRGB(13, 11, 9),
        Sidebar = Color3.fromRGB(18, 15, 12),
        Topbar = Color3.fromRGB(20, 17, 13),
        Surface = Color3.fromRGB(27, 22, 18),
        SurfaceElevated = Color3.fromRGB(36, 29, 23),
        SurfaceHover = Color3.fromRGB(47, 38, 30),
        Input = Color3.fromRGB(18, 15, 12),

        Border = Color3.fromRGB(253, 230, 138),
        BorderTransparency = 0.89,
        BorderStrongTransparency = 0.75,

        Text = Color3.fromRGB(255, 251, 235),
        TextMuted = Color3.fromRGB(196, 176, 148),
        TextDim = Color3.fromRGB(136, 116, 92),

        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
        Info = Color3.fromRGB(251, 146, 60),

        GlassTransparency = 0.08,
        GlowTransparency = 0.80,
    },

    ["Midnight Ocean"] = {
        Name = "Midnight Ocean",
        Accent = Color3.fromRGB(56, 189, 248),
        AccentSecondary = Color3.fromRGB(45, 212, 191),
        AccentTertiary = Color3.fromRGB(129, 140, 248),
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
        AccentTertiary = Color3.fromRGB(56, 189, 248),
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
        AccentTertiary = Color3.fromRGB(192, 38, 211),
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
        AccentTertiary = Color3.fromRGB(236, 72, 153),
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
    "Aurora Prism",
    "Cyber Violet",
    "Sunset Vapor",
    "Neon Tokyo",
    "Royal Gold",
    "Midnight Ocean",
    "Emerald Frost",
    "Crimson Core",
    "Solar Light",
}

-- 54 handcrafted 3-stop gradient color presets (Primary → Secondary → Tertiary)
local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local _colorDefs = {
    -- Violets & Purples (8)
    { "Electric Violet",  rgb(139, 92, 246),  rgb(56, 189, 248),  rgb(236, 72, 153) },
    { "Amethyst Haze",    rgb(168, 85, 247),  rgb(129, 140, 248), rgb(244, 114, 182) },
    { "Royal Purple",     rgb(124, 58, 237),  rgb(192, 38, 211),  rgb(79, 70, 229) },
    { "Grape Soda",       rgb(147, 51, 234),  rgb(217, 70, 239),  rgb(99, 102, 241) },
    { "Lavender Mist",    rgb(196, 181, 253), rgb(165, 180, 252), rgb(249, 168, 212) },
    { "Phantom Indigo",   rgb(79, 70, 229),   rgb(139, 92, 246),  rgb(56, 189, 248) },
    { "Orchid Bloom",     rgb(217, 70, 239),  rgb(232, 121, 249), rgb(168, 85, 247) },
    { "Midnight Plum",    rgb(107, 33, 168),  rgb(190, 24, 93),   rgb(67, 56, 202) },

    -- Blues & Cyans (8)
    { "Ice Cyan",         rgb(34, 211, 238),  rgb(56, 189, 248),  rgb(129, 140, 248) },
    { "Sapphire Glow",    rgb(37, 99, 235),   rgb(59, 130, 246),  rgb(34, 211, 238) },
    { "Cobalt Wave",      rgb(29, 78, 216),   rgb(14, 165, 233),  rgb(45, 212, 191) },
    { "Arctic Sky",       rgb(125, 211, 252), rgb(56, 189, 248),  rgb(165, 243, 252) },
    { "Deep Azure",       rgb(2, 132, 199),   rgb(37, 99, 235),   rgb(99, 102, 241) },
    { "Electric Blue",    rgb(59, 130, 246),  rgb(96, 165, 250),  rgb(168, 85, 247) },
    { "Frost Glacier",    rgb(103, 232, 249), rgb(147, 197, 253), rgb(196, 181, 253) },
    { "Cerulean Pulse",   rgb(14, 165, 233),  rgb(6, 182, 212),   rgb(52, 211, 153) },

    -- Greens & Emeralds (7)
    { "Emerald Mint",     rgb(16, 185, 129),  rgb(45, 212, 191),  rgb(56, 189, 248) },
    { "Jade Matrix",      rgb(5, 150, 105),   rgb(16, 185, 129),  rgb(132, 204, 22) },
    { "Venom Lime",       rgb(132, 204, 22),  rgb(74, 222, 128),  rgb(34, 211, 238) },
    { "Forest Glow",      rgb(22, 163, 74),   rgb(16, 185, 129),  rgb(20, 184, 166) },
    { "Teal Lagoon",      rgb(20, 184, 166),  rgb(6, 182, 212),   rgb(59, 130, 246) },
    { "Cyber Acid",       rgb(163, 230, 53),  rgb(52, 211, 153),  rgb(45, 212, 191) },
    { "Seafoam Breeze",   rgb(110, 231, 183), rgb(94, 234, 212),  rgb(125, 211, 252) },

    -- Golds, Ambers & Oranges (7)
    { "Liquid Gold",      rgb(251, 191, 36),  rgb(245, 158, 11),  rgb(253, 224, 71) },
    { "Solar Flare",      rgb(249, 115, 22),  rgb(251, 191, 36),  rgb(239, 68, 68) },
    { "Tangerine Glow",   rgb(251, 146, 60),  rgb(249, 115, 22),  rgb(244, 63, 94) },
    { "Honey Amber",      rgb(245, 158, 11),  rgb(251, 146, 60),  rgb(253, 230, 138) },
    { "Molten Copper",    rgb(234, 88, 12),   rgb(217, 119, 6),   rgb(225, 29, 72) },
    { "Peach Sunset",     rgb(253, 186, 116), rgb(251, 113, 133), rgb(196, 181, 253) },
    { "Sunburst",         rgb(250, 204, 21),  rgb(251, 146, 60),  rgb(244, 114, 182) },

    -- Reds, Roses & Pinks (8)
    { "Crimson Pulse",    rgb(244, 63, 94),   rgb(251, 113, 133), rgb(192, 38, 211) },
    { "Ruby Flame",       rgb(225, 29, 72),   rgb(239, 68, 68),   rgb(249, 115, 22) },
    { "Blood Moon",       rgb(185, 28, 28),   rgb(225, 29, 72),   rgb(147, 51, 234) },
    { "Sakura Pink",      rgb(244, 114, 182), rgb(251, 207, 232), rgb(196, 181, 253) },
    { "Hot Magenta",      rgb(236, 72, 153),  rgb(217, 70, 239),  rgb(139, 92, 246) },
    { "Coral Blush",      rgb(251, 113, 133), rgb(253, 164, 175), rgb(251, 146, 60) },
    { "Flamingo Neon",    rgb(249, 100, 175), rgb(244, 63, 94),   rgb(251, 191, 36) },
    { "Velvet Rose",      rgb(190, 18, 60),   rgb(236, 72, 153),  rgb(126, 34, 206) },

    -- Neon & Synthwave (6)
    { "Aurora Borealis",  rgb(52, 211, 153),  rgb(34, 211, 238),  rgb(139, 92, 246) },
    { "Miami Vice",       rgb(244, 114, 182), rgb(34, 211, 238),  rgb(129, 140, 248) },
    { "Hyperdrive",       rgb(236, 72, 153),  rgb(99, 102, 241),  rgb(34, 211, 238) },
    { "Plasma Beam",      rgb(168, 85, 247),  rgb(236, 72, 153),  rgb(251, 146, 60) },
    { "Cyberpunk",        rgb(250, 204, 21),  rgb(236, 72, 153),  rgb(6, 182, 212) },
    { "Ultraviolet",      rgb(109, 40, 217),  rgb(217, 70, 239),  rgb(34, 211, 238) },

    -- Ice, Silver & Pastels (5)
    { "Platinum Frost",   rgb(226, 232, 240), rgb(148, 163, 184), rgb(248, 250, 252) },
    { "Pearl Opal",       rgb(241, 245, 249), rgb(196, 181, 253), rgb(165, 243, 252) },
    { "Cotton Candy",     rgb(249, 168, 212), rgb(196, 181, 253), rgb(125, 211, 252) },
    { "Mint Cream",       rgb(167, 243, 208), rgb(153, 246, 228), rgb(224, 242, 254) },
    { "Starlight Silver", rgb(203, 213, 225), rgb(165, 180, 252), rgb(241, 245, 249) },

    -- Obsidian & Special (5)
    { "Void Eclipse",     rgb(99, 102, 241),  rgb(71, 85, 105),   rgb(14, 165, 233) },
    { "Obsidian Ember",   rgb(239, 68, 68),   rgb(245, 158, 11),  rgb(82, 82, 91) },
    { "Toxic Rain",       rgb(163, 230, 53),  rgb(16, 185, 129),  rgb(168, 85, 247) },
    { "Dragon Fire",      rgb(220, 38, 38),   rgb(249, 115, 22),  rgb(250, 204, 21) },
    { "Prism Rainbow",    rgb(244, 63, 94),   rgb(52, 211, 153),  rgb(99, 102, 241) },
}

Themes.ColorPresets = {}
Themes.ColorOrder = {}
for _, def in ipairs(_colorDefs) do
    local name, c1, c2, c3 = def[1], def[2], def[3], def[4]
    Themes.ColorPresets[name] = {
        Name = name,
        Accent = c1,
        AccentSecondary = c2,
        AccentTertiary = c3,
    }
    table.insert(Themes.ColorOrder, name)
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

    function manager:SetAccent(color, secondary, tertiary)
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
            self.Current.AccentSecondary = Color3.fromHSV((h + 0.11) % 1, math.clamp(s * 0.92, 0, 1), math.clamp(v * 1.05, 0, 1))
        end
        if typeof(tertiary) == "Color3" then
            self.Current.AccentTertiary = tertiary
        else
            self.Current.AccentTertiary = Color3.fromHSV((h + 0.23) % 1, math.clamp(s * 0.90, 0, 1), math.clamp(v * 1.05, 0, 1))
        end
        self:Apply(true)
    end

    function manager:SetColorPreset(nameOrTbl)
        local preset = type(nameOrTbl) == "string" and Themes.ColorPresets[nameOrTbl] or nameOrTbl
        if type(preset) ~= "table" or typeof(preset.Accent) ~= "Color3" then
            return false
        end
        self:SetAccent(preset.Accent, preset.AccentSecondary, preset.AccentTertiary)
        return true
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
