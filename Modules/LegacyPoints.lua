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
    ["Arclight Spanner"]            = { id = 6219,  qty = 1, vendor = 88,   sec = 3.0 },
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
-- EXTRA 1-150 LEGACY SHORTCUT ALTERNATIVES
-- Evaluated automatically in "Cheapest Path" mode so players stopping at 150 can dodge expensive 1-300 bottlenecks
-- =========================
local LEGACY_150_ALTS = {
    ["Blacksmithing"] = {
        { min = 1,   max = 40,  name = "Rough Sharpening Stone",    qty = 53, source = "BS Trainer (Legacy 150 shortcut)", legacyAlt = true, mats = { { id = 2835, name = "Rough Stone", qty = 53 } } },
        { min = 25,  max = 65,  name = "Copper Bracers",            qty = 45, source = "BS Trainer (Alt: Copper over Stone)", legacyAlt = true, mats = { { id = 2840, name = "Copper Bar", qty = 90 } } },
        { min = 65,  max = 75,  name = "Coarse Sharpening Stone",   qty = 14, source = "BS Trainer (Legacy 150 shortcut)", legacyAlt = true, mats = { { id = 2836, name = "Coarse Stone", qty = 14 } } },
        { min = 75,  max = 95,  name = "Runed Copper Belt",         qty = 24, source = "BS Trainer (Alt: Copper over Bronze)", legacyAlt = true, mats = { { id = 2840, name = "Copper Bar", qty = 240 } } },
        { min = 95,  max = 115, name = "Rough Bronze Boots",        qty = 24, source = "BS Trainer (Legacy 150 shortcut)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 144 }, { id = 3470, name = "Rough Grinding Stone", qty = 144 } } },
        { min = 100, max = 126, name = "Patterned Bronze Bracers",  qty = 30, source = "BS Trainer (Skip Heavy Stone for 150!)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 150 }, { id = 3478, name = "Coarse Grinding Stone", qty = 60 } } },
        { min = 110, max = 126, name = "Rough Bronze Shoulders",    qty = 20, source = "BS Trainer (Alt: No Grinding Stone)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 100 }, { id = 1210, name = "Shadowgem", qty = 20 }, { id = 3478, name = "Coarse Grinding Stone", qty = 20 } } },
        { min = 126, max = 150, name = "Bronze Warhammer",          qty = 32, source = "BS Trainer (No Iron/Silver needed to 150)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 256 }, { id = 3466, name = "Strong Flux", qty = 32 }, { id = 2319, name = "Medium Leather", qty = 32 } } },
        { min = 140, max = 150, name = "Golden Rod",                qty = 12, source = "BS Trainer (Alt: Gold over Iron)", legacyAlt = true, mats = { { id = 3577, name = "Gold Bar", qty = 12 }, { id = 3478, name = "Coarse Grinding Stone", qty = 24 } } },
        { min = 175, max = 195, name = "Solid Weightstone",         qty = 30, source = "BS Trainer (Cheap Stone shortcut to 225)", legacyAlt = true, mats = { { id = 7912, name = "Solid Stone", qty = 30 }, { id = 4306, name = "Silk Cloth", qty = 30 } } },
        { min = 225, max = 250, name = "Dense Weightstone",         qty = 36, source = "BS Trainer (Cheap Dense Stone shortcut to 300)", legacyAlt = true, mats = { { id = 12365, name = "Dense Stone", qty = 36 }, { id = 14047, name = "Runecloth", qty = 36 } } },
    },
    ["Engineering"] = {
        { min = 1,   max = 40,  name = "Rough Dynamite",            qty = 45, source = "ENG Trainer (Legacy shortcut)", legacyAlt = true, mats = { { id = 4357, name = "Rough Blasting Powder", qty = 90 }, { id = 2589, name = "Linen Cloth", qty = 45 } } },
        { min = 50,  max = 75,  name = "Copper Tube",               qty = 30, source = "ENG Trainer (Alt: No Linen/Bombs)", legacyAlt = true, mats = { { id = 2840, name = "Copper Bar", qty = 60 }, { id = 2880, name = "Weak Flux", qty = 30 } } },
        { min = 100, max = 125, name = "Bronze Tube",               qty = 30, source = "ENG Trainer (Skip Silver Contact)", legacyAlt = true, mats = { { id = 2841, name = "Bronze Bar", qty = 60 }, { id = 2880, name = "Weak Flux", qty = 30 } } },
        { min = 125, max = 150, name = "Heavy Blasting Powder",     qty = 45, source = "ENG Trainer (Fast Stone to 150)", legacyAlt = true, mats = { { id = 2838, name = "Heavy Stone", qty = 45 } } },
        { min = 125, max = 150, name = "Heavy Dynamite",            qty = 32, source = "ENG Trainer (Alt: Cheap to 150)", legacyAlt = true, mats = { { id = 4377, name = "Heavy Blasting Powder", qty = 64 }, { id = 2592, name = "Wool Cloth", qty = 32 } } },
        { min = 215, max = 235, name = "Mithril Frag Bomb",         qty = 24, source = "ENG Trainer (Alt: Mithril shortcut to 225/235)", legacyAlt = true, mats = { { id = 10561, name = "Mithril Casing", qty = 24 }, { id = 10560, name = "Unstable Trigger", qty = 24 }, { id = 10505, name = "Solid Blasting Powder", qty = 24 } } },
    },
    ["Tailoring"] = {
        { min = 30,  max = 55,  name = "Brown Linen Pants",         qty = 28, source = "TAILOR Trainer (High vendor sell-back)", legacyAlt = true, mats = { { id = 2996, name = "Bolt of Linen Cloth", qty = 56 }, { id = 2320, name = "Coarse Thread", qty = 28 } } },
        { min = 45,  max = 75,  name = "Reinforced Linen Cape",     qty = 36, source = "TAILOR Trainer (Extend Linen to 75)", legacyAlt = true, mats = { { id = 2996, name = "Bolt of Linen Cloth", qty = 72 }, { id = 2320, name = "Coarse Thread", qty = 108 } } },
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
        { min = 125, max = 150, name = "Dark Leather Belt",         qty = 30, source = "LW Trainer (High vendor sell-back to 150)", legacyAlt = true, mats = { { id = 2319, name = "Medium Leather", qty = 120 }, { id = 4233, name = "Cured Medium Hide", qty = 30 }, { id = 2321, name = "Fine Thread", qty = 60 }, { id = 4340, name = "Gray Dye", qty = 30 } } },
        { min = 125, max = 150, name = "Hillman's Cloak",           qty = 32, source = "LW Trainer (No Hide needed to 150)", legacyAlt = true, mats = { { id = 4234, name = "Heavy Leather", qty = 160 }, { id = 2321, name = "Fine Thread", qty = 64 } } },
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
        { min = 130, max = 150, name = "Elixir of Lesser Agility",  qty = 24, source = "ALCH Trainer (Alt: No Firefin Snapper)", legacyAlt = true, mats = { { id = 3355, name = "Wild Steelbloom", qty = 24 }, { id = 2452, name = "Swiftthistle", qty = 24 }, { id = 3372, name = "Leaded Vial", qty = 24 } } },
        { min = 155, max = 185, name = "Greater Healing Potion",    qty = 36, source = "ALCH Trainer (Alt: Liferoot + Kingsblood)", legacyAlt = true, mats = { { id = 3357, name = "Liferoot", qty = 36 }, { id = 3356, name = "Kingsblood", qty = 36 }, { id = 3372, name = "Leaded Vial", qty = 36 } } },
        { min = 185, max = 215, name = "Elixir of Agility",         qty = 36, source = "ALCH Trainer (Alt: Stranglekelp + Goldthorn)", legacyAlt = true, mats = { { id = 3820, name = "Stranglekelp", qty = 36 }, { id = 3821, name = "Goldthorn", qty = 36 }, { id = 3372, name = "Leaded Vial", qty = 36 } } },
        { min = 250, max = 275, name = "Elixir of Detect Demon",    qty = 30, source = "ALCH Trainer (Alt: Gromsblood to 275)", legacyAlt = true, mats = { { id = 8846, name = "Gromsblood", qty = 60 }, { id = 8925, name = "Crystal Vial", qty = 30 } } },
    },
    ["Enchanting"] = {
        { min = 10,  max = 45,  name = "Lesser Magic Wand",         qty = 42, source = "ENCH Trainer (Vendor sell-back wands!)", legacyAlt = true, mats = { { id = 4470, name = "Simple Wood", qty = 42 }, { id = 10938, name = "Lesser Magic Essence", qty = 42 } } },
        { min = 110, max = 150, name = "Greater Magic Wand",        qty = 50, source = "ENCH Trainer (High vendor payback to 150)", legacyAlt = true, mats = { { id = 4470, name = "Simple Wood", qty = 50 }, { id = 10939, name = "Greater Magic Essence", qty = 50 } } },
    },
    ["Cooking"] = {
        { min = 1,   max = 45,  name = "Charred Wolf Meat",         qty = 50, source = "COOK Trainer (Non-fish meat route)", legacyAlt = true, mats = { { id = 2672, name = "Stringy Wolf Meat", qty = 50 } } },
        { min = 1,   max = 45,  name = "Roasted Boar Meat",         qty = 50, source = "COOK Trainer (Non-fish meat route)", legacyAlt = true, mats = { { id = 769, name = "Chunk of Boar Meat", qty = 50 } } },
        { min = 45,  max = 85,  name = "Smoked Bear Meat",          qty = 45, source = "COOK Vendor (Non-fish meat route)", legacyAlt = true, mats = { { id = 3173, name = "Bear Meat", qty = 45 } } },
        { min = 50,  max = 90,  name = "Boiled Clams",              qty = 45, source = "COOK Trainer (Clam Meat + Water)", legacyAlt = true, mats = { { id = 5503, name = "Clam Meat", qty = 45 }, { id = 159, name = "Refreshing Spring Water", qty = 45 } } },
        { min = 80,  max = 120, name = "Dry Pork Ribs",             qty = 45, source = "COOK Trainer (Non-fish meat route)", legacyAlt = true, mats = { { id = 2677, name = "Boar Ribs", qty = 45 }, { id = 2678, name = "Mild Spices", qty = 45 } } },
        { min = 120, max = 150, name = "Lean Wolf Steak",           qty = 35, source = "COOK Vendor (Non-fish meat to 150)", legacyAlt = true, mats = { { id = 1015, name = "Lean Wolf Flank", qty = 35 }, { id = 2678, name = "Mild Spices", qty = 35 } } },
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
local routeMode = "cheapest"   -- "cheapest" | "standard"
local subtractOwned = false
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
local function ScaleStepForRange(step, subFrom, subTo)
    local fullSpan = math.max(1, (step.max or 1) - (step.min or 0))
    local useSpan = math.max(1, subTo - subFrom)
    local ratio = math.min(1, useSpan / fullSpan)
    local scaledQty = math.max(1, math.ceil((step.qty or 1) * ratio))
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
        name = step.name,
        source = step.source,
        qty = scaledQty,
        mats = mats,
        legacyAlt = step.legacyAlt,
        isAlt = IsAltGuideStep(step),
        meta = GetStepMeta(step),
    }
end

-- Estimate standalone net cost of one scaled step (used by the DP shortest-path optimizer)
local function EstimateStepStandaloneCost(scaled, pMode)
    local gross = 0
    local missing = 0
    for _, m in ipairs(scaled.mats) do
        local p = ns:GetReagentPrice(m.id, pMode)
        if p and p > 0 then
            gross = gross + (p * m.qty)
        else
            missing = missing + 1
            -- Penalize unpriced mats slightly so priced routes win cleanly when AH data exists
            gross = gross + (250 * m.qty)
        end
    end
    local vendorBack = 0
    if scaled.meta and not scaled.meta.inter then
        vendorBack = GetOutputVendorUnitValue(scaled.meta) * scaled.qty
    end
    return math.max(0, gross - vendorBack), gross, vendorBack, missing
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
            grossCost = 0, ahCost = 0, vendorBuyCost = 0, vendorBack = 0, netCost = 0,
            totalCrafts = 0, totalSec = 0, missingCount = 0, alreadyDone = true,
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
                table.insert(chosenSteps, ScaleStepForRange(step, cur, nextS))
                cur = nextS
            end
        end
        -- Fallback gap filler if standard list had a small overlap gap
        if cur < toS then
            for _, step in ipairs(cands) do
                if step.max > cur and step.min < toS then
                    local nextS = math.min(toS, step.max)
                    if nextS > cur then
                        table.insert(chosenSteps, ScaleStepForRange(step, cur, nextS))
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
                    -- Step is usable at skill s if s >= step.min and step.max > s
                    if s >= step.min and step.max > s then
                        -- Evaluate jumping to min(toS, step.max) as well as any intermediate candidate start points inside (s, step.max)
                        local targets = { math.min(toS, step.max) }
                        for _, other in ipairs(cands) do
                            if other.min > s and other.min < math.min(toS, step.max) then
                                table.insert(targets, other.min)
                            end
                        end
                        for _, nxt in ipairs(targets) do
                            local scaled = ScaleStepForRange(step, s, nxt)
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

        -- Backtrack from best reachable skill <= toS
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

    -- Now simulate execution in order so crafted intermediates are netted out cleanly (no double-counting!)
    local producedPool = {}  -- [itemID] = qty crafted by earlier steps in this range
    local rawNeeded = {}     -- [itemID] = { id, name, qty }
    local rawOrder = {}
    local totalCrafts = 0
    local totalSec = 0

    for _, st in ipairs(chosenSteps) do
        totalCrafts = totalCrafts + (st.qty or 0)
        local secEach = (st.meta and st.meta.sec) or 2.0
        st.estSec = secEach * (st.qty or 1)
        totalSec = totalSec + st.estSec

        local stepGross = 0
        for _, m in ipairs(st.mats) do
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
        if st.meta and st.meta.id then
            local outQty = (st.meta.qty or 1) * (st.qty or 1)
            if st.meta.inter then
                producedPool[st.meta.id] = (producedPool[st.meta.id] or 0) + outQty
            else
                st.stepVendorBack = GetOutputVendorUnitValue(st.meta) * (st.qty or 1)
            end
        end
        st.stepNet = math.max(0, st.stepGross - st.stepVendorBack)
    end

    -- Any leftover unconsumed intermediates at the end of the range still vendor back!
    local leftoverInterVendor = 0
    for itemID, remQty in pairs(producedPool) do
        if remQty > 0 then
            local sp = ns:SafeGetItemSellPrice(itemID)
            if sp > 0 then leftoverInterVendor = leftoverInterVendor + (sp * remQty) end
        end
    end

    -- Build split Shopping List (Auction House vs Vendor) & totals
    local ahItems, vendorItems = {}, {}
    local ahCost, vendorBuyCost, missingCount = 0, 0, 0
    for _, itemID in ipairs(rawOrder) do
        local rec = rawNeeded[itemID]
        local owned = ns:SafeGetItemCount(itemID, true)
        local buyQty = subOwned and math.max(0, rec.qty - owned) or rec.qty
        local safeQty = buyQty > 0 and math.ceil(buyQty * 1.10) or 0
        local unitPrice, srcKind = ns:GetReagentPrice(itemID, pMode)
        local isVendor = (srcKind == "vendor") or (ns.VENDOR_BUY_PRICES and ns.VENDOR_BUY_PRICES[itemID] ~= nil)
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
            lineTotal = lineTotal,
            isVendor = isVendor,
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
        if a.lineTotal ~= b.lineTotal then return a.lineTotal > b.lineTotal end
        return a.name < b.name
    end)

    local vendorBack = leftoverInterVendor
    for _, st in ipairs(chosenSteps) do
        vendorBack = vendorBack + (st.stepVendorBack or 0)
    end
    local grossCost = ahCost + vendorBuyCost
    local netCost = math.max(0, grossCost - vendorBack)

    return {
        profName = profName,
        fromSkill = fromS,
        toSkill = toS,
        steps = chosenSteps,
        ahItems = ahItems,
        vendorItems = vendorItems,
        grossCost = grossCost,
        ahCost = ahCost,
        vendorBuyCost = vendorBuyCost,
        vendorBack = vendorBack,
        netCost = netCost,
        totalCrafts = totalCrafts,
        totalSec = totalSec,
        missingCount = missingCount,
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
    ns.UI:SetBackdropColors(modeCheapBtn, routeMode == "cheapest" and ns.UI.COLORS.active or ns.UI.COLORS.card, routeMode == "cheapest" and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    ns.UI:SetBackdropColors(modeStdBtn,   routeMode == "standard" and ns.UI.COLORS.active or ns.UI.COLORS.card, routeMode == "standard" and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    ns.UI:SetBackdropColors(priceMktBtn,  priceMode == "market"   and ns.UI.COLORS.active or ns.UI.COLORS.card, priceMode == "market"   and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    ns.UI:SetBackdropColors(priceMinBtn,  priceMode == "min"      and ns.UI.COLORS.active or ns.UI.COLORS.card, priceMode == "min"      and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
    if ownedCB then ownedCB:SetChecked(subtractOwned) end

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
        local warnStr = plan.missingCount > 0 and string.format("   |cffff9933(%d item%s missing AH scan)|r", plan.missingCount, plan.missingCount == 1 and "" or "s") or ""
        kpiSubText:SetText(string.format(
            "To buy about %s. A vendor pays about %s for what you make.%s",
            ns:FormatMoney(plan.grossCost), ns:FormatMoney(plan.vendorBack), warnStr
        ))
    end
    kpiCraftsText:SetText("about " .. tostring(plan.totalCrafts))
    kpiTimeText:SetText(plan.totalCrafts > 0 and FormatMinutes(plan.totalSec) or "--")
    kpiStepsText:SetText(tostring(#plan.steps))
    kpiSourceText:SetText("AH: " .. ns:GetPriceSourceName())

    -- Left Panel: Route Steps
    routeHeaderText:SetText(string.format("Route: %s (%d to %d)  •  %s",
        selectedProf, plan.fromSkill, plan.toSkill, routeMode == "cheapest" and "|cff44dd66Cheapest Path|r" or "|cffaaaaaaStandard Guide|r"))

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
                GameTooltip:SetText(string.format("%s (%d -> %d)", s.name, s.min, s.max), 1, 0.85, 0.35)
                GameTooltip:AddLine("Source: " .. (ns.GetFactionSource and ns.GetFactionSource(s.source) or (s.source or "")), 0.7, 0.85, 1.0, true)
                GameTooltip:AddLine(" ")
                for _, m in ipairs(s.mats or {}) do
                    local p = ns:GetReagentPrice(m.id, priceMode)
                    local pStr = p and ns:FormatMoney(p * m.qty) or "no AH data"
                    GameTooltip:AddLine(string.format("  • %dx %s (%s)", m.qty, m.name, pStr), 0.9, 0.9, 0.9)
                end
                if s.stepVendorBack and s.stepVendorBack > 0 then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine("Vendor sell-back: +" .. ns:FormatMoney(s.stepVendorBack), 0.3, 0.9, 0.4)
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
        local iconID = (st.meta and st.meta.id) or (st.mats[1] and st.mats[1].id)
        row.iconHolder.tex:SetTexture(iconID and ns:SafeGetItemIcon(iconID) or 134400)
        local tag = st.legacyAlt and " |cff44dd66[Shortcut]|r" or (st.isAlt and " |cff66bbff[Alt]|r" or "")
        row.title:SetText(st.name .. tag)
        row.sub:SetText(string.format("|cffe6c052%d to %d|r  •  ~%d crafts  •  %s", st.min, st.max, st.qty, FormatMinutes(st.estSec)))
        row.cost:SetText("~" .. ns:FormatMoney(st.stepNet))
        row.back:SetText(st.stepVendorBack > 0 and ("-" .. ns:FormatMoney(st.stepVendorBack) .. " vend") or (st.meta and st.meta.inter and "|cff88aaffreused|r" or ""))

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 45; row:Show()
    end
    detailContainer.routeChild:SetHeight(math.max(y, 1))

    -- Right Panel: Aggregated Shopping List (AH vs Vendor Split)
    local totalItemCount = #plan.ahItems + #plan.vendorItems
    shopHeaderText:SetText(string.format("Shopping List (%d items)", totalItemCount))
    sendExactBtn:SetShown(totalItemCount > 0)
    sendSafeBtn:SetShown(totalItemCount > 0)

    local flatShop = {}
    if #plan.ahItems > 0 then
        table.insert(flatShop, { isHeader = true, label = "Auction House", total = plan.ahCost })
        for _, it in ipairs(plan.ahItems) do table.insert(flatShop, it) end
    end
    if #plan.vendorItems > 0 then
        table.insert(flatShop, { isHeader = true, label = "Vendor Reagents", total = plan.vendorBuyCost })
        for _, it in ipairs(plan.vendorItems) do table.insert(flatShop, it) end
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
                if self._itemID then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    pcall(GameTooltip.SetItemByID, GameTooltip, self._itemID)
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
            ns.UI:SetBackdropColors(row, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            row.icon:Hide()
            row.name:ClearAllPoints(); row.name:SetPoint("LEFT", 8, 0); row.name:SetWidth(230)
            row.name:SetText("|cffe6c052" .. it.label .. "|r")
            row.qty:SetText("")
            row.safe:SetText("")
            row.total:SetText(ns:FormatMoney(it.total))
            row:SetHeight(22)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -sy)
            sy = sy + 25; row:Show()
        else
            row._itemID = it.id
            ns.UI:SetBackdropColors(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            row.icon:Show(); row.icon:SetTexture(ns:SafeGetItemIcon(it.id))
            row.name:ClearAllPoints(); row.name:SetPoint("LEFT", 26, 0); row.name:SetWidth(160)
            row.name:SetText(it.name)
            row.qty:SetText(tostring(it.qty))
            row.safe:SetText(tostring(it.safeQty))
            if it.unitPrice then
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
    pLbl:SetPoint("LEFT", prevLP, "RIGHT", 12, 0); pLbl:SetText("Path:")
    modeCheapBtn = MakeToggle(ctrlBar, "Cheapest", 72, pLbl, function() routeMode = "cheapest"; RefreshLegacyUI() end)
    modeStdBtn   = MakeToggle(ctrlBar, "Standard", 72, modeCheapBtn, function() routeMode = "standard"; RefreshLegacyUI() end)

    local prLbl = ctrlBar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    prLbl:SetPoint("LEFT", modeStdBtn, "RIGHT", 12, 0); prLbl:SetText("Prices:")
    priceMktBtn = MakeToggle(ctrlBar, "Market", 62, prLbl, function() priceMode = "market"; RefreshLegacyUI() end)
    priceMinBtn = MakeToggle(ctrlBar, "Min Buyout", 76, priceMktBtn, function() priceMode = "min"; RefreshLegacyUI() end)

    ownedCB = CreateFrame("CheckButton", nil, ctrlBar, "UICheckButtonTemplate")
    ownedCB:SetSize(20, 20); ownedCB:SetPoint("LEFT", priceMinBtn, "RIGHT", 10, 0); ownedCB:SetChecked(subtractOwned)
    local ownedLbl = ownedCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    ownedLbl:SetPoint("LEFT", ownedCB, "RIGHT", 2, 0); ownedLbl:SetText("Subtract bags/bank")
    ownedCB:SetScript("OnClick", function(self) subtractOwned = self:GetChecked() and true or false; RefreshLegacyUI() end)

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
    kLbl:SetPoint("TOPLEFT", 14, -8); kLbl:SetText("EXPECTED NET COST (AH BUY - VENDOR SELL-BACK)")
    kpiNetText = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    kpiNetText:SetPoint("TOPLEFT", kLbl, "BOTTOMLEFT", 0, -4)
    kpiSubText = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    kpiSubText:SetPoint("BOTTOMLEFT", 14, 8); kpiSubText:SetWidth(540); kpiSubText:SetJustifyH("LEFT"); kpiSubText:SetWordWrap(false)

    local function MakeMetric(lbl, x)
        local l = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        l:SetPoint("TOPLEFT", x, -12); l:SetText(lbl)
        local v = kpiCard:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        v:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -4)
        return v
    end
    kpiCraftsText = MakeMetric("CRAFTS", 565)
    kpiTimeText   = MakeMetric("CRAFTING TIME", 650)
    kpiStepsText  = MakeMetric("STEPS", 770)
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
        for _, it in ipairs(lastPlan.ahItems) do if it.safeQty > 0 then table.insert(batch, { itemID = it.id, qty = it.safeQty }) end end
        for _, it in ipairs(lastPlan.vendorItems) do if it.safeQty > 0 then table.insert(batch, { itemID = it.id, qty = it.safeQty }) end end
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
        for _, it in ipairs(lastPlan.ahItems) do if it.qty > 0 then table.insert(batch, { itemID = it.id, qty = it.qty }) end end
        for _, it in ipairs(lastPlan.vendorItems) do if it.qty > 0 then table.insert(batch, { itemID = it.id, qty = it.qty }) end end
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
