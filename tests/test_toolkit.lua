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
UnitName = function(unit) if unit == "player" then return "Shannbizz", "Wolfbane" end end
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
local window, blocks, footer = ns.Window()
check(window:IsShown() and #blocks == 18, "the window shows all eighteen addons")
do
    local chat
    for _, block in ipairs(blocks) do if block.name == "ChatMate" then chat = block end end
    check(chat and chat.state:GetText() == "On" and chat.open:IsShown() and ns.Title("ChatMate") == "ChatMate Forever", "ChatMate has its row, with Open")
end
local junk
for _, block in ipairs(blocks) do if block.name == "JunkMate" then junk = block end end
check(junk.state:GetText() == "On" and junk.open:IsShown() and junk.toggle.label:GetText() == "Turn off",
    "JunkMate's row: On, Open, Turn off")
check(#junk.links == 3 and junk.links[1]:GetText():find("+ With SwiftQuest", 1, true), "and what it adds with the others: " .. tostring(junk.links[1]:GetText()))
local zoom
for _, block in ipairs(blocks) do if block.name == "ZoomPad" then zoom = block end end
check(zoom.state:GetText() == "Not installed" and not zoom.toggle:IsShown() and not zoom.open:IsShown(), "a missing addon says so, with no buttons")
check(not footer.reload:IsShown(), "no reload button until something is switched")
junk.toggle.__scripts.OnClick(junk.toggle)
check(junk.state:GetText() == "Off after reload" and footer.reload:IsShown(), "switching shows Off after reload and a reload button")
footer.reload.__scripts.OnClick(footer.reload)
check(RELOADED, "which reloads")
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

-- Long lines wrap: a block grows to fit its text, and the window with it.
do
    local _, blocks2 = ns.Window()
    local junk2
    for _, block in ipairs(blocks2) do if block.name == "JunkMate" then junk2 = block end end
    local short = junk2.height
    local windowBefore = window.laidOut
    junk2.what.GetStringHeight = function() return 24 end   -- two lines
    ns.RefreshWindow()
    check(junk2.height == short + 12, "a description on two lines makes its block taller: " .. short .. " to " .. junk2.height)
    check(window.laidOut > windowBefore, "and the window too")
    junk2.what.GetStringHeight = nil
    ns.RefreshWindow()
    check(junk2.height == short, "and back when it fits on one")
end

-- An addon switched off for this character alone: Turn on switches this
-- character's own setting on too, and the window says so truthfully.
do
    INSTALLED.ZoomPad = { "0.5.1", false, true }
    PER_CHARACTER["ZoomPad|Shannbizz"] = false
    local state, _, willBe = ns.State("ZoomPad")
    check(state == "off" and willBe == false, "off for this character, even though it's on for all: no 'on after reload' promise")
    ns.SetEnabled("ZoomPad", true)
    state, _, willBe = ns.State("ZoomPad")
    check(willBe == true and PER_CHARACTER["ZoomPad|Shannbizz"] == true and INSTALLED.ZoomPad[3] == true,
        "Turn on switches it on for all and for this character")
    ns.SetEnabled("ZoomPad", false)
    check(PER_CHARACTER["ZoomPad|Shannbizz"] == false and INSTALLED.ZoomPad[3] == false, "and Turn off both off")
end

-- The switch is saved, as the game's AddOns list does on Okay, and every
-- form of a Forever character's name is set.
do
    SAVED_ADDONS = 0
    INSTALLED.ZoomPad = { "0.5.1", false, false }
    ns.SetEnabled("ZoomPad", true)
    check(SAVED_ADDONS == 1, "switching saves the game's addon settings")
    check(PER_CHARACTER["ZoomPad|Shannbizz"] and PER_CHARACTER["ZoomPad|Shannbizz Wolfbane"] and PER_CHARACTER["ZoomPad|Shannbizz-Wolfbane"],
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
    check(said2:find("ZoomPad: GetAddOnInfo", 1, true) and said2:find("Shannbizz Wolfbane = ", 1, true), "/bft debug shows what the game reports: " .. said2)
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
    local ns2 = LoadAddon(ADDON_DIR, "BizzalsForeverToolkit")
    ns2.db = { minimapButton = true, windowPoint = { "TOPLEFT", "TOPLEFT", 40, -60 } }
    ns2.ToggleWindow()
    local point = ns2.Window().__point
    check(point[1] == "TOPLEFT" and point[3] == "TOPLEFT" and point[4] == 40 and point[5] == -60, "and it opens there next time")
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
