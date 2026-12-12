-- Core/Init.lua
local addonName, GW = ...
local I = GW.Init

local function registerPopups()
    GW.UI.Factory.CreateConfirmPopup(
        "GOLDWATCH_CONFIRM_DELETE_HISTORY",
        "CONFIRM_DELETE_HISTORY",
        function() GW.HistoryModule.DeleteAll() end
    )
    GW.UI.Factory.CreateConfirmPopup(
        "GOLDWATCH_CONFIRM_NUCLEAR_RESET",
        "CONFIRM_NUCLEAR_RESET",
        function()
            GW.Database.ResetCharacter()
            print("|cFFFF0000" .. GW.T("ALL_DATA_RESET") .. "|r")
        end
    )
    GW.UI.Factory.CreateConfirmPopup(
        "GOLDWATCH_CONFIRM_RESET_GLOBAL",
        "CONFIRM_RESET_GLOBAL",
        function()
            GW.Database.ResetGlobal()
            print("|cFFFF0000" .. GW.T("GLOBAL_DATA_RESET") .. "|r")
        end
    )
    GW.UI.Factory.CreateConfirmPopup(
        "GOLDWATCH_CONFIRM_RESET_GOAL",
        "CONFIRM_RESET_GOAL",
        function() GW.Goals.Reset() end
    )
end

-- ✅ Expõe a função para que o Config possa atualizar os popups
function I.ReloadPopups()
    registerPopups()
end

local function resumeSessionIfNeeded()
    if not GW.DB or not GW.DB.isTracking then return end
    GW.Tracking.Start(true)
    if GW.DB.isPaused and GW.DB.pauseStartTime then
        local elapsedPause = time() - GW.DB.pauseStartTime
        local remaining = 600 - elapsedPause
        if remaining > 0 then
            -- ✅ Ainda pausado: agenda o fim do pause
            C_Timer.After(remaining, function()
                if GW.DB and GW.DB.isTracking and GW.DB.isPaused then
                    -- ✅ NOVO: "esquece" o ouro ganho durante o pause via startMoney
                    local pauseGain = GetMoney() - (GW.DB.pauseStartMoney or GetMoney())
                    GW.DB.startMoney = (GW.DB.startMoney or 0) + pauseGain
                    GW.DB.isPaused = false
                    GW.DB.pauseStartTime = nil
                    GW.DB.pauseStartMoney = nil
                end
            end)
        else
            -- ✅ Pause já expirou durante o reload: aplica o "esquecimento" agora
            local pauseGain = GetMoney() - (GW.DB.pauseStartMoney or GetMoney())
            GW.DB.startMoney = (GW.DB.startMoney or 0) + pauseGain
            GW.DB.isPaused = false
            GW.DB.pauseStartTime = nil
            GW.DB.pauseStartMoney = nil
        end
    end
end

local function onAddonLoaded(name)
    if name ~= addonName then return end

    C_Timer.After(0, function()
        -- 1. Load saved variables
        GW.Database.Load()
        
        -- 2. Carrega e aplica as cores do Skin
        if GW.UI.Skin and GW.UI.Skin.Load then
            GW.UI.Skin.Load()
        end

        -- 3. Popups + events
        registerPopups()
        GW.Events.Register()

        -- 4. Minimap
        GW.UI.Minimap.Init()
        if GW.DB and not GW.DB.showMinimap and GW.UI.Minimap.Hide then
            GW.UI.Minimap.Hide()
        end

        -- 5. Resume session
        resumeSessionIfNeeded()

        -- 6. Carrega o HUD se estiver ativado
        if GW.DB.showHUD then
            GW.UI.HUD.Show()
        end

        -- 7. Start ticker
        GW.Hyperspawn.StartTicker()

        -- 8. Confirm in chat
        print(GW.T("LOADED"))
    end)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(_, event, name)
    local ok, err = pcall(onAddonLoaded, name)
    if not ok then
        print("|cFFFF0000[GoldWatch] Init error:|r " .. tostring(err))
    end
end)