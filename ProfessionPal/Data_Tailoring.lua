--[[ ProfessionPal - Tailoring (WoW: Forever)
  SOURCES (read 2026-11-04, checked again 2026-11-29):
    Icy Veins Forever Tailoring Leveling Guide -> 1-225, trainers, ranks
      https://www.icy-veins.com/wow-forever/tailoring-leveling-guide
    Wowhead Forever Tailoring Leveling Guide -> 225-300 (its "Tried & Tested in Forever" path, version 2)
      https://www.wowhead.com/forever/profession-leveling-guides/tailoring
  NOTE: Runecloth Cuffs pattern comes from Pexmit (rare demon, Mount Hyjal).
  Venomspew patterns (Mishta, Silithus) need Cenarion Circle rep: Gloves Friendly, Cord and Footpads Honored
  (Wowhead Forever tailoring planner, read 2026-11-29).
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]
local _, PP = ...

PP:AddProfession{
    key = "tailoring", name = "Tailoring", skillLine = 197, icon = "Interface\\Icons\\Trade_Tailoring",
    -- tracker buttons (one click = one cast, like an action bar)
    spells = { { name = "Tailoring" } },
    ranks = {
        { name = "Apprentice", cap = 75, skill = 0, level = 0 },
        { name = "Journeyman", cap = 150, skill = 50, level = 10 },
        { name = "Expert", cap = 225, skill = 125, level = 20 },
        { name = "Artisan", cap = 300, skill = 200, level = 35 },
    },
    trainers = PP.TrainerRanks({
        [1] = {
            A = {
                { "Lawrence Schneider", "Mage Quarter, Stormwind City", 1453, 53.4, 81.6 },
                { "Uthrar Threx", "The Great Forge, Ironforge", 1455, 43.6, 28.2 },
                { "Trianna", "Craftsmen's Terrace, Darnassus", 1457, 63.6, 21.6 },
                { "Eldrin", "Eastvale Logging Camp, Elwynn Forest", 1429, 79.2, 69 },
                { "Grondal Moonbreeze", "Auberdine, Darkshore", 1439, 38.2, 40.6 },
            },
            H = {
                { "Snang", "The Drag, Orgrimmar", 1454, 63, 49.6 },
                { "Victor Ward", "Magic Quarter, Undercity", 1458, 70.2, 29.6 },
                { "Vhan", "Central Bluff, Thunder Bluff", 1456, 44, 44.6 },
                { "Bowen Brisboise", "Cold Hearth Manor, Tirisfal Glades", 1420, 52.6, 55.6 },
                { "Kil'hala", "The Crossroads, The Barrens", 1413, 52.2, 31.6 },
            },
        },
        [2] = {
            A = {
                { "Sellandus", "Mage Quarter, Stormwind City", 1453, 52.2, 83.5 },
                { "Jormund Stonebrow", "The Great Forge, Ironforge", 1455, 43.6, 28.2 },
                { "Me'lynn", "Craftsmen's Terrace, Darnassus", 1457, 62.6, 22.6 },
                { "Grarnik Goodstitch", "Booty Bay, Stranglethorn Vale", 1434, 28.6, 76.8 },
                { "Taleen Shimmerthread", "Shen'dar Village, Zephras Isle", 2521, 44.8, 44.2 },
                { "Othesia Evengale", "Valanaar, Zephras Isle", 2521, 64.4, 81 },
            },
            H = {
                { "Magar", "The Drag, Orgrimmar", 1454, 63.4, 50 },
                { "Rhiannon Davis", "Magic Quarter, Undercity", 1458, 70.6, 29.6 },
                { "Tepa", "Central Bluff, Thunder Bluff", 1456, 44.2, 45 },
                { "Mahani", "Camp Taurajo, The Barrens", 1413, 44.8, 59.4 },
                { "Grarnik Goodstitch", "Booty Bay, Stranglethorn Vale", 1434, 28.6, 76.8 },
                { "Taleen Shimmerthread", "Shen'dar Village, Zephras Isle", 2521, 44.8, 44.2 },
                { "Othesia Evengale", "Valanaar, Zephras Isle", 2521, 64.4, 81 },
            },
        },
        [3] = {
            A = {
                { "Georgio Bolero", "Mage Quarter, Stormwind City", 1453, 53.1, 81.4 },
                { "Charles Worth", "Dalaran, Alterac Mountains", 1416, 17.8, 60.6 },
            },
            H = { { "Josef Gregorian", "Magic Quarter, Undercity", 1458, 70.6, 30.6 } },
        },
        [4] = {
            A = { { "Timothy Worthington", "Theramore Isle, Dustwallow Marsh", 1445, 66.2, 51.6 } },
            H = { { "Daryl Stack", "Tarren Mill, Hillsbrad Foothills", 1424, 63.6, 20.8 } },
        },
    }),
    steps = {
        { from = 1, to = 30, text = "Bolt of Linen Cloth", crafts = 30, total = true, makes = 2996, keepAll = true, mats = { { 2589, 60, "Linen Cloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 30, to = 55, text = "Linen Belt", crafts = 28, total = true, mats = { { 2996, 28, "Bolt of Linen Cloth" }, { 2320, 28, "Coarse Thread" } }, tip = "Turns yellow at 50, so a few extra crafts may be needed." },
        { from = 55, to = 80, text = "Bolt of Woolen Cloth", crafts = 37, total = true, makes = 2997, keepAll = true, mats = { { 2592, 111, "Wool Cloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 80, to = 95, text = "Woolen Cape", crafts = 22, total = true, mats = { { 2997, 22, "Bolt of Woolen Cloth" }, { 2321, 22, "Fine Thread" } }, tip = "Turns yellow at 80, so a few extra crafts may be needed." },
        { from = 95, to = 100, text = "Double-stitched Woolen Shoulders", crafts = 5, total = true, mats = { { 2997, 15, "Bolt of Woolen Cloth" }, { 2321, 10, "Fine Thread" } } },
        { from = 100, to = 120, text = "Bolt of Silk Cloth", crafts = 55, total = true, makes = 4305, keepAll = true, mats = { { 4306, 220, "Silk Cloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 120, to = 125, text = "Azure Silk Hood", crafts = 5, total = true, mats = { { 4305, 10, "Bolt of Silk Cloth" }, { 6260, 10, "Blue Dye" }, { 2321, 5, "Fine Thread" } } },
        { from = 125, to = 140, text = "Small Silk Pack", crafts = 15, total = true, mats = { { 4305, 45, "Bolt of Silk Cloth" }, { 4234, 30, "Heavy Leather" }, { 2321, 45, "Fine Thread" } } },
        { from = 140, to = 150, text = "Bolt of Mageweave", crafts = 23, total = true, makes = 4339, keepAll = true, mats = { { 4338, 115, "Mageweave Cloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 150, to = 170, text = "Crimson Silk Vest", crafts = 20, total = true, mats = { { 4305, 80, "Bolt of Silk Cloth" }, { 2604, 40, "Red Dye" }, { 2321, 40, "Fine Thread" } }, prep = { { makes = 4305, crafts = 80, text = "Bolt of Silk Cloth", mats = { { 4306, 320, "Silk Cloth" } } } } },
        { from = 170, to = 185, text = "Crimson Silk Pantaloons", crafts = 17, total = true, mats = { { 4305, 68, "Bolt of Silk Cloth" }, { 2604, 34, "Red Dye" }, { 4291, 34, "Silken Thread" } }, tip = "Turns yellow at 180, so a few extra crafts may be needed.", prep = { { makes = 4305, crafts = 68, text = "Bolt of Silk Cloth", mats = { { 4306, 272, "Silk Cloth" } } } } },
        { from = 185, to = 200, text = "Black Mageweave Leggings", crafts = 22, total = true, mats = { { 4339, 44, "Bolt of Mageweave" }, { 4291, 66, "Silken Thread" } }, tip = "Turns yellow at 185, so a few extra crafts may be needed.", prep = { { makes = 4339, crafts = 21, text = "Bolt of Mageweave", mats = { { 4338, 105, "Mageweave Cloth" } } } } },
        { from = 200, to = 205, text = "Black Mageweave Shoulders", crafts = 5, total = true, mats = { { 4339, 15, "Bolt of Mageweave" }, { 8343, 10, "Heavy Silken Thread" } }, prep = { { makes = 4339, crafts = 15, text = "Bolt of Mageweave", mats = { { 4338, 75, "Mageweave Cloth" } } } } },
        { from = 205, to = 215, text = "Bolt of Runecloth", crafts = 23, total = true, makes = 14048, keepAll = true, mats = { { 14047, 115, "Runecloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 215, to = 225, text = "Red Mageweave Bag", crafts = 17, total = true, mats = { { 4339, 68, "Bolt of Mageweave" }, { 2604, 34, "Red Dye" }, { 8343, 34, "Heavy Silken Thread" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed.", prep = { { makes = 4339, crafts = 68, text = "Bolt of Mageweave", mats = { { 4338, 340, "Mageweave Cloth" } } } } },
        { from = 225, to = 240, text = "Runecloth Belt", crafts = 24, total = true, mats = { { 14048, 72, "Bolt of Runecloth" }, { 14341, 24, "Rune Thread" } }, tip = "Turns yellow at 225, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 49, text = "Bolt of Runecloth", mats = { { 14047, 245, "Runecloth" } } } } },
        { from = 240, to = 250, text = "Runecloth Gloves", vendor = { n = "Qia", p = "Winterspring", m = 1452, x = 61.2, y = 37.1 }, crafts = 11, total = true, mats = { { 14048, 44, "Bolt of Runecloth" }, { 8170, 44, "Rugged Leather" }, { 14341, 11, "Rune Thread" } }, tip = "Turns yellow at 245, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 44, text = "Bolt of Runecloth", mats = { { 14047, 220, "Runecloth" } } } } },
        { from = 250, to = 280, text = "Runecloth Cuffs", crafts = 39, total = true, mats = { { 14048, 195, "Bolt of Runecloth" }, { 14227, 39, "Ironweb Spider Silk" }, { 14341, 39, "Rune Thread" } }, tip = "Buy Pattern: Runecloth Cuffs (Pexmit, rare spawn). Turns yellow at 265, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 195, text = "Bolt of Runecloth", mats = { { 14047, 975, "Runecloth" } } } } },
        { from = 280, to = 300, text = "Runecloth Shoulders", crafts = 58, total = true, mats = { { 14048, 406, "Bolt of Runecloth" }, { 14227, 116, "Ironweb Spider Silk" }, { 8170, 232, "Rugged Leather" }, { 14341, 58, "Rune Thread" } }, tip = "Turns yellow at 275, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 406, text = "Bolt of Runecloth", mats = { { 14047, 2030, "Runecloth" } } } } },
    },
    -- other ways through part of the route: the player can switch in the window
    forks = {
        { id = "the_last_pattern", from = 280, to = 300, ways = {
            { name = "Runecloth Shoulders", why = "Needs Pattern: Runecloth Shoulders (a world drop: check the Auction House).", plans = { 14504 }, steps = {
                { from = 280, to = 300, text = "Runecloth Shoulders", crafts = 58, total = true, mats = { { 14048, 406, "Bolt of Runecloth" }, { 14227, 116, "Ironweb Spider Silk" }, { 8170, 232, "Rugged Leather" }, { 14341, 58, "Rune Thread" } }, tip = "Turns yellow at 275, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 406, text = "Bolt of Runecloth", mats = { { 14047, 2030, "Runecloth" } } } } } } },
            { name = "Wizardweave Turban", why = "Needs Pattern: Wizardweave Turban (a world drop: check the Auction House).", plans = { 14505 }, steps = {
                { from = 280, to = 300, text = "Wizardweave Turban", crafts = 58, total = true, mats = { { 14048, 348, "Bolt of Runecloth" }, { 11176, 232, "Dream Dust" }, { 7910, 58, "Star Ruby" }, { 14341, 58, "Rune Thread" } }, tip = "Turns yellow at 275, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 348, text = "Bolt of Runecloth", mats = { { 14047, 1740, "Runecloth" } } } } } } },
            { name = "Timbermaw and Cenarion patterns", why = "Needs Timbermaw and Cenarion Circle reputation for the patterns.", plans = {  }, steps = {
                { from = 280, to = 285, text = "Wisdom of the Timbermaw", crafts = 8, total = true, tip = "Buy the pattern (Meilosh, Timbermaw rep).", mats = { { 14048, 64, "Bolt of Runecloth" }, { 7076, 24, "Essence of Earth" }, { 12803, 24, "Living Essence" }, { 14227, 16, "Ironweb Spider Silk" } } },
                { from = 285, to = 292, text = "Venomspew Gloves", crafts = 7, total = true, tip = "Buy the pattern (Mishta, Silithus). Needs Cenarion Circle Friendly.", mats = { { 14048, 28, "Bolt of Runecloth" }, { 14343, 7, "Small Brilliant Shard" }, { 7082, 21, "Essence of Air" }, { 14341, 42, "Rune Thread" } } },
                { from = 292, to = 299, text = "Venomspew Cord", crafts = 9, total = true, tip = "Buy the pattern (Mishta, Silithus). Needs Cenarion Circle Honored.", mats = { { 14048, 54, "Bolt of Runecloth" }, { 14343, 9, "Small Brilliant Shard" }, { 7082, 27, "Essence of Air" }, { 14341, 54, "Rune Thread" } } },
                { from = 299, to = 300, text = "Venomspew Footpads", crafts = 4, total = true, tip = "Buy the pattern (Mishta, Silithus). Needs Cenarion Circle Honored.", mats = { { 14048, 20, "Bolt of Runecloth" }, { 14343, 4, "Small Brilliant Shard" }, { 7082, 12, "Essence of Air" }, { 14341, 24, "Rune Thread" } } } } },
            { name = "Runecloth Cuffs", why = "No special plans needed.", plans = {  }, steps = {
                { from = 280, to = 290, text = "Runecloth Cuffs", crafts = 31, total = true, mats = { { 14048, 155, "Bolt of Runecloth" }, { 14227, 31, "Ironweb Spider Silk" }, { 14341, 31, "Rune Thread" } }, tip = "Buy Pattern: Runecloth Cuffs (Pexmit, rare spawn). Turns yellow at 265, so a few extra crafts may be needed.", prep = { { makes = 14048, crafts = 155, text = "Bolt of Runecloth", mats = { { 14047, 775, "Runecloth" } } } } } } }
        } },
    },
}
