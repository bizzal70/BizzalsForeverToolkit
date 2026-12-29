local addonName, ns = ...

-- "What should I do next?" (/bft next, or the button at the top of the
-- Toolkit's window): one short list of what is waiting for this character.
-- It works with the Toolkit alone (repairs, mail, bags, talent points,
-- spells to train) and says more with the other addons there: gear to put on
-- (SwiftQuest), which talent (TalentMate), your plan (SecondOpinion), gear to
-- send (AuctionMate), profession cooldowns (AltGlance).
--
-- Looked at only while the page is open, or when the minimap button's
-- tooltip asks. Only the game's own functions are used: none of its windows
-- are opened or pressed. Armor from the bags is put on when you press the
-- button for it, never by itself.

local WIDTH, PAD, ROW, MAX_ROWS = 660, 14, 50, 11
local WORN_LOW, WORN_HALF = 25, 50     -- percent left on the most worn piece
local FEW_SLOTS, MANY_GREYS = 3, 5

local function Usable(value)
    return value ~= nil and not (issecretvalue and issecretvalue(value))
end
local function Number(value) return Usable(value) and tonumber(value) or nil end
local function Text(value) return Usable(value) and type(value) == "string" and value ~= "" and value or nil end
local function Fighting() return InCombatLockdown and InCombatLockdown() and true or false end
local function Count(n, one, many) return ("%d %s"):format(n, n == 1 and one or many or (one .. "s")) end

-- Another addon's answer, or nil: it may be off, missing or older.
local function Ask(addon, name, ...)
    local fn = _G[name]
    if type(fn) ~= "function" or ns.State(addon) ~= "on" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
end

---------------------------------------------------------------------------
-- What the game says
---------------------------------------------------------------------------

local function LowestDurability()
    local lowest
    if not GetInventoryItemDurability then return nil end
    for slot = 1, 18 do
        local ok, now, full = pcall(GetInventoryItemDurability, slot)
        now, full = ok and Number(now), ok and Number(full)
        if now and full and full > 0 then
            local percent = now / full * 100
            if not lowest or percent < lowest then lowest = percent end
        end
    end
    return lowest
end

local function TalentPoints()
    if not (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits and C_Traits.GetConfigInfo
        and C_Traits.GetTreeCurrencyInfo) then return 0 end
    local ok, points = pcall(function()
        local config = C_ClassTalents.GetActiveConfigID()
        local info = config and C_Traits.GetConfigInfo(config)
        local tree = info and info.treeIDs and info.treeIDs[1]
        local currencies = tree and C_Traits.GetTreeCurrencyInfo(config, tree, false)
        return currencies and currencies[1] and Number(currencies[1].quantity)
    end)
    return ok and points or 0
end

-- "1g 20s 5c", without the parts that are nothing.
local function Money(copper)
    local parts = {}
    for _, coin in ipairs({ { 10000, "g" }, { 100, "s" }, { 1, "c" } }) do
        local n = math.floor(copper / coin[1])
        copper = copper - n * coin[1]
        if n > 0 then parts[#parts + 1] = n .. coin[2] end
    end
    return table.concat(parts, " ")
end

-- Armor with one place to go. Rings, trinkets and weapons have a choice of
-- places, so those are left for you to put on.
local ONE_PLACE = { INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CHEST = 5, INVTYPE_ROBE = 5, INVTYPE_WAIST = 6,
    INVTYPE_LEGS = 7, INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_CLOAK = 15 }

-- The bags in one look: free slots, stacks of greys a vendor buys, and gear
-- SwiftQuest calls an upgrade.
local function Bags()
    local out = { free = 0, slots = 0, greys = 0, gear = {} }
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then return out end
    -- What is meant for another of your characters is not for this one.
    local others = {}
    for _, gift in ipairs(Ask("AuctionMate", "AuctionMate_ForMail") or {}) do
        if type(gift) == "table" and gift.id then others[tonumber(gift.id) or 0] = true end
    end
    for bag = 0, 4 do
        local okSlots, slots = pcall(C_Container.GetContainerNumSlots, bag)
        for slot = 1, okSlots and Number(slots) or 0 do
            out.slots = out.slots + 1
            local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
            if ok and info == nil then
                out.free = out.free + 1
            elseif ok and Usable(info) and type(info) == "table" then
                local link = Text(info.hyperlink)
                if Number(info.quality) == 0 and not info.hasNoValue then out.greys = out.greys + 1 end
                if link and not others[Number(info.itemID) or -1] then
                    local better, why = Ask("SwiftQuest", "SwiftQuest_IsUpgrade", link)
                    if better == true then
                        local place
                        if C_Item and C_Item.GetItemInfoInstant then
                            local okItem, _, _, _, equipLoc = pcall(C_Item.GetItemInfoInstant, link)
                            place = okItem and ONE_PLACE[equipLoc or ""]
                        end
                        out.gear[#out.gear + 1] = { link = link, why = Text(why), bound = info.isBound and true or false, place = place,
                            name = link:match("%[(.-)%]") or "Gear" }
                    end
                end
            end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------

-- Each: { id, text, why, button, open = addon to open, wear = gear }, what
-- matters most first. Nothing here for what isn't waiting.
function ns.NextSteps()
    local list = {}
    local function Add(step) list[#list + 1] = step end
    local bags = Bags()

    local worn = LowestDurability()
    local function Repair()
        Add({ id = "repair", text = worn < 1 and "Repair your gear: something is broken" or "Repair your gear",
            why = ("Your most worn piece has %d%% left. Vendors who sell weapons or armor repair."):format(math.floor(worn + 0.5)) })
    end
    if worn and worn <= WORN_LOW then Repair() end

    local points = TalentPoints()
    if points > 0 then
        local step = Ask("TalentMate", "TalentMate_NextStep")
        local named = type(step) == "table" and Text(step.text)
        local on = ns.State("TalentMate") == "on"
        Add({ id = "talent", text = ("Spend %s"):format(Count(points, "talent point")),
            why = named and ("Next in your build: " .. named .. ".") or on and "TalentMate can show you where they go."
                or "Open your talents to spend them.",
            button = on and "Open TalentMate" or nil, open = on and "TalentMate" or nil })
    end

    -- What can be put on with one press goes first.
    table.sort(bags.gear, function(a, b)
        local first, second = a.bound and a.place and true or false, b.bound and b.place and true or false
        if first ~= second then return first end
        return a.name < b.name
    end)
    local gear = bags.gear[1]
    if gear then
        local ready = gear.bound and gear.place
        local more = #bags.gear > 1 and (" %d more after this one."):format(#bags.gear - 1) or ""
        Add({ id = "gear", text = "Put on " .. gear.name,
            why = (gear.why and ("Better for you: " .. gear.why .. ".") or "Better than what you wear.")
                .. (ready and "" or gear.bound and " It's in your bags." or " It's in your bags, and binds to you once worn.") .. more,
            button = ready and "Put it on" or nil, wear = ready and gear or nil })
    end

    -- From your last visit to your class trainer (Trainer.lua).
    local due, coming, visited = ns.TrainerNews()
    if #due > 0 then
        local names, cost = {}, 0
        for _, spell in ipairs(due) do
            names[#names + 1] = spell.name .. (spell.rank and (" (" .. spell.rank .. ")") or "")
            cost = cost + (spell.cost or 0)
        end
        Add({ id = "train", text = ("Learn %s from your class trainer"):format(Count(#due, "spell")),
            why = (#names <= 3 and (table.concat(names, ", ") .. ".") or ("%s, %s and %d more."):format(names[1], names[2], #names - 2))
                .. (cost > 0 and (" " .. Money(cost) .. " in all.") or "") })
    end

    for _, step in ipairs(Ask("SecondOpinion", "SecondOpinion_NextSteps") or {}) do
        -- A talent to take waits for a point to spend.
        if type(step) == "table" and Text(step.text) and (step.kind ~= "talent" or points > 0) then
            Add({ id = "plan", text = "Your plan: " .. step.text, why = Text(step.why) or "The next step of your SecondOpinion plan.",
                button = "Open your plan", open = "SecondOpinion" })
            break
        end
    end

    -- Nobody has seen their list yet: one visit, and this page knows.
    if not visited then
        Add({ id = "visit", text = "See your class trainer",
            why = "There may be spells to learn. After one visit this page remembers what they teach and tells you when." })
    end

    if ns.QuickOffered() then
        Add({ id = "quick", text = "Say what you like to do", why = "The quick start turns on the addons for it, and turns off the rest.",
            button = "Quick start", quick = true })
    end

    local full = bags.slots > 0 and bags.free <= FEW_SLOTS
    if full or bags.greys >= MANY_GREYS then
        local greys = bags.greys > 0 and ("%s to sell at any vendor."):format(Count(bags.greys, "gray item"))
        Add({ id = "bags", text = full and (bags.free == 0 and "Make room: your bags are full"
                or ("Make room: %s left in your bags"):format(Count(bags.free, "slot"))) or "Sell your gray items",
            why = greys or "Sell, bank or mail what you don't need." })
    end

    if HasNewMail then
        local ok, mail = pcall(HasNewMail)
        if ok and Usable(mail) and mail then
            Add({ id = "mail", text = "Collect your mail", why = "New mail is waiting at any mailbox." })
        end
    end

    local gifts, names, seen = Ask("AuctionMate", "AuctionMate_ForMail") or {}, {}, {}
    for _, gift in ipairs(gifts) do
        local who = type(gift) == "table" and Text(gift.toName)
        if who and not seen[who] then seen[who] = true; names[#names + 1] = who end
    end
    if #names > 0 then
        Add({ id = "send", text = ("Mail %s you bought for %s"):format(Count(#gifts, "item"), #names == 1 and names[1] or "your other characters"),
            why = (#names > 1 and ("For " .. table.concat(names, ", ") .. ". ") or "") .. "Send it from any mailbox." })
    end

    local cooldowns = Ask("AltGlance", "AltGlance_ReadyCooldowns") or {}
    local first = type(cooldowns) == "table" and cooldowns[1]
    if type(first) == "table" and Text(first.name) then
        Add({ id = "cooldown", text = #cooldowns == 1 and (first.name .. " is ready") or Count(#cooldowns, "profession cooldown") .. " ready",
            why = #cooldowns == 1 and (first.mine and "You can craft it now." or ("On " .. tostring(first.who) .. "."))
                or ("%s on %s, and %d more."):format(first.name, tostring(first.who), #cooldowns - 1),
            button = "Open AltGlance", open = "AltGlance" })
    end

    if worn and worn > WORN_LOW and worn <= WORN_HALF then Repair() end

    -- What was looked at and is fine, so an empty list can be trusted.
    local fine = {}
    if worn and worn > WORN_HALF then fine[#fine + 1] = ("gear %d%%"):format(math.floor(worn + 0.5)) end
    if bags.slots > 0 and bags.free > FEW_SLOTS then fine[#fine + 1] = ("%d bag slots free"):format(bags.free) end
    if points == 0 then fine[#fine + 1] = "no talent points left to spend" end
    if ns.State("SwiftQuest") == "on" and #bags.gear == 0 then fine[#fine + 1] = "no better gear in your bags" end
    if visited and #due == 0 then
        fine[#fine + 1] = coming and ("next spell at level %d (%s)"):format(coming.level, coming.name) or "nothing new at your trainer"
    end
    return list, #fine > 0 and ("Checked: " .. table.concat(fine, ", ") .. ".") or nil
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------

local page
local rows = {}
local note            -- what the last press did
local tried           -- the armor being put on

local function Do(step)
    if not step then return end
    if step.quick then
        page:Hide()
        ns.ToggleQuick(true)
    elseif step.open then
        if ns.Open(step.open) then page:Hide()
        else note = ns.Title(step.open) .. " didn't open."; ns.RefreshNext() end
    elseif step.wear then
        if Fighting() then note = "Not in a fight. Put it on once it's over." ns.RefreshNext() return end
        local gear = step.wear
        tried = gear
        note = "Putting on " .. gear.name .. "..."
        if C_Item and C_Item.EquipItemByName then pcall(C_Item.EquipItemByName, gear.link, gear.place) end
        ns.RefreshNext()
        -- Did it go on? Said either way.
        C_Timer.After(1.5, function()
            if tried ~= gear then return end
            tried = nil
            local ok, link = pcall(GetInventoryItemLink, "player", gear.place)
            local on = ok and Text(link) and link:match("item:(%d+)") == gear.link:match("item:(%d+)")
            note = on and ("You're wearing " .. gear.name .. ".") or (gear.name .. " didn't go on. Put it on from your bags.")
            ns.RefreshNext()
        end)
    end
end

local function Create()
    local UI = ns.UI
    page = CreateFrame("Frame", addonName .. "Next", UIParent)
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
    title:SetText("What should I do next?")
    page.lead = UI.Label(page, "GameFontHighlight")
    page.lead:SetPoint("TOPLEFT", PAD, -42)
    page.lead:SetWidth(WIDTH - PAD * 2)
    page.lead:SetTextColor(0.85, 0.83, 0.78)
    for index = 1, MAX_ROWS do
        local row = CreateFrame("Frame", nil, page)
        row:SetSize(WIDTH - PAD * 2, ROW - 4)
        row.bg = UI.Fill(row, 0.09, 0.085, 0.08, 1)
        row.title = UI.Label(row, "GameFontNormal")
        row.title:SetPoint("TOPLEFT", 10, -7)
        row.title:SetWordWrap(true)
        row.why = UI.Label(row, "GameFontHighlight")
        row.why:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -4)
        row.why:SetWordWrap(true)
        row.button = UI.Button(row, 150, 32, "", function() Do(row.step) end)
        row.button:SetPoint("RIGHT", -6, 0)
        row.button.label:SetTextColor(1, 0.85, 0.3)
        -- Y presses the topmost button there is.
        if ns.DPad then ns.DPad.Go(row.button, index) end
        rows[index] = row
    end

    page.addons = UI.Button(page, 150, 32, "All your addons", function()
        page:Hide()
        if not ns.WindowShown() then ns.ToggleWindow() end
    end)
    page.addons:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    -- Made last: the controller's cursor starts on the first button made.
    local close = UI.Button(page, 30, 30, "x", function() page:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -8)
    page.fine = UI.Label(page, "GameFontHighlight")
    page.fine:SetWidth(WIDTH - PAD * 2)
    page.fine:SetWordWrap(true)
    page.fine:SetTextColor(0.65, 0.80, 0.65)
    page.note = UI.Label(page, "GameFontHighlight")
    page.note:SetPoint("BOTTOMLEFT", PAD, PAD + 8)
    page.note:SetWidth(WIDTH - PAD * 3 - 150)

    page:SetWidth(WIDTH)
    page:HookScript("OnHide", function() note, tried = nil, nil end)
    page:Hide()
end

local function Height(label, fallback)
    local ok, height = pcall(label.GetStringHeight, label)
    height = ok and Number(height) or nil
    return height and height > 0 and math.ceil(height) or fallback
end

function ns.RefreshNext()
    if not page or not page:IsShown() then return end
    local ok, list, fine = ns.Try("NextSteps", ns.NextSteps)
    list = ok and list or {}
    local y = -66
    for index, row in ipairs(rows) do
        local step = list[index]
        row.step = step
        row:SetShown(step ~= nil)
        if step then
            local wide = WIDTH - PAD * 2 - 20 - (step.button and 160 or 0)
            row.title:SetWidth(wide)
            row.why:SetWidth(wide)
            row.title:SetText(step.text)
            row.why:SetText(step.why or "")
            row.button:SetShown(step.button ~= nil)
            row.button.label:SetText(step.button or "")
            -- As tall as its words: a plan's step can be long.
            local height = math.max(ROW - 4, Height(row.title, 14) + Height(row.why, 14) + 18)
            row:SetHeight(height)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", PAD, y)
            y = y - height - 4
        end
    end
    page.lead:SetText(not ok and "The list couldn't be made. /bft errors has the details."
        or #list == 0 and "You're all caught up. Go and play!"
        or #list == 1 and "One thing is waiting."
        or ("%d things are waiting, what matters most first."):format(#list))
    page.note:SetText(note or "")
    page.fine:SetText(fine or "")
    page.fine:ClearAllPoints()
    page.fine:SetPoint("TOPLEFT", PAD, y - 4)
    page:SetHeight(-y + (fine and Height(page.fine, 14) + 14 or 0) + 40 + PAD)
    ns.FitWindow(page, WIDTH)
end

function ns.ToggleNext(keep)
    if not page then Create() end
    if page:IsShown() and not keep then page:Hide() return end
    page:Show()
    ns.RefreshNext()
end

function ns.NextPage() return page, rows end

-- For the key binding (Bindings.xml).
function BizzalsForeverToolkit_ToggleNext() ns.ToggleNext() end

-- While it is open it follows what you do; shut, nothing is looked at.
local watch = CreateFrame("Frame")
local waiting = false
for _, event in ipairs({ "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "UPDATE_INVENTORY_DURABILITY", "UPDATE_PENDING_MAIL",
        "TRAIT_CONFIG_UPDATED", "SPELLS_CHANGED", "PLAYER_LEVEL_UP", "GET_ITEM_INFO_RECEIVED", "PLAYER_REGEN_ENABLED" }) do
    pcall(watch.RegisterEvent, watch, event)
end
watch:SetScript("OnEvent", function()
    if waiting or not page or not page:IsShown() then return end
    waiting = true
    C_Timer.After(0.4, function() waiting = false; ns.RefreshNext() end)
end)
