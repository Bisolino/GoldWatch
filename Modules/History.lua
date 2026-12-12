-- Modules/History.lua
local _, GW = ...
local H = GW.HistoryModule  -- Guaranteed by Bootstrap.lua

function H.ValidSessions()
    -- ✅ Retorna TODAS as sessões salvas (inclui 0g / negativas)
    return GW.DB.sessionHistory or {}
end

function H.LootLog()
    return GW.DB.lootHistory or {}
end

function H.DeleteAll()
    GW.Database.Wipe(GW.DB.sessionHistory)
    GW.Database.Wipe(GW.DB.lootHistory)
    print("|cFFFF6666" .. GW.T("HISTORY_DELETED") .. "|r")
    print("|cFF00FF00" .. GW.T("RELOAD_SUGGESTION") .. "|r")
    if GW.UI.HistoryWindow and GW.UI.HistoryWindow.Refresh then
        GW.UI.HistoryWindow.Refresh()
    end
end

function H.Ranking()
    local list = {}
    for key, zd in pairs(GW.DB.zoneData or {}) do
        local avg = GW.Sessions.AverageForZone(key)
        if avg and avg > 0 then
            table.insert(list, {
                name    = key,
                avg     = avg,
                samples = #(zd.historicalGPH or {}),
            })
        end
    end
    table.sort(list, function(a, b) return a.avg > b.avg end)
    return list
end