--[[ ProfessionPal - Leatherworking (WoW: Forever)
  SOURCES (read 2026-11-04, checked again 2026-11-29):
    Icy Veins Forever Leatherworking Leveling Guide -> 1-225, trainers, ranks
      https://www.icy-veins.com/wow-forever/leatherworking-leveling-guide
    Wowhead Forever Leatherworking Leveling Guide -> 225-300 ("Tried & Tested in Forever", version 5,
      updated 2026-11-23: its 225-230 step is now Rugged Armor Kit, 5 crafts, 25 Rugged Leather.
      Rugged Armor Kit = spell 19058, learn at 225, colors 225/225/235/245 (wowhead.com/forever/spell=19058, read 2026-11-30).)
      https://www.wowhead.com/forever/profession-leveling-guides/leatherworking
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]
local _, PP = ...

PP:AddProfession{
    key = "leatherworking", name = "Leatherworking", skillLine = 165, icon = "Interface\\Icons\\Trade_LeatherWorking",
    -- tracker buttons (one click = one cast, like an action bar)
    spells = { { name = "Leatherworking" } },
    ranks = {
        { name = "Apprentice", cap = 75, skill = 0, level = 0 },
        { name = "Journeyman", cap = 150, skill = 50, level = 10 },
        { name = "Expert", cap = 225, skill = 125, level = 20 },
        { name = "Artisan", cap = 300, skill = 200, level = 35 },
    },
    trainers = PP.TrainerRanks({
        [1] = {
            A = {
                { "Randal Worth", "Old Town, Stormwind City", 1453, 72, 62.6 },
                { "Gretta Finespindle", "The Great Forge, Ironforge", 1455, 39, 32.4 },
                { "Darianna", "Craftsmen's Terrace, Darnassus", 1457, 64.4, 21.2 },
                { "Adele Fielder", "Goldshire, Elwynn Forest", 1429, 46.4, 62.2 },
                { "Nadyia Maneweaver", "Dolanaar, Teldrassil", 1438, 41.8, 49.4 },
                { "Waldor", "Cave above Wailing Caverns, The Barrens", 1414, 51.8, 55.4 },
                { "Indari Sunseam", "Zephras Isle", 2521, 44.6, 44.4 },
            },
            H = {
                { "Kamari", "The Drag, Orgrimmar", 1454, 63, 45 },
                { "Thuwd", "The Drag, Orgrimmar", 1454, 63.2, 45.2 },
                { "Dan Golthas", "Rogues' Quarter, Undercity", 1458, 70.4, 58.4 },
                { "Mak", "Thunder Bluff", 1456, 42.2, 43.2 },
                { "Chaw Stronghide", "Bloodhoof Village, Mulgore", 1412, 45, 61.4 },
                { "Shelene Rhobart", "Brill, Tirisfal Glades", 1420, 65.4, 60 },
                { "Waldor", "Cave above Wailing Caverns, The Barrens", 1414, 51.8, 55.4 },
                { "Indari Sunseam", "Zephras Isle", 2521, 44.6, 44.4 },
            },
        },
        [2] = {
            A = {
                { "Simon Tanner", "Old Town, Stormwind City", 1453, 71.8, 62.6 },
                { "Fimble Finespindle", "The Great Forge, Ironforge", 1455, 39.4, 33 },
                { "Faldron", "Craftsmen's Terrace, Darnassus", 1457, 64.4, 21.4 },
                { "Aayndia Floralwind", "Astranaar, Ashenvale", 1440, 35.8, 52 },
                { "Emerii Tallgust", "Zephras Isle", 2521, 63.8, 80.4 },
            },
            H = {
                { "Karolek", "The Drag, Orgrimmar", 1454, 62.8, 44.4 },
                { "Arthur Moore", "Rogues' Quarter, Undercity", 1458, 70.6, 57.8 },
                { "Tarn", "Thunder Bluff", 1456, 42.4, 43 },
                { "Brawn", "Grom'gol Base Camp, Stranglethorn Vale", 1434, 31.6, 28.8 },
                { "Krulmoo Fullmoon", "Camp Taurajo, The Barrens", 1413, 44.8, 59.4 },
                { "Narv Hidecrafter", "Ghost Walker Post, Desolace", 1443, 55.2, 56.2 },
                { "Emerii Tallgust", "Zephras Isle", 2521, 63.8, 80.4 },
            },
        },
        [3] = {
            A = { { "Telonis", "Craftsmen's Terrace, Darnassus", 1457, 64.4, 21.4 } },
            H = { { "Una", "Thunder Bluff", 1456, 41.4, 42.6 } },
        },
        [4] = {
            A = { { "Drakk Stonehand", "Aerie Peak, The Hinterlands", 1425, 13.4, 43.4 } },
            H = { { "Hahrana Ironhide", "Camp Mojache, Feralas", 1444, 74.4, 43 } },
        },
    }),
    steps = {
        { from = 1, to = 30, text = "Light Leather", crafts = 35, total = true, makes = 2318, keepAll = true, mats = { { 2934, 105, "Ruined Leather Scraps" } }, tip = "Keep what you make: a later step uses them." },
        { from = 30, to = 40, text = "Cured Light Hide", crafts = 10, total = true, makes = 4231, keepAll = true, mats = { { 783, 10, "Light Hide" }, { 4289, 10, "Salt" } }, tip = "Keep what you make: a later step uses them." },
        { from = 40, to = 60, text = "Embossed Leather Gloves", crafts = 20, total = true, mats = { { 2318, 60, "Light Leather" }, { 2320, 40, "Coarse Thread" } } },
        { from = 60, to = 70, text = "Embossed Leather Gloves", crafts = 10, total = true, mats = { { 2318, 30, "Light Leather" }, { 2320, 20, "Coarse Thread" } } },
        { from = 70, to = 80, text = "Embossed Leather Pants", crafts = 10, total = true, mats = { { 4231, 10, "Cured Light Hide" }, { 2318, 60, "Light Leather" }, { 2320, 20, "Coarse Thread" } } },
        { from = 80, to = 95, text = "Cured Medium Hide", crafts = 20, total = true, makes = 4233, keepAll = true, mats = { { 4232, 20, "Medium Hide" }, { 4289, 20, "Salt" } }, tip = "Keep what you make: a later step uses them." },
        { from = 95, to = 105, text = "Fine Leather Belt", crafts = 22, total = true, makes = 4246, keepAll = true, mats = { { 2318, 132, "Light Leather" }, { 2320, 44, "Coarse Thread" } }, tip = "Keep what you make: a later step uses them." },
        { from = 105, to = 125, text = "Dark Leather Belt", crafts = 20, total = true, mats = { { 4246, 20, "Fine Leather Belt" }, { 4233, 20, "Cured Medium Hide" }, { 2321, 40, "Fine Thread" }, { 4340, 20, "Gray Dye" } } },
        { from = 125, to = 130, text = "Heavy Leather", crafts = 8, total = true, makes = 4234, keepAll = true, mats = { { 2319, 40, "Medium Leather" } }, tip = "Keep what you make: a later step uses them." },
        { from = 130, to = 143, text = "Cured Heavy Hide", crafts = 25, total = true, makes = 4236, keepAll = true, mats = { { 4235, 25, "Heavy Hide" }, { 4289, 75, "Salt" } }, tip = "Keep what you make: a later step uses them." },
        { from = 143, to = 150, text = "Hillman's Leather Gloves", crafts = 8, total = true, mats = { { 2319, 112, "Medium Leather" }, { 2321, 32, "Fine Thread" } }, tip = "Turns yellow at 145, so a few extra crafts may be needed." },
        { from = 150, to = 165, text = "Barbaric Shoulders", crafts = 15, total = true, mats = { { 4234, 120, "Heavy Leather" }, { 4236, 15, "Cured Heavy Hide" }, { 2321, 30, "Fine Thread" } } },
        { from = 165, to = 175, text = "Guardian Gloves", crafts = 10, total = true, mats = { { 4234, 40, "Heavy Leather" }, { 4236, 10, "Cured Heavy Hide" }, { 4291, 10, "Silken Thread" } } },
        { from = 175, to = 185, text = "Barbaric Harness", crafts = 10, total = true, mats = { { 4234, 140, "Heavy Leather" }, { 2321, 20, "Fine Thread" }, { 7071, 10, "Iron Buckle" } } },
        { from = 185, to = 205, text = "Nightscape Headband", crafts = 22, total = true, mats = { { 4304, 110, "Thick Leather" }, { 4291, 44, "Silken Thread" } }, tip = "Turns yellow at 200, so a few extra crafts may be needed." },
        { from = 205, to = 235, text = "Nightscape Pants", crafts = 36, total = true, mats = { { 4304, 504, "Thick Leather" }, { 4291, 144, "Silken Thread" } }, tip = "Turns yellow at 225, so a few extra crafts may be needed." },
        { from = 235, to = 265, text = "Wicked Leather Gauntlets", vendor = { A = { n = "Leonard Porter", p = "Western Plaguelands", m = 1422, x = 43.0, y = 84.3 }, H = { n = "Werg Thickblade", p = "Western Plaguelands", m = 1422, x = 26.7, y = 56.8 } }, crafts = 36, total = true, mats = { { 8170, 288, "Rugged Leather" }, { 2325, 36, "Black Dye" }, { 14341, 36, "Rune Thread" } }, tip = "Buy the pattern (Leonard Porter or Werg Thickblade). Turns yellow at 255, so a few extra crafts may be needed." },
        { from = 265, to = 300, text = "Runic Leather Headband", vendor = { n = "Jase Farlane", p = "Eastern Plaguelands", m = 1423, x = 70.8, y = 48.0 }, crafts = 49, total = true, mats = { { 8170, 686, "Rugged Leather" }, { 14047, 490, "Runecloth" }, { 14341, 49, "Rune Thread" } }, tip = "Turns yellow at 285, so a few extra crafts may be needed." },
    },
}
