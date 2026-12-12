-- UI/Minimap.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.Minimap = GW.UI.Minimap or {}
local M = GW.UI.Minimap

local ldbIcon, manualButton

local function UpdateManualPosition()
    if not manualButton then return end
    if not GW.DB.minimapX or not GW.DB.minimapY then
        local mx, my = Minimap:GetCenter()
        local screenWidth = UIParent:GetWidth()
        local screenHeight = UIParent:GetHeight()
        local screenCenterX, screenCenterY = UIParent:GetCenter()
        GW.DB.minimapX = (screenWidth / 2) + (mx - screenCenterX) - 80
        GW.DB.minimapY = (screenHeight / 2) + (my - screenCenterY) - 80
    end
    manualButton:ClearAllPoints()
    manualButton:SetPoint("CENTER", UIParent, "BOTTOMLEFT", GW.DB.minimapX, GW.DB.minimapY)
end

function M.Init()
    local LDB       = LibStub and LibStub("LibDataBroker-1.1", true)
    local LibDBIcon = LibStub and LibStub("LibDBIcon-1.0", true)

    if LDB and LibDBIcon then
        GW.DB.minimapPos = GW.DB.minimapPos or 225
        local obj = LDB:NewDataObject("GoldWatch", {
            type = "data source",
            text = "GoldWatch",
            icon = "Interface\\Icons\\inv_misc_coin_01",
            OnClick = function(_, button)
                -- ✅ PROTEÇÃO: Verifica se a janela existe antes de chamar
                if button == "LeftButton" then
                    if GW.UI.Main and GW.UI.Main.Toggle then GW.UI.Main.Toggle() end
                elseif button == "RightButton" then
                    if GW.UI.Config and GW.UI.Config.Toggle then GW.UI.Config.Toggle() end
                end
            end,
            OnTooltipShow = function(tip)
                tip:AddLine("GoldWatch")
                tip:AddLine(GW.T("TOOLTIP_LEFT_CLICK"), 1, 1, 1)
                tip:AddLine(GW.T("TOOLTIP_RIGHT_CLICK"), 1, 1, 1)
                tip:AddLine(GW.T("TOOLTIP_SHIFT_DRAG"), 0.7, 0.7, 0.7)
            end,
        })
        LibDBIcon:Register("GoldWatch", obj, GW.DB)
        ldbIcon = LibDBIcon
        return
    end

    manualButton = CreateFrame("Button", "GWMinimapButton", UIParent)
    manualButton:SetSize(32, 32)
    manualButton:SetFrameStrata("MEDIUM")
    manualButton:SetMovable(true)
    manualButton:RegisterForDrag("LeftButton")
    manualButton:RegisterForClicks("anyUp")

    local icon = manualButton:CreateTexture(nil, "BACKGROUND")
    icon:SetTexture("Interface\\Icons\\inv_misc_coin_01")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 2)

    local overlay = manualButton:CreateTexture(nil, "OVERLAY")
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetSize(54, 54)
    overlay:SetPoint("CENTER", 10, -10)

    manualButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    manualButton:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() then
            self.dragging = true
            self:StartMoving()
        end
    end)

    manualButton:SetScript("OnDragStop", function(self)
        if self.dragging then
            self:StopMovingOrSizing()
            self.dragging = false
            local centerX, centerY = self:GetCenter()
            GW.DB.minimapX = centerX - 0
            GW.DB.minimapY = centerY - 0
        end
    end)

    manualButton:SetScript("OnClick", function(self, button)
        if self.dragging then return end
        if IsShiftKeyDown() then return end
        
        -- ✅ PROTEÇÃO: Verifica se a janela existe antes de chamar
        if button == "LeftButton" then
            if GW.UI.Main and GW.UI.Main.Toggle then GW.UI.Main.Toggle() end
        elseif button == "RightButton" then
            if GW.UI.Config and GW.UI.Config.Toggle then GW.UI.Config.Toggle() end
        end
    end)

    manualButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:AddLine("GoldWatch")
        GameTooltip:AddLine(GW.T("TOOLTIP_LEFT_CLICK"), 1, 1, 1)
        GameTooltip:AddLine(GW.T("TOOLTIP_RIGHT_CLICK"), 1, 1, 1)
        GameTooltip:AddLine(GW.T("TOOLTIP_SHIFT_DRAG"), 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    manualButton:SetScript("OnLeave", function() GameTooltip:Hide() end)

    UpdateManualPosition()
end

function M.Show()
    if ldbIcon then ldbIcon:Show("GoldWatch")
    elseif manualButton then manualButton:Show() end
    GW.DB.showMinimap = true
end

function M.Hide()
    if ldbIcon then ldbIcon:Hide("GoldWatch")
    elseif manualButton then manualButton:Hide() end
    GW.DB.showMinimap = false
end

function M.Toggle()
    if GW.DB.showMinimap then M.Hide() else M.Show() end
    print(GW.DB.showMinimap and GW.T("MINIMAP_ON") or GW.T("MINIMAP_OFF"))
end