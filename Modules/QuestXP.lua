local _, ns = ...

local QuestXP = {}
ns.QuestXP = QuestXP

-- Visual colors: bright gold for completed turn-in XP, softer amber for optional incomplete quests
local COMPLETED_R, COMPLETED_G, COMPLETED_B, COMPLETED_A   = 1.00, 0.84, 0.08, 0.85
local EDGE_R, EDGE_G, EDGE_B, EDGE_A                       = 1.00, 0.97, 0.60, 0.95
local INCOMPLETE_R, INCOMPLETE_G, INCOMPLETE_B, INCOMPLETE_A = 0.95, 0.56, 0.10, 0.45

local BAR_TEX = "Interface\\TargetingFrame\\UI-StatusBar"

local function IsEnabled()
    return (not JimJimDB) or (JimJimDB.questXPBar ~= false)
end

local function IncludeIncomplete()
    return (JimJimDB ~= nil) and (JimJimDB.questXPIncludeIncomplete == true)
end

local function TrackedOnly()
    return (JimJimDB ~= nil) and (JimJimDB.questXPTrackedOnly == true)
end

local function FormatNum(n)
    n = math.floor((tonumber(n) or 0) + 0.5)
    if BreakUpLargeNumbers then
        return BreakUpLargeNumbers(n)
    end
    local s = tostring(n)
    local k
    while true do
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

local function IsQuestTracked(questID, logIndex)
    if C_QuestLog and C_QuestLog.GetQuestWatchType and questID then
        local ok, watchType = pcall(C_QuestLog.GetQuestWatchType, questID)
        if ok then
            return watchType ~= nil
        end
    end
    if IsQuestWatched and logIndex then
        local ok, watched = pcall(IsQuestWatched, logIndex)
        if ok then
            return watched and true or false
        end
    end
    return true
end

local function GetQuestRewardXP(questID, logIndex)
    if GetQuestLogRewardXP and questID then
        local ok, xp = pcall(GetQuestLogRewardXP, questID)
        if ok and tonumber(xp) and tonumber(xp) > 0 then
            return tonumber(xp)
        end
    end
    if GetQuestLogRewardXP and SelectQuestLogEntry and GetQuestLogSelection and logIndex then
        local prev = GetQuestLogSelection()
        SelectQuestLogEntry(logIndex)
        local ok, xp = pcall(GetQuestLogRewardXP)
        if prev and prev > 0 then SelectQuestLogEntry(prev) end
        if ok and tonumber(xp) and tonumber(xp) > 0 then
            return tonumber(xp)
        end
    end
    return 0
end

function ns:GetQuestXPSummary()
    local completedXP, completedCount = 0, 0
    local incompleteXP, incompleteCount = 0, 0
    local completedList = {}
    local incompleteList = {}
    local trackedOnly = TrackedOnly()
    local wantIncomplete = IncludeIncomplete()

    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local numEntries = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, numEntries do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and not info.isHidden and info.questID then
                if (not trackedOnly) or IsQuestTracked(info.questID, i) then
                    local isComplete = (C_QuestLog.IsComplete and C_QuestLog.IsComplete(info.questID)) and true or false
                    local isFailed = (C_QuestLog.IsFailed and C_QuestLog.IsFailed(info.questID)) and true or false
                    if not isFailed then
                        local xp = GetQuestRewardXP(info.questID, i)
                        if xp > 0 then
                            if isComplete then
                                completedXP = completedXP + xp
                                completedCount = completedCount + 1
                                table.insert(completedList, { title = info.title or "Quest", xp = xp })
                            elseif wantIncomplete then
                                incompleteXP = incompleteXP + xp
                                incompleteCount = incompleteCount + 1
                                table.insert(incompleteList, { title = info.title or "Quest", xp = xp })
                            end
                        end
                    end
                end
            end
        end
    elseif GetNumQuestLogEntries and GetQuestLogTitle then
        local numEntries = GetNumQuestLogEntries() or 0
        for i = 1, numEntries do
            local title, _, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
            if not isHeader and title then
                if (not trackedOnly) or IsQuestTracked(questID, i) then
                    local failed = (isComplete == -1)
                    if not failed then
                        local complete = (isComplete == 1 or isComplete == true)
                        local xp = GetQuestRewardXP(questID, i)
                        if xp > 0 then
                            if complete then
                                completedXP = completedXP + xp
                                completedCount = completedCount + 1
                                table.insert(completedList, { title = title, xp = xp })
                            elseif wantIncomplete then
                                incompleteXP = incompleteXP + xp
                                incompleteCount = incompleteCount + 1
                                table.insert(incompleteList, { title = title, xp = xp })
                            end
                        end
                    end
                end
            end
        end
    end

    return {
        completedXP = completedXP,
        completedCount = completedCount,
        completedList = completedList,
        incompleteXP = incompleteXP,
        incompleteCount = incompleteCount,
        incompleteList = incompleteList,
    }
end

-- Locate the currently visible XP StatusBar (default StatusTrackingBar containers,
-- legacy MainMenuExpBar, or Bartender4's BT4BarStatus).
local lastBar, lastHolder
local hookedBars = {}
local hookedManagers = {}
local tooltipHookInstalled = false

local completedTex, edgeTex, incompleteTex, attachedBar
local pendingUpdate = false

local function ScanContainerForXPBar(container, depth, fallback)
    if type(container) ~= "table" or not container.GetChildren then return nil, nil end
    for _, child in ipairs({ container:GetChildren() }) do
        if child.ExhaustionTick or child.ExhaustionLevelFillBar then
            local sb = child.StatusBar or child
            if sb and sb.GetMinMaxValues then
                if not child.IsVisible or child:IsVisible() then
                    return sb, child
                end
                if not fallback[1] then
                    fallback[1], fallback[2] = sb, child
                end
            end
        elseif depth > 1 then
            local sb, holder = ScanContainerForXPBar(child, depth - 1, fallback)
            if sb then return sb, holder end
        end
    end
    return nil, nil
end

local function FindActiveXPBar()
    if lastHolder and lastBar and (not lastHolder.IsVisible or lastHolder:IsVisible()) then
        return lastBar, lastHolder
    end

    local legacy = type(MainMenuExpBar) == "table" and MainMenuExpBar
    if legacy and (not legacy.IsVisible or legacy:IsVisible()) then
        lastBar, lastHolder = legacy, legacy
        return legacy, legacy
    end

    local fallback = {}
    for _, containerName in ipairs({
        "MainStatusTrackingBarContainer",
        "SecondaryStatusTrackingBarContainer",
        "StatusTrackingBarManager",
    }) do
        local sb, holder = ScanContainerForXPBar(_G[containerName], 2, fallback)
        if sb then
            lastBar, lastHolder = sb, holder
            return sb, holder
        end
    end

    if _G.BT4BarStatus then
        local sb, holder = ScanContainerForXPBar(_G.BT4BarStatus, 4, fallback)
        if sb then
            lastBar, lastHolder = sb, holder
            return sb, holder
        end
    end

    if legacy and not fallback[1] then
        lastBar, lastHolder = nil, nil
        return legacy, legacy
    end

    lastBar, lastHolder = nil, nil
    return fallback[1], fallback[2]
end

local function HideOverlays()
    if completedTex then completedTex:Hide() end
    if edgeTex then edgeTex:Hide() end
    if incompleteTex then incompleteTex:Hide() end
end

local function ScheduleUpdate(delay)
    if pendingUpdate then return end
    pendingUpdate = true
    if C_Timer and C_Timer.After then
        C_Timer.After(delay or 0.05, function()
            pendingUpdate = false
            ns:UpdateQuestXPBar()
        end)
    else
        pendingUpdate = false
        ns:UpdateQuestXPBar()
    end
end

local function AppendQuestXPTooltip()
    if not IsEnabled() then return end
    if not GameTooltip or not GameTooltip:IsShown() or GameTooltip.jjQuestXPAdded then return end

    local maxLevel = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
    local level = (UnitLevel and UnitLevel("player")) or 1
    local curXP = (UnitXP and UnitXP("player")) or 0
    local maxXP = (UnitXPMax and UnitXPMax("player")) or 0
    if level >= maxLevel or maxXP <= 0 then return end

    local summary = ns:GetQuestXPSummary()
    local showIncomplete = IncludeIncomplete()
    local totalXP = summary.completedXP + (showIncomplete and summary.incompleteXP or 0)
    if summary.completedCount <= 0 and (not showIncomplete or summary.incompleteCount <= 0) then
        return
    end
    if totalXP <= 0 then return end

    GameTooltip.jjQuestXPAdded = true
    GameTooltip:AddLine(" ")

    local compPct = (summary.completedXP / maxXP) * 100
    if summary.completedXP > 0 then
        GameTooltip:AddDoubleLine(
            string.format("Completed Quests (%d):", summary.completedCount),
            string.format("+%s XP (%.1f%%)", FormatNum(summary.completedXP), compPct),
            1.00, 0.84, 0.08,
            1.00, 0.92, 0.35
        )
        local afterCompleted = curXP + summary.completedXP
        if afterCompleted >= maxXP then
            local overflow = afterCompleted - maxXP
            GameTooltip:AddLine(
                string.format("  Level Up to %d! (+%s XP into next level)", level + 1, FormatNum(overflow)),
                0.35, 1.00, 0.45
            )
        else
            local remaining = maxXP - afterCompleted
            GameTooltip:AddLine(
                string.format("  After turn-in: %s / %s (%.1f%%, %s to level)",
                    FormatNum(afterCompleted), FormatNum(maxXP), (afterCompleted / maxXP) * 100, FormatNum(remaining)),
                0.82, 0.82, 0.82
            )
        end
    end

    if showIncomplete and summary.incompleteXP > 0 then
        local incPct = (summary.incompleteXP / maxXP) * 100
        GameTooltip:AddDoubleLine(
            string.format("Incomplete Quests (%d):", summary.incompleteCount),
            string.format("+%s XP (%.1f%%)", FormatNum(summary.incompleteXP), incPct),
            0.95, 0.62, 0.22,
            0.95, 0.72, 0.42
        )
        if summary.completedXP > 0 then
            local allXP = summary.completedXP + summary.incompleteXP
            local allPct = (allXP / maxXP) * 100
            GameTooltip:AddDoubleLine(
                "All Log Quests Total:",
                string.format("+%s XP (%.1f%%)", FormatNum(allXP), allPct),
                1.00, 1.00, 1.00,
                1.00, 1.00, 1.00
            )
        end
    end

    -- Per-quest breakdown (highest XP first)
    if #summary.completedList > 0 then
        table.sort(summary.completedList, function(a, b) return a.xp > b.xp end)
        local shown = math.min(10, #summary.completedList)
        for i = 1, shown do
            local q = summary.completedList[i]
            GameTooltip:AddDoubleLine("  " .. q.title, "+" .. FormatNum(q.xp), 0.92, 0.88, 0.72, 1.00, 0.84, 0.18)
        end
        if #summary.completedList > shown then
            GameTooltip:AddLine(string.format("  ...and %d more completed", #summary.completedList - shown), 0.65, 0.65, 0.65)
        end
    end

    if showIncomplete and #summary.incompleteList > 0 then
        table.sort(summary.incompleteList, function(a, b) return a.xp > b.xp end)
        local shown = math.min(5, #summary.incompleteList)
        for i = 1, shown do
            local q = summary.incompleteList[i]
            GameTooltip:AddDoubleLine("  " .. q.title .. " (in progress)", "+" .. FormatNum(q.xp), 0.72, 0.65, 0.55, 0.90, 0.60, 0.25)
        end
        if #summary.incompleteList > shown then
            GameTooltip:AddLine(string.format("  ...and %d more in progress", #summary.incompleteList - shown), 0.55, 0.55, 0.55)
        end
    end

    GameTooltip:Show()
end

local function OnXPBarEnter()
    if not IsEnabled() then return end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, AppendQuestXPTooltip)
    else
        AppendQuestXPTooltip()
    end
end

local function EnsureHooks(bar, holder)
    if not tooltipHookInstalled and GameTooltip and GameTooltip.HookScript then
        tooltipHookInstalled = true
        GameTooltip:HookScript("OnHide", function(tip)
            tip.jjQuestXPAdded = nil
        end)
    end

    local parent = holder and holder.GetParent and holder:GetParent()
    local grandParent = parent and parent.GetParent and parent:GetParent()
    for _, mgr in ipairs({ _G.StatusTrackingBarManager, parent, grandParent }) do
        if hooksecurefunc and type(mgr) == "table" and type(mgr.UpdateBarsShown) == "function" and not hookedManagers[mgr] then
            hookedManagers[mgr] = true
            hooksecurefunc(mgr, "UpdateBarsShown", function()
                if IsEnabled() then
                    lastBar, lastHolder = nil, nil
                    ScheduleUpdate(0.25)
                end
            end)
        end
    end

    local key = holder or bar
    if key and not hookedBars[key] then
        hookedBars[key] = true
        for _, f in ipairs({ holder, bar }) do
            if f and f.HookScript and f.GetScript and f:GetScript("OnEnter") then
                pcall(f.HookScript, f, "OnEnter", OnXPBarEnter)
            end
        end
    end
end

local function EnsureTextures(bar)
    if not completedTex then
        completedTex = bar:CreateTexture(nil, "ARTWORK", nil, 3)
        completedTex:SetTexture(BAR_TEX)
        completedTex:SetVertexColor(COMPLETED_R, COMPLETED_G, COMPLETED_B, COMPLETED_A)

        edgeTex = bar:CreateTexture(nil, "ARTWORK", nil, 4)
        edgeTex:SetColorTexture(EDGE_R, EDGE_G, EDGE_B, EDGE_A)

        incompleteTex = bar:CreateTexture(nil, "ARTWORK", nil, 2)
        incompleteTex:SetTexture(BAR_TEX)
        incompleteTex:SetVertexColor(INCOMPLETE_R, INCOMPLETE_G, INCOMPLETE_B, INCOMPLETE_A)
    elseif attachedBar ~= bar then
        completedTex:SetParent(bar)
        edgeTex:SetParent(bar)
        incompleteTex:SetParent(bar)
    end
    attachedBar = bar
end

function ns:UpdateQuestXPBar()
    if not IsEnabled() then
        HideOverlays()
        return
    end

    local maxLevel = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
    local level = (UnitLevel and UnitLevel("player")) or 1
    local curXP = (UnitXP and UnitXP("player")) or 0
    local maxXP = (UnitXPMax and UnitXPMax("player")) or 0
    if level >= maxLevel or maxXP <= 0 then
        HideOverlays()
        return
    end

    local bar, holder = FindActiveXPBar()
    if not bar then
        HideOverlays()
        return
    end

    EnsureHooks(bar, holder)
    EnsureTextures(bar)

    local barWidth = (bar.GetWidth and bar:GetWidth()) or 0
    if barWidth <= 0 then
        HideOverlays()
        return
    end

    local summary = ns:GetQuestXPSummary()
    local showIncomplete = IncludeIncomplete()
    local compXP = summary.completedXP or 0
    local incXP = showIncomplete and (summary.incompleteXP or 0) or 0

    if compXP <= 0 and incXP <= 0 then
        HideOverlays()
        return
    end

    -- Align precisely with the StatusBar's actual fill track so overlays never spill past the endcap
    local trackStart = 0
    local trackWidth = barWidth
    local curFrac = curXP / maxXP

    local fill = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    local barLeft = bar.GetLeft and bar:GetLeft()
    local fillLeft = fill and fill.GetLeft and fill:GetLeft()
    local fillRight = fill and fill.GetRight and fill:GetRight()
    if barLeft and fillLeft and fillRight and curFrac > 0.01 then
        local measuredStart = fillLeft - barLeft
        local measuredFull = (fillRight - fillLeft) / curFrac
        if measuredStart >= -2 and measuredStart < barWidth * 0.25 and measuredFull > barWidth * 0.5 and measuredFull <= barWidth + 4 then
            trackStart = math.max(0, measuredStart)
            trackWidth = math.min(barWidth - trackStart, measuredFull)
        end
    end

    local trackEnd = trackStart + trackWidth
    local curX = trackStart + (curFrac * trackWidth)
    if curX >= trackEnd then
        HideOverlays()
        return
    end

    -- 1. Bright gold segment for completed turn-in quests
    local compEndX = curX
    if compXP > 0 then
        local compWidth = math.min(trackEnd - curX, (compXP / maxXP) * trackWidth)
        if compWidth >= 1 then
            compEndX = curX + compWidth
            completedTex:ClearAllPoints()
            completedTex:SetPoint("TOPLEFT", bar, "TOPLEFT", curX, 0)
            completedTex:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", curX, 0)
            completedTex:SetWidth(compWidth)
            completedTex:Show()

            edgeTex:ClearAllPoints()
            edgeTex:SetPoint("TOPRIGHT", completedTex, "TOPRIGHT", 0, 0)
            edgeTex:SetPoint("BOTTOMRIGHT", completedTex, "BOTTOMRIGHT", 0, 0)
            edgeTex:SetWidth(2)
            edgeTex:Show()
        else
            completedTex:Hide()
            edgeTex:Hide()
        end
    else
        completedTex:Hide()
        edgeTex:Hide()
    end

    -- 2. Optional softer amber segment for incomplete quests in log
    if incXP > 0 and compEndX < trackEnd then
        local incWidth = math.min(trackEnd - compEndX, (incXP / maxXP) * trackWidth)
        if incWidth >= 1 then
            incompleteTex:ClearAllPoints()
            incompleteTex:SetPoint("TOPLEFT", bar, "TOPLEFT", compEndX, 0)
            incompleteTex:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", compEndX, 0)
            incompleteTex:SetWidth(incWidth)
            incompleteTex:Show()
        else
            incompleteTex:Hide()
        end
    else
        incompleteTex:Hide()
    end
end

local qxpFrame = CreateFrame("Frame")
qxpFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
qxpFrame:RegisterEvent("PLAYER_XP_UPDATE")
qxpFrame:RegisterEvent("PLAYER_LEVEL_UP")
qxpFrame:RegisterEvent("QUEST_LOG_UPDATE")
qxpFrame:RegisterEvent("QUEST_WATCH_LIST_CHANGED")
qxpFrame:RegisterEvent("UPDATE_EXHAUSTION")
qxpFrame:RegisterEvent("UNIT_QUEST_LOG_CHANGED")

qxpFrame:SetScript("OnEvent", function(_, event, unit)
    if event == "UNIT_QUEST_LOG_CHANGED" and unit ~= "player" then return end
    if event == "PLAYER_ENTERING_WORLD" then
        lastBar, lastHolder = nil, nil
        ScheduleUpdate(0.5)
    else
        ScheduleUpdate(0.05)
    end
end)
