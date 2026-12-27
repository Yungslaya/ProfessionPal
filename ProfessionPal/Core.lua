--[[ ProfessionPal - Core
  A display-only profession leveling guide for WoW: Forever.
  It never gathers, buys, moves or clicks anything for you. The only craft is the
  "Craft it" button: one click = one craft, like the game's own Create button.
  It only reads your skill level and bag/bank counts and shows text.

  How data works (so more professions can be added later):
    PP:AddProfession{ key, name, skillLine, icon, ranks, trainers, steps, altSteps, zones }
    steps = { { from, to, text, crafts, mats = { {id or name, perCraft, "Name"} }, ... } }
  See Data_Mining.lua and Data_Blacksmithing.lua.
]]

local ADDON, PP = ...
PP = PP or {}
_G.ProfessionPal = PP

PP.professions = {}
PP.byKey = {}

PP.FONT = DragbagEmporiumTheme.body
PP.TITLE_FONT = DragbagEmporiumTheme.title
PP.C = {
    gold   = { 0.94, 0.78, 0.47 },
    white  = { 0.93, 0.94, 0.96 },
    green  = { 0.45, 0.87, 0.60 },
    red    = { 1.00, 0.25, 0.25 },
    orange = { 1.00, 0.55, 0.15 },
    gray   = { 0.69, 0.74, 0.81 },   -- soft blue-gray, reads well on navy
    yellow = { 1.00, 0.86, 0.25 },   -- gold-yellow notes
}

-- ---------- look: dark navy panels, thin blue-gray border, lighter header strip ----------
PP.THEME = {
    bg        = { 0.083, 0.063, 0.045, 0.97 },
    band      = { 0.148, 0.109, 0.073, 1.00 },
    border    = { 0.382, 0.286, 0.161, 1.00 },
    inset     = { 0.120, 0.093, 0.064, 0.96 },
    btn       = { 0.157, 0.116, 0.077, 1.00 },
    btnHover  = { 0.235, 0.175, 0.104, 1.00 },
    btnSel    = { 0.170, 0.151, 0.102, 1.00 },
    btnBorder = { 0.390, 0.288, 0.157, 1.00 },
    selBorder = { 0.750, 0.600, 0.330, 1.00 },
}
local WHITE = "Interface\\Buttons\\WHITE8X8"

-- ---------- themes (Settings > Theme). Picked at login; Apply reloads the UI. ----------
PP.THEME_ORDER = { "tooltip", "journal", "ledger", "midnight", "emerald", "crimson" }
PP.DEFAULT_THEME = "tooltip"
PP.TOOLTIP_EDGE = "Interface\\Tooltips\\UI-Tooltip-Border"
PP.THEMES = {
    -- The shared look of the whole addon family: every window is a big WoW tooltip. Blue-black
    -- panel, the game's own tooltip border, gold labels, white values, red buttons with gold words.
    tooltip = { name = "Tooltip", tooltip = true,
        bg = { 0.030, 0.040, 0.090, 0.94 }, band = { 0.030, 0.040, 0.090, 0 },
        border = { 0.730, 0.740, 0.780, 1 }, line = { 0.200, 0.230, 0.330, 1 },
        inset = { 0.070, 0.085, 0.160, 0.92 },
        btn = { 0.420, 0.070, 0.040, 1 }, btnHover = { 0.580, 0.110, 0.070, 1 },
        btnSel = { 0.300, 0.050, 0.030, 1 }, btnBorder = { 0.850, 0.710, 0.420, 1 },
        selBorder = { 1, 0.820, 0, 1 }, btnText = { 1, 0.820, 0 },
        gold = { 1, 0.820, 0 }, white = { 1, 1, 1 }, gray = { 0.640, 0.660, 0.740 },
        green = { 0.250, 0.880, 0.250 }, red = { 1, 0.290, 0.240 }, yellow = { 0.900, 0.820, 0.120 } },
    journal = { name = "Journal" },   -- the look above (default)
    ledger = { name = "Gold Ledger", edge = 2, font = "Fonts\\ARIALN.TTF",
        bg = { 0.086, 0.075, 0.059, 0.97 }, band = { 0.190, 0.150, 0.080, 1 },
        border = { 0.790, 0.640, 0.150, 1 }, inset = { 0.135, 0.118, 0.094, 0.96 },
        btn = { 0.470, 0.080, 0.060, 1 }, btnHover = { 0.600, 0.120, 0.080, 1 },
        btnSel = { 0.330, 0.060, 0.040, 1 }, btnBorder = { 0.790, 0.640, 0.150, 1 },
        selBorder = { 1, 0.820, 0, 1 }, btnText = { 1, 0.820, 0 },
        gold = { 1, 0.820, 0 }, white = { 0.94, 0.93, 0.88 }, gray = { 0.72, 0.68, 0.60 } },
    midnight = { name = "Midnight",
        bg = { 0.050, 0.070, 0.120, 0.97 }, band = { 0.090, 0.120, 0.200, 1 },
        border = { 0.300, 0.380, 0.550, 1 }, inset = { 0.070, 0.100, 0.170, 0.96 },
        btn = { 0.100, 0.140, 0.240, 1 }, btnHover = { 0.150, 0.210, 0.350, 1 },
        btnSel = { 0.120, 0.180, 0.300, 1 }, btnBorder = { 0.300, 0.380, 0.550, 1 },
        selBorder = { 0.940, 0.780, 0.470, 1 } },
    emerald = { name = "Emerald",
        bg = { 0.040, 0.080, 0.060, 0.97 }, band = { 0.070, 0.140, 0.100, 1 },
        border = { 0.250, 0.550, 0.380, 1 }, inset = { 0.060, 0.110, 0.080, 0.96 },
        btn = { 0.080, 0.180, 0.120, 1 }, btnHover = { 0.120, 0.270, 0.180, 1 },
        btnSel = { 0.100, 0.220, 0.150, 1 }, btnBorder = { 0.250, 0.550, 0.380, 1 },
        selBorder = { 0.850, 0.950, 0.600, 1 },
        gold = { 0.95, 0.85, 0.45 }, gray = { 0.70, 0.80, 0.72 } },
    crimson = { name = "Crimson", edge = 2,
        bg = { 0.090, 0.035, 0.035, 0.97 }, band = { 0.180, 0.050, 0.050, 1 },
        border = { 0.600, 0.150, 0.120, 1 }, inset = { 0.130, 0.050, 0.050, 0.96 },
        btn = { 0.250, 0.060, 0.060, 1 }, btnHover = { 0.380, 0.090, 0.080, 1 },
        btnSel = { 0.300, 0.080, 0.070, 1 }, btnBorder = { 0.600, 0.150, 0.120, 1 },
        selBorder = { 1, 0.820, 0, 1 },
        gold = { 1, 0.820, 0 }, gray = { 0.80, 0.70, 0.68 } },
}
local function copyT(t) local o = {} for k, v in pairs(t) do o[k] = type(v) == "table" and copyT(v) or v end return o end
local BASE_THEME, BASE_C, BASE_FONT = copyT(PP.THEME), copyT(PP.C), PP.FONT

-- Fills PP.THEME / PP.C in place, so every window built after this uses the theme.
function PP:ApplyTheme(key)
    local th = PP.THEMES[key] or PP.THEMES[PP.DEFAULT_THEME]
    for k in pairs(PP.THEME) do PP.THEME[k] = nil end
    for k, v in pairs(BASE_THEME) do PP.THEME[k] = copyT(v) end
    for _, k in ipairs({ "bg", "band", "border", "inset", "btn", "btnHover", "btnSel", "btnBorder", "selBorder", "btnText" }) do
        if th[k] then PP.THEME[k] = copyT(th[k]) end
    end
    PP.THEME.edge = th.edge
    PP.THEME.tooltip, PP.THEME.line = th.tooltip, th.line and copyT(th.line) or nil
    for k, v in pairs(BASE_C) do
        local src = th[k] or v
        if PP.C[k] then for i = 1, 3 do PP.C[k][i] = src[i] end end
    end
    PP.FONT = DragbagEmporiumTheme.body
    -- one look for the whole addon family: the shared gold, white and gray
    local E = DragbagEmporiumTheme
    for name, src in pairs({ gold = E.GOLD, white = E.WHITE, gray = E.MUTE }) do
        if PP.C[name] then for i = 1, 3 do PP.C[name][i] = src[i] end end
    end
    PP.THEME.btnText = { E.BTN[1], E.BTN[2], E.BTN[3] }
    if PP.LocaleFonts then PP:LocaleFonts() end
end

-- Give a BackdropTemplate frame the shared journal look. bandHeight adds the lighter header strip.
-- The family look (EmporiumTheme.lua): windows get the ornate frame, boxes become steel cards.
-- opts: { compact = true } for small overlays, title = the title text, close = the close button.
function PP.Skin(f, bandHeight, colors, opts)
    local E = DragbagEmporiumTheme
    if E then
        if bandHeight or opts then return E.Window(f, bandHeight, opts) end
        -- buttons: UI.lua styles them when built
        if colors and colors.bg == PP.THEME.btn and f.IsObjectType and f:IsObjectType("Button") then return end
        return E.Card(f)
    end
    local T = PP.THEME
    colors = colors or {}
    -- Tooltip look: windows (anything with a header strip) wear the game's own tooltip border.
    -- Buttons, rows and boxes keep a thin flat edge so they stay crisp at small sizes.
    local tip = T.tooltip and bandHeight
    if tip and f.SetBackdrop then
        f:SetBackdrop({ bgFile = WHITE, edgeFile = PP.TOOLTIP_EDGE, edgeSize = 16,
                        insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        f:SetBackdropColor(unpack(colors.bg or T.bg))
        f:SetBackdropBorderColor(unpack(colors.border or T.border))
    elseif f.SetBackdrop then
        local e = T.edge or 1
        f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = e,
                        insets = { left = e, right = e, top = e, bottom = e } })
        f:SetBackdropColor(unpack(colors.bg or T.bg))
        f:SetBackdropBorderColor(unpack(colors.border or T.border))
    end
    if bandHeight and not f.band then
        local band = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        band:SetTexture(WHITE)
        band:SetVertexColor(unpack(T.band))
        local e = tip and 5 or (T.edge or 1)
        band:SetPoint("TOPLEFT", f, "TOPLEFT", e, -e)
        band:SetPoint("TOPRIGHT", f, "TOPRIGHT", -e, -e)
        band:SetHeight(bandHeight)
        local line = f:CreateTexture(nil, "BACKGROUND", nil, 2)
        line:SetTexture(WHITE)
        line:SetVertexColor(unpack(T.line or T.border))
        line:SetPoint("TOPLEFT", band, "BOTTOMLEFT", 0, 0)
        line:SetPoint("TOPRIGHT", band, "BOTTOMRIGHT", 0, 0)
        line:SetHeight(tip and 1 or (T.edge or 1))
        f.band, f.bandLine = band, line
    end
end

local DEFAULTS = {
    selected = nil,       -- profession key shown in the window
    smeltFirst = {},      -- [key] = true : use the "buy ore and smelt" plan
    forkChoice = {},      -- [key] = { [fork id] = way index } : the way picked where a route splits
    scale = 1.0,
    locked = false,
    point = nil,          -- saved window position
    told = {},            -- [key..rank] = true : "time to train" chat note already shown
    farmAutoFly = false, -- only after selecting a farm pin and opening a flight master
    harvestGuideDetails = false, -- compact node name and distance by default
    harvestMarkers = true, -- small historical herb/ore markers
    harvestGuide = false,  -- approximate guidance to previously discovered herb/ore spots
    harvestAlert = false,  -- display-only gathering reminders
    gatherMats = true,     -- crafting steps list what your gathering profession can collect first
    tracker = true,       -- small on-screen guide box
    trackerAlpha = 0.6,   -- tracker background opacity
    trackerScale = 1.0,
    trackerLocked = true,
    trackerHideCombat = true,
    trackerPoint = nil,
    trackerButtons = false, -- spell buttons (Find Minerals, Smelting, ...) on the tracker
    role = "auto",         -- gear picks: auto / dps / tank / heal
    showAll = false,       -- show every profession tab, not only the ones you know
    gearHideHard = true,  -- gear picks: hide pieces that need Favor plans or rare materials
    trainerMarks = true,   -- gold "PP" tag on trainer rows your plan needs (display only)
    autoLearn = false,     -- learn guide recipes when a trainer window is open (OFF by default)
    autoLearnMax = 10,     -- spending limit per trainer visit, in gold
    guides = {},           -- imported guides: [profession key] = { title, steps, kind }
    useGuide = {},         -- [profession key] = true : follow the imported guide
    theme = "journal",     -- look: see PP.THEMES
    hudSize = 0.6,         -- gathering HUD: share of the screen height
    hudAlpha = 0.5,        -- gathering HUD: how solid the map is (dots stay easy to see)
    hudRotate = true,      -- gathering HUD: turn with your character, so up is the way you face
    hudHideCombat = true,  -- gathering HUD: fade out during fights
    hudOffset = 0,         -- gathering HUD: up/down from the middle of the screen, in pixels
    hudCounter = true,     -- gathering HUD: small counter of what you're farming, under the map
    hudHoverKey = "ALT",   -- gathering HUD: hold this to read node names (ALT, CTRL, SHIFT or ALWAYS)
    minimapButton = true,  -- minimap button that opens the guide
    minimapAngle = 200,    -- where the minimap button sits around the edge, in degrees
    fishKey = true,        -- fishing: one key casts and reels in while a pole is on
    fishKeyName = "SPACE", -- fishing: the key that is borrowed
    fishStill = true,      -- fishing: only borrow the key while you stand still
    fishLure = true,       -- fishing: the key puts the best lure on first (one press)
    fishAutoLoot = true,   -- fishing: auto loot while the pole is on (your own setting is put back)
    fishSound = true,      -- fishing: louder splash while the pole is on (your sound is put back)
    fishQuiet = true,      -- fishing: music and background sound off while the pole is on (put back after)
    fishBiteBar = true,    -- fishing: bar on the sign with the usual bite time, learned from your catches
    fishDouble = false,    -- fishing: double right-click casts (OFF by default)
    fishSign = true,       -- fishing: the "SPACE = FISH" sign
    fishSignScale = 1.0,
    fishSignAlpha = 0.6,
    fishSignPoint = nil,
    fishLog = {},          -- fishing: catches per zone
    fishChars = {},        -- fishing: per character (saved weapons, catches since the last point)
    fishCVars = {},        -- fishing: game settings to put back
    campButton = true,     -- rest button: shows near a campfire or sleeping bag that would help you
    campScale = 1.0,
    campAlpha = 0.9,
    campPoint = nil,
}

function PP:StarterSetup(restore)
    if not self.db or (self.InCombat and self:InCombat()) then self:Print("Change the setup after combat.");return false end
    local keys={"scale","tracker","trackerAlpha","trackerScale","trackerLocked","trackerHideCombat","trackerButtons","harvestMarkers","harvestGuide","harvestGuideDetails","farmAutoFly","harvestAlert","showAll","gearHideHard","autoLearn"}
    if restore then
        if not self.db.starterBackup then return false end
        for key,value in pairs(self.db.starterBackup) do self.db[key]=value.value end
        self.db.starterBackup=nil
    else
        local old={}
        for _,key in ipairs(keys) do old[key]={value=self.db[key]};self.db[key]=DEFAULTS[key] end
        self.db.starterBackup=self.db.starterBackup or old
    end
    if self.ApplyTrackerLook then self:ApplyTrackerLook() end
    if self.RefreshSettings then self:RefreshSettings() end
    self:RequestRefresh()
    self:Print("Setup changed. /reload to finish applying it.")
    return true
end

-- ---------- small safe helpers ----------
local function pack(...) return { n = select("#", ...), ... } end

local function safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = pack(pcall(fn, ...))
    if r[1] then return unpack(r, 2, r.n) end
    return nil
end
PP.safe = safe

local function isNum(v)
    if type(v) ~= "number" then return false end
    if issecretvalue and safe(issecretvalue, v) then return false end
    return true
end

function PP:Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffffd100ProfessionPal:|r " .. tostring(PP.T and PP.T(msg) or msg))
    end
end

function PP:AddProfession(def)
    self.professions[#self.professions + 1] = def
    self.byKey[def.key] = def
end

-- Join several trainer lists into one (used for "who teaches this rank").
function PP.Join(...)
    local out = {}
    for i = 1, select("#", ...) do
        local list = select(i, ...)
        if list then for _, t in ipairs(list) do out[#out + 1] = t end end
    end
    return out
end

-- Short trainer rows { name, place, mapID, x, y, junior = true } -> { n, p, m, x, y, order }
function PP.TrainerList(rows)
    local out = {}
    for i, r in ipairs(rows or {}) do
        if r.n then
            local copy = {}
            for k, v in pairs(r) do copy[k] = v end
            out[#out + 1] = copy
        else
            out[#out + 1] = { n = r[1], p = r[2], m = r[3], x = r[4], y = r[5], order = i, junior = r.junior }
        end
    end
    return out
end

-- { [rank] = { A = rows, H = rows } } -> trainers[rank] = { Alliance, Horde, Neutral }.
-- A trainer for a higher rank also teaches the lower ranks, so each rank gets
-- its own list plus every higher list. Names on both sides become Neutral.
function PP.TrainerRanks(byRank)
    local out = {}
    -- the highest rank each trainer is listed for (Artisan trainers live in far-off places)
    local top = {}
    for k = 1, 4 do
        local set = byRank[k]
        if set then
            for _, side in ipairs({ set.A or {}, set.H or {} }) do
                for _, r in ipairs(side) do
                    local n = r.n or r[1]
                    if n then top[n] = math.max(top[n] or 0, k) end
                end
            end
        end
    end
    for r = 1, 4 do
        local seenA, seenH, a, h = {}, {}, {}, {}
        for k = r, 4 do
            local set = byRank[k]
            if set then
                for _, t in ipairs(PP.TrainerList(set.A)) do
                    if not seenA[t.n] then seenA[t.n] = true; t.order = (k - r) * 50 + (t.order or 0); a[#a + 1] = t end
                end
                for _, t in ipairs(PP.TrainerList(set.H)) do
                    if not seenH[t.n] then seenH[t.n] = true; t.order = (k - r) * 50 + (t.order or 0); h[#h + 1] = t end
                end
            end
        end
        for _, t in ipairs(a) do t.top = top[t.n] end
        for _, t in ipairs(h) do t.top = top[t.n] end
        if #a > 0 or #h > 0 then
            local res = { Alliance = {}, Horde = {}, Neutral = {} }
            for _, t in ipairs(a) do
                if seenH[t.n] then res.Neutral[#res.Neutral + 1] = t else res.Alliance[#res.Alliance + 1] = t end
            end
            for _, t in ipairs(h) do
                if not seenA[t.n] then res.Horde[#res.Horde + 1] = t end
            end
            out[r] = res
        end
    end
    return out
end

-- How many of a material for n crafts. Steps marked total = true list the
-- material for the whole step, others list it per craft.
function PP.MatNeed(st, m, n)
    if st.total then
        if not st.crafts or st.crafts <= 0 then return m[2] end
        return math.ceil(m[2] * n / st.crafts)
    end
    return m[2] * n
end

-- ---------- reading the player's real skill ----------
-- Returns skill, maxSkill  (nil if you do not know the profession)
function PP:GetSkill(def)
    -- Retail-style API (Forever uses the 12.x client)
    if GetProfessions and GetProfessionInfo then
        local list = pack(safe(GetProfessions))
        for i = 1, list.n do
            local idx = list[i]
            if idx then
                local p = pack(safe(GetProfessionInfo, idx))
                local name, rank, max, line = p[1], p[3], p[4], p[7]
                if (line == def.skillLine or name == def.name) and isNum(rank) then
                    return rank, isNum(max) and max or nil
                end
            end
        end
    end
    -- Forever's skill list by ID (also class skills like Lockpicking, which GetProfessions leaves out)
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID and def.skillLine then
        local info = safe(C_SkillInfo.GetSkillLineInfoByID, def.skillLine)
        if type(info) == "table" and isNum(info.rank) and info.rank > 0 then
            return info.rank, isNum(info.maxRank) and info.maxRank or nil
        end
    end
    -- Classic-style skill list
    if GetNumSkillLines and GetSkillLineInfo then
        local n = safe(GetNumSkillLines) or 0
        if not isNum(n) then n = 0 end
        for i = 1, n do
            local p = pack(safe(GetSkillLineInfo, i))
            if p[1] == def.name and not p[2] and isNum(p[4]) then
                return p[4], isNum(p[7]) and p[7] or nil
            end
        end
    end
    -- Last try: trade skill API (works once the profession window was opened)
    if C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID then
        local info = safe(C_TradeSkillUI.GetProfessionInfoBySkillLineID, def.skillLine)
        if type(info) == "table" and isNum(info.skillLevel) and info.skillLevel > 0 then
            return info.skillLevel, isNum(info.maxSkillLevel) and info.maxSkillLevel or nil
        end
    end
    return nil
end

-- ---------- bags + bank counts ----------
function PP:Count(item, bagsOnly)
    if item == nil then return 0 end
    local n
    if C_Item and C_Item.GetItemCount then
        n = safe(C_Item.GetItemCount, item, not bagsOnly, false, false, not bagsOnly)
        if n == nil then n = safe(C_Item.GetItemCount, item, not bagsOnly) end
    end
    if n == nil and GetItemCount then n = safe(GetItemCount, item, not bagsOnly) end
    if not isNum(n) then return 0 end
    return n
end

function PP:Icon(item, fallback)
    local icon
    if type(item) == "number" and C_Item then
        icon = safe(C_Item.GetItemIconByID, item)
        if not icon and C_Item.RequestLoadItemDataByID then
            safe(C_Item.RequestLoadItemDataByID, item)
        end
    elseif type(item) == "string" and C_Item and C_Item.GetItemIconByID then
        icon = safe(C_Item.GetItemIconByID, item)
    end
    return icon or fallback or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function PP:Faction()
    local f = safe(UnitFactionGroup, "player")
    if f == "Horde" or f == "Alliance" then return f end
    return "Alliance"
end

function PP:PlayerLevel()
    local l = safe(UnitLevel, "player")
    return isNum(l) and l or 1
end

function PP:CurrentMap()
    if C_Map and C_Map.GetBestMapForUnit then
        local m = safe(C_Map.GetBestMapForUnit, "player")
        if isNum(m) then return m end
    end
end

-- ---------- profession spells (for the tracker buttons) ----------
function PP:KnowsSpell(sp)
    if sp.id and IsPlayerSpell and safe(IsPlayerSpell, sp.id) then return true end
    if sp.id and C_SpellBook and C_SpellBook.IsSpellKnown and safe(C_SpellBook.IsSpellKnown, sp.id) then return true end
    if C_Spell and C_Spell.GetSpellInfo and safe(C_Spell.GetSpellInfo, sp.name) then return true end
    return false
end

-- Spells you know from professions you have learned
function PP:ActionSpells()
    local out = {}
    for _, def in ipairs(self.professions) do
        if def.spells and self:GetSkill(def) then
            for _, sp in ipairs(def.spells) do
                if self:KnowsSpell(sp) then
                    -- the profession's own button uses the profession icon (lookup by name can return the wrong picture)
                    if not sp.icon and sp.name == def.name then sp.icon = def.icon end
                    out[#out + 1] = sp
                end
            end
        end
    end
    return out
end

function PP:SpellIcon(sp)
    if sp.icon then return sp.icon end
    local tex
    if C_Spell and C_Spell.GetSpellTexture then
        tex = safe(C_Spell.GetSpellTexture, sp.name) or (sp.id and safe(C_Spell.GetSpellTexture, sp.id))
    end
    return tex or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function PP:InCombat()
    return safe(InCombatLockdown) and true or false
end

-- ---------- new recipes: "learn this first" ----------
-- The step's recipe as { id, at, src, name }, or nil if we don't know it
function PP:StepRecipe(def, st)
    local list = PP.Recipes and PP.Recipes[def.key]
    if not (list and st and st.text) then return nil end
    local r = list[st.text]
    if not r then return nil end
    return { id = r[1], at = r[2], src = r[3], name = st.text }
end

local function SpellKnown(id)
    if IsPlayerSpell and safe(IsPlayerSpell, id) then return true end
    if C_SpellBook and C_SpellBook.IsSpellKnown and safe(C_SpellBook.IsSpellKnown, id) then return true end
    return false
end

-- true / false, or nil when the game can't tell us (then we only give a gentle reminder)
function PP:KnowsRecipe(def, rec)
    if not (IsPlayerSpell or (C_SpellBook and C_SpellBook.IsSpellKnown)) then return nil end
    -- trust check: the recipe everyone starts with must show as known
    local starter
    for _, r in pairs(PP.Recipes[def.key] or {}) do
        if r[3] == "start" and (not starter or r[2] < starter[2]) then starter = r end
    end
    if starter and not SpellKnown(starter[1]) then return nil end
    return SpellKnown(rec.id)
end

-- The recipe you still need for this step, or nil. rec.sure = we know you don't have it.
function PP:RecipeToLearn(def, st, skill)
    if not skill then return nil end
    local rec = self:StepRecipe(def, st)
    if not rec or rec.src == "start" or skill < rec.at then return nil end
    local k = self:KnowsRecipe(def, rec)
    if k == true then return nil end
    rec.sure = (k == false)
    -- can't tell: remind only during the first few points of the step
    if k == nil and skill > (st.from or 0) + 3 then return nil end
    return rec
end

function PP:RecipeText(def, rec)
    if rec.src == "vendor" then return "Buy the recipe: " .. rec.name end
    if rec.src == "drop" then return "Get the recipe: " .. rec.name .. " (world drop, try the Auction House)" end
    return "Learn " .. rec.name .. " at your " .. def.name .. " trainer"
end

-- ---------- where you are: distances, closest first ----------
-- Classic zone map IDs, so we can measure how far a zone is from you.
local ZONE_MAP = {
    ["Durotar"] = 1411, ["Mulgore"] = 1412, ["The Barrens"] = 1413, ["Alterac Mountains"] = 1416,
    ["Arathi Highlands"] = 1417, ["Badlands"] = 1418, ["Tirisfal Glades"] = 1420, ["Silverpine Forest"] = 1421,
    ["Western Plaguelands"] = 1422, ["Eastern Plaguelands"] = 1423, ["Hillsbrad Foothills"] = 1424,
    ["The Hinterlands"] = 1425, ["Dun Morogh"] = 1426, ["Searing Gorge"] = 1427, ["Burning Steppes"] = 1428,
    ["Elwynn Forest"] = 1429, ["Duskwood"] = 1431, ["Loch Modan"] = 1432, ["Redridge Mountains"] = 1433,
    ["Stranglethorn Vale"] = 1434, ["Swamp of Sorrows"] = 1435, ["Westfall"] = 1436, ["Wetlands"] = 1437,
    ["Teldrassil"] = 1438, ["Darkshore"] = 1439, ["Ashenvale"] = 1440, ["Thousand Needles"] = 1441,
    ["Stonetalon Mountains"] = 1442, ["Desolace"] = 1443, ["Feralas"] = 1444, ["Dustwallow Marsh"] = 1445,
    ["Tanaris"] = 1446, ["Azshara"] = 1447, ["Felwood"] = 1448, ["Un'Goro Crater"] = 1449,
    ["Moonglade"] = 1450, ["Silithus"] = 1451, ["Winterspring"] = 1452,
    ["Blasted Lands"] = 1419, ["Deadwind Pass"] = 1430,
    ["Zephras Isle"] = 2521, ["Riverglades"] = 2548,
    -- Wowhead Forever object pages (read 2026-11-29); not seen in game yet
    ["Mount Hyjal"] = 2482, ["Shen'dralas"] = 2652,
}
PP.ZONE_MAP = ZONE_MAP

-- Each race's starting zone (used only if your position can't be read)
local HOME_ZONE = {
    Human = "Elwynn Forest", Dwarf = "Dun Morogh", Gnome = "Dun Morogh", NightElf = "Teldrassil",
    Orc = "Durotar", Troll = "Durotar", Tauren = "Mulgore", Scourge = "Tirisfal Glades", Undead = "Tirisfal Glades",
}

local worldCache = {}
-- World position of a map point: continentID, x, y  (nil if the game won't say)
-- nocache: your own live position changes all the time, so it is never kept (it grew without end).
local function WorldPos(map, x, y, nocache)
    if not (map and C_Map and C_Map.GetWorldPosFromMapPos) then return nil end
    local key = map .. ":" .. x .. ":" .. y
    local c = not nocache and worldCache[key]
    if c then return c[1], c[2], c[3] end
    local vec = CreateVector2D and safe(CreateVector2D, x, y) or { x = x, y = y }
    local p = pack(safe(C_Map.GetWorldPosFromMapPos, map, vec))
    local cont, pos = p[1], p[2]
    if not (isNum(cont) and type(pos) == "table") then return nil end
    local px = pos.x or (pos.GetXY and select(1, pos:GetXY()))
    local py = pos.y or (pos.GetXY and select(2, pos:GetXY()))
    if not (isNum(px) and isNum(py)) then return nil end
    if not nocache then worldCache[key] = { cont, px, py } end
    return cont, px, py
end
PP.WorldPos = WorldPos   -- map, x, y (0-1) -> continent, world x, world y

-- Your own world position: continentID, x, y
function PP:PlayerWorld()
    local map = self:CurrentMap()
    if map and C_Map and C_Map.GetPlayerMapPosition then
        local pos = safe(C_Map.GetPlayerMapPosition, map, "player")
        if type(pos) == "table" then
            local x = pos.x or (pos.GetXY and select(1, pos:GetXY()))
            local y = pos.y or (pos.GetXY and select(2, pos:GetXY()))
            if isNum(x) and isNum(y) then
                local c, wx, wy = WorldPos(map, x, y, true)
                if c then return c, wx, wy end
            end
        end
    end
    if UnitPosition then
        local p = pack(safe(UnitPosition, "player"))
        if isNum(p[1]) and isNum(p[2]) and isNum(p[4]) then return p[4], p[2], p[1] end
    end
    return nil
end

-- Yards from you to a map point (x, y in 0-100). Other continent = very far. nil = unknown.
function PP:Distance(map, x, y, me)
    me = me or { self:PlayerWorld() }
    if not me[1] or not map then return nil end
    local c, wx, wy = WorldPos(map, (x or 50) / 100, (y or 50) / 100)
    if not c then return nil end
    if c ~= me[1] then return 1e7 end
    local dx, dy = wx - me[2], wy - me[3]
    return math.sqrt(dx * dx + dy * dy)
end

-- ---------- travel time: boats, zeppelins, tram, and normal travel ----------
-- Hubs are on Classic maps (Stormwind on the WoW Forever map). Times are rough minutes.
-- NOT VERIFIED: WoW Forever's exact boat/portal list (Stormwind harbor <-> Auberdine assumed).
local HUBS = {
    sw_harbor   = { 1453, 21.8, 56.9, "Alliance" },  -- Stormwind harbor (Auberdine boat)
    southshore  = { 1424, 50.7, 70.4, "Alliance" },  -- Southshore dock (Hillsbrad)
    valanaar_a  = { 2521, 65.8, 83.8, "Alliance" },  -- Valanaar Skydocks (Dalaran airship)
    dalaran     = { 1416, 12.8, 51.2, "Alliance" },  -- Dalaran landing (Alterac Mountains)
    valanaar_h  = { 2521, 57.7, 81.0, "Horde" },     -- Valanaar (Mulgore airship)
    skywatcher  = { 1412, 34.3, 26.1, "Horde" },     -- Skywatcher Plateau (Mulgore)
    steamwheedle= { 1446, 68.6, 23.0, "both" },      -- Steamwheedle Port (Tanaris)
    powderfuse  = { 2548, 80.6, 54.6, "both" },      -- Powderfuse Port (Riverglades)
    sw_tram     = { 1453, 69.6, 31.4, "Alliance" },  -- Deeprun Tram, Stormwind side
    if_tram     = { 1455, 76.4, 51.2, "Alliance" },  -- Deeprun Tram, Ironforge side
    auberdine   = { 1439, 32.4, 44.0, "Alliance" },  -- Darkshore docks
    ruttheran   = { 1438, 55.0, 94.0, "Alliance" },  -- Rut'theran Village (Darnassus boat)
    menethil    = { 1437, 4.6, 57.0, "Alliance" },   -- Menethil Harbor (Wetlands)
    theramore   = { 1445, 71.6, 56.0, "Alliance" },  -- Theramore docks
    org_zep     = { 1411, 50.8, 13.6, "Horde" },     -- zeppelin tower outside Orgrimmar
    tirisfal_zep= { 1420, 60.8, 58.8, "Horde" },     -- zeppelin tower by Undercity
    gromgol     = { 1434, 31.6, 29.2, "Horde" },     -- Grom'gol zeppelin
    ratchet     = { 1413, 63.6, 38.6, "both" },      -- Ratchet docks
    bootybay    = { 1434, 25.8, 73.0, "both" },      -- Booty Bay docks
}
-- Routes + docks: Wowhead "Flight Points, Zeppelins, and Ships - WoW: Forever" and Method "All Travel
-- Routes in WoW Forever" (read 2026-11-29). Ride minutes are rough guesses (no source gives them).
-- The Auberdine -> Menethil -> Southshore -> Auberdine boat only goes one way.
local LINKS = {   -- { hub, hub, minutes, oneWay }
    { "sw_harbor", "auberdine", 3 }, { "auberdine", "ruttheran", 2 },
    { "auberdine", "menethil", 3, true }, { "menethil", "southshore", 3, true }, { "southshore", "auberdine", 3, true },
    { "menethil", "theramore", 3 }, { "sw_tram", "if_tram", 1.5 },
    { "org_zep", "tirisfal_zep", 3 }, { "org_zep", "gromgol", 3 }, { "tirisfal_zep", "gromgol", 3 },
    { "ratchet", "bootybay", 3 }, { "steamwheedle", "powderfuse", 3 },
    { "valanaar_a", "dalaran", 3 }, { "valanaar_h", "skywatcher", 3 },
}
PP.TRAVEL_LINKS = LINKS   -- for the tests
local TRAVEL_SPEED = 20     -- yards per second, on foot + flight paths mixed
local LEG_OVERHEAD = 20     -- seconds per leg (getting on, mounting up)

local function overland(a, b)
    if a[1] ~= b[1] then return nil end
    local dx, dy = a[2] - b[2], a[3] - b[3]
    return math.sqrt(dx * dx + dy * dy) / TRAVEL_SPEED + LEG_OVERHEAD
end

-- Seconds to get from you to a map point, using boats/zeppelins/tram for your faction.
-- nil = the game won't tell us where you are (or where that place is).
-- Real travel time from Shortest Path Forever (flights, boats, zeppelins), when that addon is installed.
-- nil when it isn't, is still loading, or can't find a way; then our own rough guess below is used.
local spfCache = {}
local function spfTravelTime(self, map, x, y)
    local api = ShortestPathForever and ShortestPathForever.API
    if not (type(api) == "table" and type(api.Estimate) == "function") then return nil end
    local here = self:CurrentMap()
    if not (here and C_Map and C_Map.GetPlayerMapPosition) then return nil end
    local pos = safe(C_Map.GetPlayerMapPosition, here, "player")
    if type(pos) ~= "table" then return nil end
    local px = pos.x or (pos.GetXY and select(1, pos:GetXY()))
    local py = pos.y or (pos.GetXY and select(2, pos:GetXY()))
    if not (isNum(px) and isNum(py)) then return nil end
    local tx, ty = (x or 50) / 100, (y or 50) / 100
    -- the same answer for 30 seconds while you stand in about the same place
    local key = string.format("%d:%.2f:%.2f:%d:%.2f:%.2f", here, px, py, map, tx, ty)
    local now = GetTime and GetTime() or 0
    local hit = spfCache[key]
    if hit and now - hit.at < 30 then return hit.seconds end
    local ok, seconds = pcall(api.Estimate, here, px, py, map, tx, ty)
    seconds = ok and isNum(seconds) and seconds or nil
    spfCache[key] = { at = now, seconds = seconds }
    return seconds
end

function PP:TravelTime(map, x, y, me)
    if not me and map then
        local seconds = spfTravelTime(self, map, x, y)
        if seconds then return seconds end
    end
    me = me or { self:PlayerWorld() }
    if not me[1] or not map then return nil end
    local tc, tx, ty = WorldPos(map, (x or 50) / 100, (y or 50) / 100)
    if not tc then return nil end
    local fac = self:Faction()
    -- nodes: 1 = you, 2 = target, then hubs you can use
    local nodes = { { me[1], me[2], me[3] }, { tc, tx, ty } }
    local index = {}
    for name, h in pairs(HUBS) do
        if h[4] == "both" or h[4] == fac then
            local c, wx, wy = WorldPos(h[1], h[2] / 100, h[3] / 100)
            if c then nodes[#nodes + 1] = { c, wx, wy }; index[name] = #nodes end
        end
    end
    local n = #nodes
    local extra = {}
    for _, l in ipairs(LINKS) do
        local a, b = index[l[1]], index[l[2]]
        if a and b then
            extra[a] = extra[a] or {}; extra[b] = extra[b] or {}
            extra[a][b] = l[3] * 60
            if not l[4] then extra[b][a] = l[3] * 60 end   -- one-way boats only go a -> b
        end
    end
    -- Dijkstra on a tiny graph
    local best, done = {}, {}
    best[1] = 0
    for _ = 1, n do
        local u, bu
        for i = 1, n do
            if not done[i] and best[i] and (not bu or best[i] < bu) then u, bu = i, best[i] end
        end
        if not u then break end
        if u == 2 then return bu end
        done[u] = true
        for v = 1, n do
            if not done[v] then
                local w = overland(nodes[u], nodes[v])
                local link = extra[u] and extra[u][v]
                if link and (not w or link < w) then w = link end
                if w and (not best[v] or bu + w < best[v]) then best[v] = bu + w end
            end
        end
    end
    return best[2]
end

function PP:CurrentZoneName()
    local z = safe(GetZoneText)
    if type(z) == "string" and z ~= "" then return z end
    local map = self:CurrentMap()
    if map and C_Map and C_Map.GetMapInfo then
        local info = safe(C_Map.GetMapInfo, map)
        if type(info) == "table" and type(info.name) == "string" then return info.name end
    end
end

-- Zones for this step and your faction, closest to you first:
-- { {name, level, tip, here, dist}, ... }
function PP:ZoneOptions(def, st)
    local list = {}
    local fac = self:Faction()
    -- built-in steps keep zone keys per faction; imported guides (saved before the fix too) use zoneList
    if st.zones and def.zones and type(st.zones[fac]) == "table" then
        for _, key in ipairs(st.zones[fac]) do
            local z = def.zones[key]
            if z then list[#list + 1] = { name = z[1], level = z[2], tip = z[3] } end
        end
    elseif st.zoneList then
        for _, z in ipairs(st.zoneList[fac] or {}) do
            list[#list + 1] = { name = z[1], tip = (z[2] and z[2] ~= "") and z[2] or nil }
        end
    end
    local me = { self:PlayerWorld() }
    local here = self:CurrentZoneName()
    local race = select(2, safe(UnitRace, "player"))
    local home = race and HOME_ZONE[race]
    for i, z in ipairs(list) do
        z.order = i
        z.here = (here ~= nil and z.name == here)
        z.dist = self:TravelTime(ZONE_MAP[z.name], 50, 50, me)
    end
    table.sort(list, function(a, b)
        if a.here ~= b.here then return a.here end
        if a.dist and b.dist and a.dist ~= b.dist then return a.dist < b.dist end
        if (a.dist ~= nil) ~= (b.dist ~= nil) then return a.dist ~= nil end
        local ah, bh = (home and a.name == home) and 1 or 0, (home and b.name == home) and 1 or 0
        if ah ~= bh then return ah > bh end
        return a.order < b.order
    end)
    return list
end

-- ---------- ranks + training ----------
-- cur = index of the rank you have (0 = not learned), nxt = next rank table
function PP:RankInfo(def, skill, max)
    if not skill then return 0, def.ranks[1], 1 end
    local cur
    if max then
        for i, r in ipairs(def.ranks) do if r.cap == max then cur = i end end
    end
    if not cur then
        cur = #def.ranks
        for i, r in ipairs(def.ranks) do if skill < r.cap then cur = i break end end
    end
    return cur, def.ranks[cur + 1], cur + 1
end

-- Highest skill you can reach right now (your current cap)
function PP:BracketEnd(def, skill, max)
    if max and max > 0 then return max end
    local cur = self:RankInfo(def, skill, max)
    local r = def.ranks[cur] or def.ranks[1]
    return r.cap
end

-- Trainers for a rank (your faction + neutral), closest to you first.
-- If your position can't be read: same zone first, then the guide's order.
function PP:TrainersFor(def, rankIndex)
    local set = def.trainers and def.trainers[rankIndex]
    if not set then return {} end
    local fac = self:Faction()
    local list = PP.Join(set[fac], set.Neutral)
    local map = self:CurrentMap()
    local me = { self:PlayerWorld() }
    -- quickest to reach first (boats, zeppelins, tram count). A trainer who is mainly there
    -- for a higher rank (Gadgetzan, Hyjal, Booty Bay...) gets about 5 minutes added per rank.
    for _, t in ipairs(list) do
        t.dist = self:TravelTime(t.m, t.x, t.y, me)
        if t.dist and t.top and t.top > rankIndex then t.dist = t.dist + (t.top - rankIndex) * 300 end
    end
    table.sort(list, function(a, b)
        if a.dist and b.dist and a.dist ~= b.dist then return a.dist < b.dist end
        if (a.dist ~= nil) ~= (b.dist ~= nil) then return a.dist ~= nil end
        local ah, bh = (map and a.m == map) and 1 or 0, (map and b.m == map) and 1 or 0
        if ah ~= bh then return ah > bh end
        return (a.order or 99) < (b.order or 99)
    end)
    return list
end

-- ---------- the plan ----------
function PP:UsingAlt(def, skill)
    return def.altSteps and self.db.smeltFirst[def.key] and (skill or 0) < def.altSteps.upTo
end

function PP:StepFor(def, skill)
    skill = skill or 0
    -- an imported guide comes first; where it has no step, the ProfessionPal guide fills in
    local g = self.ImportedGuide and self:ImportedGuide(def)
    if g then
        for _, st in ipairs(g.steps) do
            if skill >= st.from and skill < st.to then return st end
        end
    end
    if self:UsingAlt(def, skill) then
        for _, st in ipairs(def.altSteps.steps) do
            if skill >= st.from and skill < st.to then return st end
        end
    end
    -- the gathering-partner route (Cooking with Fishing), when you have the partner skill
    if def.pairSteps and self.PairOn and self:PairOn() and self.PairFor and self:PairFor(def) then
        for _, st in ipairs(def.pairSteps.steps) do
            if skill >= st.from and skill < st.to then return st end
        end
    end
    local fst = self:ForkStep(def, skill)
    if fst then return fst end
    for _, st in ipairs(def.steps) do
        if skill >= st.from and skill < st.to then return st end
    end
    return nil
end

-- ---------- where the route splits ----------
-- def.forks = { { id, from, to, ways = { { name, why, plans = { itemID }, steps = { ... } } } } }
-- The first way is the usual one. A way that needs plans is skipped (unless picked) when you
-- neither know its recipe nor carry the plans, so the guide falls back to one you can do.
function PP:ForkAt(def, skill)
    for _, fk in ipairs(def.forks or {}) do
        if skill >= fk.from and skill < fk.to then return fk end
    end
end

function PP:WayUsable(def, way)
    if not (way.plans and way.plans[1]) then return true end
    for _, item in ipairs(way.plans) do
        if self:Count(item) > 0 then return true end
    end
    local st = way.steps and way.steps[1]
    local rec = st and self:StepRecipe(def, st)
    return rec and self:KnowsRecipe(def, rec) == true or false
end

function PP:ForkWayIndex(def, fk)
    local saved = self.db.forkChoice and self.db.forkChoice[def.key]
    local i = saved and saved[fk.id]
    if i and fk.ways[i] then return i, true end
    for k, way in ipairs(fk.ways) do
        if self:WayUsable(def, way) then return k, false end
    end
    return 1, false
end

function PP:ForkStep(def, skill)
    local fk = self:ForkAt(def, skill)
    if not fk then return nil end
    local way = fk.ways[self:ForkWayIndex(def, fk)]
    for _, st in ipairs(way and way.steps or {}) do
        if skill >= st.from and skill < st.to then return st end
    end
    return nil
end

-- Pick the next way at the fork you are on (the window's "Other way" button)
function PP:NextForkWay(def, skill)
    local fk = self:ForkAt(def, skill or 1)
    if not fk then return end
    self.db.forkChoice = self.db.forkChoice or {}
    self.db.forkChoice[def.key] = self.db.forkChoice[def.key] or {}
    local i = self:ForkWayIndex(def, fk)
    self.db.forkChoice[def.key][fk.id] = (i % #fk.ways) + 1
end

-- ---------- make first: bolts, bars and parts this step uses ----------
-- step.prep = { { makes = itemID, crafts, text, mats = { { item, count, name } } } } :
-- what to make right before the step. Returns rows { text, makes, n, have } still to make.
function PP:PrepNow(st, skill)
    local out = {}
    if not st.prep then return out end
    local n = self:CraftsNow(st, skill or st.from)
    for _, p in ipairs(st.prep) do
        local need = 0
        for _, m in ipairs(st.mats or {}) do
            if m[1] == p.makes then need = PP.MatNeed(st, m, n) end
        end
        local have = self:Count(p.makes)
        if need > have then
            out[#out + 1] = { text = p.text, makes = p.makes, n = need - have, have = have, prep = p }
        end
    end
    return out
end

-- About how many crafts you need to go from skill a to skill b inside a step
function PP.CraftsFor(st, a, b)
    if not st.crafts then return 0 end
    a = math.max(a, st.from); b = math.min(b, st.to)
    if b <= a then return 0 end
    return math.max(1, math.ceil(st.crafts * (b - a) / (st.to - st.from)))
end

-- How many crafts to show for the step you are on right now
function PP:CraftsNow(st, skill)
    local n = PP.CraftsFor(st, skill or 1, st.to)
    if st.keepAll and st.makes then
        n = math.max(n, st.crafts - self:Count(st.makes))
    end
    return n
end

-- Shopping list from your skill up to the end of your bracket.
-- Returns list of { item, name, need, have, made }, endSkill, notes
function PP:ShoppingList(def, skill, max)
    skill = skill or 1
    local stop = self:BracketEnd(def, skill, max)
    if skill >= stop then
        local _, nxt = self:RankInfo(def, skill, max)
        if nxt then stop = nxt.cap end
    end
    local out, notes = self:ShoppingRange(def, skill, stop)
    return out, stop, notes
end

-- Materials to go from skill `skill` to `stop`. Returns list, notes (have = all you hold).
-- opt.start/opt.done = per step: the skill you started it at and crafts counted so far, so a step
--   split over sections adds up to the whole step (and "keep all" top-ups count once).
-- opt.pool = made items you hold or will have kept (bolts, stones), shared out across calls.
-- opt.made = items you make, shared across calls.
function PP:ShoppingRange(def, skill, stop, opt)
    opt = opt or {}
    local totals, order, notes = {}, {}, {}
    local made = opt.made or {}
    local pool = opt.pool or {}
    local s, guard = skill, 0
    local function add(m, count)
        local key = m[1]
        if not totals[key] then
            totals[key] = { item = m[1], name = m[3] or tostring(m[1]), need = 0 }
            order[#order + 1] = key
        end
        totals[key].need = totals[key].need + count
    end
    while s < stop and guard < 100 do
        guard = guard + 1
        local st = self:StepFor(def, s)
        if not st then break end
        local e = math.min(st.to, stop)
        local custom = self.ImportedGuide and self:ImportedGuide(def)
        if custom and not st.imported then
            for _, step in ipairs(custom.steps) do
                if step.from > s and step.from < e then e = step.from end
            end
        end
        -- a step split over sections: count from where you really started it, minus what
        -- earlier sections already counted, so the pieces add up to the whole step
        -- (only when this piece carries straight on from the last one: an imported step in
        -- between means a fresh piece)
        local carry = opt.last and opt.last[st] == s
        local start = carry and opt.start[st] or s
        local done = carry and opt.done[st] or 0
        local n = math.max(0, PP.CraftsFor(st, start, e) - done)
        -- "keep what you make": by the end of the step you hold st.crafts of them
        if st.keepAll and st.makes and e >= st.to then
            n = math.max(n, st.crafts - self:Count(st.makes) - done)
        end
        if opt.done then
            opt.start[st] = start
            opt.done[st] = done + n
            opt.last[st] = e
        end
        if st.makes then made[st.makes] = true end
        -- "keep what you make": these go into the pool a later step takes from
        if st.keepAll and st.makes then
            if pool[st.makes] == nil then pool[st.makes] = self:Count(st.makes) end
            pool[st.makes] = pool[st.makes] + n
        end
        -- make first: what this part needs of each made item, minus what you still hold
        for _, p in ipairs(st.prep or {}) do
            local need = 0
            for _, m in ipairs(st.mats or {}) do
                if m[1] == p.makes then need = PP.MatNeed(st, m, n) end
            end
            if pool[p.makes] == nil then pool[p.makes] = self:Count(p.makes) end
            local use = math.min(pool[p.makes], need)
            pool[p.makes] = pool[p.makes] - use
            local toMake = need - use
            if toMake > 0 then
                made[p.makes] = true
                -- p.mats is for p.crafts made items: scale to what is really missing
                local per = 1 / math.max(1, p.crafts or 1)
                for _, m in ipairs(p.mats or {}) do add(m, math.ceil(m[2] * toMake * per)) end
            end
        end
        for _, m in ipairs(st.mats or {}) do add(m, PP.MatNeed(st, m, n)) end
        if st.buyNote then notes[#notes + 1] = st.buyNote end
        if e <= s then break end
        s = e
    end
    local out = {}
    for _, key in ipairs(order) do
        local t = totals[key]
        t.have = self:Count(t.item)
        t.made = made[key] and true or false
        out[#out + 1] = t
    end
    return out, notes
end

-- Look-ahead list: one section per rank from your skill to the top (175-225, 225-300 ...).
-- What you hold (bags + bank) is shared out in order, so one stack is never counted twice.
-- Returns { { from, to, rank, list, notes, here } }
function PP:ShoppingPlan(def, skill, max)
    local learned = skill ~= nil
    skill = skill or 1
    local secs, left, s = {}, {}, skill
    local opt = { pool = {}, made = {}, done = {}, start = {}, last = {} }
    for _, r in ipairs(def.ranks or {}) do
        if r.cap > s then
            local list, notes = self:ShoppingRange(def, s, r.cap, opt)
            for _, t in ipairs(list) do
                if left[t.item] == nil then left[t.item] = t.have or 0 end
                t.have = math.min(left[t.item], t.need)
                left[t.item] = left[t.item] - t.have
            end
            secs[#secs + 1] = { from = s, to = r.cap, rank = r, list = list, notes = notes, here = #secs == 0,
                train = (max and max < r.cap) or (not max and not learned) or false }
            s = r.cap
        end
    end
    return secs
end

-- ---------- events ----------
local ev = CreateFrame("Frame")
PP.eventFrame = ev
local pending = false

function PP:RequestRefresh()
    if pending then return end
    pending = true
    local function go()
        pending = false
        PP:CheckTraining()
        if PP.Refresh then PP:Refresh() end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.2, go) else go() end
end

-- One chat note per rank when it is time to train (display only).
function PP:CheckTraining()
    if not self.db then return end
    for _, def in ipairs(self.professions) do
        local skill, max = self:GetSkill(def)
        if skill then
            local _, nxt, ni = self:RankInfo(def, skill, max)
            if nxt and skill >= nxt.skill then
                local k = def.key .. ni
                if not self.db.told[k] and self:PlayerLevel() >= (nxt.level or 0) then
                    self.db.told[k] = true
                    self:Print("Time to train |cffff8c26" .. nxt.name .. " " .. def.name .. "|r. Type /prof")
                end
            end
            -- a new recipe for the step you're on (one chat note per recipe)
            local rec = self:RecipeToLearn(def, self:StepFor(def, skill), skill)
            if rec and rec.sure then
                local k = def.key .. ":" .. rec.name
                if not self.db.told[k] then
                    self.db.told[k] = true
                    self:Print("|cffff8c26" .. self:RecipeText(def, rec) .. "|r. Type /prof")
                end
            end
        end
    end
end

local EVENTS = {
    "PLAYER_LOGIN", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "TRADE_SKILL_LIST_UPDATE",
    "BAG_UPDATE_DELAYED", "BANKFRAME_OPENED", "PLAYERBANKSLOTS_CHANGED",
    "GET_ITEM_INFO_RECEIVED", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS",
    "PLAYER_LEVEL_UP", "SPELLS_CHANGED",
}
for _, e in ipairs(EVENTS) do pcall(ev.RegisterEvent, ev, e) end

ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        ProfessionPalDB = ProfessionPalDB or {}
        for k, v in pairs(DEFAULTS) do
            if ProfessionPalDB[k] == nil then
                if type(v) == "table" then ProfessionPalDB[k] = {} else ProfessionPalDB[k] = v end
            end
        end
        -- Reset the old automatic arrow once; players can opt back in afterward.
        if not ProfessionPalDB.hoverGuideV2 then
            ProfessionPalDB.harvestGuide = false
            ProfessionPalDB.hoverGuideV2 = true
        end
        -- The addon family moved to one shared look. Switch everyone over once; any theme can
        -- still be picked in Settings afterward.
        if not ProfessionPalDB.sharedLook then
            ProfessionPalDB.theme = PP.DEFAULT_THEME
            ProfessionPalDB.sharedLook = true
        end
        PP.db = ProfessionPalDB
        PP:ApplyTheme(PP.db.theme)
        if PP.BuildUI then PP:BuildUI() end
    end
    if PP.db then PP:RequestRefresh() end
end)

SLASH_PROFESSIONPAL1 = "/prof"
SLASH_PROFESSIONPAL2 = "/professionpal"
SlashCmdList.PROFESSIONPAL = function(msg)
    local command, arg = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command == "starter" or command == "restore" then PP:StarterSetup(command=="restore")
    elseif command == "harvest" and PP.HarvestCommand then PP:HarvestCommand(arg)
    elseif command == "hud" and PP.GatherHUDCommand then PP:GatherHUDCommand(arg)
    elseif command == "debug" and PP.FarmDebugCommand then PP:FarmDebugCommand(arg)
    elseif command == "farm" and PP.ToggleFarmPlanner then PP:ToggleFarmPlanner()
    elseif command == "faire" and PP.ToggleFaire then PP:ToggleFaire()
    elseif command == "minimap" and PP.MinimapButtonCommand then PP:MinimapButtonCommand()
    elseif (command == "fish" or command == "fishing") and PP.FishingCommand then PP:FishingCommand(arg)
    elseif (command == "camp" or command == "rest") and PP.CampCommand then PP:CampCommand(arg)
    elseif PP.Toggle then PP:Toggle() end
end

-- The seller for a step's recipe: the step's own, else the same recipe's elsewhere in the guide
function PP:StepVendor(def, st)
    if st.vendor then return st.vendor end
    local function find(list)
        for _, o in ipairs(list or {}) do if o.text == st.text and o.vendor then return o.vendor end end
    end
    local v = find(def.steps)
    for _, fk in ipairs(def.forks or {}) do
        for _, way in ipairs(fk.ways) do v = v or find(way.steps) end
    end
    return v or find(def.pairSteps and def.pairSteps.steps) or find(def.altSteps and def.altSteps.steps)
end
