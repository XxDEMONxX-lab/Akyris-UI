--[[
    Akyris Hub UI — Config Manager (Private / Internal)
    JSON serialization & import/export for all flag types (bool, number, string,
    array, Color3, RGBA table, EnumItem/KeyCode). Safe filesystem wrapper with
    automatic in-memory fallback when running in Studio or sandboxed executors.
]]

local Services = require("core/Services")

local Config = {}
Config.__index = Config

local function hasFS()
    return type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
end

local function ensureFolder(path)
    if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
        return false
    end
    local ok, exists = pcall(isfolder, path)
    if not ok or not exists then
        pcall(makefolder, path)
    end
    return true
end

local function encodeValue(val)
    local t = typeof(val)
    if t == "Color3" then
        return {
            __type = "Color3",
            r = Services.Round(val.R, 4),
            g = Services.Round(val.G, 4),
            b = Services.Round(val.B, 4),
        }
    elseif t == "EnumItem" then
        return {
            __type = "EnumItem",
            enumType = tostring(val.EnumType),
            name = val.Name,
        }
    elseif t == "table" then
        if val.__type == "Color3A" then
            local col = val.color
            if typeof(col) == "Color3" then
                return {
                    __type = "Color3A",
                    r = Services.Round(col.R, 4),
                    g = Services.Round(col.G, 4),
                    b = Services.Round(col.B, 4),
                    a = Services.Round(Services.Clamp(tonumber(val.alpha) or 1, 0, 1), 4),
                }
            end
            return val
        elseif val.__type then
            return val
        end
        local out = {}
        for k, v in pairs(val) do
            out[tostring(k)] = encodeValue(v)
        end
        return out
    elseif t == "boolean" or t == "number" or t == "string" then
        return val
    end
    return nil
end

local function decodeValue(val)
    if type(val) ~= "table" then
        return val
    end
    if val.__type == "Color3" then
        return Color3.new(val.r or 1, val.g or 1, val.b or 1)
    elseif val.__type == "Color3A" then
        return {
            __type = "Color3A",
            color = Color3.new(val.r or 1, val.g or 1, val.b or 1),
            alpha = Services.Clamp(tonumber(val.a) or 1, 0, 1),
        }
    elseif val.__type == "EnumItem" then
        if val.enumType == "KeyCode" and Enum.KeyCode[val.name] then
            return Enum.KeyCode[val.name]
        elseif val.enumType == "UserInputType" and Enum.UserInputType[val.name] then
            return Enum.UserInputType[val.name]
        end
        return val.name
    end
    local out = {}
    for k, v in pairs(val) do
        out[k] = decodeValue(v)
    end
    return out
end

function Config.new(folderName, extension)
    local self = setmetatable({
        Folder = folderName or "AkyrisHub/configs",
        Extension = extension or ".json",
        FileSystemAvailable = hasFS(),
        _memoryStore = {},
        _registry = {}, -- flag -> { Get = fn, Set = fn, Type = str }
    }, Config)

    if self.FileSystemAvailable then
        local parts = self.Folder:split("/")
        local acc = ""
        for _, part in ipairs(parts) do
            if part ~= "" then
                acc = acc == "" and part or (acc .. "/" .. part)
                ensureFolder(acc)
            end
        end
    end

    return self
end

function Config:Register(flag, entry)
    if type(flag) ~= "string" or flag == "" then
        return
    end
    if entry and entry.Default == nil and type(entry.Get) == "function" then
        local ok, def = pcall(entry.Get)
        if ok then
            entry.Default = def
        end
    end
    self._registry[flag] = entry
end

function Config:ResetToDefaults(silent)
    local count = 0
    for flag, entry in pairs(self._registry) do
        -- Skip internal UI theme flags unless user wants full reset
        if entry and entry.Default ~= nil and type(entry.Set) == "function" and not tostring(flag):match("^_Akyris") then
            local ok = pcall(entry.Set, entry.Default, silent == true)
            if ok then
                count += 1
            end
        end
    end
    return true, count
end

function Config:Unregister(flag)
    self._registry[flag] = nil
end

function Config:_filePath(name)
    local safe = tostring(name or "default"):gsub("[^%w%-%_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if safe == "" then
        safe = "default"
    end
    return self.Folder .. "/" .. safe .. self.Extension, safe
end

function Config:_autoLoadPath()
    return self.Folder .. "/_autoload.txt"
end

function Config:Serialize()
    local payload = {
        __meta = {
            library = "Akyris Hub UI",
            version = "1.0",
            savedAt = os.time and os.time() or 0,
        },
        flags = {},
    }
    for flag, entry in pairs(self._registry) do
        if entry and type(entry.Get) == "function" then
            local ok, val = pcall(entry.Get)
            if ok and val ~= nil then
                payload.flags[flag] = encodeValue(val)
            end
        end
    end
    local HttpService = Services.HttpService
    if HttpService then
        local ok, json = pcall(HttpService.JSONEncode, HttpService, payload)
        if ok then
            return json
        end
    end
    return "{}"
end

function Config:Deserialize(json)
    local HttpService = Services.HttpService
    if not HttpService or type(json) ~= "string" then
        return false, "Invalid JSON payload"
    end
    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
    if not ok or type(decoded) ~= "table" then
        return false, "Failed to parse JSON config"
    end
    local flags = decoded.flags or decoded
    local applied = 0
    for flag, rawVal in pairs(flags) do
        local entry = self._registry[flag]
        if entry and type(entry.Set) == "function" then
            local val = decodeValue(rawVal)
            local setOk = pcall(entry.Set, val, true)
            if setOk then
                applied += 1
            end
        end
    end
    return true, applied
end

function Config:Save(name)
    local path, safeName = self:_filePath(name)
    local json = self:Serialize()
    self._memoryStore[safeName] = json
    if self.FileSystemAvailable then
        local ok, err = pcall(writefile, path, json)
        if not ok then
            return false, tostring(err)
        end
    end
    return true, safeName
end

function Config:Load(name)
    local path, safeName = self:_filePath(name)
    local json = nil
    if self.FileSystemAvailable then
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            local readOk, content = pcall(readfile, path)
            if readOk and type(content) == "string" then
                json = content
            end
        end
    end
    if not json then
        json = self._memoryStore[safeName]
    end
    if not json then
        return false, "Config '" .. safeName .. "' not found"
    end
    return self:Deserialize(json)
end

function Config:Delete(name)
    local path, safeName = self:_filePath(name)
    self._memoryStore[safeName] = nil
    if self.FileSystemAvailable and type(delfile) == "function" then
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            local delOk, err = pcall(delfile, path)
            if not delOk then
                return false, tostring(err)
            end
        end
    end
    if self:GetAutoLoad() == safeName then
        self:ClearAutoLoad()
    end
    return true, safeName
end

function Config:List()
    local names = {}
    local seen = {}
    if self.FileSystemAvailable and type(listfiles) == "function" then
        local ok, files = pcall(listfiles, self.Folder)
        if ok and type(files) == "table" then
            for _, f in ipairs(files) do
                local base = tostring(f):match("([^/\\]+)$") or tostring(f)
                if base:sub(-#self.Extension) == self.Extension then
                    local clean = base:sub(1, -#self.Extension - 1)
                    if clean ~= "" and not seen[clean] then
                        seen[clean] = true
                        table.insert(names, clean)
                    end
                end
            end
        end
    end
    for k in pairs(self._memoryStore) do
        if not seen[k] then
            seen[k] = true
            table.insert(names, k)
        end
    end
    table.sort(names)
    return names
end

function Config:SetAutoLoad(name)
    local _, safeName = self:_filePath(name)
    self._autoLoadMem = safeName
    if self.FileSystemAvailable then
        pcall(writefile, self:_autoLoadPath(), safeName)
    end
    return true, safeName
end

function Config:GetAutoLoad()
    if self.FileSystemAvailable then
        local path = self:_autoLoadPath()
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            local readOk, content = pcall(readfile, path)
            if readOk and type(content) == "string" then
                local trimmed = Services.Trim(content)
                if trimmed ~= "" then
                    return trimmed
                end
            end
        end
    end
    return self._autoLoadMem
end

function Config:ClearAutoLoad()
    self._autoLoadMem = nil
    if self.FileSystemAvailable and type(delfile) == "function" then
        local path = self:_autoLoadPath()
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            pcall(delfile, path)
        end
    end
end

function Config:ExportToClipboard()
    local json = self:Serialize()
    local ok = Services.CopyToClipboard(json)
    return ok, json
end

function Config:Import(jsonString)
    if type(jsonString) ~= "string" or Services.Trim(jsonString) == "" then
        return false, "Empty JSON string"
    end
    return self:Deserialize(jsonString)
end

function Config:ImportFromClipboard()
    local readClip = getclipboard or readclipboard or (typeof(syn) == "table" and syn.read_clipboard)
    if type(readClip) ~= "function" then
        return false, "Clipboard read API unavailable in this environment"
    end
    local ok, content = pcall(readClip)
    if not ok or type(content) ~= "string" then
        return false, "Failed to read clipboard"
    end
    return self:Import(content)
end

return Config
