local _, ns = ...

local Alts = ns:RegisterModule("Alts", {
    name = "Alts & Cooldowns",
    description = "Account-wide character tracker, profession matrix, auto-mailer, and profession cooldowns",
})

local activeAltSub = "CHARACTERS"
local activeCdSub = "TRACKER"
local altsFrame, charsView, profsView, sendView, cdFrame, cdTrackerView, cdGuideView
local charRows, profMatrixRows, sendRows, cdRows, cdGuideRows = {}, {}, {}, {}, {}

local KNOWN_COOLDOWNS = {
    -- Alchemy Transmutes
    { key = "arcanite",        label = "Transmute: Arcanite",              spellID = 17187, iconItemID = 12360, prof = "Alchemy",        cdText = "47h",  skill = 275, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris - 5g)", mats = { { id = 12359, name = "Thorium Bar", qty = 1 }, { id = 12363, name = "Arcane Crystal", qty = 1 } } },
    { key = "undeath_water",   label = "Transmute: Undeath to Water",      spellID = 17565, iconItemID = 7080,  prof = "Alchemy",        cdText = "24h",  skill = 275, source = "World Drop Recipe (AH)", mats = { { id = 12808, name = "Essence of Undeath", qty = 1 } } },
    { key = "water_air",       label = "Transmute: Water to Air",          spellID = 17562, iconItemID = 7082,  prof = "Alchemy",        cdText = "24h",  skill = 275, source = "Vendor: Magnus Frostwake (Caer Darrow, WPL)", mats = { { id = 7080, name = "Essence of Water", qty = 1 } } },
    { key = "air_fire",        label = "Transmute: Air to Fire",           spellID = 17559, iconItemID = 7078,  prof = "Alchemy",        cdText = "24h",  skill = 275, source = "Vendor: Argent Quartermaster (AD Honored)", mats = { { id = 7082, name = "Essence of Air", qty = 1 } } },
    { key = "earth_water",     label = "Transmute: Earth to Water",        spellID = 17561, iconItemID = 7080,  prof = "Alchemy",        cdText = "24h",  skill = 275, source = "Vendor: Meilosh (Felwood - Timbermaw Friendly)", mats = { { id = 7076, name = "Essence of Earth", qty = 1 } } },
    { key = "fire_earth",      label = "Transmute: Fire to Earth",         spellID = 17560, iconItemID = 7076,  prof = "Alchemy",        cdText = "24h",  skill = 275, source = "Vendor: Plugger Spazzring (Blackrock Depths)", mats = { { id = 7078, name = "Essence of Fire", qty = 1 } } },
    { key = "earth_life",      label = "Transmute: Earth to Life",         spellID = 17563, iconItemID = 12803, prof = "Alchemy",        cdText = "24h",  skill = 275, source = "World Drop Recipe (AH)", mats = { { id = 7076, name = "Essence of Earth", qty = 1 } } },
    { key = "life_earth",      label = "Transmute: Life to Earth",         spellID = 17564, iconItemID = 7076,  prof = "Alchemy",        cdText = "24h",  skill = 275, source = "World Drop Recipe (AH)", mats = { { id = 12803, name = "Living Essence", qty = 1 } } },
    { key = "water_undeath",   label = "Transmute: Water to Undeath",      spellID = 17566, iconItemID = 12808, prof = "Alchemy",        cdText = "24h",  skill = 275, source = "World Drop Recipe (AH)", mats = { { id = 7080, name = "Essence of Water", qty = 1 } } },
    { key = "mithril_true",    label = "Transmute: Mithril to Truesilver", spellID = 11480, iconItemID = 6037,  prof = "Alchemy",        cdText = "1h",   skill = 225, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris - can level 225-240!)", mats = { { id = 3860, name = "Mithril Bar", qty = 1 } } },
    { key = "iron_gold",       label = "Transmute: Iron to Gold",          spellID = 11479, iconItemID = 3577,  prof = "Alchemy",        cdText = "1h",   skill = 225, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris - can level 225-240!)", mats = { { id = 3575, name = "Iron Bar", qty = 1 } } },

    -- Tailoring
    { key = "mooncloth",       label = "Mooncloth (at a Moonwell)",        spellID = 18560, iconItemID = 14342, prof = "Tailoring",      cdText = "96h (4d)", skill = 250, source = "Vendor: Qia (Everlook, Winterspring)", mats = { { id = 14256, name = "Felcloth", qty = 2 } } },

    -- Leatherworking
    { key = "saltshaker",      label = "Salt Shaker (Refined Deeprock Salt)", itemID = 15846, prof = "Leatherworking", cdText = "72h (3d)", skill = 250, source = "Crafted by Engineers (250) — converts 1x Deeprock Salt into Refined Deeprock Salt", mats = { { id = 15846, name = "Salt Shaker", qty = 1 }, { id = 8150, name = "Deeprock Salt", qty = 1 } } },

    -- Engineering
    { key = "snowmaster",      label = "Snowmaster 9000 (Snowball Maker)", itemID = 17716,  prof = "Engineering",    cdText = "24h",  skill = 190, source = "Winter Veil Schematic (creates 1x Snowball per day)", mats = { { id = 3860, name = "Mithril Bar", qty = 8 }, { id = 4375, name = "Whirring Bronze Gizmo", qty = 4 }, { id = 3829, name = "Frost Oil", qty = 1 } } },
    { key = "cables_xl",       label = "Goblin Jumper Cables XL",          itemID = 18587,  prof = "Engineering",    cdText = "30m",  skill = 265, source = "Drop: Plugger Spazzring (Blackrock Depths)", mats = { { id = 15994, name = "Thorium Widget", qty = 2 }, { id = 16006, name = "Delicate Arcanite Converter", qty = 2 }, { id = 7910, name = "Star Ruby", qty = 2 } } },

    -- WoW Forever Camping Cooldowns
    { key = "camp_placement",  label = "Forever: Camp Item Placement",     isCamp = true, iconItemID = 279981, prof = "All Professions",cdText = "1h",   skill = 20,  source = "Placing any profession camp item near a Campfire puts your camp items on a 1-hr CD", mats = { { id = 4470, name = "Simple Wood", qty = 1 } } },
    { key = "camp_tent",       label = "Forever: Camp Tent Rested XP",     isCamp = true, iconItemID = 279978, prof = "Leatherworking", cdText = "1h",   skill = 20,  source = "Grants up to 5% of a level in Rested XP once per hour (tracked by 1-hr debuff)", mats = { { id = 2318, name = "Light Leather", qty = 5 } } },
}

local function GetCharKey()
    return (UnitName("player") or "Unknown") .. "-" .. (GetRealmName() or "Realm")
end

local function FormatAgo(ts)
    if not ts then return "--" end
    local diff = math.max(0, time() - ts)
    if diff < 60 then return "Just now"
    elseif diff < 3600 then return math.floor(diff / 60) .. "m ago"
    elseif diff < 86400 then return math.floor(diff / 3600) .. "h ago"
    end
    return math.floor(diff / 86400) .. "d ago"
end

local function FormatRemaining(seconds)
    seconds = math.floor(seconds or 0)
    if seconds <= 0 then return "|cff44dd66READY!|r" end
    local d = math.floor(seconds / 86400)
    local h = math.floor((seconds % 86400) / 3600)
    local m = math.floor((seconds % 3600) / 60)
    if d > 0 then
        return string.format("|cffffcc33%dd %dh %dm|r", d, h, m)
    elseif h > 0 then
        return string.format("|cffffcc33%dh %dm|r", h, m)
    end
    return string.format("|cffffcc33%dm|r", math.max(1, m))
end

local function SafeGetItemInfo(itemID)
    if C_Item and C_Item.GetItemInfo then
        return C_Item.GetItemInfo(itemID)
    end
    return nil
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

local function GetMerchantsFavorCount()
    return ns:GetMerchantsFavorCount()
end

local function PlayerKnowsCooldownRecipe(cd)
    if cd.spellID and IsSpellKnown and IsSpellKnown(cd.spellID) then
        return true
    end
    local cache = JimJimCharDB and JimJimCharDB.knownRecipes
    if cache and cd.prof and cache[cd.prof] then
        local targetLower = string.lower(cd.label or "")
        for _, r in ipairs(cache[cd.prof]) do
            if r.learned ~= false then
                if cd.spellID and r.recipeID == cd.spellID then return true end
                if r.name and string.lower(r.name) == targetLower then return true end
            end
        end
    end
    return false
end

local function GetSafeItemCooldown(itemID)
    if C_Item and C_Item.GetItemCooldown then
        local ok, s, d = pcall(C_Item.GetItemCooldown, itemID)
        if ok then return s or 0, d or 0 end
    end
    if C_Container and C_Container.GetItemCooldown then
        local ok, s, d = pcall(C_Container.GetItemCooldown, itemID)
        if ok then return s or 0, d or 0 end
    end
    if GetItemCooldown then
        local ok, s, d = pcall(GetItemCooldown, itemID)
        if ok then return s or 0, d or 0 end
    end
    return 0, 0
end

-- =========================
-- SNAPSHOT CURRENT CHARACTER
-- =========================
local function ScanProfessionCooldowns(charRec)
    charRec.cooldowns = charRec.cooldowns or {}
    local now = time()
    local activeKeys = {}

    for _, cd in ipairs(KNOWN_COOLDOWNS) do
        if cd.itemID then
            if ns:SafeGetItemCount(cd.itemID, true) > 0 then
                activeKeys[cd.key] = true
                local start, dur = GetSafeItemCooldown(cd.itemID)
                if start and start > 0 and dur and dur > 60 then
                    local rem = math.max(0, (start + dur) - GetTime())
                    charRec.cooldowns[cd.key] = { label = cd.label, prof = cd.prof, readyAt = now + math.floor(rem) }
                else
                    charRec.cooldowns[cd.key] = { label = cd.label, prof = cd.prof, readyAt = now }
                end
            end
        elseif cd.spellID and PlayerKnowsCooldownRecipe(cd) then
            activeKeys[cd.key] = true
            local start, dur = 0, 0
            if C_Spell and C_Spell.GetSpellCooldown then
                local info = C_Spell.GetSpellCooldown(cd.spellID)
                if info then start, dur = info.startTime or 0, info.duration or 0 end
            elseif GetSpellCooldown then
                start, dur = GetSpellCooldown(cd.spellID)
            end
            if start and start > 0 and dur and dur > 60 then
                local rem = math.max(0, (start + dur) - GetTime())
                charRec.cooldowns[cd.key] = { label = cd.label, prof = cd.prof, readyAt = now + math.floor(rem) }
            else
                charRec.cooldowns[cd.key] = { label = cd.label, prof = cd.prof, readyAt = now }
            end
        end
    end

    -- Prune stale cooldowns if character dropped the profession or no longer owns the cooldown item
    for k in pairs(charRec.cooldowns) do
        if not activeKeys[k] then
            charRec.cooldowns[k] = nil
        end
    end
end

local function SaveCurrentCharacterSnapshot()
    if not JimJimDB then return end
    JimJimDB.alts = JimJimDB.alts or {}

    local key = GetCharKey()
    local existing = JimJimDB.alts[key] or {}
    local classDisplay, classFile = UnitClass("player")
    local xp, xpMax = UnitXP("player") or 0, UnitXPMax("player") or 1

    local profs = {}
    local myProfMap = ns:GetMyProfessions()
    for name, info in pairs(myProfMap) do
        table.insert(profs, { name = name, icon = info.icon, skill = info.skill or 0, maxSkill = info.max or 75 })
    end
    table.sort(profs, function(a, b) return a.name < b.name end)

    -- Also check Lockpicking if Rogue and not already present
    if not myProfMap["Lockpicking"] and ns.GetLockpickingSkill then
        local lpSkill, lpMax, lpKnows = ns:GetLockpickingSkill()
        if lpKnows and (lpSkill or 0) > 0 then
            table.insert(profs, { name = "Lockpicking", icon = "Interface\\Icons\\Spell_Nature_MoonKey", skill = lpSkill or 0, maxSkill = lpMax or 300 })
        end
    end

    -- Bag counts (non-soulbound items available to mail)
    local bags = {}
    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        local maxBags = NUM_BAG_SLOTS or 4
        for bag = 0, maxBags do
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID and not info.isBound then
                    bags[info.itemID] = (bags[info.itemID] or 0) + (info.stackCount or 1)
                end
            end
        end
    end

    -- Needed mats from active profession guides + Shopping List goals (summing duplicates)
    local needed = {}
    if ns.GetNextStepSuggestions then
        for _, s in ipairs(ns:GetNextStepSuggestions()) do
            if s.mats then
                for _, m in ipairs(s.mats) do
                    if needed[m.id] then
                        needed[m.id].qty = (needed[m.id].qty or 0) + (m.qty or 1)
                    else
                        needed[m.id] = { itemID = m.id, name = m.name, qty = m.qty or 1, reason = s.profName .. " guide" }
                    end
                end
            end
        end
    end
    if JimJimCharDB and JimJimCharDB.trackedItems then
        for _, t in ipairs(JimJimCharDB.trackedItems) do
            if t.itemID then
                local n = ns:SafeGetItemInfo(t.itemID)
                if not n then ns:RequestItemData(t.itemID) end
                local tgt = tonumber(t.target) or 1
                if not needed[t.itemID] then
                    needed[t.itemID] = { itemID = t.itemID, name = n or ("Item #" .. t.itemID), qty = tgt, reason = t.source or "Shopping List" }
                elseif tgt > (needed[t.itemID].qty or 0) then
                    needed[t.itemID].qty = tgt
                end
            end
        end
    end

    -- Save lightweight recipe name summary so Codex "Ask My Guild" can search alts too
    local knownSummary = {}
    for profName, rList in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
        local names = {}
        for _, r in ipairs(rList) do
            if r.learned ~= false and r.name then
                table.insert(names, r.name)
            end
        end
        if #names > 0 then knownSummary[profName] = names end
    end

    existing.key = key
    existing.name = UnitName("player") or "Unknown"
    existing.realm = GetRealmName() or ""
    existing.faction = UnitFactionGroup("player") or "Neutral"
    existing.level = UnitLevel("player") or 1
    existing.race = UnitRace("player") or ""
    existing.classDisplay = classDisplay or ""
    existing.classFile = classFile or "WARRIOR"
    existing.gold = GetMoney() or 0
    existing.favor = GetMerchantsFavorCount()
    existing.xp = xp
    existing.xpMax = xpMax
    existing.restedXP = GetXPExhaustion() or 0
    existing.professions = profs
    existing.bags = bags
    existing.neededMats = needed
    existing.knownRecipesSummary = knownSummary
    existing.lastSeen = time()

    ScanProfessionCooldowns(existing)
    JimJimDB.alts[key] = existing
end

-- =========================
-- SEND MATERIALS MATCHING & MAILBOX FILLER
-- =========================
local function FindSendMatches(skipSnap)
    if not skipSnap then SaveCurrentCharacterSnapshot() end
    local myKey = GetCharKey()
    local myData = JimJimDB.alts[myKey]
    if not myData or not myData.bags then return {} end

    local matches = {}
    for altKey, alt in pairs(JimJimDB.alts) do
        local sameRealm = (alt.realm == myData.realm)
        local sameFaction = (not alt.faction or not myData.faction or alt.faction == myData.faction)
        if altKey ~= myKey and sameRealm and sameFaction and alt.neededMats then
            for itemID, need in pairs(alt.neededMats) do
                local haveHere = myData.bags[itemID] or 0
                if haveHere > 0 then
                    local altHas = (alt.bags and alt.bags[itemID]) or 0
                    local stillNeeds = math.max(0, (need.qty or 1) - altHas)
                    if stillNeeds > 0 then
                        local sendQty = math.min(haveHere, stillNeeds)
                        table.insert(matches, {
                            altKey = altKey,
                            altName = alt.name,
                            altClass = alt.classFile,
                            itemID = itemID,
                            itemName = need.name or ns:SafeGetItemInfo(itemID) or ("Item #" .. itemID),
                            sendQty = sendQty,
                            haveHere = haveHere,
                            reason = need.reason or "Guide",
                        })
                    end
                end
            end
        end
    end

    table.sort(matches, function(a, b)
        if a.altName ~= b.altName then return a.altName < b.altName end
        return a.itemName < b.itemName
    end)
    return matches
end

local function FindNextFreeMailSlot(maxAttach)
    for slot = 1, maxAttach do
        if not GetSendMailItem or not GetSendMailItem(slot) then
            return slot
        end
    end
    return nil
end

local function FillMailboxForAlt(altName, itemList)
    if not MailFrame or not MailFrame:IsShown() then
        ns:Print("Open a mailbox first, then click Fill Mail!")
        return
    end
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then return end

    if MailFrameTab2 and MailFrameTab2.Click then
        MailFrameTab2:Click()
    elseif MailFrameTab_OnClick and MailFrameTab2 then
        MailFrameTab_OnClick(MailFrameTab2, 2)
    end

    if SendMailNameEditBox then SendMailNameEditBox:SetText(altName) end
    if SendMailSubjectEditBox then SendMailSubjectEditBox:SetText("Mats from JimJim") end

    local remaining = {}
    for _, m in ipairs(itemList) do
        remaining[m.itemID] = (remaining[m.itemID] or 0) + (m.sendQty or 1)
    end

    local attached = 0
    local maxAttach = ATTACHMENTS_MAX_SEND or 12
    local maxBags = NUM_BAG_SLOTS or 4

    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local freeSlot = FindNextFreeMailSlot(maxAttach)
            if not freeSlot then break end
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and not info.isBound and not info.isLocked and (remaining[info.itemID] or 0) > 0 then
                local stack = info.stackCount or 1
                local ok = pcall(function()
                    ClearCursor()
                    C_Container.PickupContainerItem(bag, slot)
                    ClickSendMailItemButton(freeSlot)
                    ClearCursor()
                end)
                if ok and (not GetSendMailItem or GetSendMailItem(freeSlot)) then
                    attached = attached + 1
                    remaining[info.itemID] = math.max(0, remaining[info.itemID] - stack)
                end
            end
        end
        if not FindNextFreeMailSlot(maxAttach) then break end
    end

    ns:Print(string.format("Attached %d stack(s) for %s — review and press Send!", attached, altName))
end

-- =========================
-- REFRESH ALTS SUB-VIEWS
-- =========================
local function GetSortedAlts()
    local list = {}
    local myKey = GetCharKey()
    for _, alt in pairs((JimJimDB and JimJimDB.alts) or {}) do
        table.insert(list, alt)
    end
    table.sort(list, function(a, b)
        if a.key ~= b.key then
            if a.key == myKey then return true end
            if b.key == myKey then return false end
        end
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) > (b.level or 0) end
        return (a.name or "") < (b.name or "")
    end)
    return list
end

local function SetClassIcon(tex, classFile)
    local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile or "WARRIOR"]
    if coords then
        tex:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
        tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    else
        tex:SetTexture("Interface\\Icons\\Achievement_GuildPerk_EverybodysFriend")
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end

local function RefreshCharactersView(skipSnap)
    if not charsView or not charsView:IsShown() then return end
    if not skipSnap then SaveCurrentCharacterSnapshot() end

    local list = GetSortedAlts()
    local myRealm = GetRealmName() or ""
    local myFaction = UnitFactionGroup("player") or "Neutral"
    local realmGold, totalGold, totalFavor = 0, 0, 0
    for _, a in ipairs(list) do
        local g = a.gold or 0
        totalGold = totalGold + g
        if a.realm == myRealm and (not a.faction or a.faction == myFaction) then
            realmGold = realmGold + g
        end
        totalFavor = totalFavor + (a.favor or 0)
    end
    local goldStr = (realmGold ~= totalGold)
        and string.format("Realm Gold: %s (Account: %s)", ns:FormatMoney(realmGold), ns:FormatMoney(totalGold))
        or ("Realm Gold: " .. ns:FormatMoney(realmGold))
    charsView.summary:SetText(string.format("%d character%s   •   %s   •   Total Favor: |cffe6c052%d|r", #list, #list == 1 and "" or "s", goldStr, totalFavor))

    for _, r in ipairs(charRows) do r:Hide() end
    local y = 0
    for i, alt in ipairs(list) do
        local row = charRows[i]
        if not row then
            row = CreateFrame("Frame", nil, charsView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 64)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            charRows[i] = row

            row.iconHolder = ns.UI:CreateFramedIcon(row, 40)
            row.iconHolder:SetPoint("LEFT", 12, 0)

            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            row.name:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 12, 2)

            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4)

            row.profs = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.profs:SetPoint("TOPLEFT", row.sub, "BOTTOMLEFT", 0, -4)
            row.profs:SetWidth(580)
            row.profs:SetJustifyH("LEFT")
            row.profs:SetWordWrap(false)

            row.gold = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.gold:SetPoint("TOPRIGHT", -34, -10)

            row.rested = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.rested:SetPoint("TOPRIGHT", -34, -28)

            row.seen = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.seen:SetPoint("TOPRIGHT", -34, -44)

            row.del = CreateFrame("Button", nil, row)
            row.del:SetSize(16, 16)
            row.del:SetPoint("TOPRIGHT", -8, -8)
            local dt = row.del:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            dt:SetPoint("CENTER")
            dt:SetText("x")
        end

        local isMe = (alt.key == GetCharKey())
        ns.UI:SetBackdropColors(row, isMe and ns.UI.COLORS.active or ns.UI.COLORS.card, isMe and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        SetClassIcon(row.iconHolder.tex, alt.classFile)

        local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[alt.classFile]) or { r = 1, g = 0.85, b = 0.4 }
        local facTag = alt.faction and (" |cff888888[" .. alt.faction .. "]|r") or ""
        row.name:SetText(alt.name .. (isMe and " |cff888888(You)|r" or "") .. facTag)
        row.name:SetTextColor(cc.r, cc.g, cc.b)

        local favorTag = (alt.favor and alt.favor > 0) and string.format("   •   |cffe6c052%d Favor|r", alt.favor) or ""
        row.sub:SetText(string.format("Level %d %s %s   •   %s%s", alt.level or 1, alt.race or "", alt.classDisplay or "", alt.realm or "", favorTag))

        local pParts = {}
        for _, p in ipairs(alt.professions or {}) do
            local pIc = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon(p.icon or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[p.name]) or 134400, 13) or ""
            table.insert(pParts, string.format("%s %s %d/%d", pIc, p.name, p.skill, p.maxSkill))
        end
        row.profs:SetText(#pParts > 0 and table.concat(pParts, "   •   ") or "No professions recorded")

        row.gold:SetText(ns:FormatMoney(alt.gold or 0))
        if alt.restedXP and alt.restedXP > 0 then
            local pct = (alt.xpMax and alt.xpMax > 0) and math.floor((alt.restedXP / alt.xpMax) * 100 + 0.5) or nil
            row.rested:SetText(pct and string.format("|cff4488ffRested: %d%%|r", pct) or ("|cff4488ffRested: " .. alt.restedXP .. "|r"))
        else
            row.rested:SetText("Rested: 0")
        end
        row.seen:SetText(isMe and "|cff44dd66Online|r" or FormatAgo(alt.lastSeen))

        row.del:SetShown(not isMe)
        row.del:SetScript("OnClick", function()
            JimJimDB.alts[alt.key] = nil
            RefreshCharactersView()
        end)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 70
        row:Show()
    end
    charsView.scrollChild:SetHeight(math.max(y, 1))
end

local function RefreshProfsMatrixView()
    if not profsView or not profsView:IsShown() then return end
    local list = GetSortedAlts()

    for _, r in ipairs(profMatrixRows) do r:Hide() end
    local y = 0
    for i, alt in ipairs(list) do
        local row = profMatrixRows[i]
        if not row then
            row = CreateFrame("Frame", nil, profsView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 78)
            profMatrixRows[i] = row
            row.classHolder = ns.UI:CreateFramedIcon(row, 22)
            row.classHolder:SetPoint("TOPLEFT", 12, -8)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            row.name:SetPoint("LEFT", row.classHolder, "RIGHT", 8, 0)
            row.bars = {}
            for j = 1, 7 do
                local b = CreateFrame("Frame", nil, row)
                local col = (j - 1) % 4
                local rIdx = math.floor((j - 1) / 4)
                b:SetSize(195, 22)
                b:SetPoint("TOPLEFT", 12 + col * 204, -32 - rIdx * 22)
                b.iconHolder = ns.UI:CreateFramedIcon(b, 18)
                b.iconHolder:SetPoint("LEFT", 0, 0)
                b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                b.txt:SetPoint("LEFT", b.iconHolder, "RIGHT", 6, 0)
                row.bars[j] = b
            end
        end

        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        SetClassIcon(row.classHolder.tex, alt.classFile)
        local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[alt.classFile]) or { r = 1, g = 0.85, b = 0.4 }
        row.name:SetText(string.format("%s (Lv %d)", alt.name, alt.level or 1))
        row.name:SetTextColor(cc.r, cc.g, cc.b)

        for _, b in ipairs(row.bars) do b:Hide() end
        for j, p in ipairs(alt.professions or {}) do
            if j <= 7 then
                local b = row.bars[j]
                b.iconHolder.tex:SetTexture(p.icon or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[p.name]) or 134400)
                b.txt:SetText(string.format("%s: |cffe6c052%d|r/%d", p.name, p.skill, p.maxSkill))
                b:Show()
            end
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 84
        row:Show()
    end
    profsView.scrollChild:SetHeight(math.max(y, 1))
end

local function RefreshSendMaterialsView(skipSnap)
    if not sendView or not sendView:IsShown() then return end

    local matches = FindSendMatches(skipSnap)
    local byAlt = {}
    for _, m in ipairs(matches) do
        byAlt[m.altName] = byAlt[m.altName] or {}
        table.insert(byAlt[m.altName], m)
    end

    for _, r in ipairs(sendRows) do r:Hide() end
    local y = 0
    for i, m in ipairs(matches) do
        local row = sendRows[i]
        if not row then
            row = CreateFrame("Frame", nil, sendView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 32)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            sendRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(20, 20)
            row.icon:SetPoint("LEFT", 8, 0)
            row.txt = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.txt:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
            row.txt:SetWidth(670)
            row.txt:SetJustifyH("LEFT")
            row.btn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
            row.btn:SetSize(92, 22)
            row.btn:SetPoint("RIGHT", -8, 0)
            ns.UI:ApplyBackdrop(row.btn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
            local bt = row.btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            bt:SetPoint("CENTER")
            bt:SetText("Fill Mail")
        end

        row.icon:SetTexture(SafeGetItemIcon(m.itemID))
        row.txt:SetText(string.format("%s x%d  |cff888888(have %d)|r  ->  |cffe6c052%s|r |cffaaaaaa(%s)|r", m.itemName, m.sendQty, m.haveHere, m.altName, m.reason))
        row.btn:SetScript("OnClick", function()
            FillMailboxForAlt(m.altName, byAlt[m.altName])
        end)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 36
        row:Show()
    end

    sendView.scrollChild:SetHeight(math.max(y, 1))
    sendView.emptyLabel:SetShown(#matches == 0)
end

-- =========================
-- REFRESH COOLDOWNS TAB
-- =========================
local function RefreshCooldownsTab(skipSnap)
    if not cdFrame or not cdFrame:IsShown() then return end
    if not skipSnap then SaveCurrentCharacterSnapshot() end

    for k, b in pairs(cdFrame.subBtns or {}) do
        if k == activeCdSub then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            b.txt:SetTextColor(0.8, 0.8, 0.8)
        end
    end

    cdTrackerView:SetShown(activeCdSub == "TRACKER")
    cdGuideView:SetShown(activeCdSub == "GUIDE")

    local list = GetSortedAlts()
    local allCDs = {}
    local readyCount, activeCount = 0, 0
    local now = time()

    for _, alt in ipairs(list) do
        for _, cd in pairs(alt.cooldowns or {}) do
            local rem = (cd.readyAt or 0) - now
            if rem <= 0 then readyCount = readyCount + 1 else activeCount = activeCount + 1 end
            table.insert(allCDs, {
                altName = alt.name,
                altClass = alt.classFile,
                label = cd.label,
                prof = cd.prof or "",
                remaining = rem,
            })
        end
    end

    table.sort(allCDs, function(a, b)
        return a.remaining < b.remaining
    end)

    cdFrame.summary:SetText(string.format("Ready now: |cff44dd66%d|r   •   On cooldown: |cffffcc33%d|r   •   Across %d character(s)", readyCount, activeCount, #list))

    if activeCdSub == "TRACKER" then
        for _, r in ipairs(cdRows) do r:Hide() end
        local y = 0
        for i, entry in ipairs(allCDs) do
            local row = cdRows[i]
            if not row then
                row = CreateFrame("Frame", nil, cdTrackerView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(830, 34)
                cdRows[i] = row
                row.iconHolder = ns.UI:CreateFramedIcon(row, 24)
                row.iconHolder:SetPoint("LEFT", 10, 0)
                row.char = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
                row.char:SetPoint("LEFT", row.iconHolder, "RIGHT", 10, 0)
                row.char:SetWidth(150)
                row.char:SetJustifyH("LEFT")
                row.label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                row.label:SetPoint("LEFT", row.char, "RIGHT", 10, 0)
                row.status = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                row.status:SetPoint("RIGHT", -12, 0)
            end

            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            local cdIconID = nil
            for _, kcd in ipairs(KNOWN_COOLDOWNS) do
                if (entry.key and kcd.key == entry.key) or (entry.label and kcd.label == entry.label) then
                    cdIconID = kcd.iconItemID or kcd.itemID
                    break
                end
            end
            row.iconHolder.tex:SetTexture((cdIconID and SafeGetItemIcon(cdIconID)) or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[entry.prof]) or "Interface\\Icons\\Spell_Nature_TimeStop")
            local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.altClass]) or { r = 1, g = 0.85, b = 0.4 }
            row.char:SetText(entry.altName)
            row.char:SetTextColor(cc.r, cc.g, cc.b)
            row.label:SetText(entry.label .. (entry.prof ~= "" and ("   |cff888888(" .. entry.prof .. ")|r") or ""))
            row.status:SetText(FormatRemaining(entry.remaining))

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            y = y + 38
            row:Show()
        end
        cdTrackerView.scrollChild:SetHeight(math.max(y, 1))
        cdTrackerView.emptyBox:SetShown(#allCDs == 0)

    else
        for _, r in ipairs(cdGuideRows) do r:Hide() end
        local y = 0
        for i, cd in ipairs(KNOWN_COOLDOWNS) do
            local row = cdGuideRows[i]
            if not row then
                row = CreateFrame("Frame", nil, cdGuideView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(830, 58)
                cdGuideRows[i] = row
                row.iconHolder = ns.UI:CreateFramedIcon(row, 34)
                row.iconHolder:SetPoint("LEFT", 10, 0)
                row.title = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
                row.title:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, 4)
                row.source = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
                row.source:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -4); row.source:SetWidth(640); row.source:SetJustifyH("LEFT")
                row.mats = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                row.mats:SetPoint("TOPLEFT", row.source, "BOTTOMLEFT", 0, -4); row.mats:SetWidth(640); row.mats:SetJustifyH("LEFT")
                row.shopBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
                row.shopBtn:SetSize(106, 22); row.shopBtn:SetPoint("TOPRIGHT", -12, -10)
                ns.UI:ApplyBackdrop(row.shopBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
                local st = row.shopBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); st:SetPoint("CENTER"); st:SetText("Shopping List")
            end

            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            local iconID = cd.iconItemID or cd.itemID or (cd.mats and cd.mats[1] and cd.mats[1].id)
            local cdIcon = (iconID and SafeGetItemIcon(iconID)) or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[cd.prof]) or "Interface\\Icons\\Spell_Nature_TimeStop"
            row.iconHolder.tex:SetTexture(cdIcon)

            local myRec = JimJimDB and JimJimDB.alts and JimJimDB.alts[GetCharKey()]
            local myCdEntry = myRec and myRec.cooldowns and myRec.cooldowns[cd.key]
            local knownTag = ""
            if myCdEntry then
                local rem = (myCdEntry.readyAt or 0) - now
                knownTag = rem <= 0 and "   |cff44dd66[Ready on this character]|r" or ("   |cffffcc33[On CD: " .. FormatRemaining(rem) .. "]|r")
            elseif (cd.spellID and PlayerKnowsCooldownRecipe(cd)) or (cd.itemID and ns:SafeGetItemCount(cd.itemID, true) > 0) then
                knownTag = "   |cff44dd66[Known / Owned]|r"
            end
            row.title:SetText(string.format("%s   |cffe6c052[%s Cooldown]|r   |cffaaaaaa(%s %d)|r%s", cd.label, cd.cdText or "24h", cd.prof, cd.skill or 0, knownTag))
            row.source:SetText("Source: " .. (cd.source or "Trainer"))

            local matParts = {}
            for _, m in ipairs(cd.mats or {}) do
                local have = ns:SafeGetItemCount(m.id, true)
                local mIc = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon(ns:SafeGetItemIcon(m.id), 14) or ""
                table.insert(matParts, string.format("%s %s%s %d/%d|r", mIc, have >= m.qty and "|cff44dd66" or "|cffffffff", m.name, have, m.qty))
            end
            row.mats:SetText("Materials:  " .. (#matParts > 0 and table.concat(matParts, "   •   ") or "None"))

            row.shopBtn:SetShown(cd.mats and #cd.mats > 0)
            row.shopBtn:SetScript("OnClick", function()
                if ns.TrackItemsBatch then
                    ns:TrackItemsBatch(cd.mats, cd.label)
                elseif ns.TrackItem then
                    for _, m in ipairs(cd.mats or {}) do ns:TrackItem(m.id, m.qty, cd.label) end
                end
            end)

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            y = y + 62
            row:Show()
        end
        cdGuideView.scrollChild:SetHeight(math.max(y, 1))
    end
end

-- =========================
-- BUILD ALTS & COOLDOWNS TABS
-- =========================
local function BuildAltsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    altsFrame = f

    local subBtns = {}
    local function SelectSub(key)
        activeAltSub = key
        for k, b in pairs(subBtns) do
            if k == key then
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        charsView:SetShown(key == "CHARACTERS")
        profsView:SetShown(key == "PROFESSIONS")
        sendView:SetShown(key == "SEND")
        if key == "CHARACTERS" then RefreshCharactersView()
        elseif key == "PROFESSIONS" then RefreshProfsMatrixView()
        else RefreshSendMaterialsView() end
    end

    local prev
    for _, tab in ipairs({
        { key = "CHARACTERS",  label = "Characters" },
        { key = "PROFESSIONS", label = "Professions" },
        { key = "SEND",        label = "Send materials" },
    }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(116, 24)
        if not prev then b:SetPoint("TOPLEFT", 14, -12) else b:SetPoint("LEFT", prev, "RIGHT", 6, 0) end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        b.txt:SetPoint("CENTER")
        b.txt:SetText(tab.label)
        b:SetScript("OnClick", function() SelectSub(tab.key) end)
        subBtns[tab.key] = b
        prev = b
    end

    -- 1. Characters view
    charsView = CreateFrame("Frame", nil, f)
    charsView:SetPoint("TOPLEFT", 0, -44)
    charsView:SetPoint("BOTTOMRIGHT", 0, 0)
    charsView.summary = charsView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    charsView.summary:SetPoint("TOPLEFT", 14, -2)
    local cScroll = CreateFrame("ScrollFrame", nil, charsView, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 12, -24)
    cScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    charsView.scrollChild = CreateFrame("Frame", nil, cScroll)
    charsView.scrollChild:SetSize(830, 1)
    cScroll:SetScrollChild(charsView.scrollChild)

    -- 2. Professions matrix view
    profsView = CreateFrame("Frame", nil, f)
    profsView:SetPoint("TOPLEFT", 0, -44)
    profsView:SetPoint("BOTTOMRIGHT", 0, 0)
    profsView:Hide()
    local pScroll = CreateFrame("ScrollFrame", nil, profsView, "UIPanelScrollFrameTemplate")
    pScroll:SetPoint("TOPLEFT", 12, -8)
    pScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    profsView.scrollChild = CreateFrame("Frame", nil, pScroll)
    profsView.scrollChild:SetSize(830, 1)
    pScroll:SetScrollChild(profsView.scrollChild)

    -- 3. Send materials view
    sendView = CreateFrame("Frame", nil, f)
    sendView:SetPoint("TOPLEFT", 0, -44)
    sendView:SetPoint("BOTTOMRIGHT", 0, 0)
    sendView:Hide()
    local sendInfo = sendView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    sendInfo:SetPoint("TOPLEFT", 14, -2)
    sendInfo:SetText("Items in your bags that another character on this realm needs for their guide or Shopping List. Open a mailbox and click Fill Mail.")
    local sScroll = CreateFrame("ScrollFrame", nil, sendView, "UIPanelScrollFrameTemplate")
    sScroll:SetPoint("TOPLEFT", 12, -26)
    sScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    sendView.scrollChild = CreateFrame("Frame", nil, sScroll)
    sendView.scrollChild:SetSize(830, 1)
    sScroll:SetScrollChild(sendView.scrollChild)

    sendView.emptyLabel = sendView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sendView.emptyLabel:SetPoint("CENTER", sScroll, "CENTER", 0, 20)
    sendView.emptyLabel:SetText("Nothing to send right now.\nLog into your other alts once so JimJim can scan their professions & bags.")
    sendView.emptyLabel:SetTextColor(0.7, 0.7, 0.7)

    SelectSub("CHARACTERS")
    f:SetScript("OnShow", function() SelectSub(activeAltSub) end)
    return f
end

local function BuildCooldownsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    cdFrame = f
    f.subBtns = {}

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -14)
    title:SetText("Profession Cooldowns")

    f.summary = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.summary:SetPoint("LEFT", title, "RIGHT", 16, 0)

    local b1 = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    b1:SetSize(170, 24); b1:SetPoint("TOPLEFT", 14, -42)
    ns.UI:ApplyBackdrop(b1, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    b1.txt = b1:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b1.txt:SetPoint("CENTER"); b1.txt:SetText("Your Characters' Cooldowns")
    b1:SetScript("OnClick", function() activeCdSub = "TRACKER"; RefreshCooldownsTab() end)
    f.subBtns["TRACKER"] = b1

    local b2 = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    b2:SetSize(210, 24); b2:SetPoint("LEFT", b1, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(b2, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    b2.txt = b2:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b2.txt:SetPoint("CENTER"); b2.txt:SetText("All Cooldowns Directory (" .. #KNOWN_COOLDOWNS .. ")")
    b2:SetScript("OnClick", function() activeCdSub = "GUIDE"; RefreshCooldownsTab() end)
    f.subBtns["GUIDE"] = b2

    -- 1. Active Character Cooldown Tracker View
    cdTrackerView = CreateFrame("Frame", nil, f)
    cdTrackerView:SetPoint("TOPLEFT", 0, -74)
    cdTrackerView:SetPoint("BOTTOMRIGHT", 0, 0)

    local scroll = CreateFrame("ScrollFrame", nil, cdTrackerView, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, 0)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    cdTrackerView.scrollChild = CreateFrame("Frame", nil, scroll)
    cdTrackerView.scrollChild:SetSize(830, 1)
    scroll:SetScrollChild(cdTrackerView.scrollChild)

    local emptyBox = CreateFrame("Frame", nil, cdTrackerView, BackdropTemplateMixin and "BackdropTemplate")
    emptyBox:SetSize(560, 130)
    emptyBox:SetPoint("CENTER", scroll, "CENTER", 0, 20)
    ns.UI:ApplyBackdrop(emptyBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)
    local eTitle = emptyBox:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    eTitle:SetPoint("TOP", 0, -16)
    eTitle:SetText("|cffe6c052No Active Profession Cooldowns Yet|r")
    local eDesc = emptyBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    eDesc:SetPoint("TOP", eTitle, "BOTTOM", 0, -8)
    eDesc:SetWidth(520)
    eDesc:SetText("Characters with Alchemy Transmutes (Arcanite, Elemental, Iron->Gold, Mithril->Truesilver), Tailoring (Mooncloth), Leatherworking (Salt Shaker), or Engineering (Snowmaster 9000 / Jumper Cables XL) appear here automatically.")
    eDesc:SetTextColor(0.78, 0.78, 0.78)
    local browseBtn = CreateFrame("Button", nil, emptyBox, BackdropTemplateMixin and "BackdropTemplate")
    browseBtn:SetSize(210, 24)
    browseBtn:SetPoint("BOTTOM", 0, 14)
    ns.UI:ApplyBackdrop(browseBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local bbt = browseBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    bbt:SetPoint("CENTER")
    bbt:SetText("Browse All 17 Cooldowns >")
    browseBtn:SetScript("OnClick", function() activeCdSub = "GUIDE"; RefreshCooldownsTab() end)
    cdTrackerView.emptyBox = emptyBox

    -- 2. All Cooldowns Reference Directory View
    cdGuideView = CreateFrame("Frame", nil, f)
    cdGuideView:SetPoint("TOPLEFT", 0, -74)
    cdGuideView:SetPoint("BOTTOMRIGHT", 0, 0)
    cdGuideView:Hide()

    local gScroll = CreateFrame("ScrollFrame", nil, cdGuideView, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 12, 0)
    gScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    cdGuideView.scrollChild = CreateFrame("Frame", nil, gScroll)
    cdGuideView.scrollChild:SetSize(830, 1)
    gScroll:SetScrollChild(cdGuideView.scrollChild)

    f:SetScript("OnShow", RefreshCooldownsTab)
    return f
end

-- =========================
-- EVENTS
-- =========================
local altSnapPending = false
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", function(_, event)
    if not Alts._enabled then return end
    if event == "PLAYER_LOGOUT" then
        SaveCurrentCharacterSnapshot()
        return
    end
    if altSnapPending then return end
    altSnapPending = true
    C_Timer.After(1.0, function()
        altSnapPending = false
        if not Alts._enabled then return end
        SaveCurrentCharacterSnapshot()
        if altsFrame and altsFrame:IsShown() then
            if activeAltSub == "CHARACTERS" then RefreshCharactersView(true)
            elseif activeAltSub == "PROFESSIONS" then RefreshProfsMatrixView()
            else RefreshSendMaterialsView(true) end
        end
        if cdFrame and cdFrame:IsShown() then
            RefreshCooldownsTab(true)
        end
    end)
end)

function Alts:OnEnable()
    JimJimDB.alts = JimJimDB.alts or {}
    SaveCurrentCharacterSnapshot()

    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("PLAYER_MONEY")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")
    ev:RegisterEvent("PLAYER_LEVEL_UP")
    ev:RegisterEvent("PLAYER_XP_UPDATE")
    ev:RegisterEvent("SKILL_LINES_CHANGED")
    ev:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    ev:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
    ev:RegisterEvent("TRADE_SKILL_SHOW")
    ev:RegisterEvent("PLAYER_LOGOUT")

    ns:RegisterTab("Alts", BuildAltsTab, function()
        if activeAltSub == "CHARACTERS" then RefreshCharactersView()
        elseif activeAltSub == "PROFESSIONS" then RefreshProfsMatrixView()
        else RefreshSendMaterialsView() end
    end)
    ns:RegisterTab("Cooldowns", BuildCooldownsTab, RefreshCooldownsTab)
end

function Alts:OnDisable()
    ev:UnregisterAllEvents()
end