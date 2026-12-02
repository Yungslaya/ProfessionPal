--[[ ProfessionPal - Blacksmithing data (WoW: Forever)

  SOURCES (read 2026-11-04, launch day; checked again 2026-11-29: both guides unchanged):
    Icy Veins - WoW Forever Blacksmithing Leveling Guide (updated Nov 4 2026)
      https://www.icy-veins.com/wow-forever/blacksmithing-leveling-guide
      -> steps 1-225, crafts, materials, trainers + /mappin coords, rank level needs
         (Icy Veins says it has no 225-300 plan yet)
    Wowhead - WoW Forever Blacksmithing Leveling Guide 1-300 ("checked against Forever's data")
      https://www.wowhead.com/forever/profession-leveling-guides/blacksmithing
      -> steps 225-300 and the plan vendors
    Wowhead NPC pages: Magnus Frostwake (Western Plaguelands 68.0 77.5, both factions),
      Pexmit (rare demon, Mount Hyjal, no coords listed)

  NOT VERIFIED:
    - 225-300 is Wowhead's step table (Wowhead now calls it "Tried & Tested in Forever").
      It is expensive (lots of Thorium + new Azerothium Bars). We have not played it ourselves.
    - Pexmit is a RARE spawn in Mount Hyjal. He may be hard to find.
    - Which crafts need an anvil (marked "anvil") is from Classic.
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]

local _, PP = ...

-- Item IDs (Classic IDs). Azerothium Bar is new in Forever: looked up by name.
local ROUGH_STONE, COARSE_STONE, HEAVY_STONE, DENSE_STONE = 2835, 2836, 2838, 12365
local COPPER, BRONZE, IRON, STEEL, MITHRIL = 2840, 2841, 3575, 3859, 3860
local TRUESILVER, THORIUM, ARCANITE = 6037, 12359, 12360
local AZEROTHIUM = "Azerothium Bar"
local MED_LEATHER, THICK_LEATHER, RUGGED_LEATHER = 2319, 4304, 8170
local MAGEWEAVE, STRONG_FLUX, GREEN_DYE = 4338, 3466, 2605
local ROUGH_GS, COARSE_GS, HEAVY_GS, SOLID_GS, DENSE_GS = 3470, 3478, 3486, 7966, 12644
local BLACK_PEARL, SHADOWGEM, STAR_RUBY, LARGE_OPAL, ESS_AIR = 7971, 1210, 7910, 12799, 7082
local HAMMER = 5956

local function T(order, n, p, m, x, y)
    return { order = order, n = n, p = p, m = m, x = x, y = y }
end

-- Trainers (Icy Veins). Each list = trainers whose HIGHEST rank is that one.
local APP = {
    Alliance = {
        T(10, "Dane Lindgren", "Dwarven District, Stormwind City", 1453, 64.0, 37.2),
        T(11, "Groum Stonebeard", "The Great Forge, Ironforge", 1455, 52.3, 41.9),
        T(12, "Smith Argus", "Goldshire, Elwynn Forest", 1429, 41.7, 65.5),
        T(13, "Tognus Flintfire", "Kharanos, Dun Morogh", 1426, 45.3, 51.9),
        T(14, "Delfrum Flintbeard", "Auberdine, Darkshore", 1439, 38.2, 40.9),
        T(15, "Alphonse Dumas", "Farholde Keep, Riverglades", 2548, 64.4, 82.0),
    },
    Horde = {
        T(10, "Ug'thok", "Valley of Honor, Orgrimmar", 1454, 80.8, 23.7),
        T(11, "Basil Frye", "War Quarter, Undercity", 1458, 60.2, 29.1),
        T(12, "Thrag Stonehoof", "Lower Rise, Thunder Bluff", 1456, 39.4, 56.7),
        T(13, "Dwukk", "Razor Hill, Durotar", 1411, 52.0, 40.7),
        T(14, "Guillaume Sorouy", "The Sepulcher, Silverpine Forest", 1421, 43.2, 41.1),
        T(15, "Gur'dok", "Rog'mar, Riverglades", 2548, 60.0, 46.2),
    },
    Neutral = { T(30, "Aedi Thriceforged", "Shen'dar Village, Zephras Isle", 2521, 44.8, 44.4) },
}
local JOUR = {
    Alliance = {
        T(5, "Therum Deepforge", "Dwarven District, Stormwind City", 1453, 63.4, 37.2),
        T(6, "Rotgath Stonebeard", "The Great Forge, Ironforge", 1455, 52.4, 42.6),
        T(7, "Clarise Gnarltree", "Darkshire, Duskwood", 1431, 74.0, 48.5),
    },
    Horde = {
        T(5, "Snarl", "Valley of Honor, Orgrimmar", 1454, 79.6, 23.3),
        T(6, "James Van Brunt", "War Quarter, Undercity", 1458, 61.3, 30.6),
        T(7, "Karn Stonehoof", "Lower Rise, Thunder Bluff", 1456, 39.4, 55.1),
        T(8, "Traugh", "The Crossroads, The Barrens", 1413, 51.3, 28.9),
        T(9, "Angus Hammerhand", "Bandarion Keep, Tirisfal Glades", 1420, 21.1, 46.2),
    },
    Neutral = { T(29, "Daeann Steelwind", "Valanaar, Zephras Isle", 2521, 65.4, 80.2) },
}
local EXP = {
    Alliance = {
        T(1, "Bengus Deepforge", "The Great Forge, Ironforge", 1455, 52.5, 41.5),
        T(2, "Alard Schmied", "Dalaran, Alterac Mountains", 1416, 19.6, 63.3),
    },
    Horde = { T(1, "Saru Steelfury", "Valley of Honor, Orgrimmar", 1454, 82.3, 23.0) },
    Neutral = {},
}
local ART = {
    Alliance = {}, Horde = {},
    Neutral = { T(0, "Brikk Keencraft", "Booty Bay, Stranglethorn Vale", 1434, 29.0, 75.6) },
}
-- highest rank each trainer teaches (far-off Artisan trainers rank lower for easy ranks)
for top, set in ipairs({ APP, JOUR, EXP, ART }) do
    for _, side in pairs(set) do for _, t in ipairs(side) do t.top = top end end
end
local function Merge(...)
    local out = { Alliance = {}, Horde = {}, Neutral = {} }
    for i = 1, select("#", ...) do
        local s = select(i, ...)
        for _, f in ipairs({ "Alliance", "Horde", "Neutral" }) do
            out[f] = PP.Join(out[f], s[f])
        end
    end
    return out
end

local MAGNUS = { n = "Magnus Frostwake", p = "Western Plaguelands", m = 1422, x = 68.0, y = 77.5 }
local PEXMIT = { n = "Pexmit (rare demon)", p = "Mount Hyjal" }

PP:AddProfession{
    key = "blacksmithing",
    name = "Blacksmithing",
    skillLine = 164,
    icon = "Interface\\Icons\\Trade_BlackSmithing",
    tool = { HAMMER, "Blacksmith Hammer" },
    -- Opens the Blacksmithing window (spell ID differs per rank, so it is found by name)
    spells = { { name = "Blacksmithing" } },

    ranks = {
        { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
        { name = "Journeyman", cap = 150, skill = 50,  level = 10 },
        { name = "Expert",     cap = 225, skill = 125, level = 20 },
        { name = "Artisan",    cap = 300, skill = 200, level = 35 },
    },
    trainers = {
        [1] = Merge(EXP, JOUR, APP),
        [2] = Merge(EXP, JOUR),
        [3] = Merge(EXP, ART),
        [4] = Merge(ART),
    },

    -- mats = { itemID or name, per craft, "Name" }. crafts = about how many for the whole step.
    steps = {
        { from = 1, to = 25, text = "Rough Sharpening Stone", crafts = 30, total = true, mats = { { 2835, 30, "Rough Stone" } }, tip = "Turns yellow at 15, so a few extra crafts may be needed." },
        { from = 25, to = 75, text = "Rough Grinding Stone", crafts = 84, total = true, mats = { { 2835, 168, "Rough Stone" } }, tip = "Turns yellow at 45, so a few extra crafts may be needed." },
        { from = 75, to = 84, text = "Coarse Grinding Stone", crafts = 60, total = true, makes = 3478, keepAll = true, mats = { { 2836, 120, "Coarse Stone" } }, tip = "Keep what you make: a later step uses them." },
        { from = 84, to = 95, text = "Rough Bronze Leggings", crafts = 11, total = true, anvil = true, mats = { { 2841, 66, "Bronze Bar" } } },
        { from = 95, to = 100, text = "Patterned Bronze Bracers", crafts = 5, total = true, anvil = true, mats = { { 2841, 25, "Bronze Bar" }, { 3478, 10, "Coarse Grinding Stone" } } },
        { from = 100, to = 115, text = "Heavy Grinding Stone", crafts = 30, total = true, makes = 3486, keepAll = true, mats = { { 2838, 90, "Heavy Stone" } }, tip = "Keep what you make: a later step uses them." },
        { from = 115, to = 125, text = "Patterned Bronze Bracers", crafts = 10, total = true, anvil = true, mats = { { 2841, 50, "Bronze Bar" }, { 3478, 20, "Coarse Grinding Stone" } } },
        { from = 125, to = 140, text = "Silvered Bronze Gauntlets", crafts = 15, total = true, anvil = true, mats = { { 2841, 120, "Bronze Bar" }, { 2842, 15, "Silver Bar" }, { 3478, 30, "Coarse Grinding Stone" } } },
        { from = 140, to = 175, text = "Green Iron Bracers", crafts = 40, total = true, anvil = true, mats = { { 3575, 240, "Iron Bar" }, { 2605, 40, "Green Dye" } }, tip = "Turns yellow at 165, so a few extra crafts may be needed." },
        { from = 175, to = 180, text = "Solid Grinding Stone", crafts = 8, total = true, makes = 7966, keepAll = true, mats = { { 7912, 32, "Solid Stone" } }, tip = "Keep what you make: a later step uses them." },
        { from = 180, to = 185, text = "Solid Sharpening Stone", crafts = 28, total = true, mats = { { 7912, 28, "Solid Stone" } }, tip = "Turns yellow at 175, so a few extra crafts may be needed." },
        { from = 185, to = 195, text = "Golden Scale Bracers", crafts = 15, total = true, anvil = true, mats = { { 3859, 75, "Steel Bar" }, { 3486, 30, "Heavy Grinding Stone" } }, tip = "Turns yellow at 185, so a few extra crafts may be needed." },
        { from = 195, to = 210, text = "Mithril Plate Pants", crafts = 17, total = true, anvil = true, mats = { { 3860, 204, "Mithril Bar" } }, tip = "Turns yellow at 205, so a few extra crafts may be needed." },
        { from = 210, to = 225, text = "Mithril Spurs", crafts = 15, total = true, anvil = true, mats = { { 3860, 60, "Mithril Bar" }, { 7966, 45, "Solid Grinding Stone" } }, prep = { { makes = 7966, crafts = 37, text = "Solid Grinding Stone", mats = { { 7912, 148, "Solid Stone" } } } } },
        { from = 225, to = 235, text = "Dense Sharpening Stone", crafts = 16, total = true, mats = { { 12365, 16, "Dense Stone" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed." },
        { from = 235, to = 245, text = "Mithril Spurs", crafts = 28, total = true, anvil = true, mats = { { 3860, 112, "Mithril Bar" }, { 7966, 84, "Solid Grinding Stone" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed.", prep = { { makes = 7966, crafts = 84, text = "Solid Grinding Stone", mats = { { 7912, 336, "Solid Stone" } } } } },
        { from = 245, to = 270, text = "Imperial Plate Bracers", crafts = 27, total = true, anvil = true, mats = { { 12359, 540, "Thorium Bar" }, { 7910, 27, "Star Ruby" } }, tip = "Turns yellow at 265, so a few extra crafts may be needed. The plans are a quest reward: A Blue Light Bargain, then Imperial Plate Bracer." },
        { from = 270, to = 290, text = "Radiant Boots", crafts = 22, total = true, anvil = true, mats = { { 12359, 308, "Thorium Bar" }, { 7077, 88, "Heart of Fire" } }, tip = "Turns yellow at 285, so a few extra crafts may be needed." },
        { from = 290, to = 300, text = "Radiant Leggings", crafts = 10, total = true, anvil = true, mats = { { 12359, 200, "Thorium Bar" }, { 7077, 40, "Heart of Fire" } } },
    },
    -- other ways through part of the route: the player can switch in the window
    forks = {
        { id = "alt_125", from = 125, to = 140, ways = {
            { name = "Silvered Bronze Gauntlets", why = "The usual pick.", steps = { { from = 125, to = 140, text = "Silvered Bronze Gauntlets", crafts = 15, total = true, anvil = true, mats = { { 2841, 120, "Bronze Bar" }, { 2842, 15, "Silver Bar" }, { 3478, 30, "Coarse Grinding Stone" } } } } },
            { name = "Bronze Warhammer", why = "Same points: pick it if its materials cost less on your realm.", steps = { { from = 125, to = 140, text = "Bronze Warhammer", crafts = 15, total = true, anvil = true, mats = { { 2841, 120, "Bronze Bar" }, { 3466, 15, "Strong Flux" }, { 2319, 15, "Medium Leather" } } } } } } },
        { id = "mithril_spurs_plans", from = 210, to = 245, ways = {
            { name = "Mithril Spurs", why = "Needs Plans: Mithril Spurs (a world drop: check the Auction House).", plans = { 7989 }, steps = {
                { from = 210, to = 225, text = "Mithril Spurs", crafts = 15, total = true, anvil = true, mats = { { 3860, 60, "Mithril Bar" }, { 7966, 45, "Solid Grinding Stone" } }, prep = { { makes = 7966, crafts = 37, text = "Solid Grinding Stone", mats = { { 7912, 148, "Solid Stone" } } } } },
                { from = 225, to = 235, text = "Dense Sharpening Stone", crafts = 16, total = true, mats = { { 12365, 16, "Dense Stone" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed." },
                { from = 235, to = 245, text = "Mithril Spurs", crafts = 28, total = true, anvil = true, mats = { { 3860, 112, "Mithril Bar" }, { 7966, 84, "Solid Grinding Stone" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed.", prep = { { makes = 7966, crafts = 84, text = "Solid Grinding Stone", mats = { { 7912, 336, "Solid Stone" } } } } } } },
            { name = "Heavy Mithril", why = "No special plans needed.", plans = {  }, steps = {
                { from = 210, to = 215, text = "Heavy Mithril Axe", crafts = 6, total = true, anvil = true, mats = { { 3860, 72, "Mithril Bar" }, { 3864, 12, "Citrine" }, { 7966, 6, "Solid Grinding Stone" }, { 4234, 24, "Heavy Leather" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed." },
                { from = 215, to = 225, text = "Mithril Coif", crafts = 10, total = true, anvil = true, mats = { { 3860, 100, "Mithril Bar" }, { 4338, 60, "Mageweave Cloth" } } },
                { from = 225, to = 235, text = "Dense Sharpening Stone", crafts = 16, total = true, mats = { { 12365, 16, "Dense Stone" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed." },
                { from = 235, to = 240, text = "Heavy Mithril Boots", crafts = 11, total = true, anvil = true, mats = { { 3860, 154, "Mithril Bar" }, { 4304, 44, "Thick Leather" } }, tip = "Turns yellow at 230, so a few extra crafts may be needed." },
                { from = 240, to = 245, text = "Imperial Plate Belt", crafts = 5, total = true, anvil = true, mats = { { 12359, 110, "Thorium Bar" }, { 8170, 30, "Rugged Leather" }, { 7909, 5, "Aquamarine" } }, tip = "The plans are a quest reward: A Blue Light Bargain, then Imperial Plate Belt, then Imperial Plate Bracer." } } } } },
        { id = "the_last_plans", from = 270, to = 300, ways = {
            { name = "Radiant", why = "Needs Plans: Radiant Boots and Plans: Radiant Leggings (a world drop: check the Auction House).", plans = { 12697, 12713 }, steps = {
                { from = 270, to = 290, text = "Radiant Boots", crafts = 22, total = true, anvil = true, mats = { { 12359, 308, "Thorium Bar" }, { 7077, 88, "Heart of Fire" } }, tip = "Turns yellow at 285, so a few extra crafts may be needed." },
                { from = 290, to = 300, text = "Radiant Leggings", crafts = 10, total = true, anvil = true, mats = { { 12359, 200, "Thorium Bar" }, { 7077, 40, "Heart of Fire" } } } } },
            { name = "Radiant Boots", why = "Needs Plans: Radiant Boots (a world drop: check the Auction House).", plans = { 12697 }, steps = {
                { from = 270, to = 290, text = "Radiant Boots", crafts = 22, total = true, anvil = true, mats = { { 12359, 308, "Thorium Bar" }, { 7077, 88, "Heart of Fire" } }, tip = "Turns yellow at 285, so a few extra crafts may be needed." },
                { from = 290, to = 300, text = "Imperial Plate Leggings", crafts = 10, total = true, anvil = true, mats = { { 12359, 440, "Thorium Bar" }, { 7910, 20, "Star Ruby" } }, tip = "The plans are a quest reward: Imperial Plate Leggings." } } },
            { name = "Thorium Leggings", why = "Needs Plans: Thorium Leggings (a world drop: check the Auction House).", plans = { 12704 }, steps = {
                { from = 270, to = 275, text = "Imperial Plate Bracers", crafts = 11, total = true, anvil = true, mats = { { 12359, 220, "Thorium Bar" }, { 7910, 11, "Star Ruby" } }, tip = "Turns yellow at 265, so a few extra crafts may be needed." },
                { from = 275, to = 300, text = "Thorium Leggings", crafts = 27, total = true, anvil = true, mats = { { 12359, 702, "Thorium Bar" }, { 11186, 108, "Red Power Crystal" } }, tip = "Turns yellow at 295, so a few extra crafts may be needed." } } },
            { name = "Imperial Plate", why = "No special plans needed.", plans = {  }, steps = {
                { from = 270, to = 290, text = "Imperial Plate Boots", crafts = 20, total = true, anvil = true, mats = { { 12359, 680, "Thorium Bar" }, { 7910, 20, "Star Ruby" }, { 7909, 20, "Aquamarine" } }, tip = "The plans are a quest reward: Imperial Plate Boots." },
                { from = 290, to = 300, text = "Imperial Plate Leggings", crafts = 10, total = true, anvil = true, mats = { { 12359, 440, "Thorium Bar" }, { 7910, 20, "Star Ruby" } }, tip = "The plans are a quest reward: Imperial Plate Leggings." } } } } },
    },
}
