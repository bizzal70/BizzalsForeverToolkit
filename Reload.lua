local addonName, ns = ...

-- "One reload to finish". The game can refuse a reload an addon asks for
-- (seen on a controller, 28 Dec 2026: Reload() blocked). So the Toolkit never
-- asks: this small card's button is one of the game's own action buttons
-- that runs its /reload, and Y is bound straight to it.
-- Such a button locks its window in a fight, so the card closes when one
-- starts and doesn't open during one.

local WIDTH, PAD = 460, 16
local GO = addonName .. "ReloadGo"      -- "...Go": other addons' windows leave Y to it

local card, owner

local function Fighting() return InCombatLockdown and InCombatLockdown() and true or false end

local function BindY()
    if Fighting() or not (SetOverrideBindingClick and ClearOverrideBindings) then return end
    local ok, action = pcall(GetBindingAction or function() end, "PAD4", true)
    if ok and action == "CLICK " .. GO .. ":LeftButton" then return end
    ClearOverrideBindings(owner)
    SetOverrideBindingClick(owner, true, "PAD4", GO)
end

local function Unbind()
    if ClearOverrideBindings and not Fighting() then ClearOverrideBindings(owner) end
end

local function Create()
    local UI = ns.UI
    owner = CreateFrame("Frame")
    card = CreateFrame("Frame", addonName .. "Reload", UIParent)
    card:SetFrameStrata("DIALOG")
    card:SetClampedToScreen(true)
    card:EnableMouse(true)
    card:SetPoint("CENTER")
    card:SetSize(WIDTH, 172)
    UI.Fill(card, 0.05, 0.05, 0.06, 0.97)
    UI.Border(card)
    tinsert(UISpecialFrames, card:GetName())
    ns.CloseWithPadB(card, card:GetName())
    card.padHints = function() return { close = "Later" } end

    local title = UI.Label(card, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", PAD, -PAD)
    title:SetTextColor(1, 0.85, 0.6)
    title:SetText("One reload to finish")
    card.text = UI.Label(card, "GameFontHighlight")
    card.text:SetPoint("TOPLEFT", PAD, -46)
    card.text:SetWidth(WIDTH - PAD * 2)
    card.text:SetWordWrap(true)
    if card.text.SetSpacing then card.text:SetSpacing(4) end

    -- Made first, so the controller's cursor starts on it. No OnClick of ours:
    -- the game's own runs the /reload.
    local go = CreateFrame("Button", GO, card, "SecureActionButtonTemplate")
    go:SetSize(210, 36)
    go:SetPoint("BOTTOMLEFT", PAD, PAD)
    go:RegisterForClicks("AnyUp", "AnyDown")
    go:SetAttribute("type", "macro")
    go:SetAttribute("macrotext", "/reload")
    UI.Fill(go, 0.20, 0.15, 0.09, 1)
    local hover = go:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.10)
    go.label = UI.Label(go, "GameFontNormal", "CENTER")
    go.label:SetPoint("CENTER")
    go.label:SetText("Reload now")
    go.label:SetTextColor(1, 0.85, 0.3)
    go.padDoes = "Reload now"
    card.go = go
    if ns.DPad then ns.DPad.Go(go) end           -- the Y picture and the hint
    card.later = UI.Button(card, 210, 36, "Later", function() card:Hide() end)
    card.later:SetPoint("LEFT", go, "RIGHT", 8, 0)

    card:HookScript("OnHide", Unbind)
    local since = 0
    card:HookScript("OnUpdate", function(_, elapsed)     -- the game's menus take Y back
        since = since + (elapsed or 0)
        if since < 0.3 then return end
        since = 0
        BindY()
    end)
    -- Comes just before the game locks such windows.
    card:RegisterEvent("PLAYER_REGEN_DISABLED")
    card:HookScript("OnEvent", function()
        if card:IsShown() then
            card:Hide()
            ns.Print("Your choice is saved. Type /reload after the fight to finish.")
        end
    end)
    card:Hide()
end

-- what: what was just done, in a sentence.
function ns.AskReload(what)
    if Fighting() then
        ns.Print((what and what .. " " or "") .. "Type /reload after the fight to finish.")
        return
    end
    if not card then Create() end
    card.text:SetText((what and what .. "\n" or "") .. "Addons turn on and off when the screen reloads. It takes a few seconds. Typing /reload does the same.")
    card:Show()
    BindY()
    ns.FitWindow(card, WIDTH)
end

function ns.ReloadCard() return card end
