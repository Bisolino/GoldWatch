-- Modules/Export.lua
local _, GW = ...

local BULLET       = "|cFFFFD700• |r"
local HEADER_COLOR = "|cFFFFFF00"
local TITLE_COLOR  = "|cFF00FF00"
local MUTED_COLOR  = "|cFFAAAAAA"
local RESET        = "|r"
local SEP          = HEADER_COLOR .. "--------------------------------|r"

local function line(label, value)
    print(BULLET .. label .. ": " .. value)
end

local function isTrackingNow()
    if GW.DB and GW.DB.isTracking then return true end
    if GW.Tracking and GW.Tracking.IsTracking and GW.Tracking.IsTracking() then return true end
    return false
end

local function printCurrentSession()
    local earningsCopper = GW.Money.ToCopper(GW.DB.earnings)
    local itemsAH        = GW.DB.totalItemValueAH or 0
    local itemsVendor    = GW.DB.totalItemValueVendor or 0
    local totalCopper    = earningsCopper + itemsAH + itemsVendor
    local duration       = time() - (GW.DB.sessionStart or time())
    local gph            = (GW.Tracking and GW.Tracking.CurrentGPH and GW.Tracking.CurrentGPH()) or 0
    local zone           = (GW.Tracking and GW.Tracking.CurrentZone and GW.Tracking.CurrentZone()) or GW.T("UNKNOWN_ZONE")

    line(GW.T("EARNINGS"),      GW.Money.Format(earningsCopper, true))
    line(GW.T("DURATION"),      GW.Time.FormatClock(duration))
    line(GW.T("LOCATION"),      zone)
    line(GW.T("GOLD_PER_HOUR"), GW.Money.Format(gph, true))

    if itemsAH > 0 then
        print(BULLET .. GW.T("ITEM_VALUE_AH") .. " " .. GW.Money.Format(itemsAH, true))
    end
    if itemsVendor > 0 then
        print(BULLET .. GW.T("ITEM_VALUE_NPC") .. " " .. GW.Money.Format(itemsVendor, true))
    end
    if itemsAH > 0 or itemsVendor > 0 then
        line(GW.T("TOTAL_VALUE"), GW.Money.Format(totalCopper, true))
    end

    if GW.DB.goal and GW.DB.goal.isActive and GW.Goals and GW.Goals.GetProgress then
        local ok, p = pcall(GW.Goals.GetProgress)
        if ok and p then
            line(GW.T("GOAL_PROGRESS"),
                GW.Money.FormatK(p) .. " / " .. GW.Money.FormatK(GW.DB.goal.target or 0))
        end
    end
end

local function printLastSession()
    local last = GW.DB.lastSession
    if not last then
        print("|cFFFF0000" .. GW.T("NO_DATA") .. RESET)
        return
    end
    print(TITLE_COLOR .. GW.T("LAST_SESSION") .. RESET)
    line(GW.T("EARNINGS"),      GW.Money.FormatTable(last.earnings or { 0, 0, 0 }, true))
    line(GW.T("DURATION"),      GW.Time.FormatClock(last.elapsed or 0))
    line(GW.T("GOLD_PER_HOUR"), GW.Money.FormatTable(last.gph or { 0, 0, 0 }, true))
    line(GW.T("LOCATION"),      last.mainZone or GW.T("UNKNOWN_ZONE"))
end

local function printAllSessions()
    local sessions = (GW.HistoryModule and GW.HistoryModule.ValidSessions and GW.HistoryModule.ValidSessions()) or {}
    if #sessions == 0 then
        print("|cFFFF0000" .. GW.T("NO_DATA") .. RESET)
        return
    end

    print(TITLE_COLOR .. GW.T("TITLE_HISTORY") .. " (" .. #sessions .. ")" .. RESET)
    print(SEP)

    local totalEarnings = 0
    local totalDuration = 0

    for i, s in ipairs(sessions) do
        local earningsCopper = GW.Money.ToCopper(s.earnings)
        totalEarnings = totalEarnings + earningsCopper
        totalDuration = totalDuration + (s.elapsed or 0)

        local dateStr  = s.startTime and date("%d/%m %H:%M", s.startTime) or "?"
        -- ✅ NOVO: asterisco laranja para sessões atípicas (hiperspawn)
        if s.hadHyperspawn then
            dateStr = dateStr .. " |cFFFFAA00*|r"
        end
        local zone     = s.mainZone or GW.T("UNKNOWN_ZONE")
        local duration = GW.Time.FormatClock(s.elapsed or 0)
        local earnings = GW.Money.FormatTable(s.earnings or { 0, 0, 0 }, true)
        local gph      = GW.Money.FormatTable(s.gph or { 0, 0, 0 }, true)

        print(string.format("|cFFFFD700%2d.|r %s %s%s%s | %s | %s | %s",
            i, dateStr, MUTED_COLOR, zone, RESET, duration, earnings, gph))
    end

    print(SEP)
    -- ✅ Header neutro (sessões só guardam ouro líquido, não itens)
    line(GW.T("EARNINGS"), GW.Money.Format(totalEarnings, true))
    line(GW.T("DURATION"), GW.Time.FormatClock(totalDuration))
end

function GW.Export.ShowSummary(all)
    if not GW.DB then
        print(GW.T("NO_DATA"))
        return
    end

    print(HEADER_COLOR .. "===== " .. GW.T("TITLE_MAIN") .. " =====" .. RESET)

    if all then
        printAllSessions()
    elseif isTrackingNow() then
        printCurrentSession()
    else
        printLastSession()
    end

    print(HEADER_COLOR .. "================================|r")
end

-- ✅ Mostra o loot log no chat
function GW.Export.ShowLootLog()
    if not GW.DB then
        print(GW.T("NO_DATA"))
        return
    end
    local data = GW.DB.lootHistory or {}
    if #data == 0 then
        print("|cFFFF0000" .. GW.T("NO_DATA") .. RESET)
        return
    end

    print(HEADER_COLOR .. "===== " .. GW.T("TITLE_LOOT_LOG") .. " (" .. #data .. ") =====" .. RESET)

    local maxShow = 30
    local shown = math.min(#data, maxShow)
    for i = 1, shown do
        local entry = data[i]
        local dateStr = entry.timestamp and date("%d/%m %H:%M", entry.timestamp) or "?"
        local itemStr = (entry.name or ("item:" .. tostring(entry.itemID or "?"))) ..
                        (entry.quantity and entry.quantity > 1 and (" x" .. entry.quantity) or "")
        print(string.format("|cFFFFD700%2d.|r %s %s%s%s | %s | AH: %s | NPC: %s",
            i, dateStr, MUTED_COLOR, entry.zone or GW.T("UNKNOWN_ZONE"), RESET, itemStr,
            GW.Money.Format(entry.totalAH or 0, true),
            GW.Money.Format(entry.totalNPC or 0, true)))
    end

    if #data > shown then
        print(MUTED_COLOR .. "... (" .. (#data - shown) .. " more)" .. RESET)
    end

    local totalAH, totalNPC = 0, 0
    for _, entry in ipairs(data) do
        totalAH = totalAH + (entry.totalAH or 0)
        totalNPC = totalNPC + (entry.totalNPC or 0)
    end

    print(SEP)
    line("AH", GW.Money.Format(totalAH, true))
    line("NPC", GW.Money.Format(totalNPC, true))
end