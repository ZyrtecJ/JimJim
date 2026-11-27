local _, ns = ...

local Home = ns:RegisterModule("Home", {
    name = "Home Dashboard",
    description = "Character overview, stats, professions, and next steps",
})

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
    for slot = 1, 18 do
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max and max > 0 then
            curTotal = curTotal + cur
            maxTotal = maxTotal + max
        end
    end
    if maxTotal == 0 then return 100 end
    return math.floor((curTotal / maxTotal) * 100 + 0.5)
end

local function GetBagCounts()
    local free, total = 0, 0
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        if slots > 0 then
            total = total + slots
            local bagFree = C_Container.GetContainerNumFreeSlots(bag) or 0
            free = free + bagFree
        end
    end
    return free, total
end

local function CreateStatCard(parent, titleText, width, height)
    local card = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate")
    card:SetSize(width, height)
    ns.UI:ApplyBackdrop(card, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)

    card.label = card:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    card.label:SetPoint("TOPLEFT", 10, -8)
    card.label:SetText(string.upper(titleText))

    card.value = card:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    card.value:SetPoint("TOPLEFT", card.label, "BOTTOMLEFT", 0, -4)

    card.sub = card:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    card.sub:SetPoint("BOTTOMLEFT", 10, 6)
    return card
end

local function BuildHomeTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()

    local modelCard = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    modelCard:SetPoint("TOPLEFT", 14, -14)
    modelCard:SetSize(210, 380)
    ns.UI:ApplyBackdrop(modelCard, { 0.09, 0.08, 0.07, 0.95 }, ns.UI.COLORS.borderSoft, 10)

    local model = CreateFrame("PlayerModel", nil, modelCard)
    model:SetPoint("TOPLEFT", 8, -8)
    model:SetPoint("BOTTOMRIGHT", -8, 28)
    model:SetUnit("player")

    local facing = 0
    local dragging = false
    local lastX = 0
    model:EnableMouse(true)
    model:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            dragging = true
            lastX = GetCursorPosition()
        end
    end)
    model:SetScript("OnMouseUp", function() dragging = false end)
    model:SetScript("OnUpdate", function(self)
        if dragging then
            local curX = GetCursorPosition()
            facing = facing + (curX - lastX) * 0.015
            lastX = curX
            if self.SetFacing then self:SetFacing(facing) end
        end
    end)

    local dragHint = modelCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    dragHint:SetPoint("BOTTOM", 0, 10)
    dragHint:SetText("Drag to rotate")

    local header = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    header:SetPoint("TOPLEFT", modelCard, "TOPRIGHT", 16, -2)

    local subHeader = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subHeader:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -4)
    subHeader:SetTextColor(0.75, 0.72, 0.65)

    local goldCard = CreateStatCard(f, "Gold", 215, 58)
    goldCard:SetPoint("TOPLEFT", subHeader, "BOTTOMLEFT", 0, -14)

    local xpCard = CreateStatCard(f, "XP", 215, 58)
    xpCard:SetPoint("LEFT", goldCard, "RIGHT", 10, 0)

    local duraCard = CreateStatCard(f, "Durability", 140, 58)
    duraCard:SetPoint("TOPLEFT", goldCard, "BOTTOMLEFT", 0, -10)

    local bagCard = CreateStatCard(f, "Bag Space", 140, 58)
    bagCard:SetPoint("LEFT", duraCard, "RIGHT", 10, 0)

    local timeCard = CreateStatCard(f, "Time Played", 140, 58)
    timeCard:SetPoint("LEFT", bagCard, "RIGHT", 10, 0)
    timeCard:EnableMouse(true)
    timeCard:SetScript("OnMouseUp", function()
        RequestTimePlayed()
    end)

    local profTitle = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    profTitle:SetPoint("TOPLEFT", duraCard, "BOTTOMLEFT", 0, -18)
    profTitle:SetText("PROFESSIONS")

    local profBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    profBox:SetPoint("TOPLEFT", profTitle, "BOTTOMLEFT", 0, -6)
    profBox:SetSize(440, 130)
    ns.UI:ApplyBackdrop(profBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)

    local profRows = {}
    for i = 1, 6 do
        local row = CreateFrame("Frame", nil, profBox)
        local col = (i - 1) % 2
        local r = math.floor((i - 1) / 2)
        row:SetSize(200, 34)
        row:SetPoint("TOPLEFT", 12 + col * 212, -10 - r * 38)

        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("TOPLEFT", 0, -2)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)

        row.val = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        row.val:SetPoint("TOPRIGHT", 0, -4)

        row.bar = CreateFrame("StatusBar", nil, row)
        row.bar:SetPoint("BOTTOMLEFT", 0, 2)
        row.bar:SetPoint("BOTTOMRIGHT", 0, 2)
        row.bar:SetHeight(6)
        row.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        row.bar:SetStatusBarColor(0.85, 0.65, 0.20)

        local barBg = row.bar:CreateTexture(nil, "BACKGROUND")
        barBg:SetAllPoints()
        barBg:SetColorTexture(0.05, 0.05, 0.05, 0.9)

        row:Hide()
        profRows[i] = row
    end

    local nextTitle = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    nextTitle:SetPoint("TOPLEFT", modelCard, "BOTTOMLEFT", 0, -14)
    nextTitle:SetText("NEXT STEPS")

    local nextBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    nextBox:SetPoint("TOPLEFT", nextTitle, "BOTTOMLEFT", 0, -6)
    nextBox:SetPoint("BOTTOMRIGHT", -14, 14)
    ns.UI:ApplyBackdrop(nextBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)

    local nextHint = nextBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    nextHint:SetPoint("TOPLEFT", 12, -12)
    nextHint:SetText("Open Professions to view your leveling guides.")
    nextHint:SetTextColor(0.75, 0.72, 0.65)

    local nextBtns = {}
    for i = 1, 4 do
        local nb = CreateFrame("Button", nil, nextBox)
        nb:SetHeight(20)
        nb:SetPoint("TOPLEFT", 10, -8 - (i - 1) * 21)
        nb:SetPoint("RIGHT", -10, 0)

        nb.bg = nb:CreateTexture(nil, "BACKGROUND")
        nb.bg:SetAllPoints()
        nb.bg:SetColorTexture(0, 0, 0, 0)

        nb.icon = nb:CreateTexture(nil, "ARTWORK")
        nb.icon:SetSize(16, 16)
        nb.icon:SetPoint("LEFT", 4, 0)
        nb.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        nb.open = nb:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        nb.open:SetPoint("RIGHT", -4, 0)
        nb.open:SetText("OPEN >")

        nb.txt = nb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        nb.txt:SetPoint("LEFT", nb.icon, "RIGHT", 8, 0)
        nb.txt:SetPoint("RIGHT", nb.open, "LEFT", -8, 0)
        nb.txt:SetJustifyH("LEFT")
        nb.txt:SetWordWrap(false)

        nb:SetScript("OnEnter", function(self)
            self.bg:SetColorTexture(unpack(ns.UI.COLORS.hover))
        end)
        nb:SetScript("OnLeave", function(self)
            self.bg:SetColorTexture(0, 0, 0, 0)
        end)

        nb:Hide()
        nextBtns[i] = nb
    end

    local function Refresh()
        model:SetUnit("player")

        local playerName = UnitName("player")
        local level = UnitLevel("player")
        local race = UnitRace("player") or ""
        local classDisplay, classFile = UnitClass("player")
        local classColor = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]) or { r = 1, g = 0.85, b = 0.4 }
        header:SetText(playerName)
        header:SetTextColor(classColor.r, classColor.g, classColor.b)
        subHeader:SetText(string.format("Level %d %s %s", level, race, classDisplay or ""))

        goldCard.value:SetText(ns:FormatMoney(GetMoney()))

        local xp, xpMax = UnitXP("player") or 0, UnitXPMax("player") or 1
        local pct = math.floor((xp / math.max(xpMax, 1)) * 100 + 0.5)
        xpCard.value:SetText(string.format("%d%%  |cff888888(%d / %d)|r", pct, xp, xpMax))
        local rested = GetXPExhaustion()
        xpCard.sub:SetText(rested and rested > 0 and ("|cff4488ffRested: " .. rested .. "|r") or "")

        local dura = GetAverageDurability()
        local duraColor = dura >= 75 and "|cff44dd66" or (dura >= 40 and "|cffffcc33" or "|cffff4444")
        duraCard.value:SetText(duraColor .. dura .. "%|r")

        local free, total = GetBagCounts()
        bagCard.value:SetText(string.format("%d / %d free", free, total))

        if JimJimCharDB and JimJimCharDB.timePlayed then
            timeCard.value:SetText(FormatDuration(JimJimCharDB.timePlayed))
            timeCard.sub:SetText("Click to refresh")
        else
            timeCard.value:SetText("|cff888888--|r")
            timeCard.sub:SetText("Click to query /played")
        end

        for _, row in ipairs(profRows) do row:Hide() end
        local shown = 0
        if GetProfessions and GetProfessionInfo then
            for i = 1, 6 do
                local profIndex = select(i, GetProfessions())
                if profIndex then
                    local name, icon, skill, maxSkill = GetProfessionInfo(profIndex)
                    if name and shown < #profRows then
                        shown = shown + 1
                        local row = profRows[shown]
                        row.icon:SetTexture(icon)
                        row.name:SetText(name)
                        row.val:SetText(string.format("%d / %d", skill or 0, maxSkill or 1))
                        row.bar:SetMinMaxValues(0, math.max(maxSkill or 1, 1))
                        row.bar:SetValue(skill or 0)
                        row:Show()
                    end
                end
            end
        end

        for _, nb in ipairs(nextBtns) do nb:Hide() end
        if ns.GetNextStepSuggestions and ns:IsModuleEnabled("Professions") then
            local suggs = ns:GetNextStepSuggestions()
            nextHint:SetShown(#suggs == 0)
            for i = 1, math.min(#suggs, #nextBtns) do
                local s = suggs[i]
                local nb = nextBtns[i]
                nb.icon:SetTexture(s.icon or 134400)
                nb.txt:SetText(s.title .. "  |cff888888" .. s.detail .. "|r")
                nb:SetScript("OnClick", function()
                    if ns.OpenProfessionGuide then ns:OpenProfessionGuide(s.profName, s.isGather) end
                end)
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

function Home:OnEnable()
    ns:RegisterTab("Home", BuildHomeTab, function()
        if Home._refresh then Home._refresh() end
    end)
    if ns.mainFrame and ns.activeTab == "Home" then
        ns:SelectTab("Home")
    end
end

function ns:OnTimePlayedUpdated()
    if Home._refresh and ns.mainFrame and ns.mainFrame:IsShown() and ns.activeTab == "Home" then
        Home._refresh()
    end
end