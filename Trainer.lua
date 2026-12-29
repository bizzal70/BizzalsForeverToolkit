local _, ns = ...

-- What your class trainer still has for this character. The game's spellbook
-- doesn't say (a level 10 warlock with four spells to learn was told there
-- was nothing, 28 Dec 2026), but the trainer's own list does. So each time
-- you talk to your class trainer the list is remembered, for this character
-- only, and "What should I do next?" says when something on it is due.
-- Only read: nothing is bought, and the game's window isn't touched.

local SETTLE = 0.4      -- the list arrives in a few goes
local MANY = 5          -- a riding or weapon trainer has fewer than this

local open, seen, waiting = false, false, false

local function Usable(value) return value ~= nil and not (issecretvalue and issecretvalue(value)) end
local function Level()
    local ok, level = pcall(UnitLevel, "player")
    return ok and Usable(level) and tonumber(level) or nil
end

local function Char()
    if type(BizzalsForeverToolkitCharDB) ~= "table" then BizzalsForeverToolkitCharDB = {} end
    return BizzalsForeverToolkitCharDB
end

-- The words under the trainer's name ("Warlock Trainer") name your class.
-- true, false, or nil when they can't be read.
local function SaysMyClass()
    local ok, answer = pcall(function()
        local class = UnitClass("player")
        local data = C_TooltipInfo.GetUnit("npc")
        if not Usable(class) or type(data) ~= "table" then return nil end
        for index = 2, 3 do
            local line = data.lines and data.lines[index]
            local text = line and line.leftText
            if Usable(text) and type(text) == "string" and text:lower():find(class:lower(), 1, true) then return true end
        end
        return false
    end)
    if ok then return answer end
end

local function Filtered(kind)
    if type(GetTrainerServiceTypeFilter) ~= "function" then return false end
    local ok, on = pcall(GetTrainerServiceTypeFilter, kind)
    return ok and on == false
end

local function Shares(kept, list)
    local names = {}
    for _, spell in ipairs(kept) do names[spell.name .. (spell.rank or "")] = true end
    for _, spell in ipairs(list) do if names[spell.name .. (spell.rank or "")] then return true end end
    return false
end

local function Read()
    if not open or type(GetNumTrainerServices) ~= "function" then return end
    if type(IsTradeskillTrainer) == "function" and IsTradeskillTrainer() then return end
    local general = Enum and Enum.TrainerType and Enum.TrainerType.General
    if general and C_Trainer and C_Trainer.GetTrainerType and C_Trainer.GetTrainerType() ~= general then return end
    -- With "available" hidden in the trainer's filter the list says nothing.
    if Filtered("available") then return end
    local level, count = Level(), tonumber(GetNumTrainerServices()) or 0
    if not level or (count == 0 and not seen) then return end
    local list = {}
    for index = 1, count do
        local name, kind, _, needs, rank = GetTrainerServiceInfo(index)
        if Usable(name) and type(name) == "string" and (kind == "available" or kind == "unavailable") then
            local ok, cost = pcall(GetTrainerServiceCost, index)
            list[#list + 1] = { name = name, rank = Usable(rank) and type(rank) == "string" and rank ~= "" and rank or nil,
                level = Usable(needs) and tonumber(needs) or 0, now = kind == "available" or nil,
                cost = ok and Usable(cost) and tonumber(cost) or nil }
        end
    end
    -- Someone else's trainer (a demon trainer stands beside the warlock's)
    -- must not take the place of what is remembered: their words name your
    -- class, or their list shares a spell with the one kept, or nothing is
    -- kept yet and the list is a long one.
    if not seen and not SaysMyClass() then
        local kept = Char().trainer
        if type(kept) == "table" and type(kept.list) == "table" and #kept.list > 0 then
            if not Shares(kept.list, list) then return end
        elseif #list < MANY then return end
    end
    seen = true
    Char().trainer = { level = level, when = time(), list = list }
    if ns.RefreshNext then ns.RefreshNext() end
end
ns.ReadTrainer = Read

-- What can be learned now, what comes next, and whether a visit was ever
-- seen: due, coming (the soonest), known.
function ns.TrainerNews()
    local saved = Char().trainer
    local level = Level()
    if type(saved) ~= "table" or type(saved.list) ~= "table" or not level then return {}, nil, false end
    local due, coming = {}, nil
    for _, spell in ipairs(saved.list) do
        -- Out of reach at the visit for another reason than your level (a
        -- talent, an earlier rank): not promised here.
        if spell.now or (spell.level > (saved.level or 0) and spell.level <= level) then due[#due + 1] = spell
        elseif spell.level > level and (not coming or spell.level < coming.level) then coming = spell end
    end
    return due, coming, true
end

local frame = CreateFrame("Frame")
for _, event in ipairs({ "TRAINER_SHOW", "TRAINER_UPDATE", "TRAINER_SERVICE_INFO_NAME_UPDATE", "TRAINER_CLOSED" }) do
    pcall(frame.RegisterEvent, frame, event)
end
frame:SetScript("OnEvent", function(_, event)
    if event == "TRAINER_CLOSED" then open, seen = false, false return end
    if event == "TRAINER_SHOW" then open, seen = true, false end
    if waiting or not open then return end
    waiting = true
    C_Timer.After(SETTLE, function() waiting = false; ns.Try("ReadTrainer", Read) end)
end)
