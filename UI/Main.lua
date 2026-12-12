-- UI/Main.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.Main = GW.UI.Main or {}
local M = GW.UI.Main

local frame, labels, values

function M.UpdateFactionCrest()
    if not frame or not frame.factionCrest or not GW.DB then return end
    local setting = GW.DB.factionLogo or "none"
    local texture = nil
    if setting == "alliance" then
        texture = "Interface\\AddOns\\GoldWatch\\Media\\alliance-logo"
    elseif setting == "horde" then
        texture = "Interface\\AddOns\\GoldWatch\\Media\\horde-logo"
    end
    if texture then
        frame.factionCrest:SetTexture(texture)
        frame.factionCrest:Show()
        frame.factionBtn:Show()
    else
        frame.factionCrest:Hide()
        frame.factionBtn:Hide()
    end
end

function M.ShowDonationInfo()
    print("|cFFFFFF00GoldWatch - " .. GW.T("DONATION_TITLE") .. "|r")
    print(GW.T("DONATION_DESC"))
    print(" ")
    print("|cFF0070DD[" .. FACTION_ALLIANCE .. "]|r Levindo - Azralon")
    print("|cFFFF0000[" .. FACTION_HORDE .. "]|r   Gormalok - Azralon")
    print("|cFF0070DD[" .. FACTION_ALLIANCE .. "]|r Maraiza - Moon Guard")
    print(" ")
    print("|cFF00FF00" .. GW.T("DONATION_THANKS") .. "|r")
end

function M.ShowFactionPopup()
    if M.factionPopup and M.factionPopup:IsShown() then return end
    if not M.factionPopup then
        local F = GW.UI.Factory
        M.factionPopup = F.CreateWindow("GoldWatchFactionPopup", 460, 220, "FACTION_PROMPT_TITLE")
        M.factionPopup:SetFrameStrata("DIALOG")
        M.factionPopup:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        M.factionPopup.descLabel = F.CreateLabel(M.factionPopup, GW.T("FACTION_PROMPT_DESC"), "GameFontNormal")
        M.factionPopup.descLabel:SetPoint("TOP", M.factionPopup.title, "BOTTOM", 0, -15)
        M.factionPopup.descLabel:SetTextColor(1, 1, 1)
        M.factionPopup.descLabel:SetJustifyH("CENTER")
        M.factionPopup.descLabel:SetWidth(420)

        local allyBtn = CreateFrame("Button", nil, M.factionPopup)
        allyBtn:SetSize(120, 120)
        allyBtn:SetPoint("LEFT", 30, -20)
        local allyTex = allyBtn:CreateTexture(nil, "ARTWORK")
        allyTex:SetTexture("Interface\\AddOns\\GoldWatch\\Media\\alliance-logo")
        allyTex:SetAllPoints()
        allyBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
        allyBtn:SetScript("OnClick", function()
            GW.DB.factionLogo = "alliance"
            M.UpdateFactionCrest()
            M.factionPopup:Hide()
        end)

        local hordeBtn = CreateFrame("Button", nil, M.factionPopup)
        hordeBtn:SetSize(120, 120)
        hordeBtn:SetPoint("RIGHT", -30, -20)
        local hordeTex = hordeBtn:CreateTexture(nil, "ARTWORK")
        hordeTex:SetTexture("Interface\\AddOns\\GoldWatch\\Media\\horde-logo")
        hordeTex:SetAllPoints()
        hordeBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
        hordeBtn:SetScript("OnClick", function()
            GW.DB.factionLogo = "horde"
            M.UpdateFactionCrest()
            M.factionPopup:Hide()
        end)
    end
    if GW.DB and GW.DB.skinBgColor then
        local c = GW.DB.skinBgColor
        GW.UI.Skin.ApplyBackground(c[1], c[2], c[3], c[4] or 0.9)
    end
    M.factionPopup:Show()
end

local function build()
    -- ✅ Alargado para 460 para caber 6 botões
    frame = GW.UI.Factory.CreateWindow("GoldWatchMainFrame", 460, 500, "TITLE_MAIN")

    frame.configBtn = CreateFrame("Button", nil, frame)
    frame.configBtn:SetSize(22, 22)
    frame.configBtn:SetPoint("TOPRIGHT", frame.close, "TOPLEFT", -4, -2)
    local gearIcon = frame.configBtn:CreateTexture(nil, "ARTWORK")
    gearIcon:SetTexture("Interface\\Icons\\inv_misc_gear_08")
    gearIcon:SetAllPoints()
    frame.configBtn:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
    frame.configBtn:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    frame.configBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(GW.T("TITLE_CONFIG"), 1, 1, 1)
        GameTooltip:Show()
    end)
    frame.configBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    frame.configBtn:SetScript("OnClick", function() GW.UI.Config.Toggle() end)

    frame.subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.subtitle:SetPoint("TOP", frame.title, "BOTTOM", 0, -4)
    frame.subtitle:SetText("|cFF00FF00v2.1.0|r  -  " .. GW.T("VERSION_COMPAT"))
    frame.subtitle:SetTextColor(0.7, 0.7, 0.7)

    frame.factionCrest = frame:CreateTexture(nil, "ARTWORK")
    frame.factionCrest:SetSize(160, 160)
    frame.factionCrest:SetPoint("BOTTOMRIGHT", -30, 85)
    frame.factionCrest:SetAlpha(0.35)
    frame.factionCrest:Hide()

    frame.factionBtn = CreateFrame("Button", nil, frame)
    frame.factionBtn:SetAllPoints(frame.factionCrest)
    frame.factionBtn:Hide()
    frame.factionBtn:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then M.ShowFactionPopup()
        elseif button == "LeftButton" then M.ShowDonationInfo() end
    end)
    frame.factionBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(GW.T("CFG_FACTION_CREST"), 1, 1, 1)
        GameTooltip:AddLine(GW.T("TOOLTIP_FACTION_RIGHT_CLICK"), 0.7, 0.7, 0.7)
        GameTooltip:AddLine(GW.T("TOOLTIP_FACTION_LEFT_CLICK"), 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    frame.factionBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local Skin = GW.UI.Skin
    labels, values = {}, {}

    local statusY = -70
    local colW = 110

    labels.CURRENT_LOCATION = GW.UI.Factory.CreateLabel(frame, GW.T("CURRENT_LOCATION"), Skin.Fonts.header)
    labels.CURRENT_LOCATION:SetPoint("TOPLEFT", 20, statusY)
    labels.CURRENT_LOCATION:SetWidth(colW)
    labels.CURRENT_LOCATION:SetJustifyH("LEFT")
    labels.CURRENT_LOCATION:SetTextColor(unpack(Skin.Colors.header))

    values.location = GW.UI.Factory.CreateLabel(frame, "-", Skin.Fonts.body)
    values.location:SetPoint("TOPLEFT", labels.CURRENT_LOCATION, "BOTTOMLEFT", 0, -4)
    values.location:SetWidth(colW)
    values.location:SetJustifyH("LEFT")
    values.location:SetTextColor(unpack(Skin.Colors.value))

    labels.SESSION_TIME = GW.UI.Factory.CreateLabel(frame, GW.T("SESSION_TIME"), Skin.Fonts.header)
    labels.SESSION_TIME:SetPoint("TOP", frame, "TOP", 0, statusY)
    labels.SESSION_TIME:SetWidth(colW)
    labels.SESSION_TIME:SetJustifyH("CENTER")
    labels.SESSION_TIME:SetTextColor(unpack(Skin.Colors.header))

    values.time = GW.UI.Factory.CreateLabel(frame, "-", Skin.Fonts.body)
    values.time:SetPoint("TOP", labels.SESSION_TIME, "BOTTOM", 0, -4)
    values.time:SetWidth(colW)
    values.time:SetJustifyH("CENTER")
    values.time:SetTextColor(unpack(Skin.Colors.value))

    labels.GOLD_PER_HOUR = GW.UI.Factory.CreateLabel(frame, GW.T("GOLD_PER_HOUR"), Skin.Fonts.header)
    labels.GOLD_PER_HOUR:SetPoint("TOPRIGHT", -20, statusY)
    labels.GOLD_PER_HOUR:SetWidth(colW)
    labels.GOLD_PER_HOUR:SetJustifyH("RIGHT")
    labels.GOLD_PER_HOUR:SetTextColor(unpack(Skin.Colors.header))

    values.gph = GW.UI.Factory.CreateLabel(frame, "-", Skin.Fonts.body)
    values.gph:SetPoint("TOPRIGHT", labels.GOLD_PER_HOUR, "BOTTOMRIGHT", 0, -4)
    values.gph:SetWidth(colW)
    values.gph:SetJustifyH("RIGHT")
    values.gph:SetTextColor(unpack(Skin.Colors.value))

    local function addRow(labelKey, colorLabel, colorValue, yOffset)
        local lbl = GW.UI.Factory.CreateLabel(frame, GW.T(labelKey), Skin.Fonts.body)
        lbl:SetPoint("TOPLEFT", 20, yOffset)
        lbl:SetTextColor(unpack(colorLabel))

        local val = GW.UI.Factory.CreateLabel(frame, "-", Skin.Fonts.body)
        val:SetPoint("TOPRIGHT", -20, yOffset)
        val:SetTextColor(unpack(colorValue))
        return lbl, val
    end

    frame.earningsLabel, values.earnings = addRow("SESSION_EARNINGS", Skin.Colors.header, Skin.Colors.gold, -125)
    frame.itemAHLabel, values.itemsAH = addRow("ITEM_VALUE_AH", Skin.Colors.header, Skin.Colors.value, -150)
    frame.itemVendorLabel, values.itemsVendor = addRow("ITEM_VALUE_NPC", Skin.Colors.header, Skin.Colors.value, -175)
    frame.projectionLabel, values.projection = addRow("PROJECTION", Skin.Colors.header, Skin.Colors.value, -200)
    frame.goalLabel, values.goal = addRow("GOAL_PROGRESS", Skin.Colors.header, Skin.Colors.value, -225)

    local lastY = -265
    frame.lastTitle = GW.UI.Factory.CreateLabel(frame, GW.T("LAST_SESSION"), Skin.Fonts.body)
    frame.lastTitle:SetPoint("TOPLEFT", 20, lastY)
    frame.lastTitle:SetTextColor(unpack(Skin.Colors.header))

    local lastRows = {
        { key = "DURATION", vKey = "lastDuration" },
        { key = "EARNINGS", vKey = "lastEarnings" },
        { key = "GOLD_PER_HOUR", vKey = "lastGPH" },
        { key = "LOCATION", vKey = "lastZone" },
    }
    local rowY = lastY - 20
    for _, r in ipairs(lastRows) do
        local lbl = GW.UI.Factory.CreateLabel(frame, GW.T(r.key) .. ":", Skin.Fonts.small)
        lbl:SetPoint("TOPLEFT", 30, rowY)
        lbl:SetTextColor(unpack(Skin.Colors.muted))
        labels[r.vKey] = lbl

        values[r.vKey] = GW.UI.Factory.CreateLabel(frame, "-", Skin.Fonts.small)
        values[r.vKey]:SetPoint("TOPLEFT", lbl, "TOPLEFT", 85, 0)
        values[r.vKey]:SetTextColor(unpack(Skin.Colors.value))
        rowY = rowY - 18
    end

    -- ✅ 6 botões (adicionado Summary)
    local barY = 20
    local btnW = 68
    local gap = 4
    local buttons = {
        { key = "BTN_START",   action = "start"   },
        { key = "BTN_STOP",    action = "stop"    },
        { key = "BTN_RESET",   action = "reset"   },
        { key = "BTN_HISTORY", action = "history" },
        { key = "BTN_GOAL",    action = "goal"    },
        { key = "BTN_SUMMARY", action = "summary" },
    }
    local totalW = #buttons * btnW + (#buttons - 1) * gap
    local startX = -(totalW / 2) + (btnW / 2)
    frame.buttons = {}
    for i, b in ipairs(buttons) do
        local btn = GW.UI.Factory.CreateButton(frame, GW.T(b.key), btnW, 26, function()
            M.HandleAction(b.action)
        end)
        btn:SetPoint("BOTTOM", frame, "BOTTOM", startX + (i - 1) * (btnW + gap), barY)
        frame.buttons[b.action] = btn
    end

    frame.updateTimer = 0
    frame:SetScript("OnUpdate", function(_, elapsed)
        frame.updateTimer = frame.updateTimer + elapsed
        local interval = (GW.DB and GW.DB.updateInterval) or 3
        if frame.updateTimer >= interval then
            frame.updateTimer = 0
            M.Refresh()
        end
    end)

    M.frame = frame
    M.UpdateFactionCrest()
end

function M.HandleAction(action)
    if not GW.DB then return end
    if action == "start" then
        GW.Tracking.Start(false)
    elseif action == "stop" then
        GW.Tracking.Stop()
    elseif action == "reset" then
        GW.Tracking.Stop()
        GW.DB.earnings = {0, 0, 0}
        GW.DB.startMoney = GetMoney()
        GW.DB.sessionStart = 0  -- ✅ consistência interna
        GW.DB.itemValues = {}
        GW.DB.totalItemValueAH = 0
        GW.DB.totalItemValueVendor = 0
        print("|cFF00FF00" .. GW.T("SESSION_RESET") .. "|r")
        M.Refresh()
    elseif action == "history" then
        GW.UI.HistoryWindow.Show()
    elseif action == "goal" then
        GW.UI.GoalWindow.Toggle()
    elseif action == "summary" then
        -- ✅ Delega para o Export (resumo da sessão atual/última)
        if GW.Export and GW.Export.ShowSummary then
            GW.Export.ShowSummary(false)
        end
    end
end

function M.Refresh()
    if not frame or not frame:IsShown() then return end
    if not GW.DB then return end
    if not values or not values.location then return end

    values.location:SetText(GW.Tracking.CurrentZone())
    values.time:SetText(GW.Time.FormatClock(GW.Tracking.Elapsed()))

    local earningsCopper = GW.Money.ToCopper(GW.DB.earnings)
    values.earnings:SetText(GW.Money.Format(earningsCopper, true))

    local ahCopper = GW.DB.totalItemValueAH or 0
    values.itemsAH:SetText(GW.Money.Format(ahCopper, true))

    local vendorCopper = GW.DB.totalItemValueVendor or 0
    values.itemsVendor:SetText(GW.Money.Format(vendorCopper, true))

    local gph = 0
    if GW.Tracking.IsActive() and GW.Tracking.Elapsed() > 5 then
        gph = GW.Tracking.CurrentGPH()
    end
    values.gph:SetText(GW.Money.Format(gph, true))
    values.projection:SetText(GW.Money.Format(gph, true))

    if GW.DB.goal and GW.DB.goal.isActive then
        local p, r = GW.Goals.GetProgress()
        values.goal:SetText(string.format("%s / %s",
            GW.Money.FormatK(p), GW.Money.FormatK(GW.DB.goal.target)))
    else
        values.goal:SetText("-")
    end

    local last = GW.DB.lastSession
    if last then
        values.lastDuration:SetText(GW.Time.FormatClock(last.elapsed))
        values.lastEarnings:SetText(GW.Money.FormatTable(last.earnings, true))
        values.lastGPH:SetText(GW.Money.FormatTable(last.gph, true))
        values.lastZone:SetText(last.mainZone or GW.T("UNKNOWN_ZONE"))
    else
        values.lastDuration:SetText("-")
        values.lastEarnings:SetText("-")
        values.lastGPH:SetText("-")
        values.lastZone:SetText("-")
    end

    local tracking = GW.Tracking.IsTracking()
    if tracking then
        frame.buttons.start:Disable()
        frame.buttons.stop:Enable()
    else
        frame.buttons.start:Enable()
        frame.buttons.stop:Disable()
    end
end

function M.Toggle()
    if not frame then build() end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        frame:Raise()
        M.Refresh()
        if not GW.DB.factionLogo or GW.DB.factionLogo == "none" or GW.DB.factionLogo == "" then
            M.ShowFactionPopup()
        end
    end
end

function M.ReloadTexts()
    if not frame then return end
    frame.title:SetText(GW.T("TITLE_MAIN"))
    frame.subtitle:SetText("|cFF00FF00v2.1.0|r  -  " .. GW.T("VERSION_COMPAT"))
    frame.earningsLabel:SetText(GW.T("SESSION_EARNINGS"))
    frame.itemAHLabel:SetText(GW.T("ITEM_VALUE_AH"))
    frame.itemVendorLabel:SetText(GW.T("ITEM_VALUE_NPC"))
    frame.projectionLabel:SetText(GW.T("PROJECTION"))
    frame.goalLabel:SetText(GW.T("GOAL_PROGRESS"))
    frame.lastTitle:SetText(GW.T("LAST_SESSION"))

    if frame.buttons then
        frame.buttons.start:SetText(GW.T("BTN_START"))
        frame.buttons.stop:SetText(GW.T("BTN_STOP"))
        frame.buttons.reset:SetText(GW.T("BTN_RESET"))
        frame.buttons.history:SetText(GW.T("BTN_HISTORY"))
        frame.buttons.goal:SetText(GW.T("BTN_GOAL"))
        frame.buttons.summary:SetText(GW.T("BTN_SUMMARY"))
    end

    if labels then
        for k, lbl in pairs(labels) do
            if k == "lastDuration" then lbl:SetText(GW.T("DURATION") .. ":")
            elseif k == "lastEarnings" then lbl:SetText(GW.T("EARNINGS") .. ":")
            elseif k == "lastGPH" then lbl:SetText(GW.T("GOLD_PER_HOUR") .. ":")
            elseif k == "lastZone" then lbl:SetText(GW.T("LOCATION") .. ":")
            else lbl:SetText(GW.T(k)) end
        end
    end

    if M.factionPopup then
        M.factionPopup.title:SetText(GW.T("FACTION_PROMPT_TITLE"))
        if M.factionPopup.descLabel then
            M.factionPopup.descLabel:SetText(GW.T("FACTION_PROMPT_DESC"))
        end
    end
    M.UpdateFactionCrest()
    M.Refresh()
end