--[[ ProfessionPal - what the Shopping List costs

  One click on Check Prices asks the Auction House once for the materials you still need, and the
  lowest price of each is kept for this realm and faction. Nothing is asked without a click, nothing
  is bought, and prices never change the guide or its order.
  Market Ledger's saved price is used instead when it is newer.
]]
local _, PP = ...
local C = PP.C

local CHECK_MAX = 100              -- the most items one Auction House request may hold
local WAIT = 10                    -- seconds before we say no answer came
local SETTLE = 2                   -- an empty answer is believed after this long
local RECENT = 5 * 60              -- answered this lately: a second click skips it while others wait
local FRESH = 24 * 60 * 60
local BAR = 46                     -- height of the price bar

local function secret(v) return issecretvalue and issecretvalue(v) and true or false end
local function number(v) return not secret(v) and type(v) == "number" and v == v and v < math.huge end

-- Bought from vendors, so an Auction House price would only mislead.
PP.VENDOR_MATS = {}
for _, id in ipairs({ 2320, 2321, 4291, 8343, 14341,          -- threads
                      2604, 2605, 4340, 2324, 2325, 6260,     -- dyes, bleach
                      4341, 4342, 6261, 10290,
                      4289, 2880, 3466, 3857,                 -- salt, flux, coal
                      3371, 3372, 8925, 18256,                -- vials
                      4399, 4400, 4470, 10647, 10648,         -- stocks, wood, ink, parchment
                      2678, 2692, 3713, 159,                  -- spices, spring water
                      6217, 17034, 17035 }) do                -- copper rod, seeds
    PP.VENDOR_MATS[id] = true
end

-- ---------- saved prices ----------
local function store(make)
    local db = PP.db
    local realm = GetRealmName and GetRealmName()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if not db or secret(realm) or secret(faction) or type(realm) ~= "string" or type(faction) ~= "string" then return nil end
    local key = realm .. ":" .. faction
    if type(db.ahPrices) ~= "table" then
        if not make then return nil end
        db.ahPrices = {}
    end
    if type(db.ahPrices[key]) ~= "table" then
        if not make then return nil end
        db.ahPrices[key] = {}
    end
    return db.ahPrices[key]
end

local function save(id, copper, now, amount)
    local s = store(true)
    if s then s[id] = { copper, now, amount } end    -- copper 0 = the game said none are for sale
end

-- "ok", copper, seenAt, how many were for sale   |   "none", nil, seenAt   |   nil (not known)
function PP:MaterialPrice(id, now)
    now = now or time()
    local s = store(false)
    local own = s and s[id]
    local state, copper, seenAt, amount
    if type(own) == "table" and number(own[1]) and number(own[2]) and own[2] <= now + 300 then
        if own[1] >= 1 then state, copper, seenAt, amount = "ok", own[1], own[2], number(own[3]) and own[3] or nil
        elseif now - own[2] <= FRESH then state, seenAt = "none", own[2] end      -- a day later: not known
    end
    if self.FarmMarketPrice then
        local theirs, price, at = self:FarmMarketPrice(id, now)
        if theirs == "ok" and (not seenAt or at > seenAt) then return "ok", price, at end
    end
    return state, copper, seenAt, amount
end

-- ---------- adding it up ----------
local function toBuy(t)
    local missing = (t.need or 0) - (t.have or 0)
    if missing > 0 and not t.made and not PP.VENDOR_MATS[t.item] then return missing end
end

-- total copper, items with a price, items without one, the oldest price's time, items none are for sale of
local function addUp(list, now, total, priced, unknown, oldest, noneLeft)
    noneLeft = noneLeft or 0
    for _, t in ipairs(list) do
        local missing = toBuy(t)
        if missing then
            local state, copper, seenAt = PP:MaterialPrice(t.item, now)
            if state == "ok" then
                total, priced = total + copper * missing, priced + 1
                oldest = math.min(oldest or seenAt, seenAt)
            else
                unknown = unknown + 1
                if state == "none" then noneLeft = noneLeft + 1 end
            end
        end
    end
    return total, priced, unknown, oldest, noneLeft
end

-- One line under a part of the list, or nil when there is nothing to say.
function PP:ShoppingCost(list, now)
    if type(list) ~= "table" then return nil end
    now = now or time()
    local total, priced, unknown, oldest = addUp(list, now, 0, 0, 0)
    if priced == 0 then return nil end
    local text = "To buy what is missing: at least " .. PP.MoneyText(total)
    if unknown > 0 then text = text .. ", plus " .. unknown .. (unknown == 1 and " item" or " items") .. " with no price" end
    return text .. (now - oldest > FRESH and ". Prices are over a day old." or ".")
end

-- ---------- one click, one request ----------
local pending, note, sending
local asked = {}                   -- [item] = when its answer came, so a long list moves on with each click

local function atAuction()
    local f = _G.AuctionHouseFrame
    return f and f.IsShown and f:IsShown() and C_AuctionHouse and C_AuctionHouse.SearchForItemKeys and true or false
end

local function refresh()
    if PP.shop then PP:RefreshShop() end
    if PP.RefreshFaire then PP:RefreshFaire() end
end

function PP:CheckingPrices() return pending ~= nil end
-- what to say about the last check, or nil
function PP:PriceNote() return pending and "Checking..." or note end

function PP:CheckPrices(secs)
    if pending or not atAuction() then return false end
    local ah = C_AuctionHouse
    local ready = PP.safe(ah.IsThrottledMessageSystemReady)
    if not secret(ready) and ready == false then
        note = "Auction House is busy. Try again."
        refresh()
        return false
    end
    local want, listed = {}, {}
    for _, sec in ipairs(secs or {}) do
        for _, t in ipairs(sec.list) do
            if toBuy(t) and not listed[t.item] then
                listed[t.item] = #want + 1
                want[#want + 1] = t.item
            end
        end
    end
    -- a cut-off answer: ask only for what is still missing, or the same rows would come back
    local waiting, now = {}, time()
    for _, id in ipairs(want) do
        if now - (asked[id] or 0) > RECENT then waiting[#waiting + 1] = id end
    end
    if #waiting > 0 then want = waiting end
    table.sort(want, function(a, b)          -- never answered first, then the oldest, then list order
        local x, y = asked[a] or 0, asked[b] or 0
        if x ~= y then return x < y end
        return listed[a] < listed[b]
    end)
    local keys, ids = {}, {}
    for _, id in ipairs(want) do
        if #keys >= CHECK_MAX then break end
        local key = PP.safe(ah.MakeItemKey, id)
        if type(key) == "table" then ids[id] = true; keys[#keys + 1] = key end
    end
    if #keys == 0 then return false end
    local order = Enum and Enum.AuctionHouseSortOrder
    local sorts = order and { { sortOrder = order.Price, reverseSort = false }, { sortOrder = order.Name, reverseSort = false } } or {}
    local mine = { ids = ids, all = #keys == #want }
    mine.empty = function()
        if pending ~= mine then return end
        for id in pairs(ids) do asked[id] = time() end
        pending, note = nil, "Nothing listed right now."
        refresh()
    end
    pending, note = mine, nil
    sending = true
    local ok = pcall(ah.SearchForItemKeys, keys, sorts)
    sending = false
    if not ok then
        pending, note = nil, "No prices came back. Try again."
        refresh()
        return false
    end
    C_Timer.After(WAIT, function()
        if pending ~= mine then return end
        pending, note = nil, "No prices came back. Try again."
        refresh()
    end)
    refresh()
    return true
end

-- Read the Auction House's own result list. Your own searches fill in prices too, for the
-- materials on the list you have open.
local function readResults()
    local ah = C_AuctionHouse
    if not (pending or PP.shopIds) then return end
    local rows = PP.safe(ah.GetBrowseResults)
    if secret(rows) or type(rows) ~= "table" then return end
    local now, low, amount, none, others = time(), {}, {}, {}, false
    for _, row in ipairs(rows) do
        local key = not secret(row) and type(row) == "table" and row.itemKey
        local id = not secret(key) and type(key) == "table" and key.itemID
        if number(id) then
            if pending and not pending.ids[id] then others = true end
            if (pending and pending.ids[id]) or (PP.shopIds and PP.shopIds[id]) then
                local count, price = row.totalQuantity, row.minPrice
                if number(count) then
                    if count > 0 then
                        amount[id] = (amount[id] or 0) + count
                        if number(price) and price >= 1 then low[id] = math.min(low[id] or price, price) end
                    else
                        none[id] = true
                    end
                end
            end
        end
    end
    -- "None for sale" is only said when the game says so: an item missing from the answer stays not known.
    local any = false
    for id, price in pairs(low) do
        any = true
        save(id, math.floor(price), now, amount[id])
        asked[id] = now
    end
    for id in pairs(none) do
        if not amount[id] then any = true; save(id, 0, now); asked[id] = now end
    end
    for id in pairs(amount) do               -- for sale after all, but at a price we can't read
        local s = store(false)
        if not low[id] and s and type(s[id]) == "table" and s[id][1] == 0 then s[id] = nil; any = true end
    end
    if any then note = nil end
    local full = PP.safe(ah.HasFullBrowseResults)
    full = not secret(full) and full == true
    if pending then
        if others then                       -- the answer to a different search
            pending, note = nil, "Another search took over. Try again."
        elseif any then
            if full then
                for id in pairs(pending.ids) do asked[id] = now end
                if not pending.all then note = "Some not checked. Click again." end
            else
                note = "Some not checked. Click again."
            end
            pending = nil
        elseif full and next(amount) then    -- listed, but no price we can read
            for id in pairs(pending.ids) do asked[id] = now end
            pending, note = nil, "No prices came back. Try again."
        elseif full and not pending.settling then
            -- empty: the game may only be clearing its list, so wait a moment for the real answer
            pending.settling = true
            C_Timer.After(SETTLE, pending.empty)
        end
    end
    if any or not pending then refresh() end
end

local ev = CreateFrame("Frame")
for _, name in ipairs({ "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED",
                        "AUCTION_HOUSE_BROWSE_FAILURE", "AUCTION_HOUSE_CLOSED" }) do
    pcall(ev.RegisterEvent, ev, name)
end
ev:SetScript("OnEvent", function(_, event)
    if event == "AUCTION_HOUSE_CLOSED" then
        pending, note = nil, nil
    elseif event == "AUCTION_HOUSE_BROWSE_FAILURE" then
        if pending then pending, note = nil, "No prices came back. Try again."; refresh() end
    else
        readResults()
    end
end)

-- A search of your own replaces ours, so its answer must not be read as ours.
if hooksecurefunc and C_AuctionHouse then
    for _, name in ipairs({ "SendBrowseQuery", "SearchForFavorites", "SearchForItemKeys" }) do
        if C_AuctionHouse[name] then
            hooksecurefunc(C_AuctionHouse, name, function()
                if sending or not pending then return end
                pending, note = nil, nil
                refresh()
            end)
        end
    end
end

-- ---------- on the Shopping List ----------
function PP:BuildPriceBar(s)
    local bar = CreateFrame("Frame", nil, s)
    bar:SetPoint("TOPLEFT", s, "TOPLEFT", 30, -76)
    bar:SetPoint("TOPRIGHT", s, "TOPRIGHT", -30, -76)
    bar:SetHeight(BAR - 6)
    bar.total = PP.UIText(bar, 16, C.gold)
    bar.total:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    bar.info = PP.UIText(bar, 13, C.gray)
    bar.info:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -21)
    for _, fs in ipairs({ bar.total, bar.info }) do
        fs:SetWidth(258)
        if fs.SetWordWrap then fs:SetWordWrap(false) end
    end
    bar.check = PP.UIButton(bar, "Check Prices", 116, 30, function() PP:CheckPrices(bar.secs) end)
    bar.check:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, -3)
    s.priceBar = bar
end

-- Fills the bar and returns the height it takes (0 = nothing to buy, so no bar).
function PP:RefreshPriceBar(s, secs)
    local bar = s.priceBar
    if not bar then return 0 end
    bar.secs = secs
    local ids, total, priced, unknown, oldest, noneLeft = {}, 0, 0, 0, nil, 0
    local now = time()
    for _, sec in ipairs(secs) do
        for _, t in ipairs(sec.list) do if not PP.VENDOR_MATS[t.item] then ids[t.item] = true end end
        total, priced, unknown, oldest, noneLeft = addUp(sec.list, now, total, priced, unknown, oldest, noneLeft)
    end
    self.shopIds = ids
    if priced + unknown == 0 then bar:Hide(); return 0 end
    local here = atAuction()
    if priced > 0 then
        -- short enough for one line: no copper past 1 gold, no silver past 100
        local unit = total >= 1000000 and 10000 or total >= 10000 and 100 or 1
        total = math.floor(total / unit) * unit
        bar.total:SetText("Auction House: at least " .. PP.MoneyText(total))
    else
        bar.total:SetText("No prices yet")
    end
    local info
    if pending then info = "Checking..."
    elseif note then info = note
    elseif priced == 0 and noneLeft == unknown then info = "None for sale"
    elseif priced == 0 then info = here and "Click Check Prices." or "Check them at the Auction House."
    else
        info = "Seen " .. PP.AgeText(math.max(0, now - oldest))
        if unknown > 0 then info = unknown .. " with no price. " .. info end
    end
    bar.info:SetText(info)
    bar.info:SetTextColor(unpack((oldest and now - oldest > FRESH and not pending) and C.orange or C.gray))
    bar.check:SetShown(here)
    if bar.check.SetEnabled then bar.check:SetEnabled(not pending) end
    bar:Show()
    return BAR
end

-- The small line under a material: its price, or where it comes from.
function PP:BindPrice(row, t)
    local text
    local missing = (t.need or 0) - (t.have or 0)
    if not t.made and missing > 0 then
        if PP.VENDOR_MATS[t.item] then text = "Sold by vendors"
        else
            local state, copper, _, amount = self:MaterialPrice(t.item)
            if state == "ok" then
                text = PP.MoneyText(copper) .. " each"
                if amount and amount < missing then text = text .. ", " .. amount .. " for sale" end
            elseif state == "none" then text = "None for sale" end
        end
    end
    if not row.price then
        if not text then return end
        row.price = PP.UIText(row, 13, C.gray)
        row.price:SetWidth(200)
        row.price:SetPoint("TOPLEFT", row, "TOPLEFT", 38, -18)
    end
    row.price:SetText(text or "")
    row.name:ClearAllPoints()
    if text then row.name:SetPoint("TOPLEFT", row, "TOPLEFT", 38, 0)
    else row.name:SetPoint("LEFT", row.icon, "RIGHT", 10, 0) end
end
