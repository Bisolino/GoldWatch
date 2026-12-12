-- UI/Skin.lua
local _, GW = ...
GW.UI = GW.UI or {}
GW.UI.Skin = GW.UI.Skin or {}
local S = GW.UI.Skin

S.Colors = {
    gold     = { 1.00, 0.82, 0.00 },
    header   = { 1.00, 1.00, 1.00 },
    value    = { 1.00, 1.00, 1.00 },
    success  = { 0.20, 1.00, 0.20 },
    warning  = { 1.00, 0.60, 0.00 },
    danger   = { 1.00, 0.20, 0.20 },
    muted    = { 0.75, 0.75, 0.75 },
    divider  = { 1.00, 1.00, 1.00, 0.15 },
}

S.Fonts = {
    title   = "GameFontNormalLarge",
    header  = "GameFontNormalSmall",
    body    = "GameFontHighlight",
    small   = "GameFontHighlightSmall",
}

-- ✅ Aplica a cor em todas as janelas abertas no momento
function S.ApplyBackground(r, g, b, a)
    a = a or 0.9
    local frames = {
        GW.UI.Main and GW.UI.Main.frame,
        GW.UI.Config and GW.UI.Config.frame,
        GW.UI.HistoryWindow and GW.UI.HistoryWindow.frame,
        GW.UI.RankingsWindow and GW.UI.RankingsWindow.frame,
        GW.UI.GoalWindow and GW.UI.GoalWindow.frame,
        GW.UI.HUD and GW.UI.HUD.frame,
        GW.UI.Main and GW.UI.Main.factionPopup,
    }
    
    for _, f in ipairs(frames) do
        if f and f.bgTexture then
            f.bgTexture:SetColorTexture(r, g, b, a)
        end
    end
end

function S.Load()
    local bg = GW.DB.skinBgColor or {0.1, 0.1, 0.1, 0.9}
    S.ApplyBackground(bg[1], bg[2], bg[3], bg[4] or 0.9)
end