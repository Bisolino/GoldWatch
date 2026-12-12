-- Modules/Tracking.lua
local _, GW = ...
GW.Tracking = GW.Tracking or {}
local Tr = GW.Tracking

function Tr.IsActive()
    return GW.DB ~= nil and GW.DB.isTracking == true and not GW.DB.isPaused
end

function Tr.IsTracking()
    return GW.DB ~= nil and GW.DB.isTracking == true
end

local zoneCache = nil
function Tr.CurrentZone()
    if not zoneCache then
        zoneCache = GetRealZoneText() or GW.T("UNKNOWN_ZONE")
    end
    return zoneCache
end

function Tr.InvalidateZoneCache()
    zoneCache = nil
end

function Tr.Start(resume)
    if not GW.DB then return end
    if not resume then
        -- ✅ FORÇA o dinheiro inicial a ser o valor EXATO ao clicar em Iniciar
        GW.DB.startMoney   = GetMoney()
        GW.DB.sessionStart = time()
        GW.DB.earnings     = {0, 0, 0}
        GW.DB.locations    = { Tr.CurrentZone() }
        GW.DB.lastZone     = Tr.CurrentZone()
        GW.DB.itemValues   = {}
        GW.DB.totalItemValueAH = 0
        GW.DB.totalItemValueVendor = 0
        GW.DB.hyperspawnAlerts = {}
        GW.DB.lastHyperspawnAlert = 0
        GW.DB.isPaused = false
        GW.DB.sessionHadHyperspawn = false   -- ✅ NOVO: nova sessão começa limpa
        print("|cFF00FF00" .. GW.T("TRACKING_STARTED") .. "|r")
    else
        print("|cFF00FF00" .. GW.T("TRACKING_RESUMED") .. "|r")
    end
    GW.DB.isTracking = true
    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then
        GW.UI.Main.Refresh()
    end
end

function Tr.Stop()
    if not Tr.IsTracking() then return end
    local session = GW.Sessions.BuildFromCurrent()
    GW.Sessions.Save(session)
    GW.DB.isTracking = false
    GW.DB.isPaused = false
    GW.DB.sessionStart = 0
    print("|cFFFF6666" .. GW.T("TRACKING_STOPPED") .. "|r")
    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then
        GW.UI.Main.Refresh()
    end
end

function Tr.MarkItemsAsSold()
    if not GW.DB then return end
    GW.DB.itemValues = {}
    GW.DB.totalItemValueAH = 0
    GW.DB.totalItemValueVendor = 0
    print("|cFF00FF00" .. GW.T("ITEMS_MARKED_SOLD") .. "|r")
    GW.UI.Main.Refresh()
end

function Tr.AddMoney(copper)
    if not Tr.IsActive() then return end
    copper = tonumber(copper) or 0
    local total = GW.Money.ToCopper(GW.DB.earnings) + copper
    GW.DB.earnings = GW.Money.FromCopper(total)
end

function Tr.CurrentGPH()
    if not GW.DB then return 0 end
    if not GW.DB.sessionStart or GW.DB.sessionStart == 0 then return 0 end
    local elapsed = time() - GW.DB.sessionStart
    if elapsed <= 0 then return 0 end
    local earningsCopper = GW.Money.ToCopper(GW.DB.earnings)
    return earningsCopper * 3600 / elapsed
end

function Tr.CurrentGPHFormatted()
    return GW.Money.Format(Tr.CurrentGPH(), true)
end

function Tr.Elapsed()
    if not GW.DB then return 0 end
    if not GW.DB.isTracking then return 0 end
    if not GW.DB.sessionStart or GW.DB.sessionStart == 0 then return 0 end
    local elapsed = time() - GW.DB.sessionStart
    -- ✅ Durante pause, "congela" o tempo (evita pico de GPH depois)
    if GW.DB.isPaused and GW.DB.pauseStartTime then
        elapsed = elapsed - (time() - GW.DB.pauseStartTime)
    end
    return math.max(0, elapsed)
end