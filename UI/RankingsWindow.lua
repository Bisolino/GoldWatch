-- UI/RankingsWindow.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.RankingsWindow = GW.UI.RankingsWindow or {}
local R = GW.UI.RankingsWindow

local frame, content, scrollFrame

local COLUMNS = {
    { name = "rank",     key = "COL_RANK",     width = 40,  justify = "CENTER" },
    { name = "dungeon",  key = "COL_DUNGEON",  width = 350, justify = "LEFT"   },
    { name = "gph",      key = "COL_AVG_GPH",  width = 180, justify = "CENTER" },
}

local MEDAL_COLORS = {
    [1] = { 1.00, 0.82, 0.00 },
    [2] = { 0.75, 0.75, 0.75 },
    [3] = { 0.80, 0.50, 0.20 },
}

local function build()
    local F = GW.UI.Factory
    local Skin = GW.UI.Skin
    frame = F.CreateWindow("GoldWatchRankingsFrame", 620, 420, "TITLE_RANKING")

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 15, -40)
    header:SetSize(590, 20)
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
    content:SetWidth(590)

    frame.closeBtn = F.CreateButton(frame, GW.T("BTN_CLOSE"), 100, 25, function() frame:Hide() end)
    frame.closeBtn:SetPoint("BOTTOM", 0, 16)

    frame.entries = {}
    R.frame = frame
end

function R.Refresh()
    if not frame then return end
    for _, row in ipairs(frame.entries) do row:Hide() end
    wipe(frame.entries)

    local Skin = GW.UI.Skin
    local data = GW.Rankings.All()
    local y = -5
    for i, entry in ipairs(data) do
        local row = CreateFrame("Frame", nil, content)
        row:SetSize(590, 22)
        row:SetPoint("TOPLEFT", 0, y)

        local color = MEDAL_COLORS[i] or Skin.Colors.value
        local texts = {
            rank    = tostring(i),
            dungeon = entry.name,
            gph     = GW.Money.Format(entry.avg, true),
        }

        local x = 0
        for _, col in ipairs(COLUMNS) do
            local lbl = row:CreateFontString(nil, "OVERLAY", Skin.Fonts.small)
            lbl:SetPoint("LEFT", x, 0)
            lbl:SetWidth(col.width)
            lbl:SetJustifyH(col.justify)
            lbl:SetText(texts[col.name])
            lbl:SetTextColor(unpack(color))
            x = x + col.width + 5
        end
        row:Show()
        table.insert(frame.entries, row)
        y = y - 24
    end

    if #data == 0 then
        local empty = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        empty:SetPoint("TOP", content, "TOP", 0, -60)
        empty:SetText(GW.T("NO_ZONE_DATA"))
        empty:SetTextColor(unpack(Skin.Colors.muted))
        table.insert(frame.entries, empty)
    end

    content:SetHeight(math.max(math.abs(y) + 20, scrollFrame:GetHeight() or 300))
    scrollFrame:UpdateScrollChildRect()
end

function R.ReloadTexts()
    if not frame then return end
    frame.title:SetText(GW.T("TITLE_RANKING"))
    frame.closeBtn:SetText(GW.T("BTN_CLOSE"))
    for _, item in ipairs(frame.headerLabels) do
        item.label:SetText(GW.T(item.key))
    end
    R.Refresh()
end

function R.Show()
    if not frame then build() end
    R.Refresh()
    frame:Show()
end