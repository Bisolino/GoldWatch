-- Modules/Loot.lua
local _, GW = ...
local L = GW.Loot

local pending = {}
local scanTimer = nil

function L.ProcessItem(itemID, data)
    local quantity = data.qty
    local link = data.link

    local name
    if C_Item and C_Item.GetItemInfo then
        name = C_Item.GetItemInfo(link)
        if not name then name = C_Item.GetItemInfo(itemID) end
    elseif GetItemInfo then
        name = GetItemInfo(link)
        if not name then name = GetItemInfo(itemID) end
    end

    if not name then
        return false
    end

    local priceAH = GW.ItemPricing.GetAHPrice(itemID, link)
    local priceNPC = GW.ItemPricing.GetNPCPrice(itemID, link)

    local totalAH = priceAH * quantity
    local totalNPC = priceNPC * quantity

    GW.DB.totalItemValueAH = (GW.DB.totalItemValueAH or 0) + totalAH
    GW.DB.totalItemValueVendor = (GW.DB.totalItemValueVendor or 0) + totalNPC

    table.insert(GW.DB.itemValues, {
        itemID = itemID,
        quantity = quantity,
        priceAH = priceAH,
        priceNPC = priceNPC,
        totalAH = totalAH,
        totalNPC = totalNPC
    })

    -- ✅ Popula o log persistente de loot
    GW.DB.lootHistory = GW.DB.lootHistory or {}
    local zoneName = nil
    if GW.Tracking and GW.Tracking.CurrentZone then
        zoneName = GW.Tracking.CurrentZone()
    end
    table.insert(GW.DB.lootHistory, 1, {
        timestamp = time(),
        itemID    = itemID,
        name      = name,
        link      = link,
        quantity  = quantity,
        priceAH   = priceAH,
        priceNPC  = priceNPC,
        totalAH   = totalAH,
        totalNPC  = totalNPC,
        zone      = zoneName,
    })
    while #GW.DB.lootHistory > (GW.DB.maxLootLog or 100) do
        table.remove(GW.DB.lootHistory)
    end

    if GW.DB.debugMode then
        print(string.format("|cFF00FF00[GW]|r Item %d (x%d) - AH: %s | NPC: %s",
            itemID, quantity,
            GW.Money.Format(totalAH, true),
            GW.Money.Format(totalNPC, true)))
    end

    if GW.UI and GW.UI.Main and GW.UI.Main.Refresh then
        GW.UI.Main.Refresh()
    end
    return true
end

function L.ProcessPending()
    for id, data in pairs(pending) do
        if L.ProcessItem(id, data) then
            pending[id] = nil
        end
    end
end

function L.Handle(message, author)
    if author and author ~= "" then
        local shortAuthor = Ambiguate(author, "short")
        if shortAuthor ~= UnitName("player") then return end
    end

    local itemID = message:match("item:(%d+)")
    if not itemID then return end
    itemID = tonumber(itemID)

    local fullLink = message:match("(|c%x+|Hitem:[^|]+|h%[.-%]|h|r)")
    if not fullLink then
        fullLink = message:match("(|Hitem:[^|]+|h)")
    end
    if not fullLink then
        fullLink = "item:" .. itemID
    end

    local quantity = 1
    local q = message:match("(%d+)%s*[xX]?%s*|c?%x*|Hitem:")
    if q then
        quantity = tonumber(q)
    else
        local after = message:match("|Hitem:[^|]+|h(.*)")
        if after then
            local clean = after:gsub("|[^|]+|", "")
            local q2 = clean:match("[xX](%d+)") or clean:match("(%d+)[xX]") or clean:match("(%d+)%s*$")
            if q2 then quantity = tonumber(q2) end
        end
    end

    if not pending[itemID] then
        pending[itemID] = { qty = quantity, link = fullLink }
    else
        pending[itemID].qty = pending[itemID].qty + quantity
        pending[itemID].link = fullLink
    end

    if C_Item and C_Item.RequestLoadItemDataByID then
        C_Item.RequestLoadItemDataByID(itemID)
    end

    if not scanTimer then
        scanTimer = C_Timer.NewTimer(2, function()
            L.ProcessPending()
            scanTimer = nil
        end)
    end
end