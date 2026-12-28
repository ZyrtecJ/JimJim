local _, ns = ...

local Camping = ns:RegisterModule("Camping", {
    name = "Camping & Favor",
    description = "WoW Forever Merchant's Favor, Waylaid Crate scanner & directory, reputation, and Camping blueprints",
})

local function IsHorde()
    return (UnitFactionGroup and UnitFactionGroup("player")) == "Horde"
end

-- ============================================================================
-- 1. CAMPING BLUEPRINTS & CAMPITEMS (All 12 Professions + 3 Campfires)
-- ============================================================================
local CAMPING_BLUEPRINTS = {
    -- Campfires (Cooking)
    { name = "Basic Campfire Kit",         prof = "Cooking",        skill = 1,   station = false, source = "Comes with Apprentice Cooking", mats = "1x Simple Wood (needs Flint & Tinder in bags/bank)", effect = "Holds 3 camp items. Sit (/sit) 1 min for 1-hr Camp Benefits." },
    { name = "Journeyman Campfire Kit",    prof = "Cooking",        skill = 90,  station = false, source = "Blueprint Drop: Lord Serpentis (Wailing Caverns)", mats = "1x Star Wood", effect = "Holds 5 camp items." },
    { name = "Expert Campfire Kit",        prof = "Cooking",        skill = 200, station = false, source = "Blueprint Drop: Slavecrusher Grox (Krol'dok Stronghold)", mats = "1x Thick Logs", effect = "Holds 10 camp items (Learn at 200, requires 220 to use)." },

    -- Cooking Camp Items
    { name = "Cookie's Feast",             prof = "Cooking",        skill = 140, station = false, source = "Blueprint Drop: Cookie (The Deadmines)", mats = "2x Mystery Meat, 1x Heavy Kodo Meat, 1x Soothing Spices", effect = "Provides Stamina food for everyone at the camp." },
    { name = "Iron Oven",                  prof = "Cooking",        skill = 300, station = true,  source = "Blueprint Drop: Quartermaster Zigris (Lower Blackrock Spire)", mats = "10x Simple Flour, 5x Refreshing Spring Water, 4x Soothing Spices", effect = "Crafting Station: Needed for advanced Cooking recipes + Cookie's Feast food." },

    -- Alchemy
    { name = "Mana Well",                  prof = "Alchemy",        skill = 20,  station = false, source = "Alchemy Trainer", mats = "1x Peacebloom, 1x Empty Vial", effect = "Buff: Mana regeneration (doesn't stack with Blessing of Wisdom)." },
    { name = "Fermenter",                  prof = "Alchemy",        skill = 140, station = true,  source = "Blueprint Drop: Rath'mael (Ruins of Lordaeron)", mats = "1x Leaded Vial, 1x Kingsblood, 1x Swiftthistle", effect = "Crafting Station: Needed for Alchemy recipes + Mana Well buff." },
    { name = "Alchemy Laboratory",         prof = "Alchemy",        skill = 300, station = true,  source = "Blueprint Drop: Ras Frostwhisper (Scholomance)", mats = "1x Lich's Index Finger, 1x Crystal Vial, 2x Dreamfoil", effect = "Crafting Station: Needed for high-tier Alchemy recipes & Flasks + Mana Well buff." },

    -- Blacksmithing
    { name = "Sharpening Wheel",           prof = "Blacksmithing",  skill = 20,  station = false, source = "Blacksmithing Trainer", mats = "1x Rough Stone, 1x Copper Bar", effect = "Buff: Strength bonus (doesn't stack with Strength of Earth Totem)." },
    { name = "Anvil",                      prof = "Blacksmithing",  skill = 140, station = true,  source = "Blueprint Drop: Gilnid (The Deadmines)", mats = "5x Bronze Bar, 2x Coarse Grinding Stone, 2x Medium Leather", effect = "Crafting Station: Portable Anvil + Sharpening Wheel Strength buff." },
    { name = "Master Forge",               prof = "Blacksmithing",  skill = 300, station = true,  source = "Blueprint Drop: Golem Lord Argelmach (Blackrock Depths)", mats = "1x Golem Heart, 5x Thorium Bar, 2x Rugged Leather", effect = "Crafting Station: Master Forge & Anvil for endgame smithing + Strength buff." },

    -- Enchanting
    { name = "Enchanted Lute",             prof = "Enchanting",     skill = 20,  station = false, source = "Enchanting Trainer", mats = "1x Simple Wood, 1x Strange Dust", effect = "Buff: Armor, all stats & resistances (doesn't stack with Mark of the Wild)." },
    { name = "Arcane Salvager",            prof = "Enchanting",     skill = 140, station = false, source = "Blueprint Drop: Shade of the Archmage (City of Dalaran)", mats = "2x Vision Dust, 1x Lesser Nether Essence", effect = "Utility: Better disenchanting yields at camp + Enchanted Lute buff." },
    { name = "Arcane Forge",               prof = "Enchanting",     skill = 300, station = true,  source = "Blueprint Drop: Nanaya (Shaper's Terrace)", mats = "1x Maker's Spark, 2x Large Brilliant Shard, 4x Greater Eternal Essence", effect = "Crafting Station: Needed for endgame Enchanting recipes + Enchanted Lute buff." },

    -- Engineering
    { name = "Reagent Bot",                prof = "Engineering",    skill = 20,  station = false, source = "Engineering Trainer", mats = "1x Handful of Copper Bolts, 1x Copper Tube", effect = "Vendor: Summons Reagent Bot selling class reagents & profession supplies." },
    { name = "Repair Bot",                 prof = "Engineering",    skill = 140, station = false, source = "Blueprint Drop: Sneed (The Deadmines)", mats = "2x Whirring Bronze Gizmo, 1x Bronze Tube, 1x Heavy Leather", effect = "Vendor: Repairs gear for everyone at camp + Reagent Bot vendor." },
    { name = "Anarchist's Workbench",      prof = "Engineering",    skill = 300, station = true,  source = "Blueprint Drop: Ezra Grimm (Stratholme)", mats = "1x Essence of Anarchy, 2x Thorium Widget", effect = "Crafting Station: Needed for endgame Engineering recipes + Repair/Reagent Bot." },

    -- Leatherworking
    { name = "Camp Tent",                  prof = "Leatherworking", skill = 20,  station = false, source = "Leatherworking Trainer", mats = "5x Light Leather", effect = "Buff: Grants up to 5% of a level in Rested XP (1-hr cooldown debuff)." },
    { name = "Tanning Rack",               prof = "Leatherworking", skill = 125, station = true,  source = "Blueprint Drop: Razorclaw the Butcher (Shadowfang Keep)", mats = "5x Medium Leather, 3x Fine Thread, 2x Simple Wood", effect = "Crafting Station: Needed for many Leatherworking recipes + Camp Tent Rested XP." },
    { name = "Sewing Machine",             prof = "Leatherworking", skill = 300, station = true,  source = "Blueprint Drop: Vectus (Scholomance)", mats = "1x Undeath Engine, 5x Rugged Leather, 1x Rune Thread", effect = "Crafting Station: Needed for endgame LW recipes (e.g. Blue Suede Hat) + Rested XP." },

    -- Tailoring
    { name = "Faction Banner",             prof = "Tailoring",      skill = 20,  station = false, source = "Tailoring Trainer", mats = "1x Bolt of Linen Cloth, 1x Coarse Thread", effect = "Buff: Spirit buff for your faction (doesn't stack with Divine Spirit)." },
    { name = "Spinning Wheel",             prof = "Tailoring",      skill = 140, station = true,  source = "Blueprint Drop: Unstable Sentinel (City of Dalaran)", mats = "2x Simple Wood, 5x Bolt of Silk Cloth, 3x Fine Thread", effect = "Crafting Station: Needed for many Tailoring recipes + Faction Banner Spirit buff." },
    { name = "Loom",                       prof = "Tailoring",      skill = 300, station = true,  source = "Blueprint Drop: Baroness Anastari (Stratholme)", mats = "1x Bottled Screams, 4x Bolt of Runecloth, 4x Simple Wood", effect = "Crafting Station: Needed for endgame Tailoring recipes + Faction Banner Spirit buff." },

    -- Herbalism
    { name = "Incense Candle",             prof = "Herbalism",      skill = 20,  station = false, source = "Herbalism Trainer", mats = "1x Peacebloom, 1x Silverleaf", effect = "Buff: Intellect bonus (doesn't stack with Arcane Intellect)." },
    { name = "Greenhouse",                 prof = "Herbalism",      skill = 140, station = false, source = "Blueprint Drop: Shadetooth (Excavation Site: Wetlands)", mats = "2x Simple Wood, 1x Arthas' Tears, 1x Purple Lotus", effect = "Utility: Grows herbs from seeds you plant + Incense Candle Intellect buff." },
    { name = "Seed Hybridizer",            prof = "Herbalism",      skill = 300, station = false, source = "Blueprint Drop: Tendris Warpwood (Dire Maul)", mats = "4x Mountain Silversage, 1x Crystal Vial, 2x Runecloth", effect = "Utility: Multiplies seeds or combines them into rarer seeds + Intellect buff." },

    -- Mining
    { name = "Lodestone",                  prof = "Mining",         skill = 20,  station = false, source = "Mining Trainer", mats = "1x Rough Stone, 1x Copper Bar", effect = "Buff: Melee Attack Power bonus (doesn't stack with Blessing of Might)." },
    { name = "Rock Garden",                prof = "Mining",         skill = 140, station = false, source = "Blueprint Drop: Relic Guardian (Excavation Site: Wetlands)", mats = "2x Heavy Stone, 1x Iron Ore, 1x Silver Bar", effect = "Utility: Spawns a common mining node over time + Lodestone AP buff." },
    { name = "Molten Foundry",             prof = "Mining",         skill = 300, station = true,  source = "Blueprint Drop: Ambassador Flamelash (Blackrock Depths)", mats = "5x Thorium Bar, 2x Dense Stone, 1x Truesilver Bar", effect = "Crafting Station: Needed for Smelt Heavy Thorium + Lodestone AP buff." },

    -- Skinning
    { name = "Camp Chair",                 prof = "Skinning",       skill = 20,  station = false, source = "Skinning Trainer", mats = "3x Light Leather, 2x Simple Wood", effect = "Buff: +2% Crit Chance (doesn't stack with Moonkin Aura)." },
    { name = "Field Guide",                prof = "Skinning",       skill = 140, station = false, source = "Blueprint Drop: Lady Anacondra (Wailing Caverns)", mats = "3x Medium Leather, 2x Slimy Murloc Scale, 1x Fine Thread", effect = "Utility: Book anyone at camp can read to learn Track Beasts + 2% Crit buff." },
    { name = "Trapper's Workbench",        prof = "Skinning",       skill = 300, station = false, source = "Blueprint Drop: The Beast (UBRS) / Houndmaster Loksey (SM)", mats = "2x Simple Wood, 4x Heavy Leather, 1x Iron Bar", effect = "Utility: Workbench with 1 trap + Field Guide + 2% Crit buff." },

    -- First Aid
    { name = "First Aid Kit",              prof = "First Aid",      skill = 20,  station = false, source = "First Aid Trainer", mats = "3x Linen Bandage, 1x Refreshing Spring Water", effect = "Buff: Stamina bonus (doesn't stack with Power Word: Fortitude)." },
    { name = "Toxin Study",                prof = "First Aid",      skill = 140, station = false, source = "Blueprint Drop: Commander Springvale (Shadowfang Keep)", mats = "1x Anti-Venom, 2x Mageweave Bandage, 2x Simple Wood", effect = "Utility: Provides healing potions & anti-venom + First Aid Kit Stamina buff." },
    { name = "Plague Doctor's Laboratory", prof = "First Aid",      skill = 300, station = false, source = "Blueprint Drop: Doctor Theolen Krastinov (Scholomance)", mats = "2x Simple Wood, 2x Strong Anti-Venom, 5x Heavy Runecloth Bandage", effect = "Utility: Provides healing potions & poultices + First Aid Kit Stamina buff." },

    -- Fishing
    { name = "Fish Bowl",                  prof = "Fishing",        skill = 20,  station = false, source = "Fishing Trainer", mats = "1x Raw Brilliant Smallfish, 1x Empty Vial", effect = "Buff: +8% All Stats (doesn't stack with Blessing of Kings)." },
    { name = "Fishing Rack",               prof = "Fishing",        skill = 140, station = false, source = "Blueprint Drop: Gelihast (Blackfathom Deeps)", mats = "2x Simple Wood, 1x Crystal Vial, 2x Raw Mithril Head Trout", effect = "Utility: Grants Uncommon fish for 1 hr & Fishing lures + 8% All Stats buff." },
    { name = "Fishing Hut",                prof = "Fishing",        skill = 300, station = false, source = "Blueprint Drop: Jammal'an the Prophet (Sunken Temple)", mats = "5x Simple Wood, 2x Bolt of Runecloth, 1x Seasonal Fish Steaks", effect = "Utility: Grants Rare fish for 1 hr & Fishing lures + 8% All Stats buff." },
}

-- ============================================================================
-- 2. WAYLAID CRATE DIRECTORY (All 30 Crates across Apprentice -> Artisan)
-- ============================================================================
local WAYLAID_CRATE_GUIDE = {
    -- Apprentice (Req Lv 10)
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Textiles",      quality = "White", reqLv = 10, favor = 5,  coin = "2s 50c", bundles = "40x Linen Cloth  OR  20x Light Leather" },
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Ore",           quality = "White", reqLv = 10, favor = 5,  coin = "2s 50c", bundles = "20x Copper Ore  OR  20x Tin Ore" },
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Herbs",         quality = "White", reqLv = 10, favor = 5,  coin = "2s 50c", bundles = "20x Peacebloom  OR  20x Silverleaf  OR  10x Earthroot  OR  10x Mageroyal  OR  10x Briarthorn" },
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Curiosities",   quality = "White", reqLv = 10, favor = 5,  coin = "2s 50c", bundles = "20x Strange Dust  OR  4x Greater Magic Essence  OR  6x Small Glimmering Shard  OR  2x Large Glimmering Shard" },
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Fabrics",       quality = "Green", reqLv = 10, favor = 10, coin = "5s",     bundles = "2x Cured Light Hide  OR  20x Bolt of Linen Cloth" },
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Ingots",        quality = "Green", reqLv = 10, favor = 10, coin = "5s",     bundles = "20x Copper Bar  OR  20x Tin Bar  OR  10x Bronze Bar" },
    { tier = "Apprentice", name = "Waylaid Crate: Apprentice Parts",         quality = "Green", reqLv = 10, favor = 10, coin = "5s",     bundles = "16x Handful of Copper Bolts  OR  16x Copper Tube  OR  4x Copper Modulator" },

    -- Journeyman (Req Lv 10)
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Textiles",      quality = "White", reqLv = 10, favor = 10, coin = "5s",     bundles = "40x Wool Cloth  OR  40x Silk Cloth  OR  20x Medium Leather" },
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Ore",           quality = "White", reqLv = 10, favor = 10, coin = "5s",     bundles = "10x Silver Ore  OR  20x Iron Ore" },
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Herbs",         quality = "White", reqLv = 10, favor = 10, coin = "5s",     bundles = "10x Stranglekelp  OR  10x Bruiseweed  OR  10x Wild Steelbloom  OR  10x Grave Moss  OR  10x Kingsblood" },
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Curiosities",   quality = "White", reqLv = 10, favor = 10, coin = "5s",     bundles = "20x Soul Dust  OR  4x Greater Astral Essence  OR  6x Small Glowing Shard  OR  2x Large Glowing Shard" },
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Fabrics",       quality = "Green", reqLv = 10, favor = 20, coin = "10s",    bundles = "6x Bolt of Woolen Cloth  OR  10x Bolt of Silk Cloth  OR  2x Cured Medium Hide" },
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Ingots",        quality = "Green", reqLv = 10, favor = 20, coin = "10s",    bundles = "10x Silver Bar  OR  20x Iron Bar" },
    { tier = "Journeyman", name = "Waylaid Crate: Journeyman Parts",         quality = "Green", reqLv = 10, favor = 20, coin = "10s",    bundles = "8x Bronze Tube  OR  7x Whirring Bronze Gizmo  OR  4x Bronze Framework  OR  45x Gold Power Core" },

    -- Expert (Req Lv 20)
    { tier = "Expert",     name = "Waylaid Crate: Expert Textiles",          quality = "White", reqLv = 20, favor = 15, coin = "7s 50c", bundles = "40x Mageweave Cloth  OR  20x Heavy Leather" },
    { tier = "Expert",     name = "Waylaid Crate: Expert Ore",               quality = "White", reqLv = 20, favor = 15, coin = "7s 50c", bundles = "10x Gold Ore  OR  20x Mithril Ore" },
    { tier = "Expert",     name = "Waylaid Crate: Earthly Expert Herbs",     quality = "White", reqLv = 20, favor = 15, coin = "7s 50c", bundles = "20x Liferoot  OR  10x Fadeleaf  OR  10x Goldthorn  OR  10x Khadgar's Whisker" },
    { tier = "Expert",     name = "Waylaid Crate: Flowering Expert Herbs",   quality = "White", reqLv = 20, favor = 15, coin = "7s 50c", bundles = "10x Wintersbite  OR  10x Firebloom  OR  20x Purple Lotus  OR  10x Arthas' Tears" },
    { tier = "Expert",     name = "Waylaid Crate: Expert Curiosities",       quality = "White", reqLv = 20, favor = 15, coin = "7s 50c", bundles = "20x Vision Dust  OR  4x Greater Mystic Essence  OR  6x Small Radiant Shard  OR  2x Large Radiant Shard" },
    { tier = "Expert",     name = "Waylaid Crate: Expert Fabrics",           quality = "Green", reqLv = 20, favor = 30, coin = "15s",    bundles = "8x Bolt of Mageweave  OR  2x Cured Heavy Hide" },
    { tier = "Expert",     name = "Waylaid Crate: Expert Ingots",            quality = "Green", reqLv = 20, favor = 30, coin = "15s",    bundles = "20x Mithril Bar  OR  15x Steel Bar  OR  10x Gold Bar" },
    { tier = "Expert",     name = "Waylaid Crate: Expert Parts",             quality = "Green", reqLv = 20, favor = 30, coin = "15s",    bundles = "8x Iron Strut  OR  5x Mithril Tube  OR  12x Unstable Trigger  OR  5x Mithril Casing" },

    -- Artisan (Req Lv 35)
    { tier = "Artisan",    name = "Waylaid Crate: Artisan Textiles",         quality = "White", reqLv = 35, favor = 20, coin = "Silver", bundles = "40x Runecloth  OR  20x Thick Leather  OR  20x Rugged Leather" },
    { tier = "Artisan",    name = "Waylaid Crate: Artisan Ore",              quality = "White", reqLv = 35, favor = 20, coin = "Silver", bundles = "10x Truesilver Ore  OR  20x Thorium Ore  OR  20x Dark Iron Ore" },
    { tier = "Artisan",    name = "Waylaid Crate: Earthly Artisan Herbs",    quality = "White", reqLv = 35, favor = 20, coin = "Silver", bundles = "10x Golden Sansam  OR  20x Sungrass  OR  10x Blindweed  OR  10x Ghost Mushroom  OR  10x Gromsblood" },
    { tier = "Artisan",    name = "Waylaid Crate: Flowering Artisan Herbs",  quality = "White", reqLv = 35, favor = 20, coin = "Silver", bundles = "20x Dreamfoil  OR  20x Mountain Silversage  OR  20x Plaguebloom  OR  20x Icecap" },
    { tier = "Artisan",    name = "Waylaid Crate: Artisan Curiosities",      quality = "White", reqLv = 35, favor = 20, coin = "Silver", bundles = "20x Dream Dust  OR  4x Greater Nether Essence  OR  6x Small Brilliant Shard  OR  2x Large Brilliant Shard" },
    { tier = "Artisan",    name = "Waylaid Crate: Artisan Fabrics",          quality = "Green", reqLv = 35, favor = 40, coin = "Silver", bundles = "8x Bolt of Runecloth  OR  2x Cured Thick Hide" },
    { tier = "Artisan",    name = "Waylaid Crate: Artisan Ingots",           quality = "Green", reqLv = 35, favor = 40, coin = "Silver", bundles = "2x Dark Iron Bar  OR  10x Truesilver Bar  OR  20x Thorium Bar" },
    { tier = "Artisan",    name = "Waylaid Crate: Artisan Parts",            quality = "Green", reqLv = 35, favor = 40, coin = "Silver", bundles = "5x Thorium Widget  OR  5x Truesilver Transformer  OR  2x Thorium Tube" },
}

-- ============================================================================
-- 3. MERCHANT'S FAVOR REWARDS & RECIPES (Scribe, Mounts, Titles + All Professions)
-- ============================================================================
local FAVOR_VENDORS = {
    ["Rewards"]        = { a = "Tamelyn Aldridge / Huey Sunnydale / Dianne Softstep", h = "Gishah / Okamache / Kurvelk Shadowhoof" },
    ["Alchemy"]        = { a = "Nina Surefire (Redridge 10.8, 72.7)",                 h = "Apothecary Durelle (Barrens 49.7, 29.4)" },
    ["Blacksmithing"]  = { a = "Stondry Darkhammer (Redridge 10.8, 72.7)",            h = "Gor'mak (Barrens 49.7, 29.4)" },
    ["Cooking"]        = { a = "Kalsey Sanden (Redridge 10.8, 72.7)",                 h = "Aza'bek (Barrens 49.7, 29.4)" },
    ["Enchanting"]     = { a = "Alynsia (Redridge 10.8, 72.7)",                       h = "Beneris (Barrens 49.7, 29.4)" },
    ["Engineering"]    = { a = "Fritz Fizzle (Redridge 10.8, 72.7)",                  h = "Fizzlefuse (Barrens 49.7, 29.4)" },
    ["Leatherworking"] = { a = "Daniel Stitchsong (Redridge 10.8, 72.7)",             h = "Pawani (Barrens 49.7, 29.4)" },
    ["Tailoring"]      = { a = "Mivin Shadowweave (Redridge 10.8, 72.7)",             h = "Jim'bek (Barrens 49.7, 29.4)" },
}

local FAVOR_REWARDS = {
    -- Special Camp Rewards, Scribe Items, Mount, Pet, Tabard & Titles
    { name = "Forged Delivery Receipt",            prof = "Rewards", skill = 0,   cost = 15,   reqRep = "Friendly", note = "Uncertified Scribe: Turns any empty Waylaid Crate into Notarized Shipping Container (+50 Rep & 1s)." },
    { name = "Forger's Quill",                     prof = "Rewards", skill = 0,   cost = 15,   reqRep = "Honored",  note = "Uncertified Scribe: Rerolls a Craftsman's Writ into a random writ of the same rank." },
    { name = "Camp Faction Tabard",                prof = "Rewards", skill = 0,   cost = 200,  reqRep = "Exalted",  note = "Durotar Supply and Logistics Tabard (Horde) / Azeroth Commerce Authority Tabard (Alliance)." },
    { name = "Profession Certifications (Titles)", prof = "Rewards", skill = 300, cost = 1000, reqRep = "None",     note = "Sold by each profession's recipe vendor. Unlocks account-wide title (e.g. 'the Alchemist') for 300-skill chars." },
    { name = "Advertising License Application",    prof = "Rewards", skill = 0,   cost = 1200, reqRep = "Honored",  note = "Starts quest for a Tradeskill Sign toy (Orcish for Horde / Dwarven for Alliance)." },
    { name = "Packmule Treat (Companion Pet)",     prof = "Rewards", skill = 0,   cost = 1500, reqRep = "Revered",  note = "Sold by Gishah (Horde) / Tamelyn Aldridge (Alliance)." },
    { name = "Reins of the Pack Kodo (Mount)",     prof = "Rewards", skill = 0,   cost = 6000, reqRep = "Exalted",  note = "Req Lv 60 & Journeyman Riding. Sold by Okamache (Horde) / Huey Sunnydale (Alliance)." },

    -- Cooking (6 Recipes - Mana Drinks)
    { name = "Venomous Smoothie",                  prof = "Cooking", skill = 25,  cost = 30,   reqRep = "None",     note = "Mana Drink (Req Lv 1): +1 Spirit for 15 min." },
    { name = "Slimy Smoothie",                     prof = "Cooking", skill = 100, cost = 30,   reqRep = "None",     note = "Mana Drink (Req Lv 5): +3 Spirit for 15 min." },
    { name = "Mrrggl Smrrthle",                    prof = "Cooking", skill = 125, cost = 30,   reqRep = "None",     note = "Mana Drink (Req Lv 15): +5 Spirit for 15 min." },
    { name = "Calcified Smoothie",                 prof = "Cooking", skill = 180, cost = 60,   reqRep = "Friendly", note = "Mana Drink (Req Lv 25): +10 Spirit for 15 min." },
    { name = "Spicy Smoothie",                     prof = "Cooking", skill = 200, cost = 60,   reqRep = "Friendly", note = "Mana Drink (Req Lv 35): +15 Spirit for 15 min." },
    { name = "Wicked Smoothie",                    prof = "Cooking", skill = 250, cost = 90,   reqRep = "Honored",  note = "Mana Drink (Req Lv 45): +20 Spirit for 15 min." },

    -- Alchemy (28 Recipes)
    { name = "Elixir of Lesser Spirit",            prof = "Alchemy", skill = 65,  cost = 45,   reqRep = "None",     note = "Elixir (Req Lv 25): +6 Spirit for 30 min." },
    { name = "Lesser Mageblood Elixir",            prof = "Alchemy", skill = 75,  cost = 45,   reqRep = "None",     note = "Elixir (Req Lv 25): 6 mana per 5 sec for 30 min." },
    { name = "Elixir of Lesser Intellect",         prof = "Alchemy", skill = 95,  cost = 45,   reqRep = "None",     note = "Elixir (Req Lv 25): +6 Intellect for 30 min." },
    { name = "Lesser Cleric's Elixir",             prof = "Alchemy", skill = 95,  cost = 45,   reqRep = "None",     note = "Elixir (Req Lv 25): +20 healing for 30 min." },
    { name = "Lesser Arcane Elixir",               prof = "Alchemy", skill = 120, cost = 45,   reqRep = "None",     note = "Elixir (Req Lv 25): +15 spell damage for 30 min." },
    { name = "Mender's Potion",                    prof = "Alchemy", skill = 130, cost = 45,   reqRep = "None",     note = "Potion (Req Lv 25): +31 healing for 30 sec." },
    { name = "Spellblasting Potion",               prof = "Alchemy", skill = 135, cost = 45,   reqRep = "None",     note = "Potion (Req Lv 25): +16 spell damage for 30 sec." },
    { name = "Frenzy Potion",                      prof = "Alchemy", skill = 140, cost = 45,   reqRep = "None",     note = "Potion (Req Lv 25): +28 attack power for 30 sec." },
    { name = "Elixir of Greater Spirit",           prof = "Alchemy", skill = 165, cost = 120,  reqRep = "Friendly", note = "Elixir (Req Lv 55): +18 Spirit for 30 min." },
    { name = "Greater Mageblood Elixir",           prof = "Alchemy", skill = 175, cost = 120,  reqRep = "Friendly", note = "Elixir (Req Lv 55): 20 mana per 5 sec for 30 min." },
    { name = "Greater Cleric's Elixir",            prof = "Alchemy", skill = 195, cost = 120,  reqRep = "Friendly", note = "Elixir (Req Lv 55): +40 healing for 30 min." },
    { name = "Elixir of Greater Fortitude",        prof = "Alchemy", skill = 200, cost = 120,  reqRep = "Friendly", note = "Elixir (Req Lv 55): +400 health for 30 min." },
    { name = "Dragonfire Potion",                  prof = "Alchemy", skill = 245, cost = 120,  reqRep = "Friendly", note = "Potion (Req Lv 35): 282 Fire damage cone + 35 every 2s for 8s." },
    { name = "Elixir of the Phalanx",              prof = "Alchemy", skill = 250, cost = 180,  reqRep = "Honored",  note = "Elixir (Req Lv 55): +400 health and +500 armor for 30 min." },
    { name = "Caustic Smog Potion",                prof = "Alchemy", skill = 265, cost = 180,  reqRep = "Honored",  note = "Potion (Req Lv 45): Thrown cloud (12s) dealing 31-36 Nature dmg/sec." },
    { name = "Potion of Venomous Blood",           prof = "Alchemy", skill = 275, cost = 180,  reqRep = "Honored",  note = "Potion (Req Lv 30): Transfers Bleed doses to nearby enemies (325 Nature dmg)." },
    { name = "Elixir of Cunning / Ferocity / Sages / Whale", prof = "Alchemy", skill = 275, cost = 180, reqRep = "Honored", note = "4 Elixirs (Req Lv 55, 180 Favor each): +25 Agi/Int, +18 Str/Agi, or +25 Spi & 2% Crit." },
    { name = "Major Mender's / Elemental Purging / Elixir of the Owl", prof = "Alchemy", skill = 280, cost = 180, reqRep = "Honored", note = "180 Favor each: +88 heal (30s) | +105 spell dmg vs Elementals | +25 Int & 2% Crit." },
    { name = "Major Spellblasting / Nature Power / Wicked Regen", prof = "Alchemy", skill = 285, cost = 180, reqRep = "Honored", note = "180 Favor each: +47 spell dmg (30s) | +40 Nature dmg | 9 HP & 10 MP per 5s." },
    { name = "Major Frenzy Potion",                prof = "Alchemy", skill = 290, cost = 240,  reqRep = "Honored",  note = "Potion (Req Lv 55): +80 attack power for 30 sec." },
    { name = "Elixir of the Grizzly",              prof = "Alchemy", skill = 300, cost = 240,  reqRep = "Honored",  note = "Elixir (Req Lv 55): +25 Strength and 2% crit for 30 min." },

    -- Blacksmithing (61 Recipes grouped cleanly by tier/set + weapons)
    { name = "Guard's / Veteran's / Acolyte's / Protector's / Crusader's Chain Sets (Lv 12-25)", prof = "Blacksmithing", skill = 45, cost = 30, reqRep = "None", note = "30 Plans (30 Favor each, Skill 45-125): Belt (45), Gloves (80), Boots (85), Helm (95), Shirt (110), Leggings (125) for Tank/DPS/Healer/Pally." },
    { name = "Sentinel's / Officer's / Prefect's / Warder's / Justicar's Gauntlet & Pauldrons", prof = "Blacksmithing", skill = 175, cost = 60, reqRep = "Friendly", note = "10 Plans (60 Favor each): Gauntlet (Skill 175, Lv 35) & Pauldrons (Skill 210, Lv 42) across all 5 sets." },
    { name = "Sentinel's / Officer's / Prefect's / Warder's / Justicar's Wrists, Boots & Waist", prof = "Blacksmithing", skill = 225, cost = 90, reqRep = "Honored", note = "15 Plans (90 Favor each): Wristguards (225, Lv 45), Sabatons (240, Lv 47), Waistguard (250, Lv 50) across all 5 sets." },
    { name = "Thorium Cestus & Thorium Greatmace", prof = "Blacksmithing", skill = 250, cost = 90,   reqRep = "Honored",  note = "Weapons (Req Lv 50, 90 Favor each): 1H Fist Weapon & 2H Mace." },
    { name = "Enriched Thorium Breastplate, Helm & Leggings", prof = "Blacksmithing", skill = 300, cost = 120, reqRep = "Honored", note = "Paladin Tank Plate (Req Lv 57-58, 120 Favor each): Chest, Head & Legs." },
    { name = "Legionite Glaive",                   prof = "Blacksmithing", skill = 300, cost = 120,  reqRep = "Honored",  note = "Weapon (Req Lv 58): Two-Hand Polearm." },

    -- Enchanting (39 Recipes)
    { name = "Relics (Lv 20): Mystic Mushroom / Driftwood Icon / Tenets of Silver Hand", prof = "Enchanting", skill = 130, cost = 45, reqRep = "None", note = "3 Relics (45 Favor each): Idol, Totem & Libram (Req Lv 20)." },
    { name = "Enchant Weapon - Insight / Recovery / Revelation", prof = "Enchanting", skill = 140, cost = 45, reqRep = "None", note = "3 Weapon Enchants (45 Favor each): +5% Spirit proc | 5% heal on dodge/parry | +100% spell crit after non-crit." },
    { name = "Caster Gear (Lv 25): Glimmering Staff, Soulstaff, Orb of Mystic Insight, Orb of Souls", prof = "Enchanting", skill = 140, cost = 45, reqRep = "None", note = "4 Caster Weapons/Off-hands (45 Favor each, Req Lv 25)." },
    { name = "Enchant Necklace - Agility / Deflection / Healing / Spell Power / Strength", prof = "Enchanting", skill = 210, cost = 120, reqRep = "Friendly", note = "5 Necklace Enchants (120 Favor each): +5 Agi | +5 Def | +11 Heal/+4 SP | +6 SP | +5 Str." },
    { name = "Relics (Lv 40): Libram of Invocation / Talons of Wrath / Totem of Ancestral Protection", prof = "Enchanting", skill = 210, cost = 120, reqRep = "Friendly", note = "3 Relics (120 Favor each): Libram, Idol & Totem (Req Lv 40)." },
    { name = "Enchant Chest - Absorption",         prof = "Enchanting", skill = 220, cost = 120,  reqRep = "Friendly", note = "Armor Enchant: Hits have a 25% chance to absorb 50 damage." },
    { name = "Caster Gear (Lv 45): Dreamstaff, Radiant Staff, Truesilver Conduit, Twisting Essence Jar", prof = "Enchanting", skill = 220, cost = 120, reqRep = "Friendly", note = "4 Caster Staves/Off-hands (120 Favor each, Req Lv 45)." },
    { name = "Brilliant Wand",                     prof = "Enchanting", skill = 275, cost = 180,  reqRep = "Honored",  note = "Wand (Req Lv 55)." },
    { name = "Enchant 2H Weapon - Mighty Healing / Mighty Spell Power / Spellblasting", prof = "Enchanting", skill = 300, cost = 240, reqRep = "Honored", note = "3 2H Enchants (240 Favor each): +100 Heal/+34 SP | +55 SP & Heal | +65 Spell Power." },
    { name = "Enchant Bracer (Spellpower/Deflection/Int), Cloak (Agi) & Off-Hand (Wisdom)", prof = "Enchanting", skill = 300, cost = 240, reqRep = "Honored", note = "5 Enchants (240 Favor each): Bracer +16 SP / +6 Def / +9 Int | Cloak +5 Agi | Off-Hand +6 Int/+5 Spi." },
    { name = "Enchant Gloves - Arcane Power / Holy Power / Natural Power / Superior Strength", prof = "Enchanting", skill = 300, cost = 240, reqRep = "Honored", note = "4 Glove Enchants (240 Favor each): +20 Arcane/Holy/Nature dmg | +15 Strength." },
    { name = "Relics (Lv 55-60): Idol of the Dream / Libram of Holy Alacrity / Totem of Thunder", prof = "Enchanting", skill = 300, cost = 240, reqRep = "Honored", note = "3 Endgame Relics (240 Favor each)." },

    -- Engineering (26 Recipes)
    { name = "SAF-T Dynamite (25), SAF-T Tabs (25) & SAF-T Copper Bomb (55)", prof = "Engineering", skill = 25, cost = 45, reqRep = "None", note = "3 Schematics (45 Favor each): Early bombs & parts." },
    { name = "Satchel of Copper Bombs (85), EZ-Thro Wrap (100), Copper Bomb XL (130), Padding (145)", prof = "Engineering", skill = 85, cost = 45, reqRep = "None", note = "4 Schematics (45 Favor each): Thrown bomb satchel, parts & bombs." },
    { name = "Satchel of Bronze Bombs (165), SAF-T Bell (175) & EZ-Thro Fireproof Fuse (190)", prof = "Engineering", skill = 165, cost = 180, reqRep = "Friendly", note = "3 Schematics (180 Favor each): Thrown Bronze Bomb satchel (Lv 28) & parts." },
    { name = "Belts (Lv 30): Clanking Cord (Mail), Gizmo Girdle (Leather), Whimsical Waistwrap (Cloth)", prof = "Engineering", skill = 175, cost = 180, reqRep = "Friendly", note = "3 Waist Schematics (180 Favor each, Req Lv 30)." },
    { name = "Goggles (Lv 40): Bent (Leather), Dented (Plate), Floppy (Cloth), Stuckbutton (Mail)", prof = "Engineering", skill = 200, cost = 180, reqRep = "Friendly", note = "4 Head Goggle Schematics (180 Favor each, Req Lv 40)." },
    { name = "Emergency Field Cloak (225), Compact Critter Carrier (225) & Satchel of Iron Bombs (230)", prof = "Engineering", skill = 225, cost = 270, reqRep = "Honored", note = "3 Schematics (270 Favor each): Trinket cloak, gadget (Lv 40) & Thrown Iron Bombs (Lv 41)." },
    { name = "SAF-T Disposable Parachute (250) & Satchel of Dark Iron Bombs (285)", prof = "Engineering", skill = 250, cost = 270, reqRep = "Honored", note = "2 Schematics (270 Favor each): Parachute cloak & Thrown Dark Iron Bombs (Lv 52)." },
    { name = "Gnomish Poultryizer, Stealthman 52, Ultralight Goblin Glider & Rechargeable Battery", prof = "Engineering", skill = 300, cost = 360, reqRep = "Honored", note = "4 Endgame Gadgets/Trinkets (360 Favor each, Skill 300)." },

    -- Leatherworking (81 Recipes)
    { name = "Brawler's / Defender's / Trapper's / Totemic / Stormrider's / Wisdom's Sets (Lv 12-25)", prof = "Leatherworking", skill = 60, cost = 30, reqRep = "None", note = "36 Patterns (30 Favor each, Skill 60-125): Belt (60), Gloves (75), Boots (85), Hood (100), Tunic (110), Legs (125)." },
    { name = "Forceful Thick Armor Kit",           prof = "Leatherworking", skill = 185, cost = 60,   reqRep = "Friendly", note = "Armor Kit (Req Lv 40)." },
    { name = "Prowler's / Skulker's / Warden's / Stalker's / Skirmisher's / Skycaller's / Mender's Gloves & Shoulders", prof = "Leatherworking", skill = 175, cost = 60, reqRep = "Friendly", note = "18 Patterns (60 Favor each): Gloves (Skill 175, Lv 35) & Leather/Mail Shoulders (Skill 210, Lv 42)." },
    { name = "Mystic Rugged Armor Kit",            prof = "Leatherworking", skill = 235, cost = 90,   reqRep = "Honored",  note = "Armor Kit (Req Lv 50)." },
    { name = "Prowler's / Skulker's / Warden's / Stalker's / Skirmisher's / Skycaller's / Mender's Bracers, Boots & Belts", prof = "Leatherworking", skill = 225, cost = 90, reqRep = "Honored", note = "25 Patterns (90 Favor each): Bracers (225, Lv 45), Boots/Sabatons (235, Lv 47), Waist/Belt (250, Lv 50)." },

    -- Tailoring (67 Recipes)
    { name = "Flame / Silky / Pearly / Shadow / Shining / Pristine Sets (Lv 12-25)", prof = "Tailoring", skill = 60, cost = 30, reqRep = "None", note = "36 Patterns (30 Favor each, Skill 60-125): Boots (60), Gloves (75), Sash (85), Circlet (100), Gown (110), Leggings (125)." },
    { name = "Mageweave Reagent Bag (190) & Runecloth Reagent Bag (215)", prof = "Tailoring", skill = 190, cost = 60, reqRep = "Friendly", note = "2 Reagent Bag Patterns (60 Favor each, Friendly)." },
    { name = "Fiery / Frothing / Golden / Black / Radiant / Nethergeld Handwraps, Shoulders, Cuffs & Waistcords", prof = "Tailoring", skill = 165, cost = 60, reqRep = "Friendly", note = "23 Patterns (60 Favor each): Handwraps (165, Lv 35), Shoulders (195, Lv 42), Cuffs (205, Lv 45), Waistcord (215, Lv 47)." },
    { name = "Fiery / Frothing / Golden / Black / Radiant / Gilded Sandals (Lv 50)", prof = "Tailoring", skill = 235, cost = 90, reqRep = "Honored", note = "6 Sandal Patterns (90 Favor each, Skill 235, Req Lv 50)." },
}

local activeCampSub = "SUPPLIES"
local activeFavorTab = "CRATES"
local campFilter = "ALL"
local campSearch = ""
local favorFilter = "ALL"
local favorSearch = ""

local campFrame, suppliesView, blueprintView
local crateRows, crateGuideRows, favorRows, bpRows = {}, {}, {}, {}

local function GetMyProfSkillMap()
    local map = {}
    if not (GetProfessions and GetProfessionInfo) then return map end
    for i = 1, 6 do
        local idx = select(i, GetProfessions())
        if idx then
            local name, _, skill = GetProfessionInfo(idx)
            if name then map[name] = skill or 0 end
        end
    end
    return map
end

local function GetMerchantsFavorCount()
    return ns:GetMerchantsFavorCount()
end

local function GetSupplyReputation()
    return ns:GetSupplyReputation()
end

local function ParseCrateTooltip(bag, slot)
    local lines = {}
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then return lines end
    local ok, tt = pcall(C_TooltipInfo.GetBagItem, bag, slot)
    if not ok or not tt or not tt.lines then return lines end

    for idx, line in ipairs(tt.lines) do
        local txt = line.leftText
        if idx > 1 and txt and txt ~= "" then
            local lt = string.lower(txt)
            local skip = lt:find("soulbound", 1, true)
                or lt:find("binds ", 1, true)
                or lt:find("use:", 1, true)
                or lt:find("unique", 1, true)
                or lt:find("requires ", 1, true)
                or lt:find("right click", 1, true)
                or lt:find("fill with", 1, true)
            if not skip then
                local qty, itemName = txt:match("(%d+)%s*[xX]?%s+(.+)")
                if not qty then
                    itemName, qty = txt:match("(.+)%s+[xX](%d+)")
                end
                local parsedID, have, ah = nil, nil, nil
                if itemName then
                    itemName = strtrim(itemName:gsub("[%.%(%)]", ""))
                    local _, link = ns:SafeGetItemInfo(itemName)
                    if link then
                        parsedID = tonumber(link:match("item:(%d+)"))
                        if parsedID then
                            have = ns:SafeGetItemCount(parsedID, true)
                            local mv = ns:GetMarketPrice(parsedID, link)
                            if mv and mv > 0 then ah = mv * (tonumber(qty) or 1) end
                        end
                    end
                end
                table.insert(lines, {
                    raw = txt,
                    itemID = parsedID,
                    qty = tonumber(qty) or 1,
                    have = have,
                    ahTotal = ah,
                })
            end
        end
    end
    return lines
end

local function ScanWaylaidCratesInBags()
    local crates = {}
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then return crates end
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local name = info.itemName or ns:SafeGetItemInfo(info.itemID)
                if name then
                    local lname = string.lower(name)
                    if lname:find("waylaid", 1, true) or lname:find("supply crate", 1, true) or lname:find("sealed crate", 1, true) then
                        table.insert(crates, {
                            bag = bag,
                            slot = slot,
                            itemID = info.itemID,
                            name = name,
                            link = info.hyperlink,
                            icon = info.iconFileID,
                            count = info.stackCount or 1,
                            bundles = ParseCrateTooltip(bag, slot),
                        })
                    end
                end
            end
        end
    end
    return crates
end

-- =========================
-- REFRESH VIEWS
-- =========================
local CRATE_ICONS = {
    ["White"] = "Interface\\Icons\\INV_Crate_01",
    ["Green"] = "Interface\\Icons\\INV_Crate_04",
}

local function GetBlueprintIcon(bp)
    local outID = ns.GetRecipeOutputItemID and ns:GetRecipeOutputItemID(bp.name)
    if outID then
        return ns:SafeGetItemIcon(outID)
    end
    if bp.name:find("Campfire", 1, true) then return "Interface\\Icons\\Spell_Fire_Fire" end
    if bp.name:find("Tent", 1, true) then return "Interface\\Icons\\INV_Misc_Cape_11" end
    if bp.name:find("Bot", 1, true) then return "Interface\\Icons\\INV_Gizmo_08" end
    return (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[bp.prof]) or "Interface\\Icons\\Spell_Fire_Fire"
end

local function GetFavorRewardIcon(item)
    if item.name:find("Kodo", 1, true) then return "Interface\\Icons\\Ability_Mount_Kodo_01" end
    if item.name:find("Packmule", 1, true) then return "Interface\\Icons\\INV_Box_PetCarrier_01" end
    if item.name:find("Tabard", 1, true) then return "Interface\\Icons\\INV_Shirt_GuildTabard_01" end
    if item.name:find("Receipt", 1, true) or item.name:find("Quill", 1, true) then return "Interface\\Icons\\INV_Scroll_03" end
    if item.name:find("Certification", 1, true) then return "Interface\\Icons\\INV_Misc_Note_02" end
    return (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[item.prof]) or "Interface\\Icons\\INV_Misc_Coin_02"
end

local function RefreshSuppliesView()
    if not suppliesView or not suppliesView:IsShown() then return end

    local favor = GetMerchantsFavorCount()
    suppliesView.favorVal:SetText(tostring(favor))

    local facName, standing, cur, max, npcHint, isExalted = GetSupplyReputation()
    local repStr = isExalted and (standing .. " (Max)") or string.format("%s (%d / %d)", standing, cur, max)
    suppliesView.repTitle:SetText(string.format("%s   |cffe6c052%s|r   •   |cffaaaaaaWrits: 75 / 125 / 200 Rep  •  Forged Receipt (Friendly): 50 Rep|r", facName, repStr))
    suppliesView.repNpc:SetText(npcHint)
    suppliesView.repBar:SetMinMaxValues(0, max)
    suppliesView.repBar:SetValue(math.max(0, math.min(cur, max)))

    suppliesView.cratesBox:SetShown(activeFavorTab == "CRATES")
    suppliesView.guideBox:SetShown(activeFavorTab == "GUIDE")
    suppliesView.spendBox:SetShown(activeFavorTab == "SPEND")

    for k, b in pairs(suppliesView.subTabBtns or {}) do
        if k == activeFavorTab then
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            b.txt:SetTextColor(0.85, 0.85, 0.85)
        end
    end

    if activeFavorTab == "CRATES" then
        local crates = ScanWaylaidCratesInBags()
        for _, r in ipairs(crateRows) do r:Hide() end
        local y = 0
        for i, c in ipairs(crates) do
            local row = crateRows[i]
            if not row then
                row = CreateFrame("Frame", nil, suppliesView.cratesChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(830, 58)
                crateRows[i] = row
                row.iconHolder = ns.UI:CreateFramedIcon(row, 32)
                row.iconHolder:SetPoint("TOPLEFT", 10, -10)
                row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.name:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, -1)
                row.details = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.details:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4); row.details:SetWidth(680); row.details:SetJustifyH("LEFT")
                row.trackBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
                row.trackBtn:SetSize(96, 22); row.trackBtn:SetPoint("TOPRIGHT", -10, -10)
                ns.UI:ApplyBackdrop(row.trackBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
                local tt = row.trackBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); tt:SetPoint("CENTER"); tt:SetText("Shopping List")
            end
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            row.iconHolder.tex:SetTexture(c.icon or 134400)
            row.name:SetText(c.name .. (c.count > 1 and (" x" .. c.count) or ""))

            local summaryLines = {}
            local firstTrackable = nil
            for _, b in ipairs(c.bundles or {}) do
                if b.itemID and not firstTrackable then firstTrackable = b end
                local extra = ""
                if b.have ~= nil then
                    extra = string.format(" [%s%d/%d|r]", b.have >= b.qty and "|cff44dd66" or "|cffffffff", b.have, b.qty)
                end
                if b.ahTotal then
                    extra = extra .. " (" .. ns:FormatMoney(b.ahTotal) .. ")"
                end
                table.insert(summaryLines, b.raw .. extra)
            end
            row.details:SetText(#summaryLines > 0 and table.concat(summaryLines, "   •   ") or "Hover crate to inspect required items (fill ONLY ONE bundle).")

            row.trackBtn:SetShown(firstTrackable ~= nil)
            if firstTrackable then
                row.trackBtn:SetScript("OnClick", function()
                    if ns.TrackItem then ns:TrackItem(firstTrackable.itemID, firstTrackable.qty, c.name) end
                end)
            end

            local h = math.max(54, 34 + (row.details:GetStringHeight() or 14) + 10)
            row:SetHeight(h)
            row:EnableMouse(true)
            row:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if c.link then GameTooltip:SetHyperlink(c.link) else GameTooltip:SetItemByID(c.itemID) end
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
            y = y + h + 6; row:Show()
        end
        suppliesView.cratesChild:SetHeight(math.max(y, 1))
        suppliesView.cratesEmpty:SetShown(#crates == 0)

    elseif activeFavorTab == "GUIDE" then
        for _, r in ipairs(crateGuideRows) do r:Hide() end
        local y = 0
        for i, cg in ipairs(WAYLAID_CRATE_GUIDE) do
            local row = crateGuideRows[i]
            if not row then
                row = CreateFrame("Frame", nil, suppliesView.guideChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(830, 50)
                ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
                crateGuideRows[i] = row
                row.iconHolder = ns.UI:CreateFramedIcon(row, 30)
                row.iconHolder:SetPoint("LEFT", 10, 0)
                row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.name:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, 2); row.name:SetWidth(620); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
                row.bundles = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.bundles:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4); row.bundles:SetWidth(620); row.bundles:SetJustifyH("LEFT")
                row.reward = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.reward:SetPoint("RIGHT", -12, 0)
            end
            row.iconHolder.tex:SetTexture(CRATE_ICONS[cg.quality] or "Interface\\Icons\\INV_Crate_01")
            local qColor = (cg.quality == "Green") and "|cff1eff00" or "|cffffffff"
            row.name:SetText(string.format("%s%s|r   |cffaaaaaa(%s • Req Lv %d)|r", qColor, cg.name, cg.tier, cg.reqLv))
            row.bundles:SetText("Fill with ONE of:  |cffcccccc" .. cg.bundles .. "|r")
            row.reward:SetText(string.format("|cff44dd66+%d Favor|r  |cffaaaaaa(%s)|r", cg.favor, cg.coin))
            local rowH = math.max(50, 26 + (row.bundles:GetStringHeight() or 14) + 12)
            row:SetHeight(rowH)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
            y = y + rowH + 4; row:Show()
        end
        suppliesView.guideChild:SetHeight(math.max(y, 1))

    else
        for k, b in pairs(suppliesView.favorFilterBtns or {}) do
            if k == favorFilter then
                ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                b.txt:SetTextColor(0.82, 0.82, 0.82)
            end
        end

        local q = string.lower(strtrim(favorSearch or ""))
        local isH = ns:IsHorde()
        local filtered = {}
        for _, item in ipairs(FAVOR_REWARDS) do
            local matchFilter = (favorFilter == "ALL") or (favorFilter == item.prof)
            local matchSearch = (q == "")
                or string.lower(item.name):find(q, 1, true)
                or string.lower(item.prof):find(q, 1, true)
                or string.lower(item.note):find(q, 1, true)
            if matchFilter and matchSearch then
                table.insert(filtered, item)
            end
        end

        for _, r in ipairs(favorRows) do r:Hide() end
        local y = 0
        for i, item in ipairs(filtered) do
            local row = favorRows[i]
            if not row then
                row = CreateFrame("Frame", nil, suppliesView.spendChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(830, 52)
                ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
                favorRows[i] = row
                row.iconHolder = ns.UI:CreateFramedIcon(row, 30)
                row.iconHolder:SetPoint("LEFT", 10, 0)
                row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.name:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, 2); row.name:SetWidth(665); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
                row.note = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.note:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4); row.note:SetWidth(665); row.note:SetJustifyH("LEFT")
                row.cost = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.cost:SetPoint("RIGHT", -12, 0)
            end
            row.iconHolder.tex:SetTexture(GetFavorRewardIcon(item))
            local vInfo = FAVOR_VENDORS[item.prof]
            local vendorName = vInfo and (isH and vInfo.h or vInfo.a) or ""
            local skillStr = (item.skill and item.skill > 0) and string.format("%s %d", item.prof, item.skill) or item.prof
            row.name:SetText(string.format("%s   |cffaaaaaa(%s • %s)|r", item.name, skillStr, item.reqRep))
            row.note:SetText(item.note .. (vendorName ~= "" and ("  |cff888888[" .. vendorName .. "]|r") or ""))
            local canAfford = favor >= item.cost
            row.cost:SetText(string.format("%s%d Favor|r", canAfford and "|cff44dd66" or "|cffffcc33", item.cost))
            local rowH = math.max(52, 26 + (row.note:GetStringHeight() or 14) + 12)
            row:SetHeight(rowH)
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
            y = y + rowH + 4; row:Show()
        end
        suppliesView.spendChild:SetHeight(math.max(y, 1))
    end
end

local function RefreshBlueprintsView()
    if not blueprintView or not blueprintView:IsShown() then return end

    if blueprintView.camp101Status and ns.GetCampBenefitStatus then
        blueprintView.camp101Status:SetText("Status: " .. ns:GetCampBenefitStatus())
    end

    local myProfs = GetMyProfSkillMap()
    local q = string.lower(strtrim(campSearch or ""))

    for k, b in pairs(blueprintView.filterBtns or {}) do
        if k == campFilter then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            b.txt:SetTextColor(0.82, 0.82, 0.82)
        end
    end

    local filtered = {}
    for _, bp in ipairs(CAMPING_BLUEPRINTS) do
        local matchFilter = (campFilter == "ALL")
                         or (campFilter == "MINE" and myProfs[bp.prof] ~= nil)
                         or (campFilter == "STATIONS" and bp.station == true)
                         or (campFilter == bp.prof)
        local matchSearch = (q == "")
            or string.lower(bp.name):find(q, 1, true)
            or string.lower(bp.prof):find(q, 1, true)
            or string.lower(bp.source):find(q, 1, true)
            or string.lower(bp.effect):find(q, 1, true)
            or string.lower(bp.mats or ""):find(q, 1, true)
        if matchFilter and matchSearch then
            table.insert(filtered, bp)
        end
    end

    for _, r in ipairs(bpRows) do r:Hide() end
    local y = 0
    for i, bp in ipairs(filtered) do
        local row = bpRows[i]
        if not row then
            row = CreateFrame("Frame", nil, blueprintView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 62)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            bpRows[i] = row
            row.iconHolder = ns.UI:CreateFramedIcon(row, 34)
            row.iconHolder:SetPoint("LEFT", 10, 0)
            row.title = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            row.title:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, 4); row.title:SetWidth(650); row.title:SetJustifyH("LEFT"); row.title:SetWordWrap(false)
            row.sub = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.sub:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -4); row.sub:SetWidth(650); row.sub:SetJustifyH("LEFT")
            row.mats = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            row.mats:SetPoint("TOPLEFT", row.sub, "BOTTOMLEFT", 0, -3); row.mats:SetWidth(650); row.mats:SetJustifyH("LEFT")
            row.status = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row.status:SetPoint("RIGHT", -12, 0)
        end
        row.iconHolder.tex:SetTexture(GetBlueprintIcon(bp))
        local mySkill = myProfs[bp.prof]
        local hasSkill = mySkill and mySkill >= bp.skill
        local stationBadge = bp.station and "   |cffe6c052[Crafting Station]|r" or ""

        row.title:SetText(string.format("%s   |cffaaaaaa(%s %d)|r%s", bp.name, bp.prof, bp.skill, stationBadge))
        row.sub:SetText(bp.effect)
        row.mats:SetText(string.format("Source: |cffcccccc%s|r   •   Mats: |cffcccccc%s|r", bp.source, bp.mats or "None"))
        if mySkill then
            row.status:SetText(hasSkill and "|cff44dd66Can Use|r" or string.format("|cffffcc33Need %d %s|r", bp.skill, bp.prof))
        else
            row.status:SetText("|cff888888" .. bp.prof .. "|r")
        end

        local rowH = math.max(62, 26 + (row.sub:GetStringHeight() or 14) + (row.mats:GetStringHeight() or 14) + 14)
        row:SetHeight(rowH)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        y = y + rowH + 4
        row:Show()
    end
    blueprintView.scrollChild:SetHeight(math.max(y, 1))
end

-- =========================
-- BUILD CAMPING TAB
-- =========================
local function BuildCampingTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    campFrame = f

    local subBtns = {}
    local function SelectSub(key)
        activeCampSub = key
        for k, b in pairs(subBtns) do
            if k == key then
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        suppliesView:SetShown(key == "SUPPLIES")
        blueprintView:SetShown(key == "CAMPING")
        if key == "SUPPLIES" then RefreshSuppliesView() else RefreshBlueprintsView() end
    end

    local b1 = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    b1:SetSize(140, 24); b1:SetPoint("TOPLEFT", 14, -12)
    b1.txt = b1:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b1.txt:SetPoint("CENTER"); b1.txt:SetText("Supplies & Favor")
    b1:SetScript("OnClick", function() SelectSub("SUPPLIES") end)
    subBtns["SUPPLIES"] = b1

    local b2 = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    b2:SetSize(150, 24); b2:SetPoint("LEFT", b1, "RIGHT", 6, 0)
    b2.txt = b2:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b2.txt:SetPoint("CENTER"); b2.txt:SetText("Camping & Stations")
    b2:SetScript("OnClick", function() SelectSub("CAMPING") end)
    subBtns["CAMPING"] = b2

    local topHint = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    topHint:SetPoint("TOPRIGHT", -14, -18)
    topHint:SetText("Sit (/sit) 1 min near a Campfire for 1-hr Camp Benefits  •  Fill 1 bundle per Waylaid Crate")

    -- 1. SUPPLIES & FAVOR VIEW
    suppliesView = CreateFrame("Frame", nil, f)
    suppliesView:SetPoint("TOPLEFT", 0, -44)
    suppliesView:SetPoint("BOTTOMRIGHT", 0, 0)
    suppliesView.subTabBtns = {}
    suppliesView.favorFilterBtns = {}

    local favCard = CreateFrame("Frame", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
    favCard:SetPoint("TOPLEFT", 14, -4); favCard:SetSize(180, 68)
    ns.UI:ApplyBackdrop(favCard, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local fLbl = favCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); fLbl:SetPoint("TOPLEFT", 12, -10); fLbl:SetText("MERCHANT'S FAVOR")
    suppliesView.favorVal = favCard:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); suppliesView.favorVal:SetPoint("TOPLEFT", fLbl, "BOTTOMLEFT", 0, -6)

    local repCard = CreateFrame("Frame", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
    repCard:SetPoint("LEFT", favCard, "RIGHT", 10, 0); repCard:SetSize(664, 68)
    ns.UI:ApplyBackdrop(repCard, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    suppliesView.repTitle = repCard:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); suppliesView.repTitle:SetPoint("TOPLEFT", 12, -10)
    suppliesView.repBar = CreateFrame("StatusBar", nil, repCard)
    suppliesView.repBar:SetPoint("TOPLEFT", 12, -30); suppliesView.repBar:SetSize(640, 8)
    suppliesView.repBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8"); suppliesView.repBar:SetStatusBarColor(0.85, 0.65, 0.20)
    local rbg = suppliesView.repBar:CreateTexture(nil, "BACKGROUND"); rbg:SetAllPoints(); rbg:SetColorTexture(0.05, 0.05, 0.05, 0.9)
    suppliesView.repNpc = repCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); suppliesView.repNpc:SetPoint("BOTTOMLEFT", 12, 8)

    local prevST
    for _, st in ipairs({
        { k = "CRATES", l = "Crates in Bags" },
        { k = "GUIDE",  l = "All 30 Waylaid Crates" },
        { k = "SPEND",  l = "Spend Your Favor (Recipes & Rewards)" },
    }) do
        local btn = CreateFrame("Button", nil, suppliesView, BackdropTemplateMixin and "BackdropTemplate")
        ns.UI:ApplyBackdrop(btn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        btn.txt = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); btn.txt:SetPoint("CENTER"); btn.txt:SetText(st.l)
        btn:SetSize(math.max(btn.txt:GetStringWidth() or 0, 96) + 24, 22)
        if not prevST then btn:SetPoint("TOPLEFT", favCard, "BOTTOMLEFT", 0, -10) else btn:SetPoint("LEFT", prevST, "RIGHT", 6, 0) end
        btn:SetScript("OnClick", function() activeFavorTab = st.k; RefreshSuppliesView() end)
        suppliesView.subTabBtns[st.k] = btn
        prevST = btn
    end

    -- 1A. Crates in Bags Box
    suppliesView.cratesBox = CreateFrame("Frame", nil, suppliesView)
    suppliesView.cratesBox:SetPoint("TOPLEFT", 14, -112); suppliesView.cratesBox:SetPoint("BOTTOMRIGHT", -14, 14)
    local crScroll = CreateFrame("ScrollFrame", nil, suppliesView.cratesBox, "UIPanelScrollFrameTemplate")
    crScroll:SetPoint("TOPLEFT", 0, 0); crScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    suppliesView.cratesChild = CreateFrame("Frame", nil, crScroll); suppliesView.cratesChild:SetSize(830, 1); crScroll:SetScrollChild(suppliesView.cratesChild)
    suppliesView.cratesEmpty = suppliesView.cratesBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    suppliesView.cratesEmpty:SetPoint("CENTER", 0, 20)
    suppliesView.cratesEmpty:SetText("No Waylaid / Supply Crates in your bags right now.\nClick 'All 30 Waylaid Crates' above to browse all crate bundle options & rewards!")
    suppliesView.cratesEmpty:SetTextColor(0.7, 0.7, 0.7)

    -- 1B. All 30 Waylaid Crates Reference Box
    suppliesView.guideBox = CreateFrame("Frame", nil, suppliesView)
    suppliesView.guideBox:SetPoint("TOPLEFT", 14, -112); suppliesView.guideBox:SetPoint("BOTTOMRIGHT", -14, 14)
    suppliesView.guideBox:Hide()
    local gdScroll = CreateFrame("ScrollFrame", nil, suppliesView.guideBox, "UIPanelScrollFrameTemplate")
    gdScroll:SetPoint("TOPLEFT", 0, 0); gdScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    suppliesView.guideChild = CreateFrame("Frame", nil, gdScroll); suppliesView.guideChild:SetSize(830, 1); gdScroll:SetScrollChild(suppliesView.guideChild)

    -- 1C. Spend Your Favor Box (with Profession Filter & Search)
    suppliesView.spendBox = CreateFrame("Frame", nil, suppliesView)
    suppliesView.spendBox:SetPoint("TOPLEFT", 14, -112); suppliesView.spendBox:SetPoint("BOTTOMRIGHT", -14, 14)
    suppliesView.spendBox:Hide()

    local fSearch = CreateFrame("EditBox", nil, suppliesView.spendBox, "InputBoxTemplate")
    fSearch:SetSize(150, 20); fSearch:SetPoint("TOPLEFT", 4, -2); fSearch:SetAutoFocus(false)
    local fPH = fSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); fPH:SetPoint("LEFT", 4, 0); fPH:SetText("Search rewards...")
    fSearch:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        fPH:SetShown(t == "")
        favorSearch = t
        RefreshSuppliesView()
    end)
    fSearch:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    fSearch:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local prevFF
    for _, tab in ipairs({
        { k = "ALL",            l = "All" },
        { k = "Rewards",        l = "Rewards" },
        { k = "Alchemy",        l = "Alch" },
        { k = "Blacksmithing",  l = "BS" },
        { k = "Cooking",        l = "Cook" },
        { k = "Enchanting",     l = "Ench" },
        { k = "Engineering",    l = "Eng" },
        { k = "Leatherworking", l = "LW" },
        { k = "Tailoring",      l = "Tailor" },
    }) do
        local b = CreateFrame("Button", nil, suppliesView.spendBox, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(20)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(tab.l)
        b:SetWidth(math.max(b.txt:GetStringWidth() or 0, 28) + 12)
        if not prevFF then b:SetPoint("LEFT", fSearch, "RIGHT", 8, 0) else b:SetPoint("LEFT", prevFF, "RIGHT", 4, 0) end
        b:SetScript("OnClick", function() favorFilter = tab.k; RefreshSuppliesView() end)
        suppliesView.favorFilterBtns[tab.k] = b
        prevFF = b
    end

    local spScroll = CreateFrame("ScrollFrame", nil, suppliesView.spendBox, "UIPanelScrollFrameTemplate")
    spScroll:SetPoint("TOPLEFT", 0, -28); spScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    suppliesView.spendChild = CreateFrame("Frame", nil, spScroll); suppliesView.spendChild:SetSize(830, 1); spScroll:SetScrollChild(suppliesView.spendChild)

    -- 2. CAMPING BLUEPRINTS VIEW + CAMPING 101 SUMMARY
    blueprintView = CreateFrame("Frame", nil, f)
    blueprintView:SetPoint("TOPLEFT", 0, -44)
    blueprintView:SetPoint("BOTTOMRIGHT", 0, 0)
    blueprintView:Hide()
    blueprintView.filterBtns = {}

    local camp101 = CreateFrame("Frame", nil, blueprintView, BackdropTemplateMixin and "BackdropTemplate")
    camp101:SetPoint("TOPLEFT", 14, -2); camp101:SetSize(842, 46)
    ns.UI:ApplyBackdrop(camp101, { 0.14, 0.11, 0.06, 0.95 }, ns.UI.COLORS.borderSoft, 8)
    local c101Title = camp101:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    c101Title:SetPoint("TOPLEFT", 10, -7); c101Title:SetText("|cffe6c052Camping 101:|r Place a Campfire Kit (Basic 1 / Journeyman 90 / Expert 200), add profession camp items, and /sit 1 min for 1-hr buffs.")
    blueprintView.camp101Status = camp101:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    blueprintView.camp101Status:SetPoint("TOPLEFT", c101Title, "BOTTOMLEFT", 0, -4)
    blueprintView.camp101Status:SetText("Status: " .. (ns.GetCampBenefitStatus and ns:GetCampBenefitStatus() or "--"))

    local bSearch = CreateFrame("EditBox", nil, blueprintView, "InputBoxTemplate")
    bSearch:SetSize(220, 20); bSearch:SetPoint("TOPLEFT", 16, -54); bSearch:SetAutoFocus(false)
    local bPH = bSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); bPH:SetPoint("LEFT", 4, 0); bPH:SetText("Search blueprints, bosses, buffs...")
    bSearch:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        bPH:SetShown(t == "")
        campSearch = t
        RefreshBlueprintsView()
    end)
    bSearch:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    bSearch:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local stationCount = 0
    for _, bp in ipairs(CAMPING_BLUEPRINTS) do
        if bp.station then stationCount = stationCount + 1 end
    end

    local prevCF
    for _, tab in ipairs({
        { k = "ALL",            l = "All (" .. #CAMPING_BLUEPRINTS .. ")" },
        { k = "MINE",           l = "My Profs" },
        { k = "STATIONS",       l = "Stations (" .. stationCount .. ")" },
        { k = "Cooking",        l = "Cook" },
        { k = "Alchemy",        l = "Alch" },
        { k = "Blacksmithing",  l = "BS" },
        { k = "Enchanting",     l = "Ench" },
        { k = "Engineering",    l = "Eng" },
        { k = "Leatherworking", l = "LW" },
        { k = "Tailoring",      l = "Tailor" },
        { k = "Herbalism",      l = "Herb" },
        { k = "Mining",         l = "Mining" },
        { k = "Skinning",       l = "Skin" },
        { k = "First Aid",      l = "First Aid" },
        { k = "Fishing",        l = "Fishing" },
    }) do
        local b = CreateFrame("Button", nil, blueprintView, BackdropTemplateMixin and "BackdropTemplate")
        b:SetHeight(20)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(tab.l)
        b:SetWidth(math.max(b.txt:GetStringWidth() or 0, 26) + 12)
        if not prevCF then b:SetPoint("TOPLEFT", 14, -80) else b:SetPoint("LEFT", prevCF, "RIGHT", 4, 0) end
        b:SetScript("OnClick", function() campFilter = tab.k; RefreshBlueprintsView() end)
        blueprintView.filterBtns[tab.k] = b
        prevCF = b
    end

    local bpScroll = CreateFrame("ScrollFrame", nil, blueprintView, "UIPanelScrollFrameTemplate")
    bpScroll:SetPoint("TOPLEFT", 12, -108); bpScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    blueprintView.scrollChild = CreateFrame("Frame", nil, bpScroll); blueprintView.scrollChild:SetSize(830, 1); bpScroll:SetScrollChild(blueprintView.scrollChild)

    SelectSub("SUPPLIES")
    f:SetScript("OnShow", function() SelectSub(activeCampSub) end)
    return f
end

local bagEv = CreateFrame("Frame")
bagEv:SetScript("OnEvent", function(_, event, unit)
    if not Camping._enabled then return end
    if event == "UNIT_AURA" and unit ~= "player" then return end
    if suppliesView and suppliesView:IsShown() then
        RefreshSuppliesView()
    end
    if blueprintView and blueprintView:IsShown() then
        RefreshBlueprintsView()
    end
end)

function Camping:OnEnable()
    bagEv:RegisterEvent("BAG_UPDATE_DELAYED")
    bagEv:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
    bagEv:RegisterEvent("UPDATE_FACTION")
    bagEv:RegisterEvent("UNIT_AURA")
    ns:RegisterTab("Camping", BuildCampingTab, function()
        if activeCampSub == "SUPPLIES" then RefreshSuppliesView() else RefreshBlueprintsView() end
    end)
end

function Camping:OnDisable()
    bagEv:UnregisterAllEvents()
end