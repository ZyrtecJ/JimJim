local _, ns = ...

local Home = ns:RegisterModule("Home", {
    name = "Home Dashboard",
    description = "Character overview, stats, Merchant's Favor, clickable professions, and next steps",
})

local sessionStartGold = nil

local GATHER_SET = {
    ["Mining"] = true, ["Herbalism"] = true, ["Skinning"] = true, ["Fishing"] = true,
}

local function FormatDuration(seconds)
    seconds = math.floor(tonumber(seconds) or 0)
    local d = math.floor(seconds / 86400)
    local h = math.floor((seconds % 86400) / 3600)
    local m = math.floor((seconds % 3600) / 60)
    if d > 0 then
        return string.format("%dd %dh %dm", d, h, m)
    elseif h > 0 then
        return string.format("%dh %dm", h, m)
    end
    return string.format("%dm", m)
end

local function GetAverageDurability()
    local curTotal, maxTotal = 0, 0
    local lowestPct = 100
    for slot = 1, 18 do
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max and max > 0 then
            curTotal = curTotal + cur
            maxTotal = maxTotal + max
            local slotPct = math.floor((cur / max) * 100 + 0.5)
            if slotPct < lowestPct then lowestPct = slotPct end
        end
    end
    if maxTotal == 0 then return 100, 100 end
    return math.floor((curTotal / maxTotal) * 100 + 0.5), lowestPct
end

local function GetBagCounts()
    local free, total, waylaidCount = 0, 0, 0
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumFreeSlots) then
        return free, total, waylaidCount
    end
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        if slots > 0 then
            total = total + slots
            local bagFree = C_Container.GetContainerNumFreeSlots(bag) or 0
            free = free + bagFree
            for slot = 1, slots do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID then
                    local name = info.itemName or ns:SafeGetItemInfo(info.itemID)
                    if name then
                        local ln = string.lower(name)
                        if ln:find("waylaid", 1, true) or ln:find("supply crate", 1, true) or ln:find("sealed crate", 1, true) then
                            waylaidCount = waylaidCount + (info.stackCount or 1)
                        end
                    end
                end
            end
        end
    end
    return free, total, waylaidCount
end

local function GetFavorAndSupplyRep()
    local favor = ns:GetMerchantsFavorCount()
    local _, standingLabel, cur, max, _, isExalted = ns:GetSupplyReputation()
    return favor, standingLabel, cur, max, isExalted
end

function ns:GetCampBenefitStatus()
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        for i = 1, 40 do
            local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
            if not aura then break end
            if aura.name and string.lower(aura.name):find("camp benefit", 1, true) then
                if aura.expirationTime and aura.expirationTime > GetTime() then
                    local rem = math.ceil((aura.expirationTime - GetTime()) / 60)
                    return "|cff44dd66Camp Benefits Active (" .. rem .. "m)|r"
                end
                return "|cff44dd66Camp Benefits Active|r"
            end
        end
    elseif UnitBuff then
        for i = 1, 40 do
            local name, _, _, _, _, expTime = UnitBuff("player", i)
            if not name then break end
            if string.lower(name):find("camp benefit", 1, true) then
                if expTime and expTime > GetTime() then
                    local rem = math.ceil((expTime - GetTime()) / 60)
                    return "|cff44dd66Camp Benefits Active (" .. rem .. "m)|r"
                end
                return "|cff44dd66Camp Benefits Active|r"
            end
        end
    end
    return "|cff888888No Camp Benefits (/sit near a campfire)|r"
end

local function CreateStatCard(parent, titleText, iconPath, width, height)
    local card = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate")
    card:SetSize(width, height)
    ns.UI:ApplyBackdrop(card, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)

    card.iconHolder = ns.UI:CreateFramedIcon(card, 28)
    card.iconHolder:SetPoint("TOPLEFT", 10, -10)
    card.iconHolder.tex:SetTexture(iconPath or 134400)

    card.label = card:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    card.label:SetPoint("TOPLEFT", card.iconHolder, "TOPRIGHT", 8, 1)
    card.label:SetWidth(width - 54)
    card.label:SetJustifyH("LEFT")
    card.label:SetWordWrap(false)
    card.label:SetText(string.upper(titleText))

    card.value = card:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    card.value:SetPoint("TOPLEFT", card.label, "BOTTOMLEFT", 0, -3)
    card.value:SetWidth(width - 54)
    card.value:SetJustifyH("LEFT")
    card.value:SetWordWrap(false)

    card.sub = card:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    card.sub:SetPoint("BOTTOMLEFT", 10, 6)
    card.sub:SetWidth(width - 20)
    card.sub:SetJustifyH("LEFT")
    card.sub:SetWordWrap(false)
    return card
end

local function BuildHomeTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()

    local modelCard = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    modelCard:SetPoint("TOPLEFT", 14, -14)
    modelCard:SetSize(218, 352)
    ns.UI:ApplyBackdrop(modelCard, { 0.09, 0.08, 0.07, 0.95 }, ns.UI.COLORS.borderSoft, 10)

    local model = CreateFrame("PlayerModel", nil, modelCard)
    model:SetPoint("TOPLEFT", 8, -8)
    model:SetPoint("BOTTOMRIGHT", -8, 28)
    model:SetUnit("player")

    local facing = 0
    local lastX = 0
    local function ModelDragUpdate(self)
        local curX = GetCursorPosition()
        facing = facing + (curX - lastX) * 0.015
        lastX = curX
        if self.SetFacing then self:SetFacing(facing) end
    end
    model:EnableMouse(true)
    model:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            lastX = GetCursorPosition()
            self:SetScript("OnUpdate", ModelDragUpdate)
        end
    end)
    model:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    model:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)

    local dragHint = modelCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    dragHint:SetPoint("BOTTOM", 0, 10)
    dragHint:SetText("Drag to rotate")

    local header = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    header:SetPoint("TOPLEFT", modelCard, "TOPRIGHT", 16, -2)

    local subHeader = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subHeader:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -4)
    subHeader:SetTextColor(0.75, 0.72, 0.65)

    local campStatusText = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    campStatusText:SetPoint("TOPRIGHT", -16, -18)

    local goldCard = CreateStatCard(f, "Gold", "Interface\\Icons\\INV_Misc_Coin_01", 200, 60)
    goldCard:SetPoint("TOPLEFT", subHeader, "BOTTOMLEFT", 0, -14)
    goldCard:SetScript("OnClick", function() if ns.ShowMainWindow then ns:ShowMainWindow("Gold") end end)

    local xpCard = CreateStatCard(f, "Experience", "Interface\\Icons\\INV_Misc_Book_11", 200, 60)
    xpCard:SetPoint("LEFT", goldCard, "RIGHT", 10, 0)

    local favorCard = CreateStatCard(f, "Merchant's Favor", "Interface\\Icons\\INV_Crate_04", 200, 60)
    favorCard:SetPoint("LEFT", xpCard, "RIGHT", 10, 0)
    favorCard:SetScript("OnClick", function() if ns.ShowMainWindow then ns:ShowMainWindow("Camping") end end)

    local duraCard = CreateStatCard(f, "Durability", "Interface\\Icons\\Trade_BlackSmithing", 200, 60)
    duraCard:SetPoint("TOPLEFT", goldCard, "BOTTOMLEFT", 0, -10)

    local bagCard = CreateStatCard(f, "Bag Space", "Interface\\Icons\\INV_Misc_Bag_08", 200, 60)
    bagCard:SetPoint("LEFT", duraCard, "RIGHT", 10, 0)

    local timeCard = CreateStatCard(f, "Time Played", "Interface\\Icons\\Spell_Nature_TimeStop", 200, 60)
    timeCard:SetPoint("LEFT", bagCard, "RIGHT", 10, 0)
    timeCard:SetScript("OnClick", function() RequestTimePlayed() end)

    local profTitle = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    profTitle:SetPoint("TOPLEFT", duraCard, "BOTTOMLEFT", 0, -14)
    profTitle:SetText("PROFESSIONS   |cff666666(Click any profession to open its 1-300 Guide)|r")

    local profBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    profBox:SetPoint("TOPLEFT", profTitle, "BOTTOMLEFT", 0, -6)
    profBox:SetSize(620, 130)
    ns.UI:ApplyBackdrop(profBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)

    local profRows = {}
    for i = 1, 6 do
        local row = CreateFrame("Button", nil, profBox)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        local col = (i - 1) % 2
        local r = math.floor((i - 1) / 2)
        row:SetSize(290, 34)
        row:SetPoint("TOPLEFT", 12 + col * 304, -10 - r * 38)

        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints()
        row.bg:SetColorTexture(0, 0, 0, 0)

        row.iconHolder = ns.UI:CreateFramedIcon(row, 20)
        row.iconHolder:SetPoint("TOPLEFT", 4, -1)

        row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.name:SetPoint("LEFT", row.iconHolder, "RIGHT", 6, 0)

        row.val = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        row.val:SetPoint("TOPRIGHT", -4, -4)

        row.bar = CreateFrame("StatusBar", nil, row)
        row.bar:SetPoint("BOTTOMLEFT", 4, 2)
        row.bar:SetPoint("BOTTOMRIGHT", -4, 2)
        row.bar:SetHeight(6)
        row.bar:SetStatusBarTexture(ns.UI:GetBarTexture())
        row.bar:SetStatusBarColor(0.85, 0.65, 0.20)

        local barBg = row.bar:CreateTexture(nil, "BACKGROUND")
        barBg:SetAllPoints()
        barBg:SetColorTexture(0.04, 0.04, 0.04, 0.9)

        row:SetScript("OnEnter", function(self) self.bg:SetColorTexture(unpack(ns.UI.COLORS.hover)) end)
        row:SetScript("OnLeave", function(self) self.bg:SetColorTexture(0, 0, 0, 0) end)

        row:Hide()
        profRows[i] = row
    end

    local nextTitle = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    nextTitle:SetPoint("TOPLEFT", modelCard, "BOTTOMLEFT", 0, -14)
    nextTitle:SetText("NEXT STEPS & RECOMMENDATIONS")

    local nextBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    nextBox:SetPoint("TOPLEFT", nextTitle, "BOTTOMLEFT", 0, -6)
    nextBox:SetPoint("BOTTOMRIGHT", -14, 12)
    ns.UI:ApplyBackdrop(nextBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)

    local nextHint = nextBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    nextHint:SetPoint("TOPLEFT", 12, -12)
    nextHint:SetText("Open Professions to view your leveling guides.")
    nextHint:SetTextColor(0.75, 0.72, 0.65)

    local nextBtns = {}
    for i = 1, 5 do
        local nb = CreateFrame("Button", nil, nextBox)
        nb:SetHeight(22)
        nb:SetPoint("TOPLEFT", 10, -8 - (i - 1) * 23)
        nb:SetPoint("RIGHT", -10, 0)

        nb.bg = nb:CreateTexture(nil, "BACKGROUND")
        nb.bg:SetAllPoints()
        nb.bg:SetColorTexture(0, 0, 0, 0)

        nb.iconHolder = ns.UI:CreateFramedIcon(nb, 20)
        nb.iconHolder:SetPoint("LEFT", 4, 0)

        nb.open = nb:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        nb.open:SetPoint("RIGHT", -4, 0)
        nb.open:SetText("OPEN >")

        nb.txt = nb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        nb.txt:SetPoint("LEFT", nb.iconHolder, "RIGHT", 8, 0)
        nb.txt:SetPoint("RIGHT", nb.open, "LEFT", -8, 0)
        nb.txt:SetJustifyH("LEFT")
        nb.txt:SetWordWrap(false)

        nb:SetScript("OnClick", function(self)
            local s = self._sugg
            if s and ns.OpenProfessionGuide then ns:OpenProfessionGuide(s.profName, s.isGather) end
        end)
        nb:SetScript("OnEnter", function(self)
            local s = self._sugg
            if not s then return end
            self.bg:SetColorTexture(unpack(ns.UI.COLORS.hover))
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(s.title, 1, 0.85, 0.35)
            GameTooltip:AddLine(s.detail, 0.9, 0.9, 0.9, true)
            if s.mats then
                for _, m in ipairs(s.mats) do
                    local have = ns:SafeGetItemCount(m.id, true)
                    GameTooltip:AddLine(string.format("  • %s: %d / %d", m.name, have, m.qty), 0.7, 0.85, 1.0)
                end
            end
            GameTooltip:AddLine("Click to open guide >", 0.3, 0.9, 0.4)
            GameTooltip:Show()
        end)
        nb:SetScript("OnLeave", function(self)
            self.bg:SetColorTexture(0, 0, 0, 0)
            GameTooltip:Hide()
        end)

        nb:Hide()
        nextBtns[i] = nb
    end

    for _, row in ipairs(profRows) do
        row:SetScript("OnClick", function(self)
            if self._profName and ns.OpenProfessionGuide then
                ns:OpenProfessionGuide(self._profName, self._isGather)
            end
        end)
    end

    local function Refresh()
        model:SetUnit("player")
        facing = 0

        local playerName = UnitName("player")
        local level = UnitLevel("player") or 1
        local maxLv = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
        local race = UnitRace("player") or ""
        local classDisplay, classFile = UnitClass("player")
        local classColor = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]) or { r = 1, g = 0.85, b = 0.4 }
        local zoneName = (GetRealZoneText and GetRealZoneText()) or ""
        header:SetText(playerName)
        header:SetTextColor(classColor.r, classColor.g, classColor.b)
        subHeader:SetText(string.format("Level %d %s %s%s", level, race, classDisplay or "", zoneName ~= "" and ("   •   |cffe6c052" .. zoneName .. "|r") or ""))
        campStatusText:SetText(ns:GetCampBenefitStatus())

        local curMoney = GetMoney() or 0
        if not sessionStartGold then sessionStartGold = curMoney end
        local netSession = curMoney - sessionStartGold
        goldCard.value:SetText(ns:FormatMoney(curMoney))
        if netSession > 0 then
            goldCard.sub:SetText("|cff44dd66Session: +" .. ns:FormatMoney(netSession) .. "|r")
        elseif netSession < 0 then
            goldCard.sub:SetText("|cffff5555Session: " .. ns:FormatMoney(netSession) .. "|r")
        else
            goldCard.sub:SetText("Session: 0c  •  Click >")
        end

        if level >= maxLv then
            xpCard.value:SetText("|cffe6c052Max Level (" .. maxLv .. ")|r")
            xpCard.sub:SetText("Fully leveled")
        else
            local xp, xpMax = UnitXP("player") or 0, UnitXPMax("player") or 1
            local pct = math.floor((xp / math.max(xpMax, 1)) * 100 + 0.5)
            xpCard.value:SetText(string.format("%d%%  |cff888888(%d / %d)|r", pct, xp, xpMax))
            local rested = GetXPExhaustion()
            local restPct = rested and math.floor((rested / math.max(xpMax, 1)) * 100 + 0.5) or 0
            xpCard.sub:SetText(rested and rested > 0 and string.format("|cff4488ffRested: %d (%d%%)|r", rested, restPct) or "No Rested XP")
        end

        local dura, lowestDura = GetAverageDurability()
        local duraColor = dura >= 75 and "|cff44dd66" or (dura >= 40 and "|cffffcc33" or "|cffff4444")
        duraCard.value:SetText(duraColor .. dura .. "%|r")
        duraCard.sub:SetText(lowestDura < dura and string.format("Lowest piece: %d%%", lowestDura) or "All gear healthy")

        local free, total, waylaidCount = GetBagCounts()
        local bagColor = free <= 4 and "|cffff5555" or (free <= 10 and "|cffffcc33" or "|cffffffff")
        bagCard.value:SetText(string.format("%s%d|r / %d free", bagColor, free, total))
        bagCard.sub:SetText(waylaidCount > 0 and string.format("|cffe6c052%d Waylaid Crate(s) in bags|r", waylaidCount) or string.format("%d slots used", total - free))

        local favor, repStand, repCur, repMax, isExalted = GetFavorAndSupplyRep()
        favorCard.value:SetText(string.format("|cffe6c052%d|r Favor", favor))
        favorCard.sub:SetText(isExalted and (repStand .. " (Max)  •  Click >") or string.format("%s (%d/%d)  •  Click >", repStand, repCur, repMax))

        if JimJimCharDB and JimJimCharDB.timePlayed then
            timeCard.value:SetText(FormatDuration(JimJimCharDB.timePlayed))
            timeCard.sub:SetText("Click to refresh")
        else
            timeCard.value:SetText("|cff888888--|r")
            timeCard.sub:SetText("Click to query /played")
        end

        for _, row in ipairs(profRows) do row:Hide() end
        local shown = 0
        local profList = {}
        for name, info in pairs(ns:GetMyProfessions()) do
            table.insert(profList, { name = name, info = info })
        end
        table.sort(profList, function(a, b) return a.name < b.name end)
        for _, item in ipairs(profList) do
            if shown < #profRows then
                shown = shown + 1
                local row = profRows[shown]
                local curS, maxS = item.info.skill or 0, math.max(item.info.max or 1, 1)
                row._profName = item.name
                row._isGather = GATHER_SET[item.name] == true
                row.iconHolder.tex:SetTexture(item.info.icon or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[item.name]) or 134400)
                row.name:SetText(item.name)
                row.val:SetText(string.format("%d / %d", curS, maxS))
                row.bar:SetMinMaxValues(0, maxS)
                row.bar:SetValue(curS)
                if curS >= 300 then
                    row.bar:SetStatusBarColor(0.27, 0.85, 0.40)
                elseif curS >= maxS then
                    row.bar:SetStatusBarColor(0.95, 0.55, 0.20)
                else
                    row.bar:SetStatusBarColor(0.85, 0.65, 0.20)
                end
                row:Show()
            end
        end

        for _, nb in ipairs(nextBtns) do nb:Hide() end
        if ns.GetNextStepSuggestions and ns:IsModuleEnabled("Professions") then
            local suggs = ns:GetNextStepSuggestions()
            nextHint:SetShown(#suggs == 0)
            for i = 1, math.min(#suggs, #nextBtns) do
                local s = suggs[i]
                local nb = nextBtns[i]
                nb._sugg = s
                nb.iconHolder.tex:SetTexture(s.icon or 134400)
                nb.txt:SetText(s.title .. "  |cff888888" .. s.detail .. "|r")
                nb:Show()
            end
        else
            nextHint:SetShown(true)
        end
    end

    Home._refresh = Refresh
    f:SetScript("OnShow", Refresh)
    return f
end

local homeEv = CreateFrame("Frame")
homeEv:SetScript("OnEvent", function(_, event, unit)
    if not Home._enabled then return end
    if event == "UNIT_AURA" and unit ~= "player" then return end
    if Home._refresh and ns.mainFrame and ns.mainFrame:IsShown() and ns.activeTab == "Home" then
        Home._refresh()
    end
end)

function Home:OnEnable()
    homeEv:RegisterEvent("PLAYER_MONEY")
    homeEv:RegisterEvent("PLAYER_XP_UPDATE")
    homeEv:RegisterEvent("BAG_UPDATE_DELAYED")
    homeEv:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
    homeEv:RegisterEvent("SKILL_LINES_CHANGED")
    homeEv:RegisterEvent("UNIT_AURA")
    homeEv:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    homeEv:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
    ns:RegisterTab("Home", BuildHomeTab, function()
        if Home._refresh then Home._refresh() end
    end)
    if ns.mainFrame and ns.activeTab == "Home" then
        ns:SelectTab("Home")
    end
end

function Home:OnDisable()
    homeEv:UnregisterAllEvents()
end

function ns:OnTimePlayedUpdated()
    if Home._enabled and Home._refresh and ns.mainFrame and ns.mainFrame:IsShown() and ns.activeTab == "Home" then
        Home._refresh()
    end
end