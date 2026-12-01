local addonName, ns = ...

-- Bizzal's Forever Toolkit: one install for all of Bizzal's Forever addons.
-- On CurseForge it lists each of them as a required dependency, so the
-- CurseForge app installs them all; each is still its own addon, updated
-- on its own. In game it shows which are there and what each adds to the
-- others, switches them on and off, and says when one is too old for
-- another's feature to work.

ns.TITLE = "Bizzal's Forever Toolkit"

-- The addons, in the order the window lists them.
ns.ADDONS = {
    { name = "AltGlance", what = "All your characters at a glance, a profession planner, and materials mailed to your bank alt." },
    { name = "AuctionMate", what = "Prices what you sell at the auction house, crafting profit, shopping lists, undercut warnings." },
    { name = "FlightDataRecorder", title = "FDR", what = "Times every flight and counts your next one down to landing." },
    { name = "GamepadMacros", what = "Controller macros: heal yourself, quest item, eat and drink, potion, hearth and more." },
    { name = "GatherLog", what = "Records where you find ore, herbs, fish, chests and rares, and routes you to the best spots." },
    { name = "JunkMate", what = "Sells junk, repairs, makes room in your bags, tidies the bank, prices on tooltips." },
    { name = "MacroKit", what = "Ready-made macros for your class and spec, kept up to date as you level." },
    { name = "MouseTip", what = "Tooltips at the mouse, or in the corner when you use a controller." },
    { name = "RangeShade", what = "Action buttons go red when your target is out of range." },
    { name = "SessionRecap", what = "A running tally of your session: time, gold, experience, quests, loot." },
    { name = "SwiftQuest", what = "Accepts and hands in quests, and points out which reward is an upgrade." },
    { name = "ZoomPad", what = "Big + and - buttons on screen to zoom the camera." },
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
    { from = "GamepadMacros", to = "MacroKit", what = "takes over the controller macros MacroKit used to make" },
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
local function Me()
    local ok, name = pcall(UnitName, "player")
    return ok and type(name) == "string" and name ~= "" and name or nil
end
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
    local me = Me()
    local enabled = me and Call("GetAddOnEnableState", name, me)
    if enabled == nil then enabled = Call("GetAddOnEnableState", name, nil) end
    if enabled == nil then enabled = Call("GetAddOnEnableState", me, name) end
    local willBe = loaded
    if type(enabled) == "number" then willBe = enabled > 0 end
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
    local me = Me()
    if me then Call(fn, name, me) end        -- and this one's own setting, which wins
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
        ns.ToggleWindow()
    elseif command == "check" then
        Print(ns.StatusText() .. ".")
        local old = ns.OldLinks()
        if #old == 0 then Print("Everything that works together is up to date.") else TellOld() end
    elseif command == "button" then
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
        Print("Minimap button " .. (ns.db.minimapButton and "shown." or "hidden. /bft button brings it back."))
    elseif command == "errors" then
        ns.ErrorCommand(rest)
    else
        Print("/bft - the window: your addons, what each adds to the others, on and off")
        Print("/bft check - which are on, and any that need updating")
        Print("/bft button - show or hide the minimap button")
        Print("/bft errors - any errors this addon hit (copy for a bug report)")
    end
end

function BizzalsForeverToolkit_OnAddonCompartmentClick()
    ns.ToggleWindow()
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= addonName then return end
        BizzalsForeverToolkitDB = type(BizzalsForeverToolkitDB) == "table" and BizzalsForeverToolkitDB or {}
        ns.db = BizzalsForeverToolkitDB
        for key, value in pairs(DEFAULTS) do
            if ns.db[key] == nil then ns.db[key] = value end
        end
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        -- A moment after login, once the other addons have loaded.
        C_Timer.After(3, function()
            if not ns.db.welcomed then
                ns.db.welcomed = true
                Print(ns.StatusText() .. ". Type /bft to see them all and what each adds to the others.")
            end
            ns.Try("TellOld", TellOld)
        end)
    end
end)
