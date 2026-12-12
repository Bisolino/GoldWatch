-- UI/Factory.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.Factory = GW.UI.Factory or {}
local F = GW.UI.Factory

function F.CreateWindow(name, width, height, titleKey)
    local f = CreateFrame("Frame", name, UIParent)
    f:SetSize(width, height)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop",  f.StopMovingOrSizing)
    f:Hide()

    local bg = f:CreateTexture(nil, "BACKGROUND")
    local bgColor = (GW.DB and GW.DB.skinBgColor) or {0.1, 0.1, 0.1, 0.9}
    bg:SetColorTexture(bgColor[1], bgColor[2], bgColor[3], bgColor[4] or 0.9)
    bg:SetAllPoints()
    f.bgTexture = bg

    -- ✅ GARANTE QUE A COR SEJA ATUALIZADA TODA VEZ QUE A JANELA FOR ABERTA
    f:SetScript("OnShow", function(self)
        if GW.DB and GW.DB.skinBgColor and self.bgTexture then
            local c = GW.DB.skinBgColor
            self.bgTexture:SetColorTexture(c[1], c[2], c[3], c[4] or 0.9)
        end
    end)

    local edge = CreateFrame("Frame", nil, f, "DialogBorderTranslucentTemplate")
    edge:SetPoint("TOPLEFT", -4, 4)
    edge:SetPoint("BOTTOMRIGHT", 4, -4)

    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.title:SetPoint("TOP", 0, -12)
    f.title:SetText(GW.T(titleKey))
    f.title:SetTextColor(1, 0.82, 0)

    f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    f.close:SetPoint("TOPRIGHT", -4, -4)
    f.close:SetScript("OnClick", function() f:Hide() end)

    return f
end

function F.CreateButton(parent, text, width, height, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, height)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

function F.CreateScrollFrame(parent)
    local sf = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(sf:GetWidth() or 400, 1)
    sf:SetScrollChild(content)
    return sf, content
end

function F.CreateLabel(parent, text, font)
    local l = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    l:SetText(text or "")
    return l
end

function F.CreateCheckbox(parent, textKey, onClick)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    
    local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("LEFT", cb, "RIGHT", 6, 0)
    lbl:SetText(GW.T(textKey))
    cb.label = lbl

    if onClick then
        cb:SetScript("OnClick", function(self) onClick(self:GetChecked()) end)
    end
    return cb, lbl
end

function F.CreateConfirmPopup(dialogKey, textKey, onAccept)
    StaticPopupDialogs[dialogKey] = {
        text = GW.T(textKey),
        button1 = GW.T("BTN_YES"),
        button2 = GW.T("BTN_NO"),
        OnAccept = onAccept,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
end