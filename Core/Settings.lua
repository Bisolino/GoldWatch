-- Core/Settings.lua
local _, GW = ...
GW.Settings = GW.Settings or {}
local S = GW.Settings

local DEFAULTS = {
    locale               = "enUS",
    showMinimap          = true,
    updateInterval       = 3,
    debugMode            = false,
    trackItemValues      = false,
    hyperspawnMode       = "alert",
    hyperspawnThreshold  = 1.5,
    hyperspawnCooldown   = 300,
    alertSound           = "sound1",
    maxHistoricalSamples = 50,
    maxSessions          = 50,
    maxLootLog           = 100,
    
    -- ✅ Cores customizáveis
    skinBgColor          = {0.1, 0.1, 0.1, 0.9},
    skinTextColor        = {1, 1, 1},

    -- ✅ HUD Flutuante
    showHUD              = false,
    hudX                 = 0,
    hudY                 = -150,
    
    -- ✅ Brasão de Facção
    factionLogo          = "none",

    -- ✅ Estado da sessão
    isTracking           = false,
    isPaused             = false,
    sessionStart         = 0,
    startMoney           = 0,
    earnings             = {0, 0, 0},
    locations            = {},
    lastZone             = nil,
    itemValues           = {},
    sessionHadHyperspawn = false,   -- ✅ NOVO: marca se a sessão teve hiperspawn
    
    -- ✅ SEPARAÇÃO DE VALORES (AQUI está a correção)
    totalItemValueAH     = 0,  -- Projeção se vender no leilão
    totalItemValueVendor = 0,  -- Projeção se vender no NPC
    
    hyperspawnAlerts     = {},
    lastHyperspawnAlert  = 0,
    goal                 = { target = 0, progress = 0, startMoney = 0, isActive = false },
    lastSession          = nil,
    sessionHistory       = {},
    lootHistory          = {},
    zoneData             = {},
    historicalGPH        = {},
}

function S.Clone(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, val in pairs(v) do out[k] = S.Clone(val) end
    return out
end

function S.ApplyDefaults(t)
    if type(t) ~= "table" then return end
    for key, default in pairs(DEFAULTS) do
        if t[key] == nil then
            if type(default) == "table" then
                t[key] = S.Clone(default)
            else
                t[key] = default
            end
        end
    end
    t.updateInterval      = math.max(1, math.min(5, tonumber(t.updateInterval) or 3))
    t.hyperspawnThreshold = math.max(1.1, math.min(3.0, tonumber(t.hyperspawnThreshold) or 1.5))
    t.maxHistoricalSamples = math.max(5, tonumber(t.maxHistoricalSamples) or 50)
    t.maxSessions          = math.max(5, tonumber(t.maxSessions) or 50)
    t.maxLootLog           = math.max(10, tonumber(t.maxLootLog) or 100)
end