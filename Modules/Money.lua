-- Modules/Money.lua
local _, GW = ...
local M = GW.Money  -- Guaranteed by Bootstrap.lua
local floor, abs, format = math.floor, math.abs, string.format

local COPPER_PER_SILVER = 100
local COPPER_PER_GOLD   = 10000
local COPPER_PER_K      = 10000000

function M.ToCopper(tbl)
    if type(tbl) ~= "table" then return 0 end
    return (tonumber(tbl[1]) or 0) * COPPER_PER_GOLD
         + (tonumber(tbl[2]) or 0) * COPPER_PER_SILVER
         + (tonumber(tbl[3]) or 0)
end

function M.FromCopper(copper)
    copper = floor(tonumber(copper) or 0)
    local g = floor(copper / COPPER_PER_GOLD)
    local s = floor((copper % COPPER_PER_GOLD) / COPPER_PER_SILVER)
    local c = copper % COPPER_PER_SILVER
    return { g, s, c }
end

function M.Format(copper, colored)
    copper = tonumber(copper) or 0
    local neg = copper < 0
    copper = abs(copper)
    local g = floor(copper / COPPER_PER_GOLD)
    local s = floor((copper % COPPER_PER_GOLD) / COPPER_PER_SILVER)
    local c = copper % COPPER_PER_SILVER
    local sign = neg and "-" or ""
    if colored then
        return format("%s|cffffd700%d|rg |cffc7c7cf%d|rs |cffeda55f%d|rc", sign, g, s, c)
    end
    return format("%s%dg %ds %dc", sign, g, s, c)
end

function M.FormatTable(tbl, colored)
    return M.Format(M.ToCopper(tbl), colored)
end

function M.FormatShort(copper)
    copper = tonumber(copper) or 0
    local neg = copper < 0
    copper = abs(copper)
    local sign = neg and "-" or ""
    if copper >= COPPER_PER_K then
        return format("%s%.2fK", sign, copper / COPPER_PER_K)
    elseif copper >= COPPER_PER_GOLD * 100 then
        return format("%s%.1fg", sign, copper / COPPER_PER_GOLD)
    elseif copper >= COPPER_PER_GOLD then
        return format("%s%.1fg", sign, copper / COPPER_PER_GOLD)
    elseif copper >= COPPER_PER_SILVER then
        return format("%s%.0fs", sign, copper / COPPER_PER_SILVER)
    else
        return format("%s%dc", sign, copper)
    end
end

function M.FormatK(copper)
    copper = tonumber(copper) or 0
    local k = copper / COPPER_PER_K
    if abs(k) < 0.05 then return "0.0K" end
    if k >= 0 then
        return format("%.1fK", floor(k * 10) / 10)
    else
        return format("%.1fK", math.ceil(k * 10) / 10)
    end
end

function M.FromK(k)
    return floor((tonumber(k) or 0) * COPPER_PER_K)
end

M.COPPER_PER_GOLD   = COPPER_PER_GOLD
M.COPPER_PER_SILVER = COPPER_PER_SILVER
M.COPPER_PER_K      = COPPER_PER_K