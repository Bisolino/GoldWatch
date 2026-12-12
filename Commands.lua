-- Commands.lua
local _, GW = ...
local Cmds = GW.Commands

local handlers = {}

local function ensureHandlers()
    if next(handlers) then return end

    handlers[""] = function()
        if GW.UI.Main and GW.UI.Main.Toggle then GW.UI.Main.Toggle() end
    end

    handlers["config"]   = function()
        if GW.UI.Config and GW.UI.Config.Toggle then GW.UI.Config.Toggle() end
    end

    handlers["summary"]  = function()
        if GW.Export and GW.Export.ShowSummary then GW.Export.ShowSummary(false) end
    end

    handlers["summary all"] = function()
        if GW.Export and GW.Export.ShowSummary then GW.Export.ShowSummary(true) end
    end

    handlers["history"]  = function()
        if GW.UI.HistoryWindow and GW.UI.HistoryWindow.Show then GW.UI.HistoryWindow.Show() end
    end

    handlers["ranking"]  = function()
        if GW.UI.RankingsWindow and GW.UI.RankingsWindow.Show then GW.UI.RankingsWindow.Show() end
    end

    handlers["goal"]     = function()
        if GW.UI.GoalWindow and GW.UI.GoalWindow.Toggle then GW.UI.GoalWindow.Toggle() end
    end

    handlers["hud"]      = function()
        if GW.UI.HUD and GW.UI.HUD.Toggle then GW.UI.HUD.Toggle() end
    end

    handlers["faction"]  = function()
        if GW.UI.Main and GW.UI.Main.ShowFactionPopup then GW.UI.Main.ShowFactionPopup() end
    end

    handlers["minimap"]  = function()
        if GW.UI.Minimap and GW.UI.Minimap.Toggle then GW.UI.Minimap.Toggle() end
    end

    handlers["sold"]     = function()
        if GW.Tracking and GW.Tracking.MarkItemsAsSold then GW.Tracking.MarkItemsAsSold() end
    end

    -- ✅ Novo: /gw loot mostra o registro de loot no chat
    handlers["loot"]     = function()
        if GW.Export and GW.Export.ShowLootLog then GW.Export.ShowLootLog() end
    end

    handlers["debug"]    = function()
        GW.DB.debugMode = not GW.DB.debugMode
        print(GW.DB.debugMode and GW.T("DEBUG_ON") or GW.T("DEBUG_OFF"))
    end

    handlers["reset"]        = function() Cmds.ResetSession() end
    handlers["reset data"]   = function() Cmds.ResetData() end
    handlers["reset all"]    = function() StaticPopup_Show("GOLDWATCH_CONFIRM_NUCLEAR_RESET") end
    handlers["reset global"] = function() StaticPopup_Show("GOLDWATCH_CONFIRM_RESET_GLOBAL") end
    handlers["reset goal"]   = function() StaticPopup_Show("GOLDWATCH_CONFIRM_RESET_GOAL") end

    handlers["state"] = function()
        print("Tracking: " .. tostring(GW.Tracking.IsTracking()))
        print("Paused:   " .. tostring(GW.DB.isPaused))
        print("Interval: " .. tostring(GW.DB.updateInterval) .. "s")
        print("Locale:   " .. tostring(GW.DB.locale))
        print("Item tracking: " .. tostring(GW.DB.trackItemValues))
        print("Debug:    " .. tostring(GW.DB.debugMode))
    end

    handlers["version"] = function()
        print(GW.T("VERSION_INFO"))
        print(GW.T("VERSION_AUTHOR"))
        print("|cFF00FF00" .. GW.T("VERSION_COMPAT") .. "|r")
        print("|cFFAAAAAA" .. GW.T("VERSION_COMPAT_FULL") .. "|r")
    end

    handlers["test"] = function(itemID)
        if itemID and GW.Loot and GW.Loot.TestItem then
            GW.Loot.TestItem(itemID)
        else
            print("|cFFFF0000Uso:|r /gw test 190396 (Substitua pelo ID de um item)")
        end
    end
end

function Cmds.ResetSession()
    GW.Tracking.Stop()
    GW.DB.earnings = {0, 0, 0}
    GW.DB.startMoney = GetMoney()
    GW.DB.sessionStart = 0  -- ✅ consistência: 0 sinaliza "parado"
    GW.DB.itemValues = {}
    GW.DB.totalItemValueAH = 0
    GW.DB.totalItemValueVendor = 0
    print("|cFF00FF00" .. GW.T("SESSION_RESET") .. "|r")
    if GW.UI.Main and GW.UI.Main.Refresh then GW.UI.Main.Refresh() end
end

function Cmds.ResetData()
    GW.Database.Wipe(GW.DB.zoneData)
    GW.Database.Wipe(GW.DB.historicalGPH)
    GW.Database.Wipe(GW.DB.lootHistory)
    GW.Database.Wipe(GW.DB.hyperspawnAlerts)
    print("|cFF00FF00" .. GW.T("DATA_RESET") .. "|r")
end

local function handle(msg)
    ensureHandlers()

    local cleanMsg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")

    local testID = cleanMsg:match("^test%s+(%d+)$")
    if testID then
        handlers["test"](testID)
        return
    end

    local fn = handlers[cleanMsg]
    if fn then
        fn()
        return
    end

    print(GW.T("INVALID_COMMAND"))
    print(GW.T("HELP_HEADER"))
    for _, k in ipairs({
        "HELP_OPEN","HELP_CONFIG","HELP_SUMMARY","HELP_SUMMARY_ALL",
        "HELP_RESET","HELP_RESET_DATA","HELP_RESET_ALL","HELP_RESET_GLOBAL",
        "HELP_RESET_GOAL","HELP_HISTORY","HELP_RANKING","HELP_GOAL",
        "HELP_HUD","HELP_FACTION","HELP_SOLD","HELP_MINIMAP",
        "HELP_LOOT",  -- ✅ novo
        "HELP_DEBUG","HELP_STATE","HELP_VERSION","HELP_FOOTER",
    }) do
        print(GW.T(k))
    end
    print("|cFF00FF00/gw test <ID>|r - (Debug) Simula o loot de um item específico")
end

SLASH_GOLDWATCH1 = "/gw"
SLASH_GOLDWATCH2 = "/goldwatch"
SlashCmdList["GOLDWATCH"] = function(msg)
    local ok, err = pcall(handle, msg)
    if not ok then
        print("|cFFFF0000[GoldWatch] Command error:|r " .. tostring(err))
    end
end