--[[ ProfessionPal - Rest button (campfire and sleeping bag)

  Near a campfire that would still help you, one big button shows up. YOU click it and your
  character sits. It counts the rest down and turns green when you can get up.
  With a Cozy Sleeping Bag it shows when your own bag is ready to put down, or when someone in
  your group has just put one down by you, and counts your Well-Rested stacks.

  THE RULE: one click = one game action, always.
    * The button is a Blizzard SecureActionButton with a macro: "/sit", "/stand", or use the bag.
    * Nothing here sits, stands, moves or uses an item by itself. The clock only redraws.
    * Secure things (show, hide, move, size, what a click does) change out of combat only.

  How it knows (all read out of combat, where the game answers):
    * "Campfire Nearby" on you       = a camp is close.
    * "Welcoming Campfire" on you    = you are resting; its timer is the countdown.
    * "Camp Benefits" on you         = you have the camp buffs.
    * "Well-Rested" on you           = sleeping bag stacks (3 is full).
    * The bag's own cast, by you or by someone in your party or raid = a bag was put down.
      Bags of players outside your group are never seen, so they never show the button.
]]
local _, PP = ...
local C = PP.C
local safe = PP.safe

local BUTTON = "ProfessionPalCampButton"
local W, H = 280, 68

local AURA = { near = 1283391, welcome = 1229739, benefits = 1229741, rested = 429959 }
local BAG_ITEM = 211527       -- Cozy Sleeping Bag
local BAG_STACKS = 3          -- Well-Rested is full at 3
local REFRESH = 600           -- a buff with less than this many seconds left is worth a new rest
local REST_TIME = 60          -- one rest (and one bag stack) takes a minute
local BAG_LIFE = 600          -- how long a put-down bag is remembered
local FIRE_ICON = "Interface\\Icons\\Spell_Fire_Fire"
local BAG_ICON = "Interface\\Icons\\INV_Misc_Bag_10"

local K = {}
PP.Camp = K

local function secret(v) return issecretvalue and safe(issecretvalue, v) and true or false end
local function num(v) if type(v) == "number" and not secret(v) then return v end end
local function str(v) if type(v) == "string" and v ~= "" and not secret(v) then return v end end
local function now() return num(safe(GetTime)) or 0 end
local function flag(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok or secret(v) then return nil end
    return v and true or false
end

-- One buff on you: nil = not on you, else { left, stacks, name }.
-- When the game will not say (no API, an error, a hidden answer) notKnown is set: no button then, never a guess.
local notKnown = false
local function aura(id)
    local api = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if type(api) ~= "function" then notKnown = true return nil end
    local ok, a = pcall(api, id)
    if not ok or secret(a) then notKnown = true return nil end
    if type(a) ~= "table" then return nil end
    local out = { stacks = math.max(1, num(a.applications) or 1), name = str(a.name) }
    local ends = num(a.expirationTime)
    if ends and ends > 0 then out.left = math.max(0, ends - now()) end
    return out
end

-- ---------- the sleeping bag ----------
local function bagSpell()
    local fn = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    if type(fn) ~= "function" then return nil end
    local ok, name, id = pcall(fn, BAG_ITEM)
    if ok then return str(name), num(id) end
end

local function bagName()
    local fn = C_Item and C_Item.GetItemNameByID
    return (type(fn) == "function" and str(safe(fn, BAG_ITEM))) or "Cozy Sleeping Bag"
end

local function isBagSpell(spellID)
    spellID = num(spellID)
    if not spellID then return false end
    local name, id = bagSpell()
    if id then return id == spellID end
    local fn = C_Spell and C_Spell.GetSpellName
    local cast = type(fn) == "function" and str(safe(fn, spellID))
    return cast ~= nil and cast ~= false and (cast == name or cast == bagName())
end

local function haveBag()
    local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
    local n = type(fn) == "function" and num(safe(fn, BAG_ITEM))
    if n and n > 0 then return true end
    return flag(PlayerHasToy, BAG_ITEM) == true
end

-- true only when the game plainly says the bag can be used now
local function bagOffCooldown()
    local fn = (C_Container and C_Container.GetItemCooldown) or (C_Item and C_Item.GetItemCooldown) or GetItemCooldown
    if type(fn) ~= "function" then return false end
    local ok, start, duration = pcall(fn, BAG_ITEM)
    start, duration = num(start), num(duration)
    if not ok or not start or not duration then return false end
    return duration <= 1.5 or (start + duration - now()) <= 0
end

local function xpHelps()
    if flag(IsXPUserDisabled) == true then return false end
    local level, top = num(safe(UnitLevel, "player")), type(GetMaxPlayerLevel) == "function" and num(safe(GetMaxPlayerLevel))
    return not (level and top and level >= top)
end

-- The group member who put the bag down: still in your group and not far away?
local function memberNear(guid)
    local raid = flag(IsInRaid) == true
    for i = 1, raid and 40 or 4 do
        local unit = (raid and "raid" or "party") .. i
        local g = str(safe(UnitGUID, unit))
        if g and g == guid then
            if type(UnitInRange) == "function" then
                local ok, inRange, checked = pcall(UnitInRange, unit)
                if ok and not secret(inRange) and not secret(checked) and checked and not inRange then return false end
            end
            return true
        end
    end
    return false
end

local function bagDown()
    local b = K.bag
    if not b then return false end
    if now() - b.at > BAG_LIFE or (b.guid and not memberNear(b.guid)) then
        K.bag, K.bagWait = nil, nil
        return false
    end
    return true
end

function K.GroupCast(unit, spellID)
    if type(unit) ~= "string" or secret(unit) then return end
    if not (unit:match("^party%d+$") or unit:match("^raid%d+$")) then return end
    if flag(UnitIsUnit, unit, "player") == true or not isBagSpell(spellID) then return end
    local guid = str(safe(UnitGUID, unit))
    if not (guid and memberNear(guid)) then return end
    K.bag, K.bagWait = { guid = guid, at = now() }, nil
end

-- ---------- what the button says right now ----------
local function clock(sec)
    sec = math.max(0, math.floor(sec + 0.5))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function wornOut(a) return not a or (a.left ~= nil and a.left < REFRESH) end

-- nil = no button. Else { kind, big, line, color, macro, fill (0-1), icon }
function K.State()
    local db = PP.db
    if not (db and db.campButton) or PP:InCombat() then return nil end
    if flag(UnitIsDeadOrGhost, "player") == true then return nil end
    local t = now()

    -- sleeping bag: one is down (yours, or a group member's)
    notKnown = false
    local rested = aura(AURA.rested)
    local near = aura(AURA.near)
    local welcome = near and aura(AURA.welcome)
    local benefits = near and aura(AURA.benefits)
    if notKnown then return nil end
    local stacks = rested and rested.stacks or 0
    local needBag = xpHelps() and (stacks < BAG_STACKS or wornOut(rested))
    if K.bagClick and t - K.bagClick < 30 and not K.bag and haveBag() and not bagOffCooldown() then
        K.bag = { at = t }   -- our click put it down (its cooldown started)
    end
    if bagDown() then
        local label = ((rested and rested.name) or "Well-Rested") .. "  " .. stacks .. " / " .. BAG_STACKS
        if needBag then
            if K.bagStacks ~= stacks then K.bagStacks, K.bagStackAt = stacks, t end
            K.bagWait = true
            local part = math.min(1, (t - (K.bagStackAt or t)) / REST_TIME)
            return { kind = "bagrest", big = "LIE ON BAG", line = "Stand still on the bag", line2 = label, color = C.gold,
                     fill = math.min(1, (stacks + part) / BAG_STACKS), icon = BAG_ICON }
        elseif K.bagWait then
            return { kind = "bagdone", big = "GET UP", line = label, color = C.green, fill = 1, done = true, icon = BAG_ICON }
        end
    end

    -- campfire
    if not near then
        K.sat, K.sawWelcome, K.welcomeEnd, K.fireDone, K.fireSpent = nil, nil, nil, nil, nil
    else
        local needFire = wornOut(benefits)
        -- Seen in game: "Campfire Nearby" was on the player with no fire anywhere, so it is NOT trusted
        -- (it can stay on you all day). Only a real rest (Welcoming Campfire on you) brings the button up.
        if not welcome then K.fireSpent = nil end            -- that rest is over: the next one may show
        if welcome and not K.sat and not K.fireSpent then K.sat = t end
        if K.sat and not K.fireDone then
            if welcome then
                K.sawWelcome = true
                if welcome.left then K.welcomeEnd = t + welcome.left end
            end
            -- done: the camp buffs came in, or the countdown you sat through ran out
            if (K.sawWelcome or t - K.sat > 2) and not needFire then K.fireDone = true
            elseif K.sawWelcome and not welcome then
                if K.welcomeEnd and t >= K.welcomeEnd - 3 then K.fireDone = true
                else K.sat, K.sawWelcome, K.welcomeEnd = nil, nil, nil end   -- it stopped early: you got up
            end
        end
        if K.fireDone then
            return { kind = "firedone", big = "GET UP", line = "Click to stand", color = C.green, fill = 1, done = true,
                     macro = "/stand", icon = FIRE_ICON }
        elseif needFire and not K.fireSpent then
            if welcome then
                local left = welcome.left
                return { kind = "firerest", big = "RESTING", line = "Stay seated" .. (left and ("  -  " .. clock(left)) or ""),
                         color = C.yellow, fill = left and math.max(0, math.min(1, 1 - left / REST_TIME)) or 0,
                         macro = "/sit", icon = FIRE_ICON }
            end
        end
    end

    -- your own bag is ready to put down
    if needBag and not K.bag and haveBag() and bagOffCooldown()
        and flag(IsResting) ~= true and flag(IsMounted) ~= true then
        return { kind = "bag", big = "SLEEPING BAG", line = "Click to put it down", color = C.gold, fill = 0,
                 macro = "/use item:" .. BAG_ITEM, icon = BAG_ICON }
    end
    return nil
end

-- ---------- the button ----------
local function setAction(b, macro)
    if b.ppMacro == macro then return end
    b:SetAttribute("type", macro and "macro" or nil)
    b:SetAttribute("macrotext", macro)
    b.ppMacro = macro
end

local function postClick(self, _, down)
    if PP:InCombat() then return end
    local kind = self.ppKind
    if kind == "fire" or kind == "firerest" then K.sat = K.sat or now()
    elseif kind == "bag" then K.bagClick = now()
    elseif kind == "firedone" and not down then K.Moved() end   -- on the way up, after the click has done its one thing
    K.Update()
end

-- The drag ends: stop moving and remember the spot. Out of combat only.
local function dropButton(b)
    if not b.ppMoving or PP:InCombat() then return end
    b.ppMoving = nil
    b:StopMovingOrSizing()
    local p, _, rp, x, y = b:GetPoint()
    PP.db.campPoint = { p, rp, x, y }
end

local function build()
    if K.btn or PP:InCombat() then return K.btn end
    local b = CreateFrame("Button", BUTTON, UIParent, "SecureActionButtonTemplate,BackdropTemplate")
    K.btn = b
    b:SetSize(W, H)
    b:SetFrameStrata("MEDIUM")
    b:SetClampedToScreen(true)
    b:SetMovable(true)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:RegisterForDrag("LeftButton")
    PP.Skin(b, nil, nil, { compact = true })
    local pt = PP.db.campPoint
    if type(pt) == "table" and pt[1] then
        b:SetPoint(pt[1], UIParent, pt[2] or pt[1], pt[3] or 0, pt[4] or 0)
    else
        b:SetPoint("CENTER", UIParent, "CENTER", 330, -170)
    end
    b:SetScript("OnDragStart", function(self) if not PP:InCombat() then self.ppMoving = true self:StartMoving() end end)
    b:SetScript("OnDragStop", dropButton)
    b:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(PP.T and PP.T("Drag: move") or "Drag: move")
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:SetScript("PostClick", postClick)

    b.glow = b:CreateTexture(nil, "BACKGROUND")      -- the whole button goes green when you are done
    b.glow:SetPoint("TOPLEFT", b, "TOPLEFT", 4, -4)
    b.glow:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -4, 4)
    b.glow:SetColorTexture(0.10, 0.62, 0.22, 0.55)
    b.glow:Hide()
    b.icon = PP.UIIcon(b, 44)
    b.icon:SetPoint("LEFT", b, "LEFT", 12, 4)
    b.big = PP.UIText(b, 22, C.gold)
    b.big:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 10, 2)
    b.big:SetWidth(W - 78)
    b.line = PP.UIText(b, 15, C.white)
    b.line:SetPoint("TOPLEFT", b.big, "BOTTOMLEFT", 0, -3)
    b.line:SetWidth(W - 78)
    b.barBack = b:CreateTexture(nil, "ARTWORK")      -- a thick progress bar along the bottom
    b.barBack:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 10, 7)
    b.barBack:SetSize(W - 20, 9)
    b.barBack:SetColorTexture(0, 0, 0, 0.7)
    b.bar = b:CreateTexture(nil, "OVERLAY")
    b.bar:SetPoint("LEFT", b.barBack, "LEFT", 0, 0)
    b.bar:SetHeight(9)
    b:Hide()
    PP:CampApply()
    return b
end

function PP:CampApply()
    local b = K.btn
    if not (b and self.db) or self:InCombat() then return end
    b:SetScale(self.db.campScale or 1)
    local a = self.db.campAlpha or 0.9
    if DragbagEmporiumTheme and DragbagEmporiumTheme.ArtAlpha then DragbagEmporiumTheme.ArtAlpha(b, a) end
end

function PP:CampResetPosition()
    self.db.campPoint = nil
    local b = K.btn
    if b and not self:InCombat() then
        b:ClearAllPoints()
        b:SetPoint("CENTER", UIParent, "CENTER", 330, -170)
    end
end

-- Draw what is true now. The button is secure, so in combat nothing about it is changed.
function K.Update()
    if not PP.db then return end
    if PP:InCombat() then return end
    local st = K.State()
    K.state = st
    local b = K.btn
    if not st then
        if b and b:IsShown() then b:Hide() end
        return
    end
    b = b or build()
    if not b then return end
    setAction(b, st.macro)
    b.ppKind = st.kind
    b.icon:SetTexture(st.icon)
    b.big:SetText(st.big)
    b.big:SetTextColor(unpack(st.color))
    b.line:SetText(st.line2 and (st.line .. "  -  " .. st.line2) or st.line)
    b.line:SetTextColor(unpack(st.done and C.green or C.white))
    local fill = st.fill or 0
    b.bar:SetWidth(math.max(1, (W - 20) * fill))
    b.bar:SetColorTexture(unpack(st.done and C.green or C.gold))
    b.bar:SetShown(fill > 0)
    b.barBack:SetShown(not st.done and st.kind ~= "bag" and st.kind ~= "fire")
    b.glow:SetShown(st.done and true or false)
    if not b:IsShown() then b:Show() end
end

-- You stood up or walked off.
function K.Moved()
    if K.fireDone then K.fireSpent = true end      -- this fire is used up: no more asking here
    K.sat, K.sawWelcome, K.welcomeEnd, K.fireDone = nil, nil, nil, nil
    if K.bag and K.bagWait and K.state and K.state.kind == "bagdone" then K.bag, K.bagWait = nil, nil end
end

function PP:CampSync() K.Update() end

function PP:CampCommand(arg)
    arg = arg or ""
    if arg == "on" or arg == "off" then self.db.campButton = (arg == "on")
    elseif arg == "reset" then self:CampResetPosition()
    elseif arg == "check" then
        local one = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
        if type(one) ~= "function" then self:Print("The game will not list buffs here.") return end
        for key, id in pairs(AURA) do
            local ok, a = pcall(one, id)
            local txt = "not on you"
            if ok and type(a) == "table" then
                if secret(a) then txt = "HIDDEN"
                else txt = (str(a.name) or "?") .. "  left " .. tostring(num(a.expirationTime) and math.floor(num(a.expirationTime) - now()) or "-")
                    .. "  from " .. tostring(str(a.sourceUnit) or "-") end
            elseif not ok then txt = "error" end
            self:Print(key .. " (" .. id .. "): " .. txt)
        end
        -- every buff on you, with its spell id (to find the real camp buff ids)
        local get = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
        if type(get) == "function" then
            local list = {}
            for i = 1, 40 do
                local ok, a = pcall(get, "player", i, "HELPFUL")
                if not ok or type(a) ~= "table" then break end
                if secret(a) then list[#list + 1] = "HIDDEN"
                else
                    local ends = num(a.expirationTime)
                    list[#list + 1] = (str(a.name) or "?") .. "=" .. tostring(num(a.spellId) or "?")
                        .. ((ends and ends > 0) and (" " .. math.floor(ends - now()) .. "s") or "")
                end
            end
            PP.db.campSeen = list
            self:Print("Your buffs: " .. (#list > 0 and table.concat(list, ", ") or "none"))
        end
        return
    elseif arg == "" then self.db.campButton = not self.db.campButton
    else self:Print("/prof camp   /prof camp on   /prof camp off   /prof camp reset   /prof camp check") return end
    if arg ~= "reset" then self:Print(self.db.campButton and "Rest button is on." or "Rest button is off.") end
    if self.RefreshSettings then self:RefreshSettings() end
    K.Update()
end

-- ---------- events ----------
local EVENTS = {
    "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
    "UNIT_AURA", "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_STARTED_MOVING", "BAG_UPDATE_COOLDOWN", "BAG_UPDATE_DELAYED",
    "GROUP_ROSTER_UPDATE", "PLAYER_UPDATE_RESTING", "PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_DEAD", "PLAYER_ALIVE",
}
local ev = CreateFrame("Frame")
for _, e in ipairs(EVENTS) do pcall(ev.RegisterEvent, ev, e) end

ev:SetScript("OnEvent", function(_, event, a1, _, a3)
    if not PP.db then return end
    if event == "PLAYER_REGEN_DISABLED" then
        -- the game still allows it inside this event: take the button away before the lock
        local b = K.btn
        if b and not PP:InCombat() then
            if b.ppMoving then dropButton(b) end             -- a drag in progress ends here, not in the fight
            if b:IsShown() then b:Hide() end
        end
        return
    elseif event == "UNIT_AURA" then
        if secret(a1) or a1 ~= "player" then return end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if secret(a1) then return end
        if a1 == "player" then
            if isBagSpell(a3) then K.bag, K.bagWait, K.bagClick = { at = now() }, nil, nil end
        else
            -- everyone's casts come through here: do nothing unless a group member's bag just went down
            local had = K.bag
            K.GroupCast(a1, a3)
            if K.bag == had then return end
        end
    elseif event == "PLAYER_STARTED_MOVING" then
        K.Moved()
    elseif event == "PLAYER_ENTERING_WORLD" then
        if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then pcall(C_Item.RequestLoadItemDataByID, BAG_ITEM) end
    end
    K.Update()
end)

-- The clock only redraws the countdown. It never sits, stands or uses anything.
local wait = 0
function K.Tick(dt)
    if not PP.db then return end
    wait = wait + dt
    local shown = K.btn and K.btn:IsShown()
    if wait >= (shown and 0.25 or 1) then
        wait = 0
        K.Update()
    end
end
local driver = CreateFrame("Frame")
driver:SetScript("OnUpdate", function(_, dt) K.Tick(type(dt) == "number" and dt or 0) end)
