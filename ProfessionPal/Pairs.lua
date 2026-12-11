--[[ ProfessionPal - gather what you craft (gathering + crafting together)
  When you have the gathering partner of a crafting profession (Herbalism for Alchemy, Mining for
  Blacksmithing and Engineering, Skinning for Leatherworking), each crafting step first lists the
  materials you can gather yourself: how many are still missing, the skill each one needs, and the
  best zone with a Map button. Gathering them also raises the gathering skill, so both go up together.
  Settings > "Gather materials yourself" turns it off: then everything is bought.
  This only adds a "gather first" block. It never changes the leveling steps, their order or trainers.
]]
local _, PP = ...

-- crafting profession -> gathering partner
PP.PAIRS = {
    alchemy = "herbalism", blacksmithing = "mining", engineering = "mining", leatherworking = "skinning",
    cooking = "fishing",        -- catch the fish the Cooking steps use
    enchanting = "tailoring",   -- disenchant the green Tailoring crafts for dust and essences
}

-- Green (uncommon) Tailoring crafts on the route, with item level (Wowhead Forever item pages,
-- read 2026-12-01). Bags and white items don't disenchant.
PP.TAILOR_GREENS = {
    { id = 2584, name = "Woolen Cape", ilvl = 16 }, { id = 4314, name = "Double-stitched Woolen Shoulders", ilvl = 22 },
    { id = 7048, name = "Azure Silk Hood", ilvl = 29 }, { id = 7058, name = "Crimson Silk Vest", ilvl = 37 },
    { id = 7062, name = "Crimson Silk Pantaloons", ilvl = 39 }, { id = 9999, name = "Black Mageweave Leggings", ilvl = 41 },
    { id = 10027, name = "Black Mageweave Shoulders", ilvl = 46 }, { id = 13856, name = "Runecloth Belt", ilvl = 51 },
    { id = 13863, name = "Runecloth Gloves", ilvl = 55 }, { id = 254123, name = "Runecloth Cuffs", ilvl = 57 },
    { id = 13867, name = "Runecloth Shoulders", ilvl = 61 }, { id = 14130, name = "Wizardweave Turban", ilvl = 61 },
}

-- Disenchanting a green armor piece: Forever's client disenchant table (build 1.60.1) with the server's
-- loot chances, which match warcraft.wiki.gg "Disenchanting tables" (Classic); checked 2026-12-01.
-- { lowest ilvl, highest ilvl, dust, dust per piece on average, essence, essence per piece on average }
-- Averages = chance x middle of the amount range (dust 75%, essence 20%; 80/20 at the lowest band).
PP.DISENCHANT = {
    { 5, 15, 10940, 1.2, 10938, 0.3 }, { 16, 20, 10940, 1.9, 10939, 0.3 }, { 21, 25, 10940, 3.75, 10998, 0.22 },
    { 26, 30, 11083, 1.1, 11082, 0.3 }, { 31, 35, 11083, 2.6, 11134, 0.3 }, { 36, 40, 11137, 1.1, 11135, 0.3 },
    { 41, 45, 11137, 2.6, 11174, 0.3 }, { 46, 50, 11176, 1.1, 11175, 0.3 }, { 51, 55, 11176, 2.6, 16202, 0.3 },
    { 56, 60, 16204, 1.1, 16203, 0.3 }, { 61, 99, 16204, 2.6, 16203, 0.5 },
}

-- Bars are smelted from ore one for one; Bronze takes a Copper and a Tin Bar for 2.
-- Steel is Iron + Coal (Coal is bought), so only the Iron Ore is gathered.
PP.BAR_ORE = {
    [2840] = { { 2770, 1 } },                   -- Copper Bar <- Copper Ore
    [3576] = { { 2771, 1 } },                   -- Tin Bar <- Tin Ore
    [2841] = { { 2770, 0.5 }, { 2771, 0.5 } },  -- Bronze Bar <- Copper + Tin
    [2842] = { { 2775, 1 } },                   -- Silver Bar <- Silver Ore
    [3575] = { { 2772, 1 } },                   -- Iron Bar <- Iron Ore
    [3577] = { { 2776, 1 } },                   -- Gold Bar <- Gold Ore
    [3859] = { { 2772, 1 } },                   -- Steel Bar <- Iron Ore (+ Coal, bought)
    [3860] = { { 3858, 1 } },                   -- Mithril Bar <- Mithril Ore
    [6037] = { { 7911, 1 } },                   -- Truesilver Bar <- Truesilver Ore
    [12359] = { { 10620, 1 } },                 -- Thorium Bar <- Thorium Ore
}

function PP:PairOn()
    return self.db.gatherMats ~= false
end

-- The gathering partner you have for this craft, with your skill in it
function PP:PairFor(def)
    local key = self.PAIRS[def.key]
    local g = key and self.byKey[key]
    if not g then return nil end
    local skill = self:GetSkill(g)
    if not skill then return nil end
    return g, skill
end

local function farmable(id)
    for _, f in ipairs(PP.FARMABLE or {}) do if f.id == id then return f end end
end

local function plannerItem(id)
    for _, it in ipairs(PP:FarmPlannerItems() or {}) do if it.id == id then return it end end
end

-- What to gather for this step: { id, name, n, skill, can, zone = { map, name }, item }
function PP:GatherFirst(def, st, skill)
    if not (self:PairOn() and st and st.mats and not st.nodes) then return {} end
    local g, gskill = self:PairFor(def)
    if not g then return {} end
    local n = self:CraftsNow(st, skill or st.from)
    local want, order, ore = {}, {}, {}
    local function add(id, count)
        if count <= 0 then return end
        if not want[id] then want[id] = 0; order[#order + 1] = id end
        want[id] = want[id] + count
    end
    local function material(id, count)
        if g.key == "fishing" then
            if self.FISH_SOURCES and self.FISH_SOURCES[id] then add(id, count) end
            return
        end
        if g.key == "tailoring" then
            if self:DisenchantSource(id) then add(id, count) end
            return
        end
        local f = farmable(id)
        if f and f.prof == g.key then return add(id, count) end
        for _, o in ipairs((g.key == "mining" and self.BAR_ORE[id]) or {}) do
            ore[o[1]] = true
            add(o[1], math.ceil(count * o[2]))
        end
    end
    for _, m in ipairs(st.mats) do
        local need = PP.MatNeed(st, m, n) - self:Count(m[1])
        if need > 0 then material(m[1], need) end
    end
    for _, row in ipairs(self:PrepNow(st, skill)) do
        -- prep.mats is for prep.crafts made items: scale to what is really missing
        local share = row.n / math.max(1, row.prep.crafts)
        for _, m in ipairs(row.prep.mats or {}) do material(m[1], math.ceil(m[2] * share)) end
    end
    local out = {}
    for _, id in ipairs(order) do
        if g.key == "fishing" then
            out[#out + 1] = self:FishRow(id, want[id], gskill)
        elseif g.key == "tailoring" then
            local row = self:DisenchantRow(id, want[id], gskill)
            if row then out[#out + 1] = row end
        end
        local f = (g.key ~= "fishing" and g.key ~= "tailoring") and farmable(id)
        -- materials were counted against your bags above; ore for bars is counted here
        local left = ore[id] and (want[id] - self:Count(id)) or want[id]
        if left > 0 and f then
            local row = { id = id, name = f.name, n = left, skill = f.skill or 1, can = gskill >= (f.skill or 1) }
            local it = plannerItem(id)
            if it then
                row.item = it
                local z = self:FarmItemZones(it)[1]
                if z then row.zone = { map = z.map, name = z.name, danger = z.danger } end
            end
            out[#out + 1] = row
        end
    end
    return out, g, gskill
end

-- One line per material for the window and the tracker
function PP:GatherLine(row, g)
    if row.de then
        local d = row.de
        local t = row.n .. " " .. row.name .. ":  make and disenchant about " .. d.pieces .. " " .. d.name
        if d.have > 0 then t = t .. " (you have " .. d.have .. ")" end
        if not row.can then t = t .. "  (Tailoring " .. row.skill .. " first)" end
        return t
    end
    local t = row.n .. " " .. row.name
    if row.fish then
        if not row.can then
            return t .. "  (Fishing " .. row.skill .. ": buy them or level Fishing first)"
        end
        local where = row.zone.water and row.zone.water ~= row.zone.name and (row.zone.water .. ", " .. row.zone.name) or row.zone.name
        if row.zone.near and row.zone.near ~= "" then where = where .. " (" .. row.zone.near .. ")" end
        return t .. "  -  fish at " .. where .. (row.miss and " (some get away: use a lure)" or "")
            .. (row.careful and (" (monsters about level " .. row.careful .. ")") or "") .. (row.night and ", at night" or "")
    end
    if not row.can then
        t = t .. "  (" .. g.name .. " " .. row.skill .. ": buy them or level " .. g.name .. " first)"
    elseif row.zone then
        local lv = self.ZONE_LEVEL and self.ZONE_LEVEL[row.zone.map]
        t = t .. "  -  " .. row.zone.name .. (row.zone.danger and lv and ("  (monsters " .. lv[1] .. "+, careful)") or "")
    end
    return t
end

-- Open the map on the material's best zone with its spots
function PP:GatherOnMap(row)
    if row and row.fish and row.zone then
        -- a checked spot to stand on: pin it, else open the zone
        local z = row.zone
        if z.x and z.map then
            return self:PinFishSpot({ zone = z.name, water = z.water or z.name, near = z.near, map = z.map, x = z.x, y = z.y }, "Fish: " .. row.name)
        end
        if self.ShowZoneOnMap then return self:ShowZoneOnMap({ text = "Fish for " .. row.name, nodes = {} }, z.name) end
    end
    if not (row and row.item and row.zone and self.ShowZoneOnMap) then return false end
    local nodes = {}
    for _, node in ipairs(row.item.nodes) do nodes[#nodes + 1] = { node } end
    return self:ShowZoneOnMap({ text = "Gather " .. row.name, nodes = nodes }, row.zone.name)
end

-- ---------- combined guide: what to do before the craft step ----------
-- Returns nil (nothing to do first), or
--   { kind = "train", g, gskill, rank }                          gathering rank too low: train it
--   { kind = "catchup", g, gskill, need, names, step }           gathering skill too low: raise it first
--   { kind = "gather", g, gskill, rows }                         gather these, then craft
function PP:CombinedPlan(def, st, skill)
    local rows, g, gskill = self:GatherFirst(def, st, skill)
    if not g or #rows == 0 then return nil end
    local need, names = 0, {}
    for _, r in ipairs(rows) do
        if not r.can then
            if r.skill > need then need = r.skill end
            names[#names + 1] = r.name
        end
    end
    if need > 0 then
        local gmax = select(2, self:GetSkill(g))
        if gmax and need > gmax then
            local _, nxt = self:RankInfo(g, gskill, gmax)
            return { kind = "train", g = g, gskill = gskill, need = need, rank = nxt, names = names }
        end
        return { kind = "catchup", g = g, gskill = gskill, need = need, names = names, step = self:StepFor(g, gskill) }
    end
    return { kind = "gather", g = g, gskill = gskill, rows = rows }
end

-- Short text for the tracker
function PP:CombinedLine(plan)
    if plan.kind == "train" then
        return "TRAIN " .. plan.g.name:upper() .. ((plan.rank and plan.rank.name) and (" " .. plan.rank.name) or "") .. " FOR " .. table.concat(plan.names, ", ")
    elseif plan.kind == "catchup" then
        local z = plan.step and self:ZoneOptions(plan.g, plan.step)[1]
        return "RAISE " .. plan.g.name:upper() .. " TO " .. plan.need .. (z and (" - " .. z.name) or "")
    end
    local row = plan.rows[1]
    return "GATHER: " .. row.n .. " " .. row.name .. (row.zone and (" - " .. row.zone.name) or "")
end

-- For the gathering window: what your paired craft needs next (names and counts)
function PP:PartnerNeeds(gdef)
    for craftKey, gkey in pairs(self.PAIRS) do
        if gkey == gdef.key and self.byKey[craftKey] then
            local cdef = self.byKey[craftKey]
            local cs = self:GetSkill(cdef)
            local st = cs and self:StepFor(cdef, cs)
            if st then
                local rows = self:GatherFirst(cdef, st, cs)
                if #rows > 0 then return cdef, rows end
            end
        end
    end
end


-- ---------- Cooking + Fishing ----------
-- Is a spot for you? (empty = everyone; else your faction or your race)
function PP:SpotForMe(only)
    if not only then return true end
    local fac = self:Faction()
    local race = select(2, self.safe(UnitRace, "player"))
    for _, o in ipairs(only) do
        if o == fac or (race and o == race) then return true end
    end
    return false
end

-- Where to catch a fish: a spot your Fishing loses no fish at (with the lure), safe for your level,
-- then the quickest: travel time plus the casts it takes at that spot's catch rate.
-- Else one where some get away (up to 95 points short); else none: raise Fishing.
local CAST_SECONDS = 15
local CITY_MAP = { ["Stormwind City"] = 1453, ["Orgrimmar"] = 1454, ["Ironforge"] = 1455,
                   ["Thunder Bluff"] = 1456, ["Darnassus"] = 1457, ["Undercity"] = 1458 }

local function spotLevel(self, sp, map)
    if sp[4] then return sp[4] end
    local lv = self.ZONE_LEVEL and self.ZONE_LEVEL[map]
    return lv and lv[1] or 1
end

function PP:FishRow(id, n, fskill)
    local src = self.FISH_SOURCES[id]
    local D = self.FishData or {}
    local window = D.CATCH_WINDOW or 95
    local lvl = self:PlayerLevel() or 60
    local spots = {}
    for _, sp in ipairs(src.spots or {}) do
        if self:SpotForMe(sp[5]) then
            local map = sp.map or self.ZONE_MAP[sp[1]] or CITY_MAP[sp[1]]
            spots[#spots + 1] = { zone = sp[1], water = sp[2], need = sp[3], level = spotLevel(self, sp, map), x = sp[6], y = sp[7],
                map = map, near = sp.near, rate = sp.rate }
        end
    end
    local best, lowest
    for _, sp in ipairs(spots) do
        local map = sp.map
        if map and not (self.EnemyHome and self:EnemyHome(map)) then
            sp.away = self:TravelTime(map, sp.x or 50, sp.y or 50) or 1e9
            sp.full = fskill >= sp.need
            sp.ok = sp.full or fskill >= sp.need - window
            sp.safe = sp.level <= lvl + 1
            if sp.ok then
                -- rank: no misses first, then safe, then the least time (travel + casts at this catch rate)
                local casts = (n or 1) * 100 / math.max(1, sp.rate or 50)
                local score = (sp.full and 0 or 2e9) + (sp.safe and 0 or 1e9) + sp.away + casts * CAST_SECONDS
                if not best or score < best.score then sp.score = score; best = sp end
            end
            if not lowest or sp.need < lowest then lowest = sp.need end
        end
    end
    local row = { id = id, name = src.name, n = n, fish = true, night = src.night, can = best ~= nil }
    if best then
        row.zone = { map = best.map, name = best.zone, water = best.water, x = best.x, y = best.y, near = best.near, rate = best.rate }
        row.miss = not best.full
        row.careful = not best.safe and best.level
        row.skill = best.need
    else
        row.skill = math.max(1, (lowest or 300) - window)
    end
    return row
end

-- The best checked fishing spot in a zone for you (Fishing guide "Map" buttons).
-- hint: the guide's tip text; a spot whose water or stand note is named in it wins.
function PP:FishSpotIn(zoneName, hint)
    local best, bestScore
    local low = hint and hint:lower() or ""
    for _, src in pairs(self.FISH_SOURCES or {}) do
        for _, sp in ipairs(src.spots or {}) do
            if sp[1] == zoneName and self:SpotForMe(sp[5]) then
                local score = sp.rate or 0
                local w, nr = sp[2]:lower(), (sp.near or ""):lower()
                if low ~= "" and (low:find(w, 1, true) or (nr ~= "" and low:find(nr, 1, true))) then score = score + 1000 end
                for word in (sp[2] .. " " .. (sp.near or "")):gmatch("[%a']+") do
                    if #word >= 5 and low:find(word:lower(), 1, true) then score = score + 100 end
                end
                if not bestScore or score > bestScore then
                    bestScore = score
                    best = { zone = sp[1], water = sp[2], near = sp.near, x = sp[6], y = sp[7],
                             map = sp.map or self.ZONE_MAP[sp[1]] or CITY_MAP[sp[1]] }
                end
            end
        end
    end
    return best
end

-- Pin a fishing spot: the bank to stand on, and say what water to cast into
function PP:PinFishSpot(z, title)
    if not (z and z.map and z.x and self.Pin) then return false end
    local where = (z.near and z.near ~= "") and (z.water .. " - " .. z.near) or z.water
    self:Pin({ n = title or ("Fish: " .. z.water), p = where .. ", " .. z.zone, m = z.map, x = z.x, y = z.y })
    if self.OpenMapAt then self:OpenMapAt(z.map) end
    if self.Print then self:Print("Stand on the bank at the pin and cast into " .. z.water .. ".") end
    return true
end

function PP:ShowFishSpot(zoneName, hint)
    local z = self:FishSpotIn(zoneName, hint)
    if z then return self:PinFishSpot(z, "Fish here") end
    return self.ShowZoneOnMap and self:ShowZoneOnMap({ nodes = {} }, zoneName)
end

-- ---------- Enchanting + Tailoring ----------
-- Which green Tailoring craft gives this dust or essence: the best one your Tailoring can make now
function PP:DisenchantSource(id)
    for _, band in ipairs(self.DISENCHANT) do
        if band[3] == id or band[5] == id then return band end
    end
end

local function tailorSkillFor(name)
    local def = PP.byKey.tailoring
    for _, list in ipairs({ def and def.steps or {} }) do
        for _, st in ipairs(list) do if st.text == name then return st.from end end
    end
    for _, fk in ipairs(def and def.forks or {}) do
        for _, way in ipairs(fk.ways) do
            for _, st in ipairs(way.steps or {}) do if st.text == name then return st.from end end
        end
    end
end

function PP:DisenchantRow(id, n, tskill)
    local pick, pickBand, lowest
    for _, gr in ipairs(self.TAILOR_GREENS) do
        for _, band in ipairs(self.DISENCHANT) do
            if gr.ilvl >= band[1] and gr.ilvl <= band[2] and (band[3] == id or band[5] == id) then
                local need = tailorSkillFor(gr.name) or 300
                if not lowest or need < lowest.need then lowest = { gr = gr, band = band, need = need } end
                -- the highest one you can already make (more dust each)
                if tskill >= need and (not pick or gr.ilvl > pick.gr.ilvl) then pick = { gr = gr, band = band, need = need } end
            end
        end
    end
    local use = pick or lowest
    if not use then return nil end
    local per = (use.band[3] == id) and use.band[4] or use.band[6]
    local have = self:Count(use.gr.id)
    local pieces = math.max(1, math.ceil(n / per) - have)
    return { id = id, name = (self.ItemName and self:ItemName(id)) or self:DustName(id), n = n, can = pick ~= nil, skill = use.need,
             de = { id = use.gr.id, name = use.gr.name, pieces = pieces, have = have } }
end

local DUST = { [10940] = "Strange Dust", [11083] = "Soul Dust", [11137] = "Vision Dust", [11176] = "Dream Dust",
               [16204] = "Illusion Dust", [10938] = "Lesser Magic Essence", [10939] = "Greater Magic Essence",
               [10998] = "Lesser Astral Essence", [11082] = "Greater Astral Essence", [11134] = "Lesser Mystic Essence",
               [11135] = "Greater Mystic Essence", [11174] = "Lesser Nether Essence", [11175] = "Greater Nether Essence",
               [16202] = "Lesser Eternal Essence", [16203] = "Greater Eternal Essence" }
function PP:DustName(id) return DUST[id] or tostring(id) end

-- ---------- Herbalism + Mining together ----------
-- With both, the stretch both skills are in (PP.BOTH_GATHER) and its best place for you:
-- for your faction, not 2+ levels above you, closest first. Returns
-- { map, name, place, herbs, ore, to, what, nodes, x, y } or nil.
local VEIN = { Copper = "Copper Vein", Tin = "Tin Vein", Iron = "Iron Deposit", Mithril = "Mithril Deposit",
               Truesilver = "Truesilver Deposit", ["Small Thorium"] = "Small Thorium Vein", ["Rich Thorium"] = "Rich Thorium Vein",
               Silver = "Silver Vein", Gold = "Gold Vein" }

function PP:BothGatherZone()
    local mdef, hdef = self.byKey.mining, self.byKey.herbalism
    local ms, hs = mdef and self:GetSkill(mdef), hdef and self:GetSkill(hdef)
    if not (ms and hs and self.BOTH_GATHER) then return nil end
    local low = math.min(ms, hs)
    local band
    for _, b in ipairs(self.BOTH_GATHER) do
        if low < b.to then band = b break end
    end
    if not band then return nil end
    local lvl = self:PlayerLevel() or 60
    local best
    for i, a in ipairs(band.areas) do
        local map = self.ZONE_MAP[a[1]]
        if map and self:SpotForMe(a[4]) and not (self.EnemyHome and self:EnemyHome(map)) then
            local safe = a[3] <= lvl + 1
            local away = self:TravelTime(map, a[5] or 50, a[6] or 50) or 1e9
            -- the list is best-yield first: a better place may be a little farther
            local score = (safe and 0 or 1e9) + away + i * 30
            if not best or score < best.score then
                best = { score = score, map = map, name = a[1], place = a[2], x = a[5], y = a[6], level = a[3], safe = safe }
            end
        end
    end
    if not best then return nil end
    best.herbs, best.ore, best.to = band.herbs, band.ore, band.to
    best.nodes = {}
    for _, h in ipairs(band.herbs) do best.nodes[#best.nodes + 1] = { h } end
    for _, o in ipairs(band.ore) do best.nodes[#best.nodes + 1] = { VEIN[o] or (o .. " Vein") } end
    best.what = "pick " .. table.concat(band.herbs, ", ") .. "; mine " .. table.concat(band.ore, ", ") .. " (to " .. band.to .. ")"
    return best
end
