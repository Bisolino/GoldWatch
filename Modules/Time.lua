-- Modules/Time.lua
local _, GW = ...
local T = GW.Time  -- Guaranteed by Bootstrap.lua
local floor, format = math.floor, string.format

function T.FormatClock(seconds)
    seconds = floor(tonumber(seconds) or 0)
    if seconds < 0 then seconds = 0 end
    local h = floor(seconds / 3600)
    local m = floor((seconds % 3600) / 60)
    local s = seconds % 60
    return format("%02d:%02d:%02d", h, m, s)
end

function T.FormatShort(seconds)
    seconds = floor(tonumber(seconds) or 0)
    if seconds < 60 then return format("%ds", seconds) end
    local m = floor(seconds / 60)
    if m < 60 then return format("%dm", m) end
    local h = floor(m / 60)
    m = m % 60
    return format("%dh %dm", h, m)
end