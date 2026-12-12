-- UI/Config.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.Config = GW.UI.Config or {}
local C = GW.UI.Config

local frame

local function OpenColorPicker(r, g, b, callback)
    local info = {
        r = r, g = g, b = b,
        swatchFunc = function()
            local nr, ng, nb = ColorPickerFrame:GetColorRGB()
            callback(nr, ng, nb)
        end,
        cancelFunc = function(prev)
            callback(prev.r or prev[1], prev.g or prev[2], prev.b or prev[3])
        end
    }
    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow(info)
    else
        ColorPickerFrame.func = info.swatchFunc
        ColorPickerFrame.cancelFunc = info.cancelFunc
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame:Hide()
        ColorPickerFrame:Show()
    end
end

local function build()
    local Skin = GW.UI.Skin
    local F    = GW.UI.Factory

    frame = F.CreateWindow("GoldWatchConfigFrame", 400, 820, "TITLE_CONFIG")

    frame.languageLabel = F.CreateLabel(frame, GW.T("CFG_LANGUAGE"), Skin.Fonts.body)
    frame.languageLabel:SetPoint("TOPLEFT", 20, -50)

    frame.languageDropdown = CreateFrame("Frame", "GWLanguageDropdown", frame, "UIDropDownMenuTemplate")
    frame.languageDropdown:SetPoint("TOPLEFT", frame.languageLabel, "BOTTOMLEFT", -15, -8)
    UIDropDownMenu_SetWidth(frame.languageDropdown, 180)

    frame.minimapCheck = F.CreateCheckbox(frame, "CFG_MINIMAP", function(checked)
        GW.DB.showMinimap = checked
        if checked then GW.UI.Minimap.Show() else GW.UI.Minimap.Hide() end
    end)
    frame.minimapCheck:SetPoint("TOPLEFT", frame.languageDropdown, "BOTTOMLEFT", 15, -12)

    frame.itemCheck = F.CreateCheckbox(frame, "CFG_ITEM_TRACKING", function(checked)
        GW.DB.trackItemValues = checked
    end)
    frame.itemCheck:SetPoint("TOPLEFT", frame.minimapCheck, "BOTTOMLEFT", 0, -14)

    frame.hudCheck = F.CreateCheckbox(frame, "CFG_SHOW_HUD", function(checked)
        if checked then GW.UI.HUD.Show() else GW.UI.HUD.Hide() end
    end)
    frame.hudCheck:SetPoint("TOPLEFT", frame.itemCheck, "BOTTOMLEFT", 0, -14)

    frame.soundLabel = F.CreateLabel(frame, GW.T("CFG_ALERT_SOUND"), Skin.Fonts.body)
    frame.soundLabel:SetPoint("TOPLEFT", frame.hudCheck, "BOTTOMLEFT", 4, -16)

    frame.soundDropdown = CreateFrame("Frame", "GWSoundDropdown", frame, "UIDropDownMenuTemplate")
    frame.soundDropdown:SetPoint("TOPLEFT", frame.soundLabel, "BOTTOMLEFT", -15, -8)
    UIDropDownMenu_SetWidth(frame.soundDropdown, 180)

    frame.colorHeader = F.CreateLabel(frame, GW.T("CFG_SKIN_HEADER"), Skin.Fonts.body)
    frame.colorHeader:SetPoint("TOPLEFT", frame.soundDropdown, "BOTTOMLEFT", 15, -22)
    frame.colorHeader:SetTextColor(unpack(Skin.Colors.gold))

    frame.bgColorBtn = F.CreateButton(frame, GW.T("CFG_BG_COLOR"), 160, 25, function()
        local c = GW.DB.skinBgColor or {0.1, 0.1, 0.1, 0.9}
        OpenColorPicker(c[1], c[2], c[3], function(r, g, b)
            local a = GW.DB.skinBgColor and GW.DB.skinBgColor[4] or 0.9
            GW.DB.skinBgColor = {r, g, b, a}
            GW.UI.Skin.ApplyBackground(r, g, b, a)
        end)
    end)
    frame.bgColorBtn:SetPoint("TOPLEFT", frame.colorHeader, "BOTTOMLEFT", 0, -8)

    frame.bgOpacityLabel = F.CreateLabel(frame, GW.T("CFG_BG_OPACITY"), Skin.Fonts.body)
    frame.bgOpacityLabel:SetPoint("TOPLEFT", frame.bgColorBtn, "BOTTOMLEFT", 0, -16)

    frame.bgOpacitySlider = CreateFrame("Slider", "GWBgOpacitySlider", frame, "OptionsSliderTemplate")
    frame.bgOpacitySlider:SetPoint("TOPLEFT", frame.bgOpacityLabel, "BOTTOMLEFT", 0, -20)
    frame.bgOpacitySlider:SetWidth(340) 
    frame.bgOpacitySlider:SetMinMaxValues(0.0, 1.0) 
    frame.bgOpacitySlider:SetValueStep(0.05)
    frame.bgOpacitySlider:SetObeyStepOnDrag(true)
    _G[frame.bgOpacitySlider:GetName() .. "Low"]:SetText("0%")
    _G[frame.bgOpacitySlider:GetName() .. "High"]:SetText("100%")
    frame.bgOpacitySlider.text = _G[frame.bgOpacitySlider:GetName() .. "Text"]

    frame.bgOpacitySlider:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value * 100 + 0.5) / 100
        local c = GW.DB.skinBgColor or {0.1, 0.1, 0.1, 0.9}
        GW.DB.skinBgColor = {c[1], c[2], c[3], value}
        GW.UI.Skin.ApplyBackground(c[1], c[2], c[3], value)
        self.text:SetText(GW.T("CFG_OPACITY_FMT", value * 100))
    end)

    frame.hyperHeader = F.CreateLabel(frame, GW.T("CFG_HYPERSPAWN"), Skin.Fonts.body)
    frame.hyperHeader:SetPoint("TOPLEFT", frame.bgOpacitySlider, "BOTTOMLEFT", 0, -45)
    frame.hyperHeader:SetTextColor(unpack(Skin.Colors.gold))

    frame.modeLabel = F.CreateLabel(frame, GW.T("CFG_OPERATION_MODE"), Skin.Fonts.body)
    frame.modeLabel:SetPoint("TOPLEFT", frame.hyperHeader, "BOTTOMLEFT", 0, -8)

    frame.modeDropdown = CreateFrame("Frame", "GWModeDropdown", frame, "UIDropDownMenuTemplate")
    frame.modeDropdown:SetPoint("TOPLEFT", frame.modeLabel, "BOTTOMLEFT", -15, -8)
    UIDropDownMenu_SetWidth(frame.modeDropdown, 180)

    frame.thresholdLabel = F.CreateLabel(frame, GW.T("CFG_THRESHOLD"), Skin.Fonts.body)
    frame.thresholdLabel:SetPoint("TOPLEFT", frame.modeDropdown, "BOTTOMLEFT", 15, -22)

    frame.thresholdSlider = CreateFrame("Slider", "GWThresholdSlider", frame, "OptionsSliderTemplate")
    frame.thresholdSlider:SetPoint("TOPLEFT", frame.thresholdLabel, "BOTTOMLEFT", 0, -20)
    frame.thresholdSlider:SetWidth(340)
    frame.thresholdSlider:SetMinMaxValues(1.1, 3.0)
    frame.thresholdSlider:SetValueStep(0.1)
    frame.thresholdSlider:SetObeyStepOnDrag(true)
    _G[frame.thresholdSlider:GetName() .. "Low"]:SetText("110%")
    _G[frame.thresholdSlider:GetName() .. "High"]:SetText("300%")
    frame.thresholdSlider.text = _G[frame.thresholdSlider:GetName() .. "Text"]

    frame.thresholdSlider:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value * 10 + 0.5) / 10
        GW.DB.hyperspawnThreshold = value
        self.text:SetText(string.format("%s %.0f%%",
            GW.T("CFG_ALERT_ABOVE"), (value - 1) * 100))
    end)

    frame.intervalLabel = F.CreateLabel(frame, GW.T("CFG_UPDATE_INTERVAL"), Skin.Fonts.body)
    frame.intervalLabel:SetPoint("TOPLEFT", frame.thresholdSlider, "BOTTOMLEFT", 0, -35)

    frame.intervalSlider = CreateFrame("Slider", "GWIntervalSlider", frame, "OptionsSliderTemplate")
    frame.intervalSlider:SetPoint("TOPLEFT", frame.intervalLabel, "BOTTOMLEFT", 0, -20)
    frame.intervalSlider:SetWidth(340)
    frame.intervalSlider:SetMinMaxValues(1, 5)
    frame.intervalSlider:SetValueStep(1)
    frame.intervalSlider:SetObeyStepOnDrag(true)
    _G[frame.intervalSlider:GetName() .. "Low"]:SetText("1s")
    _G[frame.intervalSlider:GetName() .. "High"]:SetText("5s")
    frame.intervalSlider.text = _G[frame.intervalSlider:GetName() .. "Text"]

    frame.intervalSlider:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)
        GW.DB.updateInterval = value
        self.text:SetText(string.format(GW.T("CFG_UPDATE_INTERVAL_S"), value))
    end)
    frame.intervalSlider:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(GW.T("CFG_UPDATE_INTERVAL"), 1, 1, 1)
        GameTooltip:AddLine(GW.T("CFG_UPDATE_TT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    frame.intervalSlider:SetScript("OnLeave", function() GameTooltip:Hide() end)

    frame.closeBtn = F.CreateButton(frame, GW.T("BTN_CLOSE"), 100, 25, function()
        frame:Hide()
    end)
    frame.closeBtn:SetPoint("BOTTOM", 0, 20)

    C.frame = frame
end

local function initLanguageDropdown()
    UIDropDownMenu_Initialize(frame.languageDropdown, function()
        local info = UIDropDownMenu_CreateInfo()
        for _, code in ipairs(GW.L.List()) do
            local localeTable = GW.L.locales[code]
            local name = (localeTable and localeTable.LOCALE_NAME) or code
            info.text = name
            info.value = code
            info.checked = (GW.DB.locale == code)
            info.func = function()
                GW.DB.locale = code
                GW.L.Set(code)
                print("|cFF00FF00" .. GW.T("LOCALE_CHANGED", name) .. "|r")
                
                C_Timer.After(0, function()
                    GW.UI.Main.ReloadTexts()
                    C.ReloadTexts()
                    if GW.UI.HistoryWindow.ReloadTexts then GW.UI.HistoryWindow.ReloadTexts() end
                    if GW.UI.RankingsWindow.ReloadTexts then GW.UI.RankingsWindow.ReloadTexts() end
                    if GW.UI.GoalWindow.ReloadTexts then GW.UI.GoalWindow.ReloadTexts() end
                    if GW.UI.HUD.ReloadTexts then GW.UI.HUD.ReloadTexts() end
                    if GW.Init and GW.Init.ReloadPopups then GW.Init.ReloadPopups() end
                end)
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    local current = GW.L.locales[GW.DB.locale]
    UIDropDownMenu_SetText(frame.languageDropdown, (current and current.LOCALE_NAME) or GW.DB.locale)
end

local function initSoundDropdown()
    local sounds = {}
    for i = 1, 30 do
        sounds[i] = { key = "sound" .. i, text = GW.T("CFG_SOUND_FMT", i) }
    end

    UIDropDownMenu_Initialize(frame.soundDropdown, function()
        local info = UIDropDownMenu_CreateInfo()
        for _, s in ipairs(sounds) do
            info.text  = s.text
            info.value = s.key
            info.func  = function()
                GW.DB.alertSound = s.key
                UIDropDownMenu_SetText(frame.soundDropdown, s.text)
                if GW.Goals and GW.Goals.TestSound then
                    GW.Goals.TestSound(s.key)
                end
            end
            UIDropDownMenu_AddButton(info)
        end
    end)

    local cur = GW.DB.alertSound
    if type(cur) ~= "string" or not cur:find("^sound") then
        cur = "sound1"
        GW.DB.alertSound = cur
    end

    local curName = GW.T("CFG_SOUND_FMT", 1)
    for i, s in ipairs(sounds) do
        if s.key == cur then curName = s.text break end
    end
    UIDropDownMenu_SetText(frame.soundDropdown, curName)
end

local function initModeDropdown()
    local modes = {
        { key = "CFG_MODE_ALERT",  value = "alert" },
        { key = "CFG_MODE_ADJUST", value = "adjust" },
        { key = "CFG_MODE_PAUSE",  value = "pause" },
    }
    UIDropDownMenu_Initialize(frame.modeDropdown, function()
        local info = UIDropDownMenu_CreateInfo()
        for _, m in ipairs(modes) do
            info.text  = GW.T(m.key)
            info.value = m.value
            info.func  = function()
                GW.DB.hyperspawnMode = m.value
                UIDropDownMenu_SetText(frame.modeDropdown, GW.T(m.key))
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    local cur = GW.DB.hyperspawnMode or "alert"
    local curName = GW.T("CFG_MODE_ALERT")
    for _, m in ipairs(modes) do
        if m.value == cur then curName = GW.T(m.key) break end
    end
    UIDropDownMenu_SetText(frame.modeDropdown, curName)
end

function C.ReloadTexts()
    if not frame then return end
    frame.title:SetText(GW.T("TITLE_CONFIG"))
    frame.languageLabel:SetText(GW.T("CFG_LANGUAGE"))
    frame.minimapCheck.label:SetText(GW.T("CFG_MINIMAP"))
    frame.itemCheck.label:SetText(GW.T("CFG_ITEM_TRACKING"))
    frame.hudCheck.label:SetText(GW.T("CFG_SHOW_HUD"))
    frame.soundLabel:SetText(GW.T("CFG_ALERT_SOUND"))
    frame.colorHeader:SetText(GW.T("CFG_SKIN_HEADER"))
    frame.bgColorBtn:SetText(GW.T("CFG_BG_COLOR"))
    frame.bgOpacityLabel:SetText(GW.T("CFG_BG_OPACITY"))
    frame.hyperHeader:SetText(GW.T("CFG_HYPERSPAWN"))
    frame.modeLabel:SetText(GW.T("CFG_OPERATION_MODE"))
    frame.thresholdLabel:SetText(GW.T("CFG_THRESHOLD"))
    frame.intervalLabel:SetText(GW.T("CFG_UPDATE_INTERVAL"))
    frame.closeBtn:SetText(GW.T("BTN_CLOSE"))
    
    initLanguageDropdown()
    initSoundDropdown()
    initModeDropdown()
    C.Refresh()
end

function C.Refresh()
    if not frame then return end
    initLanguageDropdown()
    initSoundDropdown()
    initModeDropdown()

    frame.minimapCheck:SetChecked(GW.DB.showMinimap)
    frame.itemCheck:SetChecked(GW.DB.trackItemValues)
    frame.hudCheck:SetChecked(GW.DB.showHUD)
    
    local th = GW.DB.hyperspawnThreshold or 1.5
    frame.thresholdSlider:SetValue(th)
    frame.thresholdSlider.text:SetText(string.format("%s %.0f%%",
        GW.T("CFG_ALERT_ABOVE"), (th - 1) * 100))

    local inv = GW.DB.updateInterval or 3
    frame.intervalSlider:SetValue(inv)
    frame.intervalSlider.text:SetText(string.format(GW.T("CFG_UPDATE_INTERVAL_S"), inv))
    
    local bg = GW.DB.skinBgColor or {0.1, 0.1, 0.1, 0.9}
    frame.bgOpacitySlider:SetValue(bg[4] or 0.9)
    frame.bgOpacitySlider.text:SetText(GW.T("CFG_OPACITY_FMT", (bg[4] or 0.9) * 100))
end

function C.Toggle()
    if not frame then build() end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        C.Refresh()
    end
end