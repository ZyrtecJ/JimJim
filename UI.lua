local _, ns = ...

local WINDOW_WIDTH = 860
local WINDOW_HEIGHT = 560
local SIDEBAR_WIDTH = 152

ns.UI = {}
ns.tabs = {}
ns.navButtons = {}

local COLORS = {
    bg = { 0.08, 0.07, 0.06, 0.96 },
    sidebar = { 0.06, 0.05, 0.04, 0.98 },
    card = { 0.12, 0.11, 0.09, 0.95 },
    border = { 0.45, 0.36, 0.18, 0.95 },
    borderSoft = { 0.28, 0.23, 0.14, 0.9 },
    gold = { 0.90, 0.75, 0.32, 1 },
    hover = { 0.22, 0.18, 0.11, 0.85 },
    active = { 0.28, 0.22, 0.12, 0.95 },
}
ns.UI.COLORS = COLORS

function ns.UI:ApplyBackdrop(frame, bgColor, borderColor, edgeSize)
    if not frame.SetBackdrop then return end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = edgeSize or 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    local bg = bgColor or COLORS.card
    local bd = borderColor or COLORS.borderSoft
    frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    frame:SetBackdropBorderColor(bd[1], bd[2], bd[3], bd[4] or 1)
end

local NAV_ITEMS = {
    { key = "Home",            label = "Home",            icon = "Interface\\Icons\\INV_Misc_Key_03" },
    { key = "Professions",     label = "Professions",     icon = "Interface\\Icons\\Trade_BlackSmithing" },
    { key = "Specializations", label = "Specializations", icon = "Interface\\Icons\\INV_Misc_Gear_01" },
    { key = "Codex",           label = "Codex",           icon = "Interface\\Icons\\INV_Misc_Book_09" },
    { key = "Camping",         label = "Camping",         icon = "Interface\\Icons\\Spell_Fire_Fire" },
    { key = "Alts",            label = "Alts",            icon = "Interface\\Icons\\Achievement_GuildPerk_EverybodysFriend" },
    { key = "Cooldowns",       label = "Cooldowns",       icon = "Interface\\Icons\\Spell_Nature_TimeStop" },
    { key = "Gold",            label = "Gold",            icon = "Interface\\Icons\\INV_Misc_Coin_01" },
    { key = "Suggestions",     label = "Suggestions",     icon = "Interface\\Icons\\INV_Misc_Note_01" },
    { key = "Settings",        label = "Settings",        icon = "Interface\\Icons\\Trade_Engineering" },
}

function ns:RegisterTab(key, builderFn, refreshFn)
    ns.tabs[key] = { builder = builderFn, refresh = refreshFn, built = false, frame = nil }
end

local function CreatePlaceholderTab(parent, title)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()

    local h = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    h:SetPoint("TOPLEFT", 16, -16)
    h:SetText(title)

    local sub = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    sub:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
    sub:SetText("Module not built yet. Ready to implement in Modules\\" .. title .. ".lua")
    sub:SetTextColor(0.65, 0.65, 0.65)
    return f
end

local function BuildSettingsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()

    local h = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    h:SetPoint("TOPLEFT", 16, -16)
    h:SetText("JimJim Settings")

    local sub = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -6)
    sub:SetText("Version " .. ns.version .. "  •  Slash commands: /jj or /jimjim")
    sub:SetTextColor(0.7, 0.7, 0.7)

    local card = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    card:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -16)
    card:SetPoint("BOTTOMRIGHT", -16, 16)
    ns.UI:ApplyBackdrop(card, COLORS.card, COLORS.borderSoft, 10)

    local listTitle = card:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    listTitle:SetPoint("TOPLEFT", 14, -14)
    listTitle:SetText("Loaded Modules")

    local checkboxes = {}
    local anchor = listTitle
    local yGap = -8

    for _, key in ipairs(ns.moduleOrder) do
        local mod = ns.modules[key]
        local cb = CreateFrame("CheckButton", nil, card, "UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, yGap)
        cb:SetSize(22, 22)

        local label = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        label:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        label:SetText(mod.name .. (mod.description ~= "" and ("  |cff888888- " .. mod.description .. "|r") or ""))

        cb:SetScript("OnClick", function(self)
            ns:SetModuleEnabled(key, self:GetChecked() and true or false)
        end)

        checkboxes[key] = cb
        anchor = cb
        yGap = -3
    end

    local mmCB = CreateFrame("CheckButton", nil, card, "UICheckButtonTemplate")
    mmCB:SetPoint("BOTTOMLEFT", 14, 44)
    mmCB:SetSize(22, 22)
    mmCB:SetChecked(JimJimDB.showMinimap ~= false)
    local mmLbl = mmCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    mmLbl:SetPoint("LEFT", mmCB, "RIGHT", 6, 0)
    mmLbl:SetText("Show Minimap button")
    mmCB:SetScript("OnClick", function(self)
        JimJimDB.showMinimap = self:GetChecked() and true or false
        if ns.minimapBtn then ns.minimapBtn:SetShown(JimJimDB.showMinimap) end
    end)

    local resetBtn = CreateFrame("Button", nil, card, BackdropTemplateMixin and "BackdropTemplate")
    resetBtn:SetSize(160, 24)
    resetBtn:SetPoint("BOTTOMLEFT", 14, 14)
    ns.UI:ApplyBackdrop(resetBtn, COLORS.card, COLORS.borderSoft, 8)
    local rt = resetBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    rt:SetPoint("CENTER")
    rt:SetText("Reset Window Positions")
    resetBtn:SetScript("OnClick", function()
        JimJimDB.windowPos = nil
        if JimJimDB.tradeBoard then JimJimDB.tradeBoard.pos = nil end
        if JimJimCharDB then JimJimCharDB.trackerPos = nil; JimJimCharDB.farmingPos = nil end
        if JimJimCharDB and JimJimCharDB.angler then JimJimCharDB.angler.widgetPos = nil end
        if ns.mainFrame then ns.mainFrame:ClearAllPoints(); ns.mainFrame:SetPoint("CENTER") end
        ns:Print("Window positions reset (reopen floating windows or /rl to apply).")
    end)

    f:SetScript("OnShow", function()
        for key, cb in pairs(checkboxes) do
            cb:SetChecked(ns:IsModuleEnabled(key))
        end
        mmCB:SetChecked(JimJimDB.showMinimap ~= false)
    end)

    return f
end

function ns:SelectTab(key)
    if not ns.mainFrame then return end
    ns.activeTab = key

    for k, btn in pairs(ns.navButtons) do
        if k == key then
            btn.bg:SetColorTexture(unpack(COLORS.active))
            btn.accent:Show()
            btn.text:SetTextColor(1, 0.85, 0.35)
        else
            btn.bg:SetColorTexture(0, 0, 0, 0)
            btn.accent:Hide()
            btn.text:SetTextColor(0.85, 0.82, 0.76)
        end
    end

    for _, tab in pairs(ns.tabs) do
        if tab.frame then tab.frame:Hide() end
    end

    local tab = ns.tabs[key]
    if not tab then
        tab = { builder = function(p) return CreatePlaceholderTab(p, key) end, built = false }
        ns.tabs[key] = tab
    end

    if not tab.built then
        tab.frame = tab.builder(ns.contentArea)
        tab.built = true
    end

    tab.frame:Show()
    if tab.refresh then
        pcall(tab.refresh, tab.frame)
    end
end

function ns:InitUI()
    if ns.mainFrame then return end

    ns:RegisterTab("Settings", BuildSettingsTab)

    local f = CreateFrame("Frame", "JimJimMainFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(WINDOW_WIDTH, WINDOW_HEIGHT)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetClampedToScreen(true)
    f:SetToplevel(true)
    f:Hide()
    ns.UI:ApplyBackdrop(f, COLORS.bg, COLORS.border, 14)

    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, x, y = self:GetPoint()
        if JimJimDB then
            JimJimDB.windowPos = { point, relPoint, x, y }
        end
    end)

    if JimJimDB and JimJimDB.windowPos then
        local p = JimJimDB.windowPos
        f:ClearAllPoints()
        f:SetPoint(p[1] or "CENTER", UIParent, p[2] or "CENTER", p[3] or 0, p[4] or 0)
    end

    tinsert(UISpecialFrames, "JimJimMainFrame")

    -- Top Header Bar
    local header = CreateFrame("Frame", nil, f)
    header:SetPoint("TOPLEFT", 4, -4)
    header:SetPoint("TOPRIGHT", -4, -4)
    header:SetHeight(30)

    local headerBg = header:CreateTexture(nil, "BACKGROUND")
    headerBg:SetAllPoints()
    headerBg:SetColorTexture(0.11, 0.09, 0.07, 0.95)

    local headerLine = header:CreateTexture(nil, "ARTWORK")
    headerLine:SetPoint("BOTTOMLEFT", 0, 0)
    headerLine:SetPoint("BOTTOMRIGHT", 0, 0)
    headerLine:SetHeight(1)
    headerLine:SetColorTexture(unpack(COLORS.border))

    local title = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("CENTER", 0, 0)
    title:SetText("|cffe6c052JimJim|r")

    local closeBtn = CreateFrame("Button", nil, header, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", 2, 2)
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    -- Left Sidebar
    local sidebar = CreateFrame("Frame", nil, f)
    sidebar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
    sidebar:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 4, 4)
    sidebar:SetWidth(SIDEBAR_WIDTH)

    local sbBg = sidebar:CreateTexture(nil, "BACKGROUND")
    sbBg:SetAllPoints()
    sbBg:SetColorTexture(unpack(COLORS.sidebar))

    local sbLine = sidebar:CreateTexture(nil, "ARTWORK")
    sbLine:SetPoint("TOPRIGHT", 0, 0)
    sbLine:SetPoint("BOTTOMRIGHT", 0, 0)
    sbLine:SetWidth(1)
    sbLine:SetColorTexture(unpack(COLORS.borderSoft))

    local prev = nil
    for _, item in ipairs(NAV_ITEMS) do
        local btn = CreateFrame("Button", nil, sidebar)
        btn:SetHeight(26)
        btn:SetPoint("LEFT", 6, 0)
        btn:SetPoint("RIGHT", -6, 0)
        if not prev then
            btn:SetPoint("TOP", sidebar, "TOP", 0, -10)
        else
            btn:SetPoint("TOP", prev, "BOTTOM", 0, -2)
        end

        btn.bg = btn:CreateTexture(nil, "BACKGROUND")
        btn.bg:SetAllPoints()
        btn.bg:SetColorTexture(0, 0, 0, 0)

        btn.accent = btn:CreateTexture(nil, "ARTWORK")
        btn.accent:SetPoint("TOPLEFT", 0, 0)
        btn.accent:SetPoint("BOTTOMLEFT", 0, 0)
        btn.accent:SetWidth(3)
        btn.accent:SetColorTexture(unpack(COLORS.gold))
        btn.accent:Hide()

        btn.icon = btn:CreateTexture(nil, "ARTWORK")
        btn.icon:SetSize(16, 16)
        btn.icon:SetPoint("LEFT", 8, 0)
        btn.icon:SetTexture(item.icon)
        btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        btn.text = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        btn.text:SetPoint("LEFT", btn.icon, "RIGHT", 8, 0)
        btn.text:SetText(item.label)

        btn:SetScript("OnEnter", function(self)
            if ns.activeTab ~= item.key then
                self.bg:SetColorTexture(unpack(COLORS.hover))
            end
        end)
        btn:SetScript("OnLeave", function(self)
            if ns.activeTab ~= item.key then
                self.bg:SetColorTexture(0, 0, 0, 0)
            end
        end)
        btn:SetScript("OnClick", function()
            ns:SelectTab(item.key)
        end)

        ns.navButtons[item.key] = btn
        prev = btn
    end

    local function CreateQuickButton(label, yOffset, bgTint, borderTint, onClick)
        local b = CreateFrame("Button", nil, sidebar, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(24)
        b:SetPoint("BOTTOMLEFT", 8, yOffset)
        b:SetPoint("BOTTOMRIGHT", -8, yOffset)
        ns.UI:ApplyBackdrop(b, bgTint, borderTint, 8)
        local t = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        t:SetPoint("CENTER")
        t:SetText(label)
        b:SetScript("OnClick", onClick)
        return b
    end

    CreateQuickButton("Item Tracker", 42, { 0.32, 0.14, 0.10, 0.95 }, { 0.70, 0.35, 0.20, 0.95 }, function()
        if ns.ToggleItemTracker then ns:ToggleItemTracker() else ns:Print("Item Tracker module coming next.") end
    end)

    CreateQuickButton("Trade Board", 72, { 0.12, 0.22, 0.14, 0.95 }, { 0.32, 0.62, 0.36, 0.95 }, function()
        if ns.ToggleTradeBoard then ns:ToggleTradeBoard() else ns:Print("Trade Board module coming next.") end
    end)

    local charFoot = sidebar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    charFoot:SetPoint("BOTTOMLEFT", 10, 10)
    charFoot:SetJustifyH("LEFT")
    local _, className = UnitClass("player")
    charFoot:SetText(UnitName("player") .. "\nLevel " .. UnitLevel("player") .. " " .. (className or ""))

    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 0, 0)
    content:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)

    -- Minimap Button
    if Minimap then
        if JimJimDB.showMinimap == nil then JimJimDB.showMinimap = true end
        local mm = CreateFrame("Button", "JimJimMinimapButton", Minimap, BackdropTemplateMixin and "BackdropTemplate")
        mm:SetSize(32, 32)
        mm:SetFrameStrata("HIGH")
        mm:SetFrameLevel(15)
        mm:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
        mm:RegisterForDrag("LeftButton")
        ns.UI:ApplyBackdrop(mm, { 0.08, 0.07, 0.06, 0.96 }, COLORS.gold, 8)

        local icon = mm:CreateTexture(nil, "ARTWORK")
        icon:SetSize(20, 20)
        icon:SetPoint("CENTER")
        icon:SetTexture("Interface\\Icons\\Trade_BlackSmithing")
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local function PlaceMinimapBtn()
            local radius = ((Minimap:GetWidth() or 198) / 2) + 6
            local angle = JimJimDB.minimapAngle or 3.7
            mm:ClearAllPoints()
            mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
        end
        PlaceMinimapBtn()

        mm:SetScript("OnDragStart", function(self)
            self:SetScript("OnUpdate", function()
                local mx, my = Minimap:GetCenter()
                local cx, cy = GetCursorPosition()
                local scale = Minimap:GetEffectiveScale() or 1
                JimJimDB.minimapAngle = math.atan2((cy / scale) - my, (cx / scale) - mx)
                PlaceMinimapBtn()
            end)
        end)
        mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

        mm:SetScript("OnClick", function(_, button)
            if button == "MiddleButton" or IsControlKeyDown() then
                if ns.ToggleFishingWidget then ns:ToggleFishingWidget() else ns:Print("Angler module is disabled.") end
            elseif IsShiftKeyDown() then
                if ns.ToggleItemTracker then ns:ToggleItemTracker() end
            elseif button == "RightButton" then
                if ns.ToggleTradeBoard then ns:ToggleTradeBoard() end
            else
                ns:ToggleMainWindow()
            end
        end)
        mm:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText("|cffe6c052JimJim|r v" .. ns.version)
            GameTooltip:AddLine("Left-Click: Toggle Main Window", 0.9, 0.9, 0.9)
            GameTooltip:AddLine("Right-Click: Toggle Trade Board", 0.9, 0.9, 0.9)
            GameTooltip:AddLine("Shift+Click: Toggle Item Tracker", 0.9, 0.9, 0.9)
            GameTooltip:AddLine("Ctrl+Click / Middle-Click: Toggle Fishing Bar", 0.4, 0.85, 1.0)
            GameTooltip:AddLine("Drag: Move icon around minimap", 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
        mm:SetShown(JimJimDB.showMinimap ~= false)
        ns.minimapBtn = mm
    end

    ns.mainFrame = f
    ns.contentArea = content
    ns:SelectTab("Home")
end

function ns:ShowMainWindow(tabKey)
    if not ns.mainFrame then ns:InitUI() end
    ns.mainFrame:Show()
    if tabKey then ns:SelectTab(tabKey) end
end

function ns:ToggleMainWindow()
    if not ns.mainFrame then ns:InitUI() end
    if ns.mainFrame:IsShown() then
        ns.mainFrame:Hide()
    else
        ns.mainFrame:Show()
        if ns.activeTab then ns:SelectTab(ns.activeTab) end
    end
end