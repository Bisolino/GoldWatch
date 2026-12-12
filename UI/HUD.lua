-- UI/HUD.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.HUD = GW.UI.HUD or {}
local H = GW.UI.HUD

local frame

-- ✅ Fonte de verdade confiável: GW.DB.isTracking é setado por Start/Stop
--    (é o mesmo flag que Core/Init.lua consulta em resumeSessionIfNeeded)
local function isTrackingActive()
    if GW.DB and GW.DB.isTracking then return true end
    if GW.Tracking and GW.Tracking.IsTracking() then return true end
    return false
end

local function updateBackground()
    if not frame or not frame.bgTexture or not GW.DB then return end
    local bgColor = GW.DB.skinBgColor or {0.1, 0.1, 0.1, 0.9}
    frame.bgTexture:SetColorTexture(bgColor[1], bgColor[2], bgColor[3], bgColor[4] or 0.9)
end

local function updateHUD()
    if not frame or not frame:IsShown() or not GW.DB then return end

    frame.timeText:SetText(GW.Time.FormatClock(GW.Tracking.Elapsed()))

    local gph = 0
    if GW.Tracking.IsActive() and GW.Tracking.Elapsed() > 5 then
        gph = GW.Tracking.CurrentGPH()
    end
    frame.gphText:SetText(GW.Money.Format(gph, true))

    local earningsCopper = GW.Money.ToCopper(GW.DB.earnings)
    frame.earningsText:SetText(GW.Money.Format(earningsCopper, true))

    if isTrackingActive() then
        frame.toggleBtn:SetText(GW.T("BTN_STOP"))
    else
        frame.toggleBtn:SetText(GW.T("BTN_START"))
    end
end

local function build()
    local Skin = GW.UI.Skin

    frame = CreateFrame("Frame", "GoldWatchHUDFrame", UIParent)
    frame:SetSize(300, 70)
    frame:SetFrameStrata("MEDIUM")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetClampedToScreen(true)
    frame:Hide()

    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    frame.bgTexture = bg

    local edge = CreateFrame("Frame", nil, frame, "DialogBorderTranslucentTemplate")
    edge:SetPoint("TOPLEFT", -4, 4)
    edge:SetPoint("BOTTOMRIGHT", 4, -4)

    frame.labelTime = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.labelTime:SetPoint("TOPLEFT", 10, -8)
    frame.labelTime:SetText(GW.T("HUD_TIME"))
    frame.labelTime:SetTextColor(unpack(Skin.Colors.muted))

    frame.timeText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.timeText:SetPoint("LEFT", frame.labelTime, "RIGHT", 4, 0)
    frame.timeText:SetTextColor(unpack(Skin.Colors.value))

    frame.earningsText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.earningsText:SetPoint("TOPRIGHT", -10, -8)
    frame.earningsText:SetTextColor(unpack(Skin.Colors.gold))

    frame.labelEarnings = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.labelEarnings:SetPoint("RIGHT", frame.earningsText, "LEFT", -4, 0)
    frame.labelEarnings:SetText(GW.T("HUD_TOTAL"))
    frame.labelEarnings:SetTextColor(unpack(Skin.Colors.muted))

    frame.labelGPH = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.labelGPH:SetPoint("TOPLEFT", frame.labelTime, "BOTTOMLEFT", 0, -8)
    frame.labelGPH:SetText(GW.T("HUD_GPH"))
    frame.labelGPH:SetTextColor(unpack(Skin.Colors.muted))

    frame.gphText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    frame.gphText:SetPoint("LEFT", frame.labelGPH, "RIGHT", 4, 0)
    frame.gphText:SetTextColor(unpack(Skin.Colors.gold))

    -- ✅ Botão Iniciar/Parar — ancorado à ESQUERDA do Reset (posição 1)
    frame.toggleBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.toggleBtn:SetSize(75, 20)
    -- SetPoint será definido depois, ancorado ao resetBtn
    frame.toggleBtn:SetScript("OnClick", function()
        local action = isTrackingActive() and "stop" or "start"
        if GW.UI.Main and GW.UI.Main.HandleAction then
            GW.UI.Main.HandleAction(action)
        else
            if action == "stop" then GW.Tracking.Stop()
            else GW.Tracking.Start(false) end
        end
        updateHUD()
    end)

    -- ✅ Botão Reiniciar — ancorado na BORDA DIREITA (posição 2)
    frame.resetBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.resetBtn:SetSize(75, 20)
    frame.resetBtn:SetPoint("BOTTOMRIGHT", -10, 8)
    frame.resetBtn:SetText(GW.T("BTN_RESET"))
    frame.resetBtn:SetScript("OnClick", function()
        if GW.UI.Main and GW.UI.Main.HandleAction then
            GW.UI.Main.HandleAction("reset")
        else
            GW.Tracking.Stop()
            GW.DB.earnings = {0, 0, 0}
            GW.DB.startMoney = GetMoney()
            GW.DB.sessionStart = 0
            GW.DB.itemValues = {}
            GW.DB.totalItemValueAH = 0
            GW.DB.totalItemValueVendor = 0
            print("|cFF00FF00" .. GW.T("SESSION_RESET") .. "|r")
        end
        updateHUD()
    end)
    frame.resetBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(GW.T("BTN_RESET"), 1, 1, 1)
        GameTooltip:AddLine(GW.T("HELP_RESET"), 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    frame.resetBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- ✅ Ancora o toggleBtn à esquerda do resetBtn (5px de gap)
    frame.toggleBtn:SetPoint("BOTTOMRIGHT", frame.resetBtn, "BOTTOMLEFT", -5, 0)

    frame:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() then self:StartMoving() end
    end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local cx, cy = self:GetCenter()
        local scx, scy = UIParent:GetCenter()
        if GW.DB then
            GW.DB.hudX = cx - scx
            GW.DB.hudY = cy - scy
        end
    end)

    -- ✅ Clique no HUD NÃO abre mais a janela principal.
    --    Apenas Shift+Arrastar move o HUD.

    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("GoldWatch HUD")
        GameTooltip:AddLine(GW.T("TOOLTIP_SHIFT_DRAG"), 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)

    frame.updateTimer = 0
    frame:SetScript("OnUpdate", function(self, elapsed)
        self.updateTimer = self.updateTimer + elapsed
        if self.updateTimer >= 1 then
            self.updateTimer = 0
            updateHUD()
            if GW.DB and GW.DB.skinBgColor then
                local c = GW.DB.skinBgColor
                if not self.lastColor or self.lastColor[1] ~= c[1] or self.lastColor[2] ~= c[2] or self.lastColor[3] ~= c[3] or self.lastColor[4] ~= c[4] then
                    self.lastColor = {c[1], c[2], c[3], c[4]}
                    updateBackground()
                end
            end
        end
    end)

    H.frame = frame

    local bgColor = (GW.DB and GW.DB.skinBgColor) or {0.1, 0.1, 0.1, 0.9}
    bg:SetColorTexture(bgColor[1], bgColor[2], bgColor[3], bgColor[4] or 0.9)
end

if not frame then build() end

function H.ReloadTexts()
    if not frame then return end
    frame.labelTime:SetText(GW.T("HUD_TIME"))
    frame.labelEarnings:SetText(GW.T("HUD_TOTAL"))
    frame.labelGPH:SetText(GW.T("HUD_GPH"))
    frame.resetBtn:SetText(GW.T("BTN_RESET"))
    updateHUD()
end

function H.Show()
    if not frame then build() end
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", (GW.DB and GW.DB.hudX) or 0, (GW.DB and GW.DB.hudY) or -150)
    frame:Show()
    if GW.DB then GW.DB.showHUD = true end
    H.ReloadTexts()   -- ✅ aplica o idioma atual em TODOS os textos (corrige pós-/reload)
    updateBackground()
end

function H.Hide()
    if frame then frame:Hide() end
    if GW.DB then GW.DB.showHUD = false end
end

function H.Toggle()
    if GW.DB and GW.DB.showHUD then H.Hide() else H.Show() end
end