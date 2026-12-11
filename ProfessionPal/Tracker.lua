--[[ ProfessionPal - On-screen tracker
  A small box that stays on screen (like a leveling guide step box).
  Escape does NOT close it. Click it to open the full guide. Drag to move.
  Background opacity, size, lock and "hide in combat" are in Settings.

  Spell buttons (Find Minerals, Smelting, Blacksmithing...):
  Blizzard's SecureActionButtonTemplate. YOU click, the game casts ONE spell,
  exactly like an action bar button. Nothing is cast by itself.

  Combat rule: the tracker holds secure buttons, so in combat we never
  Show/Hide/move/resize it (WoW would block that). "Hide in combat" just
  fades it to invisible, and the layout waits until combat ends.
]]

local _, PP = ...
local C = PP.C
local TW = 320   -- tracker width
local BTN = 36   -- spell button size

local function SpellButton(t)
    local b = CreateFrame("Button", nil, t, "SecureActionButtonTemplate")
    b:SetSize(BTN, BTN)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("type", "spell")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:SetScript("OnEnter", function(self)
        if GameTooltip and self.sp then
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(self.sp.name)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:Hide()
    return b
end

function PP:BuildTracker()
    if self.tracker then return end
    local Text, Icon = PP.UIText, PP.UIIcon

    local t = CreateFrame("Button", "ProfessionPalTracker", UIParent, "BackdropTemplate")
    self.tracker = t
    t:SetSize(TW, 80)
    t:SetFrameStrata("LOW")
    t:SetClampedToScreen(true)
    t:SetMovable(true)
    t:EnableMouse(true)
    t:RegisterForDrag("LeftButton")
    if t.RegisterForClicks then t:RegisterForClicks("LeftButtonUp") end
    PP.Skin(t, 38, nil, { compact = true })   -- small ornate frame, gold rule under the profession name

    local pt = self.db.trackerPoint
    if type(pt) == "table" and pt[1] then
        t:SetPoint(pt[1], UIParent, pt[2] or pt[1], pt[3] or 0, pt[4] or 0)
    else
        t:SetPoint("RIGHT", UIParent, "RIGHT", -40, 120)
    end

    t:SetScript("OnDragStart", function(self)
        if not PP.db.trackerLocked and not PP:InCombat() then
            self.dragged = true
            self:StartMoving()
        end
    end)
    t:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        PP.db.trackerPoint = { p, rp, x, y }
    end)
    t:SetScript("OnClick", function(self)
        if self.dragged then self.dragged = false return end
        if PP.inCombat and PP.db.trackerHideCombat then return end   -- hidden in a fight: clicks do nothing
        PP:Toggle()
    end)
    t:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText(PP.T("Click: open guide"))
            if not PP.db.trackerLocked then GameTooltip:AddLine(PP.T("Drag: move"), 1, 1, 1) end
            GameTooltip:Show()
        end
    end)
    t:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

    t.icon = Icon(t, 28)
    t.head = Text(t, 15, C.gold); t.head:SetWidth(TW - 60)
    t.step = Text(t, 18, C.white); t.step:SetWidth(TW - 24)
    t.sub = Text(t, 13, C.gray); t.sub:SetWidth(TW - 24)
    t.rows = {}
    for i = 1, 5 do
        local r = CreateFrame("Frame", nil, t)
        r:SetSize(TW - 24, 26)
        r.fill = r:CreateTexture(nil, "BACKGROUND")
        r.fill:SetTexture("Interface\\Buttons\\WHITE8X8")
        local ins = PP.THEME.inset; r.fill:SetVertexColor(ins[1] * 1.4, ins[2] * 1.4, ins[3] * 1.4, i % 2 == 1 and 0.45 or 0.15)
        if DragbagEmporiumTheme then r.fill:SetVertexColor(1, 1, 1, i % 2 == 1 and 0.05 or 0.02) end   -- soft stripes on the slate
        r.fill:SetAllPoints(r)
        r.icon = Icon(r, 20); r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.name = Text(r, 14, C.white); r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0); r.name:SetWidth(TW - 120)
        r.count = Text(r, 14, C.white, "RIGHT"); r.count:SetPoint("RIGHT", r, "RIGHT", 0, 0); r.count:SetWidth(80)
        r:Hide()
        t.rows[i] = r
    end
    t.zone = Text(t, 14, C.white); t.zone:SetWidth(TW - 24)
    -- Cooking + Fishing: where to catch the fish this step needs (click = pin the bank on the map)
    t.fishAt = CreateFrame("Button", nil, t)
    t.fishAt:SetSize(TW - 24, 18)
    t.fishAt.text = Text(t.fishAt, 14, C.yellow); t.fishAt.text:SetWidth(TW - 24)
    t.fishAt.text:SetPoint("TOPLEFT", t.fishAt, "TOPLEFT", 0, 0)
    t.fishAt:SetScript("OnClick", function(self) if self.row then PP:GatherOnMap(self.row) end end)
    PP:SecureMapButton(t.fishAt)
    t.fishAt:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(PP.T("Click: pin the fishing spot"), 1, 1, 1)
        GameTooltip:Show()
    end)
    t.fishAt:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    t.fishAt:Hide()
    t.train = Text(t, 15, C.orange); t.train:SetWidth(TW - 24)
    t.gearLine = Text(t, 14, C.green); t.gearLine:SetWidth(TW - 24)
    t.fish = { Text(t, 14, C.white), Text(t, 14, C.gray) }   -- fishing: zone skill, catches to the next point
    for _, fs in ipairs(t.fish) do fs:SetWidth(TW - 24) end
    t.btns = {}   -- secure spell buttons, made out of combat only

    -- combat: fade only, re-layout after combat
    PP.inCombat = PP:InCombat()
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "PLAYER_REGEN_DISABLED")
    pcall(ev.RegisterEvent, ev, "PLAYER_REGEN_ENABLED")
    ev:SetScript("OnEvent", function(_, e)
        PP.inCombat = (e == "PLAYER_REGEN_DISABLED")
        -- REGEN_DISABLED runs just before the combat lock, so the box can still be hidden here.
        -- Fading alone left it clickable (it opened the guide mid-fight and ate clicks).
        if PP.inCombat and PP.db.trackerHideCombat and not PP:InCombat() then t:Hide() end
        PP:ApplyTrackerAlpha()
        if not PP.inCombat then PP:RefreshTracker() end
    end)

    self:ApplyTrackerLook()
end

-- Whole box invisible while "hide in combat" is on and you are fighting
function PP:ApplyTrackerAlpha()
    local t = self.tracker
    if not t then return end
    if self.db.trackerHideCombat and self.inCombat then t:SetAlpha(0) else t:SetAlpha(1) end
end

function PP:ApplyTrackerLook()
    local t = self.tracker
    if not t then return end
    local a = self.db.trackerAlpha or 0.6
    -- your "Background" setting sets how see-through the navy is; text stays solid
    local T = PP.THEME
    if t.SetBackdropColor then
        t:SetBackdropColor(T.bg[1], T.bg[2], T.bg[3], a)
        t:SetBackdropBorderColor(T.border[1], T.border[2], T.border[3], (a > 0) and math.max(a, 0.6) or 0)
    end
    if DragbagEmporiumTheme then DragbagEmporiumTheme.ArtAlpha(t, a) end
    if t.band then
        t.band:SetVertexColor(T.band[1], T.band[2], T.band[3], (a > 0) and math.min(1, a + 0.15) or 0)
        t.bandLine:SetVertexColor(T.border[1], T.border[2], T.border[3], (a > 0) and math.max(a, 0.6) or 0)
    end
    self:ApplyTrackerAlpha()
    if not self:InCombat() then t:SetScale(self.db.trackerScale or 1) end
end

local function Put(t, w, h, y, x)
    w:ClearAllPoints()
    w:SetPoint("TOPLEFT", t, "TOPLEFT", x or 12, y)
    w:Show()
    return y - h
end

local function H(fs, min)
    local h = fs.GetStringHeight and fs:GetStringHeight() or 0
    if type(h) ~= "number" or h < min then h = min end
    return h
end

function PP:RefreshTracker()
    local t = self.tracker
    if not t then return end
    self:ApplyTrackerAlpha()
    -- In combat the box may not be moved, resized, shown or hidden. Wait.
    if self:InCombat() then return end

    local def = self.db and self:SelectedDef()
    if not (self.db.tracker and def) then
        t:Hide()
        return
    end
    t:Show()
    for _, k in ipairs({ "step", "sub", "zone", "train", "gearLine", "fishAt" }) do t[k]:Hide() end
    for _, r in ipairs(t.rows) do r:Hide() end
    for _, b in ipairs(t.btns) do b:Hide() end
    for _, fs in ipairs(t.fish) do fs:Hide() end

    local skill, max = self:GetSkill(def)
    t.icon:SetTexture(def.icon)
    t.icon:ClearAllPoints(); t.icon:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -5)
    t.head:SetText(def.name .. "   " .. (skill and (skill .. " / " .. (max or "?")) or "not learned"))
    t.head:ClearAllPoints(); t.head:SetPoint("LEFT", t.icon, "RIGHT", 8, 0); t.head:Show()
    local y = -42

    if skill and skill >= 300 then
        t.step:SetText("Done!")
        t.step:SetTextColor(unpack(C.green))
        y = Put(t, t.step, 20, y)
    else
        local st = self:StepFor(def, skill or 1)
        if st then
            local n = self:CraftsNow(st, skill or 1)
            if st.nodes then
                t.step:SetText(st.text)
            elseif st.smelt then
                t.step:SetText(st.text .. "  x " .. n)
            else
                t.step:SetText((n > 0) and (n .. " x " .. st.text) or ("Make: " .. st.text))
            end
            t.step:SetTextColor(unpack(C.white))
            y = Put(t, t.step, H(t.step, 18) + 2, y)
            t.sub:SetText("until " .. st.to .. (st.smelt and "  -  forge" or "") .. (st.anvil and "  -  anvil" or ""))
            y = Put(t, t.sub, H(t.sub, 15) + 4, y)

            if st.mats then
                for i, m in ipairs(st.mats) do
                    local r = t.rows[i]
                    if not r then break end
                    local need, have = PP.MatNeed(st, m, n), self:Count(m[1])
                    r.icon:SetTexture(self:Icon(m[1]))
                    r.name:SetText(m[3] or tostring(m[1]))
                    r.count:SetText(have .. "/" .. need)
                    r.count:SetTextColor(unpack(have >= need and C.green or C.red))
                    y = Put(t, r, 28, y)
                end
            end
            -- the fish for this step: where to catch them (shown even when a recipe still has to be bought)
            if st.mats and self.CombinedPlan and self.GatherLine then
                local plan = self:CombinedPlan(def, st, skill or 1)
                for _, row in ipairs(plan and plan.kind == "gather" and plan.rows or {}) do
                    if row.fish and row.zone then
                        local where = (row.zone.water and row.zone.water ~= row.zone.name) and (row.zone.water .. ", " .. row.zone.name) or row.zone.name
                        t.fishAt.text:SetText("Fish at: " .. where .. (row.night and " (night)" or ""))
                        t.fishAt.row = row
                        y = Put(t, t.fishAt, math.max(H(t.fishAt.text, 16), 18) + 2, y)
                        break
                    end
                end
            end
            local z = (st.zones or st.zoneList) and self:ZoneOptions(def, st)[1]
            if z then
                t.zone:SetText(z.name .. (z.here and "  (here)" or (z.level and ("  (lvl " .. z.level .. ")") or "")))
                y = Put(t, t.zone, H(t.zone, 16) + 2, y)
            end
        end
    end

    -- fishing: what this zone needs, and about how many catches to the next point
    if def.key == "fishing" and self.FishingGuideLines then
        for i, line in ipairs(self:FishingGuideLines()) do
            local fs = t.fish[i]
            if not fs then break end
            fs:SetText(line[1])
            fs:SetTextColor(unpack(line[2]))
            y = Put(t, fs, H(fs, 16) + 2, y)
        end
    end

    -- training alert
    local _, nxt = self:RankInfo(def, skill, max)
    local msg
    if not skill then
        msg = "Learn " .. def.name .. " at a trainer"
    elseif nxt and skill >= nxt.skill then
        if self:PlayerLevel() >= (nxt.level or 0) then
            msg = "TRAIN NOW: " .. nxt.name
        else
            msg = nxt.name .. " at level " .. nxt.level
        end
    end
    -- fishing ranks come from a book and a quest, not only a trainer: say which
    if msg and skill and def.key == "fishing" and self.FishingRankHint then
        msg = self:FishingRankHint(skill, max) or msg
    end
    if not msg and skill then
        local rec = self:RecipeToLearn(def, self:StepFor(def, skill), skill)
        if rec then msg = (rec.src == "vendor" and "BUY RECIPE: " or rec.src == "drop" and "GET RECIPE: " or "LEARN: ") .. rec.name end
    end
    if not msg and skill and self.PrepNow then
        local st = self:StepFor(def, skill)
        local row = st and self:PrepNow(st, skill)[1]
        if row then msg = "MAKE FIRST: " .. row.n .. " " .. row.text end
    end
    if not msg and skill and self.CombinedPlan then
        local plan = self:CombinedPlan(def, self:StepFor(def, skill), skill)
        if plan then msg = self:CombinedLine(plan) end
    end
    if not msg and skill and (def.key == "mining" or def.key == "herbalism") and self.BothGatherZone and self:PairOn() then
        local z = self:BothGatherZone()
        if z then msg = "BOTH: " .. z.place .. ", " .. z.name end
    end
    if msg then
        t.train:SetText(msg)
        y = Put(t, t.train, H(t.train, 17) + 2, y - 2)
    end

    -- best gear piece you can make right now
    if skill and self.GearPicks and self:GearListFor(def) then
        local now = self:GearPicks(def, skill)
        local p = now[1]
        if p then
            t.gearLine:SetText("Gear: " .. p.it.name .. " (" .. (PP.SLOT_NAMES[p.it.slot] or "") .. ")" .. (p.state == "buy" and " - buy plans" or ""))
            t.gearLine:SetTextColor(unpack(PP.QualityColor(p.it.q)))
            y = Put(t, t.gearLine, H(t.gearLine, 16) + 2, y - 2)
        end
    end

    -- spell buttons: all profession spells you know (one click = one cast)
    if self.db.trackerButtons then
        local spells = self:ActionSpells()
        if #spells > 0 then
            y = y - 6
            local PER_ROW = 7
            local shown = math.min(#spells, PER_ROW * 2)
            for i = 1, shown do
                local sp = spells[i]
                local b = t.btns[i] or SpellButton(t)
                t.btns[i] = b
                b.sp = sp
                b:SetAttribute("spell", sp.name)
                b.icon:SetTexture(self:SpellIcon(sp))
                local col, row = (i - 1) % PER_ROW, math.floor((i - 1) / PER_ROW)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", t, "TOPLEFT", 12 + col * (BTN + 4), y - row * (BTN + 4))
                b:Show()
            end
            local rows = math.floor((shown - 1) / PER_ROW) + 1
            y = y - rows * (BTN + 4) + 2
        end
    end
    t:SetHeight(-y + 8)
end
