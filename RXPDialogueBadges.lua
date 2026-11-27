local pickupTags = { accept = true, daily = true, acceptmultiple = true }
local dialogue
local detailBadge
local rowBadges = {}
local visibleRows = {}
local refreshQueued

local function GetRecommendedPickups()
    local pickups = {}
    local rxp = _G.RXP
    local guide = rxp and rxp.currentGuide
    if not (guide and guide.steps and rxp.GetGuideProgress) then
        return pickups
    end

    local step = guide.steps[rxp.GetGuideProgress(guide)]
    if not (step and step.active and not step.completed) then
        return pickups
    end

    local function AddQuest(id)
        id = rxp.GetQuestId and rxp.GetQuestId(id, guide) or id
        if type(id) == "number" and id > 0 and not (rxp.IsOnQuest and rxp.IsOnQuest(id)) then
            pickups[id] = true
        end
    end

    for _, element in ipairs(step.elements or {}) do
        if pickupTags[element.tag] and not element.skip and not element.completed
            and not (element.tag == "daily" and _G.RXPCData and _G.RXPCData.skipDailies) then
            if element.ids then
                for _, id in ipairs(element.ids) do
                    AddQuest(id)
                end
            elseif element.questId then
                AddQuest(element.questId)
            end
        end
    end
    return pickups
end

local function CreateBadge(parent, size)
    local badge = CreateFrame("Frame", nil, parent)
    badge:SetFrameLevel(parent:GetFrameLevel() + 1)
    badge:EnableMouse(false)
    badge:Hide()

    local label = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetFont(STANDARD_TEXT_FONT, size, "OUTLINE")
    label:SetText("RXP")
    label:SetTextColor(1, 0.83, 0.36)
    label:SetPoint("CENTER")
    badge:SetSize(label:GetStringWidth() + 4, size + 3)

    local fill = badge:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(0.11, 0.08, 0.03, 0.95)
    return badge
end

local function HideBadges()
    if detailBadge then
        detailBadge:Hide()
    end
    for badge in pairs(visibleRows) do
        badge:Hide()
        visibleRows[badge] = nil
    end
end

local function Refresh()
    HideBadges()
    if not dialogue or not dialogue:IsShown() then
        return
    end

    local pickups = GetRecommendedPickups()
    local handler = dialogue.handler
    if handler == "HandleQuestDetail" and pickups[dialogue.questID] then
        local header = dialogue.FrontFrame and dialogue.FrontFrame.Header
        if header and header.Portrait then
            if not detailBadge then
                detailBadge = CreateBadge(header, 10)
                detailBadge:SetPoint("CENTER", header.Portrait, "BOTTOM", 0, 3)
            end
            detailBadge:Show()
        end
    elseif handler == "HandleGossip" or handler == "HandleQuestGreeting" then
        local pool = dialogue.optionButtonPool
        if not (pool and pool.ProcessActiveObjects) then
            return
        end
        pool:ProcessActiveObjects(function(button)
            if button.type ~= "availableQuest" or not button:IsShown() or not button:IsEnabled()
                or not pickups[button.questID] or not button.Icon then
                return
            end
            local badge = rowBadges[button]
            if not badge then
                badge = CreateBadge(button.Content or button, 8)
                badge:SetPoint("RIGHT", button.Icon, "RIGHT", 0, 0)
                rowBadges[button] = badge
            end
            badge:Show()
            visibleRows[badge] = true
        end)
    end
end

local function QueueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0, function()
        refreshQueued = nil
        Refresh()
    end)
end

local function InstallHooks()
    local frame = _G.DUIQuestFrame
    local rxp = _G.RXP
    if not (frame and frame.ShowUI and rxp and rxp.SetStep) then
        return
    end

    dialogue = frame
    for _, method in ipairs({ "ShowUI", "HandleGossip", "HandleQuestGreeting", "HandleQuestDetail" }) do
        if frame[method] then
            hooksecurefunc(frame, method, QueueRefresh)
        end
    end
    frame:HookScript("OnHide", HideBadges)
    hooksecurefunc(rxp, "SetStep", QueueRefresh)
    QueueRefresh()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("QUEST_ACCEPTED")
events:RegisterEvent("QUEST_REMOVED")
events:RegisterEvent("QUEST_LOG_UPDATE")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        InstallHooks()
    elseif dialogue and dialogue:IsShown() then
        QueueRefresh()
    end
end)
if IsLoggedIn() then
    InstallHooks()
    events:UnregisterEvent("PLAYER_LOGIN")
end
