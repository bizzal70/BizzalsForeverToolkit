local addonName, ns = ...

-- Controller check (/bft pad, or the button in the Toolkit's window).
--
-- 1. Notes. When the game refuses something and blames one of the addons,
--    it is written down here: which addon, what it was, which version. With
--    a controller that matters, because its buttons can stop working after
--    it until the game is reloaded.
-- 2. Tests. Short ones, one at a time. You press Start, do the thing, and
--    the page comes back by itself to ask whether your buttons still work.
--    A /reload in the middle of a test is picked up where it was.
--
-- The game's own windows are only looked at (are they open?), never called.

local WIDTH, PAD, ROW = 620, 16, 36
local TRY_SECONDS = 6          -- to press a few buttons before the page is back
local OPEN_SECONDS = 8         -- for a window the page opens itself
local MAX_NOTES = 30

---------------------------------------------------------------------------
-- What is saved: notes, results, and the test under way
---------------------------------------------------------------------------

local held = {}                -- notes from before the saved data is loaded

local function Saved()
    if not ns.db then return nil end
    if type(ns.db.check) ~= "table" then ns.db.check = {} end
    local saved = ns.db.check
    saved.notes = type(saved.notes) == "table" and saved.notes or {}
    saved.results = type(saved.results) == "table" and saved.results or {}
    saved.since = saved.since or time()
    return saved
end

local function Version(name)
    local _, version = ns.State(name)
    return version or "?"
end

local function Build()
    local ok, version = pcall(GetBuildInfo or function() end)
    return ok and type(version) == "string" and version or "?"
end

local function PadUI() return ns.DPad and ns.DPad.PadUI and ns.DPad.PadUI() or false end
local function Fighting() return InCombatLockdown and InCombatLockdown() and true or false end
local function Day(when) return date("%d %b", when):gsub("^0", "") end

---------------------------------------------------------------------------
-- Notes: what the game blocked
---------------------------------------------------------------------------

local running                  -- the test under way: { test, opened, must, ... }
local told = {}                -- addons chat has named this session

local function Ours(name) return name == addonName or ns.Entry(name) ~= nil end

local function Keep(note)
    local saved = Saved()
    if not saved then held[#held + 1] = note return end
    for index, old in ipairs(saved.notes) do
        if old.addon == note.addon and old.what == note.what and old.version == note.version then
            old.count, old.last, old.pad = (old.count or 1) + 1, note.last, old.pad or note.pad
            table.insert(saved.notes, table.remove(saved.notes, index))   -- newest last
            return
        end
    end
    table.insert(saved.notes, note)
    while #saved.notes > MAX_NOTES do table.remove(saved.notes, 1) end
end

-- The game refused `what` and named `name` as the cause.
function ns.NoteBlocked(name, what)
    if type(name) ~= "string" then return end
    what = tostring(what or "?")
    if running and running.opened then running.blocked = running.blocked or { addon = name, what = what } end
    if not Ours(name) then return end
    local now = time()
    Keep({ addon = name, what = what, version = Version(name), count = 1, first = now, last = now, pad = PadUI() })
    if PadUI() and not told[name] then
        told[name] = true
        ns.Print(("The game stopped %s doing something. If your controller's buttons stop working, /reload puts them right. The Controller check (/bft) has the details.")
            :format(name == addonName and "the Toolkit" or ns.Title(name)))
    end
    if ns.RefreshCheck then ns.RefreshCheck() end
end

function ns.ClearCheck()
    local saved = Saved()
    if saved then saved.notes, saved.results, saved.since = {}, {}, time() end
    told = {}
end

---------------------------------------------------------------------------
-- The tests
---------------------------------------------------------------------------

-- addon: whose test it is (left out of the list when that one is off).
-- open: the page opens it; else you do. watch: the windows whose closing
-- ends it. must: a window that has to have been open for it to count.
-- away: only at an auctioneer or a mailbox, so offered last.
-- level: not before that level (talents open at 10).
local TESTS = {
    { id = "window", addon = { "AltGlance", "SessionRecap", "GatherLog" }, title = "An addon's window",
      watch = { "AltGlanceWindow", "SessionRecapWindow", "GatherLogWindow" }, open = true,
      steps = "1. Press Start: %s opens.\n2. Move around it with the {DPAD}.\n3. Close it with {B}." },
    { id = "map", addon = { "GatherLog" }, title = "GatherLog's Show on map",
      watch = { "GatherLogWindow", "WorldMapFrame" }, must = "WorldMapFrame", open = true,
      steps = "1. Press Start: GatherLog opens.\n2. Pick a zone and press Show on map.\n3. Close the map, and GatherLog if it's still open.",
      missed = "The map didn't open, so this one doesn't count yet. Pick a zone in GatherLog, then press Show on map." },
    { id = "options", addon = { "BagMate", "MailMate", "AuctionMate" }, title = "The game's Options",
      watch = { "SettingsPanel" }, open = true,
      steps = "1. Press Start: %s's options open.\n2. Move around with the {DPAD}.\n3. Close Options with {B}." },
    { id = "bags", addon = { "BagMate" }, title = "Your bags",
      watch = { "ContainerFrameCombinedBags", "ContainerFrame1", "BagMateBags" },
      steps = "1. Press Start: this page goes away.\n2. Open your bags the way you always do.\n3. Move around, then close them with {B}." },
    { id = "talents", addon = { "TalentMate" }, title = "Your talents", level = 10,
      watch = { "TalentMateHouse", "TalentMateWindow", "PlayerSpellsFrame" },
      steps = "1. Press Start: this page goes away.\n2. Open your talents the way you always do.\n3. Move around, then close them with {B}." },
    { id = "typed", title = "A typed command",
      watch = { addonName .. "Window" },
      steps = "1. Press Start: this page goes away.\n2. Type /bft in chat: the Toolkit opens.\n3. Close it with {B}." },
    { id = "mail", addon = { "MailMate" }, title = "The mailbox", away = "at a mailbox",
      watch = { "MailFrame" },
      steps = "1. Press Start, then go to a mailbox.\n2. Open it and move around.\n3. Close it with {B}." },
    { id = "auction", addon = { "AuctionMate" }, title = "The auction house", away = "at an auctioneer",
      watch = { "AuctionHouseFrame" },
      steps = "1. Press Start, then talk to an auctioneer.\n2. Search for something.\n3. Close it with {B}." },
}

-- The addon a test runs on: the first of its addons that is on.
local function Owner(test)
    if not test.addon then return addonName end
    for _, name in ipairs(test.addon) do
        if ns.State(name) == "on" and (not test.open or type(_G[name .. "_OnAddonCompartmentClick"]) == "function") then return name end
    end
end

-- The tests that can be done with the addons you have on.
function ns.CheckTests()
    local list = {}
    for _, test in ipairs(TESTS) do if Owner(test) then list[#list + 1] = test end end
    return list
end

-- Where a test stands: "new", "works", "stopped", or "again" (it was done,
-- but the addon or the game has been updated since).
function ns.CheckState(test)
    local saved = Saved()
    local result = saved and saved.results[test.id]
    if type(result) ~= "table" then return "new" end
    if result.version ~= Version(Owner(test) or addonName) or result.build ~= Build() then return "again", result end
    return result.works and "works" or "stopped", result
end

-- True while this character is too low for a test nobody has done yet.
function ns.CheckTooEarly(test)
    if not test.level or ns.CheckState(test) ~= "new" then return false end
    local ok, level = pcall(UnitLevel, "player")
    return ok and type(level) == "number" and level < test.level
end

-- The next one to do, those you can do anywhere first.
function ns.NextCheck()
    for _, away in ipairs({ false, true }) do
        for _, test in ipairs(ns.CheckTests()) do
            local state = ns.CheckState(test)
            if (test.away ~= nil) == away and (state == "new" or state == "again") and not ns.CheckTooEarly(test) then return test end
        end
    end
end

-- Where the game's controller cursor is, in a word or two. Only read.
local function CursorAt()
    local manager = type(GamepadMode) == "table" and GamepadMode.FrameControlsManager
    if type(manager) ~= "table" then return "unknown" end
    if not manager.isUIFocused then return "put away" end
    local frame = manager.focusedFrame
    local ok, name = pcall(function() return frame and frame:GetName() end)
    return ok and type(name) == "string" and name or "a window without a name"
end

local sawCursor = {}           -- test id -> where the cursor was, in order

local function SawCursor(test)
    local ok, at = pcall(CursorAt)
    local list = sawCursor[test.id] or {}
    sawCursor[test.id] = list
    if ok and list[#list] ~= at and #list < 6 then list[#list + 1] = at end
end

function ns.AnswerCheck(test, works, blocked)
    local saved = Saved()
    if not saved then return end
    saved.results[test.id] = { works = works and true or false, version = Version(Owner(test) or addonName), build = Build(),
        when = time(), pad = PadUI(), blocked = blocked and (blocked.addon .. ": " .. blocked.what) or nil,
        cursor = sawCursor[test.id] and #sawCursor[test.id] > 0 and table.concat(sawCursor[test.id], ", ") or nil }
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------

local page, list, card
local cardTest, cardMode, cardNote, cardBlocked   -- what the card shows

local STATE_WORDS = {
    new = { "Not tested", 0.80, 0.78, 0.74 },
    works = { "Works", 0.40, 0.90, 0.40 },
    stopped = { "Didn't all work", 1, 0.45, 0.35 },
    again = { "Updated: test again", 1, 0.82, 0 },
}

local function StepText(test)
    local owner = Owner(test)
    local steps = test.steps:find("%%s") and test.steps:format(ns.Title(owner)) or test.steps
    return steps .. ("\n4. Press a spell button and jump. This page is back %d seconds after you close it."):format(TRY_SECONDS)
end

local function NoteText()
    local saved = Saved()
    local notes = saved and saved.notes or {}
    if #notes == 0 then
        return ("Good news: the game hasn't blocked anything of ours since %s."):format(Day(saved and saved.since or time())), true
    end
    local lines = {}
    for index = #notes, math.max(1, #notes - 2), -1 do
        local note = notes[index]
        local who = note.addon == addonName and "Toolkit" or ns.Title(note.addon)
        local updated = note.addon ~= addonName and note.version ~= Version(note.addon)
        lines[#lines + 1] = ("%s: blocked %s, last on %s%s."):format(who,
            (note.count or 1) == 1 and "once" or note.count .. " times", Day(note.last or note.first or 0),
            updated and ", in an older version than you have now" or "")
    end
    if #notes > 3 then lines[#lines + 1] = ("And %d more, in the bug report."):format(#notes - 3) end
    lines[#lines + 1] = "If your buttons stop working, /reload puts them right."
    return table.concat(lines, "\n"), false
end

local function ShowList()
    cardTest = nil
    card:Hide()
    list:Show()
    ns.RefreshCheck()
end

-- mode: "steps" (what to do), "ask" (did it work?), "stopped" (what now).
local function ShowCard(test, mode, note, blocked)
    cardTest, cardMode, cardNote, cardBlocked = test, mode, note, blocked
    list:Hide()
    card:Show()
    ns.RefreshCheck()
end

local function Open()
    ns.OpenCheck(true)
end

---------------------------------------------------------------------------
-- A test under way
---------------------------------------------------------------------------

local function Visible(name)
    local frame = _G[name]
    if type(frame) ~= "table" or type(frame.IsVisible) ~= "function" then return false end
    local ok, yes = pcall(frame.IsVisible, frame)
    return ok and yes and true or false
end

local watcher = CreateFrame("Frame")
watcher:Hide()

local function Stop()
    running = nil
    watcher:Hide()
    local saved = Saved()
    if saved then saved.running = nil end
end

-- Back to the page: with the question, or with why it doesn't count.
local function Finish(note)
    local done = running
    Stop()
    Open()
    if note then ShowCard(done.test, "steps", note) else ShowCard(done.test, "ask", nil, done.blocked) end
end

-- Looked at a few times a second, and only while a test is under way.
local since = 0
watcher:SetScript("OnUpdate", function(_, elapsed)
    since = since + (elapsed or 0)
    if since < 0.2 then return end
    local passed = since
    since = 0
    if not running then watcher:Hide() return end
    local test, open = running.test, false
    for _, name in ipairs(test.watch) do if Visible(name) then open = true end end
    if test.must and Visible(test.must) then running.must = true end
    if open then
        if not running.opened then
            running.opened = true
            local saved = Saved()
            if saved then saved.running = { id = test.id, at = time() } end   -- in case of a /reload
        end
        running.closed = 0
        SawCursor(test)
    elseif running.opened then
        running.closed = (running.closed or 0) + passed
        if running.closed >= TRY_SECONDS and not Fighting() then
            Finish(test.must and not running.must and test.missed or nil)
        end
    elseif test.open then
        running.waited = (running.waited or 0) + passed
        if running.waited >= OPEN_SECONDS and not Fighting() then
            Finish(("%s didn't open. Try again, or go back and do another test."):format(ns.Title(Owner(test) or addonName)))
        end
    end
end)

function ns.StartCheck(test)
    if Fighting() then ns.Print("Not in a fight. Start the test once it's over.") return end
    local owner = Owner(test)
    if not owner then return end
    running = { test = test }
    sawCursor[test.id] = nil
    since = 0
    watcher:Show()
    page:Hide()
    if ns.Window then
        local main = ns.Window()
        if main and main:IsShown() then main:Hide() end
    end
    if test.open then ns.Open(owner)
    elseif test.away then ns.Print(("%s: do this test when you're next %s. The page comes back by itself afterwards."):format(test.title, test.away)) end
end

function ns.CheckRunning() return running end

---------------------------------------------------------------------------
-- Building it
---------------------------------------------------------------------------

local function Create()
    local UI = ns.UI
    page = CreateFrame("Frame", addonName .. "Check", UIParent)
    page:SetFrameStrata("DIALOG")
    page:SetClampedToScreen(true)
    page:EnableMouse(true)
    page:SetPoint("CENTER")
    UI.Fill(page, 0.05, 0.05, 0.06, 0.97)
    UI.Border(page)
    tinsert(UISpecialFrames, page:GetName())
    ns.CloseWithPadB(page, page:GetName())   -- B, wherever the cursor is
    -- On a test, B goes back to the list.
    page.padHints = function() return { close = card:IsShown() and "Back to the list" or "Close" } end
    -- B on a test goes back to the list first; on the list it closes.
    page.padBack = function()
        if card:IsShown() then ShowList() return true end
        return false
    end

    page.title = UI.Label(page, "GameFontNormalLarge")
    page.title:SetPoint("TOPLEFT", PAD, -PAD)
    page.title:SetTextColor(1, 0.85, 0.6)
    page.title:SetText("Controller check")
    local close = UI.Button(page, 30, 30, "x", function() page:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -8)

    -- The list.
    list = CreateFrame("Frame", nil, page)
    list:SetPoint("TOPLEFT", 0, -46)
    list:SetPoint("BOTTOMRIGHT", 0, 0)
    list.lead = UI.Label(list, "GameFontHighlight")
    list.lead:SetPoint("TOPLEFT", PAD, 0)
    list.lead:SetWidth(WIDTH - PAD * 2)
    list.lead:SetWordWrap(true)
    list.rows = {}
    for index = 1, #TESTS do
        local row = CreateFrame("Frame", nil, list)
        row:SetSize(WIDTH - PAD * 2, ROW - 4)
        row:SetPoint("TOPLEFT", PAD, -44 - (index - 1) * ROW)
        UI.Fill(row, 0.09, 0.085, 0.08, 1)
        row.title = UI.Label(row, "GameFontHighlight")
        row.title:SetPoint("LEFT", 10, 0)
        row.button = UI.Button(row, 84, 26, "Test", function() if row.test then ShowCard(row.test, "steps") end end)
        row.button:SetPoint("RIGHT", -4, 0)
        row.state = UI.Label(row, "GameFontHighlight", "RIGHT")
        row.state:SetPoint("RIGHT", row.button, "LEFT", -12, 0)
        list.rows[index] = row
    end
    list.notes = UI.Label(list, "GameFontHighlight")
    list.notes:SetWidth(WIDTH - PAD * 2)
    list.notes:SetWordWrap(true)
    list.go = UI.Button(list, 250, 32, "", function()
        local test = ns.NextCheck()
        if test then ShowCard(test, "steps") end
    end)
    list.go.label:SetTextColor(1, 0.85, 0.3)
    list.go:SetPoint("BOTTOMLEFT", PAD, PAD)
    if ns.DPad then ns.DPad.Go(list.go) end
    list.clear = UI.Button(list, 120, 32, "Start over", function()
        -- Twice, so one stray press can't throw the results away.
        if not list.clearSure then
            list.clearSure = true
            list.clear.label:SetText("Press again")
            C_Timer.After(4, function() list.clearSure = false; list.clear.label:SetText("Start over") end)
            return
        end
        list.clearSure = false
        list.clear.label:SetText("Start over")
        ns.ClearCheck()
        ns.RefreshCheck()
    end)
    list.clear:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    list.copy = UI.Button(list, 170, 32, "Copy for a bug report", function() ns.ShowErrorCopy() end)
    list.copy:SetPoint("RIGHT", list.clear, "LEFT", -8, 0)

    -- One test.
    card = CreateFrame("Frame", nil, page)
    card:SetPoint("TOPLEFT", 0, -46)
    card:SetPoint("BOTTOMRIGHT", 0, 0)
    card.title = UI.Label(card, "GameFontNormalLarge")
    card.title:SetPoint("TOPLEFT", PAD, -4)
    card.warn = UI.Label(card, "GameFontHighlight")
    card.warn:SetPoint("TOPLEFT", PAD, -34)
    card.warn:SetWidth(WIDTH - PAD * 2)
    card.warn:SetWordWrap(true)
    card.warn:SetTextColor(1, 0.6, 0.2)
    card.text = UI.Label(card, "GameFontHighlightLarge")
    card.text:SetPoint("TOPLEFT", PAD, -84)
    card.text:SetWidth(WIDTH - PAD * 2)
    card.text:SetWordWrap(true)
    if card.text.SetSpacing then card.text:SetSpacing(8) end
    card.main = UI.Button(card, 190, 36, "", function()
        if cardMode == "steps" then ns.StartCheck(cardTest)
        elseif cardMode == "ask" then ns.AnswerCheck(cardTest, true, cardBlocked); ShowList()
        else card:Hide(); ns.AskReload() end
    end)
    card.main.label:SetTextColor(1, 0.85, 0.3)
    card.main:SetPoint("BOTTOMLEFT", PAD, PAD)
    if ns.DPad then ns.DPad.Go(card.main) end
    card.other = UI.Button(card, 190, 36, "", function()
        if cardMode == "ask" then
            ns.AnswerCheck(cardTest, false, cardBlocked)
            ShowCard(cardTest, "stopped")
        else ShowList() end
    end)
    card.other:SetPoint("LEFT", card.main, "RIGHT", 8, 0)
    card.again = UI.Button(card, 150, 36, "Do it again", function() ShowCard(cardTest, "steps") end)
    card.again:SetPoint("LEFT", card.other, "RIGHT", 8, 0)

    page:SetSize(WIDTH, 46 + 44 + #TESTS * ROW + 96 + 32 + PAD * 2)
    page:Hide()
end

function ns.RefreshCheck()
    if not page or not page:IsShown() then return end
    if card:IsShown() and cardTest then
        card.title:SetText(cardTest.title)
        card.warn:SetText(cardNote or "")
        card.again:SetShown(cardMode == "ask")
        if cardMode == "steps" then
            card.text:SetText(ns.PadHints.Fill(StepText(cardTest), 24))
            card.main.label:SetText("Start")
            card.other.label:SetText("Back to the list")
        elseif cardMode == "ask" then
            if cardBlocked then
                card.warn:SetText(("The game blocked something of %s's during this test. It's noted."):format(
                    cardBlocked.addon == addonName and "the Toolkit" or ns.Title(cardBlocked.addon)))
            end
            card.text:SetText(ns.PadHints.Fill("Did it all work: moving around, closing it with {B}, and your buttons afterwards?", 24) .. "\n\nIf nothing answers your controller now, tap the screen instead.")
            card.main.label:SetText("Yes, all worked")
            card.other.label:SetText("No, not all")
        else
            card.text:SetText("Noted. If your buttons stopped, reloading puts them right.\n\nTo help fix it, use Copy for a bug report in the list and leave a comment on the addon's CurseForge page.")
            card.main.label:SetText("Reload now")
            card.other.label:SetText("Back to the list")
        end
        return
    end
    local tests, done, early = ns.CheckTests(), 0, 0
    for index, row in ipairs(list.rows) do
        local test = tests[index]
        row.test = test
        row:SetShown(test ~= nil)
        if test then
            local state = ns.CheckState(test)
            local words = STATE_WORDS[state]
            if state == "works" or state == "stopped" then done = done + 1 end
            row.title:SetText(test.title)
            local wait = ns.CheckTooEarly(test)
            if wait then early = early + 1 end
            row.button:SetShown(not wait)
            row.state:SetText(wait and ("From level " .. test.level) or state == "new" and test.away and ("When you're " .. test.away) or words[1])
            row.state:SetTextColor(words[2], words[3], words[4])
            row.button.label:SetText(state == "new" and "Test" or "Test again")
        end
    end
    list.lead:SetText((PadUI() and "" or "Your controller isn't in use right now: pick it up first, or these tests prove nothing. ")
        .. ("Find out whether your buttons keep working with our addons. %d of %d done."):format(done, #tests - early))
    local text, good = NoteText()
    list.notes:SetText(text)
    if good then list.notes:SetTextColor(0.45, 0.85, 0.45) else list.notes:SetTextColor(1, 0.6, 0.2) end
    list.notes:ClearAllPoints()
    list.notes:SetPoint("TOPLEFT", PAD, -44 - #tests * ROW - 8)
    local test = ns.NextCheck()
    list.go:SetShown(test ~= nil)
    if test then list.go.label:SetText((done == 0 and "Start: " or "Next: ") .. test.title) end
end

-- Opens the page (keep: leave it open if it already is).
function ns.OpenCheck(keep)
    if not page then Create() end
    if page:IsShown() and not keep then page:Hide() return end
    if running then Stop() end      -- opened by hand in the middle of a test
    page:Show()
    ShowList()
    ns.FitWindow(page, WIDTH)
end

function ns.CheckPage() return page, list, card end

---------------------------------------------------------------------------
-- The bug report, and the events
---------------------------------------------------------------------------

-- "/bft errors copy" and the page's Copy button: the errors, then this.
local errorText = ns.ErrorText
function ns.ErrorText()
    local lines = { errorText() }
    local saved = Saved()
    if not saved then return lines[1] end
    lines[#lines + 1] = ""
    lines[#lines + 1] = ("Controller check: game %s, controller %s"):format(Build(), PadUI() and "in use" or "not in use")
    for _, test in ipairs(ns.CheckTests()) do
        local state, result = ns.CheckState(test)
        lines[#lines + 1] = ("%s: %s%s"):format(test.title, STATE_WORDS[state][1],
            result and (" (%s %s, game %s, %s%s)"):format(Owner(test), result.version, result.build, date("%Y-%m-%d %H:%M", result.when),
                (result.blocked and ("; blocked " .. result.blocked) or "") .. (result.cursor and ("; cursor: " .. result.cursor) or "")) or "")
    end
    lines[#lines + 1] = ("Blocked by the game: %d"):format(#saved.notes)
    for index = #saved.notes, 1, -1 do
        local note = saved.notes[index]
        lines[#lines + 1] = ("[%s] x%d %s %s: %s%s"):format(date("%Y-%m-%d %H:%M", note.last or 0), note.count or 1,
            note.addon, note.version or "?", note.what, note.pad and " (controller)" or "")
    end
    return table.concat(lines, "\n")
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "PLAYER_ENTERING_WORLD", "GAME_PAD_ACTIVE_CHANGED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(self, event, arg1, arg2)
    if event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        ns.Try("NoteBlocked", ns.NoteBlocked, arg1, arg2)
    elseif event == "GAME_PAD_ACTIVE_CHANGED" then
        if page and page:IsShown() then C_Timer.After(0.5, function() ns.Try("RefreshCheck", ns.RefreshCheck) end) end
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- arg2: this is a /reload, not a login.
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        local saved = Saved()
        if not saved then return end
        for _, note in ipairs(held) do Keep(note) end
        held = {}
        local was = saved.running
        saved.running = nil
        if not (arg2 and type(was) == "table" and time() - (was.at or 0) < 1800) then return end
        for _, test in ipairs(ns.CheckTests()) do
            if test.id == was.id then
                C_Timer.After(3, function()
                    if Fighting() or running then return end
                    Open()
                    ShowCard(test, "ask", "The game was reloaded during this test.")
                end)
            end
        end
    end
end)
