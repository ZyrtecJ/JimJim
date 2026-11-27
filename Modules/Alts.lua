local _, ns = ...

local Alts = ns:RegisterModule("Alts", {
    name = "Alts & Cooldowns",
    description = "Account-wide character tracker, profession matrix, auto-mailer, and profession cooldowns",
})

local activeAltSub = "CHARACTERS"
local altsFrame, charsView, profsView, sendView, cdFrame
local charRows, profMatrixRows, sendRows, cdRows = {}, {}, {}, {}

local KNOWN_COOLDOWNS = {
    { key = "arcanite",   label = "Transmute: Arcanite",   recipeID = 17187, spellID = 17187, prof = "Alchemy" },
    { key = "mooncloth",  label = "Mooncloth",             recipeID = 18560, spellID = 18560, prof = "Tailoring" },
    { key = "saltshaker", label = "Salt Shaker",           itemID = 15846,   prof = "Leatherworking" },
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

local function SafeGetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    end
    return 134400
end

-- =========================
-- SNAPSHOT CURRENT CHARACTER
-- =========================
local function ScanProfessionCooldowns(charRec)
    charRec.cooldowns = charRec.cooldowns or {}
    local now = time()

    -- Check Salt Shaker item cooldown if in bags
    if C_Container and C_Container.GetItemCooldown and C_Item and C_Item.GetItemCount then
        if (C_Item.GetItemCount(15846, false) or 0) > 0 then
            local start, dur = C_Container.GetItemCooldown(15846)
            if start and start > 0 and dur and dur > 60 then
                local rem = math.max(0, (start + dur) - GetTime())
                charRec.cooldowns["saltshaker"] = { label = "Salt Shaker", readyAt = now + math.floor(rem) }
            else
                charRec.cooldowns["saltshaker"] = { label = "Salt Shaker", readyAt = now }
            end
        end
    end

    -- Check known spells (Arcanite / Mooncloth)
    for _, cd in ipairs(KNOWN_COOLDOWNS) do
        if cd.spellID and IsSpellKnown and IsSpellKnown(cd.spellID) then
            local start, dur = 0, 0
            if C_Spell and C_Spell.GetSpellCooldown then
                local info = C_Spell.GetSpellCooldown(cd.spellID)
                if info then start, dur = info.startTime or 0, info.duration or 0 end
            elseif GetSpellCooldown then
                start, dur = GetSpellCooldown(cd.spellID)
            end
            if start and start > 0 and dur and dur > 60 then
                local rem = math.max(0, (start + dur) - GetTime())
                charRec.cooldowns[cd.key] = { label = cd.label, readyAt = now + math.floor(rem) }
            else
                charRec.cooldowns[cd.key] = { label = cd.label, readyAt = now }
            end
        end
    end

    -- Also check open tradeskill window recipes for any cooldowns
    if C_TradeSkillUI and C_TradeSkillUI.GetRecipeCooldown then
        local ids = (C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetAllRecipeIDs())
                 or (C_TradeSkillUI.GetFilteredRecipeIDs and C_TradeSkillUI.GetFilteredRecipeIDs())
        if ids then
            for _, recipeID in ipairs(ids) do
                local ok, cdSec = pcall(C_TradeSkillUI.GetRecipeCooldown, recipeID)
                if ok and cdSec and cdSec > 60 then
                    local rInfo = C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipeID)
                    if rInfo and rInfo.learned then
                        charRec.cooldowns["recipe_" .. recipeID] = {
                            label = rInfo.name or ("Recipe #" .. recipeID),
                            readyAt = now + math.floor(cdSec),
                        }
                    end
                end
            end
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
    if GetProfessions and GetProfessionInfo then
        for i = 1, 6 do
            local idx = select(i, GetProfessions())
            if idx then
                local name, icon, skill, maxSkill = GetProfessionInfo(idx)
                if name then
                    table.insert(profs, { name = name, icon = icon, skill = skill or 0, maxSkill = maxSkill or 75 })
                end
            end
        end
    end

    -- Bag counts (non-soulbound items available to mail)
    local bags = {}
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

    -- Needed mats from active profession guides + Item Tracker goals
    local needed = {}
    if ns.GetNextStepSuggestions then
        for _, s in ipairs(ns:GetNextStepSuggestions()) do
            if s.mats then
                for _, m in ipairs(s.mats) do
                    needed[m.id] = { itemID = m.id, name = m.name, qty = m.qty, reason = s.profName .. " guide" }
                end
            end
        end
    end
    if JimJimCharDB and JimJimCharDB.trackedItems then
        for _, t in ipairs(JimJimCharDB.trackedItems) do
            local n = SafeGetItemInfo(t.itemID)
            if not needed[t.itemID] then
                needed[t.itemID] = { itemID = t.itemID, name = n or ("Item #" .. t.itemID), qty = t.target or 1, reason = "Item Tracker" }
            end
        end
    end

    existing.key = key
    existing.name = UnitName("player") or "Unknown"
    existing.realm = GetRealmName() or ""
    existing.level = UnitLevel("player") or 1
    existing.race = UnitRace("player") or ""
    existing.classDisplay = classDisplay or ""
    existing.classFile = classFile or "WARRIOR"
    existing.gold = GetMoney() or 0
    existing.xp = xp
    existing.xpMax = xpMax
    existing.restedXP = GetXPExhaustion() or 0
    existing.professions = profs
    existing.bags = bags
    existing.neededMats = needed
    existing.lastSeen = time()

    ScanProfessionCooldowns(existing)
    JimJimDB.alts[key] = existing
end

-- =========================
-- SEND MATERIALS MATCHING & MAILBOX FILLER
-- =========================
local function FindSendMatches()
    SaveCurrentCharacterSnapshot()
    local myKey = GetCharKey()
    local myData = JimJimDB.alts[myKey]
    if not myData or not myData.bags then return {} end

    local matches = {}
    for altKey, alt in pairs(JimJimDB.alts) do
        if altKey ~= myKey and alt.realm == myData.realm and alt.neededMats then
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
                            itemName = need.name or SafeGetItemInfo(itemID) or ("Item #" .. itemID),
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

local function FillMailboxForAlt(altName, itemList)
    if not MailFrame or not MailFrame:IsShown() then
        ns:Print("Open a mailbox first, then click Fill Mail!")
        return
    end

    if MailFrameTab2 and MailFrameTab2.Click then
        MailFrameTab2:Click()
    elseif MailFrameTab_OnClick and MailFrameTab2 then
        MailFrameTab_OnClick(MailFrameTab2, 2)
    end

    if SendMailNameEditBox then SendMailNameEditBox:SetText(altName) end
    if SendMailSubjectEditBox then SendMailSubjectEditBox:SetText("Mats from JimJim") end

    local wantedIDs = {}
    for _, m in ipairs(itemList) do
        wantedIDs[m.itemID] = true
    end

    local attached = 0
    local maxAttach = ATTACHMENTS_MAX_SEND or 12
    local maxBags = NUM_BAG_SLOTS or 4

    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            if attached >= maxAttach then break end
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and not info.isBound and wantedIDs[info.itemID] then
                attached = attached + 1
                pcall(function()
                    ClearCursor()
                    C_Container.PickupContainerItem(bag, slot)
                    ClickSendMailItemButton(attached)
                    ClearCursor()
                end)
            end
        end
        if attached >= maxAttach then break end
    end

    ns:Print(string.format("Attached %d stack(s) for %s — review and press Send!", attached, altName))
end

-- =========================
-- REFRESH ALTS SUB-VIEWS
-- =========================
local function GetSortedAlts()
    local list = {}
    for _, alt in pairs((JimJimDB and JimJimDB.alts) or {}) do
        table.insert(list, alt)
    end
    table.sort(list, function(a, b)
        if a.key == GetCharKey() then return true end
        if b.key == GetCharKey() then return false end
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) > (b.level or 0) end
        return (a.name or "") < (b.name or "")
    end)
    return list
end

local function RefreshCharactersView()
    if not charsView or not charsView:IsShown() then return end
    SaveCurrentCharacterSnapshot()

    local list = GetSortedAlts()
    local totalGold = 0
    for _, a in ipairs(list) do totalGold = totalGold + (a.gold or 0) end
    charsView.summary:SetText(string.format("%d character%s  •  Account Gold: %s", #list, #list == 1 and "" or "s", ns:FormatMoney(totalGold)))

    for _, r in ipairs(charRows) do r:Hide() end
    local y = 0
    for i, alt in ipairs(list) do
        local row = charRows[i]
        if not row then
            row = CreateFrame("Frame", nil, charsView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(650, 62)
            charRows[i] = row

            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            row.name:SetPoint("TOPLEFT", 12, -10)

            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4)

            row.profs = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.profs:SetPoint("TOPLEFT", row.sub, "BOTTOMLEFT", 0, -4)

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
        ns.UI:ApplyBackdrop(row, isMe and ns.UI.COLORS.active or ns.UI.COLORS.card, isMe and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 8)

        local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[alt.classFile]) or { r = 1, g = 0.85, b = 0.4 }
        row.name:SetText(alt.name .. (isMe and " |cff888888(You)|r" or ""))
        row.name:SetTextColor(cc.r, cc.g, cc.b)

        row.sub:SetText(string.format("Level %d %s %s  •  %s", alt.level or 1, alt.race or "", alt.classDisplay or "", alt.realm or ""))

        local pParts = {}
        for _, p in ipairs(alt.professions or {}) do
            table.insert(pParts, string.format("%s %d/%d", p.name, p.skill, p.maxSkill))
        end
        row.profs:SetText(#pParts > 0 and table.concat(pParts, "   •   ") or "No professions recorded")

        row.gold:SetText(ns:FormatMoney(alt.gold or 0))
        row.rested:SetText((alt.restedXP and alt.restedXP > 0) and ("|cff4488ffRested: " .. alt.restedXP .. "|r") or "Rested: 0")
        row.seen:SetText(isMe and "|cff44dd66Online|r" or FormatAgo(alt.lastSeen))

        row.del:SetShown(not isMe)
        row.del:SetScript("OnClick", function()
            JimJimDB.alts[alt.key] = nil
            RefreshCharactersView()
        end)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 68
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
            row:SetSize(650, 74)
            profMatrixRows[i] = row
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            row.name:SetPoint("TOPLEFT", 12, -8)
            row.bars = {}
            for j = 1, 6 do
                local b = CreateFrame("Frame", nil, row)
                local col = (j - 1) % 3
                local rIdx = math.floor((j - 1) / 3)
                b:SetSize(200, 20)
                b:SetPoint("TOPLEFT", 12 + col * 212, -28 - rIdx * 22)
                b.icon = b:CreateTexture(nil, "ARTWORK")
                b.icon:SetSize(14, 14)
                b.icon:SetPoint("LEFT", 0, 0)
                b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                b.txt:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
                row.bars[j] = b
            end
        end

        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[alt.classFile]) or { r = 1, g = 0.85, b = 0.4 }
        row.name:SetText(string.format("%s (Lv %d)", alt.name, alt.level or 1))
        row.name:SetTextColor(cc.r, cc.g, cc.b)

        for _, b in ipairs(row.bars) do b:Hide() end
        for j, p in ipairs(alt.professions or {}) do
            if j <= 6 then
                local b = row.bars[j]
                b.icon:SetTexture(p.icon or 134400)
                b.txt:SetText(string.format("%s: |cffe6c052%d|r/%d", p.name, p.skill, p.maxSkill))
                b:Show()
            end
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 80
        row:Show()
    end
    profsView.scrollChild:SetHeight(math.max(y, 1))
end

local function RefreshSendMaterialsView()
    if not sendView or not sendView:IsShown() then return end

    local matches = FindSendMatches()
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
            row:SetSize(650, 32)
            sendRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(20, 20)
            row.icon:SetPoint("LEFT", 8, 0)
            row.txt = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.txt:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
            row.txt:SetWidth(490)
            row.txt:SetJustifyH("LEFT")
            row.btn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
            row.btn:SetSize(92, 22)
            row.btn:SetPoint("RIGHT", -8, 0)
            ns.UI:ApplyBackdrop(row.btn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
            local bt = row.btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            bt:SetPoint("CENTER")
            bt:SetText("Fill Mail")
        end

        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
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
local function RefreshCooldownsTab()
    if not cdFrame or not cdFrame:IsShown() then return end
    SaveCurrentCharacterSnapshot()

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
                remaining = rem,
            })
        end
    end

    table.sort(allCDs, function(a, b)
        return a.remaining < b.remaining
    end)

    cdFrame.summary:SetText(string.format("Ready now: |cff44dd66%d|r   •   On cooldown: |cffffcc33%d|r   •   Across %d character(s)", readyCount, activeCount, #list))

    for _, r in ipairs(cdRows) do r:Hide() end
    local y = 0
    for i, entry in ipairs(allCDs) do
        local row = cdRows[i]
        if not row then
            row = CreateFrame("Frame", nil, cdFrame.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(650, 30)
            cdRows[i] = row
            row.char = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.char:SetPoint("LEFT", 12, 0)
            row.char:SetWidth(140)
            row.char:SetJustifyH("LEFT")
            row.label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.label:SetPoint("LEFT", 160, 0)
            row.status = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.status:SetPoint("RIGHT", -12, 0)
        end

        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.altClass]) or { r = 1, g = 0.85, b = 0.4 }
        row.char:SetText(entry.altName)
        row.char:SetTextColor(cc.r, cc.g, cc.b)
        row.label:SetText(entry.label)
        row.status:SetText(FormatRemaining(entry.remaining))

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 34
        row:Show()
    end

    cdFrame.scrollChild:SetHeight(math.max(y, 1))
    cdFrame.emptyLabel:SetShown(#allCDs == 0)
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
    charsView.scrollChild:SetSize(650, 1)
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
    profsView.scrollChild:SetSize(650, 1)
    pScroll:SetScrollChild(profsView.scrollChild)

    -- 3. Send materials view
    sendView = CreateFrame("Frame", nil, f)
    sendView:SetPoint("TOPLEFT", 0, -44)
    sendView:SetPoint("BOTTOMRIGHT", 0, 0)
    sendView:Hide()
    local sendInfo = sendView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    sendInfo:SetPoint("TOPLEFT", 14, -2)
    sendInfo:SetText("Items in your bags that another character on this realm needs for their guide or Item Tracker. Open a mailbox and click Fill Mail.")
    local sScroll = CreateFrame("ScrollFrame", nil, sendView, "UIPanelScrollFrameTemplate")
    sScroll:SetPoint("TOPLEFT", 12, -26)
    sScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    sendView.scrollChild = CreateFrame("Frame", nil, sScroll)
    sendView.scrollChild:SetSize(650, 1)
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

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Profession Cooldowns")

    f.summary = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.summary:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -66)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    f.scrollChild = CreateFrame("Frame", nil, scroll)
    f.scrollChild:SetSize(650, 1)
    scroll:SetScrollChild(f.scrollChild)

    f.emptyLabel = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.emptyLabel:SetPoint("CENTER", scroll, "CENTER", 0, 20)
    f.emptyLabel:SetText("None of your characters have profession cooldowns yet.\nAlchemists (Transmutes), Tailors (Mooncloth), and Salt Shakers appear here automatically.")
    f.emptyLabel:SetTextColor(0.7, 0.7, 0.7)

    f:SetScript("OnShow", RefreshCooldownsTab)
    return f
end

-- =========================
-- EVENTS
-- =========================
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", function()
    if not Alts._enabled then return end
    SaveCurrentCharacterSnapshot()
    if altsFrame and altsFrame:IsShown() then
        if activeAltSub == "CHARACTERS" then RefreshCharactersView()
        elseif activeAltSub == "PROFESSIONS" then RefreshProfsMatrixView()
        else RefreshSendMaterialsView() end
    end
    if cdFrame and cdFrame:IsShown() then
        RefreshCooldownsTab()
    end
end)

function Alts:OnEnable()
    JimJimDB.alts = JimJimDB.alts or {}
    SaveCurrentCharacterSnapshot()

    ev:RegisterEvent("PLAYER_MONEY")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")
    ev:RegisterEvent("SKILL_LINES_CHANGED")
    ev:RegisterEvent("PLAYER_LEVEL_UP")
    ev:RegisterEvent("TRADE_SKILL_SHOW")
    ev:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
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