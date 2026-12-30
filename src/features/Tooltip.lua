--[[
    Akyris Hub UI — Floating Hover Tooltip System (Private / Internal)
    Singleton glass tooltip pill that follows the pointer with a soft hover
    delay and viewport clamping.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")

local Tooltip = {}
local UIS = Services.UserInputService

function Tooltip.CreateManager(screenGui, themeMgr, maid)
    local mgr = {}

    local card = Services.Create("Frame", {
        Name = "AkyrisTooltip",
        BackgroundColor3 = themeMgr.Current.SurfaceElevated,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        Visible = false,
        ZIndex = 980,
        Parent = screenGui,
    }, {
        Services.Corner(8),
        Services.Padding(6, 10, 6, 10),
    })
    themeMgr:Bind(card, "BackgroundColor3", "SurfaceElevated")

    local stroke = Services.Stroke(themeMgr.Current.Border, 1, 1)
    stroke.Parent = card
    themeMgr:Bind(stroke, "Color", "Border")

    local label = Services.Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        Font = Enum.Font.GothamMedium,
        Text = "",
        TextSize = 11,
        TextColor3 = themeMgr.Current.Text,
        TextTransparency = 1,
        TextWrapped = true,
        RichText = true,
        ZIndex = 981,
        Parent = card,
    })
    themeMgr:Bind(label, "TextColor3", "Text")

    local maxSize = Services.Create("UISizeConstraint", {
        MaxSize = Vector2.new(240, 120),
        Parent = card,
    })
    _ = maxSize

    local activeOwner = nil
    local hoverToken = 0

    local function positionAt(pos)
        local vp = Services.GetViewportSize()
        local w = card.AbsoluteSize.X
        local h = card.AbsoluteSize.Y
        local x = pos.X + 14
        local y = pos.Y + 14
        if x + w + 12 > vp.X then
            x = math.max(12, pos.X - w - 12)
        end
        if y + h + 12 > vp.Y then
            y = math.max(12, pos.Y - h - 12)
        end
        card.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
    end

    if UIS and UIS.InputChanged then
        maid:Connect(UIS.InputChanged, function(input)
            if activeOwner and input.UserInputType == Enum.UserInputType.MouseMovement and card.Visible then
                positionAt(input.Position)
            end
        end)
    end

    function mgr:Show(owner, text)
        if not text or text == "" then
            return
        end
        hoverToken += 1
        local myToken = hoverToken
        activeOwner = owner
        task.delay(0.28, function()
            if activeOwner == owner and hoverToken == myToken and card and card.Parent then
                label.Text = tostring(text)
                card.Visible = true
                if UIS and UIS.GetMouseLocation then
                    local ok, mp = pcall(function() return UIS:GetMouseLocation() end)
                    if ok and mp then
                        positionAt(mp)
                    end
                end
                Animation.Tween(card, { BackgroundTransparency = 0.06 }, 0.16)
                Animation.Tween(stroke, { Transparency = themeMgr.Current.BorderStrongTransparency }, 0.16)
                Animation.Tween(label, { TextTransparency = 0 }, 0.16)
            end
        end)
    end

    function mgr:Hide(owner)
        if owner and activeOwner ~= owner then
            return
        end
        hoverToken += 1
        activeOwner = nil
        if card and card.Parent then
            Animation.Tween(card, { BackgroundTransparency = 1 }, 0.12)
            Animation.Tween(stroke, { Transparency = 1 }, 0.12)
            Animation.Tween(label, { TextTransparency = 1 }, 0.12)
            task.delay(0.13, function()
                if not activeOwner and card and card.Parent then
                    card.Visible = false
                end
            end)
        end
    end

    function mgr:Attach(guiObject, textOrFn)
        if not guiObject or not textOrFn then
            return
        end
        guiObject.MouseEnter:Connect(function()
            local txt = type(textOrFn) == "function" and textOrFn() or textOrFn
            self:Show(guiObject, txt)
        end)
        guiObject.MouseLeave:Connect(function()
            self:Hide(guiObject)
        end)
    end

    if maid then
        maid:Give(card)
    end

    return mgr
end

return Tooltip
