-- UI/GoalWindow.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.GoalWindow = GW.UI.GoalWindow or {}
local G = GW.UI.GoalWindow

local frame

local function build()
    local F = GW.UI.Factory
    local Skin = GW.UI.Skin
    frame = F.CreateWindow("GoldWatchGoalFrame", 320, 240, "TITLE_GOAL")

    frame.inputLabel = F.CreateLabel(frame, GW.T("GOAL_INPUT_LABEL"), Skin.Fonts.body)
    frame.inputLabel:SetPoint("TOPLEFT", 20, -55)

    frame.editBox = CreateFrame("EditBox", "GWGoalEditBox", frame, "InputBoxTemplate")
    frame.editBox:SetSize(120, 28)
    frame.editBox:SetPoint("LEFT", frame.inputLabel, "RIGHT", 10, 0)
    frame.editBox:SetNumeric(true)
    frame.editBox:SetAutoFocus(false)
    frame.editBox:SetScript("OnEnterPressed", function(self)
        G.SetFromInput(self:GetNumber())
        self:ClearFocus()
    end)
    frame.editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    frame.setBtn = F.CreateButton(frame, GW.T("BTN_SET"), 120, 25, function()
        G.SetFromInput(frame.editBox:GetNumber())
    end)
    frame.setBtn:SetPoint("TOPLEFT", 20, -100)

    frame.resetBtn = F.CreateButton(frame, GW.T("BTN_RESET_GOAL"), 120, 25, function()
        StaticPopup_Show("GOLDWATCH_CONFIRM_RESET_GOAL")
    end)
    frame.resetBtn:SetPoint("TOPRIGHT", -20, -100)

    frame.currentLbl = F.CreateLabel(frame, "", Skin.Fonts.body)
    frame.currentLbl:SetPoint("TOPLEFT", 20, -150)
    frame.currentLbl:SetTextColor(unpack(Skin.Colors.header))

    frame.remainingLbl = F.CreateLabel(frame, "", Skin.Fonts.body)
    frame.remainingLbl:SetPoint("TOPLEFT", frame.currentLbl, "BOTTOMLEFT", 0, -6)
    frame.remainingLbl:SetTextColor(unpack(Skin.Colors.header))

    frame.closeBtn = F.CreateButton(frame, GW.T("BTN_CLOSE"), 100, 25, function() frame:Hide() end)
    frame.closeBtn:SetPoint("BOTTOM", 0, 16)

    G.frame = frame
end

function G.SetFromInput(k)
    if GW.Goals.Set(k) then
        if frame then frame:Hide() end
    end
end

function G.Refresh()
    if not frame then return end
    local Skin = GW.UI.Skin
    if GW.DB.goal.isActive then
        local p, r, complete = GW.Goals.GetProgress()
        frame.currentLbl:SetText(string.format("%s %s",
            GW.T("GOAL_CURRENT"), GW.Money.FormatK(p)))
        frame.remainingLbl:SetText(string.format("%s %s",
            GW.T("GOAL_REMAINING"), GW.Money.FormatK(r)))
        if complete then
            frame.remainingLbl:SetTextColor(unpack(Skin.Colors.success))
        else
            frame.remainingLbl:SetTextColor(unpack(Skin.Colors.header))
        end
    else
        frame.currentLbl:SetText(GW.T("GOAL_CURRENT") .. " -")
        frame.remainingLbl:SetText(GW.T("GOAL_REMAINING") .. " -")
    end
end

function G.ReloadTexts()
    if not frame then return end
    frame.title:SetText(GW.T("TITLE_GOAL"))
    frame.inputLabel:SetText(GW.T("GOAL_INPUT_LABEL"))
    frame.setBtn:SetText(GW.T("BTN_SET"))
    frame.resetBtn:SetText(GW.T("BTN_RESET_GOAL"))
    frame.closeBtn:SetText(GW.T("BTN_CLOSE"))
    G.Refresh()
end

function G.IsShown()
    return frame and frame:IsShown()
end

function G.Toggle()
    if not frame then build() end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        G.Refresh()
        frame:SetScript("OnUpdate", function(self, elapsed)
            self.t = (self.t or 0) + elapsed
            if self.t >= 1 then
                self.t = 0
                G.Refresh()
            end
        end)
    end
end