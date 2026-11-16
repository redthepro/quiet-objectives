-- Hide only the on-screen Blizzard tracker. Keep the quest journal and quest
-- watches intact so RestedXP can still read them.
local addonName = ...
local events = CreateFrame("Frame")
local hooked = setmetatable({}, { __mode = "k" })
local ready = false
local pendingRestore = false

local function Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff80c0ffremove-quest-log-4-restedxp:|r " .. message)
end

local function CanChange(frame)
    -- Quest item buttons can make tracker visibility protected in combat.
    return not InCombatLockdown() or not frame:IsProtected()
end

local function HideTracker(frame)
    if ready and RemoveQuestLog4RestedXPDB.enabled and CanChange(frame) then
        frame:Hide()
    end
end

local function Apply()
    if not ready then return end

    -- Forever uses ObjectiveTrackerFrame. QuestWatchFrame covers the older
    -- Blizzard tracker if a compatible client exposes that instead.
    for _, name in ipairs({ "ObjectiveTrackerFrame", "QuestWatchFrame" }) do
        local frame = _G[name]
        if frame then
            if not hooked[frame] then
                frame:HookScript("OnShow", HideTracker)
                hooked[frame] = true
            end
            if RemoveQuestLog4RestedXPDB.enabled then
                HideTracker(frame)
            end
        end
    end
end

local function Restore()
    pendingRestore = false
    -- Apply also discovers a tracker loaded after the user changed the setting.
    Apply()
    for frame in pairs(hooked) do
        if CanChange(frame) then
            frame:Show()
        else
            pendingRestore = true
        end
    end
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        if type(RemoveQuestLog4RestedXPDB) ~= "table" then
            RemoveQuestLog4RestedXPDB = {}
        end
        if type(RemoveQuestLog4RestedXPDB.enabled) ~= "boolean" then
            RemoveQuestLog4RestedXPDB.enabled = true
        end
        ready = true
    end

    Apply()
    if ready and pendingRestore and not RemoveQuestLog4RestedXPDB.enabled and event == "PLAYER_REGEN_ENABLED" then
        Restore()
    end
end)

SLASH_REMOVEQUESTLOG4RESTEDXP1 = "/rql"
SLASH_REMOVEQUESTLOG4RESTEDXP2 = "/removequestlog"
SlashCmdList.REMOVEQUESTLOG4RESTEDXP = function(message)
    if not ready then return end
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "hide" or command == "show" then
        RemoveQuestLog4RestedXPDB.enabled = command == "hide"
        if RemoveQuestLog4RestedXPDB.enabled then
            pendingRestore = false
            Apply()
            Print("Blizzard tracker hiding enabled.")
        else
            Restore()
            Print("Blizzard tracker restored.")
        end
        if InCombatLockdown() then
            Print("Protected tracker visibility changes will finish after combat.")
        end
    elseif command == "status" then
        Print(RemoveQuestLog4RestedXPDB.enabled and "Blizzard tracker hiding is enabled." or "Blizzard tracker hiding is disabled.")
    else
        Print("/rql hide - hide Blizzard tracker; /rql show - restore it; /rql status - show setting.")
    end
end
