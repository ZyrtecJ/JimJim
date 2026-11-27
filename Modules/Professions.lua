local _, ns = ...

local Professions = ns:RegisterModule("Professions", {
    name = "Professions & Farming",
    description = "1-300 crafting & gathering guides, shopping lists, suggestions, and farming g/hr tracker",
})

local activeSubTab = "CRAFTING"
local selectedCraftProf = nil
local selectedGatherProf = nil
local selectedStepIndex = nil

local profFrame, gatheringView, craftingView, anglerHostView
local craftStepRows, gatherStepRows, suggRows = {}, {}, {}

-- =========================
-- PRICE & ITEM HELPERS
-- =========================
local function GetAuctionOrVendorPrice(itemID, itemLink)
    if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then
        local ok, mv = pcall(AucAdvanced.API.GetMarketValue, itemLink or ("item:" .. tostring(itemID)))
        if ok and mv and mv > 0 then return math.floor(mv) end
    end
    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "JimJim", itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    if C_Item and C_Item.GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, sellPrice = C_Item.GetItemInfo(itemID)
        if sellPrice and sellPrice > 0 then return sellPrice end
    end
    return 0
end

local function SafeGetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    end
    return 0
end

local function SafeGetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    end
    return 134400
end

-- =========================
-- 1-300 PROFESSION GUIDES
-- =========================
local CRAFTING_GUIDES = {
    ["Engineering"] = {
        { min = 1,   max = 40,  name = "Rough Blasting Powder",   qty = 45, source = "Engineering Trainer", mats = { { id = 2835, name = "Rough Stone", qty = 45 } } },
        { min = 40,  max = 50,  name = "Handful of Copper Bolts", qty = 15, source = "Engineering Trainer", mats = { { id = 2840, name = "Copper Bar", qty = 15 } } },
        { min = 50,  max = 75,  name = "Rough Copper Bomb",       qty = 30, source = "Engineering Trainer", mats = { { id = 2840, name = "Copper Bar", qty = 30 }, { id = 4359, name = "Handful of Copper Bolts", qty = 30 }, { id = 4357, name = "Rough Blasting Powder", qty = 60 } } },
        { min = 75,  max = 95,  name = "Coarse Blasting Powder",  qty = 30, source = "Engineering Trainer", mats = { { id = 2836, name = "Coarse Stone", qty = 30 } } },
        { min = 95,  max = 125, name = "Bronze Tube / Silver Contact", qty = 30, source = "Engineering Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 45 } } },
        { min = 125, max = 150, name = "Heavy Blasting Powder",   qty = 35, source = "Engineering Trainer", mats = { { id = 2838, name = "Heavy Stone", qty = 35 } } },
        { min = 150, max = 175, name = "Blue/Red/Green Firework", qty = 30, source = "Engineering Trainer", mats = { { id = 4377, name = "Heavy Blasting Powder", qty = 30 }, { id = 4234, name = "Heavy Leather", qty = 30 } } },
        { min = 175, max = 195, name = "Solid Blasting Powder",   qty = 30, source = "Engineering Trainer", mats = { { id = 7912, name = "Solid Stone", qty = 60 } } },
        { min = 195, max = 215, name = "Mithril Tube",            qty = 25, source = "Engineering Trainer", mats = { { id = 3860, name = "Mithril Bar", qty = 75 } } },
        { min = 215, max = 250, name = "Mithril Casing / Hi-Explosive Bomb", qty = 35, source = "Engineering Trainer", mats = { { id = 3860, name = "Mithril Bar", qty = 90 }, { id = 10505, name = "Solid Blasting Powder", qty = 40 } } },
        { min = 250, max = 275, name = "Dense Blasting Powder",   qty = 35, source = "Engineering Trainer", mats = { { id = 12365, name = "Dense Stone", qty = 70 } } },
        { min = 275, max = 300, name = "Thorium Widget / Shells", qty = 35, source = "Engineering Trainer", mats = { { id = 12359, name = "Thorium Bar", qty = 105 }, { id = 14047, name = "Runecloth", qty = 35 } } },
    },
    ["Cooking"] = {
        { min = 1,   max = 40,  name = "Spice Bread",             qty = 45, source = "Cooking Trainer", mats = { { id = 30817, name = "Simple Flour", qty = 45 }, { id = 2678, name = "Mild Spices", qty = 45 } } },
        { min = 40,  max = 85,  name = "Smoked Bear Meat / Boiled Clams", qty = 50, source = "Cooking Trainer", mats = { { id = 3173, name = "Bear Meat", qty = 50 } } },
        { min = 85,  max = 130, name = "Crab Cake / Coyote Steak", qty = 50, source = "Cooking Trainer", mats = { { id = 2673, name = "Coyote Meat", qty = 50 } } },
        { min = 130, max = 175, name = "Curiously Tasty Omelet",  qty = 50, source = "Vendor (Keena / Kendor)", mats = { { id = 2692, name = "Hot Spices", qty = 50 } } },
        { min = 175, max = 225, name = "Roast Raptor",            qty = 55, source = "Vendor (Stranglethorn / Arathi)", mats = { { id = 2692, name = "Hot Spices", qty = 55 } } },
        { min = 225, max = 285, name = "Monster Omelet / Tender Wolf Steak", qty = 65, source = "Vendor (Gadgetzan / Feralas)", mats = { { id = 12203, name = "Red Wolf Meat", qty = 65 } } },
        { min = 285, max = 300, name = "Smoked Desert Dumplings", qty = 20, source = "Quest (Silithus)", mats = { { id = 20424, name = "Sandworm Meat", qty = 20 } } },
    },
    ["First Aid"] = {
        { min = 1,   max = 40,  name = "Linen Bandage",           qty = 45, source = "First Aid Trainer", mats = { { id = 2589, name = "Linen Cloth", qty = 45 } } },
        { min = 40,  max = 80,  name = "Heavy Linen Bandage",     qty = 45, source = "First Aid Trainer", mats = { { id = 2589, name = "Linen Cloth", qty = 90 } } },
        { min = 80,  max = 115, name = "Wool Bandage",            qty = 40, source = "First Aid Trainer", mats = { { id = 2592, name = "Wool Cloth", qty = 40 } } },
        { min = 115, max = 150, name = "Heavy Wool Bandage",      qty = 40, source = "First Aid Trainer", mats = { { id = 2592, name = "Wool Cloth", qty = 80 } } },
        { min = 150, max = 180, name = "Silk Bandage",            qty = 35, source = "Book (Dustwallow / Arathi)", mats = { { id = 4306, name = "Silk Cloth", qty = 35 } } },
        { min = 180, max = 210, name = "Heavy Silk Bandage",      qty = 35, source = "Book (Dustwallow / Arathi)", mats = { { id = 4306, name = "Silk Cloth", qty = 70 } } },
        { min = 210, max = 240, name = "Mageweave Bandage",       qty = 35, source = "Book (Dustwallow / Arathi)", mats = { { id = 4338, name = "Mageweave Cloth", qty = 35 } } },
        { min = 240, max = 260, name = "Heavy Mageweave Bandage", qty = 25, source = "Quest (Theramore / Hammerfall)", mats = { { id = 4338, name = "Mageweave Cloth", qty = 50 } } },
        { min = 260, max = 290, name = "Runecloth Bandage",       qty = 35, source = "Quest (Theramore / Hammerfall)", mats = { { id = 14047, name = "Runecloth", qty = 35 } } },
        { min = 290, max = 300, name = "Heavy Runecloth Bandage", qty = 15, source = "Quest (Theramore / Hammerfall)", mats = { { id = 14047, name = "Runecloth", qty = 30 } } },
    },
    ["Blacksmithing"] = {
        { min = 1,   max = 35,  name = "Rough Sharpening Stone",  qty = 40, source = "BS Trainer", mats = { { id = 2835, name = "Rough Stone", qty = 40 } } },
        { min = 35,  max = 75,  name = "Rough Grinding Stone",    qty = 45, source = "BS Trainer", mats = { { id = 2835, name = "Rough Stone", qty = 90 } } },
        { min = 75,  max = 100, name = "Coarse Grinding Stone",   qty = 30, source = "BS Trainer", mats = { { id = 2836, name = "Coarse Stone", qty = 60 } } },
        { min = 100, max = 125, name = "Rough Bronze Leggings",   qty = 28, source = "BS Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 168 } } },
        { min = 125, max = 165, name = "Heavy Grinding Stone",    qty = 45, source = "BS Trainer", mats = { { id = 2838, name = "Heavy Stone", qty = 135 } } },
        { min = 165, max = 200, name = "Green Iron Bracers",      qty = 35, source = "BS Trainer", mats = { { id = 3575, name = "Iron Bar", qty = 210 } } },
        { min = 200, max = 250, name = "Solid Grinding Stone / Mithril Spurs", qty = 55, source = "BS Trainer / Plans", mats = { { id = 7912, name = "Solid Stone", qty = 220 }, { id = 3860, name = "Mithril Bar", qty = 100 } } },
        { min = 250, max = 300, name = "Dense Sharpening Stone / Imperial Plate", qty = 55, source = "BS Trainer / Gadgetzan", mats = { { id = 12365, name = "Dense Stone", qty = 55 }, { id = 12359, name = "Thorium Bar", qty = 250 } } },
    },
    ["Alchemy"] = {
        { min = 1,   max = 60,  name = "Minor Healing Potion",    qty = 65, source = "Alchemy Trainer", mats = { { id = 2447, name = "Peacebloom", qty = 65 }, { id = 765, name = "Silverleaf", qty = 65 } } },
        { min = 60,  max = 110, name = "Lesser Healing Potion",   qty = 55, source = "Alchemy Trainer", mats = { { id = 2450, name = "Briarthorn", qty = 55 } } },
        { min = 110, max = 140, name = "Healing Potion",          qty = 35, source = "Alchemy Trainer", mats = { { id = 2450, name = "Briarthorn", qty = 35 } } },
        { min = 140, max = 185, name = "Greater Healing Potion",  qty = 50, source = "Alchemy Trainer", mats = { { id = 3356, name = "Kingsblood", qty = 50 } } },
        { min = 185, max = 235, name = "Superior Healing Potion", qty = 55, source = "Alchemy Trainer", mats = { { id = 8838, name = "Sungrass", qty = 55 }, { id = 3358, name = "Khadgar's Whisker", qty = 55 } } },
        { min = 235, max = 300, name = "Major Healing / Dreamless Sleep", qty = 70, source = "Vendor (Winterspring / Scholo)", mats = { { id = 13464, name = "Golden Sansam", qty = 140 }, { id = 13465, name = "Mountain Silversage", qty = 70 } } },
    },
    ["Tailoring"] = {
        { min = 1,   max = 50,  name = "Bolt of Linen Cloth",     qty = 55, source = "Tailoring Trainer", mats = { { id = 2589, name = "Linen Cloth", qty = 110 } } },
        { min = 50,  max = 75,  name = "Linen Bag / Heavy Linen Gloves", qty = 30, source = "Tailoring Trainer", mats = { { id = 2589, name = "Linen Cloth", qty = 180 } } },
        { min = 75,  max = 125, name = "Bolt of Woolen Cloth / Gloves", qty = 55, source = "Tailoring Trainer", mats = { { id = 2592, name = "Wool Cloth", qty = 165 } } },
        { min = 125, max = 175, name = "Bolt of Silk Cloth / Azure Silk", qty = 60, source = "Tailoring Trainer", mats = { { id = 4306, name = "Silk Cloth", qty = 240 } } },
        { min = 175, max = 250, name = "Bolt of Mageweave / Black Mageweave", qty = 80, source = "Tailoring Trainer", mats = { { id = 4338, name = "Mageweave Cloth", qty = 400 } } },
        { min = 250, max = 300, name = "Bolt of Runecloth / Runecloth Bag", qty = 60, source = "Tailoring Trainer / Vendor", mats = { { id = 14047, name = "Runecloth", qty = 300 } } },
    },
    ["Leatherworking"] = {
        { min = 1,   max = 55,  name = "Light Armor Kit",         qty = 60, source = "LW Trainer", mats = { { id = 2318, name = "Light Leather", qty = 60 } } },
        { min = 55,  max = 100, name = "Embossed Leather Gloves", qty = 50, source = "LW Trainer", mats = { { id = 2318, name = "Light Leather", qty = 150 } } },
        { min = 100, max = 155, name = "Medium Armor Kit / Hillman's", qty = 60, source = "LW Trainer", mats = { { id = 2319, name = "Medium Leather", qty = 240 } } },
        { min = 155, max = 205, name = "Heavy Armor Kit / Barbaric", qty = 55, source = "LW Trainer", mats = { { id = 4234, name = "Heavy Leather", qty = 275 } } },
        { min = 205, max = 250, name = "Thick Armor Kit / Nightscape", qty = 50, source = "LW Trainer", mats = { { id = 4304, name = "Thick Leather", qty = 250 } } },
        { min = 250, max = 300, name = "Rugged Armor Kit / Wicked Leather", qty = 55, source = "LW Trainer / Vendor", mats = { { id = 8170, name = "Rugged Leather", qty = 300 } } },
    },
    ["Enchanting"] = {
        { min = 1,   max = 50,  name = "Runed Copper Rod & Minor Health", qty = 50, source = "Enchanting Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 50 } } },
        { min = 50,  max = 100, name = "Enchant Bracer - Minor Stamina", qty = 55, source = "Enchanting Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 165 } } },
        { min = 100, max = 165, name = "Lesser Stamina / Soul Dust", qty = 70, source = "Enchanting Trainer", mats = { { id = 11083, name = "Soul Dust", qty = 140 } } },
        { min = 165, max = 225, name = "Enchant Bracer - Greater Strength", qty = 65, source = "Enchanting Trainer", mats = { { id = 11137, name = "Vision Dust", qty = 130 } } },
        { min = 225, max = 300, name = "Superior Stamina / Major Intellect", qty = 80, source = "Uldaman / Trainer / Winterspring", mats = { { id = 11176, name = "Dream Dust", qty = 200 }, { id = 16204, name = "Illusion Dust", qty = 160 } } },
    },
}

local GATHERING_GUIDES = {
    ["Mining"] = {
        { min = 1,   max = 65,  name = "Copper Vein (and Smelt Copper)", zones = "Elwynn, Durotar, Darkshore, Tirisfal, Mulgore", tip = "Smelt Copper Ore up to ~45 to save node time." },
        { min = 65,  max = 125, name = "Tin Vein & Silver Vein",         zones = "Ashenvale, Hillsbrad, Wetlands, Thousand Needles, Redridge", tip = "Smelt Bronze Bars (Copper + Tin) for free skill-ups up to ~115." },
        { min = 125, max = 175, name = "Iron Deposit & Gold Vein",       zones = "Thousand Needles, Desolace, Arathi Highlands, Stranglethorn Vale", tip = "Smelting Iron Bars can give skill-ups up to ~160." },
        { min = 175, max = 250, name = "Mithril Deposit & Truesilver",   zones = "Tanaris, Badlands, Felwood, Hinterlands, Searing Gorge", tip = "Smelt Mithril Bars to ~230 before hitting Thorium." },
        { min = 250, max = 300, name = "Small & Rich Thorium Veins",     zones = "Un'Goro Crater, Winterspring, Eastern Plaguelands, Burning Steppes", tip = "Un'Goro outer rim loop is fastest for 250-300." },
    },
    ["Herbalism"] = {
        { min = 1,   max = 70,  name = "Peacebloom, Silverleaf, Earthroot", zones = "Starter zones (Teldrassil, Elwynn, Durotar, Mulgore)", tip = "Save Swiftthistle drops from Briarthorn for big AH profit." },
        { min = 70,  max = 150, name = "Mageroyal, Briarthorn, Stranglekelp, Kingsblood", zones = "Darkshore, Wetlands, Barrens, Hillsbrad, Ashenvale", tip = "Coastlines in Darkshore/Wetlands have great Stranglekelp density." },
        { min = 150, max = 220, name = "Fadeleaf, Khadgar's Whisker, Purple Lotus", zones = "Swamp of Sorrows, Arathi Highlands, Stranglethorn, Hinterlands", tip = "Fadeleaf and Wild Steelbloom sell very well." },
        { min = 220, max = 300, name = "Sungrass, Golden Sansam, Dreamfoil, Silversage", zones = "Felwood, Un'Goro Crater, Azshara, Winterspring, EPL", tip = "Watch for Black Lotus spawns in high-level zones." },
    },
    ["Skinning"] = {
        { min = 1,   max = 100, name = "Ruined / Light Leather", zones = "Starter zones, Loch Modan, Westfall, Barrens", tip = "Skin beasts level 1-20." },
        { min = 100, max = 175, name = "Medium Leather",         zones = "Ashenvale, Wetlands, Hillsbrad, Thousand Needles", tip = "Beast-heavy camps in Wetlands/1k Needles." },
        { min = 175, max = 235, name = "Heavy / Thick Leather",  zones = "Stranglethorn Vale, Tanaris, Feralas, Hinterlands", tip = "Yeti caves in Feralas & Hinterlands are dense." },
        { min = 235, max = 300, name = "Thick / Rugged Leather", zones = "Un'Goro Crater, Winterspring, Blasted Lands", tip = "Devilsaur Leather & Rugged Leather are high value." },
    },
	["Fishing"] = {
        { min = 1,   max = 75,  name = "Starter Lakes & Coastlines", zones = "Elwynn Forest, Durotar, Darkshore, Mulgore", tip = "Use Shiny Bauble (+25) from Fishing Suppliers." },
        { min = 75,  max = 150, name = "Oily Blackmouth & Mud Snapper", zones = "Wetlands, Hillsbrad Foothills, The Barrens, Loch Modan", tip = "Buy Expert Fishing book in Booty Bay (Old Man Heming) at 125." },
        { min = 150, max = 225, name = "Mithril Head Trout & Firefin", zones = "Stranglethorn Vale, Tanaris, Desolace, Arathi Highlands", tip = "At 225, complete Nat Pagle's Artisan quest in Dustwallow Marsh." },
        { min = 225, max = 300, name = "Nightfin, Sunscale & Stonescale Eel", zones = "Azshara, Winterspring, Felwood, Un'Goro Crater", tip = "Cooked fish buffs sell strongly on WoW Forever." },
    },
}

-- =========================
-- LIVE PLAYER PROFESSIONS
-- =========================
local function GetMyProfessions()
    local list = {}
    if not (GetProfessions and GetProfessionInfo) then return list end
    for i = 1, 6 do
        local idx = select(i, GetProfessions())
        if idx then
            local name, icon, skill, maxSkill = GetProfessionInfo(idx)
            if name then
                table.insert(list, { name = name, icon = icon, skill = skill or 0, maxSkill = maxSkill or 75 })
            end
        end
    end
    return list
end

local function FindActiveStep(steps, skill)
    if not steps or #steps == 0 then return nil, nil end
    for idx, step in ipairs(steps) do
        if skill < step.max then
            return step, idx
        end
    end
    return steps[#steps], #steps
end

-- Public provider used by Home Next Steps & Suggestions tab
function ns:GetNextStepSuggestions()
    local myProfs = GetMyProfessions()
    local suggestions = {}
    for _, p in ipairs(myProfs) do
        if GATHERING_GUIDES[p.name] then
            local step, idx = FindActiveStep(GATHERING_GUIDES[p.name], p.skill)
            if step then
                table.insert(suggestions, {
                    profName = p.name,
                    icon = p.icon,
                    skill = p.skill,
                    maxSkill = p.maxSkill,
                    isGather = true,
                    stepIndex = idx,
                    title = string.format("Level %s: %s", p.name, step.name),
                    detail = string.format("(%d / %d)  Zones: %s", p.skill, p.maxSkill, step.zones),
                })
            end
        elseif CRAFTING_GUIDES[p.name] then
            local step, idx = FindActiveStep(CRAFTING_GUIDES[p.name], p.skill)
            if step then
                table.insert(suggestions, {
                    profName = p.name,
                    icon = p.icon,
                    skill = p.skill,
                    maxSkill = p.maxSkill,
                    isGather = false,
                    stepIndex = idx,
					mats = step.mats,
                    title = string.format("Level %s: %s (%d-%d)", p.name, step.name, step.min, step.max),
                    detail = string.format("(%d / %d)  Craft ~%dx  •  %s", p.skill, p.maxSkill, step.qty, step.source),
                })
            end
        end
    end
    return suggestions
end

-- =========================
-- FLOATING FARMING SESSION TRACKER
-- =========================
local farming = {
    active = false,
    startTime = 0,
    elapsedBeforePause = 0,
    totalValue = 0,
    totalItems = 0,
    items = {}, -- [itemID] = { itemID, name, link, icon, count, unitPrice }
}
local farmFrame, farmTimerText, farmTotalText, farmGphText, farmStartBtn, farmScrollChild
local farmRowPool = {}

local function GetFarmElapsed()
    if farming.active then
        return farming.elapsedBeforePause + (GetTime() - farming.startTime)
    end
    return farming.elapsedBeforePause
end

local function FormatClock(sec)
    sec = math.floor(sec or 0)
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then
        return string.format("%d:%02d:%02d", h, m, s)
    end
    return string.format("%02d:%02d", m, s)
end

local function RefreshFarmingWindow()
    if not farmFrame or not farmFrame:IsShown() then return end

    local elapsed = GetFarmElapsed()
    farmTimerText:SetText(FormatClock(elapsed))
    farmTotalText:SetText(ns:FormatMoney(farming.totalValue))

    local gph = elapsed >= 5 and math.floor((farming.totalValue / elapsed) * 3600) or 0
    farmGphText:SetText(ns:FormatMoney(gph) .. "/hr")

    if farming.active then
        ns.UI:ApplyBackdrop(farmStartBtn, { 0.35, 0.14, 0.12, 0.95 }, { 0.85, 0.35, 0.30, 0.95 }, 8)
        farmStartBtn.txt:SetText("Stop Farming")
    else
        ns.UI:ApplyBackdrop(farmStartBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
        farmStartBtn.txt:SetText(elapsed > 0 and "Resume" or "Start Farming")
    end

    local sorted = {}
    for _, entry in pairs(farming.items) do
        table.insert(sorted, entry)
    end
    table.sort(sorted, function(a, b)
        return (a.unitPrice * a.count) > (b.unitPrice * b.count)
    end)

    for _, r in ipairs(farmRowPool) do r:Hide() end
    local y = 0
    for i, entry in ipairs(sorted) do
        local row = farmRowPool[i]
        if not row then
            row = CreateFrame("Frame", nil, farmScrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(272, 24)
            farmRowPool[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(16, 16)
            row.icon:SetPoint("LEFT", 6, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
            row.name:SetWidth(160)
            row.name:SetJustifyH("LEFT")
            row.name:SetWordWrap(false)
            row.val = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.val:SetPoint("RIGHT", -6, 0)
        end
        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        row.icon:SetTexture(entry.icon or SafeGetItemIcon(entry.itemID))
        row.name:SetText(entry.name .. " x" .. entry.count)
        row.val:SetText(ns:FormatMoney(entry.unitPrice * entry.count))
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 26
        row:Show()
    end
    farmScrollChild:SetHeight(math.max(y, 1))
end

local function CreateFarmingWindow()
    if farmFrame then return farmFrame end

    local f = CreateFrame("Frame", "JimJimFarmingFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(310, 320)
    f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -24, -100)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetClampedToScreen(true)
    f:Hide()
    ns.UI:ApplyBackdrop(f, ns.UI.COLORS.bg, ns.UI.COLORS.border, 12)

    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        JimJimCharDB.farmingPos = { p, rp, x, y }
    end)
    if JimJimCharDB.farmingPos then
        local p = JimJimCharDB.farmingPos
        f:ClearAllPoints()
        f:SetPoint(p[1] or "TOPRIGHT", UIParent, p[2] or "TOPRIGHT", p[3] or -24, p[4] or -100)
    end

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("|cffe6c052Farming Session|r")

    farmTimerText = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    farmTimerText:SetPoint("LEFT", title, "RIGHT", 10, 0)

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    local statBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    statBox:SetPoint("TOPLEFT", 10, -34)
    statBox:SetSize(290, 44)
    ns.UI:ApplyBackdrop(statBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)

    local lbl1 = statBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    lbl1:SetPoint("TOPLEFT", 10, -6)
    lbl1:SetText("TOTAL VALUE")
    farmTotalText = statBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    farmTotalText:SetPoint("TOPLEFT", lbl1, "BOTTOMLEFT", 0, -2)

    local lbl2 = statBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    lbl2:SetPoint("TOPRIGHT", -10, -6)
    lbl2:SetText("EST. GOLD / HOUR")
    farmGphText = statBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    farmGphText:SetPoint("TOPRIGHT", lbl2, "BOTTOMRIGHT", 0, -2)

    local scrollFrame = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 10, -84)
    scrollFrame:SetPoint("BOTTOMRIGHT", -28, 38)
    farmScrollChild = CreateFrame("Frame", nil, scrollFrame)
    farmScrollChild:SetSize(272, 1)
    scrollFrame:SetScrollChild(farmScrollChild)

    farmStartBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    farmStartBtn:SetSize(110, 22)
    farmStartBtn:SetPoint("BOTTOMLEFT", 10, 10)
    farmStartBtn.txt = farmStartBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    farmStartBtn.txt:SetPoint("CENTER")
    farmStartBtn:SetScript("OnClick", function()
        if farming.active then
            farming.elapsedBeforePause = GetFarmElapsed()
            farming.active = false
        else
            farming.startTime = GetTime()
            farming.active = true
        end
        RefreshFarmingWindow()
        if gatheringView and gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
    end)

    local resetBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    resetBtn:SetSize(64, 22)
    resetBtn:SetPoint("BOTTOMRIGHT", -10, 10)
    ns.UI:ApplyBackdrop(resetBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local rt = resetBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    rt:SetPoint("CENTER")
    rt:SetText("Reset")
    resetBtn:SetScript("OnClick", function()
        farming.active = false
        farming.elapsedBeforePause = 0
        farming.totalValue = 0
        farming.totalItems = 0
        wipe(farming.items)
        RefreshFarmingWindow()
        if gatheringView and gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
    end)

    f:SetScript("OnShow", RefreshFarmingWindow)
    f:SetScript("OnUpdate", function(self, elapsed)
        if not farming.active then return end
        self._tick = (self._tick or 0) + elapsed
        if self._tick >= 1 then
            self._tick = 0
            RefreshFarmingWindow()
        end
    end)

    farmFrame = f
    return f
end

function ns:ToggleFarmingSession(forceStart)
    local f = CreateFarmingWindow()
    if forceStart and not farming.active then
        farming.startTime = GetTime()
        farming.active = true
        f:Show()
        f:Raise()
    elseif f:IsShown() and not forceStart then
        f:Hide()
    else
        f:Show()
        f:Raise()
    end
    RefreshFarmingWindow()
end

-- =========================
-- REFRESH CRAFTING VIEW
-- =========================
local function RefreshCraftingView()
    if not craftingView or not craftingView:IsShown() then return end

    local myProfs = GetMyProfessions()
    local mySkillMap = {}
    local profList = {}
    for _, p in ipairs(myProfs) do
        mySkillMap[p.name] = p
        if CRAFTING_GUIDES[p.name] then
            table.insert(profList, p.name)
        end
    end
    for pname in pairs(CRAFTING_GUIDES) do
        if not mySkillMap[pname] then
            table.insert(profList, pname)
        end
    end

    if not selectedCraftProf or not CRAFTING_GUIDES[selectedCraftProf] then
        selectedCraftProf = profList[1] or "Engineering"
    end

    for _, b in ipairs(craftingView.profBtns) do b:Hide() end
    local xOff, yOff = 12, -6
    for i, pname in ipairs(profList) do
        local b = craftingView.profBtns[i]
        if not b then
            b = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
            b:SetHeight(22)
            b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            b.txt:SetPoint("CENTER")
            craftingView.profBtns[i] = b
        end
        local mine = mySkillMap[pname]
        b.txt:SetText(mine and ("|cffe6c052*|r " .. pname) or pname)
        b:SetWidth((b.txt:GetStringWidth() or 60) + 18)
        if xOff + b:GetWidth() > 685 then
            xOff = 12
            yOff = yOff - 26
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", xOff, yOff)
        xOff = xOff + b:GetWidth() + 6
        if selectedCraftProf == pname then
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            b.txt:SetTextColor(0.85, 0.85, 0.85)
        end
        b:SetScript("OnClick", function()
            selectedCraftProf = pname
            selectedStepIndex = nil
            RefreshCraftingView()
        end)
        b:Show()
    end

    local steps = CRAFTING_GUIDES[selectedCraftProf] or {}
    local pInfo = mySkillMap[selectedCraftProf]
    local curSkill = pInfo and pInfo.skill or 0
    local curMax = pInfo and pInfo.maxSkill or 300

    local activeStep, activeIdx = FindActiveStep(steps, curSkill)
    if not selectedStepIndex or not steps[selectedStepIndex] then
        selectedStepIndex = activeIdx or 1
    end
    local displayStep = steps[selectedStepIndex] or activeStep

    craftingView.headerTitle:SetText(string.format("%s   |cffaaaaaa(%d / %d)|r", selectedCraftProf, curSkill, curMax))
    if displayStep then
        craftingView.stepTitle:SetText(string.format("Step %d-%d: %s x%d   |cff888888(%s)|r", displayStep.min, displayStep.max, displayStep.name, displayStep.qty, displayStep.source))
        local matParts = {}
        for _, m in ipairs(displayStep.mats) do
            local have = SafeGetItemCount(m.id)
            local col = have >= m.qty and "|cff44dd66" or "|cffffffff"
            table.insert(matParts, string.format("%s%s %d/%d|r", col, m.name, have, m.qty))
        end
        craftingView.matsText:SetText("Materials: " .. table.concat(matParts, "   •   "))
        craftingView.shopBtn:SetScript("OnClick", function()
            if not ns.TrackItem then return end
            for _, m in ipairs(displayStep.mats) do
                ns:TrackItem(m.id, m.qty)
            end
        end)
        craftingView.shopBtn:Show()
    end

    for _, r in ipairs(craftStepRows) do r:Hide() end
    local y = 0
    for i, step in ipairs(steps) do
        local row = craftStepRows[i]
        if not row then
            row = CreateFrame("Button", nil, craftingView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(650, 34)
            craftStepRows[i] = row
            row.range = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.range:SetPoint("LEFT", 10, 0)
            row.range:SetWidth(65)
            row.range:SetJustifyH("LEFT")
            row.title = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.title:SetPoint("LEFT", 80, 0)
            row.title:SetWidth(330)
            row.title:SetJustifyH("LEFT")
            row.source = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.source:SetPoint("RIGHT", -10, 0)
        end

        local isSelected = (i == selectedStepIndex)
        local isDone = (pInfo ~= nil and curSkill >= step.max)
        local isCurrent = (i == activeIdx)

        if isSelected then
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
        else
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        end

        local tag = isDone and "|cff44dd66" or (isCurrent and "|cffffd700" or "|cffcccccc")
        row.range:SetText(string.format("%s%d - %d|r", tag, step.min, step.max))
        row.title:SetText(string.format("%s  x%d%s", step.name, step.qty, isCurrent and "  |cffffd700[NOW]|r" or ""))
        row.source:SetText(step.source)

        row:SetScript("OnClick", function()
            selectedStepIndex = i
            RefreshCraftingView()
        end)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 38
        row:Show()
    end
    craftingView.scrollChild:SetHeight(math.max(y, 1))
end

-- =========================
-- REFRESH GATHERING VIEW
-- =========================
local function RefreshGatheringView()
    if not gatheringView or not gatheringView:IsShown() then return end

    local myProfs = GetMyProfessions()
    local mySkillMap = {}
    for _, p in ipairs(myProfs) do mySkillMap[p.name] = p end

    local gatherNames = { "Mining", "Herbalism", "Skinning", "Fishing" }
    if not selectedGatherProf then
        for _, g in ipairs(gatherNames) do
            if mySkillMap[g] then selectedGatherProf = g break end
        end
        selectedGatherProf = selectedGatherProf or "Mining"
    end

    for i, pname in ipairs(gatherNames) do
        local b = gatheringView.profBtns[i]
        if selectedGatherProf == pname then
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            b.txt:SetTextColor(0.85, 0.85, 0.85)
        end
    end

    local pInfo = mySkillMap[selectedGatherProf]
    local curSkill = pInfo and pInfo.skill or 0
    local curMax = pInfo and pInfo.maxSkill or 300
    gatheringView.headerTitle:SetText(string.format("%s   |cffaaaaaa(%d / %d)|r", selectedGatherProf, curSkill, curMax))

    local steps = GATHERING_GUIDES[selectedGatherProf] or {}
    local activeStep, activeIdx = FindActiveStep(steps, curSkill)
    if activeStep then
        gatheringView.bannerText:SetText(string.format("Recommended: |cffe6c052%s|r\nZones: %s\nTip: %s", activeStep.name, activeStep.zones, activeStep.tip))
    end

    for _, r in ipairs(gatherStepRows) do r:Hide() end
    local y = 0
    for i, step in ipairs(steps) do
        local row = gatherStepRows[i]
        if not row then
            row = CreateFrame("Frame", nil, gatheringView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(650, 44)
            gatherStepRows[i] = row
            row.range = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.range:SetPoint("TOPLEFT", 10, -8)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("LEFT", row.range, "RIGHT", 12, 0)
            row.zones = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.zones:SetPoint("TOPLEFT", row.range, "BOTTOMLEFT", 0, -4)
        end

        local isDone = (pInfo ~= nil and curSkill >= step.max)
        local isCurrent = (i == activeIdx)
        ns.UI:ApplyBackdrop(row, isCurrent and ns.UI.COLORS.active or ns.UI.COLORS.card, isCurrent and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 8)

        local tag = isDone and "|cff44dd66" or (isCurrent and "|cffffd700" or "|cffcccccc")
        row.range:SetText(string.format("%s%d - %d|r", tag, step.min, step.max))
        row.name:SetText(step.name .. (isCurrent and "  |cffffd700[NOW]|r" or ""))
        row.zones:SetText("Zones: " .. step.zones)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 48
        row:Show()
    end
    gatheringView.scrollChild:SetHeight(math.max(y, 1))
    if gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
end

-- =========================
-- BUILD PROFESSIONS TAB
-- =========================
function ns:RegisterAnglerSubTab(builderFn, refreshFn)
    Professions._anglerBuilder = builderFn
    Professions._anglerRefresh = refreshFn
end

function ns:OpenProfessionGuide(profName, isGather)
    ns:ShowMainWindow("Professions")
    if isGather then
        selectedGatherProf = profName
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("GATHERING") end
    else
        selectedCraftProf = profName
        selectedStepIndex = nil
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("CRAFTING") end
    end
end

local function BuildProfessionsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    profFrame = f

    local subBtns = {}
    local function SelectSubTab(key)
        activeSubTab = key
        for k, b in pairs(subBtns) do
            if k == key then
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        gatheringView:SetShown(key == "GATHERING")
        craftingView:SetShown(key == "CRAFTING")
        anglerHostView:SetShown(key == "ANGLER")

        if key == "GATHERING" then
            RefreshGatheringView()
        elseif key == "CRAFTING" then
            RefreshCraftingView()
        elseif key == "ANGLER" then
            if Professions._anglerBuilder and not Professions._anglerBuilt then
                Professions._anglerBuilder(anglerHostView)
                Professions._anglerBuilt = true
            end
            if Professions._anglerRefresh then Professions._anglerRefresh() end
        end
    end
    f.SelectSubTab = SelectSubTab

    local prevSub
    for _, tab in ipairs({
        { key = "GATHERING", label = "Gathering" },
        { key = "CRAFTING",  label = "Crafting" },
        { key = "ANGLER",    label = "Angler" },
    }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(96, 24)
        if not prevSub then
            b:SetPoint("TOPLEFT", 14, -12)
        else
            b:SetPoint("LEFT", prevSub, "RIGHT", 6, 0)
        end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        b.txt:SetPoint("CENTER")
        b.txt:SetText(tab.label)
        b:SetScript("OnClick", function() SelectSubTab(tab.key) end)
        subBtns[tab.key] = b
        prevSub = b
    end

    -- ---- CRAFTING SUB-VIEW ----
    craftingView = CreateFrame("Frame", nil, f)
    craftingView:SetPoint("TOPLEFT", 0, -40)
    craftingView:SetPoint("BOTTOMRIGHT", 0, 0)
    craftingView.profBtns = {}

    local cBanner = CreateFrame("Frame", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    cBanner:SetPoint("TOPLEFT", 12, -62)
    cBanner:SetSize(674, 72)
    ns.UI:ApplyBackdrop(cBanner, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)

    craftingView.headerTitle = cBanner:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    craftingView.headerTitle:SetPoint("TOPLEFT", 12, -10)

    craftingView.stepTitle = cBanner:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    craftingView.stepTitle:SetPoint("TOPLEFT", craftingView.headerTitle, "BOTTOMLEFT", 0, -6)

    craftingView.matsText = cBanner:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    craftingView.matsText:SetPoint("TOPLEFT", craftingView.stepTitle, "BOTTOMLEFT", 0, -6)
    craftingView.matsText:SetWidth(530)
    craftingView.matsText:SetJustifyH("LEFT")

    craftingView.shopBtn = CreateFrame("Button", nil, cBanner, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.shopBtn:SetSize(112, 24)
    craftingView.shopBtn:SetPoint("TOPRIGHT", -12, -10)
    ns.UI:ApplyBackdrop(craftingView.shopBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local st = craftingView.shopBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    st:SetPoint("CENTER")
    st:SetText("Shopping List")

    local cScroll = CreateFrame("ScrollFrame", nil, craftingView, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 12, -142)
    cScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    craftingView.scrollChild = CreateFrame("Frame", nil, cScroll)
    craftingView.scrollChild:SetSize(650, 1)
    cScroll:SetScrollChild(craftingView.scrollChild)

    -- ---- GATHERING SUB-VIEW ----
    gatheringView = CreateFrame("Frame", nil, f)
    gatheringView:SetPoint("TOPLEFT", 0, -40)
    gatheringView:SetPoint("BOTTOMRIGHT", 0, 0)
    gatheringView.profBtns = {}

    local prevG
    for i, pname in ipairs({ "Mining", "Herbalism", "Skinning", "Fishing" }) do
        local b = CreateFrame("Button", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(92, 22)
        if not prevG then
            b:SetPoint("TOPLEFT", 12, -6)
        else
            b:SetPoint("LEFT", prevG, "RIGHT", 6, 0)
        end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        b.txt:SetPoint("CENTER")
        b.txt:SetText(pname)
        b:SetScript("OnClick", function()
            selectedGatherProf = pname
            RefreshGatheringView()
        end)
        gatheringView.profBtns[i] = b
        prevG = b
    end

    local farmBtn = CreateFrame("Button", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    farmBtn:SetSize(118, 24)
    farmBtn:SetPoint("TOPRIGHT", -14, -5)
    farmBtn.txt = farmBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    farmBtn.txt:SetPoint("CENTER")
    farmBtn:SetScript("OnClick", function()
        if farming.active then
            farming.elapsedBeforePause = GetFarmElapsed()
            farming.active = false
            RefreshFarmingWindow()
        else
            ns:ToggleFarmingSession(true)
        end
        gatheringView.UpdateFarmButton()
    end)
    gatheringView.UpdateFarmButton = function()
        if farming.active then
            ns.UI:ApplyBackdrop(farmBtn, { 0.35, 0.14, 0.12, 0.95 }, { 0.85, 0.35, 0.30, 0.95 }, 8)
            farmBtn.txt:SetText("Stop Farming")
        else
            ns.UI:ApplyBackdrop(farmBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
            farmBtn.txt:SetText("Start Farming")
        end
    end
    gatheringView.UpdateFarmButton()

    local gBanner = CreateFrame("Frame", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    gBanner:SetPoint("TOPLEFT", 12, -36)
    gBanner:SetSize(674, 74)
    ns.UI:ApplyBackdrop(gBanner, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)

    gatheringView.headerTitle = gBanner:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    gatheringView.headerTitle:SetPoint("TOPLEFT", 12, -10)

    gatheringView.bannerText = gBanner:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	local ZONE_MAP_IDS = {
        ["Elwynn"] = 1429, ["Durotar"] = 1411, ["Darkshore"] = 1439, ["Wetlands"] = 1437,
        ["Hillsbrad"] = 1424, ["Thousand Needles"] = 1441, ["Desolace"] = 1443,
        ["Stranglethorn"] = 1434, ["Tanaris"] = 1446, ["Un'Goro"] = 1449, ["Winterspring"] = 1452,
        ["Ashenvale"] = 1440, ["Barrens"] = 1413, ["Arathi"] = 1417, ["Felwood"] = 1448, ["Azshara"] = 1447,
    }
    local mapBtn = CreateFrame("Button", nil, gBanner, BackdropTemplateMixin and "BackdropTemplate")
    mapBtn:SetSize(88, 22)
    mapBtn:SetPoint("TOPRIGHT", -10, -10)
    ns.UI:ApplyBackdrop(mapBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local mbt = mapBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    mbt:SetPoint("CENTER"); mbt:SetText("Open Map")
    mapBtn:SetScript("OnClick", function()
        local txt = gatheringView.bannerText:GetText() or ""
        local targetID = nil
        for zName, id in pairs(ZONE_MAP_IDS) do
            if txt:find(zName, 1, true) then targetID = id; break end
        end
        if ToggleWorldMap then ToggleWorldMap() end
        if targetID and WorldMapFrame and WorldMapFrame.SetMapID then
            pcall(WorldMapFrame.SetMapID, WorldMapFrame, targetID)
        end
    end)
    gatheringView.bannerText:SetPoint("TOPLEFT", gatheringView.headerTitle, "BOTTOMLEFT", 0, -6)
    gatheringView.bannerText:SetWidth(648)
    gatheringView.bannerText:SetJustifyH("LEFT")

    local gScroll = CreateFrame("ScrollFrame", nil, gatheringView, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 12, -118)
    gScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    gatheringView.scrollChild = CreateFrame("Frame", nil, gScroll)
    gatheringView.scrollChild:SetSize(650, 1)
    gScroll:SetScrollChild(gatheringView.scrollChild)

    -- ---- ANGLER HOST SUB-VIEW ----
    anglerHostView = CreateFrame("Frame", nil, f)
    anglerHostView:SetPoint("TOPLEFT", 0, -40)
    anglerHostView:SetPoint("BOTTOMRIGHT", 0, 0)
    local placeholder = anglerHostView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    placeholder:SetPoint("TOPLEFT", 16, -16)
    placeholder:SetText("Angler fishing suite will appear here once we add Modules\\Angler.lua.")
    placeholder:SetTextColor(0.7, 0.7, 0.7)
    Professions._anglerPlaceholder = placeholder

    SelectSubTab("CRAFTING")
    f:SetScript("OnShow", function() SelectSubTab(activeSubTab) end)
    return f
end

-- =========================
-- SUGGESTIONS TAB
-- =========================
local function BuildSuggestionsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Suggestions")

    local sub = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetText("What you should work on right now across all your learned professions.")
    sub:SetTextColor(0.7, 0.7, 0.7)

    local function RefreshSuggestions()
        local list = ns:GetNextStepSuggestions()
        for _, r in ipairs(suggRows) do r:Hide() end
        for i, item in ipairs(list) do
            local row = suggRows[i]
            if not row then
                row = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(668, 52)
                suggRows[i] = row
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(28, 28)
                row.icon:SetPoint("LEFT", 12, 0)
                row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                row.title = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
                row.title:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 10, -2)
                row.detail = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                row.detail:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -4)
                row.openTxt = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
                row.openTxt:SetPoint("RIGHT", -14, 0)
                row.openTxt:SetText("OPEN >")
            end
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            row.icon:SetTexture(item.icon or 134400)
            row.title:SetText(item.title)
            row.detail:SetText(item.detail)
            row:SetScript("OnClick", function()
                ns:OpenProfessionGuide(item.profName, item.isGather)
            end)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 16, -64 - (i - 1) * 58)
            row:Show()
        end
    end

    f:SetScript("OnShow", RefreshSuggestions)
    Professions._refreshSuggestions = RefreshSuggestions
    return f
end

-- =========================
-- LOOT LISTENER FOR FARMING SESSION
-- =========================
local lootFrame = CreateFrame("Frame")
lootFrame:SetScript("OnEvent", function(_, event, msg)
    if event ~= "CHAT_MSG_LOOT" or not farming.active then return end
    if issecretvalue and issecretvalue(msg) then return end
    if not msg then return end
    if not msg:find("You receive", 1, true) then return end

    local link = msg:match("(|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r)") or msg:match("(|Hitem:[^|]+|h%[[^%]]+%]|h)")
    if not link then return end
    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID then return end

    local qty = tonumber(msg:match("x(%d+)")) or 1
    local name, _, _, _, _, _, _, _, _, tex = C_Item.GetItemInfo(itemID)
    local unitPrice = GetAuctionOrVendorPrice(itemID, link)

    if not farming.items[itemID] then
        farming.items[itemID] = {
            itemID = itemID,
            name = name or ("Item #" .. itemID),
            link = link,
            icon = tex or SafeGetItemIcon(itemID),
            count = 0,
            unitPrice = unitPrice,
        }
    end
    farming.items[itemID].count = farming.items[itemID].count + qty
    farming.totalItems = farming.totalItems + qty
    farming.totalValue = farming.totalValue + (unitPrice * qty)

    RefreshFarmingWindow()
end)

function Professions:OnEnable()
    lootFrame:RegisterEvent("CHAT_MSG_LOOT")
    ns:RegisterTab("Professions", BuildProfessionsTab, function()
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab(activeSubTab) end
    end)
    ns:RegisterTab("Suggestions", BuildSuggestionsTab, function()
        if Professions._refreshSuggestions then Professions._refreshSuggestions() end
    end)
end

function Professions:OnDisable()
    lootFrame:UnregisterAllEvents()
end