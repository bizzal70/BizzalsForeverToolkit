local addonName, ns = ...

-- Bizzal's Forever Toolkit: one install for all of Bizzal's Forever addons.
-- On CurseForge it lists each of them as a required dependency, so the
-- CurseForge app installs them all; each is still its own addon, updated
-- on its own. In game it shows which are there and what each adds to the
-- others, switches them on and off, and says when one is too old for
-- another's feature to work.

ns.TITLE = "Bizzal's Forever Toolkit"

-- What the columns of the window are called (group in the list below).
ns.GROUPS = { "Fighting", "Bags, gold and characters", "Out in the world" }

-- The addons, in the order the window lists them.
ns.ADDONS = {
    { name = "AltGlance", group = 2, short = "All your characters at a glance", what = "All your characters at a glance, a profession planner, and materials mailed to your bank alt." },
    { name = "AuctionMate", group = 2, short = "The auction house made easy", what = "Prices what you sell at the auction house, crafting profit, shopping lists, undercut warnings, and the gear your SecondOpinion plan wants." },
    { name = "BagMate", group = 2, short = "A clean bank and bags", what = "A clean bank window and clean bags: move things in a press, put materials in all at once, and see what each of your characters keeps." },
    { name = "ChatMate", group = 3, short = "Copy chat, click links", title = "ChatMate Forever", what = "Copy chat as text, clickable web links, shorter channel names, timestamps, and chat kept after a reload." },
    { name = "CooldownMate", group = 1, short = "Cooldowns and missing buffs", what = "Only your abilities on cooldown, in one bar you can drag anywhere, with a countdown, and your missing buffs above it: click one to cast it." },
    { name = "FlightDataRecorder", group = 3, short = "Times your flights", title = "FDR", what = "Times every flight and counts your next one down to landing." },
    { name = "GamepadMacros", group = 1, short = "Macros for a controller", what = "Controller macros: heal yourself, quest item, eat and drink, potion, hearth and more; greyed out while your bags have nothing for them." },
    { name = "GatherLog", group = 3, short = "Ore, herbs, fish and rares", what = "Records where you find ore, herbs, fish, chests and rares, and routes you to the best spots." },
    { name = "JunkMate", group = 2, short = "Sells junk, repairs, makes room", what = "Sells junk, repairs, makes room in your bags, tidies the bank, prices on tooltips." },
    { name = "MacroKit", group = 1, short = "Macros for your class", what = "Ready-made macros for your class and spec, kept up to date as you level, with a Wand button for priests, mages and warlocks. Buttons with nothing to cast are greyed out. Paladins: a seal check says whether Seal of the Crusader was judged each fight, and why not." },
    { name = "MailMate", group = 2, short = "A clean mailbox", title = "MailMate Forever", what = "A clean mail window: take everything in a press, and send to your own characters in a press." },
    { name = "MouseTip", group = 3, short = "Tooltips where you want them", what = "Tooltips at the mouse, or in the corner when you use a controller." },
    { name = "RangeShade", group = 1, short = "Red buttons when out of range", what = "Action buttons go red when your target is out of range, and flash when an ability is ready again." },
    { name = "SecondOpinion", group = 1, short = "What to fix in your fights", what = "Records your fights, shows what to fix first with the evidence, and writes a report your own AI can coach you from." },
    { name = "SessionRecap", group = 2, short = "Your gold and experience so far", what = "A running tally of your session: time, gold, experience, quests, loot." },
    { name = "SwiftQuest", group = 3, short = "Quests taken and handed in", what = "Accepts and hands in quests, and points out which reward is an upgrade." },
    { name = "TalentMate", group = 1, short = "Which talent to take next", what = "Picks a talent build for your class and tree, and says which talent to take with each new point, and why." },
    { name = "ZoomPad", group = 3, short = "Zoom buttons on screen", what = "Big + and - buttons on screen to zoom the camera." },
}

-- What one addon adds when another is there too. min: the oldest version
-- of the other one that has what's needed.
ns.LINKS = {
    { from = "JunkMate", to = "SwiftQuest", min = "0.8.0", what = "a green + on upgrades in your bags and bank" },
    { from = "JunkMate", to = "AuctionMate", what = "AuctionMate does the auction pricing" },
    { from = "JunkMate", to = "AltGlance", what = "knows all your characters and their professions from the start" },
    { from = "AltGlance", to = "JunkMate", min = "0.44.0", what = "keeps materials your professions use when mailing your bank alt" },
    { from = "AuctionMate", to = "JunkMate", min = "0.21.0", what = "uses JunkMate's auction prices until it has its own" },
    { from = "SwiftQuest", to = "JunkMate", what = "offers to make room in your bags when a reward won't fit" },
    { from = "MailMate", to = "JunkMate", min = "0.47.0", what = "JunkMate's list of what to mail your other characters, in Quick send" },
    { from = "MailMate", to = "AltGlance", what = "AltGlance's characters and materials lists, in Quick send" },
    { from = "BagMate", to = "JunkMate", min = "0.47.0", what = "JunkMate's Tidy up plan, run at the bank" },
    { from = "BagMate", to = "JunkMate", min = "0.47.6", what = "JunkMate's tidy borders (Bank, Mail to alt, Auction, Disenchant, Vendor) in the bags' colour key" },
    { from = "BagMate", to = "AltGlance", what = "finds a thing in your other characters' bags too, not only their banks, under Your characters" },
    { from = "BagMate", to = "AuctionMate", min = "1.5.0", what = "a Recipes tab: recipes whose reagents are in your bank, with Take for one craft" },
    { from = "AuctionMate", to = "AltGlance", min = "0.22.0", what = "which of your characters hold a recipe's reagents, and Plan this craft here to have them sent" },
    { from = "AltGlance", to = "AuctionMate", min = "0.10.0", what = "puts what nobody has for your craft plan on AuctionMate's shopping list" },
    { from = "SecondOpinion", to = "SessionRecap", what = "your leveling pace: experience an hour, and time in fights and flying" },
    { from = "SecondOpinion", to = "TalentMate", what = "checks your talents against the build you follow in TalentMate" },
    { from = "SecondOpinion", to = "AltGlance", what = "crafted upgrades your other characters can make, in your report" },
    { from = "SecondOpinion", to = "AuctionMate", min = "1.7.0", what = "lists the gear for sale in your report, for your AI to pick from" },
    { from = "AuctionMate", to = "SecondOpinion", min = "0.11.0", what = "an Upgrades tab of the gear your AI's plan wants, its picks first" },
    { from = "BagMate", to = "SecondOpinion", min = "0.10.0", what = "gear your plan wants grouped first in your bags, under For your plan" },
    { from = "GamepadMacros", to = "MacroKit", what = "takes over the controller macros MacroKit used to make" },
    { from = "MacroKit", to = "CooldownMate", min = "0.2.0", what = "your missing buffs show above CooldownMate's bar instead, so there is one row, not two" },
}

local function Print(text)
    print("|cffd9a066" .. ns.TITLE .. "|r: " .. tostring(text))
end
ns.Print = Print

local ADDON_API = C_AddOns or {}

-- This character's name as the addon list knows it. The game keeps each
-- addon on or off for all characters AND for each character, and a
-- character's own setting wins (ZoomPad stayed off on a character that had
-- it switched off, 2026-11-30), so both are read and set.
-- Forever characters have a first and a last name (UnitName gives them as
-- name and realm), and which form the addon list keys a character by is
-- unknown, so every form is tried: "Shannbizz", "Shannbizz Wolfbane",
-- "Shannbizz-Wolfbane".
local function MyNames()
    local ok, first, last = pcall(UnitName, "player")
    if not ok or type(first) ~= "string" or first == "" then return {} end
    local names = { first }
    if type(last) == "string" and last ~= "" then
        names[#names + 1] = first .. " " .. last
        names[#names + 1] = first .. "-" .. last
    end
    return names
end

-- Switches asked for this session: name -> on. The game only applies them
-- at the next reload, so until then this is what the window shows.
local switched = {}
local function Call(name, ...)
    local fn = ADDON_API[name] or _G[name]
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f = pcall(fn, ...)
    if ok then return a, b, c, d, e, f end
end

-- 1.10.2 is newer than 1.9.0; missing parts count as 0.
function ns.Older(have, want)
    if not want then return false end
    if type(have) ~= "string" then return true end
    local a, b = {}, {}
    for part in have:gmatch("%d+") do a[#a + 1] = tonumber(part) end
    for part in want:gmatch("%d+") do b[#b + 1] = tonumber(part) end
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if x ~= y then return x < y end
    end
    return false
end

function ns.Entry(name)
    for _, entry in ipairs(ns.ADDONS) do
        if entry.name == name then return entry end
    end
end

function ns.Title(name)
    local entry = ns.Entry(name)
    return entry and entry.title or name
end

-- Where an addon stands: state ("on", "off", "missing"), its version, and
-- whether it will be on after a reload (switched since this session began).
function ns.State(name)
    if Call("DoesAddOnExist", name) == false then return "missing" end
    local _, _, _, _, reason = Call("GetAddOnInfo", name)
    if reason == "MISSING" then return "missing" end
    local loaded = Call("IsAddOnLoaded", name) and true or false
    local version = Call("GetAddOnMetadata", name, "Version")
    -- After a reload it will be as switched this session, else as it is
    -- now. (The game's own enable state can't be read reliably for this
    -- character: it answered "enabled" for one that stayed off.)
    local willBe = loaded
    if switched[name] ~= nil then willBe = switched[name] end
    if not loaded and reason == nil and version == nil then return "missing" end
    return loaded and "on" or "off", type(version) == "string" and version or nil, willBe
end

-- Each link from this addon: { link, status }, where status is
-- "working", "missing" (the other isn't installed), "off" or "old".
function ns.LinksFrom(name)
    local list = {}
    for _, link in ipairs(ns.LINKS) do
        if link.from == name then
            local state, version = ns.State(link.to)
            local status = "working"
            if state == "missing" then status = "missing"
            elseif state == "off" then status = "off"
            elseif ns.Older(version, link.min) then status = "old" end
            list[#list + 1] = { link = link, status = status, version = version }
        end
    end
    return list
end

-- Links that can't work because the other addon is too old, for chat.
function ns.OldLinks()
    local found = {}
    for _, entry in ipairs(ns.ADDONS) do
        if ns.State(entry.name) == "on" then
            for _, item in ipairs(ns.LinksFrom(entry.name)) do
                if item.status == "old" then found[#found + 1] = item end
            end
        end
    end
    return found
end

function ns.Counts()
    local on, off, missing = 0, 0, 0
    for _, entry in ipairs(ns.ADDONS) do
        local state = ns.State(entry.name)
        if state == "on" then on = on + 1 elseif state == "off" then off = off + 1 else missing = missing + 1 end
    end
    return on, off, missing
end

-- Switches an addon on or off for every character; it takes effect at the
-- next reload.
function ns.SetEnabled(name, on)
    if name == addonName then return end
    local fn = on and "EnableAddOn" or "DisableAddOn"
    Call(fn, name)                           -- every character
    for _, me in ipairs(MyNames()) do
        Call(fn, name, me)                   -- and this one's own setting, which wins
    end
    -- Written to the game's addon settings now, as its own AddOns list does
    -- when you press Okay; without it a reload threw the change away.
    Call("SaveAddOns")
    local loaded = Call("IsAddOnLoaded", name) and true or false
    if on ~= loaded then switched[name] = on else switched[name] = nil end
    -- Remembered over the reload, to check it took.
    if ns.db then
        ns.db.switched = ns.db.switched or {}
        ns.db.switched[name] = switched[name]
    end
    if ns.RefreshWindow then ns.RefreshWindow() end
end

-- Whether any addon will be on or off differently after a reload.
function ns.ReloadNeeded()
    for _, entry in ipairs(ns.ADDONS) do
        local state, _, willBe = ns.State(entry.name)
        if state ~= "missing" and willBe ~= (state == "on") then return true end
    end
    return false
end

-- Opens an addon's own window, the way its entry in the game's addon
-- menu does.
function ns.Open(name)
    local fn = _G[name .. "_OnAddonCompartmentClick"]
    if type(fn) == "function" and ns.State(name) == "on" then
        ns.Try("Open " .. name, fn, name, "LeftButton")
        return true
    end
    return false
end

-- After a reload: did each addon switched before it come on (or go off)?
-- If the game kept one as it was, say so and where to change it instead.
function ns.CheckSwitched()
    local asked = ns.db and ns.db.switched
    if type(asked) ~= "table" then return end
    for name, on in pairs(asked) do
        local loaded = Call("IsAddOnLoaded", name) and true or false
        if loaded ~= on then
            Print(("%s didn't come %s after the reload: the game kept it %s for this character. "
                .. "Change it in the game's AddOns list (Esc, then AddOns), and type /bft debug %s to see what the game reports.")
                :format(ns.Title(name), on and "on" or "off", on and "off" or "on", name))
        end
    end
    ns.db.switched = {}
end

-- /bft debug <addon>: what the game says about it, for a bug report.
function ns.Debug(name)
    local entry
    for _, candidate in ipairs(ns.ADDONS) do
        if candidate.name:lower() == tostring(name):lower() then entry = candidate end
    end
    name = entry and entry.name or name
    local function Show(...) local t = {} for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end return table.concat(t, ", ") end
    Print(name .. ": GetAddOnInfo = " .. Show(Call("GetAddOnInfo", name)) .. "; loaded = " .. tostring(Call("IsAddOnLoaded", name)))
    local states = { "all = " .. tostring(Call("GetAddOnEnableState", name, nil)) }
    for _, me in ipairs(MyNames()) do states[#states + 1] = me .. " = " .. tostring(Call("GetAddOnEnableState", name, me)) end
    Print("Enable state: " .. table.concat(states, "; ") .. (switched[name] ~= nil and ("; switched " .. (switched[name] and "on" or "off") .. " this session") or ""))
end

-- Said once per session: links that need an update.
local function TellOld()
    for _, item in ipairs(ns.OldLinks()) do
        local link = item.link
        Print(("%s needs %s %s or newer for %s; you have %s. Update %s in the CurseForge app.")
            :format(ns.Title(link.from), ns.Title(link.to), link.min, link.what, item.version or "an older one", ns.Title(link.to)))
    end
end
ns.TellOld = TellOld

function ns.StatusText()
    local on, off, missing = ns.Counts()
    local text = ("%d of %d addons on"):format(on, #ns.ADDONS)
    if off > 0 then text = text .. (", %d off"):format(off) end
    if missing > 0 then text = text .. (", %d not installed"):format(missing) end
    return text
end

---------------------------------------------------------------------------
-- Slash commands, saved settings, login
---------------------------------------------------------------------------

local DEFAULTS = { minimapButton = true, minimapAngle = 3.4, welcomed = false }

SLASH_BIZZALSFOREVERTOOLKIT1 = "/bft"
SLASH_BIZZALSFOREVERTOOLKIT2 = "/forevertoolkit"
SlashCmdList.BIZZALSFOREVERTOOLKIT = function(message)
    local command, rest = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command == "" then
        -- Just installed: what you like to do comes first, once.
        if ns.QuickOffered() and not ns.db.quick.shown then
            ns.db.quick.shown = true
            ns.ToggleQuick(true)
        else
            ns.ToggleWindow()
        end
    elseif command == "check" then
        Print(ns.StatusText() .. ".")
        local old = ns.OldLinks()
        if #old > 0 then TellOld() elseif ns.AnyInstalled() then Print("Everything that works together is up to date.") end
    elseif command == "button" then
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
        Print("Minimap button " .. (ns.db.minimapButton and "shown." or "hidden. /bft button brings it back."))
    elseif command == "debug" then
        if rest == "" then Print("/bft debug <addon name>, for example /bft debug ZoomPad") else ns.Debug(rest) end
    elseif command == "start" or command == "quick" then
        ns.ToggleQuick()
    elseif command == "next" then
        ns.ToggleNext()
    elseif command == "pad" or command == "controller" then
        ns.OpenCheck()
    elseif command == "errors" then
        ns.ErrorCommand(rest)
    else
        Print("/bft - the window: your addons, what each adds to the others, on and off")
        Print("/bft next - What should I do next? What is waiting for this character")
        Print("/bft start - Quick start: say what you like to do, and the right addons are on")
        Print("/bft check - which are on, and any that need updating")
        Print("/bft pad - Controller check: do your buttons keep working?")
        Print("/bft button - show or hide the minimap button")
        -- The errors line is added by ErrorLog.lua (once).
    end
end

BINDING_HEADER_BIZZALSFOREVERTOOLKIT = "Bizzal's Forever Toolkit"
BINDING_NAME_BIZZALSFOREVERTOOLKIT_OPEN = "Open Bizzal's Forever Toolkit"
BINDING_NAME_BIZZALSFOREVERTOOLKIT_NEXT = "What should I do next?"

function BizzalsForeverToolkit_OnAddonCompartmentClick()
    ns.ToggleWindow()
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= addonName then return end
        local fresh = type(BizzalsForeverToolkitDB) ~= "table"
        BizzalsForeverToolkitDB = type(BizzalsForeverToolkitDB) == "table" and BizzalsForeverToolkitDB or {}
        ns.db = BizzalsForeverToolkitDB
        if fresh then ns.db.fresh = true end      -- the quick start is offered
        for key, value in pairs(DEFAULTS) do
            if ns.db[key] == nil then ns.db[key] = value end
        end
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        -- A moment after login, once the other addons have loaded.
        C_Timer.After(3, function()
            if not ns.db.welcomed then
                ns.db.welcomed = true
                if ns.QuickOffered() then
                    Print(ns.StatusText() .. ". Type /bft to begin: say what you like to do, and the right ones are on.")
                else
                    Print(ns.StatusText() .. ". Type /bft to see what each one does.")
                end
            end
            ns.Try("TellOld", TellOld)
            ns.Try("CheckSwitched", ns.CheckSwitched)
            ns.Try("TellQuick", ns.TellQuick)
        end)
    end
end)
