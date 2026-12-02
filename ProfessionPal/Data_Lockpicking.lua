--[[ ProfessionPal - Lockpicking (Rogues, WoW: Forever)
  Pick Lock comes from any Rogue trainer at level 16 and needs Thieves' Tools (item 5060).
  The skill can't go past 5 x your level (100 at 20, 150 at 30, 225 at 45, 300 at 60).
  Practice boxes that respawn quickly, by skill band. Places checked against the 2026-12 route
  review; check in game.
]]
local _, PP = ...

PP:AddProfession{
    key = "lockpicking", name = "Lockpicking", skillLine = 633, icon = "Interface\\Icons\\Spell_Nature_MoonKey",
    class = "ROGUE",          -- only shown to Rogues
    levelCap = 5,             -- skill cap = 5 x your level
    tool = { 5060, "Thieves' Tools" },
    spells = { { name = "Pick Lock" } },
    ranks = {
        { name = "Pick Lock", cap = 300, skill = 0, level = 16 },
    },
    trainers = {},
    steps = {
        { from = 1, to = 100, text = "Pick practice boxes",
          tip = "Learn Pick Lock from your Rogue trainer at level 16 and carry Thieves' Tools. The boxes come back within seconds.",
          nodes = {},
          zoneList = { Horde = { { "The Barrens", "Buccaneer's Strongboxes on the pirate ship off the coast near Ratchet. Stay out of the hold: its Jewel calls up a deadly mob." } },
                       Alliance = { { "Redridge Mountains", "Practice Lockboxes north of Lake Everstill." } } } },
        { from = 100, to = 150, text = "Pick footlockers",
          tip = "Level 30 lets you reach 150. From 110 the footlockers out in the water count too.",
          nodes = {},
          zoneList = { Horde = { { "Ashenvale", "Waterlogged Footlockers along the Zoram Strand shore." } },
                       Alliance = { { "Ashenvale", "Waterlogged Footlockers along the Zoram Strand shore." } } } },
        { from = 150, to = 225, text = "Pick footlockers",
          tip = "Level 45 lets you reach 225. From 175 the Dented Footlockers count as well.",
          nodes = {},
          zoneList = { Horde = { { "Badlands", "Battered Footlockers in Angor Fortress." } },
                       Alliance = { { "Badlands", "Battered Footlockers in Angor Fortress." } } } },
        { from = 225, to = 300, text = "Pick footlockers",
          tip = "Level 60 lets you reach 300. They give points less often after 290.",
          nodes = {},
          zoneList = { Horde = { { "Searing Gorge", "Dented Footlockers in The Slag Pit." }, { "Tanaris", "Dented Footlockers at Lost Rigger Cove." } },
                       Alliance = { { "Searing Gorge", "Dented Footlockers in The Slag Pit." }, { "Tanaris", "Dented Footlockers at Lost Rigger Cove." } } } },
    },
}
