local _, ns = ...

local Codex = ns:RegisterModule("Codex", {
    name = "Codex",
    description = "Searchable Materials & Recipes database plus Ask My Guild crafter lookup",
})

local ADDON_PREFIX = "JIMJIM_CODEX"

local MATERIAL_DB = {
    { id = 2770,  name = "Copper Ore",       cat = "Ores",   source = "Mining: Starter zones (Elwynn, Durotar, Darkshore, Mulgore)" },
    { id = 2840,  name = "Copper Bar",       cat = "Ores",   source = "Smelting (Mining 1): Copper Ore x1" },
    { id = 2771,  name = "Tin Ore",          cat = "Ores",   source = "Mining (65): Wetlands, Hillsbrad, Thousand Needles, Ashenvale" },
    { id = 3576,  name = "Tin Bar",          cat = "Ores",   source = "Smelting (Mining 65): Tin Ore x1" },
    { id = 2841,  name = "Bronze Bar",       cat = "Ores",   source = "Smelting (Mining 65): Copper Bar x1 + Tin Bar x1 (makes 2)" },
    { id = 2775,  name = "Silver Ore",       cat = "Ores",   source = "Mining (75): Rare spawn in Tin/Iron zones" },
    { id = 2772,  name = "Iron Ore",         cat = "Ores",   source = "Mining (125): Desolace, Thousand Needles, STV, Arathi" },
    { id = 3575,  name = "Iron Bar",         cat = "Ores",   source = "Smelting (Mining 125): Iron Ore x1" },
    { id = 3859,  name = "Steel Bar",        cat = "Ores",   source = "Smelting (Mining 165): Iron Bar x1 + Coal x1" },
    { id = 3858,  name = "Mithril Ore",      cat = "Ores",   source = "Mining (175): Tanaris, Badlands, Felwood, Hinterlands" },
    { id = 3860,  name = "Mithril Bar",      cat = "Ores",   source = "Smelting (Mining 175): Mithril Ore x1" },
    { id = 10620, name = "Thorium Ore",      cat = "Ores",   source = "Mining (230): Un'Goro Crater, Winterspring, EPL" },
    { id = 12359, name = "Thorium Bar",      cat = "Ores",   source = "Smelting (Mining 250): Thorium Ore x1" },
    { id = 12360, name = "Arcanite Bar",     cat = "Ores",   source = "Alchemy Transmute: Thorium Bar + Arcane Crystal (48h CD)" },
    { id = 2835,  name = "Rough Stone",      cat = "Stone",  source = "Mining: Copper Veins" },
    { id = 2836,  name = "Coarse Stone",     cat = "Stone",  source = "Mining: Tin / Silver Veins" },
    { id = 2838,  name = "Heavy Stone",      cat = "Stone",  source = "Mining: Iron / Gold Veins" },
    { id = 7912,  name = "Solid Stone",      cat = "Stone",  source = "Mining: Mithril / Truesilver Veins" },
    { id = 12365, name = "Dense Stone",      cat = "Stone",  source = "Mining: Small & Rich Thorium Veins" },
    { id = 774,   name = "Malachite",        cat = "Stone",  source = "Mining: Copper & Tin Veins" },
    { id = 818,   name = "Tigerseye",        cat = "Stone",  source = "Mining: Copper & Tin Veins" },
    { id = 1206,  name = "Moss Agate",       cat = "Stone",  source = "Mining: Tin & Iron Veins" },
    { id = 3864,  name = "Citrine",          cat = "Stone",  source = "Mining: Iron & Mithril Veins" },
    { id = 12361, name = "Blue Sapphire",    cat = "Stone",  source = "Mining: Rich Thorium Veins" },
    { id = 12363, name = "Arcane Crystal",   cat = "Stone",  source = "Mining: Small & Rich Thorium Veins (rare)" },
    { id = 2589,  name = "Linen Cloth",      cat = "Cloth",  source = "Humanoids Lv 1-16" },
    { id = 2592,  name = "Wool Cloth",       cat = "Cloth",  source = "Humanoids Lv 16-28" },
    { id = 4306,  name = "Silk Cloth",       cat = "Cloth",  source = "Humanoids Lv 28-40" },
    { id = 4338,  name = "Mageweave Cloth",  cat = "Cloth",  source = "Humanoids Lv 40-50" },
    { id = 14047, name = "Runecloth",        cat = "Cloth",  source = "Humanoids Lv 50-60" },
    { id = 2318,  name = "Light Leather",    cat = "Cloth",  source = "Skinning: Beasts Lv 1-20" },
    { id = 2319,  name = "Medium Leather",   cat = "Cloth",  source = "Skinning: Beasts Lv 20-35" },
    { id = 4234,  name = "Heavy Leather",    cat = "Cloth",  source = "Skinning: Beasts Lv 30-45" },
    { id = 4304,  name = "Thick Leather",    cat = "Cloth",  source = "Skinning: Beasts Lv 40-55" },
    { id = 8170,  name = "Rugged Leather",   cat = "Cloth",  source = "Skinning: Beasts Lv 50-60" },
    { id = 2447,  name = "Peacebloom",       cat = "Herbs",  source = "Herbalism (1): Starter zones" },
    { id = 765,   name = "Silverleaf",       cat = "Herbs",  source = "Herbalism (1): Starter zones" },
    { id = 2450,  name = "Briarthorn",       cat = "Herbs",  source = "Herbalism (70): Darkshore, Barrens, Silverpine, Loch Modan" },
    { id = 2452,  name = "Swiftthistle",     cat = "Herbs",  source = "Herbalism: Rare drop from Briarthorn & Mageroyal" },
    { id = 785,   name = "Mageroyal",        cat = "Herbs",  source = "Herbalism (50): Ashenvale, Wetlands, Barrens, Hillsbrad" },
    { id = 3356,  name = "Kingsblood",       cat = "Herbs",  source = "Herbalism (125): STV, Hillsbrad, Ashenvale, Wetlands" },
    { id = 3818,  name = "Fadeleaf",         cat = "Herbs",  source = "Herbalism (160): Swamp of Sorrows, Arathi, STV" },
    { id = 13464, name = "Golden Sansam",    cat = "Herbs",  source = "Herbalism (260): Un'Goro, Felwood, Azshara, EPL" },
    { id = 13463, name = "Dreamfoil",        cat = "Herbs",  source = "Herbalism (270): Un'Goro, Azshara, EPL, Winterspring" },
    { id = 13468, name = "Black Lotus",      cat = "Herbs",  source = "Herbalism (300): EPL, Burning Steppes, Silithus, Winterspring" },
    { id = 10940, name = "Strange Dust",     cat = "Ench",   source = "Disenchanting: Green armor Lv 1-20" },
    { id = 11083, name = "Soul Dust",        cat = "Ench",   source = "Disenchanting: Green armor Lv 21-30" },
    { id = 11137, name = "Vision Dust",      cat = "Ench",   source = "Disenchanting: Green armor Lv 31-40" },
    { id = 11176, name = "Dream Dust",       cat = "Ench",   source = "Disenchanting: Green armor Lv 41-50" },
    { id = 16204, name = "Illusion Dust",    cat = "Ench",   source = "Disenchanting: Green armor Lv 51-60" },
}

local NOTABLE_RECIPES = {
    { name = "Crude Scope",          prof = "Engineering",    skill = 60,  source = "Engineering Trainer", mats = { { id = 4361, name = "Copper Tube", qty = 1 }, { id = 818, name = "Tigerseye", qty = 1 }, { id = 4359, name = "Handful of Copper Bolts", qty = 1 } } },
    { name = "Standard Scope",       prof = "Engineering",    skill = 110, source = "Engineering Trainer", mats = { { id = 4371, name = "Bronze Tube", qty = 1 }, { id = 1206, name = "Moss Agate", qty = 1 } } },
    { name = "Accurate Scope",       prof = "Engineering",    skill = 180, source = "Vendor (Booty Bay / Mazk)", mats = { { id = 4371, name = "Bronze Tube", qty = 1 }, { id = 1529, name = "Jade", qty = 1 }, { id = 3864, name = "Citrine", qty = 1 } } },
    { name = "Deadly Scope",         prof = "Engineering",    skill = 210, source = "Vendor (Gadgetzan / Mazk)", mats = { { id = 10559, name = "Mithril Tube", qty = 1 }, { id = 7909, name = "Aquamarine", qty = 2 }, { id = 4304, name = "Thick Leather", qty = 2 } } },
    { name = "Gnomish Cloaking Device", prof = "Engineering", skill = 200, source = "World Drop Schematic", mats = { { id = 10558, name = "Gold Power Core", qty = 2 }, { id = 1529, name = "Jade", qty = 2 } } },
    { name = "Mithril Spurs",        prof = "Blacksmithing",  skill = 215, source = "World Drop Plans", mats = { { id = 3860, name = "Mithril Bar", qty = 4 }, { id = 7912, name = "Solid Stone", qty = 3 } } },
    { name = "Lionheart Helm",       prof = "Blacksmithing",  skill = 300, source = "World Drop Plans (Molten Core/60)", mats = { { id = 12359, name = "Thorium Bar", qty = 80 }, { id = 12360, name = "Arcanite Bar", qty = 12 }, { id = 12361, name = "Blue Sapphire", qty = 10 } } },
    { name = "Arcanite Reaper",      prof = "Blacksmithing",  skill = 300, source = "Blackrock Spire (Bannok Grimaxe)", mats = { { id = 12360, name = "Arcanite Bar", qty = 20 }, { id = 12799, name = "Large Opal", qty = 2 } } },
    { name = "Thistle Tea",          prof = "Cooking",        skill = 60,  source = "Rogue Quest / Vendor", mats = { { id = 2452, name = "Swiftthistle", qty = 1 }, { id = 159, name = "Refreshing Spring Water", qty = 1 } } },
    { name = "Smoked Desert Dumplings", prof = "Cooking",     skill = 285, source = "Silithus Quest", mats = { { id = 20424, name = "Sandworm Meat", qty = 1 }, { id = 3713, name = "Soothing Spices", qty = 1 } } },
    { name = "Flask of the Titans",  prof = "Alchemy",        skill = 300, source = "Scholomance (Ras Frostwhisper)", mats = { { id = 13468, name = "Black Lotus", qty = 1 }, { id = 13466, name = "Plaguebloom", qty = 10 }, { id = 13422, name = "Stonescale Oil", qty = 30 } } },
    { name = "Enchant Weapon - Fiery Weapon", prof = "Enchanting", skill = 265, source = "BRD (Pyromancer Loregrain)", mats = { { id = 11178, name = "Large Radiant Shard", qty = 4 }, { id = 7078, name = "Essence of Fire", qty = 1 } } },
    { name = "Enchant Weapon - Crusader",     prof = "Enchanting", skill = 300, source = "WPL (Scarlet Spellbinder)", mats = { { id = 14344, name = "Large Brilliant Shard", qty = 4 }, { id = 12811, name = "Righteous Orb", qty = 2 } } },
    { name = "Mooncloth Bag",        prof = "Tailoring",      skill = 300, source = "World Drop Pattern", mats = { { id = 14342, name = "Mooncloth", qty = 1 }, { id = 14047, name = "Runecloth", qty = 4 } } },
    { name = "Devilsaur Gauntlets",  prof = "Leatherworking", skill = 300, source = "Un'Goro Quest / Drops", mats = { { id = 15417, name = "Devilsaur Leather", qty = 8 }, { id = 8170, name = "Rugged Leather", qty = 30 } } },
}

local activeCodexSub = "MATERIALS"
local matCat = "ALL"
local matSearch = ""
local selectedMat = nil

local recProf = "ALL"
local recSearch = ""
local selectedRecipe = nil

local guildQuery = ""
local guildResults = {} -- { { crafter, prof, recipe, isSelf } }

local codexFrame, matView, recView, guildView
local matRows, recRows, guildRows = {}, {}, {}

local function SafeGetItemInfo(itemID)
    if C_Item and C_Item.GetItemInfo then return C_Item.GetItemInfo(itemID) end
    return nil
end

local function SafeGetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID, true) or 0 end
    return 0
end

local function SafeGetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(itemID) end
    return 134400
end

local function GetPrice(itemID)
    local ah, vendor = nil, 0
    if C_Item and C_Item.GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, sp = C_Item.GetItemInfo(itemID)
        vendor = sp or 0
    end
    if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then
        local ok, mv = pcall(AucAdvanced.API.GetMarketValue, "item:" .. tostring(itemID))
        if ok and mv and mv > 0 then ah = math.floor(mv) end
    end
    return ah, vendor
end

local function WhisperPlayer(name)
    if not name or name == "" then return end
    if ChatFrameUtil and ChatFrameUtil.SendTell then
        ChatFrameUtil.SendTell(name)
    elseif ChatFrame_SendTell then
        ChatFrame_SendTell(name)
    end
end

-- Build combined recipe list from built-ins + scanned character/alt knownRecipes
local function GetAllKnownRecipesCombined()
    local list = {}
    local seen = {}

    -- 1. Current character cached recipes (from Gold scan)
    local myName = UnitName("player") or "You"
    for profName, recipes in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
        for _, r in ipairs(recipes) do
            local key = profName .. ":" .. string.lower(r.name)
            local mats = {}
            for _, m in ipairs(r.reagents or {}) do
                local mn = SafeGetItemInfo(m.itemID) or ("Item #" .. m.itemID)
                table.insert(mats, { id = m.itemID, name = mn, qty = m.qty })
            end
            seen[key] = {
                name = r.name,
                prof = profName,
                skill = "--",
                source = "Learned",
                mats = mats,
                knownBy = { myName },
            }
            table.insert(list, seen[key])
        end
    end

    -- 2. Merge notable catalog recipes
    for _, nr in ipairs(NOTABLE_RECIPES) do
        local key = nr.prof .. ":" .. string.lower(nr.name)
        if not seen[key] then
            local copy = {
                name = nr.name,
                prof = nr.prof,
                skill = nr.skill,
                source = nr.source,
                mats = nr.mats,
                knownBy = {},
            }
            seen[key] = copy
            table.insert(list, copy)
        else
            seen[key].skill = nr.skill
            seen[key].source = nr.source
        end
    end

    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

-- =========================
-- REFRESH MATERIALS VIEW
-- =========================
local function RefreshMaterialsView()
    if not matView or not matView:IsShown() then return end

    local q = string.lower(strtrim(matSearch or ""))
    local items = {}
    local seenIDs = {}

    for _, m in ipairs(MATERIAL_DB) do
        seenIDs[m.id] = true
        if (matCat == "ALL" or matCat == m.cat) and (q == "" or string.lower(m.name):find(q, 1, true)) then
            table.insert(items, m)
        end
    end

    -- Also include items currently in player's bags matching search
    if matCat == "ALL" or matCat == "BAGS" then
        local maxBags = NUM_BAG_SLOTS or 4
        for bag = 0, maxBags do
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID and not seenIDs[info.itemID] then
                    seenIDs[info.itemID] = true
                    local n = SafeGetItemInfo(info.itemID)
                    if n and (q == "" or string.lower(n):find(q, 1, true)) then
                        table.insert(items, { id = info.itemID, name = n, cat = "BAGS", source = "In your bags" })
                    end
                end
            end
        end
    end

    for _, r in ipairs(matRows) do r:Hide() end
    local y = 0
    for i, mat in ipairs(items) do
        local row = matRows[i]
        if not row then
            row = CreateFrame("Button", nil, matView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(250, 26)
            matRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(18, 18)
            row.icon:SetPoint("LEFT", 6, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
            row.name:SetWidth(160)
            row.name:SetJustifyH("LEFT")
            row.name:SetWordWrap(false)
            row.cnt = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.cnt:SetPoint("RIGHT", -6, 0)
        end
        local isSel = selectedMat and selectedMat.id == mat.id
        ns.UI:ApplyBackdrop(row, isSel and ns.UI.COLORS.active or ns.UI.COLORS.card, isSel and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 6)
        row.icon:SetTexture(SafeGetItemIcon(mat.id))
        row.name:SetText(mat.name)
        local have = SafeGetItemCount(mat.id)
        row.cnt:SetText(have > 0 and ("|cff44dd66" .. have .. "|r") or "0")

        row:SetScript("OnClick", function()
            selectedMat = mat
            RefreshMaterialsView()
        end)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 28
        row:Show()
    end
    matView.scrollChild:SetHeight(math.max(y, 1))

    if not selectedMat and items[1] then selectedMat = items[1] end
    if selectedMat then
        local d = matView.detail
        d.icon:SetTexture(SafeGetItemIcon(selectedMat.id))
        d.title:SetText(selectedMat.name)
        local have = SafeGetItemCount(selectedMat.id)
        local ah, vendor = GetPrice(selectedMat.id)
        d.prices:SetText(string.format(
            "In bags/bank: |cffe6c052%d|r\nVendor: %s   •   AH: %s",
            have, vendor > 0 and ns:FormatMoney(vendor) or "--", ah and ns:FormatMoney(ah) or "--"
        ))
        d.source:SetText("|cffe6c052Where to get it:|r\n" .. (selectedMat.source or "Unknown"))

        -- Find recipes using this material
        local usedIn = {}
        for _, r in ipairs(GetAllKnownRecipesCombined()) do
            for _, m in ipairs(r.mats or {}) do
                if m.id == selectedMat.id then
                    table.insert(usedIn, string.format("• %s (%s, x%d)", r.name, r.prof, m.qty))
                    break
                end
            end
        end
        d.usedIn:SetText("|cffe6c052Used in:|r\n" .. (#usedIn > 0 and table.concat(usedIn, "\n") or "|cff888888No cached recipes matched.|r"))
        d.trackBtn:SetScript("OnClick", function()
            if ns.TrackItem then ns:TrackItem(selectedMat.id, 20) end
        end)
        d.trackBtn:Show()
    end
end

-- =========================
-- REFRESH RECIPES VIEW
-- =========================
local function RefreshRecipesView()
    if not recView or not recView:IsShown() then return end

    local allRec = GetAllKnownRecipesCombined()
    local q = string.lower(strtrim(recSearch or ""))
    local filtered = {}
    for _, r in ipairs(allRec) do
        if (recProf == "ALL" or r.prof == recProf) and (q == "" or string.lower(r.name):find(q, 1, true)) then
            table.insert(filtered, r)
        end
    end

    for _, row in ipairs(recRows) do row:Hide() end
    local y = 0
    for i, r in ipairs(filtered) do
        local row = recRows[i]
        if not row then
            row = CreateFrame("Button", nil, recView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(250, 32)
            recRows[i] = row
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("TOPLEFT", 8, -4)
            row.name:SetWidth(234)
            row.name:SetJustifyH("LEFT")
            row.name:SetWordWrap(false)
            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
        end
        local isSel = selectedRecipe and selectedRecipe.name == r.name and selectedRecipe.prof == r.prof
        ns.UI:ApplyBackdrop(row, isSel and ns.UI.COLORS.active or ns.UI.COLORS.card, isSel and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 6)
        row.name:SetText(r.name)
        row.sub:SetText(r.prof .. (#r.knownBy > 0 and "  |cff44dd66[Known]|r" or ""))
        row:SetScript("OnClick", function()
            selectedRecipe = r
            RefreshRecipesView()
        end)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 34
        row:Show()
    end
    recView.scrollChild:SetHeight(math.max(y, 1))

    if not selectedRecipe and filtered[1] then selectedRecipe = filtered[1] end
    if selectedRecipe then
        local d = recView.detail
        d.title:SetText(selectedRecipe.name)
        d.sub:SetText(string.format("%s (Skill: %s)  •  Source: %s", selectedRecipe.prof, tostring(selectedRecipe.skill), selectedRecipe.source or "Trainer"))
        d.known:SetText(#selectedRecipe.knownBy > 0 and ("|cff44dd66Known by: " .. table.concat(selectedRecipe.knownBy, ", ") .. "|r") or "|cff888888Not yet learned on this character|r")

        local matLines = {}
        for _, m in ipairs(selectedRecipe.mats or {}) do
            local have = SafeGetItemCount(m.id)
            local col = have >= m.qty and "|cff44dd66" or "|cffffffff"
            table.insert(matLines, string.format("• %s: %s%d / %d|r", m.name, col, have, m.qty))
        end
        d.mats:SetText("|cffe6c052Materials:|r\n" .. (#matLines > 0 and table.concat(matLines, "\n") or "--"))

        d.trackBtn:SetScript("OnClick", function()
            if not ns.TrackItem then return end
            for _, m in ipairs(selectedRecipe.mats or {}) do
                ns:TrackItem(m.id, m.qty)
            end
        end)
        d.trackBtn:Show()
    end
end

-- =========================
-- REFRESH GUILD VIEW
-- =========================
local function RefreshGuildView()
    if not guildView or not guildView:IsShown() then return end

    for _, r in ipairs(guildRows) do r:Hide() end
    local y = 0
    for i, res in ipairs(guildResults) do
        local row = guildRows[i]
        if not row then
            row = CreateFrame("Frame", nil, guildView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(640, 30)
            guildRows[i] = row
            row.txt = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.txt:SetPoint("LEFT", 10, 0)
            row.wBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
            row.wBtn:SetSize(80, 20)
            row.wBtn:SetPoint("RIGHT", -8, 0)
            ns.UI:ApplyBackdrop(row.wBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
            local wt = row.wBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            wt:SetPoint("CENTER")
            wt:SetText("Whisper")
        end
        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        row.txt:SetText(string.format("|cffe6c052%s|r knows |cffffffff%s|r  |cffaaaaaa(%s)|r", res.crafter, res.recipe, res.prof))
        row.wBtn:SetShown(not res.isSelf)
        row.wBtn:SetScript("OnClick", function() WhisperPlayer(res.crafter) end)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 34
        row:Show()
    end
    guildView.scrollChild:SetHeight(math.max(y, 1))
    guildView.emptyLabel:SetShown(#guildResults == 0)
end

local function AskMyGuild(query)
    query = strtrim(query or "")
    if query == "" then return end
    guildQuery = query
    wipe(guildResults)

    local lq = string.lower(query)
    local myName = UnitName("player") or "You"
    for profName, list in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
        for _, r in ipairs(list) do
            if string.lower(r.name):find(lq, 1, true) then
                table.insert(guildResults, { crafter = myName .. " (You)", prof = profName, recipe = r.name, isSelf = true })
            end
        end
    end

    if IsInGuild and IsInGuild() and C_ChatInfo and C_ChatInfo.SendAddonMessage then
        pcall(C_ChatInfo.SendAddonMessage, ADDON_PREFIX, "ASK|" .. query, "GUILD")
        guildView.status:SetText("Asked online guildmates running JimJim for '" .. query .. "'...")
    else
        guildView.status:SetText("Searched your cached recipes (not in a guild or addon comm unavailable).")
    end
    RefreshGuildView()
end

-- =========================
-- BUILD CODEX TAB
-- =========================
local function BuildCodexTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    codexFrame = f

    local subBtns = {}
    local function SelectSub(key)
        activeCodexSub = key
        for k, b in pairs(subBtns) do
            if k == key then
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        matView:SetShown(key == "MATERIALS")
        recView:SetShown(key == "RECIPES")
        guildView:SetShown(key == "GUILD")
        if key == "MATERIALS" then RefreshMaterialsView()
        elseif key == "RECIPES" then RefreshRecipesView()
        else RefreshGuildView() end
    end

    local prev
    for _, t in ipairs({
        { key = "MATERIALS", label = "Materials" },
        { key = "RECIPES",   label = "Recipes" },
        { key = "GUILD",     label = "Guild" },
    }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(96, 24)
        if not prev then b:SetPoint("TOPLEFT", 14, -12) else b:SetPoint("LEFT", prev, "RIGHT", 6, 0) end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        b.txt:SetPoint("CENTER")
        b.txt:SetText(t.label)
        b:SetScript("OnClick", function() SelectSub(t.key) end)
        subBtns[t.key] = b
        prev = b
    end

    -- 1. MATERIALS VIEW
    matView = CreateFrame("Frame", nil, f)
    matView:SetPoint("TOPLEFT", 0, -44)
    matView:SetPoint("BOTTOMRIGHT", 0, 0)

    local mSearch = CreateFrame("EditBox", nil, matView, "InputBoxTemplate")
    mSearch:SetSize(180, 20)
    mSearch:SetPoint("TOPLEFT", 16, -4)
    mSearch:SetAutoFocus(false)
    mSearch:SetScript("OnTextChanged", function(self) matSearch = self:GetText() or ""; RefreshMaterialsView() end)
    local mPH = mSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    mPH:SetPoint("LEFT", 4, 0); mPH:SetText("Search materials...")
    mSearch:HookScript("OnTextChanged", function(self) mPH:SetShown((self:GetText() or "") == "") end)

    local prevMC
    for _, cat in ipairs({ "ALL", "Ores", "Stone", "Cloth", "Herbs", "Ench" }) do
        local b = CreateFrame("Button", nil, matView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(56, 20)
        if not prevMC then b:SetPoint("LEFT", mSearch, "RIGHT", 12, 0) else b:SetPoint("LEFT", prevMC, "RIGHT", 4, 0) end
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local bt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        bt:SetPoint("CENTER"); bt:SetText(cat == "ALL" and "All" or cat)
        b:SetScript("OnClick", function() matCat = cat; RefreshMaterialsView() end)
        prevMC = b
    end

    local mScroll = CreateFrame("ScrollFrame", nil, matView, "UIPanelScrollFrameTemplate")
    mScroll:SetPoint("TOPLEFT", 12, -32)
    mScroll:SetPoint("BOTTOMLEFT", 12, 12)
    mScroll:SetWidth(252)
    matView.scrollChild = CreateFrame("Frame", nil, mScroll)
    matView.scrollChild:SetSize(250, 1)
    mScroll:SetScrollChild(matView.scrollChild)

    local md = CreateFrame("Frame", nil, matView, BackdropTemplateMixin and "BackdropTemplate")
    md:SetPoint("TOPLEFT", mScroll, "TOPRIGHT", 28, 0)
    md:SetPoint("BOTTOMRIGHT", -14, 12)
    ns.UI:ApplyBackdrop(md, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)
    md.icon = md:CreateTexture(nil, "ARTWORK"); md.icon:SetSize(32, 32); md.icon:SetPoint("TOPLEFT", 14, -14)
    md.title = md:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); md.title:SetPoint("LEFT", md.icon, "RIGHT", 10, 0)
    md.prices = md:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); md.prices:SetPoint("TOPLEFT", md.icon, "BOTTOMLEFT", 0, -14); md.prices:SetJustifyH("LEFT")
    md.source = md:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); md.source:SetPoint("TOPLEFT", md.prices, "BOTTOMLEFT", 0, -14); md.source:SetWidth(365); md.source:SetJustifyH("LEFT")
    md.usedIn = md:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); md.usedIn:SetPoint("TOPLEFT", md.source, "BOTTOMLEFT", 0, -14); md.usedIn:SetWidth(365); md.usedIn:SetJustifyH("LEFT")
    md.trackBtn = CreateFrame("Button", nil, md, BackdropTemplateMixin and "BackdropTemplate")
    md.trackBtn:SetSize(110, 24); md.trackBtn:SetPoint("TOPRIGHT", -14, -14)
    ns.UI:ApplyBackdrop(md.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local mtt = md.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); mtt:SetPoint("CENTER"); mtt:SetText("Track")
    md.trackBtn:Hide()
    matView.detail = md

    -- 2. RECIPES VIEW
    recView = CreateFrame("Frame", nil, f)
    recView:SetPoint("TOPLEFT", 0, -44)
    recView:SetPoint("BOTTOMRIGHT", 0, 0)
    recView:Hide()

    local rSearch = CreateFrame("EditBox", nil, recView, "InputBoxTemplate")
    rSearch:SetSize(160, 20)
    rSearch:SetPoint("TOPLEFT", 16, -4)
    rSearch:SetAutoFocus(false)
    rSearch:SetScript("OnTextChanged", function(self) recSearch = self:GetText() or ""; RefreshRecipesView() end)
    local rPH = rSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    rPH:SetPoint("LEFT", 4, 0); rPH:SetText("Search recipes...")
    rSearch:HookScript("OnTextChanged", function(self) rPH:SetShown((self:GetText() or "") == "") end)

    local prevRP
    for _, p in ipairs({
        { k = "ALL", l = "All" }, { k = "Engineering", l = "Eng" }, { k = "Blacksmithing", l = "BS" },
        { k = "Cooking", l = "Cook" }, { k = "Alchemy", l = "Alch" }, { k = "Enchanting", l = "Ench" },
        { k = "Tailoring", l = "Tailor" }, { k = "Leatherworking", l = "LW" },
    }) do
        local b = CreateFrame("Button", nil, recView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(48, 20)
        if not prevRP then b:SetPoint("LEFT", rSearch, "RIGHT", 10, 0) else b:SetPoint("LEFT", prevRP, "RIGHT", 4, 0) end
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local bt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        bt:SetPoint("CENTER"); bt:SetText(p.l)
        b:SetScript("OnClick", function() recProf = p.k; RefreshRecipesView() end)
        prevRP = b
    end

    local rScroll = CreateFrame("ScrollFrame", nil, recView, "UIPanelScrollFrameTemplate")
    rScroll:SetPoint("TOPLEFT", 12, -32)
    rScroll:SetPoint("BOTTOMLEFT", 12, 12)
    rScroll:SetWidth(252)
    recView.scrollChild = CreateFrame("Frame", nil, rScroll)
    recView.scrollChild:SetSize(250, 1)
    rScroll:SetScrollChild(recView.scrollChild)

    local rd = CreateFrame("Frame", nil, recView, BackdropTemplateMixin and "BackdropTemplate")
    rd:SetPoint("TOPLEFT", rScroll, "TOPRIGHT", 28, 0)
    rd:SetPoint("BOTTOMRIGHT", -14, 12)
    ns.UI:ApplyBackdrop(rd, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)
    rd.title = rd:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); rd.title:SetPoint("TOPLEFT", 14, -14); rd.title:SetWidth(260); rd.title:SetJustifyH("LEFT")
    rd.sub = rd:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.sub:SetPoint("TOPLEFT", rd.title, "BOTTOMLEFT", 0, -6); rd.sub:SetWidth(365); rd.sub:SetJustifyH("LEFT")
    rd.known = rd:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.known:SetPoint("TOPLEFT", rd.sub, "BOTTOMLEFT", 0, -10)
    rd.mats = rd:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.mats:SetPoint("TOPLEFT", rd.known, "BOTTOMLEFT", 0, -14); rd.mats:SetWidth(365); rd.mats:SetJustifyH("LEFT")
    rd.trackBtn = CreateFrame("Button", nil, rd, BackdropTemplateMixin and "BackdropTemplate")
    rd.trackBtn:SetSize(120, 24); rd.trackBtn:SetPoint("TOPRIGHT", -14, -14)
    ns.UI:ApplyBackdrop(rd.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local rtt = rd.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); rtt:SetPoint("CENTER"); rtt:SetText("Track materials")
    rd.trackBtn:Hide()
    recView.detail = rd

    -- 3. GUILD VIEW
    guildView = CreateFrame("Frame", nil, f)
    guildView:SetPoint("TOPLEFT", 0, -44)
    guildView:SetPoint("BOTTOMRIGHT", 0, 0)
    guildView:Hide()

    local gBox = CreateFrame("EditBox", nil, guildView, "InputBoxTemplate")
    gBox:SetSize(280, 20)
    gBox:SetPoint("TOPLEFT", 16, -6)
    gBox:SetAutoFocus(false)
    gBox:SetScript("OnEnterPressed", function(self) AskMyGuild(self:GetText()) end)
    local gPH = gBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    gPH:SetPoint("LEFT", 4, 0); gPH:SetText("Recipe name (e.g. Mithril Spurs)...")
    gBox:HookScript("OnTextChanged", function(self) gPH:SetShown((self:GetText() or "") == "") end)

    local askBtn = CreateFrame("Button", nil, guildView, BackdropTemplateMixin and "BackdropTemplate")
    askBtn:SetSize(110, 22)
    askBtn:SetPoint("LEFT", gBox, "RIGHT", 10, 0)
    ns.UI:ApplyBackdrop(askBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local at = askBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); at:SetPoint("CENTER"); at:SetText("Ask my guild")
    askBtn:SetScript("OnClick", function() AskMyGuild(gBox:GetText()) end)

    guildView.status = guildView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    guildView.status:SetPoint("TOPLEFT", 14, -34)
    guildView.status:SetText("Search your own characters + online guildmates running JimJim.")

    local gScroll = CreateFrame("ScrollFrame", nil, guildView, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 12, -56)
    gScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    guildView.scrollChild = CreateFrame("Frame", nil, gScroll)
    guildView.scrollChild:SetSize(640, 1)
    gScroll:SetScrollChild(guildView.scrollChild)

    guildView.emptyLabel = guildView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    guildView.emptyLabel:SetPoint("CENTER", gScroll, "CENTER", 0, 20)
    guildView.emptyLabel:SetText("Type a recipe name above and click Ask my guild.")
    guildView.emptyLabel:SetTextColor(0.7, 0.7, 0.7)

    SelectSub("MATERIALS")
    f:SetScript("OnShow", function() SelectSub(activeCodexSub) end)
    return f
end

-- =========================
-- ADDON COMM LISTENER (GUILD)
-- =========================
local commFrame = CreateFrame("Frame")
commFrame:SetScript("OnEvent", function(_, event, prefix, msg, channel, sender)
    if event ~= "CHAT_MSG_ADDON" or prefix ~= ADDON_PREFIX then return end
    if not Codex._enabled then return end
    if issecretvalue and (issecretvalue(msg) or issecretvalue(sender)) then return end
    if not msg then return end

    local senderShort = Ambiguate and Ambiguate(sender or "", "short") or (sender or "")
    local me = UnitName("player") or ""
    if senderShort == me then return end

    local cmd, arg1, arg2 = strsplit("|", msg, 3)
    if cmd == "ASK" and arg1 then
        local lq = string.lower(strtrim(arg1))
        for profName, list in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
            for _, r in ipairs(list) do
                if string.lower(r.name):find(lq, 1, true) then
                    if C_ChatInfo and C_ChatInfo.SendAddonMessage then
                        pcall(C_ChatInfo.SendAddonMessage, ADDON_PREFIX, "ANS|" .. r.name .. "|" .. profName, "GUILD")
                    end
                    return
                end
            end
        end
    elseif cmd == "ANS" and arg1 and arg2 then
        table.insert(guildResults, { crafter = senderShort, recipe = arg1, prof = arg2, isSelf = false })
        if guildView and guildView:IsShown() then RefreshGuildView() end
    end
end)

function Codex:OnEnable()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, ADDON_PREFIX)
    end
    commFrame:RegisterEvent("CHAT_MSG_ADDON")
    ns:RegisterTab("Codex", BuildCodexTab, function()
        if activeCodexSub == "MATERIALS" then RefreshMaterialsView()
        elseif activeCodexSub == "RECIPES" then RefreshRecipesView()
        else RefreshGuildView() end
    end)
end

function Codex:OnDisable()
    commFrame:UnregisterAllEvents()
end