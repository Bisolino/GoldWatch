-- Locales/Locale.lua
local addonName, GW = ...
_G[addonName] = GW   -- ✅ expõe GoldWatch global para /run e outros addons

GW.L = GW.L or {}
local L = GW.L
L.locales = L.locales or {}
L.current = L.current or "enUS"
L.fallback = L.fallback or "enUS"

function L.Register(code, data)
    if type(code) == "string" and type(data) == "table" then
        L.locales[code] = data
    end
end

function L.Set(code)
    if L.locales[code] then
        L.current = code
        return true
    end
    return false
end

function L.List()
    local t = {}
    for k in pairs(L.locales) do t[#t + 1] = k end
    table.sort(t)
    return t
end

function L.Get(key, ...)
    local entry = L.locales[L.current]
    local str = entry and entry[key]
    if not str then
        local fb = L.locales[L.fallback]
        str = fb and fb[key]
    end
    if not str then return tostring(key) end
    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, str, ...)
        if ok then return formatted end
    end
    return str
end

GW.T = function(key, ...) return L.Get(key, ...) end
