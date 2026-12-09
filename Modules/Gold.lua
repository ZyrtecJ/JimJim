local _, ns = ...

local Gold = ns:RegisterModule("Gold", {
    name = "Gold & Loot Advisor",
    description = "Crafting profit calculator, trending AH prices, Disenchant advisor, and tooltips",
})

local activeSubTab = "CRAFTS"
local selectedProf = "ALL"
local onlyProfitable = false
local showUnknown = true
local craftSearch = ""
local advisorFilter = "ALL"

local goldFrame, craftsView, advisorView, detailPanel
local craftRows, advisorRows = {}, {}
local lastSnapshotTime = {}
local searchDebounceTimer = nil

local ADVICE_ORDER = { KEEP = 1, DISENCHANT = 2, AUCTION = 3, VENDOR = 4 }
local BADGE_COLORS = {
    KEEP       = { { 0.12, 0.20, 0.34, 0.95 }, { 0.30, 0.55, 0.95, 0.95 } },
    DISENCHANT = { { 0.24, 0.12, 0.30, 0.95 }, { 0.78, 0.38, 0.95, 0.95 } },
    AUCTION    = { { 0.12, 0.26, 0.14, 0.95 }, { 0.30, 0.78, 0.38, 0.95 } },
    VENDOR     = { { 0.26, 0.20, 0.08, 0.95 }, { 0.78, 0.62, 0.22, 0.95 } },
}

local VENDOR_BUY_PRICES = ns.VENDOR_BUY_PRICES

-- Built-in high-demand Classic / Forever recipes so Crafts tab works even before opening profession windows
local CURATED_CRAFTS = {
    ["Alchemy"] = {
        { recipeID = 17187, learned = false, name = "Transmute: Arcanite",              outputItemID = 12360, outputQty = 1, reagents = { { itemID = 12359, qty = 1 }, { itemID = 12363, qty = 1 } } },
        { recipeID = 17559, learned = false, name = "Transmute: Air to Fire",           outputItemID = 7078,  outputQty = 1, reagents = { { itemID = 7082, qty = 1 } } },
        { recipeID = 17561, learned = false, name = "Transmute: Earth to Water",        outputItemID = 7080,  outputQty = 1, reagents = { { itemID = 7076, qty = 1 } } },
        { recipeID = 17565, learned = false, name = "Transmute: Undeath to Water",      outputItemID = 7080,  outputQty = 1, reagents = { { itemID = 12808, qty = 1 } } },
        { recipeID = 17571, learned = false, name = "Elixir of the Mongoose",           outputItemID = 13452, outputQty = 1, reagents = { { itemID = 13465, qty = 2 }, { itemID = 13466, qty = 2 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 17573, learned = false, name = "Greater Arcane Elixir",            outputItemID = 13454, outputQty = 1, reagents = { { itemID = 13463, qty = 3 }, { itemID = 13465, qty = 1 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 17574, learned = false, name = "Greater Fire Protection Potion",   outputItemID = 13457, outputQty = 1, reagents = { { itemID = 7068, qty = 1 }, { itemID = 13463, qty = 1 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 17576, learned = false, name = "Greater Nature Protection Potion", outputItemID = 13458, outputQty = 1, reagents = { { itemID = 7067, qty = 1 }, { itemID = 13463, qty = 1 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 17578, learned = false, name = "Greater Shadow Protection Potion", outputItemID = 13459, outputQty = 1, reagents = { { itemID = 3824, qty = 1 }, { itemID = 8836, qty = 1 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 17553, learned = false, name = "Major Mana Potion",                outputItemID = 13444, outputQty = 1, reagents = { { itemID = 13463, qty = 3 }, { itemID = 13467, qty = 2 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 6624,  learned = false, name = "Free Action Potion",               outputItemID = 5634,  outputQty = 1, reagents = { { itemID = 6370, qty = 2 }, { itemID = 3820, qty = 1 }, { itemID = 3372, qty = 1 } } },
        { recipeID = 3177,  learned = false, name = "Limited Invulnerability Potion",   outputItemID = 3387,  outputQty = 1, reagents = { { itemID = 8839, qty = 2 }, { itemID = 8845, qty = 1 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 17555, learned = false, name = "Elixir of Superior Defense",       outputItemID = 13445, outputQty = 1, reagents = { { itemID = 13423, qty = 2 }, { itemID = 8838, qty = 1 }, { itemID = 8925, qty = 1 } } },
    },
    ["Blacksmithing"] = {
        { recipeID = 9974,  learned = false, name = "Mithril Spurs",                    outputItemID = 7969,  outputQty = 1, reagents = { { itemID = 3860, qty = 4 }, { itemID = 7966, qty = 3 } } },
        { recipeID = 16641, learned = false, name = "Dense Sharpening Stone",           outputItemID = 12404, outputQty = 1, reagents = { { itemID = 12365, qty = 1 } } },
        { recipeID = 16639, learned = false, name = "Dense Grinding Stone",             outputItemID = 12644, outputQty = 1, reagents = { { itemID = 12365, qty = 4 } } },
        { recipeID = 20201, learned = false, name = "Arcanite Rod",                     outputItemID = 16206, outputQty = 1, reagents = { { itemID = 12360, qty = 3 }, { itemID = 12644, qty = 1 } } },
    },
    ["Enchanting"] = {
        { recipeID = 25124, learned = false, name = "Minor Mana Oil",                   outputItemID = 20745, outputQty = 1, reagents = { { itemID = 11083, qty = 1 }, { itemID = 17034, qty = 2 }, { itemID = 3372, qty = 1 } } },
        { recipeID = 25126, learned = false, name = "Lesser Wizard Oil",                outputItemID = 20746, outputQty = 1, reagents = { { itemID = 11137, qty = 1 }, { itemID = 17035, qty = 2 }, { itemID = 3372, qty = 1 } } },
        { recipeID = 25127, learned = false, name = "Lesser Mana Oil",                  outputItemID = 20747, outputQty = 1, reagents = { { itemID = 11176, qty = 1 }, { itemID = 8831, qty = 1 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 25128, learned = false, name = "Wizard Oil",                       outputItemID = 20750, outputQty = 1, reagents = { { itemID = 16204, qty = 3 }, { itemID = 4625, qty = 2 }, { itemID = 8925, qty = 1 } } },
    },
    ["Engineering"] = {
        { recipeID = 19790, learned = false, name = "Thorium Widget",                   outputItemID = 15994, outputQty = 1, reagents = { { itemID = 12359, qty = 3 }, { itemID = 14047, qty = 1 } } },
        { recipeID = 19793, learned = false, name = "Thorium Grenade",                  outputItemID = 15993, outputQty = 3, reagents = { { itemID = 15994, qty = 1 }, { itemID = 12359, qty = 3 }, { itemID = 15992, qty = 3 }, { itemID = 14047, qty = 3 } } },
        { recipeID = 12760, learned = false, name = "Goblin Sapper Charge",             outputItemID = 10646, outputQty = 1, reagents = { { itemID = 4338, qty = 1 }, { itemID = 10505, qty = 3 }, { itemID = 10560, qty = 1 } } },
        { recipeID = 12590, learned = false, name = "Dense Blasting Powder",            outputItemID = 15992, outputQty = 1, reagents = { { itemID = 12365, qty = 2 } } },
    },
    ["Tailoring"] = {
        { recipeID = 18560, learned = false, name = "Mooncloth",                        outputItemID = 14342, outputQty = 1, reagents = { { itemID = 14256, qty = 2 } } },
        { recipeID = 18405, learned = false, name = "Runecloth Bag",                    outputItemID = 14046, outputQty = 1, reagents = { { itemID = 14048, qty = 5 }, { itemID = 8170, qty = 2 }, { itemID = 14341, qty = 1 } } },
        { recipeID = 18445, learned = false, name = "Mooncloth Bag",                    outputItemID = 14155, outputQty = 1, reagents = { { itemID = 14048, qty = 4 }, { itemID = 14342, qty = 1 }, { itemID = 14341, qty = 1 } } },
    },
    ["Leatherworking"] = {
        { recipeID = 19097, learned = false, name = "Devilsaur Gauntlets",              outputItemID = 15063, outputQty = 1, reagents = { { itemID = 8170, qty = 30 }, { itemID = 15417, qty = 8 }, { itemID = 14341, qty = 1 } } },
        { recipeID = 19104, learned = false, name = "Devilsaur Leggings",               outputItemID = 15062, outputQty = 1, reagents = { { itemID = 8170, qty = 30 }, { itemID = 15417, qty = 14 }, { itemID = 15407, qty = 1 }, { itemID = 14341, qty = 1 } } },
        { recipeID = 19058, learned = false, name = "Cured Rugged Hide",                outputItemID = 15407, outputQty = 1, reagents = { { itemID = 8171, qty = 1 }, { itemID = 15409, qty = 1 } } },
    },
    ["Cooking"] = {
        { recipeID = 18244, learned = false, name = "Nightfin Soup",                    outputItemID = 13931, outputQty = 1, reagents = { { itemID = 13759, qty = 1 }, { itemID = 159, qty = 1 } } },
        { recipeID = 18240, learned = false, name = "Grilled Squid",                    outputItemID = 13928, outputQty = 1, reagents = { { itemID = 13755, qty = 1 }, { itemID = 3713, qty = 1 } } },
        { recipeID = 24801, learned = false, name = "Smoked Desert Dumplings",          outputItemID = 20452, outputQty = 1, reagents = { { itemID = 20424, qty = 1 }, { itemID = 3713, qty = 1 } } },
    },
    ["First Aid"] = {
        { recipeID = 175560,learned = false, name = "Major Healing Potion",             outputItemID = 13446, outputQty = 1, reagents = { { itemID = 13464, qty = 1 }, { itemID = 3713, qty = 3 }, { itemID = 8925, qty = 1 } } },
        { recipeID = 18630, learned = false, name = "Heavy Runecloth Bandage",          outputItemID = 14530, outputQty = 1, reagents = { { itemID = 14047, qty = 2 } } },
    },
}

local function GetPriceSourceName() return ns:GetPriceSourceName() end
local function GetAuctionPrice(itemID, itemLink) return ns:GetMarketPrice(itemID, itemLink) end
local function GetReagentCost(itemID, itemLink)
    local p = ns:GetReagentPrice(itemID, "market", itemLink)
    return p
end

local function QueryStatArray(statName, ref)
    if not (AucAdvanced and AucAdvanced.Modules and AucAdvanced.Modules.Stat) then return nil end
    local mod = AucAdvanced.Modules.Stat[statName]
    if not mod then return nil end
    if mod.GetPriceArray then
        local ok, arr = pcall(mod.GetPriceArray, ref)
        if ok and type(arr) == "table" then return arr end
    end
    return nil
end

local function RecordPriceSnapshot(itemID, market, minBuyout)
    if not itemID or not JimJimDB then return end
    if not market and not minBuyout then return end
    local now = time()
    if lastSnapshotTime[itemID] and (now - lastSnapshotTime[itemID]) < 3600 then return end
    lastSnapshotTime[itemID] = now

    JimJimDB.priceHistory = JimJimDB.priceHistory or {}
    local rfKey = ns:GetRealmFactionKey()
    JimJimDB.priceHistory[rfKey] = JimJimDB.priceHistory[rfKey] or {}
    local bucket = JimJimDB.priceHistory[rfKey]
    local hist = bucket[itemID]
    if not hist then
        hist = {}
        bucket[itemID] = hist
    end

    local last = hist[#hist]
    if last and (now - (last.ts or 0)) < 3600 then return end

    table.insert(hist, { ts = now, m = market, b = minBuyout })
    while #hist > 30 do
        table.remove(hist, 1)
    end
end

local function GetItemTrendStats(itemID, itemLink, allowRecord)
    local ref = itemLink or ("item:" .. tostring(itemID))
    local stats = {
        market = nil,
        seen = 0,
        minBuyout = nil,
        minPrice = nil,
        maxPrice = nil,
        avgPrice = nil,
        avgBuyout = nil,
        purchasedAvg = nil,
        simpleAvg = nil,
        histSamples = 0,
        trendPct = nil,
    }

    if AucAdvanced and AucAdvanced.API then
        if AucAdvanced.API.GetMarketValue then
            local ok, mv, seen = pcall(AucAdvanced.API.GetMarketValue, ref)
            if ok and mv and mv > 0 then
                stats.market = math.floor(mv)
                stats.seen = tonumber(seen) or 0
            end
        end
        if AucAdvanced.API.GetAlgorithmValue then
            local okS, sVal = pcall(AucAdvanced.API.GetAlgorithmValue, "Simple", ref)
            if okS and sVal and sVal > 0 then stats.simpleAvg = math.floor(sVal) end

            local okP, pVal = pcall(AucAdvanced.API.GetAlgorithmValue, "Purchased", ref)
            if okP and pVal and pVal > 0 then stats.purchasedAvg = math.floor(pVal) end
        end
    end

    if AucAdvanced and AucAdvanced.Modules and AucAdvanced.Modules.Util
       and AucAdvanced.Modules.Util.SimpleAuction and AucAdvanced.Modules.Util.SimpleAuction.Private
       and AucAdvanced.Modules.Util.SimpleAuction.Private.GetItems then
        local ok, _, _, _, _, _, minBo = pcall(AucAdvanced.Modules.Util.SimpleAuction.Private.GetItems, ref)
        if ok and minBo and minBo > 0 then
            stats.minBuyout = math.floor(minBo)
        end
    end

    local simpleArr = QueryStatArray("Simple", ref)
    if simpleArr then
        local sMin = simpleArr.min or simpleArr.minBuyout
        local sMax = simpleArr.max
        local sAvg = simpleArr.mean or simpleArr.avg7 or simpleArr.avg14 or simpleArr.avg3 or simpleArr.price
        if sMin and sMin > 0 then stats.minPrice = math.floor(sMin) end
        if sMax and sMax > 0 then stats.maxPrice = math.floor(sMax) end
        if sAvg and sAvg > 0 then stats.simpleAvg = stats.simpleAvg or math.floor(sAvg) end
        if simpleArr.avgBuyout and simpleArr.avgBuyout > 0 then
            stats.avgBuyout = math.floor(simpleArr.avgBuyout)
        end
    end

    local stdArr = QueryStatArray("StdDev", ref)
    if stdArr then
        local mean = stdArr.mean or stdArr.price
        local sd = stdArr.stddev
        if mean and mean > 0 then
            stats.avgPrice = stats.avgPrice or math.floor(mean)
            if sd and sd > 0 then
                stats.minPrice = stats.minPrice or math.max(1, math.floor(mean - sd))
                stats.maxPrice = stats.maxPrice or math.floor(mean + sd)
            end
        end
    end

    local histArr = QueryStatArray("Histogram", ref)
    if histArr then
        if histArr.min and histArr.min > 0 then
            stats.minPrice = stats.minPrice and math.min(stats.minPrice, math.floor(histArr.min)) or math.floor(histArr.min)
        end
        if histArr.max and histArr.max > 0 then
            stats.maxPrice = stats.maxPrice and math.max(stats.maxPrice, math.floor(histArr.max)) or math.floor(histArr.max)
        end
        if not stats.avgPrice and histArr.price and histArr.price > 0 then
            stats.avgPrice = math.floor(histArr.price)
        end
    end

    if not stats.market then
        stats.market = GetAuctionPrice(itemID, itemLink) or VENDOR_BUY_PRICES[itemID]
    end

    if allowRecord and (stats.market or stats.minBuyout) then
        RecordPriceSnapshot(itemID, stats.market, stats.minBuyout)
    end

    local rfBucket = JimJimDB and JimJimDB.priceHistory and JimJimDB.priceHistory[ns:GetRealmFactionKey()]
    local hist = (rfBucket and rfBucket[itemID]) or (JimJimDB and JimJimDB.priceHistory and JimJimDB.priceHistory[itemID])
    if hist and #hist > 0 then
        local mSum, mCnt, bSum, bCnt = 0, 0, 0, 0
        for _, pt in ipairs(hist) do
            if pt.m and pt.m > 0 then
                mSum = mSum + pt.m
                mCnt = mCnt + 1
                stats.minPrice = stats.minPrice and math.min(stats.minPrice, pt.m) or pt.m
                stats.maxPrice = stats.maxPrice and math.max(stats.maxPrice, pt.m) or pt.m
            end
            if pt.b and pt.b > 0 then
                bSum = bSum + pt.b
                bCnt = bCnt + 1
                stats.minPrice = stats.minPrice and math.min(stats.minPrice, pt.b) or pt.b
                stats.maxPrice = stats.maxPrice and math.max(stats.maxPrice, pt.b) or pt.b
            end
        end
        stats.histSamples = mCnt
        if mCnt > 0 and not stats.avgPrice then
            stats.avgPrice = math.floor(mSum / mCnt)
        end
        if bCnt > 0 and not stats.avgBuyout then
            stats.avgBuyout = math.floor(bSum / bCnt)
        end
    end

    stats.avgPrice = stats.avgPrice or stats.simpleAvg or stats.market
    stats.avgBuyout = stats.avgBuyout or stats.minBuyout or stats.purchasedAvg or stats.simpleAvg or stats.market
    stats.minPrice = stats.minPrice or stats.minBuyout or stats.market
    stats.maxPrice = stats.maxPrice or stats.market

    local current = stats.minBuyout or stats.market
    local baseline = stats.simpleAvg or stats.avgPrice
    if current and baseline and baseline > 0 and current ~= baseline then
        stats.trendPct = math.floor(((current - baseline) / baseline) * 100 + 0.5)
    elseif stats.market and stats.purchasedAvg and stats.purchasedAvg > 0 then
        stats.trendPct = math.floor(((stats.market - stats.purchasedAvg) / stats.purchasedAvg) * 100 + 0.5)
    end

    return stats
end

local function FormatTrendTag(pct)
    if not pct then return "|cff777777--|r" end
    if pct >= 3 then
        return string.format("|cff44dd66+%d%%|r", pct)
    elseif pct <= -3 then
        return string.format("|cffff5555%d%%|r", pct)
    end
    return "|cffaaaaaa~0%|r"
end

local function AddTrendTooltipLines(tooltip, stats)
    if not stats or (not stats.market and not stats.avgPrice) then return end
    tooltip:AddLine(" ")
    tooltip:AddLine("AH Price Trends:", 0.90, 0.75, 0.32)
    if stats.minPrice or stats.maxPrice then
        tooltip:AddLine(string.format("  Min: %s   Max: %s",
            stats.minPrice and ns:FormatMoney(stats.minPrice) or "--",
            stats.maxPrice and ns:FormatMoney(stats.maxPrice) or "--"), 0.9, 0.9, 0.9)
    end
    if stats.avgPrice or stats.avgBuyout then
        tooltip:AddLine(string.format("  Avg: %s   Avg Buyout: %s",
            stats.avgPrice and ns:FormatMoney(stats.avgPrice) or "--",
            stats.avgBuyout and ns:FormatMoney(stats.avgBuyout) or "--"), 0.9, 0.9, 0.9)
    end
    if stats.purchasedAvg then
        tooltip:AddLine("  Purchased Avg: " .. ns:FormatMoney(stats.purchasedAvg), 0.85, 0.85, 0.85)
    end
    if stats.trendPct then
        tooltip:AddLine("  Trend vs Avg: " .. FormatTrendTag(stats.trendPct), 0.9, 0.9, 0.9)
    end
end

local function GetItemDetails(itemID)
    if not itemID then return nil end
    local name, link, quality, itemLevel, _, itemType, itemSubType, _, equipLoc, texture, sellPrice, classID = ns:SafeGetItemInfo(itemID)
    if not name then ns:RequestItemData(itemID) end
    return {
        name = name,
        link = link,
        quality = quality,
        itemLevel = itemLevel or 0,
        itemType = itemType,
        itemSubType = itemSubType,
        subType = itemSubType,
        equipLoc = equipLoc,
        texture = texture or ns:SafeGetItemIcon(itemID),
        sellPrice = sellPrice or 0,
        classID = classID,
    }
end

local function GetBagItemCount(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID, false) or 0 end
    return 0
end

local function HasAccountEnchanter()
    local myProfs = ns:GetMyProfessions()
    if myProfs["Enchanting"] then
        return true, UnitName("player"), true
    end
    local myRealm = GetRealmName() or ""
    local myFaction = UnitFactionGroup("player")
    for _, alt in pairs((JimJimDB and JimJimDB.alts) or {}) do
        local sameRealm = (not alt.realm or alt.realm == myRealm)
        local sameFaction = (not alt.faction or not myFaction or alt.faction == myFaction)
        if sameRealm and sameFaction then
            for _, p in ipairs(alt.professions or {}) do
                if p.name and string.lower(p.name) == "enchanting" then
                    return true, alt.name, false
                end
            end
        end
    end
    return false, nil, false
end

local function EstimateDisenchantValue(itemID, itemLink, det)
    if not det or not det.quality or det.quality < 2 or det.quality > 4 then return nil end
    if det.classID ~= 2 and det.classID ~= 4 then return nil end
    -- Exclude non-disenchantable equip types (shirts, tabards, fishing poles)
    if det.equipLoc == "INVTYPE_BODY" or det.equipLoc == "INVTYPE_TABARD" then return nil end
    if det.subType and string.lower(det.subType):find("fishing", 1, true) then return nil end

    if Enchantrix and Enchantrix.Storage and Enchantrix.Storage.GetItemDisenchantTotals then
        local ok, hsp, med, mkt = pcall(Enchantrix.Storage.GetItemDisenchantTotals, itemLink or itemID)
        local val = (ok and mkt and mkt > 0) and mkt or (ok and med and med > 0 and med) or (ok and hsp and hsp > 0 and hsp)
        if val and val > 0 then
            return math.floor(val)
        end
    end

    local ilvl = det.itemLevel or 1
    local isWeapon = (det.classID == 2)
    if det.quality == 2 then
        -- Classic Green Armor (75% Dust / 20% Essence) vs Weapons (20% Dust / 75% Essence)
        local dustID, dustQty, essID, essQty = 10940, 2.0, 10938, 1.5
        if ilvl <= 15 then     dustID, dustQty, essID, essQty = 10940, 1.5, 10938, 1.5
        elseif ilvl <= 20 then dustID, dustQty, essID, essQty = 10940, 2.5, 10939, 1.5
        elseif ilvl <= 25 then dustID, dustQty, essID, essQty = 11083, 1.5, 10998, 1.5
        elseif ilvl <= 30 then dustID, dustQty, essID, essQty = 11083, 2.5, 11082, 1.5
        elseif ilvl <= 35 then dustID, dustQty, essID, essQty = 11137, 1.5, 11134, 1.5
        elseif ilvl <= 40 then dustID, dustQty, essID, essQty = 11137, 2.5, 11135, 1.5
        elseif ilvl <= 45 then dustID, dustQty, essID, essQty = 11176, 1.5, 11174, 1.5
        elseif ilvl <= 50 then dustID, dustQty, essID, essQty = 11176, 2.5, 11175, 1.5
        elseif ilvl <= 55 then dustID, dustQty, essID, essQty = 16204, 1.5, 16202, 1.5
        else                   dustID, dustQty, essID, essQty = 16204, 2.5, 16203, 1.5
        end
        local dPrice = GetAuctionPrice(dustID) or 0
        local ePrice = GetAuctionPrice(essID) or 0
        local expected = isWeapon and ((dPrice * dustQty * 0.22) + (ePrice * essQty * 0.75))
                                   or ((dPrice * dustQty * 0.75) + (ePrice * essQty * 0.22))
        if expected > 0 then return math.floor(expected) end
    elseif det.quality == 3 then
        local shardID = 10978
        if ilvl <= 25 then     shardID = 10978 -- Small Glimmering
        elseif ilvl <= 30 then shardID = 11084 -- Large Glimmering
        elseif ilvl <= 35 then shardID = 11138 -- Small Glowing
        elseif ilvl <= 40 then shardID = 11139 -- Large Glowing
        elseif ilvl <= 45 then shardID = 11177 -- Small Radiant
        elseif ilvl <= 50 then shardID = 11178 -- Large Radiant
        elseif ilvl <= 55 then shardID = 14343 -- Small Brilliant
        else                   shardID = 14344 -- Large Brilliant
        end
        local p = GetAuctionPrice(shardID)
        if p and p > 0 then return math.floor(p) end
    elseif det.quality == 4 then
        local matID = (ilvl <= 50) and 14343 or (ilvl <= 55 and 14344 or 20725)
        local p = GetAuctionPrice(matID)
        if p and p > 0 then return math.floor(p * (matID == 20725 and 1.25 or 2.0)) end
    end
    return nil
end

local lastProfScanTime = {}
local scanPending = false
local cachedNeededMap = nil

local function ScanOpenProfession()
    if not C_TradeSkillUI then return end
    if C_TradeSkillUI.IsTradeSkillLinked and C_TradeSkillUI.IsTradeSkillLinked() then return end
    if C_TradeSkillUI.IsTradeSkillGuild and C_TradeSkillUI.IsTradeSkillGuild() then return end
    if C_TradeSkillUI.IsNPCCrafting and C_TradeSkillUI.IsNPCCrafting() then return end

    local profName
    if C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        profName = info and info.professionName
    end
    if (not profName or profName == "") and C_TradeSkillUI.GetTradeSkillLine then
        local _, name = C_TradeSkillUI.GetTradeSkillLine()
        profName = name
    end
    if not profName or profName == "" or profName == "UNKNOWN" then return end

    -- Throttle: don't re-scan the same profession more than once every 15 seconds
    local now = GetTime()
    if lastProfScanTime[profName] and (now - lastProfScanTime[profName]) < 15 then
        return
    end

    -- Prefer ALL recipe IDs so an active search box or "Have Materials" filter never wipes known recipes
    local recipeIDs = (C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetAllRecipeIDs())
                   or (C_TradeSkillUI.GetFilteredRecipeIDs and C_TradeSkillUI.GetFilteredRecipeIDs())
    if not recipeIDs or #recipeIDs == 0 then return end
    lastProfScanTime[profName] = now

    JimJimCharDB.knownRecipes = JimJimCharDB.knownRecipes or {}
    local profRecipes = {}

    for _, recipeID in ipairs(recipeIDs) do
        local rInfo = C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipeID)
        if rInfo and rInfo.learned then
            local schem = C_TradeSkillUI.GetRecipeSchematic and C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
            if schem then
                local reagents = {}
                if schem.reagentSlotSchematics then
                    for _, slot in ipairs(schem.reagentSlotSchematics) do
                        local matID = slot.reagents and slot.reagents[1] and slot.reagents[1].itemID
                        local qty = slot.quantityRequired or 1
                        if matID and qty > 0 then
                            table.insert(reagents, { itemID = matID, qty = qty })
                        end
                    end
                end
                if #reagents > 0 then
                    local isTriv = (rInfo.difficulty == "trivial")
                        or (Enum and Enum.TradeskillRelativeDifficulty and rInfo.relativeDifficulty == Enum.TradeskillRelativeDifficulty.Trivial)
                        or (rInfo.relativeDifficulty == 3)
                    table.insert(profRecipes, {
                        recipeID = recipeID,
                        learned = true,
                        isTrivial = isTriv and true or false,
                        name = rInfo.name or ("Recipe #" .. recipeID),
                        outputItemID = schem.outputItemID, -- may be nil for Enchanting gear enchants; preserved for Codex & Guild search
                        outputQty = math.max(1, schem.quantityMin or schem.quantityMax or 1),
                        reagents = reagents,
                    })
                end
            end
        end
    end

    if #profRecipes > 0 then
        JimJimCharDB.knownRecipes[profName] = profRecipes
        cachedNeededMap = nil
    end
end

local function GetCombinedRecipeDatabase()
    local combined = {}
    local cache = (JimJimCharDB and JimJimCharDB.knownRecipes) or {}

    for profName, list in pairs(cache) do
        combined[profName] = {}
        for _, r in ipairs(list) do
            table.insert(combined[profName], r)
        end
    end

    for profName, cList in pairs(CURATED_CRAFTS) do
        combined[profName] = combined[profName] or {}
        local seenNames = {}
        for _, r in ipairs(combined[profName]) do
            seenNames[string.lower(r.name or "")] = true
        end
        for _, cr in ipairs(cList) do
            if not seenNames[string.lower(cr.name)] then
                table.insert(combined[profName], cr)
            end
        end
    end

    return combined
end

local function GetNeededReagentMap()
    if cachedNeededMap then return cachedNeededMap end
    local map = {}
    -- 1. Active Shopping List items
    if JimJimCharDB and JimJimCharDB.trackedItems then
        for _, t in ipairs(JimJimCharDB.trackedItems) do
            if t.itemID then
                map[t.itemID] = string.format("Shopping List (%s, target %d)", t.source or t.reason or "Tracked", t.target or 1)
            end
        end
    end
    -- 2. Favorited Recipes (always honored even if gray/low-level, e.g. Reagent Bot!)
    if ns.GetFavoriteRecipes then
        for _, fav in ipairs(ns:GetFavoriteRecipes()) do
            for _, m in ipairs(fav.mats or {}) do
                local mid = m.id or m.itemID
                if mid and not map[mid] then
                    map[mid] = string.format("Favorite: %s (%s)", fav.name or "Recipe", fav.prof or "Craft")
                end
            end
        end
    end
    -- 3. Next step 1-300 Profession Guide materials (current/upcoming skill tier only)
    if ns.GetNextStepSuggestions then
        for _, s in ipairs(ns:GetNextStepSuggestions()) do
            for _, m in ipairs(s.mats or {}) do
                if not map[m.id] then
                    map[m.id] = string.format("%s leveling guide (%dx needed)", s.profName, m.qty or 1)
                end
            end
        end
    end
    -- 4. Cached learned recipes — SKIP trivial/gray outleveled recipes (unless favorited above!)
    local cache = JimJimCharDB and JimJimCharDB.knownRecipes
    if cache then
        for profName, list in pairs(cache) do
            for _, rec in ipairs(list) do
                if rec.learned ~= false then
                    local isTriv = rec.isTrivial
                    if isTriv == nil and rec.recipeID and C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo then
                        local ok, rInfo = pcall(C_TradeSkillUI.GetRecipeInfo, rec.recipeID)
                        if ok and rInfo then
                            isTriv = (rInfo.difficulty == "trivial")
                                or (Enum and Enum.TradeskillRelativeDifficulty and rInfo.relativeDifficulty == Enum.TradeskillRelativeDifficulty.Trivial)
                                or (rInfo.relativeDifficulty == 3)
                        end
                    end
                    local isFav = ns.IsFavoriteRecipe and ns:IsFavoriteRecipe(profName, rec.name)
                    if (not isTriv) or isFav then
                        for _, mat in ipairs(rec.reagents or {}) do
                            if not map[mat.itemID] then
                                map[mat.itemID] = profName .. " (" .. (rec.name or "Recipe") .. ")"
                            end
                        end
                    end
                end
            end
        end
    end
    cachedNeededMap = map
    return map
end

local function EvaluateItem(itemID, itemLink, isBound, neededMap)
    local det = GetItemDetails(itemID)
    if not det then return nil end

    local vendor = det.sellPrice or 0
    local ah = (not isBound) and GetAuctionPrice(itemID, itemLink or det.link) or nil
    local ahNet = ah and math.floor(ah * 0.95) or nil

    local hasEnch, enchName, enchIsSelf = HasAccountEnchanter()
    local canDE = hasEnch and (not isBound or enchIsSelf)
    local deVal = EstimateDisenchantValue(itemID, itemLink or det.link, det)
    local deNet = deVal and math.floor(deVal * 0.95) or nil

    if det.quality == 0 then
        return { advice = "VENDOR", color = "|cffffcc33", reason = "Gray junk item — sell to any vendor.", vendor = vendor, de = nil, ah = ah, details = det }
    end

    if neededMap and neededMap[itemID] then
        return { advice = "KEEP", color = "|cff4488ff", reason = "Used in " .. neededMap[itemID], vendor = vendor, de = deVal, ah = ah, details = det }
    end

    if canDE and deNet and deNet > vendor and (not ahNet or deNet > ahNet) then
        return {
            advice = "DISENCHANT",
            color = "|cffff66ff",
            reason = string.format("DE (~%s) beats vendor/AH (Enchanter: %s)", ns:FormatMoney(deNet), enchName or "You"),
            vendor = vendor, de = deVal, ah = ah, details = det,
        }
    end

    if not isBound and ahNet and ahNet > vendor then
        return {
            advice = "AUCTION",
            color = "|cff44dd66",
            reason = string.format("AH nets %s (+%s over vendor)", ns:FormatMoney(ahNet), ns:FormatMoney(ahNet - vendor)),
            vendor = vendor, de = deVal, ah = ah, details = det,
        }
    end

    return {
        advice = "VENDOR",
        color = "|cffffcc33",
        reason = isBound and "Soulbound — sell to vendor." or (ah and "Vendor pays more than AH after 5% cut." or "No AH scan data yet — vendor or scan AH."),
        vendor = vendor, de = deVal, ah = ah, details = det,
    }
end

-- =========================
-- RECIPE DETAIL OVERLAY (WITH PRICE TRENDS)
-- =========================
local function ShowRecipeDetail(entry)
    if not detailPanel then
        local p = CreateFrame("Frame", nil, goldFrame, BackdropTemplateMixin and "BackdropTemplate")
        p:SetSize(380, 440)
        p:SetPoint("TOPRIGHT", -14, -48)
        p:SetFrameLevel(goldFrame:GetFrameLevel() + 15)
        ns.UI:ApplyBackdrop(p, { 0.09, 0.08, 0.06, 0.98 }, ns.UI.COLORS.gold, 12)
        p:Hide()

        p.close = CreateFrame("Button", nil, p, "UIPanelCloseButton")
        p.close:SetPoint("TOPRIGHT", -2, -2)
        p.close:SetScript("OnClick", function() p:Hide() end)

        p.icon = p:CreateTexture(nil, "ARTWORK"); p.icon:SetSize(28, 28); p.icon:SetPoint("TOPLEFT", 14, -14); p.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        p.title = p:CreateFontString(nil, "ARTWORK", "GameFontNormal"); p.title:SetPoint("LEFT", p.icon, "RIGHT", 10, 4); p.title:SetWidth(280); p.title:SetJustifyH("LEFT")
        p.sub = p:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); p.sub:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -2)
        p.stats = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); p.stats:SetPoint("TOPLEFT", p.icon, "BOTTOMLEFT", 0, -10); p.stats:SetWidth(352); p.stats:SetJustifyH("LEFT")

        p.trendBox = CreateFrame("Frame", nil, p, BackdropTemplateMixin and "BackdropTemplate")
        p.trendBox:SetPoint("TOPLEFT", p.stats, "BOTTOMLEFT", 0, -8)
        p.trendBox:SetSize(352, 68)
        ns.UI:ApplyBackdrop(p.trendBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        p.trendText = p.trendBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        p.trendText:SetPoint("TOPLEFT", 10, -8)
        p.trendText:SetWidth(332)
        p.trendText:SetJustifyH("LEFT")

        p.matHeader = p:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); p.matHeader:SetPoint("TOPLEFT", p.trendBox, "BOTTOMLEFT", 0, -10); p.matHeader:SetText("MATERIALS NEEDED")

        p.matLines = {}
        for i = 1, 8 do
            local line = CreateFrame("Frame", nil, p)
            line:SetSize(352, 19)
            line:SetPoint("TOPLEFT", p.matHeader, "BOTTOMLEFT", 0, -6 - (i - 1) * 20)
            line.icon = line:CreateTexture(nil, "ARTWORK"); line.icon:SetSize(15, 15); line.icon:SetPoint("LEFT", 0, 0)
            line.name = line:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); line.name:SetPoint("LEFT", line.icon, "RIGHT", 6, 0)
            line.qty = line:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); line.qty:SetPoint("RIGHT", 0, 0)
            line:Hide()
            p.matLines[i] = line
        end

        p.countLabel = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); p.countLabel:SetPoint("BOTTOMLEFT", 14, 46); p.countLabel:SetText("Crafts:")
        p.minus = CreateFrame("Button", nil, p, BackdropTemplateMixin and "BackdropTemplate"); p.minus:SetSize(22, 22); p.minus:SetPoint("LEFT", p.countLabel, "RIGHT", 8, 0)
        ns.UI:ApplyBackdrop(p.minus, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local mt = p.minus:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); mt:SetPoint("CENTER"); mt:SetText("-")
        p.qtyText = p:CreateFontString(nil, "ARTWORK", "GameFontNormal"); p.qtyText:SetPoint("LEFT", p.minus, "RIGHT", 10, 0)
        p.plus = CreateFrame("Button", nil, p, BackdropTemplateMixin and "BackdropTemplate"); p.plus:SetSize(22, 22); p.plus:SetPoint("LEFT", p.qtyText, "RIGHT", 10, 0)
        ns.UI:ApplyBackdrop(p.plus, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local pt = p.plus:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); pt:SetPoint("CENTER"); pt:SetText("+")

        p.trackBtn = CreateFrame("Button", nil, p, BackdropTemplateMixin and "BackdropTemplate")
        p.trackBtn:SetSize(165, 24); p.trackBtn:SetPoint("BOTTOMLEFT", 14, 14)
        ns.UI:ApplyBackdrop(p.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
        local tt = p.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); tt:SetPoint("CENTER"); tt:SetText("Shopping List")

        p.openProfBtn = CreateFrame("Button", nil, p, BackdropTemplateMixin and "BackdropTemplate")
        p.openProfBtn:SetSize(175, 24); p.openProfBtn:SetPoint("BOTTOMRIGHT", -14, 14)
        ns.UI:ApplyBackdrop(p.openProfBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        local opt = p.openProfBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); opt:SetPoint("CENTER"); opt:SetText("Open in profession")

        p.favBtn = CreateFrame("Button", nil, p, BackdropTemplateMixin and "BackdropTemplate")
        p.favBtn:SetSize(112, 22); p.favBtn:SetPoint("BOTTOMRIGHT", -14, 44)
        ns.UI:ApplyBackdrop(p.favBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        p.favBtn.txt = p.favBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); p.favBtn.txt:SetPoint("CENTER"); p.favBtn.txt:SetText("* Favorite")

        detailPanel = p
    end

    local p = detailPanel
    p._entry = entry
    p._craftCount = 1

    local function UpdateDetail()
        local mult = p._craftCount
        local rec = entry.recipe
        p.icon:SetTexture(entry.icon)
        p.title:SetText(rec.name)
        p.sub:SetText(entry.profName .. (rec.learned == false and " |cffaaaaaa(Curated / Unlearned)|r" or " |cff44dd66(Learned)|r") .. (rec.outputQty > 1 and (" (makes " .. rec.outputQty .. ")") or ""))

        local costStr = entry.cost and ns:FormatMoney(entry.cost * mult) or "|cff888888--|r"
        local sellStr = entry.sell and ns:FormatMoney(entry.sell * mult) or "|cff888888--|r"
        local profStr = entry.profit and ((entry.profit >= 0 and "|cff44dd66+" or "|cffff5555") .. ns:FormatMoney(entry.profit * mult) .. "|r") or "|cff888888--|r"
        p.stats:SetText(string.format("Craft Cost: %s   •   AH Sell: %s\nNet Profit (after 5%% cut): %s", costStr, sellStr, profStr))

        local ts = entry.trendStats or GetItemTrendStats(rec.outputItemID, entry.link, false)
        local minStr = ts.minPrice and ns:FormatMoney(ts.minPrice) or "--"
        local maxStr = ts.maxPrice and ns:FormatMoney(ts.maxPrice) or "--"
        local avgStr = ts.avgPrice and ns:FormatMoney(ts.avgPrice) or "--"
        local boStr  = ts.avgBuyout and ns:FormatMoney(ts.avgBuyout) or "--"
        local purStr = ts.purchasedAvg and ns:FormatMoney(ts.purchasedAvg) or "--"
        p.trendText:SetText(string.format(
            "|cffe6c052PRICE TRENDS (Per Unit)|r   %s\nMin: %s   •   Max: %s\nAvg: %s   •   Avg Buyout: %s\nPurchased Avg: %s   •   Seen: %d",
            FormatTrendTag(ts.trendPct), minStr, maxStr, avgStr, boStr, purStr, ts.seen or 0
        ))

        for _, line in ipairs(p.matLines) do line:Hide() end
        for i, mat in ipairs(rec.reagents) do
            if i <= #p.matLines then
                local line = p.matLines[i]
                local det = GetItemDetails(mat.itemID)
                local have = GetBagItemCount(mat.itemID)
                local need = mat.qty * mult
                local matStats = GetItemTrendStats(mat.itemID, det and det.link, false)
                local matPrice = GetReagentCost(mat.itemID, det and det.link) or matStats.market
                line.icon:SetTexture(det and det.texture or 134400)
                line.name:SetText((det and det.name or ("Item #" .. mat.itemID)) .. (matPrice and (" |cff888888(" .. ns:FormatMoney(matPrice) .. ")|r") or ""))
                line.qty:SetText(string.format("%s%d / %d|r", have >= need and "|cff44dd66" or "|cffffffff", have, need))
                line:EnableMouse(true)
                line:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    if det and det.link then GameTooltip:SetHyperlink(det.link) else GameTooltip:SetItemByID(mat.itemID) end
                    AddTrendTooltipLines(GameTooltip, matStats)
                    GameTooltip:Show()
                end)
                line:SetScript("OnLeave", function() GameTooltip:Hide() end)
                line:Show()
            end
        end
        p.qtyText:SetText(tostring(mult))
        if p.favBtn then
            local isFav = ns.IsFavoriteRecipe and ns:IsFavoriteRecipe(entry.profName, rec.name) or false
            if isFav then
                ns.UI:SetBackdropColors(p.favBtn, { 0.28, 0.21, 0.08, 0.95 }, ns.UI.COLORS.gold)
                p.favBtn.txt:SetText("|cffffd700* Favorited|r")
            else
                ns.UI:SetBackdropColors(p.favBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                p.favBtn.txt:SetText("* Favorite")
            end
        end
    end

    p.minus:SetScript("OnClick", function() p._craftCount = math.max(1, p._craftCount - 1); UpdateDetail() end)
    p.plus:SetScript("OnClick", function() p._craftCount = p._craftCount + 1; UpdateDetail() end)
    if p.favBtn then
        p.favBtn:SetScript("OnClick", function()
            if ns.ToggleFavoriteRecipe then
                local mats = {}
                for _, mat in ipairs(entry.recipe.reagents or {}) do
                    local det = GetItemDetails(mat.itemID)
                    table.insert(mats, { id = mat.itemID, name = (det and det.name) or ("Item #" .. tostring(mat.itemID)), qty = mat.qty or 1 })
                end
                ns:ToggleFavoriteRecipe({
                    name = entry.recipe.name, prof = entry.profName,
                    mats = mats, recipeID = entry.recipe.recipeID, icon = entry.icon,
                })
                UpdateDetail()
            end
        end)
    end
    p.trackBtn:SetScript("OnClick", function()
        local batch = {}
        for _, mat in ipairs(entry.recipe.reagents or {}) do
            table.insert(batch, { itemID = mat.itemID, qty = (mat.qty or 1) * p._craftCount })
        end
        if ns.TrackItemsBatch then
            ns:TrackItemsBatch(batch, entry.recipe.name)
        elseif ns.TrackItem then
            for _, m in ipairs(batch) do ns:TrackItem(m.itemID, m.qty, entry.recipe.name) end
        else
            ns:Print("Shopping List module is disabled.")
        end
    end)
    p.openProfBtn:SetShown(entry.recipe.learned ~= false)
    p.openProfBtn._profName = entry.profName
    p.openProfBtn._recipeID = entry.recipe.recipeID
    if ns.BindProfessionOpenOverlay then ns:BindProfessionOpenOverlay(p.openProfBtn) end
    p.openProfBtn:SetScript("OnClick", function()
        if ns.OpenProfessionWindow then
            ns:OpenProfessionWindow(entry.profName, entry.recipe.recipeID)
        elseif C_TradeSkillUI and C_TradeSkillUI.OpenRecipe and entry.recipe.recipeID then
            pcall(C_TradeSkillUI.OpenRecipe, entry.recipe.recipeID)
        end
    end)

    UpdateDetail()
    p:Show()
end

-- =========================
-- REFRESH CRAFTS TAB
-- =========================
local function RefreshCrafts()
    if not craftsView or not craftsView:IsShown() then return end

    craftsView.priceLabel:SetText("Price source: |cffe6c052" .. GetPriceSourceName() .. "|r")

    local combinedDB = GetCombinedRecipeDatabase()
    local profNames = { "ALL" }
    for profName in pairs(combinedDB) do table.insert(profNames, profName) end
    table.sort(profNames, function(a, b) if a == "ALL" then return true elseif b == "ALL" then return false end return a < b end)

    for _, b in ipairs(craftsView.profBtns) do b:Hide() end
    local xOff = 12
    for i, pname in ipairs(profNames) do
        local b = craftsView.profBtns[i]
        if not b then
            b = CreateFrame("Button", nil, craftsView, BackdropTemplateMixin and "BackdropTemplate")
            b:SetHeight(22)
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER")
            craftsView.profBtns[i] = b
        end
        b.txt:SetText(pname == "ALL" and "All" or pname)
        b:SetWidth(math.max(b.txt:GetStringWidth() or 0, 28) + 16)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", xOff, -6)
        xOff = xOff + b:GetWidth() + 5
        if selectedProf == pname then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold); b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft); b.txt:SetTextColor(0.85, 0.85, 0.85)
        end
        b:SetScript("OnClick", function() selectedProf = pname; RefreshCrafts() end)
        b:Show()
    end

    local entries = {}
    local q = string.lower(strtrim(craftSearch or ""))
    for profName, list in pairs(combinedDB) do
        if selectedProf == "ALL" or selectedProf == profName then
            for _, rec in ipairs(list) do
                local recName = rec.name or ""
                if rec.outputItemID and (showUnknown or rec.learned ~= false) and (q == "" or string.lower(recName):find(q, 1, true) or string.lower(profName):find(q, 1, true)) then
                    local outDet = GetItemDetails(rec.outputItemID)
                    local trendStats = GetItemTrendStats(rec.outputItemID, outDet and outDet.link, true)
                    local ahOut = trendStats.market
                    local outQty = math.max(1, tonumber(rec.outputQty) or 1)
                    local sellTotal = ahOut and (ahOut * outQty) or nil

                    local costTotal, allPriced = 0, true
                    for _, mat in ipairs(rec.reagents) do
                        local mDet = GetItemDetails(mat.itemID)
                        local mPrice = GetReagentCost(mat.itemID, mDet and mDet.link)
                        if mPrice then costTotal = costTotal + (mPrice * mat.qty) else allPriced = false end
                    end
                    if not allPriced and costTotal == 0 then costTotal = nil end

                    local profit, margin = nil, nil
                    if sellTotal and costTotal and allPriced then
                        profit = math.floor(sellTotal * 0.95) - costTotal
                        margin = costTotal > 0 and math.floor((profit / costTotal) * 100 + 0.5) or 0
                    end

                    if not onlyProfitable or (profit and profit > 0) then
                        table.insert(entries, {
                            profName = profName,
                            recipe = rec,
                            icon = (outDet and outDet.texture) or 134400,
                            link = outDet and outDet.link,
                            cost = allPriced and costTotal or nil,
                            sell = sellTotal,
                            profit = profit,
                            margin = margin,
                            trendStats = trendStats,
                        })
                    end
                end
            end
        end
    end

    table.sort(entries, function(a, b)
        local pa, pb = a.profit or -99999999, b.profit or -99999999
        if pa ~= pb then return pa > pb end
        return a.recipe.name < b.recipe.name
    end)

    for _, r in ipairs(craftRows) do r:Hide() end
    local y = 0
    for i, entry in ipairs(entries) do
        local row = craftRows[i]
        if not row then
            row = CreateFrame("Button", nil, craftsView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 28)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            craftRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 8, 0); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.name:SetWidth(330); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.cost = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.cost:SetPoint("LEFT", 375, 0); row.cost:SetWidth(100); row.cost:SetJustifyH("RIGHT")
            row.sell = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.sell:SetPoint("LEFT", 485, 0); row.sell:SetWidth(100); row.sell:SetJustifyH("RIGHT")
            row.profit = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.profit:SetPoint("LEFT", 595, 0); row.profit:SetWidth(110); row.profit:SetJustifyH("RIGHT")
            row.margin = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.margin:SetPoint("LEFT", 715, 0); row.margin:SetWidth(50); row.margin:SetJustifyH("RIGHT")
            row.trend = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.trend:SetPoint("RIGHT", -10, 0); row.trend:SetWidth(52); row.trend:SetJustifyH("RIGHT")
            row:SetScript("OnClick", function(self) if self._entry then ShowRecipeDetail(self._entry) end end)
            row:SetScript("OnEnter", function(self)
                local e = self._entry
                if not e then return end
                ns.UI:SetBackdropColors(self, ns.UI.COLORS.hover, ns.UI.COLORS.gold)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if e.link then pcall(GameTooltip.SetHyperlink, GameTooltip, e.link) else GameTooltip:SetText(e.recipe.name or "", 1, 0.85, 0.35) end
                AddTrendTooltipLines(GameTooltip, e.trendStats)
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Click for full price trends & Shopping List tracking", 0.4, 0.9, 0.4)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function(self) ns.UI:SetBackdropColors(self, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft); GameTooltip:Hide() end)
        end

        row._entry = entry
        row.icon:SetTexture(entry.icon)
        local badge = (entry.recipe.learned == false) and ("  |cff888888(" .. entry.profName .. ")|r") or ("  |cff44dd66[" .. entry.profName .. "]|r")
        local outQty = math.max(1, tonumber(entry.recipe.outputQty) or 1)
        row.name:SetText((entry.recipe.name or "") .. (outQty > 1 and (" x" .. outQty) or "") .. badge)
        row.cost:SetText(entry.cost and ns:FormatMoney(entry.cost) or "|cff777777--|r")
        row.sell:SetText(entry.sell and ns:FormatMoney(entry.sell) or "|cff777777--|r")

        if entry.profit then
            local col = entry.profit >= 0 and "|cff44dd66+" or "|cffff5555"
            row.profit:SetText(col .. ns:FormatMoney(entry.profit) .. "|r")
            row.margin:SetText((entry.margin >= 0 and "|cff44dd66+" or "|cffff5555") .. entry.margin .. "%|r")
        else
            row.profit:SetText("|cff777777--|r"); row.margin:SetText("|cff777777--|r")
        end
        row.trend:SetText(FormatTrendTag(entry.trendStats and entry.trendStats.trendPct))

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 30; row:Show()
    end

    craftsView.scrollChild:SetHeight(math.max(y, 1))
    craftsView.emptyLabel:SetShown(#entries == 0)
end

-- =========================
-- REFRESH LOOT ADVISOR TAB
-- =========================
local function RefreshAdvisor()
    if not advisorView or not advisorView:IsShown() then return end
    if advisorView.ttCB then
        advisorView.ttCB:SetChecked(JimJimDB and JimJimDB.lootAdvisorTooltips ~= false)
    end

    local neededMap = GetNeededReagentMap()
    local bagAgg = {}
    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        local maxBags = NUM_BAG_SLOTS or 4
        for bag = 0, maxBags do
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID then
                    local id = info.itemID
                    local bound = info.isBound == true
                    local key = tostring(id) .. (bound and ":B" or ":U")
                    if not bagAgg[key] then
                        bagAgg[key] = { itemID = id, count = 0, link = info.hyperlink, isBound = bound }
                    end
                    bagAgg[key].count = bagAgg[key].count + (info.stackCount or 1)
                end
            end
        end
    end

    local items = {}
    local totalVendor, totalAH = 0, 0
    for _, agg in pairs(bagAgg) do
        local eval = EvaluateItem(agg.itemID, agg.link, agg.isBound, neededMap)
        if eval then
            if advisorFilter == "ALL" or advisorFilter == eval.advice then
                totalVendor = totalVendor + (eval.vendor * agg.count)
                local netUnit = eval.ah and math.floor(eval.ah * 0.95) or eval.vendor
                totalAH = totalAH + (netUnit * agg.count)
                local ts = (not agg.isBound) and GetItemTrendStats(agg.itemID, agg.link, true) or nil
                table.insert(items, { itemID = agg.itemID, count = agg.count, link = agg.link or eval.details.link, eval = eval, trendStats = ts })
            end
        end
    end

    table.sort(items, function(a, b)
        local oa, ob = ADVICE_ORDER[a.eval.advice] or 9, ADVICE_ORDER[b.eval.advice] or 9
        if oa ~= ob then return oa < ob end
        return (a.eval.details.name or "") < (b.eval.details.name or "")
    end)

    advisorView.summary:SetText(string.format("%d bag item stacks  •  Vendor: %s  •  Est. Net AH: %s", #items, ns:FormatMoney(totalVendor), ns:FormatMoney(totalAH)))

    for _, r in ipairs(advisorRows) do r:Hide() end
    local y = 0
    for i, item in ipairs(items) do
        local row = advisorRows[i]
        if not row then
            row = CreateFrame("Button", nil, advisorView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 28)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            advisorRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 8, 0); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.name:SetWidth(330); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.vendor = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.vendor:SetPoint("LEFT", 385, 0); row.vendor:SetWidth(100); row.vendor:SetJustifyH("RIGHT")
            row.de = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.de:SetPoint("LEFT", 500, 0); row.de:SetWidth(100); row.de:SetJustifyH("RIGHT")
            row.ah = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.ah:SetPoint("LEFT", 615, 0); row.ah:SetWidth(100); row.ah:SetJustifyH("RIGHT")
            row.badge = CreateFrame("Frame", nil, row, BackdropTemplateMixin and "BackdropTemplate"); row.badge:SetSize(96, 20); row.badge:SetPoint("RIGHT", -8, 0)
            ns.UI:ApplyBackdrop(row.badge, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            row.badgeTxt = row.badge:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.badgeTxt:SetPoint("CENTER")
            row:SetScript("OnClick", function(self)
                local it = self._item
                if not it then return end
                advisorView.reasonBanner:SetText(string.format("%s%s|r (%s): %s", it.eval.color, it.eval.advice, it.eval.details.name or "", it.eval.reason))
            end)
            row:SetScript("OnEnter", function(self)
                local it = self._item
                if not it then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if it.link then pcall(GameTooltip.SetHyperlink, GameTooltip, it.link) else pcall(GameTooltip.SetItemByID, GameTooltip, it.itemID) end
                AddTrendTooltipLines(GameTooltip, it.trendStats)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end

        local det = item.eval.details
        row._item = item
        row.icon:SetTexture(det.texture or 134400)
        local disp = (det.name or ("Item #" .. item.itemID)) .. (item.count > 1 and (" x" .. item.count) or "")
        if det.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[det.quality] then
            local qc = ITEM_QUALITY_COLORS[det.quality]
            row.name:SetTextColor(qc.r, qc.g, qc.b)
        else
            row.name:SetTextColor(0.95, 0.95, 0.95)
        end
        row.name:SetText(disp)

        row.vendor:SetText(item.eval.vendor > 0 and ns:FormatMoney(item.eval.vendor) or "|cff777777--|r")
        row.de:SetText(item.eval.de and ns:FormatMoney(item.eval.de) or "|cff777777--|r")
        row.ah:SetText(item.eval.ah and ns:FormatMoney(item.eval.ah) or "|cff777777--|r")

        local adv = item.eval.advice
        local bc = BADGE_COLORS[adv] or BADGE_COLORS.VENDOR
        ns.UI:SetBackdropColors(row.badge, bc[1], bc[2])
        row.badgeTxt:SetText(item.eval.color .. adv .. "|r")

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 30; row:Show()
    end
    advisorView.scrollChild:SetHeight(math.max(y, 1))
end

-- =========================
-- BUILD GOLD TAB
-- =========================
local function BuildGoldTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    goldFrame = f

    local subBtns = {}
    local function SelectSubTab(key)
        activeSubTab = key
        if detailPanel then detailPanel:Hide() end
        for k, b in pairs(subBtns) do
            if k == key then ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8); b.txt:SetTextColor(1, 0.85, 0.35)
            else ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8); b.txt:SetTextColor(0.8, 0.8, 0.8) end
        end
        craftsView:SetShown(key == "CRAFTS")
        advisorView:SetShown(key == "ADVISOR")
        if key == "CRAFTS" then RefreshCrafts() else RefreshAdvisor() end
    end

    local craftsTabBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    craftsTabBtn:SetSize(110, 24); craftsTabBtn:SetPoint("TOPLEFT", 14, -12)
    craftsTabBtn.txt = craftsTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); craftsTabBtn.txt:SetPoint("CENTER"); craftsTabBtn.txt:SetText("Crafting Profit")
    craftsTabBtn:SetScript("OnClick", function() SelectSubTab("CRAFTS") end)
    subBtns["CRAFTS"] = craftsTabBtn

    local advisorTabBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    advisorTabBtn:SetSize(110, 24); advisorTabBtn:SetPoint("LEFT", craftsTabBtn, "RIGHT", 6, 0)
    advisorTabBtn.txt = advisorTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); advisorTabBtn.txt:SetPoint("CENTER"); advisorTabBtn.txt:SetText("Loot Advisor")
    advisorTabBtn:SetScript("OnClick", function() SelectSubTab("ADVISOR") end)
    subBtns["ADVISOR"] = advisorTabBtn

    -- CRAFTS VIEW
    craftsView = CreateFrame("Frame", nil, f)
    craftsView:SetPoint("TOPLEFT", 0, -40); craftsView:SetPoint("BOTTOMRIGHT", 0, 0)
    craftsView.profBtns = {}
    craftsView.priceLabel = craftsView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); craftsView.priceLabel:SetPoint("TOPRIGHT", -14, 24)

    local sBox = CreateFrame("EditBox", nil, craftsView, "InputBoxTemplate")
    sBox:SetSize(220, 20); sBox:SetPoint("TOPLEFT", 16, -34); sBox:SetAutoFocus(false)
    local sPH = sBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); sPH:SetPoint("LEFT", 4, 0); sPH:SetText("Filter recipes or professions...")
    sBox:SetScript("OnTextChanged", function(self)
        local txt = self:GetText() or ""
        sPH:SetShown(txt == "")
        craftSearch = txt
        if searchDebounceTimer and searchDebounceTimer.Cancel then searchDebounceTimer:Cancel() end
        if C_Timer and C_Timer.NewTimer then
            searchDebounceTimer = C_Timer.NewTimer(0.15, function() RefreshCrafts() end)
        else
            RefreshCrafts()
        end
    end)
    sBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    sBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local profCB = CreateFrame("CheckButton", nil, craftsView, "UICheckButtonTemplate")
    profCB:SetSize(22, 22); profCB:SetPoint("LEFT", sBox, "RIGHT", 14, 0); profCB:SetChecked(onlyProfitable)
    local profLbl = profCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); profLbl:SetPoint("LEFT", profCB, "RIGHT", 2, 0); profLbl:SetText("Only profitable")
    profCB:SetScript("OnClick", function(self) onlyProfitable = self:GetChecked() and true or false; RefreshCrafts() end)

    local unkCB = CreateFrame("CheckButton", nil, craftsView, "UICheckButtonTemplate")
    unkCB:SetSize(22, 22); unkCB:SetPoint("LEFT", profLbl, "RIGHT", 14, 0); unkCB:SetChecked(showUnknown)
    local unkLbl = unkCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); unkLbl:SetPoint("LEFT", unkCB, "RIGHT", 2, 0); unkLbl:SetText("Show curated & unlearned recipes")
    unkCB:SetScript("OnClick", function(self) showUnknown = self:GetChecked() and true or false; RefreshCrafts() end)

    local hdr = CreateFrame("Frame", nil, craftsView); hdr:SetPoint("TOPLEFT", 14, -62); hdr:SetSize(830, 18)
    local function ColH(txt, x, w, align)
        local t = hdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
    end
    ColH("RECIPE", 8, 330, "LEFT"); ColH("COST", 375, 100, "RIGHT"); ColH("AH SELL", 485, 100, "RIGHT"); ColH("PROFIT", 595, 110, "RIGHT"); ColH("MARGIN", 715, 50, "RIGHT"); ColH("TREND", 768, 52, "RIGHT")

    local cScroll = CreateFrame("ScrollFrame", nil, craftsView, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 12, -82); cScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    craftsView.scrollChild = CreateFrame("Frame", nil, cScroll); craftsView.scrollChild:SetSize(830, 1); cScroll:SetScrollChild(craftsView.scrollChild)
    craftsView.emptyLabel = craftsView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    craftsView.emptyLabel:SetPoint("CENTER", cScroll, "CENTER", 0, 20)
    craftsView.emptyLabel:SetText("No matching recipes found.\nUncheck 'Only profitable' or open a crafting profession window to scan your recipes.")
    craftsView.emptyLabel:SetTextColor(0.7, 0.7, 0.7)

    -- LOOT ADVISOR VIEW
    advisorView = CreateFrame("Frame", nil, f)
    advisorView:SetPoint("TOPLEFT", 0, -40); advisorView:SetPoint("BOTTOMRIGHT", 0, 0); advisorView:Hide()
    advisorView.summary = advisorView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); advisorView.summary:SetPoint("TOPLEFT", 14, -6)

    local ttCB = CreateFrame("CheckButton", nil, advisorView, "UICheckButtonTemplate")
    ttCB:SetSize(22, 22); ttCB:SetPoint("TOPRIGHT", -145, -2); ttCB:SetChecked(JimJimDB.lootAdvisorTooltips ~= false)
    advisorView.ttCB = ttCB
    local ttLbl = ttCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); ttLbl:SetPoint("LEFT", ttCB, "RIGHT", 2, 0); ttLbl:SetText("Advice in item tooltips")
    ttCB:SetScript("OnClick", function(self) JimJimDB.lootAdvisorTooltips = self:GetChecked() and true or false end)

    local advBtns = {}
    local function UpdateAdvFilter()
        for k, b in pairs(advBtns) do
            if k == advisorFilter then ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold); b.txt:SetTextColor(1, 0.85, 0.35)
            else ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft); b.txt:SetTextColor(0.85, 0.85, 0.85) end
        end
    end
    local prevAB
    for _, key in ipairs({ "ALL", "KEEP", "DISENCHANT", "AUCTION", "VENDOR" }) do
        local b = CreateFrame("Button", nil, advisorView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(22)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(key == "ALL" and "All" or key)
        b:SetWidth(math.max(b.txt:GetStringWidth() or 0, 32) + 16)
        if not prevAB then b:SetPoint("TOPLEFT", 14, -30) else b:SetPoint("LEFT", prevAB, "RIGHT", 5, 0) end
        b:SetScript("OnClick", function() advisorFilter = key; UpdateAdvFilter(); RefreshAdvisor() end)
        advBtns[key] = b; prevAB = b
    end
    UpdateAdvFilter()

    advisorView.reasonBanner = advisorView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    advisorView.reasonBanner:SetPoint("LEFT", prevAB, "RIGHT", 12, 0); advisorView.reasonBanner:SetPoint("RIGHT", advisorView, "RIGHT", -14, 0); advisorView.reasonBanner:SetJustifyH("LEFT"); advisorView.reasonBanner:SetWordWrap(false); advisorView.reasonBanner:SetText("Click any item row to see why.")

    local ahdr = CreateFrame("Frame", nil, advisorView); ahdr:SetPoint("TOPLEFT", 14, -60); ahdr:SetSize(830, 18)
    local function AColH(txt, x, w, align)
        local t = ahdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
    end
    AColH("ITEM", 8, 330, "LEFT"); AColH("VENDOR", 385, 100, "RIGHT"); AColH("DISENCHANT", 500, 100, "RIGHT"); AColH("AUCTION", 615, 100, "RIGHT"); AColH("ADVICE", 726, 96, "CENTER")

    local aScroll = CreateFrame("ScrollFrame", nil, advisorView, "UIPanelScrollFrameTemplate")
    aScroll:SetPoint("TOPLEFT", 12, -80); aScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    advisorView.scrollChild = CreateFrame("Frame", nil, aScroll); advisorView.scrollChild:SetSize(830, 1); aScroll:SetScrollChild(advisorView.scrollChild)

    SelectSubTab("CRAFTS")
    f:SetScript("OnShow", function() if activeSubTab == "CRAFTS" then RefreshCrafts() else RefreshAdvisor() end end)
    return f
end

local function IsTooltipItemBound(tooltip, data)
    if data and data.lines then
        for _, line in ipairs(data.lines) do
            local txt = line.leftText
            if txt == ITEM_SOULBOUND or txt == ITEM_BIND_ON_PICKUP then
                return true
            end
        end
    end
    local ttName = tooltip and tooltip.GetName and tooltip:GetName()
    if ttName then
        local num = tooltip.NumLines and tooltip:NumLines() or 0
        for i = 2, math.min(num, 8) do
            local fs = _G[ttName .. "TextLeft" .. i]
            local txt = fs and fs:GetText()
            if txt == ITEM_SOULBOUND or txt == ITEM_BIND_ON_PICKUP then
                return true
            end
        end
    end
    return false
end

local tooltipHooked = false
local function AddLootAdviceToTooltip(tooltip, data)
    if not Gold._enabled then return end
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
    if not JimJimDB or JimJimDB.lootAdvisorTooltips == false then return end

    local link, itemID
    if tooltip.GetItem then local _, l = tooltip:GetItem(); link = l end
    if not link and data and data.guid and C_Item and C_Item.GetItemLinkByGUID then
        link = C_Item.GetItemLinkByGUID(data.guid)
    end
    if link and not (issecretvalue and issecretvalue(link)) then
        itemID = tonumber(link:match("item:(%d+)"))
    elseif data and data.id then
        itemID = tonumber(data.id)
    end
    if not itemID then return end

    local isBound = IsTooltipItemBound(tooltip, data)
    local neededMap = GetNeededReagentMap()
    local eval = EvaluateItem(itemID, link, isBound, neededMap)
    if not eval then return end

    tooltip:AddLine(string.format("|cffd4af37JimJim:|r %s%s|r |cffaaaaaa- %s|r", eval.color, eval.advice, eval.reason))
end

local function EnsureTooltipHook()
    if tooltipHooked then return end
    tooltipHooked = true
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddLootAdviceToTooltip)
    else
        if GameTooltip and GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetItem") then
            GameTooltip:HookScript("OnTooltipSetItem", function(tt) AddLootAdviceToTooltip(tt) end)
        end
        if ItemRefTooltip and ItemRefTooltip.HasScript and ItemRefTooltip:HasScript("OnTooltipSetItem") then
            ItemRefTooltip:HookScript("OnTooltipSetItem", function(tt) AddLootAdviceToTooltip(tt) end)
        end
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:SetScript("OnEvent", function(_, event)
    if not Gold._enabled then return end
    if event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_DATA_SOURCE_CHANGED" then
        if not scanPending then
            scanPending = true
            C_Timer.After(0.6, function()
                scanPending = false
                if not Gold._enabled then return end
                ScanOpenProfession()
                if craftsView and craftsView:IsShown() then RefreshCrafts() end
            end)
        end
    elseif event == "BAG_UPDATE_DELAYED" or event == "SKILL_LINES_CHANGED" then
        cachedNeededMap = nil
        if advisorView and advisorView:IsShown() then RefreshAdvisor() end
    end
end)

function Gold:OnEnable()
    if JimJimDB.lootAdvisorTooltips == nil then JimJimDB.lootAdvisorTooltips = true end
    JimJimDB.priceHistory = JimJimDB.priceHistory or {}
    JimJimCharDB.knownRecipes = JimJimCharDB.knownRecipes or {}
    cachedNeededMap = nil
    local prevFavCb = ns.OnFavoritesChanged
    ns.OnFavoritesChanged = function(...)
        cachedNeededMap = nil
        if advisorView and advisorView:IsShown() then RefreshAdvisor() end
        if prevFavCb then prevFavCb(...) end
    end
    EnsureTooltipHook()
    eventFrame:RegisterEvent("TRADE_SKILL_SHOW")
    eventFrame:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
    eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
    eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
    ns:RegisterTab("Gold", BuildGoldTab, function()
        if activeSubTab == "CRAFTS" then RefreshCrafts() else RefreshAdvisor() end
    end)
end

function Gold:OnDisable()
    eventFrame:UnregisterAllEvents()
    if detailPanel then detailPanel:Hide() end
end