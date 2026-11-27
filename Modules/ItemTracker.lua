local _, ns = ...

local ItemTracker = ns:RegisterModule("ItemTracker", {
    name = "Item Tracker",
    description = "Floating goal tracker for crafting and farming materials",
})

-- Starter dictionary so common mats resolve by name even if not in bags/cache yet
local COMMON_ITEMS = {
    [2589] = "Linen Cloth",       [2592] = "Wool Cloth",        [4306] = "Silk Cloth",
    [4338] = "Mageweave Cloth",   [14047] = "Runecloth",        [2770] = "Copper Ore",
    [2771] = "Tin Ore",           [2772] = "Iron Ore",          [3858] = "Mithril Ore",
    [10620] = "Thorium Ore",      [2840] = "Copper Bar",        [3576] = "Tin Bar",
    [2841] = "Bronze Bar",        [3575] = "Iron Bar",          [3859] = "Steel Bar",
    [3860] = "Mithril Bar",       [12359] = "Thorium Bar",      [12360] = "Arcanite Bar",
    [2835] = "Rough Stone",       [2836] = "Coarse Stone",      [2838] = "Heavy Stone",
    [7912] = "Solid Stone",       [12365] = "Dense Stone",      [2318] = "Light Leather",
    [2319] = "Medium Leather",    [4234] = "Heavy Leather",     [4304] = "Thick Leather",
    [8170] = "Rugged Leather",    [2447] = "Peacebloom",        [2449] = "Earthroot",
    [765]  = "Silverleaf",        [2450] = "Briarthorn",        [2452] = "Swiftthistle",
    [3820] = "Stranglekelp",      [3356] = "Kingsblood",        [8831] = "Purple Lotus",
    [13464] = "Golden Sansam",    [13463] = "Dreamfoil",        [13467] = "Icecap",
    [13468] = "Black Lotus",      [17056] = "Light Feather",    [7067] = "Elemental Earth",
    [7068] = "Elemental Fire",    [7077] = "Heart of Fire",    [7078] = "Essence of Fire",
    [7080] = "Essence of Water",  [7082] = "Essence of Air",    [10940] = "Strange Dust",
    [11083] = "Soul Dust",        [11137] = "Vision Dust",      [11176] = "Dream Dust",
    [16204] = "Illusion Dust",
}

local trackerFrame, addBox, qtyBox, suggestFrame, scrollChild
local rowPool, suggestButtons = {}, {}

local function SafeGetItemInfo(item)
    if C_Item and C_Item.GetItemInfo then
        return C_Item.GetItemInfo(item)
    end
    return nil
end

local function SafeGetItemCount(itemID, includeBank)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, includeBank) or 0
    end
    return 0
end

local function SafeGetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    end
    return 134400
end

local function BuildSearchCandidates()
    local map = {}
    for id, name in pairs(COMMON_ITEMS) do
        map[id] = name
    end
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local name = SafeGetItemInfo(info.itemID)
                if name then map[info.itemID] = name end
            end
        end
    end
    return map
end

local function RefreshTracker()
    if not trackerFrame or not trackerFrame:IsShown() then return end

    local list = JimJimCharDB.trackedItems or {}
    local includeBank = JimJimCharDB.trackerIncludeBank == true

    for _, r in ipairs(rowPool) do r:Hide() end

    local y = 0
    for i, entry in ipairs(list) do
        local row = rowPool[i]
        if not row then
            row = CreateFrame("Frame", nil, scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(284, 40)
            rowPool[i] = row

            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(24, 24)
            row.icon:SetPoint("LEFT", 8, 0)
            row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 2)
            row.name:SetWidth(145)
            row.name:SetJustifyH("LEFT")
            row.name:SetWordWrap(false)

            row.count = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.count:SetPoint("TOPRIGHT", -44, -6)

            row.bar = CreateFrame("StatusBar", nil, row)
            row.bar:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
            row.bar:SetPoint("BOTTOMRIGHT", -44, 7)
            row.bar:SetHeight(6)
            row.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")

            local barBg = row.bar:CreateTexture(nil, "BACKGROUND")
            barBg:SetAllPoints()
            barBg:SetColorTexture(0.05, 0.05, 0.05, 0.9)

            local function MakeTinyBtn(label, xOff)
                local b = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
                b:SetSize(16, 16)
                b:SetPoint("RIGHT", xOff, 0)
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
                local t = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                t:SetPoint("CENTER")
                t:SetText(label)
                return b
            end

            row.minus = MakeTinyBtn("-", -22)
            row.plus = MakeTinyBtn("+", -4)

            row.del = CreateFrame("Button", nil, row)
            row.del:SetSize(14, 14)
            row.del:SetPoint("TOPRIGHT", -2, -2)
            local dt = row.del:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            dt:SetPoint("CENTER")
            dt:SetText("x")
        end

        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)

        local itemName, itemLink, quality, _, _, _, _, _, _, itemTex = SafeGetItemInfo(entry.itemID)
        if not itemName and C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(entry.itemID)
        end

        local have = SafeGetItemCount(entry.itemID, includeBank)
        local target = math.max(1, tonumber(entry.target) or 1)
        local done = have >= target

        row.icon:SetTexture(itemTex or SafeGetItemIcon(entry.itemID))
        local display = itemName or COMMON_ITEMS[entry.itemID] or ("Item #" .. entry.itemID)
        if quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality] then
            local qc = ITEM_QUALITY_COLORS[quality]
            row.name:SetTextColor(qc.r, qc.g, qc.b)
        else
            row.name:SetTextColor(0.95, 0.95, 0.95)
        end
        row.name:SetText(display)

        row.count:SetText(string.format("%s%d / %d|r", done and "|cff44dd66" or "|cffffffff", have, target))
        row.bar:SetMinMaxValues(0, target)
        row.bar:SetValue(math.min(have, target))
        row.bar:SetStatusBarColor(done and 0.25 or 0.85, done and 0.82 or 0.65, done and 0.35 or 0.20)

        row.minus:SetScript("OnClick", function()
            local step = IsShiftKeyDown() and 5 or 1
            entry.target = math.max(1, entry.target - step)
            RefreshTracker()
        end)
        row.plus:SetScript("OnClick", function()
            local step = IsShiftKeyDown() and 5 or 1
            entry.target = entry.target + step
            RefreshTracker()
        end)
        row.del:SetScript("OnClick", function()
            table.remove(list, i)
            RefreshTracker()
        end)

        row:EnableMouse(true)
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if itemLink then
                GameTooltip:SetHyperlink(itemLink)
            else
                GameTooltip:SetItemByID(entry.itemID)
            end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + 44
        row:Show()
    end

    scrollChild:SetHeight(math.max(y, 1))
    if ItemTracker._emptyLabel then
        ItemTracker._emptyLabel:SetShown(#list == 0)
    end
end

function ns:TrackItem(itemID, targetCount)
    itemID = tonumber(itemID)
    if not itemID then return end
    targetCount = math.max(1, tonumber(targetCount) or 20)
    JimJimCharDB.trackedItems = JimJimCharDB.trackedItems or {}

    for _, entry in ipairs(JimJimCharDB.trackedItems) do
        if entry.itemID == itemID then
            entry.target = targetCount
            if trackerFrame then trackerFrame:Show() end
            RefreshTracker()
            return
        end
    end

    table.insert(JimJimCharDB.trackedItems, { itemID = itemID, target = targetCount })
    if trackerFrame then trackerFrame:Show() end
    RefreshTracker()
end

local function AddFromInput(explicitID)
    local target = tonumber(qtyBox and qtyBox:GetText()) or 20
    if explicitID then
        ns:TrackItem(explicitID, target)
        if addBox then addBox:SetText("") end
        if suggestFrame then suggestFrame:Hide() end
        return
    end

    local raw = strtrim(addBox and addBox:GetText() or "")
    if raw == "" then return end

    -- Item link pasted/shift-clicked
    local linkID = raw:match("item:(%d+)")
    if linkID then
        ns:TrackItem(tonumber(linkID), target)
        addBox:SetText("")
        suggestFrame:Hide()
        return
    end

    -- Numeric item ID
    if tonumber(raw) then
        ns:TrackItem(tonumber(raw), target)
        addBox:SetText("")
        suggestFrame:Hide()
        return
    end

    -- Exact or partial name match
    local q = string.lower(raw)
    local candidates = BuildSearchCandidates()
    local bestID = nil
    for id, name in pairs(candidates) do
        local lname = string.lower(name)
        if lname == q then
            bestID = id
            break
        elseif not bestID and lname:find(q, 1, true) then
            bestID = id
        end
    end

    if not bestID then
        local _, link = SafeGetItemInfo(raw)
        if link then
            bestID = tonumber(link:match("item:(%d+)"))
        end
    end

    if bestID then
        ns:TrackItem(bestID, target)
        addBox:SetText("")
        suggestFrame:Hide()
    else
        ns:Print("Item not found in bags or cache. Try dragging the item onto the window, Shift-clicking it, or entering its Item ID.")
    end
end

local function UpdateSuggestions()
    if not addBox or not suggestFrame then return end
    local q = string.lower(strtrim(addBox:GetText() or ""))
    if q == "" or q:find("item:%d+") or tonumber(q) then
        suggestFrame:Hide()
        return
    end

    local candidates = BuildSearchCandidates()
    local matches = {}
    for id, name in pairs(candidates) do
        if string.lower(name):find(q, 1, true) then
            table.insert(matches, { id = id, name = name })
        end
    end
    table.sort(matches, function(a, b) return a.name < b.name end)

    if #matches == 0 then
        suggestFrame:Hide()
        return
    end

    local shown = math.min(#matches, 6)
    for i = 1, 6 do
        local b = suggestButtons[i]
        if i <= shown then
            local m = matches[i]
            b.icon:SetTexture(SafeGetItemIcon(m.id))
            b.txt:SetText(m.name)
            b:SetScript("OnClick", function() AddFromInput(m.id) end)
            b:Show()
        else
            b:Hide()
        end
    end
    suggestFrame:SetHeight(shown * 22 + 8)
    suggestFrame:Show()
end

local function HandleCursorDrop()
    if not GetCursorInfo then return end
    local kind, itemID = GetCursorInfo()
    if kind == "item" and itemID then
        ClearCursor()
        AddFromInput(itemID)
    end
end

local function CreateTrackerFrame()
    if trackerFrame then return trackerFrame end

    local f = CreateFrame("Frame", "JimJimItemTrackerFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(310, 310)
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 18, -90)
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
        JimJimCharDB.trackerPos = { p, rp, x, y }
    end)
    f:SetScript("OnReceiveDrag", HandleCursorDrop)
    f:SetScript("OnMouseUp", function(_, btn)
        if btn == "LeftButton" then HandleCursorDrop() end
    end)

    if JimJimCharDB.trackerPos then
        local p = JimJimCharDB.trackerPos
        f:ClearAllPoints()
        f:SetPoint(p[1] or "CENTER", UIParent, p[2] or "CENTER", p[3] or 0, p[4] or 0)
    end

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("|cffe6c052Tracking|r")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    local clearBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    clearBtn:SetSize(48, 18)
    clearBtn:SetPoint("RIGHT", closeBtn, "LEFT", -2, 0)
    ns.UI:ApplyBackdrop(clearBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local clearTxt = clearBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    clearTxt:SetPoint("CENTER")
    clearTxt:SetText("Clear")
    clearBtn:SetScript("OnClick", function()
        wipe(JimJimCharDB.trackedItems)
        RefreshTracker()
    end)

    -- Add Item row
    addBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    addBox:SetSize(185, 20)
    addBox:SetPoint("TOPLEFT", 16, -38)
    addBox:SetAutoFocus(false)
    addBox:SetScript("OnTextChanged", UpdateSuggestions)
    addBox:SetScript("OnEnterPressed", function() AddFromInput() end)
    addBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        if suggestFrame then suggestFrame:Hide() end
    end)
    addBox:SetScript("OnReceiveDrag", HandleCursorDrop)

    local addPH = addBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    addPH:SetPoint("LEFT", 4, 0)
    addPH:SetText("Item name, ID, or drop item...")
    addBox:HookScript("OnTextChanged", function(self)
        addPH:SetShown((self:GetText() or "") == "")
    end)

    qtyBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    qtyBox:SetSize(42, 20)
    qtyBox:SetPoint("LEFT", addBox, "RIGHT", 8, 0)
    qtyBox:SetAutoFocus(false)
    qtyBox:SetNumeric(true)
    qtyBox:SetText("20")
    qtyBox:SetScript("OnEnterPressed", function() AddFromInput() end)

    local addBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    addBtn:SetSize(48, 22)
    addBtn:SetPoint("LEFT", qtyBox, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(addBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local addTxt = addBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    addTxt:SetPoint("CENTER")
    addTxt:SetText("Add")
    addBtn:SetScript("OnClick", function() AddFromInput() end)

    -- Autocomplete dropdown
    suggestFrame = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    suggestFrame:SetPoint("TOPLEFT", addBox, "BOTTOMLEFT", -4, -2)
    suggestFrame:SetWidth(205)
    suggestFrame:SetFrameStrata("DIALOG")
    ns.UI:ApplyBackdrop(suggestFrame, ns.UI.COLORS.bg, ns.UI.COLORS.border, 8)
    suggestFrame:Hide()

    for i = 1, 6 do
        local b = CreateFrame("Button", nil, suggestFrame)
        b:SetSize(195, 20)
        b:SetPoint("TOPLEFT", 5, -4 - (i - 1) * 22)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints()
        b.bg:SetColorTexture(0, 0, 0, 0)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(16, 16)
        b.icon:SetPoint("LEFT", 2, 0)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        b.txt:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
        b.txt:SetWidth(165)
        b.txt:SetJustifyH("LEFT")
        b:SetScript("OnEnter", function(self) self.bg:SetColorTexture(unpack(ns.UI.COLORS.hover)) end)
        b:SetScript("OnLeave", function(self) self.bg:SetColorTexture(0, 0, 0, 0) end)
        b:Hide()
        suggestButtons[i] = b
    end

    -- Scroll list
    local scrollFrame = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 10, -68)
    scrollFrame:SetPoint("BOTTOMRIGHT", -28, 30)

    scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetSize(284, 1)
    scrollFrame:SetScrollChild(scrollChild)

    local emptyLbl = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    emptyLbl:SetPoint("CENTER", scrollFrame, "CENTER", 0, 10)
    emptyLbl:SetText("No items tracked yet.\nType an item above or drag one here.")
    ItemTracker._emptyLabel = emptyLbl

    -- Footer: Include Bank checkbox
    local bankCB = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    bankCB:SetSize(20, 20)
    bankCB:SetPoint("BOTTOMLEFT", 10, 6)
    bankCB:SetChecked(JimJimCharDB.trackerIncludeBank == true)
    local bankLbl = bankCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    bankLbl:SetPoint("LEFT", bankCB, "RIGHT", 4, 0)
    bankLbl:SetText("Include bank")
    bankCB:SetScript("OnClick", function(self)
        JimJimCharDB.trackerIncludeBank = self:GetChecked() and true or false
        RefreshTracker()
    end)

    f:SetScript("OnShow", RefreshTracker)
    trackerFrame = f
    return f
end

-- Allow Shift-clicking items directly into the add box when focused
if ChatEdit_InsertLink then
    hooksecurefunc("ChatEdit_InsertLink", function(link)
        if addBox and addBox:HasFocus() and link then
            addBox:SetText(link)
            AddFromInput()
        end
    end)
end

local bagListener = CreateFrame("Frame")
bagListener:SetScript("OnEvent", function()
    if ItemTracker._enabled and trackerFrame and trackerFrame:IsShown() then
        RefreshTracker()
    end
end)

function ItemTracker:OnEnable()
    JimJimCharDB.trackedItems = JimJimCharDB.trackedItems or {}
    bagListener:RegisterEvent("BAG_UPDATE_DELAYED")
    bagListener:RegisterEvent("ITEM_DATA_LOAD_RESULT")
end

function ItemTracker:OnDisable()
    bagListener:UnregisterAllEvents()
    if trackerFrame then trackerFrame:Hide() end
end

function ns:ToggleItemTracker()
    if not ns:IsModuleEnabled("ItemTracker") then
        ns:Print("Item Tracker is disabled in Settings.")
        return
    end
    local f = CreateTrackerFrame()
    if f:IsShown() then
        f:Hide()
    else
        f:Show()
        f:Raise()
    end
end