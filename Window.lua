local addonName, ns = ...

-- The window: every addon as a tile, in three columns by what it helps with.
-- A tile has only its name and a few words; what is off, missing or too old
-- says so. The one you are on is explained below, in full: what it does,
-- what it adds with the others, and its Open and Turn off buttons. The box
-- below keeps one height, so nothing jumps while you move.
--
-- With a controller, moving onto a tile explains it, A goes to its buttons,
-- and B comes back to the tile.

local WIDTH, PAD, GAP = 880, 14, 10
local COLUMN = (WIDTH - PAD * 2 - GAP * 2) / 3
local TILE, HEAD, TOP = 46, 24, 50
local BUTTONS = 170                     -- the column of buttons in the box
local ACCENT_R, ACCENT_G, ACCENT_B = 0.85, 0.63, 0.40

local window, tiles, detail, footer
local chosen                            -- the name of the addon explained

local function Fill(frame, r, g, b, a, layer)
    local texture = frame:CreateTexture(nil, layer or "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, a)
    return texture
end

local function Label(parent, font, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    return label
end

-- A plain button, big enough to tap: a dark box that lights up under the
-- mouse or the gamepad cursor.
local function Button(parent, width, height, text, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, height)
    button.bg = Fill(button, 0.20, 0.15, 0.09, 1)
    local hover = button:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.10)
    button.label = Label(button, "GameFontHighlightSmall", "CENTER")
    button.label:SetPoint("CENTER")
    button.label:SetText(text)
    button:SetScript("OnClick", onClick)
    return button
end

-- The thin gold-brown line round a window.
local function Border(frame)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
            { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local edge = frame:CreateTexture(nil, "BORDER")
        edge:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 0.6)
        edge:SetPoint(side[1])
        edge:SetPoint(side[2])
        if side[3] then edge:SetHeight(1) else edge:SetWidth(1) end
    end
end

ns.UI = { Fill = Fill, Label = Label, Button = Button, Border = Border }   -- for Check.lua

-- The words for a link, and their colour.
function ns.LinkText(item)
    local link, other = item.link, ns.Title(item.link.to)
    if item.status == "working" then
        return "+ With " .. other .. ": " .. link.what, 0.45, 0.85, 0.45
    elseif item.status == "old" then
        return "! Update " .. other .. " to " .. link.min .. " for: " .. link.what, 1, 0.6, 0.2
    elseif item.status == "off" then
        return "Turn on " .. other .. " for: " .. link.what, 0.78, 0.76, 0.72
    end
    return "Install " .. other .. " for: " .. link.what, 0.78, 0.76, 0.72
end

-- What a tile says at its right end, only when there is something to say.
local function StateWords(name)
    local state, version, willBe = ns.State(name)
    if state == "missing" then return "Not installed", 0.80, 0.78, 0.74, state, version, willBe end
    if willBe ~= (state == "on") then return (willBe and "On" or "Off") .. " after reload", 1, 0.82, 0, state, version, willBe end
    if state == "off" then return "Off", 1, 0.45, 0.35, state, version, willBe end
    for _, item in ipairs(ns.LinksFrom(name)) do
        if item.status == "old" then return "Update " .. ns.Title(item.link.to), 1, 0.6, 0.2, state, version, willBe end
    end
    return "", 1, 1, 1, state, version, willBe
end

local function IconOf(name)
    local ok, icon = pcall(C_AddOns.GetAddOnMetadata, name, "IconTexture")
    return ok and type(icon) == "string" and icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function Icon(parent, size)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetSize(size, size)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    return icon
end

-- The controller's cursor onto one of this window's own buttons.
local function MoveTo(button)
    local nav = SmartNavigation
    if not (button and nav and nav.SetTargetButtonForFrame) or not (ns.PadHints and ns.PadHints.PadUI()) then return false end
    if InCombatLockdown and InCombatLockdown() then return false end
    pcall(nav.RefreshButtonGroups, nav, window)
    return (pcall(nav.SetTargetButtonForFrame, nav, window, button))
end

local function TileOf(name)
    for _, tile in ipairs(tiles) do if tile.name == name then return tile end end
end

local function Choose(name)
    if chosen == name then return end
    chosen = name
    ns.RefreshWindow()
end
ns.ChooseAddon = Choose

local function CreateTile(entry)
    local tile = Button(window, COLUMN, TILE - 4, "", function()
        Choose(entry.name)
        MoveTo(detail.open:IsShown() and detail.open or detail.toggle:IsShown() and detail.toggle or nil)
    end)
    tile.name, tile.padDoes = entry.name, "Choose"
    tile.bg:SetColorTexture(0.09, 0.085, 0.08, 1)
    tile.label:Hide()
    tile.mark = tile:CreateTexture(nil, "BORDER")      -- the one explained below
    tile.mark:SetAllPoints()
    tile.mark:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 0.28)
    tile.icon = Icon(tile, 30)
    tile.icon:SetPoint("LEFT", 6, 0)
    tile.title = Label(tile, "GameFontNormal")
    tile.title:SetPoint("TOPLEFT", 44, -6)
    tile.state = Label(tile, "GameFontHighlightSmall", "RIGHT")
    tile.state:SetPoint("TOPRIGHT", -8, -7)
    tile.short = Label(tile, "GameFontHighlight")
    tile.short:SetPoint("TOPLEFT", 44, -23)
    tile.short:SetWidth(COLUMN - 50)
    tile.short:SetTextColor(0.85, 0.83, 0.78)
    tile.short:SetText(entry.short)
    return tile
end

local function TextHeight(label, fallback)
    local ok, height = pcall(label.GetStringHeight, label)
    height = ok and tonumber(height) or nil
    if not height or height <= 0 then return fallback end
    return math.ceil(height)
end

-- The box's words for one addon; gives the height they need.
local function Explain(name)
    local entry = ns.Entry(name)
    local _, version = ns.State(name)
    detail.title:SetText(ns.Title(name) .. (version and ("  |cff999999" .. version .. "|r") or ""))
    detail.what:SetText(entry.what)
    local links = ns.LinksFrom(name)
    local y = -40 - TextHeight(detail.what, 14) - 8
    for index, line in ipairs(detail.links) do
        local item = links[index]
        line:SetShown(item ~= nil)
        if item then
            local words, r, g, b = ns.LinkText(item)
            line:SetText(words)
            line:SetTextColor(r, g, b)
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", 56, y)
            y = y - TextHeight(line, 14) - 3
        end
    end
    return -y + 8
end

-- As tall as the addon with the most to say: measured once each time the
-- window opens, as what is installed changes the words.
local function Measure()
    local tallest = 110
    for _, entry in ipairs(ns.ADDONS) do tallest = math.max(tallest, Explain(entry.name)) end
    detail:SetHeight(tallest)
    window.boxHeight = tallest
    local y = TOP + HEAD + window.most * TILE + 6
    detail:ClearAllPoints()
    detail:SetPoint("TOPLEFT", PAD, -y)
    window:SetHeight(y + tallest + 8 + 32 + PAD)
end

function ns.RefreshWindow()
    if not window or not window:IsShown() then return end
    window.status:SetText(ns.StatusText())
    for _, tile in ipairs(tiles) do
        local words, r, g, b, state = StateWords(tile.name)
        tile.icon:SetTexture(IconOf(tile.name))
        tile.icon:SetDesaturated(state ~= "on")
        tile.title:SetText(ns.Title(tile.name))
        tile.state:SetText(words)
        tile.state:SetTextColor(r, g, b)
        tile:SetAlpha(state == "missing" and 0.6 or 1)
        tile.mark:SetShown(tile.name == chosen)
    end
    local _, _, _, _, state, _, willBe = StateWords(chosen)
    detail.icon:SetTexture(IconOf(chosen))
    detail.icon:SetDesaturated(state ~= "on")
    Explain(chosen)
    detail.open:SetShown(state == "on" and type(_G[chosen .. "_OnAddonCompartmentClick"]) == "function")
    detail.toggle:SetShown(state ~= "missing")
    detail.toggle.label:SetText(willBe and "Turn off" or "Turn on")
    detail.missing:SetShown(state == "missing")

    local reload = ns.ReloadNeeded()
    footer.reload:SetShown(reload)
    footer.note:ClearAllPoints()
    if reload then footer.note:SetPoint("LEFT", footer.reload, "RIGHT", 10, 0) else footer.note:SetPoint("LEFT") end
    footer.note:SetText(reload and "Takes effect when you reload." or "")
    footer.button.label:SetText(ns.db.minimapButton and "Minimap button: shown" or "Minimap button: hidden")
end

-- Scaled down to fit the screen (a handheld's is small).
function ns.FitWindow(frame, width)
    local height = frame:GetHeight()
    local okScreen, screenWidth, screenHeight = pcall(function() return UIParent:GetWidth(), UIParent:GetHeight() end)
    local scale = 1
    if okScreen and type(screenWidth) == "number" and type(screenHeight) == "number" and screenWidth > 0 and screenHeight > 0 then
        scale = math.min(1, screenWidth * 0.96 / width, screenHeight * 0.92 / height)
    end
    pcall(frame.SetScale, frame, scale)
end

local function Create()
    window = CreateFrame("Frame", addonName .. "Window", UIParent)
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function(self) self:StartMoving() end)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- Remembered, so it opens where you put it next time.
        local point, _, relativePoint, x, y = self:GetPoint()
        if point then ns.db.windowPoint = { point, relativePoint, x, y } end
    end)
    -- Where you last put it, or the middle.
    local saved = ns.db and ns.db.windowPoint
    if type(saved) == "table" and saved[1] then
        window:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
    else
        window:SetPoint("CENTER")
    end
    Fill(window, 0.05, 0.05, 0.06, 0.97)
    Border(window)
    tinsert(UISpecialFrames, window:GetName())   -- Escape closes it
    -- So does the controller's B, wherever the cursor is; and the cursor goes in.
    ns.CloseWithPadB(window, window:GetName())

    local title = Label(window, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", PAD, -PAD)
    title:SetText(ns.TITLE)
    title:SetTextColor(1, 0.85, 0.6)
    window.status = Label(window, "GameFontHighlightSmall")
    window.status:SetPoint("LEFT", title, "RIGHT", 14, -1)
    -- The tiles, three columns by what they help with.
    tiles, window.heads, window.most = {}, {}, 0
    chosen = ns.ADDONS[1].name
    for column, group in ipairs(ns.GROUPS) do
        local x = PAD + (column - 1) * (COLUMN + GAP)
        local head = Label(window, "GameFontNormal")
        head:SetPoint("TOPLEFT", x + 2, -TOP - 2)
        head:SetTextColor(1, 0.85, 0.6)
        head:SetText(group)
        window.heads[column] = head
        local count = 0
        for _, entry in ipairs(ns.ADDONS) do
            if entry.group == column then
                local tile = CreateTile(entry)
                tile:SetPoint("TOPLEFT", x, -TOP - HEAD - count * TILE)
                tiles[#tiles + 1] = tile
                count = count + 1
            end
        end
        window.most = math.max(window.most, count)
    end
    chosen = tiles[1].name

    -- The box about the chosen one.
    detail = CreateFrame("Frame", nil, window)
    window.detail = detail
    detail:SetWidth(WIDTH - PAD * 2)
    Fill(detail, 0.09, 0.085, 0.08, 1)
    detail.icon = Icon(detail, 38)
    detail.icon:SetPoint("TOPLEFT", 9, -10)
    detail.title = Label(detail, "GameFontNormalLarge")
    detail.title:SetPoint("TOPLEFT", 56, -12)
    detail.what = Label(detail, "GameFontHighlight")
    detail.what:SetPoint("TOPLEFT", 56, -36)
    detail.what:SetWordWrap(true)
    detail.what:SetWidth(WIDTH - PAD * 2 - 56 - BUTTONS - 20)
    local mostLinks = 0
    for _, entry in ipairs(ns.ADDONS) do mostLinks = math.max(mostLinks, #ns.LinksFrom(entry.name)) end
    detail.links = {}
    for index = 1, mostLinks do
        local line = Label(detail, "GameFontHighlight")
        line:SetWordWrap(true)
        line:SetWidth(WIDTH - PAD * 2 - 56 - BUTTONS - 20)
        detail.links[index] = line
    end
    detail.open = Button(detail, BUTTONS, 34, "Open", function()
        if ns.Open(chosen) then window:Hide() end
    end)
    detail.open.label:SetTextColor(1, 0.85, 0.3)
    detail.open:SetPoint("TOPRIGHT", -8, -10)
    detail.toggle = Button(detail, BUTTONS, 34, "", function()
        local state, _, willBe = ns.State(chosen)
        if state ~= "missing" then ns.SetEnabled(chosen, not willBe) end
    end)
    detail.toggle:SetPoint("TOPRIGHT", -8, -50)
    detail.missing = Label(detail, "GameFontHighlight", "RIGHT")
    detail.missing:SetPoint("TOPRIGHT", -12, -14)
    detail.missing:SetWidth(BUTTONS)
    detail.missing:SetWordWrap(true)
    detail.missing:SetText("Not installed. Get it in the CurseForge app.")

    -- The controller's cursor arriving on a tile explains it.
    local follow = window.SmartNavigationOnSelect
    window.SmartNavigationOnSelect = function(self, button)
        if follow then follow(self, button) end
        if button and button.name and TileOf(button.name) == button then ns.Try("Choose", Choose, button.name) end
    end
    -- B on the box's buttons goes back to the tile; anywhere else it closes.
    local function InBox()
        if not (ns.PadHints and ns.PadHints.PadUI()) then return false end
        local button = ns.PadHints.Current(window)
        return button ~= nil and (button == detail.open or button == detail.toggle)
    end
    window.padBack = function() return InBox() and MoveTo(TileOf(chosen)) end
    window.padHints = function() return { close = InBox() and "Back to the list" or "Close" } end

    -- Made after the tiles: the controller's cursor starts on the first button made.
    window.next = Button(window, 220, 32, "What should I do next?", function()
        window:Hide()
        ns.ToggleNext(true)
    end)
    window.next.label:SetTextColor(1, 0.85, 0.3)
    window.next:SetPoint("TOPRIGHT", -48, -8)
    if ns.DPad then ns.DPad.Go(window.next, 2) end     -- Y, unless a reload is waiting
    local close = Button(window, 32, 32, "x", function() window:Hide() end)
    close.label:SetFontObject("GameFontHighlight")
    close:SetPoint("TOPRIGHT", -8, -8)

    footer = CreateFrame("Frame", nil, window)
    footer:SetHeight(32)
    footer.reload = Button(footer, 130, 32, "Reload to apply", function()
        window:Hide()
        ns.AskReload()
    end)
    footer.reload.label:SetTextColor(1, 0.85, 0.3)
    footer.reload:SetPoint("LEFT")
    if ns.DPad then ns.DPad.Go(footer.reload, 1) end
    footer.note = Label(footer, "GameFontHighlightSmall")
    footer.note:SetTextColor(0.85, 0.83, 0.78)
    footer.note:SetPoint("LEFT", footer.reload, "RIGHT", 10, 0)
    footer.button = Button(footer, 170, 32, "", function()
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
        ns.RefreshWindow()
    end)
    footer.button:SetPoint("RIGHT")
    footer.check = Button(footer, 130, 32, "Controller check", function()
        window:Hide()
        ns.OpenCheck(true)
    end)
    footer.check:SetPoint("RIGHT", footer.button, "LEFT", -8, 0)
    footer.quick = Button(footer, 110, 32, "Quick start", function()
        window:Hide()
        ns.ToggleQuick(true)
    end)
    footer.quick:SetPoint("RIGHT", footer.check, "LEFT", -8, 0)
    footer:SetPoint("BOTTOMLEFT", PAD, PAD)
    footer:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    window:SetWidth(WIDTH)
    window:HookScript("OnShow", function() Measure(); ns.RefreshWindow() end)   -- not SetScript: that wipes the controller's part
    window:Hide()   -- a new frame starts shown; ToggleWindow shows it
end

function ns.ToggleWindow()
    if not window then Create() end
    if window:IsShown() then
        window:Hide()
    else
        window:Show()
        Measure()
        ns.RefreshWindow()
        ns.FitWindow(window, WIDTH)
    end
end

function ns.Window() return window, tiles, footer end
function ns.WindowShown() return window and window:IsShown() and true or false end

-- For the key binding (Bindings.xml).
function BizzalsForeverToolkit_ToggleWindow() ns.ToggleWindow() end

