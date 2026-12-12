-- Modules/Events.lua
local _, GW = ...
GW.Events = GW.Events or {}
local E = GW.Events

local frame = CreateFrame("Frame")

local function handle(event, ...)
    if event == "PLAYER_MONEY" then
        GW.Goals.UpdateProgress()
        if GW.Tracking.IsActive() then
            local currentMoney = GetMoney()
            local totalCopper = currentMoney - (GW.DB.startMoney or currentMoney)
            GW.DB.earnings = GW.Money.FromCopper(totalCopper)
            GW.UI.Main.Refresh()
        end

    elseif event == "ZONE_CHANGED_NEW_AREA" then
        GW.Tracking.InvalidateZoneCache()
        local zone = GW.Tracking.CurrentZone()
        if GW.Tracking.IsActive() and GW.DB.lastZone ~= zone then
            table.insert(GW.DB.locations, zone)
            GW.DB.lastZone = zone
        end
        GW.UI.Main.Refresh()

    elseif event == "CHAT_MSG_LOOT" then
        local msg, author = ...
        GW.Loot.Handle(msg, author)

    -- ✅ RETORNADO: Processa a fila quando o cache do WoW atualizar
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        GW.Loot.ProcessPending()
    end
end

function E.Register()
    frame:RegisterEvent("PLAYER_MONEY")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:RegisterEvent("CHAT_MSG_LOOT")
    frame:RegisterEvent("GET_ITEM_INFO_RECEIVED") -- ✅ Evento restaurado
    
    frame:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(handle, event, ...)
        if not ok then
            print("|cFFFF0000[GoldWatch] Event error:|r " .. tostring(err))
        end
    end)
end