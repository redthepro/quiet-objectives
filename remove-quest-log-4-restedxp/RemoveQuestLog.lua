-- Hide the on-screen trackers while leaving quest watches and profession routes intact.
local addonName = ...
local events = CreateFrame("Frame")
local hooked = setmetatable({}, { __mode = "k" })
local ready = false
local pendingRestore = false
local reagentSection
local watchingForeverCore = false

local function Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff80c0ffQuiet Objectives|r - " .. message)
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

local function UpdateReagents(refresh)
    local section = SkillUpForeverObjectiveTracker
    if not section or not section.LayoutContents or not section.MarkDirty then return end
    if section ~= reagentSection then
        reagentSection = section
        -- ForeverCore measures each section's rows to size the shared column.
        -- An empty layout also removes the header, background and reserved space.
        local layout = section.LayoutContents
        section.LayoutContents = function(self, ...)
            if not RemoveQuestLog4RestedXPDB.enabled then
                return layout(self, ...)
            end
        end
        refresh = true
    end
    if refresh then section:MarkDirty() end
end

local function WatchReagentCreation()
    if watchingForeverCore or not (ForeverCoreLoader and ForeverCoreLoader.OnReady) then return end
    watchingForeverCore = true
    ForeverCoreLoader.OnReady(function(core)
        local sections = core and core.TrackerSection
        if sections and sections.Create then
            -- SkillUp can initialize after the login and addon-loaded events.
            hooksecurefunc(sections, "Create", function(name)
                if name == "SkillUpForeverObjectiveTracker" then UpdateReagents() end
            end)
        end
    end, addonName)
end

local function Apply(refreshReagents)
    if not ready then return end
    WatchReagentCreation()
    UpdateReagents(refreshReagents)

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
    Apply(true)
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
SLASH_REMOVEQUESTLOG4RESTEDXP3 = "/quietobjectives"
SlashCmdList.REMOVEQUESTLOG4RESTEDXP = function(message)
    if not ready then return end
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "hide" or command == "show" then
        RemoveQuestLog4RestedXPDB.enabled = command == "hide"
        if RemoveQuestLog4RestedXPDB.enabled then
            pendingRestore = false
            Apply(true)
            Print("Hiding the quest tracker and Profession reagents.")
        else
            Restore()
            Print("Quest tracker restored. SkillUp controls Profession reagents.")
        end
        if InCombatLockdown() then
            Print("Protected tracker visibility changes will finish after combat.")
        end
    elseif command == "status" then
        Print(RemoveQuestLog4RestedXPDB.enabled and "Quest tracker and Profession reagents hiding is enabled." or "Quest tracker and Profession reagents hiding is disabled.")
    else
        Print("/rql hide - hide both trackers. /rql show - restore them. /rql status - show setting.")
    end
end
