--[[ ProfessionPal - First Aid (WoW: Forever)
  SOURCE (read 2026-11-04, checked again 2026-11-29: no changes needed): Icy Veins Forever First Aid guide (bandage plan 1-300, trainers)
    https://www.icy-veins.com/wow-forever/first-aid
  Forever First Aid can also make healing potions (Icy Veins); this guide uses bandages.
  Expert = book "Expert First Aid - Under Wraps" (vendor). Artisan = quest "Triage", level 35.
  ROUTE (2026-12-01): recipe per skill range and counts from the route review; every step's reagents
    checked against Wowhead Forever item pages (wowhead.com/forever/item=<id>&xml) and spell tooltips.
]]
local _, PP = ...

local TRAINERS = {
    A = {
        { "Shaina Fuller", "Cathedral of Light, Stormwind City", 1453, 52.8, 44.8 },
        { "Nissa Firestone", "Great Forge, Ironforge", 1455, 54.8, 58.6 },
        { "Dannelor", "Craftsmen's Terrace, Darnassus", 1457, 51.6, 12.6 },
        { "Michelle Belle", "Goldshire, Elwynn Forest", 1429, 43.4, 65.6 },
        { "Thamner Pol", "Kharanos, Dun Morogh", 1426, 47.2, 52.6 },
        { "Byancie", "Dolanaar, Teldrassil", 1438, 55.2, 56.8 },
        { "Fremal Doohickey", "Menethil Harbor, Wetlands", 1437, 10.8, 61.2 },
        { "Angelique Butler", "Dalaran, Alterac Mountains", 1416, 17.2, 61.0 },
        { "Naleeia Tattermend", "Shen'dar Village, Zephras Isle", 2521, 43.0, 46.2 },
        { "Melasa Fairmend", "Valanaar, Zephras Isle", 2521, 63.0, 72.6 },
    },
    H = {
        { "Arnok", "Valley of Spirits, Orgrimmar", 1454, 34.0, 84.4 },
        { "Pand Stonebinder", "Spirit Rise, Thunder Bluff", 1456, 29.6, 21.4 },
        { "Mary Edras", "Rogues' Quarter, Undercity", 1458, 73.6, 55.6 },
        { "Rawrk", "Razor Hill, Durotar", 1411, 54.0, 42.0 },
        { "Vira Younghoof", "Bloodhoof Village, Mulgore", 1412, 46.8, 60.8 },
        { "Nurse Neela", "Brill, Tirisfal Glades", 1420, 61.8, 52.8 },
        { "Naleeia Tattermend", "Shen'dar Village, Zephras Isle", 2521, 43.0, 46.2 },
        { "Melasa Fairmend", "Valanaar, Zephras Isle", 2521, 63.0, 72.6 },
    },
}

PP:AddProfession{
    key = "firstaid", name = "First Aid", skillLine = 129, icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
    -- tracker buttons (one click = one cast, like an action bar)
    spells = { { name = "First Aid" } },
    ranks = {
        { name = "Apprentice", cap = 75, skill = 0, level = 0 },
        { name = "Journeyman", cap = 150, skill = 50, level = 0 },
        { name = "Expert", cap = 225, skill = 125, level = 0, note = "Buy and read the book Expert First Aid - Under Wraps." },
        { name = "Artisan", cap = 300, skill = 225, level = 35, note = "Do the quest Triage." },
    },
    trainers = {
        [1] = { Alliance = PP.TrainerList(TRAINERS.A), Horde = PP.TrainerList(TRAINERS.H), Neutral = {} },
        [2] = { Alliance = PP.TrainerList(TRAINERS.A), Horde = PP.TrainerList(TRAINERS.H), Neutral = {} },
        [3] = { Alliance = PP.TrainerList({ { "Deneb Walker (book)", "Stromgarde Keep, Arathi Highlands", 1417, 27.0, 58.8 } }),
                Horde = PP.TrainerList({ { "Balai Lok'Wein (book)", "Brackenwall Village, Dustwallow Marsh", 1445, 36.4, 30.4 } }), Neutral = {} },
        [4] = { Alliance = PP.TrainerList({ { "Doctor Gustaf VanHowzen (quest)", "Theramore Isle, Dustwallow Marsh", 1445, 67.6, 48.8 } }),
                Horde = PP.TrainerList({ { "Doctor Gregory Victor (quest)", "Hammerfall, Arathi Highlands", 1417, 73.4, 36.8 } }), Neutral = {} },
    },
    steps = {
        { from = 1, to = 40, text = "Linen Bandage", crafts = 50, total = true, mats = { { 2589, 50, "Linen Cloth" } }, tip = "Turns yellow at 30, so a few extra crafts may be needed." },
        { from = 40, to = 75, text = "Heavy Linen Bandage", crafts = 47, total = true, mats = { { 2589, 94, "Linen Cloth" } }, tip = "Turns yellow at 50, so a few extra crafts may be needed." },
        { from = 75, to = 80, text = "Heavy Linen Bandage", crafts = 13, total = true, mats = { { 2589, 26, "Linen Cloth" } }, tip = "Turns yellow at 50, so a few extra crafts may be needed." },
        { from = 80, to = 115, text = "Wool Bandage", crafts = 52, total = true, mats = { { 2592, 52, "Wool Cloth" } }, tip = "Turns yellow at 80, so a few extra crafts may be needed." },
        { from = 115, to = 150, text = "Heavy Wool Bandage", crafts = 51, total = true, mats = { { 2592, 102, "Wool Cloth" } }, tip = "Turns yellow at 115, so a few extra crafts may be needed." },
        { from = 150, to = 180, text = "Silk Bandage", crafts = 44, total = true, mats = { { 4306, 44, "Silk Cloth" } }, tip = "Turns yellow at 150, so a few extra crafts may be needed." },
        { from = 180, to = 210, text = "Heavy Silk Bandage", vendor = { A = { n = "Deneb Walker", p = "Arathi Highlands", m = 1417, x = 26.9, y = 58.7 }, H = { n = "Balai Lok'Wein", p = "Dustwallow Marsh", m = 1445, x = 36.4, y = 30.4 } }, crafts = 44, total = true, mats = { { 4306, 88, "Silk Cloth" } }, tip = "Turns yellow at 180, so a few extra crafts may be needed." },
        { from = 210, to = 225, text = "Mageweave Bandage", vendor = { A = { n = "Deneb Walker", p = "Arathi Highlands", m = 1417, x = 26.9, y = 58.7 }, H = { n = "Balai Lok'Wein", p = "Dustwallow Marsh", m = 1445, x = 36.4, y = 30.4 } }, crafts = 19, total = true, mats = { { 4338, 19, "Mageweave Cloth" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed." },
        { from = 225, to = 240, text = "Mageweave Bandage", vendor = { A = { n = "Deneb Walker", p = "Arathi Highlands", m = 1417, x = 26.9, y = 58.7 }, H = { n = "Balai Lok'Wein", p = "Dustwallow Marsh", m = 1445, x = 36.4, y = 30.4 } }, crafts = 26, total = true, mats = { { 4338, 26, "Mageweave Cloth" } }, tip = "Turns yellow at 210, so a few extra crafts may be needed." },
        { from = 240, to = 260, text = "Heavy Mageweave Bandage", crafts = 30, total = true, mats = { { 4338, 60, "Mageweave Cloth" } }, tip = "Turns yellow at 240, so a few extra crafts may be needed." },
        { from = 260, to = 290, text = "Runecloth Bandage", crafts = 47, total = true, mats = { { 14047, 47, "Runecloth" } }, tip = "Turns yellow at 260, so a few extra crafts may be needed." },
        { from = 290, to = 300, text = "Heavy Runecloth Bandage", crafts = 12, total = true, mats = { { 14047, 24, "Runecloth" } }, tip = "Turns yellow at 290, so a few extra crafts may be needed." },
    },
}
