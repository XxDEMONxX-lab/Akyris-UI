--[[
    Akyris UI — Vector Primitives & Icon Resolver
    Renders razor-sharp, resolution-independent geometric icons with zero asset
    loading delay or moderation risk, while also supporting raw rbxassetid://
    strings and curated Lucide-compatible aliases.
]]

local Services = require("core/Services")

local Icons = {}

-- Optional curated Unicode glyphs for crisp minimal iconography alongside geometric builders
Icons.Glyphs = {
    home = "⌂",
    house = "⌂",
    dashboard = "◈",
    overview = "◈",
    combat = "⚔",
    sword = "⚔",
    target = "◎",
    aim = "◎",
    eye = "◉",
    visuals = "◉",
    esp = "◉",
    player = "☺",
    user = "☺",
    users = "☻",
    shield = "⛨",
    defense = "⛨",
    zap = "⚡",
    bolt = "⚡",
    flash = "⚡",
    power = "⏻",
    world = "◎",
    globe = "◎",
    map = "⬡",
    compass = "✦",
    star = "★",
    spark = "✦",
    sparkles = "✦",
    flame = "▲",
    fire = "▲",
    settings = "⚙",
    gear = "⚙",
    sliders = "≡",
    tune = "≡",
    config = "▤",
    folder = "▤",
    file = "▥",
    save = "▣",
    load = "▦",
    trash = "✕",
    delete = "✕",
    terminal = ">_",
    code = "</>",
    script = "</>",
    bug = "◈",
    info = "i",
    warn = "!",
    warning = "!",
    alert = "!",
    error = "✕",
    check = "✓",
    success = "✓",
    lock = "▣",
    key = "⚿",
    palette = "◐",
    theme = "◐",
    brush = "◐",
    bell = "◈",
    notify = "◈",
    search = "⌕",
    clock = "◷",
    time = "◷",
    layers = "◫",
    box = "□",
    cube = "◩",
    diamond = "◆",
    crown = "♛",
    heart = "♥",
    link = "∞",
    copy = "⧉",
    play = "▶",
    pause = "❚❚",
    refresh = "↻",
    sync = "↻",
    plus = "+",
    minus = "−",
    x = "×",
    close = "×",
    chevron_right = "›",
    chevron_down = "⌄",
    arrow_right = "→",
    misc = "❖",
    other = "❖",
    grid = "⊞",
}

-- Pure-geometry icon builders for ultra-crisp chrome & UI symbols
function Icons.BuildChevron(parent, color, size, direction)
    size = size or 12
    local holder = Services.Create("Frame", {
        Name = "Chevron",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    })
    local thick = math.max(1.5, size * 0.14)
    local arm = size * 0.48
    local arm1 = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(arm, thick),
        Position = UDim2.new(0.5, -arm * 0.28, 0.5, 0),
        Rotation = 45,
        Parent = holder,
    }, { Services.Corner(2) })
    local arm2 = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(arm, thick),
        Position = UDim2.new(0.5, arm * 0.28, 0.5, 0),
        Rotation = -45,
        Parent = holder,
    }, { Services.Corner(2) })
    if direction == "up" then
        holder.Rotation = 180
    elseif direction == "right" then
        holder.Rotation = -90
    elseif direction == "left" then
        holder.Rotation = 90
    end
    return holder, { arm1, arm2 }
end

function Icons.BuildCheck(parent, color, size)
    size = size or 12
    local holder = Services.Create("Frame", {
        Name = "Check",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    })
    local thick = math.max(1.6, size * 0.16)
    local a1 = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.36, thick),
        Position = UDim2.new(0.32, 0, 0.58, 0),
        Rotation = 45,
        Parent = holder,
    }, { Services.Corner(2) })
    local a2 = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.68, thick),
        Position = UDim2.new(0.62, 0, 0.45, 0),
        Rotation = -48,
        Parent = holder,
    }, { Services.Corner(2) })
    return holder, { a1, a2 }
end

function Icons.BuildClose(parent, color, size)
    size = size or 12
    local holder = Services.Create("Frame", {
        Name = "CloseIcon",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    })
    local thick = math.max(1.5, size * 0.14)
    local a1 = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.85, thick),
        Position = UDim2.fromScale(0.5, 0.5),
        Rotation = 45,
        Parent = holder,
    }, { Services.Corner(2) })
    local a2 = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.85, thick),
        Position = UDim2.fromScale(0.5, 0.5),
        Rotation = -45,
        Parent = holder,
    }, { Services.Corner(2) })
    return holder, { a1, a2 }
end

function Icons.BuildMinimize(parent, color, size)
    size = size or 12
    local bar = Services.Create("Frame", {
        Name = "MinimizeIcon",
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.78, math.max(1.6, size * 0.15)),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    }, { Services.Corner(2) })
    return bar, { bar }
end

function Icons.BuildSearch(parent, color, size)
    size = size or 13
    local holder = Services.Create("Frame", {
        Name = "SearchIcon",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    })
    local ringSize = math.floor(size * 0.68)
    local ring = Services.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(ringSize, ringSize),
        Position = UDim2.fromOffset(0, 0),
        Parent = holder,
    }, {
        Services.Corner(99),
    })
    local stroke = Services.Stroke(color, 1.5, 0)
    stroke.Parent = ring
    local handle = Services.Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.36, 1.6),
        Position = UDim2.fromOffset(size * 0.76, size * 0.76),
        Rotation = 45,
        Parent = holder,
    }, { Services.Corner(2) })
    return holder, ring, stroke, handle
end

-- Default Akyris Hub logo is a built-in pure-UI Red "A" emblem (loads instantly, zero asset failures).
-- Pass options.Logo = "rbxassetid://..." to override with a custom image.
Icons.DefaultLogo = nil

-- Build the Akyris Hub Red "A" emblem (pure UI primitives, crisp at any size)
function Icons.BuildLogo(parent, accent, size, customLogo)
    -- Backward-compat: tolerate callers passing (parent, accent, unused, size, customLogo)
    if typeof(size) == "Color3" then
        size = customLogo
        customLogo = nil
    end
    size = size or 22

    local redPrimary = Color3.fromRGB(239, 68, 68)   -- Vibrant Red
    local redBright = Color3.fromRGB(248, 82, 82)    -- Crisp Bright Red
    local redDark = Color3.fromRGB(28, 10, 14)       -- Deep Obsidian-Crimson tile

    local holder = Services.Create("Frame", {
        Name = "AkyrisLogo",
        BackgroundColor3 = redDark,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    }, {
        Services.Corner(math.max(4, math.floor(size * 0.28))),
    })

    local stroke = Services.Stroke(redPrimary, math.max(1, size >= 28 and 1.4 or 1), 0.22)
    stroke.Parent = holder

    -- Soft red inner glow backing
    local glowBg = Services.Create("Frame", {
        Name = "LogoGlow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = redPrimary,
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = holder,
    }, {
        Services.Corner(math.max(4, math.floor(size * 0.28))),
    })

    local logoId = customLogo or Icons.DefaultLogo
    if logoId then
        if type(logoId) == "number" or (type(logoId) == "string" and logoId:match("^%d+$")) then
            logoId = "rbxassetid://" .. tostring(logoId)
        end
        local img = Services.Create("ImageLabel", {
            Name = "LogoImage",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.92, 0.92),
            BackgroundTransparency = 1,
            Image = logoId,
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 2,
            Parent = holder,
        }, {
            Services.Corner(math.max(3, math.floor(size * 0.24))),
        })
        return holder, glowBg, img
    end

    -- Crisp bold geometric Red "A" lettermark
    local letter = Services.Create("TextLabel", {
        Name = "LogoLetter",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, size >= 24 and 0 or 0),
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBlack,
        Text = "A",
        TextSize = math.max(11, math.floor(size * 0.72 + 0.5)),
        TextColor3 = redBright,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 2,
        Parent = holder,
    })

    -- Subtle red accent underline bar beneath the "A" on larger tiles
    if size >= 22 then
        Services.Create("Frame", {
            Name = "LogoUnderline",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -math.max(2, math.floor(size * 0.1))),
            Size = UDim2.new(0.46, 0, 0, math.max(1.5, math.floor(size * 0.07))),
            BackgroundColor3 = redPrimary,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = holder,
        }, {
            Services.Corner(99),
        })
    end

    return holder, glowBg, letter
end

-- Resolves an icon specifier (asset ID, URL, or alias) into a clean UI element inside parent
function Icons.Render(parent, icon, color, size, zIndex)
    size = size or 16
    if not icon or icon == "" then
        return nil
    end

    local str = tostring(icon)
    local isAsset = str:match("^rbxassetid://") or str:match("^rbxasset://") or str:match("^https?://") or str:match("^%d+$")

    if isAsset then
        local assetId = str:match("^%d+$") and ("rbxassetid://" .. str) or str
        return Services.Create("ImageLabel", {
            Name = "Icon",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(size, size),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Image = assetId,
            ImageColor3 = color or Color3.fromRGB(255, 255, 255),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = zIndex or 2,
            Parent = parent,
        })
    end

    local key = string.lower(str):gsub("[%s%-]+", "_")
    if key == "search" then
        local holder = Icons.BuildSearch(parent, color, size)
        return holder
    elseif key == "check" or key == "success" then
        local holder = Icons.BuildCheck(parent, color, size)
        return holder
    elseif key == "x" or key == "close" then
        local holder = Icons.BuildClose(parent, color, size)
        return holder
    end

    local glyph = Icons.Glyphs[key] or str
    local fontSize = #glyph > 1 and math.max(10, size - 4) or math.max(12, size - 1)
    return Services.Create("TextLabel", {
        Name = "IconGlyph",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size + 2, size + 2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Font = Enum.Font.GothamBold,
        Text = glyph,
        TextSize = fontSize,
        TextColor3 = color or Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = zIndex or 2,
        Parent = parent,
    })
end

return Icons
