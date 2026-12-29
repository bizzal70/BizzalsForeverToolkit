local addonName, ns = ...

-- A button on the minimap's rim: click it for the window, drag it around
-- the rim to move it. Hidden with /bft button or from the window.

local button = CreateFrame("Button", addonName .. "MinimapButton", Minimap)
button:SetSize(31, 31)
button:SetFrameStrata("MEDIUM")
button:SetFrameLevel(8)
button:RegisterForDrag("LeftButton")
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
button:Hide()

local background = button:CreateTexture(nil, "BACKGROUND")
background:SetSize(24, 24)
background:SetPoint("CENTER")
background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

local icon = button:CreateTexture(nil, "ARTWORK")
icon:SetSize(18, 18)
icon:SetPoint("CENTER")
icon:SetTexture("Interface\\Icons\\Trade_Engineering")
icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local border = button:CreateTexture(nil, "OVERLAY")
border:SetSize(50, 50)
border:SetPoint("TOPLEFT")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

-- A small orange ! when an addon needs updating for another to work.
local alert = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
alert:SetPoint("TOPRIGHT", 2, 2)
alert:SetText("|cffff9933!|r")
alert:Hide()

local function Place()
    local angle = ns.db.minimapAngle or 3.4
    local radius = Minimap:GetWidth() / 2 + 5
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function FollowCursor(self)
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
        self:SetScript("OnUpdate", nil)
        return
    end
    local centerX, centerY = Minimap:GetCenter()
    local cursorX, cursorY = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    ns.db.minimapAngle = math.atan2(cursorY / scale - centerY, cursorX / scale - centerX)
    Place()
end

button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", FollowCursor) end)
button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
button:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
-- The tooltip goes first: it would stay up over the window.
button:SetScript("OnClick", function() GameTooltip:Hide(); ns.ToggleWindow() end)
button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(ns.TITLE)
    GameTooltip:AddLine(ns.StatusText(), 0.8, 0.8, 0.8)
    for _, item in ipairs(ns.OldLinks()) do
        GameTooltip:AddLine("Update " .. ns.Title(item.link.to) .. " to " .. item.link.min, 1, 0.6, 0.2)
    end
    local ok, steps = pcall(ns.NextSteps)
    if ok and steps[1] then
        GameTooltip:AddLine("Next: " .. steps[1].text, 0.45, 0.85, 0.45)
        if #steps > 1 then GameTooltip:AddLine(("and %d more waiting (/bft next)"):format(#steps - 1), 0.8, 0.8, 0.8) end
    end
    GameTooltip:AddLine("Click: your addons", 1, 1, 1)
    GameTooltip:AddLine("Drag: move this button", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)

function ns.UpdateMinimapButton()
    if not ns.db then return end
    if ns.db.minimapButton then
        Place()
        button:Show()
        local ok, old = pcall(ns.OldLinks)
        alert:SetShown(ok and #old > 0)
    else
        button:Hide()
    end
end
ns.minimapButton = button

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function() ns.UpdateMinimapButton() end)
