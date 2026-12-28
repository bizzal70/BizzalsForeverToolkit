local addonName, ns = ...

-- The window: every addon in two columns. Each shows its version, whether
-- it's on, an Open button for its own window, an On/Off switch, a line
-- saying what it does, and a line for each thing it adds when another of
-- the addons is there too (green when working, grey when the other is
-- missing or off, orange when the other needs updating).

local WIDTH, PAD, GAP = 880, 14, 12
local COLUMN = (WIDTH - PAD * 2 - GAP) / 2
local ROW = 46
local ACCENT_R, ACCENT_G, ACCENT_B = 0.85, 0.63, 0.40

local window, blocks, footer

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

local STATE_WORDS = {
    on = { "On", 0.40, 0.90, 0.40 },
    off = { "Off", 0.80, 0.78, 0.74 },
    missing = { "Not installed", 0.80, 0.78, 0.74 },
}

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

local function CreateBlock(entry)
    local block = CreateFrame("Frame", nil, window)
    block.name = entry.name
    block.bg = Fill(block, 0.09, 0.085, 0.08, 1)

    block.icon = block:CreateTexture(nil, "ARTWORK")
    block.icon:SetSize(26, 26)
    block.icon:SetPoint("TOPLEFT", 8, -8)
    block.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    block.title = Label(block, "GameFontNormal")
    block.title:SetPoint("TOPLEFT", 42, -8)

    block.toggle = Button(block, 46, 22, "", function()
        local state, _, willBe = ns.State(entry.name)
        if state ~= "missing" then ns.SetEnabled(entry.name, not willBe) end
    end)
    block.toggle:SetPoint("TOPRIGHT", -6, -6)
    block.open = Button(block, 52, 22, "Open", function()
        if ns.Open(entry.name) then window:Hide() end
    end)
    block.open:SetPoint("RIGHT", block.toggle, "LEFT", -6, 0)

    block.state = Label(block, "GameFontHighlightSmall", "RIGHT")
    block.state:SetPoint("RIGHT", block.open, "LEFT", -8, 0)

    -- What it does, and what it adds with the others: wrapped onto as many
    -- lines as they need (placed by Layout, once their height is known).
    block.what = Label(block, "GameFontHighlightSmall")
    block.what:SetTextColor(0.85, 0.83, 0.78)   -- light on the dark block, easy to read
    block.what:SetWordWrap(true)
    block.what:SetWidth(COLUMN - 50)
    block.what:SetText(entry.what)

    block.links = {}
    for index, _ in ipairs(ns.LinksFrom(entry.name)) do
        local line = Label(block, "GameFontHighlightSmall")
        line:SetWordWrap(true)
        line:SetWidth(COLUMN - 50)
        block.links[index] = line
    end
    block:SetSize(COLUMN, ROW)
    return block
end

local function TextHeight(label, fallback)
    local ok, height = pcall(label.GetStringHeight, label)
    height = ok and tonumber(height) or nil
    if not height or height <= 0 then return fallback end
    return math.ceil(height)
end

-- Each block as tall as its wrapped text; the columns stacked; the window
-- as tall as the longer column.
local TOP = -48
local function Layout()
    local columnHeight = { 0, 0 }
    local half = math.ceil(#blocks / 2)
    for index, block in ipairs(blocks) do
        local y = -28
        block.what:ClearAllPoints()
        block.what:SetPoint("TOPLEFT", 42, y)
        y = y - TextHeight(block.what, 12) - 3
        for _, line in ipairs(block.links) do
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", 42, y)
            y = y - TextHeight(line, 12) - 2
        end
        block.height = math.max(ROW, -y + 6)
        block:SetHeight(block.height)
        local column = index <= half and 1 or 2
        block:ClearAllPoints()
        block:SetPoint("TOPLEFT", PAD + (column - 1) * (COLUMN + GAP), TOP - columnHeight[column])
        columnHeight[column] = columnHeight[column] + block.height + 6
    end
    local y = TOP - math.max(columnHeight[1], columnHeight[2]) - 4
    footer:ClearAllPoints()
    footer:SetPoint("TOPLEFT", PAD, y)
    footer:SetPoint("TOPRIGHT", -PAD, y)
    window:SetHeight(-y + 28 + PAD)
    window.laidOut = -y
end
ns.LayoutWindow = Layout

function ns.RefreshWindow()
    if not window or not window:IsShown() then return end
    window.status:SetText(ns.StatusText())
    for _, block in ipairs(blocks) do
        local name = block.name
        local state, version, willBe = ns.State(name)
        local icon = (C_AddOns and C_AddOns.GetAddOnMetadata and select(2, pcall(C_AddOns.GetAddOnMetadata, name, "IconTexture")))
        block.icon:SetTexture(type(icon) == "string" and icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        block.icon:SetDesaturated(state ~= "on")
        block.title:SetText(ns.Title(name) .. (version and ("  |cff888888" .. version .. "|r") or ""))
        local words = STATE_WORDS[state] or STATE_WORDS.missing
        local text, r, g, b = words[1], words[2], words[3], words[4]
        if state ~= "missing" and willBe ~= (state == "on") then
            text, r, g, b = (willBe and "On" or "Off") .. " after reload", 1, 0.82, 0
        end
        block.state:SetText(text)
        block.state:SetTextColor(r, g, b)
        block.open:SetShown(state == "on" and type(_G[name .. "_OnAddonCompartmentClick"]) == "function")
        block.toggle:SetShown(state ~= "missing")
        block.toggle.label:SetText(willBe and "Turn off" or "Turn on")
        block.toggle:SetWidth(willBe and 58 or 56)
        for index, item in ipairs(ns.LinksFrom(name)) do
            local line = block.links[index]
            if line then
                local words2, lr, lg, lb = ns.LinkText(item)
                line:SetText(words2)
                line:SetTextColor(lr, lg, lb)
            end
        end
    end
    local reload = ns.ReloadNeeded()
    footer.reload:SetShown(reload)
    footer.note:ClearAllPoints()
    if reload then footer.note:SetPoint("LEFT", footer.reload, "RIGHT", 10, 0) else footer.note:SetPoint("LEFT") end
    footer.note:SetText(reload and "Switching addons on or off takes effect when you reload."
        or "Each addon updates on its own in the CurseForge app.")
    footer.button.label:SetText(ns.db.minimapButton and "Minimap button: shown" or "Minimap button: hidden")
    Layout()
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
    local close = Button(window, 28, 28, "x", function() window:Hide() end)
    close.label:SetFontObject("GameFontHighlight")
    close:SetPoint("TOPRIGHT", -8, -8)

    blocks = {}
    for _, entry in ipairs(ns.ADDONS) do
        blocks[#blocks + 1] = CreateBlock(entry)
    end

    footer = CreateFrame("Frame", nil, window)
    footer:SetHeight(28)
    footer.reload = Button(footer, 130, 26, "Reload to apply", function() ReloadUI() end)
    footer.reload.label:SetTextColor(1, 0.85, 0.3)
    footer.reload:SetPoint("LEFT")
    if ns.DPad then ns.DPad.Go(footer.reload) end
    footer.note = Label(footer, "GameFontHighlightSmall")
    footer.note:SetTextColor(0.85, 0.83, 0.78)
    footer.note:SetPoint("LEFT", footer.reload, "RIGHT", 10, 0)
    footer.button = Button(footer, 170, 26, "", function()
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
        ns.RefreshWindow()
    end)
    footer.button:SetPoint("RIGHT")
    footer.check = Button(footer, 130, 26, "Controller check", function()
        window:Hide()
        ns.OpenCheck(true)
    end)
    footer.check:SetPoint("RIGHT", footer.button, "LEFT", -8, 0)
    window:SetWidth(WIDTH)
    Layout()
    window:HookScript("OnShow", function() ns.RefreshWindow() end)   -- not SetScript: that wipes the controller's part
    window:Hide()   -- a new frame starts shown; ToggleWindow shows it
end

function ns.ToggleWindow()
    if not window then Create() end
    if window:IsShown() then
        window:Hide()
    else
        window:Show()
        ns.RefreshWindow()
        ns.FitWindow(window, WIDTH)
    end
end

function ns.Window() return window, blocks, footer end
function ns.WindowShown() return window and window:IsShown() and true or false end

-- For the key binding (Bindings.xml).
function BizzalsForeverToolkit_ToggleWindow() ns.ToggleWindow() end

