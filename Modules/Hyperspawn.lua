-- Modules/Hyperspawn.lua
local _, GW = ...
local HS = GW.Hyperspawn  -- Guaranteed by Bootstrap.lua

function HS.Check()
    if not GW.Tracking.IsActive() then return end
    local gph = GW.Tracking.CurrentGPH()
    if gph <= 0 then return end
    local avg = GW.Sessions.BestAverageForCurrentZone()
    if not avg or avg <= 0 then return end
    local pct = (gph / avg) * 100
    local threshold = (tonumber(GW.DB.hyperspawnThreshold) or 1.5) * 100
    if pct <= threshold then return end

    local now = time()
    local cooldown = tonumber(GW.DB.hyperspawnCooldown) or 300
    if now - (GW.DB.lastHyperspawnAlert or 0) < cooldown then return end
    GW.DB.lastHyperspawnAlert = now

    -- ✅ NOVO: marca a sessão inteira como atípica (não entra nas médias)
    GW.DB.sessionHadHyperspawn = true

    local overshoot = pct - 100
    table.insert(GW.DB.hyperspawnAlerts, {
        time = now,
        percentage = overshoot,
        gph = gph,
    })
    HS.Respond(overshoot)
end

function HS.Respond(percentage)
    local mode = GW.DB.hyperspawnMode or "alert"
    if mode == "alert" then
        GW.UI.Alerts.Show(percentage)
    elseif mode == "adjust" then
        HS.Adjust()
    elseif mode == "pause" then
        HS.Pause()
    end
    print("|cFFFF0000" .. GW.T("HYPERSPAWN_MSG", percentage) .. "|r")
end

-- ✅ PERSISTENTE: ajusta via startMoney (não é sobrescrito pelo próximo PLAYER_MONEY)
function HS.Adjust()
    local total = GW.Money.ToCopper(GW.DB.earnings)
    if total <= 0 then return end
    local reduction = math.floor(total * 0.3)
    GW.DB.startMoney = (GW.DB.startMoney or 0) + reduction
    GW.DB.earnings = GW.Money.FromCopper(total - reduction)
    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then
        GW.UI.Main.Refresh()
    end
end

-- ✅ CORRIGIDO: no fim do pause, "esquece" o ouro ganho durante o pause
--    ajustando startMoney. Assim não gera pico de GPH depois do pause.
function HS.Pause()
    if not GW.Tracking.IsTracking() or GW.DB.isPaused then return end
    GW.DB.isPaused = true
    GW.DB.pauseStartTime = time()
    GW.DB.pauseStartMoney = GetMoney()   -- ✅ grava o ouro no início do pause
    print("|cFFFFAA00" .. GW.T("TRACKING_PAUSED") .. "|r")
    C_Timer.After(600, function()
        if GW.DB.isTracking and GW.DB.isPaused then
            -- ✅ "Esquece" o ouro ganho durante o pause ajustando startMoney
            local pauseGain = GetMoney() - (GW.DB.pauseStartMoney or GetMoney())
            GW.DB.startMoney = (GW.DB.startMoney or 0) + pauseGain
            GW.DB.isPaused = false
            GW.DB.pauseStartTime = nil
            GW.DB.pauseStartMoney = nil
        end
    end)
end

function HS.StartTicker()
    C_Timer.NewTicker(60, function()
        local ok, err = pcall(HS.Check)
        if not ok and GW.DB and GW.DB.debugMode then
            print("|cFFFF0000[GoldWatch] Hyperspawn check error:|r " .. tostring(err))
        end
    end)
end