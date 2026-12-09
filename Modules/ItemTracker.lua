local _, ns = ...

local ItemTracker = ns:RegisterModule("ItemTracker", {
    name = "Shopping List",
    description = "Floating cascading Shopping List for crafting and farming materials",
})

local COMMON_ITEMS = {
    [2589]   = "Linen Cloth",                 [2592]   = "Wool Cloth",                  [4306]   = "Silk Cloth",
    [4338]   = "Mageweave Cloth",             [14047]  = "Runecloth",                   [14256]  = "Felcloth",
    [2996]   = "Bolt of Linen Cloth",         [2997]   = "Bolt of Woolen Cloth",        [4305]   = "Bolt of Silk Cloth",
    [4339]   = "Bolt of Mageweave",           [14048]  = "Bolt of Runecloth",           [14227]  = "Ironweb Spider Silk",
    [2770]   = "Copper Ore",                  [2771]   = "Tin Ore",                     [2775]   = "Silver Ore",
    [2772]   = "Iron Ore",                    [2776]   = "Gold Ore",                    [3858]   = "Mithril Ore",
    [7911]   = "Truesilver Ore",              [10620]  = "Thorium Ore",                 [11370]  = "Dark Iron Ore",
    [2840]   = "Copper Bar",                  [3576]   = "Tin Bar",                     [2841]   = "Bronze Bar",
    [2842]   = "Silver Bar",                  [3575]   = "Iron Bar",                    [3859]   = "Steel Bar",
    [3577]   = "Gold Bar",                    [3860]   = "Mithril Bar",                 [6037]   = "Truesilver Bar",
    [12359]  = "Thorium Bar",                 [12360]  = "Arcanite Bar",                [12363]  = "Arcane Crystal",
    [2835]   = "Rough Stone",                 [2836]   = "Coarse Stone",                [2838]   = "Heavy Stone",
    [7912]   = "Solid Stone",                 [12365]  = "Dense Stone",                 [7910]   = "Star Ruby",
    [7909]   = "Aquamarine",                  [3864]   = "Citrine",                     [1206]   = "Moss Agate",
    [1210]   = "Shadowgem",                   [818]    = "Tigerseye",                   [1705]   = "Lesser Moonstone",
    [2934]   = "Ruined Leather Scraps",       [2318]   = "Light Leather",               [2319]   = "Medium Leather",
    [4234]   = "Heavy Leather",               [4304]   = "Thick Leather",               [8170]   = "Rugged Leather",
    [783]    = "Light Hide",                  [4232]   = "Medium Hide",                 [4235]   = "Heavy Hide",
    [4231]   = "Cured Light Hide",            [4233]   = "Cured Medium Hide",           [4236]   = "Cured Heavy Hide",
    [2447]   = "Peacebloom",                  [765]    = "Silverleaf",                  [2449]   = "Earthroot",
    [785]    = "Mageroyal",                   [2450]   = "Briarthorn",                  [2452]   = "Swiftthistle",
    [3820]   = "Stranglekelp",                [2453]   = "Bruiseweed",                  [3355]   = "Wild Steelbloom",
    [3356]   = "Kingsblood",                  [3357]   = "Liferoot",                    [3818]   = "Fadeleaf",
    [3821]   = "Goldthorn",                   [3358]   = "Khadgar's Whisker",           [4625]   = "Firebloom",
    [8831]   = "Purple Lotus",                [8838]   = "Sungrass",                    [8839]   = "Blindweed",
    [8845]   = "Ghost Mushroom",              [8846]   = "Gromsblood",                  [13464]  = "Golden Sansam",
    [13463]  = "Dreamfoil",                   [13465]  = "Mountain Silversage",         [13466]  = "Plaguebloom",
    [13467]  = "Icecap",                      [13468]  = "Black Lotus",                 [17034]  = "Maple Seed",
    [17035]  = "Stranglethorn Seed",          [247786] = "Mote of Magic",               [10940]  = "Strange Dust",
    [11083]  = "Soul Dust",                   [11137]  = "Vision Dust",                 [11176]  = "Dream Dust",
    [16204]  = "Illusion Dust",               [10938]  = "Lesser Magic Essence",        [10939]  = "Greater Magic Essence",
    [11082]  = "Greater Astral Essence",      [11135]  = "Greater Mystic Essence",      [11174]  = "Lesser Nether Essence",
    [11175]  = "Greater Nether Essence",      [16203]  = "Greater Eternal Essence",     [14343]  = "Small Brilliant Shard",
    [14344]  = "Large Brilliant Shard",       [6291]   = "Raw Brilliant Smallfish",     [6303]   = "Raw Slitherskin Mackerel",
    [6289]   = "Raw Longjaw Mud Snapper",     [6361]   = "Raw Rainbow Fin Albacore",    [6308]   = "Raw Bristle Whisker Catfish",
    [8365]   = "Raw Mithril Head Trout",      [4603]   = "Raw Spotted Yellowtail",      [13758]  = "Raw Redgill",
    [13759]  = "Raw Nightfin Snapper",        [6359]   = "Firefin Snapper",             [13422]  = "Stonescale Eel",
    [5504]   = "Tangy Clam Meat",             [7974]   = "Zesty Clam Meat",             [12184]  = "Raptor Flesh",
    [12207]  = "Giant Egg",                   [8932]   = "Alterac Swiss",               [2723]   = "Bottle of Dalaran Noir",
    [3174]   = "Spider Ichor",                [4470]   = "Simple Wood",                 [7077]   = "Heart of Fire",
    [7075]   = "Core of Earth",               [7080]   = "Essence of Water",            [7082]   = "Essence of Air",
}

local trackerFrame, addBox, qtyBox, suggestFrame, scrollChild
local rowPool, groupPool, suggestButtons = {}, {}, {}
local collapsedGroups = {}
local cachedCandidates = nil

local function SafeGetItemInfo(item) return ns:SafeGetItemInfo(item) end
local function SafeGetItemCount(itemID, includeBank) return ns:SafeGetItemCount(itemID, includeBank) end
local function SafeGetItemIcon(itemID) return ns:SafeGetItemIcon(itemID) end

local function TrySearchAuctionHouse(itemName)
    if not itemName or itemName == "" then return end
    if AuctionFrameBrowse and AuctionFrameBrowse:IsShown() and BrowseName and BrowseSearchButton then
        BrowseName:SetText(itemName)
        if BrowseSearchButton:IsEnabled() then BrowseSearchButton:Click() end
        ns:Print("Searching Auction House for: |cffe6c052" .. itemName .. "|r")
    elseif AuctionHouseFrame and AuctionHouseFrame:IsShown() and AuctionHouseFrame.SearchBar and AuctionHouseFrame.SearchBar.SearchBox then
        AuctionHouseFrame.SearchBar.SearchBox:SetText(itemName)
        if AuctionHouseFrame.SearchBar.StartSearch then
            pcall(AuctionHouseFrame.SearchBar.StartSearch, AuctionHouseFrame.SearchBar)
        end
        ns:Print("Searching Auction House for: |cffe6c052" .. itemName .. "|r")
    end
end

local function BuildSearchCandidates()
    if cachedCandidates then return cachedCandidates end
    local map = {}
    for id, name in pairs(COMMON_ITEMS) do map[id] = name end
    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        local maxBags = NUM_BAG_SLOTS or 4
        for bag = 0, maxBags do
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID then
                    local name = info.itemName or SafeGetItemInfo(info.itemID)
                    if name then map[info.itemID] = name end
                end
            end
        end
    end
    cachedCandidates = map
    return map
end

local RefreshTracker

local function HeaderOnClick(self)
    if not self._groupName then return end
    collapsedGroups[self._groupName] = not collapsedGroups[self._groupName]
    RefreshTracker()
end

local function HeaderDelOnClick(self)
    local grpName = self._groupName
    local list = JimJimCharDB and JimJimCharDB.trackedItems
    if not grpName or not list then return end
    for i = #list, 1, -1 do
        local src = (list[i].source and list[i].source ~= "") and list[i].source or "Custom Items"
        if src == grpName then table.remove(list, i) end
    end
    RefreshTracker()
end

local function RowMinusClick(self)
    local e = self._entry
    if not e then return end
    e.target = math.max(1, (tonumber(e.target) or 1) - (IsShiftKeyDown() and 5 or 1))
    RefreshTracker()
end

local function RowPlusClick(self)
    local e = self._entry
    if not e then return end
    e.target = (tonumber(e.target) or 1) + (IsShiftKeyDown() and 5 or 1)
    RefreshTracker()
end

local function RowDelClick(self)
    local e = self._entry
    local list = JimJimCharDB and JimJimCharDB.trackedItems
    if not e or not list then return end
    for idx, item in ipairs(list) do
        if item == e then table.remove(list, idx); break end
    end
    RefreshTracker()
end

local function RowMainClick(self)
    if not self._displayName then return end
    local e = self._entry
    local vPrice = e and ns.VENDOR_BUY_PRICES and ns.VENDOR_BUY_PRICES[e.itemID]
    if vPrice and not IsShiftKeyDown() then
        local ahP = ns.GetMarketPrice and ns:GetMarketPrice(e.itemID) or nil
        local ahNote = (ahP and ahP > vPrice) and string.format(" (AH is %s — +%s markup!)", ns:FormatMoney(ahP), ns:FormatMoney(ahP - vPrice)) or ""
        ns:Print(string.format("|cff44ddff[Vendor Item]|r |cffe6c052%s|r is sold by profession/trade vendors for %s%s. Do NOT overpay on the AH! |cffaaaaaa(Shift+Click to search AH anyway)|r",
            self._displayName, ns:FormatMoney(vPrice), ahNote))
        return
    end
    TrySearchAuctionHouse(self._displayName)
end

local function RowMainEnter(self)
    local e = self._entry
    if not e then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if self._itemLink then
        pcall(GameTooltip.SetHyperlink, GameTooltip, self._itemLink)
    else
        pcall(GameTooltip.SetItemByID, GameTooltip, e.itemID)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Shopping List Goal: " .. (self._groupName or "Custom Items"), 0.90, 0.75, 0.32)

    local inBags = SafeGetItemCount(e.itemID, false)
    local withBank = SafeGetItemCount(e.itemID, true)
    local inBank = math.max(0, withBank - inBags)
    local target = math.max(1, tonumber(e.target) or 1)
    local incBank = (JimJimCharDB and JimJimCharDB.trackerIncludeBank ~= false)
    local have = incBank and withBank or inBags
    local stillNeed = math.max(0, target - have)
    GameTooltip:AddLine(string.format("Owned: %d in bags, %d in bank  (%s)", inBags, inBank, stillNeed > 0 and ("need " .. stillNeed .. " more") or "Complete!"), 0.85, 0.92, 0.85)

    local pb = ns.GetReagentPriceBreakdown and ns:GetReagentPriceBreakdown(e.itemID, "market") or nil
    if pb and pb.isVendor and pb.vendorPrice then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("VENDOR ITEM: " .. ns:FormatMoney(pb.vendorPrice) .. " each — BUY FROM TRADE VENDOR!", 0.25, 0.90, 1.0)
        if pb.ahPrice then
            local diff = pb.ahPrice - pb.vendorPrice
            if diff > 0 then
                GameTooltip:AddLine(string.format("AH Price: %s each  |cffff5555(+%s markup — DO NOT BUY ON AH!)|r", ns:FormatMoney(pb.ahPrice), ns:FormatMoney(diff)), 1.0, 0.6, 0.4)
            else
                GameTooltip:AddLine(string.format("AH Price: %s each  |cff44dd66(Cheaper than vendor right now!)|r", ns:FormatMoney(pb.ahPrice)), 0.4, 0.95, 0.5)
            end
        end
    elseif pb and pb.limitedVendorPrice then
        GameTooltip:AddLine("Tip: Trade vendors occasionally stock limited qty for " .. ns:FormatMoney(pb.limitedVendorPrice) .. " ea.", 0.5, 0.9, 0.75, true)
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Shift+Click +/- buttons to adjust by 5", 0.65, 0.65, 0.65)
    if (AuctionFrameBrowse and AuctionFrameBrowse:IsShown()) or (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then
        if pb and pb.isVendor then
            GameTooltip:AddLine("Shift+Click row: Search AH anyway", 0.7, 0.7, 0.7)
        else
            GameTooltip:AddLine("Left-Click: Search on Auction House", 0.3, 0.9, 0.4)
        end
    end
    GameTooltip:Show()
end

local function RowMainLeave()
    GameTooltip:Hide()
end

RefreshTracker = function()
    if not trackerFrame or not trackerFrame:IsShown() then return end

    JimJimCharDB.trackedItems = JimJimCharDB.trackedItems or {}
    local list = JimJimCharDB.trackedItems
    local includeBank = JimJimCharDB.trackerIncludeBank ~= false

    for _, g in ipairs(groupPool) do g:Hide() end
    for _, r in ipairs(rowPool) do r:Hide() end

    local groups, groupMap = {}, {}
    for _, entry in ipairs(list) do
        local src = (entry.source and entry.source ~= "") and entry.source or "Custom Items"
        if not groupMap[src] then
            local grp = { name = src, items = {} }
            groupMap[src] = grp
            table.insert(groups, grp)
        end
        table.insert(groupMap[src].items, entry)
    end

    local y, rIdx = 0, 0
    for gIdx, grp in ipairs(groups) do
        local hdr = groupPool[gIdx]
        if not hdr then
            hdr = CreateFrame("Button", nil, scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            hdr:SetSize(296, 24)
            ns.UI:ApplyBackdrop(hdr, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
            hdr:SetScript("OnClick", HeaderOnClick)
            groupPool[gIdx] = hdr
            hdr.title = hdr:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            hdr.title:SetPoint("LEFT", 8, 0); hdr.title:SetWidth(256); hdr.title:SetJustifyH("LEFT"); hdr.title:SetWordWrap(false)
            hdr.del = CreateFrame("Button", nil, hdr, BackdropTemplateMixin and "BackdropTemplate")
            hdr.del:SetSize(18, 18); hdr.del:SetPoint("RIGHT", -4, 0)
            ns.UI:ApplyBackdrop(hdr.del, { 0.25, 0.10, 0.10, 0.95 }, { 0.65, 0.25, 0.25, 0.9 }, 6)
            hdr.del:SetScript("OnClick", HeaderDelOnClick)
            local dt = hdr.del:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); dt:SetPoint("CENTER"); dt:SetText("|cffff6666x|r")
        end

        local isCollapsed = collapsedGroups[grp.name] == true
        hdr._groupName = grp.name
        hdr.del._groupName = grp.name
        hdr.title:SetText(string.format("%s  %s |cffaaaaaa(%d)|r", isCollapsed and "|cffe6c052>|r" or "|cffe6c052v|r", grp.name, #grp.items))

        hdr:ClearAllPoints(); hdr:SetPoint("TOPLEFT", 0, -y)
        y = y + 27; hdr:Show()

        if not isCollapsed then
            for _, entry in ipairs(grp.items) do
                rIdx = rIdx + 1
                local row = rowPool[rIdx]
                if not row then
                    row = CreateFrame("Button", nil, scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                    row:SetSize(284, 42)
                    ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                    row:SetScript("OnClick", RowMainClick)
                    row:SetScript("OnEnter", RowMainEnter)
                    row:SetScript("OnLeave", RowMainLeave)
                    rowPool[rIdx] = row

                    row.iconHolder = ns.UI:CreateFramedIcon(row, 28)
                    row.iconHolder:SetPoint("LEFT", 6, 0)
                    row.count = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                    row.count:SetPoint("TOPRIGHT", -66, -7)
                    row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                    row.name:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 8, 1)
                    row.name:SetPoint("RIGHT", row.count, "LEFT", -6, 0)
                    row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)

                    row.bar = CreateFrame("StatusBar", nil, row)
                    row.bar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 42, 7)
                    row.bar:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -66, 7)
                    row.bar:SetHeight(6)
                    row.bar:SetStatusBarTexture(ns.UI:GetBarTexture())
                    local barBg = row.bar:CreateTexture(nil, "BACKGROUND"); barBg:SetAllPoints(); barBg:SetColorTexture(0.04, 0.04, 0.04, 0.9)

                    local function MakeTinyBtn(label, xOff, bg, bd, onClick)
                        local b = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
                        b:SetSize(18, 18); b:SetPoint("RIGHT", xOff, 0)
                        ns.UI:ApplyBackdrop(b, bg or ns.UI.COLORS.card, bd or ns.UI.COLORS.borderSoft, 6)
                        local t = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); t:SetPoint("CENTER"); t:SetText(label)
                        b:SetScript("OnClick", onClick)
                        return b
                    end
                    row.minus = MakeTinyBtn("-", -46, nil, nil, RowMinusClick)
                    row.plus  = MakeTinyBtn("+", -25, nil, nil, RowPlusClick)
                    row.del   = MakeTinyBtn("|cffff6666x|r", -4, { 0.25, 0.10, 0.10, 0.95 }, { 0.65, 0.25, 0.25, 0.9 }, RowDelClick)
                end

                local itemName, itemLink, quality, _, _, _, _, _, _, itemTex = SafeGetItemInfo(entry.itemID)
                if not itemName then ns:RequestItemData(entry.itemID) end

                local have = SafeGetItemCount(entry.itemID, includeBank)
                local target = math.max(1, tonumber(entry.target) or 1)
                local done = have >= target
                local isVendorItem = ns.VENDOR_BUY_PRICES and ns.VENDOR_BUY_PRICES[entry.itemID] ~= nil

                ns.UI:SetBackdropColors(row, ns.UI.COLORS.card, isVendorItem and { 0.22, 0.60, 0.78, 0.92 } or ns.UI.COLORS.borderSoft)
                row.iconHolder.tex:SetTexture(itemTex or SafeGetItemIcon(entry.itemID))
                local display = itemName or COMMON_ITEMS[entry.itemID] or ("Item #" .. entry.itemID)
                if quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality] then
                    local qc = ITEM_QUALITY_COLORS[quality]; row.name:SetTextColor(qc.r, qc.g, qc.b)
                else
                    row.name:SetTextColor(0.95, 0.95, 0.95)
                end
                row.name:SetText((isVendorItem and "|cff44ddff[Vendor]|r " or "") .. display)
                row.count:SetText(string.format("%s%d / %d|r", done and "|cff44dd66" or "|cffffffff", have, target))
                row.bar:SetMinMaxValues(0, target); row.bar:SetValue(math.min(have, target))
                row.bar:SetStatusBarColor(done and 0.25 or 0.85, done and 0.82 or 0.65, done and 0.35 or 0.20)

                row._entry = entry
                row._itemLink = itemLink
                row._displayName = display
                row._groupName = grp.name
                row.minus._entry = entry
                row.plus._entry = entry
                row.del._entry = entry

                row:ClearAllPoints(); row:SetPoint("TOPLEFT", 12, -y)
                y = y + 45; row:Show()
            end
            y = y + 4
        end
    end

    scrollChild:SetHeight(math.max(y, 1))
    if ItemTracker._emptyLabel then ItemTracker._emptyLabel:SetShown(#list == 0) end
end

local AddFromInput

local function HandleCursorDrop()
    if not GetCursorInfo then return end
    local kind, itemID = GetCursorInfo()
    if kind == "item" and itemID then
        ClearCursor()
        if AddFromInput then AddFromInput(itemID) end
    end
end

local function CreateTrackerFrame()
    if trackerFrame then return trackerFrame end

    local f = CreateFrame("Frame", "JimJimItemTrackerFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(348, 360); f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 18, -90)
    f:SetFrameStrata("MEDIUM"); f:SetToplevel(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetClampedToScreen(true); f:Hide()
    ns.UI:ApplyBackdrop(f, ns.UI.COLORS.bg, ns.UI.COLORS.border, 14)

    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        JimJimCharDB.trackerPos = { p, rp, x, y }
    end)
    f:SetScript("OnReceiveDrag", HandleCursorDrop)
    f:SetScript("OnMouseUp", function(_, btn) if btn == "LeftButton" then HandleCursorDrop() end end)

    if JimJimCharDB.trackerPos then
        local p = JimJimCharDB.trackerPos
        f:ClearAllPoints(); f:SetPoint(p[1] or "TOPLEFT", UIParent, p[2] or "TOPLEFT", p[3] or 18, p[4] or -90)
    end

    local hdrIcon = ns.UI:CreateFramedIcon(f, 20)
    hdrIcon:SetPoint("TOPLEFT", 12, -9)
    hdrIcon.tex:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("LEFT", hdrIcon, "RIGHT", 6, 0)
    title:SetText("|cffe6c052Shopping List|r")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton"); closeBtn:SetPoint("TOPRIGHT", -2, -2); closeBtn:SetScript("OnClick", function() f:Hide() end)

    local clearBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    clearBtn:SetSize(62, 18); clearBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    ns.UI:ApplyBackdrop(clearBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local clearTxt = clearBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); clearTxt:SetPoint("CENTER"); clearTxt:SetText("Clear All")
    clearBtn:SetScript("OnClick", function()
        if JimJimCharDB and JimJimCharDB.trackedItems then wipe(JimJimCharDB.trackedItems) end
        RefreshTracker()
    end)

    local clearDoneBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    clearDoneBtn:SetSize(68, 18); clearDoneBtn:SetPoint("RIGHT", clearBtn, "LEFT", -4, 0)
    ns.UI:ApplyBackdrop(clearDoneBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local cdTxt = clearDoneBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); cdTxt:SetPoint("CENTER"); cdTxt:SetText("Clear Done")
    clearDoneBtn:SetScript("OnClick", function()
        local list = JimJimCharDB and JimJimCharDB.trackedItems
        if not list then return end
        local incBank = JimJimCharDB.trackerIncludeBank ~= false
        for i = #list, 1, -1 do
            local e = list[i]
            if SafeGetItemCount(e.itemID, incBank) >= math.max(1, tonumber(e.target) or 1) then
                table.remove(list, i)
            end
        end
        RefreshTracker()
    end)

    addBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    addBox:SetSize(198, 20); addBox:SetPoint("TOPLEFT", 16, -38); addBox:SetAutoFocus(false)
    addBox:SetScript("OnEnterPressed", function() if AddFromInput then AddFromInput() end end)
    addBox:SetScript("OnEscapePressed", function(self) self:ClearFocus(); if suggestFrame then suggestFrame:Hide() end end)
    addBox:SetScript("OnEditFocusLost", function()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.12, function()
                if suggestFrame and addBox and not addBox:HasFocus() then suggestFrame:Hide() end
            end)
        end
    end)
    addBox:SetScript("OnReceiveDrag", HandleCursorDrop)

    local addPH = addBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); addPH:SetPoint("LEFT", 4, 0); addPH:SetText("Item name, ID, or drop item...")

    qtyBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    qtyBox:SetSize(42, 20); qtyBox:SetPoint("LEFT", addBox, "RIGHT", 8, 0); qtyBox:SetAutoFocus(false); qtyBox:SetNumeric(true); qtyBox:SetText("20")
    qtyBox:SetScript("OnEnterPressed", function() if AddFromInput then AddFromInput() end end)
    qtyBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local addBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    addBtn:SetSize(52, 22); addBtn:SetPoint("LEFT", qtyBox, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(addBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local addTxt = addBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); addTxt:SetPoint("CENTER"); addTxt:SetText("Add")
    addBtn:SetScript("OnClick", function() if AddFromInput then AddFromInput() end end)

    suggestFrame = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    suggestFrame:SetPoint("TOPLEFT", addBox, "BOTTOMLEFT", -4, -2); suggestFrame:SetWidth(210); suggestFrame:SetFrameStrata("DIALOG")
    ns.UI:ApplyBackdrop(suggestFrame, ns.UI.COLORS.bg, ns.UI.COLORS.border, 8); suggestFrame:Hide()

    for i = 1, 6 do
        local b = CreateFrame("Button", nil, suggestFrame); b:SetSize(200, 20); b:SetPoint("TOPLEFT", 5, -4 - (i - 1) * 22)
        b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints(); b.bg:SetColorTexture(0, 0, 0, 0)
        b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetSize(16, 16); b.icon:SetPoint("LEFT", 2, 0)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("LEFT", b.icon, "RIGHT", 6, 0); b.txt:SetWidth(170); b.txt:SetJustifyH("LEFT")
        b:SetScript("OnEnter", function(self) self.bg:SetColorTexture(unpack(ns.UI.COLORS.hover)) end)
        b:SetScript("OnLeave", function(self) self.bg:SetColorTexture(0, 0, 0, 0) end)
        b:SetScript("OnClick", function(self) if self._itemID then AddFromInput(self._itemID) end end)
        b:Hide(); suggestButtons[i] = b
    end

    addBox:SetScript("OnTextChanged", function(self)
        local rawText = self:GetText() or ""
        addPH:SetShown(rawText == "")
        local q = string.lower(strtrim(rawText))
        if q == "" or q:find("item:%d+") or tonumber(q) then suggestFrame:Hide(); return end
        local matches = {}
        for id, name in pairs(BuildSearchCandidates()) do
            if string.lower(name):find(q, 1, true) then table.insert(matches, { id = id, name = name }) end
        end
        table.sort(matches, function(a, b) return a.name < b.name end)
        if #matches == 0 then suggestFrame:Hide(); return end
        local shown = math.min(#matches, 6)
        for i = 1, 6 do
            local b = suggestButtons[i]
            if i <= shown then
                local m = matches[i]
                b._itemID = m.id
                b.icon:SetTexture(SafeGetItemIcon(m.id)); b.txt:SetText(m.name)
                b:Show()
            else
                b:Hide()
            end
        end
        suggestFrame:SetHeight(shown * 22 + 8); suggestFrame:Show()
    end)

    local scrollFrame = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 10, -68); scrollFrame:SetPoint("BOTTOMRIGHT", -32, 30)
    scrollFrame:EnableMouse(true)
    scrollFrame:SetScript("OnReceiveDrag", HandleCursorDrop)
    scrollFrame:SetScript("OnMouseUp", function(_, btn) if btn == "LeftButton" then HandleCursorDrop() end end)
    scrollChild = CreateFrame("Frame", nil, scrollFrame); scrollChild:SetSize(298, 1); scrollFrame:SetScrollChild(scrollChild)

    local emptyLbl = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    emptyLbl:SetPoint("CENTER", scrollFrame, "CENTER", 0, 10); emptyLbl:SetText("Your Shopping List is empty.\nClick 'Shopping List' on any guide step or add items above.")
    ItemTracker._emptyLabel = emptyLbl

    local bankCB = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    bankCB:SetSize(20, 20); bankCB:SetPoint("BOTTOMLEFT", 10, 6); bankCB:SetChecked(JimJimCharDB.trackerIncludeBank ~= false)
    local bankLbl = bankCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); bankLbl:SetPoint("LEFT", bankCB, "RIGHT", 4, 0); bankLbl:SetText("Include bank (bags + bank)")
    bankCB:SetScript("OnClick", function(self) JimJimCharDB.trackerIncludeBank = self:GetChecked() and true or false; RefreshTracker() end)

    f:SetScript("OnShow", function()
        cachedCandidates = nil
        RefreshTracker()
    end)
    f:SetScript("OnHide", function()
        if suggestFrame then suggestFrame:Hide() end
    end)
    trackerFrame = f
    if ns.RegisterFloatingWindow then
        ns:RegisterFloatingWindow(f, function(win)
            win:ClearAllPoints()
            win:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 18, -90)
        end)
    end
    return f
end

function ns:TrackItem(itemID, targetCount, sourceLabel, skipRefresh)
    if not ns:IsModuleEnabled("ItemTracker") then
        if not skipRefresh then ns:Print("Shopping List is disabled in Settings.") end
        return false
    end
    itemID = tonumber(itemID)
    if not itemID then return false end
    targetCount = math.max(1, tonumber(targetCount) or 20)
    local src = (sourceLabel and sourceLabel ~= "") and sourceLabel or "Custom Items"
    JimJimCharDB.trackedItems = JimJimCharDB.trackedItems or {}

    collapsedGroups[src] = false
    local updated = false
    for _, entry in ipairs(JimJimCharDB.trackedItems) do
        local eSrc = (entry.source and entry.source ~= "") and entry.source or "Custom Items"
        if entry.itemID == itemID and eSrc == src then
            entry.target = targetCount; updated = true; break
        end
    end
    if not updated then table.insert(JimJimCharDB.trackedItems, { itemID = itemID, target = targetCount, source = src }) end

    if not skipRefresh then
        local f = CreateTrackerFrame()
        f:Show(); f:Raise()
        if C_Timer and C_Timer.After then C_Timer.After(0, function() if f:IsShown() then f:Raise() end end) end
        RefreshTracker()
    end
    return true
end

-- Batch-add multiple { id / itemID, qty / target } entries with one UI refresh and one disabled check
function ns:TrackItemsBatch(items, sourceLabel)
    if not ns:IsModuleEnabled("ItemTracker") then
        ns:Print("Shopping List is disabled in Settings.")
        return false
    end
    if not items or #items == 0 then return false end
    local added = 0
    for _, m in ipairs(items) do
        local id = m.id or m.itemID
        local qty = m.qty or m.target or 1
        if id and qty > 0 then
            if ns:TrackItem(id, qty, sourceLabel, true) then
                added = added + 1
            end
        end
    end
    if added > 0 then
        local f = CreateTrackerFrame()
        f:Show(); f:Raise()
        if C_Timer and C_Timer.After then C_Timer.After(0, function() if f:IsShown() then f:Raise() end end) end
        RefreshTracker()
    end
    return added > 0
end

AddFromInput = function(explicitID)
    local target = tonumber(qtyBox and qtyBox:GetText()) or 20
    if explicitID then
        ns:TrackItem(explicitID, target, "Custom Items")
        if addBox then addBox:SetText("") end
        if suggestFrame then suggestFrame:Hide() end
        return
    end

    local raw = strtrim(addBox and addBox:GetText() or "")
    if raw == "" then return end

    local linkID = raw:match("item:(%d+)")
    if linkID then ns:TrackItem(tonumber(linkID), target, "Custom Items"); addBox:SetText(""); suggestFrame:Hide(); return end
    if tonumber(raw) then ns:TrackItem(tonumber(raw), target, "Custom Items"); addBox:SetText(""); suggestFrame:Hide(); return end

    local q = string.lower(raw)
    local bestID = nil
    for id, name in pairs(BuildSearchCandidates()) do
        local lname = string.lower(name)
        if lname == q then bestID = id; break
        elseif not bestID and lname:find(q, 1, true) then bestID = id end
    end
    if not bestID then
        local _, link = SafeGetItemInfo(raw)
        if link then bestID = tonumber(link:match("item:(%d+)")) end
    end

    if bestID then
        ns:TrackItem(bestID, target, "Custom Items"); addBox:SetText(""); suggestFrame:Hide()
    else
        ns:Print("Item not found in bags or cache. Try dragging the item onto the window, Shift-clicking it, or entering its Item ID.")
    end
end

local function HookInsertLink(link)
    if not ItemTracker._enabled then return end
    if addBox and addBox:HasFocus() and link and tostring(link):find("item:%d+") then
        addBox:SetText(link)
        AddFromInput()
    end
end
if ChatEdit_InsertLink then hooksecurefunc("ChatEdit_InsertLink", HookInsertLink)
elseif ChatFrameUtil and ChatFrameUtil.InsertLink then hooksecurefunc(ChatFrameUtil, "InsertLink", HookInsertLink) end

local bagListener = CreateFrame("Frame")
bagListener:SetScript("OnEvent", function(_, event, arg1)
    if not ItemTracker._enabled then return end
    if event == "BAG_UPDATE_DELAYED" or event == "PLAYERBANKSLOTS_CHANGED" or event == "BANKFRAME_OPENED" then
        cachedCandidates = nil
        if trackerFrame and trackerFrame:IsShown() then RefreshTracker() end
    elseif event == "ITEM_DATA_LOAD_RESULT" then
        if not (trackerFrame and trackerFrame:IsShown()) then return end
        local list = JimJimCharDB and JimJimCharDB.trackedItems
        if not list or not arg1 then return end
        for _, entry in ipairs(list) do
            if entry.itemID == arg1 then
                RefreshTracker()
                return
            end
        end
    end
end)

function ItemTracker:OnEnable()
    JimJimCharDB.trackedItems = JimJimCharDB.trackedItems or {}
    if JimJimCharDB.trackerIncludeBank == nil then JimJimCharDB.trackerIncludeBank = true end
    cachedCandidates = nil
    bagListener:RegisterEvent("BAG_UPDATE_DELAYED")
    bagListener:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
    bagListener:RegisterEvent("BANKFRAME_OPENED")
    bagListener:RegisterEvent("ITEM_DATA_LOAD_RESULT")
end

function ItemTracker:OnDisable()
    bagListener:UnregisterAllEvents()
    if suggestFrame then suggestFrame:Hide() end
    if trackerFrame then trackerFrame:Hide() end
end

function ns:ToggleItemTracker()
    if not ns:IsModuleEnabled("ItemTracker") then ns:Print("Shopping List is disabled in Settings."); return end
    local f = CreateTrackerFrame()
    if f:IsShown() then
        f:Hide()
    else
        f:Show(); f:Raise()
        if C_Timer and C_Timer.After then C_Timer.After(0, function() if f:IsShown() then f:Raise() end end) end
    end
end