local addonName, ns = ...

-- Quick start (/bft start, or the button in the Toolkit's window): say what
-- you like to do, and the addons for it are on and the rest off. Everything
-- is ticked to begin with, so pressing on without a thought changes nothing
-- for the worse. After that the ticks show how it is now: change them and
-- save, as often as you like. The page says beforehand what goes on and off.

local WIDTH, PAD, ROW = 700, 14, 48

-- For everyone, whatever they do.
local ALWAYS = { "BagMate", "JunkMate", "MailMate", "TalentMate", "MouseTip", "ChatMate" }

local PICKS = {
    { id = "quests", main = "SwiftQuest", text = "Questing and leveling", what = "Quests taken and handed in, macros for your class, flight times", addons = { "SwiftQuest", "MacroKit", "FlightDataRecorder", "SessionRecap" } },
    { id = "fights", main = "SecondOpinion", text = "Dungeons and hard fights", what = "Macros, your cooldowns, out of range warnings, what to fix next", addons = { "MacroKit", "CooldownMate", "RangeShade", "SecondOpinion" } },
    { id = "gather", main = "GatherLog", text = "Gathering: ore, herbs, fish", what = "Remembers where you found things, and routes you to them", addons = { "GatherLog" } },
    { id = "trade", main = "AuctionMate", text = "Crafting and the auction house", what = "Prices, profit, upgrades to buy, and a profession planner", addons = { "AuctionMate", "AltGlance" } },
    { id = "alts", main = "AltGlance", text = "Playing several characters", what = "Their gold, bags, professions and cooldowns in one list", addons = { "AltGlance" } },
    { id = "pad", main = "GamepadMacros", text = "Playing with a controller", what = "Macros for food, potions and your hearth, and zoom buttons", addons = { "GamepadMacros", "ZoomPad" } },
}
ns.QUICK_PICKS, ns.QUICK_ALWAYS = PICKS, ALWAYS

local page
local rows = {}
local ticked = {}

local function Saved()
    if not ns.db then return {} end
    if type(ns.db.quick) ~= "table" then ns.db.quick = {} end
    return ns.db.quick
end

local function PadUI() return ns.PadHints and ns.PadHints.PadUI() or false end

local function Names(list)
    local names = {}
    for _, name in ipairs(list) do names[#names + 1] = ns.Title(name) end
    return table.concat(names, ", ")
end

-- Split into the ones installed and the ones not.
local function Split(list)
    local have, missing = {}, {}
    for _, name in ipairs(list) do
        local into = ns.State(name) == "missing" and missing or have
        into[#into + 1] = name
    end
    return have, missing
end

-- Nothing installed for this choice: it can't be ticked, and says so.
local function CantPick(pick) return #(Split(pick.addons)) == 0 end

-- Which addons the ticks ask for: name -> true.
local function Wanted()
    local want = {}
    for _, name in ipairs(ALWAYS) do want[name] = true end
    for _, pick in ipairs(PICKS) do
        if ticked[pick.id] then for _, name in ipairs(pick.addons) do want[name] = true end end
    end
    return want
end

-- What pressing the button would do: the ones to turn on, and off. Only
-- those installed; as they will be after a reload.
function ns.QuickChanges(want)
    local on, off = {}, {}
    for _, entry in ipairs(ns.ADDONS) do
        local state, _, willBe = ns.State(entry.name)
        if state ~= "missing" then
            local should = want[entry.name] and true or false
            if should and not willBe then on[#on + 1] = entry.name
            elseif willBe and not should then off[#off + 1] = entry.name end
        end
    end
    return on, off
end

local function Apply(want)
    local on, off = ns.QuickChanges(want)
    for _, name in ipairs(on) do ns.SetEnabled(name, true) end
    for _, name in ipairs(off) do ns.SetEnabled(name, false) end
end

local function Finish(what)
    page:Hide()
    if ns.ReloadNeeded() then
        Saved().tell = true
        ns.AskReload(what)
    else
        ns.ToggleNext(true)
    end
end

local function Use()
    local want, saved = Wanted(), Saved()
    local on, off = ns.QuickChanges(want)
    saved.picks = {}
    for _, pick in ipairs(PICKS) do saved.picks[pick.id] = ticked[pick.id] and true or false end
    if #on + #off > 0 then
        Apply(want)
    end
    saved.done, saved.before = true, nil
    Finish("Your choices are saved.")
end

function ns.AnyInstalled()
    for _, entry in ipairs(ns.ADDONS) do if ns.State(entry.name) ~= "missing" then return true end end
    return false
end

-- Offered by itself only to someone who has just installed the Toolkit.
function ns.QuickOffered()
    if not (ns.db and ns.db.fresh) or Saved().done then return false end
    -- With none of the other addons there's nothing to choose.
    return ns.AnyInstalled()
end

local function Create()
    local UI = ns.UI
    page = CreateFrame("Frame", addonName .. "Quick", UIParent)
    page:SetFrameStrata("DIALOG")
    page:SetClampedToScreen(true)
    page:EnableMouse(true)
    page:SetPoint("CENTER")
    UI.Fill(page, 0.05, 0.05, 0.06, 0.97)
    UI.Border(page)
    tinsert(UISpecialFrames, page:GetName())
    ns.CloseWithPadB(page, page:GetName())   -- B, wherever the cursor is

    local title = UI.Label(page, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", PAD, -PAD)
    title:SetTextColor(1, 0.85, 0.6)
    title:SetText("Quick start: what do you like to do?")
    page.lead = UI.Label(page, "GameFontHighlight")
    page.lead:SetPoint("TOPLEFT", PAD, -42)
    page.lead:SetTextColor(0.85, 0.83, 0.78)
    page.lead:SetText("Tick what you do, untick what you don't, then save. The right addons go on and off.")

    for index, pick in ipairs(PICKS) do
        local row = UI.Button(page, WIDTH - PAD * 2, ROW - 4, "", function()
            if CantPick(pick) then return end
            ticked[pick.id] = not ticked[pick.id]
            ns.RefreshQuick()
        end)
        row:SetPoint("TOPLEFT", PAD, -68 - (index - 1) * ROW)
        row.bg:SetColorTexture(0.09, 0.085, 0.08, 1)
        row.label:Hide()
        row.pick = pick
        row.padDoes = function() return CantPick(pick) and "Not installed" or ticked[pick.id] and "Untick" or "Tick" end
        local box = row:CreateTexture(nil, "ARTWORK")
        box:SetSize(28, 28)
        box:SetPoint("LEFT", 8, 0)
        box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
        row.box = box
        row.tick = row:CreateTexture(nil, "OVERLAY")
        row.tick:SetSize(28, 28)
        row.tick:SetPoint("LEFT", 8, 0)
        row.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        row.title = UI.Label(row, "GameFontNormal")
        row.title:SetPoint("TOPLEFT", 46, -7)
        row.title:SetText(pick.text)
        row.what = UI.Label(row, "GameFontHighlight")
        row.what:SetPoint("TOPLEFT", 46, -24)
        row.what:SetTextColor(0.85, 0.83, 0.78)
        row.what:SetText(pick.what)
        rows[index] = row
    end

    page.result = UI.Label(page, "GameFontHighlight")
    page.result:SetPoint("TOPLEFT", PAD, -68 - #PICKS * ROW - 6)
    page.result:SetWidth(WIDTH - PAD * 2)
    page.result:SetWordWrap(true)
    if page.result.SetSpacing then page.result:SetSpacing(4) end

    page.use = UI.Button(page, 230, 34, "Save changes", Use)
    page.use.label:SetTextColor(1, 0.85, 0.3)
    page.use:SetPoint("BOTTOMLEFT", PAD, PAD)
    if ns.DPad then ns.DPad.Go(page.use) end
    local close = UI.Button(page, 30, 30, "x", function() page:Hide() end)   -- made last: the cursor starts on the first row
    close:SetPoint("TOPRIGHT", -8, -8)

    -- Room for the longest words, so the page keeps one height.
    page:SetSize(WIDTH, 68 + #PICKS * ROW + 6 + 156 + 34 + PAD)
    page:Hide()
end

function ns.RefreshQuick()
    if not page or not page:IsShown() then return end
    for _, row in ipairs(rows) do
        local cant = CantPick(row.pick)
        row.tick:SetShown(ticked[row.pick.id] and not cant)
        row.box:SetShown(not cant)
        row.title:SetAlpha(cant and 0.5 or 1)
        row.what:SetText(cant and "Not installed: " .. Names(row.pick.addons) or row.pick.what)
    end
    local on, off = ns.QuickChanges(Wanted())
    local lines = {}
    local always = Split(ALWAYS)
    if #always > 0 then lines[1] = "Always on: " .. Names(always) .. "." end
    if #off > 0 then lines[#lines + 1] = "|cffffd100Turns off:|r " .. Names(off) .. "." end
    if #on > 0 then lines[#lines + 1] = "|cff73d973Turns on:|r " .. Names(on) .. "." end
    if #on + #off == 0 then lines[#lines + 1] = "It is set up this way now."
    else lines[#lines + 1] = "For all your characters. You can change it any time." end
    -- What the ticks ask for that isn't there.
    local want, missing = Wanted(), {}
    for _, entry in ipairs(ns.ADDONS) do
        if want[entry.name] and ns.State(entry.name) == "missing" then missing[#missing + 1] = entry.name end
    end
    if #missing > 0 then lines[#lines + 1] = "|cff999999Not installed:|r " .. Names(missing) .. ". You can add them in the CurseForge app." end
    page.result:SetText(table.concat(lines, "\n"))
end

-- The ticks show how it is now: as you saved them, unless you have switched
-- addons yourself since; then by what is on. Just installed: everything,
-- and the controller if you hold one.
local function ReadTicks()
    local picks = Saved().picks
    local function Clear() for _, pick in ipairs(PICKS) do if CantPick(pick) then ticked[pick.id] = false end end end
    if type(picks) == "table" then
        for _, pick in ipairs(PICKS) do ticked[pick.id] = picks[pick.id] ~= false end
        local on, off = ns.QuickChanges(Wanted())
        if #on + #off == 0 then Clear() return end
    end
    for _, pick in ipairs(PICKS) do
        local state, _, willBe = ns.State(pick.main)
        if ns.QuickOffered() then ticked[pick.id] = pick.id ~= "pad" or PadUI()
        elseif state ~= "missing" then ticked[pick.id] = willBe and true or false
        else
            ticked[pick.id] = false
            for _, name in ipairs(pick.addons) do
                local other, _, on = ns.State(name)
                if other ~= "missing" and on then ticked[pick.id] = true end
            end
        end
    end
    Clear()
end

function ns.ToggleQuick(keep)
    if not page then Create() end
    if page:IsShown() and not keep then page:Hide() return end
    ReadTicks()
    page:Show()
    ns.RefreshQuick()
    ns.FitWindow(page, WIDTH)
end

function ns.QuickPage() return page, rows end

-- After the reload: what it did, once.
function ns.TellQuick()
    local saved = Saved()
    if not saved.tell then return end
    saved.tell = nil
    ns.Print(ns.StatusText() .. ". Type /bft next for what to do first, or /bft start to choose again.")
end
