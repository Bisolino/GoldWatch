-- UI/HistoryWindow.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.HistoryWindow = GW.UI.HistoryWindow or {}
local H = GW.UI.HistoryWindow

local frame, content, scrollFrame

local COLUMNS = {
    { name = "date",      key = "COL_DATE",     width = 100, justify = "LEFT"   },
    { name = "location",  key = "COL_LOCATION", width = 180, justify = "LEFT"   },
    { name = "duration",  key = "COL_DURATION", width = 80,  justify = "CENTER" },
    { name = "earnings",  key = "COL_EARNINGS", width = 120, justify = "CENTER" },
    { name = "gph",       key = "COL_GPH",      width = 120, justify = "CENTER" },
}

local function build()
    local F = GW.UI.Factory
    local Skin = GW.UI.Skin
    frame = F.CreateWindow("GoldWatchHistoryFrame", 700, 420, "TITLE_HISTORY")

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 15, -40)
    header:SetSize(660, 20)
    frame.headerLabels = {}

    local x = 0
    for _, col in ipairs(COLUMNS) do
        local l = F.CreateLabel(header, GW.T(col.key), Skin.Fonts.header)
        l:SetPoint("TOPLEFT", x, 0)
        l:SetWidth(col.width)
        l:SetJustifyH(col.justify)
        l:SetTextColor(unpack(Skin.Colors.header))
        table.insert(frame.headerLabels, { label = l, key = col.key })
        x = x + col.width + 5
    end

    scrollFrame, content = F.CreateScrollFrame(frame)
    scrollFrame:SetPoint("TOPLEFT", 15, -65)
    scrollFrame:SetPoint("BOTTOMRIGHT", -30, 60)
    content:SetWidth(660)

    frame.deleteBtn = F.CreateButton(frame, GW.T("BTN_DELETE_HISTORY"), 140, 25, function()
        StaticPopup_Show("GOLDWATCH_CONFIRM_DELETE_HISTORY")
    end)
    frame.deleteBtn:SetPoint("BOTTOMLEFT", 15, 16)

    frame.rankingBtn = F.CreateButton(frame, GW.T("BTN_RANKING"), 140, 25, function()
        GW.UI.RankingsWindow.Show()
    end)
    frame.rankingBtn:SetPoint("BOTTOM", 0, 16)

    frame.closeBtn = F.CreateButton(frame, GW.T("BTN_CLOSE"), 100, 25, function() frame:Hide() end)
    frame.closeBtn:SetPoint("BOTTOMRIGHT", -15, 16)

    frame.entries = {}
    H.frame = frame
end

function H.Refresh()
    if not frame then return end
    for _, row in ipairs(frame.entries) do row:Hide() end
    wipe(frame.entries)

    local Skin = GW.UI.Skin
    local sessions = GW.HistoryModule.ValidSessions()
    local y = -5
    for i, s in ipairs(sessions) do
        local row = CreateFrame("Frame", nil, content)
        row:SetSize(660, 22)
        row:SetPoint("TOPLEFT", 0, y)

        local texts = {
            -- ✅ NOVO: asterisco laranja para sessões atípicas (hiperspawn)
            date     = date("%d/%m %H:%M", s.startTime or 0) ..
                       (s.hadHyperspawn and " |cFFFFAA00*|r" or ""),
            location = s.mainZone or GW.T("UNKNOWN_ZONE"),
            duration = GW.Time.FormatClock(s.elapsed),
            earnings = GW.Money.FormatTable(s.earnings, true),
            gph      = GW.Money.FormatTable(s.gph, true),
        }

        local x = 0
        for _, col in ipairs(COLUMNS) do
            local lbl = row:CreateFontString(nil, "OVERLAY", Skin.Fonts.small)
            lbl:SetPoint("LEFT", x, 0)
            lbl:SetWidth(col.width)
            lbl:SetJustifyH(col.justify)
            lbl:SetText(texts[col.name])
            local color = (col.name == "gph") and Skin.Colors.gold or Skin.Colors.value
            lbl:SetTextColor(unpack(color))
            x = x + col.width + 5
        end

        row:Show()
        table.insert(frame.entries, row)
        y = y - 24
    end

    if #sessions == 0 then
        local empty = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        empty:SetPoint("TOP", content, "TOP", 0, -60)
        empty:SetText(GW.T("NO_DATA"))
        empty:SetTextColor(unpack(Skin.Colors.muted))
        table.insert(frame.entries, empty)
    end

    content:SetHeight(math.max(math.abs(y) + 20, scrollFrame:GetHeight() or 300))
    scrollFrame:UpdateScrollChildRect()
end

function H.ReloadTexts()
    if not frame then return end
    frame.title:SetText(GW.T("TITLE_HISTORY"))
    frame.deleteBtn:SetText(GW.T("BTN_DELETE_HISTORY"))
    frame.rankingBtn:SetText(GW.T("BTN_RANKING"))
    frame.closeBtn:SetText(GW.T("BTN_CLOSE"))
    for _, item in ipairs(frame.headerLabels) do
        item.label:SetText(GW.T(item.key))
    end
    H.Refresh()
end

function H.Show()
    if not frame then build() end
    H.Refresh()
    frame:Show()
end