-- Modules/ItemPricing.lua
local _, GW = ...
local P = GW.ItemPricing

local function debug(msg)
    if GW.DB and GW.DB.debugMode then
        print("|cFFAAAAFF[GW Price]|r " .. msg)
    end
end

function P.IsSoulbound(itemID, itemLink)
    if not itemID then return false end
    local bindType
    local link = itemLink or ("item:" .. itemID)
    if C_Item and C_Item.GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, _, _, _, bType = C_Item.GetItemInfo(link)
        bindType = bType
    elseif GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, _, _, _, bType = GetItemInfo(link)
        bindType = bType
    end
    return bindType == 1 or bindType == 4
end

local function tryMethod(name, fn)
    local ok, result = pcall(fn)
    if not ok then
        debug(name .. " -> ERRO: " .. tostring(result))
        return 0
    end
    if type(result) == "number" and result > 0 then
        debug(name .. " -> " .. GW.Money.Format(result, true))
        return result
    end
    debug(name .. " -> " .. tostring(result))
    return 0
end

local function tryTSM(itemLink, itemID)
    if not TradeSkillMaster then
        debug("TSM: não instalado")
        return 0
    end
    debug("TSM: tentando...")
    local methods = {
        { name = "TSM.GetCustomPriceValue(link, dbmarket)",
          fn = function() return TradeSkillMaster.GetCustomPriceValue(itemLink, "dbmarket") end },
        { name = "TSM.API.GetCustomPriceValue(link, dbmarket)",
          fn = function() return TradeSkillMaster.API and TradeSkillMaster.API.GetCustomPriceValue and TradeSkillMaster.API.GetCustomPriceValue(itemLink, "dbmarket") end },
        { name = "TSM.GetCustomPriceValue(itemID, dbmarket)",
          fn = function() return TradeSkillMaster.GetCustomPriceValue(itemID, "dbmarket") end },
        { name = "TSM.API.GetCustomPriceValue(itemID, dbmarket)",
          fn = function() return TradeSkillMaster.API and TradeSkillMaster.API.GetCustomPriceValue and TradeSkillMaster.API.GetCustomPriceValue(itemID, "dbmarket") end },
        { name = "TSM.GetCustomPriceValue(link, market)",
          fn = function() return TradeSkillMaster.GetCustomPriceValue(itemLink, "market") end },
    }
    for _, m in ipairs(methods) do
        local price = tryMethod(m.name, m.fn)
        if price > 0 then return price end
    end
    return 0
end

local function tryAuctionator(itemLink, itemID)
    if not Auctionator then
        debug("Auctionator: não instalado")
        return 0
    end
    debug("Auctionator: tentando...")
    local methods = {
        { name = "Auctionator.API.v1.GetAuctionPriceByItemLink",
          fn = function() return Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemLink and Auctionator.API.v1.GetAuctionPriceByItemLink("GoldWatch", itemLink) end },
        { name = "Auctionator.API.v1.GetAuctionPriceByItemID",
          fn = function() return Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID and Auctionator.API.v1.GetAuctionPriceByItemID("GoldWatch", itemID) end },
        { name = "Auctionator.GetAuctionPriceByItemLink",
          fn = function() return Auctionator.GetAuctionPriceByItemLink and Auctionator.GetAuctionPriceByItemLink(itemLink) end },
        { name = "Auctionator.GetAuctionPriceByItemID",
          fn = function() return Auctionator.GetAuctionPriceByItemID and Auctionator.GetAuctionPriceByItemID(itemID) end },
    }
    for _, m in ipairs(methods) do
        local price = tryMethod(m.name, m.fn)
        if price > 0 then return price end
    end
    return 0
end

function P.GetAHPrice(itemID, itemLink)
    if not itemID then return 0 end
    if P.IsSoulbound(itemID, itemLink) then
        debug("Item " .. itemID .. " é BoP/Missão → Leilão = 0")
        return 0
    end
    local finalLink = itemLink
    if not finalLink or finalLink == "" or not finalLink:find("Hitem:") then
        finalLink = "item:" .. itemID
    end
    local price = tryTSM(finalLink, itemID)
    if price > 0 then return price end
    price = tryAuctionator(finalLink, itemID)
    if price > 0 then return price end
    debug("Item " .. itemID .. " → nenhum preço de Leilão encontrado")
    return 0
end

-- ✅ Aceita o link completo para obter o sellPrice da versão específica (com bonus IDs)
function P.GetNPCPrice(itemID, itemLink)
    if not itemID then return 0 end

    local sellPrice = 0
    local finalLink = itemLink

    -- ✅ Se temos o link completo, usar ele para pegar o sellPrice da versão exata
    if finalLink and finalLink ~= "" and finalLink:find("Hitem:") then
        if C_Item and C_Item.GetItemInfo then
            local _, _, _, _, _, _, _, _, _, _, sp = C_Item.GetItemInfo(finalLink)
            if sp and type(sp) == "number" and sp > 0 then
                sellPrice = sp
            end
        end
        if sellPrice == 0 and GetItemInfo then
            local _, _, _, _, _, _, _, _, _, _, sp = GetItemInfo(finalLink)
            if sp and type(sp) == "number" and sp > 0 then
                sellPrice = sp
            end
        end
        if sellPrice > 0 then
            debug("Item " .. itemID .. " NPC (via link): " .. GW.Money.Format(sellPrice, true))
            return sellPrice
        end
    end

    -- Fallback: usar o ID para obter o preço base
    if C_Item and C_Item.GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, sp = C_Item.GetItemInfo(itemID)
        if sp and type(sp) == "number" and sp > 0 then
            sellPrice = sp
        end
    end
    if sellPrice == 0 and GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, sp = GetItemInfo(itemID)
        if sp and type(sp) == "number" and sp > 0 then
            sellPrice = sp
        end
    end

    debug("Item " .. itemID .. " NPC (via ID): " .. GW.Money.Format(sellPrice, true))
    return sellPrice
end