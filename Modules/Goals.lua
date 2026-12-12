-- Modules/Goals.lua
local _, GW = ...
GW.Goals = GW.Goals or {}
local G = GW.Goals

-- ============================================================
-- Tabela com fallbacks numéricos para os sons
-- ============================================================
local SOUND_IDS = {
    sound1  = { 567458 }, sound2  = { 567423 }, sound3  = { 567425 },
    sound4  = { 567434 }, sound5  = { 567438 }, sound6  = { 567446 },
    sound7  = { 567450 }, sound8  = { 567465 }, sound9  = { 567476 },
    sound10 = { 567482 }, sound11 = { 567485 }, sound12 = { 567487 },
    sound13 = { 567499 }, sound14 = { 567505 }, sound15 = { 567527 },
    sound16 = { 567528 }, sound17 = { 556000 }, sound18 = { 1853283 },
    sound19 = { 1102489 }, sound20 = { 566064 }, sound21 = { 633963 },
    sound22 = { 569593 }, sound23 = { 648423 }, sound24 = { 642843 },
    sound25 = { 567397 }, sound26 = { 1065656 }, sound27 = { 1600378 },
    sound28 = { 2128648 }, sound29 = { 7320453 }, sound30 = { 1080495 },
}

local function playSoundByKey(key)
    local ids = SOUND_IDS[key] or SOUND_IDS.sound1
    for _, id in ipairs(ids) do
        local ok, willPlay = pcall(PlaySoundFile, id)
        if ok and willPlay ~= false then
            return
        end
    end
end

function G.TestSound(key)
    playSoundByKey(key)
end

local function playGoalSound()
    local key = (GW.DB and GW.DB.alertSound) or "sound1"
    playSoundByKey(key)
end

function G.Set(k)
    k = tonumber(k)
    if not k or k <= 0 or k > 100000 then
        print("|cFFFF0000" .. GW.T("GOAL_INVALID") .. "|r")
        return false
    end
    GW.DB.goal = {
        target     = GW.Money.FromK(k),
        startMoney = GetMoney(),
        progress   = 0,
        isActive   = true,
    }
    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then GW.UI.Main.Refresh() end
    if GW.UI and GW.UI.GoalWindow and GW.UI.GoalWindow.Refresh then GW.UI.GoalWindow.Refresh() end
    return true
end

function G.Reset()
    GW.DB.goal = { target = 0, progress = 0, startMoney = 0, isActive = false }
    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then GW.UI.Main.Refresh() end
    if GW.UI and GW.UI.GoalWindow and GW.UI.GoalWindow.Refresh then GW.UI.GoalWindow.Refresh() end
end

function G.UpdateProgress()
    if not GW.DB or not GW.DB.goal or not GW.DB.goal.isActive then return end

    local current = GetMoney()
    local progress = current - (GW.DB.goal.startMoney or 0)
    if progress < 0 then progress = 0 end

    local wasCompleted = (GW.DB.goal.progress or 0) >= (GW.DB.goal.target or 0)
    GW.DB.goal.progress = progress

    local isCompleted = progress >= GW.DB.goal.target and GW.DB.goal.target > 0
    
    if not wasCompleted and isCompleted then
        -- ✅ 1. Print no chat
        print("|cFF00FF00" .. GW.T("GOAL_COMPLETED") .. "|r")
        
        -- ✅ 2. Alerta visual na tela (Tarja verde)
        if GW.UI and GW.UI.Alerts and GW.UI.Alerts.ShowGoal then
            GW.UI.Alerts.ShowGoal()
        else
            -- Fallback de segurança caso a UI não tenha carregado
            playGoalSound()
        end
    end

    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then GW.UI.Main.Refresh() end
    if GW.UI and GW.UI.GoalWindow and GW.UI.GoalWindow.IsShown and GW.UI.GoalWindow.IsShown() then
        GW.UI.GoalWindow.Refresh()
    end
end

function G.GetProgress()
    if not GW.DB or not GW.DB.goal or not GW.DB.goal.isActive then
        return 0, 0, false
    end
    local p = tonumber(GW.DB.goal.progress) or 0
    local t = tonumber(GW.DB.goal.target) or 0
    local r = math.max(0, t - p)
    return p, r, p >= t
end