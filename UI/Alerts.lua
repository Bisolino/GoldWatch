-- UI/Alerts.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.Alerts = GW.UI.Alerts or {}
local A = GW.UI.Alerts

local frame

local function build()
    frame = CreateFrame("Frame", "GWAlertFrame", UIParent)
    frame:SetSize(420, 60)
    frame:SetPoint("TOP", UIParent, "TOP", 0, -160)
    frame:SetFrameStrata("DIALOG")
    frame:Hide()

    -- Fundo do alerta
    frame.bg = frame:CreateTexture(nil, "BACKGROUND")
    frame.bg:SetAllPoints()

    -- Borda do alerta
    frame.border = frame:CreateTexture(nil, "BORDER")
    frame.border:SetPoint("TOPLEFT", -2, 2)
    frame.border:SetPoint("BOTTOMRIGHT", 2, -2)

    -- Texto do alerta
    frame.text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    frame.text:SetPoint("CENTER")
    frame.text:SetTextColor(unpack(GW.UI.Skin.Colors.gold))

    A.frame = frame
end

--- ✅ Função Genérica que desenha qualquer alerta na tela
local function DisplayAlert(text, r, g, b, soundType)
    if not frame then build() end

    frame.text:SetText(text)
    frame.bg:SetColorTexture(r, g, b, 0.85)
    frame.border:SetColorTexture(r + 0.3, g + 0.3, b + 0.3, 0.8)
    
    frame:SetAlpha(1)
    frame:Show()

    -- ✅ 1. Timer de segurança (7 segundos)
    if frame.hideTimer then
        frame.hideTimer:Cancel()
    end
    frame.hideTimer = C_Timer.NewTimer(7, function()
        frame:SetScript("OnUpdate", nil)
        frame:SetAlpha(1)
        frame:Hide()
    end)

    -- ✅ 2. Efeito piscante
    local elapsed = 0
    frame:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        local alpha = 0.3 + math.abs(math.cos(elapsed * math.pi)) * 0.7
        self:SetAlpha(alpha)
    end)

    -- ✅ 3. Som
    if GW.DB then
        if soundType == "hyperspawn" then
            if GW.DB.alertSound and GW.Goals and GW.Goals.TestSound then
                GW.Goals.TestSound(GW.DB.alertSound)
            elseif GW.DB.alertSound then
                pcall(PlaySoundFile, 567420) -- Fallback Alarm
            end
        elseif soundType == "goal" then
            if GW.Goals and GW.Goals.TestSound then
                GW.Goals.TestSound(GW.DB.alertSound or "sound1")
            else
                pcall(PlaySoundFile, 569593) -- Fallback Level Up
            end
        end
    end
end

--- Alertas específicos chamados pelos módulos
function A.Show(percentage)
    -- Vermelho para Hyperspawn
    DisplayAlert(GW.T("HYPERSPAWN_MSG", percentage), 0.35, 0, 0, "hyperspawn")
end

function A.ShowGoal()
    -- Verde para Meta Atingida
    DisplayAlert(GW.T("GOAL_COMPLETED"), 0, 0.35, 0, "goal")
end