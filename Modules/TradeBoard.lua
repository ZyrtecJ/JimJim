local _, ns = ...

local TradeBoard = ns:RegisterModule("TradeBoard", {
    name = "Message Board",
    description = "Chat scanner with WTS, WTB, LFG, profession filters, item icons, and keyword alerts",
})

local MAX_AGE_SECONDS = 3600
local MAX_MESSAGES = 150

local TAG_ICONS = {
    ["WTS"]   = "Interface\\Icons\\INV_Misc_Coin_01",
    ["WTB"]   = "Interface\\Icons\\INV_Misc_Bag_10",
    ["LFG"]   = "Interface\\Icons\\INV_BannerPVP_02",
    ["TRADE"] = "Interface\\Icons\\INV_Letter_15",
}

local PROF_KEYWORDS = {
    ["mining"] = { "mining", "miner", "smelt", "ore", "bar", "copper", "tin", "bronze", "iron", "steel", "silver", "gold", "mithril", "thorium", "truesilver", "stone", "arcanite" },
    ["engineering"] = { "engineer", "engineering", "eng", "scope", "bomb", "dynamite", "dummy", "jumper", "gyromatic", "arclight", "blunderbuss", "rifle", "bullet", "shells", "goggles" },
    ["blacksmithing"] = { "blacksmith", "bs", "smith", "sharpening", "weightstone", "spurs", "spike", "buckle", "lionheart", "titanic", "arcanite", "helm", "breastplate" },
    ["enchanting"] = { "enchant", "enchanting", "ench", "crusader", "fiery", "agility", "intellect", "spirit", "stamina", "stats", "wand", "oil", "dust", "essence", "shard", "disenchant" },
    ["alchemy"] = { "alchemy", "alch", "transmute", "xmute", "arcanite", "flask", "elixir", "potion", "titans", "mongoose", "supreme power" },
    ["tailoring"] = { "tailor", "tailoring", "bag", "cloth", "mooncloth", "runecloth", "mageweave", "silk", "wool", "linen", "robe", "bloodvine" },
    ["leatherworking"] = { "leatherwork", "lw", "leather", "hide", "armor kit", "salt shaker", "devilsaur", "corehound", "quiver", "ammo pouch" },
    ["herbalism"] = { "herb", "herbalism", "lotus", "bloom", "moss", "fadeleaf", "plaguebloom", "dreamfoil", "gromsblood", "silversage", "sansam", "swiftthistle" },
    ["skinning"] = { "skin", "skinning", "leather", "hide", "scale", "sinew" },
    ["cooking"] = { "cook", "cooking", "food", "steak", "chops", "stew", "soup", "fish", "squid", "nightfin", "thistle tea", "dumpling" },
    ["first aid"] = { "first aid", "bandage", "anti-venom" },
    ["fishing"] = { "fish", "fishing", "lure", "bauble", "eel", "squid", "snapper", "deviate", "salmon" },
}

local LFG_ROLES = { "tank", "tanks", "healer", "healers", "heal", "heals", "dps", "rdps", "mdps" }
local LFG_CLASSES = { "priest", "mage", "warlock", "lock", "rogue", "warrior", "warr", "paladin", "pally", "shaman", "sham", "druid", "hunter" }
local LFG_ACTIVITIES = {
    "dungeon", "dungeons", "quest", "quests", "elite", "elites", "group", "raid", "boss",
    "rfc", "wc", "vc", "dm", "deadmines", "sfk", "bfd", "stock", "stocks", "stockade",
    "gnomer", "gnomeregan", "rfk", "rfd", "sm", "armory", "cath", "cathedral", "lib", "library",
    "gy", "graveyard", "ulda", "uldaman", "zf", "zul'farrak", "mara", "maraudon", "sunken",
    "brd", "lbrs", "ubrs", "strat", "stratholme", "scholo", "scholomance", "zg", "mc", "ony", "bwl",
}
local SERVICE_WORDS = { "port", "portal", "water", "food", "lockbox", "picklock", "unlock" }

local messages = {}
local activeFilter = "ALL"
local searchQuery = ""
local lastPopupTime = 0
local cachedProfKeywords = nil
local refreshPending = false
local boardFrame, scrollChild, scrollFrame, countLabel, emptyLabel, rowPool = nil, nil, nil, nil, nil, {}

local ALERT_BG     = { 0.24, 0.19, 0.06, 0.96 }
local ALERT_BORDER = { 0.95, 0.78, 0.22, 1.0 }

local function GetDB()
    JimJimDB = JimJimDB or {}
    JimJimDB.tradeBoard = JimJimDB.tradeBoard or { onlyProf = false, keywords = "", sound = true }
    return JimJimDB.tradeBoard
end

local function StripColorCodes(text)
    local clean = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    clean = clean:gsub("|H[^|]*|h%[([^%]]+)%]|h", "%1")
    return clean
end

local function HasAnyWord(lowerText, words)
    for _, w in ipairs(words) do
        if lowerText:find("%f[%a]" .. w .. "%f[%A]") then
            return true
        end
    end
    return false
end

local function DetectTag(lowerText)
    if lowerText:find("%f[%a]lfg%f[%A]")
    or lowerText:find("%f[%a]lfm%f[%A]")
    or lowerText:find("%f[%a]lf%d+m%f[%A]")
    or lowerText:find("looking for group")
    or lowerText:find("looking for more") then
        return "LFG"
    end

    local isLooking = lowerText:find("%f[%a]lf%f[%A]")
                   or lowerText:find("looking for")
                   or lowerText:find("%f[%a]need%f[%A]")

    if isLooking then
        if HasAnyWord(lowerText, LFG_ROLES) or HasAnyWord(lowerText, LFG_ACTIVITIES) then
            return "LFG"
        end
        if HasAnyWord(lowerText, LFG_CLASSES) and not HasAnyWord(lowerText, SERVICE_WORDS) then
            return "LFG"
        end
    end

    if lowerText:find("%f[%a]wtb%f[%A]") or lowerText:find("%f[%a]buying%f[%A]") or isLooking then
        return "WTB"
    elseif lowerText:find("%f[%a]wts%f[%A]") or lowerText:find("%f[%a]selling%f[%A]") or lowerText:find("%f[%a]lfw%f[%A]") then
        return "WTS"
    end
    return "TRADE"
end

local function FormatAgo(ts)
    local diff = math.max(0, time() - ts)
    if diff < 60 then
        return diff <= 5 and "Just now" or (diff .. "s ago")
    elseif diff < 3600 then
        return math.floor(diff / 60) .. "m ago"
    end
    return math.floor(diff / 3600) .. "h ago"
end

local function WhisperPlayer(name)
    if not name or name == "" then return end
    if ChatFrameUtil and ChatFrameUtil.SendTell then
        ChatFrameUtil.SendTell(name)
    elseif ChatFrame_SendTell then
        ChatFrame_SendTell(name)
    end
end

local function GetMyProfessionKeywords()
    if cachedProfKeywords then return cachedProfKeywords end
    local kw = {}
    local seen = {}
    local profs = ns:GetMyProfessions()
    for name in pairs(profs) do
        local lname = string.lower(name)
        if not seen[lname] then
            seen[lname] = true
            table.insert(kw, lname)
        end
        if PROF_KEYWORDS[lname] then
            for _, word in ipairs(PROF_KEYWORDS[lname]) do
                if not seen[word] then
                    seen[word] = true
                    table.insert(kw, word)
                end
            end
        end
    end
    cachedProfKeywords = kw
    return kw
end

local function MatchesKeywords(lowerClean, keywordsStr)
    if not keywordsStr or keywordsStr == "" then return false, nil end
    for raw in string.gmatch(keywordsStr, "[^,]+") do
        local kw = string.lower(strtrim(raw))
        if kw ~= "" and lowerClean:find(kw, 1, true) then
            return true, kw
        end
    end
    return false, nil
end

local function MatchesMyProfessions(lowerClean, profWords)
    profWords = profWords or GetMyProfessionKeywords()
    for _, word in ipairs(profWords) do
        -- Word-boundary match prevents "ore" matching "more", "bar" matching "barrens", "tin" matching "waiting", etc.
        if lowerClean:find("%f[%a]" .. word .. "%f[%A]") then
            return true
        end
    end
    return false
end

local CreateTradeBoardFrame

local function ShowToastAlert(sender, matchedKw, previewText)
    if not TradeBoard._toast then
        local t = CreateFrame("Button", "JimJimTradeAlertToast", UIParent, BackdropTemplateMixin and "BackdropTemplate")
        t:SetSize(350, 58)
        t:SetPoint("TOP", UIParent, "TOP", 0, -110)
        t:SetFrameStrata("FULLSCREEN_DIALOG")
        ns.UI:ApplyBackdrop(t, { 0.14, 0.11, 0.05, 0.96 }, { 0.95, 0.78, 0.25, 1 }, 14)
        t:Hide()

        t.title = t:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        t.title:SetPoint("TOPLEFT", 12, -8)

        t.body = t:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        t.body:SetPoint("TOPLEFT", t.title, "BOTTOMLEFT", 0, -4)
        t.body:SetPoint("RIGHT", -12, 0)
        t.body:SetJustifyH("LEFT")
        t.body:SetWordWrap(false)

        t:SetScript("OnClick", function(self)
            self:SetScript("OnUpdate", nil)
            self:Hide()
            if TradeBoard._enabled and CreateTradeBoardFrame then
                local f = CreateTradeBoardFrame()
                f:Show(); f:Raise()
            end
            if self._sender then WhisperPlayer(self._sender) end
        end)
        TradeBoard._toast = t
    end

    local t = TradeBoard._toast
    t._sender = sender
    t._hideAt = GetTime() + 5
    t.title:SetText(string.format("|cffffd700Message Board Alert (%s)|r  |cffaaaaaa- %s (click to whisper)|r", matchedKw, sender))
    t.body:SetText(previewText)
    t:Show()
    t:SetScript("OnUpdate", function(self)
        if GetTime() >= (self._hideAt or 0) then
            self:SetScript("OnUpdate", nil)
            self:Hide()
        end
    end)
end

local function PruneOldMessages()
    local cutoff = time() - MAX_AGE_SECONDS
    for i = #messages, 1, -1 do
        if messages[i].timestamp < cutoff then
            table.remove(messages, i)
        end
    end
    while #messages > MAX_MESSAGES do
        table.remove(messages)
    end
end

local function RowOnClick(self)
    if self._entry then WhisperPlayer(self._entry.sender) end
end

local function RowOnEnter(self)
    local entry = self._entry
    if not entry then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if entry.firstLink then
        local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, entry.firstLink)
        if ok then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(entry.sender .. (entry.channelShort and (" [" .. entry.channelShort .. "]") or ""), 1, 0.85, 0.35)
            GameTooltip:AddLine(entry.cleanText, 0.9, 0.9, 0.9, true)
            GameTooltip:AddLine(" ")
        else
            GameTooltip:SetText(entry.sender, 1, 0.85, 0.35)
            GameTooltip:AddLine(entry.cleanText, 1, 1, 1, true)
            GameTooltip:AddLine(" ")
        end
    else
        GameTooltip:SetText(entry.sender .. (entry.channelShort and (" [" .. entry.channelShort .. "]") or ""), 1, 0.85, 0.35)
        GameTooltip:AddLine(entry.cleanText, 1, 1, 1, true)
        GameTooltip:AddLine(" ")
    end
    GameTooltip:AddLine("Click to whisper " .. entry.sender, 0.4, 0.9, 0.4)
    GameTooltip:Show()
end

local function RowOnLeave()
    GameTooltip:Hide()
end

local function RefreshBoard()
    if not boardFrame or not boardFrame:IsShown() then return end
    PruneOldMessages()

    local db = GetDB()
    local onlyProf = db.onlyProf == true
    local profWords = onlyProf and GetMyProfessionKeywords() or nil
    local alertStr = db.keywords or ""
    local q = string.lower(strtrim(searchQuery or ""))

    local filtered = {}
    for _, entry in ipairs(messages) do
        local pass = true
        if activeFilter == "WTS" and entry.tag ~= "WTS" then pass = false end
        if activeFilter == "WTB" and entry.tag ~= "WTB" then pass = false end
        if activeFilter == "LFG" and entry.tag ~= "LFG" then pass = false end
        if pass and onlyProf and not MatchesMyProfessions(entry.lowerClean, profWords) then pass = false end
        if pass and q ~= "" then
            if not entry.lowerClean:find(q, 1, true) and not string.lower(entry.sender):find(q, 1, true) then
                pass = false
            end
        end
        if pass then
            entry._alertMatch = MatchesKeywords(entry.lowerClean, alertStr)
            table.insert(filtered, entry)
        end
    end

    for _, row in ipairs(rowPool) do row:Hide() end

    local y = 0
    for i, entry in ipairs(filtered) do
        local row = rowPool[i]
        if not row then
            row = CreateFrame("Button", nil, scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetWidth(370)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            row:SetScript("OnClick", RowOnClick)
            row:SetScript("OnEnter", RowOnEnter)
            row:SetScript("OnLeave", RowOnLeave)
            rowPool[i] = row

            row.iconHolder = ns.UI:CreateFramedIcon(row, 28)
            row.iconHolder:SetPoint("TOPLEFT", 8, -8)

            row.badge = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.badge:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 8, 0)

            row.ago = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.ago:SetPoint("TOPRIGHT", -8, -8)

            row.sender = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.sender:SetPoint("LEFT", row.badge, "RIGHT", 6, 0)
            row.sender:SetPoint("RIGHT", row.ago, "LEFT", -6, 0)
            row.sender:SetJustifyH("LEFT")
            row.sender:SetWordWrap(false)

            row.msg = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.msg:SetPoint("TOPLEFT", row.badge, "BOTTOMLEFT", 0, -4)
            row.msg:SetWidth(316)
            row.msg:SetJustifyH("LEFT")
            row.msg:SetWordWrap(true)
        end

        row._entry = entry
        if entry._alertMatch then
            ns.UI:SetBackdropColors(row, ALERT_BG, ALERT_BORDER)
        else
            ns.UI:SetBackdropColors(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
        end

        row.iconHolder.tex:SetTexture(entry.linkIcon or TAG_ICONS[entry.tag] or TAG_ICONS.TRADE)

        local badgeColor
        if entry.tag == "WTS" then
            badgeColor = "|cff44dd66[WTS]|r"
        elseif entry.tag == "WTB" then
            badgeColor = "|cffff9933[WTB]|r"
        elseif entry.tag == "LFG" then
            badgeColor = "|cffc586ff[LFG]|r"
        else
            badgeColor = "|cff66aaff[CHAT]|r"
        end
        row.badge:SetText(badgeColor)
        local chTag = entry.channelShort and (" |cff888888(" .. entry.channelShort .. ")|r") or ""
        row.sender:SetText(entry.sender .. chTag)
        row.ago:SetText(FormatAgo(entry.timestamp))
        row.msg:SetText(entry.text)

        local textHeight = row.msg:GetStringHeight() or 14
        local rowH = math.max(44, 26 + textHeight + 10)
        row:SetHeight(rowH)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + rowH + 4
        row:Show()
    end

    scrollChild:SetHeight(math.max(y, 1))
    if countLabel then
        countLabel:SetText(string.format("%d shown (%d logged in the last hour)", #filtered, #messages))
    end
    if emptyLabel then
        emptyLabel:SetShown(#filtered == 0)
    end
end

local function ScheduleRefreshBoard()
    if refreshPending then return end
    refreshPending = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.25, function()
            refreshPending = false
            RefreshBoard()
        end)
    else
        refreshPending = false
        RefreshBoard()
    end
end

CreateTradeBoardFrame = function()
    if boardFrame then return boardFrame end

    local db = GetDB()
    local f = CreateFrame("Frame", "JimJimTradeBoardFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(420, 450)
    f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -18, -50)
    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetClampedToScreen(true)
    f:Hide()
    ns.UI:ApplyBackdrop(f, ns.UI.COLORS.bg, ns.UI.COLORS.border, 14)

    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        db.pos = { p, rp, x, y }
    end)
    if db.pos then
        f:ClearAllPoints()
        f:SetPoint(db.pos[1] or "TOPRIGHT", UIParent, db.pos[2] or "TOPRIGHT", db.pos[3] or -18, db.pos[4] or -50)
    end

    local hdrIcon = ns.UI:CreateFramedIcon(f, 20)
    hdrIcon:SetPoint("TOPLEFT", 12, -9)
    hdrIcon.tex:SetTexture("Interface\\Icons\\INV_Letter_15")

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("LEFT", hdrIcon, "RIGHT", 6, 0)
    title:SetText("|cffe6c052Message Board|r")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    local filterBtns = {}
    local function UpdateFilterButtons()
        for k, btn in pairs(filterBtns) do
            if k == activeFilter then
                ns.UI:SetBackdropColors(btn, ns.UI.COLORS.active, ns.UI.COLORS.gold)
                btn.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:SetBackdropColors(btn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                btn.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
    end

    local prevBtn = nil
    for _, tabKey in ipairs({ "ALL", "WTS", "WTB", "LFG" }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(42, 22)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        if not prevBtn then
            b:SetPoint("TOPLEFT", 12, -36)
        else
            b:SetPoint("LEFT", prevBtn, "RIGHT", 4, 0)
        end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        b.txt:SetPoint("CENTER")
        b.txt:SetText(tabKey == "ALL" and "All" or tabKey)
        b:SetScript("OnClick", function()
            activeFilter = tabKey
            UpdateFilterButtons()
            RefreshBoard()
        end)
        filterBtns[tabKey] = b
        prevBtn = b
    end
    UpdateFilterButtons()

    local profCB = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    profCB:SetSize(22, 22)
    profCB:SetPoint("LEFT", prevBtn, "RIGHT", 10, 0)
    profCB:SetChecked(db.onlyProf == true)
    local profLbl = profCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    profLbl:SetPoint("LEFT", profCB, "RIGHT", 2, 0)
    profLbl:SetText("Only for my professions")
    profCB:SetScript("OnClick", function(self)
        db.onlyProf = self:GetChecked() and true or false
        RefreshBoard()
    end)

    local searchBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    searchBox:SetSize(240, 20)
    searchBox:SetPoint("TOPLEFT", 16, -66)
    searchBox:SetAutoFocus(false)
    searchBox:SetScript("OnTextChanged", function(self)
        searchQuery = self:GetText() or ""
        RefreshBoard()
    end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local searchPH = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    searchPH:SetPoint("LEFT", 4, 0)
    searchPH:SetText("Search messages or players...")
    searchBox:HookScript("OnTextChanged", function(self)
        searchPH:SetShown((self:GetText() or "") == "")
    end)

    local soundCB = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    soundCB:SetSize(22, 22)
    soundCB:SetPoint("LEFT", searchBox, "RIGHT", 12, 0)
    soundCB:SetChecked(db.sound ~= false)
    local soundLbl = soundCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    soundLbl:SetPoint("LEFT", soundCB, "RIGHT", 2, 0)
    soundLbl:SetText("Alert sound")
    soundCB:SetScript("OnClick", function(self)
        db.sound = self:GetChecked() and true or false
    end)

    local kwLabel = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kwLabel:SetPoint("TOPLEFT", 14, -94)
    kwLabel:SetText("Alert keywords (comma-separated):")

    local kwBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    kwBox:SetSize(188, 20)
    kwBox:SetPoint("LEFT", kwLabel, "RIGHT", 8, 0)
    kwBox:SetAutoFocus(false)
    kwBox:SetText(db.keywords or "")
    kwBox:SetScript("OnTextChanged", function(self)
        db.keywords = self:GetText() or ""
        RefreshBoard()
    end)
    kwBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    kwBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    scrollFrame = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 12, -120)
    scrollFrame:SetPoint("BOTTOMRIGHT", -30, 34)

    scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetSize(370, 1)
    scrollFrame:SetScrollChild(scrollChild)

    emptyLabel = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    emptyLabel:SetPoint("CENTER", scrollFrame, "CENTER", 0, 10)
    emptyLabel:SetText("Listening to Trade, General, LFG & World channels...\nMessages will appear here automatically.")

    countLabel = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    countLabel:SetPoint("BOTTOMLEFT", 12, 12)

    local clearBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    clearBtn:SetSize(56, 20)
    clearBtn:SetPoint("BOTTOMRIGHT", -12, 8)
    ns.UI:ApplyBackdrop(clearBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local clearTxt = clearBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    clearTxt:SetPoint("CENTER")
    clearTxt:SetText("Clear")
    clearBtn:SetScript("OnClick", function()
        wipe(messages)
        RefreshBoard()
    end)

    f:SetScript("OnShow", function(self)
        self._elapsed = 0
        RefreshBoard()
    end)
    f:SetScript("OnUpdate", function(self, elapsed)
        self._elapsed = (self._elapsed or 0) + elapsed
        if self._elapsed >= 15 then
            self._elapsed = 0
            RefreshBoard()
        end
    end)

    boardFrame = f
    if ns.RegisterFloatingWindow then
        ns:RegisterFloatingWindow(f, function(win)
            win:ClearAllPoints()
            win:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -18, -50)
        end)
    end
    return f
end

local listener = CreateFrame("Frame")
listener:SetScript("OnEvent", function(_, event, text, playerName, _, channelName, _, _, _, _, channelBaseName)
    if event == "SKILL_LINES_CHANGED" then
        cachedProfKeywords = nil
        return
    end
    if event ~= "CHAT_MSG_CHANNEL" then return end
    if issecretvalue and (issecretvalue(text) or issecretvalue(playerName) or issecretvalue(channelName) or issecretvalue(channelBaseName)) then return end
    if not TradeBoard._enabled then return end

    local ch = string.lower(tostring(channelBaseName or channelName or ""))
    local chShort = nil
    if ch:find("trade", 1, true) then chShort = "Trade"
    elseif ch:find("lookingforgroup", 1, true) or ch:find("lfg", 1, true) then chShort = "LFG"
    elseif ch:find("world", 1, true) then chShort = "World"
    elseif ch:find("services", 1, true) then chShort = "Services"
    elseif ch:find("general", 1, true) then chShort = "General"
    end
    if not chShort then return end

    local sender = Ambiguate and Ambiguate(playerName or "", "short") or (playerName or "Unknown")
    local cleanText = StripColorCodes(text or "")
    local lowerClean = string.lower(cleanText)
    local firstLink = (text or ""):match("(|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r)")
                   or (text or ""):match("(|Hitem:[^|]+|h%[[^%]]+%]|h)")
                   or (text or ""):match("(|c%x+|Henchant:[^|]+|h%[[^%]]+%]|h|r)")
                   or (text or ""):match("(|c%x+|Hspell:[^|]+|h%[[^%]]+%]|h|r)")

    local linkIcon = nil
    if firstLink then
        local linkID = tonumber(firstLink:match("item:(%d+)"))
        if linkID then linkIcon = ns:SafeGetItemIcon(linkID) end
    end

    for i = #messages, 1, -1 do
        if messages[i].sender == sender and messages[i].cleanText == cleanText then
            table.remove(messages, i)
            break
        end
    end

    local entry = {
        sender = sender,
        text = text or "",
        cleanText = cleanText,
        lowerClean = lowerClean,
        tag = DetectTag(lowerClean),
        firstLink = firstLink,
        linkIcon = linkIcon,
        channelShort = chShort,
        timestamp = time(),
    }
    table.insert(messages, 1, entry)
    PruneOldMessages()

    local db = GetDB()
    local myName = UnitName("player")
    if db.keywords and db.keywords ~= "" and sender ~= myName then
        local matched, kw = MatchesKeywords(lowerClean, db.keywords)
        if matched and (GetTime() - lastPopupTime) >= 3 then
            lastPopupTime = GetTime()
            if db.sound ~= false and PlaySound then
                PlaySound((SOUNDKIT and SOUNDKIT.TELL_MESSAGE) or 3081, "Master")
            end
            ShowToastAlert(sender, kw, cleanText)
        end
    end

    if boardFrame and boardFrame:IsShown() then
        ScheduleRefreshBoard()
    end
end)

function TradeBoard:OnEnable()
    GetDB()
    cachedProfKeywords = nil
    listener:RegisterEvent("CHAT_MSG_CHANNEL")
    listener:RegisterEvent("SKILL_LINES_CHANGED")
end

function TradeBoard:OnDisable()
    listener:UnregisterAllEvents()
    if TradeBoard._toast then
        TradeBoard._toast:SetScript("OnUpdate", nil)
        TradeBoard._toast:Hide()
    end
    if boardFrame then boardFrame:Hide() end
end

function ns:ToggleTradeBoard()
    if not ns:IsModuleEnabled("TradeBoard") then
        ns:Print("Message Board is disabled in Settings.")
        return
    end
    local f = CreateTradeBoardFrame()
    if f:IsShown() then
        f:Hide()
    else
        f:Show()
        f:Raise()
    end
end