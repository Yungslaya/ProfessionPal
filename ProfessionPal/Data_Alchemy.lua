--[[ ProfessionPal - Alchemy (WoW: Forever)
  SOURCES (read 2026-11-04, checked again 2026-11-29: no changes needed):
    Icy Veins Forever Alchemy Leveling Guide -> 1-225 steps, trainers, ranks
      https://www.icy-veins.com/wow-forever/alchemy-leveling-guide
    Wowhead Forever Alchemy Leveling Guide 1-300 -> 225-300 steps (its "Tried & Tested in Forever" path, version 2)
      https://www.wowhead.com/forever/profession-leveling-guides/alchemy
  Zephras Isle map ID fixed to 2521 (Icy Veins printed 2991 on this page; Wowhead Forever uses 2521).
  Stormwind trainers moved to WoW Forever's (modern) Stormwind map coordinates.
  Trainer row: { name, place, mapID, x, y }
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]
local _, PP = ...

PP:AddProfession{
    key = "alchemy", name = "Alchemy", skillLine = 171, icon = "Interface\\Icons\\Trade_Alchemy",
    -- tracker buttons (one click = one cast, like an action bar)
    spells = { { name = "Alchemy" } },
    ranks = {
        { name = "Apprentice", cap = 75, skill = 0, level = 0 },
        { name = "Journeyman", cap = 150, skill = 50, level = 10 },
        { name = "Expert", cap = 225, skill = 125, level = 20 },
        { name = "Artisan", cap = 300, skill = 200, level = 35 },
    },
    trainers = PP.TrainerRanks({
        [1] = {
            A = {
                { "Tel'Athir", "Mage Quarter, Stormwind City", 1453, 55.4, 85.6 },
                { "Vosur Brakthel", "Tinker Town, Ironforge", 1455, 66.3, 55.7 },
                { "Milla Fairancora", "Craftsmen's Terrace, Darnassus", 1457, 55.4, 22.7 },
                { "Cyndra Kindwhisper", "Dolanaar, Teldrassil", 1438, 57.6, 60.6 },
                { "Alchemist Mallory", "Hills between Stormwind and Northshire, Elwynn Forest", 1429, 39.8, 48.6 },
                { "Ghak Healtouch", "Thelsamar, Loch Modan", 1432, 37.1, 49.4 },
                { "Iaadaria Bitterwind", "Valanaar, Zephras Isle", 2521, 66.2, 79.6 },
                { "Nyassa Swiftdraught", "Shen'dar Village, Zephras Isle", 2521, 43.8, 43.6 },
                { "Valiena Swiftgale", "Valanaar, Zephras Isle", 2521, 59.2, 76.2 },
            },
            H = {
                { "Whuut", "The Drag, Orgrimmar", 1454, 55.8, 32.9 },
                { "Doctor Martin Felben", "The Apothecarium, Undercity", 1458, 46.6, 74.1 },
                { "Kray", "Middle Rise, Thunder Bluff", 1456, 47, 34.6 },
                { "Carolai Anise", "Brill, Tirisfal Glades", 1420, 59.4, 52.2 },
                { "Miao'zan", "Sen'jin Village, Durotar", 1411, 55.4, 74 },
                { "Nyassa Swiftdraught", "Shen'dar Village, Zephras Isle", 2521, 43.8, 43.6 },
                { "Valiena Swiftgale", "Valanaar, Zephras Isle", 2521, 59.2, 76.2 },
            },
        },
        [2] = {
            A = {
                { "Lilyssia Nightbreeze", "Mage Quarter, Stormwind City", 1453, 55.6, 85.8 },
                { "Sylvanna Forestmoon", "Craftsmen's Terrace, Darnassus", 1457, 56.4, 24.2 },
                { "Tally Berryfizz", "Tinker Town, Ironforge", 1455, 67.2, 54.2 },
                { "Alchemist Narett", "Theramore Isle, Dustwallow Marsh", 1445, 64, 47.7 },
                { "Kylanna", "Silverwind Refuge, Ashenvale", 1440, 50.9, 67.1 },
                { "Jaxin Chong", "Booty Bay, Stranglethorn Vale", 1434, 28, 78 },
            },
            H = {
                { "Yelmak", "The Drag, Orgrimmar", 1454, 56.8, 33 },
                { "Doctor Marsh", "The Apothecarium, Undercity", 1458, 50.9, 74.6 },
                { "Bena Winterhoof", "Middle Rise, Thunder Bluff", 1456, 46.6, 33.2 },
                { "Serge Hinott", "Tarren Mill, Hillsbrad Foothills", 1424, 61.6, 19.2 },
                { "Jaxin Chong", "Booty Bay, Stranglethorn Vale", 1434, 28, 78 },
            },
        },
        [3] = {
            A = {
                { "Ainethil", "Craftsmen's Terrace, Darnassus", 1457, 54.9, 24 },
                { "Linzy Blackbolt", "Dalaran, Alterac Mountains", 1416, 18.6, 62.4 },
                { "Patricia Egan", "Dalaran, Alterac Mountains", 1416, 18.6, 62.4 },
            },
            H = {
                { "Doctor Herbert Halsey", "The Apothecarium, Undercity", 1458, 47.8, 73.3 },
            },
        },
        [4] = {
            A = {
                { "Kylanna Windwhisper", "Feathermoon Stronghold, Feralas", 1444, 32.6, 43.8 },
                { "Master Mycologist Shurome", "Emerald Sanctuary, Felwood", 1448, 51.4, 82 },
            },
            H = {
                { "Rogvar", "Stonard, Swamp of Sorrows", 1435, 48.5, 55.8 },
                { "Master Mycologist Shurome", "Emerald Sanctuary, Felwood", 1448, 51.4, 82 },
            },
        },
    }),
    steps = {
        { from = 1, to = 10, text = "Elixir of Minor Force", crafts = 9, total = true, mats = { { 765, 9, "Silverleaf" }, { 3371, 9, "Empty Vial" } } },
        { from = 10, to = 55, text = "Elixir of Minor Defense", crafts = 45, total = true, mats = { { 765, 45, "Silverleaf" }, { 2447, 45, "Peacebloom" }, { 3371, 45, "Empty Vial" } } },
        { from = 55, to = 65, text = "Minor Mana Potion", crafts = 10, total = true, mats = { { 785, 10, "Mageroyal" }, { 2447, 10, "Peacebloom" }, { 3371, 10, "Empty Vial" } } },
        { from = 65, to = 90, text = "Elixir of Minor Fortitude", crafts = 28, total = true, mats = { { 2449, 56, "Earthroot" }, { 2447, 28, "Peacebloom" }, { 3371, 28, "Empty Vial" } }, tip = "Turns yellow at 80, so a few extra crafts may be needed." },
        { from = 90, to = 120, text = "Elixir of Wisdom", crafts = 30, total = true, mats = { { 785, 30, "Mageroyal" }, { 2450, 60, "Briarthorn" }, { 3371, 30, "Empty Vial" } } },
        { from = 120, to = 130, text = "Lesser Mana Potion", crafts = 10, total = true, mats = { { 785, 10, "Mageroyal" }, { 3820, 10, "Stranglekelp" }, { 3371, 10, "Empty Vial" } } },
        { from = 130, to = 150, text = "Fire Oil", crafts = 20, total = true, makes = 6371, keepAll = true, mats = { { 6359, 40, "Firefin Snapper" }, { 3371, 20, "Empty Vial" } }, tip = "Keep what you make: a later step uses them." },
        { from = 150, to = 165, text = "Elixir of Fire Power", crafts = 15, total = true, mats = { { 6371, 30, "Fire Oil" }, { 3356, 15, "Kingsblood" }, { 3372, 15, "Leaded Vial" } } },
        { from = 165, to = 195, text = "Mana Potion", crafts = 36, total = true, mats = { { 3820, 36, "Stranglekelp" }, { 3356, 36, "Kingsblood" }, { 3372, 36, "Leaded Vial" } }, tip = "Turns yellow at 180, so a few extra crafts may be needed." },
        { from = 195, to = 225, text = "Nature Protection Potion", vendor = { n = "Alchemist Pestlezugg", p = "Tanaris", m = 1446, x = 50.9, y = 27.0 }, crafts = 36, total = true, mats = { { 3357, 36, "Liferoot" }, { 3820, 36, "Stranglekelp" }, { 3372, 36, "Leaded Vial" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed." },
        { from = 225, to = 235, text = "Nature Protection Potion", vendor = { n = "Alchemist Pestlezugg", p = "Tanaris", m = 1446, x = 50.9, y = 27.0 }, crafts = 26, total = true, mats = { { 3357, 26, "Liferoot" }, { 3820, 26, "Stranglekelp" }, { 3372, 26, "Leaded Vial" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed." },
        { from = 235, to = 250, text = "Elixir of Greater Intellect", crafts = 15, total = true, mats = { { 8839, 15, "Blindweed" }, { 3358, 15, "Khadgar's Whisker" }, { 8925, 15, "Crystal Vial" } } },
        { from = 250, to = 260, text = "Stonescale Oil", crafts = 47, total = true, makes = 13423, keepAll = true, mats = { { 13422, 47, "Stonescale Eel" }, { 3372, 47, "Leaded Vial" } }, tip = "Keep what you make: a later step uses them." },
        { from = 260, to = 265, text = "Elixir of Greater Intellect", crafts = 10, total = true, mats = { { 8839, 10, "Blindweed" }, { 3358, 10, "Khadgar's Whisker" }, { 8925, 10, "Crystal Vial" } }, tip = "Turns yellow at 250, so a few extra crafts may be needed." },
        { from = 265, to = 300, text = "Elixir of Greater Defense", vendor = { A = { n = "Soolie Berryfizz", p = "Ironforge", m = 1455, x = 66.6, y = 54.9 }, H = { n = "Kor'geld", p = "Orgrimmar", m = 1454, x = 56.1, y = 34.1 } }, crafts = 44, total = true, mats = { { 13423, 88, "Stonescale Oil" }, { 8838, 44, "Sungrass" }, { 8925, 44, "Crystal Vial" } }, tip = "Turns yellow at 280, so a few extra crafts may be needed." },
    },
}
