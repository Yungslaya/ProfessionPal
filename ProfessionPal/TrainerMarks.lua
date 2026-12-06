--[[ ProfessionPal - Trainer marks (display only)
  When a trainer window is open, recipes your plan uses soon get a small gold "PP" tag on
  their row, and the row's tooltip says which step needs it. Nothing is bought: the player
  still picks and trains everything by hand.
  Hooks (never replaces) Blizzard's ClassTrainerFrame_InitServiceButton and
  GameTooltip:SetTrainerService. Both are in Forever's Blizzard_TrainerUI (load on demand).
]]

local _, PP = ...
local safe = PP.safe

-- ---------- what the plan needs ----------
-- [lower-case recipe name] = step number (1 = the step you are on now).
-- Walks your plan from your skill to the end of your bracket and the next rank after it,
-- because the trainer is also where you train that next rank.
function PP:TrainerPlanNeeds()
    local need = {}
    for _, def in ipairs(self.professions or {}) do
        local skill, max = self:GetSkill(def)
        if skill then
            local stop = self:BracketEnd(def, skill, max)
            local _, nxt = self:RankInfo(def, skill, max)
            if nxt and nxt.cap and nxt.cap > stop then stop = nxt.cap end
            local custom = self.ImportedGuide and self:ImportedGuide(def)
            local s, n, guard = skill, 0, 0
            while s < stop and guard < 100 do
                guard = guard + 1
                local st = self:StepFor(def, s)
                if not st then break end
                n = n + 1
                local function mark(text)
                    if type(text) == "string" then
                        local k = text:lower()
                        if not need[k] then need[k] = n end
                    end
                end
                mark(st.text)
                for _, p in ipairs(st.prep or {}) do mark(p.text) end
                local e = st.to
                if custom and not st.imported then
                    for _, step in ipairs(custom.steps) do
                        if step.from > s and step.from < e then e = step.from end
                    end
                end
                if not e or e <= s then break end
                s = e
            end
        end
    end
    return need
end

local cache
local function Needs()
    if not cache then
        local ok, t = pcall(PP.TrainerPlanNeeds, PP)
        cache = ok and t or {}
    end
    return cache
end

-- The plan step that needs this trainer row, or nil
function PP:TrainerMarkFor(index)
    if not (self.db and self.db.trainerMarks ~= false) then return nil end
    if type(index) ~= "number" or not GetTrainerServiceInfo then return nil end
    local name, typ = safe(GetTrainerServiceInfo, index)
    if type(name) ~= "string" or typ == "used" then return nil end
    return Needs()[name:lower()]
end

-- ---------- the row tag ----------
local tags = setmetatable({}, { __mode = "k" })

local function Tag(btn)
    local t = tags[btn]
    if t then return t end
    local anchor = btn.icon or btn
    t = {}
    t.back = btn:CreateTexture(nil, "OVERLAY")
    t.back:SetColorTexture(0, 0, 0, 0.75)
    t.back:SetSize(24, 16)
    t.back:SetPoint("TOPLEFT", anchor, "TOPLEFT", -2, 2)
    t.text = btn:CreateFontString(nil, "OVERLAY")
    t.text:SetFont(PP.FONT or STANDARD_TEXT_FONT, 13, "OUTLINE")
    t.text:SetTextColor(1, 0.82, 0)
    t.text:SetPoint("CENTER", t.back, "CENTER", 0, 0)
    t.text:SetText("PP")
    tags[btn] = t
    return t
end

local function Mark(btn)
    if not btn then return end
    local step = PP:TrainerMarkFor(btn.GetID and btn:GetID())
    if step then
        local t = Tag(btn)
        t.back:Show(); t.text:Show()
    elseif tags[btn] then
        tags[btn].back:Hide(); tags[btn].text:Hide()
    end
end

function PP:TrainerMarksRefresh()
    cache = nil
    for btn in pairs(tags) do Mark(btn) end
end

-- ---------- hooks ----------
local hooked = false
local function Hook()
    if hooked or not hooksecurefunc then return end
    if type(ClassTrainerFrame_InitServiceButton) ~= "function" then return end
    hooked = true
    hooksecurefunc("ClassTrainerFrame_InitServiceButton", function(btn) pcall(Mark, btn) end)
    if GameTooltip and GameTooltip.SetTrainerService then
        hooksecurefunc(GameTooltip, "SetTrainerService", function(tip, index)
            local step = PP:TrainerMarkFor(index)
            if step then
                tip:AddLine(PP.T("ProfessionPal: needed for your plan (step " .. step .. ")"), 1, 0.82, 0)
                tip:Show()
            end
        end)
    end
end
PP.TrainerMarksHook = Hook
Hook()

local ev = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "TRAINER_SHOW", "TRAINER_UPDATE", "SKILL_LINES_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, e)
    Hook()
    if e ~= "ADDON_LOADED" then PP:TrainerMarksRefresh() end
end)
