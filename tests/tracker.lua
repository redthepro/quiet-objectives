local addon = "remove-quest-log-4-restedxp"
local count = 0

local function Scenario(name, run)
    local env = setmetatable({}, { __index = _G })
    env._G = env
    env.SlashCmdList = {}
    env.DEFAULT_CHAT_FRAME = { AddMessage = function() end }
    env.InCombatLockdown = function() return env.combat or false end
    local frames = {}
    local function Frame(protected)
        local f = { shown = true, scripts = {}, events = {}, hooks = {}, hookCount = 0 }
        function f:RegisterEvent(event) self.events[event] = true end
        function f:SetScript(script, callback) self.scripts[script] = callback end
        function f:HookScript(script, callback)
            self.hookCount = self.hookCount + 1
            self.hooks[script] = callback
        end
        function f:IsProtected() return protected or false end
        function f:Hide()
            assert(not (env.combat and protected), "protected Hide in combat")
            self.shown = false
        end
        function f:Show()
            assert(not (env.combat and protected), "protected Show in combat")
            if self.shown then return end
            self.shown = true
            if self.scripts.OnShow then self.scripts.OnShow(self) end
            if self.hooks.OnShow then self.hooks.OnShow(self) end
        end
        return f
    end
    env.CreateFrame = function()
        local f = Frame()
        frames[#frames + 1] = f
        return f
    end
    local function Load(saved)
        env.RemoveQuestLog4RestedXPDB = saved
        local chunk = assert(loadstring(ADDON_SOURCE))
        setfenv(chunk, env)(addon)
    end
    local function Event(event, arg)
        for _, f in ipairs(frames) do
            if f.events[event] then f.scripts.OnEvent(f, event, arg) end
        end
    end
    local function Command(command) env.SlashCmdList.REMOVEQUESTLOG4RESTEDXP(command) end
    run(env, Frame, Load, Event, Command)
    count = count + 1
    print("PASS " .. name)
end

Scenario("login hides tracker and leaves journal, RXP and watches untouched", function(e, Frame, Load, Event)
    e.ObjectiveTrackerFrame = Frame()
    e.QuestLogFrame = Frame()
    e.RXPGuidesFrame = Frame()
    e.C_QuestLog = setmetatable({}, { __index = function() error("quest data API touched") end })
    Load()
    Event("ADDON_LOADED", "AnotherAddon")
    assert(e.ObjectiveTrackerFrame.shown)
    Event("ADDON_LOADED", addon)
    assert(not e.ObjectiveTrackerFrame.shown)
    assert(e.QuestLogFrame.shown and e.RXPGuidesFrame.shown)
    assert(e.RemoveQuestLog4RestedXPDB.enabled == true)
    for i = 1, 20 do
        e.ObjectiveTrackerFrame:Show()
        Event("PLAYER_ENTERING_WORLD")
        assert(not e.ObjectiveTrackerFrame.shown)
    end
    assert(e.ObjectiveTrackerFrame.hookCount == 1)
end)

Scenario("late loading and legacy tracker", function(e, Frame, Load, Event)
    Load()
    Event("ADDON_LOADED", addon)
    Event("PLAYER_LOGIN")
    e.ObjectiveTrackerFrame = Frame()
    e.QuestWatchFrame = Frame()
    Event("ADDON_LOADED", "Blizzard_ObjectiveTracker")
    assert(not e.ObjectiveTrackerFrame.shown and not e.QuestWatchFrame.shown)
end)

Scenario("restore, command normalization, persistence, and disabled hooks", function(e, Frame, Load, Event, Command)
    e.ObjectiveTrackerFrame = Frame()
    Load({ enabled = false })
    assert(e.SLASH_REMOVEQUESTLOG4RESTEDXP1 == "/rql" and e.SLASH_REMOVEQUESTLOG4RESTEDXP3 == "/quietobjectives")
    Event("ADDON_LOADED", addon)
    assert(e.ObjectiveTrackerFrame.shown)
    Command(" HIDE ")
    assert(not e.ObjectiveTrackerFrame.shown)
    Command("show")
    assert(e.ObjectiveTrackerFrame.shown and not e.RemoveQuestLog4RestedXPDB.enabled)
    e.ObjectiveTrackerFrame:Hide()
    e.ObjectiveTrackerFrame:Show()
    assert(e.ObjectiveTrackerFrame.shown)
    e.ObjectiveTrackerFrame:Hide()
    Event("PLAYER_REGEN_ENABLED")
    assert(not e.ObjectiveTrackerFrame.shown, "disabled addon must not force tracker open on combat exit")
    Command("status")
    Command("unknown")
    assert(not e.RemoveQuestLog4RestedXPDB.enabled)
end)

Scenario("protected hide and restore defer until combat ends", function(e, Frame, Load, Event, Command)
    e.ObjectiveTrackerFrame = Frame(true)
    e.combat = true
    Load()
    Event("ADDON_LOADED", addon)
    assert(e.ObjectiveTrackerFrame.shown)
    e.combat = false
    Event("PLAYER_REGEN_ENABLED")
    assert(not e.ObjectiveTrackerFrame.shown)
    e.combat = true
    Command("show")
    assert(not e.ObjectiveTrackerFrame.shown)
    e.combat = false
    Event("PLAYER_REGEN_ENABLED")
    assert(e.ObjectiveTrackerFrame.shown)
end)

Scenario("unprotected frames can hide during combat; latest command wins", function(e, Frame, Load, Event, Command)
    e.ObjectiveTrackerFrame = Frame()
    e.combat = true
    Load()
    Event("ADDON_LOADED", addon)
    assert(not e.ObjectiveTrackerFrame.shown)
    e.ObjectiveTrackerFrame = Frame(true)
    Event("ADDON_LOADED", "replacement")
    Command("show")
    Command("hide")
    e.combat = false
    Event("PLAYER_REGEN_ENABLED")
    assert(not e.ObjectiveTrackerFrame.shown)
end)

Scenario("invalid saved settings recover to enabled", function(e, Frame, Load, Event)
    e.ObjectiveTrackerFrame = Frame()
    Load("invalid")
    Event("ADDON_LOADED", addon)
    assert(e.RemoveQuestLog4RestedXPDB.enabled and not e.ObjectiveTrackerFrame.shown)
end)

Scenario("hides only SkillUp's reagent rows and restores its own visibility rules", function(e, Frame, Load, Event, Command)
    local rows = { "Dream Dust", "Greater Eternal Essence" }
    local showRoutes = true
    local section = { refreshes = 0 }
    function section:LayoutContents() return showRoutes and rows or nil end
    function section:MarkDirty() self.refreshes = self.refreshes + 1 end
    e.SkillUpForeverObjectiveTracker = section
    e.ObjectiveTrackerFrame, e.ProfessionsFrame = Frame(), Frame()
    e.ForeverTrackerHostFrame = Frame()
    Load({ enabled = false })
    Event("ADDON_LOADED", addon)
    assert(section:LayoutContents() == rows)
    Command("hide")
    assert(not e.ObjectiveTrackerFrame.shown and section:LayoutContents() == nil)
    assert(e.ProfessionsFrame.shown and e.ForeverTrackerHostFrame.shown)
    local refreshes = section.refreshes
    Event("ADDON_LOADED", "Unrelated")
    assert(section.refreshes == refreshes)
    Command("show")
    assert(section:LayoutContents() == rows and e.ObjectiveTrackerFrame.shown)
    showRoutes = false
    Command("hide")
    Command("show")
    assert(section:LayoutContents() == nil and #rows == 2)
end)

Scenario("a reagent section created after world entry is hidden on its first layout", function(e, _, Load, Event, Command)
    local onReady
    e.ForeverCoreLoader = { OnReady = function(fn) assert(not onReady) onReady = fn end }
    e.hooksecurefunc = function(object, key, hook)
        local original = object[key]
        object[key] = function(...)
            local result = original(...)
            hook(...)
            return result
        end
    end
    local sections = {}
    function sections.Create(name)
        local section = { LayoutContents = function() return "rows" end, MarkDirty = function() end }
        e[name] = section
        return section
    end
    Load()
    Event("ADDON_LOADED", addon)
    Event("PLAYER_ENTERING_WORLD")
    onReady({ TrackerSection = sections })
    local other = sections.Create("UnrelatedProfessionSection")
    local reagents = sections.Create("SkillUpForeverObjectiveTracker")
    assert(other:LayoutContents() == "rows" and reagents:LayoutContents() == nil)
    Command("show")
    assert(reagents:LayoutContents() == "rows")
end)

print(count .. " scenarios passed (Lua " .. _VERSION .. ")")
