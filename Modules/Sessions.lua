-- Modules/Sessions.lua
local _, GW = ...
local S = GW.Sessions  -- Guaranteed by Bootstrap.lua

function S.BuildFromCurrent()
    local elapsed = GW.Tracking.Elapsed()
    if elapsed <= 0 then elapsed = 1 end
    local totalCopper = GW.Money.ToCopper(GW.DB.earnings)
    local counts, mainZone, maxCount = {}, nil, 0
    for _, zone in ipairs(GW.DB.locations or {}) do
        if zone then
            counts[zone] = (counts[zone] or 0) + 1
            if counts[zone] > maxCount then
                mainZone, maxCount = zone, counts[zone]
            end
        end
    end
    return {
        elapsed    = elapsed,
        earnings   = { unpack(GW.DB.earnings) },
        gph        = GW.Money.FromCopper(totalCopper * 3600 / elapsed),
        startTime  = GW.DB.sessionStart,
        locations  = { unpack(GW.DB.locations or {}) },
        mainZone   = mainZone or GW.T("UNKNOWN_ZONE"),
        hyperspawnAlerts = { unpack(GW.DB.hyperspawnAlerts or {}) },
        hadHyperspawn = GW.DB.sessionHadHyperspawn == true,   -- ✅ NOVO
        -- ✅ Pilar: apenas ouro líquido. Projeções de item são display por sessão.
    }
end

function S.Save(session)
    if not session or not session.elapsed or session.elapsed < 5 then return end

    -- ✅ Sempre salva no histórico (jogador vê a sessão)
    GW.DB.lastSession = session
    table.insert(GW.DB.sessionHistory, 1, session)
    while #GW.DB.sessionHistory > (GW.DB.maxSessions or 50) do
        table.remove(GW.DB.sessionHistory)
    end

    -- ✅ Sessões atípicas NÃO entram nas médias (protege histórico)
    if session.hadHyperspawn then return end

    -- ✅ Apenas GPH positivo alimenta as médias (mantém Ranking significativo)
    local totalCopper = GW.Money.ToCopper(session.earnings)
    if totalCopper <= 0 then return end

    local zoneKey = S.ZoneKey(session.mainZone)
    GW.DB.zoneData[zoneKey] = GW.DB.zoneData[zoneKey] or {
        historicalGPH = {},
        lastUpdated   = time(),
    }
    local zd = GW.DB.zoneData[zoneKey]
    local gphCopper = totalCopper * 3600 / session.elapsed
    table.insert(zd.historicalGPH, gphCopper)
    while #zd.historicalGPH > (GW.DB.maxHistoricalSamples or 50) do
        table.remove(zd.historicalGPH, 1)
    end
    zd.lastUpdated = time()

    table.insert(GW.GDB.globalGPH, gphCopper)
    while #GW.GDB.globalGPH > (GW.DB.maxHistoricalSamples or 50) do
        table.remove(GW.GDB.globalGPH, 1)
    end
end

function S.ZoneKey(name)
    return (tostring(name or ""):gsub("[%s%p]", ""))
end

function S.AverageForZone(zoneKey)
    local zd = GW.DB.zoneData and GW.DB.zoneData[zoneKey]
    if not zd or type(zd.historicalGPH) ~= "table" or #zd.historicalGPH == 0 then
        return nil
    end
    local sum, n = 0, 0
    for _, v in ipairs(zd.historicalGPH) do
        v = tonumber(v) or 0
        if v > 0 then sum, n = sum + v, n + 1 end
    end
    if n == 0 then return nil end
    return sum / n
end

function S.GlobalAverage()
    local list = GW.GDB and GW.GDB.globalGPH
    if not list or #list == 0 then return nil end
    local sum, n = 0, 0
    for _, v in ipairs(list) do
        v = tonumber(v) or 0
        if v > 0 then sum, n = sum + v, n + 1 end
    end
    if n == 0 then return nil end
    return sum / n
end

function S.BestAverageForCurrentZone()
    local key = S.ZoneKey(GW.Tracking.CurrentZone())
    return S.AverageForZone(key) or S.GlobalAverage() or 100000
end