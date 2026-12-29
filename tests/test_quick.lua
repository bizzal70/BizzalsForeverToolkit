-- Quick start (Quick.lua), run after test_next.lua.
local ns = ...
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local was = INSTALLED
local function Fresh()
    INSTALLED = {}
    for _, entry in ipairs(ns.ADDONS) do INSTALLED[entry.name] = { "9.0", true, true } end
end
Fresh()
PER_CHARACTER = {}
ns.db.quick, ns.db.switched = nil, nil

-- Every addon has a place in it, and only real ones are named.
local placed = {}
for _, name in ipairs(ns.QUICK_ALWAYS) do placed[name] = true end
for _, pick in ipairs(ns.QUICK_PICKS) do check(pick.what and #pick.what <= 66, pick.text .. " says what you get: " .. tostring(pick.what)) end
for _, pick in ipairs(ns.QUICK_PICKS) do for _, name in ipairs(pick.addons) do placed[name] = true end end
for _, entry in ipairs(ns.ADDONS) do check(placed[entry.name], entry.name .. " has a place in the quick start"); placed[entry.name] = nil end
check(next(placed) == nil, "and it names no addon that isn't ours")

-- Someone who already had the Toolkit isn't asked.
ns.db.fresh = nil
check(not ns.QuickOffered(), "not offered to someone who had the Toolkit already")

InputUtil = { IsGamepadUIEnabled = function() return true end }
ns.ToggleQuick(true)
local page, rows = ns.QuickPage()
local function Click(id) for _, row in ipairs(rows) do if row.pick.id == id then row.__scripts.OnClick(row) end end end
check(page:IsShown() and page.result:GetText():find("set up this way now", 1, true) and page.use.label:GetText() == "Save changes",
    "everything ticked with everything on: nothing to change")
RELOADED = false
page.use.__scripts.OnClick(page.use)
check(not RELOADED and not page:IsShown() and ns.NextPage():IsShown(), "saving no change needs no reload, and goes on to what to do next")
ns.NextPage():Hide()

ns.db.quick = nil
ns.ToggleQuick(true)
Click("gather"); Click("trade")
check(page.result:GetText():find("Turns off:|r AuctionMate, GatherLog.", 1, true), "it says what goes off, and keeps AltGlance for several characters: " .. page.result:GetText())
check(ns.State("GatherLog") == "on" and select(3, ns.State("GatherLog")), "and nothing happens yet")
page:Hide()
check(select(3, ns.State("GatherLog")), "closing it changes nothing")
ns.ToggleQuick(true)
check(rows[3].tick:IsShown(), "and an unsaved choice isn't kept")
Click("gather"); Click("trade"); Click("alts")
page.use.__scripts.OnClick(page.use)
check(ns.ReloadCard():IsShown() and not RELOADED and ns.ReloadCard().text:GetText():find("Your choices are saved.", 1, true) and not select(3, ns.State("GatherLog")) and not select(3, ns.State("AltGlance")) and select(3, ns.State("BagMate")), "Save turns them off, and leaves the rest")

-- The game after the reload.
local function Reloaded() for _, name in ipairs({ "GatherLog", "AuctionMate", "AltGlance" }) do
    local on = INSTALLED[name][3]; INSTALLED[name][2] = on; end end
Reloaded()
local before = #PRINTED
ns.TellQuick(); ns.TellQuick()
check(#PRINTED == before + 1 and PRINTED[#PRINTED]:find("15 of 18 addons on, 3 off", 1, true), "after the reload chat says so, once: " .. PRINTED[#PRINTED])
ns.ToggleQuick(true)
check(not rows[3].tick:IsShown() and not rows[4].tick:IsShown() and rows[1].tick:IsShown(), "the ticks show how it is now")
RELOADED = false
Click("gather")
check(page.result:GetText():find("Turns on:|r GatherLog.", 1, true), "ticking it again says what comes back")
page.use.__scripts.OnClick(page.use)
check(ns.ReloadCard():IsShown() and not RELOADED and INSTALLED.GatherLog[3] and not INSTALLED.AuctionMate[3], "and Save changes brings back just that")
Reloaded()
-- Switched by hand in the window since: the ticks follow.
ns.SetEnabled("AuctionMate", true); ns.SetEnabled("AltGlance", true); Reloaded()
ns.ToggleQuick(true)
check(rows[4].tick:IsShown() and rows[5].tick:IsShown() and page.result:GetText():find("set up this way now", 1, true), "addons switched by hand show in the ticks")
page:Hide()
INSTALLED.ZoomPad = nil
ns.ToggleQuick(true)
check(page:IsShown(), "an addon gone since is no trouble")
page:Hide()

-- The reload card: the game's own button, Y bound to it, and never in a fight.
do
    local card, bound = ns.ReloadCard(), {}
    card:Hide()
    local was = { SetOverrideBindingClick, ClearOverrideBindings, GetBindingAction }
    SetOverrideBindingClick = function(_, _, key, name) bound[key] = name end
    ClearOverrideBindings = function() bound = {} end
    GetBindingAction = function(key) return bound[key] and "CLICK " .. bound[key] .. ":LeftButton" or "" end
    ns.AskReload()
    check(bound.PAD4 == card.go:GetName() and card.go:GetName():match("^%w+Go$"), "Y goes straight to the game's button, by a name our other addons leave alone")
    check(card.go.__scripts.OnClick == nil, "and that button runs nothing of ours")
    bound = {}
    card.__scripts.OnUpdate(card, 1)
    check(bound.PAD4 == card.go:GetName(), "taken by the game's menus, Y comes back")
    card.__scripts.OnEvent(card, "PLAYER_REGEN_DISABLED")
    check(not card:IsShown(), "a fight closes the card")
    card.__scripts.OnHide(card)
    check(not bound.PAD4, "and Y is let go")
    IN_COMBAT = true
    ns.AskReload("Saved.")
    check(not card:IsShown() and PRINTED[#PRINTED]:find("/reload after the fight", 1, true), "in a fight chat says what to do instead")
    IN_COMBAT = false
    SetOverrideBindingClick, ClearOverrideBindings, GetBindingAction = was[1], was[2], was[3]
end

-- Without a controller its row starts unticked.
InputUtil = nil
ns.db.quick, ns.db.fresh = nil, true
ns.ToggleQuick(true)
check(not rows[6].tick:IsShown() and page.result:GetText():find("GamepadMacros", 1, true), "no controller in hand: that one starts unticked")
page:Hide()
ns.db.fresh = nil

-- Only some of the addons installed.
INSTALLED = { SwiftQuest = { "9.0", true, true }, JunkMate = { "9.0", true, true } }
PER_CHARACTER, ns.db.quick, ns.db.switched = {}, nil, nil
ns.db.fresh = true
ns.ToggleQuick(true)
local words = page.result:GetText()
check(words:find("Always on: JunkMate.", 1, true), "only the installed ones are called on: " .. words)
check(words:find("Not installed:|r", 1, true) and words:find("CurseForge app", 1, true) and words:find("MacroKit", 1, true), "it says what isn't installed, and where to get it")
check(rows[1].tick:IsShown() and not rows[3].tick:IsShown() and not rows[3].box:IsShown() and rows[3].what:GetText():find("Not installed: GatherLog", 1, true) and rows[3].padDoes() == "Not installed", "a choice with none of its addons can't be ticked, and says why")
Click("gather")
check(not rows[3].tick:IsShown(), "a press on it does nothing")
page:Hide()
INSTALLED = {}
check(not ns.QuickOffered() and not ns.AnyInstalled(), "the Toolkit alone: not offered")
ns.db.fresh = nil

-- A new install: /bft opens it the first time, and the next page offers it.
Fresh()
local mark, slash, db = #Frames(), SlashCmdList.BIZZALSFOREVERTOOLKIT, BizzalsForeverToolkitDB
BizzalsForeverToolkitDB = nil
local new = LoadAddon(ADDON_DIR, "BizzalsForeverToolkit")
for index = 1, mark do Frames()[index].__heldEvents = Frames()[index].__events; Frames()[index].__events = {} end
Fire("ADDON_LOADED", "BizzalsForeverToolkit")
check(new.db.fresh and new.QuickOffered(), "a new install is offered the quick start")
local offered = false
for _, step in ipairs(new.NextSteps()) do if step.id == "quick" and step.button == "Quick start" then offered = true end end
check(offered, "on the next page too")
SlashCmdList.BIZZALSFOREVERTOOLKIT("")
check(new.QuickPage() and new.QuickPage():IsShown() and not new.WindowShown(), "the first /bft opens it")
new.QuickPage():Hide()
SlashCmdList.BIZZALSFOREVERTOOLKIT("")
check(new.WindowShown(), "after that /bft is the window again")
for index = mark + 1, #Frames() do Frames()[index].__events = {} end
for index = 1, mark do Frames()[index].__events = Frames()[index].__heldEvents end
SlashCmdList.BIZZALSFOREVERTOOLKIT, BizzalsForeverToolkitDB = slash, db
INSTALLED = was
