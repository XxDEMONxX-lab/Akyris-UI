--[[
    Akyris Hub UI — Component Shared Helpers (Private / Internal)
    Handles Search Indexing, Flag/Element separation, Tooltip attachment,
    and reactive DependsOn conditional visibility.
]]

local Helpers = {}

function Helpers.RegisterElement(ctx, meta)
    if meta.Frame and meta.Name and meta.Name ~= "" then
        table.insert(ctx.SearchIndex, {
            Name = meta.Name or "",
            Description = meta.Description or "",
            Tab = ctx.Tab,
            Frame = meta.Frame,
            Section = ctx.SectionName or "",
        })
    end

    if meta.Flag and meta.Flag ~= "" then
        if ctx.Elements then
            ctx.Elements[meta.Flag] = meta.API
        end
        if ctx.Flags and meta.Value ~= nil then
            ctx.Flags[meta.Flag] = meta.Value
        end
    end

    -- Attach optional hover tooltip
    if meta.Tooltip and ctx.Tooltip and meta.Frame then
        ctx.Tooltip:Attach(meta.Frame, meta.Tooltip)
    end

    -- Reactive DependsOn conditional visibility
    if meta.DependsOn ~= nil and meta.Frame and ctx.FlagChanged then
        local dep = meta.DependsOn
        local function evaluate()
            local show = true
            if type(dep) == "function" then
                local ok, res = pcall(dep, ctx.Flags or {})
                show = ok and res == true
            elseif type(dep) == "string" then
                show = (ctx.Flags and ctx.Flags[dep] == true)
            elseif type(dep) == "table" then
                local fName = dep.Flag or dep[1]
                local expected = dep.Value
                if expected == nil then
                    expected = dep[2]
                end
                if expected == nil then
                    expected = true
                end
                local actual = ctx.Flags and ctx.Flags[fName]
                if dep.Not then
                    show = actual ~= expected
                else
                    show = actual == expected
                end
            end
            meta.Frame.Visible = show
        end
        local conn = ctx.FlagChanged:Connect(function()
            evaluate()
        end)
        if ctx.Maid then
            ctx.Maid:Give(conn)
        end
        evaluate()
    end
end

function Helpers.EmitFlag(ctx, flag, value)
    if not flag or flag == "" then
        return
    end
    if ctx.Flags then
        ctx.Flags[flag] = value
    end
    if ctx.FlagChanged then
        ctx.FlagChanged:Fire(flag, value)
    end
end

return Helpers
