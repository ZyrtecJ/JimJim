local ADDON_NAME, ns = ...

ns.addonTitle = "JimJim"
ns.version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")) or "0.2.0"
ns.modules = {}
ns.moduleOrder = {}

function ns:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffd4af37[JimJim]|r " .. tostring(msg))
end

function ns:FormatMoney(copper)
    copper = math.floor(tonumber(copper) or 0)
    local neg = copper < 0
    copper = math.abs(copper)
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then table.insert(parts, string.format("|cffffd700%dg|r", g)) end
    if s > 0 or g > 0 then table.insert(parts, string.format("|cffc7c7cf%ds|r", s)) end
    table.insert(parts, string.format("|cffeda55f%dc|r", c))
    return (neg and "-" or "") .. table.concat(parts, " ")
end

function ns:RegisterModule(key, module)
    assert(type(key) == "string" and type(module) == "table", "RegisterModule(key, table) expected")
    module.key = key
    module.name = module.name or key
    module.description = module.description or ""
    ns.modules[key] = module
    table.insert(ns.moduleOrder, key)
    return module
end

function ns:IsModuleEnabled(key)
    if not JimJimDB or not JimJimDB.modules then return false end
    return JimJimDB.modules[key] == true
end

function ns:SetModuleEnabled(key, state)
    local mod = ns.modules[key]
    if not mod then return false end
    local enable = state and true or false
    JimJimDB.modules[key] = enable

    if enable and not mod._enabled then
        if mod.OnEnable then
            local ok, err = pcall(mod.OnEnable, mod)
            if not ok then geterrorhandler()(err) end
        end
        mod._enabled = true
    elseif not enable and mod._enabled then
        if mod.OnDisable then
            local ok, err = pcall(mod.OnDisable, mod)
            if not ok then geterrorhandler()(err) end
        end
        mod._enabled = false
    end
    return true
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("TIME_PLAYED_MSG")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        JimJimDB = JimJimDB or {}
        JimJimDB.modules = JimJimDB.modules or {}
        JimJimDB.windowPos = JimJimDB.windowPos or nil
        JimJimCharDB = JimJimCharDB or {}
        eventFrame:UnregisterEvent("ADDON_LOADED")

    elseif event == "PLAYER_LOGIN" then
        for _, key in ipairs(ns.moduleOrder) do
            local mod = ns.modules[key]
            if JimJimDB.modules[key] == nil then
                JimJimDB.modules[key] = (mod.defaultEnabled ~= false)
            end
            if JimJimDB.modules[key] then
                ns:SetModuleEnabled(key, true)
            end
        end

        if ns.InitUI then ns:InitUI() end
        eventFrame:UnregisterEvent("PLAYER_LOGIN")

    elseif event == "TIME_PLAYED_MSG" then
        JimJimCharDB.timePlayed = tonumber(arg1) or 0
        if ns.OnTimePlayedUpdated then ns:OnTimePlayedUpdated() end
    end
end)

SLASH_JIMJIM1 = "/jj"
SLASH_JIMJIM2 = "/jimjim"
SlashCmdList["JIMJIM"] = function(msg)
    local cmd, rest = strsplit(" ", strtrim(msg or ""), 2)
    cmd = string.lower(cmd or "")

    if cmd == "" then
        if ns.ToggleMainWindow then ns:ToggleMainWindow() end
        return
    elseif cmd == "config" or cmd == "options" or cmd == "settings" then
        if ns.ShowMainWindow then ns:ShowMainWindow("Settings") end
        return
    elseif cmd == "list" or cmd == "shop" or cmd == "shopping" or cmd == "track" then
        if ns.ToggleItemTracker then ns:ToggleItemTracker() end
        return
    elseif cmd == "board" or cmd == "msg" or cmd == "messages" or cmd == "trade" then
        if ns.ToggleTradeBoard then ns:ToggleTradeBoard() end
        return
    elseif cmd == "fish" or cmd == "fishing" or cmd == "angler" then
        if ns.ToggleFishingWidget then ns:ToggleFishingWidget() end
        return
    elseif cmd == "farm" or cmd == "farming" then
        if ns.ToggleFarmingSession then ns:ToggleFarmingSession(false) end
        return
    elseif cmd == "help" then
        ns:Print("Commands: |cffe6c052/jj|r (Main Window) | |cffe6c052/jj list|r (Shopping List) | |cffe6c052/jj board|r (Message Board) | |cffe6c052/jj fish|r (Fishing Bar) | |cffe6c052/jj farm|r (Farming Session) | |cffe6c052/jj config|r | |cffe6c052/jj status|r")
        return
    elseif cmd == "toggle" and rest then
        local target = string.lower(strtrim(rest))
        for _, key in ipairs(ns.moduleOrder) do
            if string.lower(key) == target then
                local newState = not ns:IsModuleEnabled(key)
                ns:SetModuleEnabled(key, newState)
                ns:Print(ns.modules[key].name .. " is now " .. (newState and "|cff00ff00ON|r" or "|cffff4444OFF|r"))
                return
            end
        end
        ns:Print("Unknown module: " .. rest)
        return
    elseif cmd == "status" then
        ns:Print("v" .. ns.version .. " (" .. #ns.moduleOrder .. " modules). Type |cffe6c052/jj help|r for all commands.")
        for _, key in ipairs(ns.moduleOrder) do
            local state = ns:IsModuleEnabled(key) and "|cff00ff00ON|r" or "|cffff4444OFF|r"
            ns:Print("  [" .. state .. "] " .. key .. " (" .. ns.modules[key].name .. ")")
        end
        return
    end

    if ns.ToggleMainWindow then ns:ToggleMainWindow() end
end