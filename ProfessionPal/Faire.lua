--[[ ProfessionPal - Darkmoon Faire list (/prof faire)

  What to bring to the Darkmoon Faire for the 14-slot bag: how many sets, which items make a set, how
  many you already have, and the cheapest way to get the rest. A set is what one hand-in takes.
  It only reads: your level, bags and bank, tickets, reputation, and the prices already seen (Prices.lua).
  Buying costs only; what things sell for is Market Ledger's job.

  Facts: Wowhead WoW: Forever, Darkmoon Faire guide and quest pages (Dec 2026).
    * It opens the Monday after the first Friday of the month and closes that Sunday.
      Odd months Elwynn Forest, even months Mulgore.
    * A hand-in gives 100 reputation, and each size stops being offered at its own reputation.
    * The voucher quest gives 5 tickets, once per character, from level 6.
]]
local _, PP = ...
local C = PP.C
local safe = PP.safe

local W, TW = 500, 440
local BAG, OTHER_BAG = 19291, 10051        -- Darkmoon Storage Box, Red Mageweave Bag (14 slots too)
local GOAL, TICKET = 50, 515               -- tickets for the bag, the ticket currency
local FACTION, REP = 909, 100              -- Darkmoon Faire, reputation for one hand-in
local VOUCHER = { tickets = 5, level = 6,
    Alliance = { quest = 7905, who = "Melnan Darkstone", where = "Ironforge" },
    Horde = { quest = 7926, who = "Kruban Darkblade", where = "Orgrimmar" } }

-- top = the reputation a size stops at: the last hand-in may start at top - 100
local TIERS = {
    { tickets = 1, level = 1, top = 500, items = {
        { 5134, 5, "Small Furry Paw" }, { 3240, 10, "Coarse Weightstone" }, { 4363, 5, "Copper Modulator" },
        { 2309, 3, "Embossed Leather Boots" } } },
    { tickets = 4, level = 10, top = 1100, items = {
        { 11407, 5, "Torn Bear Pelt" }, { 3486, 7, "Heavy Grinding Stone" }, { 4375, 7, "Whirring Bronze Gizmo" },
        { 2314, 3, "Toughened Leather Armor" } } },
    { tickets = 8, level = 20, top = 1700, items = {
        { 4582, 5, "Soft Bushy Tail" }, { 3835, 3, "Green Iron Bracers" }, { 9313, 36, "Green Firework" },
        { 5739, 3, "Barbaric Harness" } } },
    { tickets = 12, level = 30, top = 2500, items = {
        { 5117, 5, "Vibrant Plume" }, { 7945, 1, "Big Black Mace" }, { 11590, 6, "Mechanical Repair Kit" },
        { 8185, 1, "Turtle Scale Leggings" } } },
    { tickets = 20, level = 40, top = 9000, items = {
        { 11404, 10, "Evil Bat Eye" }, { 19933, 10, "Glowing Scorpid Blood" }, { 12644, 8, "Dense Grinding Stone" },
        { 15994, 6, "Thorium Widget" }, { 15564, 8, "Rugged Armor Kit" } } },
}
PP.FAIRE_TIERS = TIERS

local function hidden(v) return issecretvalue and issecretvalue(v) and true or false end
local function plain(v) if not hidden(v) then return v end end        -- a hidden value must not even be compared
local function num(v) if not hidden(v) and type(v) == "number" then return v end end

-- ---------- when and where ----------
-- "open" | "setup" | "soon", days until it opens (or, when open, until its last day), zone
function PP.FaireWhen(year, month, day, weekday)
    local function openDay(firstWeekday) return 1 + (6 - firstWeekday) % 7 + 3 end    -- weekday: 1 = Sunday, 6 = Friday
    local function zone(m) return m % 2 == 1 and "Elwynn Forest" or "Mulgore" end
    local first = (weekday - day) % 7 + 1
    local opens = openDay(first)
    if day > opens + 6 then
        local len = ({ 31, year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0) and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[month]
        local nextOpens = openDay((first - 1 + len) % 7 + 1)
        return "soon", len - day + nextOpens, zone(month % 12 + 1)
    end
    if day >= opens then return "open", opens + 6 - day, zone(month) end
    return day >= opens - 3 and "setup" or "soon", opens - day, zone(month)
end

local function when()
    local t = C_DateAndTime and safe(C_DateAndTime.GetCurrentCalendarTime)
    if hidden(t) or type(t) ~= "table" then return nil end
    local y, m, d, w = num(t.year), num(t.month), num(t.monthDay), num(t.weekday)
    if y and m and d and w then return PP.FaireWhen(y, m, d, w) end
end

-- ---------- the plan ----------
-- What the next sets of one size cost, cheapest first. A started set only costs what it is missing, and
-- nothing is counted that the Auction House did not have enough of. seen[n] = when price n was seen.
local function setCosts(rows)
    local pool = {}
    for _, row in ipairs(rows) do
        if row.each then
            local missing, left = row.qty - row.have % row.qty, row.amount or math.huge
            for _ = 1, 13 do                     -- 13 sets of the 4-ticket size reach 50
                if missing > left then break end
                pool[#pool + 1] = { missing * row.each, row.seenAt }
                left, missing = left - missing, row.qty
            end
        end
    end
    table.sort(pool, function(a, b) return a[1] < b[1] or a[1] == b[1] and a[2] > b[2] end)
    local costs, seen = {}, {}
    for n, set in ipairs(pool) do costs[n], seen[n] = set[1], set[2] end
    return costs, seen
end

-- The cheapest way to `need` tickets: { { tier =, count = }, ... } smallest first, the tickets still missing
-- when there is no way there, the cost, and how many sets have no price. The small size goes first: it is
-- refused first. sizes[i] = { ready = sets you have, pool = setCosts() }.
local ORDER = { "short", "noPrice", "cost", "hands", "got", "kinds", "first" }      -- fewer is better, in this order
function PP.FairePlan(level, need, rep, sizes)
    if need <= 0 then return {}, 0, 0, 0 end
    local best
    local counts = {}
    local function walk(i, got, hands, cost, noPrice)
        if i > #TIERS then
            local plan = { short = math.max(0, need - got), noPrice = noPrice, cost = cost, hands = hands, got = got, kinds = 0, parts = {} }
            for t = 1, #TIERS do
                if (counts[t] or 0) > 0 then
                    plan.kinds = plan.kinds + 1
                    plan.first = plan.first or counts[t]
                    plan.parts[plan.kinds] = { tier = t, count = counts[t] }
                end
            end
            if best then
                for _, key in ipairs(ORDER) do
                    if plan[key] > best[key] then return end
                    if plan[key] < best[key] then break end
                end
            end
            best = plan
            return
        end
        local tier, size = TIERS[i], sizes[i]
        local most = level >= tier.level and math.min(math.floor((tier.top - rep) / REP) - hands, math.ceil((need - got) / tier.tickets)) or 0
        for n = 0, math.max(0, most) do
            if n > size.ready then
                local price = size.pool[n - size.ready]
                if price then cost = cost + price else noPrice = noPrice + 1 end
            end
            counts[i] = n
            walk(i + 1, got + n * tier.tickets, hands + n, cost, noPrice)
        end
        counts[i] = 0
    end
    walk(1, 0, 0, 0, 0)
    return best.parts, best.short, best.cost, best.noPrice
end

local function ownBag()
    if PP:Count(BAG) > 0 then return true end
    local slot = (C_Container and C_Container.ContainerIDToInventoryID) or ContainerIDToInventoryID
    if not (slot and GetInventoryItemID) then return false end
    for i = 1, 4 do
        local id = num(safe(slot, i))
        if id and num(safe(GetInventoryItemID, "player", id)) == BAG then return true end
    end
    return false
end

-- A number the game may hide in a fight: the number, 0 when there is nothing yet, nil when hidden.
local function field(fn, id, key)
    local t = safe(fn, id)
    if hidden(t) then return nil end
    if type(t) ~= "table" then return 0 end
    local v = t[key]
    if hidden(v) then return nil end                 -- before any compare
    return num(v) or 0
end

-- Everything the window shows, read fresh.
function PP:FaireState()
    local s = { level = self:PlayerLevel(), have = ownBag(), parts = {}, short = 0 }
    s.tickets = field(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, TICKET, "quantity")
    s.rep = field(C_Reputation and C_Reputation.GetFactionDataByID, FACTION, "currentStanding")
    s.enough = s.tickets and s.tickets >= GOAL
    if s.have or s.enough then return s end
    if not (s.tickets and s.rep) then s.hidden = true; return s end
    local v = VOUCHER[self:Faction()]
    local quest = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    if v and s.level >= VOUCHER.level and quest and plain(safe(quest, v.quest)) == false then s.voucher = v end

    s.list = {}
    local sizes = {}
    for i, tier in ipairs(TIERS) do
        local size = { ready = 0, carried = 0, rows = {} }
        sizes[i] = size
        for _, it in ipairs(tier.items) do
            local row = { item = it[1], qty = it[2], name = it[3], have = self:Count(it[1]) }
            row.bank = math.max(0, row.have - self:Count(it[1], true))
            row.sets = math.floor(row.have / row.qty)
            size.ready = size.ready + row.sets
            size.carried = size.carried + math.floor((row.have - row.bank) / row.qty)
            local state, copper, seenAt, amount = self:MaterialPrice(row.item)
            row.state = state
            if state == "ok" then
                row.each, row.seenAt, row.amount = copper, seenAt, amount
                local missing = row.qty - row.have % row.qty
                if not amount or amount >= missing then row.price, row.missing = copper * missing, missing end
            end
            size.rows[#size.rows + 1] = row
            if s.level >= tier.level and s.rep + REP <= tier.top then       -- ask for every size you could hand in
                s.list[#s.list + 1] = { item = row.item, name = row.name, have = 0, need = row.qty }
            end
        end
        size.pool, size.seen = setCosts(size.rows)
    end
    s.list[#s.list + 1] = { item = OTHER_BAG, name = "Red Mageweave Bag", have = 0, need = 1 }

    s.parts, s.short, s.cost, s.noPrice = PP.FairePlan(s.level, GOAL - s.tickets - (s.voucher and VOUCHER.tickets or 0), s.rep, sizes)
    s.missing = 0
    for _, p in ipairs(s.parts) do
        local size = sizes[p.tier]
        p.rows, p.ready, p.visitBank = size.rows, math.min(size.ready, p.count), size.carried < p.count
        s.missing = s.missing + p.count - p.ready
        if p.ready < p.count then
            for _, row in ipairs(p.rows) do
                if row.price and (not p.cheap or row.price < p.cheap.price) then p.cheap = row end
            end
            for n = 1, math.min(p.count - p.ready, #size.seen) do               -- the oldest price in the cost
                s.seenAt = math.min(s.seenAt or size.seen[n], size.seen[n])
            end
        end
    end
    local state, copper, seenAt = self:MaterialPrice(OTHER_BAG)
    if state == "ok" and s.missing > 0 then
        s.other, s.seenAt = copper, math.min(s.seenAt or seenAt, seenAt)
    end
    return s
end

-- ---------- the window ----------
local win

local function itemName(id, english)
    local name = plain(safe(C_Item and C_Item.GetItemNameByID, id))
    if type(name) == "string" and name ~= "" then return name end
    return english
end

local function tip(self)
    if not (self.item and GameTooltip) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.item) end
    GameTooltip:Show()
end

local function itemRow(parent, icon)
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(TW, icon + 6)
    r.icon = PP.UIIcon(r, icon); r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.name = PP.UIText(r, 15, C.white); r.name:SetPoint("TOPLEFT", r, "TOPLEFT", icon + 10, -1); r.name:SetWidth(240)
    r.sub = PP.UIText(r, 13, C.gray); r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", icon + 10, -19); r.sub:SetWidth(240)
    r.right = PP.UIText(r, 16, C.white, "RIGHT"); r.right:SetPoint("RIGHT", r, "RIGHT", 0, 0); r.right:SetWidth(88)
    r.bank = PP.UIText(r, 13, C.yellow, "RIGHT"); r.bank:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, -19); r.bank:SetWidth(88)
    if r.name.SetWordWrap then r.name:SetWordWrap(false) end
    r.search = PP.UIButton(r, "Search", 66, 25, function()
        if not PP:SearchAuction(r.item, r.english) then PP:Print("Open the Auction House first.") end
    end)
    r.search:SetPoint("RIGHT", r, "RIGHT", -92, 0)
    r:EnableMouse(true)
    r:SetScript("OnEnter", tip)
    r:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return r
end

function PP:BuildFaire()
    if win then return win end
    local f = PP.UIWindow("ProfessionPalFaire", W, "Darkmoon Faire")
    win, self.faireWin = f, f
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    f.date = PP.UIText(f, 16, C.white); f.date:SetWidth(210)
    f.zone = PP.UIText(f, 16, C.gold, "RIGHT"); f.zone:SetWidth(150)
    f.pin = PP.UIButton(f, "Pin", 60, 24, function()
        PP:Pin({ n = "Darkmoon Faire", p = "Elwynn Forest", m = PP.ZONE_MAP["Elwynn Forest"], x = 41.5, y = 68.9 })
    end)
    f.bag = itemRow(f, 40); f.bag.right:SetWidth(160); f.bag.name:SetWidth(220)
    f.cost = PP.UIText(f, 16, C.gold); f.cost:SetWidth(310)
    f.info = PP.UIText(f, 13, C.gray); f.info:SetWidth(310)
    f.check = PP.UIButton(f, "Check Prices", 116, 30, function() if win.state and win.state.list then PP:CheckPrices({ { list = win.state.list } }) end end)
    f.other = itemRow(f, 28)
    f.heads, f.rows = {}, {}
    for i = 1, #TIERS do
        local h = CreateFrame("Frame", nil, f); h:SetSize(TW, 24)
        h.text = PP.UIHead(h, 16); h.text:SetPoint("LEFT", h, "LEFT", 0, 0); h.text:SetWidth(300)
        h.tag = PP.UIText(h, 15, C.gray, "RIGHT"); h.tag:SetPoint("RIGHT", h, "RIGHT", 0, 0); h.tag:SetWidth(130)
        f.heads[i] = h
    end
    f.order = PP.UIText(f, 15, C.white); f.order:SetWidth(TW)
    f.voucher = PP.UIText(f, 15, C.white); f.voucher:SetWidth(TW)
    f.note = PP.UIText(f, 15, C.orange); f.note:SetWidth(TW)
    f.buff = PP.UIText(f, 14, C.gray); f.buff:SetWidth(TW)
    f:SetScript("OnShow", function() PP:RefreshFaire() end)
    return f
end

local function dateText(state, days)
    if state == "open" then return days == 0 and "Open now. Last day!" or "Open now, until Sunday", C.green end
    if state == "setup" then return "Setting up. Opens Monday.", C.yellow end
    if state == "soon" then return days == 1 and "Opens tomorrow" or "Opens in " .. days .. " days", C.white end
end

-- A total short enough for one line: whole silver from 1g, whole gold from 100g.
local function about(copper)
    local unit = copper >= 1000000 and 10000 or copper >= 10000 and 100 or 1
    return math.floor(copper / unit) * unit
end

function PP:RefreshFaire()
    local f = win
    if not (f and f:IsShown()) then return end
    local s = self:FaireState()
    f.state = s
    for _, w in ipairs({ f.date, f.zone, f.pin, f.bag, f.cost, f.info, f.check, f.other, f.order, f.voucher, f.note, f.buff }) do w:Hide() end
    for _, h in ipairs(f.heads) do h:Hide() end
    for _, r in ipairs(f.rows) do r:Hide() end
    local y = -48
    local function put(w, h, x) w:ClearAllPoints(); w:SetPoint("TOPLEFT", f, "TOPLEFT", x or 30, y); w:Show(); y = y - h end
    local function text(w, words, color, gap)
        w:SetText(words); w:SetTextColor(unpack(color))
        local h = w:GetStringHeight()
        put(w, math.max(type(h) == "number" and h or 16, 16) + (gap or 6))
    end

    local state, days, zone = when()
    if state then
        local words, color = dateText(state, days)
        f.date:SetText(words); f.date:SetTextColor(unpack(color))
        f.zone:SetText(zone)
        f.zone:ClearAllPoints(); f.zone:SetPoint("TOPRIGHT", f, "TOPRIGHT", zone == "Elwynn Forest" and -100 or -30, y); f.zone:Show()
        if zone == "Elwynn Forest" then
            f.pin:ClearAllPoints(); f.pin:SetPoint("TOPRIGHT", f, "TOPRIGHT", -30, y + 4); f.pin:Show()
        end
        put(f.date, 30)
    end

    local function item(r, id, english) r.item, r.english = id, english; r.icon:SetTexture(self:Icon(id)); r.search:Hide() end
    local b = f.bag
    item(b, BAG, "Darkmoon Storage Box")
    b.name:SetText(itemName(BAG, "Darkmoon Storage Box")); b.name:SetTextColor(unpack(C.gold))
    b.sub:SetText("14 slots")
    b.right:SetText(s.have and "You have it" or s.tickets and s.tickets .. " / " .. GOAL .. " tickets" or "")
    b.right:SetTextColor(unpack((s.have or s.enough) and C.green or C.white))
    put(b, 54)

    local ah = _G.AuctionHouseFrame
    ah = ah and ah.IsShown and ah:IsShown() and true or false
    if s.have then text(f.note, "You only need one. Nothing to bring.", C.white)
    elseif s.enough then text(f.note, "You have enough. Get it from Gelvas Grimegate.", C.green)
    elseif s.hidden then text(f.note, "WoW hides this during a fight. Look again after.", C.orange)
    elseif s.short > 0 then
        local most = GOAL - s.short
        text(f.note, s.level < 40 and "At your level you can reach about " .. most .. " tickets. Level up for bigger sets."
            or "You can reach about " .. most .. " tickets.", C.orange, 10)
    end

    if #s.parts > 0 then
        local missing = s.missing > 0
        local words
        if not missing then words = s.short == 0 and "You have everything" or "You have these sets"
        elseif s.noPrice == 0 then
            words = (s.short == 0 and "Cheapest way: about " or "These sets: about ") .. PP.MoneyText(about(s.cost))
        else words = s.cost > 0 and "Some prices missing" or "No prices yet" end
        f.cost:SetText(words); f.cost:SetTextColor(unpack(missing and C.gold or C.green))
        if ah and missing then
            f.check:ClearAllPoints(); f.check:SetPoint("TOPRIGHT", f, "TOPRIGHT", -30, y); f.check:Show()
            if f.check.SetEnabled then f.check:SetEnabled(not self:CheckingPrices()) end
        end
        put(f.cost, 21)
        if missing then
            f.info:SetText(self:PriceNote() or s.seenAt and "Seen " .. PP.AgeText(math.max(0, time() - s.seenAt))
                or (ah and "Click Check Prices." or "Check them at the Auction House."))
            put(f.info, 23)
        else y = y - 6 end
        -- the other 14-slot bag can be cheaper than all of this
        if s.other then
            local r = f.other
            item(r, OTHER_BAG, "Red Mageweave Bag")
            local cheaper = s.short == 0 and s.noPrice == 0 and about(s.other) < about(s.cost)
            r.name:SetText(itemName(OTHER_BAG, "Red Mageweave Bag")); r.name:SetTextColor(unpack(C.white))
            r.sub:SetText(cheaper and "Also 14 slots, and cheaper" or "Also 14 slots"); r.sub:SetTextColor(unpack(cheaper and C.green or C.gray))
            r.right:SetText(PP.MoneyText(about(s.other))); r.right:SetTextColor(unpack(cheaper and C.green or C.white))
            put(r, 40)
        end
    end

    local n = 0
    for i, p in ipairs(s.parts) do
        local h = f.heads[i]
        h.text:SetText(p.count == 1 and "BRING 1 SET" or "BRING " .. p.count .. " SETS, ANY MIX")
        h.tag:SetText(p.ready .. " / " .. p.count .. " ready")
        h.tag:SetTextColor(unpack(p.ready >= p.count and C.green or C.gray))
        put(h, 28)
        for _, row in ipairs(p.rows) do if p.ready < p.count or row.sets > 0 then      -- all there: only what you have
            n = n + 1
            local r = f.rows[n] or itemRow(f, 30)
            f.rows[n] = r
            item(r, row.item, row.name)
            r.name:SetText(row.qty .. " x " .. itemName(row.item, row.name)); r.name:SetTextColor(unpack(C.white))
            local more, sub, color = p.ready < p.count, "", C.gray
            if more and row.price then
                sub = PP.MoneyText(row.price) .. (row.missing < row.qty and " for " .. row.missing .. " more" or "")
                if p.cheap == row then sub, color = sub .. " - cheapest", C.green end
            elseif more and row.state == "ok" then sub = "Only " .. row.amount .. " for sale"
            elseif more and row.state == "none" then sub = "None for sale" end
            r.sub:SetText(sub); r.sub:SetTextColor(unpack(color))
            r.right:ClearAllPoints(); r.right:SetPoint(p.visitBank and row.bank > 0 and "TOPRIGHT" or "RIGHT", r, p.visitBank and row.bank > 0 and "TOPRIGHT" or "RIGHT", 0, 0)
            r.right:SetText("have " .. row.have)
            r.right:SetTextColor(unpack(row.sets > 0 and C.green or C.white))
            r.bank:SetText(p.visitBank and row.bank > 0 and row.bank .. " in bank" or "")
            r.search:SetShown(ah and more)
            put(r, 38)
        end end
        y = y - 4
    end
    if #s.parts > 1 then text(f.order, "Hand them in from top to bottom.", C.white) end
    if s.voucher then
        text(f.voucher, "5 tickets: do " .. s.voucher.who .. "'s quest in " .. s.voucher.where .. ". Turn it in last.", C.yellow)
    end
    text(f.buff, "Sayge gives 10% damage for 2 hours: pick answer 1, then 1.", C.gray, 0)
    f:SetHeight(-y + 22)
    -- shrink to fit small screens
    local screenH = UIParent:GetHeight()
    if type(screenH) == "number" and screenH > 0 then f:SetScale(math.min(1, screenH / (-y + 62))) end
end

function PP:ToggleFaire()
    local f = self:BuildFaire()
    if f:IsShown() then f:Hide() else f:Show() end
end

-- ---------- keep it fresh while it is open ----------
local waiting
local ev = CreateFrame("Frame")
for _, name in ipairs({ "BAG_UPDATE_DELAYED", "CURRENCY_DISPLAY_UPDATE", "QUEST_TURNED_IN", "UPDATE_FACTION", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED",
                        "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED" }) do
    pcall(ev.RegisterEvent, ev, name)
end
ev:SetScript("OnEvent", function()
    if waiting or not (win and win:IsShown()) then return end
    waiting = true
    C_Timer.After(0.2, function() waiting = nil; PP:RefreshFaire() end)
end)
