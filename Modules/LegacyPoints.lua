local _, ns = ...

local LegacyPoints = ns:RegisterModule("LegacyPoints", {
    name = "Legacy Point Shortcuts (150 / 225 / 300)",
    description = "Estimates net leveling cost (AH buy minus vendor sell-back), optimizes cheapest 150/225/300 Legacy Point routes, and builds range shopping lists",
})

-- =========================
-- OUTPUT METADATA (Output Item ID, Yield, Fallback Vendor Sell Copper, Craft Seconds)
-- Used for intermediate material netting + vendor sell-back estimation
-- =========================
local STEP_OUTPUT_META = {
    -- Blacksmithing
    ["Rough Sharpening Stone"]      = { id = 2862,  qty = 1, vendor = 2,    sec = 1.5 },
    ["Rough Grinding Stone"]        = { id = 3470,  qty = 1, vendor = 4,    sec = 1.5, inter = true },
    ["Copper Bracers"]              = { id = 2853,  qty = 1, vendor = 24,   sec = 2.0 },
    ["Copper Chain Belt"]           = { id = 2851,  qty = 1, vendor = 65,   sec = 2.5 },
    ["Coarse Sharpening Stone"]     = { id = 2863,  qty = 1, vendor = 8,    sec = 1.5 },
    ["Coarse Grinding Stone"]       = { id = 3478,  qty = 1, vendor = 15,   sec = 1.5, inter = true },
    ["Runed Copper Belt"]           = { id = 2854,  qty = 1, vendor = 115,  sec = 3.0 },
    ["Rough Bronze Leggings"]       = { id = 2865,  qty = 1, vendor = 252,  sec = 3.5 },
    ["Rough Bronze Boots"]          = { id = 6350,  qty = 1, vendor = 245,  sec = 3.5 },
    ["Rough Bronze Shoulders"]      = { id = 2868,  qty = 1, vendor = 310,  sec = 3.5 },
    ["Patterned Bronze Bracers"]    = { id = 2869,  qty = 1, vendor = 290,  sec = 3.0 },
    ["Heavy Grinding Stone"]        = { id = 3486,  qty = 1, vendor = 60,   sec = 2.0, inter = true },
    ["Silvered Bronze Shoulders"]   = { id = 3481,  qty = 1, vendor = 580,  sec = 4.0 },
    ["Silvered Bronze Boots"]       = { id = 3482,  qty = 1, vendor = 560,  sec = 4.0 },
    ["Bronze Warhammer"]            = { id = 3487,  qty = 1, vendor = 640,  sec = 4.5 },
    ["Silvered Bronze Gauntlets"]   = { id = 3483,  qty = 1, vendor = 520,  sec = 4.0 },
    ["Golden Rod"]                  = { id = 11128, qty = 1, vendor = 175,  sec = 3.0 },
    ["Green Iron Bracers"]          = { id = 3835,  qty = 1, vendor = 720,  sec = 4.0 },
    ["Solid Grinding Stone"]        = { id = 7966,  qty = 1, vendor = 100,  sec = 2.0, inter = true },
    ["Solid Sharpening Stone"]      = { id = 7964,  qty = 1, vendor = 30,   sec = 1.5 },
    ["Golden Scale Bracers"]        = { id = 6040,  qty = 1, vendor = 1120, sec = 4.5 },
    ["Mithril Plate Pants"]         = { id = 7921,  qty = 1, vendor = 2650, sec = 6.0 },
    ["Mithril Spurs"]               = { id = 7969,  qty = 1, vendor = 420,  sec = 4.0 },
    ["Heavy Mithril Axe"]           = { id = 7941,  qty = 1, vendor = 3850, sec = 5.5 },
    ["Mithril Coif"]                = { id = 7922,  qty = 1, vendor = 3100, sec = 5.0 },
    ["Heavy Mithril Boots"]         = { id = 7936,  qty = 1, vendor = 4100, sec = 5.5 },
    ["Imperial Plate Belt"]         = { id = 12424, qty = 1, vendor = 4200, sec = 6.0 },
    ["Imperial Plate Bracers"]      = { id = 12425, qty = 1, vendor = 4800, sec = 6.0 },
    ["Imperial Plate Boots"]        = { id = 12426, qty = 1, vendor = 6400, sec = 6.5 },
    ["Imperial Plate Leggings"]     = { id = 12429, qty = 1, vendor = 7800, sec = 7.0 },
    ["Solid Weightstone"]           = { id = 7965,  qty = 1, vendor = 30,   sec = 1.5 },
    ["Dense Sharpening Stone"]      = { id = 12404, qty = 1, vendor = 125,  sec = 2.0 },
    ["Dense Weightstone"]           = { id = 12643, qty = 1, vendor = 125,  sec = 2.0 },

    -- Engineering
    ["Rough Blasting Powder"]       = { id = 4357,  qty = 1, vendor = 4,    sec = 1.5, inter = true },
    ["Rough Dynamite"]              = { id = 4358,  qty = 2, vendor = 4,    sec = 1.5 },
    ["Handful of Copper Bolts"]     = { id = 4359,  qty = 1, vendor = 6,    sec = 1.5, inter = true },
    ["Copper Tube"]                 = { id = 4361,  qty = 1, vendor = 25,   sec = 2.0 },
    ["Arclight Spanner"]            = { id = 6219,  qty = 1, vendor = 88,   sec = 3.0, tool = true },
    ["Gyromatic Micro-Adjustor"]    = { id = 10498, qty = 1, vendor = 150,  sec = 3.5, tool = true },
    ["Rough Copper Bomb"]           = { id = 4360,  qty = 2, vendor = 15,   sec = 2.5 },
    ["Coarse Blasting Powder"]      = { id = 4364,  qty = 1, vendor = 12,   sec = 1.5, inter = true },
    ["Coarse Dynamite"]             = { id = 4365,  qty = 2, vendor = 12,   sec = 2.0 },
    ["Silver Contact"]              = { id = 4404,  qty = 5, vendor = 25,   sec = 2.0 },
    ["Flying Tiger Goggles"]        = { id = 4368,  qty = 1, vendor = 310,  sec = 4.0 },
    ["Bronze Tube"]                 = { id = 4371,  qty = 1, vendor = 80,   sec = 2.5, inter = true },
    ["Small Bronze Bomb"]           = { id = 4374,  qty = 2, vendor = 65,   sec = 3.0 },
    ["Standard Scope"]              = { id = 4406,  qty = 1, vendor = 280,  sec = 3.0 },
    ["Heavy Blasting Powder"]       = { id = 4377,  qty = 1, vendor = 35,   sec = 2.0, inter = true },
    ["Heavy Dynamite"]              = { id = 4378,  qty = 2, vendor = 30,   sec = 2.0 },
    ["Whirring Bronze Gizmo"]       = { id = 4375,  qty = 1, vendor = 110,  sec = 2.5, inter = true },
    ["Bronze Framework"]            = { id = 4382,  qty = 1, vendor = 240,  sec = 3.0, inter = true },
    ["Explosive Sheep"]             = { id = 4384,  qty = 1, vendor = 350,  sec = 4.0 },
    ["Solid Blasting Powder"]       = { id = 10505, qty = 1, vendor = 75,   sec = 2.0, inter = true },
    ["Iron Grenade"]                = { id = 4390,  qty = 2, vendor = 95,   sec = 3.0 },
    ["Mithril Tube"]                = { id = 10559, qty = 1, vendor = 420,  sec = 3.0 },
    ["Unstable Trigger"]            = { id = 10560, qty = 1, vendor = 350,  sec = 3.0, inter = true },
    ["Mithril Casing"]              = { id = 10561, qty = 1, vendor = 450,  sec = 3.0, inter = true },
    ["Mithril Frag Bomb"]           = { id = 10514, qty = 3, vendor = 140,  sec = 3.5 },
    ["Hi-Explosive Bomb"]           = { id = 10562, qty = 2, vendor = 250,  sec = 4.0 },
    ["Dense Blasting Powder"]       = { id = 15992, qty = 1, vendor = 100,  sec = 2.0, inter = true },
    ["Thorium Widget"]              = { id = 15994, qty = 1, vendor = 500,  sec = 3.0, inter = true },
    ["Thorium Grenade"]             = { id = 15993, qty = 3, vendor = 260,  sec = 4.0 },
    ["Thorium Tube"]                = { id = 16000, qty = 1, vendor = 1400, sec = 4.0 },
    ["Thorium Shells"]              = { id = 15997, qty = 200, vendor = 2,  sec = 3.0 },

    -- Tailoring
    ["Bolt of Linen Cloth"]         = { id = 2996,  qty = 1, vendor = 40,   sec = 1.5, inter = true },
    ["Linen Belt"]                  = { id = 7026,  qty = 1, vendor = 58,   sec = 2.5 },
    ["Brown Linen Pants"]           = { id = 4343,  qty = 1, vendor = 72,   sec = 2.5 },
    ["Heavy Linen Gloves"]          = { id = 4307,  qty = 1, vendor = 95,   sec = 2.5 },
    ["Reinforced Linen Cape"]       = { id = 2580,  qty = 1, vendor = 135,  sec = 3.0 },
    ["Bolt of Woolen Cloth"]        = { id = 2997,  qty = 1, vendor = 100,  sec = 2.0, inter = true },
    ["Woolen Cape"]                 = { id = 2584,  qty = 1, vendor = 165,  sec = 3.0 },
    ["Double-stitched Woolen Shoulders"] = { id = 4314, qty = 1, vendor = 385, sec = 3.5 },
    ["Gray Woolen Shirt"]           = { id = 2587,  qty = 1, vendor = 220,  sec = 3.0 },
    ["Bolt of Silk Cloth"]          = { id = 4305,  qty = 1, vendor = 400,  sec = 2.5, inter = true },
    ["Azure Silk Hood"]             = { id = 7048,  qty = 1, vendor = 740,  sec = 4.0 },
    ["Silk Headband"]               = { id = 7050,  qty = 1, vendor = 880,  sec = 4.0 },
    ["Small Silk Pack"]             = { id = 4245,  qty = 1, vendor = 1000, sec = 4.0 },
    ["Bolt of Mageweave"]           = { id = 4339,  qty = 1, vendor = 750,  sec = 2.5, inter = true },
    ["Crimson Silk Vest"]           = { id = 7058,  qty = 1, vendor = 1650, sec = 4.5 },
    ["Crimson Silk Pantaloons"]     = { id = 7062,  qty = 1, vendor = 1950, sec = 5.0 },
    ["Black Mageweave Leggings"]    = { id = 9999,  qty = 1, vendor = 1650, sec = 4.5 },
    ["Black Mageweave Shoulders"]   = { id = 10028, qty = 1, vendor = 2150, sec = 5.0 },
    ["Bolt of Runecloth"]           = { id = 14048, qty = 1, vendor = 1250, sec = 2.5, inter = true },
    ["Red Mageweave Bag"]           = { id = 10050, qty = 1, vendor = 2000, sec = 4.5 },
    ["Runecloth Belt"]              = { id = 13856, qty = 1, vendor = 3100, sec = 5.0 },
    ["Runecloth Gloves"]            = { id = 13863, qty = 1, vendor = 3500, sec = 5.0 },
    ["Runecloth Bag"]               = { id = 14046, qty = 1, vendor = 3000, sec = 5.0 },
    ["Runecloth Headband"]          = { id = 13866, qty = 1, vendor = 4200, sec = 5.5 },

    -- Leatherworking
    ["Light Armor Kit"]             = { id = 2304,  qty = 1, vendor = 15,   sec = 2.0 },
    ["Light Leather"]               = { id = 2318,  qty = 1, vendor = 15,   sec = 1.5, inter = true },
    ["Handstitched Leather Cloak"]  = { id = 7276,  qty = 1, vendor = 42,   sec = 2.5 },
    ["Embossed Leather Gloves"]     = { id = 4239,  qty = 1, vendor = 115,  sec = 3.0 },
    ["Cured Light Hide"]            = { id = 4231,  qty = 1, vendor = 100,  sec = 2.0, inter = true },
    ["Fine Leather Belt"]           = { id = 4246,  qty = 1, vendor = 285,  sec = 3.5 },
    ["Cured Medium Hide"]           = { id = 4233,  qty = 1, vendor = 200,  sec = 2.5, inter = true },
    ["Dark Leather Boots"]          = { id = 2315,  qty = 1, vendor = 540,  sec = 4.0 },
    ["Dark Leather Belt"]           = { id = 4249,  qty = 1, vendor = 620,  sec = 4.0 },
    ["Hillman's Cloak"]             = { id = 3719,  qty = 1, vendor = 590,  sec = 4.0 },
    ["Medium Armor Kit"]            = { id = 2313,  qty = 1, vendor = 75,   sec = 2.5 },
    ["Heavy Armor Kit"]             = { id = 4265,  qty = 1, vendor = 200,  sec = 3.0 },
    ["Thick Armor Kit"]             = { id = 8173,  qty = 1, vendor = 450,  sec = 3.5 },
    ["Nightscape Tunic"]            = { id = 8175,  qty = 1, vendor = 1850, sec = 4.5 },
    ["Nightscape Headband"]         = { id = 8176,  qty = 1, vendor = 1650, sec = 4.5 },
    ["Rugged Armor Kit"]            = { id = 15564, qty = 1, vendor = 850,  sec = 4.0 },
    ["Wicked Leather Bracers"]      = { id = 15084, qty = 1, vendor = 2900, sec = 5.0 },
    ["Wicked Leather Headband"]     = { id = 15086, qty = 1, vendor = 3800, sec = 5.5 },
    ["Wicked Leather Belt"]         = { id = 15088, qty = 1, vendor = 4100, sec = 5.5 },
    ["Runic Leather Headband"]      = { id = 15094, qty = 1, vendor = 4400, sec = 5.5 },

    -- Alchemy
    ["Minor Healing Potion"]        = { id = 118,   qty = 1, vendor = 5,    sec = 2.0 },
    ["Elixir of Minor Force"]       = { id = 2457,  qty = 1, vendor = 10,   sec = 2.0 },
    ["Elixir of Minor Defense"]     = { id = 5997,  qty = 1, vendor = 12,   sec = 2.0 },
    ["Minor Mana Potion"]           = { id = 2455,  qty = 1, vendor = 15,   sec = 2.0 },
    ["Lesser Healing Potion"]       = { id = 858,   qty = 1, vendor = 25,   sec = 2.0 },
    ["Elixir of Minor Fortitude"]   = { id = 2458,  qty = 1, vendor = 25,   sec = 2.0 },
    ["Rage Potion"]                 = { id = 5631,  qty = 1, vendor = 30,   sec = 2.0 },
    ["Blackmouth Oil"]              = { id = 6370,  qty = 1, vendor = 25,   sec = 2.0 },
    ["Elixir of Wisdom"]            = { id = 3383,  qty = 1, vendor = 50,   sec = 2.0 },
    ["Elixir of Water Breathing"]   = { id = 5996,  qty = 1, vendor = 45,   sec = 2.0 },
    ["Healing Potion"]              = { id = 929,   qty = 1, vendor = 150,  sec = 2.0 },
    ["Lesser Mana Potion"]          = { id = 3385,  qty = 1, vendor = 120,  sec = 2.0 },
    ["Elixir of Lesser Agility"]    = { id = 3390,  qty = 1, vendor = 125,  sec = 2.0 },
    ["Fire Oil"]                    = { id = 6371,  qty = 1, vendor = 60,   sec = 2.0, inter = true },
    ["Elixir of Fire Power"]        = { id = 6373,  qty = 1, vendor = 200,  sec = 2.5 },
    ["Greater Healing Potion"]      = { id = 1710,  qty = 1, vendor = 125,  sec = 2.0 },
    ["Mana Potion"]                 = { id = 3827,  qty = 1, vendor = 240,  sec = 2.5 },
    ["Elixir of Agility"]           = { id = 8949,  qty = 1, vendor = 225,  sec = 2.5 },
    ["Nature Protection Potion"]    = { id = 6052,  qty = 1, vendor = 250,  sec = 2.5 },
    ["Elixir of Detect Demon"]      = { id = 9233,  qty = 1, vendor = 325,  sec = 2.5 },
    ["Elixir of Greater Intellect"] = { id = 9179,  qty = 1, vendor = 300,  sec = 2.5 },
    ["Stonescale Oil"]              = { id = 13423, qty = 1, vendor = 150,  sec = 2.5, inter = true },
    ["Elixir of Superior Defense"]  = { id = 13445, qty = 1, vendor = 500,  sec = 2.5 },
    ["Superior Mana Potion"]        = { id = 13443, qty = 1, vendor = 450,  sec = 2.5 },
    ["Major Healing Potion"]        = { id = 13446, qty = 1, vendor = 500,  sec = 2.5 },

    -- First Aid
    ["Linen Bandage"]               = { id = 1251,  qty = 1, vendor = 10,   sec = 1.5 },
    ["Heavy Linen Bandage"]         = { id = 2581,  qty = 1, vendor = 20,   sec = 1.5 },
    ["Wool Bandage"]                = { id = 3530,  qty = 1, vendor = 28,   sec = 1.5 },
    ["Anti-Venom"]                  = { id = 6452,  qty = 3, vendor = 15,   sec = 1.5 },
    ["Heavy Wool Bandage"]          = { id = 3531,  qty = 1, vendor = 57,   sec = 1.5 },
    ["Silk Bandage"]                = { id = 6450,  qty = 1, vendor = 100,  sec = 1.5 },
    ["Heavy Silk Bandage"]          = { id = 6451,  qty = 1, vendor = 200,  sec = 1.5 },
    ["Mageweave Bandage"]           = { id = 8544,  qty = 1, vendor = 250,  sec = 1.5 },
    ["Heavy Mageweave Bandage"]     = { id = 8545,  qty = 1, vendor = 500,  sec = 1.5 },
    ["Runecloth Bandage"]           = { id = 14529, qty = 1, vendor = 500,  sec = 1.5 },
    ["Heavy Runecloth Bandage"]     = { id = 14530, qty = 1, vendor = 1000, sec = 1.5 },

    -- Enchanting (enchants produce no vendorable item; wands/oils do)
    ["Runed Copper Rod"]            = { id = 6218,  qty = 1, vendor = 0,    sec = 3.0, tool = true },
    ["Runed Silver Rod"]            = { id = 6339,  qty = 1, vendor = 0,    sec = 3.0, tool = true },
    ["Runed Golden Rod"]            = { id = 11130, qty = 1, vendor = 0,    sec = 3.5, tool = true },
    ["Runed Truesilver Rod"]        = { id = 11145, qty = 1, vendor = 0,    sec = 4.0, tool = true },
    ["Runed Arcanite Rod"]          = { id = 16207, qty = 1, vendor = 0,    sec = 5.0, tool = true },
    ["Lesser Magic Wand"]           = { id = 11287, qty = 1, vendor = 145,  sec = 2.5 },
    ["Greater Magic Wand"]          = { id = 11288, qty = 1, vendor = 420,  sec = 3.0 },
    ["Minor Mana Oil"]              = { id = 20745, qty = 1, vendor = 125,  sec = 2.5 },
    ["Lesser Wizard Oil"]           = { id = 20746, qty = 1, vendor = 250,  sec = 2.5 },
    ["Lesser Mana Oil"]             = { id = 20747, qty = 1, vendor = 350,  sec = 2.5 },
    ["Wizard Oil"]                  = { id = 20750, qty = 1, vendor = 500,  sec = 3.0 },

    -- Cooking
    ["Brilliant Smallfish"]         = { id = 6290,  qty = 1, vendor = 1,    sec = 1.5 },
    ["Slitherskin Mackerel"]        = { id = 787,   qty = 1, vendor = 1,    sec = 1.5 },
    ["Charred Wolf Meat"]           = { id = 2679,  qty = 1, vendor = 2,    sec = 1.5 },
    ["Roasted Boar Meat"]           = { id = 2681,  qty = 1, vendor = 2,    sec = 1.5 },
    ["Smoked Bear Meat"]            = { id = 6890,  qty = 1, vendor = 8,    sec = 1.5 },
    ["Boiled Clams"]                = { id = 5525,  qty = 1, vendor = 12,   sec = 1.5 },
    ["Coyote Steak"]                = { id = 2684,  qty = 1, vendor = 12,   sec = 1.5 },
    ["Longjaw Mud Snapper"]         = { id = 4592,  qty = 1, vendor = 10,   sec = 1.5 },
    ["Rainbow Fin Albacore"]        = { id = 5095,  qty = 1, vendor = 15,   sec = 1.5 },
    ["Crab Cake"]                   = { id = 2683,  qty = 1, vendor = 25,   sec = 1.5 },
    ["Dry Pork Ribs"]               = { id = 2687,  qty = 1, vendor = 25,   sec = 1.5 },
    ["Bristle Whisker Catfish"]     = { id = 4593,  qty = 1, vendor = 25,   sec = 1.5 },
    ["Lean Wolf Steak"]             = { id = 12209, qty = 1, vendor = 65,   sec = 2.0 },
    ["Curiously Tasty Omelet"]      = { id = 3665,  qty = 1, vendor = 75,   sec = 2.0 },
    ["Goblin Deviled Clams"]        = { id = 5527,  qty = 1, vendor = 90,   sec = 2.0 },
    ["Roast Raptor"]                = { id = 12210, qty = 1, vendor = 125,  sec = 2.0 },
    ["Mithril Headed Trout"]        = { id = 8364,  qty = 1, vendor = 100,  sec = 2.0 },
    ["Spotted Yellowtail"]          = { id = 6887,  qty = 1, vendor = 160,  sec = 2.0 },
    ["Filet of Redgill"]            = { id = 13930, qty = 1, vendor = 175,  sec = 2.0 },
    ["Nightfin Soup"]               = { id = 13931, qty = 1, vendor = 200,  sec = 2.0 },
}

-- =========================
-- CRAFTED INTERMEDIATE -> RAW MATS EXPANSION (ALL 8 PROFESSIONS)
-- Prevents any route from telling players to "buy" crafted-only intermediates on the AH
-- =========================
local INTERMEDIATE_RAW_RECIPES = {
    -- Blacksmithing
    [3470]  = { name = "Rough Grinding Stone",   sec = 1.5, mats = { { id = 2835, name = "Rough Stone", qty = 2 } } },
    [3478]  = { name = "Coarse Grinding Stone",  sec = 1.5, mats = { { id = 2836, name = "Coarse Stone", qty = 2 } } },
    [3486]  = { name = "Heavy Grinding Stone",   sec = 2.0, mats = { { id = 2838, name = "Heavy Stone", qty = 3 } } },
    [7966]  = { name = "Solid Grinding Stone",   sec = 2.0, mats = { { id = 7912, name = "Solid Stone", qty = 4 } } },
    -- Engineering
    [4357]  = { name = "Rough Blasting Powder",  sec = 1.5, mats = { { id = 2835, name = "Rough Stone", qty = 1 } } },
    [4359]  = { name = "Handful of Copper Bolts",sec = 1.5, mats = { { id = 2840, name = "Copper Bar", qty = 1 } } },
    [4364]  = { name = "Coarse Blasting Powder", sec = 1.5, mats = { { id = 2836, name = "Coarse Stone", qty = 1 } } },
    [4371]  = { name = "Bronze Tube",            sec = 2.5, mats = { { id = 2841, name = "Bronze Bar", qty = 2 }, { id = 2880, name = "Weak Flux", qty = 1 } } },
    [4377]  = { name = "Heavy Blasting Powder",  sec = 2.0, mats = { { id = 2838, name = "Heavy Stone", qty = 1 } } },
    [4375]  = { name = "Whirring Bronze Gizmo",  sec = 2.5, mats = { { id = 2841, name = "Bronze Bar", qty = 2 }, { id = 2592, name = "Wool Cloth", qty = 1 } } },
    [4382]  = { name = "Bronze Framework",       sec = 3.0, mats = { { id = 2841, name = "Bronze Bar", qty = 2 }, { id = 2319, name = "Medium Leather", qty = 1 }, { id = 2592, name = "Wool Cloth", qty = 1 } } },
    [10505] = { name = "Solid Blasting Powder",  sec = 2.0, mats = { { id = 7912, name = "Solid Stone", qty = 2 } } },
    [10560] = { name = "Unstable Trigger",       sec = 3.0, mats = { { id = 3860, name = "Mithril Bar", qty = 1 }, { id = 4338, name = "Mageweave Cloth", qty = 1 }, { id = 10505, name = "Solid Blasting Powder", qty = 1 } } },
    [10561] = { name = "Mithril Casing",         sec = 3.0, mats = { { id = 3860, name = "Mithril Bar", qty = 3 } } },
    [15992] = { name = "Dense Blasting Powder",  sec = 2.0, mats = { { id = 12365, name = "Dense Stone", qty = 2 } } },
    [15994] = { name = "Thorium Widget",         sec = 3.0, mats = { { id = 12359, name = "Thorium Bar", qty = 3 }, { id = 14047, name = "Runecloth", qty = 1 } } },
    -- Tailoring
    [2996]  = { name = "Bolt of Linen Cloth",    sec = 1.5, mats = { { id = 2589, name = "Linen Cloth", qty = 2 } } },
    [2997]  = { name = "Bolt of Woolen Cloth",   sec = 2.0, mats = { { id = 2592, name = "Wool Cloth", qty = 3 } } },
    [4305]  = { name = "Bolt of Silk Cloth",     sec = 2.5, mats = { { id = 4306, name = "Silk Cloth", qty = 4 } } },
    [4339]  = { name = "Bolt of Mageweave",      sec = 2.5, mats = { { id = 4338, name = "Mageweave Cloth", qty = 5 } } },
    [14048] = { name = "Bolt of Runecloth",      sec = 2.5, mats = { { id = 14047, name = "Runecloth", qty = 5 } } },
    -- Leatherworking
    [4231]  = { name = "Cured Light Hide",       sec = 2.0, mats = { { id = 783, name = "Light Hide", qty = 1 }, { id = 4289, name = "Salt", qty = 1 } } },
    [4233]  = { name = "Cured Medium Hide",      sec = 2.5, mats = { { id = 4232, name = "Medium Hide", qty = 1 }, { id = 4289, name = "Salt", qty = 1 } } },
    [4236]  = { name = "Cured Heavy Hide",       sec = 2.5, mats = { { id = 4235, name = "Heavy Hide", qty = 1 }, { id = 4289, name = "Salt", qty = 3 } } },
    [4246]  = { name = "Fine Leather Belt",      sec = 3.5, mats = { { id = 2318, name = "Light Leather", qty = 6 }, { id = 2320, name = "Coarse Thread", qty = 2 } } },
    -- Alchemy
    [118]   = { name = "Minor Healing Potion",   sec = 2.0, mats = { { id = 2447, name = "Peacebloom", qty = 1 }, { id = 765, name = "Silverleaf", qty = 1 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    [6371]  = { name = "Fire Oil",               sec = 2.0, mats = { { id = 6359, name = "Firefin Snapper", qty = 2 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    [13423] = { name = "Stonescale Oil",         sec = 2.5, mats = { { id = 13422, name = "Stonescale Eel", qty = 1 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
}

-- =========================
-- MANDATORY PROFESSION TOOLS (Checked against bags/bank — NEVER skipped by optimizer!)
-- =========================
local MANDATORY_TOOLS = {
    ["Blacksmithing"] = {
        { id = 5956, name = "Blacksmith Hammer", reqSkill = 1, isVendorTool = true, source = "Blacksmithing / Trade Vendor (18c)" },
    },
    ["Engineering"] = {
        { id = 5956,  name = "Blacksmith Hammer",       reqSkill = 1,   isVendorTool = true, source = "Trade / Engineering Supplies Vendor (18c)" },
        { id = 6219,  name = "Arclight Spanner",        reqSkill = 50,  source = "ENG Trainer (Required tool — keep in bags!)", mats = { { id = 2840, name = "Copper Bar", qty = 6 } } },
        { id = 10498, name = "Gyromatic Micro-Adjustor",reqSkill = 175, source = "ENG Expert Trainer (Required tool — keep in bags!)", mats = { { id = 3859, name = "Steel Bar", qty = 4 } } },
    },
    ["Enchanting"] = {
        { id = 6218,  name = "Runed Copper Rod",        reqSkill = 1,   source = "ENCH Trainer (Required rod — keep in bags!)", mats = { { id = 6217, name = "Copper Rod", qty = 1 }, { id = 247786, name = "Mote of Magic", qty = 1 } } },
        { id = 6339,  name = "Runed Silver Rod",        reqSkill = 100, source = "ENCH Journeyman Trainer (Required rod — keep in bags!)", mats = { { id = 6338, name = "Silver Rod", qty = 1 }, { id = 10940, name = "Strange Dust", qty = 3 }, { id = 10938, name = "Lesser Magic Essence", qty = 4 }, { id = 1210, name = "Shadowgem", qty = 1 } } },
        { id = 11130, name = "Runed Golden Rod",        reqSkill = 150, source = "ENCH Expert Trainer (Required rod — keep in bags!)", mats = { { id = 11128, name = "Golden Rod", qty = 1 }, { id = 5500, name = "Iridescent Pearl", qty = 1 }, { id = 11082, name = "Greater Astral Essence", qty = 1 }, { id = 11083, name = "Soul Dust", qty = 1 } } },
        { id = 11145, name = "Runed Truesilver Rod",    reqSkill = 200, source = "ENCH Expert Trainer (Required rod — keep in bags!)", mats = { { id = 11144, name = "Truesilver Rod", qty = 1 }, { id = 7971, name = "Black Pearl", qty = 1 }, { id = 11135, name = "Greater Mystic Essence", qty = 1 }, { id = 11137, name = "Vision Dust", qty = 1 } } },
        { id = 16207, name = "Runed Arcanite Rod",      reqSkill = 290, source = "Vendor BoP: Lorelae Wintersong (Moonglade — keep in bags!)", mats = { { id = 16206, name = "Arcanite Rod", qty = 1 }, { id = 13926, name = "Golden Pearl", qty = 1 }, { id = 16204, name = "Illusion Dust", qty = 10 }, { id = 16203, name = "Greater Eternal Essence", qty = 4 }, { id = 14343, name = "Small Brilliant Shard", qty = 4 }, { id = 14344, name = "Large Brilliant Shard", qty = 2 } } },
    },
}

-- =========================
-- EXTRA 1-150 LEGACY SHORTCUT ALTERNATIVES
-- Evaluated ONLY in "Cheapest (AH Alt)" mode so players stopping at 150 can dodge expensive AH spikes
-- =========================
local LEGACY_150_ALTS = {
    ["Blacksmithing"] = {
        { min = 1,   max = 40,  name = "Rough Sharpening Stone",    qty = 53, source = "BS Trainer (Legacy 150 shortcut)", legacyAlt = true, mats = { { id = 2835, name = "Rough Stone", qty = 53 } } },
        { min = 25,  max = 55,  name = "Copper Bracers",            qty = 38, source = "BS Trainer (Alt: Copper over Stone)", legacyAlt = true, mats = { { id = 2840, name = "Copper Bar", qty = 76 } } },
        { min = 65,  max = 75,  name = "Coarse Sharpening Stone",   qty = 14, source = "BS Trainer (Legacy 150 shortcut)", legacyAlt = true, mats = { { id = 2836, name = "Coarse Stone", qty = 14 } } },
        { min = 75,  max = 95,  name = "Runed Copper Belt",         qty = 24, source = "BS Trainer (Alt: Copper over Bronze)", legacyAlt = true, mats = { { id = 2840, name = "Copper Bar", qty = 240 } } },
        { min = 95,  max = 115, name = "Rough Bronze Boots",        qty = 24, source = "BS Trainer (Legacy 150 shortcut)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 144 }, { id = 3470, name = "Rough Grinding Stone", qty = 144 } } },
        { min = 100, max = 125, name = "Patterned Bronze Bracers",  qty = 30, source = "BS Trainer (Skip Heavy Stone for 150!)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 150 }, { id = 3478, name = "Coarse Grinding Stone", qty = 60 } } },
        { min = 110, max = 126, name = "Rough Bronze Shoulders",    qty = 20, source = "BS Trainer (Alt: Shadowgem)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 100 }, { id = 1210, name = "Shadowgem", qty = 20 }, { id = 3478, name = "Coarse Grinding Stone", qty = 20 } } },
        { min = 125, max = 145, name = "Bronze Warhammer",          qty = 26, source = "BS Trainer (No Iron/Silver needed)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 208 }, { id = 3466, name = "Strong Flux", qty = 26 }, { id = 2319, name = "Medium Leather", qty = 26 } } },
        { min = 175, max = 195, name = "Solid Weightstone",         qty = 30, source = "BS Trainer (Cheap Stone shortcut to 225)", legacyAlt = true, mats = { { id = 7912, name = "Solid Stone", qty = 30 }, { id = 4306, name = "Silk Cloth", qty = 30 } } },
        { min = 225, max = 250, name = "Dense Weightstone",         qty = 36, source = "BS Trainer (Cheap Dense Stone shortcut to 300)", legacyAlt = true, mats = { { id = 12365, name = "Dense Stone", qty = 36 }, { id = 14047, name = "Runecloth", qty = 36 } } },
    },
    ["Engineering"] = {
        { min = 50,  max = 75,  name = "Copper Tube",               qty = 30, source = "ENG Trainer (Alt: No Linen/Bombs; Weak Flux = Vendor!)", legacyAlt = true, mats = { { id = 2840, name = "Copper Bar", qty = 60 }, { id = 2880, name = "Weak Flux", qty = 30 } } },
        { min = 105, max = 125, name = "Bronze Tube",               qty = 30, source = "ENG Trainer (Weak Flux = Vendor!)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 60 }, { id = 2880, name = "Weak Flux", qty = 30 } } },
        { min = 125, max = 140, name = "Heavy Blasting Powder",     qty = 24, source = "ENG Trainer (Fast Stone — keep for 150-300!)", legacyAlt = true, mats = { { id = 2838, name = "Heavy Stone", qty = 24 } } },
        { min = 145, max = 160, name = "Bronze Framework",          qty = 15, source = "ENG Trainer (100% orange 145-160 — keep for 150-300!)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 30 }, { id = 2319, name = "Medium Leather", qty = 15 }, { id = 2592, name = "Wool Cloth", qty = 15 } } },
        { min = 215, max = 235, name = "Mithril Frag Bomb",         qty = 24, source = "ENG Trainer (Alt: Mithril shortcut to 225/235)", legacyAlt = true, mats = { { id = 10561, name = "Mithril Casing", qty = 24 }, { id = 10560, name = "Unstable Trigger", qty = 24 }, { id = 10505, name = "Solid Blasting Powder", qty = 24 } } },
    },
    ["Tailoring"] = {
        { min = 30,  max = 55,  name = "Brown Linen Pants",         qty = 28, source = "TAILOR Trainer (High vendor sell-back)", legacyAlt = true, mats = { { id = 2996, name = "Bolt of Linen Cloth", qty = 56 }, { id = 2320, name = "Coarse Thread", qty = 28 } } },
        { min = 60,  max = 75,  name = "Reinforced Linen Cape",     qty = 22, source = "TAILOR Trainer (Extend Linen to 75)", legacyAlt = true, mats = { { id = 2996, name = "Bolt of Linen Cloth", qty = 44 }, { id = 2320, name = "Coarse Thread", qty = 66 } } },
        { min = 100, max = 115, name = "Gray Woolen Shirt",         qty = 18, source = "TAILOR Trainer (Alt: Wool over Silk)", legacyAlt = true, mats = { { id = 2997, name = "Bolt of Woolen Cloth", qty = 36 }, { id = 2321, name = "Fine Thread", qty = 18 }, { id = 4340, name = "Gray Dye", qty = 18 } } },
        { min = 125, max = 150, name = "Silk Headband",             qty = 30, source = "TAILOR Trainer (No Heavy Leather / Mageweave!)", legacyAlt = true, mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 90 }, { id = 2321, name = "Fine Thread", qty = 60 } } },
        { min = 260, max = 280, name = "Runecloth Gloves",          qty = 24, source = "Vendor Pattern (Alt to Runecloth Bag/Belt)", legacyAlt = true, mats = { { id = 14048, name = "Bolt of Runecloth", qty = 96 }, { id = 8170, name = "Rugged Leather", qty = 96 }, { id = 14341, name = "Rune Thread", qty = 24 } } },
        { min = 280, max = 300, name = "Runecloth Headband",        qty = 26, source = "Vendor Pattern (Clean Runecloth to 300)", legacyAlt = true, mats = { { id = 14048, name = "Bolt of Runecloth", qty = 104 }, { id = 14341, name = "Rune Thread", qty = 26 } } },
    },
    ["Leatherworking"] = {
        { min = 1,   max = 35,  name = "Light Armor Kit",           qty = 40, source = "LW Trainer (Fast 1-35)", legacyAlt = true, mats = { { id = 2318, name = "Light Leather", qty = 40 } } },
        { min = 35,  max = 55,  name = "Handstitched Leather Cloak",qty = 22, source = "LW Trainer (High vendor sell-back)", legacyAlt = true, mats = { { id = 2318, name = "Light Leather", qty = 44 }, { id = 2320, name = "Coarse Thread", qty = 22 } } },
        { min = 55,  max = 85,  name = "Embossed Leather Gloves",   qty = 36, source = "LW Trainer (Skip Hide curing)", legacyAlt = true, mats = { { id = 2318, name = "Light Leather", qty = 108 }, { id = 2320, name = "Coarse Thread", qty = 72 } } },
        { min = 85,  max = 105, name = "Fine Leather Belt",         qty = 24, source = "LW Trainer (High vendor sell-back)", legacyAlt = true, mats = { { id = 2318, name = "Light Leather", qty = 144 }, { id = 2320, name = "Coarse Thread", qty = 48 } } },
        { min = 100, max = 125, name = "Medium Armor Kit",          qty = 30, source = "LW Trainer (Simple Medium Leather)", legacyAlt = true, mats = { { id = 2319, name = "Medium Leather", qty = 120 }, { id = 2321, name = "Fine Thread", qty = 30 } } },
        { min = 115, max = 145, name = "Dark Leather Pants",        qty = 36, source = "LW Trainer (No Hides needed to 145)", legacyAlt = true, mats = { { id = 2319, name = "Medium Leather", qty = 432 }, { id = 4340, name = "Gray Dye", qty = 36 }, { id = 2321, name = "Fine Thread", qty = 36 } } },
        { min = 125, max = 150, name = "Dark Leather Belt",         qty = 30, source = "LW Trainer (High vendor sell-back to 150)", legacyAlt = true, mats = { { id = 4246, name = "Fine Leather Belt", qty = 30 }, { id = 4233, name = "Cured Medium Hide", qty = 30 }, { id = 2321, name = "Fine Thread", qty = 60 }, { id = 4340, name = "Gray Dye", qty = 30 } } },
        { min = 150, max = 180, name = "Heavy Armor Kit",           qty = 36, source = "LW Trainer (Simple Heavy Leather to 180)", legacyAlt = true, mats = { { id = 4234, name = "Heavy Leather", qty = 180 }, { id = 2321, name = "Fine Thread", qty = 36 } } },
        { min = 200, max = 225, name = "Thick Armor Kit",           qty = 30, source = "LW Trainer (Clean Thick Leather to 225)", legacyAlt = true, mats = { { id = 4304, name = "Thick Leather", qty = 150 }, { id = 4291, name = "Silken Thread", qty = 30 } } },
        { min = 205, max = 235, name = "Nightscape Tunic",          qty = 34, source = "LW Trainer (High vendor sell-back)", legacyAlt = true, mats = { { id = 4304, name = "Thick Leather", qty = 238 }, { id = 4291, name = "Silken Thread", qty = 68 } } },
        { min = 250, max = 265, name = "Rugged Armor Kit",          qty = 20, source = "LW Trainer (Simple Rugged Leather)", legacyAlt = true, mats = { { id = 8170, name = "Rugged Leather", qty = 100 } } },
    },
    ["Alchemy"] = {
        { min = 1,   max = 56,  name = "Minor Healing Potion",      qty = 62, source = "ALCH Trainer (Alt: Peacebloom + Silverleaf)", legacyAlt = true, mats = { { id = 2447, name = "Peacebloom", qty = 62 }, { id = 765, name = "Silverleaf", qty = 62 }, { id = 3371, name = "Empty Vial", qty = 62 } } },
        { min = 56,  max = 90,  name = "Lesser Healing Potion",     qty = 40, source = "ALCH Trainer (Reuses Minor Healing)", legacyAlt = true, mats = { { id = 118, name = "Minor Healing Potion", qty = 40 }, { id = 2450, name = "Briarthorn", qty = 40 } } },
        { min = 80,  max = 105, name = "Blackmouth Oil",            qty = 30, source = "ALCH Trainer (Alt: Cheap Fish Oil)", legacyAlt = true, mats = { { id = 6358, name = "Oily Blackmouth", qty = 60 }, { id = 3371, name = "Empty Vial", qty = 30 } } },
        { min = 110, max = 140, name = "Healing Potion",            qty = 36, source = "ALCH Trainer (Alt: Bruiseweed + Briarthorn)", legacyAlt = true, mats = { { id = 2453, name = "Bruiseweed", qty = 36 }, { id = 2450, name = "Briarthorn", qty = 36 }, { id = 3372, name = "Leaded Vial", qty = 36 } } },
        { min = 140, max = 155, name = "Elixir of Lesser Agility",  qty = 18, source = "ALCH Trainer (Alt: No Firefin Snapper)", legacyAlt = true, mats = { { id = 3355, name = "Wild Steelbloom", qty = 18 }, { id = 2452, name = "Swiftthistle", qty = 18 }, { id = 3372, name = "Leaded Vial", qty = 18 } } },
        { min = 155, max = 185, name = "Greater Healing Potion",    qty = 36, source = "ALCH Trainer (Alt: Liferoot + Kingsblood)", legacyAlt = true, mats = { { id = 3357, name = "Liferoot", qty = 36 }, { id = 3356, name = "Kingsblood", qty = 36 }, { id = 3372, name = "Leaded Vial", qty = 36 } } },
        { min = 185, max = 215, name = "Elixir of Agility",         qty = 36, source = "ALCH Trainer (Alt: Stranglekelp + Goldthorn)", legacyAlt = true, mats = { { id = 3820, name = "Stranglekelp", qty = 36 }, { id = 3821, name = "Goldthorn", qty = 36 }, { id = 3372, name = "Leaded Vial", qty = 36 } } },
        { min = 250, max = 275, name = "Elixir of Detect Demon",    qty = 30, source = "ALCH Trainer (Alt: Gromsblood to 275)", legacyAlt = true, mats = { { id = 8846, name = "Gromsblood", qty = 60 }, { id = 8925, name = "Crystal Vial", qty = 30 } } },
    },
    ["Enchanting"] = {
        { min = 10,  max = 45,  name = "Lesser Magic Wand",         qty = 42, source = "ENCH Trainer (Vendor sell-back wands!)", legacyAlt = true, mats = { { id = 4470, name = "Simple Wood", qty = 42 }, { id = 10938, name = "Lesser Magic Essence", qty = 42 } } },
        { min = 70,  max = 105, name = "Greater Magic Wand",        qty = 42, source = "ENCH Trainer (High vendor payback 70-105)", legacyAlt = true, mats = { { id = 4470, name = "Simple Wood", qty = 42 }, { id = 10939, name = "Greater Magic Essence", qty = 42 } } },
    },
    ["Cooking"] = {
        { min = 1,   max = 45,  name = "Charred Wolf Meat",         qty = 50, source = "COOK Trainer (Non-fish meat route)", legacyAlt = true, mats = { { id = 2672, name = "Stringy Wolf Meat", qty = 50 } } },
        { min = 1,   max = 45,  name = "Roasted Boar Meat",         qty = 50, source = "COOK Trainer (Non-fish meat route)", legacyAlt = true, mats = { { id = 769, name = "Chunk of Boar Meat", qty = 50 } } },
        { min = 45,  max = 85,  name = "Smoked Bear Meat",          qty = 45, source = "COOK Vendor (Non-fish meat route)", legacyAlt = true, mats = { { id = 3173, name = "Bear Meat", qty = 45 } } },
        { min = 50,  max = 90,  name = "Boiled Clams",              qty = 45, source = "COOK Trainer (Clam Meat + Water)", legacyAlt = true, mats = { { id = 5503, name = "Clam Meat", qty = 45 }, { id = 159, name = "Refreshing Spring Water", qty = 45 } } },
        { min = 80,  max = 120, name = "Dry Pork Ribs",             qty = 45, source = "COOK Trainer (Non-fish meat route)", legacyAlt = true, mats = { { id = 2677, name = "Boar Ribs", qty = 45 }, { id = 2678, name = "Mild Spices", qty = 45 } } },
        { min = 125, max = 150, name = "Lean Wolf Steak",           qty = 32, source = "COOK Vendor (Non-fish meat to 150)", legacyAlt = true, mats = { { id = 1015, name = "Lean Wolf Flank", qty = 32 }, { id = 2678, name = "Mild Spices", qty = 32 } } },
        { min = 130, max = 150, name = "Curiously Tasty Omelet",    qty = 24, source = "COOK Vendor (Raptor Egg to 150)", legacyAlt = true, mats = { { id = 3685, name = "Raptor Egg", qty = 24 }, { id = 2692, name = "Hot Spices", qty = 24 } } },
    },
    ["First Aid"] = {
        { min = 80,  max = 115, name = "Anti-Venom",                qty = 40, source = "FA Trainer (Alt: Venom Sacs over Wool)", legacyAlt = true, mats = { { id = 1475, name = "Small Venom Sac", qty = 40 } } },
    },
}

-- =========================
-- STATE
-- =========================
local selectedProf = "Blacksmithing"
local legacyTarget = 150       -- 150 | 225 | 300 (WoW Forever Legacy Point milestones)
local fromSkill = 1
local toSkill = 150
local priceMode = "market"     -- "market" | "min"
local routeMode = "standard"   -- "standard" (tried-and-true default) | "cheapest" (AH-optimized alt)
local subtractOwned = true     -- default ON so players never re-buy mats already in bags/bank!
local viewMode = "DETAIL"      -- "DETAIL" | "COMPARE"

local hostPanel, detailContainer, compareContainer
local profChips, presetBtns, legacyTierBtns, routeRows, shopRows, compareRows = {}, {}, {}, {}, {}, {}
local fromBox, toBox, modeCheapBtn, modeStdBtn, priceMktBtn, priceMinBtn, ownedCB, compareToggleBtn
local kpiNetText, kpiSubText, kpiCraftsText, kpiTimeText, kpiStepsText, kpiSourceText
local routeHeaderText, shopHeaderText, sendExactBtn, sendSafeBtn
local cmpTitleText, cmpSkillColText
local lastPlan = nil

local function CountLegacyPoints(skill)
    skill = tonumber(skill) or 0
    if skill >= 300 then return 3
    elseif skill >= 225 then return 2
    elseif skill >= 150 then return 1
    end
    return 0
end

local function NextLegacyMilestone(skill)
    skill = tonumber(skill) or 0
    if skill < 150 then return 150
    elseif skill < 225 then return 225
    else return 300 end
end

-- =========================
-- HELPERS & PATH SOLVER
-- =========================
local function CleanStepBaseName(name)
    local s = strtrim(name or "")
    s = s:gsub("%s*%([^%)]*%)$", "")
    return strtrim(s)
end

local function GetStepMeta(step)
    local exact = STEP_OUTPUT_META[step.name]
    if exact then return exact end
    return STEP_OUTPUT_META[CleanStepBaseName(step.name)]
end

local function IsAltGuideStep(step)
    if step.legacyAlt then return true end
    local ln = string.lower(step.name or "")
    if ln:find("(alt", 1, true) or ln:find("alt:", 1, true) or ln:find("no plans", 1, true) or ln:find("no silver", 1, true) or ln:find("for thorium", 1, true) then
        return true
    end
    return false
end

local function GetOutputVendorUnitValue(meta)
    if not meta then return 0 end
    local live = meta.id and ns:SafeGetItemSellPrice(meta.id) or 0
    if live and live > 0 then
        return live * (meta.qty or 1)
    end
    if meta.id then ns:RequestItemData(meta.id) end
    return (meta.vendor or 0) * (meta.qty or 1)
end

local function FormatMinutes(totalSec)
    local mins = math.max(1, math.floor((totalSec or 0) / 60 + 0.5))
    if mins >= 60 then
        return string.format("about %dh %dm", math.floor(mins / 60), mins % 60)
    end
    return string.format("about %d min", mins)
end

-- Scale a step's quantities when slicing [sMin, sMax] to [subFrom, subTo]
-- If useSkillQty is true and step.skillQty exists, scales from skill-up qty (not stockpiled qty)
local function ScaleStepForRange(step, subFrom, subTo, useSkillQty)
    local fullSpan = math.max(1, (step.max or 1) - (step.min or 0))
    local useSpan = math.max(1, subTo - subFrom)
    local ratio = math.min(1, useSpan / fullSpan)
    local baseQty = (useSkillQty and step.skillQty) or step.qty or 1
    local scaledQty = math.max(1, math.ceil(baseQty * ratio))
    local mats = {}
    for _, m in ipairs(step.mats or {}) do
        local perCraft = (m.qty or 1) / math.max(1, step.qty or 1)
        local mQty = math.max(1, math.ceil(perCraft * scaledQty))
        table.insert(mats, { id = m.id, name = m.name, qty = mQty })
    end
    return {
        min = subFrom,
        max = subTo,
        origMin = step.min,
        origMax = step.max,
        origStep = step,
        name = step.name,
        source = step.source,
        qty = scaledQty,
        mats = mats,
        legacyAlt = step.legacyAlt,
        isAlt = IsAltGuideStep(step),
        meta = GetStepMeta(step),
    }
end

-- Compute the true raw-material cost of 1 unit of itemID (expanding crafted intermediates recursively)
local function EstimateEffectiveUnitCost(itemID, pMode, depth)
    depth = depth or 0
    local inter = INTERMEDIATE_RAW_RECIPES[itemID]
    if inter and depth < 4 then
        local total, miss = 0, 0
        for _, rm in ipairs(inter.mats) do
            local rp, rMiss = EstimateEffectiveUnitCost(rm.id, pMode, depth + 1)
            total = total + (rp * (rm.qty or 1))
            miss = miss + rMiss
        end
        return total, miss
    end
    local p = ns:GetReagentPrice(itemID, pMode)
    if p and p > 0 then return p, 0 end
    -- Unpriced AH reagent fallback
    return 400, 1
end

-- Estimate standalone net cost of one scaled step (used by the DP shortest-path optimizer)
local function EstimateStepStandaloneCost(scaled, pMode)
    local gross = 0
    local missing = 0
    for _, m in ipairs(scaled.mats) do
        local uCost, mMiss = EstimateEffectiveUnitCost(m.id, pMode, 0)
        gross = gross + (uCost * (m.qty or 1))
        missing = missing + mMiss
    end
    local vendorBack = 0
    if scaled.meta and not scaled.meta.inter and not scaled.meta.tool then
        vendorBack = GetOutputVendorUnitValue(scaled.meta) * scaled.qty
    end
    return math.max(0, gross - vendorBack), gross, vendorBack, missing
end

-- Estimate profession rank unlock + recipe trainer fees crossed in (fromS, toS]
local function EstimateTrainerCosts(profName, fromS, toS, steps)
    local rankFee = 0
    local myProfs = ns:GetMyProfessions()
    local curMax = myProfs[profName] and myProfs[profName].max or 0
    local isSecondaryBook = (profName == "Cooking" or profName == "First Aid")
    local jmThreshold = isSecondaryBook and 50 or 75

    if fromS <= 1 and curMax < 75 then
        rankFee = rankFee + 10 -- Apprentice (10c)
    end
    if toS > jmThreshold and fromS <= jmThreshold and curMax < 150 then
        rankFee = rankFee + 500 -- Journeyman (5s)
    end
    if not isSecondaryBook and toS > 150 and fromS <= 150 and curMax < 225 then
        rankFee = rankFee + 5000 -- Expert (50s; Cooking/FA use vendor books already in mats)
    end
    if not isSecondaryBook and toS > 225 and fromS <= 225 and curMax < 300 then
        rankFee = rankFee + 50000 -- Artisan (5g; Cooking/FA use quests)
    end

    -- Per-unique-recipe trainer estimate (Classic tier averages)
    local recipeFee = 0
    local seenRecipes = {}
    for _, st in ipairs(steps or {}) do
        if not st.isPrepCraft and not st.isVendorTool then
            local base = CleanStepBaseName(st.name)
            local srcL = string.lower(st.source or "")
            local isTrainer = srcL:find("trainer", 1, true) ~= nil
            if isTrainer and not seenRecipes[base] then
                seenRecipes[base] = true
                local sk = st.origMin or st.min or 1
                if sk < 75 then
                    recipeFee = recipeFee + 150   -- ~1s 50c Apprentice recipe
                elseif sk < 150 then
                    recipeFee = recipeFee + 400   -- ~4s Journeyman recipe
                elseif sk < 225 then
                    recipeFee = recipeFee + 1200  -- ~12s Expert recipe
                else
                    recipeFee = recipeFee + 3500  -- ~35s Artisan recipe
                end
            end
        end
    end
    return rankFee + recipeFee, rankFee, recipeFee
end

-- Gather candidate steps for a profession in [fromS, toS]
local function CollectCandidateSteps(profName, includeAlts)
    local guides = ns.CRAFTING_GUIDES or {}
    local raw = guides[profName] or {}
    local out = {}
    for _, step in ipairs(raw) do
        if not step.reqMaxSkill and step.max and step.min and step.max > step.min and step.mats and #step.mats > 0 then
            if includeAlts or not IsAltGuideStep(step) then
                table.insert(out, step)
            end
        end
    end
    if includeAlts and LEGACY_150_ALTS[profName] then
        for _, step in ipairs(LEGACY_150_ALTS[profName]) do
            table.insert(out, step)
        end
    end
    return out
end

-- Check which intermediate itemIDs are consumed by ANY step above skill toS in the full 1-300 guide
local function BuildUsedAfterRangeMap(profName, toS)
    local map = {}
    if toS >= 300 then return map end
    local guides = ns.CRAFTING_GUIDES or {}
    for _, step in ipairs(guides[profName] or {}) do
        if (step.min or 0) >= toS then
            for _, m in ipairs(step.mats or {}) do
                if m.id and INTERMEDIATE_RAW_RECIPES[m.id] then
                    map[m.id] = true
                end
            end
        end
    end
    return map
end

-- Solve the route [fromS -> toS] and compute exact netted Shopping List + Cost Breakdown
local function BuildLevelingPlan(profName, fromS, toS, opts)
    opts = opts or {}
    local pMode = opts.priceMode or priceMode
    local rMode = opts.routeMode or routeMode
    local subOwned = (opts.subtractOwned ~= nil) and opts.subtractOwned or subtractOwned

    fromS = math.max(1, math.min(299, math.floor(tonumber(fromS) or 1)))
    toS   = math.max(fromS, math.min(300, math.floor(tonumber(toS) or 150)))

    if fromS >= toS then
        return {
            profName = profName, fromSkill = fromS, toSkill = toS,
            steps = {}, ahItems = {}, vendorItems = {},
            grossCost = 0, matsCost = 0, trainerCost = 0, trainerRankFee = 0, trainerRecipeFee = 0,
            ahCost = 0, vendorBuyCost = 0, vendorBack = 0, netCost = 0,
            totalCrafts = 0, totalSec = 0, missingCount = 0, ownedCount = 0, alreadyDone = true,
        }
    end

    local chosenSteps = {}

    if rMode == "standard" then
        local cands = CollectCandidateSteps(profName, false)
        local cur = fromS
        for _, step in ipairs(cands) do
            if cur >= toS then break end
            if step.max > cur and step.min <= cur then
                local nextS = math.min(toS, step.max)
                table.insert(chosenSteps, ScaleStepForRange(step, cur, nextS, false))
                cur = nextS
            end
        end
        -- Fallback gap filler if standard list had a small overlap gap
        if cur < toS then
            for _, step in ipairs(cands) do
                if step.max > cur and step.min < toS then
                    local nextS = math.min(toS, step.max)
                    if nextS > cur then
                        table.insert(chosenSteps, ScaleStepForRange(step, cur, nextS, false))
                        cur = nextS
                    end
                end
            end
        end
    else
        -- Dynamic Programming shortest-path solver over integer skill points [fromS .. toS]
        local cands = CollectCandidateSteps(profName, true)
        local dpCost = {}
        local dpPrev = {}
        local dpStep = {}
        dpCost[fromS] = 0

        for s = fromS, toS - 1 do
            local baseCost = dpCost[s]
            if baseCost then
                for _, step in ipairs(cands) do
                    if s >= step.min and step.max > s then
                        local targets = { math.min(toS, step.max) }
                        for _, other in ipairs(cands) do
                            if other.min > s and other.min < math.min(toS, step.max) then
                                table.insert(targets, other.min)
                            end
                        end
                        for _, nxt in ipairs(targets) do
                            local scaled = ScaleStepForRange(step, s, nxt, true)
                            local stepNet = EstimateStepStandaloneCost(scaled, pMode)
                            local candTotal = baseCost + stepNet
                            if not dpCost[nxt] or candTotal < dpCost[nxt] then
                                dpCost[nxt] = candTotal
                                dpPrev[nxt] = s
                                dpStep[nxt] = scaled
                            end
                        end
                    end
                end
            end
        end

        local endS = toS
        while endS > fromS and not dpCost[endS] do
            endS = endS - 1
        end
        local rev = {}
        local cur = endS
        while cur and cur > fromS and dpStep[cur] do
            table.insert(rev, dpStep[cur])
            cur = dpPrev[cur]
        end
        for i = #rev, 1, -1 do
            table.insert(chosenSteps, rev[i])
        end
    end

    -- Check which outputs are consumed by LATER steps in chosenSteps
    local function CountConsumedLater(stepList)
        local consumed = {}
        for idx, st in ipairs(stepList) do
            if st.meta and st.meta.id then
                local needLater = 0
                for j = idx + 1, #stepList do
                    for _, m in ipairs(stepList[j].mats or {}) do
                        if m.id == st.meta.id then
                            needLater = needLater + (m.qty or 0)
                        end
                    end
                end
                consumed[idx] = needLater
            end
        end
        return consumed
    end

    -- Fix #3: In Cheapest mode, if an intermediate IS consumed later in chosenSteps, ensure full qty;
    -- if NOT consumed later and step has skillQty, keep trimmed skillQty so we don't over-craft!
    local consumedMap = CountConsumedLater(chosenSteps)
    if rMode == "cheapest" then
        for idx, st in ipairs(chosenSteps) do
            if st.origStep and st.origStep.skillQty and (consumedMap[idx] or 0) > 0 then
                chosenSteps[idx] = ScaleStepForRange(st.origStep, st.min, st.max, false)
            end
        end
    end

    -- Fix #8: Force-include any missing MANDATORY profession tools (checked against bags/bank!)
    local requiredVendorTools = {}
    local tools = MANDATORY_TOOLS[profName]
    if tools then
        for _, tool in ipairs(tools) do
            if tool.reqSkill <= toS then
                local ownsTool = ns:SafeGetItemCount(tool.id, true) > 0
                local alreadyInRoute = false
                for _, st in ipairs(chosenSteps) do
                    if st.meta and st.meta.id == tool.id then
                        alreadyInRoute = true
                        st.isRequiredTool = true
                        break
                    end
                end
                if not ownsTool and not alreadyInRoute then
                    if tool.isVendorTool then
                        table.insert(requiredVendorTools, tool)
                    elseif tool.mats and #tool.mats > 0 then
                        local toolStep = {
                            min = math.max(fromS, tool.reqSkill),
                            max = math.max(fromS, tool.reqSkill),
                            origMin = tool.reqSkill,
                            origMax = tool.reqSkill,
                            name = tool.name,
                            source = tool.source,
                            qty = 1,
                            mats = tool.mats,
                            isRequiredTool = true,
                            meta = STEP_OUTPUT_META[tool.name] or { id = tool.id, qty = 1, vendor = 0, sec = 3.0, tool = true },
                        }
                        -- Insert right before the first step at or above tool.reqSkill
                        local insertPos = #chosenSteps + 1
                        for idx, st in ipairs(chosenSteps) do
                            if (st.min or 0) >= tool.reqSkill then
                                insertPos = idx
                                break
                            end
                        end
                        table.insert(chosenSteps, insertPos, toolStep)
                    end
                end
            end
        end
    end

    -- Fix #9: Expand any unproduced crafted intermediates into [Prep Craft] steps + raw base mats!
    -- Simulate production pool forward so NO step ever asks to "buy" an uncrafted intermediate on AH
    local expandedSteps = {}
    local simPool = {}
    local function EnsureIntermediateProduced(itemID, missingQty, atSkill, depth)
        if missingQty <= 0 or depth > 3 then return end
        local rec = INTERMEDIATE_RAW_RECIPES[itemID]
        if not rec then return end
        -- First ensure any sub-intermediates (e.g., Solid Blasting Powder inside Unstable Trigger)
        local subMats = {}
        for _, rm in ipairs(rec.mats) do
            local needSub = (rm.qty or 1) * missingQty
            if INTERMEDIATE_RAW_RECIPES[rm.id] then
                local availSub = simPool[rm.id] or 0
                if subOwned then availSub = availSub + ns:SafeGetItemCount(rm.id, true) end
                if availSub < needSub then
                    EnsureIntermediateProduced(rm.id, needSub - availSub, atSkill, depth + 1)
                end
            end
            table.insert(subMats, { id = rm.id, name = rm.name, qty = needSub })
        end
        table.insert(expandedSteps, {
            min = atSkill,
            max = atSkill,
            origMin = atSkill,
            origMax = atSkill,
            name = rec.name,
            source = "Prep craft (from raw mats — used by next step)",
            qty = missingQty,
            mats = subMats,
            isPrepCraft = true,
            meta = STEP_OUTPUT_META[rec.name] or { id = itemID, qty = 1, vendor = 0, sec = rec.sec or 2.0, inter = true },
        })
        simPool[itemID] = (simPool[itemID] or 0) + missingQty
    end

    for _, st in ipairs(chosenSteps) do
        for _, m in ipairs(st.mats or {}) do
            if INTERMEDIATE_RAW_RECIPES[m.id] then
                local needQty = m.qty or 1
                local avail = simPool[m.id] or 0
                if subOwned then avail = avail + ns:SafeGetItemCount(m.id, true) end
                if avail < needQty then
                    EnsureIntermediateProduced(m.id, needQty - avail, st.min or fromS, 0)
                end
                local take = math.min(needQty, simPool[m.id] or 0)
                simPool[m.id] = (simPool[m.id] or 0) - take
            end
        end
        table.insert(expandedSteps, st)
        if st.meta and st.meta.id and st.meta.inter then
            simPool[st.meta.id] = (simPool[st.meta.id] or 0) + ((st.meta.qty or 1) * (st.qty or 1))
        end
    end
    chosenSteps = expandedSteps

    -- Recompute consumed-later counts & post-range reuse (e.g. 150-300) for honest badges & sell-back!
    consumedMap = CountConsumedLater(chosenSteps)
    local usedAfterRange = BuildUsedAfterRangeMap(profName, toS)

    -- Now simulate execution in order so crafted intermediates are netted out cleanly (no double-counting!)
    local producedPool = {}  -- [itemID] = qty crafted by earlier steps in this range
    local rawNeeded = {}     -- [itemID] = { id, name, qty, isRequiredTool }
    local rawOrder = {}
    local totalCrafts = 0
    local totalSec = 0

    -- Add any missing mandatory vendor tools (e.g. Blacksmith Hammer) first
    for _, vt in ipairs(requiredVendorTools) do
        if not rawNeeded[vt.id] then
            rawNeeded[vt.id] = { id = vt.id, name = vt.name, qty = 1, isRequiredTool = true }
            table.insert(rawOrder, vt.id)
        end
    end

    for idx, st in ipairs(chosenSteps) do
        totalCrafts = totalCrafts + (st.qty or 0)
        local secEach = (st.meta and st.meta.sec) or 2.0
        st.estSec = secEach * (st.qty or 1)
        totalSec = totalSec + st.estSec

        local stepGross = 0
        for _, m in ipairs(st.mats or {}) do
            local needQty = m.qty or 1
            local fromPool = math.min(needQty, producedPool[m.id] or 0)
            if fromPool > 0 then
                producedPool[m.id] = producedPool[m.id] - fromPool
                needQty = needQty - fromPool
            end
            if needQty > 0 then
                if not rawNeeded[m.id] then
                    rawNeeded[m.id] = { id = m.id, name = m.name, qty = 0 }
                    table.insert(rawOrder, m.id)
                end
                rawNeeded[m.id].qty = rawNeeded[m.id].qty + needQty
                local uPrice = ns:GetReagentPrice(m.id, pMode) or 0
                stepGross = stepGross + (uPrice * needQty)
            end
        end

        st.stepGross = stepGross
        st.stepVendorBack = 0
        st.consumedLater = consumedMap[idx] or 0
        st.holdForHigherTier = false
        st.potentialVendorValue = 0

        if st.meta and st.meta.id then
            local outQty = (st.meta.qty or 1) * (st.qty or 1)
            local unitVend = GetOutputVendorUnitValue(st.meta)
            st.potentialVendorValue = unitVend * (st.qty or 1)
            if st.isRequiredTool or st.meta.tool then
                st.stepVendorBack = 0
            elseif st.consumedLater > 0 then
                producedPool[st.meta.id] = (producedPool[st.meta.id] or 0) + outQty
                st.stepVendorBack = 0
            elseif usedAfterRange[st.meta.id] then
                -- Bank for higher tier (e.g. 150-300); do NOT overstate vendor sell-back!
                st.holdForHigherTier = true
                st.stepVendorBack = 0
            else
                st.stepVendorBack = st.potentialVendorValue
            end
        end
        st.stepNet = math.max(0, st.stepGross - st.stepVendorBack)
    end

    -- Any leftover unconsumed intermediates that are NOT held for higher tiers still vendor back
    local leftoverInterVendor = 0
    for itemID, remQty in pairs(producedPool) do
        if remQty > 0 and not usedAfterRange[itemID] then
            local sp = ns:SafeGetItemSellPrice(itemID)
            if sp > 0 then leftoverInterVendor = leftoverInterVendor + (sp * remQty) end
        end
    end

    -- Build split Shopping List (Auction House vs Vendor) & totals with BOTH Vendor + AH prices
    local ahItems, vendorItems = {}, {}
    local ahCost, vendorBuyCost, missingCount, ownedCount = 0, 0, 0, 0
    for _, itemID in ipairs(rawOrder) do
        local rec = rawNeeded[itemID]
        local owned = ns:SafeGetItemCount(itemID, true)
        if owned > 0 then ownedCount = ownedCount + 1 end
        local buyQty = subOwned and math.max(0, rec.qty - owned) or rec.qty
        local safeQty = buyQty > 0 and (rec.isRequiredTool and buyQty or math.ceil(buyQty * 1.10)) or 0
        local pBreak = ns.GetReagentPriceBreakdown and ns:GetReagentPriceBreakdown(itemID, pMode) or nil
        local unitPrice = pBreak and pBreak.bestPrice or ns:GetReagentPrice(itemID, pMode)
        local isVendor = (pBreak and pBreak.isVendor) or (ns.VENDOR_BUY_PRICES and ns.VENDOR_BUY_PRICES[itemID] ~= nil)
        if not unitPrice then
            missingCount = missingCount + 1
            ns:RequestItemData(itemID)
        end
        local lineTotal = (unitPrice or 0) * buyQty
        local entry = {
            id = itemID,
            name = ns:SafeGetItemInfo(itemID) or rec.name or ("Item #" .. itemID),
            qty = buyQty,
            rawQty = rec.qty,
            safeQty = safeQty,
            owned = owned,
            unitPrice = unitPrice,
            vendorPrice = pBreak and pBreak.vendorPrice or nil,
            ahPrice = pBreak and pBreak.ahPrice or nil,
            limitedVendorPrice = pBreak and pBreak.limitedVendorPrice or nil,
            lineTotal = lineTotal,
            isVendor = isVendor,
            isRequiredTool = rec.isRequiredTool,
        }
        if isVendor then
            vendorBuyCost = vendorBuyCost + lineTotal
            table.insert(vendorItems, entry)
        else
            ahCost = ahCost + lineTotal
            table.insert(ahItems, entry)
        end
    end

    table.sort(ahItems, function(a, b)
        if a.lineTotal ~= b.lineTotal then return a.lineTotal > b.lineTotal end
        return a.name < b.name
    end)
    table.sort(vendorItems, function(a, b)
        if (a.isRequiredTool and 1 or 0) ~= (b.isRequiredTool and 1 or 0) then return a.isRequiredTool end
        if a.lineTotal ~= b.lineTotal then return a.lineTotal > b.lineTotal end
        return a.name < b.name
    end)

    local vendorBack = leftoverInterVendor
    for _, st in ipairs(chosenSteps) do
        vendorBack = vendorBack + (st.stepVendorBack or 0)
    end
    local trainerCost, trainerRankFee, trainerRecipeFee = EstimateTrainerCosts(profName, fromS, toS, chosenSteps)
    local matsCost = ahCost + vendorBuyCost
    local grossCost = matsCost + trainerCost
    local netCost = math.max(0, grossCost - vendorBack)

    return {
        profName = profName,
        fromSkill = fromS,
        toSkill = toS,
        steps = chosenSteps,
        ahItems = ahItems,
        vendorItems = vendorItems,
        matsCost = matsCost,
        trainerCost = trainerCost,
        trainerRankFee = trainerRankFee,
        trainerRecipeFee = trainerRecipeFee,
        grossCost = grossCost,
        ahCost = ahCost,
        vendorBuyCost = vendorBuyCost,
        vendorBack = vendorBack,
        netCost = netCost,
        totalCrafts = totalCrafts,
        totalSec = totalSec,
        missingCount = missingCount,
        ownedCount = ownedCount,
        alreadyDone = false,
    }
end

-- =========================
-- REFRESH UI
-- =========================
local RefreshLegacyUI

local function RefreshCompareAllView()
    if not compareContainer or not compareContainer:IsShown() then return end
    local myProfs = ns:GetMyProfessions()
    local target = legacyTarget or 150
    if cmpTitleText then
        cmpTitleText:SetText(string.format("Legacy Point Shortcuts: Cheapest Professions to %d", target))
    end
    if cmpSkillColText then
        cmpSkillColText:SetText("SKILL -> " .. target)
    end

    local rows = {}
    for _, pname in ipairs(ns.CRAFTING_ORDER or {}) do
        local pInfo = myProfs[pname]
        local cur = pInfo and pInfo.skill or 0
        local startAt = (cur > 0 and cur < target) and cur or 1
        local doneTarget = (cur >= target)
        local plan = BuildLevelingPlan(pname, doneTarget and target or startAt, target, {
            priceMode = priceMode,
            routeMode = routeMode,
            subtractOwned = subtractOwned,
        })
        table.insert(rows, {
            profName = pname,
            curSkill = cur,
            lpCount = CountLegacyPoints(cur),
            learned = pInfo ~= nil,
            doneTarget = doneTarget,
            startAt = startAt,
            target = target,
            plan = plan,
        })
    end

    table.sort(rows, function(a, b)
        if a.doneTarget ~= b.doneTarget then return not a.doneTarget end
        if a.plan.netCost ~= b.plan.netCost then return a.plan.netCost < b.plan.netCost end
        return a.profName < b.profName
    end)

    for _, r in ipairs(compareRows) do r:Hide() end
    local y = 0
    for i, item in ipairs(rows) do
        local row = compareRows[i]
        if not row then
            row = CreateFrame("Button", nil, compareContainer.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 40)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            compareRows[i] = row

            row.iconHolder = ns.UI:CreateFramedIcon(row, 26)
            row.iconHolder:SetPoint("LEFT", 10, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.name:SetPoint("LEFT", row.iconHolder, "RIGHT", 10, 0); row.name:SetWidth(155); row.name:SetJustifyH("LEFT")
            row.skill = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.skill:SetPoint("LEFT", 205, 0); row.skill:SetWidth(135); row.skill:SetJustifyH("LEFT")
            row.buy = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.buy:SetPoint("LEFT", 345, 0); row.buy:SetWidth(100); row.buy:SetJustifyH("RIGHT")
            row.back = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.back:SetPoint("LEFT", 455, 0); row.back:SetWidth(100); row.back:SetJustifyH("RIGHT")
            row.net = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            row.net:SetPoint("LEFT", 565, 0); row.net:SetWidth(120); row.net:SetJustifyH("RIGHT")
            row.crafts = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.crafts:SetPoint("LEFT", 695, 0); row.crafts:SetWidth(60); row.crafts:SetJustifyH("RIGHT")
            row.open = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.open:SetPoint("RIGHT", -12, 0); row.open:SetText("Plan >")

            row:SetScript("OnClick", function(self)
                if self._profName then
                    selectedProf = self._profName
                    fromSkill = self._startAt or 1
                    toSkill = self._target or legacyTarget or 150
                    viewMode = "DETAIL"
                    RefreshLegacyUI()
                end
            end)
            row:SetScript("OnEnter", function(self) ns.UI:SetBackdropColors(self, ns.UI.COLORS.hover, ns.UI.COLORS.gold) end)
            row:SetScript("OnLeave", function(self)
                ns.UI:SetBackdropColors(self, self._done and ns.UI.COLORS.active or ns.UI.COLORS.card, self._done and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
            end)
        end

        row._profName = item.profName
        row._startAt = item.startAt
        row._target = item.target
        row._done = item.doneTarget
        ns.UI:SetBackdropColors(row, item.doneTarget and ns.UI.COLORS.active or ns.UI.COLORS.card, item.doneTarget and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        row.iconHolder.tex:SetTexture((ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[item.profName]) or 134400)
        row.name:SetText(string.format("%s  |cff888888(%d/3 LP)|r", item.profName, item.lpCount))
        if item.doneTarget then
            row.skill:SetText(string.format("|cff44dd66%d (%d DONE!)|r", item.curSkill, item.target))
            row.buy:SetText("|cff44dd66--|r")
            row.back:SetText("|cff44dd66--|r")
            row.net:SetText("|cff44dd66Complete|r")
            row.crafts:SetText("0")
        else
            local rangeStr = item.learned and string.format("|cffe6c052%d -> %d|r", item.curSkill, item.target) or ("|cffaaaaaa1 -> " .. item.target .. " (New)|r")
            row.skill:SetText(rangeStr)
            row.buy:SetText(ns:FormatMoney(item.plan.grossCost))
            row.back:SetText("-" .. ns:FormatMoney(item.plan.vendorBack))
            local warn = item.plan.missingCount > 0 and " |cffff9933*|r" or ""
            row.net:SetText("|cffffd700~" .. ns:FormatMoney(item.plan.netCost) .. "|r" .. warn)
            row.crafts:SetText(tostring(item.plan.totalCrafts))
        end

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 44; row:Show()
    end
    compareContainer.scrollChild:SetHeight(math.max(y, 1))
end

RefreshLegacyUI = function()
    if not hostPanel or not hostPanel:IsShown() then return end

    local myProfs = ns:GetMyProfessions()

    -- Update profession selector chips
    for pname, chip in pairs(profChips) do
        local pInfo = myProfs[pname]
        local isSel = (viewMode == "DETAIL" and selectedProf == pname)
        ns.UI:SetBackdropColors(chip, isSel and ns.UI.COLORS.active or ns.UI.COLORS.card, isSel and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        local sk = pInfo and pInfo.skill or 0
        local badge = ""
        if sk >= 300 then badge = " |cff44dd66[300]|r"
        elseif sk >= 225 then badge = " |cff44dd66[225]|r"
        elseif sk >= 150 then badge = " |cff44dd66[150]|r"
        elseif sk > 0 then badge = " |cffe6c052(" .. sk .. ")|r"
        end
        chip.txt:SetText(pname .. badge)
        chip.txt:SetTextColor(isSel and 1 or 0.88, isSel and 0.86 or 0.86, isSel and 0.36 or 0.82)
    end

    -- Legacy Goal tier buttons (150 / 225 / 300)
    for tier, btn in pairs(legacyTierBtns) do
        local active = (legacyTarget == tier)
        ns.UI:SetBackdropColors(btn, active and ns.UI.COLORS.active or ns.UI.COLORS.card, active and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        btn.txt:SetTextColor(active and 1 or 0.85, active and 0.86 or 0.85, active and 0.36 or 0.85)
    end

    -- Compare All toggle styling
    if compareToggleBtn then
        local on = (viewMode == "COMPARE")
        ns.UI:SetBackdropColors(compareToggleBtn, on and ns.UI.COLORS.active or { 0.20, 0.16, 0.08, 0.95 }, on and ns.UI.COLORS.gold or { 0.78, 0.62, 0.25, 0.95 })
        compareToggleBtn.txt:SetTextColor(on and 1 or 0.95, on and 0.86 or 0.82, on and 0.36 or 0.45)
    end

    -- Route & Price toggles
    ns.UI:SetBackdropColors(modeStdBtn,   routeMode == "standard" and ns.UI.COLORS.active or ns.UI.COLORS.card, routeMode == "standard" and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    ns.UI:SetBackdropColors(modeCheapBtn, routeMode == "cheapest" and ns.UI.COLORS.active or ns.UI.COLORS.card, routeMode == "cheapest" and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    ns.UI:SetBackdropColors(priceMktBtn,  priceMode == "market"   and ns.UI.COLORS.active or ns.UI.COLORS.card, priceMode == "market"   and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    ns.UI:SetBackdropColors(priceMinBtn,  priceMode == "min"      and ns.UI.COLORS.active or ns.UI.COLORS.card, priceMode == "min"      and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    if ownedCB then
        if subtractOwned then
            ns.UI:SetBackdropColors(ownedCB, { 0.14, 0.28, 0.14, 0.96 }, { 0.35, 0.78, 0.40, 0.98 })
            ownedCB.txt:SetText("|cff44dd66[x]|r Subtract Bags/Bank")
        else
            ns.UI:SetBackdropColors(ownedCB, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            ownedCB.txt:SetText("|cff888888[ ]|r Subtract Bags/Bank")
        end
    end

    detailContainer:SetShown(viewMode == "DETAIL")
    compareContainer:SetShown(viewMode == "COMPARE")

    if viewMode == "COMPARE" then
        RefreshCompareAllView()
        return
    end

    -- Sync From/To input boxes without firing recursive loops
    if fromBox and not fromBox:HasFocus() then fromBox:SetText(tostring(fromSkill)) end
    if toBox and not toBox:HasFocus() then toBox:SetText(tostring(toSkill)) end

    local plan = BuildLevelingPlan(selectedProf, fromSkill, toSkill)
    lastPlan = plan

    -- KPI Summary Card
    if plan.alreadyDone then
        kpiNetText:SetText("|cff44dd66Already at or above target (" .. toSkill .. ")|r")
        kpiSubText:SetText("Select 225 or 300 above, or click 'Compare All' to check Legacy Point costs for other professions.")
    else
        kpiNetText:SetText("~ " .. ns:FormatMoney(plan.netCost))
        local warnStr = plan.missingCount > 0 and string.format("  |cffff9933(%d no AH)|r", plan.missingCount) or ""
        local trainerStr = (plan.trainerCost and plan.trainerCost > 0) and ("  •  Trainer: ~" .. ns:FormatMoney(plan.trainerCost)) or ""
        kpiSubText:SetText(string.format(
            "Mats: %s%s  •  Vendor back: -%s%s",
            ns:FormatMoney(plan.matsCost or plan.grossCost), trainerStr, ns:FormatMoney(plan.vendorBack), warnStr
        ))
    end
    kpiCraftsText:SetText("about " .. tostring(plan.totalCrafts))
    kpiTimeText:SetText(plan.totalCrafts > 0 and FormatMinutes(plan.totalSec) or "--")
    kpiStepsText:SetText(tostring(#plan.steps))
    kpiSourceText:SetText("AH: " .. ns:GetPriceSourceName())

    -- Left Panel: Route Steps
    routeHeaderText:SetText(string.format("Route: %s (%d to %d)  •  %s",
        selectedProf, plan.fromSkill, plan.toSkill, routeMode == "cheapest" and "|cff66bbffCheapest Alt|r" or "|cff44dd66Standard Guide|r"))

    for _, r in ipairs(routeRows) do r:Hide() end
    local y = 0
    for i, st in ipairs(plan.steps) do
        local row = routeRows[i]
        if not row then
            row = CreateFrame("Frame", nil, detailContainer.routeChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(412, 42)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            row:EnableMouse(true)
            row:SetScript("OnEnter", function(self)
                local s = self._step
                if not s then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                local hdr = (s.min == s.max) and string.format("%s (at skill %d)", s.name, s.min) or string.format("%s (%d -> %d)", s.name, s.min, s.max)
                GameTooltip:SetText(hdr, 1, 0.85, 0.35)
                GameTooltip:AddLine("Source: " .. (ns.GetFactionSource and ns.GetFactionSource(s.source) or (s.source or "")), 0.7, 0.85, 1.0, true)
                GameTooltip:AddLine(" ")
                for _, m in ipairs(s.mats or {}) do
                    local pb = ns.GetReagentPriceBreakdown and ns:GetReagentPriceBreakdown(m.id, priceMode) or nil
                    local owned = ns:SafeGetItemCount(m.id, true)
                    local pStr
                    if pb and pb.isVendor then
                        pStr = "|cff44ddffVendor: " .. ns:FormatMoney(pb.vendorPrice * m.qty) .. "|r"
                        if pb.ahPrice then
                            pStr = pStr .. " |cffaaaaaa(AH: " .. ns:FormatMoney(pb.ahPrice * m.qty) .. ")|r"
                        end
                    elseif pb and pb.bestPrice then
                        pStr = ns:FormatMoney(pb.bestPrice * m.qty)
                    else
                        pStr = "no AH data"
                    end
                    local ownStr = owned > 0 and ("  |cff44dd66[Have " .. owned .. "]|r") or ""
                    GameTooltip:AddLine(string.format("  • %dx %s — %s%s", m.qty, m.name, pStr, ownStr), 0.9, 0.9, 0.9)
                end
                if s.isRequiredTool then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine("Required crafting tool — keep in your bags!", 1, 0.82, 0.25)
                elseif s.consumedLater and s.consumedLater > 0 then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine(string.format("Keep at least %d — reused by a later step in this route.", s.consumedLater), 0.55, 0.75, 1.0)
                elseif s.holdForHigherTier then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine("Not used again in this range, but USED in higher tiers (150-300)!", 0.4, 0.9, 0.7)
                    if s.potentialVendorValue and s.potentialVendorValue > 0 then
                        GameTooltip:AddLine("If stopping permanently, vendors for: +" .. ns:FormatMoney(s.potentialVendorValue), 0.7, 0.7, 0.7)
                    end
                elseif s.stepVendorBack and s.stepVendorBack > 0 then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine("Safe to vendor for: +" .. ns:FormatMoney(s.stepVendorBack), 0.3, 0.9, 0.4)
                end
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            routeRows[i] = row

            row.iconHolder = ns.UI:CreateFramedIcon(row, 26)
            row.iconHolder:SetPoint("LEFT", 7, 0)
            row.title = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.title:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 7, 1); row.title:SetWidth(258); row.title:SetJustifyH("LEFT"); row.title:SetWordWrap(false)
            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.sub:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -3); row.sub:SetWidth(258); row.sub:SetJustifyH("LEFT"); row.sub:SetWordWrap(false)
            row.cost = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.cost:SetPoint("TOPRIGHT", -8, -7); row.cost:SetJustifyH("RIGHT")
            row.back = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.back:SetPoint("BOTTOMRIGHT", -8, 6); row.back:SetJustifyH("RIGHT")
        end

        row._step = st
        local iconTex = (st.meta and st.meta.id and ns:SafeGetItemIcon(st.meta.id))
            or (ns.GetRecipeIcon and ns:GetRecipeIcon(st.name, selectedProf, nil, st.mats[1] and st.mats[1].id))
            or (st.mats[1] and st.mats[1].id and ns:SafeGetItemIcon(st.mats[1].id))
            or 134400
        row.iconHolder.tex:SetTexture(iconTex)
        local tag = ""
        if st.isRequiredTool then
            tag = " |cffffcc33[Required Tool]|r"
        elseif st.isPrepCraft then
            tag = " |cff66bbff[Prep Craft]|r"
        elseif st.legacyAlt then
            tag = " |cff44dd66[Shortcut]|r"
        elseif st.isAlt then
            tag = " |cff66bbff[Alt]|r"
        end
        row.title:SetText(st.name .. tag)
        local rangeTxt = (st.min == st.max) and string.format("at %d", st.min) or string.format("%d to %d", st.min, st.max)
        row.sub:SetText(string.format("|cffe6c052%s|r  •  ~%d craft%s  •  %s", rangeTxt, st.qty, st.qty == 1 and "" or "s", FormatMinutes(st.estSec)))
        row.cost:SetText("~" .. ns:FormatMoney(st.stepNet))
        local backTxt = ""
        if st.isRequiredTool then
            backTxt = "|cffffcc33keep tool|r"
        elseif st.consumedLater and st.consumedLater > 0 then
            backTxt = string.format("|cff88aaffkeep %d (reused)|r", st.consumedLater)
        elseif st.holdForHigherTier then
            backTxt = string.format("|cff66ddaaHold %d+|r", plan.toSkill)
        elseif st.stepVendorBack and st.stepVendorBack > 0 then
            backTxt = "-" .. ns:FormatMoney(st.stepVendorBack) .. " vend"
        end
        row.back:SetText(backTxt)

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 45; row:Show()
    end
    detailContainer.routeChild:SetHeight(math.max(y, 1))

    -- Right Panel: Aggregated Shopping List (AH vs Vendor Split)
    local totalItemCount = #plan.ahItems + #plan.vendorItems
    local ownNote = (plan.ownedCount and plan.ownedCount > 0) and string.format(" |cff44dd66(%d in bags/bank)|r", plan.ownedCount) or ""
    shopHeaderText:SetText(string.format("Shopping List (%d)%s", totalItemCount, ownNote))
    sendExactBtn:SetShown(totalItemCount > 0)
    sendSafeBtn:SetShown(totalItemCount > 0)

    local flatShop = {}
    if #plan.vendorItems > 0 then
        table.insert(flatShop, { isHeader = true, isVendorHdr = true, label = "Vendor Reagents — DO NOT BUY ON AH!", total = plan.vendorBuyCost })
        for _, it in ipairs(plan.vendorItems) do table.insert(flatShop, it) end
    end
    if #plan.ahItems > 0 then
        table.insert(flatShop, { isHeader = true, label = "Auction House", total = plan.ahCost })
        for _, it in ipairs(plan.ahItems) do table.insert(flatShop, it) end
    end

    for _, r in ipairs(shopRows) do r:Hide() end
    local sy = 0
    for i, it in ipairs(flatShop) do
        local row = shopRows[i]
        if not row then
            row = CreateFrame("Frame", nil, detailContainer.shopChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(386, 26)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            row:EnableMouse(true)
            row:SetScript("OnEnter", function(self)
                local entry = self._shopEntry
                if self._itemID then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    pcall(GameTooltip.SetItemByID, GameTooltip, self._itemID)
                    if entry then
                        GameTooltip:AddLine(" ")
                        local haveClr = (entry.owned >= entry.rawQty) and "|cff44dd66" or "|cffffffff"
                        GameTooltip:AddLine(string.format("Bags + Bank: %s%d / %d needed|r  (Buy: %d)", haveClr, entry.owned or 0, entry.rawQty or entry.qty, entry.qty or 0), 0.9, 0.9, 0.9)
                        if entry.isVendor and entry.vendorPrice then
                            GameTooltip:AddLine("Vendor Price: " .. ns:FormatMoney(entry.vendorPrice) .. " each  (BUY FROM TRADE VENDOR!)", 0.25, 0.90, 1.0)
                            if entry.ahPrice then
                                local diff = entry.ahPrice - entry.vendorPrice
                                if diff > 0 then
                                    GameTooltip:AddLine(string.format("AH Price: %s each  |cffff5555(+%s markup — DO NOT BUY ON AH!)|r", ns:FormatMoney(entry.ahPrice), ns:FormatMoney(diff)), 1.0, 0.6, 0.4)
                                else
                                    GameTooltip:AddLine(string.format("AH Price: %s each  |cff44dd66(Cheaper than vendor right now!)|r", ns:FormatMoney(entry.ahPrice)), 0.4, 0.95, 0.5)
                                end
                            else
                                GameTooltip:AddLine("AH Price: no scan (always check trade/profession vendor first!)", 0.7, 0.7, 0.7)
                            end
                        else
                            if entry.ahPrice then
                                GameTooltip:AddLine("AH Price: " .. ns:FormatMoney(entry.ahPrice) .. " each", 0.9, 0.85, 0.55)
                            end
                            if entry.limitedVendorPrice then
                                GameTooltip:AddLine("Tip: Trade vendors occasionally stock limited qty for " .. ns:FormatMoney(entry.limitedVendorPrice) .. " ea.", 0.5, 0.9, 0.75, true)
                            end
                        end
                    end
                    GameTooltip:Show()
                end
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            shopRows[i] = row

            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 6, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("LEFT", 26, 0); row.name:SetWidth(160); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.qty = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.qty:SetPoint("LEFT", 188, 0); row.qty:SetWidth(38); row.qty:SetJustifyH("RIGHT")
            row.safe = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.safe:SetPoint("LEFT", 228, 0); row.safe:SetWidth(38); row.safe:SetJustifyH("RIGHT")
            row.total = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.total:SetPoint("RIGHT", -6, 0); row.total:SetWidth(110); row.total:SetJustifyH("RIGHT")
        end

        if it.isHeader then
            row._itemID = nil
            row._shopEntry = nil
            if it.isVendorHdr then
                ns.UI:SetBackdropColors(row, { 0.08, 0.19, 0.24, 0.96 }, { 0.28, 0.78, 0.95, 0.95 })
                row.name:SetText("|cff44ddff" .. it.label .. "|r")
            else
                ns.UI:SetBackdropColors(row, ns.UI.COLORS.active, ns.UI.COLORS.gold)
                row.name:SetText("|cffe6c052" .. it.label .. "|r")
            end
            row.icon:Hide()
            row.name:ClearAllPoints(); row.name:SetPoint("LEFT", 8, 0); row.name:SetWidth(255)
            row.qty:SetText("")
            row.safe:SetText("")
            row.total:SetText(ns:FormatMoney(it.total))
            row:SetHeight(22)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -sy)
            sy = sy + 25; row:Show()
        else
            row._itemID = it.id
            row._shopEntry = it
            ns.UI:SetBackdropColors(row, ns.UI.COLORS.card, it.isVendor and { 0.22, 0.55, 0.72, 0.85 } or ns.UI.COLORS.borderSoft)
            row.icon:Show(); row.icon:SetTexture(ns:SafeGetItemIcon(it.id))
            row.name:ClearAllPoints(); row.name:SetPoint("LEFT", 26, 0); row.name:SetWidth(160)
            local prefix = it.isRequiredTool and "|cffffcc33[Tool]|r " or (it.isVendor and "|cff44ddff[V]|r " or "")
            local ownSuffix = (it.owned and it.owned > 0) and string.format(" |cff44dd66(%d)|r", it.owned) or ""
            row.name:SetText(prefix .. it.name .. ownSuffix)
            row.qty:SetText(it.qty == 0 and "|cff44dd660|r" or tostring(it.qty))
            row.safe:SetText(it.safeQty == 0 and "|cff44dd660|r" or tostring(it.safeQty))
            if it.qty == 0 then
                row.total:SetText("|cff44dd66Owned|r")
            elseif it.unitPrice then
                row.total:SetText(ns:FormatMoney(it.lineTotal))
            else
                row.total:SetText("|cffff9933No AH|r")
            end
            row:SetHeight(26)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -sy)
            sy = sy + 28; row:Show()
        end
    end
    detailContainer.shopChild:SetHeight(math.max(sy, 1))
end

-- =========================
-- BUILD LEGACY POINT SHORTCUTS UI (Hosted in Professions -> Legacy Shortcuts)
-- =========================
local function SetLegacyTarget(tier)
    if tier ~= 150 and tier ~= 225 and tier ~= 300 then return end
    legacyTarget = tier
    local myProfs = ns:GetMyProfessions()
    local cur = myProfs[selectedProf] and myProfs[selectedProf].skill or 0
    fromSkill = (cur > 0 and cur < tier) and cur or 1
    toSkill = tier
    RefreshLegacyUI()
end

local function SelectProfessionForLegacy(argStr)
    if not argStr or argStr == "" then return end
    local trimmed = strtrim(argStr)
    -- Allow numeric tier like "/jj legacy 225" or "/jj legacy 300"
    local num = tonumber(trimmed)
    if num == 150 or num == 225 or num == 300 then
        SetLegacyTarget(num)
        return
    end
    -- Allow "Blacksmithing 225" or just "Blacksmithing"
    local profPart, tierPart = trimmed:match("^(.-)%s+(%d+)$")
    local wantProf = profPart or trimmed
    local wantTier = tonumber(tierPart)
    if wantTier == 150 or wantTier == 225 or wantTier == 300 then
        legacyTarget = wantTier
    end

    local matchedProf = nil
    for _, pname in ipairs(ns.CRAFTING_ORDER or {}) do
        if string.lower(pname) == string.lower(wantProf) or string.lower(pname):find(string.lower(wantProf), 1, true) then
            matchedProf = pname
            break
        end
    end
    if matchedProf then
        selectedProf = matchedProf
        local myProfs = ns:GetMyProfessions()
        local cur = myProfs[matchedProf] and myProfs[matchedProf].skill or 0
        local target = wantTier or NextLegacyMilestone(cur)
        legacyTarget = target
        fromSkill = (cur > 0 and cur < target) and cur or 1
        toSkill = target
        viewMode = "DETAIL"
        RefreshLegacyUI()
    end
end

local function BuildLegacyPointsUI(host)
    for _, r in ipairs({ host:GetRegions() }) do
        if r.Hide then r:Hide() end
    end
    hostPanel = host

    -- Default to player's first learned crafting profession under 300, targeting its next Legacy Point milestone (150 / 225 / 300)
    local myProfs = ns:GetMyProfessions()
    for _, pname in ipairs(ns.CRAFTING_ORDER or {}) do
        if myProfs[pname] and (myProfs[pname].skill or 0) < 300 then
            selectedProf = pname
            local cur = myProfs[pname].skill or 0
            legacyTarget = NextLegacyMilestone(cur)
            fromSkill = math.max(1, cur)
            toSkill = legacyTarget
            break
        end
    end

    -- Top Row: 8 Profession Chips (4x2) + Compare All button on right
    local order = ns.CRAFTING_ORDER or {}
    for i, pname in ipairs(order) do
        local col = (i - 1) % 4
        local rIdx = math.floor((i - 1) / 4)
        local chip = CreateFrame("Button", nil, host, BackdropTemplateMixin and "BackdropTemplate")
        chip:SetSize(168, 24)
        chip:SetPoint("TOPLEFT", 12 + col * 172, -4 - rIdx * 28)
        ns.UI:ApplyBackdrop(chip, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local ic = chip:CreateTexture(nil, "ARTWORK")
        ic:SetSize(16, 16); ic:SetPoint("LEFT", 6, 0); ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        ic:SetTexture((ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[pname]) or 134400)
        chip.txt = chip:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        chip.txt:SetPoint("LEFT", ic, "RIGHT", 6, 0); chip.txt:SetWidth(138); chip.txt:SetJustifyH("LEFT"); chip.txt:SetWordWrap(false)
        chip:SetScript("OnClick", function()
            SelectProfessionForLegacy(pname)
        end)
        profChips[pname] = chip
    end

    compareToggleBtn = CreateFrame("Button", nil, host, BackdropTemplateMixin and "BackdropTemplate")
    compareToggleBtn:SetSize(156, 52)
    compareToggleBtn:SetPoint("TOPRIGHT", -14, -4)
    ns.UI:ApplyBackdrop(compareToggleBtn, { 0.20, 0.16, 0.08, 0.95 }, { 0.78, 0.62, 0.25, 0.95 }, 8)
    compareToggleBtn.txt = compareToggleBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    compareToggleBtn.txt:SetPoint("CENTER"); compareToggleBtn.txt:SetJustifyH("CENTER")
    compareToggleBtn.txt:SetText("Compare All Profs\n150 / 225 / 300")
    compareToggleBtn:SetScript("OnClick", function()
        viewMode = (viewMode == "COMPARE") and "DETAIL" or "COMPARE"
        RefreshLegacyUI()
    end)

    -- Shared Controls Strip (Legacy Goal 150/225/300, Route Mode, Price Mode, Subtract Owned)
    local ctrlBar = CreateFrame("Frame", nil, host)
    ctrlBar:SetPoint("TOPLEFT", 12, -62); ctrlBar:SetPoint("TOPRIGHT", -14, -62); ctrlBar:SetHeight(24)

    local function MakeToggle(parent, label, w, xAnchor, onClick, gap)
        local b = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(w, 20)
        if xAnchor then b:SetPoint("LEFT", xAnchor, "RIGHT", gap or 4, 0) else b:SetPoint("LEFT", 0, 0) end
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(label)
        b:SetScript("OnClick", onClick)
        return b
    end

    local lpLbl = ctrlBar:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    lpLbl:SetPoint("LEFT", 0, 0); lpLbl:SetText("Legacy:")
    local prevLP = lpLbl
    for _, tier in ipairs({ 150, 225, 300 }) do
        local tb = MakeToggle(ctrlBar, tostring(tier), 38, prevLP, function() SetLegacyTarget(tier) end, prevLP == lpLbl and 5 or 3)
        legacyTierBtns[tier] = tb
        prevLP = tb
    end

    local pLbl = ctrlBar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    pLbl:SetPoint("LEFT", prevLP, "RIGHT", 10, 0); pLbl:SetText("Path:")
    modeStdBtn   = MakeToggle(ctrlBar, "Standard", 68, pLbl, function() routeMode = "standard"; RefreshLegacyUI() end)
    modeCheapBtn = MakeToggle(ctrlBar, "Cheapest Alt", 80, modeStdBtn, function() routeMode = "cheapest"; RefreshLegacyUI() end)
    modeStdBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Standard Guide (Recommended)", 0.3, 0.9, 0.4)
        GameTooltip:AddLine("Follows the tried-and-true 1-300 leveling path with reliable skill-up progression.", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    modeStdBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    modeCheapBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Cheapest Alt (AH-Optimized)", 0.4, 0.78, 1.0)
        GameTooltip:AddLine("Swaps in alternate recipes when live AH prices make them cheaper for your target range.", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    modeCheapBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local prLbl = ctrlBar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    prLbl:SetPoint("LEFT", modeCheapBtn, "RIGHT", 10, 0); prLbl:SetText("Prices:")
    priceMktBtn = MakeToggle(ctrlBar, "Market", 56, prLbl, function() priceMode = "market"; RefreshLegacyUI() end)
    priceMinBtn = MakeToggle(ctrlBar, "Min", 42, priceMktBtn, function() priceMode = "min"; RefreshLegacyUI() end)

    ownedCB = CreateFrame("Button", nil, ctrlBar, BackdropTemplateMixin and "BackdropTemplate")
    ownedCB:SetSize(148, 22); ownedCB:SetPoint("LEFT", priceMinBtn, "RIGHT", 10, 0)
    ns.UI:ApplyBackdrop(ownedCB, { 0.14, 0.28, 0.14, 0.96 }, { 0.35, 0.78, 0.40, 0.98 }, 6)
    ownedCB.txt = ownedCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    ownedCB.txt:SetPoint("CENTER"); ownedCB.txt:SetText("|cff44dd66[x]|r Subtract Bags/Bank")
    ownedCB:SetScript("OnClick", function() subtractOwned = not subtractOwned; RefreshLegacyUI() end)
    ownedCB:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Subtract Bags & Bank", 0.3, 0.9, 0.4)
        GameTooltip:AddLine("Automatically checks your bags and bank so you only buy what you still need.", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    ownedCB:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- =========================
    -- 1. DETAIL CONTAINER (Range Picker + KPI Card + Route & Shopping List Split)
    -- =========================
    detailContainer = CreateFrame("Frame", nil, host)
    detailContainer:SetPoint("TOPLEFT", 0, -90); detailContainer:SetPoint("BOTTOMRIGHT", 0, 0)

    local rangeBar = CreateFrame("Frame", nil, detailContainer)
    rangeBar:SetPoint("TOPLEFT", 12, 0); rangeBar:SetPoint("TOPRIGHT", -14, 0); rangeBar:SetHeight(24)

    local fLbl = rangeBar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); fLbl:SetPoint("LEFT", 0, 0); fLbl:SetText("From")
    fromBox = CreateFrame("EditBox", nil, rangeBar, "InputBoxTemplate")
    fromBox:SetSize(42, 20); fromBox:SetPoint("LEFT", fLbl, "RIGHT", 6, 0); fromBox:SetAutoFocus(false); fromBox:SetNumeric(true); fromBox:SetMaxLetters(3)
    fromBox:SetText(tostring(fromSkill))
    fromBox:SetScript("OnEnterPressed", function(self)
        fromSkill = math.max(1, math.min(299, tonumber(self:GetText()) or 1))
        if toSkill <= fromSkill then toSkill = math.min(300, fromSkill + 1) end
        self:ClearFocus(); RefreshLegacyUI()
    end)
    fromBox:SetScript("OnEscapePressed", function(self) self:ClearFocus(); self:SetText(tostring(fromSkill)) end)

    local tLbl = rangeBar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); tLbl:SetPoint("LEFT", fromBox, "RIGHT", 8, 0); tLbl:SetText("To")
    toBox = CreateFrame("EditBox", nil, rangeBar, "InputBoxTemplate")
    toBox:SetSize(42, 20); toBox:SetPoint("LEFT", tLbl, "RIGHT", 6, 0); toBox:SetAutoFocus(false); toBox:SetNumeric(true); toBox:SetMaxLetters(3)
    toBox:SetText(tostring(toSkill))
    toBox:SetScript("OnEnterPressed", function(self)
        toSkill = math.max(2, math.min(300, tonumber(self:GetText()) or 150))
        if fromSkill >= toSkill then fromSkill = math.max(1, toSkill - 1) end
        if toSkill == 150 or toSkill == 225 or toSkill == 300 then legacyTarget = toSkill end
        self:ClearFocus(); RefreshLegacyUI()
    end)
    toBox:SetScript("OnEscapePressed", function(self) self:ClearFocus(); self:SetText(tostring(toSkill)) end)

    local prevP = toBox
    for _, pre in ipairs({
        { label = "Cur->150",  w = 64, fn = function() local p = ns:GetMyProfessions()[selectedProf]; local c = p and p.skill or 1; legacyTarget = 150; fromSkill = (c > 0 and c < 150) and c or 1; toSkill = 150 end },
        { label = "Cur->225",  w = 64, fn = function() local p = ns:GetMyProfessions()[selectedProf]; local c = p and p.skill or 1; legacyTarget = 225; fromSkill = (c > 0 and c < 225) and c or 1; toSkill = 225 end },
        { label = "Cur->300",  w = 64, fn = function() local p = ns:GetMyProfessions()[selectedProf]; local c = p and p.skill or 1; legacyTarget = 300; fromSkill = (c > 0 and c < 300) and c or 1; toSkill = 300 end },
        { label = "1->150",    w = 54, fn = function() legacyTarget = 150; fromSkill = 1;   toSkill = 150 end },
        { label = "1->225",    w = 54, fn = function() legacyTarget = 225; fromSkill = 1;   toSkill = 225 end },
        { label = "1->300",    w = 54, fn = function() legacyTarget = 300; fromSkill = 1;   toSkill = 300 end },
        { label = "150->225",  w = 64, fn = function() legacyTarget = 225; fromSkill = 150; toSkill = 225 end },
        { label = "225->300",  w = 64, fn = function() legacyTarget = 300; fromSkill = 225; toSkill = 300 end },
    }) do
        local pb = CreateFrame("Button", nil, rangeBar, BackdropTemplateMixin and "BackdropTemplate")
        pb:SetSize(pre.w, 20)
        pb:SetPoint("LEFT", prevP, "RIGHT", prevP == toBox and 10 or 4, 0)
        ns.UI:ApplyBackdrop(pb, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local t = pb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); t:SetPoint("CENTER"); t:SetText(pre.label)
        pb:SetScript("OnClick", function() pre.fn(); RefreshLegacyUI() end)
        presetBtns[pre.label] = pb
        prevP = pb
    end

    -- Summary KPI Card (Booty Bay Broker style)
    local kpiCard = CreateFrame("Frame", nil, detailContainer, BackdropTemplateMixin and "BackdropTemplate")
    kpiCard:SetPoint("TOPLEFT", 12, -28); kpiCard:SetSize(844, 72)
    ns.UI:ApplyBackdrop(kpiCard, { 0.13, 0.11, 0.08, 0.96 }, ns.UI.COLORS.gold, 8)

    local kLbl = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kLbl:SetPoint("TOPLEFT", 14, -8); kLbl:SetText("EXPECTED NET COST (MATS + TRAINER - VENDOR SELL-BACK)")
    kpiNetText = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    kpiNetText:SetPoint("TOPLEFT", kLbl, "BOTTOMLEFT", 0, -4)
    kpiSubText = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kpiSubText:SetPoint("BOTTOMLEFT", 14, 8); kpiSubText:SetWidth(545); kpiSubText:SetJustifyH("LEFT"); kpiSubText:SetWordWrap(false)

    kpiCard:EnableMouse(true)
    kpiCard:SetScript("OnEnter", function(self)
        if not lastPlan or lastPlan.alreadyDone then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Cost & Time Breakdown", 1, 0.85, 0.35)
        GameTooltip:AddLine("Auction House Mats: " .. ns:FormatMoney(lastPlan.ahCost or 0), 0.9, 0.9, 0.9)
        GameTooltip:AddLine("Vendor Reagents (buy from NPC): " .. ns:FormatMoney(lastPlan.vendorBuyCost or 0), 0.3, 0.88, 1.0)
        GameTooltip:AddLine(string.format("Est. Trainer Fees: ~%s (Ranks: %s, Recipes: ~%s)",
            ns:FormatMoney(lastPlan.trainerCost or 0), ns:FormatMoney(lastPlan.trainerRankFee or 0), ns:FormatMoney(lastPlan.trainerRecipeFee or 0)), 0.95, 0.82, 0.45)
        GameTooltip:AddLine("Est. Vendor Sell-Back: -" .. ns:FormatMoney(lastPlan.vendorBack or 0), 0.3, 0.9, 0.4)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Cast Time Only: counts raw craft cast bars — excludes AH shopping, mailbox, trainer, and vendor travel.", 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    kpiCard:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local function MakeMetric(lbl, x)
        local l = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        l:SetPoint("TOPLEFT", x, -12); l:SetText(lbl)
        local v = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        v:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -4)
        return v
    end
    kpiCraftsText = MakeMetric("CRAFTS", 565)
    kpiTimeText   = MakeMetric("CAST TIME ONLY", 648)
    kpiStepsText  = MakeMetric("STEPS", 772)
    kpiSourceText = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kpiSourceText:SetPoint("BOTTOMRIGHT", -12, 8)

    -- Left Panel: Route
    local routeBox = CreateFrame("Frame", nil, detailContainer, BackdropTemplateMixin and "BackdropTemplate")
    routeBox:SetPoint("TOPLEFT", 12, -106); routeBox:SetPoint("BOTTOMLEFT", 12, 10); routeBox:SetWidth(442)
    ns.UI:ApplyBackdrop(routeBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)

    routeHeaderText = routeBox:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    routeHeaderText:SetPoint("TOPLEFT", 10, -8)

    local rScroll = CreateFrame("ScrollFrame", nil, routeBox, "UIPanelScrollFrameTemplate")
    rScroll:SetPoint("TOPLEFT", 6, -26); rScroll:SetPoint("BOTTOMRIGHT", -24, 6)
    detailContainer.routeChild = CreateFrame("Frame", nil, rScroll)
    detailContainer.routeChild:SetSize(412, 1); rScroll:SetScrollChild(detailContainer.routeChild)

    -- Right Panel: Shopping List
    local shopBox = CreateFrame("Frame", nil, detailContainer, BackdropTemplateMixin and "BackdropTemplate")
    shopBox:SetPoint("TOPLEFT", routeBox, "TOPRIGHT", 8, 0); shopBox:SetPoint("BOTTOMRIGHT", -14, 10)
    ns.UI:ApplyBackdrop(shopBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)

    shopHeaderText = shopBox:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    shopHeaderText:SetPoint("TOPLEFT", 10, -8)

    sendSafeBtn = CreateFrame("Button", nil, shopBox, BackdropTemplateMixin and "BackdropTemplate")
    sendSafeBtn:SetSize(96, 18); sendSafeBtn:SetPoint("TOPRIGHT", -8, -6)
    ns.UI:ApplyBackdrop(sendSafeBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
    local sst = sendSafeBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); sst:SetPoint("CENTER"); sst:SetText("Track +10%")
    sendSafeBtn:SetScript("OnClick", function()
        if not lastPlan then return end
        local batch = {}
        -- Send total target (rawQty) so ItemTracker's live bags+bank counter never double-subtracts!
        for _, it in ipairs(lastPlan.vendorItems) do
            if it.qty > 0 then
                local tot = it.isRequiredTool and (it.rawQty or it.qty) or math.ceil((it.rawQty or it.qty) * 1.10)
                table.insert(batch, { itemID = it.id, qty = tot })
            end
        end
        for _, it in ipairs(lastPlan.ahItems) do
            if it.qty > 0 then
                local tot = math.ceil((it.rawQty or it.qty) * 1.10)
                table.insert(batch, { itemID = it.id, qty = tot })
            end
        end
        local label = string.format("%s %d-%d (+10%%)", lastPlan.profName, lastPlan.fromSkill, lastPlan.toSkill)
        if ns.TrackItemsBatch then ns:TrackItemsBatch(batch, label) end
    end)

    sendExactBtn = CreateFrame("Button", nil, shopBox, BackdropTemplateMixin and "BackdropTemplate")
    sendExactBtn:SetSize(84, 18); sendExactBtn:SetPoint("RIGHT", sendSafeBtn, "LEFT", -4, 0)
    ns.UI:ApplyBackdrop(sendExactBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local setTxt = sendExactBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); setTxt:SetPoint("CENTER"); setTxt:SetText("Track Exact")
    sendExactBtn:SetScript("OnClick", function()
        if not lastPlan then return end
        local batch = {}
        -- Send total target (rawQty) so ItemTracker's live bags+bank counter never double-subtracts!
        for _, it in ipairs(lastPlan.vendorItems) do
            if it.qty > 0 then table.insert(batch, { itemID = it.id, qty = it.rawQty or it.qty }) end
        end
        for _, it in ipairs(lastPlan.ahItems) do
            if it.qty > 0 then table.insert(batch, { itemID = it.id, qty = it.rawQty or it.qty }) end
        end
        local label = string.format("%s %d-%d", lastPlan.profName, lastPlan.fromSkill, lastPlan.toSkill)
        if ns.TrackItemsBatch then ns:TrackItemsBatch(batch, label) end
    end)

    local sColHdr = CreateFrame("Frame", nil, shopBox)
    sColHdr:SetPoint("TOPLEFT", 6, -26); sColHdr:SetSize(386, 16)
    local function SCol(txt, x, w, align)
        local t = sColHdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
    end
    SCol("ITEM", 6, 170, "LEFT"); SCol("QTY", 188, 38, "RIGHT"); SCol("SAFE", 228, 38, "RIGHT"); SCol("TOTAL", 270, 110, "RIGHT")

    local sScroll = CreateFrame("ScrollFrame", nil, shopBox, "UIPanelScrollFrameTemplate")
    sScroll:SetPoint("TOPLEFT", 6, -44); sScroll:SetPoint("BOTTOMRIGHT", -24, 6)
    detailContainer.shopChild = CreateFrame("Frame", nil, sScroll)
    detailContainer.shopChild:SetSize(386, 1); sScroll:SetScrollChild(detailContainer.shopChild)

    -- =========================
    -- 2. COMPARE ALL PROFESSIONS -> 150 / 225 / 300 CONTAINER
    -- =========================
    compareContainer = CreateFrame("Frame", nil, host)
    compareContainer:SetPoint("TOPLEFT", 0, -90); compareContainer:SetPoint("BOTTOMRIGHT", 0, 0)
    compareContainer:Hide()

    cmpTitleText = compareContainer:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    cmpTitleText:SetPoint("TOPLEFT", 14, -2)
    cmpTitleText:SetText("Legacy Point Shortcuts: Cheapest Professions to 150")

    local cSub = compareContainer:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    cSub:SetPoint("LEFT", cmpTitleText, "RIGHT", 12, 0)
    cSub:SetText("Switch 150 / 225 / 300 above  •  Click any row to open its route & shopping list")

    local cHdr = CreateFrame("Frame", nil, compareContainer)
    cHdr:SetPoint("TOPLEFT", 12, -24); cHdr:SetSize(830, 16)
    local function CCol(txt, x, w, align)
        local t = cHdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
        return t
    end
    CCol("PROFESSION (LP)", 10, 180, "LEFT")
    cmpSkillColText = CCol("SKILL -> 150", 205, 135, "LEFT")
    CCol("GROSS BUY", 345, 100, "RIGHT")
    CCol("VENDOR BACK", 455, 100, "RIGHT"); CCol("NET COST", 565, 120, "RIGHT"); CCol("CRAFTS", 695, 60, "RIGHT")

    local cmpScroll = CreateFrame("ScrollFrame", nil, compareContainer, "UIPanelScrollFrameTemplate")
    cmpScroll:SetPoint("TOPLEFT", 12, -44); cmpScroll:SetPoint("BOTTOMRIGHT", -30, 10)
    compareContainer.scrollChild = CreateFrame("Frame", nil, cmpScroll)
    compareContainer.scrollChild:SetSize(830, 1); cmpScroll:SetScrollChild(compareContainer.scrollChild)

    RefreshLegacyUI()
end

-- =========================
-- LIFECYCLE
-- =========================
function LegacyPoints:OnEnable()
    if ns.RegisterLegacyPointsSubTab then
        ns:RegisterLegacyPointsSubTab(BuildLegacyPointsUI, RefreshLegacyUI, SelectProfessionForLegacy)
    end
end

function LegacyPoints:OnDisable()
    -- Hosted sub-tab inside Professions; no background events to unregister
end
