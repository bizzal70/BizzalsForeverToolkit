-- Bizzal's Forever Toolkit against a fake set of installed addons.
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

-- The game's addon list: name -> { version, loaded, enabled }; absent = not installed.
INSTALLED = {
    AltGlance = { "0.22.0", true, true }, AuctionMate = { "1.7.3", true, true },
    FlightDataRecorder = { "0.4.1", true, true }, GamepadMacros = { "0.9.2", true, true },
    GatherLog = { "0.27.1", true, true }, JunkMate = { "0.47.6", true, true },
    MacroKit = { "0.23.0", true, true }, MouseTip = { "0.4.1", true, true },
    RangeShade = { "0.5.2", true, true }, SecondOpinion = { "0.11.1", true, true }, SessionRecap = { "0.7.1", true, true },
    BagMate = { "1.0.8", true, true }, ChatMate = { "0.1.2", true, true }, CooldownMate = { "0.2.0", true, true }, MailMate = { "1.0.3", true, true },
    SwiftQuest = { "0.8.0", true, true }, TalentMate = { "0.2.4", true, true }, ZoomPad = { "0.5.1", true, true },
    BizzalsForeverToolkit = { "0.1.0", true, true },
}
C_AddOns = {
    DoesAddOnExist = function(name) return INSTALLED[name] ~= nil end,
    GetAddOnInfo = function(name)
        if not INSTALLED[name] then return name, nil, nil, false, "MISSING" end
        return name, name, "", true, INSTALLED[name][3] and nil or "DISABLED"
    end,
    IsAddOnLoaded = function(name) return INSTALLED[name] and INSTALLED[name][2] or false end,
    GetAddOnMetadata = function(name, field)
        if not INSTALLED[name] then return nil end
        if field == "Version" then return INSTALLED[name][1] end
        if field == "IconTexture" then return "Interface\\Icons\\" .. name end
    end,
    -- Like the game: a setting for all characters, and one per character that wins.
    GetAddOnEnableState = function(name, character)
        if not INSTALLED[name] then return 0 end
        local own = character and PER_CHARACTER[name .. "|" .. character]
        if own ~= nil then return own and 2 or 0 end
        return INSTALLED[name][3] and 2 or 0
    end,
    EnableAddOn = function(name, character)
        if character then PER_CHARACTER[name .. "|" .. character] = true else INSTALLED[name][3] = true end
    end,
    SaveAddOns = function() SAVED_ADDONS = (SAVED_ADDONS or 0) + 1 end,
    DisableAddOn = function(name, character)
        if character then PER_CHARACTER[name .. "|" .. character] = false else INSTALLED[name][3] = false end
    end,
}
ReloadUI = function() RELOADED = true end
PER_CHARACTER = {}
UnitName = function(unit) if unit == "player" then return "Elowen", "Stonefield" end end
OPENED = {}
for _, name in ipairs({ "AltGlance", "JunkMate", "SwiftQuest", "ChatMate" }) do
    _G[name .. "_OnAddonCompartmentClick"] = function() OPENED[#OPENED + 1] = name end
end

-- The game's Options window and the controller's override bindings.
SETTINGS = {}
Settings = {
    RegisterCanvasLayoutCategory = function(panel, name) SETTINGS.panel, SETTINGS.name = panel, name; return { name = name } end,
    RegisterAddOnCategory = function(category) SETTINGS.category = category end,
}
SettingsPanel = CreateFrame("Frame", "SettingsPanel")
SettingsPanel.CloseButton = CreateFrame("Button", "SettingsPanelCloseButton")
OVERRIDES = {}
SetOverrideBinding = function(owner, _, key, action) OVERRIDES[key] = { owner = owner, action = action } end
ClearOverrideBindings = function(owner)
    for key, entry in pairs(OVERRIDES) do if entry.owner == owner then OVERRIDES[key] = nil end end
end

local ns = LoadAddon(ADDON_DIR, "BizzalsForeverToolkit")
Fire("ADDON_LOADED", "BizzalsForeverToolkit"); Fire("PLAYER_LOGIN")
assert(ns.db.fresh); ns.db.fresh = nil   -- (a new install is tried in test_quick.lua)
local function Said(from) return table.concat(PRINTED, " | ", from + 1) end

-- Versions.
check(ns.Older("0.7.5", "0.8.0") and not ns.Older("0.8.0", "0.8.0") and not ns.Older("0.10.0", "0.9.9")
    and ns.Older(nil, "0.1.0") and not ns.Older("1.0", nil), "versions compare part by part (0.10.0 is newer than 0.9.9)")

-- All eighteen there: a welcome once, nothing to update.
local before = #PRINTED
for _, fn in ipairs(AFTERS) do fn() end
AFTERS = {}
local said = Said(before)
check(said:find("18 of 18 addons on", 1, true) and said:find("/bft", 1, true), "on first login it says how many are on and how to see them: " .. said)
check(not said:find("needs", 1, true), "and nothing needs updating")
Fire("PLAYER_LOGIN")
before = #PRINTED
for _, fn in ipairs(AFTERS) do fn() end
AFTERS = {}
check(#PRINTED == before, "the welcome is said only once")

-- States.
check(ns.State("JunkMate") == "on", "an addon that's loaded is on")
INSTALLED.ZoomPad = nil
check(ns.State("ZoomPad") == "missing", "one that isn't installed is missing")
INSTALLED.MouseTip[2], INSTALLED.MouseTip[3] = false, false
check(ns.State("MouseTip") == "off", "one installed but switched off is off")
check(ns.StatusText() == "16 of 18 addons on, 1 off, 1 not installed", "the summary counts them: " .. ns.StatusText())

-- Links between addons.
local function Link(from, to)
    for _, item in ipairs(ns.LinksFrom(from)) do if item.link.to == to then return item end end
end
check(Link("JunkMate", "SwiftQuest").status == "working", "JunkMate's upgrade marks work with SwiftQuest 0.8.0")
INSTALLED.SwiftQuest[1] = "0.7.5"
local item = Link("JunkMate", "SwiftQuest")
check(item.status == "old", "with SwiftQuest 0.7.5 they can't")
before = #PRINTED
ns.TellOld()
said = Said(before)
check(said:find("JunkMate needs SwiftQuest 0.8.0 or newer for a green + on upgrades in your bags and bank; you have 0.7.5. Update SwiftQuest", 1, true),
    "chat says what needs updating and to what: " .. said)
local text, r, g = ns.LinkText(item)
check(text:find("Update SwiftQuest to 0.8.0", 1, true) and r == 1, "the window shows it in orange: " .. text)
INSTALLED.SwiftQuest[2] = false
check(Link("JunkMate", "SwiftQuest").status == "off", "a partner that's switched off")
INSTALLED.SwiftQuest = nil
check(Link("JunkMate", "SwiftQuest").status == "missing" and ns.LinkText(Link("JunkMate", "SwiftQuest")):find("Install SwiftQuest", 1, true),
    "and one that isn't installed, offered to install")
check(#ns.OldLinks() == 0, "a missing partner isn't nagged about")
INSTALLED.SwiftQuest = { "0.8.0", true, true }

-- BagMate's border key needs JunkMate 0.47.6; BagMate, AltGlance and AuctionMate link to each other.
INSTALLED.JunkMate[1] = "0.47.5"
local borderKey
for _, item in ipairs(ns.LinksFrom("BagMate")) do
    if item.link.to == "JunkMate" and item.link.min == "0.47.6" then borderKey = item end
end
check(borderKey and borderKey.status == "old", "BagMate's border key wants JunkMate 0.47.6")
INSTALLED.JunkMate[1] = "0.47.6"
local partners = {}
for _, item in ipairs(ns.LinksFrom("BagMate")) do partners[item.link.to] = true end
check(partners.AltGlance and partners.AuctionMate, "BagMate links to AltGlance and AuctionMate")
check(#ns.LinksFrom("AltGlance") >= 2 and #ns.LinksFrom("AuctionMate") >= 3, "AltGlance and AuctionMate link to each other")

-- Every link names addons in the list.
for _, link in ipairs(ns.LINKS) do
    check(ns.Entry(link.from) and ns.Entry(link.to), "the link " .. link.from .. " -> " .. link.to .. " names two of the addons")
end

-- Switching on and off: takes effect after a reload.
check(not ns.ReloadNeeded(), "nothing to reload yet")
ns.SetEnabled("RangeShade", false)
local state, _, willBe = ns.State("RangeShade")
check(state == "on" and willBe == false and ns.ReloadNeeded(), "turning one off waits for a reload")
ns.SetEnabled("RangeShade", true)
check(not ns.ReloadNeeded(), "turning it back on needs none")

-- Open.
check(ns.Open("JunkMate") and OPENED[#OPENED] == "JunkMate", "Open calls the addon's own window")
check(not ns.Open("MouseTip"), "an addon that's off can't be opened")

-- The window.
ns.ToggleWindow()
local window, tiles, footer = ns.Window()
local detail = window.detail
local function Tile(name) for _, tile in ipairs(tiles) do if tile.name == name then return tile end end end
local function Press(name) local tile = Tile(name); tile.__scripts.OnClick(tile) end
check(window:IsShown() and #tiles == 18 and #window.heads == 3 and window.most == 6, "the window shows all eighteen addons, six in each of three columns")
for _, entry in ipairs(ns.ADDONS) do
    check(entry.group and entry.short and #entry.short <= 32, entry.name .. " has a column and a few words: " .. tostring(entry.short))
end
check(Tile("ChatMate").title:GetText() == "ChatMate Forever" and Tile("ChatMate").state:GetText() == "", "a tile that is on just has its name and words")
Press("JunkMate")
check(detail.title:GetText():find("JunkMate", 1, true) and detail.open:IsShown() and detail.toggle.label:GetText() == "Turn off" and not detail.missing:IsShown(),
    "choosing JunkMate explains it below, with Open and Turn off")
check(detail.links[1]:GetText():find("+ With SwiftQuest", 1, true) and detail.links[3]:IsShown() and not detail.links[4]:IsShown(), "and what it adds with the others, no more")
check(Tile("JunkMate").mark:IsShown() and not Tile("ChatMate").mark:IsShown(), "its tile is marked")
window.SmartNavigationOnSelect(window, Tile("GatherLog"))
check(detail.title:GetText():find("GatherLog", 1, true), "the controller's cursor arriving on a tile explains it, without a press")
window.SmartNavigationOnSelect(window, detail.open)
check(detail.title:GetText():find("GatherLog", 1, true), "and going to its buttons keeps it")
Press("ZoomPad")
check(Tile("ZoomPad").state:GetText() == "Not installed" and detail.missing:IsShown() and not detail.toggle:IsShown() and not detail.open:IsShown(), "a missing addon says so, with no buttons")
Press("JunkMate")
do
    local opened = #OPENED
    detail.open.__scripts.OnClick(detail.open)
    check(#OPENED == opened + 1 and OPENED[#OPENED] == "JunkMate" and not window:IsShown(), "Open opens it, and the Toolkit gets out of the way")
    ns.ToggleWindow()
end
check(not footer.reload:IsShown(), "no reload button until something is switched")
detail.toggle.__scripts.OnClick(detail.toggle)
check(Tile("JunkMate").state:GetText() == "Off after reload" and footer.reload:IsShown() and detail.toggle.label:GetText() == "Turn on", "switching shows Off after reload and a reload button")
footer.reload.__scripts.OnClick(footer.reload)
check(not RELOADED and ns.ReloadCard():IsShown() and not window:IsShown(), "which opens the reload card, and never reloads by itself")
ns.ReloadCard():Hide()
ns.ToggleWindow()
-- With a controller: A goes to the addon's buttons, B back to its tile.
do
    local was, on = SmartNavigation, InputUtil
    local at, sent = nil, nil
    InputUtil = { IsGamepadUIEnabled = function() return true end }
    SmartNavigation = { GetCurrentButton = function() return at end, RefreshButtonGroups = function() end,
        SetTargetButtonForFrame = function(_, _, button) sent = button end }
    Press("GatherLog")
    check(sent == detail.open or sent == detail.toggle, "A on a tile moves the cursor to its buttons")
    at = detail.toggle
    detail.toggle.GetParent = function() return window end
    check(window.padHints().close == "Back to the list" and window.padBack() and sent == Tile("GatherLog"), "B there goes back to the tile")
    at = Tile("GatherLog")
    check(window.padHints().close == "Close" and not window.padBack(), "B on a tile closes")
    detail.toggle.GetParent = nil
    SmartNavigation, InputUtil = was, on
end
ns.SetEnabled("JunkMate", true)

-- Slash commands.
before = #PRINTED
SlashCmdList.BIZZALSFOREVERTOOLKIT("check")
said = Said(before)
check(said:find("addons on", 1, true) and said:find("up to date", 1, true), "/bft check: " .. said)
SlashCmdList.BIZZALSFOREVERTOOLKIT("button")
check(ns.db.minimapButton == false, "/bft button hides the minimap button")
SlashCmdList.BIZZALSFOREVERTOOLKIT("button")
check(ns.db.minimapButton == true, "and shows it again")
SlashCmdList.BIZZALSFOREVERTOOLKIT("")
check(not window:IsShown(), "/bft closes the window when it's open")
BizzalsForeverToolkit_OnAddonCompartmentClick()
check(window:IsShown(), "the game's addon menu opens it")

-- The box below is as tall as the longest explanation needs, and stays so.
do
    window:Hide(); ns.ToggleWindow()
    local before3 = window.boxHeight
    detail.what.GetStringHeight = function() return 60 end
    window:Hide(); ns.ToggleWindow()
    local tall = window.boxHeight
    check(tall > before3, "long words make the box taller: " .. before3 .. " to " .. tall)
    Press("ZoomPad")
    check(window.boxHeight == tall, "and it keeps that height whichever addon is chosen")
    detail.what.GetStringHeight = nil
end

-- An addon switched off for this character alone: Turn on switches this
-- character's own setting on too, and the window says so truthfully.
do
    INSTALLED.ZoomPad = { "0.5.1", false, true }
    PER_CHARACTER["ZoomPad|Elowen"] = false
    local state, _, willBe = ns.State("ZoomPad")
    check(state == "off" and willBe == false, "off for this character, even though it's on for all: no 'on after reload' promise")
    ns.SetEnabled("ZoomPad", true)
    state, _, willBe = ns.State("ZoomPad")
    check(willBe == true and PER_CHARACTER["ZoomPad|Elowen"] == true and INSTALLED.ZoomPad[3] == true,
        "Turn on switches it on for all and for this character")
    ns.SetEnabled("ZoomPad", false)
    check(PER_CHARACTER["ZoomPad|Elowen"] == false and INSTALLED.ZoomPad[3] == false, "and Turn off both off")
end

-- The switch is saved, as the game's AddOns list does on Okay, and every
-- form of a Forever character's name is set.
do
    SAVED_ADDONS = 0
    INSTALLED.ZoomPad = { "0.5.1", false, false }
    ns.SetEnabled("ZoomPad", true)
    check(SAVED_ADDONS == 1, "switching saves the game's addon settings")
    check(PER_CHARACTER["ZoomPad|Elowen"] and PER_CHARACTER["ZoomPad|Elowen Stonefield"] and PER_CHARACTER["ZoomPad|Elowen-Stonefield"],
        "for every form of this character's name")
    local _, _, willBe = ns.State("ZoomPad")
    check(willBe == true and ns.db.switched.ZoomPad == true, "it will be on after the reload, and that's remembered")
    -- After the reload the game kept it off: chat says so, and where to change it.
    local before2 = #PRINTED
    ns.CheckSwitched()
    local said2 = table.concat(PRINTED, " | ", before2 + 1)
    check(said2:find("ZoomPad didn't come on after the reload", 1, true) and said2:find("AddOns list", 1, true),
        "if the game kept it off, chat says so after the reload: " .. said2)
    check(next(ns.db.switched) == nil, "and says it once")
    -- It did come on: nothing said.
    ns.SetEnabled("ZoomPad", true)
    INSTALLED.ZoomPad[2] = true
    before2 = #PRINTED
    ns.CheckSwitched()
    check(#PRINTED == before2, "when it came on, nothing is said")
    -- /bft debug.
    before2 = #PRINTED
    SlashCmdList.BIZZALSFOREVERTOOLKIT("debug zoompad")
    said2 = table.concat(PRINTED, " | ", before2 + 1)
    check(said2:find("ZoomPad: GetAddOnInfo", 1, true) and said2:find("Elowen Stonefield = ", 1, true), "/bft debug shows what the game reports: " .. said2)
end


-- The game's Options > AddOns page, and a key binding.
do
    check(SETTINGS.name == "Bizzal's Forever Toolkit" and SETTINGS.category, "the Toolkit has a page in Options > AddOns")
    local open = ns.settingsOpen
    check(open and open:GetText() == "Open the Toolkit's window", "with a button to open the window")
    local window = ns.Window()
    window:Hide()
    NOW = NOW + 5
    open.__scripts.PostClick(open, "LeftButton", true)
    check(window:IsShown(), "the button opens the window (after the game's own close button shuts Options)")
    open.__scripts.PostClick(open, "LeftButton", false)
    check(window:IsShown(), "the up half of the same press doesn't close it again")
    window:Hide()
    BizzalsForeverToolkit_ToggleWindow()
    check(window:IsShown() and BINDING_NAME_BIZZALSFOREVERTOOLKIT_OPEN == "Open Bizzal's Forever Toolkit", "the key binding opens it")
    local h = assert(io.open(ADDON_DIR .. "/Bindings.xml", "r")); local xml = h:read("*a"); h:close()
    check(xml:find('name="BIZZALSFOREVERTOOLKIT_OPEN"', 1, true) and xml:find("BizzalsForeverToolkit_ToggleWindow()", 1, true),
        "Bindings.xml lists it")
end

-- /bft help names the errors command once.
do
    local before2 = #PRINTED
    SlashCmdList.BIZZALSFOREVERTOOLKIT("help")
    local count = 0
    for index = before2 + 1, #PRINTED do
        if tostring(PRINTED[index]):find("errors", 1, true) then count = count + 1 end
    end
    check(count == 1, "/bft help lists the errors command once, not twice (" .. count .. ")")
end

-- The window remembers where you put it.
do
    local window = ns.Window()
    window.GetPoint = function() return "TOPLEFT", UIParent, "TOPLEFT", 40, -60 end
    window.__scripts.OnDragStop(window)
    local saved = ns.db.windowPoint
    check(saved and saved[1] == "TOPLEFT" and saved[3] == 40 and saved[4] == -60, "dragging the window saves where it is")
    -- A fresh copy (a new session) opens it there.
    local mark, slash = #Frames(), SlashCmdList.BIZZALSFOREVERTOOLKIT
    local ns2 = LoadAddon(ADDON_DIR, "BizzalsForeverToolkit")
    ns2.db = { minimapButton = true, windowPoint = { "TOPLEFT", "TOPLEFT", 40, -60 } }
    ns2.ToggleWindow()
    local point = ns2.Window().__point
    check(point[1] == "TOPLEFT" and point[3] == "TOPLEFT" and point[4] == 40 and point[5] == -60, "and it opens there next time")
    -- That second copy is done with: it hears no more events, and /bft is the first one's again.
    SlashCmdList.BIZZALSFOREVERTOOLKIT = slash
    for index = mark + 1, #Frames() do Frames()[index].__events = {} end
end

-- B closes the error-copy window.
do
    ns.ShowErrorCopy()
    local copy = _G.BizzalsForeverToolkitErrorCopy
    check(copy and copy:IsShown() and copy.padCloseName, "the error-copy window opens, with a B-to-close button")
    copy.__scripts.OnShow(copy)
    local bound = OVERRIDES.PAD2
    check(bound and bound.action == "CLICK " .. copy.padCloseName .. ":LeftButton", "B is bound to closing it while it's open")
    copy.padClose.__scripts.OnClick(copy.padClose)
    check(not copy:IsShown(), "pressing B closes it")
    copy.__scripts.OnHide(copy)
    check(OVERRIDES.PAD2 == nil, "and B gets its usual job back")
end

-- The Controller check.
do
    local PAD = false
    InputUtil = { IsGamepadUIEnabled = function() return PAD end }
    GetBuildInfo = function() return BUILD or "1.60.1" end
    INSTALLED.ZoomPad = nil
    for _, name in ipairs({ "GatherLog", "BagMate", "SessionRecap", "MailMate" }) do
        _G[name .. "_OnAddonCompartmentClick"] = function() OPENED[#OPENED + 1] = name end
    end
    Fire("PLAYER_ENTERING_WORLD", true, false)   -- as at every login
    local main = ns.Window()
    if not main:IsShown() then ns.ToggleWindow() end
    local _, _, foot = ns.Window()
    foot.check.__scripts.OnClick(foot.check)
    local page, list, card = ns.CheckPage()
    check(page:IsShown() and not main:IsShown() and list:IsShown() and not card:IsShown(), "Controller check in the window opens the page, on its list")
    -- B closes both windows wherever the controller's cursor is (typed test on
    -- the Legion Go, 28 Dec 2026: the cursor was elsewhere and B did nothing).
    page.__scripts.OnShow(page)   -- (the pretend game doesn't run these itself)
    check(OVERRIDES.PAD2 and OVERRIDES.PAD2.owner == page, "B is borrowed for the page while it is open")
    page:Hide(); page.__scripts.OnHide(page)
    check(OVERRIDES.PAD2 == nil, "and handed back when it closes")
    ns.ToggleWindow(); main.__scripts.OnShow(main)
    check(OVERRIDES.PAD2 and OVERRIDES.PAD2.owner == main and OVERRIDES.PAD2.action:find("PadClose", 1, true), "the Toolkit's window borrows B too")
    main.padClose.__scripts.OnClick(main.padClose); main.__scripts.OnHide(main)
    check(not main:IsShown() and OVERRIDES.PAD2 == nil, "and B closes it")
    ns.OpenCheck(true)
    check(#ns.CheckTests() == 8, "with everything on, all eight tests are offered")
    check(list.lead:GetText():find("controller isn't in use", 1, true), "without a controller it says to pick it up first")
    check(list.notes:GetText():find("hasn't blocked anything", 1, true), "nothing blocked: it says so")
    PAD = true
    ns.RefreshCheck()
    check(not list.lead:GetText():find("isn't in use", 1, true) and list.lead:GetText():find("0 of 8 done", 1, true), "with one, how many are done: " .. list.lead:GetText())

    local watch
    for _, f in ipairs(Frames()) do
        if f.__scripts.OnUpdate and ns.CheckRunning and f.__shown == false and not f.__name and not f.__point then watch = watch or f end
    end
    -- Pretends `seconds` go by, looking as often as the game would.
    local function Pass(seconds)
        for _ = 1, math.ceil(seconds / 0.25) do
            for _, f in ipairs(Frames()) do
                if f.__isCheckWatch and f.__shown then f.__scripts.OnUpdate(f, 0.25) end
            end
        end
    end
    check(watch, "(the test's watcher is asleep while no test runs)")
    watch.__isCheckWatch = true

    -- A test from start to finish.
    list.go.__scripts.OnClick(list.go)
    check(card:IsShown() and not list:IsShown() and card.title:GetText() == "An addon's window" and card.text:GetText():find("AltGlance opens", 1, true),
        "Start shows the first test's steps: " .. card.text:GetText())
    AltGlanceWindow = CreateFrame("Frame", "AltGlanceWindow")
    local opened = #OPENED
    card.main.__scripts.OnClick(card.main)
    check(not page:IsShown() and OPENED[#OPENED] == "AltGlance" and #OPENED == opened + 1, "Start puts the page away and opens the addon")
    GamepadMode = { FrameControlsManager = { isUIFocused = true, focusedFrame = AltGlanceWindow } }
    AltGlanceWindow.GetName = function() return "AltGlanceWindow" end
    Pass(1); GamepadMode.FrameControlsManager.isUIFocused = false
    Pass(19)
    check(not page:IsShown(), "it stays away as long as that window is open")
    AltGlanceWindow:Hide()
    Pass(3)
    check(not page:IsShown(), "and for a few seconds after, to try the buttons")
    Pass(4)
    check(page:IsShown() and card:IsShown() and card.text:GetText():find("Did it all work", 1, true), "then comes back by itself and asks")
    check(not watch.__shown and ns.db.check.running == nil, "and stops watching")
    card.main.__scripts.OnClick(card.main)
    check(list:IsShown() and list.rows[1].state:GetText() == "Works" and list.lead:GetText():find("1 of 8", 1, true), "Yes marks it as working")
    check(ns.db.check.results.window.cursor == "AltGlanceWindow, put away", "the result keeps where the cursor was: " .. tostring(ns.db.check.results.window.cursor))
    GamepadMode = nil
    check(list.go.label:GetText() == "Next: GatherLog's Show on map", "and offers the next one: " .. list.go.label:GetText())

    -- The map test only counts if the map was open.
    GatherLogWindow = CreateFrame("Frame", "GatherLogWindow")
    WorldMapFrame:Hide()
    list.go.__scripts.OnClick(list.go); card.main.__scripts.OnClick(card.main)
    Pass(1); GatherLogWindow:Hide(); Pass(7)
    check(page:IsShown() and card.warn:GetText():find("map didn't open", 1, true) and card.main.label:GetText() == "Start", "closed without the map: it doesn't count, and says why")
    GatherLogWindow:Show(); card.main.__scripts.OnClick(card.main)
    Pass(1); WorldMapFrame:Show(); Pass(1)
    -- The game blocks something in the middle.
    local before2 = #PRINTED
    Fire("ADDON_ACTION_BLOCKED", "GatherLog", "UseAction()")
    Fire("ADDON_ACTION_BLOCKED", "GatherLog", "UseAction()")
    Fire("ADDON_ACTION_BLOCKED", "SomebodyElse", "UseAction()")
    check(#PRINTED == before2 + 1 and PRINTED[#PRINTED]:find("The game stopped GatherLog", 1, true), "with a controller, chat says so once: " .. PRINTED[#PRINTED])
    check(#ns.db.check.notes == 1 and ns.db.check.notes[1].count == 2 and ns.db.check.notes[1].version == "0.27.1", "noted once, counted twice; other people's addons are left alone")
    WorldMapFrame:Hide(); GatherLogWindow:Hide()
    IN_COMBAT = true; Pass(8)
    check(not page:IsShown(), "it never comes up in a fight")
    IN_COMBAT = false; Pass(1)
    check(page:IsShown() and card.warn:GetText():find("blocked something of GatherLog's", 1, true), "after it, the page says the game blocked something")
    card.other.__scripts.OnClick(card.other)
    check(card.main.label:GetText() == "Reload now" and ns.CheckState(ns.CheckTests()[2]) == "stopped", "No: noted, with Reload as the main button")
    check(page.padBack() == true and list:IsShown() and page.padBack() == false, "B goes back to the list first, then closes")
    check(list.rows[2].state:GetText() == "Didn't all work" and list.notes:GetText():find("GatherLog: blocked 2 times", 1, true), "the list shows both: " .. list.notes:GetText())

    -- The report.
    local report = ns.ErrorText()
    check(report:find("GatherLog 0.27.1: UseAction() (controller)", 1, true) and report:find("GatherLog's Show on map: Didn't all work", 1, true), "the bug report has the notes and the results")
    check(not report:find("Elowen", 1, true), "and no character's name")

    -- Talents open at level 10: before that the test waits.
    do
        local level, talents, index = UnitLevel, nil, nil
        for i, test in ipairs(ns.CheckTests()) do if test.id == "talents" then talents, index = test, i end end
        UnitLevel = function() return 6 end
        ns.RefreshCheck()
        check(ns.CheckTooEarly(talents) and list.rows[index].state:GetText() == "From level 10" and not list.rows[index].button:IsShown()
            and list.lead:GetText():find("of 7 done", 1, true), "level 6: the talents test says when, and isn't counted: " .. list.lead:GetText())
        local results = ns.db.check.results
        ns.db.check.results = {}
        for _, test in ipairs(ns.CheckTests()) do if test.id ~= "talents" then ns.AnswerCheck(test, true) end end
        check(ns.NextCheck() == nil, "nor offered as the next one")
        ns.db.check.results = results
        UnitLevel = function() return 10 end
        ns.RefreshCheck()
        check(not ns.CheckTooEarly(talents) and list.rows[index].button:IsShown() and list.lead:GetText():find("of 8 done", 1, true), "level 10: it is")
        UnitLevel = level
    end

    -- After an update of the addon, or of the game.
    INSTALLED.GatherLog[1] = "0.33.0"
    ns.RefreshCheck()
    check(list.rows[2].state:GetText() == "Updated: test again" and list.notes:GetText():find("older version", 1, true), "an updated addon is to be tested again, and its note says it's from an older version")
    BUILD = "1.60.2"
    check(ns.CheckState(ns.CheckTests()[1]) == "again", "so is everything after a game patch")
    BUILD = nil

    -- A window that never opens; a test you walk away from; tests away from here.
    AltGlanceWindow:Hide()
    ns.StartCheck(ns.CheckTests()[1]); Pass(9)
    check(page:IsShown() and card.warn:GetText():find("AltGlance didn't open", 1, true), "if the window doesn't open, the page comes back and says so")
    MailFrame = CreateFrame("Frame", "MailFrame"); MailFrame:Hide()
    local mail
    for _, test in ipairs(ns.CheckTests()) do if test.id == "mail" then mail = test end end
    ns.StartCheck(mail); Pass(120)
    check(not page:IsShown() and ns.CheckRunning(), "a mailbox test waits until you get there")
    SlashCmdList.BIZZALSFOREVERTOOLKIT("pad")
    check(page:IsShown() and list:IsShown() and not ns.CheckRunning(), "/bft pad in the middle calls the test off")
    IN_COMBAT = true
    ns.StartCheck(mail)
    check(not ns.CheckRunning() and PRINTED[#PRINTED]:find("Not in a fight", 1, true), "no test starts in a fight")
    IN_COMBAT = false

    -- A /reload in the middle of a test: it asks about it. A login doesn't.
    local function Session(reload)
        local ns3 = LoadAddon(ADDON_DIR, "BizzalsForeverToolkit")
        BizzalsForeverToolkitDB.check.running = { id = "bags", at = time() }
        AFTERS = {}
        Fire("ADDON_LOADED", "BizzalsForeverToolkit")
        Fire("PLAYER_ENTERING_WORLD", not reload, reload)
        for _, fn in ipairs(AFTERS) do fn() end
        AFTERS = {}
        return ns3.CheckPage()
    end
    local page3, _, card3 = Session(true)
    check(page3 and page3:IsShown() and card3.title:GetText() == "Your bags" and card3.warn:GetText():find("reloaded during this test", 1, true), "after a /reload mid-test, the page asks about that test")
    check(Session(false) == nil, "after an ordinary login it stays shut")

    -- Only what you have on.
    INSTALLED.BagMate[2] = false
    check(#ns.CheckTests() == 7, "with BagMate off, its bags test is left out, and Options is tested with another addon")
    INSTALLED.BagMate[2] = true

    -- Start over asks twice.
    list.clear.__scripts.OnClick(list.clear)
    check(#ns.db.check.notes == 1 and list.clear.label:GetText() == "Press again", "Start over wants a second press")
    list.clear.__scripts.OnClick(list.clear)
    check(#ns.db.check.notes == 0 and ns.NextCheck() == ns.CheckTests()[1], "then clears the notes and results")
end

-- What should I do next?
assert(loadfile(ADDON_DIR .. "/tests/test_next.lua"))(ns)

-- Quick start
assert(loadfile(ADDON_DIR .. "/tests/test_quick.lua"))(ns)

-- What a controller can't do is said, with what to do instead.
do
    local was = ns.PadHints.PadUI
    local function Pad(on) ns.PadHints.PadUI = function() return on end end
    Pad(true); ns.ShowErrorCopy()
    local copy, focus = _G.BizzalsForeverToolkitErrorCopy, 0
    copy.box.SetFocus = function() focus = focus + 1 end
    ns.ShowErrorCopy()
    check(copy.how:GetText():find("takes a keyboard", 1, true) and copy.how:GetText():find("screenshot", 1, true) and focus == 0,
        "controller: the bug report page says copying takes a keyboard, and doesn't open one over itself")
    Pad(false); ns.ShowErrorCopy()
    check(copy.how:GetText():find("Press Ctrl+C", 1, true) and focus == 1, "mouse: the bug report page as before")
    copy:Hide()
    ns.PadHints.PadUI = was
end
