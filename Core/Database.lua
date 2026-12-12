-- Core/Database.lua
-- Also acts as namespace bootstrap: since this file is loaded right
-- after Locales/Locale.lua, anything that ran here is guaranteed to
-- exist for all downstream files (Settings, Modules, UI, ...).
local _, GW = ...

-- ============================================================
-- Bootstrap: create every namespace if it doesn't exist yet.
-- ============================================================
GW.Money         = GW.Money         or {}
GW.Time          = GW.Time          or {}
GW.ItemPricing   = GW.ItemPricing   or {}
GW.Tracking      = GW.Tracking      or {}
GW.Sessions      = GW.Sessions      or {}
GW.Goals         = GW.Goals         or {}
GW.HistoryModule = GW.HistoryModule or {}
GW.Rankings      = GW.Rankings      or {}
GW.Hyperspawn    = GW.Hyperspawn    or {}
GW.Loot          = GW.Loot          or {}
GW.Events        = GW.Events        or {}
GW.Export        = GW.Export        or {}
GW.Database      = GW.Database      or {}
GW.Settings      = GW.Settings      or {}
GW.Migrations    = GW.Migrations    or {}
GW.Init          = GW.Init          or {}
GW.Commands      = GW.Commands      or {}

GW.UI                  = GW.UI or {}
GW.UI.Factory          = GW.UI.Factory          or {}
GW.UI.Skin             = GW.UI.Skin             or {}
GW.UI.Main             = GW.UI.Main             or {}
GW.UI.Config           = GW.UI.Config           or {}
GW.UI.HistoryWindow    = GW.UI.HistoryWindow    or {}
GW.UI.RankingsWindow   = GW.UI.RankingsWindow   or {}
GW.UI.GoalWindow       = GW.UI.GoalWindow       or {}
GW.UI.Minimap          = GW.UI.Minimap          or {}
GW.UI.Alerts           = GW.UI.Alerts           or {}
GW.UI.HUD              = GW.UI.HUD              or {}

-- ============================================================
-- Database implementation
-- ============================================================
local D = GW.Database

GW.DB  = nil
GW.GDB = nil

function D.Load()
    GoldWatchDB = GoldWatchDB or {}
    GoldWatchDB.version     = GoldWatchDB.version     or 1
    GoldWatchDB.globalZones = GoldWatchDB.globalZones or {}
    GoldWatchDB.globalGPH   = GoldWatchDB.globalGPH   or {}
    GW.GDB = GoldWatchDB

    GoldWatchCharDB = GoldWatchCharDB or {}
    GW.DB = GoldWatchCharDB

    if GW.Migrations and GW.Migrations.Run then
        GW.Migrations.Run(GW.DB)
    end
    if GW.Settings and GW.Settings.ApplyDefaults then
        GW.Settings.ApplyDefaults(GW.DB)
    end
    if GW.L and GW.L.Set then
        GW.L.Set(GW.DB.locale or "enUS")
    end
end

function D.Wipe(t)
    if type(t) ~= "table" then return end
    for k in pairs(t) do t[k] = nil end
end

--- ✅ ResetCharacter preserva TODAS as preferências visuais e de UI
function D.ResetCharacter()
    local fresh = {}
    
    -- Cria a base de dados limpa com os padrões
    if GW.Settings and GW.Settings.ApplyDefaults then
        GW.Settings.ApplyDefaults(fresh)
    end
    
    -- ✅ Restaura as configurações que NÃO devem ser apagadas
    if GW.DB then
        fresh.locale         = GW.DB.locale
        fresh.showMinimap    = GW.DB.showMinimap
        fresh.updateInterval = GW.DB.updateInterval
        
        -- Aparência
        fresh.skinBgColor    = GW.DB.skinBgColor
        fresh.skinTextColor  = GW.DB.skinTextColor
        fresh.factionLogo    = GW.DB.factionLogo
        
        -- Posição do HUD
        fresh.showHUD        = GW.DB.showHUD
        fresh.hudX           = GW.DB.hudX
        fresh.hudY           = GW.DB.hudY
    end
    
    GoldWatchCharDB = fresh
    GW.DB = GoldWatchCharDB
end

function D.ResetGlobal()
    GoldWatchDB = {
        version     = 1,
        globalZones = {},
        globalGPH   = {},
    }
    GW.GDB = GoldWatchDB
end