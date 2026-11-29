--[[ ProfessionPal - Fishing helper data (WoW: Forever)
  SOURCE (read 2026-11-28, checked again 2026-11-29): Icy Veins Forever Fishing Guide + Fishing
  Leveling Guide, and Wowhead Forever (fishing guide, spell and item pages).
    https://www.icy-veins.com/wow-forever/fishing
    https://www.icy-veins.com/wow-forever/fishing-leveling-guide
    https://www.wowhead.com/forever/guide/professions/fishing/overview-leveling
  2026-11-29: Ravaged Fishing Pole needs level 20 (Wowhead Forever item 285094 tooltip).

  Zone numbers ("no fish get away at this skill"): the guides only give four of them
  (starter zones 25, capital cities 75, Stranglethorn Vale and Dustwallow Marsh 225,
  Tanaris and Feralas 300). Those are marked sure. Every other number is the old Classic
  number and is NOT confirmed for Forever, so the addon shows it as a Classic number.
  New Forever zones have no number at all yet.
]]
local _, PP = ...

local D = {}
PP.FishData = D

-- Fishing, all ranks. The second four are the ids Wowhead marks "New" for Forever.
D.spells = { 7620, 7731, 7732, 18248, 1240948, 1240959, 1240970, 1240983 }

-- Poles: [item] = { bonus, skill needed, level needed }
D.poles = {
    [6256]   = { bonus = 0,  name = "Fishing Pole" },
    [12225]  = { bonus = 3,  skill = 1,   name = "Blump Family Fishing Pole" },
    [6365]   = { bonus = 5,  skill = 10,  level = 5,  name = "Strong Fishing Pole" },
    [285094] = { bonus = 15, skill = 50,  level = 20, name = "Ravaged Fishing Pole" },
    [6367]   = { bonus = 20, skill = 100, level = 25, name = "Big Iron Fishing Pole" },
    [19022]  = { bonus = 25, skill = 100, name = "Nat Pagle's Extreme Angler FC-5000" },
    [19970]  = { bonus = 35, skill = 300, name = "Arcanite Fishing Pole" },
}

-- Lures, best first. skill = fishing skill needed to use it.
D.lures = {
    { id = 6533,   bonus = 100, skill = 100, name = "Aquadynamic Fish Attractor" },
    { id = 6532,   bonus = 75,  skill = 100, name = "Bright Baubles" },
    { id = 7307,   bonus = 75,  skill = 100, name = "Flesh Eating Worm" },
    { id = 291005, bonus = 60,  skill = 50,  name = "Camper's Lure" },
    { id = 6530,   bonus = 50,  skill = 50,  name = "Nightcrawlers" },
    { id = 6811,   bonus = 50,  skill = 50,  name = "Aquadynamic Fish Lens" },
    { id = 6529,   bonus = 25,  skill = 1,   name = "Shiny Bauble" },
}

-- Other fishing gear the "Pole on" button puts on. slot = the game's gear slot number.
D.gear = {
    { id = 19972, slot = 1, bonus = 5, name = "Lucky Fishing Hat" },
    { id = 19969, slot = 8, bonus = 5, name = "Nat Pagle's Extreme Anglin' Boots" },
}

-- No-miss skill per zone. sure = the Forever guides say so; the rest are Classic numbers.
local ZONES = {
    { 25, true, "Dun Morogh", "Durotar", "Elwynn Forest", "Mulgore", "Teldrassil", "Tirisfal Glades" },
    { 75, true, "Stormwind City", "Ironforge", "Darnassus", "Orgrimmar", "Thunder Bluff", "Undercity" },
    { 75, false, "The Barrens", "Darkshore", "Loch Modan", "Silverpine Forest", "Westfall" },
    { 150, false, "Ashenvale", "Duskwood", "Hillsbrad Foothills", "Redridge Mountains", "Stonetalon Mountains", "Wetlands" },
    { 225, true, "Dustwallow Marsh", "Stranglethorn Vale" },
    { 225, false, "Alterac Mountains", "Arathi Highlands", "Desolace", "Swamp of Sorrows", "Thousand Needles" },
    { 300, true, "Tanaris", "Feralas" },
    { 300, false, "Azshara", "Felwood", "The Hinterlands", "Moonglade", "Un'Goro Crater", "Western Plaguelands" },
    { 425, false, "Deadwind Pass", "Eastern Plaguelands", "Silithus", "Winterspring" },
}
-- Classic rule (not confirmed for Forever): you can start catching about 95 points below the no-miss number.
D.CATCH_WINDOW = 95

local CITY_MAPS = { ["Stormwind City"] = 1453, ["Orgrimmar"] = 1454, ["Ironforge"] = 1455,
                    ["Thunder Bluff"] = 1456, ["Darnassus"] = 1457, ["Undercity"] = 1458 }

D.zones = {}      -- [English zone name] = { need, sure }
D.mapZone = {}    -- [map id] = English zone name
for _, row in ipairs(ZONES) do
    for i = 3, #row do
        local name = row[i]
        D.zones[name] = { need = row[1], sure = row[2] }
        local map = CITY_MAPS[name] or (PP.ZONE_MAP and PP.ZONE_MAP[name])
        if map then D.mapZone[map] = name end
    end
end
-- zones the guide knows that have no fishing number yet (new in Forever)
for name, map in pairs(PP.ZONE_MAP or {}) do
    if not D.mapZone[map] then D.mapZone[map] = name end
end

-- How to get each rank, in plain words (the trainer rows are in Data_Fishing.lua).
D.rankHow = {
    Journeyman = "Train Journeyman at a fishing trainer",
    Expert = "Buy the Expert book in Booty Bay",
    Artisan = "Do Nat Pagle's quest in Dustwallow Marsh",
}
