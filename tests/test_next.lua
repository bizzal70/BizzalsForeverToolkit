-- "What should I do next?" (Next.lua), run after test_toolkit.lua's setup.
local ns = ...
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Later() local list = AFTERS; AFTERS = {}; for _, fn in ipairs(list) do fn() end end
local function Find(id) for index, step in ipairs(ns.NextSteps()) do if step.id == id then return step, index end end end
local function Ids() local t = {} for _, step in ipairs(ns.NextSteps()) do t[#t + 1] = step.id end return table.concat(t, " ") end

-- With the Toolkit alone, on a brand new character.
local was = INSTALLED
INSTALLED = { BizzalsForeverToolkit = { "0.10.0", true, true } }
WORN, BAG, MAIL, POINTS, LEVEL = {}, {}, false, 0, 5
UnitLevel = function() return LEVEL end
GetInventoryItemDurability = function(slot) if WORN[slot] then return WORN[slot], 100 end end
HasNewMail = function() return MAIL end
C_Container = { GetContainerNumSlots = function(bag) return bag == 0 and 16 or 0 end, GetContainerItemInfo = function(_, slot) return BAG[slot] end }
C_ClassTalents = { GetActiveConfigID = function() return 1 end }
C_Traits = { GetConfigInfo = function() return { treeIDs = { 7 } } end, GetTreeCurrencyInfo = function() return { { quantity = POINTS } } end }
Enum = Enum or {}
BizzalsForeverToolkitCharDB = { trainer = { level = 5, when = 0, list = {} } }
check(#ns.NextSteps() == 0, "nothing waiting: an empty list")
ns.ToggleNext()
local page, rows = ns.NextPage()
check(page:IsShown() and page.lead:GetText():find("all caught up", 1, true) and not rows[1]:IsShown(), "and the page says so")

WORN = { [1] = 90, [5] = 40 }
check(Ids() == "repair" and Find("repair").why:find("40%% left"), "gear at 40%: repair")
MAIL, POINTS = true, 2
check(Ids() == "talent mail repair", "talent points and mail come before a repair that can wait: " .. Ids())
WORN[5] = 0
check(Ids() == "repair talent mail" and Find("repair").text:find("broken", 1, true), "a broken piece comes first")
check(Find("talent").text == "Spend 2 talent points" and not Find("talent").button, "without TalentMate: no button that opens nothing")
WORN = {}

-- The trainer: read at a visit, remembered for this character.
C_Trainer = { GetTrainerType = function() return TRAINER end }
Enum.TrainerType = { General = 0, Tradeskills = 2, Pet = 3 }
TRAINER, SERVICES, SUBTITLE = 0, {}, "Warlock Trainer"
IsTradeskillTrainer = function() return TRAINER == 2 end
GetNumTrainerServices = function() return #SERVICES end
GetTrainerServiceInfo = function(index) local s = SERVICES[index]; return s[1], s[2], 1, s[3], s[4] or "" end
GetTrainerServiceCost = function(index) return SERVICES[index][5] or 0 end
UnitClass = function() return "Warlock", "WARLOCK" end
C_TooltipInfo = { GetUnit = function() return { lines = { { leftText = "Someone" }, { leftText = SUBTITLE } } } end }
local function Visit() Fire("TRAINER_SHOW"); Later() end
LEVEL = 10
BizzalsForeverToolkitCharDB = nil
POINTS, MAIL = 0, false
check(ns.NextSteps()[1].id == "visit", "never seen a trainer: it says to visit one, not that all is well")
SERVICES, SUBTITLE = { { "Riding", "unavailable", 40 } }, "Riding Trainer"
Visit(); Fire("TRAINER_CLOSED")
check(Find("visit"), "a riding trainer isn't yours")
TRAINER = 2; Visit(); Fire("TRAINER_CLOSED"); TRAINER = 0
check(Find("visit"), "nor is a profession trainer")
SUBTITLE = "Warlock Trainer"
SERVICES = { { "Drain Soul", "available", 10, nil, 300 }, { "Immolate", "available", 10, "Rank 2", 250 }, { "Talent Thing", "unavailable", 10 },
    { "Drain Life", "unavailable", 14 }, { "Fear", "unavailable", 12, "Rank 2", 500 } }
Visit()
check(Find("train").text == "Learn 2 spells from your class trainer" and Find("train").why == "Drain Soul, Immolate (Rank 2). 5s 50c in all." and not Find("visit"),
    "after a visit: what can be learned, and what it costs: " .. Find("train").why)
table.remove(SERVICES, 1); table.remove(SERVICES, 1)
Fire("TRAINER_UPDATE"); Later()
local _, fine = ns.NextSteps()
check(not Find("train") and fine:find("next spell at level 12 (Fear)", 1, true), "learned: gone from the list, and it says what comes next: " .. fine)
GetNumTrainerServices = function() return 0 end
Fire("TRAINER_CLOSED"); Later()
GetNumTrainerServices = function() return #SERVICES end
check(select(3, ns.TrainerNews()) and #BizzalsForeverToolkitCharDB.trainer.list == 3, "closing the trainer's window loses nothing")
do
    local mine = SERVICES
    SERVICES, SUBTITLE = {}, "Demon Trainer"
    for index = 1, 8 do SERVICES[index] = { "Firebolt", "available", 1, "Rank " .. index + 1 } end
    Visit(); Fire("TRAINER_CLOSED")
    check(not Find("train") and #BizzalsForeverToolkitCharDB.trainer.list == 3, "a demon trainer's long list doesn't replace your own trainer's")
    SERVICES, SUBTITLE = mine, "Some other words"
    BizzalsForeverToolkitCharDB.trainer.when = -1
    Visit(); Fire("TRAINER_CLOSED")
    check(BizzalsForeverToolkitCharDB.trainer.when ~= -1, "your own trainer is known by the spells too, when the words don't name your class")
end
LEVEL = 12
check(Find("train").why:find("^Fear %(Rank 2%)"), "at level 12, without another visit, Fear is due; one that waits for a talent is not promised")
LEVEL = 10
ns.RefreshNext()
check(page.lead:GetText():find("caught up", 1, true) and page.fine:GetText():find("no talent points left to spend", 1, true), "caught up says what was checked: " .. page.fine:GetText())
for slot = 1, 5 do BAG[slot] = { quality = 0, hyperlink = "|Hitem:1|h[Tooth]|h", itemID = 1 } end
check(Find("bags").text == "Sell your grey items" and Find("bags").why:find("5 grey items", 1, true), "five greys: sell them")
BAG[5].hasNoValue = true
check(not Find("bags"), "four a vendor buys: not worth a line")
for slot = 1, 16 do BAG[slot] = { quality = 1, hyperlink = "|Hitem:2|h[Cloth]|h", itemID = 2 } end
check(Find("bags").text == "Make room: your bags are full", "full bags are said")
BAG = {}
local secret = {}
issecretvalue = function(v) return v == secret end
WORN = { [1] = secret }
check(pcall(ns.NextSteps) and not Find("repair"), "a value the game keeps secret is left alone")
WORN, issecretvalue = {}, nil
C_Traits.GetTreeCurrencyInfo = nil
check(pcall(ns.NextSteps), "a missing game function breaks nothing")
C_Traits.GetTreeCurrencyInfo = function() return { { quantity = POINTS } } end

-- With the others there.
POINTS, MAIL = 2, true
for _, name in ipairs({ "SwiftQuest", "TalentMate", "SecondOpinion", "AuctionMate", "AltGlance" }) do INSTALLED[name] = { "9.0", true, true } end
check(pcall(ns.NextSteps) and Find("talent").button == "Open TalentMate", "older versions without the new parts still work")
TalentMate_NextStep = function() return { text = "Cruelty, rank 2" } end
SecondOpinion_NextSteps = function() return { { text = "Take Cruelty", kind = "talent" }, { text = "Put Rend on your bar", why = "It bleeds", kind = "spell" } } end
AuctionMate_ForMail = function() return { { id = 77, toName = "Alyssa" }, { id = 78, toName = "Alyssa" } } end
AltGlance_ReadyCooldowns = function() return { { name = "Transmute", who = "Alyssa", mine = false } } end
SwiftQuest_IsUpgrade = function(link) if link:find("item:77") or link:find("item:8") then return true, "+4 Strength" end return false end
C_Item = C_Item or {}
C_Item.GetItemInfoInstant = function(link) return 1, "Armor", "Mail", link:find("item:81") and "INVTYPE_FINGER" or "INVTYPE_HEAD" end
BAG = { { quality = 2, isBound = true, itemID = 81, hyperlink = "|Hitem:81:0|h[A Ring]|h" }, { quality = 2, isBound = true, itemID = 80, hyperlink = "|Hitem:80:0|h[Good Helm]|h" },
    { quality = 2, itemID = 77, hyperlink = "|Hitem:77:0|h[Her Hat]|h" } }
check(Ids() == "talent gear plan mail send cooldown", "everything in order: " .. Ids())
check(Find("talent").why == "Next in your build: Cruelty, rank 2.", "TalentMate names the talent")
check(Find("plan").text == "Your plan: Take Cruelty", "the plan's next step, a talent while there's a point")
POINTS = 0
check(Find("plan").text == "Your plan: Put Rend on your bar", "and passes over a talent there's no point for")
check(Find("send").text == "Mail 2 items you bought for Alyssa" and Find("cooldown").why == "On Alyssa.", "gear to send, and a cooldown on another character")
local gear = Find("gear")
check(gear.text == "Put on Good Helm" and gear.button == "Put it on" and gear.why:find("1 more after", 1, true), "the helmet first (one press), the ring counted, her hat left out: " .. gear.why)

-- Putting it on, from the page.
ns.RefreshNext()
check(page:IsShown() and rows[1].title:GetText() == "Put on Good Helm" and rows[1].button:IsShown(), "it's the first line, with its button")
do
    local tall
    rows[1].SetHeight = function(_, h) tall = h end
    rows[1].why.GetStringHeight = function() return 42 end
    ns.RefreshNext()
    check(tall == 74, "a long line wraps, and its row grows with it: " .. tostring(tall))
    rows[1].why.GetStringHeight, rows[1].SetHeight = nil, nil
end
EQUIPPED, WORNLINK = nil, nil
C_Item.EquipItemByName = function(link, slot) EQUIPPED = { link, slot }; WORNLINK = link end
GetInventoryItemLink = function(_, slot) return slot == 1 and WORNLINK or nil end
IN_COMBAT = true
rows[1].button.__scripts.OnClick()
check(not EQUIPPED and page.note:GetText():find("Not in a fight", 1, true), "not in a fight")
IN_COMBAT = false
AFTERS = {}
rows[1].button.__scripts.OnClick()
check(EQUIPPED and EQUIPPED[2] == 1, "one press puts it on, in the head slot")
table.remove(BAG, 2)
Later()
check(page.note:GetText() == "You're wearing Good Helm.", "and it says so")
check(rows[1].title:GetText() == "Put on A Ring" and not rows[1].button:IsShown() and rows[1].why:GetText():find("in your bags", 1, true), "a ring has two places: yours to put on")
BAG = { { quality = 2, isBound = true, itemID = 80, hyperlink = "|Hitem:80:0|h[Good Helm]|h" } }
WORNLINK = nil
C_Item.EquipItemByName = function() end
ns.RefreshNext(); AFTERS = {}
rows[1].button.__scripts.OnClick(); Later()
check(page.note:GetText():find("didn't go on", 1, true), "if the game refuses, it says that too")
BAG[1].isBound = false
check(not Find("gear").button and Find("gear").why:find("binds to you", 1, true), "gear that would bind to you is left to you")

-- Opening another addon from a line, and the ways in.
BAG = {}
local opened
SecondOpinion_OnAddonCompartmentClick = function() opened = true end
ns.RefreshNext()
rows[1].button.__scripts.OnClick()
check(opened and not page:IsShown(), "Open your plan opens SecondOpinion and gets out of the way")
-- (The command belongs to the copy test_toolkit.lua loaded last.)
SlashCmdList.BIZZALSFOREVERTOOLKIT("next")
local typed = BizzalsForeverToolkitNext
check(typed:IsShown(), "/bft next opens it")
SlashCmdList.BIZZALSFOREVERTOOLKIT("next")
check(not typed:IsShown(), "and closes it")
if not ns.WindowShown() then ns.ToggleWindow() end
local window = ns.Window()
window.next.__scripts.OnClick()
check(page:IsShown() and not window:IsShown(), "so does the button at the top of the Toolkit's window")
page.addons.__scripts.OnClick()
check(window:IsShown() and not page:IsShown(), "and back to the addons")
window:Hide()
INSTALLED = was
