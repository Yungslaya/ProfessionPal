--[[ ProfessionPal - Enchanting (WoW: Forever)
  SOURCES (read 2026-11-04, checked again 2026-11-29: no changes needed):
    Icy Veins Forever Enchanting Leveling Guide -> 1-225, trainers, ranks
      https://www.icy-veins.com/wow-forever/enchanting-leveling-guide
    Wowhead Forever Enchanting Leveling Guide -> 225-300 (its "Tried & Tested in Forever" path, version 2)
      https://www.wowhead.com/forever/profession-leveling-guides/enchanting
  NOTE: Artisan trainer Annora is inside Uldaman (dungeon).
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]
local _, PP = ...

PP:AddProfession{
    key = "enchanting", name = "Enchanting", skillLine = 333, icon = "Interface\\Icons\\Trade_Engraving",
    -- tracker buttons (one click = one cast, like an action bar)
    spells = { { name = "Enchanting" }, { name = "Disenchant", id = 13262 } },
    ranks = {
        { name = "Apprentice", cap = 75, skill = 0, level = 0 },
        { name = "Journeyman", cap = 150, skill = 50, level = 10 },
        { name = "Expert", cap = 225, skill = 125, level = 20 },
        { name = "Artisan", cap = 300, skill = 200, level = 35 },
    },
    trainers = PP.TrainerRanks({
        [1] = {
            A = {
                { "Betty Quin", "Mage Quarter, Stormwind City", 1453, 53, 73.8 },
                { "Thonys Pillarstone", "The Great Forge, Ironforge", 1455, 60.6, 44.2 },
                { "Lalina Summermoon", "Craftsmen's Terrace, Darnassus", 1457, 59.6, 12.6 },
                { "Alanna Raveneye", "Oracle Glade, Teldrassil", 1438, 36.8, 34.2 },
                { "Nasalanna Windsinger", "Shen'dar Village, Zephras Isle", 2521, 43.2, 43.2 },
                { "Eaysaa Brightgust", "Valanaar, Zephras Isle", 2521, 59.2, 76.2 },
            },
            H = {
                { "Jhag", "The Drag, Orgrimmar", 1454, 53.6, 38.2 },
                { "Malcomb Wynn", "The Apothecarium, Undercity", 1458, 62.6, 60.4 },
                { "Mot Dawnstrider", "Thunder Bluff", 1456, 45, 38.4 },
                { "Vance Undergloom", "Brill, Tirisfal Glades", 1420, 61.6, 51.6 },
                { "Pa'zula", "Sen'jin Village, Durotar", 1411, 56.4, 73.6 },
                { "Nasalanna Windsinger", "Shen'dar Village, Zephras Isle", 2521, 43.2, 43.2 },
                { "Eaysaa Brightgust", "Valanaar, Zephras Isle", 2521, 59.2, 76.2 },
            },
        },
        [2] = {
            A = {
                { "Lucan Cordell", "Mage Quarter, Stormwind City", 1453, 53, 74.3 },
                { "Gimble Thistlefuzz", "The Great Forge, Ironforge", 1455, 60, 45.4 },
                { "Taladan", "Craftsmen's Terrace, Darnassus", 1457, 58.6, 13.6 },
                { "Xylinnia Starshine", "Feathermoon Stronghold, Feralas", 1444, 31.6, 44.2 },
            },
            H = {
                { "Godan", "The Drag, Orgrimmar", 1454, 53.8, 38.4 },
                { "Lavinia Crowe", "The Apothecarium, Undercity", 1458, 62.6, 61.4 },
                { "Teg Dawnstrider", "Thunder Bluff", 1456, 45, 38 },
            },
        },
        [3] = {
            A = {
                { "Kitta Firewind", "Tower of Azora, Elwynn Forest", 1429, 64.8, 70.6 },
                { "Vanessa Sellers", "Dalaran, Alterac Mountains", 1416, 16.6, 62.6 },
            },
            H = { { "Hgarth", "Sun Rock Retreat, Stonetalon Mountains", 1442, 49.2, 57.2 } },
        },
        [4] = {
            A = { { "Annora", "Inside Uldaman", 1418, 66, 43 } },
            H = { { "Annora", "Inside Uldaman", 1418, 66, 43 } },
        },
    }),
    steps = {
        { from = 1, to = 2, text = "Runed Copper Rod", crafts = 1, total = true, mats = { { 6217, 1, "Copper Rod" }, { 247786, 1, "Mote of Magic" } } },
        { from = 2, to = 20, text = "Enchant Bracer - Inferior Stamina", crafts = 18, total = true, mats = { { 247786, 18, "Mote of Magic" } } },
        { from = 20, to = 70, text = "Enchant Chest - Inferior Stamina", crafts = 50, total = true, mats = { { 10940, 50, "Strange Dust" } } },
        { from = 70, to = 85, text = "Enchant Chest - Inferior Stamina", crafts = 21, total = true, mats = { { 10940, 21, "Strange Dust" } }, tip = "Turns yellow at 70, so a few extra crafts may be needed." },
        { from = 85, to = 100, text = "Enchant Bracer - Minor Stamina", crafts = 15, total = true, mats = { { 10940, 30, "Strange Dust" } } },
        { from = 100, to = 109, text = "Enchant Cloak - Minor Protection", crafts = 9, total = true, mats = { { 10940, 18, "Strange Dust" } } },
        { from = 109, to = 110, text = "Runed Silver Rod", crafts = 1, total = true, mats = { { 6338, 1, "Silver Rod" }, { 10940, 3, "Strange Dust" }, { 10938, 4, "Lesser Magic Essence" }, { 1210, 1, "Shadowgem" } } },
        { from = 110, to = 130, text = "Enchant Cloak - Minor Protection", crafts = 29, total = true, mats = { { 10940, 58, "Strange Dust" } }, tip = "Turns yellow at 110, so a few extra crafts may be needed." },
        { from = 130, to = 150, text = "Enchant Boots - Minor Stamina", crafts = 20, total = true, mats = { { 10940, 80, "Strange Dust" } } },
        { from = 150, to = 151, text = "Runed Golden Rod", crafts = 1, total = true, mats = { { 11128, 1, "Golden Rod" }, { 5500, 1, "Iridescent Pearl" }, { 11082, 1, "Greater Astral Essence" }, { 11083, 1, "Soul Dust" } } },
        { from = 151, to = 165, text = "Minor Mana Oil", vendor = { A = { n = "Jessara Cordell", p = "Stormwind City", m = 1453, x = 52.9, y = 74.3 }, H = { n = "Kithas", p = "Orgrimmar", m = 1454, x = 53.8, y = 38.0 } }, crafts = 16, total = true, mats = { { 11083, 16, "Soul Dust" }, { 17034, 32, "Maple Seed" }, { 3372, 16, "Leaded Vial" } }, tip = "Turns yellow at 160, so a few extra crafts may be needed." },
        { from = 165, to = 200, text = "Enchant Boots - Lesser Agility", crafts = 44, total = true, mats = { { 11083, 44, "Soul Dust" } }, tip = "Turns yellow at 180, so a few extra crafts may be needed." },
        { from = 200, to = 201, text = "Runed Truesilver Rod", crafts = 1, total = true, mats = { { 11144, 1, "Truesilver Rod" }, { 7971, 1, "Black Pearl" }, { 11135, 1, "Greater Mystic Essence" }, { 11137, 1, "Vision Dust" } } },
        { from = 201, to = 220, text = "Lesser Wizard Oil", vendor = { A = { n = "Jessara Cordell", p = "Stormwind City", m = 1453, x = 52.9, y = 74.3 }, H = { n = "Kithas", p = "Orgrimmar", m = 1454, x = 53.8, y = 38.0 } }, crafts = 25, total = true, mats = { { 11137, 25, "Vision Dust" }, { 17035, 50, "Stranglethorn Seed" }, { 3372, 25, "Leaded Vial" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed." },
        { from = 220, to = 225, text = "Enchant Cloak - Greater Defense", crafts = 5, total = true, mats = { { 11137, 5, "Vision Dust" } } },
        { from = 225, to = 250, text = "Enchant Gloves - Agility", crafts = 34, total = true, mats = { { 11137, 34, "Vision Dust" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed." },
        { from = 250, to = 270, text = "Lesser Mana Oil", vendor = { n = "Kania", p = "Silithus", m = 1451, x = 52.0, y = 39.7 }, crafts = 26, total = true, mats = { { 11176, 26, "Dream Dust" }, { 8831, 26, "Purple Lotus" }, { 8925, 26, "Crystal Vial" } }, tip = "Buy Formula: Lesser Mana Oil (Lokhtos Darkbargainer). Turns yellow at 260, so a few extra crafts may be needed." },
        { from = 270, to = 275, text = "Enchant Shield - Greater Stamina", vendor = { A = { n = "Mythrin'dir", p = "Darnassus", m = 1457, x = 60.8, y = 17.7 }, H = { n = "Daniel Bartlett", p = "Undercity", m = 1458, x = 64.3, y = 37.9 } }, crafts = 5, total = true, mats = { { 11176, 30, "Dream Dust" } } },
        { from = 275, to = 295, text = "Wizard Oil", vendor = { n = "Kania", p = "Silithus", m = 1451, x = 52.0, y = 39.7 }, crafts = 26, total = true, mats = { { 16204, 78, "Illusion Dust" }, { 4625, 52, "Firebloom" }, { 8925, 26, "Crystal Vial" } }, tip = "Turns yellow at 285, so a few extra crafts may be needed." },
        { from = 295, to = 299, text = "Enchant Shield - Greater Stamina", vendor = { A = { n = "Mythrin'dir", p = "Darnassus", m = 1457, x = 60.8, y = 17.7 }, H = { n = "Daniel Bartlett", p = "Undercity", m = 1458, x = 64.3, y = 37.9 } }, crafts = 8, total = true, mats = { { 11176, 48, "Dream Dust" } }, tip = "Turns yellow at 285, so a few extra crafts may be needed." },
        { from = 299, to = 300, text = "Runed Arcanite Rod", vendor = { n = "Lorelae Wintersong", p = "Moonglade", m = 1450, x = 48.2, y = 40.2 }, crafts = 1, total = true, mats = { { 16206, 1, "Arcanite Rod" }, { 13926, 1, "Golden Pearl" }, { 16204, 10, "Illusion Dust" }, { 16203, 4, "Greater Eternal Essence" }, { 14343, 4, "Small Brilliant Shard" }, { 14344, 2, "Large Brilliant Shard" } } },
    },
    -- other ways through part of the route: the player can switch in the window
    forks = {
        { id = "disenchant", from = 2, to = 20, ways = {
            { name = "Enchant Bracer - Inferior Stamina", why = "The usual pick.", steps = { { from = 2, to = 20, text = "Enchant Bracer - Inferior Stamina", crafts = 18, total = true, mats = { { 247786, 18, "Mote of Magic" } } } } },
            { name = "Disenchant", why = "Free points if you have green items to break.", steps = { { from = 2, to = 20, text = "Disenchant", crafts = 0, mats = {}, tip = "Disenchant green items you find or buy cheaply: almost every one gives a point, and the dust and essences go into the next steps." } } } } },
        { id = "alt_130", from = 130, to = 150, ways = {
            { name = "Enchant Boots - Minor Stamina", why = "The usual pick.", steps = { { from = 130, to = 150, text = "Enchant Boots - Minor Stamina", crafts = 20, total = true, mats = { { 10940, 80, "Strange Dust" } } } } },
            { name = "Enchant Bracer - Lesser Stamina", why = "Same points: pick it if its materials cost less on your realm.", steps = { { from = 130, to = 150, text = "Enchant Bracer - Lesser Stamina", crafts = 20, total = true, mats = { { 11083, 20, "Soul Dust" } } } } } } },
        { id = "alt_165", from = 165, to = 200, ways = {
            { name = "Enchant Boots - Lesser Agility", why = "The usual pick.", steps = { { from = 165, to = 200, text = "Enchant Boots - Lesser Agility", crafts = 44, total = true, mats = { { 11083, 44, "Soul Dust" } }, tip = "Turns yellow at 180, so a few extra crafts may be needed." } } },
            { name = "Enchant Bracer - Strength", why = "Same points: pick it if its materials cost less on your realm.", steps = { { from = 165, to = 200, text = "Enchant Bracer - Strength", crafts = 15, total = true, mats = { { 11137, 15, "Vision Dust" } } } } } } },
    },
}
