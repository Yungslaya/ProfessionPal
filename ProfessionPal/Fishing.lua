--[[ ProfessionPal - Fishing helper

  One key fishing: while a fishing pole is on, one key (Space by default) casts Fishing, and
  while the line is out the same key is the game's own Interact key, which reels in.

  THE RULE: one key press = one game action, always.
    * The cast is a Blizzard SecureActionButton, clicked by YOUR key press (like an action bar).
    * Reeling in is the game's own "Interact With Target" binding, pressed by you.
    * A lure is one press of the same secure button (it uses the lure instead of casting).
    * Nothing here casts, reels, loots or uses an item by itself. No timer, no bite detection,
      no hold-to-fish. The clock below only keeps the sign and the borrowed key up to date.

  The key is only BORROWED (an override binding that is never saved): it is given back when the
  pole comes off, when you move or mount (option), and before combat starts. Bindings, secure
  attributes and game settings are only changed out of combat. Game settings we change while
  fishing (soft targeting, auto loot, sound) are put back exactly as they were.
]]
local _, PP = ...
local C = PP.C
local D = PP.FishData
local safe = PP.safe

local KEY_BUTTON, MOUSE_BUTTON = "ProfessionPalFishKey", "ProfessionPalFishMouse"
local MAIN_HAND, OFF_HAND = 16, 17
local REEL_GUARD = 0.5      -- seconds after the line comes in during which a press does nothing
local DOUBLE_CLICK = 0.4    -- two right-clicks this close together = cast (option)
local LINE_MAX = 35         -- Fishing is a 30 second channel; after this the line is surely in
local SIGN_W = 340

local F = {
    bind = "off",           -- what the borrowed key is right now: "off", "click" (cast or lure) or "reel"
    lineOut = false, lineStart = 0, lineStop = -100, lastCast = -100,
    lureTries = 0, session = { catches = 0, items = 0 },
}
PP.Fish = F

-- ---------- small safe helpers ----------
local function pack(...) return { n = select("#", ...), ... } end
local function secret(v) return issecretvalue and safe(issecretvalue, v) and true or false end
local function num(v) if type(v) == "number" and not secret(v) then return v end end
local function str(v) if type(v) == "string" and v ~= "" and not secret(v) then return v end end
local function now() return num(safe(GetTime)) or 0 end
local function fishDef() return PP.byKey.fishing end
local function call(obj, method, ...)
    local fn = obj and obj[method]
    if type(fn) == "function" then return pcall(fn, obj, ...) end
end

local function getCVar(name)
    local fn = (C_CVar and C_CVar.GetCVar) or GetCVar
    local v = safe(fn, name)
    if v ~= nil and not secret(v) then return tostring(v) end
end
local function setCVar(name, value)
    local fn = (C_CVar and C_CVar.SetCVar) or SetCVar
    if type(fn) == "function" then pcall(fn, name, value) end
end
local function same(a, b)
    local x, y = tonumber(a), tonumber(b)
    if x and y then return math.abs(x - y) < 0.0001 end
    return a == b
end

-- Per character: saved weapons, catches since the last skill point.
local function char()
    local db = PP.db
    local key = str(safe(UnitGUID, "player")) or str(safe(UnitName, "player")) or "me"
    db.fishChars[key] = db.fishChars[key] or {}
    return db.fishChars[key]
end

-- ---------- what is true right now (reads only) ----------
local function isPole(id)
    if not id then return false end
    if D.poles[id] then return true end
    local r = pack(safe((C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant, id))
    return r[6] == 2 and r[7] == 20   -- Weapon, Fishing Poles
end

local function spellKnown(id)
    if IsPlayerSpell and safe(IsPlayerSpell, id) == true then return true end
    if IsSpellKnown and safe(IsSpellKnown, id) == true then return true end
    if C_SpellBook and C_SpellBook.IsSpellKnown and safe(C_SpellBook.IsSpellKnown, id) == true then return true end
    return false
end
local function spellNameOf(id)
    local n = C_Spell and safe(C_Spell.GetSpellName, id)
    if not str(n) and C_Spell then
        local info = safe(C_Spell.GetSpellInfo, id)
        n = type(info) == "table" and info.name or nil
    end
    if not str(n) then n = safe(GetSpellInfo, id) end
    return str(n)
end
-- The name to cast. Casting by name works whichever rank or id the character has.
local function spellName()
    for _, id in ipairs(D.spells) do
        if spellKnown(id) then
            local n = spellNameOf(id)
            if n then return n end
        end
    end
    local def = fishDef()
    if PP:GetSkill(def) then return spellNameOf(D.spells[1]) or def.name end
    return nil
end

-- Gear and lure bonus the game adds to the skill (nil when it will not say).
local function skillBonus()
    local def = fishDef()
    if GetProfessions and GetProfessionInfo then
        local list = pack(safe(GetProfessions))
        for i = 1, list.n do
            if list[i] then
                local p = pack(safe(GetProfessionInfo, list[i]))
                if (p[7] == def.skillLine or p[1] == def.name) and num(p[8]) then return p[8] end
            end
        end
    end
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID and def.skillLine then
        local info = safe(C_SkillInfo.GetSkillLineInfoByID, def.skillLine)
        if type(info) == "table" and num(info.maxRank) and info.maxRank > 0 then return info.maxRank end
    end
    if GetNumSkillLines and GetSkillLineInfo then
        for i = 1, num(safe(GetNumSkillLines)) or 0 do
            local p = pack(safe(GetSkillLineInfo, i))
            if p[1] == def.name and not p[2] and num(p[6]) then return p[6] end
        end
    end
    return nil
end

-- Seconds of lure left. nil = no lure on the pole. false = the game will not say.
function F.LureLeft()
    if type(GetWeaponEnchantInfo) ~= "function" then return false end
    local ok, has, ms = pcall(GetWeaponEnchantInfo)
    if not ok or secret(has) then return false end
    if not has then return nil end
    return num(ms) and ms / 1000 or 0
end

-- The best lure in your bags that your skill can use (D.lures is sorted best first).
function F.BestLure(skill)
    skill = skill or 0
    for _, l in ipairs(D.lures) do
        if skill >= l.skill and PP:Count(l.id, true) > 0 then return l end
    end
    return nil
end

local function freeSlots()
    local fn = (C_Container and C_Container.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
    if type(fn) ~= "function" then return nil end
    local total, any = 0, false
    for bag = 0, 4 do
        local r = pack(safe(fn, bag))
        if num(r[1]) and (r[2] == nil or r[2] == 0) then total, any = total + r[1], true end
    end
    return any and total or nil
end

local function speed() return num(safe(GetUnitSpeed, "player")) end

function F.Read()
    local t = now()
    local def = fishDef()
    local id = num(safe(GetInventoryItemID, "player", MAIN_HAND))
    if id ~= F.mainID then F.lureGiveUp, F.lureTries, F.lureWentOff = false, 0, false end
    F.mainID = id
    F.poleOn = isPole(id)
    F.skill, F.max = PP:GetSkill(def)
    F.mod = F.skill and skillBonus() or nil
    if F.skill then
        local ch = char()
        if ch.skill ~= F.skill then ch.skill, ch.since = F.skill, 0 end
    end
    if F.poleOn or not F.spell then F.spell = spellName() end
    F.mounted = safe(IsMounted) == true
    local sp = speed()
    if F.movingEvt and sp == 0 and t - (F.movingAt or 0) > 1.5 then F.movingEvt = false end   -- a missed "stopped" event
    F.moving = F.movingEvt or (sp ~= nil and sp > 0) or false

    local left = F.LureLeft()
    if F.poleOn and left then
        F.lureOn, F.lureTries, F.lureGiveUp, F.lureWentOff = true, 0, false, false
    elseif F.poleOn and left == nil then
        if F.lureOn then
            F.lureWentOff = true
            PP:Print("Lure ran out.")
        end
        F.lureOn = false
    else
        F.lureOn = false
    end
    F.lureLeft = left
    F.lure = F.poleOn and F.BestLure(F.skill) or nil

    F.free = freeSlots()
    if F.free == 0 and F.poleOn then
        if not F.fullTold then F.fullTold = true; PP:Print("Bags are full.") end
    elseif F.free and F.free > 0 then
        F.fullTold = false
    end

    -- is the line really still out? (stops a stuck Reel key after a loading screen)
    if F.lineOut then
        if t - F.lineStart > LINE_MAX then
            F.lineOut = false
        elseif type(UnitChannelInfo) == "function" then
            local ok, name = pcall(UnitChannelInfo, "player")
            -- a hidden (secret) answer in a fight must not be compared: it errors
            if ok and not secret(name) and name == nil then F.lineOut = false end
        end
    end
end

-- ---------- zone and skill ----------
function F.ZoneKey()
    local map = PP:CurrentMap()
    local name = map and D.mapZone[map]
    if not name then name = str(PP:CurrentZoneName()) end
    return name or "Unknown"
end

-- { name, need, sure, state }: state "ok" (no misses), "miss" (some get away), "hard" (too hard here)
function F.ZoneInfo()
    local name = F.ZoneKey()
    local row = D.zones[name]
    local info = { name = name }
    if row then
        info.need, info.sure = row.need, row.sure
        if F.skill then
            local pole = D.poles[F.mainID or 0]
            local have = F.skill + (F.mod or (pole and pole.bonus) or 0)
            info.have = have
            info.state = have >= row.need and "ok" or (have >= row.need - D.CATCH_WINDOW and "miss" or "hard")
        end
    end
    return info
end

-- About how many more catches until the next skill point (old Classic rule, not confirmed here).
function F.NextPoint()
    local skill = F.skill
    if not skill or skill >= 300 or (F.max and skill >= F.max) then return nil end
    local need = skill <= 75 and 1 or math.ceil((skill - 75) / 25)
    local done = (PP.db and char().since) or 0
    return math.max(need - done, 0), need
end

-- What to do for the next rank, when it is time (or nil).
function PP:FishingRankHint(skill, max)
    if not skill then return nil end
    local def = fishDef()
    local _, nxt = self:RankInfo(def, skill, max)
    if not (nxt and skill >= nxt.skill) then return nil end
    if self:PlayerLevel() < (nxt.level or 0) then return nxt.name .. " at level " .. nxt.level end
    return D.rankHow[nxt.name] or ("Train " .. nxt.name)
end

local STATE_COLOR = { ok = "green", miss = "yellow", hard = "red" }
local function zoneLine(info)
    if not info.need then return "No zone number yet here", C.gray end
    local t
    if info.state == "hard" then t = "Too hard here: needs " .. (info.need - D.CATCH_WINDOW)
    elseif info.state == "miss" then t = "Some get away here. None at " .. info.need
    else t = "No misses here at " .. info.need end
    -- the "too hard" line always leans on the old Classic rule
    if not info.sure or info.state == "hard" then t = t .. " (Classic number)" end
    return t, C[STATE_COLOR[info.state] or "white"]
end
local function nextLine()
    local left = F.NextPoint()
    if not left then return nil end
    if left <= 0 then return "Next point: any catch now" end
    return "Next point: about " .. left .. (left == 1 and " catch" or " catches")
end

-- Lines for the tracker and the guide window: { { text, color }, ... }
function PP:FishingGuideLines()
    if not self.db then return {} end
    F.Read()
    if not F.skill then return {} end
    local out = {}
    local text, color = zoneLine(F.ZoneInfo())
    out[#out + 1] = { text, color }
    local nxt = nextLine()
    if nxt then out[#out + 1] = { nxt, C.gray } end
    return out
end

function PP:FishingAnyPole()
    if isPole(num(safe(GetInventoryItemID, "player", MAIN_HAND))) then return true end
    for id in pairs(D.poles) do if self:Count(id) > 0 then return true end end
    return false
end

-- ---------- game settings borrowed while the pole is on ----------
local function atMost(cap) return function(cur) local v = tonumber(cur); if v and v > cap then return tostring(cap) end return cur end end
local CVAR_GROUPS = {
    { setting = "fishKey",
      { "SoftTargetInteract", "3" }, { "SoftTargetInteractArc", "2" }, { "SoftTargetInteractRange", "30" },
      { "SoftTargetIconGameObject", "1" } },
    { setting = "fishAutoLoot", { "autoLootDefault", "1" } },
    -- quiet world first: music and background fully off, so the splash is the loudest thing you hear
    { setting = "fishQuiet", { "Sound_MusicVolume", "0" }, { "Sound_AmbienceVolume", "0" } },
    { setting = "fishSound",
      { "Sound_EnableSFX", "1" }, { "Sound_SFXVolume", "1" },
      { "Sound_MusicVolume", atMost(0.2) }, { "Sound_AmbienceVolume", atMost(0.3) } },
}
local function borrowCVar(saved, name, want, by)
    if saved[name] then return end                       -- already ours
    local cur = getCVar(name)
    if cur == nil then return end                        -- this game does not have it
    if type(want) == "function" then want = want(cur) end
    if same(cur, want) then return end                   -- already what we want: nothing to put back
    saved[name] = { old = cur, ours = want, by = by }
    setCVar(name, want)
end
local function returnCVar(saved, name, by)
    local s = saved[name]
    if not s then return end
    if by and s.by and s.by ~= by then return end         -- another fishing setting holds it
    local cur = getCVar(name)
    if cur ~= nil and same(cur, s.ours) then setCVar(name, s.old) end   -- you changed it yourself: leave yours
    saved[name] = nil
end
-- off = true puts everything back (pole off, logout).
function F.CVars(off)
    local db = PP.db
    if not db then return end
    local saved = db.fishCVars
    for _, group in ipairs(CVAR_GROUPS) do
        local on = not off and F.poleOn and db[group.setting]
        for _, row in ipairs(group) do
            if on then borrowCVar(saved, row[1], row[2], group.setting)
            else returnCVar(saved, row[1], not off and group.setting or nil) end
        end
    end
end

-- ---------- the secure buttons and the borrowed key ----------
local keyOwner = CreateFrame("Frame", "ProfessionPalFishKeyOwner", UIParent)
local mouseOwner = CreateFrame("Frame", "ProfessionPalFishMouseOwner", UIParent)
local buttons = {}
local Sync   -- defined below

local function canBind()
    return type(SetOverrideBindingClick) == "function" and type(SetOverrideBinding) == "function"
        and type(ClearOverrideBindings) == "function"
end

local function wantLure()
    local db = PP.db
    return db and db.fishLure and F.poleOn and F.lure and F.lureLeft == nil and not F.lureGiveUp
end

local function setAction(b, kind, value)
    if b.ppKind == kind and b.ppValue == value then return end
    if kind == "macro" then
        b:SetAttribute("type", "macro")
        b:SetAttribute("macrotext", value)
    else
        b:SetAttribute("type", "spell")
        b:SetAttribute("spell", value)
    end
    b.ppKind, b.ppValue = kind, value
end

-- Decide what ONE press of the secure button does next: cast Fishing, or put the lure on.
-- Out of combat only. Returns "cast", "lure" or nil.
function F.Arm()
    if PP:InCombat() then return F.next end
    if not (F.spell and buttons[1]) then F.next = nil return nil end
    local nextAction, kind, value = "cast", "spell", F.spell
    if wantLure() then
        nextAction, kind = "lure", "macro"
        value = "/use item:" .. F.lure.id .. "\n/use " .. MAIN_HAND   -- use the lure, then point it at the pole: one action
    end
    for _, b in ipairs(buttons) do setAction(b, kind, value) end
    F.next = nextAction
    return nextAction
end

local function preClick(self, _, down)
    if PP:InCombat() then return end
    F.Read()
    -- The press that reeled in must never also cast: a short quiet time after the line comes in.
    if now() - F.lineStop < REEL_GUARD then
        self:SetAttribute("type", nil)
        self.ppKind, self.ppValue = nil, nil
        return
    end
    local press = down ~= false or self.ppMouse   -- count each press once (the mouse cast comes on button-up)
    if press and wantLure() then
        local busy = safe(UnitCastingInfo, "player")
        if busy == nil then
            F.lureTries = F.lureTries + 1
            if F.lureTries > 2 then   -- two presses and still no lure: stop trying so the key can fish
                F.lureGiveUp = true
                PP:Print("The lure did not go on. Put it on by hand.")
            end
        end
    end
    local nextAction = F.Arm()
    if press and nextAction == "cast" then F.lastCast = now() end
end

local function postClick(self)
    if PP:InCombat() then return end
    if self.ppMouse and F.mouseAt then
        pcall(ClearOverrideBindings, mouseOwner)   -- right-click goes back to the camera
        F.mouseAt = nil
    end
    F.Arm()
    if F.UpdateSign then F.UpdateSign() end
end

local function ensureButtons()
    if buttons[1] or PP:InCombat() then return buttons[1] ~= nil end
    local key = CreateFrame("Button", KEY_BUTTON, UIParent, "SecureActionButtonTemplate")
    key:RegisterForClicks("AnyUp", "AnyDown")
    local mouse = CreateFrame("Button", MOUSE_BUTTON, UIParent, "SecureActionButtonTemplate")
    mouse:RegisterForClicks("AnyUp")
    mouse:SetAttribute("useOnKeyDown", false)   -- the double right-click casts when the button is let go
    mouse.ppMouse = true
    for _, b in ipairs({ key, mouse }) do
        b:SetScript("PreClick", preClick)
        b:SetScript("PostClick", postClick)
        buttons[#buttons + 1] = b
    end
    return true
end

local BAD_KEYS = { ESCAPE = true, ENTER = true, BUTTON1 = true, BUTTON2 = true, LSHIFT = true, RSHIFT = true,
                   LCTRL = true, RCTRL = true, LALT = true, RALT = true, LMETA = true, RMETA = true,
                   PRINTSCREEN = true, UNKNOWN = true }
local function keyName()
    local key = PP.db and str(PP.db.fishKeyName)
    key = key and key:upper()
    if not key or BAD_KEYS[key] then return "SPACE" end
    return key
end
F.KeyName = keyName

-- May the key be borrowed right now? Returns true, or false and the reason.
function F.KeyAllowed()
    local db = PP.db
    if not (db and db.fishKey) then return false, "off" end
    if not F.poleOn then return false, "nopole" end
    if not canBind() then return false, "noapi" end
    if not F.spell then return false, "nospell" end
    if F.mounted then return false, "mounted" end
    if db.fishStill and F.moving then return false, "moving" end
    return true
end

local function setKey(kind, key)
    if F.bind == kind and (kind == "off" or F.boundKey == key) then return end
    if F.bind ~= "off" then pcall(ClearOverrideBindings, keyOwner) end
    F.bind, F.boundKey = "off", nil
    if kind == "off" then return end
    local ok
    if kind == "reel" then
        ok = pcall(SetOverrideBinding, keyOwner, true, key, "INTERACTTARGET")
    else
        ok = pcall(SetOverrideBindingClick, keyOwner, true, key, KEY_BUTTON)
    end
    if ok then F.bind, F.boundKey = kind, key end
end

local function dropMouse()
    if F.mouseAt then
        pcall(ClearOverrideBindings, mouseOwner)
        F.mouseAt = nil
    end
end

-- Bring the key, the buttons, the borrowed settings and the sign in line with what is true now.
-- Never casts, loots or uses anything.
Sync = function()
    local db = PP.db
    if not db then return end
    F.Read()
    if not PP:InCombat() then
        F.CVars()
        if F.poleOn and canBind() then ensureButtons() end
        if F.poleOn then F.Arm() end
        local ok, why = F.KeyAllowed()
        F.why = why
        setKey(ok and (F.lineOut and "reel" or "click") or "off", keyName())
        if F.mouseAt and now() - F.mouseAt > 1 then dropMouse() end
        if F.bind ~= "off" and not db.fishTold then
            db.fishTold = true
            PP:Print(keyName() .. " now casts and reels in while your fishing pole is on. Change it with /prof fish")
        end
    end
    if F.UpdateSign then F.UpdateSign() end
    if PP.fishWin and PP.fishWin:IsShown() then PP:RefreshFishing() end
end
F.Sync = Sync
function PP:FishingSync() Sync() end

function PP:FishingSetKey(key)
    key = str(key) and key:upper():gsub("%s+", "")
    if not key or key == "" or BAD_KEYS[key] then
        self:Print("That key cannot be the fishing key.")
        return false
    end
    self.db.fishKeyName = key
    Sync()
    if self:InCombat() then self:Print("Fishing key: " .. key .. " (after combat)") else self:Print("Fishing key: " .. key) end
    return true
end

-- Settings: the next key you press becomes the fishing key. Escape cancels.
function PP:FishingKeyCapture(btn, done)
    local function stop()
        btn.ppCapturing = nil
        call(btn, "SetScript", "OnKeyDown", nil)
        call(btn, "EnableKeyboard", false)
    end
    if btn.ppCapturing then stop(); if done then done() end return end
    btn.ppCapturing = true
    call(btn, "EnableKeyboard", true)
    btn:SetScript("OnKeyDown", function(_, key)
        if type(key) ~= "string" then return end
        key = key:upper()
        if key ~= "ESCAPE" and BAD_KEYS[key] then return end   -- Shift, Ctrl, Alt alone: keep waiting
        stop()
        if key ~= "ESCAPE" then PP:FishingSetKey(key) end
        if done then done() end
    end)
    if done then done() end
end

-- ---------- double right-click to cast (option, off by default) ----------
local lastRight = -100
local function worldMouseDown(_, button)
    if button ~= "RightButton" or not (PP.db and PP.db.fishDouble) then return end
    local t = now()
    local quick = (t - lastRight) < DOUBLE_CLICK
    lastRight = t
    if not quick then return end
    lastRight = -100
    if PP:InCombat() or not canBind() then return end
    F.Read()
    if not F.poleOn or F.lineOut or F.mounted or not ensureButtons() or not F.Arm() then return end
    -- this second click, when you let go, clicks the cast button once
    if pcall(SetOverrideBindingClick, mouseOwner, true, "BUTTON2", MOUSE_BUTTON) then F.mouseAt = t end
end
F.WorldMouseDown = worldMouseDown

-- ---------- catch log ----------
local function isFishLoot()
    if type(IsFishingLoot) == "function" then
        local ok, v = pcall(IsFishingLoot)
        if ok and v ~= nil and not secret(v) then return v == true end
    end
    return F.poleOn and (F.lineOut or now() - F.lineStop < 2) or false
end

-- How long a bite took: from the cast to the catch's loot (your reaction is in it too).
-- WoW never tells add-ons when a fish bites, so the bar learns the usual time from your own catches.
local BITE_KEEP, BITE_NEED, BAR_SECONDS = 40, 5, 30
function F.RecordBite(t)
    local db = PP.db
    if not db or type(t) ~= "number" or t < 1 or t > LINE_MAX then return end
    db.fishBites = type(db.fishBites) == "table" and db.fishBites or {}
    local b = db.fishBites
    b[#b + 1] = math.floor(t * 10 + 0.5) / 10
    while #b > BITE_KEEP do table.remove(b, 1) end
end
-- The usual bite window in seconds after the cast: from, to (nil until enough catches)
function F.BiteWindow()
    local b = PP.db and PP.db.fishBites
    if type(b) ~= "table" or #b < BITE_NEED then return nil end
    local s = {}
    for i, v in ipairs(b) do s[i] = v end
    table.sort(s)
    local function at(q) return s[math.max(1, math.min(#s, math.floor(#s * q + 0.5)))] end
    local from, to = at(0.15) - 1.5, at(0.85)   -- 1.5 s early: the loot opens after you react
    return math.max(0, from), math.max(from + 1, to)
end
F.BITE_NEED, F.BAR_SECONDS = BITE_NEED, BAR_SECONDS

function F.RecordLoot()
    local db = PP.db
    if not db or F.lootSeen or not isFishLoot() then return end
    F.lootSeen = true
    if F.lineStart > 0 and now() - F.lineStart <= LINE_MAX then F.RecordBite(now() - F.lineStart) end
    local zone = F.ZoneKey()
    local z = db.fishLog[zone]
    if not z then z = { catches = 0, items = {} }; db.fishLog[zone] = z end
    z.catches = z.catches + 1
    F.session.catches = F.session.catches + 1
    for i = 1, num(safe(GetNumLootItems)) or 0 do
        local r = pack(safe(GetLootSlotInfo, i))
        local name, qty = str(r[2]), num(r[3])
        local link = str(safe(GetLootSlotLink, i))
        local id = link and tonumber(link:match("item:(%d+)"))
        local key = id or name
        if key then
            local it = z.items[key]
            if not it then it = { n = 0 }; z.items[key] = it end
            local n = (qty and qty > 0) and qty or 1
            it.n = it.n + n
            it.name = name or it.name
            F.session.items = F.session.items + n
        end
    end
    local ch = char()
    ch.since = (ch.since or 0) + 1
    if F.UpdateSign then F.UpdateSign() end
    if PP.fishWin and PP.fishWin:IsShown() then PP:RefreshFishing() end
    if PP.tracker and PP.RefreshTracker and db.selected == "fishing" then PP:RefreshTracker() end
end

-- Zone's catches, most caught first: { { key, name, n }, ... }
function F.ZoneCatches(zone)
    local z = PP.db and PP.db.fishLog[zone]
    local out = {}
    if not z then return out, 0 end
    for key, it in pairs(z.items) do out[#out + 1] = { key = key, name = it.name or tostring(key), n = it.n or 0 } end
    table.sort(out, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    return out, z.catches or 0
end

-- ---------- pole on / weapons back (your click, out of combat) ----------
local function equip(item, slot)
    local fn = (C_Item and C_Item.EquipItemByName) or EquipItemByName
    if type(fn) ~= "function" then return false end
    return (pcall(fn, item, slot))
end
local function slotItem(slot)
    local id = num(safe(GetInventoryItemID, "player", slot))
    if not id then return nil end
    return { id = id, link = str(safe(GetInventoryItemLink, "player", slot)) }
end

local function bagPoles()
    local out = {}
    local Cn = C_Container
    if Cn and Cn.GetContainerNumSlots and Cn.GetContainerItemID then
        for bag = 0, 4 do
            for slot = 1, num(safe(Cn.GetContainerNumSlots, bag)) or 0 do
                local id = num(safe(Cn.GetContainerItemID, bag, slot))
                if id and isPole(id) then out[id] = true end
            end
        end
    else
        for id in pairs(D.poles) do
            if id ~= F.mainID and PP:Count(id, true) > 0 then out[id] = true end
        end
    end
    return out
end
local function poleRank(id, skill, level)
    local p = D.poles[id]
    if not p then return -1 end   -- a pole we have no numbers for: better than nothing
    if (p.skill or 0) > (skill or 0) or (p.level or 0) > level then return nil end
    return p.bonus
end
-- The best pole in your bags you can use: id, bonus (nil when there is none).
function F.BestPole()
    local level = PP:PlayerLevel()
    local best, bestRank
    for id in pairs(bagPoles()) do
        local rank = poleRank(id, F.skill, level)
        if rank and (not bestRank or rank > bestRank) then best, bestRank = id, rank end
    end
    return best, bestRank
end

function PP:FishingPoleOn()
    if not self.db then return false end
    if self:InCombat() then self:Print("Put the pole on after combat.") return false end
    F.Read()
    local ch = char()
    ch.gear = ch.gear or {}
    local best, rank = F.BestPole()
    local did = false
    local curRank = F.poleOn and (poleRank(F.mainID, F.skill, self:PlayerLevel()) or -1) or nil
    if best and (not curRank or rank > curRank) then
        if not F.poleOn then   -- remember the weapons, not an older pole
            ch.gear[MAIN_HAND] = slotItem(MAIN_HAND) or false
            ch.gear[OFF_HAND] = slotItem(OFF_HAND) or false
        end
        did = equip(best, MAIN_HAND) or did
    elseif not F.poleOn then
        self:Print("No fishing pole in your bags.")
        return false
    end
    for _, g in ipairs(D.gear) do
        local cur = slotItem(g.slot)
        if not (cur and cur.id == g.id) and self:Count(g.id, true) > 0 then
            if ch.gear[g.slot] == nil then ch.gear[g.slot] = cur or false end
            did = equip(g.id, g.slot) or did
        end
    end
    if not did then self:Print("Your best pole is already on.") end
    Sync()
    return true
end

function PP:FishingWeaponsBack()
    if not self.db then return false end
    if self:InCombat() then self:Print("Put your weapons back after combat.") return false end
    local gear = char().gear or {}
    local did = false
    for _, slot in ipairs({ MAIN_HAND, OFF_HAND, 1, 8 }) do
        local it = gear[slot]
        if type(it) == "table" and (it.link or it.id) then
            did = equip(it.link or it.id, slot) or did
        end
        -- hat and boots: forget them after, also an empty slot ("false"), or the real hat is never saved again
        if slot ~= MAIN_HAND and slot ~= OFF_HAND then gear[slot] = nil end
    end
    if not did then self:Print("No saved weapons. Put them on by hand.") end
    Sync()
    return did
end

-- ---------- the sign: "SPACE = FISH" ----------
local function clock(sec)
    sec = math.max(0, math.floor(sec + 0.5))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function bobberFar()
    if not F.lineOut or F.bind ~= "reel" or now() - F.lineStart < 1.5 then return false end
    -- The bobber is a game object, like a herb: UnitExists says "no" for objects, so it always looked
    -- too far. Ask UnitIsGameObject (what the herb and ore reminders use), then UnitExists.
    local seen = false
    for _, fn in ipairs({ UnitIsGameObject, UnitExists }) do
        if type(fn) == "function" then
            seen = true
            local ok, has = pcall(fn, "softinteract")
            if not ok or secret(has) then return false end   -- the game won't say: no hint
            if has then return false end
        end
    end
    return seen
end

-- The words on the sign: { big, bigColor, lines = { { text, color }, ... } }
function F.SignText()
    local key = keyName()
    local out = { lines = {} }
    local function add(text, color) if text then out.lines[#out.lines + 1] = { text, color or C.white } end end

    if PP:InCombat() or F.fight then
        out.big, out.color = "POLE IS ON", C.red
        add("Weapons are off!", C.red)
        return out
    end
    if F.bind == "reel" then out.big, out.color = key .. " = REEL IN", C.green
    elseif F.bind == "click" and F.next == "lure" then out.big, out.color = key .. " = LURE", C.yellow
    elseif F.bind == "click" then out.big, out.color = key .. " = FISH", C.gold
    elseif F.why == "moving" then out.big, out.color = "STAND STILL", C.gray
    elseif F.why == "mounted" then out.big, out.color = "GET OFF MOUNT", C.gray
    elseif F.why == "nospell" then out.big, out.color = "LEARN FISHING", C.red
    else out.big, out.color = "FISHING", C.gold end

    if F.lureLeft then
        add("Lure  " .. clock(F.lureLeft), F.lureLeft < 60 and C.yellow or C.white)
    elseif F.lureLeft == nil and (F.lureWentOff or F.lure) then
        add("LURE OFF", C.red)
    end
    if F.skill then
        local info = F.ZoneInfo()
        local t = "Skill " .. F.skill .. ((F.mod and F.mod > 0) and (" +" .. F.mod) or "")
        if info.need then t = t .. "  -  zone " .. info.need end
        add(t, C[STATE_COLOR[info.state] or "white"])
    end
    if F.free == 0 then add("BAGS FULL", C.red)
    elseif bobberFar() then add("Too far for the key. Right-click the bobber.", C.orange)
    else
        local hint = PP:FishingRankHint(F.skill, F.max)
        if hint then add(hint, C.orange)
        elseif F.free and F.free <= 2 then add("Bags: " .. F.free .. " left", C.yellow) end
    end
    return out
end

local function buildSign()
    local s = CreateFrame("Frame", "ProfessionPalFishSign", UIParent, "BackdropTemplate")
    F.sign = s
    s:SetSize(SIGN_W, 90)
    s:SetFrameStrata("LOW")
    s:SetClampedToScreen(true)
    s:SetMovable(true)
    s:EnableMouse(true)
    s:RegisterForDrag("LeftButton")
    PP.Skin(s, nil, nil, { compact = true })
    local pt = PP.db.fishSignPoint
    if type(pt) == "table" and pt[1] then
        s:SetPoint(pt[1], UIParent, pt[2] or pt[1], pt[3] or 0, pt[4] or 0)
    else
        s:SetPoint("TOP", UIParent, "TOP", 0, -170)
    end
    s:SetScript("OnDragStart", function(self) self:StartMoving() end)
    s:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        PP.db.fishSignPoint = { p, rp, x, y }
    end)
    s:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(PP.T and PP.T("Drag: move") or "Drag: move")
            GameTooltip:Show()
        end
    end)
    s:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    s.icon = PP.UIIcon(s, 40)
    s.icon:SetPoint("TOPLEFT", s, "TOPLEFT", 12, -10)
    s.icon:SetTexture(fishDef().icon)
    s.big = PP.UIText(s, 22, C.gold)
    s.big:SetPoint("LEFT", s.icon, "RIGHT", 10, 0)
    s.big:SetWidth(SIGN_W - 74)
    s.lines = {}
    for i = 1, 4 do
        local fs = PP.UIText(s, i == 1 and 17 or 15, C.white)
        fs:SetWidth(SIGN_W - 24)
        s.lines[i] = fs
    end
    -- bite-timing bar: time since the cast, with the usual bite time in green
    s.biteText = PP.UIText(s, 18, C.green)
    s.biteText:SetWidth(SIGN_W - 24)
    local bar = CreateFrame("Frame", nil, s)
    bar:SetSize(SIGN_W - 28, 16)
    s.bar = bar
    local function tex(layer, r, g, b, a)
        local t = bar:CreateTexture(nil, layer)
        t:SetTexture("Interface\\Buttons\\WHITE8X8")
        t:SetVertexColor(r, g, b, a)
        return t
    end
    bar.edge = tex("BACKGROUND", 0, 0, 0, 1); bar.edge:SetAllPoints(bar)
    bar.bg = tex("BORDER", 0.12, 0.12, 0.12, 1)
    bar.bg:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1); bar.bg:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -1, 1)
    bar.win = tex("ARTWORK", 0.1, 0.85, 0.1, 0.55)
    bar.fill = tex("OVERLAY", 1, 0.82, 0, 0.35)
    bar.mark = tex("OVERLAY", 1, 1, 1, 1); bar.mark:SetWidth(3)
    bar:Hide(); s.biteText:Hide()
    s:Hide()
    PP:FishingApplySign()
    return s
end

function PP:FishingApplySign()
    local s = F.sign
    if not (s and self.db) then return end
    s:SetScale(self.db.fishSignScale or 1)
    local a = self.db.fishSignAlpha or 0.6
    if DragbagEmporiumTheme and DragbagEmporiumTheme.ArtAlpha then DragbagEmporiumTheme.ArtAlpha(s, a) end
end

function F.UpdateSign()
    local db = PP.db
    if not db then return end
    local show = db.fishSign and F.poleOn
    if not show then
        if F.sign then F.sign:Hide() end
        return
    end
    local s = F.sign or buildSign()
    local text = F.SignText()
    s.big:SetText(text.big)
    s.big:SetTextColor(unpack(text.color))
    local y = -58
    for i, fs in ipairs(s.lines) do
        local line = text.lines[i]
        if line then
            fs:SetText(line[1])
            fs:SetTextColor(unpack(line[2]))
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", s, "TOPLEFT", 14, y)
            fs:Show()
            local h = fs.GetStringHeight and fs:GetStringHeight() or 0
            y = y - math.max(type(h) == "number" and h or 0, i == 1 and 18 or 16) - 4
        else
            fs:Hide()
        end
    end
    y = F.LayoutBiteBar(s, y)
    s:SetHeight(-y + 8)
    s:Show()
end

-- What the bite bar shows right now: nil (nothing), or { text, color, at, from, to, watch }
function F.BiteState()
    local db = PP.db
    if not (db and db.fishBiteBar ~= false and F.lineOut and F.bind == "reel") then return nil end
    local at = now() - F.lineStart
    local from, to = F.BiteWindow()
    if not from then
        local n = type(db.fishBites) == "table" and #db.fishBites or 0
        return { text = ("Learning bite times: %d / %d"):format(n, BITE_NEED), color = C.gray, at = at }
    end
    local watch = at >= from and at <= to + 3
    local text
    if watch then text = "WATCH FOR THE SPLASH!"
    elseif at < from then text = ("Bite in about %d s"):format(math.max(1, math.ceil(from - at)))
    else text = "Late bite. Keep watching." end
    return { text = text, color = watch and C.green or (at < from and C.white or C.yellow),
             at = at, from = from, to = to, watch = watch }
end

function F.LayoutBiteBar(s, y)
    local st = F.BiteState()
    if not st then s.bar:Hide(); s.biteText:Hide(); return y end
    s.biteText:SetText(st.text)
    s.biteText:SetTextColor(unpack(st.color))

    if s.biteText.SetFont and PP.FONT then s.biteText:SetFont(PP.FONT, st.watch and 22 or 16, "OUTLINE") end
    s.biteText:ClearAllPoints(); s.biteText:SetPoint("TOPLEFT", s, "TOPLEFT", 14, y); s.biteText:Show()
    y = y - (st.watch and 26 or 20)
    local bar = s.bar
    if st.from then
        local w = SIGN_W - 30
        local function px(sec) return math.max(0, math.min(w, sec / BAR_SECONDS * w)) end
        bar.win:ClearAllPoints()
        bar.win:SetPoint("TOPLEFT", bar, "TOPLEFT", 1 + px(st.from), -1)
        bar.win:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 1 + px(st.from), 1)
        bar.win:SetWidth(math.max(2, px(st.to) - px(st.from)))
        -- the green part blinks while it is time to watch
        local pulse = st.watch and (math.floor(now() * 4) % 2 == 0) and 1 or 0.55
        bar.win:SetVertexColor(0.1, st.watch and 1 or 0.85, 0.1, pulse)
        bar.fill:ClearAllPoints()
        bar.fill:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1); bar.fill:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 1, 1)
        bar.fill:SetWidth(math.max(1, px(st.at)))
        bar.mark:ClearAllPoints()
        bar.mark:SetPoint("TOPLEFT", bar, "TOPLEFT", px(st.at), 0); bar.mark:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", px(st.at), 0)
        bar:ClearAllPoints(); bar:SetPoint("TOPLEFT", s, "TOPLEFT", 14, y); bar:Show()
        y = y - 22
    else
        bar:Hide()
    end
    return y
end

-- ---------- the Fishing window (/prof fish) ----------
local LOG_ROWS, OTHER_ROWS = 8, 6

function PP:BuildFishing()
    if self.fishWin then return self.fishWin end
    local Text, Button, Head = PP.UIText, PP.UIButton, PP.UIHead
    local W = 430
    local w = PP.UIWindow("ProfessionPalFishing", W, "Fishing")
    self.fishWin = w
    w:SetPoint("CENTER", UIParent, "CENTER", 280, 40)
    w.status = Text(w, 20, C.gold); w.status:SetWidth(W - 48)
    w.poleBtn = Button(w, "Pole on", 170, 34, function() PP:FishingPoleOn() end)
    w.backBtn = Button(w, "Weapons back", 190, 34, function() PP:FishingWeaponsBack() end)
    w.info = {}
    for i = 1, 5 do
        local fs = Text(w, 16, C.white); fs:SetWidth(W - 48)
        w.info[i] = fs
    end
    w.logHead = Head(w, 16)
    w.logTotal = Text(w, 16, C.white); w.logTotal:SetWidth(W - 48)
    w.rows = {}
    for i = 1, LOG_ROWS do
        local r = CreateFrame("Frame", nil, w)
        r:SetSize(W - 48, 26)
        r.icon = PP.UIIcon(r, 22); r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.name = Text(r, 16, C.white); r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0); r.name:SetWidth(W - 150)
        if r.name.SetWordWrap then r.name:SetWordWrap(false) end
        r.count = Text(r, 16, C.white, "RIGHT"); r.count:SetPoint("RIGHT", r, "RIGHT", 0, 0); r.count:SetWidth(70)
        r:Hide()
        w.rows[i] = r
    end
    w.otherHead = Head(w, 16); w.otherHead:SetText("OTHER ZONES")
    w.others = {}
    for i = 1, OTHER_ROWS do
        local fs = Text(w, 15, C.gray); fs:SetWidth(W - 48)
        w.others[i] = fs
    end
    w.setBtn = Button(w, "Settings", 120, 30, function() PP:ToggleSettings() end)
    w.clearBtn = Button(w, "Clear log", 120, 30, function()
        PP.db.fishLog = {}
        F.session = { catches = 0, items = 0 }
        PP:RefreshFishing()
    end)
    w:SetScript("OnShow", function() PP:RefreshFishing() end)
    return w
end

function PP:RefreshFishing()
    local w = self.fishWin
    if not (w and self.db) then return end
    F.Read()
    local y = -52
    local function put(widget, h, x)
        widget:ClearAllPoints()
        widget:SetPoint("TOPLEFT", w, "TOPLEFT", x or 24, y)
        widget:Show()
        y = y - h
    end
    for _, fs in ipairs(w.info) do fs:Hide() end
    for _, r in ipairs(w.rows) do r:Hide() end
    for _, fs in ipairs(w.others) do fs:Hide() end
    w.otherHead:Hide()

    -- what the key does right now
    local key = keyName()
    local status, color
    if not F.skill then status, color = "Learn Fishing at a trainer", C.red
    elseif self:InCombat() and F.poleOn then status, color = "Pole is on. Weapons are off!", C.red
    elseif not F.poleOn then status, color = "Put your pole on", C.white
    else
        local sign = F.SignText()
        status, color = sign.big, sign.color
    end
    w.status:SetText(status); w.status:SetTextColor(unpack(color))
    put(w.status, 30)
    put(w.poleBtn, 44)
    w.backBtn:ClearAllPoints(); w.backBtn:SetPoint("LEFT", w.poleBtn, "RIGHT", 10, 0); w.backBtn:Show()

    local lines = {}
    if self.db.fishKey then lines[#lines + 1] = { key .. " casts. " .. key .. " again reels in.", C.gray } end
    if F.skill then
        lines[#lines + 1] = { "Skill " .. F.skill .. " / " .. (F.max or "?") .. ((F.mod and F.mod > 0) and ("  +" .. F.mod) or ""), C.white }
        for _, l in ipairs(self:FishingGuideLines()) do lines[#lines + 1] = l end
        local hint = self:FishingRankHint(F.skill, F.max)
        if hint then lines[#lines + 1] = { hint, C.orange } end
    end
    if F.poleOn then
        if F.lureLeft then lines[#lines + 1] = { "Lure  " .. clock(F.lureLeft), C.white }
        elseif F.lure then lines[#lines + 1] = { "Lure ready: " .. F.lure.name, C.yellow } end
    end
    for i, fs in ipairs(w.info) do
        local l = lines[i]
        if l then
            fs:SetText(l[1]); fs:SetTextColor(unpack(l[2]))
            local h = fs.GetStringHeight and fs:GetStringHeight() or 0
            put(fs, math.max(type(h) == "number" and h or 0, 18) + 5)
        end
    end

    -- catches in this zone
    y = y - 8
    local zone = F.ZoneKey()
    local catches, total = F.ZoneCatches(zone)
    w.logHead:SetText("CATCHES")
    put(w.logHead, 24)
    w.logTotal:SetText(zone .. ":  " .. total .. "   (now: " .. F.session.catches .. ")")
    put(w.logTotal, 26)
    for i, r in ipairs(w.rows) do
        local c = catches[i]
        if c then
            r.icon:SetTexture(self:Icon(type(c.key) == "number" and c.key or nil, fishDef().icon))
            r.name:SetText(c.name)
            r.count:SetText("x " .. c.n)
            put(r, 28)
        end
    end
    if #catches == 0 then
        w.rows[1].icon:SetTexture(fishDef().icon)
        w.rows[1].name:SetText("Nothing caught here yet")
        w.rows[1].count:SetText("")
        put(w.rows[1], 28)
    end

    -- other zones, most catches first
    local others = {}
    for name, z in pairs(self.db.fishLog) do
        if name ~= zone then others[#others + 1] = { name = name, n = z.catches or 0 } end
    end
    table.sort(others, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    if #others > 0 then
        y = y - 8
        put(w.otherHead, 24)
        for i, fs in ipairs(w.others) do
            local o = others[i]
            if o then
                fs:SetText(o.name .. ":  " .. o.n)
                put(fs, 22)
            end
        end
    end

    y = y - 10
    put(w.setBtn, 30)
    w.clearBtn:ClearAllPoints(); w.clearBtn:SetPoint("LEFT", w.setBtn, "RIGHT", 10, 0); w.clearBtn:Show()
    w:SetHeight(-y + 28)
end

function PP:ToggleFishing()
    if not self.db then return end
    local w = self:BuildFishing()
    if w:IsShown() then w:Hide() else w:Show(); self:RefreshFishing() end
end

function PP:FishingCommand(arg)
    arg = arg or ""
    local key = arg:match("^key%s+(%S+)")
    if arg == "" then self:ToggleFishing()
    elseif key then self:FishingSetKey(key)
    elseif arg == "on" or arg == "off" then
        self.db.fishKey = (arg == "on")
        Sync()
        self:Print(arg == "on" and "One key fishing is on." or "One key fishing is off.")
    elseif arg == "pole" then self:FishingPoleOn()
    elseif arg == "weapons" or arg == "back" then self:FishingWeaponsBack()
    elseif arg == "clear" then self.db.fishLog = {}; self:Print("Catch log cleared.")
    else self:Print("/prof fish  opens the Fishing window.  /prof fish key F  /prof fish on  /prof fish off  /prof fish pole  /prof fish weapons") end
end

-- ---------- events ----------
local FISH_IDS = {}
for _, id in ipairs(D.spells) do FISH_IDS[id] = true end

local function channelIsFishing(spellID)
    if num(spellID) and FISH_IDS[spellID] then return true end
    local name = str(safe(UnitChannelInfo, "player"))
    if name then return name == F.spell end
    -- the game will not name the channel: one that starts right after our own cast press is the line
    return F.poleOn and (now() - F.lastCast) < 3
end

local EVENTS = {
    "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
    "LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED",
    "PLAYER_EQUIPMENT_CHANGED", "UNIT_INVENTORY_CHANGED", "WEAPON_ENCHANT_CHANGED", "BAG_UPDATE_DELAYED",
    "PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_STARTED_MOVING", "PLAYER_STOPPED_MOVING",
    "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "SPELLS_CHANGED",
    "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "PLAYER_SOFT_INTERACT_CHANGED",
}
local ev = CreateFrame("Frame")
for _, e in ipairs(EVENTS) do pcall(ev.RegisterEvent, ev, e) end

local hooked = false
local function hookWorld()
    if hooked or type(WorldFrame) ~= "table" or type(WorldFrame.HookScript) ~= "function" then return end
    hooked = true
    pcall(WorldFrame.HookScript, WorldFrame, "OnMouseDown", worldMouseDown)
end

-- Nothing fishing-related is going on: no pole, no line, no borrowed key or settings, no sign or window.
-- Busy events (moving, bags, inventory, small zone changes) skip the full read then.
local function idle()
    local id = num(safe(GetInventoryItemID, "player", MAIN_HAND))
    return not F.poleOn and not F.lineOut and F.bind == "off" and id == F.mainID
        and not next(PP.db.fishCVars or {})
        and not (F.sign and F.sign:IsShown()) and not (PP.fishWin and PP.fishWin:IsShown())
end
F.Idle = idle

ev:SetScript("OnEvent", function(_, event, a1, _, a3)
    if not PP.db then return end
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        hookWorld()
        F.lineOut = false
        Sync()
    elseif event == "PLAYER_LOGOUT" then
        -- give everything back before the game saves its settings
        if not PP:InCombat() then setKey("off"); dropMouse() end
        F.CVars(true)
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- the game still allows binding changes inside this event: give the key back now
        if not PP:InCombat() then setKey("off"); dropMouse() end
        F.fight = true
        if F.poleOn then PP:Print("Your fishing pole is on. Weapons are off!") end
        F.UpdateSign()
    elseif event == "PLAYER_REGEN_ENABLED" then
        F.fight = false
        Sync()
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        if a1 == "player" and channelIsFishing(a3) then
            F.lineOut, F.lineStart = true, now()
            Sync()
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if a1 == "player" and F.lineOut then
            F.lineOut, F.lineStop = false, now()
            Sync()
        end
    elseif event == "LOOT_READY" or event == "LOOT_OPENED" then
        F.RecordLoot()
    elseif event == "LOOT_CLOSED" then
        F.lootSeen = false
    elseif event == "PLAYER_STARTED_MOVING" then
        F.movingEvt, F.movingAt = true, now()
        if not idle() then Sync() end
    elseif event == "PLAYER_STOPPED_MOVING" then
        F.movingEvt = false
        if not idle() then Sync() end
    elseif event == "UNIT_INVENTORY_CHANGED" then
        if a1 == "player" and not idle() then Sync() end
    elseif event == "BAG_UPDATE_DELAYED" or event == "ZONE_CHANGED" then
        if not idle() then Sync() end
    else
        Sync()
    end
end)

-- The clock: keeps the sign's lure timer fresh and makes sure the key matches what is true.
-- It only reads, draws and fixes the borrowed key. It never casts, reels, loots or uses an item.
local slow, fast = 0, 0
function F.Tick(dt)
    if not PP.db then return end
    slow, fast = slow + dt, fast + dt
    if slow >= 1 then
        slow, fast = 0, 0
        local id = num(safe(GetInventoryItemID, "player", MAIN_HAND))
        if F.poleOn or F.bind ~= "off" or id ~= F.mainID or next(PP.db.fishCVars) then Sync() end
    elseif fast >= 0.25 then
        fast = 0
        if F.sign and F.sign:IsShown() then
            F.lureLeft = F.LureLeft()
            F.UpdateSign()
        end
    end
end
local driver = CreateFrame("Frame")
driver:SetScript("OnUpdate", function(_, dt) F.Tick(type(dt) == "number" and dt or 0) end)
