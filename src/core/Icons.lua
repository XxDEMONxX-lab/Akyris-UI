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

-- Build the signature Akyris crystal prism emblem (pure geometry!)
function Icons.BuildLogo(parent, accent, accent2, size)
    size = size or 22
    local holder = Services.Create("Frame", {
        Name = "AkyrisLogo",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = parent,
    })

    -- Outer rotated diamond facet
    local outer = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.72, 0.72),
        Rotation = 45,
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        Parent = holder,
    }, {
        Services.Corner(math.max(3, math.floor(size * 0.18))),
        Services.Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, accent),
                ColorSequenceKeypoint.new(1, accent2 or accent),
            }),
            Rotation = 45,
        }),
    })

    -- Inner crisp negative crystal core
    local inner = Services.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.36, 0.36),
        Rotation = 45,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Parent = holder,
    }, {
        Services.Corner(math.max(2, math.floor(size * 0.08))),
    })

    return holder, outer, inner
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
