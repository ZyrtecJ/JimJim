local _, ns = ...

local Gold = ns:RegisterModule("Gold", {
    name = "Gold & Loot Advisor",
    description = "Crafting profit calculator, trending AH prices, Disenchant advisor, and tooltips",
})

local activeSubTab = "CRAFTS"
local selectedProf = "ALL"
local onlyProfitable = false
local showUnknown = false
local craftSearch = ""
local advisorFilter = "ALL"

local goldFrame, craftsView, advisorView, detailPanel
local craftRows, advisorRows = {}, {}
local lastSnapshotTime = {}

local function GetPriceSourceName()
    if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then return "Auctioneer"
    elseif Auctionator and Auctionator.API and Auctionator.API.v1 then return "Auctionator"
    elseif TSM_API and TSM_API.GetCustomPriceValue then return "TSM"
    elseif GetAuctionBuyout then return "GetAuctionBuyout"
    end
    return "None (Vendor only)"
end

local function GetAuctionPrice(itemID, itemLink)
    local ref = itemLink or ("item:" .. tostring(itemID))
    if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then
        local ok, mv = pcall(AucAdvanced.API.GetMarketValue, ref)
        if ok and mv and mv > 0 then return math.floor(mv) end
    end
    if AucAdvanced and AucAdvanced.Modules and AucAdvanced.Modules.Util
       and AucAdvanced.Modules.Util.Appraiser and AucAdvanced.Modules.Util.Appraiser.GetPrice then
        local ok, market, bid = pcall(AucAdvanced.Modules.Util.Appraiser.GetPrice, ref)
        local p = (ok and market and market > 0) and market or (ok and bid and bid > 0 and bid)
        if p then return math.floor(p) end
    end
    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "JimJim", itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    if TSM_API and TSM_API.GetCustomPriceValue then
        local ok, p = pcall(TSM_API.GetCustomPriceValue, "DBMarket", "i:" .. tostring(itemID))
        if ok and p and p > 0 then return math.floor(p) end
    end
    if GetAuctionBuyout then
        local ok, p = pcall(GetAuctionBuyout, itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    return nil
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
    local hist = JimJimDB.priceHistory[itemID]
    if not hist then
        hist = {}
        JimJimDB.priceHistory[itemID] = hist
    end

    local last = hist[#hist]
    if last and (now - (last.ts or 0)) < 3600 then return end

    table.insert(hist, { ts = now, m = market, b = minBuyout })
    while #hist > 30 do
        table.remove(hist, 1)
    end
end

-- Gather Min, Max, Avg, Avg Buyout, Purchased Avg, Market, Seen, and Trend %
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

    -- Current lowest AH buyout via SimpleAuction if available
    if AucAdvanced and AucAdvanced.Modules and AucAdvanced.Modules.Util
       and AucAdvanced.Modules.Util.SimpleAuction and AucAdvanced.Modules.Util.SimpleAuction.Private
       and AucAdvanced.Modules.Util.SimpleAuction.Private.GetItems then
        local ok, _, _, _, _, _, minBo = pcall(AucAdvanced.Modules.Util.SimpleAuction.Private.GetItems, ref)
        if ok and minBo and minBo > 0 then
            stats.minBuyout = math.floor(minBo)
        end
    end

    -- Query Auctioneer Stat arrays (Simple / StdDev / Histogram / Purchased)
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
        stats.market = GetAuctionPrice(itemID, itemLink)
    end

    if allowRecord and (stats.market or stats.minBuyout) then
        RecordPriceSnapshot(itemID, stats.market, stats.minBuyout)
    end

    -- Merge JimJim rolling scan history
    local hist = JimJimDB and JimJimDB.priceHistory and JimJimDB.priceHistory[itemID]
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

    -- Compute trend % (current market/buyout vs rolling baseline)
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
    if not itemID or not C_Item or not C_Item.GetItemInfo then return nil end
    local name, link, quality, itemLevel, _, itemType, itemSubType, _, _, texture, sellPrice, classID = C_Item.GetItemInfo(itemID)
    if not name and C_Item.RequestLoadItemDataByID then
        C_Item.RequestLoadItemDataByID(itemID)
    end
    return {
        name = name,
        link = link,
        quality = quality,
        itemLevel = itemLevel or 0,
        itemType = itemType,
        itemSubType = itemSubType,
        texture = texture or (C_Item.GetItemIconByID and C_Item.GetItemIconByID(itemID)),
        sellPrice = sellPrice or 0,
        classID = classID,
    }
end

local function GetBagItemCount(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID, false) or 0 end
    return 0
end

local function HasAccountEnchanter()
    if GetProfessions and GetProfessionInfo then
        for i = 1, 6 do
            local idx = select(i, GetProfessions())
            if idx then
                local pname = GetProfessionInfo(idx)
                if pname and string.lower(pname) == "enchanting" then return true, UnitName("player") end
            end
        end
    end
    for _, alt in pairs((JimJimDB and JimJimDB.alts) or {}) do
        for _, p in ipairs(alt.professions or {}) do
            if p.name and string.lower(p.name) == "enchanting" then return true, alt.name end
        end
    end
    return false, nil
end

local function EstimateDisenchantValue(itemID, itemLink, det)
    if not det or not det.quality or det.quality < 2 or det.quality > 4 then return nil end
    if det.classID ~= 2 and det.classID ~= 4 then return nil end

    if Enchantrix and Enchantrix.Storage and Enchantrix.Storage.GetItemDisenchants then
        local ok, data = pcall(Enchantrix.Storage.GetItemDisenchants, itemLink or itemID)
        if ok and type(data) == "table" and data.totals and data.totals.marketValue and data.totals.marketValue > 0 then
            return math.floor(data.totals.marketValue)
        end
    end

    local ilvl = det.itemLevel or 1
    local matID, mult = 10940, 1.5
    if det.quality == 3 then
        if ilvl >= 51 then matID, mult = 14344, 1.0
        elseif ilvl >= 41 then matID, mult = 11178, 1.0
        elseif ilvl >= 31 then matID, mult = 11139, 1.0
        else matID, mult = 11084, 1.0
        end
    elseif det.quality == 2 then
        if ilvl >= 51 then matID, mult = 16204, 2.0
        elseif ilvl >= 41 then matID, mult = 11176, 2.0
        elseif ilvl >= 31 then matID, mult = 11137, 2.0
        elseif ilvl >= 21 then matID, mult = 11083, 2.0
        end
    elseif det.quality == 4 then
        matID, mult = 20725, 2.0
    end

    local p = GetAuctionPrice(matID)
    if p and p > 0 then return math.floor(p * mult) end
    return nil
end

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

    local recipeIDs = (C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetAllRecipeIDs())
                   or (C_TradeSkillUI.GetFilteredRecipeIDs and C_TradeSkillUI.GetFilteredRecipeIDs())
    if not recipeIDs or #recipeIDs == 0 then return end

    JimJimCharDB.knownRecipes = JimJimCharDB.knownRecipes or {}
    local profRecipes = {}

    for _, recipeID in ipairs(recipeIDs) do
        local rInfo = C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipeID)
        if rInfo then
            local schem = C_TradeSkillUI.GetRecipeSchematic and C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
            if schem and schem.outputItemID then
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
                    table.insert(profRecipes, {
                        recipeID = recipeID,
                        learned = (rInfo.learned == true),
                        name = rInfo.name or ("Recipe #" .. recipeID),
                        outputItemID = schem.outputItemID,
                        outputQty = math.max(1, schem.quantityMax or schem.quantityMin or 1),
                        reagents = reagents,
                    })
                end
            end
        end
    end

    if #profRecipes > 0 then
        JimJimCharDB.knownRecipes[profName] = profRecipes
    end
end

local function GetNeededReagentMap()
    local map = {}
    local cache = JimJimCharDB and JimJimCharDB.knownRecipes
    if not cache then return map end
    for profName, list in pairs(cache) do
        for _, rec in ipairs(list) do
            if rec.learned ~= false then
                for _, mat in ipairs(rec.reagents) do
                    if not map[mat.itemID] then
                        map[mat.itemID] = profName .. " (" .. rec.name .. ")"
                    end
                end
            end
        end
    end
    return map
end

local function EvaluateItem(itemID, itemLink, isBound, neededMap)
    local det = GetItemDetails(itemID)
    if not det then return nil end

    local vendor = det.sellPrice or 0
    local ah = (not isBound) and GetAuctionPrice(itemID, itemLink or det.link) or nil
    local ahNet = ah and math.floor(ah * 0.95) or nil

    local hasEnch, enchName = HasAccountEnchanter()
    local deVal = EstimateDisenchantValue(itemID, itemLink or det.link, det)
    local deNet = deVal and math.floor(deVal * 0.95) or nil

    if det.quality == 0 then
        return { advice = "VENDOR", color = "|cffffcc33", reason = "Gray junk item — sell to any vendor.", vendor = vendor, de = nil, ah = ah, details = det }
    end

    if neededMap and neededMap[itemID] then
        return { advice = "KEEP", color = "|cff4488ff", reason = "Used in " .. neededMap[itemID], vendor = vendor, de = deVal, ah = ah, details = det }
    end

    if hasEnch and deNet and deNet > vendor and (not ahNet or deNet > ahNet) then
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
        p:SetSize(360, 432)
        p:SetPoint("TOPRIGHT", -14, -48)
        p:SetFrameLevel(goldFrame:GetFrameLevel() + 15)
        ns.UI:ApplyBackdrop(p, { 0.09, 0.08, 0.06, 0.98 }, ns.UI.COLORS.gold, 12)
        p:Hide()

        p.close = CreateFrame("Button", nil, p, "UIPanelCloseButton")
        p.close:SetPoint("TOPRIGHT", -2, -2)
        p.close:SetScript("OnClick", function() p:Hide() end)

        p.icon = p:CreateTexture(nil, "ARTWORK"); p.icon:SetSize(28, 28); p.icon:SetPoint("TOPLEFT", 14, -14); p.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        p.title = p:CreateFontString(nil, "ARTWORK", "GameFontNormal"); p.title:SetPoint("LEFT", p.icon, "RIGHT", 10, 4); p.title:SetWidth(260); p.title:SetJustifyH("LEFT")
        p.sub = p:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); p.sub:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -2)
        p.stats = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); p.stats:SetPoint("TOPLEFT", p.icon, "BOTTOMLEFT", 0, -10); p.stats:SetWidth(332); p.stats:SetJustifyH("LEFT")

        -- Trend card inside Detail Panel
        p.trendBox = CreateFrame("Frame", nil, p, BackdropTemplateMixin and "BackdropTemplate")
        p.trendBox:SetPoint("TOPLEFT", p.stats, "BOTTOMLEFT", 0, -8)
        p.trendBox:SetSize(332, 68)
        ns.UI:ApplyBackdrop(p.trendBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        p.trendText = p.trendBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        p.trendText:SetPoint("TOPLEFT", 10, -8)
        p.trendText:SetWidth(312)
        p.trendText:SetJustifyH("LEFT")

        p.matHeader = p:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); p.matHeader:SetPoint("TOPLEFT", p.trendBox, "BOTTOMLEFT", 0, -10); p.matHeader:SetText("MATERIALS NEEDED")

        p.matLines = {}
        for i = 1, 8 do
            local line = CreateFrame("Frame", nil, p)
            line:SetSize(332, 19)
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
        p.trackBtn:SetSize(155, 24); p.trackBtn:SetPoint("BOTTOMLEFT", 14, 14)
        ns.UI:ApplyBackdrop(p.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
        local tt = p.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); tt:SetPoint("CENTER"); tt:SetText("Track materials")

        p.openProfBtn = CreateFrame("Button", nil, p, BackdropTemplateMixin and "BackdropTemplate")
        p.openProfBtn:SetSize(165, 24); p.openProfBtn:SetPoint("BOTTOMRIGHT", -14, 14)
        ns.UI:ApplyBackdrop(p.openProfBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        local opt = p.openProfBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); opt:SetPoint("CENTER"); opt:SetText("Open in profession")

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
        p.sub:SetText(entry.profName .. (rec.learned == false and " |cffff6666(Unlearned)|r" or "") .. (rec.outputQty > 1 and (" (makes " .. rec.outputQty .. ")") or ""))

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
                local matPrice = matStats.market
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
    end

    p.minus:SetScript("OnClick", function() p._craftCount = math.max(1, p._craftCount - 1); UpdateDetail() end)
    p.plus:SetScript("OnClick", function() p._craftCount = p._craftCount + 1; UpdateDetail() end)
    p.trackBtn:SetScript("OnClick", function()
        if not ns.TrackItem then ns:Print("Item Tracker module is disabled."); return end
        for _, mat in ipairs(entry.recipe.reagents) do
            ns:TrackItem(mat.itemID, mat.qty * p._craftCount, entry.recipe.name)
        end
    end)
    p.openProfBtn:SetShown(entry.recipe.learned ~= false)
    p.openProfBtn:SetScript("OnClick", function()
        if C_TradeSkillUI and C_TradeSkillUI.OpenRecipe and entry.recipe.recipeID then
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

    local cache = JimJimCharDB.knownRecipes or {}
    local profNames = { "ALL" }
    for profName in pairs(cache) do table.insert(profNames, profName) end
    table.sort(profNames, function(a, b) if a == "ALL" then return true elseif b == "ALL" then return false end return a < b end)

    for _, b in ipairs(craftsView.profBtns) do b:Hide() end
    local xOff = 12
    for i, pname in ipairs(profNames) do
        local b = craftsView.profBtns[i]
        if not b then
            b = CreateFrame("Button", nil, craftsView, BackdropTemplateMixin and "BackdropTemplate")
            b:SetHeight(22)
            b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER")
            craftsView.profBtns[i] = b
        end
        b.txt:SetText(pname == "ALL" and "All Professions" or pname)
        b:SetWidth((b.txt:GetStringWidth() or 60) + 18)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", xOff, -6)
        xOff = xOff + b:GetWidth() + 6
        if selectedProf == pname then
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8); b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8); b.txt:SetTextColor(0.85, 0.85, 0.85)
        end
        b:SetScript("OnClick", function() selectedProf = pname; RefreshCrafts() end)
        b:Show()
    end

    local entries = {}
    local q = string.lower(strtrim(craftSearch or ""))
    for profName, list in pairs(cache) do
        if selectedProf == "ALL" or selectedProf == profName then
            for _, rec in ipairs(list) do
                if (showUnknown or rec.learned ~= false) and (q == "" or string.lower(rec.name):find(q, 1, true)) then
                    local outDet = GetItemDetails(rec.outputItemID)
                    local trendStats = GetItemTrendStats(rec.outputItemID, outDet and outDet.link, true)
                    local ahOut = trendStats.market
                    local sellTotal = ahOut and (ahOut * rec.outputQty) or nil

                    local costTotal, allPriced = 0, true
                    for _, mat in ipairs(rec.reagents) do
                        local mDet = GetItemDetails(mat.itemID)
                        local mPrice = GetAuctionPrice(mat.itemID, mDet and mDet.link)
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
            row:SetSize(650, 28)
            craftRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 8, 0); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.name:SetWidth(205); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.cost = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.cost:SetPoint("LEFT", 250, 0); row.cost:SetWidth(85); row.cost:SetJustifyH("RIGHT")
            row.sell = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.sell:SetPoint("LEFT", 342, 0); row.sell:SetWidth(85); row.sell:SetJustifyH("RIGHT")
            row.profit = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.profit:SetPoint("LEFT", 435, 0); row.profit:SetWidth(95); row.profit:SetJustifyH("RIGHT")
            row.margin = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.margin:SetPoint("LEFT", 538, 0); row.margin:SetWidth(45); row.margin:SetJustifyH("RIGHT")
            row.trend = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.trend:SetPoint("RIGHT", -8, 0); row.trend:SetWidth(52); row.trend:SetJustifyH("RIGHT")
        end

        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        row.icon:SetTexture(entry.icon)
        local unl = (entry.recipe.learned == false) and " |cff888888[Unlearned]|r" or ""
        row.name:SetText(entry.recipe.name .. (entry.recipe.outputQty > 1 and (" x" .. entry.recipe.outputQty) or "") .. unl)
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

        row:SetScript("OnClick", function() ShowRecipeDetail(entry) end)
        row:SetScript("OnEnter", function(self)
            ns.UI:ApplyBackdrop(self, ns.UI.COLORS.hover, ns.UI.COLORS.gold, 6)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if entry.link then GameTooltip:SetHyperlink(entry.link) else GameTooltip:SetText(entry.recipe.name, 1, 0.85, 0.35) end
            AddTrendTooltipLines(GameTooltip, entry.trendStats)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Click for full price trends & material tracking", 0.4, 0.9, 0.4)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function(self) ns.UI:ApplyBackdrop(self, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6); GameTooltip:Hide() end)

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

    local neededMap = GetNeededReagentMap()
    local bagAgg = {}
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local id = info.itemID
                if not bagAgg[id] then
                    bagAgg[id] = { itemID = id, count = 0, link = info.hyperlink, isBound = info.isBound == true }
                end
                bagAgg[id].count = bagAgg[id].count + (info.stackCount or 1)
                if info.isBound then bagAgg[id].isBound = true end
            end
        end
    end

    local items = {}
    local totalVendor, totalAH = 0, 0
    for _, agg in pairs(bagAgg) do
        local eval = EvaluateItem(agg.itemID, agg.link, agg.isBound, neededMap)
        if eval then
            totalVendor = totalVendor + (eval.vendor * agg.count)
            totalAH = totalAH + ((eval.ah or eval.vendor) * agg.count)
            if advisorFilter == "ALL" or advisorFilter == eval.advice then
                local ts = (not agg.isBound) and GetItemTrendStats(agg.itemID, agg.link, true) or nil
                table.insert(items, { itemID = agg.itemID, count = agg.count, link = agg.link or eval.details.link, eval = eval, trendStats = ts })
            end
        end
    end

    table.sort(items, function(a, b)
        local order = { KEEP = 1, DISENCHANT = 2, AUCTION = 3, VENDOR = 4 }
        local oa, ob = order[a.eval.advice] or 9, order[b.eval.advice] or 9
        if oa ~= ob then return oa < ob end
        return (a.eval.details.name or "") < (b.eval.details.name or "")
    end)

    advisorView.summary:SetText(string.format("%d unique bag items  •  Total Vendor: %s  •  Est. AH: %s", #items, ns:FormatMoney(totalVendor), ns:FormatMoney(totalAH)))

    for _, r in ipairs(advisorRows) do r:Hide() end
    local y = 0
    for i, item in ipairs(items) do
        local row = advisorRows[i]
        if not row then
            row = CreateFrame("Button", nil, advisorView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(650, 28)
            advisorRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 8, 0); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.name:SetWidth(220); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.vendor = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.vendor:SetPoint("LEFT", 265, 0); row.vendor:SetWidth(85); row.vendor:SetJustifyH("RIGHT")
            row.de = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.de:SetPoint("LEFT", 358, 0); row.de:SetWidth(85); row.de:SetJustifyH("RIGHT")
            row.ah = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.ah:SetPoint("LEFT", 452, 0); row.ah:SetWidth(85); row.ah:SetJustifyH("RIGHT")
            row.badge = CreateFrame("Frame", nil, row, BackdropTemplateMixin and "BackdropTemplate"); row.badge:SetSize(92, 20); row.badge:SetPoint("RIGHT", -8, 0)
            row.badgeTxt = row.badge:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.badgeTxt:SetPoint("CENTER")
        end

        local det = item.eval.details
        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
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
        if adv == "KEEP" then
            ns.UI:ApplyBackdrop(row.badge, { 0.12, 0.20, 0.34, 0.95 }, { 0.30, 0.55, 0.95, 0.95 }, 6)
        elseif adv == "DISENCHANT" then
            ns.UI:ApplyBackdrop(row.badge, { 0.24, 0.12, 0.30, 0.95 }, { 0.78, 0.38, 0.95, 0.95 }, 6)
        elseif adv == "AUCTION" then
            ns.UI:ApplyBackdrop(row.badge, { 0.12, 0.26, 0.14, 0.95 }, { 0.30, 0.78, 0.38, 0.95 }, 6)
        else
            ns.UI:ApplyBackdrop(row.badge, { 0.26, 0.20, 0.08, 0.95 }, { 0.78, 0.62, 0.22, 0.95 }, 6)
        end
        row.badgeTxt:SetText(item.eval.color .. adv .. "|r")

        row:SetScript("OnClick", function()
            advisorView.reasonBanner:SetText(string.format("%s%s|r (%s): %s", item.eval.color, adv, det.name or "", item.eval.reason))
        end)
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if item.link then GameTooltip:SetHyperlink(item.link) else GameTooltip:SetItemByID(item.itemID) end
            AddTrendTooltipLines(GameTooltip, item.trendStats)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)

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
    craftsTabBtn:SetSize(90, 24); craftsTabBtn:SetPoint("TOPLEFT", 14, -12)
    craftsTabBtn.txt = craftsTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); craftsTabBtn.txt:SetPoint("CENTER"); craftsTabBtn.txt:SetText("Crafts")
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
    sBox:SetSize(180, 20); sBox:SetPoint("TOPLEFT", 16, -34); sBox:SetAutoFocus(false)
    sBox:SetScript("OnTextChanged", function(self) craftSearch = self:GetText() or ""; RefreshCrafts() end)
    sBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local sPH = sBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); sPH:SetPoint("LEFT", 4, 0); sPH:SetText("Filter recipes...")
    sBox:HookScript("OnTextChanged", function(self) sPH:SetShown((self:GetText() or "") == "") end)

    local profCB = CreateFrame("CheckButton", nil, craftsView, "UICheckButtonTemplate")
    profCB:SetSize(22, 22); profCB:SetPoint("LEFT", sBox, "RIGHT", 14, 0); profCB:SetChecked(onlyProfitable)
    local profLbl = profCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); profLbl:SetPoint("LEFT", profCB, "RIGHT", 2, 0); profLbl:SetText("Only profitable")
    profCB:SetScript("OnClick", function(self) onlyProfitable = self:GetChecked() and true or false; RefreshCrafts() end)

    local unkCB = CreateFrame("CheckButton", nil, craftsView, "UICheckButtonTemplate")
    unkCB:SetSize(22, 22); unkCB:SetPoint("LEFT", profLbl, "RIGHT", 14, 0); unkCB:SetChecked(showUnknown)
    local unkLbl = unkCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); unkLbl:SetPoint("LEFT", unkCB, "RIGHT", 2, 0); unkLbl:SetText("Unknown recipes too")
    unkCB:SetScript("OnClick", function(self) showUnknown = self:GetChecked() and true or false; RefreshCrafts() end)

    local hdr = CreateFrame("Frame", nil, craftsView); hdr:SetPoint("TOPLEFT", 14, -62); hdr:SetSize(650, 18)
    local function ColH(txt, x, w, align)
        local t = hdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
    end
    ColH("RECIPE", 8, 220, "LEFT"); ColH("COST", 250, 85, "RIGHT"); ColH("AH SELL", 342, 85, "RIGHT"); ColH("PROFIT", 435, 95, "RIGHT"); ColH("MARGIN", 538, 45, "RIGHT"); ColH("TREND", 590, 52, "RIGHT")

    local cScroll = CreateFrame("ScrollFrame", nil, craftsView, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 12, -82); cScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    craftsView.scrollChild = CreateFrame("Frame", nil, cScroll); craftsView.scrollChild:SetSize(650, 1); cScroll:SetScrollChild(craftsView.scrollChild)
    craftsView.emptyLabel = craftsView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    craftsView.emptyLabel:SetPoint("CENTER", cScroll, "CENTER", 0, 20)
    craftsView.emptyLabel:SetText("No cached recipes yet.\nOpen Engineering, Cooking, or any crafting window once to scan your recipes.")
    craftsView.emptyLabel:SetTextColor(0.7, 0.7, 0.7)

    -- LOOT ADVISOR VIEW
    advisorView = CreateFrame("Frame", nil, f)
    advisorView:SetPoint("TOPLEFT", 0, -40); advisorView:SetPoint("BOTTOMRIGHT", 0, 0); advisorView:Hide()
    advisorView.summary = advisorView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); advisorView.summary:SetPoint("TOPLEFT", 14, -6)

    local ttCB = CreateFrame("CheckButton", nil, advisorView, "UICheckButtonTemplate")
    ttCB:SetSize(22, 22); ttCB:SetPoint("TOPRIGHT", -145, -2); ttCB:SetChecked(JimJimDB.lootAdvisorTooltips ~= false)
    local ttLbl = ttCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); ttLbl:SetPoint("LEFT", ttCB, "RIGHT", 2, 0); ttLbl:SetText("Advice in item tooltips")
    ttCB:SetScript("OnClick", function(self) JimJimDB.lootAdvisorTooltips = self:GetChecked() and true or false end)

    local advBtns = {}
    local function UpdateAdvFilter()
        for k, b in pairs(advBtns) do
            if k == advisorFilter then ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8); b.txt:SetTextColor(1, 0.85, 0.35)
            else ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8); b.txt:SetTextColor(0.85, 0.85, 0.85) end
        end
    end
    local prevAB
    for _, key in ipairs({ "ALL", "KEEP", "DISENCHANT", "AUCTION", "VENDOR" }) do
        local b = CreateFrame("Button", nil, advisorView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(22)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(key == "ALL" and "All" or key)
        b:SetWidth((b.txt:GetStringWidth() or 40) + 16)
        if not prevAB then b:SetPoint("TOPLEFT", 14, -30) else b:SetPoint("LEFT", prevAB, "RIGHT", 5, 0) end
        b:SetScript("OnClick", function() advisorFilter = key; UpdateAdvFilter(); RefreshAdvisor() end)
        advBtns[key] = b; prevAB = b
    end
    UpdateAdvFilter()

    advisorView.reasonBanner = advisorView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    advisorView.reasonBanner:SetPoint("LEFT", prevAB, "RIGHT", 10, 0); advisorView.reasonBanner:SetWidth(295); advisorView.reasonBanner:SetJustifyH("LEFT"); advisorView.reasonBanner:SetText("Click any item row to see why.")

    local ahdr = CreateFrame("Frame", nil, advisorView); ahdr:SetPoint("TOPLEFT", 14, -60); ahdr:SetSize(650, 18)
    local function AColH(txt, x, w, align)
        local t = ahdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
    end
    AColH("ITEM", 8, 220, "LEFT"); AColH("VENDOR", 265, 85, "RIGHT"); AColH("DISENCHANT", 358, 85, "RIGHT"); AColH("AUCTION", 452, 85, "RIGHT"); AColH("ADVICE", 554, 92, "CENTER")

    local aScroll = CreateFrame("ScrollFrame", nil, advisorView, "UIPanelScrollFrameTemplate")
    aScroll:SetPoint("TOPLEFT", 12, -80); aScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    advisorView.scrollChild = CreateFrame("Frame", nil, aScroll); advisorView.scrollChild:SetSize(650, 1); aScroll:SetScrollChild(advisorView.scrollChild)

    SelectSubTab("CRAFTS")
    f:SetScript("OnShow", function() if activeSubTab == "CRAFTS" then RefreshCrafts() else RefreshAdvisor() end end)
    return f
end

local tooltipHooked = false
local function AddLootAdviceToTooltip(tooltip, data)
    if not Gold._enabled then return end
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
    if not JimJimDB or JimJimDB.lootAdvisorTooltips == false then return end

    local link
    if tooltip.GetItem then local _, l = tooltip:GetItem(); link = l end
    if not link and data and data.guid and C_Item and C_Item.GetItemLinkByGUID then
        link = C_Item.GetItemLinkByGUID(data.guid)
    end
    if not link or (issecretvalue and issecretvalue(link)) then return end

    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID then return end

    local neededMap = GetNeededReagentMap()
    local eval = EvaluateItem(itemID, link, false, neededMap)
    if not eval then return end

    tooltip:AddLine(string.format("|cffd4af37JimJim:|r %s%s|r |cffaaaaaa- %s|r", eval.color, eval.advice, eval.reason))
end

local function EnsureTooltipHook()
    if tooltipHooked then return end
    tooltipHooked = true
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddLootAdviceToTooltip)
    elseif GameTooltip and GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetItem") then
        GameTooltip:HookScript("OnTooltipSetItem", function(tt) AddLootAdviceToTooltip(tt) end)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:SetScript("OnEvent", function(_, event)
    if not Gold._enabled then return end
    if event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" or event == "TRADE_SKILL_DATA_SOURCE_CHANGED" then
        ScanOpenProfession()
        if craftsView and craftsView:IsShown() then RefreshCrafts() end
    elseif event == "BAG_UPDATE_DELAYED" then
        if advisorView and advisorView:IsShown() then RefreshAdvisor() end
    end
end)

function Gold:OnEnable()
    if JimJimDB.lootAdvisorTooltips == nil then JimJimDB.lootAdvisorTooltips = true end
    JimJimDB.priceHistory = JimJimDB.priceHistory or {}
    JimJimCharDB.knownRecipes = JimJimCharDB.knownRecipes or {}
    EnsureTooltipHook()
    eventFrame:RegisterEvent("TRADE_SKILL_SHOW")
    eventFrame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
    eventFrame:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
    eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
    ns:RegisterTab("Gold", BuildGoldTab, function()
        if activeSubTab == "CRAFTS" then RefreshCrafts() else RefreshAdvisor() end
    end)
end

function Gold:OnDisable()
    eventFrame:UnregisterAllEvents()
end