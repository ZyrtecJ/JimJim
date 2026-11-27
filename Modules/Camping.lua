local _, ns = ...

local Camping = ns:RegisterModule("Camping", {
    name = "Camping & Favor",
    description = "WoW Forever Merchant's Favor, Waylaid Crate bundle scanner, reputation, and Camping blueprints",
})

local CAMPING_BLUEPRINTS = {
    { name = "Basic Campfire Kit",    prof = "Cooking",        skill = 1,   source = "Trained / Default (Simple Wood + Flint & Tinder)", effect = "Restores HP/Spirit & allows cooking anywhere." },
    { name = "Journeyman Campfire",   prof = "Cooking",        skill = 100, source = "Drop: Lord Serpentis (Wailing Caverns)",            effect = "Upgraded campfire with stronger cooking buffs." },
    { name = "Sharpening Wheel",      prof = "Blacksmithing",  skill = 20,  source = "Quest: Camping 101",                                effect = "Deployable sharpening station at camp." },
    { name = "Anvil",                 prof = "Blacksmithing",  skill = 140, source = "Drop: Gilnid (The Deadmines)",                      effect = "Portable Anvil (5 Bronze Bar, 2 Coarse Grinding Stone, 2 Medium Leather)." },
    { name = "Master Forge",          prof = "Blacksmithing",  skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "Full portable Forge & Anvil for high-tier smithing." },
    { name = "Lodestone",             prof = "Mining",         skill = 20,  source = "Quest: Camping 101",                                effect = "Camping utility for miners." },
    { name = "Rock Garden",           prof = "Mining",         skill = 140, source = "Drop: Relic Guardian (Wetlands Excavation Site)",    effect = "Deployable ore/gem camp feature." },
    { name = "Molten Foundry",        prof = "Mining",         skill = 240, source = "Drop: Blackrock Depths",                            effect = "Portable smelting foundry." },
    { name = "Reagent Bot",           prof = "Engineering",    skill = 20,  source = "Quest: Camping 101",                                effect = "Sells basic crafting reagents at camp." },
    { name = "Repair Bot",            prof = "Engineering",    skill = 140, source = "Drop / Schematic",                                  effect = "Allows party members to repair gear at camp." },
    { name = "Anarchist's Workbench", prof = "Engineering",    skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "Advanced portable engineering workbench." },
    { name = "Enchanted Lute",        prof = "Enchanting",     skill = 20,  source = "Quest: Camping 101",                                effect = "Ambient music / buff at camp." },
    { name = "Arcane Salvager",       prof = "Enchanting",     skill = 140, source = "Drop: Shade of the Archmage (City of Dalaran)",     effect = "Camp enchanting utility." },
    { name = "Arcane Forge",          prof = "Enchanting",     skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "High-tier enchanting station at camp." },
    { name = "Mana Well",             prof = "Alchemy",        skill = 20,  source = "Quest: Camping 101",                                effect = "Regenerates mana around camp." },
    { name = "Fermenter",             prof = "Alchemy",        skill = 140, source = "Drop: Dungeon Bosses",                              effect = "Portable brewing station." },
    { name = "Alchemy Laboratory",    prof = "Alchemy",        skill = 240, source = "Drop: Scholomance / High-level Dungeons",           effect = "Portable Alchemy Lab for Flasks." },
    { name = "Incense Candle",        prof = "Herbalism",      skill = 20,  source = "Quest: Camping 101",                                effect = "Soothing camp aura." },
    { name = "Greenhouse",            prof = "Herbalism",      skill = 140, source = "Drop: Shadetooth (Wetlands Excavation Site)",        effect = "Grow herbs at camp." },
    { name = "Seed Hybridizer",       prof = "Herbalism",      skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "Advanced herb cultivation." },
    { name = "Camp Tent",             prof = "Leatherworking", skill = 20,  source = "Quest: Camping 101",                                effect = "Grants accelerated Rested XP while resting at camp." },
    { name = "Tanning Rack",          prof = "Leatherworking", skill = 140, source = "Drop: Dungeon Bosses",                              effect = "Portable leatherworking rack." },
    { name = "Sewing Machine",        prof = "Leatherworking", skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "Advanced portable LW station." },
    { name = "Faction Banner",        prof = "Tailoring",      skill = 20,  source = "Quest: Camping 101",                                effect = "Displays your faction banner at camp." },
    { name = "Spinning Wheel",        prof = "Tailoring",      skill = 140, source = "Drop: Unstable Sentinel (City of Dalaran)",         effect = "Portable bolt-spinning station." },
    { name = "Loom",                  prof = "Tailoring",      skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "Advanced tailoring station." },
    { name = "Camp Chair",            prof = "Skinning",       skill = 20,  source = "Quest: Camping 101",                                effect = "Placeable chair for resting at camp." },
    { name = "Field Guide",           prof = "Skinning",       skill = 140, source = "Drop: Lady Anacondra (Wailing Caverns)",            effect = "Skinning camp bonus." },
    { name = "Trapper's Workbench",   prof = "Skinning",       skill = 240, source = "Drop: High-level Dungeon Bosses",                   effect = "Advanced skinning camp station." },
}

local FAVOR_REWARDS = {
    { name = "Apprentice Supply Recipes (e.g. Pattern: Silky Boots)", prof = "All Professions", cost = 30, reqRep = "Friendly", note = "Early leveling & craftable gear patterns from your Supply Vendor." },
    { name = "12-Slot / 14-Slot Supply Bag",                          prof = "All",             cost = 40, reqRep = "Honored",  note = "Extra bag space unlocked via Supply Logistics." },
    { name = "Journeyman / Artisan Recipes (e.g. Fiery Sandals)",     prof = "All Professions", cost = 90, reqRep = "Honored",  note = "Powerful mid-to-late leveling BoE/BoP profession recipes." },
    { name = "Reins of the Pack Kodo & Supply Mounts / Pets",         prof = "Cosmetic / Mount",cost = 150,reqRep = "Revered",  note = "Unique Supply faction mount, tabard, and companion pet." },
    { name = "Endgame Supply Schematics & Recipes",                   prof = "All Professions", cost = 120,reqRep = "Exalted",  note = "Top-tier endgame profession patterns." },
}

local activeCampSub = "SUPPLIES"
local activeFavorTab = "CRATES"
local campFilter = "ALL"
local campSearch = ""

local campFrame, suppliesView, blueprintView
local crateRows, favorRows, bpRows = {}, {}, {}

local function GetMyProfSkillMap()
    local map = {}
    if not (GetProfessions and GetProfessionInfo) then return map end
    for i = 1, 6 do
        local idx = select(i, GetProfessions())
        if idx then
            local name, _, skill = GetProfessionInfo(idx)
            if name then map[name] = skill or 0 end
        end
    end
    return map
end

local function GetMerchantsFavorCount()
    if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize and C_CurrencyInfo.GetCurrencyListInfo then
        local okSize, size = pcall(C_CurrencyInfo.GetCurrencyListSize)
        if okSize and size then
            for i = 1, size do
                local okInfo, info = pcall(C_CurrencyInfo.GetCurrencyListInfo, i)
                if okInfo and info and info.name and string.lower(info.name):find("favor", 1, true) then
                    return info.quantity or 0
                end
            end
        end
    end
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local item = C_Container.GetContainerItemInfo(bag, slot)
            if item and item.itemID and C_Item and C_Item.GetItemInfo then
                local n = C_Item.GetItemInfo(item.itemID)
                if n and string.lower(n):find("merchant's favor", 1, true) then
                    return C_Item.GetItemCount(item.itemID, true) or 0
                end
            end
        end
    end
    return 0
end

local function GetSupplyReputation()
    local isHorde = (UnitFactionGroup and UnitFactionGroup("player") == "Horde")
    local targetName = isHorde and "durotar supply" or "azeroth commerce"
    local displayFaction = isHorde and "Durotar Supply and Logistics" or "Azeroth Commerce Authority"
    local npcHint = isHorde
        and "NPC: Dokimi (The Barrens 50.1, 29.4 - West of Crossroads)"
        or  "NPC: Marcy Baker (Redridge 9.7, 71.0 - Three Corners)"

    if C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetFactionDataByIndex then
        local okN, n = pcall(C_Reputation.GetNumFactions)
        if okN and n then
            for i = 1, n do
                local okD, data = pcall(C_Reputation.GetFactionDataByIndex, i)
                if okD and data and data.name and string.lower(data.name):find(targetName, 1, true) then
                    local standingLabel = _G["FACTION_STANDING_LABEL" .. (data.reaction or 4)] or "Neutral"
                    local cur = (data.currentStanding or 0) - (data.currentReactionThreshold or 0)
                    local max = math.max(1, (data.nextReactionThreshold or 3000) - (data.currentReactionThreshold or 0))
                    return data.name, standingLabel, cur, max, npcHint
                end
            end
        end
    end
    return displayFaction, "Neutral", 0, 3000, npcHint
end

local function ParseCrateTooltip(bag, slot)
    local lines = {}
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then return lines end
    local ok, tt = pcall(C_TooltipInfo.GetBagItem, bag, slot)
    if not ok or not tt or not tt.lines then return lines end

    for idx, line in ipairs(tt.lines) do
        local txt = line.leftText
        if idx > 1 and txt and txt ~= "" then
            local lt = string.lower(txt)
            if not lt:find("soulbound", 1, true) and not lt:find("use:", 1, true) and not lt:find("unique", 1, true) then
                -- Try parsing "10x Copper Bar" or "Copper Bar x10" or "10 Copper Bar"
                local qty, itemName = txt:match("(%d+)%s*[xX]?%s+(.+)")
                if not qty then
                    itemName, qty = txt:match("(.+)%s+[xX](%d+)")
                end
                local parsedID, have, ah = nil, nil, nil
                if itemName and C_Item and C_Item.GetItemInfo then
                    itemName = strtrim(itemName:gsub("[%.%(%)]", ""))
                    local _, link = C_Item.GetItemInfo(itemName)
                    if link then
                        parsedID = tonumber(link:match("item:(%d+)"))
                        if parsedID then
                            have = C_Item.GetItemCount(parsedID, true) or 0
                            if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then
                                local okP, mv = pcall(AucAdvanced.API.GetMarketValue, link)
                                if okP and mv and mv > 0 then ah = math.floor(mv) * (tonumber(qty) or 1) end
                            end
                        end
                    end
                end
                table.insert(lines, {
                    raw = txt,
                    itemID = parsedID,
                    qty = tonumber(qty) or 1,
                    have = have,
                    ahTotal = ah,
                })
            end
        end
    end
    return lines
end

local function ScanWaylaidCratesInBags()
    local crates = {}
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and C_Item and C_Item.GetItemInfo then
                local name = C_Item.GetItemInfo(info.itemID)
                if name then
                    local lname = string.lower(name)
                    if lname:find("waylaid", 1, true) or lname:find("supply crate", 1, true) or lname:find("sealed crate", 1, true) then
                        table.insert(crates, {
                            bag = bag,
                            slot = slot,
                            itemID = info.itemID,
                            name = name,
                            link = info.hyperlink,
                            icon = info.iconFileID,
                            count = info.stackCount or 1,
                            bundles = ParseCrateTooltip(bag, slot),
                        })
                    end
                end
            end
        end
    end
    return crates
end

-- =========================
-- REFRESH VIEWS
-- =========================
local function RefreshSuppliesView()
    if not suppliesView or not suppliesView:IsShown() then return end

    local favor = GetMerchantsFavorCount()
    suppliesView.favorVal:SetText(tostring(favor))

    local facName, standing, cur, max, npcHint = GetSupplyReputation()
    suppliesView.repTitle:SetText(string.format("%s   |cffe6c052%s (%d / %d)|r", facName, standing, cur, max))
    suppliesView.repNpc:SetText(npcHint)
    suppliesView.repBar:SetMinMaxValues(0, max)
    suppliesView.repBar:SetValue(math.max(0, math.min(cur, max)))

    suppliesView.cratesBox:SetShown(activeFavorTab == "CRATES")
    suppliesView.spendBox:SetShown(activeFavorTab == "SPEND")

    if activeFavorTab == "CRATES" then
        local crates = ScanWaylaidCratesInBags()
        for _, r in ipairs(crateRows) do r:Hide() end
        local y = 0
        for i, c in ipairs(crates) do
            local row = crateRows[i]
            if not row then
                row = CreateFrame("Frame", nil, suppliesView.cratesChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(630, 58)
                crateRows[i] = row
                row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(24, 24); row.icon:SetPoint("TOPLEFT", 10, -10)
                row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 4)
                row.details = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.details:SetPoint("TOPLEFT", row.icon, "BOTTOMLEFT", 0, -4); row.details:SetWidth(520); row.details:SetJustifyH("LEFT")
                row.trackBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
                row.trackBtn:SetSize(74, 22); row.trackBtn:SetPoint("TOPRIGHT", -10, -10)
                ns.UI:ApplyBackdrop(row.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
                local tt = row.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); tt:SetPoint("CENTER"); tt:SetText("Track")
            end
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            row.icon:SetTexture(c.icon or 134400)
            row.name:SetText(c.name .. (c.count > 1 and (" x" .. c.count) or ""))

            local summaryLines = {}
            local firstTrackable = nil
            for _, b in ipairs(c.bundles or {}) do
                if b.itemID and not firstTrackable then firstTrackable = b end
                local extra = ""
                if b.have ~= nil then
                    extra = string.format(" [%s%d/%d|r]", b.have >= b.qty and "|cff44dd66" or "|cffffffff", b.have, b.qty)
                end
                if b.ahTotal then
                    extra = extra .. " (" .. ns:FormatMoney(b.ahTotal) .. ")"
                end
                table.insert(summaryLines, b.raw .. extra)
            end
            row.details:SetText(#summaryLines > 0 and table.concat(summaryLines, "   •   ") or "Hover crate to inspect required items.")

            row.trackBtn:SetShown(firstTrackable ~= nil)
            if firstTrackable then
                row.trackBtn:SetScript("OnClick", function()
                    if ns.TrackItem then ns:TrackItem(firstTrackable.itemID, firstTrackable.qty) end
                end)
            end

            local h = math.max(52, 34 + (row.details:GetStringHeight() or 14) + 10)
            row:SetHeight(h)
            row:EnableMouse(true)
            row:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if c.link then GameTooltip:SetHyperlink(c.link) else GameTooltip:SetItemByID(c.itemID) end
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
            y = y + h + 6; row:Show()
        end
        suppliesView.cratesChild:SetHeight(math.max(y, 1))
        suppliesView.cratesEmpty:SetShown(#crates == 0)
    else
        for _, r in ipairs(favorRows) do r:Hide() end
        local y = 0
        for i, item in ipairs(FAVOR_REWARDS) do
            local row = favorRows[i]
            if not row then
                row = CreateFrame("Frame", nil, suppliesView.spendChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(630, 44)
                favorRows[i] = row
                row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.name:SetPoint("TOPLEFT", 10, -8)
                row.note = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.note:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4)
                row.cost = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.cost:SetPoint("RIGHT", -12, 0)
            end
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            row.name:SetText(string.format("%s  |cffaaaaaa(%s • Req: %s)|r", item.name, item.prof, item.reqRep))
            row.note:SetText(item.note)
            local canAfford = favor >= item.cost
            row.cost:SetText(string.format("%s%d Favor|r", canAfford and "|cff44dd66" or "|cffffcc33", item.cost))
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
            y = y + 48; row:Show()
        end
        suppliesView.spendChild:SetHeight(math.max(y, 1))
    end
end

local function RefreshBlueprintsView()
    if not blueprintView or not blueprintView:IsShown() then return end

    local myProfs = GetMyProfSkillMap()
    local q = string.lower(strtrim(campSearch or ""))

    for k, b in pairs(blueprintView.filterBtns or {}) do
        if k == campFilter then
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            b.txt:SetTextColor(0.82, 0.82, 0.82)
        end
    end

    local filtered = {}
    for _, bp in ipairs(CAMPING_BLUEPRINTS) do
        local matchFilter = (campFilter == "ALL")
                         or (campFilter == "MINE" and myProfs[bp.prof] ~= nil)
                         or (campFilter == bp.prof)
        local matchSearch = (q == "") or string.lower(bp.name):find(q, 1, true) or string.lower(bp.prof):find(q, 1, true) or string.lower(bp.source):find(q, 1, true)
        if matchFilter and matchSearch then
            table.insert(filtered, bp)
        end
    end

    for _, r in ipairs(bpRows) do r:Hide() end
    local y = 0
    for i, bp in ipairs(filtered) do
        local row = bpRows[i]
        if not row then
            row = CreateFrame("Frame", nil, blueprintView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(650, 48)
            bpRows[i] = row
            row.title = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.title:SetPoint("TOPLEFT", 10, -8)
            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.sub:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -4)
            row.status = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.status:SetPoint("RIGHT", -12, 0)
        end
        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        local mySkill = myProfs[bp.prof]
        local hasSkill = mySkill and mySkill >= bp.skill

        row.title:SetText(string.format("%s   |cffaaaaaa(%s %d)|r", bp.name, bp.prof, bp.skill))
        row.sub:SetText(bp.source .. "  •  " .. bp.effect)
        if mySkill then
            row.status:SetText(hasSkill and "|cff44dd66Can Use|r" or string.format("|cffffcc33Need %d %s|r", bp.skill, bp.prof))
        else
            row.status:SetText("|cff888888" .. bp.prof .. "|r")
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 52
        row:Show()
    end
    blueprintView.scrollChild:SetHeight(math.max(y, 1))
end

-- =========================
-- BUILD CAMPING TAB
-- =========================
local function BuildCampingTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    campFrame = f

    local subBtns = {}
    local function SelectSub(key)
        activeCampSub = key
        for k, b in pairs(subBtns) do
            if k == key then
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        suppliesView:SetShown(key == "SUPPLIES")
        blueprintView:SetShown(key == "CAMPING")
        if key == "SUPPLIES" then RefreshSuppliesView() else RefreshBlueprintsView() end
    end

    local b1 = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    b1:SetSize(130, 24); b1:SetPoint("TOPLEFT", 14, -12)
    b1.txt = b1:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b1.txt:SetPoint("CENTER"); b1.txt:SetText("Supplies & Favor")
    b1:SetScript("OnClick", function() SelectSub("SUPPLIES") end)
    subBtns["SUPPLIES"] = b1

    local b2 = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    b2:SetSize(110, 24); b2:SetPoint("LEFT", b1, "RIGHT", 6, 0)
    b2.txt = b2:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b2.txt:SetPoint("CENTER"); b2.txt:SetText("Camping")
    b2:SetScript("OnClick", function() SelectSub("CAMPING") end)
    subBtns["CAMPING"] = b2

    -- 1. SUPPLIES & FAVOR VIEW
    suppliesView = CreateFrame("Frame", nil, f)
    suppliesView:SetPoint("TOPLEFT", 0, -44)
    suppliesView:SetPoint("BOTTOMRIGHT", 0, 0)

    local favCard = CreateFrame("Frame", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
    favCard:SetPoint("TOPLEFT", 14, -4); favCard:SetSize(180, 68)
    ns.UI:ApplyBackdrop(favCard, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local fLbl = favCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); fLbl:SetPoint("TOPLEFT", 12, -10); fLbl:SetText("MERCHANT'S FAVOR")
    suppliesView.favorVal = favCard:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); suppliesView.favorVal:SetPoint("TOPLEFT", fLbl, "BOTTOMLEFT", 0, -6)

    local repCard = CreateFrame("Frame", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
    repCard:SetPoint("LEFT", favCard, "RIGHT", 10, 0); repCard:SetSize(480, 68)
    ns.UI:ApplyBackdrop(repCard, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    suppliesView.repTitle = repCard:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); suppliesView.repTitle:SetPoint("TOPLEFT", 12, -10)
    suppliesView.repBar = CreateFrame("StatusBar", nil, repCard)
    suppliesView.repBar:SetPoint("TOPLEFT", 12, -30); suppliesView.repBar:SetSize(456, 8)
    suppliesView.repBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8"); suppliesView.repBar:SetStatusBarColor(0.85, 0.65, 0.20)
    local rbg = suppliesView.repBar:CreateTexture(nil, "BACKGROUND"); rbg:SetAllPoints(); rbg:SetColorTexture(0.05, 0.05, 0.05, 0.9)
    suppliesView.repNpc = repCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); suppliesView.repNpc:SetPoint("BOTTOMLEFT", 12, 8)

    local cTab = CreateFrame("Button", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
    cTab:SetSize(140, 22); cTab:SetPoint("TOPLEFT", favCard, "BOTTOMLEFT", 0, -12)
    ns.UI:ApplyBackdrop(cTab, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
    local cTabT = cTab:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); cTabT:SetPoint("CENTER"); cTabT:SetText("Crates in your bags")

    local sTab = CreateFrame("Button", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
    sTab:SetSize(140, 22); sTab:SetPoint("LEFT", cTab, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(sTab, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local sTabT = sTab:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); sTabT:SetPoint("CENTER"); sTabT:SetText("Spend your favor")

    cTab:SetScript("OnClick", function()
        activeFavorTab = "CRATES"
        ns.UI:ApplyBackdrop(cTab, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
        ns.UI:ApplyBackdrop(sTab, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        RefreshSuppliesView()
    end)
    sTab:SetScript("OnClick", function()
        activeFavorTab = "SPEND"
        ns.UI:ApplyBackdrop(sTab, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
        ns.UI:ApplyBackdrop(cTab, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        RefreshSuppliesView()
    end)

    suppliesView.cratesBox = CreateFrame("Frame", nil, suppliesView)
    suppliesView.cratesBox:SetPoint("TOPLEFT", 14, -114); suppliesView.cratesBox:SetPoint("BOTTOMRIGHT", -14, 14)
    local crScroll = CreateFrame("ScrollFrame", nil, suppliesView.cratesBox, "UIPanelScrollFrameTemplate")
    crScroll:SetPoint("TOPLEFT", 0, 0); crScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    suppliesView.cratesChild = CreateFrame("Frame", nil, crScroll); suppliesView.cratesChild:SetSize(630, 1); crScroll:SetScrollChild(suppliesView.cratesChild)
    suppliesView.cratesEmpty = suppliesView.cratesBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    suppliesView.cratesEmpty:SetPoint("CENTER", 0, 20)
    suppliesView.cratesEmpty:SetText("No Waylaid / Supply Crates in your bags right now.\nLoot one in the world and fill ONE bundle inside to earn Merchant's Favor!")
    suppliesView.cratesEmpty:SetTextColor(0.7, 0.7, 0.7)

    suppliesView.spendBox = CreateFrame("Frame", nil, suppliesView)
    suppliesView.spendBox:SetPoint("TOPLEFT", 14, -114); suppliesView.spendBox:SetPoint("BOTTOMRIGHT", -14, 14)
    suppliesView.spendBox:Hide()
    local spScroll = CreateFrame("ScrollFrame", nil, suppliesView.spendBox, "UIPanelScrollFrameTemplate")
    spScroll:SetPoint("TOPLEFT", 0, 0); spScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    suppliesView.spendChild = CreateFrame("Frame", nil, spScroll); suppliesView.spendChild:SetSize(630, 1); spScroll:SetScrollChild(suppliesView.spendChild)

    -- 2. CAMPING BLUEPRINTS VIEW
    blueprintView = CreateFrame("Frame", nil, f)
    blueprintView:SetPoint("TOPLEFT", 0, -44)
    blueprintView:SetPoint("BOTTOMRIGHT", 0, 0)
    blueprintView:Hide()
    blueprintView.filterBtns = {}

    local bSearch = CreateFrame("EditBox", nil, blueprintView, "InputBoxTemplate")
    bSearch:SetSize(220, 20); bSearch:SetPoint("TOPLEFT", 16, -4); bSearch:SetAutoFocus(false)
    bSearch:SetScript("OnTextChanged", function(self) campSearch = self:GetText() or ""; RefreshBlueprintsView() end)
    local bPH = bSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); bPH:SetPoint("LEFT", 4, 0); bPH:SetText("Search blueprints or drops...")
    bSearch:HookScript("OnTextChanged", function(self) bPH:SetShown((self:GetText() or "") == "") end)

    local prevCF
    for _, tab in ipairs({
        { k = "ALL",            l = "All" },
        { k = "MINE",           l = "My Profs" },
        { k = "Blacksmithing",  l = "BS" },
        { k = "Engineering",    l = "Eng" },
        { k = "Mining",         l = "Mining" },
        { k = "Cooking",        l = "Cook" },
        { k = "Alchemy",        l = "Alch" },
        { k = "Enchanting",     l = "Ench" },
        { k = "Herbalism",      l = "Herb" },
        { k = "Leatherworking", l = "LW" },
        { k = "Tailoring",      l = "Tailor" },
        { k = "Skinning",       l = "Skin" },
    }) do
        local b = CreateFrame("Button", nil, blueprintView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(20)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(tab.l)
        b:SetWidth((b.txt:GetStringWidth() or 32) + 14)
        if not prevCF then b:SetPoint("TOPLEFT", 14, -30) else b:SetPoint("LEFT", prevCF, "RIGHT", 4, 0) end
        b:SetScript("OnClick", function() campFilter = tab.k; RefreshBlueprintsView() end)
        blueprintView.filterBtns[tab.k] = b
        prevCF = b
    end

    local bpScroll = CreateFrame("ScrollFrame", nil, blueprintView, "UIPanelScrollFrameTemplate")
    bpScroll:SetPoint("TOPLEFT", 12, -58); bpScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    blueprintView.scrollChild = CreateFrame("Frame", nil, bpScroll); blueprintView.scrollChild:SetSize(650, 1); bpScroll:SetScrollChild(blueprintView.scrollChild)

    SelectSub("SUPPLIES")
    f:SetScript("OnShow", function() SelectSub(activeCampSub) end)
    return f
end

local bagEv = CreateFrame("Frame")
bagEv:SetScript("OnEvent", function()
    if Camping._enabled and suppliesView and suppliesView:IsShown() then
        RefreshSuppliesView()
    end
end)

function Camping:OnEnable()
    bagEv:RegisterEvent("BAG_UPDATE_DELAYED")
    bagEv:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
    ns:RegisterTab("Camping", BuildCampingTab, function()
        if activeCampSub == "SUPPLIES" then RefreshSuppliesView() else RefreshBlueprintsView() end
    end)
end

function Camping:OnDisable()
    bagEv:UnregisterAllEvents()
end