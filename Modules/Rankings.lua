-- Modules/Rankings.lua
local _, GW = ...
local R = GW.Rankings  -- Guaranteed by Bootstrap.lua

function R.All()
    return GW.HistoryModule.Ranking()
end