local _, ns = ...

local Codex = ns:RegisterModule("Codex", {
    name = "Codex",
    description = "Searchable Materials, Waylaid Crate uses, Recipes & Camping Blueprints database plus Ask My Guild lookup",
})

local ADDON_PREFIX = "JIMJIM_CODEX"

local MATERIAL_DB = {
    -- ORES & BARS
    { id = 2770,  name = "Copper Ore",                cat = "Ores",   source = "Mining (1-65): Durotar, Elwynn, Mulgore (east cave), Dun Morogh, Tirisfal, Teldrassil, Zephras Isle", crate = "Apprentice Ore (20x = +5 Favor)" },
    { id = 2840,  name = "Copper Bar",                cat = "Ores",   source = "Smelting (Mining 1-65): 1x Copper Ore", crate = "Apprentice Ingots (20x = +10 Favor)" },
    { id = 2771,  name = "Tin Ore",                   cat = "Ores",   source = "Mining (65-125): Wetlands (best Alliance cave), Silverpine (best Horde cave), Hillsbrad, Barrens, Westfall, Ashenvale", crate = "Apprentice Ore (20x = +5 Favor)" },
    { id = 3576,  name = "Tin Bar",                   cat = "Ores",   source = "Smelting (Mining 65-75): 1x Tin Ore", crate = "Apprentice Ingots (20x = +10 Favor)" },
    { id = 2841,  name = "Bronze Bar",                cat = "Ores",   source = "Smelting (Mining 65-105): 1x Copper Bar + 1x Tin Bar (makes 2)", crate = "Apprentice Ingots (10x = +10 Favor)" },
    { id = 2775,  name = "Silver Ore",                cat = "Ores",   source = "Mining (75-125): Rare spawn in Tin & Iron zones (Wetlands, Silverpine, Barrens, Hillsbrad)", crate = "Journeyman Ore (10x = +10 Favor)" },
    { id = 2842,  name = "Silver Bar",                cat = "Ores",   source = "Smelting (Mining 75-120): 1x Silver Ore", crate = "Journeyman Ingots (10x = +20 Favor)" },
    { id = 2772,  name = "Iron Ore",                  cat = "Ores",   source = "Mining (125-175): Riverglades (best w/ mount), Thousand Needles (safest ~Lv 30), Arathi Highlands, Desolace", crate = "Journeyman Ore (20x = +10 Favor)" },
    { id = 3575,  name = "Iron Bar",                  cat = "Ores",   source = "Smelting (Mining 125-138): 1x Iron Ore", crate = "Journeyman Ingots (20x = +20 Favor)" },
    { id = 3859,  name = "Steel Bar",                 cat = "Ores",   source = "Smelting (Mining 165): 1x Iron Bar + 1x Coal (sold by Blacksmith Supply vendors)", crate = "Expert Ingots (15x = +30 Favor)" },
    { id = 2776,  name = "Gold Ore",                  cat = "Ores",   source = "Mining (155-205): Rare spawn in Iron & Mithril zones (Riverglades, Arathi, 1k Needles, Hinterlands, Tanaris)", crate = "Expert Ore (10x = +15 Favor)" },
    { id = 3577,  name = "Gold Bar",                  cat = "Ores",   source = "Smelting (Mining 155-175): 1x Gold Ore (great for fast Mining skill-ups 155-175!)", crate = "Expert Ingots (10x = +30 Favor)" },
    { id = 3858,  name = "Mithril Ore",               cat = "Ores",   source = "Mining (175-245): The Hinterlands, Tanaris, Badlands, Felwood", crate = "Expert Ore (20x = +15 Favor)" },
    { id = 3860,  name = "Mithril Bar",               cat = "Ores",   source = "Smelting (Mining 175-230): 1x Mithril Ore", crate = "Expert Ingots (20x = +30 Favor)" },
    { id = 7911,  name = "Truesilver Ore",            cat = "Ores",   source = "Mining (230-275): Rare spawn in Mithril & Thorium zones (Hinterlands, Tanaris, Un'Goro, Winterspring)", crate = "Artisan Ore (10x = +20 Favor)" },
    { id = 6037,  name = "Truesilver Bar",            cat = "Ores",   source = "Smelting (Mining 230): 1x Truesilver Ore", crate = "Artisan Ingots (10x = +40 Favor)" },
    { id = 10620, name = "Thorium Ore",               cat = "Ores",   source = "Mining (Small 245 / Rich 275): Un'Goro Crater, Winterspring, Eastern Plaguelands, Burning Steppes, Felwood, Blasted Lands", crate = "Artisan Ore (20x = +20 Favor)" },
    { id = 12359, name = "Thorium Bar",               cat = "Ores",   source = "Smelting (Mining 250-290): 1x Thorium Ore", crate = "Artisan Ingots (20x = +40 Favor)" },
    { id = 11370, name = "Dark Iron Ore",             cat = "Ores",   source = "Mining (230): Blackrock Depths, Searing Gorge, Burning Steppes, Molten Core", crate = "Artisan Ore (20x = +20 Favor)" },
    { id = 11371, name = "Dark Iron Bar",             cat = "Ores",   source = "Smelting (Mining 230 at Black Forge in BRD): 8x Dark Iron Ore", crate = "Artisan Ingots (2x = +40 Favor)" },
    { id = 12360, name = "Arcanite Bar",              cat = "Ores",   source = "Alchemy Transmute (275, 47h CD, taught by Pestlezugg in Tanaris): 1x Thorium Bar + 1x Arcane Crystal" },

    -- STONE, GEMS & CRYSTALS
    { id = 2835,  name = "Rough Stone",               cat = "Stone",  source = "Mining (1-65): Copper Veins" },
    { id = 2836,  name = "Coarse Stone",              cat = "Stone",  source = "Mining (65-125): Tin Veins" },
    { id = 2838,  name = "Heavy Stone",               cat = "Stone",  source = "Mining (125-175): Iron Deposits" },
    { id = 7912,  name = "Solid Stone",               cat = "Stone",  source = "Mining (175-245): Mithril Deposits" },
    { id = 12365, name = "Dense Stone",               cat = "Stone",  source = "Mining (245-300): Small & Rich Thorium Veins" },
    { id = 774,   name = "Malachite",                 cat = "Stone",  source = "Mining: Copper Veins & low-level chests/mobs" },
    { id = 818,   name = "Tigerseye",                 cat = "Stone",  source = "Mining: Copper & Tin Veins" },
    { id = 1210,  name = "Shadowgem",                 cat = "Stone",  source = "Mining: Copper & Tin Veins" },
    { id = 1206,  name = "Moss Agate",                cat = "Stone",  source = "Mining: Tin Veins & Iron Deposits" },
    { id = 1705,  name = "Lesser Moonstone",          cat = "Stone",  source = "Mining: Tin Veins, Iron Deposits & Silver Veins" },
    { id = 1529,  name = "Jade",                      cat = "Stone",  source = "Mining: Iron Deposits & Mithril Deposits" },
    { id = 3864,  name = "Citrine",                   cat = "Stone",  source = "Mining: Iron Deposits & Mithril Deposits" },
    { id = 7909,  name = "Aquamarine",                cat = "Stone",  source = "Mining: Mithril Deposits & Small Thorium Veins" },
    { id = 7910,  name = "Star Ruby",                 cat = "Stone",  source = "Mining: Mithril Deposits, Truesilver & Thorium Veins" },
    { id = 9262,  name = "Black Vitriol",             cat = "Stone",  source = "Mining: Mithril Deposits & Small Thorium Veins (used for Philosopher's Stone)" },
    { id = 12799, name = "Large Opal",                cat = "Stone",  source = "Mining: Small & Rich Thorium Veins" },
    { id = 12361, name = "Blue Sapphire",             cat = "Stone",  source = "Mining: Small & Rich Thorium Veins" },
    { id = 12364, name = "Huge Emerald",              cat = "Stone",  source = "Mining: Small & Rich Thorium Veins" },
    { id = 12800, name = "Azerothian Diamond",        cat = "Stone",  source = "Mining: Small & Rich Thorium Veins" },
    { id = 12363, name = "Arcane Crystal",            cat = "Stone",  source = "Mining: Small & Rich Thorium Veins (~3% drop from Rich Thorium)" },
    { id = 5500,  name = "Iridescent Pearl",          cat = "Stone",  source = "Clams: Small Barnacled Clam & Thick-shelled Clam (used for Runed Golden Rod)" },
    { id = 7971,  name = "Black Pearl",               cat = "Stone",  source = "Clams: Thick-shelled Clam & Big-mouth Clam (used for Runed Truesilver Rod & Big Black Mace)" },
    { id = 13926, name = "Golden Pearl",              cat = "Stone",  source = "Clams: Big-mouth Clam in Tanaris/Azshara/Feralas (used for Runed Arcanite Rod)" },
    { id = 11184, name = "Blue Power Crystal",        cat = "Stone",  source = "Un'Goro Crater: Blue crystal nodes (used for Thorium Bracers)" },
    { id = 11186, name = "Red Power Crystal",         cat = "Stone",  source = "Un'Goro Crater: Red crystal nodes (used for Thorium Belt & Thorium Leggings)" },
    { id = 7075,  name = "Core of Earth",             cat = "Stone",  source = "Drop: Earth Elementals in Badlands, Arathi, Silithus (used for Runed Mithril Hammer)" },
    { id = 7077,  name = "Heart of Fire",             cat = "Stone",  source = "Drop: Fire Elementals in Un'Goro, Searing Gorge, Felwood, BRD (used for Radiant Boots & Leggings)" },
    { id = 7080,  name = "Essence of Water",          cat = "Stone",  source = "Drop: Water Elementals in Felwood, EPL, Silithus, STV" },

    -- CLOTH, LEATHER & HIDES
    { id = 2589,  name = "Linen Cloth",               cat = "Cloth",  source = "Drop: Humanoids Lv 1-16", crate = "Apprentice Textiles (40x = +5 Favor)" },
    { id = 2996,  name = "Bolt of Linen Cloth",       cat = "Cloth",  source = "Tailoring (1-30): 2x Linen Cloth", crate = "Apprentice Fabrics (20x = +10 Favor)" },
    { id = 2592,  name = "Wool Cloth",                cat = "Cloth",  source = "Drop: Humanoids Lv 16-28", crate = "Journeyman Textiles (40x = +10 Favor)" },
    { id = 2997,  name = "Bolt of Woolen Cloth",      cat = "Cloth",  source = "Tailoring (55-80): 3x Wool Cloth", crate = "Journeyman Fabrics (6x = +20 Favor)" },
    { id = 4306,  name = "Silk Cloth",                cat = "Cloth",  source = "Drop: Humanoids Lv 28-40 (Scarlet Monastery, STV, Desolace)", crate = "Journeyman Textiles (40x = +10 Favor)" },
    { id = 4305,  name = "Bolt of Silk Cloth",        cat = "Cloth",  source = "Tailoring (100-120): 4x Silk Cloth", crate = "Journeyman Fabrics (10x = +20 Favor)" },
    { id = 4338,  name = "Mageweave Cloth",           cat = "Cloth",  source = "Drop: Humanoids Lv 40-50 (Tanaris, Zul'Farrak, Hinterlands, Feralas)", crate = "Expert Textiles (40x = +15 Favor)" },
    { id = 4339,  name = "Bolt of Mageweave",         cat = "Cloth",  source = "Tailoring (140-150): 5x Mageweave Cloth", crate = "Expert Fabrics (8x = +30 Favor)" },
    { id = 14047, name = "Runecloth",                 cat = "Cloth",  source = "Drop: Humanoids Lv 50-60 (WPL, EPL, Winterspring, BRD, Stratholme)", crate = "Artisan Textiles (40x = +20 Favor)" },
    { id = 14048, name = "Bolt of Runecloth",         cat = "Cloth",  source = "Tailoring (205-215): 5x Runecloth", crate = "Artisan Fabrics (8x = +40 Favor)" },
    { id = 14256, name = "Felcloth",                  cat = "Cloth",  source = "Drop: Satyrs & Demons in Felwood (Jaedenar/Jadefire) & Azshara (Legashi)" },
    { id = 14342, name = "Mooncloth",                 cat = "Cloth",  source = "Tailoring (250, 96h CD at a Moonwell): 2x Felcloth" },
    { id = 14227, name = "Ironweb Spider Silk",       cat = "Cloth",  source = "Drop: Level 48-60 Spiders in Searing Gorge, EPL, Winterspring, LBRS (used for Runecloth Cuffs & Shoulders)" },
    { id = 2934,  name = "Ruined Leather Scraps",     cat = "Cloth",  source = "Skinning (1-75): Starter zone beasts Lv 1-10 (Durotar Boars / Elwynn Wolves)" },
    { id = 2318,  name = "Light Leather",             cat = "Cloth",  source = "Skinning (1-100): Beasts Lv 1-20 (or craft 3x Ruined Leather Scraps at LW 1)", crate = "Apprentice Textiles (20x = +5 Favor)" },
    { id = 783,   name = "Light Hide",                cat = "Cloth",  source = "Skinning (1-100): Rare drop when skinning Light Leather beasts" },
    { id = 4231,  name = "Cured Light Hide",          cat = "Cloth",  source = "Leatherworking (30-40): 1x Light Hide + 1x Salt", crate = "Apprentice Fabrics (2x = +10 Favor)" },
    { id = 2319,  name = "Medium Leather",            cat = "Cloth",  source = "Skinning (75-150): Beasts Lv 16-27 (Barrens Raptors, Loch Modan Bears/Boars, Wetlands Raptors)", crate = "Journeyman Textiles (20x = +10 Favor)" },
    { id = 4232,  name = "Medium Hide",               cat = "Cloth",  source = "Skinning (75-150): Rare drop when skinning Medium Leather beasts" },
    { id = 4233,  name = "Cured Medium Hide",         cat = "Cloth",  source = "Leatherworking (80-95): 1x Medium Hide + 1x Salt", crate = "Journeyman Fabrics (2x = +20 Favor)" },
    { id = 4234,  name = "Heavy Leather",             cat = "Cloth",  source = "Skinning (150-200): Beasts Lv 26-38 (Hillsbrad Foothill Caverns Yetis / Duskwood Worgen, or 5x Medium Leather at LW 125)", crate = "Expert Textiles (20x = +15 Favor)" },
    { id = 4235,  name = "Heavy Hide",                cat = "Cloth",  source = "Skinning (150-200): Rare drop when skinning Heavy Leather beasts" },
    { id = 4236,  name = "Cured Heavy Hide",          cat = "Cloth",  source = "Leatherworking (130-143): 1x Heavy Hide + 3x Salt", crate = "Expert Fabrics (2x = +30 Favor)" },
    { id = 4304,  name = "Thick Leather",             cat = "Cloth",  source = "Skinning (185-260): Beasts Lv 38-48 (Feralas Feral Scar Vale Yetis, STV, Tanaris)", crate = "Artisan Textiles (20x = +20 Favor)" },
    { id = 8169,  name = "Thick Hide",                cat = "Cloth",  source = "Skinning (185-260): Rare drop when skinning Thick Leather beasts" },
    { id = 8172,  name = "Cured Thick Hide",          cat = "Cloth",  source = "Leatherworking (180): 1x Thick Hide + 1x Deeprock Salt", crate = "Artisan Fabrics (2x = +40 Favor)" },
    { id = 8170,  name = "Rugged Leather",            cat = "Cloth",  source = "Skinning (250-300): Beasts Lv 48-60 (Un'Goro Dinosaurs, Feralas Yetis, Winterspring)", crate = "Artisan Textiles (20x = +20 Favor)" },
    { id = 15417, name = "Devilsaur Leather",         cat = "Cloth",  source = "Skinning (270-300): Devilsaurs in Un'Goro Crater (Lv 54-55 Elite)" },

    -- HERBS & SEEDS
    { id = 2447,  name = "Peacebloom",                cat = "Herbs",  source = "Herbalism (1-70): Starter zones (Durotar, Mulgore, Tirisfal, Elwynn, Dun Morogh, Teldrassil, Zephras)", crate = "Apprentice Herbs (20x = +5 Favor)" },
    { id = 765,   name = "Silverleaf",                cat = "Herbs",  source = "Herbalism (1-70): Starter zones (near trees)", crate = "Apprentice Herbs (20x = +5 Favor)" },
    { id = 2449,  name = "Earthroot",                 cat = "Herbs",  source = "Herbalism (15-70): Starter zones (cliffs & hills)", crate = "Apprentice Herbs (10x = +5 Favor)" },
    { id = 785,   name = "Mageroyal",                 cat = "Herbs",  source = "Herbalism (50-115): Darkshore, Silverpine, Loch Modan, Barrens, Westfall", crate = "Apprentice Herbs (10x = +5 Favor)" },
    { id = 2450,  name = "Briarthorn",                cat = "Herbs",  source = "Herbalism (70-115): Darkshore, Silverpine, Loch Modan, Hillsbrad, Barrens", crate = "Apprentice Herbs (10x = +5 Favor)" },
    { id = 2452,  name = "Swiftthistle",              cat = "Herbs",  source = "Herbalism: Bonus drop when gathering Mageroyal or Briarthorn (used for Thistle Tea & Fermenter)" },
    { id = 3820,  name = "Stranglekelp",              cat = "Herbs",  source = "Herbalism (85-170): Underwater along coastlines (Darkshore, Silverpine, Wetlands, Hillsbrad, STV)", crate = "Journeyman Herbs (10x = +10 Favor)" },
    { id = 2453,  name = "Bruiseweed",                cat = "Herbs",  source = "Herbalism (100-170): Hillsbrad Foothills, Stonetalon Mountains, Ashenvale, Wetlands (used for First Aid Healing Potion)", crate = "Journeyman Herbs (10x = +10 Favor)" },
    { id = 3355,  name = "Wild Steelbloom",           cat = "Herbs",  source = "Herbalism (115-170): Hillsbrad Foothills, Stonetalon Mountains, Arathi, Barrens, STV", crate = "Journeyman Herbs (10x = +10 Favor)" },
    { id = 3369,  name = "Grave Moss",                cat = "Herbs",  source = "Herbalism (120-170): Graveyards in Duskwood, Wetlands, Arathi, Desolace, Scarlet Monastery", crate = "Journeyman Herbs (10x = +10 Favor)" },
    { id = 3356,  name = "Kingsblood",                cat = "Herbs",  source = "Herbalism (125-205): Hillsbrad, Stonetalon (Area 3), STV, Arathi, Wetlands", crate = "Journeyman Herbs (10x = +10 Favor)" },
    { id = 3357,  name = "Liferoot",                  cat = "Herbs",  source = "Herbalism (150-205): Near water in Hillsbrad, STV, Arathi, Wetlands, Feralas", crate = "Earthly Expert Herbs (20x = +15 Favor)" },
    { id = 3818,  name = "Fadeleaf",                  cat = "Herbs",  source = "Herbalism (160-205): Stranglethorn Vale, Arathi Highlands, Swamp of Sorrows", crate = "Earthly Expert Herbs (10x = +15 Favor)" },
    { id = 3821,  name = "Goldthorn",                 cat = "Herbs",  source = "Herbalism (170-215): Stranglethorn Vale, Arathi Highlands, Feralas, Dustwallow", crate = "Earthly Expert Herbs (10x = +15 Favor)" },
    { id = 3358,  name = "Khadgar's Whisker",         cat = "Herbs",  source = "Herbalism (185-230): Stranglethorn Vale, Arathi Highlands, Hinterlands, Swamp of Sorrows", crate = "Earthly Expert Herbs (10x = +15 Favor)" },
    { id = 3819,  name = "Wintersbite",               cat = "Herbs",  source = "Herbalism (195-235): Alterac Mountains", crate = "Flowering Expert Herbs (10x = +15 Favor)" },
    { id = 4625,  name = "Firebloom",                 cat = "Herbs",  source = "Herbalism (205-250): Tanaris, Searing Gorge, Badlands, Blasted Lands (used for Wizard Oil & Philosopher's Stone)", crate = "Flowering Expert Herbs (10x = +15 Favor)" },
    { id = 8831,  name = "Purple Lotus",              cat = "Herbs",  source = "Herbalism (210-270): Tanaris, The Hinterlands, Feralas, Felwood, Ashenvale (used for Lesser Mana Oil)", crate = "Flowering Expert Herbs (20x = +15 Favor)" },
    { id = 8836,  name = "Arthas' Tears",             cat = "Herbs",  source = "Herbalism (220-270): Western & Eastern Plaguelands, Felwood, Razorfen Downs", crate = "Flowering Expert Herbs (10x = +15 Favor)" },
    { id = 8838,  name = "Sungrass",                  cat = "Herbs",  source = "Herbalism (230-300): The Hinterlands, Felwood, Feralas, Un'Goro, Azshara (used for Elixir of Greater Defense & Superior Mana)", crate = "Earthly Artisan Herbs (20x = +20 Favor)" },
    { id = 8839,  name = "Blindweed",                 cat = "Herbs",  source = "Herbalism (235-285): Near water in Swamp of Sorrows & Un'Goro Crater (used for Elixir of Greater Intellect & Superior Mana)", crate = "Earthly Artisan Herbs (10x = +20 Favor)" },
    { id = 8845,  name = "Ghost Mushroom",            cat = "Herbs",  source = "Herbalism (245-290): Caves in The Hinterlands (Skulk Rock), Maraudon, Un'Goro, Dire Maul", crate = "Earthly Artisan Herbs (10x = +20 Favor)" },
    { id = 8846,  name = "Gromsblood",                cat = "Herbs",  source = "Herbalism (250-300): Felwood, Blasted Lands, Desolace (Mannoroc Coven), Ashenvale (Demon Fall Canyon)", crate = "Earthly Artisan Herbs (10x = +20 Favor)" },
    { id = 13464, name = "Golden Sansam",             cat = "Herbs",  source = "Herbalism (260-300): The Hinterlands, Felwood, Un'Goro, Azshara, Feralas (used for First Aid Major Healing Potion)", crate = "Earthly Artisan Herbs (10x = +20 Favor)" },
    { id = 13463, name = "Dreamfoil",                 cat = "Herbs",  source = "Herbalism (270-300): Felwood, Un'Goro Crater, Azshara, Eastern Plaguelands, Silithus", crate = "Flowering Artisan Herbs (20x = +20 Favor)" },
    { id = 13465, name = "Mountain Silversage",       cat = "Herbs",  source = "Herbalism (280-300): Felwood, Winterspring, Un'Goro Crater, Azshara, EPL", crate = "Flowering Artisan Herbs (20x = +20 Favor)" },
    { id = 13466, name = "Plaguebloom",               cat = "Herbs",  source = "Herbalism (285-300): Felwood, Western & Eastern Plaguelands", crate = "Flowering Artisan Herbs (20x = +20 Favor)" },
    { id = 13467, name = "Icecap",                    cat = "Herbs",  source = "Herbalism (290-300): Winterspring", crate = "Flowering Artisan Herbs (20x = +20 Favor)" },
    { id = 13468, name = "Black Lotus",               cat = "Herbs",  source = "Herbalism (300): Rare spawn in Eastern Plaguelands, Winterspring, Burning Steppes, Silithus" },
    { id = 17034, name = "Maple Seed",                cat = "Herbs",  source = "Vendor: Enchanting/Reagent vendors & Jeeda (Stonetalon) / Dawn Brightstar (Elwynn) / Hagatha (Dalaran) — used for Minor Mana Oil" },
    { id = 17035, name = "Stranglethorn Seed",        cat = "Herbs",  source = "Vendor: Enchanting/Reagent vendors & Jeeda (Stonetalon) / Dawn Brightstar (Elwynn) / Hagatha (Dalaran) — used for Lesser Wizard Oil" },

    -- ENCHANTING DUSTS, ESSENCES, SHARDS & RODS
    { id = 247786,name = "Mote of Magic",             cat = "Ench",   source = "Vendor: Enchanting Supply vendors in capital cities, Tirisfal Glades & Zephras Isle (used for Enchanting 1-21)" },
    { id = 10940, name = "Strange Dust",              cat = "Ench",   source = "Disenchanting: Green armor Lv 1-20", crate = "Apprentice Curiosities (20x = +5 Favor)" },
    { id = 11083, name = "Soul Dust",                 cat = "Ench",   source = "Disenchanting: Green armor Lv 21-30", crate = "Journeyman Curiosities (20x = +10 Favor)" },
    { id = 11137, name = "Vision Dust",               cat = "Ench",   source = "Disenchanting: Green armor Lv 31-40", crate = "Expert Curiosities (20x = +15 Favor)" },
    { id = 11176, name = "Dream Dust",                cat = "Ench",   source = "Disenchanting: Green armor Lv 41-50", crate = "Artisan Curiosities (20x = +20 Favor)" },
    { id = 16204, name = "Illusion Dust",             cat = "Ench",   source = "Disenchanting: Green armor Lv 51-60" },
    { id = 10938, name = "Lesser Magic Essence",      cat = "Ench",   source = "Disenchanting: Green weapons Lv 1-15 (or right-click Greater Magic Essence for 3x)" },
    { id = 10939, name = "Greater Magic Essence",     cat = "Ench",   source = "Disenchanting: Green weapons Lv 16-20 (or combine 3x Lesser Magic Essence)", crate = "Apprentice Curiosities (4x = +5 Favor)" },
    { id = 11082, name = "Greater Astral Essence",    cat = "Ench",   source = "Disenchanting: Green weapons Lv 26-30", crate = "Journeyman Curiosities (4x = +10 Favor)" },
    { id = 11135, name = "Greater Mystic Essence",    cat = "Ench",   source = "Disenchanting: Green weapons Lv 36-40", crate = "Expert Curiosities (4x = +15 Favor)" },
    { id = 11174, name = "Lesser Nether Essence",     cat = "Ench",   source = "Disenchanting: Green weapons Lv 41-45" },
    { id = 11175, name = "Greater Nether Essence",    cat = "Ench",   source = "Disenchanting: Green weapons Lv 46-50", crate = "Artisan Curiosities (4x = +20 Favor)" },
    { id = 16203, name = "Greater Eternal Essence",   cat = "Ench",   source = "Disenchanting: Green weapons Lv 56-60" },
    { id = 10978, name = "Small Glimmering Shard",    cat = "Ench",   source = "Disenchanting: Blue items Lv 16-20", crate = "Apprentice Curiosities (6x = +5 Favor)" },
    { id = 11084, name = "Large Glimmering Shard",    cat = "Ench",   source = "Disenchanting: Blue items Lv 21-25", crate = "Apprentice Curiosities (2x = +5 Favor)" },
    { id = 11138, name = "Small Glowing Shard",       cat = "Ench",   source = "Disenchanting: Blue items Lv 26-30", crate = "Journeyman Curiosities (6x = +10 Favor)" },
    { id = 11139, name = "Large Glowing Shard",       cat = "Ench",   source = "Disenchanting: Blue items Lv 31-35", crate = "Journeyman Curiosities (2x = +10 Favor)" },
    { id = 11177, name = "Small Radiant Shard",       cat = "Ench",   source = "Disenchanting: Blue items Lv 36-40", crate = "Expert Curiosities (6x = +15 Favor)" },
    { id = 11178, name = "Large Radiant Shard",       cat = "Ench",   source = "Disenchanting: Blue items Lv 41-45", crate = "Expert Curiosities (2x = +15 Favor)" },
    { id = 14343, name = "Small Brilliant Shard",     cat = "Ench",   source = "Disenchanting: Blue items Lv 46-50", crate = "Artisan Curiosities (6x = +20 Favor)" },
    { id = 14344, name = "Large Brilliant Shard",     cat = "Ench",   source = "Disenchanting: Blue items Lv 51-60", crate = "Artisan Curiosities (2x = +20 Favor)" },
    { id = 6217,  name = "Copper Rod",                cat = "Ench",   source = "Vendor: Sold by Enchanting Supply & Trade Goods vendors near your trainer" },
    { id = 6338,  name = "Silver Rod",                cat = "Ench",   source = "Blacksmithing (100): 1x Silver Bar + 2x Rough Grinding Stone (buy on AH for Runed Silver Rod at Ench 109)" },
    { id = 11128, name = "Golden Rod",                cat = "Ench",   source = "Blacksmithing (150): 1x Gold Bar + 2x Coarse Grinding Stone (buy on AH for Runed Golden Rod at Ench 150)" },
    { id = 11144, name = "Truesilver Rod",            cat = "Ench",   source = "Blacksmithing (200): 1x Truesilver Bar + 1x Heavy Grinding Stone (buy on AH for Runed Truesilver Rod at Ench 200)" },
    { id = 16206, name = "Arcanite Rod",              cat = "Ench",   source = "Blacksmithing (275): 3x Arcanite Bar + 1x Dense Grinding Stone (buy on AH for Runed Arcanite Rod at Ench 299)" },

    -- FISH & COOKING / ALCHEMY INGREDIENTS
    { id = 6291,  name = "Raw Brilliant Smallfish",   cat = "Fish",   source = "Fishing (1-75): Starter zones & Capital Cities (used for Cooking 1-50 & Fishing Camp Fish Bowl)" },
    { id = 6303,  name = "Raw Slitherskin Mackerel",  cat = "Fish",   source = "Fishing (1-75): Durotar, Tirisfal, Teldrassil, Darkshore, Westfall (used for Cooking 1-50)" },
    { id = 6289,  name = "Raw Longjaw Mud Snapper",   cat = "Fish",   source = "Fishing (50-150): Capital Cities, Barrens, Loch Modan, Wetlands, Silverpine (used for Cooking 50-100)" },
    { id = 6361,  name = "Raw Rainbow Fin Albacore",  cat = "Fish",   source = "Fishing (50-150): Darkshore, Westfall, Wetlands, Ashenvale, Hillsbrad (used for Cooking 50-100)" },
    { id = 6308,  name = "Raw Bristle Whisker Catfish",cat = "Fish",  source = "Fishing (100-175): Capital Cities, Barrens, Hillsbrad, Wetlands, Ashenvale, STV (used for Cooking 100-150)" },
    { id = 6358,  name = "Oily Blackmouth",           cat = "Fish",   source = "Fishing (75-175): Coastlines in Darkshore, Wetlands, Barrens, Silverpine, Westfall, STV (used for Blackmouth Oil)" },
    { id = 6359,  name = "Firefin Snapper",           cat = "Fish",   source = "Fishing (150-225): Dustwallow, STV, Desolace, Arathi, Tanaris (used for Alchemy Fire Oil 130-150)" },
    { id = 8365,  name = "Raw Mithril Head Trout",    cat = "Fish",   source = "Fishing (150-225): Dustwallow, Arathi, Alterac, Desolace, STV, Hinterlands (used for Cooking 175-225 & Fishing Rack)" },
    { id = 4603,  name = "Raw Spotted Yellowtail",    cat = "Fish",   source = "Fishing (175-275): Dustwallow, Tanaris, STV, Desolace, Swamp of Sorrows (used for Cooking 225-285)" },
    { id = 13758, name = "Raw Redgill",               cat = "Fish",   source = "Fishing (225-300): Felwood, Feralas, Hinterlands, Un'Goro, WPL, EPL (used for Cooking 225-300)" },
    { id = 13759, name = "Raw Nightfin Snapper",      cat = "Fish",   source = "Fishing (225-300, Night): Felwood, Feralas, Moonglade, Un'Goro, Winterspring (used for Cooking Nightfin Soup 285-300)" },
    { id = 13422, name = "Stonescale Eel",            cat = "Fish",   source = "Fishing (225-300): Tanaris, Feralas, Azshara, STV Coast (used for Alchemy Stonescale Oil 250-260)" },
    { id = 5504,  name = "Tangy Clam Meat",           cat = "Fish",   source = "Clams: Thick-shelled Clam from Nagas/Murlocs Lv 25-40 (used for Cooking Goblin Deviled Clams 150-175)" },
    { id = 7974,  name = "Zesty Clam Meat",           cat = "Fish",   source = "Clams: Big-mouth Clam from Nagas/Murlocs/Turtles Lv 40-55 (10x needed for Artisan Cooking quest at 225)" },
    { id = 12184, name = "Raptor Flesh",              cat = "Fish",   source = "Drop: Raptors Lv 30-45 in Arathi Highlands, Dustwallow Marsh, Stranglethorn Vale (used for Cooking Roast Raptor 175-225)" },
    { id = 12207, name = "Giant Egg",                 cat = "Fish",   source = "Drop: Owlbeasts & Roc birds Lv 40-55 in Tanaris, Hinterlands, Winterspring, Blasted Lands (12x for Artisan Cooking quest)" },
    { id = 3174,  name = "Spider Ichor",              cat = "Fish",   source = "Drop: Spiders Lv 10-30 in Silverpine, Hillsbrad, Duskwood, Ashenvale, Wetlands (used for First Aid Simple Poultice 90-125)" },

    -- VENDOR SUPPLIES, PARTS & CAMP MATERIALS
    { id = 8932,  name = "Alterac Swiss",             cat = "Vendor", source = "Vendor (20x for Artisan Cooking quest): Innkeeper Abeqwa (Freewind Post - Horde) / Ben Trias (SW) & Dwane Wertle (Theramore - Alliance)" },
    { id = 2723,  name = "Bottle of Dalaran Noir",    cat = "Vendor", source = "Vendor (First Aid Simple Poultice 90-125): Barkeep Morag (Org) / Roberto & Elly (SW) / Bruuk (IF) / Nixxrax Fillamug (Booty Bay)" },
    { id = 2678,  name = "Mild Spices",               cat = "Vendor", source = "Vendor: Sold by Cooking Supply vendors near your Cooking trainer" },
    { id = 2692,  name = "Hot Spices",                cat = "Vendor", source = "Vendor: Sold by Cooking Supply vendors in capital cities (not sold in starting zones)" },
    { id = 3713,  name = "Soothing Spices",           cat = "Vendor", source = "Vendor: Sold by Cooking Supply vendors in capital cities & mid/high-level towns" },
    { id = 3371,  name = "Empty Vial",                cat = "Vendor", source = "Vendor: Sold by Alchemy Supply & Trade Goods vendors near your trainer" },
    { id = 3372,  name = "Leaded Vial",               cat = "Vendor", source = "Vendor: Sold by Alchemy Supply vendors in capital cities" },
    { id = 8925,  name = "Crystal Vial",              cat = "Vendor", source = "Vendor: Sold by Alchemy Supply vendors in capital cities & Mishta in Silithus" },
    { id = 4470,  name = "Simple Wood",               cat = "Vendor", source = "Vendor: Sold by Trade/Cooking/Engineering Supply vendors (used for Basic Campfire Kit & Camp Blueprints)" },
    { id = 4289,  name = "Salt",                      cat = "Vendor", source = "Vendor: Sold by Leatherworking Supply & Trade vendors (used for Cured Light/Medium/Heavy Hides)" },
    { id = 14341, name = "Rune Thread",               cat = "Vendor", source = "Vendor: Sold by Tailoring & Leatherworking Supply vendors in capital cities (not sold in Theramore!)" },
    { id = 2605,  name = "Green Dye",                 cat = "Vendor", source = "Vendor: Sold by Tailoring & Leatherworking Supply vendors — Tamar (Orgrimmar) / Bombus Finespindle (Ironforge)" },
    { id = 7071,  name = "Iron Buckle",               cat = "Vendor", source = "Blacksmithing (150): 1x Iron Bar (makes 2) — used for Leatherworking Barbaric Harness (175-185)" },
    { id = 15994, name = "Thorium Widget",            cat = "Vendor", source = "Engineering (260, Schematic from Sovik in Org / Gearcutter in IF): 3x Thorium Bar + 1x Runecloth", crate = "Artisan Parts (5x = +40 Favor)" },
    { id = 16000, name = "Thorium Tube",              cat = "Vendor", source = "Engineering (275, Schematic BoP from Xizzer in Winterspring / Kor'gar in Riverglades): 6x Thorium Bar", crate = "Artisan Parts (2x = +40 Favor)" },
}

local NOTABLE_RECIPES = {
    -- ALCHEMY
    { name = "Elixir of Minor Defense",               prof = "Alchemy",        skill = 1,   source = "Alchemy Apprentice Trainer", mats = { { id = 765, name = "Silverleaf", qty = 1 }, { id = 2447, name = "Peacebloom", qty = 1 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    { name = "Elixir of Minor Fortitude",             prof = "Alchemy",        skill = 50,  source = "Alchemy Journeyman Trainer", mats = { { id = 2449, name = "Earthroot", qty = 2 }, { id = 2447, name = "Peacebloom", qty = 1 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    { name = "Rage Potion",                           prof = "Alchemy",        skill = 60,  source = "Vendor: Hagrus (Org) / Ranik (Ratchet) / Xandar Goodbeard (Loch Modan)", mats = { { id = 5635, name = "Sharp Claw", qty = 1 }, { id = 2450, name = "Briarthorn", qty = 1 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    { name = "Elixir of Wisdom",                      prof = "Alchemy",        skill = 90,  source = "Alchemy Journeyman Trainer", mats = { { id = 785, name = "Mageroyal", qty = 1 }, { id = 2450, name = "Briarthorn", qty = 2 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    { name = "Fire Oil (Makes 2)",                    prof = "Alchemy",        skill = 130, source = "Alchemy Journeyman Trainer", mats = { { id = 6359, name = "Firefin Snapper", qty = 2 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    { name = "Elixir of Fire Power",                  prof = "Alchemy",        skill = 140, source = "Alchemy Expert Trainer", mats = { { id = 6371, name = "Fire Oil", qty = 2 }, { id = 3356, name = "Kingsblood", qty = 1 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Mana Potion",                           prof = "Alchemy",        skill = 160, source = "Alchemy Expert Trainer (UC / Darnassus / Shurome in Felwood)", mats = { { id = 3820, name = "Stranglekelp", qty = 1 }, { id = 3356, name = "Kingsblood", qty = 1 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Nature Protection Potion",              prof = "Alchemy",        skill = 190, source = "Vendor BoP: Alchemist Pestlezugg (Tanaris) / Glyx (Booty Bay) / Bronk (Mojache) / Logannas (Feathermoon)", mats = { { id = 3357, name = "Liferoot", qty = 1 }, { id = 3820, name = "Stranglekelp", qty = 1 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Philosopher's Stone",                   prof = "Alchemy",        skill = 225, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris - required for all Transmutes)", mats = { { id = 3575, name = "Iron Bar", qty = 4 }, { id = 9262, name = "Black Vitriol", qty = 1 }, { id = 8831, name = "Purple Lotus", qty = 4 }, { id = 4625, name = "Firebloom", qty = 4 } } },
    { name = "Elixir of Greater Intellect",           prof = "Alchemy",        skill = 235, source = "Alchemy Artisan Trainer (Stonard / Feathermoon / Shurome in Felwood)", mats = { { id = 8839, name = "Blindweed", qty = 1 }, { id = 3358, name = "Khadgar's Whisker", qty = 1 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },
    { name = "Stonescale Oil (Makes 2)",              prof = "Alchemy",        skill = 250, source = "Alchemy Artisan Trainer", mats = { { id = 13422, name = "Stonescale Eel", qty = 1 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Elixir of Greater Defense",             prof = "Alchemy",        skill = 265, source = "Vendor (Recipe: Elixir of Superior Defense): Kor'geld (Org) / Soolie Berryfizz (IF)", mats = { { id = 13423, name = "Stonescale Oil", qty = 2 }, { id = 8838, name = "Sungrass", qty = 1 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },
    { name = "Superior Mana Potion",                  prof = "Alchemy",        skill = 260, source = "Vendor: Algernon (Undercity) / Ulthir (Darnassus)", mats = { { id = 8838, name = "Sungrass", qty = 2 }, { id = 8839, name = "Blindweed", qty = 2 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },
    { name = "Transmute: Arcanite (47hr CD)",         prof = "Alchemy",        skill = 275, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris - 5g)", mats = { { id = 12359, name = "Thorium Bar", qty = 1 }, { id = 12363, name = "Arcane Crystal", qty = 1 } } },
    { name = "Flask of the Titans",                   prof = "Alchemy",        skill = 300, source = "Drop: Ras Frostwhisper (Scholomance) — requires Alchemy Laboratory camp station", mats = { { id = 13468, name = "Black Lotus", qty = 1 }, { id = 13466, name = "Plaguebloom", qty = 10 }, { id = 13423, name = "Stonescale Oil", qty = 30 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },

    -- BLACKSMITHING
    { name = "Green Iron Bracers",                    prof = "Blacksmithing",  skill = 140, source = "Expert Trainer: Saru Steelfury (Org) / Bengus Deepforge (IF)", mats = { { id = 3575, name = "Iron Bar", qty = 6 }, { id = 2605, name = "Green Dye", qty = 1 } } },
    { name = "Golden Scale Bracers",                  prof = "Blacksmithing",  skill = 185, source = "Expert Trainer: Saru Steelfury (Org) / Bengus Deepforge (IF)", mats = { { id = 3859, name = "Steel Bar", qty = 5 }, { id = 3486, name = "Heavy Grinding Stone", qty = 2 } } },
    { name = "Mithril Plate Pants",                   prof = "Blacksmithing",  skill = 195, source = "Expert Trainer: Saru Steelfury (Org) / Bengus Deepforge (IF)", mats = { { id = 3860, name = "Mithril Bar", qty = 12 } } },
    { name = "Mithril Spurs",                         prof = "Blacksmithing",  skill = 210, source = "World Drop Plans (AH - huge bar saver for 210-245!)", mats = { { id = 3860, name = "Mithril Bar", qty = 4 }, { id = 7966, name = "Solid Grinding Stone", qty = 3 } } },
    { name = "Mithril Coif",                          prof = "Blacksmithing",  skill = 215, source = "Artisan Trainer: Brikk Keencraft (Booty Bay)", mats = { { id = 3860, name = "Mithril Bar", qty = 10 }, { id = 4338, name = "Mageweave Cloth", qty = 6 } } },
    { name = "Big Black Mace",                        prof = "Blacksmithing",  skill = 230, source = "Artisan Trainer: Brikk Keencraft (Booty Bay)", mats = { { id = 3860, name = "Mithril Bar", qty = 16 }, { id = 7971, name = "Black Pearl", qty = 1 }, { id = 1210, name = "Shadowgem", qty = 4 }, { id = 7966, name = "Solid Grinding Stone", qty = 1 }, { id = 4304, name = "Thick Leather", qty = 2 } } },
    { name = "Dazzling Mithril Rapier",               prof = "Blacksmithing",  skill = 240, source = "World Drop Plans (AH)", mats = { { id = 3860, name = "Mithril Bar", qty = 14 }, { id = 7909, name = "Aquamarine", qty = 1 }, { id = 1705, name = "Lesser Moonstone", qty = 2 }, { id = 1206, name = "Moss Agate", qty = 2 }, { id = 7966, name = "Solid Grinding Stone", qty = 1 }, { id = 4338, name = "Mageweave Cloth", qty = 2 } } },
    { name = "Runed Mithril Hammer",                  prof = "Blacksmithing",  skill = 245, source = "World Drop Plans (AH)", mats = { { id = 3860, name = "Mithril Bar", qty = 18 }, { id = 7075, name = "Core of Earth", qty = 2 }, { id = 7966, name = "Solid Grinding Stone", qty = 1 }, { id = 4304, name = "Thick Leather", qty = 4 } } },
    { name = "Thorium Bracers",                       prof = "Blacksmithing",  skill = 245, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 12 }, { id = 11184, name = "Blue Power Crystal", qty = 4 } } },
    { name = "Thorium Belt",                          prof = "Blacksmithing",  skill = 245, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 12 }, { id = 11186, name = "Red Power Crystal", qty = 4 } } },
    { name = "Imperial Plate Belt",                   prof = "Blacksmithing",  skill = 240, source = "Quest: Derotain Mudsipper (Tanaris, Lv 50, +20 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 22 }, { id = 8170, name = "Rugged Leather", qty = 6 }, { id = 7909, name = "Aquamarine", qty = 1 } } },
    { name = "Imperial Plate Bracers",                prof = "Blacksmithing",  skill = 245, source = "Quest: Derotain Mudsipper (Tanaris, Lv 50, +20 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 20 }, { id = 7910, name = "Star Ruby", qty = 1 } } },
    { name = "Radiant Boots",                         prof = "Blacksmithing",  skill = 270, source = "World Drop Plans (AH - best for 270-290)", mats = { { id = 12359, name = "Thorium Bar", qty = 14 }, { id = 7077, name = "Heart of Fire", qty = 4 } } },
    { name = "Radiant Leggings",                      prof = "Blacksmithing",  skill = 290, source = "World Drop Plans (AH - best for 290-300)", mats = { { id = 12359, name = "Thorium Bar", qty = 20 }, { id = 7077, name = "Heart of Fire", qty = 4 } } },
    { name = "Thorium Leggings",                      prof = "Blacksmithing",  skill = 275, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 26 }, { id = 11186, name = "Red Power Crystal", qty = 4 } } },
    { name = "Imperial Plate Boots",                  prof = "Blacksmithing",  skill = 270, source = "Quest: Derotain Mudsipper (Tanaris, +40 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 34 }, { id = 7910, name = "Star Ruby", qty = 1 }, { id = 7909, name = "Aquamarine", qty = 1 } } },
    { name = "Imperial Plate Leggings",               prof = "Blacksmithing",  skill = 290, source = "Quest: Derotain Mudsipper (Tanaris, +60 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 44 }, { id = 7910, name = "Star Ruby", qty = 2 } } },
    { name = "Lionheart Helm",                        prof = "Blacksmithing",  skill = 300, source = "World Drop Plans (Raid / Lv 60)", mats = { { id = 12359, name = "Thorium Bar", qty = 80 }, { id = 12360, name = "Arcanite Bar", qty = 12 }, { id = 12361, name = "Blue Sapphire", qty = 10 } } },
    { name = "Arcanite Reaper",                       prof = "Blacksmithing",  skill = 300, source = "Drop: Bannok Grimaxe (LBRS)", mats = { { id = 12360, name = "Arcanite Bar", qty = 20 }, { id = 12799, name = "Large Opal", qty = 2 } } },

    -- ENCHANTING
    { name = "Runed Copper Rod",                      prof = "Enchanting",     skill = 1,   source = "Enchanting Apprentice Trainer", mats = { { id = 6217, name = "Copper Rod", qty = 1 }, { id = 247786, name = "Mote of Magic", qty = 1 } } },
    { name = "Enchant Bracer - Inferior Stamina",     prof = "Enchanting",     skill = 1,   source = "Enchanting Apprentice Trainer (Forever recipe 2-21)", mats = { { id = 247786, name = "Mote of Magic", qty = 1 } } },
    { name = "Enchant Chest - Inferior Stamina",      prof = "Enchanting",     skill = 20,  source = "Enchanting Apprentice Trainer (Forever recipe 21-85)", mats = { { id = 10940, name = "Strange Dust", qty = 1 } } },
    { name = "Runed Silver Rod",                      prof = "Enchanting",     skill = 100, source = "Enchanting Journeyman Trainer", mats = { { id = 6338, name = "Silver Rod", qty = 1 }, { id = 10940, name = "Strange Dust", qty = 3 }, { id = 10938, name = "Lesser Magic Essence", qty = 4 }, { id = 1210, name = "Shadowgem", qty = 1 } } },
    { name = "Enchant 2H Weapon - Lesser Intellect",  prof = "Enchanting",     skill = 100, source = "Vendor: Kithas (Org) / Nata (TB) / Leo Sarn (Silverpine) / Tilli Thistlefuzz (IF)", mats = { { id = 10938, name = "Lesser Magic Essence", qty = 4 } } },
    { name = "Runed Golden Rod",                      prof = "Enchanting",     skill = 150, source = "Enchanting Expert Trainer (Hgarth in Stonetalon / Kitta in Elwynn / Dalaran)", mats = { { id = 11128, name = "Golden Rod", qty = 1 }, { id = 5500, name = "Iridescent Pearl", qty = 1 }, { id = 11082, name = "Greater Astral Essence", qty = 1 }, { id = 11083, name = "Soul Dust", qty = 1 } } },
    { name = "Minor Mana Oil",                        prof = "Enchanting",     skill = 150, source = "Vendor: Capital City Enchanting Supply vendors (next to trainer)", mats = { { id = 11083, name = "Soul Dust", qty = 1 }, { id = 17034, name = "Maple Seed", qty = 2 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Enchant Boots - Lesser Agility",        prof = "Enchanting",     skill = 160, source = "Enchanting Expert Trainer", mats = { { id = 11083, name = "Soul Dust", qty = 1 } } },
    { name = "Runed Truesilver Rod",                  prof = "Enchanting",     skill = 200, source = "Enchanting Expert Trainer", mats = { { id = 11144, name = "Truesilver Rod", qty = 1 }, { id = 7971, name = "Black Pearl", qty = 1 }, { id = 11135, name = "Greater Mystic Essence", qty = 1 }, { id = 11137, name = "Vision Dust", qty = 1 } } },
    { name = "Lesser Wizard Oil",                     prof = "Enchanting",     skill = 200, source = "Vendor: Capital City Enchanting Supply vendors (next to trainer)", mats = { { id = 11137, name = "Vision Dust", qty = 1 }, { id = 17035, name = "Stranglethorn Seed", qty = 2 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Enchant Gloves - Agility",              prof = "Enchanting",     skill = 225, source = "Artisan Trainer: Annora (Uldaman)", mats = { { id = 11137, name = "Vision Dust", qty = 1 } } },
    { name = "Lesser Mana Oil",                       prof = "Enchanting",     skill = 250, source = "Vendor: Kania (Silithus inn)", mats = { { id = 11176, name = "Dream Dust", qty = 1 }, { id = 8831, name = "Purple Lotus", qty = 1 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },
    { name = "Enchant Shield - Greater Stamina",      prof = "Enchanting",     skill = 265, source = "Vendor BoP: Daniel Bartlett (Undercity) / Mythrin'dir (Darnassus)", mats = { { id = 11176, name = "Dream Dust", qty = 6 } } },
    { name = "Wizard Oil",                            prof = "Enchanting",     skill = 275, source = "Vendor: Kania (Silithus inn)", mats = { { id = 16204, name = "Illusion Dust", qty = 3 }, { id = 4625, name = "Firebloom", qty = 2 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },
    { name = "Runed Arcanite Rod",                    prof = "Enchanting",     skill = 290, source = "Vendor BoP: Lorelae Wintersong (Nighthaven, Moonglade)", mats = { { id = 16206, name = "Arcanite Rod", qty = 1 }, { id = 13926, name = "Golden Pearl", qty = 1 }, { id = 16204, name = "Illusion Dust", qty = 10 }, { id = 16203, name = "Greater Eternal Essence", qty = 4 }, { id = 14343, name = "Small Brilliant Shard", qty = 4 }, { id = 14344, name = "Large Brilliant Shard", qty = 2 } } },
    { name = "Enchant Weapon - Crusader",             prof = "Enchanting",     skill = 300, source = "Drop: Scarlet Spellbinder (WPL)", mats = { { id = 14344, name = "Large Brilliant Shard", qty = 4 }, { id = 12811, name = "Righteous Orb", qty = 2 } } },

    -- ENGINEERING
    { name = "Rough Copper Bomb",                     prof = "Engineering",    skill = 30,  source = "Engineering Apprentice Trainer", mats = { { id = 2840, name = "Copper Bar", qty = 1 }, { id = 4359, name = "Handful of Copper Bolts", qty = 1 }, { id = 4357, name = "Rough Blasting Powder", qty = 2 }, { id = 2589, name = "Linen Cloth", qty = 1 } } },
    { name = "Bronze Tube",                           prof = "Engineering",    skill = 105, source = "Engineering Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 2 }, { id = 2880, name = "Weak Flux", qty = 1 } } },
    { name = "Standard Scope",                        prof = "Engineering",    skill = 110, source = "Engineering Journeyman Trainer", mats = { { id = 4371, name = "Bronze Tube", qty = 1 }, { id = 1206, name = "Moss Agate", qty = 1 } } },
    { name = "Explosive Sheep",                       prof = "Engineering",    skill = 150, source = "Expert Trainer: Roxxik (Org) / Springspindle Fizzlegear (IF)", mats = { { id = 4377, name = "Heavy Blasting Powder", qty = 2 }, { id = 4375, name = "Whirring Bronze Gizmo", qty = 1 }, { id = 4382, name = "Bronze Framework", qty = 1 }, { id = 2592, name = "Wool Cloth", qty = 2 } } },
    { name = "Mithril Tube",                          prof = "Engineering",    skill = 195, source = "Expert Trainer: Roxxik (Org) / Springspindle Fizzlegear (IF)", mats = { { id = 3860, name = "Mithril Bar", qty = 3 } } },
    { name = "Unstable Trigger",                      prof = "Engineering",    skill = 200, source = "Artisan Trainer: Buzzek Bracketswing (Gadgetzan) / Kaylaena (Mt Hyjal)", mats = { { id = 3860, name = "Mithril Bar", qty = 1 }, { id = 4338, name = "Mageweave Cloth", qty = 1 }, { id = 10505, name = "Solid Blasting Powder", qty = 1 } } },
    { name = "Mithril Casing",                        prof = "Engineering",    skill = 215, source = "Artisan Trainer: Buzzek Bracketswing (Gadgetzan) / Kaylaena (Mt Hyjal)", mats = { { id = 3860, name = "Mithril Bar", qty = 3 } } },
    { name = "Hi-Explosive Bomb",                     prof = "Engineering",    skill = 235, source = "Artisan Trainer: Buzzek Bracketswing (Gadgetzan) / Kaylaena (Mt Hyjal)", mats = { { id = 10561, name = "Mithril Casing", qty = 2 }, { id = 10560, name = "Unstable Trigger", qty = 1 }, { id = 10505, name = "Solid Blasting Powder", qty = 2 } } },
    { name = "Thorium Widget",                        prof = "Engineering",    skill = 260, source = "Vendor: Sovik (Orgrimmar) / Gearcutter Cogspinner (Ironforge)", mats = { { id = 12359, name = "Thorium Bar", qty = 3 }, { id = 14047, name = "Runecloth", qty = 1 } } },
    { name = "Thorium Grenade",                       prof = "Engineering",    skill = 260, source = "Vendor: Sovik (Orgrimmar) / Gearcutter Cogspinner (Ironforge)", mats = { { id = 15994, name = "Thorium Widget", qty = 1 }, { id = 12359, name = "Thorium Bar", qty = 3 }, { id = 15992, name = "Dense Blasting Powder", qty = 3 }, { id = 14047, name = "Runecloth", qty = 3 } } },
    { name = "Thorium Tube",                          prof = "Engineering",    skill = 275, source = "Vendor BoP: Xizzer Fizzbolt (Winterspring) / Kor'gar (Riverglades)", mats = { { id = 12359, name = "Thorium Bar", qty = 6 } } },
    { name = "Thorium Shells",                        prof = "Engineering",    skill = 285, source = "World Drop Schematic (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 2 }, { id = 15992, name = "Dense Blasting Powder", qty = 1 } } },

    -- LEATHERWORKING
    { name = "Cured Light Hide",                      prof = "Leatherworking", skill = 35,  source = "Leatherworking Apprentice Trainer", mats = { { id = 783, name = "Light Hide", qty = 1 }, { id = 4289, name = "Salt", qty = 1 } } },
    { name = "Cured Medium Hide",                     prof = "Leatherworking", skill = 80,  source = "Leatherworking Journeyman Trainer", mats = { { id = 4232, name = "Medium Hide", qty = 1 }, { id = 4289, name = "Salt", qty = 1 } } },
    { name = "Dark Leather Belt",                     prof = "Leatherworking", skill = 105, source = "Leatherworking Journeyman Trainer", mats = { { id = 4246, name = "Fine Leather Belt", qty = 1 }, { id = 4233, name = "Cured Medium Hide", qty = 1 }, { id = 2321, name = "Fine Thread", qty = 2 }, { id = 4340, name = "Gray Dye", qty = 1 } } },
    { name = "Cured Heavy Hide",                      prof = "Leatherworking", skill = 130, source = "Leatherworking Journeyman Trainer", mats = { { id = 4235, name = "Heavy Hide", qty = 1 }, { id = 4289, name = "Salt", qty = 3 } } },
    { name = "Barbaric Shoulders",                    prof = "Leatherworking", skill = 150, source = "Expert Trainer: Una (Thunder Bluff) / Telonis (Darnassus)", mats = { { id = 4234, name = "Heavy Leather", qty = 8 }, { id = 4236, name = "Cured Heavy Hide", qty = 1 }, { id = 2321, name = "Fine Thread", qty = 2 } } },
    { name = "Barbaric Leggings",                     prof = "Leatherworking", skill = 150, source = "Vendor BoP: Jandia (Freewind Post, 1k Needles) / Lardan (Astranaar, Ashenvale)", mats = { { id = 4234, name = "Heavy Leather", qty = 10 }, { id = 1206, name = "Moss Agate", qty = 1 }, { id = 2321, name = "Fine Thread", qty = 2 } } },
    { name = "Barbaric Harness",                      prof = "Leatherworking", skill = 175, source = "Expert Trainer: Una (Thunder Bluff) / Telonis (Darnassus)", mats = { { id = 4234, name = "Heavy Leather", qty = 14 }, { id = 2321, name = "Fine Thread", qty = 2 }, { id = 7071, name = "Iron Buckle", qty = 1 } } },
    { name = "Nightscape Headband",                   prof = "Leatherworking", skill = 185, source = "Expert Trainer: Una (Thunder Bluff) / Telonis (Darnassus)", mats = { { id = 4304, name = "Thick Leather", qty = 5 }, { id = 4291, name = "Silken Thread", qty = 2 } } },
    { name = "Nightscape Pants",                      prof = "Leatherworking", skill = 205, source = "Artisan Trainer: Hahrana Ironhide (Camp Mojache) / Drakk Stonehand (Aerie Peak)", mats = { { id = 4304, name = "Thick Leather", qty = 14 }, { id = 4291, name = "Silken Thread", qty = 4 } } },
    { name = "Wicked Leather Gauntlets",              prof = "Leatherworking", skill = 235, source = "Vendor BoP: Werg Thickblade (Tirisfal) / Leonard Porter (Chillwind Camp, WPL)", mats = { { id = 8170, name = "Rugged Leather", qty = 8 }, { id = 2325, name = "Black Dye", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Tooled Leather Boots",                  prof = "Leatherworking", skill = 240, source = "World Drop Pattern (AH)", mats = { { id = 8170, name = "Rugged Leather", qty = 8 }, { id = 6261, name = "Orange Dye", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Blue Suede Shoes",                      prof = "Leatherworking", skill = 235, source = "World Drop Pattern (AH)", mats = { { id = 8170, name = "Rugged Leather", qty = 8 }, { id = 6260, name = "Blue Dye", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Runic Leather Headband",                prof = "Leatherworking", skill = 265, source = "Vendor BoP: Jase Farlane (Light's Hope Chapel, EPL)", mats = { { id = 8170, name = "Rugged Leather", qty = 14 }, { id = 14047, name = "Runecloth", qty = 10 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Tooled Leather Bracers",                prof = "Leatherworking", skill = 270, source = "World Drop Pattern (AH)", mats = { { id = 8170, name = "Rugged Leather", qty = 10 }, { id = 6261, name = "Orange Dye", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Blue Suede Bracers",                    prof = "Leatherworking", skill = 275, source = "World Drop Pattern (AH)", mats = { { id = 8170, name = "Rugged Leather", qty = 10 }, { id = 6260, name = "Blue Dye", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Blue Suede Hat",                        prof = "Leatherworking", skill = 280, source = "World Drop Pattern (AH - requires Sewing Machine camp station)", mats = { { id = 8170, name = "Rugged Leather", qty = 16 }, { id = 6260, name = "Blue Dye", qty = 4 }, { id = 14341, name = "Rune Thread", qty = 1 } } },

    -- TAILORING
    { name = "Small Silk Pack",                       prof = "Tailoring",      skill = 125, source = "Tailoring Journeyman Trainer", mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 3 }, { id = 4234, name = "Heavy Leather", qty = 2 }, { id = 2321, name = "Fine Thread", qty = 3 } } },
    { name = "Crimson Silk Vest",                     prof = "Tailoring",      skill = 150, source = "Expert Trainer: Josef Gregorian (UC) / Georgio Bolero (SW)", mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 4 }, { id = 2604, name = "Red Dye", qty = 2 }, { id = 2321, name = "Fine Thread", qty = 2 } } },
    { name = "Black Mageweave Leggings",              prof = "Tailoring",      skill = 185, source = "Expert Trainer: Josef Gregorian (UC) / Georgio Bolero (SW)", mats = { { id = 4339, name = "Bolt of Mageweave", qty = 2 }, { id = 4291, name = "Silken Thread", qty = 3 } } },
    { name = "Red Mageweave Bag",                     prof = "Tailoring",      skill = 215, source = "Artisan Trainer: Daryl Stack (Tarren Mill) / Timothy Worthington (Theramore)", mats = { { id = 4339, name = "Bolt of Mageweave", qty = 5 }, { id = 2604, name = "Red Dye", qty = 2 }, { id = 8343, name = "Heavy Silken Thread", qty = 2 } } },
    { name = "Runecloth Belt",                        prof = "Tailoring",      skill = 215, source = "Artisan Trainer: Daryl Stack (Tarren Mill) / Timothy Worthington (Theramore)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 3 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Runecloth Gloves",                      prof = "Tailoring",      skill = 230, source = "Vendor BoP: Qia (Everlook bank, Winterspring)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 4 }, { id = 8170, name = "Rugged Leather", qty = 4 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Brightcloth Cloak",                     prof = "Tailoring",      skill = 235, source = "World Drop Pattern (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 4 }, { id = 3577, name = "Gold Bar", qty = 2 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Runecloth Cuffs",                       prof = "Tailoring",      skill = 250, source = "Quest: Kal'tinzan (Elderwild, Mt Hyjal - Horde) / Vendor BoP: Pexmit (Mt Hyjal, 10g)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 5 }, { id = 14227, name = "Ironweb Spider Silk", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Runecloth Shoulders",                   prof = "Tailoring",      skill = 260, source = "World Drop Pattern (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 7 }, { id = 14227, name = "Ironweb Spider Silk", qty = 2 }, { id = 8170, name = "Rugged Leather", qty = 4 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Wizardweave Turban",                    prof = "Tailoring",      skill = 275, source = "Rare World Drop Pattern (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 6 }, { id = 11176, name = "Dream Dust", qty = 4 }, { id = 7910, name = "Star Ruby", qty = 1 }, { id = 14341, name = "Rune Thread", qty = 1 } } },

    -- COOKING & FIRST AID
    { name = "Brilliant Smallfish",                   prof = "Cooking",        skill = 1,   source = "Vendor: Catherine Leland (SW) / Sewa Mistrunner (TB) / Lizbeth Cromwell (UC)", mats = { { id = 6291, name = "Raw Brilliant Smallfish", qty = 1 } } },
    { name = "Longjaw Mud Snapper",                   prof = "Cooking",        skill = 50,  source = "Vendor: Tansy Puddlefizz (IF) / Naal Mistrunner (TB) / Lizbeth Cromwell (UC)", mats = { { id = 6289, name = "Raw Longjaw Mud Snapper", qty = 1 } } },
    { name = "Bristle Whisker Catfish",               prof = "Cooking",        skill = 100, source = "Vendor: Catherine Leland (SW) / Naal Mistrunner (TB) / Ronald Burch (UC)", mats = { { id = 6308, name = "Raw Bristle Whisker Catfish", qty = 1 } } },
    { name = "Goblin Deviled Clams",                  prof = "Cooking",        skill = 125, source = "Cooking Trainer", mats = { { id = 5504, name = "Tangy Clam Meat", qty = 1 }, { id = 2692, name = "Hot Spices", qty = 1 } } },
    { name = "Roast Raptor",                          prof = "Cooking",        skill = 175, source = "Vendor BoP: Keena / Hammon Karwn (Arathi), Ogg'marr / Helenia Olden (Dustwallow), Nerrist (STV)", mats = { { id = 12184, name = "Raptor Flesh", qty = 1 }, { id = 2692, name = "Hot Spices", qty = 1 } } },
    { name = "Mithril Headed Trout",                  prof = "Cooking",        skill = 175, source = "Vendor: Tansy Puddlefizz (IF) / Shankys (Org) / Lizbeth Cromwell (UC) / Kelsey Yance (BB)", mats = { { id = 8365, name = "Raw Mithril Head Trout", qty = 1 } } },
    { name = "Spotted Yellowtail",                    prof = "Cooking",        skill = 225, source = "Vendor: Gikkix (Steamwheedle Port, Tanaris)", mats = { { id = 4603, name = "Raw Spotted Yellowtail", qty = 1 } } },
    { name = "Filet of Redgill",                      prof = "Cooking",        skill = 225, source = "Vendor: Kelsey Yance (Booty Bay, STV)", mats = { { id = 13758, name = "Raw Redgill", qty = 1 } } },
    { name = "Nightfin Soup",                         prof = "Cooking",        skill = 250, source = "Vendor: Gikkix (Steamwheedle Port, Tanaris)", mats = { { id = 13759, name = "Raw Nightfin Snapper", qty = 1 }, { id = 159, name = "Refreshing Spring Water", qty = 1 } } },
    { name = "Minor Healing Potion (Forever First Aid)", prof = "First Aid",   skill = 1,   source = "First Aid Apprentice Trainer", mats = { { id = 2447, name = "Peacebloom", qty = 1 }, { id = 2678, name = "Mild Spices", qty = 1 }, { id = 3371, name = "Empty Vial", qty = 1 } } },
    { name = "Simple Poultice",                       prof = "First Aid",      skill = 90,  source = "First Aid Journeyman Trainer", mats = { { id = 3174, name = "Spider Ichor", qty = 1 }, { id = 2678, name = "Mild Spices", qty = 1 }, { id = 2723, name = "Bottle of Dalaran Noir", qty = 1 } } },
    { name = "Healing Potion (Forever First Aid)",    prof = "First Aid",      skill = 125, source = "First Aid Journeyman Trainer", mats = { { id = 2453, name = "Bruiseweed", qty = 1 }, { id = 2692, name = "Hot Spices", qty = 1 }, { id = 3372, name = "Leaded Vial", qty = 1 } } },
    { name = "Major Healing Potion (Forever First Aid)", prof = "First Aid",   skill = 275, source = "Manual: Pexmit (Mt Hyjal, 8g) / Horde Quest: Ortak Lomgok (Mt Hyjal) / AH", mats = { { id = 13464, name = "Golden Sansam", qty = 1 }, { id = 3713, name = "Soothing Spices", qty = 3 }, { id = 8925, name = "Crystal Vial", qty = 1 } } },

    -- CAMPING CRAFTING STATIONS
    { name = "Camp Station: Anvil",                   prof = "Blacksmithing",  skill = 140, source = "Blueprint Drop: Gilnid (The Deadmines)", mats = { { id = 2841, name = "Bronze Bar", qty = 5 }, { id = 3478, name = "Coarse Grinding Stone", qty = 2 }, { id = 2319, name = "Medium Leather", qty = 2 } } },
    { name = "Camp Station: Master Forge",            prof = "Blacksmithing",  skill = 300, source = "Blueprint Drop: Golem Lord Argelmach (BRD)", mats = { { id = 12359, name = "Thorium Bar", qty = 5 }, { id = 8170, name = "Rugged Leather", qty = 2 } } },
    { name = "Camp Station: Fermenter",               prof = "Alchemy",        skill = 140, source = "Blueprint Drop: Rath'mael (Ruins of Lordaeron)", mats = { { id = 3372, name = "Leaded Vial", qty = 1 }, { id = 3356, name = "Kingsblood", qty = 1 }, { id = 2452, name = "Swiftthistle", qty = 1 } } },
    { name = "Camp Station: Alchemy Laboratory",      prof = "Alchemy",        skill = 300, source = "Blueprint Drop: Ras Frostwhisper (Scholomance)", mats = { { id = 8925, name = "Crystal Vial", qty = 1 }, { id = 13463, name = "Dreamfoil", qty = 2 } } },
    { name = "Camp Station: Tanning Rack",            prof = "Leatherworking", skill = 125, source = "Blueprint Drop: Razorclaw the Butcher (SFK)", mats = { { id = 2319, name = "Medium Leather", qty = 5 }, { id = 2321, name = "Fine Thread", qty = 3 }, { id = 4470, name = "Simple Wood", qty = 2 } } },
    { name = "Camp Station: Sewing Machine",          prof = "Leatherworking", skill = 300, source = "Blueprint Drop: Vectus (Scholomance)", mats = { { id = 8170, name = "Rugged Leather", qty = 5 }, { id = 14341, name = "Rune Thread", qty = 1 } } },
    { name = "Camp Station: Spinning Wheel",          prof = "Tailoring",      skill = 140, source = "Blueprint Drop: Unstable Sentinel (City of Dalaran)", mats = { { id = 4470, name = "Simple Wood", qty = 2 }, { id = 4305, name = "Bolt of Silk Cloth", qty = 5 }, { id = 2321, name = "Fine Thread", qty = 3 } } },
    { name = "Camp Station: Loom",                    prof = "Tailoring",      skill = 300, source = "Blueprint Drop: Baroness Anastari (Stratholme)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 4 }, { id = 4470, name = "Simple Wood", qty = 4 } } },
    { name = "Camp Station: Repair Bot",              prof = "Engineering",    skill = 140, source = "Blueprint Drop: Sneed (The Deadmines)", mats = { { id = 4375, name = "Whirring Bronze Gizmo", qty = 2 }, { id = 4371, name = "Bronze Tube", qty = 1 }, { id = 4234, name = "Heavy Leather", qty = 1 } } },
    { name = "Camp Station: Anarchist's Workbench",   prof = "Engineering",    skill = 300, source = "Blueprint Drop: Ezra Grimm (Stratholme)", mats = { { id = 15994, name = "Thorium Widget", qty = 2 } } },
    { name = "Camp Station: Arcane Salvager",         prof = "Enchanting",     skill = 140, source = "Blueprint Drop: Shade of the Archmage (City of Dalaran)", mats = { { id = 11137, name = "Vision Dust", qty = 2 }, { id = 11174, name = "Lesser Nether Essence", qty = 1 } } },
    { name = "Camp Station: Arcane Forge",            prof = "Enchanting",     skill = 300, source = "Blueprint Drop: Nanaya (Shaper's Terrace)", mats = { { id = 14344, name = "Large Brilliant Shard", qty = 2 }, { id = 16203, name = "Greater Eternal Essence", qty = 4 } } },
    { name = "Camp Station: Iron Oven",               prof = "Cooking",        skill = 300, source = "Blueprint Drop: Quartermaster Zigris (LBRS)", mats = { { id = 30817, name = "Simple Flour", qty = 10 }, { id = 159, name = "Refreshing Spring Water", qty = 5 }, { id = 3713, name = "Soothing Spices", qty = 4 } } },
}

local activeCodexSub = "MATERIALS"
local matCat = "ALL"
local matSearch = ""
local selectedMat = nil

local recProf = "ALL"
local recSearch = ""
local selectedRecipe = nil

local guildQuery = ""
local guildResults = {}

local codexFrame, matView, recView, guildView
local matRows, recRows, guildRows = {}, {}, {}

local function SafeGetItemInfo(itemID)
    if C_Item and C_Item.GetItemInfo then return C_Item.GetItemInfo(itemID) end
    return nil
end

local function SafeGetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID, true) or 0 end
    return 0
end

local function SafeGetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(itemID) end
    return 134400
end

local function GetPrice(itemID)
    local vendor = ns:SafeGetItemSellPrice(itemID)
    local ah = ns:GetMarketPrice(itemID)
    return ah, vendor
end

local function WhisperPlayer(name)
    if not name or name == "" then return end
    if ChatFrameUtil and ChatFrameUtil.SendTell then ChatFrameUtil.SendTell(name)
    elseif ChatFrame_SendTell then ChatFrame_SendTell(name) end
end

local function GetMyProfessionSet()
    local set = {}
    for name in pairs(ns:GetMyProfessions()) do
        set[name] = true
    end
    return set
end

local function NormalizeRecipeName(name)
    local s = string.lower(strtrim(name or ""))
    s = s:gsub("%s*%([^%)]*%)$", "")
    return strtrim(s)
end

local function GetAllKnownRecipesCombined()
    local list, seen = {}, {}
    local myName = UnitName("player") or "You"
    for profName, recipes in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
        for _, r in ipairs(recipes) do
            if r.learned ~= false then
                local rName = r.name or ("Recipe #" .. tostring(r.recipeID or ""))
                local key = profName .. ":" .. NormalizeRecipeName(rName)
                local mats = {}
                for _, m in ipairs(r.reagents or {}) do
                    local mn = ns:SafeGetItemInfo(m.itemID)
                    if not mn then ns:RequestItemData(m.itemID) end
                    table.insert(mats, { id = m.itemID, name = mn or ("Item #" .. m.itemID), qty = m.qty })
                end
                seen[key] = { name = rName, prof = profName, skill = "--", source = "Learned", mats = mats, knownBy = { myName } }
                table.insert(list, seen[key])
            end
        end
    end

    for _, nr in ipairs(NOTABLE_RECIPES) do
        local rName = nr.name or ""
        local key = nr.prof .. ":" .. NormalizeRecipeName(rName)
        if not seen[key] then
            local copy = { name = rName, prof = nr.prof, skill = nr.skill, source = nr.source, mats = nr.mats, knownBy = {} }
            seen[key] = copy
            table.insert(list, copy)
        else
            seen[key].skill = nr.skill
            seen[key].source = nr.source
        end
    end

    table.sort(list, function(a, b) return (a.name or "") < (b.name or "") end)
    return list
end

-- =========================
-- REFRESH MATERIALS VIEW
-- =========================
local function RefreshMaterialsView()
    if not matView or not matView:IsShown() then return end

    for k, b in pairs(matView.catBtns or {}) do
        if k == matCat then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            b.txt:SetTextColor(0.82, 0.82, 0.82)
        end
    end

    local q = string.lower(strtrim(matSearch or ""))
    local items, seenIDs = {}, {}

    for _, m in ipairs(MATERIAL_DB) do
        local matchCat = (matCat == "ALL") or (matCat == m.cat)
        if matCat == "BAGS" then
            matchCat = ns:SafeGetItemCount(m.id, false) > 0
        end
        local matchQ = (q == "")
            or string.lower(m.name or ""):find(q, 1, true)
            or string.lower(m.source or ""):find(q, 1, true)
            or string.lower(m.crate or ""):find(q, 1, true)
        if matchCat and matchQ then
            seenIDs[m.id] = true
            table.insert(items, m)
        elseif matCat == "ALL" then
            seenIDs[m.id] = true
        end
    end

    if (matCat == "ALL" or matCat == "BAGS") and C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        local maxBags = NUM_BAG_SLOTS or 4
        for bag = 0, maxBags do
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID and not seenIDs[info.itemID] then
                    seenIDs[info.itemID] = true
                    local n = info.itemName or ns:SafeGetItemInfo(info.itemID)
                    if n and (q == "" or string.lower(n):find(q, 1, true)) then
                        table.insert(items, { id = info.itemID, name = n, cat = "BAGS", source = "In your bags" })
                    end
                end
            end
        end
    end

    for _, r in ipairs(matRows) do r:Hide() end
    local y = 0
    for i, mat in ipairs(items) do
        local row = matRows[i]
        if not row then
            row = CreateFrame("Button", nil, matView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(310, 26)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            matRows[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(18, 18); row.icon:SetPoint("LEFT", 6, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0); row.name:SetWidth(220); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.cnt = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.cnt:SetPoint("RIGHT", -6, 0)
            row:SetScript("OnClick", function(self) if self._mat then selectedMat = self._mat; RefreshMaterialsView() end end)
        end
        row._mat = mat
        local isSel = selectedMat and selectedMat.id == mat.id
        ns.UI:SetBackdropColors(row, isSel and ns.UI.COLORS.active or ns.UI.COLORS.card, isSel and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        row.icon:SetTexture(ns:SafeGetItemIcon(mat.id))
        row.name:SetText(mat.name)
        local have = ns:SafeGetItemCount(mat.id, true)
        row.cnt:SetText(have > 0 and ("|cff44dd66" .. have .. "|r") or "0")
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 28; row:Show()
    end
    matView.scrollChild:SetHeight(math.max(y, 1))

    if not selectedMat and items[1] then selectedMat = items[1] end
    if selectedMat then
        local d = matView.detail
        d.icon:SetTexture(ns:SafeGetItemIcon(selectedMat.id))
        d.title:SetText(selectedMat.name)
        local have = ns:SafeGetItemCount(selectedMat.id, true)
        local ah, vendor = GetPrice(selectedMat.id)
        d.prices:SetText(string.format("In bags/bank: |cffe6c052%d|r\nVendor: %s   •   AH: %s",
            have, vendor > 0 and ns:FormatMoney(vendor) or "--", ah and ns:FormatMoney(ah) or "--"))

        local srcText = "|cffe6c052Where to get it:|r\n" .. (selectedMat.source or "Unknown")
        if selectedMat.crate then
            srcText = srcText .. "\n\n|cffe6c052Waylaid Crate Turn-In:|r\n|cff44dd66" .. selectedMat.crate .. "|r"
        end
        d.source:SetText(srcText)

        local usedIn = {}
        for _, r in ipairs(GetAllKnownRecipesCombined()) do
            for _, m in ipairs(r.mats or {}) do
                if m.id == selectedMat.id then
                    table.insert(usedIn, string.format("• %s (%s, x%d)", r.name, r.prof, m.qty))
                    break
                end
            end
        end
        d.usedIn:SetText("|cffe6c052Used in:|r\n" .. (#usedIn > 0 and table.concat(usedIn, "\n") or "|cff888888No cached recipes matched.|r"))
        if d.usedInChild then
            d.usedInChild:SetHeight(math.max((d.usedIn:GetStringHeight() or 20) + 12, 40))
        end
        d.trackBtn:SetScript("OnClick", function()
            if ns.TrackItem then ns:TrackItem(selectedMat.id, 20, "Codex") end
        end)
        d.trackBtn:Show()
    end
end

-- =========================
-- REFRESH RECIPES VIEW (Combat-Safe Rows + Single Secure Open Button)
-- =========================
local function RefreshRecipesView()
    if not recView or not recView:IsShown() then return end

    for k, b in pairs(recView.profBtns or {}) do
        if k == recProf then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            b.txt:SetTextColor(0.82, 0.82, 0.82)
        end
    end

    local allRec = GetAllKnownRecipesCombined()
    local myProfs = GetMyProfessionSet()
    local q = string.lower(strtrim(recSearch or ""))
    local filtered = {}
    for _, r in ipairs(allRec) do
        local matchProf
        if recProf == "ALL" then
            matchProf = true
        elseif recProf == "FAVORITES" then
            matchProf = ns.IsFavoriteRecipe and ns:IsFavoriteRecipe(r.prof, r.name) or false
        else
            matchProf = (r.prof == recProf)
        end
        local matchQ = (q == "")
            or string.lower(r.name or ""):find(q, 1, true)
            or string.lower(r.source or ""):find(q, 1, true)
        if matchProf and matchQ then
            table.insert(filtered, r)
        end
    end

    for _, row in ipairs(recRows) do row:Hide() end
    local y = 0
    for i, r in ipairs(filtered) do
        local row = recRows[i]
        if not row then
            -- Normal Button frame so scrolling/filtering/clicking never triggers combat lockdown errors
            row = CreateFrame("Button", nil, recView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(310, 34)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            recRows[i] = row
            row.iconHolder = ns.UI:CreateFramedIcon(row, 24)
            row.iconHolder:SetPoint("LEFT", 6, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.name:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 6, 0); row.name:SetWidth(264); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
            row:SetScript("OnClick", function(self)
                if self._recipe then
                    selectedRecipe = self._recipe
                    RefreshRecipesView()
                end
            end)
            row:SetScript("OnEnter", function(self)
                local rec = self._recipe
                if not rec then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(rec.name, 1, 0.85, 0.35)
                GameTooltip:AddLine("Click to view materials and source.", 0.8, 0.8, 0.8)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end

        row._recipe = r
        local firstMat = r.mats and r.mats[1] and r.mats[1].id
        local recIcon = (ns.GetRecipeIcon and ns:GetRecipeIcon(r.name, r.prof, r.itemID, firstMat))
            or (firstMat and ns:SafeGetItemIcon(firstMat))
            or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[r.prof]) or 134400
        row.iconHolder.tex:SetTexture(recIcon)

        local isSel = selectedRecipe and selectedRecipe.name == r.name and selectedRecipe.prof == r.prof
        ns.UI:SetBackdropColors(row, isSel and ns.UI.COLORS.active or ns.UI.COLORS.card, isSel and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        local isFav = ns.IsFavoriteRecipe and ns:IsFavoriteRecipe(r.prof, r.name) or false
        row.name:SetText((isFav and "|cffffd700* |r" or "") .. r.name)
        row.sub:SetText(string.format("%s (%s)%s", r.prof, tostring(r.skill or "--"), #r.knownBy > 0 and "  |cff44dd66[Known]|r" or ""))

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 36; row:Show()
    end
    recView.scrollChild:SetHeight(math.max(y, 1))

    if not selectedRecipe and filtered[1] then selectedRecipe = filtered[1] end
    if selectedRecipe then
        local d = recView.detail
        local pIconStr = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon((ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[selectedRecipe.prof]) or 134400, 18) or ""
        d.title:SetText(pIconStr .. "  " .. selectedRecipe.name)
        d.sub:SetText(string.format("%s (Skill: %s)\nSource: |cffcccccc%s|r", selectedRecipe.prof, tostring(selectedRecipe.skill), selectedRecipe.source or "Trainer"))
        d.known:SetText(#selectedRecipe.knownBy > 0 and ("|cff44dd66Known by: " .. table.concat(selectedRecipe.knownBy, ", ") .. "|r") or "|cff888888Not yet scanned on this character|r")

        local matLines = {}
        for _, m in ipairs(selectedRecipe.mats or {}) do
            local have = ns:SafeGetItemCount(m.id, true)
            local col = have >= m.qty and "|cff44dd66" or "|cffffffff"
            local mIcon = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon(ns:SafeGetItemIcon(m.id), 15) or "•"
            table.insert(matLines, string.format("%s  %s: %s%d / %d|r", mIcon, m.name, col, have, m.qty))
        end
        d.mats:SetText("|cffe6c052Materials:|r\n" .. (#matLines > 0 and table.concat(matLines, "\n") or "--"))

        if d.openBtn then
            local knowsProf = myProfs[selectedRecipe.prof] == true
            if knowsProf then
                local castSpell = (selectedRecipe.prof == "Mining") and "Smelting" or selectedRecipe.prof
                d.openBtn._profName = selectedRecipe.prof
                d.openBtn._recipeID = selectedRecipe.recipeID
                d.openBtn.txt:SetText("Open " .. castSpell)
                d.openBtn:Show()
            else
                d.openBtn:Hide()
            end
        end

        d.trackBtn:SetScript("OnClick", function()
            if ns.TrackItemsBatch then
                ns:TrackItemsBatch(selectedRecipe.mats, selectedRecipe.name)
            elseif ns.TrackItem then
                for _, m in ipairs(selectedRecipe.mats or {}) do ns:TrackItem(m.id, m.qty, selectedRecipe.name) end
            end
        end)
        d.trackBtn:Show()

        if d.favBtn then
            local isFav = ns.IsFavoriteRecipe and ns:IsFavoriteRecipe(selectedRecipe.prof, selectedRecipe.name) or false
            if isFav then
                ns.UI:SetBackdropColors(d.favBtn, { 0.28, 0.21, 0.08, 0.95 }, ns.UI.COLORS.gold)
                d.favBtn.txt:SetText("|cffffd700* Favorited|r")
            else
                ns.UI:SetBackdropColors(d.favBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                d.favBtn.txt:SetText("* Favorite")
            end
            d.favBtn:SetScript("OnClick", function()
                if ns.ToggleFavoriteRecipe then
                    local firstM = selectedRecipe.mats and selectedRecipe.mats[1] and selectedRecipe.mats[1].id
                    local favIcon = (ns.GetRecipeIcon and ns:GetRecipeIcon(selectedRecipe.name, selectedRecipe.prof, selectedRecipe.itemID, firstM))
                        or (firstM and ns:SafeGetItemIcon(firstM)) or nil
                    ns:ToggleFavoriteRecipe({
                        name = selectedRecipe.name, prof = selectedRecipe.prof,
                        mats = selectedRecipe.mats, source = selectedRecipe.source,
                        skill = selectedRecipe.skill, recipeID = selectedRecipe.recipeID,
                        icon = favIcon,
                    })
                    RefreshRecipesView()
                end
            end)
            d.favBtn:Show()
        end
    end
end

-- =========================
-- REFRESH GUILD VIEW
-- =========================
local function RefreshGuildView()
    if not guildView or not guildView:IsShown() then return end

    for _, r in ipairs(guildRows) do r:Hide() end
    local y = 0
    for i, res in ipairs(guildResults) do
        local row = guildRows[i]
        if not row then
            row = CreateFrame("Frame", nil, guildView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 30); guildRows[i] = row
            row.txt = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.txt:SetPoint("LEFT", 10, 0)
            row.wBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
            row.wBtn:SetSize(80, 20); row.wBtn:SetPoint("RIGHT", -8, 0)
            ns.UI:ApplyBackdrop(row.wBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
            local wt = row.wBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); wt:SetPoint("CENTER"); wt:SetText("Whisper")
        end
        ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        row.txt:SetText(string.format("|cffe6c052%s|r knows |cffffffff%s|r  |cffaaaaaa(%s)|r", res.crafter, res.recipe, res.prof))
        row.wBtn:SetShown(not res.isSelf)
        row.wBtn:SetScript("OnClick", function() WhisperPlayer(res.crafter) end)
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 34; row:Show()
    end
    guildView.scrollChild:SetHeight(math.max(y, 1))
    guildView.emptyLabel:SetShown(#guildResults == 0)
end

local activeGuildReqID = nil

local function AddGuildResultUnique(entry)
    for _, existing in ipairs(guildResults) do
        if existing.crafter == entry.crafter and existing.recipe == entry.recipe and existing.prof == entry.prof then
            return
        end
    end
    table.insert(guildResults, entry)
end

local function AskMyGuild(query)
    if not Codex._enabled then return end
    query = strtrim(query or "")
    if query == "" then return end
    guildQuery = query
    activeGuildReqID = tostring(time() % 100000) .. tostring(math.random(10, 99))
    wipe(guildResults)

    local lq = string.lower(query)
    local myName = UnitName("player") or "You"
    local myRealm = GetRealmName() or ""
    for profName, list in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
        for _, r in ipairs(list) do
            if r.learned ~= false and r.name and string.lower(r.name):find(lq, 1, true) then
                AddGuildResultUnique({ crafter = myName .. " (You)", prof = profName, recipe = r.name, isSelf = true })
            end
        end
    end
    -- Also search your own scanned alts on the same realm
    for _, alt in pairs((JimJimDB and JimJimDB.alts) or {}) do
        if alt.name and alt.name ~= myName and alt.realm == myRealm and alt.knownRecipesSummary then
            for profName, names in pairs(alt.knownRecipesSummary) do
                for _, rName in ipairs(names) do
                    if string.lower(rName):find(lq, 1, true) then
                        AddGuildResultUnique({ crafter = alt.name .. " (Alt)", prof = profName, recipe = rName, isSelf = true })
                    end
                end
            end
        end
    end

    if IsInGuild and IsInGuild() and C_ChatInfo and C_ChatInfo.SendAddonMessage then
        pcall(C_ChatInfo.SendAddonMessage, ADDON_PREFIX, "ASK|" .. activeGuildReqID .. "|" .. query, "GUILD")
        guildView.status:SetText("Asked your alts + online guildmates running JimJim for '" .. query .. "'...")
    else
        guildView.status:SetText("Searched your character & alts (not in a guild or addon comm unavailable).")
    end
    RefreshGuildView()
end

-- =========================
-- BUILD CODEX TAB
-- =========================
local function BuildCodexTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    codexFrame = f

    local subBtns = {}
    local function SelectSub(key)
        activeCodexSub = key
        for k, b in pairs(subBtns) do
            if k == key then ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold); b.txt:SetTextColor(1, 0.85, 0.35)
            else ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft); b.txt:SetTextColor(0.8, 0.8, 0.8) end
        end
        matView:SetShown(key == "MATERIALS")
        recView:SetShown(key == "RECIPES")
        guildView:SetShown(key == "GUILD")
        if key == "MATERIALS" then RefreshMaterialsView()
        elseif key == "RECIPES" then RefreshRecipesView()
        else RefreshGuildView() end
    end

    local prev
    for _, t in ipairs({
        { key = "MATERIALS", label = "Materials" },
        { key = "RECIPES",   label = "Recipes" },
        { key = "GUILD",     label = "Ask My Guild" },
    }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(104, 24)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        if not prev then b:SetPoint("TOPLEFT", 14, -12) else b:SetPoint("LEFT", prev, "RIGHT", 6, 0) end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(t.label)
        b:SetScript("OnClick", function() SelectSub(t.key) end)
        subBtns[t.key] = b; prev = b
    end

    -- 1. MATERIALS VIEW
    matView = CreateFrame("Frame", nil, f)
    matView:SetPoint("TOPLEFT", 0, -44); matView:SetPoint("BOTTOMRIGHT", 0, 0)
    matView.catBtns = {}

    local mSearch = CreateFrame("EditBox", nil, matView, "InputBoxTemplate")
    mSearch:SetSize(165, 20); mSearch:SetPoint("TOPLEFT", 16, -4); mSearch:SetAutoFocus(false)
    local mPH = mSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); mPH:SetPoint("LEFT", 4, 0); mPH:SetText("Search mats, zones...")
    mSearch:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        mPH:SetShown(t == "")
        matSearch = t
        RefreshMaterialsView()
    end)
    mSearch:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    mSearch:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local prevMC
    for _, cat in ipairs({
        { k = "ALL",    l = "All" },
        { k = "Ores",   l = "Ores" },
        { k = "Stone",  l = "Stone/Gem" },
        { k = "Cloth",  l = "Cloth/Lthr" },
        { k = "Herbs",  l = "Herbs" },
        { k = "Ench",   l = "Ench" },
        { k = "Fish",   l = "Fish/Meat" },
        { k = "Vendor", l = "Vendor" },
        { k = "BAGS",   l = "In Bags" },
    }) do
        local b = CreateFrame("Button", nil, matView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(20)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(cat.l)
        b:SetWidth(math.max(b.txt:GetStringWidth() or 0, 26) + 12)
        if not prevMC then b:SetPoint("LEFT", mSearch, "RIGHT", 8, 0) else b:SetPoint("LEFT", prevMC, "RIGHT", 4, 0) end
        b:SetScript("OnClick", function() matCat = cat.k; selectedMat = nil; RefreshMaterialsView() end)
        matView.catBtns[cat.k] = b
        prevMC = b
    end

    local mScroll = CreateFrame("ScrollFrame", nil, matView, "UIPanelScrollFrameTemplate")
    mScroll:SetPoint("TOPLEFT", 12, -32); mScroll:SetPoint("BOTTOMLEFT", 12, 12); mScroll:SetWidth(312)
    matView.scrollChild = CreateFrame("Frame", nil, mScroll); matView.scrollChild:SetSize(310, 1); mScroll:SetScrollChild(matView.scrollChild)

    local md = CreateFrame("Frame", nil, matView, BackdropTemplateMixin and "BackdropTemplate")
    md:SetPoint("TOPLEFT", mScroll, "TOPRIGHT", 28, 0); md:SetPoint("BOTTOMRIGHT", -14, 12)
    ns.UI:ApplyBackdrop(md, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)
    md.icon = md:CreateTexture(nil, "ARTWORK"); md.icon:SetSize(32, 32); md.icon:SetPoint("TOPLEFT", 14, -14)
    md.title = md:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); md.title:SetPoint("LEFT", md.icon, "RIGHT", 10, 0)
    md.prices = md:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); md.prices:SetPoint("TOPLEFT", md.icon, "BOTTOMLEFT", 0, -14); md.prices:SetJustifyH("LEFT")
    md.source = md:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); md.source:SetPoint("TOPLEFT", md.prices, "BOTTOMLEFT", 0, -14); md.source:SetWidth(470); md.source:SetJustifyH("LEFT")

    local usedScroll = CreateFrame("ScrollFrame", nil, md, "UIPanelScrollFrameTemplate")
    usedScroll:SetPoint("TOPLEFT", md.source, "BOTTOMLEFT", 0, -12)
    usedScroll:SetPoint("BOTTOMRIGHT", md, "BOTTOMRIGHT", -28, 12)
    md.usedInChild = CreateFrame("Frame", nil, usedScroll)
    md.usedInChild:SetSize(450, 1)
    usedScroll:SetScrollChild(md.usedInChild)
    md.usedIn = md.usedInChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    md.usedIn:SetPoint("TOPLEFT", 0, 0); md.usedIn:SetWidth(446); md.usedIn:SetJustifyH("LEFT")

    md.trackBtn = CreateFrame("Button", nil, md, BackdropTemplateMixin and "BackdropTemplate")
    md.trackBtn:SetSize(112, 24); md.trackBtn:SetPoint("TOPRIGHT", -14, -14)
    ns.UI:ApplyBackdrop(md.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local mtt = md.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); mtt:SetPoint("CENTER"); mtt:SetText("Shopping List")
    md.trackBtn:Hide()
    matView.detail = md

    -- 2. RECIPES VIEW
    recView = CreateFrame("Frame", nil, f)
    recView:SetPoint("TOPLEFT", 0, -44); recView:SetPoint("BOTTOMRIGHT", 0, 0); recView:Hide()
    recView.profBtns = {}

    local rSearch = CreateFrame("EditBox", nil, recView, "InputBoxTemplate")
    rSearch:SetSize(165, 20); rSearch:SetPoint("TOPLEFT", 16, -4); rSearch:SetAutoFocus(false)
    local rPH = rSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); rPH:SetPoint("LEFT", 4, 0); rPH:SetText("Search recipes, drops...")
    rSearch:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        rPH:SetShown(t == "")
        recSearch = t
        RefreshRecipesView()
    end)
    rSearch:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    rSearch:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local prevRP
    for _, p in ipairs({
        { k = "ALL",            l = "All" },
        { k = "FAVORITES",      l = "* Fav" },
        { k = "Alchemy",        l = "Alch" },
        { k = "Blacksmithing",  l = "BS" },
        { k = "Enchanting",     l = "Ench" },
        { k = "Engineering",    l = "Eng" },
        { k = "Leatherworking", l = "LW" },
        { k = "Tailoring",      l = "Tailor" },
        { k = "Cooking",        l = "Cook" },
        { k = "First Aid",      l = "FA" },
    }) do
        local b = CreateFrame("Button", nil, recView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(20)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(p.l)
        b:SetWidth(math.max(b.txt:GetStringWidth() or 0, 26) + 12)
        if not prevRP then b:SetPoint("LEFT", rSearch, "RIGHT", 8, 0) else b:SetPoint("LEFT", prevRP, "RIGHT", 4, 0) end
        b:SetScript("OnClick", function() recProf = p.k; selectedRecipe = nil; RefreshRecipesView() end)
        recView.profBtns[p.k] = b
        prevRP = b
    end

    local rScroll = CreateFrame("ScrollFrame", nil, recView, "UIPanelScrollFrameTemplate")
    rScroll:SetPoint("TOPLEFT", 12, -32); rScroll:SetPoint("BOTTOMLEFT", 12, 12); rScroll:SetWidth(312)
    recView.scrollChild = CreateFrame("Frame", nil, rScroll); recView.scrollChild:SetSize(310, 1); rScroll:SetScrollChild(recView.scrollChild)

    local rd = CreateFrame("Frame", nil, recView, BackdropTemplateMixin and "BackdropTemplate")
    rd:SetPoint("TOPLEFT", rScroll, "TOPRIGHT", 28, 0); rd:SetPoint("BOTTOMRIGHT", -14, 12)
    ns.UI:ApplyBackdrop(rd, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 10)
    rd.title = rd:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); rd.title:SetPoint("TOPLEFT", 14, -14); rd.title:SetWidth(330); rd.title:SetJustifyH("LEFT")
    rd.sub = rd:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.sub:SetPoint("TOPLEFT", rd.title, "BOTTOMLEFT", 0, -6); rd.sub:SetWidth(470); rd.sub:SetJustifyH("LEFT")
    rd.known = rd:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.known:SetPoint("TOPLEFT", rd.sub, "BOTTOMLEFT", 0, -10)
    rd.mats = rd:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.mats:SetPoint("TOPLEFT", rd.known, "BOTTOMLEFT", 0, -14); rd.mats:SetWidth(470); rd.mats:SetJustifyH("LEFT")

    rd.trackBtn = CreateFrame("Button", nil, rd, BackdropTemplateMixin and "BackdropTemplate")
    rd.trackBtn:SetSize(112, 24); rd.trackBtn:SetPoint("TOPRIGHT", -14, -14)
    ns.UI:ApplyBackdrop(rd.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local rtt = rd.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); rtt:SetPoint("CENTER"); rtt:SetText("Shopping List")
    rd.trackBtn:Hide()

    -- Non-secure base button + UIParent-parented secure overlay (keeps JimJimMainFrame 100% combat-closable!)
    rd.openBtn = CreateFrame("Button", nil, rd, BackdropTemplateMixin and "BackdropTemplate")
    rd.openBtn:SetSize(112, 22); rd.openBtn:SetPoint("TOPRIGHT", rd.trackBtn, "BOTTOMRIGHT", 0, -6)
    ns.UI:ApplyBackdrop(rd.openBtn, { 0.14, 0.22, 0.32, 0.95 }, { 0.35, 0.60, 0.92, 0.95 }, 8)
    rd.openBtn.txt = rd.openBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.openBtn.txt:SetPoint("CENTER"); rd.openBtn.txt:SetText("Open Prof")
    rd.openBtn:SetScript("OnClick", function(self)
        if ns.OpenProfessionWindow then
            ns:OpenProfessionWindow(self._profName, self._recipeID)
        end
    end)
    if ns.BindProfessionOpenOverlay then ns:BindProfessionOpenOverlay(rd.openBtn) end
    rd.openBtn:Hide()

    rd.favBtn = CreateFrame("Button", nil, rd, BackdropTemplateMixin and "BackdropTemplate")
    rd.favBtn:SetSize(112, 22); rd.favBtn:SetPoint("TOPRIGHT", rd.openBtn, "BOTTOMRIGHT", 0, -6)
    ns.UI:ApplyBackdrop(rd.favBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    rd.favBtn.txt = rd.favBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rd.favBtn.txt:SetPoint("CENTER"); rd.favBtn.txt:SetText("* Favorite")
    rd.favBtn:Hide()
    recView.detail = rd

    -- 3. GUILD VIEW
    guildView = CreateFrame("Frame", nil, f)
    guildView:SetPoint("TOPLEFT", 0, -44); guildView:SetPoint("BOTTOMRIGHT", 0, 0); guildView:Hide()

    local gBox = CreateFrame("EditBox", nil, guildView, "InputBoxTemplate")
    gBox:SetSize(320, 20); gBox:SetPoint("TOPLEFT", 16, -6); gBox:SetAutoFocus(false)
    local gPH = gBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); gPH:SetPoint("LEFT", 4, 0); gPH:SetText("Recipe name (e.g. Mithril Spurs, Crusader)...")
    gBox:SetScript("OnTextChanged", function(self) gPH:SetShown((self:GetText() or "") == "") end)
    gBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); AskMyGuild(self:GetText()) end)
    gBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local askBtn = CreateFrame("Button", nil, guildView, BackdropTemplateMixin and "BackdropTemplate")
    askBtn:SetSize(110, 22); askBtn:SetPoint("LEFT", gBox, "RIGHT", 10, 0)
    ns.UI:ApplyBackdrop(askBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local at = askBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); at:SetPoint("CENTER"); at:SetText("Ask my guild")
    askBtn:SetScript("OnClick", function() AskMyGuild(gBox:GetText()) end)

    guildView.status = guildView:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    guildView.status:SetPoint("TOPLEFT", 14, -34)
    guildView.status:SetText("Search your own characters + online guildmates running JimJim.")

    local gScroll = CreateFrame("ScrollFrame", nil, guildView, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 12, -56); gScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    guildView.scrollChild = CreateFrame("Frame", nil, gScroll); guildView.scrollChild:SetSize(830, 1); gScroll:SetScrollChild(guildView.scrollChild)

    guildView.emptyLabel = guildView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    guildView.emptyLabel:SetPoint("CENTER", gScroll, "CENTER", 0, 20)
    guildView.emptyLabel:SetText("Type a recipe name above and click Ask my guild.")
    guildView.emptyLabel:SetTextColor(0.7, 0.7, 0.7)

    SelectSub("MATERIALS")
    f:SetScript("OnShow", function() SelectSub(activeCodexSub) end)
    return f
end

-- =========================
-- ADDON COMM LISTENER (GUILD - Whispered Replies with Request ID)
-- =========================
local commFrame = CreateFrame("Frame")
commFrame:SetScript("OnEvent", function(_, event, prefix, msg, _, sender)
    if event == "BAG_UPDATE_DELAYED" then
        if codexFrame and codexFrame:IsShown() then
            if activeCodexSub == "MATERIALS" then RefreshMaterialsView()
            elseif activeCodexSub == "RECIPES" then RefreshRecipesView() end
        end
        return
    end
    if event ~= "CHAT_MSG_ADDON" or prefix ~= ADDON_PREFIX then return end
    if not Codex._enabled then return end
    if issecretvalue and (issecretvalue(msg) or issecretvalue(sender)) then return end
    if not msg then return end

    local senderShort = Ambiguate and Ambiguate(sender or "", "short") or (sender or "")
    local me = UnitName("player") or ""
    if senderShort == me then return end

    local cmd, arg1, arg2, arg3 = strsplit("|", msg, 4)
    if cmd == "ASK" and arg1 then
        -- Support both new format ASK|<reqID>|<query> and legacy ASK|<query>
        local reqID, queryText
        if arg2 and arg2 ~= "" then
            reqID, queryText = arg1, arg2
        else
            reqID, queryText = "0", arg1
        end
        local lq = string.lower(strtrim(queryText or ""))
        if lq == "" or #lq < 2 then return end

        local sent = 0
        for profName, list in pairs((JimJimCharDB and JimJimCharDB.knownRecipes) or {}) do
            for _, r in ipairs(list) do
                if r.learned ~= false and r.name and string.lower(r.name):find(lq, 1, true) then
                    if C_ChatInfo and C_ChatInfo.SendAddonMessage then
                        pcall(C_ChatInfo.SendAddonMessage, ADDON_PREFIX, "ANS|" .. reqID .. "|" .. r.name .. "|" .. profName, "WHISPER", sender)
                    end
                    sent = sent + 1
                    if sent >= 5 then return end
                end
            end
        end
    elseif cmd == "ANS" and arg1 and arg2 then
        -- Support both ANS|<reqID>|<recipe>|<prof> and legacy ANS|<recipe>|<prof>
        local reqID, rName, profName
        if arg3 and arg3 ~= "" then
            reqID, rName, profName = arg1, arg2, arg3
        else
            reqID, rName, profName = nil, arg1, arg2
        end
        if reqID and activeGuildReqID and reqID ~= activeGuildReqID then return end
        if not activeGuildReqID then return end
        AddGuildResultUnique({ crafter = senderShort, recipe = rName, prof = profName, isSelf = false })
        if guildView and guildView:IsShown() then RefreshGuildView() end
    end
end)

function Codex:OnEnable()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, ADDON_PREFIX)
    end
    commFrame:RegisterEvent("CHAT_MSG_ADDON")
    commFrame:RegisterEvent("BAG_UPDATE_DELAYED")
    ns:RegisterTab("Codex", BuildCodexTab, function()
        if activeCodexSub == "MATERIALS" then RefreshMaterialsView()
        elseif activeCodexSub == "RECIPES" then RefreshRecipesView()
        else RefreshGuildView() end
    end)
end

function Codex:OnDisable()
    commFrame:UnregisterAllEvents()
end