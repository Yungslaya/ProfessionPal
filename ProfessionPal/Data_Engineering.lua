--[[ ProfessionPal - Engineering (WoW: Forever)
  SOURCES (read 2026-11-04, checked again 2026-11-29: both guides unchanged):
    Icy Veins Forever Engineering Leveling Guide -> 1-225, trainers, ranks
      https://www.icy-veins.com/wow-forever/engineering-leveling-guide
    Wowhead Forever Engineering Leveling Guide -> 225-300 (Wowhead now calls it "Tried & Tested in Forever")
      https://www.wowhead.com/forever/profession-leveling-guides/engineering
    Blacksmith Hammer as a tool: both guides say to buy one and keep it in your bags.
  Mount Hyjal 2482 and Zephras Isle 2521: Wowhead Forever object pages use these uiMap IDs (read 2026-11-30).
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]
local _, PP = ...

PP:AddProfession{
    key = "engineering", name = "Engineering", skillLine = 202, icon = "Interface\\Icons\\Trade_Engineering",
    -- tracker buttons (one click = one cast, like an action bar)
    spells = { { name = "Engineering" } },
    tool = { 5956, "Blacksmith Hammer" },
    ranks = {
        { name = "Apprentice", cap = 75, skill = 0, level = 0 },
        { name = "Journeyman", cap = 150, skill = 50, level = 10 },
        { name = "Expert", cap = 225, skill = 125, level = 20 },
        { name = "Artisan", cap = 300, skill = 200, level = 35 },
    },
    trainers = PP.TrainerRanks({
        [1] = {
            A = {
                { "Sprite Jumpsprocket", "Dwarven District, Stormwind City", 1453, 61.8, 30.8 },
                { "Jemma Quikswitch", "Tinker Town, Ironforge", 1455, 67.8, 43.8 },
                { "Bronk Guzzlegear", "Steelgrill's Depot, Dun Morogh", 1426, 50.2, 50.4 },
                { "Deek Fizzlebizz", "Stonewrought Dam, Loch Modan", 1432, 45.8, 13.6 },
                { "Jenna Lemkenilli", "Auberdine, Darkshore", 1439, 38.2, 41 },
                { "Tinkerwiz", "Ratchet, The Barrens", 1413, 62.6, 36.2 },
                { "Strange Hermit", "Shadowgale Forest, Zephras Isle", 2521, 54, 39 },
            },
            H = {
                { "Thund", "Valley of Honor, Orgrimmar", 1454, 75.8, 24.6 },
                { "Graham Van Talen", "Rogues' Quarter, Undercity", 1458, 75.6, 73.2 },
                { "Mukdrak", "Razor Hill, Durotar", 1411, 52.2, 40.8 },
                { "Twizwick Sprocketgrind", "Venture Co. Mine, Mulgore", 1412, 61.8, 31.4 },
                { "Tinkerwiz", "Ratchet, The Barrens", 1413, 62.6, 36.2 },
                { "Strange Hermit", "Shadowgale Forest, Zephras Isle", 2521, 54, 39 },
            },
        },
        [2] = {
            A = {
                { "Lilliam Sparkspindle", "Dwarven District, Stormwind City", 1453, 62.2, 30.4 },
                { "Trixie Quikswitch", "Tinker Town, Ironforge", 1455, 67.8, 43.2 },
                { "Finbus Geargrind", "Darkshire, Duskwood", 1431, 77.4, 48.4 },
            },
            H = {
                { "Nogg", "Valley of Honor, Orgrimmar", 1454, 75.8, 25.2 },
                { "Franklin Lloyd", "Rogues' Quarter, Undercity", 1458, 76, 73.4 },
            },
        },
        [3] = {
            A = { { "Springspindle Fizzlegear", "Tinker Town, Ironforge", 1455, 68.4, 44 } },
            H = { { "Roxxik", "Valley of Honor, Orgrimmar", 1454, 76, 25 } },
        },
        [4] = {
            A = {
                { "Buzzek Bracketswing", "Gadgetzan, Tanaris", 1446, 52.2, 27.6 },
                { "Kaylaena Springwhisper", "Mount Hyjal", 2482, 60.2, 61.4 },
            },
            H = {
                { "Buzzek Bracketswing", "Gadgetzan, Tanaris", 1446, 52.2, 27.6 },
                { "Kaylaena Springwhisper", "Mount Hyjal", 2482, 60.2, 61.4 },
            },
        },
    }),
    steps = {
        { from = 1, to = 35, text = "Rough Blasting Powder", crafts = 56, total = true, makes = 4357, keepAll = true, mats = { { 2835, 56, "Rough Stone" } }, tip = "Keep what you make: a later step uses them." },
        { from = 35, to = 55, text = "Handful of Copper Bolts", crafts = 28, total = true, makes = 4359, keepAll = true, mats = { { 2840, 28, "Copper Bar" } }, tip = "Keep what you make: a later step uses them." },
        { from = 55, to = 56, text = "Arclight Spanner", crafts = 1, total = true, mats = { { 2840, 6, "Copper Bar" } } },
        { from = 56, to = 75, text = "Rough Copper Bomb", crafts = 28, total = true, mats = { { 2840, 28, "Copper Bar" }, { 4359, 28, "Handful of Copper Bolts" }, { 4357, 56, "Rough Blasting Powder" }, { 2589, 28, "Linen Cloth" } }, tip = "Turns yellow at 60, so a few extra crafts may be needed." },
        { from = 75, to = 90, text = "Coarse Blasting Powder", crafts = 51, total = true, makes = 4364, keepAll = true, mats = { { 2836, 51, "Coarse Stone" } }, tip = "Keep what you make: a later step uses them." },
        { from = 90, to = 100, text = "Coarse Dynamite", crafts = 17, total = true, mats = { { 4364, 51, "Coarse Blasting Powder" }, { 2589, 17, "Linen Cloth" } }, tip = "Turns yellow at 90, so a few extra crafts may be needed." },
        { from = 100, to = 105, text = "Silver Contact", crafts = 5, total = true, mats = { { 2842, 5, "Silver Bar" } } },
        { from = 105, to = 125, text = "Bronze Tube", crafts = 25, total = true, makes = 4371, keepAll = true, mats = { { 2841, 50, "Bronze Bar" }, { 2880, 25, "Weak Flux" } }, tip = "Keep what you make: a later step uses them." },
        { from = 125, to = 135, text = "Standard Scope", crafts = 10, total = true, mats = { { 4371, 10, "Bronze Tube" }, { 1206, 10, "Moss Agate" } } },
        { from = 135, to = 150, text = "Whirring Bronze Gizmo", crafts = 15, total = true, makes = 4375, keepAll = true, mats = { { 2841, 30, "Bronze Bar" }, { 2592, 15, "Wool Cloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 150, to = 160, text = "Bronze Framework", crafts = 15, total = true, makes = 4382, keepAll = true, mats = { { 2841, 30, "Bronze Bar" }, { 2319, 15, "Medium Leather" }, { 2592, 15, "Wool Cloth" } }, tip = "Keep what you make: a later step uses them." },
        { from = 160, to = 175, text = "Explosive Sheep", crafts = 15, total = true, mats = { { 4382, 15, "Bronze Framework" }, { 4375, 15, "Whirring Bronze Gizmo" }, { 4377, 30, "Heavy Blasting Powder" }, { 2592, 30, "Wool Cloth" } }, prep = { { makes = 4377, crafts = 30, text = "Heavy Blasting Powder", mats = { { 2838, 30, "Heavy Stone" } } } } },
        { from = 175, to = 193, text = "Solid Blasting Powder", crafts = 61, total = true, makes = 10505, keepAll = true, mats = { { 7912, 122, "Solid Stone" } }, tip = "Keep what you make: a later step uses them." },
        { from = 193, to = 194, text = "Gyromatic Micro-Adjustor", crafts = 1, total = true, mats = { { 3859, 4, "Steel Bar" } }, tip = "Turns yellow at 175, so a few extra crafts may be needed." },
        { from = 194, to = 195, text = "Iron Grenade", crafts = 3, total = true, mats = { { 3575, 3, "Iron Bar" }, { 4377, 3, "Heavy Blasting Powder" }, { 4306, 3, "Silk Cloth" } }, tip = "Turns yellow at 175, so a few extra crafts may be needed.", prep = { { makes = 4377, crafts = 3, text = "Heavy Blasting Powder", mats = { { 2838, 3, "Heavy Stone" } } } } },
        { from = 195, to = 200, text = "Mithril Tube", crafts = 6, total = true, mats = { { 3860, 18, "Mithril Bar" } }, tip = "Turns yellow at 195, so a few extra crafts may be needed." },
        { from = 200, to = 215, text = "Unstable Trigger", crafts = 21, total = true, makes = 10560, keepAll = true, mats = { { 3860, 21, "Mithril Bar" }, { 4338, 21, "Mageweave Cloth" }, { 10505, 21, "Solid Blasting Powder" } }, tip = "Keep what you make: a later step uses them." },
        { from = 215, to = 238, text = "Mithril Casing", crafts = 40, total = true, makes = 10561, keepAll = true, mats = { { 3860, 120, "Mithril Bar" } }, tip = "Keep what you make: a later step uses them." },
        { from = 238, to = 250, text = "Hi-Explosive Bomb", crafts = 20, total = true, mats = { { 10561, 40, "Mithril Casing" }, { 10560, 20, "Unstable Trigger" }, { 10505, 40, "Solid Blasting Powder" } }, tip = "Turns yellow at 235, so a few extra crafts may be needed." },
        { from = 250, to = 260, text = "Dense Blasting Powder", crafts = 44, total = true, mats = { { 12365, 88, "Dense Stone" } }, tip = "Turns yellow at 250, so a few extra crafts may be needed." },
        { from = 260, to = 286, text = "Thorium Widget", vendor = { A = { n = "Gearcutter Cogspinner", p = "Ironforge", m = 1455, x = 67.7, y = 43.0 }, H = { n = "Sovik", p = "Orgrimmar", m = 1454, x = 75.7, y = 25.0 } }, crafts = 28, total = true, mats = { { 12359, 84, "Thorium Bar" }, { 14047, 28, "Runecloth" } }, tip = "Buy Schematic: Thorium Widget (Gearcutter Cogspinner or Sovik). Turns yellow at 280, so a few extra crafts may be needed." },
        { from = 286, to = 300, text = "Thorium Shells", crafts = 14, total = true, mats = { { 12359, 28, "Thorium Bar" }, { 15992, 14, "Dense Blasting Powder" } } },
    },
    -- other ways through part of the route: the player can switch in the window
    forks = {
        { id = "thorium_shells_schematic", from = 286, to = 300, ways = {
            { name = "Thorium Shells", why = "Needs Schematic: Thorium Shells (a world drop: check the Auction House).", plans = { 16051 }, steps = {
                { from = 286, to = 300, text = "Thorium Shells", crafts = 14, total = true, mats = { { 12359, 28, "Thorium Bar" }, { 15992, 14, "Dense Blasting Powder" } } } } },
            { name = "Thorium Tube", why = "No special plans needed.", plans = {  }, steps = {
                { from = 286, to = 300, text = "Thorium Tube", crafts = 15, total = true, mats = { { 12359, 90, "Thorium Bar" } }, tip = "Buy Schematic: Thorium Tube (Xizzer Fizzbolt). Turns yellow at 295, so a few extra crafts may be needed." } } } } },
    },
}
