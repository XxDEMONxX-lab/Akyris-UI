--[[
    Akyris UI — Smooth Damped Drag & Resize Controller
    Supports Mouse & Touch, optional viewport clamping, and spring-smoothed motion.
]]

local Services = require("core/Services")
local Animation = require("core/Animation")

local DragResize = {}
local UIS = Services.UserInputService

local function isPointerDown(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

function DragResize.MakeDraggable(frame, handle, options, maid)
    options = options or {}
    handle = handle or frame
    local clampToScreen = options.Clamp ~= false
    local smooth = options.Smooth ~= false
    local onDragStart = options.OnDragStart
    local onDragEnd = options.OnDragEnd

    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startOffset = nil
    local posSpring = nil

    local function getCurrentCenterOffset()
        return Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
    end

    if smooth then
        posSpring = Animation.Spring.new(getCurrentCenterOffset(), 420, 34, function(v)
            frame.Position = UDim2.new(frame.Position.X.Scale, math.floor(v.X + 0.5), frame.Position.Y.Scale, math.floor(v.Y + 0.5))
        end)
        if maid then
            maid:Give(posSpring)
        end
    end

    local function clampOffset(targetX, targetY)
        if not clampToScreen then
            return targetX, targetY
        end
        local vp = Services.GetViewportSize()
        local size = frame.AbsoluteSize
        local anchor = frame.AnchorPoint
        local scaleX = frame.Position.X.Scale * vp.X
        local scaleY = frame.Position.Y.Scale * vp.Y

        local pad = 12
        local minLeft = pad
        local maxLeft = math.max(pad, vp.X - size.X - pad)
        local minTop = pad
        local maxTop = math.max(pad, vp.Y - size.Y - pad)

        local worldLeft = scaleX + targetX - size.X * anchor.X
        local worldTop = scaleY + targetY - size.Y * anchor.Y

        worldLeft = Services.Clamp(worldLeft, minLeft, maxLeft)
        worldTop = Services.Clamp(worldTop, minTop, maxTop)

        return worldLeft - scaleX + size.X * anchor.X, worldTop - scaleY + size.Y * anchor.Y
    end

    local c1 = handle.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            if options.CanDrag and not options.CanDrag() then
                return
            end
            dragging = true
            dragInput = input
            dragStart = input.Position
            startOffset = getCurrentCenterOffset()
            if posSpring then
                posSpring:Snap(startOffset)
            end
            if onDragStart then
                onDragStart()
            end
        end
    end)

    local c2 = UIS.InputChanged:Connect(function(input)
        if not dragging or not isPointerMove(input) then
            return
        end
        if dragInput and input.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
            return
        end
        local delta = input.Position - dragStart
        local nx, ny = clampOffset(startOffset.X + delta.X, startOffset.Y + delta.Y)
        if posSpring then
            posSpring:SetTarget(Vector2.new(nx, ny))
        else
            frame.Position = UDim2.new(frame.Position.X.Scale, nx, frame.Position.Y.Scale, ny)
        end
    end)

    local c3 = UIS.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or isPointerDown(input)) then
            dragging = false
            dragInput = nil
            if onDragEnd then
                onDragEnd()
            end
        end
    end)

    if maid then
        maid:Give(c1)
        maid:Give(c2)
        maid:Give(c3)
    end

    return {
        SetPosition = function(pos, instant)
            if posSpring then
                if instant then
                    frame.Position = pos
                    posSpring:Snap(Vector2.new(pos.X.Offset, pos.Y.Offset))
                else
                    frame.Position = UDim2.new(pos.X.Scale, frame.Position.X.Offset, pos.Y.Scale, frame.Position.Y.Offset)
                    posSpring:SetTarget(Vector2.new(pos.X.Offset, pos.Y.Offset))
                end
            else
                frame.Position = pos
            end
        end,
        Destroy = function()
            c1:Disconnect()
            c2:Disconnect()
            c3:Disconnect()
            if posSpring then
                posSpring:Destroy()
            end
        end,
    }
end

function DragResize.MakeResizable(frame, handle, options, maid)
    options = options or {}
    local minSize = options.MinSize or Vector2.new(520, 360)
    local maxSize = options.MaxSize or Vector2.new(1120, 760)
    local onResize = options.OnResize

    local resizing = false
    local startPos = nil
    local startSize = nil
    local dragInput = nil

    local sizeSpring = Animation.Spring.new(Vector2.new(frame.Size.X.Offset, frame.Size.Y.Offset), 440, 36, function(v)
        frame.Size = UDim2.fromOffset(math.floor(v.X + 0.5), math.floor(v.Y + 0.5))
        if onResize then
            onResize(v)
        end
    end)
    if maid then
        maid:Give(sizeSpring)
    end

    local c1 = handle.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            resizing = true
            dragInput = input
            startPos = input.Position
            startSize = Vector2.new(frame.AbsoluteSize.X, frame.AbsoluteSize.Y)
            sizeSpring:Snap(startSize)
        end
    end)

    local c2 = UIS.InputChanged:Connect(function(input)
        if not resizing or not isPointerMove(input) then
            return
        end
        if dragInput and input.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
            return
        end
        local vp = Services.GetViewportSize()
        local delta = input.Position - startPos
        local effMaxX = math.min(maxSize.X, vp.X - 32)
        local effMaxY = math.min(maxSize.Y, vp.Y - 32)
        local nw = Services.Clamp(startSize.X + delta.X, minSize.X, math.max(minSize.X, effMaxX))
        local nh = Services.Clamp(startSize.Y + delta.Y, minSize.Y, math.max(minSize.Y, effMaxY))
        sizeSpring:SetTarget(Vector2.new(nw, nh))
    end)

    local c3 = UIS.InputEnded:Connect(function(input)
        if resizing and (input == dragInput or isPointerDown(input)) then
            resizing = false
            dragInput = nil
        end
    end)

    if maid then
        maid:Give(c1)
        maid:Give(c2)
        maid:Give(c3)
    end

    return {
        SnapSize = function(w, h)
            sizeSpring:Snap(Vector2.new(w, h))
        end,
        SetSize = function(w, h)
            sizeSpring:SetTarget(Vector2.new(w, h))
        end,
    }
end

return DragResize
