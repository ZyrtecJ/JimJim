local _, ns = ...

local Professions = ns:RegisterModule("Professions", {
    name = "Professions & Farming",
    description = "1-300 crafting & gathering guides, shopping lists, suggestions, and farming g/hr tracker",
})

local activeSubTab = "CRAFTING"
local selectedCraftProf = nil
local selectedGatherProf = nil
local selectedStepIndex = nil
local selectedLockpickIndex = nil
local craftInnerTab = "GUIDE"
local gatherInnerTab = "GUIDE"
local cookingGuideMode = nil -- "STANDARD" | "COMBO" (persisted in JimJimCharDB.cookingGuideMode)

local profFrame, gatheringView, craftingView, lockpickingView, anglerHostView, legacyHostView
local craftStepRows, gatherStepRows, lockpickStepRows, suggRows = {}, {}, {}, {}

local CRAFTING_ORDER = {
    "Alchemy", "Blacksmithing", "Enchanting", "Engineering",
    "Leatherworking", "Tailoring", "Cooking", "First Aid",
}
local GATHERING_ORDER = { "Mining", "Herbalism", "Skinning", "Fishing" }
ns.CRAFTING_ORDER = CRAFTING_ORDER

local function GetAuctionOrVendorPrice(itemID, itemLink)
    local ah = ns:GetMarketPrice(itemID, itemLink)
    if ah and ah > 0 then return ah end
    return ns:SafeGetItemSellPrice(itemID)
end

local function SafeGetItemCount(itemID)
    return ns:SafeGetItemCount(itemID, true)
end

local function SafeGetItemIcon(itemID)
    return ns:SafeGetItemIcon(itemID)
end

local CRAFTING_GUIDES = {
   ["Blacksmithing"] = {
        { min = 1,   max = 25,  name = "Rough Sharpening Stone",   qty = 30, source = "BS Apprentice Trainer", mats = { { id = 2835, name = "Rough Stone", qty = 30 } } },
        { min = 25,  max = 75,  name = "Rough Grinding Stone",     qty = 84, source = "BS Apprentice Trainer", mats = { { id = 2835, name = "Rough Stone", qty = 168 } } },
        { min = 75,  max = 84,  name = "Coarse Grinding Stone",    qty = 60, source = "BS Journeyman Trainer (keep all 60)", mats = { { id = 2836, name = "Coarse Stone", qty = 120 } } },
        { min = 84,  max = 95,  name = "Rough Bronze Leggings",    qty = 11, source = "BS Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 66 } } },
        { min = 95,  max = 100, name = "Patterned Bronze Bracers", qty = 5,  source = "BS Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 25 }, { id = 3478, name = "Coarse Grinding Stone", qty = 10 } } },
        { min = 100, max = 115, name = "Heavy Grinding Stone",     qty = 30, source = "BS Journeyman Trainer (keep for 185)", mats = { { id = 2838, name = "Heavy Stone", qty = 90 } } },
        { min = 115, max = 126, name = "Patterned Bronze Bracers", qty = 11, source = "BS Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 55 }, { id = 3478, name = "Coarse Grinding Stone", qty = 22 } } },
        { min = 126, max = 136, name = "Silvered Bronze Boots",    qty = 10, source = "BS Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 60 }, { id = 2842, name = "Silver Bar", qty = 10 }, { id = 3478, name = "Coarse Grinding Stone", qty = 20 } } },
        { min = 126, max = 140, name = "Bronze Warhammer (Alt: no Silver)", qty = 14, source = "BS Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 112 }, { id = 3466, name = "Strong Flux", qty = 14 }, { id = 2319, name = "Medium Leather", qty = 14 } } },
        { min = 136, max = 140, name = "Silvered Bronze Gauntlets",qty = 4,  source = "BS Journeyman Trainer", mats = { { id = 2841, name = "Bronze Bar", qty = 32 }, { id = 2842, name = "Silver Bar", qty = 4 }, { id = 3478, name = "Coarse Grinding Stone", qty = 8 } } },
        { min = 140, max = 175, name = "Green Iron Bracers",       qty = 40, source = "Expert Trainer (Org / IF) • BS Green Dye Vendor", mats = { { id = 3575, name = "Iron Bar", qty = 240 }, { id = 2605, name = "Green Dye", qty = 40 } } },
        { min = 175, max = 180, name = "Solid Grinding Stone",     qty = 8,  source = "Expert Trainer (Org / IF) (129x if Mithril Spurs)", mats = { { id = 7912, name = "Solid Stone", qty = 32 } } },
        { min = 180, max = 185, name = "Solid Sharpening Stone",   qty = 28, source = "Expert Trainer (Org / IF)", mats = { { id = 7912, name = "Solid Stone", qty = 28 } } },
        { min = 185, max = 195, name = "Golden Scale Bracers",     qty = 15, source = "Expert Trainer (Org / IF) (keep 6 if Alliance Armorsmith)", mats = { { id = 3859, name = "Steel Bar", qty = 75 }, { id = 3486, name = "Heavy Grinding Stone", qty = 30 } } },
        { min = 195, max = 210, name = "Mithril Plate Pants",      qty = 17, source = "Expert Trainer (Org / IF)", mats = { { id = 3860, name = "Mithril Bar", qty = 204 } } },
        { min = 210, max = 225, name = "Mithril Spurs",            qty = 15, source = "Plans: Mithril Spurs (AH)", mats = { { id = 3860, name = "Mithril Bar", qty = 60 }, { id = 7966, name = "Solid Grinding Stone", qty = 45 } } },
        { min = 210, max = 215, name = "Heavy Mithril Axe (Alt: no Plans)", qty = 6, source = "Artisan Trainer (Booty Bay) (keep 2 for Weaponsmith)", mats = { { id = 3860, name = "Mithril Bar", qty = 72 }, { id = 3864, name = "Citrine", qty = 12 }, { id = 7966, name = "Solid Grinding Stone", qty = 6 }, { id = 4234, name = "Heavy Leather", qty = 24 } } },
        { min = 215, max = 225, name = "Mithril Coif (Alt: no Plans)", qty = 10, source = "Artisan Trainer (Booty Bay) (keep 2 for Armorsmith)", mats = { { id = 3860, name = "Mithril Bar", qty = 100 }, { id = 4338, name = "Mageweave Cloth", qty = 60 } } },
        { min = 225, max = 235, name = "Dense Sharpening Stone",   qty = 16, source = "Artisan Trainer (Booty Bay)", mats = { { id = 12365, name = "Dense Stone", qty = 16 } } },
        { min = 235, max = 245, name = "Mithril Spurs",            qty = 28, source = "Plans: Mithril Spurs (AH)", mats = { { id = 3860, name = "Mithril Bar", qty = 112 }, { id = 7966, name = "Solid Grinding Stone", qty = 84 } } },
        { min = 235, max = 240, name = "Big Black Mace (Alt: no Plans)", qty = 9, source = "Artisan Trainer (Booty Bay)", mats = { { id = 3860, name = "Mithril Bar", qty = 144 }, { id = 7971, name = "Black Pearl", qty = 9 }, { id = 1210, name = "Shadowgem", qty = 36 }, { id = 7966, name = "Solid Grinding Stone", qty = 9 }, { id = 4304, name = "Thick Leather", qty = 18 } } },
        { min = 235, max = 240, name = "Heavy Mithril Boots (Alt: no Gems)", qty = 11, source = "Artisan Trainer (Booty Bay) (keep 2 for Armorsmith)", mats = { { id = 3860, name = "Mithril Bar", qty = 154 }, { id = 4304, name = "Thick Leather", qty = 44 } } },
        { min = 240, max = 245, name = "Imperial Plate Belt (No Plans)", qty = 5, source = "Quest: Derotain Mudsipper (Tanaris, Lv 50, +20 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 110 }, { id = 8170, name = "Rugged Leather", qty = 30 }, { id = 7909, name = "Aquamarine", qty = 5 } } },
        { min = 245, max = 255, name = "Dazzling Mithril Rapier (Plans)", qty = 21, source = "World Drop Plans (AH)", mats = { { id = 3860, name = "Mithril Bar", qty = 294 }, { id = 7909, name = "Aquamarine", qty = 21 }, { id = 1705, name = "Lesser Moonstone", qty = 42 }, { id = 1206, name = "Moss Agate", qty = 42 }, { id = 7966, name = "Solid Grinding Stone", qty = 21 }, { id = 4338, name = "Mageweave Cloth", qty = 42 } } },
        { min = 245, max = 255, name = "Runed Mithril Hammer (Plans)", qty = 15, source = "World Drop Plans (AH)", mats = { { id = 3860, name = "Mithril Bar", qty = 270 }, { id = 7075, name = "Core of Earth", qty = 30 }, { id = 7966, name = "Solid Grinding Stone", qty = 15 }, { id = 4304, name = "Thick Leather", qty = 60 } } },
        { min = 245, max = 255, name = "Thorium Bracers (Plans)",  qty = 12, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 144 }, { id = 11184, name = "Blue Power Crystal", qty = 48 } } },
        { min = 245, max = 255, name = "Thorium Belt (Plans)",     qty = 16, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 192 }, { id = 11186, name = "Red Power Crystal", qty = 64 } } },
        { min = 245, max = 270, name = "Imperial Plate Bracers",   qty = 27, source = "Quest: Derotain Mudsipper (+20 Thorium Bar; 17x if Plans at 255)", mats = { { id = 12359, name = "Thorium Bar", qty = 540 }, { id = 7910, name = "Star Ruby", qty = 27 } } },
        { min = 270, max = 290, name = "Radiant Boots (Plans)",    qty = 22, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 308 }, { id = 7077, name = "Heart of Fire", qty = 88 } } },
        { min = 290, max = 300, name = "Radiant Leggings (Plans)", qty = 10, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 200 }, { id = 7077, name = "Heart of Fire", qty = 40 } } },
        { min = 270, max = 275, name = "Imperial Plate Bracers (For Thorium Leggings)", qty = 8, source = "Craft 8-11x to reach 275 for Thorium Leggings", mats = { { id = 12359, name = "Thorium Bar", qty = 160 }, { id = 7910, name = "Star Ruby", qty = 8 } } },
        { min = 275, max = 300, name = "Thorium Leggings (Alt Plan)", qty = 27, source = "World Drop Plans (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 702 }, { id = 11186, name = "Red Power Crystal", qty = 108 } } },
        { min = 270, max = 290, name = "Imperial Plate Boots (No Plans)", qty = 20, source = "Quest: Derotain Mudsipper (Tanaris, +40 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 680 }, { id = 7910, name = "Star Ruby", qty = 20 }, { id = 7909, name = "Aquamarine", qty = 20 } } },
        { min = 290, max = 300, name = "Imperial Plate Leggings (No Plans)", qty = 10, source = "Quest: Derotain Mudsipper (Tanaris, +60 Thorium Bar)", mats = { { id = 12359, name = "Thorium Bar", qty = 440 }, { id = 7910, name = "Star Ruby", qty = 20 } } },
    },
    ["Engineering"] = {
        { min = 1,   max = 35,  name = "Rough Blasting Powder",   qty = 56, skillQty = 38, source = "ENG Apprentice Trainer (keep all 56 for Bombs)", mats = { { id = 2835, name = "Rough Stone", qty = 56 } } },
        { min = 35,  max = 55,  name = "Handful of Copper Bolts", qty = 28, skillQty = 24, source = "ENG Apprentice Trainer (keep all 28 for Bombs)", mats = { { id = 2840, name = "Copper Bar", qty = 28 } } },
        { min = 55,  max = 56,  name = "Arclight Spanner",        qty = 1,  source = "ENG Apprentice Trainer (required tool — keep!)", mats = { { id = 2840, name = "Copper Bar", qty = 6 } } },
        { min = 56,  max = 75,  name = "Rough Copper Bomb",       qty = 28, source = "ENG Apprentice Trainer (train Journeyman at 75)", mats = { { id = 2840, name = "Copper Bar", qty = 28 }, { id = 4359, name = "Handful of Copper Bolts", qty = 28 }, { id = 4357, name = "Rough Blasting Powder", qty = 56 }, { id = 2589, name = "Linen Cloth", qty = 28 } } },
        { min = 75,  max = 90,  name = "Coarse Blasting Powder",  qty = 45, skillQty = 22, source = "ENG Journeyman Trainer (keep for Coarse Dynamite)", mats = { { id = 2836, name = "Coarse Stone", qty = 45 } } },
        { min = 90,  max = 95,  name = "Coarse Dynamite",         qty = 15, source = "ENG Journeyman Trainer", mats = { { id = 4364, name = "Coarse Blasting Powder", qty = 45 }, { id = 2589, name = "Linen Cloth", qty = 15 } } },
        { min = 95,  max = 105, name = "Silver Contact",          qty = 14, source = "ENG Journeyman Trainer (unlocks at 90)", mats = { { id = 2842, name = "Silver Bar", qty = 14 } } },
        { min = 100, max = 105, name = "Flying Tiger Goggles (Alt: no Silver)", qty = 5, source = "ENG Journeyman Trainer (needs Arclight Spanner)", mats = { { id = 2318, name = "Light Leather", qty = 30 }, { id = 818, name = "Tigerseye", qty = 10 } } },
        { min = 105, max = 125, name = "Bronze Tube",             qty = 30, source = "ENG Journeyman Trainer (Weak Flux = Vendor!)", mats = { { id = 2841, name = "Bronze Bar", qty = 60 }, { id = 2880, name = "Weak Flux", qty = 30 } } },
        { min = 125, max = 135, name = "Heavy Blasting Powder",   qty = 33, skillQty = 15, source = "ENG Journeyman Trainer (keep 33 for 150-300!)", mats = { { id = 2838, name = "Heavy Stone", qty = 33 } } },
        { min = 125, max = 135, name = "Standard Scope (Alt: uses Bronze Tubes)", qty = 10, source = "ENG Journeyman Trainer", mats = { { id = 4371, name = "Bronze Tube", qty = 10 }, { id = 1206, name = "Moss Agate", qty = 10 } } },
        { min = 135, max = 145, name = "Whirring Bronze Gizmo",   qty = 15, source = "ENG Journeyman Trainer (keep all 15 for Explosive Sheep)", mats = { { id = 2841, name = "Bronze Bar", qty = 30 }, { id = 2592, name = "Wool Cloth", qty = 15 } } },
        { min = 145, max = 160, name = "Bronze Framework",        qty = 15, source = "ENG Journeyman Trainer (orange 145-160; keep all 15)", mats = { { id = 2841, name = "Bronze Bar", qty = 30 }, { id = 2319, name = "Medium Leather", qty = 15 }, { id = 2592, name = "Wool Cloth", qty = 15 } } },
        { min = 160, max = 175, name = "Explosive Sheep",         qty = 15, source = "ENG Expert Trainer (keep 5 for Goblin Eng)", mats = { { id = 4377, name = "Heavy Blasting Powder", qty = 30 }, { id = 4375, name = "Whirring Bronze Gizmo", qty = 15 }, { id = 4382, name = "Bronze Framework", qty = 15 }, { id = 2592, name = "Wool Cloth", qty = 30 } } },
        { min = 175, max = 193, name = "Solid Blasting Powder",   qty = 61, source = "ENG Expert Trainer (keep all 61)", mats = { { id = 7912, name = "Solid Stone", qty = 122 } } },
        { min = 193, max = 195, name = "Gyromatic Micro-Adjustor",qty = 1,  source = "ENG Expert Trainer (make 1st; keep tool)", mats = { { id = 3859, name = "Steel Bar", qty = 4 } } },
        { min = 193, max = 195, name = "Iron Grenade",            qty = 3,  source = "ENG Expert Trainer (make after Adjustor to 195)", mats = { { id = 3575, name = "Iron Bar", qty = 3 }, { id = 4377, name = "Heavy Blasting Powder", qty = 3 }, { id = 4306, name = "Silk Cloth", qty = 3 } } },
        { min = 195, max = 200, name = "Mithril Tube",            qty = 6,  source = "ENG Expert Trainer (keep 6 for Gnomish Eng)", mats = { { id = 3860, name = "Mithril Bar", qty = 18 } } },
        { min = 200, max = 215, name = "Unstable Trigger",        qty = 21, source = "ENG Artisan Trainer (keep 20 for Bombs)", mats = { { id = 3860, name = "Mithril Bar", qty = 21 }, { id = 4338, name = "Mageweave Cloth", qty = 21 }, { id = 10505, name = "Solid Blasting Powder", qty = 21 } } },
        { min = 215, max = 238, name = "Mithril Casing",          qty = 40, source = "ENG Artisan Trainer (train Artisan at 225; keep 40)", mats = { { id = 3860, name = "Mithril Bar", qty = 120 } } },
        { min = 238, max = 250, name = "Hi-Explosive Bomb",       qty = 20, source = "ENG Artisan Trainer", mats = { { id = 10561, name = "Mithril Casing", qty = 40 }, { id = 10560, name = "Unstable Trigger", qty = 20 }, { id = 10505, name = "Solid Blasting Powder", qty = 40 } } },
        { min = 250, max = 260, name = "Dense Blasting Powder",   qty = 44, source = "ENG Artisan Trainer (keep for Grenades/Shells)", mats = { { id = 12365, name = "Dense Stone", qty = 88 } } },
        { min = 260, max = 280, name = "Thorium Widget",          qty = 20, source = "Vendor: Sovik (Org) / Gearcutter (IF)", mats = { { id = 12359, name = "Thorium Bar", qty = 60 }, { id = 14047, name = "Runecloth", qty = 20 } } },
        { min = 260, max = 280, name = "Thorium Grenade (PvP Alt: +10x Widget)", qty = 10, source = "Vendor: Sovik (Org) / Gearcutter (IF)", mats = { { id = 15994, name = "Thorium Widget", qty = 10 }, { id = 12359, name = "Thorium Bar", qty = 30 }, { id = 15992, name = "Dense Blasting Powder", qty = 30 }, { id = 14047, name = "Runecloth", qty = 30 } } },
        { min = 280, max = 286, name = "Thorium Widget",          qty = 8,  source = "Vendor: Sovik (Org) / Gearcutter (IF)", mats = { { id = 12359, name = "Thorium Bar", qty = 24 }, { id = 14047, name = "Runecloth", qty = 8 } } },
        { min = 286, max = 300, name = "Thorium Tube",            qty = 15, source = "Vendor BoP: Xizzer (WS) / Kor'gar (Riverglades)", mats = { { id = 12359, name = "Thorium Bar", qty = 90 } } },
        { min = 286, max = 300, name = "Thorium Shells (World Drop Alt)", qty = 14, source = "World Drop Schematic (AH)", mats = { { id = 12359, name = "Thorium Bar", qty = 28 }, { id = 15992, name = "Dense Blasting Powder", qty = 14 } } },
    },
    ["Tailoring"] = {
        { min = 1,   max = 30,  name = "Bolt of Linen Cloth",              qty = 30, source = "TAILOR Apprentice Trainer (keep all 30)", mats = { { id = 2589, name = "Linen Cloth", qty = 60 } } },
        { min = 30,  max = 55,  name = "Linen Belt",                       qty = 28, source = "TAILOR Apprentice Trainer", mats = { { id = 2996, name = "Bolt of Linen Cloth", qty = 28 }, { id = 2320, name = "Coarse Thread", qty = 28 } } },
        { min = 55,  max = 80,  name = "Bolt of Woolen Cloth",             qty = 37, source = "TAILOR Journeyman Trainer (learn Journeyman first!)", mats = { { id = 2592, name = "Wool Cloth", qty = 111 } } },
        { min = 80,  max = 95,  name = "Woolen Cape",                      qty = 22, source = "TAILOR Journeyman Trainer", mats = { { id = 2997, name = "Bolt of Woolen Cloth", qty = 22 }, { id = 2321, name = "Fine Thread", qty = 22 } } },
        { min = 95,  max = 100, name = "Double-stitched Woolen Shoulders", qty = 5,  source = "TAILOR Journeyman Trainer", mats = { { id = 2997, name = "Bolt of Woolen Cloth", qty = 15 }, { id = 2321, name = "Fine Thread", qty = 10 } } },
        { min = 100, max = 120, name = "Bolt of Silk Cloth",               qty = 55, source = "TAILOR Journeyman Trainer (need 203 bolts by 185)", mats = { { id = 4306, name = "Silk Cloth", qty = 220 } } },
        { min = 120, max = 125, name = "Azure Silk Hood",                  qty = 5,  source = "TAILOR Journeyman Trainer", mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 10 }, { id = 6260, name = "Blue Dye", qty = 10 }, { id = 2321, name = "Fine Thread", qty = 5 } } },
        { min = 125, max = 140, name = "Small Silk Pack",                  qty = 15, source = "TAILOR Journeyman Trainer", mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 45 }, { id = 4234, name = "Heavy Leather", qty = 30 }, { id = 2321, name = "Fine Thread", qty = 45 } } },
        { min = 140, max = 150, name = "Bolt of Mageweave",                qty = 23, source = "TAILOR Expert Trainer (need 144 bolts by 225)", mats = { { id = 4338, name = "Mageweave Cloth", qty = 115 } } },
        { min = 150, max = 171, name = "Crimson Silk Vest",                qty = 21, source = "TAILOR Expert Trainer (learn Expert at 150!)", mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 84 }, { id = 2604, name = "Red Dye", qty = 42 }, { id = 2321, name = "Fine Thread", qty = 42 } } },
        { min = 171, max = 185, name = "Crimson Silk Pantaloons",          qty = 16, source = "TAILOR Expert Trainer", mats = { { id = 4305, name = "Bolt of Silk Cloth", qty = 64 }, { id = 2604, name = "Red Dye", qty = 32 }, { id = 4291, name = "Silken Thread", qty = 32 } } },
        { min = 185, max = 200, name = "Black Mageweave Leggings",         qty = 22, source = "TAILOR Expert Trainer", mats = { { id = 4339, name = "Bolt of Mageweave", qty = 44 }, { id = 4291, name = "Silken Thread", qty = 66 } } },
        { min = 200, max = 205, name = "Black Mageweave Shoulders",        qty = 5,  source = "TAILOR Artisan Trainer", mats = { { id = 4339, name = "Bolt of Mageweave", qty = 15 }, { id = 8343, name = "Heavy Silken Thread", qty = 10 } } },
        { min = 205, max = 215, name = "Bolt of Runecloth",                qty = 23, source = "TAILOR Artisan Trainer (need 311 bolts by 280)", mats = { { id = 14047, name = "Runecloth", qty = 115 } } },
        { min = 215, max = 225, name = "Red Mageweave Bag",                qty = 17, source = "TAILOR Artisan Trainer", mats = { { id = 4339, name = "Bolt of Mageweave", qty = 85 }, { id = 2604, name = "Red Dye", qty = 34 }, { id = 8343, name = "Heavy Silken Thread", qty = 34 } } },
        { min = 215, max = 225, name = "Runecloth Belt (Alt: no Bags)",    qty = 10, source = "TAILOR Artisan Trainer", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 30 }, { id = 14341, name = "Rune Thread", qty = 10 } } },
        { min = 225, max = 240, name = "Runecloth Belt",                   qty = 24, source = "TAILOR Artisan Trainer (learn Artisan at 225!)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 72 }, { id = 14341, name = "Rune Thread", qty = 24 } } },
        { min = 240, max = 250, name = "Runecloth Gloves",                 qty = 11, source = "Vendor BoP: Qia (Everlook bank, Winterspring)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 44 }, { id = 8170, name = "Rugged Leather", qty = 44 }, { id = 14341, name = "Rune Thread", qty = 11 } } },
        { min = 240, max = 250, name = "Brightcloth Cloak (Alt: Plan)",    qty = 11, source = "Pattern: Brightcloth Cloak (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 44 }, { id = 3577, name = "Gold Bar", qty = 22 }, { id = 14341, name = "Rune Thread", qty = 11 } } },
        { min = 250, max = 280, name = "Runecloth Cuffs",                  qty = 39, source = "TAILOR Runecloth Cuffs Source", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 195 }, { id = 14227, name = "Ironweb Spider Silk", qty = 39 }, { id = 14341, name = "Rune Thread", qty = 39 } } },
        { min = 250, max = 260, name = "Runecloth Gloves (Alt: no Cuffs)", qty = 19, source = "Vendor BoP: Qia (Winterspring)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 76 }, { id = 8170, name = "Rugged Leather", qty = 76 }, { id = 14341, name = "Rune Thread", qty = 19 } } },
        { min = 260, max = 280, name = "Runecloth Shoulders (Alt: no Cuffs)", qty = 21, source = "World Drop Pattern (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 147 }, { id = 14227, name = "Ironweb Spider Silk", qty = 42 }, { id = 8170, name = "Rugged Leather", qty = 84 }, { id = 14341, name = "Rune Thread", qty = 21 } } },
        { min = 280, max = 300, name = "Runecloth Shoulders",              qty = 58, source = "World Drop Pattern (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 406 }, { id = 14227, name = "Ironweb Spider Silk", qty = 116 }, { id = 8170, name = "Rugged Leather", qty = 232 }, { id = 14341, name = "Rune Thread", qty = 58 } } },
        { min = 280, max = 300, name = "Wizardweave Turban (Alt: Rare)",   qty = 58, source = "Rare World Drop Pattern (AH)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 348 }, { id = 11176, name = "Dream Dust", qty = 232 }, { id = 7910, name = "Star Ruby", qty = 58 }, { id = 14341, name = "Rune Thread", qty = 58 } } },
        { min = 285, max = 290, name = "Swarmtender's / Venomspew Gloves (Loom Alt)", qty = 5, source = "Vendor: Mishta (Silithus - CC Friendly, needs Loom)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 20 }, { id = 14343, name = "Small Brilliant Shard", qty = 5 }, { id = 7080, name = "Essence of Water", qty = 15 }, { id = 14341, name = "Rune Thread", qty = 30 } } },
        { min = 290, max = 295, name = "Swarmtender's / Venomspew Cord (Loom Alt)",   qty = 5, source = "Vendor: Mishta (Silithus - CC Honored, needs Loom)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 30 }, { id = 14343, name = "Small Brilliant Shard", qty = 5 }, { id = 7080, name = "Essence of Water", qty = 15 }, { id = 14341, name = "Rune Thread", qty = 30 } } },
        { min = 295, max = 300, name = "Swarmtender's / Venomspew Footpads (Loom Alt)",qty = 18,source = "Vendor: Mishta (Silithus - CC Honored, needs Loom)", mats = { { id = 14048, name = "Bolt of Runecloth", qty = 90 }, { id = 14343, name = "Small Brilliant Shard", qty = 18 }, { id = 7080, name = "Essence of Water", qty = 54 }, { id = 14341, name = "Rune Thread", qty = 108 } } },
    },
    ["Leatherworking"] = {
        { min = 1,   max = 30,  name = "Light Leather",                  qty = 35, source = "LW Apprentice Trainer", mats = { { id = 2934, name = "Ruined Leather Scraps", qty = 105 } } },
        { min = 30,  max = 40,  name = "Cured Light Hide",               qty = 10, source = "LW Apprentice Trainer (keep all 10)", mats = { { id = 783, name = "Light Hide", qty = 10 }, { id = 4289, name = "Salt", qty = 10 } } },
        { min = 30,  max = 40,  name = "Light Armor Kit (Alt: no Hides)",qty = 14, source = "LW Apprentice Trainer", mats = { { id = 2318, name = "Light Leather", qty = 14 } } },
        { min = 40,  max = 70,  name = "Embossed Leather Gloves",        qty = 30, source = "LW Apprentice Trainer", mats = { { id = 2318, name = "Light Leather", qty = 90 }, { id = 2320, name = "Coarse Thread", qty = 60 } } },
        { min = 70,  max = 80,  name = "Embossed Leather Pants",         qty = 10, source = "LW Journeyman Trainer (learn Journeyman first!)", mats = { { id = 4231, name = "Cured Light Hide", qty = 10 }, { id = 2318, name = "Light Leather", qty = 60 }, { id = 2320, name = "Coarse Thread", qty = 20 } } },
        { min = 70,  max = 80,  name = "Embossed Leather Gloves (Alt: no Hides)", qty = 14, source = "LW Journeyman Trainer", mats = { { id = 2318, name = "Light Leather", qty = 42 }, { id = 2320, name = "Coarse Thread", qty = 28 } } },
        { min = 80,  max = 95,  name = "Cured Medium Hide",              qty = 20, source = "LW Journeyman Trainer (keep all 20)", mats = { { id = 4232, name = "Medium Hide", qty = 20 }, { id = 4289, name = "Salt", qty = 20 } } },
        { min = 80,  max = 95,  name = "Fine Leather Belt (Alt: no Hides)", qty = 19, source = "LW Journeyman Trainer", mats = { { id = 2318, name = "Light Leather", qty = 114 }, { id = 2320, name = "Coarse Thread", qty = 38 } } },
        { min = 95,  max = 105, name = "Fine Leather Belt",              qty = 22, source = "LW Journeyman Trainer (keep 20 for Dark Belts)", mats = { { id = 2318, name = "Light Leather", qty = 132 }, { id = 2320, name = "Coarse Thread", qty = 44 } } },
        { min = 105, max = 125, name = "Dark Leather Belt",              qty = 20, source = "LW Journeyman Trainer", mats = { { id = 4246, name = "Fine Leather Belt", qty = 20 }, { id = 4233, name = "Cured Medium Hide", qty = 20 }, { id = 2321, name = "Fine Thread", qty = 40 }, { id = 4340, name = "Gray Dye", qty = 20 } } },
        { min = 105, max = 120, name = "Dark Leather Pants (Alt: no Hides)", qty = 16, source = "LW Journeyman Trainer", mats = { { id = 2319, name = "Medium Leather", qty = 192 }, { id = 4340, name = "Gray Dye", qty = 16 }, { id = 2321, name = "Fine Thread", qty = 16 } } },
        { min = 120, max = 125, name = "Hillman's Leather Gloves (Alt: no Hides)", qty = 5, source = "LW Journeyman Trainer", mats = { { id = 2319, name = "Medium Leather", qty = 70 }, { id = 2321, name = "Fine Thread", qty = 20 } } },
        { min = 125, max = 130, name = "Heavy Leather",                  qty = 8,  source = "LW Journeyman Trainer (keep for 150)", mats = { { id = 2319, name = "Medium Leather", qty = 40 } } },
        { min = 130, max = 143, name = "Cured Heavy Hide",               qty = 25, source = "LW Journeyman Trainer (keep all 25)", mats = { { id = 4235, name = "Heavy Hide", qty = 25 }, { id = 4289, name = "Salt", qty = 75 } } },
        { min = 130, max = 150, name = "Hillman's Leather Gloves (Alt: no Hides)", qty = 21, source = "LW Journeyman Trainer", mats = { { id = 2319, name = "Medium Leather", qty = 294 }, { id = 2321, name = "Fine Thread", qty = 84 } } },
        { min = 143, max = 150, name = "Hillman's Leather Gloves",       qty = 8,  source = "LW Journeyman Trainer (or Mystic/Forceful Kits: Mahu / Saenorion)", mats = { { id = 2319, name = "Medium Leather", qty = 112 }, { id = 2321, name = "Fine Thread", qty = 32 } } },
        { min = 150, max = 165, name = "Barbaric Shoulders",             qty = 15, source = "LW Expert Trainer (learn Expert at 150!)", mats = { { id = 4234, name = "Heavy Leather", qty = 120 }, { id = 4236, name = "Cured Heavy Hide", qty = 15 }, { id = 2321, name = "Fine Thread", qty = 30 } } },
        { min = 150, max = 165, name = "Barbaric Leggings (Alt: no Hides)", qty = 15, source = "Vendor BoP: Jandia / Lardan", mats = { { id = 4234, name = "Heavy Leather", qty = 150 }, { id = 1206, name = "Moss Agate", qty = 15 }, { id = 2321, name = "Fine Thread", qty = 30 } } },
        { min = 165, max = 175, name = "Guardian Gloves",                qty = 10, source = "LW Expert Trainer (or Barbaric Harness if no Hides)", mats = { { id = 4234, name = "Heavy Leather", qty = 40 }, { id = 4236, name = "Cured Heavy Hide", qty = 10 }, { id = 4291, name = "Silken Thread", qty = 10 } } },
        { min = 175, max = 185, name = "Barbaric Harness",               qty = 10, source = "LW Expert Trainer", mats = { { id = 4234, name = "Heavy Leather", qty = 140 }, { id = 2321, name = "Fine Thread", qty = 20 }, { id = 7071, name = "Iron Buckle", qty = 10 } } },
        { min = 175, max = 185, name = "Thick Armor Kit (Alt: no Buckles)", qty = 10, source = "LW Expert Trainer", mats = { { id = 4304, name = "Thick Leather", qty = 50 }, { id = 4291, name = "Silken Thread", qty = 10 } } },
        { min = 185, max = 205, name = "Nightscape Headband",            qty = 22, source = "LW Expert Trainer", mats = { { id = 4304, name = "Thick Leather", qty = 110 }, { id = 4291, name = "Silken Thread", qty = 44 } } },
        { min = 205, max = 235, name = "Nightscape Pants",               qty = 36, source = "LW Artisan Trainer (learn Artisan at 225!)", mats = { { id = 4304, name = "Thick Leather", qty = 504 }, { id = 4291, name = "Silken Thread", qty = 144 } } },
        { min = 235, max = 265, name = "Wicked Leather Gauntlets",       qty = 36, source = "Vendor BoP: Werg (Tirisfal) / Leonard (WPL)", mats = { { id = 8170, name = "Rugged Leather", qty = 288 }, { id = 2325, name = "Black Dye", qty = 36 }, { id = 14341, name = "Rune Thread", qty = 36 } } },
        { min = 235, max = 265, name = "Blue Suede Shoes (Alt Plan)",    qty = 36, source = "World Drop Pattern (AH)", mats = { { id = 8170, name = "Rugged Leather", qty = 288 }, { id = 6260, name = "Blue Dye", qty = 36 }, { id = 14341, name = "Rune Thread", qty = 36 } } },
        { min = 240, max = 265, name = "Tooled Leather Boots (Alt Plan)",qty = 27, source = "World Drop Pattern (AH - craft 5x Gauntlets 235-240 first)", mats = { { id = 8170, name = "Rugged Leather", qty = 216 }, { id = 6261, name = "Orange Dye", qty = 27 }, { id = 14341, name = "Rune Thread", qty = 27 } } },
        { min = 255, max = 265, name = "Wicked Leather Headband (Alt Plan)", qty = 10, source = "World Drop Pattern (AH - craft 20x Gauntlets 235-255 first)", mats = { { id = 8170, name = "Rugged Leather", qty = 120 }, { id = 2325, name = "Black Dye", qty = 10 }, { id = 14341, name = "Rune Thread", qty = 10 } } },
        { min = 265, max = 300, name = "Runic Leather Headband",         qty = 49, source = "Vendor BoP: Jase Farlane (Light's Hope, EPL)", mats = { { id = 8170, name = "Rugged Leather", qty = 686 }, { id = 14047, name = "Runecloth", qty = 490 }, { id = 14341, name = "Rune Thread", qty = 49 } } },
        { min = 265, max = 290, name = "Blue Suede Shoulders (Alt Plan)",qty = 31, source = "World Drop Pattern (AH - then 27x Runic Headband 290-300)", mats = { { id = 8170, name = "Rugged Leather", qty = 310 }, { id = 6260, name = "Blue Dye", qty = 62 }, { id = 14341, name = "Rune Thread", qty = 31 } } },
        { min = 270, max = 300, name = "Tooled Leather Bracers (Alt Plan)", qty = 36, source = "World Drop Pattern (AH - craft 5x Runic Headband 265-270 first)", mats = { { id = 8170, name = "Rugged Leather", qty = 360 }, { id = 6261, name = "Orange Dye", qty = 36 }, { id = 14341, name = "Rune Thread", qty = 36 } } },
        { min = 275, max = 300, name = "Blue Suede Bracers (Alt Plan)",  qty = 27, source = "World Drop Pattern (AH - craft 10x Runic Headband 265-275 first)", mats = { { id = 8170, name = "Rugged Leather", qty = 270 }, { id = 6260, name = "Blue Dye", qty = 27 }, { id = 14341, name = "Rune Thread", qty = 27 } } },
        { min = 280, max = 300, name = "Blue Suede Hat (Sewing Machine Alt)", qty = 20, source = "Pattern (AH, needs Sewing Machine - 15x Runic Headband 265-280 first)", mats = { { id = 8170, name = "Rugged Leather", qty = 320 }, { id = 6260, name = "Blue Dye", qty = 80 }, { id = 14341, name = "Rune Thread", qty = 20 } } },
        { min = 295, max = 300, name = "Wicked Leather Belt (Alt Plan)", qty = 7,  source = "World Drop Pattern (AH - craft 36x Runic Headband 265-295 first)", mats = { { id = 8170, name = "Rugged Leather", qty = 98 }, { id = 2325, name = "Black Dye", qty = 14 }, { id = 14341, name = "Rune Thread", qty = 14 } } },
    },
    ["Alchemy"] = {
        { min = 1,   max = 11,  name = "Elixir of Minor Force",        qty = 10, source = "ALCH Apprentice Trainer", mats = { { id = 765, name = "Silverleaf", qty = 10 }, { id = 3371, name = "Empty Vial", qty = 10 } } },
        { min = 11,  max = 56,  name = "Elixir of Minor Defense",      qty = 45, source = "ALCH Apprentice Trainer", mats = { { id = 765, name = "Silverleaf", qty = 45 }, { id = 2447, name = "Peacebloom", qty = 45 }, { id = 3371, name = "Empty Vial", qty = 45 } } },
        { min = 56,  max = 70,  name = "Minor Mana Potion",            qty = 15, source = "ALCH Apprentice Trainer", mats = { { id = 785, name = "Mageroyal", qty = 15 }, { id = 2447, name = "Peacebloom", qty = 15 }, { id = 3371, name = "Empty Vial", qty = 15 } } },
        { min = 70,  max = 90,  name = "Elixir of Minor Fortitude",    qty = 23, source = "ALCH Journeyman Trainer (learn Journeyman first!)", mats = { { id = 2449, name = "Earthroot", qty = 46 }, { id = 2447, name = "Peacebloom", qty = 23 }, { id = 3371, name = "Empty Vial", qty = 23 } } },
        { min = 70,  max = 90,  name = "Rage Potion (Alt: Limited Supply)", qty = 20, source = "Vendor: Hagrus / Ranik / Xandar", mats = { { id = 5635, name = "Sharp Claw", qty = 20 }, { id = 2450, name = "Briarthorn", qty = 20 }, { id = 3371, name = "Empty Vial", qty = 20 } } },
        { min = 90,  max = 120, name = "Elixir of Wisdom",             qty = 30, source = "ALCH Journeyman Trainer", mats = { { id = 785, name = "Mageroyal", qty = 30 }, { id = 2450, name = "Briarthorn", qty = 60 }, { id = 3371, name = "Empty Vial", qty = 30 } } },
        { min = 120, max = 130, name = "Lesser Mana Potion",           qty = 10, source = "ALCH Journeyman Trainer", mats = { { id = 785, name = "Mageroyal", qty = 10 }, { id = 3820, name = "Stranglekelp", qty = 10 }, { id = 3371, name = "Empty Vial", qty = 10 } } },
        { min = 130, max = 150, name = "Fire Oil",                     qty = 20, source = "ALCH Journeyman Trainer (keep 32 oils)", mats = { { id = 6359, name = "Firefin Snapper", qty = 40 }, { id = 3371, name = "Empty Vial", qty = 20 } } },
        { min = 150, max = 166, name = "Elixir of Fire Power",         qty = 16, source = "ALCH Expert Trainer (learn Expert at 150!)", mats = { { id = 6371, name = "Fire Oil", qty = 32 }, { id = 3356, name = "Kingsblood", qty = 16 }, { id = 3372, name = "Leaded Vial", qty = 16 } } },
        { min = 166, max = 195, name = "Mana Potion",                  qty = 35, source = "ALCH Expert Trainer", mats = { { id = 3820, name = "Stranglekelp", qty = 35 }, { id = 3356, name = "Kingsblood", qty = 35 }, { id = 3372, name = "Leaded Vial", qty = 35 } } },
        { min = 195, max = 225, name = "Nature Protection Potion",     qty = 36, source = "Vendor BoP: Tanaris / Booty Bay / Feralas", mats = { { id = 3357, name = "Liferoot", qty = 36 }, { id = 3820, name = "Stranglekelp", qty = 36 }, { id = 3372, name = "Leaded Vial", qty = 36 } } },
        { min = 225, max = 235, name = "Nature Protection Potion",     qty = 31, source = "ALCH Artisan Trainer (learn Artisan at 225!)", mats = { { id = 3357, name = "Liferoot", qty = 31 }, { id = 3820, name = "Stranglekelp", qty = 31 }, { id = 3372, name = "Leaded Vial", qty = 31 } } },
        { min = 225, max = 240, name = "Philosopher's Stone (For Transmutes)", qty = 1, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris)", mats = { { id = 3575, name = "Iron Bar", qty = 4 }, { id = 9262, name = "Black Vitriol", qty = 1 }, { id = 8831, name = "Purple Lotus", qty = 4 }, { id = 4625, name = "Firebloom", qty = 4 } } },
        { min = 235, max = 250, name = "Elixir of Greater Intellect",  qty = 15, source = "ALCH Artisan Trainer", mats = { { id = 8839, name = "Blindweed", qty = 15 }, { id = 3358, name = "Khadgar's Whisker", qty = 15 }, { id = 8925, name = "Crystal Vial", qty = 15 } } },
        { min = 250, max = 260, name = "Stonescale Oil",               qty = 47, source = "ALCH Artisan Trainer (keep all 94 oils)", mats = { { id = 13422, name = "Stonescale Eel", qty = 47 }, { id = 3372, name = "Leaded Vial", qty = 47 } } },
        { min = 250, max = 265, name = "Elixir of Greater Intellect (Alt: no Eel)", qty = 21, source = "ALCH Artisan Trainer", mats = { { id = 8839, name = "Blindweed", qty = 21 }, { id = 3358, name = "Khadgar's Whisker", qty = 21 }, { id = 8925, name = "Crystal Vial", qty = 21 } } },
        { min = 260, max = 265, name = "Elixir of Greater Intellect",  qty = 12, source = "ALCH Artisan Trainer", mats = { { id = 8839, name = "Blindweed", qty = 12 }, { id = 3358, name = "Khadgar's Whisker", qty = 12 }, { id = 8925, name = "Crystal Vial", qty = 12 } } },
        { min = 265, max = 300, name = "Elixir of Superior Defense",   qty = 44, source = "Recipe: Elixir of Superior Defense: Kor'geld (Org) / Soolie Berryfizz (IF)", mats = { { id = 13423, name = "Stonescale Oil", qty = 88 }, { id = 8838, name = "Sungrass", qty = 44 }, { id = 8925, name = "Crystal Vial", qty = 44 } } },
        { min = 265, max = 300, name = "Superior Mana Potion (Alt: no Oil)", qty = 55, source = "Vendor: Algernon (UC) / Ulthir (Darnassus)", mats = { { id = 8838, name = "Sungrass", qty = 110 }, { id = 8839, name = "Blindweed", qty = 110 }, { id = 8925, name = "Crystal Vial", qty = 55 } } },
        { min = 275, max = 300, name = "Recipe: Transmute Arcanite (47hr CD)", qty = 1, source = "Vendor: Alchemist Pestlezugg (Gadgetzan, Tanaris - 5g)", mats = { { id = 12359, name = "Thorium Bar", qty = 1 }, { id = 12363, name = "Arcane Crystal", qty = 1 } } },
    },
    ["First Aid"] = {
        { min = 1,   max = 40,  name = "Linen Bandage",                  qty = 50, source = "FA Trainer", mats = { { id = 2589, name = "Linen Cloth", qty = 50 } } },
        { min = 40,  max = 75,  name = "Heavy Linen Bandage",            qty = 49, source = "FA Trainer", mats = { { id = 2589, name = "Linen Cloth", qty = 98 } } },
        { min = 1,   max = 75,  name = "Minor Healing Potion (Alt: Herbs)", qty = 86, source = "FA Trainer", mats = { { id = 2447, name = "Peacebloom", qty = 86 }, { id = 2678, name = "Mild Spices", qty = 86 }, { id = 3371, name = "Empty Vial", qty = 86 } } },
        { min = 75,  max = 80,  name = "Heavy Linen Bandage",            qty = 16, source = "FA Trainer (learn Journeyman at 75!)", mats = { { id = 2589, name = "Linen Cloth", qty = 32 } } },
        { min = 80,  max = 90,  name = "Wool Bandage",                   qty = 12, source = "FA Trainer", mats = { { id = 2592, name = "Wool Cloth", qty = 12 } } },
        { min = 90,  max = 115, name = "Wool Bandage",                   qty = 43, source = "FA Trainer", mats = { { id = 2592, name = "Wool Cloth", qty = 43 } } },
        { min = 90,  max = 125, name = "Simple Poultice (Alt: Cheaper)", qty = 54, source = "FA Trainer • FA Dalaran Noir Vendor", mats = { { id = 3174, name = "Spider Ichor", qty = 54 }, { id = 2678, name = "Mild Spices", qty = 54 }, { id = 2723, name = "Bottle of Dalaran Noir", qty = 54 } } },
        { min = 115, max = 150, name = "Heavy Wool Bandage",             qty = 54, source = "FA Trainer (learn Silk Bandage before leaving!)", mats = { { id = 2592, name = "Wool Cloth", qty = 108 } } },
        { min = 125, max = 150, name = "Healing Potion (Alt: Cheaper)",  qty = 31, source = "FA Trainer (learn Silk Bandage before leaving!)", mats = { { id = 2453, name = "Bruiseweed", qty = 31 }, { id = 2692, name = "Hot Spices", qty = 31 }, { id = 3372, name = "Leaded Vial", qty = 31 } } },
        { min = 125, max = 150, reqMaxSkill = 225, name = "Expert First Aid - Under Wraps (Unlock 225)", qty = 1, source = "Vendor: Arathi / Dustwallow (buy all 3 books!)", mats = { { id = 16084, name = "Expert First Aid - Under Wraps", qty = 1 }, { id = 16112, name = "Manual: Heavy Silk Bandage", qty = 1 }, { id = 16113, name = "Manual: Mageweave Bandage", qty = 1 } } },
        { min = 150, max = 180, name = "Silk Bandage",                   qty = 47, source = "FA Trainer + Book: Arathi / Dustwallow", mats = { { id = 4306, name = "Silk Cloth", qty = 47 } } },
        { min = 180, max = 210, name = "Heavy Silk Bandage",             qty = 47, source = "Manual: Heavy Silk Bandage (Arathi / Dustwallow)", mats = { { id = 4306, name = "Silk Cloth", qty = 94 } } },
        { min = 210, max = 225, name = "Mageweave Bandage",              qty = 19, source = "Manual: Mageweave Bandage (Arathi / Dustwallow)", mats = { { id = 4338, name = "Mageweave Cloth", qty = 19 } } },
        { min = 225, max = 225, reqMaxSkill = 300, name = "Artisan Quest: Triage (Unlock 300)", qty = 1, source = "Quest (Lv 35): Theramore / Hammerfall (uses quest bandages)", mats = {} },
        { min = 225, max = 240, name = "Mageweave Bandage",              qty = 29, source = "Manual: Mageweave Bandage (do Triage at 225 first!)", mats = { { id = 4338, name = "Mageweave Cloth", qty = 29 } } },
        { min = 240, max = 260, name = "Heavy Mageweave Bandage",        qty = 30, source = "Doctor: Theramore / Hammerfall (talk at 240)", mats = { { id = 4338, name = "Mageweave Cloth", qty = 60 } } },
        { min = 260, max = 290, name = "Runecloth Bandage",              qty = 47, source = "Doctor: Theramore / Hammerfall (talk at 260)", mats = { { id = 14047, name = "Runecloth", qty = 47 } } },
        { min = 275, max = 300, name = "Major Healing Potion (Alt)",     qty = 30, source = "FA Major Healing Manual", mats = { { id = 13464, name = "Golden Sansam", qty = 30 }, { id = 3713, name = "Soothing Spices", qty = 90 }, { id = 8925, name = "Crystal Vial", qty = 30 } } },
        { min = 290, max = 300, name = "Heavy Runecloth Bandage",        qty = 12, source = "Doctor: Theramore / Hammerfall (talk at 290)", mats = { { id = 14047, name = "Runecloth", qty = 24 } } },
    },
	["Enchanting"] = {
        { min = 1,   max = 2,   name = "Runed Copper Rod",                        qty = 1,  source = "ENCH Apprentice Trainer (keep rod)", mats = { { id = 6217, name = "Copper Rod", qty = 1 }, { id = 247786, name = "Mote of Magic", qty = 1 } } },
        { min = 2,   max = 21,  name = "Enchant Bracer - Inferior Stamina",       qty = 19, source = "ENCH Apprentice Trainer (or Disenchant to 20)", mats = { { id = 247786, name = "Mote of Magic", qty = 19 } } },
        { min = 21,  max = 70,  name = "Enchant Chest - Inferior Stamina",        qty = 49, source = "ENCH Apprentice Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 49 } } },
        { min = 21,  max = 70,  name = "Enchant Bracer - Minor Deflect (Alt)",    qty = 49, source = "ENCH Apprentice Trainer", mats = { { id = 10938, name = "Lesser Magic Essence", qty = 49 } } },
        { min = 70,  max = 85,  name = "Enchant Chest - Inferior Stamina",        qty = 21, source = "ENCH Journeyman Trainer (learn Journeyman first!)", mats = { { id = 10940, name = "Strange Dust", qty = 21 } } },
        { min = 85,  max = 100, name = "Enchant Bracer - Minor Stamina",          qty = 15, source = "ENCH Journeyman Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 30 } } },
        { min = 100, max = 109, name = "Enchant Cloak - Minor Protection",        qty = 9,  source = "ENCH Journeyman Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 18 } } },
        { min = 70,  max = 109, name = "Enchant Chest - Minor Absorption (Alt)",  qty = 49, source = "ENCH Journeyman Trainer (Essence Path)", mats = { { id = 10938, name = "Lesser Magic Essence", qty = 49 } } },
        { min = 109, max = 110, name = "Runed Silver Rod",                        qty = 1,  source = "ENCH Journeyman Trainer (keep rod)", mats = { { id = 6338, name = "Silver Rod", qty = 1 }, { id = 10940, name = "Strange Dust", qty = 3 }, { id = 10938, name = "Lesser Magic Essence", qty = 4 }, { id = 1210, name = "Shadowgem", qty = 1 } } },
        { min = 110, max = 130, name = "Enchant Cloak - Minor Protection",        qty = 29, source = "ENCH Journeyman Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 58 } } },
        { min = 130, max = 150, name = "Enchant Boots - Minor Stamina",           qty = 20, source = "ENCH Journeyman Trainer", mats = { { id = 10940, name = "Strange Dust", qty = 80 } } },
        { min = 130, max = 150, name = "Enchant Bracer - Lesser Stamina (Alt)",   qty = 20, source = "ENCH Journeyman Trainer (if Soul Dust is cheaper)", mats = { { id = 11083, name = "Soul Dust", qty = 20 } } },
        { min = 110, max = 125, name = "Greater Magic Wand (Alt: Essence Path)",  qty = 23, source = "ENCH Journeyman Trainer", mats = { { id = 4470, name = "Simple Wood", qty = 23 }, { id = 10938, name = "Lesser Magic Essence", qty = 46 } } },
        { min = 125, max = 150, name = "Enchant 2H Weapon - Lesser Intellect (Alt)", qty = 37, source = "ENCH 2H Lesser Int Vendor (buy Oil formulas too!)", mats = { { id = 10938, name = "Lesser Magic Essence", qty = 148 } } },
        { min = 150, max = 151, name = "Runed Golden Rod",                        qty = 1,  source = "ENCH Expert Trainer (learn Expert at 150!)", mats = { { id = 11128, name = "Golden Rod", qty = 1 }, { id = 5500, name = "Iridescent Pearl", qty = 1 }, { id = 11082, name = "Greater Astral Essence", qty = 1 }, { id = 11083, name = "Soul Dust", qty = 1 } } },
        { min = 151, max = 165, name = "Minor Mana Oil",                          qty = 16, source = "ENCH Capital Oil Vendor", mats = { { id = 11083, name = "Soul Dust", qty = 16 }, { id = 17034, name = "Maple Seed", qty = 32 }, { id = 3372, name = "Leaded Vial", qty = 16 } } },
        { min = 165, max = 200, name = "Enchant Boots - Lesser Agility",          qty = 44, source = "ENCH Expert Trainer", mats = { { id = 11083, name = "Soul Dust", qty = 44 } } },
        { min = 185, max = 200, name = "Enchant Bracer - Strength (Alt)",         qty = 15, source = "ENCH Expert Trainer (if Vision Dust is cheaper)", mats = { { id = 11137, name = "Vision Dust", qty = 15 } } },
        { min = 200, max = 201, name = "Runed Truesilver Rod",                    qty = 1,  source = "ENCH Expert Trainer (keep rod)", mats = { { id = 11144, name = "Truesilver Rod", qty = 1 }, { id = 7971, name = "Black Pearl", qty = 1 }, { id = 11135, name = "Greater Mystic Essence", qty = 1 }, { id = 11137, name = "Vision Dust", qty = 1 } } },
        { min = 201, max = 220, name = "Lesser Wizard Oil",                       qty = 25, source = "ENCH Capital Oil Vendor", mats = { { id = 11137, name = "Vision Dust", qty = 25 }, { id = 17035, name = "Stranglethorn Seed", qty = 50 }, { id = 3372, name = "Leaded Vial", qty = 25 } } },
        { min = 220, max = 225, name = "Enchant Cloak - Greater Defense",         qty = 5,  source = "ENCH Expert Trainer", mats = { { id = 11137, name = "Vision Dust", qty = 5 } } },
        { min = 225, max = 225, reqMaxSkill = 300, name = "Artisan Enchanting: Annora in Uldaman", qty = 1, source = "Annora (Uldaman back entrance, Lv 35 - bring ~12g & 50x Vision Dust!)", mats = { { id = 11137, name = "Vision Dust", qty = 50 } } },
        { min = 225, max = 250, name = "Enchant Gloves - Agility",                qty = 37, source = "Artisan Trainer: Annora (Uldaman - train 230-250 recipes before leaving!)", mats = { { id = 11137, name = "Vision Dust", qty = 37 } } },
        { min = 250, max = 270, name = "Lesser Mana Oil",                         qty = 26, source = "Vendor Formula: Kania (Silithus inn - buy Wizard Oil formula too!)", mats = { { id = 11176, name = "Dream Dust", qty = 26 }, { id = 8831, name = "Purple Lotus", qty = 26 }, { id = 8925, name = "Crystal Vial", qty = 26 } } },
        { min = 250, max = 270, name = "Enchant Bracer - Greater Strength (Alt)", qty = 23, source = "Artisan Trainer: Annora (Alt: no Purple Lotus)", mats = { { id = 11176, name = "Dream Dust", qty = 23 }, { id = 11174, name = "Lesser Nether Essence", qty = 46 } } },
        { min = 270, max = 275, name = "Enchant Shield - Greater Stamina",        qty = 5,  source = "Vendor BoP: Daniel Bartlett (UC) / Mythrin'dir (Darnassus)", mats = { { id = 11176, name = "Dream Dust", qty = 30 } } },
        { min = 275, max = 295, name = "Wizard Oil",                              qty = 26, source = "Vendor Formula: Kania (Silithus)", mats = { { id = 16204, name = "Illusion Dust", qty = 78 }, { id = 4625, name = "Firebloom", qty = 52 }, { id = 8925, name = "Crystal Vial", qty = 26 } } },
        { min = 275, max = 295, name = "Enchant Shield - Greater Stamina (Alt)",  qty = 23, source = "Vendor BoP: Daniel Bartlett (UC) / Mythrin'dir (Darnassus)", mats = { { id = 11176, name = "Dream Dust", qty = 138 } } },
        { min = 295, max = 299, name = "Enchant Shield - Greater Stamina",        qty = 8,  source = "Vendor BoP: Daniel Bartlett (UC) / Mythrin'dir (Darnassus)", mats = { { id = 11176, name = "Dream Dust", qty = 48 } } },
        { min = 299, max = 300, name = "Runed Arcanite Rod",                      qty = 1,  source = "Vendor BoP: Lorelae Wintersong (Nighthaven, Moonglade)", mats = { { id = 16206, name = "Arcanite Rod", qty = 1 }, { id = 13926, name = "Golden Pearl", qty = 1 }, { id = 16204, name = "Illusion Dust", qty = 10 }, { id = 16203, name = "Greater Eternal Essence", qty = 4 }, { id = 14343, name = "Small Brilliant Shard", qty = 4 }, { id = 14344, name = "Large Brilliant Shard", qty = 2 } } },
    },
	["Cooking"] = {
        { min = 1,   max = 50,  name = "Brilliant Smallfish",     qty = 55, source = "COOK Smallfish Vendor", mats = { { id = 6291, name = "Raw Brilliant Smallfish", qty = 55 } } },
        { min = 1,   max = 50,  name = "Slitherskin Mackerel (Alt)", qty = 55, source = "COOK Mackerel Vendor", mats = { { id = 6303, name = "Raw Slitherskin Mackerel", qty = 55 } } },
        { min = 50,  max = 100, name = "Longjaw Mud Snapper",     qty = 55, source = "COOK Snapper Vendor (learn Journeyman at 50!)", mats = { { id = 6289, name = "Raw Longjaw Mud Snapper", qty = 55 } } },
        { min = 50,  max = 100, name = "Rainbow Fin Albacore (Alt)", qty = 55, source = "COOK Albacore Vendor (learn Journeyman at 50!)", mats = { { id = 6361, name = "Raw Rainbow Fin Albacore", qty = 55 } } },
        { min = 100, max = 150, name = "Bristle Whisker Catfish", qty = 53, source = "COOK Catfish Vendor", mats = { { id = 6308, name = "Raw Bristle Whisker Catfish", qty = 53 } } },
        { min = 125, max = 150, reqMaxSkill = 225, name = "Expert Cookbook (Unlock 225)", qty = 1, source = "Vendor: Shandrina (Ashenvale) / Wulan (Desolace)", mats = { { id = 16072, name = "Expert Cookbook", qty = 1 } } },
        { min = 150, max = 175, name = "Goblin Deviled Clams",    qty = 28, source = "COOK Trainer", mats = { { id = 5504, name = "Tangy Clam Meat", qty = 28 }, { id = 2692, name = "Hot Spices", qty = 28 } } },
        { min = 175, max = 225, name = "Roast Raptor",            qty = 55, source = "Vendor BoP: Arathi / Dustwallow / STV", mats = { { id = 12184, name = "Raptor Flesh", qty = 55 }, { id = 2692, name = "Hot Spices", qty = 55 } } },
        { min = 175, max = 225, name = "Mithril Headed Trout (Alt)", qty = 55, source = "COOK Trout Vendor", mats = { { id = 8365, name = "Raw Mithril Head Trout", qty = 55 } } },
        { min = 225, max = 225, reqMaxSkill = 300, name = "Artisan Quest: Clamlette Surprise", qty = 1, source = "Quest: Dirge Quikcleave (Gadgetzan, Lv 35) • COOK Alterac Swiss Vendor", mats = { { id = 12207, name = "Giant Egg", qty = 12 }, { id = 7974, name = "Zesty Clam Meat", qty = 10 }, { id = 8932, name = "Alterac Swiss", qty = 20 } } },
        { min = 225, max = 285, name = "Spotted Yellowtail",      qty = 72, source = "Vendor: Gikkix (Steamwheedle Port, Tanaris)", mats = { { id = 4603, name = "Raw Spotted Yellowtail", qty = 72 } } },
        { min = 225, max = 285, name = "Filet of Redgill (Alt)",  qty = 72, source = "Vendor: Kelsey Yance (Booty Bay, STV)", mats = { { id = 13758, name = "Raw Redgill", qty = 72 } } },
        { min = 285, max = 300, name = "Nightfin Soup",           qty = 18, source = "Vendor: Gikkix (Steamwheedle Port, Tanaris)", mats = { { id = 13759, name = "Raw Nightfin Snapper", qty = 18 }, { id = 159, name = "Refreshing Spring Water", qty = 18 } } },
        { min = 285, max = 300, name = "Filet of Redgill (Alt)",  qty = 69, source = "Vendor: Kelsey Yance (Booty Bay, STV)", mats = { { id = 13758, name = "Raw Redgill", qty = 69 } } },
    },
}

-- Interleaved 1-300 Fishing + Cooking Combo Guide (WoW Forever)
-- Every fish caught levels Cooking for free while leveling Fishing to 300
local COOKING_FISHING_COMBO_GUIDE = {
    {
        stepProf = "Fishing", min = 1, max = 75, qty = 1,
        name = "Starter Zone Fishing (Keep all fish!)",
        allianceSource = "Elwynn (Crystal Lake - Best) / Dun Morogh / Teldrassil / Zephras Isle",
        hordeSource    = "Mulgore (Stonebull Lake - Best) / Durotar / Tirisfal / Zephras Isle",
        allianceTip    = "Best: Crystal Lake (Elwynn) — learn Fishing from Lee Brown, buy Pole, Shiny Bauble, Recipe: Brilliant Smallfish & Longjaw Mud Snapper from Tharynn Bouden (Goldshire). Buy any Aquadynamic Fish Attractor you see! Train Journeyman Fishing at 50 (Lv 10). Catches ~45 Smallfish + ~30 Mud Snapper.",
        hordeTip       = "Best: Stonebull Lake (Mulgore) — learn Fishing from Uthan Stillwater, buy Pole, Shiny Bauble, Recipe: Brilliant Smallfish & Longjaw Mud Snapper from Harn Longcast (Bloodhoof). (Durotar: Lau'Tiki & Zansoa for Slitherskin Mackerel.) Train Journeyman at 50 (Lv 10). Catches ~45 Smallfish + ~30 Mud Snapper.",
        mats = { { id = 6256, name = "Fishing Pole", qty = 1 }, { id = 6529, name = "Shiny Bauble", qty = 2 } },
    },
    {
        stepProf = "Fishing", min = 75, max = 130, qty = 1,
        name = "Capital City Fishing (Prep 1-100 Cooking)",
        allianceSource = "Stormwind Canals • Catherine Leland (Catfish) • Ben Trias (20x Swiss)",
        hordeSource    = "Thunder Bluff Pond (Best) / Orgrimmar / Undercity Canals",
        allianceTip    = "Fish in Stormwind canals to Fishing 130 (~20 Smallfish, ~60 Mud Snapper, ~30 Catfish). Buy Recipe: Bristle Whisker Catfish from Catherine Leland & 20x Alterac Swiss from Ben Trias (for Artisan Cooking later!).",
        hordeTip       = "Fish in Thunder Bluff pond (near AH) or Orgrimmar Valley of Honor to Fishing 130 (~20 Smallfish, ~60 Mud Snapper, ~30 Catfish). Buy Recipe: Bristle Whisker Catfish & Longjaw Mud Snapper from Naal Mistrunner (TB) or Ronald Burch / Lizbeth Cromwell (UC).",
        mats = { { id = 6291, name = "Raw Brilliant Smallfish", qty = 55 }, { id = 6289, name = "Raw Longjaw Mud Snapper", qty = 55 } },
    },
    {
        stepProf = "Cooking", min = 1, max = 50, qty = 55,
        name = "Brilliant Smallfish (or Slitherskin Mackerel)",
        allianceSource = "Learn Cooking: Stephen Ryback (SW) • Cook all caught Smallfish",
        hordeSource    = "Learn Cooking: Aska (TB) / Zamja (Org) / Eunice (UC) • Cook Smallfish",
        allianceTip    = "Learn Apprentice Cooking from Stephen Ryback, learn Recipe: Brilliant Smallfish, and cook all your caught Raw Brilliant Smallfish to Cooking 50.",
        hordeTip       = "Learn Apprentice Cooking, learn Recipe: Brilliant Smallfish (or Slitherskin Mackerel if you fished Durotar), and cook all caught fish to Cooking 50.",
        mats = { { id = 6291, name = "Raw Brilliant Smallfish", qty = 55 } },
    },
    {
        stepProf = "Cooking", min = 50, max = 100, qty = 55,
        name = "Longjaw Mud Snapper",
        allianceSource = "Train Journeyman Cooking (50) • Cook all caught Mud Snapper",
        hordeSource    = "Train Journeyman Cooking (50) • Cook all caught Mud Snapper",
        allianceTip    = "Train Journeyman Cooking BEFORE cooking so you don't cap at 75! Cook all Raw Longjaw Mud Snapper toward 100 (you'll catch more next if slightly short).",
        hordeTip       = "Train Journeyman Cooking BEFORE cooking so you don't cap at 75! Cook all Raw Longjaw Mud Snapper toward 100 (you'll catch more next if slightly short).",
        mats = { { id = 6289, name = "Raw Longjaw Mud Snapper", qty = 55 } },
    },
    {
        stepProf = "Fishing", min = 125, max = 130, reqMaxSkill = 225, qty = 1,
        name = "Booty Bay Stop: Expert Fishing + Recipes (Unlock 225)",
        allianceSource = "Booty Bay: Old Man Heming (Book 1g) & Kelsey Yance (Trout + Redgill)",
        hordeSource    = "Booty Bay (boat from Ratchet) or AH: Expert Fishing + Trout + Redgill",
        allianceTip    = "Requires Lv 20 & Fishing 125. Buy Expert Fishing - The Bass and You (1g, Old Man Heming) and read it. Also buy Recipe: Mithril Head Trout (22s) & Recipe: Filet of Redgill (1g 60s) from Kelsey Yance!",
        hordeTip       = "Requires Lv 20 & Fishing 125. Check AH first (Vendor prices: Book 1g, Trout 22s, Redgill 1g 60s). Otherwise boat from Ratchet to Booty Bay: buy Expert Fishing from Old Man Heming & both recipes from Kelsey Yance.",
        mats = { { id = 16083, name = "Expert Fishing - The Bass and You", qty = 1 } },
    },
    {
        stepProf = "Fishing", min = 130, max = 205, qty = 1,
        name = "Mid-Tier Lake Fishing (Use Nightcrawlers +50)",
        allianceSource = "Ashenvale (Mystral Lake): Shandrina — Expert Cookbook + 7x Nightcrawlers",
        hordeSource    = "Stonetalon (Sun Rock Retreat): Kulwia (7x Nightcrawlers) -> Shadowprey",
        allianceTip    = "Fly to Astranaar, ride SE to Mystral Lake. Buy Expert Cookbook + 7x Nightcrawlers from Shandrina (use 2 until 150, save 5 for Dustwallow). Fish open water to Fishing 205 (~95 Mud Snapper + ~145 Catfish).",
        hordeTip       = "Fly to Sun Rock Retreat (Stonetalon), buy 7x Nightcrawlers from Kulwia, fish open water to Fishing 205 (~95 Mud Snapper + ~145 Catfish). Then fly to Shadowprey Village (Desolace): buy Expert Cookbook (Wulan) & 20x Alterac Swiss (Innkeeper Sikewa).",
        mats = { { id = 16072, name = "Expert Cookbook", qty = 1 }, { id = 6530, name = "Nightcrawlers", qty = 7 }, { id = 8932, name = "Alterac Swiss", qty = 20 } },
    },
    {
        stepProf = "Cooking", min = 100, max = 175, qty = 120,
        name = "Bristle Whisker Catfish (Read Expert Cookbook at 125!)",
        allianceSource = "Read Expert Cookbook at 125! • Cook Mud Snapper to 100 then Catfish",
        hordeSource    = "Read Expert Cookbook at 125! • Cook Mud Snapper to 100 then Catfish",
        allianceTip    = "Finish Mud Snapper to 100 if needed. READ Expert Cookbook as soon as you hit Cooking 125 (otherwise you cap at 150!). Cook all Raw Bristle Whisker Catfish up toward 175.",
        hordeTip       = "Finish Mud Snapper to 100 if needed. READ Expert Cookbook as soon as you hit Cooking 125 (otherwise you cap at 150!). Cook all Raw Bristle Whisker Catfish up toward 175.",
        mats = { { id = 6308, name = "Raw Bristle Whisker Catfish", qty = 120 } },
    },
    {
        stepProf = "Fishing", min = 205, max = 225, qty = 1,
        name = "Dustwallow Marsh Swamp to 225 (Use Nightcrawlers)",
        allianceSource = "Dustwallow Marsh SWAMP (NOT ocean!) • Helenia Olden (Nightcrawlers)",
        hordeSource    = "Dustwallow Marsh SWAMP (NOT ocean!) • Kilxx (Barrens) for lures",
        allianceTip    = "Fish anywhere in Dustwallow Marsh SWAMP (not ocean!) with Nightcrawlers until Fishing 225.",
        hordeTip       = "Fish anywhere in Dustwallow Marsh SWAMP (not ocean!) with Nightcrawlers until Fishing 225.",
        mats = { { id = 6530, name = "Nightcrawlers", qty = 5 } },
    },
    {
        stepProf = "Fishing", min = 225, max = 225, reqMaxSkill = 300, qty = 1,
        name = "Artisan Fishing Quest: Nat Pagle, Angler Extreme (Unlock 300)",
        allianceSource = "Nat Pagle (Tidefury Cove, Dustwallow • Req Lv 35) — 4 Quest Fish",
        hordeSource    = "Nat Pagle (Tidefury Cove, Dustwallow • Req Lv 35) — 4 Quest Fish",
        allianceTip    = "4 quest fish: (1) STV West Coast: Savage Coast Blue Sailfin, (2) Desolace north coast tower: Sar'theris Striker, (3) Swamp of Sorrows Misty Reed Strand: Misty Reed Mahi Mahi, (4) Feralas Verdantis River (use Attractor/Bright Baubles!): Feralas Ahi.",
        hordeTip       = "4 quest fish: (1) STV West Coast: Savage Coast Blue Sailfin, (2) Desolace Shadowprey coast: Sar'theris Striker, (3) Swamp of Sorrows Misty Reed Strand: Misty Reed Mahi Mahi, (4) Feralas Verdantis River (use Attractor/Bright Baubles!): Feralas Ahi.",
        mats = {},
    },
    {
        stepProf = "Fishing", min = 225, max = 255, qty = 1,
        name = "Dustwallow Swamp to 255 (Catch Mithril Head Trout)",
        allianceSource = "Dustwallow Marsh SWAMP (NOT ocean — ocean drops Rockscale Cod!)",
        hordeSource    = "Dustwallow Marsh SWAMP (NOT ocean — ocean drops Rockscale Cod!)",
        allianceTip    = "Keep fishing Dustwallow Marsh SWAMP until Fishing 255 to stockpile Raw Mithril Head Trout (and extra Catfish). Head to Theramore or drop a campfire to cook!",
        hordeTip       = "Keep fishing Dustwallow Marsh SWAMP until Fishing 255 to stockpile Raw Mithril Head Trout (and extra Catfish). Head to Brackenwall Village or drop a campfire to cook!",
        mats = { { id = 8365, name = "Raw Mithril Head Trout", qty = 55 } },
    },
    {
        stepProf = "Cooking", min = 175, max = 225, qty = 55,
        name = "Mithril Headed Trout (Keep extras for 225-250!)",
        allianceSource = "Recipe: Mithril Head Trout (bought in Booty Bay) • Stop at 225!",
        hordeSource    = "Recipe: Mithril Head Trout (bought in Booty Bay) • Stop at 225!",
        allianceTip    = "Finish Catfish to 175 if needed, then learn Recipe: Mithril Head Trout and cook to Cooking 225. SAVE leftover Raw Mithril Head Trout for after Clamlette Surprise!",
        hordeTip       = "Finish Catfish to 175 if needed, then learn Recipe: Mithril Head Trout and cook to Cooking 225. SAVE leftover Raw Mithril Head Trout for after Clamlette Surprise!",
        mats = { { id = 8365, name = "Raw Mithril Head Trout", qty = 55 } },
    },
    {
        stepProf = "Cooking", min = 225, max = 225, reqMaxSkill = 300, qty = 1,
        name = "Artisan Cooking Quest: Clamlette Surprise (Unlock 300)",
        allianceSource = "Dirge Quikcleave (Gadgetzan, Tanaris • Req Lv 35)",
        hordeSource    = "Dirge Quikcleave (Gadgetzan, Tanaris • Req Lv 35)",
        allianceTip    = "Requires Lv 35 & Cooking 225. Bring 12x Giant Egg (Tanaris Rocs/AH), 10x Zesty Clam Meat (Tanaris Turtles/AH), and the 20x Alterac Swiss you bought from Ben Trias!",
        hordeTip       = "Requires Lv 35 & Cooking 225. Bring 12x Giant Egg (Tanaris Rocs/AH), 10x Zesty Clam Meat (Tanaris Turtles/AH), and the 20x Alterac Swiss you bought in Shadowprey!",
        mats = { { id = 12207, name = "Giant Egg", qty = 12 }, { id = 7974, name = "Zesty Clam Meat", qty = 10 }, { id = 8932, name = "Alterac Swiss", qty = 20 } },
    },
    {
        stepProf = "Fishing", min = 255, max = 300, qty = 1,
        name = "Feralas Lakes to 300 (Catch Redgill • Use Bright Baubles)",
        allianceSource = "Feralas (Feathermoon: Vivianna — 12x Bright Baubles) • Avoid Jademir Lake",
        hordeSource    = "Feralas (Camp Mojache: Sheendra Tallgrass — 12x Bright Baubles) • Avoid Jademir",
        allianceTip    = "Buy 12x Bright Baubles from Vivianna (Feathermoon). Fish any lake or river in Feralas EXCEPT Jademir Lake until Fishing 300 — keep all Raw Redgill!",
        hordeTip       = "Buy 12x Bright Baubles from Sheendra Tallgrass (Camp Mojache). Fish any lake or river in Feralas EXCEPT Jademir Lake until Fishing 300 — keep all Raw Redgill!",
        mats = { { id = 6532, name = "Bright Baubles", qty = 12 } },
    },
    {
        stepProf = "Cooking", min = 225, max = 250, qty = 30,
        name = "Mithril Headed Trout (Finish saved Trout)",
        allianceSource = "Cook your remaining Raw Mithril Head Trout from 225 to 250",
        hordeSource    = "Cook your remaining Raw Mithril Head Trout from 225 to 250",
        allianceTip    = "Cook your leftover Raw Mithril Head Trout from 225 to Cooking 250.",
        hordeTip       = "Cook your leftover Raw Mithril Head Trout from 225 to Cooking 250.",
        mats = { { id = 8365, name = "Raw Mithril Head Trout", qty = 30 } },
    },
    {
        stepProf = "Cooking", min = 250, max = 300, qty = 100,
        name = "Filet of Redgill (Cook to 300!)",
        allianceSource = "Recipe: Filet of Redgill (Booty Bay) • Fish more in Feralas if short",
        hordeSource    = "Recipe: Filet of Redgill (Booty Bay) • Fish more in Feralas if short",
        allianceTip    = "Learn Recipe: Filet of Redgill and cook all your caught Raw Redgill straight from 250 to Cooking 300! Fish a bit more in Feralas if you fall a few points short.",
        hordeTip       = "Learn Recipe: Filet of Redgill and cook all your caught Raw Redgill straight from 250 to Cooking 300! Fish a bit more in Feralas if you fall a few points short.",
        mats = { { id = 13758, name = "Raw Redgill", qty = 100 } },
    },
}

local GATHERING_GUIDES = {
    ["Mining"] = {
        {
            min = 1, max = 65,
            name = "Copper Vein (or Smelt 140x Copper Ore to 65)",
            allianceZones = "Elwynn Forest, Dun Morogh, Teldrassil (fast caves), Zephras Isle",
            hordeZones    = "Durotar, Mulgore (east cave), Tirisfal Glades, Zephras Isle",
            allianceTip   = "Trainers: Gelman (SW), Geofram (IF), Kurdram (Auberdine). Buy a Mining Pick! Fast path: Smelt 140x Copper Ore to 65 (keep 70 bars for Bronze).",
            hordeTip      = "Trainers: Makaru (Org), Brom (UC), Brek (TB), Krunn (Razor Hill). Buy a Mining Pick! Fast path: Smelt 140x Copper Ore to 65 (keep 70 bars for Bronze).",
        },
        {
            min = 65, max = 125,
            name = "Tin & Silver Veins (or Smelt Tin / Bronze / Silver to 120)",
            allianceZones = "Wetlands (best cave), Westfall, Ashenvale, Hillsbrad Foothills",
            hordeZones    = "Silverpine Forest (best cave), Hillsbrad Foothills, The Barrens, Ashenvale, Stonetalon",
            allianceTip   = "Learn Journeyman Mining at 50! Smelt path: 70x Tin (65-75) -> 70x Bronze (75-105) -> 43x Silver (105-120), then mine to 125 (or +5 Mining enchant to mine Iron at 120).",
            hordeTip      = "Learn Journeyman Mining at 50! Smelt path: 70x Tin (65-75) -> 70x Bronze (75-105) -> 43x Silver (105-120), then mine to 125 (or +5 Mining enchant to mine Iron at 120).",
        },
        {
            min = 125, max = 175,
            name = "Iron Deposit (125) & Gold Vein (155)",
            allianceZones = "Riverglades (best w/ mount), Thousand Needles (safest ~Lv 30), Arathi Highlands, Desolace",
            hordeZones    = "Riverglades (best w/ mount), Thousand Needles (safest ~Lv 30), Arathi Highlands, Desolace",
            allianceTip   = "Learn Expert Mining at 125! Smelt path: 20x Smelt Iron (125-138), mine Iron Deposits (138-155), then 25x Smelt Gold (155-175). In Arathi, detour south of Hammerfall if low level.",
            hordeTip      = "Learn Expert Mining at 125! Smelt path: 20x Smelt Iron (125-138), mine Iron Deposits (138-155), then 25x Smelt Gold (155-175).",
        },
        {
            min = 175, max = 245,
            name = "Mithril Deposit (175) & Truesilver Deposit (230)",
            zones = "The Hinterlands, Tanaris",
            tip   = "Learn Artisan Mining at 200 (before 225)! Skip Jintha'Alor elites in Hinterlands and the 4 silithid caves in Tanaris if below level 60.",
        },
        {
            min = 245, max = 275,
            name = "Small Thorium Vein (245), Mithril & Truesilver",
            allianceZones = "Un'Goro Crater, Felwood, Blasted Lands (Lv 60/Stealth; avoid Garrison Armory)",
            hordeZones    = "Un'Goro Crater, Felwood, Blasted Lands (Lv 60/Stealth recommended)",
             tip          = "In Un'Goro, skip the southern Gorishi bug cave if low level. In Felwood, the small cave has 2 easy veins; skip Jaedenar Shadow Hold unless you have stealth.",
        },
        {
            min = 275, max = 300,
            name = "Rich Thorium Vein (275) & Small Thorium Vein",
            zones = "Un'Goro Crater, Winterspring, Eastern Plaguelands, Burning Steppes",
            tip   = "Un'Goro outer loop + Rich Thorium is fastest. In EPL, skip Tyr's Hand elites unless geared/stealth. In Winterspring, Yeti cave & Darkwhisper Gorge are great.",
        },
    },
    ["Herbalism"] = {
        {
            min = 1, max = 70,
            name = "Peacebloom (1), Silverleaf (1) & Earthroot (15)",
            allianceZones = "Elwynn Forest, Dun Morogh, Teldrassil, Zephras Isle",
            hordeZones    = "Durotar, Mulgore, Tirisfal Glades, Zephras Isle",
            allianceTip   = "Trainers: Tannysa (SW), Reyna (IF), Firodren (Darn), Pomeroy (Elwynn), Malorne (Dolanaar). Turn on Find Herbs (re-enable after dying)!",
            hordeTip      = "Trainers: Jandi (Org), Martha (UC), Komin (TB), Mishiki (Sen'jin), Faruza (Brill). Turn on Find Herbs (re-enable after dying)!",
        },
        {
            min = 70, max = 115,
            name = "Mageroyal (50), Briarthorn (70) & Stranglekelp (85)",
            allianceZones = "Darkshore (highest density), Loch Modan",
            hordeZones    = "Silverpine Forest (southern loop), Darkshore",
            allianceTip   = "Learn Journeyman Herbalism at 50 (starter zone junior trainers cap at 75)! Darkshore has super fast respawns.",
            hordeTip      = "Learn Journeyman Herbalism at 50 (starter zone junior trainers cap at 75)! Southern Silverpine loop respawns fast enough for small circles.",
        },
        {
            min = 115, max = 170,
            name = "Bruiseweed (100), Wild Steelbloom (115), Kingsblood (125) & Liferoot (150)",
            zones = "Hillsbrad Foothills, Stonetalon Mountains",
            tip   = "Learn Expert Herbalism at 125! In Stonetalon, Area 1 has low Lv 14-15 mobs; Area 3 has more Kingsblood once you hit 125 (+5 Herbalism gloves let you pick Kingsblood at 120).",
        },
        {
            min = 170, max = 205,
            name = "Kingsblood, Liferoot, Fadeleaf (160), Goldthorn (170) & Khadgar's Whisker (185)",
            zones = "Stranglethorn Vale, Arathi Highlands",
            tip   = "Khadgar's Whisker requires 185. Optional: Goldthorn Tea (Cooking 175, taught by Henry Stern in RFD) gives +15 Herbalism skill!",
        },
        {
            min = 205, max = 230,
            name = "Purple Lotus (210) & Firebloom (205)",
            zones = "Tanaris, Searing Gorge",
            tip   = "Learn Artisan Herbalism at 200 BEFORE flying to Tanaris or Searing Gorge (neither zone has a Herbalism trainer)!",
        },
        {
            min = 230, max = 270,
            name = "Sungrass (230), Purple Lotus, Ghost Mushroom (245) & Golden Sansam (260)",
            zones = "The Hinterlands",
            tip   = "Lots of Ghost Mushrooms spawn inside the Skulk Rock cave once you reach Herbalism 245.",
        },
        {
            min = 270, max = 300,
            name = "Sungrass, Gromsblood (250), Golden Sansam, Dreamfoil (270), Mountain Silversage (280) & Plaguebloom (285)",
            zones = "Felwood",
            tip   = "Run a full loop of Felwood from 270 to 300.",
        },
    },
    ["Skinning"] = {
        {
            min = 1, max = 75,
            name = "Starter Zone Beasts (Ruined Scraps & Light Leather)",
            allianceZones = "Elwynn Forest (Northshire Valley), Dun Morogh, Teldrassil, Zephras Isle",
            hordeZones    = "Durotar (Valley of Trials), Mulgore, Tirisfal Glades, Zephras Isle",
            allianceTip   = "Trainers: Maris (SW), Balthus (IF), Eladriel (Darn), Helene (Goldshire), Radnaal (Teldrassil). Buy a Skinning Knife! Skin Young/Timber Wolves (Lv 1-2) in Northshire all the way to 75.",
            hordeTip      = "Trainers: Thuwd (Org), Killian (UC), Mooranta (TB), Yonn (Mulgore), Rand (Tirisfal). Buy a Skinning Knife! Skin Mottled Boars (Lv 1-2) in Valley of Trials all the way to 75.",
        },
        {
            min = 75, max = 150,
            name = "Light & Medium Leather Beasts (Lv 16-27)",
            allianceZones = "Loch Modan (75-130) -> Wetlands: Whelgar's Excavation Site (130-150)",
            hordeZones    = "The Barrens: Raptor camp west of Northwatch Hold (75-150)",
            allianceTip   = "Learn Journeyman at 50 & Expert at 125! 75-130: Loch Modan (Elder Mountain Boar, Black Bear Patriarch, Loch Crocolisk Lv 16-17). 130-150: Wetlands (Mottled Scytheclaw & Razormaw Lv 25-27).",
            hordeTip      = "Learn Journeyman at 50 & Expert at 125 (Dranh at Camp Taurajo trains too)! Skin Sunscale Scytheclaw, Zhevra Charger & Ornery Plainstrider (Lv 16-17 to 80, then Lv 18 to 150).",
        },
        {
            min = 150, max = 225,
            name = "Heavy & Thick Leather: Foothill Caverns Yetis or Duskwood Worgen",
            zones = "Hillsbrad Foothills (Foothill Caverns) or Duskwood (Roland's Doom & Rotting Orchard)",
            tip   = "Hillsbrad: Skin Vicious Gray Bear & Starving Mountain Lion outside cave (150-160), then Cave/Ferocious Yetis (Lv 30-32) inside (160-225). Alt: Duskwood Nightbane Worgen (Lv 26-29, 150-225).",
        },
        {
            min = 225, max = 280,
            name = "Thick & Rugged Leather: Feral Scar Vale Yetis (Lv 43-46)",
            allianceZones = "Feralas (Feral Scar Vale yeti cave - south of Feathermoon)",
            hordeZones    = "Feralas (Feral Scar Vale yeti cave - west of Camp Mojache; Kulleg trains in Mojache)",
            tip           = "Learn Artisan Skinning at 200 (before 225)! Skin Feral Scar Yeti & Enraged Feral Scar (Lv 43-45) at 225+, and Hulking Feral Scar (Lv 46) from 230 to 280.",
        },
        {
            min = 280, max = 300,
            name = "Rugged Leather: Un'Goro Crater Dinosaurs (Lv 50-55)",
            zones = "Un'Goro Crater (Western half from Marshal's Refuge)",
            tip   = "Kill and skin Diemetradon, Pterrordax, Elder Diemetradon, and Frenzied Pterrordax (Lv 50-55) in western Un'Goro.",
        },
    },
    ["Fishing"] = {
        {
            min = 1, max = 75,
            name = "Starter Zone Lakes & Coastlines (Use Shiny Bauble +25)",
            allianceZones = "Elwynn Forest (Crystal Lake), Dun Morogh (Iceflow Lake), Teldrassil (Rut'theran), Zephras Isle",
            hordeZones    = "Durotar (Sen'jin Coast), Mulgore (Stonebull Lake), Tirisfal (Brightwater Lake), Zephras Isle",
            allianceTip   = "Trainers: Arnold (SW), Grimnur (IF), Astaia (Darn), Lee Brown (Elwynn), Paxton (Dun Morogh), Androl (Teldrassil). Buy a Fishing Pole & Shiny Baubles from the supply vendor next to your trainer!",
            hordeTip      = "Trainers: Lumak (Org), Armand (UC), Kah (TB), Lau'Tiki (Sen'jin), Uthan (Mulgore), Clyde (Tirisfal). Buy a Fishing Pole & Shiny Baubles from the supply vendor next to your trainer!",
        },
        {
            min = 75, max = 150,
            name = "Capital Cities & 10-20 Zones (Use Nightcrawlers +50)",
            allianceZones = "Stormwind City, Ironforge, Darnassus, Loch Modan, Darkshore, Westfall",
            hordeZones    = "Orgrimmar, Undercity, Thunder Bluff, The Barrens, Silverpine Forest",
            allianceTip   = "Learn Journeyman Fishing at 50 (Req Lv 10)! You can fish right inside Stormwind, Ironforge, or Darnassus all the way to 150. Use Nightcrawlers if fish get away.",
            hordeTip      = "Learn Journeyman Fishing at 50 (Req Lv 10)! You can fish right inside Orgrimmar, Undercity, or Thunder Bluff all the way to 150. Use Nightcrawlers if fish get away.",
        },
        {
            min = 125, max = 150, reqMaxSkill = 225,
            name = "Book: Expert Fishing - The Bass and You (Unlock 225)",
            zones = "Stranglethorn Vale (Old Man Heming in Booty Bay) or Auction House",
            tip   = "Requires Lv 20 & Fishing 125. Sold by Old Man Heming (lower middle level of Booty Bay, 1g). Stock up on Bright Baubles (+75) while there!",
        },
        {
            min = 150, max = 225,
            name = "Mid-Level Zones (Use Bright Baubles +75)",
            zones = "Dustwallow Marsh (recommended), Stranglethorn Vale, Arathi, Desolace, Swamp of Sorrows, Thousand Needles",
            tip   = "Dustwallow Marsh is recommended because Nat Pagle (Artisan Fishing quest at 225) is right there at Tidefury Cove!",
        },
        {
            min = 225, max = 225, reqMaxSkill = 300,
            name = "Artisan Quest: Nat Pagle, Angler Extreme (Unlock 300)",
            allianceZones = "Dustwallow Marsh (Nat Pagle 58.5, 59.9) -> STV, Desolace (North Tower coast), Swamp of Sorrows, Feralas",
            hordeZones    = "Dustwallow Marsh (Nat Pagle 58.5, 59.9) -> STV, Desolace (Shadowprey coast), Swamp of Sorrows, Feralas",
            allianceTip   = "Req Lv 35 & Fishing 225. Catch 4 quest fish: 1) STV West Coast (Blue Sailfin), 2) Desolace North Tower Coast (Sar'theris Striker), 3) Swamp of Sorrows East Coast (Misty Reed Mahi Mahi), 4) Feralas Verdantis River w/ Bright Bauble (Feralas Ahi).",
            hordeTip      = "Req Lv 35 & Fishing 225. Catch 4 quest fish: 1) STV West Coast (Blue Sailfin, avoid Grom'gol), 2) Desolace Shadowprey Coast (Sar'theris Striker), 3) Swamp of Sorrows East Coast (Misty Reed Mahi Mahi), 4) Feralas Verdantis River w/ Bright Bauble (Feralas Ahi).",
        },
        {
            min = 225, max = 300,
            name = "High-Level Zones (Use Bright Baubles +75)",
            zones = "Felwood, Feralas, The Hinterlands, Tanaris, Un'Goro Crater, Western Plaguelands",
            tip   = "Always apply Bright Baubles (+75) in these zones so fish don't get away!",
        },
    },
}
local LOCKPICKING_GUIDE = {
    {
        min = 1, max = 100, minLevel = 16, maxLevel = 20,
        allianceName  = "Practice Lockboxes",
        hordeName     = "Buccaneer's Strongboxes",
        allianceZones = "Redridge Mountains (Alther's Mill, ~52, 44, north of Lake Everstill)",
        hordeZones    = "The Barrens (Ship south of Ratchet, Merchant Coast ~65, 45)",
        allianceTip   = "Pick Lock unlocks at Lv 16 (cap 80); reach Lv 20 to hit 100. Practice Lockboxes inside Alther's Mill respawn in seconds all the way to 100 (keep picking if they turn grey near 85-100, or move to Zoram Strand / Lake Everstill from 70+).",
        hordeTip      = "Pick Lock unlocks at Lv 16 (cap 80); reach Lv 20 to hit 100. Buccaneer's Strongboxes on the ship's middle deck respawn in seconds all the way to 100. Avoid 'The Jewel of the Southsea' chest at the bottom if low level (spawns a strong mob).",
    },
    {
        min = 100, max = 150, minLevel = 20, maxLevel = 30,
        name  = "Waterlogged Footlockers",
        zones = "Ashenvale (Zoram Strand, ~13, 21, northwest coast)",
        tip   = "Pick Waterlogged Footlockers along the shore (open at 70/100, good all the way to 150); underwater boxes open at 110+. Eastern Kingdoms alts: Wetlands (Bluegill Marsh ~14, 34, to 150) or Hillsbrad (Durnholde Keep ~76, 46, Battered Footlockers to 175).",
    },
    {
        min = 150, max = 225, minLevel = 30, maxLevel = 45,
        name  = "Battered & Dented Footlockers",
        zones = "Badlands (Angor Fortress, ~42, 29, northern Badlands)",
        tip   = "Start with Battered Footlockers upstairs (150-175), then Dented Footlockers downstairs (175+; guaranteed skill-ups to 215, good to 225). Skip pickpocketing here (boxes too low). Alt: Swamp of Sorrows (Pool of Tears ~65, 55, Mossy Footlockers 175-225).",
    },
    {
        min = 225, max = 300, minLevel = 45, maxLevel = 60,
        name  = "Dented Footlockers (Slag Pit)",
        zones = "Searing Gorge (The Slag Pit cave, ~41, 53, west of The Cauldron)",
        tip   = "Lower-pit Dented Footlockers need 200; upper-pit ones need 225 and stay yellow to 290 (green 290-300). Stay on the upper level once lower boxes stop giving skill points. Requires Lv 60 to reach 300.",
    },
    {
        min = 225, max = 300, minLevel = 45, maxLevel = 60,
        name  = "Dented Footlockers (Tanaris Alt)",
        zones = "Tanaris (Lost Rigger Cove, ~73, 46, east coast pirate camp)",
        tip   = "Great alternative if Slag Pit is crowded! Same 225 Dented Footlockers (non-elite pirates) giving skill points all the way to 300. (At 250+, Scarlet Footlockers in Tyr's Hand, Eastern Plaguelands ~84, 80 are also optional.)",
    },
}

local function GetLockpickingInfo()
    local skill, maxSkill, knows = 0, 300, false
    if ns.GetLockpickingSkill then
        skill, maxSkill, knows = ns:GetLockpickingSkill()
    end
    return {
        name = "Lockpicking",
        icon = "Interface\\Icons\\Spell_Nature_MoonKey",
        skill = skill or 0,
        maxSkill = maxSkill or 300,
        knows = knows and true or false,
    }
end
local function GetMyProfessions()
    local list = {}
    if not (GetProfessions and GetProfessionInfo) then return list end
    for i = 1, 6 do
        local idx = select(i, GetProfessions())
        if idx then
            local name, icon, skill, maxSkill = GetProfessionInfo(idx)
            if name then table.insert(list, { name = name, icon = icon, skill = skill or 0, maxSkill = maxSkill or 75 }) end
        end
    end
    return list
end
local FACTION_PAIRS = {
    -- Blacksmithing Trainers & Vendors
    { "BS Apprentice Trainer",                         "Trainer: Dane (SW) / Groum (IF) / Argus (Goldshire) / Tognus (Kharanos)", "Trainer: Ug'thok (Org) / Basil (UC) / Thrag (TB) / Dwukk (Razor Hill)" },
    { "BS Journeyman Trainer",                         "Journeyman: Therum Deepforge (SW) / Rotgath Stonebeard (IF)",             "Journeyman: Snarl (Org) / James Van Brunt (UC) / Karn Stonehoof (TB)" },
    { "Expert Trainer (Org / IF)",                     "Expert: Bengus Deepforge (Ironforge)",                                    "Expert: Saru Steelfury (Orgrimmar)" },
    { "BS Green Dye Vendor",                           "Dye: Bombus Finespindle (IF)",                                            "Dye: Tamar (Org)" },
    { "Artisan Trainer (Booty Bay)",                   "Artisan: Brikk Keencraft (Booty Bay)",                                    "Artisan: Brikk Keencraft (Booty Bay)" },
	
-- Engineering Trainers & Vendors
    { "ENG Apprentice Trainer",                        "Trainer: Sprite (SW) / Jemma (IF) / Bronk (Dun Morogh) / Jenna (Darkshore)", "Trainer: Thund (Org) / Graham (UC) / Mukdrak (Razor Hill)" },
    { "ENG Journeyman Trainer",                        "Journeyman: Lilliam Sparkspindle (SW) / Trixie Quikswitch (IF) / Finbus (Duskwood)", "Journeyman: Nogg (Orgrimmar) / Franklin Lloyd (Undercity)" },
    { "ENG Expert Trainer",                            "Expert: Springspindle Fizzlegear (Ironforge)",                            "Expert: Roxxik (Orgrimmar)" },
    { "ENG Artisan Trainer",                           "Artisan: Buzzek Bracketswing (Gadgetzan) / Kaylaena (Mt Hyjal)",          "Artisan: Buzzek Bracketswing (Gadgetzan) / Kaylaena (Mt Hyjal)" },
    { "Xizzer (WS) / Kor'gar (Riverglades)",           "Xizzer Fizzbolt (Winterspring)",                                          "Xizzer Fizzbolt (Winterspring) / Kor'gar (Riverglades)" },
	
	-- Tailoring Trainers & Vendors
    { "TAILOR Apprentice Trainer",                     "Trainer: Lawrence (SW) / Uthrar (IF) / Trianna (Darn) / Eldrin (Elwynn)", "Trainer: Snang (Org) / Victor Ward (UC) / Vhan (TB) / Bowen (Tirisfal)" },
    { "TAILOR Journeyman Trainer",                     "Journeyman: Sellandus (SW) / Jormund Stonebrow (IF) / Me'lynn (Darn)",    "Journeyman: Magar (Org) / Rhiannon Davis (UC) / Tepa (TB)" },
    { "TAILOR Expert Trainer",                         "Expert: Georgio Bolero (Stormwind City)",                                 "Expert: Josef Gregorian (Undercity)" },
    { "TAILOR Artisan Trainer",                        "Artisan: Timothy Worthington (Theramore Isle)",                           "Artisan: Daryl Stack (Tarren Mill, Hillsbrad)" },
    { "TAILOR Runecloth Cuffs Source",                 "Vendor BoP: Pexmit (Mt Hyjal, 10g)",                                      "Quest: Kal'tinzan (Elderwild, Hyjal, Lv 54) / Vendor: Pexmit" },
	
	-- Leatherworking Trainers & Vendors
    { "LW Apprentice Trainer",                         "Trainer: Randal (SW) / Gretta (IF) / Darianna (Darn) / Adele (Elwynn)",   "Trainer: Kamari (Org) / Dan Golthas (UC) / Mak (TB) / Shelene (Tirisfal)" },
    { "LW Journeyman Trainer",                         "Journeyman: Simon Tanner (SW) / Fimble Finespindle (IF) / Faldron (Darn)","Journeyman: Karolek (Org) / Arthur Moore (UC) / Tarn (TB)" },
    { "LW Expert Trainer",                             "Expert: Telonis (Darnassus)",                                             "Expert: Una (Thunder Bluff)" },
    { "LW Artisan Trainer",                            "Artisan: Drakk Stonehand (Aerie Peak, Hinterlands)",                      "Artisan: Hahrana Ironhide (Camp Mojache, Feralas)" },
    { "Mahu / Saenorion",                              "Saenorion (Darnassus)",                                                   "Mahu (Thunder Bluff)" },
	
	-- Alchemy Trainers & Vendors
    { "ALCH Apprentice Trainer",                       "Trainer: Tel'Athir (SW) / Vosur (IF) / Milla (Darn) / Mallory (Elwynn) / Cyndra (Dolanaar)", "Trainer: Whuut (Org) / Dr. Felben (UC) / Kray (TB) / Miao'zan (Sen'jin) / Carolai (Brill)" },
    { "ALCH Journeyman Trainer",                       "Journeyman: Lilyssia Nightbreeze (SW) / Tally Berryfizz (IF) / Sylvanna (Darn)", "Journeyman: Yelmak (Org) / Doctor Marsh (UC) / Bena Winterhoof (TB)" },
    { "ALCH Expert Trainer",                           "Expert: Ainethil (Darnassus) / Master Mycologist Shurome (Felwood)",      "Expert: Doctor Herbert Halsey (Undercity) / Master Mycologist Shurome (Felwood)" },
    { "ALCH Artisan Trainer",                          "Artisan: Kylanna Windwhisper (Feathermoon, Feralas) / Shurome (Felwood)", "Artisan: Rogvar (Stonard, Swamp of Sorrows) / Shurome (Felwood)" },
    { "Kor'geld (Org) / Soolie Berryfizz (IF)",        "Soolie Berryfizz (Ironforge)",                                            "Kor'geld (Orgrimmar)" },
	
	-- First Aid Trainers & Vendors
    { "FA Trainer",                                    "Trainer: Shaina (SW) / Nissa (IF) / Dannelor (Darn) / Michelle (Goldshire)", "Trainer: Arnok (Org) / Mary Edras (UC) / Pand (TB) / Rawrk (Razor Hill)" },
    { "FA Dalaran Noir Vendor",                        "Noir: Roberto & Elly (SW) / Bruuk (IF) / Nixxrax (BB)",                  "Noir: Barkeep Morag (Org) / Nixxrax Fillamug (Booty Bay)" },
    { "FA Major Healing Manual",                       "Manual: Pexmit (Mt Hyjal, 8g) / AH",                                     "Quest: Ortak Lomgok (Elderwild, Hyjal) / Pexmit (8g) / AH" },
	
	-- Enchanting Trainers & Vendors
    { "ENCH Apprentice Trainer",                       "Trainer: Betty Quin (SW) / Thonys (IF) / Lalina (Darn) / Alanna (Teldrassil)", "Trainer: Jhag (Org) / Malcomb (UC) / Mot (TB) / Pa'zula (Sen'jin) / Vance (Brill)" },
    { "ENCH Journeyman Trainer",                       "Journeyman: Lucan Cordell (SW) / Gimble Thistlefuzz (IF) / Taladan (Darn)",    "Journeyman: Godan (Org) / Lavinia Crowe (UC) / Teg Dawnstrider (TB)" },
    { "ENCH Expert Trainer",                           "Expert: Kitta Firewind (Elwynn) / Vanessa (Dalaran) / Melanie (Riverglades)",  "Expert: Hgarth (Sun Rock Retreat, Stonetalon Mountains)" },
    { "ENCH 2H Lesser Int Vendor",                     "Vendor: Tilli Thistlefuzz (Ironforge)",                                        "Vendor: Kithas (Org) / Nata Dawnstrider (TB) / Leo Sarn (Silverpine)" },
    { "ENCH Capital Oil Vendor",                       "Vendor: Jessara Cordell (SW) / Tilli Thistlefuzz (IF) / Vaean (Darn)",         "Vendor: Kithas (Org) / Thaddeus Webb (UC) / Nata Dawnstrider (TB)" },
	
	-- Cooking Trainers & Vendors
    { "COOK Trainer",                                  "Trainer: Stephen Ryback (SW) / Daryl Riknussun (IF) / Alegorn (Darn) / Tomas (Goldshire)", "Trainer: Zamja (Org) / Eunice Burch (UC) / Aska Mistrunner (TB) / Cook Torka (Razor Hill)" },
    { "COOK Smallfish Vendor",                         "Vendor: Catherine Leland (SW) / Tharynn (Goldshire) / Gretta (Dun Morogh) / Nyoma (Dolanaar)", "Vendor: Sewa Mistrunner (TB) / Lizbeth Cromwell (UC) / Harn (Mulgore) / Martine (Tirisfal)" },
    { "COOK Mackerel Vendor",                          "Vendor: Tansy Puddlefizz (IF) / Nessa Shadowsong (Teldrassil) / Kriggon Talsone (Westfall)", "Vendor: Zansoa (Sen'jin, Durotar) / Martine Tramblay (Tirisfal Glades)" },
    { "COOK Snapper Vendor",                           "Vendor: Tansy Puddlefizz (IF) / Tharynn (Goldshire) / Khara (Loch Modan) / Nyoma (Dolanaar)", "Vendor: Naal Mistrunner (TB) / Lizbeth Cromwell (UC) / Harn (Mulgore) / Killian (Silverpine)" },
    { "COOK Albacore Vendor",                          "Vendor: Catherine Leland (SW) / Heldan (Darkshore) / Nessa (Teldrassil) / Kilxx (Ratchet)", "Vendor: Shankys (Org) / Ronald Burch (UC) / Zansoa (Durotar) / Killian (Silverpine) / Kilxx" },
    { "COOK Catfish Vendor",                           "Vendor: Catherine Leland (SW) / Lindea Rabonne (Hillsbrad) / Kilxx (Ratchet)", "Vendor: Naal Mistrunner (TB) / Ronald Burch (UC) / Derak Nightfall (Hillsbrad) / Kilxx" },
    { "COOK Trout Vendor",                             "Vendor: Tansy Puddlefizz (IF) / Heldan (Darkshore) / Lindea (Hillsbrad) / Kelsey Yance (BB)", "Vendor: Shankys (Org) / Lizbeth Cromwell (UC) / Wik'Tar (Ashenvale) / Wulan (Desolace) / BB" },
    { "COOK Alterac Swiss Vendor",                     "Swiss: Ben Trias (SW) / Dwane Wertle (Theramore)", "Swiss: Innkeeper Abeqwa (Freewind Post, 1k Needles)" },
	
    -- Existing Faction Pairs
    { "Sovik (Org) / Gearcutter (IF)",                 "Gearcutter Cogspinner (Ironforge)",          "Sovik (Orgrimmar)" },
    { "Quest (Hyjal) / Vendor BoP: Pexmit (Hyjal)",    "Vendor BoP: Pexmit (Mt Hyjal)",              "Quest (Mt Hyjal)" },
    { "UC / Darnassus / Felwood",                      "Darnassus / Shurome (Felwood)",              "Undercity / Shurome (Felwood)" },
    { "Tanaris / Booty Bay / Feralas",                 "Logannas (Feathermoon) / Tanaris / BB",      "Bronk (Camp Mojache) / Tanaris / BB" },
    { "Stonard / Feathermoon / Felwood",               "Feathermoon (Feralas) / Felwood",            "Stonard (Swamp of Sorrows) / Felwood" },
    { "Algernon (UC) / Ulthir (Darnassus)",            "Ulthir (Darnassus)",                         "Algernon (Undercity)" },
    { "Doctor Gustaf VanHowzen / Gregory Victor",      "Doctor Gustaf VanHowzen (Theramore)",        "Doctor Gregory Victor (Hammerfall)" },
    { "Deneb Walker / Balai Lok'Wein",                 "Deneb Walker (Stromgarde, Arathi)",          "Balai Lok'Wein (Brackenwall, Dustwallow)" },
    { "Pexmit (Hyjal) / Horde Quest / AH",             "Pexmit (Mt Hyjal) / AH",                     "Horde Quest / AH" },
    { "Daniel Bartlett (UC) / Mythrin'dir (Darnassus)","Mythrin'dir (Darnassus)",                    "Daniel Bartlett (Undercity)" },
    { "Stonetalon / Elwynn / Dalaran",                 "Kitta Firewind (Elwynn) / Dalaran",          "Hgarth (Stonetalon) / Dalaran" },
    { "Drac Roughcut / Andrew Hilbert",                "Drac Roughcut (Thelsamar, Loch Modan)",      "Andrew Hilbert (Sepulcher, Silverpine)" },
    { "Shandrina (Ashenvale) / Wulan (Desolace)",      "Shandrina (Astranaar, Ashenvale)",           "Wulan (Shadowprey, Desolace)" },
    { "Corporal Bluth / Hammon Karwn",                 "Corporal Bluth (Rebel Camp, STV)",           "Hammon Karwn (Hammerfall, Arathi)" },
    { "Kendor Kabonka / Keena",                        "Kendor Kabonka (Stormwind)",                 "Keena (Hammerfall, Arathi)" },
    { "Arathi / Dustwallow / STV",                     "Hammon Karwn (Arathi) / Helenia Olden (Dustwallow)", "Keena (Arathi) / Ogg'marr (Dustwallow) / Nerrist (STV)" },
    { "Arathi / Dustwallow",                           "Deneb Walker (Stromgarde, Arathi)",          "Balai Lok'Wein (Brackenwall, Dustwallow)" },
    { "Theramore / Hammerfall",                        "Doctor Gustaf VanHowzen (Theramore)",        "Doctor Gregory Victor (Hammerfall)" },
    { "Tarren Mill / Theramore",                       "Theramore",                                  "Tarren Mill" },
    { "Camp Mojache / Aerie Peak",                     "Aerie Peak (Hinterlands)",                   "Camp Mojache (Feralas)" },
    { "Werg (Tirisfal) / Leonard (WPL)",               "Leonard Porter (WPL)",                       "Werg Thickblade (Tirisfal)" },
    { "Hagrus / Ranik / Xandar",                       "Xandar Goodbeard (Loch Modan)",              "Hagrus (Orgrimmar) / Ranik (Ratchet)" },
    { "Jandia / Lardan",                               "Lardan (Ashenvale)",                         "Jandia (Thousand Needles)" },
    { "TB / Darnassus",                                "Darnassus",                                  "Thunder Bluff" },
    { "UC / Darnassus",                                "Darnassus",                                  "Undercity" },
    { "UC / SW",                                       "Stormwind",                                  "Undercity" },
    { "Org / IF",                                      "Ironforge",                                  "Orgrimmar" },
}

local function IsHorde()
    return (UnitFactionGroup and UnitFactionGroup("player")) == "Horde"
end

local function IsStepForMyFaction(step)
    if not step or not step.faction then return true end
    local f = UnitFactionGroup and UnitFactionGroup("player")
    return (not f) or (step.faction == f)
end

local function GetFactionSource(src)
    if not src then return "" end
    local h = ns:IsHorde()
    for _, pair in ipairs(FACTION_PAIRS) do
        if src:find(pair[1], 1, true) then
            local rep = (h and pair[3] or pair[2]):gsub("%%", "%%%%")
            src = src:gsub(pair[1]:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"), rep)
        end
    end
    return src
end

ns.CRAFTING_GUIDES = CRAFTING_GUIDES
ns.GetFactionSource = GetFactionSource

local function GetStepZones(step)
    if ns:IsHorde() then return step.hordeZones or step.zones or "" end
    return step.allianceZones or step.zones or ""
end

local function GetStepTip(step)
    if ns:IsHorde() then return step.hordeTip or step.tip or "" end
    return step.allianceTip or step.tip or ""
end

local function GetStepSourceText(step)
    if not step then return "" end
    if ns:IsHorde() and step.hordeSource then return step.hordeSource end
    if (not ns:IsHorde()) and step.allianceSource then return step.allianceSource end
    return GetFactionSource(step.source)
end

local function GetCookingGuideMode()
    if cookingGuideMode then return cookingGuideMode end
    local saved = JimJimCharDB and JimJimCharDB.cookingGuideMode
    cookingGuideMode = (saved == "COMBO") and "COMBO" or "STANDARD"
    return cookingGuideMode
end

local function SetCookingGuideMode(mode)
    cookingGuideMode = (mode == "COMBO") and "COMBO" or "STANDARD"
    if JimJimCharDB then JimJimCharDB.cookingGuideMode = cookingGuideMode end
end

local function IsComboStepDone(step, cookSkill, cookMax, knowsCook, fishSkill, fishMax, knowsFish)
    local isFish = (step.stepProf == "Fishing")
    local sk = isFish and fishSkill or cookSkill
    local mx = isFish and fishMax or cookMax
    local knows = isFish and knowsFish or knowsCook
    if not knows then return false end
    if step.reqMaxSkill then
        return mx >= step.reqMaxSkill
    end
    return sk >= (step.max or 0)
end

local function FindActiveComboStep(steps, cookSkill, cookMax, knowsCook, fishSkill, fishMax, knowsFish)
    if not steps or #steps == 0 then return nil, nil end
    for idx, step in ipairs(steps) do
        if not IsComboStepDone(step, cookSkill, cookMax, knowsCook, fishSkill, fishMax, knowsFish) then
            return step, idx
        end
    end
    return steps[#steps], #steps
end

local function FindActiveStep(steps, skill, maxSkill)
    if not steps or #steps == 0 then return nil, nil end
    maxSkill = maxSkill or 300
    -- Pass 1: Surface rank unlock books/quests as soon as skill >= step.min and cap < reqMaxSkill
    for idx, step in ipairs(steps) do
        if step.reqMaxSkill and skill >= step.min and maxSkill < step.reqMaxSkill then
            return step, idx
        end
    end
    -- Pass 2: First non-milestone step whose max exceeds current skill
    for idx, step in ipairs(steps) do
        if not step.reqMaxSkill and skill < step.max then
            return step, idx
        end
    end
    return steps[#steps], #steps
end

local function GetAdjustedCraftStep(step, curSkill, knowsProf)
    if not step then return 0, {}, false, 0 end
    local fullQty = tonumber(step.qty) or 1
    local fullMats = step.mats or {}
    -- Do not scale rank milestones, 1-off tools, unlearned professions, or steps not yet started
    if step.reqMaxSkill or fullQty <= 1 or (not knowsProf) or (not curSkill) or curSkill <= step.min then
        return fullQty, fullMats, false, step.min
    end
    -- Already past this bracket: keep full reference values for browsing
    if curSkill >= step.max then
        return fullQty, fullMats, false, step.min
    end
    local span = math.max(1, (step.max or step.min + 1) - (step.min or 0))
    local remPoints = math.max(1, (step.max or curSkill + 1) - curSkill)
    local remQty = math.max(remPoints, math.ceil(fullQty * (remPoints / span)))
    if remQty >= fullQty then
        return fullQty, fullMats, false, curSkill
    end
    local adjMats = {}
    for _, m in ipairs(fullMats) do
        local perCraft = (tonumber(m.qty) or 0) / math.max(1, fullQty)
        table.insert(adjMats, {
            id = m.id,
            name = m.name,
            qty = math.max(1, math.ceil(perCraft * remQty)),
        })
    end
    return remQty, adjMats, true, curSkill
end
ns.GetAdjustedCraftStep = GetAdjustedCraftStep

function ns:GetNextStepSuggestions()
    local suggestions = {}
    local learnedMap = {}
    for _, p in ipairs(GetMyProfessions()) do
        learnedMap[p.name] = true
        if GATHERING_GUIDES[p.name] then
            local step, idx = FindActiveStep(GATHERING_GUIDES[p.name], p.skill, p.maxSkill)
            if step and p.skill < 300 then
                table.insert(suggestions, {
                    profName = p.name, icon = p.icon, skill = p.skill, maxSkill = p.maxSkill,
                    isGather = true, stepIndex = idx, tip = GetStepTip(step),
                    title = string.format("Level %s: %s (%d-%d)", p.name, step.name, step.min, step.max),
                    detail = string.format("(%d / %d)  Zones: %s", p.skill, p.maxSkill, GetStepZones(step)),
                })
            end
        elseif CRAFTING_GUIDES[p.name] then
            local step, idx = FindActiveStep(CRAFTING_GUIDES[p.name], p.skill, p.maxSkill)
            if step and p.skill < 300 then
                local adjQty, adjMats, isPartial, startSkill = GetAdjustedCraftStep(step, p.skill, true)
                local rangeLabel = step.reqMaxSkill and string.format("Req %d", step.min) or string.format("%d-%d", startSkill, step.max)
                local actionLabel
                if step.reqMaxSkill then
                    actionLabel = "Unlock Rank"
                elseif isPartial then
                    actionLabel = string.format("Craft ~%dx left", adjQty)
                else
                    actionLabel = string.format("Craft ~%dx", adjQty)
                end
                table.insert(suggestions, {
                    profName = p.name, icon = p.icon, skill = p.skill, maxSkill = p.maxSkill,
                    isGather = false, stepIndex = idx, mats = adjMats, stepName = step.name,
                    title = string.format("Level %s: %s (%s)", p.name, step.name, rangeLabel),
                    detail = string.format("(%d / %d)  %s  •  %s", p.skill, p.maxSkill, actionLabel, GetFactionSource(step.source)),
                })
            end
        end
    end

    -- Lockpicking suggestion if Rogue and < 300
    local lp = GetLockpickingInfo()
    if lp.knows and lp.skill < 300 then
        local step, idx = FindActiveStep(LOCKPICKING_GUIDE, lp.skill, lp.maxSkill)
        if step then
            local sName = (IsHorde() and step.hordeName) or step.allianceName or step.name or ""
            table.insert(suggestions, {
                profName = "Lockpicking", icon = lp.icon, skill = lp.skill, maxSkill = lp.maxSkill,
                isGather = false, isLockpick = true, stepIndex = idx, tip = GetStepTip(step),
                title = string.format("Level Lockpicking: %s (%d-%d)", sName, step.min, step.max),
                detail = string.format("(%d / %d)  Zone: %s", lp.skill, lp.maxSkill, GetStepZones(step)),
            })
        end
    end

    -- Remind if secondary professions aren't learned yet
    for _, sec in ipairs({
        { name = "First Aid", isGather = false, icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice", desc = "Bandages & Healing Potions (doesn't use a primary profession slot!)" },
        { name = "Cooking",   isGather = false, icon = "Interface\\Icons\\INV_Misc_Food_15",           desc = "Basic Campfire Kit & food buffs (doesn't use a primary profession slot!)" },
        { name = "Fishing",   isGather = true,  icon = "Interface\\Icons\\Trade_Fishing",              desc = "Catch fish for Cooking & Alchemy (doesn't use a primary profession slot!)" },
    }) do
        if not learnedMap[sec.name] then
            table.insert(suggestions, {
                profName = sec.name, icon = sec.icon, skill = 0, maxSkill = 75,
                isGather = sec.isGather, unlearned = true,
                title = "Learn Secondary Profession: " .. sec.name,
                detail = sec.desc,
            })
        end
    end

    return suggestions
end

local function CreateProfessionIconCard(parent, width, height)
    local b = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate")
    b:SetSize(width, height)
    if ns.UI.CreateFramedIcon then
        b.iconFrame = ns.UI:CreateFramedIcon(b, 26)
        b.iconFrame:SetPoint("LEFT", 7, 0)
        b.iconTex = b.iconFrame.tex
    else
        b.iconTex = b:CreateTexture(nil, "ARTWORK")
        b.iconTex:SetSize(24, 24); b.iconTex:SetPoint("LEFT", 7, 0); b.iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    local anchor = b.iconFrame or b.iconTex
    b.title = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    b.title:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 8, -1); b.title:SetPoint("RIGHT", -6, 0); b.title:SetJustifyH("LEFT"); b.title:SetWordWrap(false)
    b.sub = b:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    b.sub:SetPoint("BOTTOMLEFT", anchor, "BOTTOMRIGHT", 8, 1); b.sub:SetPoint("RIGHT", -6, 0); b.sub:SetJustifyH("LEFT"); b.sub:SetWordWrap(false)
    return b
end

local function UpdateProfessionIconCard(card, profName, pInfo, isSelected)
    local iconPath = (pInfo and pInfo.icon) or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[profName]) or "Interface\\Icons\\INV_Misc_QuestionMark"
    local knows = (pInfo ~= nil)
    card.iconTex:SetTexture(iconPath)
    if card.iconTex.SetDesaturated then card.iconTex:SetDesaturated(not knows) end
    card.iconTex:SetAlpha(knows and 1 or 0.45)

    if isSelected then
        ns.UI:ApplyBackdrop(card, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8); card.title:SetTextColor(1, 0.85, 0.35)
    elseif knows then
        ns.UI:ApplyBackdrop(card, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8); card.title:SetTextColor(0.95, 0.95, 0.95)
    else
        ns.UI:ApplyBackdrop(card, { 0.08, 0.075, 0.065, 0.85 }, { 0.20, 0.17, 0.12, 0.8 }, 8); card.title:SetTextColor(0.55, 0.53, 0.48)
    end
    card.title:SetText(profName)
    if knows then
        card.sub:SetText(string.format("%d / %d", pInfo.skill, pInfo.maxSkill)); card.sub:SetTextColor(0.80, 0.76, 0.65)
    else
        card.sub:SetText("Not learned"); card.sub:SetTextColor(0.48, 0.46, 0.42)
    end
end

-- FLOATING FARMING SESSION TRACKER
local farming = { active = false, startTime = 0, elapsedBeforePause = 0, totalValue = 0, totalItems = 0, items = {} }
local farmFrame, farmTimerText, farmTotalText, farmGphText, farmStartBtn, farmScrollChild
local farmRowPool = {}

local function GetFarmElapsed()
    return farming.active and (farming.elapsedBeforePause + (GetTime() - farming.startTime)) or farming.elapsedBeforePause
end

local function FormatClock(sec)
    sec = math.floor(sec or 0)
    local h, m, s = math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60
    return h > 0 and string.format("%d:%02d:%02d", h, m, s) or string.format("%02d:%02d", m, s)
end

local function RefreshFarmingWindow()
    if not farmFrame or not farmFrame:IsShown() then return end
    local elapsed = GetFarmElapsed()
    farmTimerText:SetText(FormatClock(elapsed))
    farmTotalText:SetText(ns:FormatMoney(farming.totalValue))
    farmGphText:SetText(ns:FormatMoney(elapsed >= 5 and math.floor((farming.totalValue / elapsed) * 3600) or 0) .. "/hr")

    if farming.active then
        ns.UI:SetBackdropColors(farmStartBtn, { 0.35, 0.14, 0.12, 0.95 }, { 0.85, 0.35, 0.30, 0.95 }); farmStartBtn.txt:SetText("Stop Farming")
    else
        ns.UI:SetBackdropColors(farmStartBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }); farmStartBtn.txt:SetText(elapsed > 0 and "Resume" or "Start Farming")
    end

    local sorted = {}
    for _, entry in pairs(farming.items) do table.insert(sorted, entry) end
    table.sort(sorted, function(a, b) return (a.unitPrice * a.count) > (b.unitPrice * b.count) end)

    for _, r in ipairs(farmRowPool) do r:Hide() end
    local y = 0
    for i, entry in ipairs(sorted) do
        local row = farmRowPool[i]
        if not row then
            row = CreateFrame("Frame", nil, farmScrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(272, 24); ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
            farmRowPool[i] = row
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 6, 0)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0); row.name:SetWidth(160); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.val = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.val:SetPoint("RIGHT", -6, 0)
        end
        row.icon:SetTexture(entry.icon or SafeGetItemIcon(entry.itemID))
        row.name:SetText(entry.name .. " x" .. entry.count)
        row.val:SetText(ns:FormatMoney(entry.unitPrice * entry.count))
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 26; row:Show()
    end
    farmScrollChild:SetHeight(math.max(y, 1))
end

local function CreateFarmingWindow()
    if farmFrame then return farmFrame end
    local f = CreateFrame("Frame", "JimJimFarmingFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(310, 320); f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -24, -100)
    f:SetFrameStrata("MEDIUM"); f:SetToplevel(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetClampedToScreen(true); f:Hide()
    ns.UI:ApplyBackdrop(f, ns.UI.COLORS.bg, ns.UI.COLORS.border, 12)
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); local p, _, rp, x, y = self:GetPoint(); JimJimCharDB.farmingPos = { p, rp, x, y } end)
    if JimJimCharDB.farmingPos then local p = JimJimCharDB.farmingPos; f:ClearAllPoints(); f:SetPoint(p[1] or "TOPRIGHT", UIParent, p[2] or "TOPRIGHT", p[3] or -24, p[4] or -100) end

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormal"); title:SetPoint("TOPLEFT", 12, -10); title:SetText("|cffe6c052Farming Session|r")
    farmTimerText = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); farmTimerText:SetPoint("LEFT", title, "RIGHT", 10, 0)
    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton"); closeBtn:SetPoint("TOPRIGHT", -2, -2); closeBtn:SetScript("OnClick", function() f:Hide() end)

    local statBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    statBox:SetPoint("TOPLEFT", 10, -34); statBox:SetSize(290, 44); ns.UI:ApplyBackdrop(statBox, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local lbl1 = statBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); lbl1:SetPoint("TOPLEFT", 10, -6); lbl1:SetText("TOTAL VALUE")
    farmTotalText = statBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); farmTotalText:SetPoint("TOPLEFT", lbl1, "BOTTOMLEFT", 0, -2)
    local lbl2 = statBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); lbl2:SetPoint("TOPRIGHT", -10, -6); lbl2:SetText("EST. GOLD / HOUR")
    farmGphText = statBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); farmGphText:SetPoint("TOPRIGHT", lbl2, "BOTTOMRIGHT", 0, -2)

    local scrollFrame = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 10, -84); scrollFrame:SetPoint("BOTTOMRIGHT", -28, 38)
    farmScrollChild = CreateFrame("Frame", nil, scrollFrame); farmScrollChild:SetSize(272, 1); scrollFrame:SetScrollChild(farmScrollChild)

    farmStartBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    farmStartBtn:SetSize(110, 22); farmStartBtn:SetPoint("BOTTOMLEFT", 10, 10)
    ns.UI:ApplyBackdrop(farmStartBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    farmStartBtn.txt = farmStartBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); farmStartBtn.txt:SetPoint("CENTER")
    farmStartBtn:SetScript("OnClick", function()
        if farming.active then farming.elapsedBeforePause = GetFarmElapsed(); farming.active = false
        else farming.startTime = GetTime(); farming.active = true end
        RefreshFarmingWindow(); if gatheringView and gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
    end)

    local resetBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    resetBtn:SetSize(64, 22); resetBtn:SetPoint("BOTTOMRIGHT", -10, 10); ns.UI:ApplyBackdrop(resetBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local rt = resetBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rt:SetPoint("CENTER"); rt:SetText("Reset")
    resetBtn:SetScript("OnClick", function()
        farming.active = false; farming.elapsedBeforePause = 0; farming.totalValue = 0; farming.totalItems = 0; wipe(farming.items)
        RefreshFarmingWindow(); if gatheringView and gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
    end)

    f:SetScript("OnShow", RefreshFarmingWindow)
    f:SetScript("OnUpdate", function(self, elapsed)
        if not farming.active then return end
        self._tick = (self._tick or 0) + elapsed
        if self._tick >= 1 then self._tick = 0; RefreshFarmingWindow() end
    end)
    farmFrame = f
    if ns.RegisterFloatingWindow then
        ns:RegisterFloatingWindow(f, function(win)
            win:ClearAllPoints()
            win:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -24, -100)
        end)
    end
    return f
end

function ns:ToggleFarmingSession(forceStart)
    if not Professions._enabled then
        ns:Print("Professions module is disabled in Settings.")
        return
    end
    local f = CreateFarmingWindow()
    if forceStart and not farming.active then farming.startTime = GetTime(); farming.active = true; f:Show(); f:Raise()
    elseif f:IsShown() and not forceStart then f:Hide()
    else f:Show(); f:Raise() end
    if f:IsShown() and C_Timer and C_Timer.After then C_Timer.After(0, function() if f:IsShown() then f:Raise() end end) end
    RefreshFarmingWindow()
end

local GATHER_STEP_ICONS = {
    ["Mining"]    = { 2770, 2771, 2772, 3858, 10620, 12363 },
    ["Herbalism"] = { 2447, 2450, 3356, 3821, 8831, 8838, 13463 },
    ["Skinning"]  = { 2934, 2319, 4234, 4304, 8170 },
    ["Fishing"]   = { 6529, 6530, 16083, 6532, 19022, 13759 },
}
local LOCKPICK_STEP_ICONS = { 16882, 6354, 16883, 16884, 16885 }

-- "What you can gather" node tables with Classic skill-up thresholds (req / yellow / green / gray)
local GATHER_TOOLS = {
    ["Mining"]    = { id = 2901, name = "Mining Pick",    tip = "Find Minerals shows ore veins on your minimap (switch on in Spellbook; resets on death)." },
    ["Herbalism"] = { id = nil,  name = nil,              tip = "Find Herbs shows herbs on your minimap (switch on in Spellbook; resets on death)." },
    ["Skinning"]  = { id = 7005, name = "Skinning Knife", tip = "Max skinnable mob level is roughly Skill / 5 (up to Lv 60 at Skill 300)." },
    ["Fishing"]   = { id = 6256, name = "Fishing Pole",   isPole = true, tip = "Use Lures (+25 to +100) to avoid fish escaping in higher-level zones." },
}

local GATHER_NODES = {
    ["Mining"] = {
        { id = 2770,  name = "Copper Vein",             req = 1,   yellow = 25,  green = 50,  gray = 100, zones = "Elwynn, Dun Morogh, Durotar, Mulgore, Tirisfal, Darkshore" },
        { id = 2771,  name = "Tin Vein",                req = 65,  yellow = 90,  green = 115, gray = 165, zones = "Redridge, Wetlands, Hillsbrad, Barrens, Ashenvale, Thousand Needles" },
        { id = 3340,  name = "Incendicite Mineral Vein",req = 65,  yellow = 90,  green = 115, gray = 165, zones = "Wetlands (Thelgen Rock cave)" },
        { id = 2775,  name = "Silver Vein",             req = 75,  yellow = 100, green = 125, gray = 175, zones = "Rare spawn replacing Tin Veins" },
        { id = 4278,  name = "Lesser Bloodstone",       req = 75,  yellow = 100, green = 125, gray = 175, zones = "Arathi Highlands (Hammerfall cave)" },
        { id = 2772,  name = "Iron Deposit",            req = 125, yellow = 150, green = 175, gray = 225, zones = "Arathi Highlands, Desolace, Thousand Needles, Badlands, STV" },
        { id = 5833,  name = "Indurium Mineral Vein",   req = 150, yellow = 175, green = 200, gray = 250, zones = "Uldaman / Badlands" },
        { id = 2776,  name = "Gold Vein",               req = 155, yellow = 180, green = 205, gray = 255, zones = "Rare spawn replacing Iron Deposits" },
        { id = 3858,  name = "Mithril Deposit",         req = 175, yellow = 200, green = 225, gray = 275, zones = "Badlands, Hinterlands, Tanaris, Felwood, Searing Gorge, Blasted Lands" },
        { id = 7911,  name = "Truesilver Deposit",      req = 230, yellow = 255, green = 280, gray = 330, zones = "Rare spawn replacing Mithril & Small Thorium" },
        { id = 11370, name = "Dark Iron Deposit",       req = 230, yellow = 255, green = 280, gray = 330, zones = "Searing Gorge, Burning Steppes, Blackrock Depths" },
        { id = 10620, name = "Small Thorium Vein",      req = 245, yellow = 270, green = 295, gray = 345, zones = "Un'Goro Crater, Felwood, Blasted Lands, WPL, Burning Steppes" },
        { id = 12363, name = "Rich Thorium Vein",       req = 275, yellow = 300, green = 325, gray = 375, zones = "Eastern Plaguelands, Winterspring, Silithus, Un'Goro Crater" },
    },
    ["Herbalism"] = {
        { id = 2447,  name = "Peacebloom",         req = 1,   yellow = 25,  green = 50,  gray = 100, zones = "Starter zones" },
        { id = 765,   name = "Silverleaf",         req = 1,   yellow = 25,  green = 50,  gray = 100, zones = "Starter zones" },
        { id = 2449,  name = "Earthroot",          req = 15,  yellow = 40,  green = 65,  gray = 115, zones = "Starter zones, Westfall, Loch Modan, Silverpine" },
        { id = 785,   name = "Mageroyal",          req = 50,  yellow = 75,  green = 100, gray = 150, zones = "Westfall, Barrens, Silverpine, Darkshore, Hillsbrad" },
        { id = 2450,  name = "Briarthorn",         req = 70,  yellow = 95,  green = 120, gray = 170, zones = "Barrens, Duskwood, Redridge, Hillsbrad, Ashenvale" },
        { id = 3820,  name = "Stranglekelp",       req = 85,  yellow = 110, green = 135, gray = 185, zones = "Coastal waters (Darkshore, Westfall, Wetlands, STV)" },
        { id = 2453,  name = "Bruiseweed",         req = 100, yellow = 125, green = 150, gray = 200, zones = "Hillsbrad, Ashenvale, Barrens, Stonetalon, Redridge" },
        { id = 3355,  name = "Wild Steelbloom",    req = 115, yellow = 140, green = 165, gray = 215, zones = "Arathi, Stranglethorn, Stonetalon, Thousand Needles" },
        { id = 3369,  name = "Grave Moss",         req = 120, yellow = 145, green = 170, gray = 220, zones = "Graveyards (Duskwood, Wetlands, Desolace, Arathi)" },
        { id = 3356,  name = "Kingsblood",         req = 125, yellow = 150, green = 175, gray = 225, zones = "Hillsbrad, Arathi, STV, Ashenvale, Wetlands, Desolace" },
        { id = 3357,  name = "Liferoot",           req = 150, yellow = 175, green = 200, gray = 250, zones = "Near water in Wetlands, Hillsbrad, STV, Dustwallow" },
        { id = 3818,  name = "Fadeleaf",           req = 160, yellow = 185, green = 210, gray = 260, zones = "Swamp of Sorrows, Arathi, STV, Hinterlands" },
        { id = 3821,  name = "Goldthorn",          req = 170, yellow = 195, green = 220, gray = 270, zones = "Arathi, Dustwallow, STV, Feralas, Hinterlands, Swamp of Sorrows" },
        { id = 3358,  name = "Khadgar's Whisker",  req = 185, yellow = 210, green = 235, gray = 285, zones = "Swamp of Sorrows, Hinterlands, STV, Feralas, Arathi" },
        { id = 3819,  name = "Wintersbite",        req = 195, yellow = 220, green = 245, gray = 295, zones = "Alterac Mountains" },
        { id = 4625,  name = "Firebloom",          req = 205, yellow = 230, green = 255, gray = 305, zones = "Tanaris, Badlands, Searing Gorge, Blasted Lands" },
        { id = 8831,  name = "Purple Lotus",       req = 210, yellow = 235, green = 260, gray = 310, zones = "Hinterlands, Azshara, Feralas, Tanaris, Ashenvale" },
        { id = 8836,  name = "Arthas' Tears",      req = 220, yellow = 245, green = 270, gray = 320, zones = "Western & Eastern Plaguelands, Felwood" },
        { id = 8838,  name = "Sungrass",           req = 230, yellow = 255, green = 280, gray = 330, zones = "Hinterlands, Feralas, Felwood, Un'Goro, Azshara" },
        { id = 8839,  name = "Blindweed",          req = 235, yellow = 260, green = 285, gray = 335, zones = "Swamp of Sorrows, Un'Goro Crater" },
        { id = 8845,  name = "Ghost Mushroom",     req = 245, yellow = 270, green = 295, gray = 345, zones = "Caves in Hinterlands, Maraudon, Dire Maul" },
        { id = 8846,  name = "Gromsblood",         req = 250, yellow = 275, green = 300, gray = 350, zones = "Felwood, Blasted Lands, Desolace, Ashenvale" },
        { id = 13464, name = "Golden Sansam",      req = 260, yellow = 285, green = 310, gray = 360, zones = "Azshara, Un'Goro, Felwood, Hinterlands, Feralas" },
        { id = 13463, name = "Dreamfoil",          req = 270, yellow = 295, green = 320, gray = 370, zones = "Un'Goro, Azshara, Burning Steppes, EPL, Felwood" },
        { id = 13465, name = "Mountain Silversage",req = 280, yellow = 305, green = 330, gray = 380, zones = "Winterspring, Azshara, Felwood, EPL, Un'Goro, Burning Steppes" },
        { id = 13466, name = "Plaguebloom",        req = 285, yellow = 310, green = 335, gray = 385, zones = "Eastern & Western Plaguelands, Felwood" },
        { id = 13467, name = "Icecap",             req = 290, yellow = 315, green = 340, gray = 390, zones = "Winterspring" },
        { id = 13468, name = "Black Lotus",        req = 300, yellow = 325, green = 350, gray = 400, zones = "EPL, Winterspring, Silithus, Burning Steppes" },
    },
    ["Skinning"] = {
        { id = 2934,  name = "Ruined / Light Leather", req = 1,   yellow = 50,  green = 75,  gray = 110, zones = "Level 1-18 beasts (Starter zones, Westfall, Barrens, Loch Modan)" },
        { id = 2319,  name = "Medium Leather",         req = 75,  yellow = 115, green = 140, gray = 175, zones = "Level 18-30 beasts (Wetlands, Duskwood, Hillsbrad, Thousand Needles)" },
        { id = 4234,  name = "Heavy Leather",          req = 125, yellow = 165, green = 195, gray = 230, zones = "Level 30-42 beasts (STV, Arathi, Desolace, Dustwallow, Badlands)" },
        { id = 4304,  name = "Thick Leather",          req = 175, yellow = 215, green = 245, gray = 280, zones = "Level 42-50 beasts (Feralas, Hinterlands, Tanaris, Searing Gorge)" },
        { id = 8170,  name = "Rugged Leather",         req = 225, yellow = 265, green = 290, gray = 325, zones = "Level 50-58 beasts (Un'Goro, Felwood, Winterspring, WPL, EPL)" },
        { id = 15417, name = "Devilsaur Leather",      req = 275, yellow = 295, green = 310, gray = 330, zones = "Level 55+ Elites (Un'Goro Devilsaurs, Winterspring Chimaeras)" },
        { id = 17012, name = "Core / Boss Hides",      req = 300, yellow = 310, green = 315, gray = 330, zones = "Raid beasts (Molten Core, Onyxia, ZG; +Skinning gear helps)" },
    },
    ["Fishing"] = {
        { id = 6291,  name = "Starter Waters",         req = 1,   yellow = 50,  green = 75,  gray = 100, zones = "Elwynn, Dun Morogh, Teldrassil, Durotar, Mulgore, Tirisfal" },
        { id = 6289,  name = "Capital & Low Zones",    req = 50,  yellow = 100, green = 135, gray = 175, zones = "Stormwind, Ironforge, Darnassus, Orgrimmar, Barrens, Westfall" },
        { id = 6358,  name = "Coastal / Mid Waters",   req = 100, yellow = 150, green = 185, gray = 225, zones = "Darkshore, Wetlands, Hillsbrad, Ashenvale, Loch Modan" },
        { id = 8365,  name = "Dustwallow & STV",       req = 150, yellow = 200, green = 235, gray = 275, zones = "Dustwallow Marsh, Stranglethorn Vale, Desolace, Arathi" },
        { id = 13759, name = "High-Level Inland",      req = 225, yellow = 265, green = 290, gray = 325, zones = "Felwood, Feralas, Un'Goro Crater, Tanaris, Hinterlands" },
        { id = 13888, name = "End-Game Coasts",        req = 275, yellow = 300, green = 325, gray = 360, zones = "Azshara, Winterspring, Eastern Plaguelands (use Bright Baubles!)" },
    },
}

local function GetNodeSkillColor(skill, node)
    if skill < node.req then return 0.92, 0.28, 0.26, "|cffff4a44" end
    if skill < node.yellow then return 1.0, 0.52, 0.18, "|cffff852e" end
    if skill < node.green then return 1.0, 0.88, 0.25, "|cffffe040" end
    if skill < node.gray then return 0.30, 0.85, 0.36, "|cff4cd95c" end
    return 0.55, 0.55, 0.55, "|cff8c8c8c"
end

local function PlayerHasGatherTool(toolInfo)
    if not toolInfo then return true end
    if toolInfo.isPole then
        local mh = GetInventoryItemID and GetInventoryItemID("player", 16)
        if mh then
            local nm, _, _, _, _, _, sub = ns:SafeGetItemInfo(mh)
            if (sub and string.lower(sub):find("fishing", 1, true)) or (nm and string.lower(nm):find("fishing pole", 1, true)) then
                return true
            end
        end
        if C_Container and C_Container.GetContainerNumSlots then
            for bag = 0, (NUM_BAG_SLOTS or 4) do
                for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
                    local info = C_Container.GetContainerItemInfo(bag, slot)
                    if info and info.itemID then
                        local nm, _, _, _, _, _, sub = ns:SafeGetItemInfo(info.itemID)
                        if (sub and string.lower(sub):find("fishing", 1, true)) or (nm and string.lower(nm):find("fishing pole", 1, true)) then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end
    if not toolInfo.id then return true end
    return (ns:SafeGetItemCount(toolInfo.id, false) or 0) > 0
end

local favCraftRows = {}
local favShowAllProfs = false

local function SetTrainerButtonFlash(btn, shouldFlash)
    if not btn then return end
    btn._shouldFlash = shouldFlash and true or false
    if btn._shouldFlash then
        if not btn._flashGlow then
            local glow = btn:CreateTexture(nil, "OVERLAY")
            glow:SetPoint("TOPLEFT", 2, -2)
            glow:SetPoint("BOTTOMRIGHT", -2, 2)
            glow:SetColorTexture(1.0, 0.82, 0.14, 1.0)
            glow:SetBlendMode("ADD")
            glow:SetAlpha(0.08)

            local ag = glow:CreateAnimationGroup()
            ag:SetLooping("BOUNCE")
            local a = ag:CreateAnimation("Alpha")
            a:SetFromAlpha(0.08)
            a:SetToAlpha(0.55)
            a:SetDuration(0.60)
            a:SetSmoothing("IN_OUT")

            btn._flashGlow = glow
            btn._flashAnim = ag
            btn:HookScript("OnShow", function(self)
                if self._shouldFlash and self._flashGlow and self._flashAnim then
                    self._flashGlow:Show()
                    if not self._flashAnim:IsPlaying() then
                        self._flashAnim:Play()
                    end
                end
            end)
        end
        btn._flashGlow:Show()
        if not btn._flashAnim:IsPlaying() then
            btn._flashAnim:Play()
        end
    else
        if btn._flashAnim and btn._flashAnim:IsPlaying() then
            btn._flashAnim:Stop()
        end
        if btn._flashGlow then
            btn._flashGlow:Hide()
        end
    end
end

local function RefreshCraftingView()
    if not craftingView or not craftingView:IsShown() then return end
    local mySkillMap = {}
    for _, p in ipairs(GetMyProfessions()) do mySkillMap[p.name] = p end

    if not selectedCraftProf or not CRAFTING_GUIDES[selectedCraftProf] then
        for _, pname in ipairs(CRAFTING_ORDER) do if mySkillMap[pname] then selectedCraftProf = pname; break end end
        selectedCraftProf = selectedCraftProf or "Engineering"
    end

    for i, pname in ipairs(CRAFTING_ORDER) do
        local card = craftingView.profBtns[i]
        UpdateProfessionIconCard(card, pname, mySkillMap[pname], selectedCraftProf == pname)
        card:SetScript("OnClick", function() selectedCraftProf = pname; selectedStepIndex = nil; RefreshCraftingView() end)
    end

    local isCookCombo = (selectedCraftProf == "Cooking" and GetCookingGuideMode() == "COMBO")
    local steps = isCookCombo and COOKING_FISHING_COMBO_GUIDE or (CRAFTING_GUIDES[selectedCraftProf] or {})
    local pInfo = mySkillMap[selectedCraftProf]
    local knowsProf = (pInfo ~= nil)
    local curSkill = pInfo and pInfo.skill or 0
    local curMax = pInfo and pInfo.maxSkill or 300

    local fishInfo = mySkillMap["Fishing"]
    local knowsFish = (fishInfo ~= nil)
    local fishSkill = fishInfo and fishInfo.skill or 0
    local fishMax = fishInfo and fishInfo.maxSkill or 300

    local activeStep, activeIdx
    if isCookCombo then
        activeStep, activeIdx = FindActiveComboStep(steps, curSkill, curMax, knowsProf, fishSkill, fishMax, knowsFish)
    else
        activeStep, activeIdx = FindActiveStep(steps, curSkill, curMax)
    end
    if not selectedStepIndex or not steps[selectedStepIndex] then selectedStepIndex = activeIdx or 1 end
    local displayStep = steps[selectedStepIndex] or activeStep

    local profIconStr = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon((ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[selectedCraftProf]) or 134400, 16) or ""
    local fishIconStr = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon((ns.UI.PROF_ICONS and ns.UI.PROF_ICONS["Fishing"]) or 134400, 14) or ""
    local rankAlert = ns.Trainers and ns.Trainers:GetNextRankAlert(selectedCraftProf, curSkill, curMax, knowsProf) or nil
    local hint
    if rankAlert then
        hint = "|cffe6c052" .. rankAlert .. " -> Click Trainers|r"
    elseif isCookCombo then
        hint = "|cff44ddffFishing + Cooking 1-300 Combo|r"
    elseif knowsProf then
        hint = "|cff44dd66Use 'Open Prof' button to craft|r"
    else
        hint = "|cff888888(" .. selectedCraftProf .. " not learned)|r"
    end
    if isCookCombo then
        craftingView.headerTitle:SetText(string.format("%s Cooking |cffaaaaaa(%d/%d)|r  +  %s Fishing |cffaaaaaa(%d/%d)|r   •   %s",
            profIconStr, curSkill, curMax, fishIconStr, fishSkill, fishMax, hint))
    else
        craftingView.headerTitle:SetText(string.format("%s %s   |cffaaaaaa(%d / %d)|r   •   %s", profIconStr, selectedCraftProf, curSkill, curMax, hint))
    end

    -- Show/hide Cooking guide switcher ([Standard] | [With Fishing]) only when Cooking is selected
    if craftingView.cookStdBtn and craftingView.cookComboBtn then
        local showCookToggle = (selectedCraftProf == "Cooking")
        craftingView.cookStdBtn:SetShown(showCookToggle)
        craftingView.cookComboBtn:SetShown(showCookToggle)
        if showCookToggle then
            local cMode = GetCookingGuideMode()
            if cMode == "COMBO" then
                ns.UI:SetBackdropColors(craftingView.cookStdBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                craftingView.cookStdBtn.txt:SetTextColor(0.80, 0.80, 0.80)
                ns.UI:SetBackdropColors(craftingView.cookComboBtn, { 0.10, 0.24, 0.30, 0.96 }, { 0.30, 0.82, 0.98, 0.98 })
                craftingView.cookComboBtn.txt:SetTextColor(0.45, 0.92, 1.0)
            else
                ns.UI:SetBackdropColors(craftingView.cookStdBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold)
                craftingView.cookStdBtn.txt:SetTextColor(1, 0.88, 0.4)
                ns.UI:SetBackdropColors(craftingView.cookComboBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                craftingView.cookComboBtn.txt:SetTextColor(0.80, 0.80, 0.80)
            end
        end
    end

    if craftingView.guideTabBtn and craftingView.favTabBtn and craftingView.trainersTabBtn then
        local allFavs = ns.GetFavoriteRecipes and ns:GetFavoriteRecipes() or {}
        local profFavs = ns.GetFavoriteRecipes and ns:GetFavoriteRecipes(selectedCraftProf) or {}
        local favCount = favShowAllProfs and #allFavs or #profFavs
        craftingView.favTabBtn.txt:SetText(favCount > 0 and string.format("Favorites (%d)", favCount) or "Favorites")

        local function StyleInnerBtn(b, active, alertGold)
            if active then
                ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
                b.txt:SetTextColor(1, 0.88, 0.4)
            elseif alertGold then
                ns.UI:SetBackdropColors(b, { 0.24, 0.18, 0.06, 0.95 }, ns.UI.COLORS.gold)
                b.txt:SetTextColor(1, 0.88, 0.35)
            else
                ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                b.txt:SetTextColor(0.82, 0.82, 0.82)
            end
        end
        StyleInnerBtn(craftingView.guideTabBtn, craftInnerTab == "GUIDE", false)
        StyleInnerBtn(craftingView.favTabBtn, craftInnerTab == "FAVORITES", false)
        StyleInnerBtn(craftingView.trainersTabBtn, craftInnerTab == "TRAINERS", rankAlert ~= nil)
        craftingView.trainersTabBtn.txt:SetText((craftInnerTab ~= "TRAINERS" and rankAlert) and "Trainers (!)" or "Trainers")
        SetTrainerButtonFlash(craftingView.trainersTabBtn, knowsProf and (rankAlert ~= nil) and (craftInnerTab ~= "TRAINERS"))
    end

    if craftingView.openProfBtn then
        if knowsProf then
            craftingView.openProfBtn._profName = selectedCraftProf
            craftingView.openProfBtn.txt:SetText("Open " .. selectedCraftProf)
            craftingView.openProfBtn:Show()
        else
            craftingView.openProfBtn:Hide()
        end
    end
    if craftingView.costBtn then
        craftingView.costBtn:SetScript("OnClick", function()
            if ns.OpenLegacyPoints then ns:OpenLegacyPoints(selectedCraftProf) end
        end)
    end

    if displayStep then
        local isFishStep = (displayStep.stepProf == "Fishing")
        local stepSkill = isFishStep and fishSkill or curSkill
        local stepKnows = isFishStep and knowsFish or knowsProf
        local adjQty, adjMats, isPartial, startSkill = GetAdjustedCraftStep(displayStep, stepSkill, stepKnows)
        local profTag = isCookCombo and (isFishStep and "|cff44ddff[Fish]|r " or "|cffe6c052[Cook]|r ") or ""
        local stepRangeText = displayStep.reqMaxSkill and string.format("Milestone %d", displayStep.min) or string.format("Step %d-%d", startSkill, displayStep.max)
        local qtyLabel = ""
        if not isFishStep then
            qtyLabel = isPartial and string.format(" ~x%d left |cff888888(full: %d)|r", adjQty, displayStep.qty) or string.format(" x%d", adjQty)
        end
        craftingView.stepTitle:SetText(string.format("%s%s: |cffe6c052%s|r%s   |cff888888(%s)|r", profTag, stepRangeText, displayStep.name, qtyLabel, GetStepSourceText(displayStep)))
        local matParts = {}
        for _, m in ipairs(adjMats or {}) do
            local have = SafeGetItemCount(m.id)
            local mIcon = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon(SafeGetItemIcon(m.id), 14) or ""
            local isVend = ns.VENDOR_BUY_PRICES and ns.VENDOR_BUY_PRICES[m.id] ~= nil
            local vendTag = isVend and " |cff44ddff[Vendor]|r" or ""
            table.insert(matParts, string.format("%s %s%s %d/%d|r%s", mIcon, have >= m.qty and "|cff44dd66" or "|cffffffff", m.name, have, m.qty, vendTag))
        end
        local stepTip = GetStepTip(displayStep)
        if isCookCombo and stepTip ~= "" then
            local matSummary = (#matParts > 0) and ("   |cffaaaaaa•|r  " .. table.concat(matParts, " • ")) or ""
            craftingView.matsText:SetText("|cffcccccc" .. stepTip .. "|r" .. matSummary)
        else
            craftingView.matsText:SetText(#matParts > 0 and ("Materials (bags+bank):  " .. table.concat(matParts, "   •   ")) or "Materials:  |cff888888None (Quest / Milestone)|r")
        end
        craftingView.shopBtn:SetShown(adjMats and #adjMats > 0)
        craftingView.shopBtn:SetScript("OnClick", function()
            if ns.TrackItemsBatch then
                ns:TrackItemsBatch(adjMats, displayStep.name)
            elseif ns.TrackItem then
                for _, m in ipairs(adjMats or {}) do ns:TrackItem(m.id, m.qty, displayStep.name) end
            end
        end)
    end

    local showTrainers = (craftInnerTab == "TRAINERS") and (craftingView.trainersPanel ~= nil)
    local showFavs = (craftInnerTab == "FAVORITES") and (craftingView.favPanel ~= nil)
    local showGuide = (not showTrainers) and (not showFavs)

    if craftingView.banner then craftingView.banner:SetShown(showGuide) end
    if craftingView.guideScroll then craftingView.guideScroll:SetShown(showGuide) end
    if craftingView.favPanel then craftingView.favPanel:SetShown(showFavs) end
    if craftingView.trainersPanel then craftingView.trainersPanel:SetShown(showTrainers) end

    if showTrainers then
        craftingView.trainersPanel:Render(selectedCraftProf, curSkill, curMax, knowsProf)
        return
    end

    if showFavs then
        local fp = craftingView.favPanel
        local favList = ns.GetFavoriteRecipes and ns:GetFavoriteRecipes(favShowAllProfs and "ALL" or selectedCraftProf) or {}
        if fp.scopeBtn then
            fp.scopeBtn.txt:SetText(favShowAllProfs and "Showing: All Professions" or ("Showing: " .. selectedCraftProf))
        end
        for _, r in ipairs(favCraftRows) do r:Hide() end
        fp.emptyLbl:SetShown(#favList == 0)
        if #favList == 0 then
            fp.emptyLbl:SetText("No favorite recipes saved" .. (favShowAllProfs and " yet." or (" for " .. selectedCraftProf .. ".")) .. "\nClick the star (*) on any recipe in Crafting, Codex, or Gold to save it here.")
        end
        local fy = 0
        for i, rec in ipairs(favList) do
            local r = favCraftRows[i]
            if not r then
                r = CreateFrame("Frame", nil, fp.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                r:SetSize(830, 44)
                ns.UI:ApplyBackdrop(r, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
                r.iconHolder = ns.UI:CreateFramedIcon(r, 28)
                r.iconHolder:SetPoint("LEFT", 8, 0)
                r.title = r:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
                r.title:SetPoint("TOPLEFT", r.iconHolder, "TOPRIGHT", 8, 1)
                r.title:SetWidth(500); r.title:SetJustifyH("LEFT"); r.title:SetWordWrap(false)
                r.mats = r:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
                r.mats:SetPoint("BOTTOMLEFT", r.iconHolder, "BOTTOMRIGHT", 8, -1)
                r.mats:SetWidth(540); r.mats:SetJustifyH("LEFT"); r.mats:SetWordWrap(false)

                r.unstarBtn = CreateFrame("Button", nil, r, BackdropTemplateMixin and "BackdropTemplate")
                r.unstarBtn:SetSize(24, 24); r.unstarBtn:SetPoint("RIGHT", -8, 0)
                ns.UI:ApplyBackdrop(r.unstarBtn, { 0.28, 0.21, 0.08, 0.95 }, ns.UI.COLORS.gold, 6)
                r.unstarBtn.txt = r.unstarBtn:CreateFontString(nil, "ARTWORK", "GameFontNormal")
                r.unstarBtn.txt:SetPoint("CENTER"); r.unstarBtn.txt:SetText("|cffffd700*|r")

                r.openBtn = CreateFrame("Button", nil, r, BackdropTemplateMixin and "BackdropTemplate")
                r.openBtn:SetSize(74, 24); r.openBtn:SetPoint("RIGHT", r.unstarBtn, "LEFT", -6, 0)
                ns.UI:ApplyBackdrop(r.openBtn, { 0.14, 0.22, 0.32, 0.95 }, { 0.35, 0.60, 0.92, 0.95 }, 6)
                local obt = r.openBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); obt:SetPoint("CENTER"); obt:SetText("Open Prof")

                r.shopBtn = CreateFrame("Button", nil, r, BackdropTemplateMixin and "BackdropTemplate")
                r.shopBtn:SetSize(92, 24); r.shopBtn:SetPoint("RIGHT", r.openBtn, "LEFT", -6, 0)
                ns.UI:ApplyBackdrop(r.shopBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
                local sbt = r.shopBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); sbt:SetPoint("CENTER"); sbt:SetText("Shopping List")

                favCraftRows[i] = r
            end
            local firstID = rec.mats and rec.mats[1] and rec.mats[1].id
            local favIcon = (ns.GetRecipeIcon and ns:GetRecipeIcon(rec.name, rec.prof, rec.itemID, firstID))
                or rec.icon
                or (firstID and SafeGetItemIcon(firstID))
                or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[rec.prof])
                or 134400
            r.iconHolder.tex:SetTexture(favIcon)
            r.title:SetText(string.format("|cffe6c052%s|r   |cff888888(%s)|r", rec.name, rec.prof or ""))
            local mp = {}
            for _, m in ipairs(rec.mats or {}) do
                local have = m.id and SafeGetItemCount(m.id) or 0
                table.insert(mp, string.format("%s%s %d/%d|r", have >= (m.qty or 1) and "|cff44dd66" or "|cffcccccc", m.name or ("Item #" .. tostring(m.id)), have, m.qty or 1))
            end
            r.mats:SetText(#mp > 0 and table.concat(mp, "  •  ") or (rec.source ~= "" and rec.source or "No material breakdown stored"))
            r.shopBtn:SetShown(rec.mats and #rec.mats > 0)
            r.shopBtn:SetScript("OnClick", function()
                if ns.TrackItemsBatch then ns:TrackItemsBatch(rec.mats, rec.name) end
            end)
            r.openBtn._profName = rec.prof
            r.openBtn._recipeID = rec.recipeID
            if ns.BindProfessionOpenOverlay then ns:BindProfessionOpenOverlay(r.openBtn) end
            r.openBtn:SetScript("OnClick", function()
                if ns.OpenProfessionWindow then ns:OpenProfessionWindow(rec.prof, rec.recipeID) end
            end)
            r.unstarBtn:SetScript("OnClick", function()
                if ns.ToggleFavoriteRecipe then ns:ToggleFavoriteRecipe(rec) end
                RefreshCraftingView()
            end)
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -fy)
            fy = fy + 48; r:Show()
        end
        fp.scrollChild:SetHeight(math.max(fy, 1))
        return
    end

    for _, r in ipairs(craftStepRows) do r:Hide() end
    local y = 0
    for i, step in ipairs(steps) do
        local row = craftStepRows[i]
        if not row then
            -- Normal Button frame so scrolling/filtering/selecting steps is 100% combat-safe
            row = CreateFrame("Button", nil, craftingView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 36)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            craftStepRows[i] = row
            row.iconHolder = ns.UI:CreateFramedIcon(row, 26)
            row.iconHolder:SetPoint("LEFT", 8, 0)
            row.range = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.range:SetPoint("LEFT", row.iconHolder, "RIGHT", 8, 0); row.range:SetWidth(65); row.range:SetJustifyH("LEFT")
            row.title = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.title:SetPoint("LEFT", row.range, "RIGHT", 6, 0); row.title:SetWidth(320); row.title:SetJustifyH("LEFT"); row.title:SetWordWrap(false)
            row.favBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
            row.favBtn:SetSize(22, 22); row.favBtn:SetPoint("RIGHT", -6, 0)
            ns.UI:ApplyBackdrop(row.favBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 5)
            row.favBtn.txt = row.favBtn:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            row.favBtn.txt:SetPoint("CENTER"); row.favBtn.txt:SetText("*")
            row.favBtn:SetScript("OnClick", function(self)
                if self._favEntry and ns.ToggleFavoriteRecipe then
                    ns:ToggleFavoriteRecipe(self._favEntry)
                    RefreshCraftingView()
                end
            end)
            row.favBtn:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_LEFT")
                GameTooltip:SetText(self._isFav and "Remove from Favorites" or "Add to Favorites", 1, 0.85, 0.35)
                GameTooltip:Show()
            end)
            row.favBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
            row.source = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.source:SetPoint("LEFT", row.title, "RIGHT", 8, 0); row.source:SetPoint("RIGHT", row.favBtn, "LEFT", -8, 0); row.source:SetJustifyH("RIGHT"); row.source:SetWordWrap(false)
            row:SetScript("OnClick", function(self)
                if self._stepIdx then selectedStepIndex = self._stepIdx; RefreshCraftingView() end
            end)
            row:SetScript("OnEnter", function(self)
                local st = self._step
                if not st then return end
                local rQty = self._adjQty or st.qty
                local rMats = self._adjMats or st.mats or {}
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                local ttTitle
                if st.stepProf == "Fishing" then
                    ttTitle = string.format("[Fishing %d-%d] %s", st.min, st.max, st.name)
                elseif self._isPartial then
                    ttTitle = string.format("%s ~x%d left (full %d-%d: x%d)", st.name, rQty, st.min, st.max, st.qty)
                else
                    ttTitle = st.name .. " x" .. rQty
                end
                GameTooltip:SetText(ttTitle, 1, 0.85, 0.35)
                GameTooltip:AddLine("Source: " .. GetStepSourceText(st), 0.7, 0.85, 1.0, true)
                local stTip = GetStepTip(st)
                if stTip ~= "" then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine(stTip, 0.92, 0.92, 0.85, true)
                end
                if #rMats > 0 then GameTooltip:AddLine(" ") end
                for _, m in ipairs(rMats) do
                    local mIc = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon(SafeGetItemIcon(m.id), 14) or ""
                    local have = SafeGetItemCount(m.id)
                    local needMore = math.max(0, (m.qty or 1) - have)
                    local pInfo = ns.GetReagentPriceBreakdown and ns:GetReagentPriceBreakdown(m.id, "market") or nil
                    local extra = ""
                    if pInfo and pInfo.isVendor then
                        extra = "  |cff44ddff[VENDOR: " .. ns:FormatMoney(pInfo.vendorPrice) .. " ea"
                        if pInfo.ahPrice and pInfo.ahPrice > pInfo.vendorPrice then
                            extra = extra .. " vs AH " .. ns:FormatMoney(pInfo.ahPrice) .. " - DO NOT BUY ON AH!]|r"
                        elseif pInfo.ahPrice then
                            extra = extra .. " | AH " .. ns:FormatMoney(pInfo.ahPrice) .. "]|r"
                        else
                            extra = extra .. " - Buy from trade vendor]|r"
                        end
                    elseif pInfo and pInfo.limitedVendorPrice then
                        extra = "  |cff88ccaa(Limited vendor stock: " .. ns:FormatMoney(pInfo.limitedVendorPrice) .. ")|r"
                    end
                    local countClr = (needMore == 0) and "|cff44dd66" or "|cffffffff"
                    GameTooltip:AddLine(string.format("  %s %s%s x%d|r  (Have %d%s)%s",
                        mIc, countClr, m.name, m.qty, have, needMore > 0 and (", need " .. needMore) or " - Ready!", extra), 0.9, 0.9, 0.9)
                end
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Click: Select step & materials", 0.8, 0.8, 0.8)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end

        local isFishStep = (step.stepProf == "Fishing")
        local stepSkill = isFishStep and fishSkill or curSkill
        local stepMax = isFishStep and fishMax or curMax
        local stepKnows = isFishStep and knowsFish or knowsProf
        local adjQty, adjMats, isPartial = GetAdjustedCraftStep(step, stepSkill, stepKnows)
        row._stepIdx = i
        row._step = step
        row._adjQty = adjQty
        row._adjMats = adjMats
        row._isPartial = isPartial
        local firstMatID = step.mats and step.mats[1] and step.mats[1].id
        local fallbackIcon = (isFishStep and ns.UI.PROF_ICONS and ns.UI.PROF_ICONS["Fishing"]) or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[selectedCraftProf]) or 134400
        local stepIcon
        if isFishStep then
            stepIcon = (firstMatID and SafeGetItemIcon(firstMatID)) or fallbackIcon
        else
            stepIcon = (ns.GetRecipeIcon and ns:GetRecipeIcon(step.name, step.stepProf or selectedCraftProf, step.itemID, firstMatID))
                or (firstMatID and SafeGetItemIcon(firstMatID))
                or fallbackIcon
        end
        row.iconHolder.tex:SetTexture(stepIcon)

        local isSelected = (i == selectedStepIndex)
        local isDone, isCurrent
        if isCookCombo then
            isDone = IsComboStepDone(step, curSkill, curMax, knowsProf, fishSkill, fishMax, knowsFish)
            isCurrent = (i == activeIdx)
        elseif step.reqMaxSkill then
            isDone = (pInfo ~= nil and curMax >= step.reqMaxSkill)
            isCurrent = (pInfo ~= nil and curSkill >= step.min and curMax < step.reqMaxSkill) or (i == activeIdx)
        else
            isDone = (pInfo ~= nil and curSkill >= step.max)
            isCurrent = (i == activeIdx) or (pInfo ~= nil and curSkill >= step.min and curSkill < step.max)
        end
        ns.UI:SetBackdropColors(row, isSelected and ns.UI.COLORS.active or ns.UI.COLORS.card, isSelected and ns.UI.COLORS.gold or (isFishStep and { 0.22, 0.52, 0.68, 0.85 } or ns.UI.COLORS.borderSoft))

        local tag = isDone and "|cff44dd66" or (isCurrent and "|cffffd700" or "|cffcccccc")
        if step.reqMaxSkill then
            row.range:SetText(string.format("%s%d Rank|r", tag, step.min))
        else
            row.range:SetText(string.format("%s%d - %d|r", tag, step.min, step.max))
        end
        local profPrefix = isCookCombo and (isFishStep and "|cff44ddff[Fish]|r " or "|cffe6c052[Cook]|r ") or ""
        local rowQtyText = ""
        if not isFishStep then
            rowQtyText = isPartial and string.format("  ~x%d left", adjQty) or string.format("  x%d", adjQty)
        end
        row.title:SetText(string.format("%s%s%s%s", profPrefix, step.name, rowQtyText, isCurrent and "  |cffffd700[You are here]|r" or ""))
        row.source:SetText(GetStepSourceText(step))
        if row.favBtn then
            local favProf = step.stepProf or selectedCraftProf
            local isFav = ns.IsFavoriteRecipe and ns:IsFavoriteRecipe(favProf, step.name) or false
            row.favBtn._isFav = isFav
            row.favBtn._favEntry = {
                name = step.name, prof = favProf, mats = step.mats,
                source = GetStepSourceText(step), skill = step.min,
                icon = stepIcon,
            }
            if isFav then
                ns.UI:SetBackdropColors(row.favBtn, { 0.28, 0.21, 0.08, 0.95 }, ns.UI.COLORS.gold)
                row.favBtn.txt:SetText("|cffffd700*|r")
            else
                ns.UI:SetBackdropColors(row.favBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                row.favBtn.txt:SetText("|cff777777*|r")
            end
        end

        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 40; row:Show()
    end
    craftingView.scrollChild:SetHeight(math.max(y, 1))
end

local selectedGatherIndex = nil

local function RefreshGatheringView()
    if not gatheringView or not gatheringView:IsShown() then return end
    local mySkillMap = {}
    for _, p in ipairs(GetMyProfessions()) do mySkillMap[p.name] = p end

    if not selectedGatherProf then
        for _, g in ipairs(GATHERING_ORDER) do if mySkillMap[g] then selectedGatherProf = g; break end end
        selectedGatherProf = selectedGatherProf or "Mining"
    end

    for i, pname in ipairs(GATHERING_ORDER) do
        local card = gatheringView.profBtns[i]
        UpdateProfessionIconCard(card, pname, mySkillMap[pname], selectedGatherProf == pname)
        card:SetScript("OnClick", function() selectedGatherProf = pname; selectedGatherIndex = nil; RefreshGatheringView() end)
    end

    local pInfo = mySkillMap[selectedGatherProf]
    local knowsProf = (pInfo ~= nil)
    local curSkill = pInfo and pInfo.skill or 0
    local curMax = pInfo and pInfo.maxSkill or 300
    local profIconStr = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon((ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[selectedGatherProf]) or 134400, 16) or ""
    local rankAlert = ns.Trainers and ns.Trainers:GetNextRankAlert(selectedGatherProf, curSkill, curMax, knowsProf) or nil
    local gAlertTxt = rankAlert and ("   •   |cffe6c052" .. rankAlert .. " -> Click Trainers|r") or ""
    gatheringView.headerTitle:SetText(string.format("%s %s   |cffaaaaaa(%d / %d)|r%s", profIconStr, selectedGatherProf, curSkill, curMax, gAlertTxt))

    if gatheringView.guideTabBtn and gatheringView.trainersTabBtn then
        if gatherInnerTab == "TRAINERS" then
            ns.UI:SetBackdropColors(gatheringView.guideTabBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            gatheringView.guideTabBtn.txt:SetTextColor(0.8, 0.8, 0.8)
            ns.UI:SetBackdropColors(gatheringView.trainersTabBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            gatheringView.trainersTabBtn.txt:SetTextColor(1, 0.88, 0.4)
            gatheringView.trainersTabBtn.txt:SetText("Trainers")
        else
            ns.UI:SetBackdropColors(gatheringView.guideTabBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            gatheringView.guideTabBtn.txt:SetTextColor(1, 0.88, 0.4)
            if rankAlert then
                ns.UI:SetBackdropColors(gatheringView.trainersTabBtn, { 0.24, 0.18, 0.06, 0.95 }, ns.UI.COLORS.gold)
                gatheringView.trainersTabBtn.txt:SetTextColor(1, 0.88, 0.35)
                gatheringView.trainersTabBtn.txt:SetText("Trainers (!)")
            else
                ns.UI:SetBackdropColors(gatheringView.trainersTabBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                gatheringView.trainersTabBtn.txt:SetTextColor(0.85, 0.85, 0.85)
                gatheringView.trainersTabBtn.txt:SetText("Trainers")
            end
        end
        SetTrainerButtonFlash(gatheringView.trainersTabBtn, knowsProf and (rankAlert ~= nil) and (gatherInnerTab ~= "TRAINERS"))
    end

    local steps = GATHERING_GUIDES[selectedGatherProf] or {}
    local activeStep, activeIdx = FindActiveStep(steps, curSkill, curMax)
    if not selectedGatherIndex or not steps[selectedGatherIndex] then selectedGatherIndex = activeIdx or 1 end
    local displayStep = steps[selectedGatherIndex] or activeStep

    if displayStep then
        gatheringView._displayStepZones = GetStepZones(displayStep)
        local prefix = displayStep.reqMaxSkill and string.format("Milestone %d", displayStep.min) or string.format("Step %d-%d", displayStep.min, displayStep.max)
        gatheringView.bannerText:SetText(string.format("%s: |cffe6c052%s|r\nZones: %s\nTip: %s", prefix, displayStep.name, gatheringView._displayStepZones, GetStepTip(displayStep)))
    end

    local showTrainers = (gatherInnerTab == "TRAINERS") and (gatheringView.trainersPanel ~= nil)
    if gatheringView.banner then gatheringView.banner:SetShown(not showTrainers) end
    if gatheringView.nodesCard then gatheringView.nodesCard:SetShown(not showTrainers) end
    if gatheringView.guideScroll then gatheringView.guideScroll:SetShown(not showTrainers) end
    if gatheringView.trainersPanel then
        gatheringView.trainersPanel:SetShown(showTrainers)
        if showTrainers then
            gatheringView.trainersPanel:Render(selectedGatherProf, curSkill, curMax, knowsProf)
            if gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
            return
        end
    end

    -- Required bag tool indicator on Gathering banner
    if gatheringView.toolFrame then
        local tInfo = GATHER_TOOLS[selectedGatherProf]
        if tInfo and (tInfo.id or tInfo.isPole) then
            local hasTool = PlayerHasGatherTool(tInfo)
            gatheringView.toolFrame.iconHolder.tex:SetTexture(SafeGetItemIcon(tInfo.id or 6256))
            gatheringView.toolFrame.lbl:SetText(hasTool and "|cff44dd66Tool in bags:|r" or "|cffff5555Needed in bags:|r")
            gatheringView.toolFrame._toolInfo = tInfo
            gatheringView.toolFrame._hasTool = hasTool
            gatheringView.toolFrame:Show()
        else
            gatheringView.toolFrame:Hide()
        end
    end

    -- Render "What you can gather" color-coded node icon grid
    if gatheringView.nodesCard and gatheringView.nodeButtons then
        local nodes = GATHER_NODES[selectedGatherProf] or {}
        local cols = 14
        local numRows = math.max(1, math.ceil(#nodes / cols))
        local cardH = (numRows == 1) and 86 or 132
        gatheringView.nodesCard:SetHeight(cardH)
        if gatheringView.guideScroll then
            gatheringView.guideScroll:ClearAllPoints()
            gatheringView.guideScroll:SetPoint("TOPLEFT", 12, -(162 + cardH))
            gatheringView.guideScroll:SetPoint("BOTTOMRIGHT", -30, 12)
        end

        for idx, nb in ipairs(gatheringView.nodeButtons) do
            local node = nodes[idx]
            if node then
                local r, g, b, hex = GetNodeSkillColor(curSkill, node)
                local canGather = (curSkill >= node.req)
                nb.iconHolder.tex:SetTexture(SafeGetItemIcon(node.id))
                if nb.iconHolder.tex.SetDesaturated then
                    nb.iconHolder.tex:SetDesaturated(not canGather)
                end
                nb.iconHolder.tex:SetAlpha(canGather and 1.0 or 0.55)
                nb.reqTxt:SetText(tostring(node.req))
                nb.reqTxt:SetTextColor(r, g, b)
                nb._node = node
                nb._curSkill = curSkill
                nb._hex = hex
                local c = (idx - 1) % cols
                local rowI = math.floor((idx - 1) / cols)
                nb:ClearAllPoints()
                nb:SetPoint("TOPLEFT", 12 + c * 59, -24 - rowI * 46)
                nb:Show()
            else
                nb:Hide()
            end
        end
    end

    local iconList = GATHER_STEP_ICONS[selectedGatherProf] or {}
    for _, r in ipairs(gatherStepRows) do r:Hide() end
    local y = 0
    for i, step in ipairs(steps) do
        local row = gatherStepRows[i]
        if not row then
            row = CreateFrame("Button", nil, gatheringView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 46)
            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            gatherStepRows[i] = row
            row.iconHolder = ns.UI:CreateFramedIcon(row, 30)
            row.iconHolder:SetPoint("LEFT", 10, 0)
            row.range = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.range:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, -1)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.range, "RIGHT", 12, 0); row.name:SetPoint("RIGHT", -12, 0); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.zones = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.zones:SetPoint("TOPLEFT", row.range, "BOTTOMLEFT", 0, -4); row.zones:SetWidth(760); row.zones:SetJustifyH("LEFT"); row.zones:SetWordWrap(false)
        end
        local stepItemID = iconList[i] or iconList[#iconList]
        row.iconHolder.tex:SetTexture(stepItemID and SafeGetItemIcon(stepItemID) or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[selectedGatherProf]) or 134400)

        local isSelected = (i == selectedGatherIndex)
        local isDone, isCurrent
        if step.reqMaxSkill then
            isDone = (pInfo ~= nil and curMax >= step.reqMaxSkill)
            isCurrent = (pInfo ~= nil and curSkill >= step.min and curMax < step.reqMaxSkill) or (i == activeIdx)
        else
            isDone = (pInfo ~= nil and curSkill >= step.max)
            isCurrent = (pInfo ~= nil and curSkill >= step.min and curSkill < step.max) or (i == activeIdx)
        end
        ns.UI:ApplyBackdrop(row, isSelected and ns.UI.COLORS.active or ns.UI.COLORS.card, isSelected and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 8)
        local tag = isDone and "|cff44dd66" or (isCurrent and "|cffffd700" or "|cffcccccc")
        if step.reqMaxSkill then
            row.range:SetText(string.format("%s%d Rank|r", tag, step.min))
        else
            row.range:SetText(string.format("%s%d - %d|r", tag, step.min, step.max))
        end
        row.name:SetText(step.name .. (isCurrent and "  |cffffd700[You are here]|r" or ""))
        row.zones:SetText("Zones: " .. GetStepZones(step))
        row:SetScript("OnClick", function() selectedGatherIndex = i; RefreshGatheringView() end)
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 50; row:Show()
    end
    gatheringView.scrollChild:SetHeight(math.max(y, 1))
    if gatheringView.UpdateFarmButton then gatheringView.UpdateFarmButton() end
end

local function GetLockpickStepName(step)
    if IsHorde() then return step.hordeName or step.name or "" end
    return step.allianceName or step.name or ""
end

local function RefreshLockpickingView()
    if not lockpickingView or not lockpickingView:IsShown() then return end
    local lp = GetLockpickingInfo()
    local curSkill, curMax = lp.skill, lp.maxSkill
    local playerLevel = (UnitLevel and UnitLevel("player")) or 60
    local liveCap = math.min(300, playerLevel * 5)

    local lpIconStr = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon("Interface\\Icons\\Spell_Nature_MoonKey", 16) or ""
    local statusTag = lp.knows and string.format("|cffaaaaaa(%d / %d)|r", curSkill, curMax) or "|cff888888(Not learned - Rogue Lv 16+ skill)|r"
    lockpickingView.headerTitle:SetText(string.format("%s Lockpicking   %s   •   |cffe6c052Max Skill = 5x Character Level|r", lpIconStr, statusTag))
    lockpickingView.capText:SetText(string.format(
        "Level Caps:  Lv 16 = |cffffffff80|r  •  Lv 20 = |cffffffff100|r  •  Lv 30 = |cffffffff150|r  •  Lv 45 = |cffffffff225|r  •  Lv 60 = |cffffffff300|r   |cff88ccff(Your Lv %d Cap: %d)|r",
        playerLevel, liveCap
    ))

    local activeStep, activeIdx = FindActiveStep(LOCKPICKING_GUIDE, curSkill, curMax)
    if not selectedLockpickIndex or not LOCKPICKING_GUIDE[selectedLockpickIndex] then
        selectedLockpickIndex = activeIdx or 1
    end
    local displayStep = LOCKPICKING_GUIDE[selectedLockpickIndex] or activeStep

    if displayStep then
        local minLv = displayStep.minLevel or 16
        local maxLv = displayStep.maxLevel or math.ceil((displayStep.max or 300) / 5)
        lockpickingView._displayStepZones = GetStepZones(displayStep)
        lockpickingView.bannerText:SetText(string.format(
            "Skill %d-%d  (Char Lv %d-%d; Lv %d for %d):  |cffe6c052%s|r\nLocation: |cffffffff%s|r\nTip: %s",
            displayStep.min, displayStep.max, minLv, maxLv, maxLv, displayStep.max,
            GetLockpickStepName(displayStep), GetStepZones(displayStep), GetStepTip(displayStep)
        ))
    end

    for _, r in ipairs(lockpickStepRows) do r:Hide() end
    local y = 0
    for i, step in ipairs(LOCKPICKING_GUIDE) do
        local row = lockpickStepRows[i]
        if not row then
            row = CreateFrame("Button", nil, lockpickingView.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            row:SetSize(830, 56); lockpickStepRows[i] = row
            row.iconHolder = ns.UI:CreateFramedIcon(row, 32)
            row.iconHolder:SetPoint("LEFT", 10, 0)
            row.range = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); row.range:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", 10, -2)
            row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.range, "RIGHT", 12, 0)
            row.lvl = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.lvl:SetPoint("TOPRIGHT", -10, -10)
            row.zones = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.zones:SetPoint("TOPLEFT", row.range, "BOTTOMLEFT", 0, -5); row.zones:SetWidth(765); row.zones:SetJustifyH("LEFT"); row.zones:SetWordWrap(false)
        end
        local boxItemID = LOCKPICK_STEP_ICONS[i]
        row.iconHolder.tex:SetTexture(boxItemID and SafeGetItemIcon(boxItemID) or "Interface\\Icons\\Spell_Nature_MoonKey")

        local minLv = step.minLevel or 16
        local maxLv = step.maxLevel or math.ceil((step.max or 300) / 5)
        local isSelected = (i == selectedLockpickIndex)
        local isDone = (lp.knows and curSkill >= step.max)
        local isCurrent = (lp.knows and curSkill >= step.min and curSkill < step.max) or (i == activeIdx)
        ns.UI:ApplyBackdrop(row, isSelected and ns.UI.COLORS.active or ns.UI.COLORS.card, isSelected and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 8)
        local tag = isDone and "|cff44dd66" or (isCurrent and "|cffffd700" or "|cffcccccc")
        row.range:SetText(string.format("%s%d - %d|r", tag, step.min, step.max))
        row.name:SetText(GetLockpickStepName(step) .. (isCurrent and "  |cffffd700[You are here]|r" or ""))

        local lvlColor = (playerLevel < minLv) and "|cffff6655" or ((playerLevel < maxLv) and "|cffe6c052" or "|cff88dd88")
        row.lvl:SetText(string.format("%sChar Lv %d-%d|r  •  Area Max %d", lvlColor, minLv, maxLv, step.max))
        row.zones:SetText("Location: |cffcccccc" .. GetStepZones(step) .. "|r")
        row:SetScript("OnClick", function() selectedLockpickIndex = i; RefreshLockpickingView() end)
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(string.format("%s (%d - %d)", GetLockpickStepName(step), step.min, step.max), 1, 0.84, 0.20)
            GameTooltip:AddLine(string.format("Character Level: %d - %d (Lv %d needed to reach %d)", minLv, maxLv, maxLv, step.max), 0.85, 0.90, 1.0)
            GameTooltip:AddLine("Location: " .. GetStepZones(step), 1, 1, 1, true)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(GetStepTip(step), 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
        y = y + 60; row:Show()
    end
    lockpickingView.scrollChild:SetHeight(math.max(y, 1))
end 

function ns:RegisterAnglerSubTab(builderFn, refreshFn)
    Professions._anglerBuilder = builderFn
    Professions._anglerRefresh = refreshFn
end

function ns:RegisterLegacyPointsSubTab(builderFn, refreshFn, selectProfFn)
    Professions._legacyBuilder = builderFn
    Professions._legacyRefresh = refreshFn
    Professions._legacySelectProf = selectProfFn
    if legacyHostView and not Professions._legacyBuilt and builderFn then
        builderFn(legacyHostView)
        Professions._legacyBuilt = true
    end
end

function ns:OpenLegacyPoints(profName)
    if not Professions._enabled then
        ns:Print("Professions module is disabled in Settings.")
        return
    end
    if not ns:IsModuleEnabled("LegacyPoints") then
        ns:Print("Legacy Points module is disabled in Settings.")
        return
    end
    ns:ShowMainWindow("Professions")
    if profFrame and profFrame.SelectSubTab then
        profFrame.SelectSubTab("LEGACY")
    end
    if profName and profName ~= "" and Professions._legacySelectProf then
        Professions._legacySelectProf(profName)
    end
end

function ns:OpenProfessionTrainers(profName)
    if not Professions._enabled then
        ns:Print("Professions module is disabled in Settings.")
        return
    end
    local target = nil
    local isGather = false
    if profName and profName ~= "" then
        local q = string.lower(strtrim(profName))
        for _, g in ipairs(GATHERING_ORDER) do
            if string.lower(g):find(q, 1, true) then target = g; isGather = true; break end
        end
        if not target then
            for _, c in ipairs(CRAFTING_ORDER) do
                if string.lower(c):find(q, 1, true) then target = c; isGather = false; break end
            end
        end
    end
    ns:ShowMainWindow("Professions")
    if isGather then
        selectedGatherProf = target
        gatherInnerTab = "TRAINERS"
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("GATHERING") end
    else
        if target then selectedCraftProf = target end
        craftInnerTab = "TRAINERS"
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("CRAFTING") end
    end
end

function ns:OpenProfessionGuide(profName, isGather)
    if not Professions._enabled then
        ns:Print("Professions module is disabled in Settings.")
        return
    end
    ns:ShowMainWindow("Professions")
    if profName == "Lockpicking" then
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("LOCKPICKING") end
    elseif isGather then
        selectedGatherProf = profName; selectedGatherIndex = nil
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("GATHERING") end
    else
        selectedCraftProf = profName; selectedStepIndex = nil
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab("CRAFTING") end
    end
end

local SUB_HINTS = {
    CRAFTING    = "Switch between Guide & Trainers  •  Use 'Legacy Point Shortcut' to price 150 / 225 / 300",
    GATHERING   = "Switch between Guide & Trainers  •  Use Open Map or Start Farming",
    LEGACY      = "Compare net gold cost to reach 150, 225, or 300 Legacy Points on your realm",
    LOCKPICKING = "Max Lockpicking skill is 5x your character level",
    ANGLER      = "Equip a fishing pole or click Open Fishing Bar to start fishing",
}

local function BuildProfessionsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    profFrame = f

    local topHint
    local subBtns = {}
    local function SelectSubTab(key)
        activeSubTab = key
        for k, b in pairs(subBtns) do
            if k == key then ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold); b.txt:SetTextColor(1, 0.85, 0.35)
            else ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft); b.txt:SetTextColor(0.8, 0.8, 0.8) end
        end
        if topHint then topHint:SetText(SUB_HINTS[key] or "") end
        gatheringView:SetShown(key == "GATHERING")
        craftingView:SetShown(key == "CRAFTING")
        legacyHostView:SetShown(key == "LEGACY")
        lockpickingView:SetShown(key == "LOCKPICKING")
        anglerHostView:SetShown(key == "ANGLER")
        if key == "GATHERING" then RefreshGatheringView()
        elseif key == "CRAFTING" then RefreshCraftingView()
        elseif key == "LEGACY" then
            if Professions._legacyBuilder and not Professions._legacyBuilt then Professions._legacyBuilder(legacyHostView); Professions._legacyBuilt = true end
            if Professions._legacyRefresh then Professions._legacyRefresh() end
        elseif key == "LOCKPICKING" then RefreshLockpickingView()
        elseif key == "ANGLER" then
            if Professions._anglerBuilder and not Professions._anglerBuilt then Professions._anglerBuilder(anglerHostView); Professions._anglerBuilt = true end
            if Professions._anglerRefresh then Professions._anglerRefresh() end
        end
    end
    f.SelectSubTab = SelectSubTab

    local prevSub
    for _, tab in ipairs({
        { key = "GATHERING",   label = "Gathering",              w = 82 },
        { key = "CRAFTING",    label = "Crafting",               w = 76 },
        { key = "LEGACY",      label = "Legacy Point Shortcuts", w = 152 },
        { key = "LOCKPICKING", label = "Lockpicking",            w = 90 },
        { key = "ANGLER",      label = "Angler",                 w = 70 },
    }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(tab.w, 24)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        if not prevSub then b:SetPoint("TOPLEFT", 14, -12) else b:SetPoint("LEFT", prevSub, "RIGHT", 5, 0) end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(tab.label)
        b:SetScript("OnClick", function() SelectSubTab(tab.key) end)
        subBtns[tab.key] = b; prevSub = b
    end

    topHint = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    topHint:SetPoint("TOPRIGHT", -14, -18)
    topHint:SetWidth(370); topHint:SetJustifyH("RIGHT"); topHint:SetWordWrap(false)

    -- CRAFTING SUB-VIEW
    craftingView = CreateFrame("Frame", nil, f)
    craftingView:SetPoint("TOPLEFT", 0, -40); craftingView:SetPoint("BOTTOMRIGHT", 0, 0); craftingView.profBtns = {}
    for i = 1, 8 do
        local card = CreateProfessionIconCard(craftingView, 206, 40)
        card:SetPoint("TOPLEFT", 12 + ((i - 1) % 4) * 214, -4 - math.floor((i - 1) / 4) * 46)
        craftingView.profBtns[i] = card
    end

    -- Inner Tab Bar for Crafting: [Leveling Guide] [Favorites] [Trainers]  ...  [Legacy Point Shortcut] [Open Prof]
    craftingView.guideTabBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.guideTabBtn:SetSize(108, 24); craftingView.guideTabBtn:SetPoint("TOPLEFT", 12, -96)
    ns.UI:ApplyBackdrop(craftingView.guideTabBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
    craftingView.guideTabBtn.txt = craftingView.guideTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); craftingView.guideTabBtn.txt:SetPoint("CENTER"); craftingView.guideTabBtn.txt:SetText("Leveling Guide")
    craftingView.guideTabBtn:SetScript("OnClick", function() craftInnerTab = "GUIDE"; RefreshCraftingView() end)

    craftingView.favTabBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.favTabBtn:SetSize(102, 24); craftingView.favTabBtn:SetPoint("LEFT", craftingView.guideTabBtn, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(craftingView.favTabBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    craftingView.favTabBtn.txt = craftingView.favTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); craftingView.favTabBtn.txt:SetPoint("CENTER"); craftingView.favTabBtn.txt:SetText("Favorites")
    craftingView.favTabBtn:SetScript("OnClick", function() craftInnerTab = "FAVORITES"; RefreshCraftingView() end)

    craftingView.trainersTabBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.trainersTabBtn:SetSize(94, 24); craftingView.trainersTabBtn:SetPoint("LEFT", craftingView.favTabBtn, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(craftingView.trainersTabBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    craftingView.trainersTabBtn.txt = craftingView.trainersTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); craftingView.trainersTabBtn.txt:SetPoint("CENTER"); craftingView.trainersTabBtn.txt:SetText("Trainers")
    craftingView.trainersTabBtn:SetScript("OnClick", function() craftInnerTab = "TRAINERS"; RefreshCraftingView() end)

    -- Cooking-only guide mode toggle: [Standard] | [With Fishing]
    craftingView.cookStdBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.cookStdBtn:SetSize(78, 22); craftingView.cookStdBtn:SetPoint("LEFT", craftingView.trainersTabBtn, "RIGHT", 16, 0)
    ns.UI:ApplyBackdrop(craftingView.cookStdBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold, 6)
    craftingView.cookStdBtn.txt = craftingView.cookStdBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    craftingView.cookStdBtn.txt:SetPoint("CENTER"); craftingView.cookStdBtn.txt:SetText("Standard")
    craftingView.cookStdBtn:SetScript("OnClick", function()
        SetCookingGuideMode("STANDARD")
        craftInnerTab = "GUIDE"
        selectedStepIndex = nil
        RefreshCraftingView()
    end)
    craftingView.cookStdBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Standard Cooking Guide (1-300)", 1, 0.85, 0.35)
        GameTooltip:AddLine("Fastest solo Cooking guide — buy fish/meat from AH without leveling Fishing.", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    craftingView.cookStdBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    craftingView.cookStdBtn:Hide()

    craftingView.cookComboBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.cookComboBtn:SetSize(96, 22); craftingView.cookComboBtn:SetPoint("LEFT", craftingView.cookStdBtn, "RIGHT", 4, 0)
    ns.UI:ApplyBackdrop(craftingView.cookComboBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    craftingView.cookComboBtn.txt = craftingView.cookComboBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    craftingView.cookComboBtn.txt:SetPoint("CENTER"); craftingView.cookComboBtn.txt:SetText("With Fishing")
    craftingView.cookComboBtn:SetScript("OnClick", function()
        SetCookingGuideMode("COMBO")
        craftInnerTab = "GUIDE"
        selectedStepIndex = nil
        RefreshCraftingView()
    end)
    craftingView.cookComboBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Cooking + Fishing Combo Guide (1-300)", 0.35, 0.90, 1.0)
        GameTooltip:AddLine("Level Fishing and Cooking together 1-300 for free — every fish you catch feeds your next Cooking step!", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    craftingView.cookComboBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    craftingView.cookComboBtn:Hide()

    -- Non-secure base button + UIParent-parented secure spell overlay (keeps JimJimMainFrame 100% combat-closable!)
    craftingView.openProfBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.openProfBtn:SetSize(124, 24); craftingView.openProfBtn:SetPoint("TOPRIGHT", -12, -96)
    ns.UI:ApplyBackdrop(craftingView.openProfBtn, { 0.14, 0.22, 0.32, 0.95 }, { 0.35, 0.60, 0.92, 0.95 }, 8)
    craftingView.openProfBtn.txt = craftingView.openProfBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); craftingView.openProfBtn.txt:SetPoint("CENTER"); craftingView.openProfBtn.txt:SetText("Open Prof")
    craftingView.openProfBtn:SetScript("OnClick", function(self)
        if self._profName and ns.OpenProfessionWindow then
            ns:OpenProfessionWindow(self._profName)
        end
    end)
    if ns.BindProfessionOpenOverlay then ns:BindProfessionOpenOverlay(craftingView.openProfBtn) end

    craftingView.costBtn = CreateFrame("Button", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.costBtn:SetSize(140, 24); craftingView.costBtn:SetPoint("RIGHT", craftingView.openProfBtn, "LEFT", -6, 0)
    ns.UI:ApplyBackdrop(craftingView.costBtn, { 0.26, 0.20, 0.08, 0.95 }, { 0.85, 0.68, 0.25, 0.95 }, 8)
    local cst = craftingView.costBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); cst:SetPoint("CENTER"); cst:SetText("Legacy Point Shortcut")

    local cBanner = CreateFrame("Frame", nil, craftingView, BackdropTemplateMixin and "BackdropTemplate")
    cBanner:SetPoint("TOPLEFT", 12, -126); cBanner:SetSize(854, 74); ns.UI:ApplyBackdrop(cBanner, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    craftingView.banner = cBanner
    craftingView.headerTitle = cBanner:CreateFontString(nil, "ARTWORK", "GameFontNormal"); craftingView.headerTitle:SetPoint("TOPLEFT", 12, -8); craftingView.headerTitle:SetWidth(700); craftingView.headerTitle:SetJustifyH("LEFT"); craftingView.headerTitle:SetWordWrap(false)
    craftingView.stepTitle = cBanner:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); craftingView.stepTitle:SetPoint("TOPLEFT", craftingView.headerTitle, "BOTTOMLEFT", 0, -5); craftingView.stepTitle:SetWidth(700); craftingView.stepTitle:SetJustifyH("LEFT"); craftingView.stepTitle:SetWordWrap(false)
    craftingView.matsText = cBanner:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); craftingView.matsText:SetPoint("TOPLEFT", craftingView.stepTitle, "BOTTOMLEFT", 0, -5); craftingView.matsText:SetWidth(700); craftingView.matsText:SetJustifyH("LEFT")

    craftingView.shopBtn = CreateFrame("Button", nil, cBanner, BackdropTemplateMixin and "BackdropTemplate")
    craftingView.shopBtn:SetSize(112, 24); craftingView.shopBtn:SetPoint("TOPRIGHT", -10, -10)
    ns.UI:ApplyBackdrop(craftingView.shopBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    local st = craftingView.shopBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); st:SetPoint("CENTER"); st:SetText("Shopping List")

    local cScroll = CreateFrame("ScrollFrame", nil, craftingView, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 12, -206); cScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    craftingView.guideScroll = cScroll
    craftingView.scrollChild = CreateFrame("Frame", nil, cScroll); craftingView.scrollChild:SetSize(830, 1); cScroll:SetScrollChild(craftingView.scrollChild)

    -- Favorites Panel inside Crafting (full height below inner tab bar)
    local favPanel = CreateFrame("Frame", nil, craftingView)
    favPanel:SetPoint("TOPLEFT", 12, -126); favPanel:SetPoint("BOTTOMRIGHT", -12, 12); favPanel:Hide()
    local favTop = CreateFrame("Frame", nil, favPanel, BackdropTemplateMixin and "BackdropTemplate")
    favTop:SetPoint("TOPLEFT", 0, 0); favTop:SetPoint("TOPRIGHT", 0, 0); favTop:SetHeight(34)
    ns.UI:ApplyBackdrop(favTop, { 0.08, 0.075, 0.06, 0.96 }, ns.UI.COLORS.borderSoft, 8)
    local favNote = favTop:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    favNote:SetPoint("LEFT", 10, 0); favNote:SetText("Starred recipes from Crafting, Codex, and Gold are synced account-wide.")
    favPanel.scopeBtn = CreateFrame("Button", nil, favTop, BackdropTemplateMixin and "BackdropTemplate")
    favPanel.scopeBtn:SetSize(172, 22); favPanel.scopeBtn:SetPoint("RIGHT", -8, 0)
    ns.UI:ApplyBackdrop(favPanel.scopeBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    favPanel.scopeBtn.txt = favPanel.scopeBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); favPanel.scopeBtn.txt:SetPoint("CENTER")
    favPanel.scopeBtn:SetScript("OnClick", function() favShowAllProfs = not favShowAllProfs; RefreshCraftingView() end)
    local fScroll = CreateFrame("ScrollFrame", nil, favPanel, "UIPanelScrollFrameTemplate")
    fScroll:SetPoint("TOPLEFT", 0, -40); fScroll:SetPoint("BOTTOMRIGHT", -18, 0)
    favPanel.scrollChild = CreateFrame("Frame", nil, fScroll); favPanel.scrollChild:SetSize(830, 1); fScroll:SetScrollChild(favPanel.scrollChild)
    favPanel.emptyLbl = favPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    favPanel.emptyLbl:SetPoint("CENTER", fScroll, "CENTER", 0, 10); favPanel.emptyLbl:SetTextColor(0.75, 0.72, 0.65); favPanel.emptyLbl:Hide()
    craftingView.favPanel = favPanel

    if ns.Trainers and ns.Trainers.CreatePanel then
        local tp = ns.Trainers:CreatePanel(craftingView)
        tp:SetPoint("TOPLEFT", 12, -126)
        tp:SetPoint("BOTTOMRIGHT", -12, 12)
        craftingView.trainersPanel = tp
    end

    -- GATHERING SUB-VIEW
    gatheringView = CreateFrame("Frame", nil, f)
    gatheringView:SetPoint("TOPLEFT", 0, -40); gatheringView:SetPoint("BOTTOMRIGHT", 0, 0); gatheringView.profBtns = {}
    for i = 1, 4 do
        local card = CreateProfessionIconCard(gatheringView, 206, 40)
        card:SetPoint("TOPLEFT", 12 + (i - 1) * 214, -4)
        gatheringView.profBtns[i] = card
    end

    -- Inner Tab Bar for Gathering: [Overview & Guide] [Trainers] ... [Open Map] [Start Farming]
    gatheringView.guideTabBtn = CreateFrame("Button", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    gatheringView.guideTabBtn:SetSize(124, 24); gatheringView.guideTabBtn:SetPoint("TOPLEFT", 12, -50)
    ns.UI:ApplyBackdrop(gatheringView.guideTabBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
    gatheringView.guideTabBtn.txt = gatheringView.guideTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); gatheringView.guideTabBtn.txt:SetPoint("CENTER"); gatheringView.guideTabBtn.txt:SetText("Overview & Guide")
    gatheringView.guideTabBtn:SetScript("OnClick", function() gatherInnerTab = "GUIDE"; RefreshGatheringView() end)

    gatheringView.trainersTabBtn = CreateFrame("Button", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    gatheringView.trainersTabBtn:SetSize(96, 24); gatheringView.trainersTabBtn:SetPoint("LEFT", gatheringView.guideTabBtn, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(gatheringView.trainersTabBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    gatheringView.trainersTabBtn.txt = gatheringView.trainersTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); gatheringView.trainersTabBtn.txt:SetPoint("CENTER"); gatheringView.trainersTabBtn.txt:SetText("Trainers")
    gatheringView.trainersTabBtn:SetScript("OnClick", function() gatherInnerTab = "TRAINERS"; RefreshGatheringView() end)

    local farmBtn = CreateFrame("Button", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    farmBtn:SetSize(112, 24); farmBtn:SetPoint("TOPRIGHT", -12, -50)
    ns.UI:ApplyBackdrop(farmBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 8)
    farmBtn.txt = farmBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); farmBtn.txt:SetPoint("CENTER")
    farmBtn:SetScript("OnClick", function()
        if farming.active then farming.elapsedBeforePause = GetFarmElapsed(); farming.active = false; RefreshFarmingWindow()
        else ns:ToggleFarmingSession(true) end
        gatheringView.UpdateFarmButton()
    end)
    gatheringView.UpdateFarmButton = function()
        if farming.active then ns.UI:SetBackdropColors(farmBtn, { 0.35, 0.14, 0.12, 0.95 }, { 0.85, 0.35, 0.30, 0.95 }); farmBtn.txt:SetText("Stop Farming")
        else ns.UI:SetBackdropColors(farmBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }); farmBtn.txt:SetText("Start Farming") end
    end
    gatheringView.UpdateFarmButton()

    local ZONE_MAP_IDS = {
        ["Durotar"] = 1411, ["Mulgore"] = 1412, ["Barrens"] = 1413, ["Alterac"] = 1416,
        ["Arathi"] = 1417, ["Badlands"] = 1418, ["Blasted Lands"] = 1419, ["Tirisfal"] = 1420,
        ["Silverpine"] = 1421, ["Western Plaguelands"] = 1422, ["Eastern Plaguelands"] = 1423,
        ["Hillsbrad"] = 1424, ["Hinterlands"] = 1425, ["Dun Morogh"] = 1426, ["Searing Gorge"] = 1427,
        ["Burning Steppes"] = 1428, ["Elwynn"] = 1429, ["Duskwood"] = 1431, ["Loch Modan"] = 1432,
        ["Redridge"] = 1433, ["Stranglethorn"] = 1434, ["Swamp of Sorrows"] = 1435, ["Westfall"] = 1436,
        ["Wetlands"] = 1437, ["Teldrassil"] = 1438, ["Darkshore"] = 1439, ["Ashenvale"] = 1440,
        ["Thousand Needles"] = 1441, ["Stonetalon"] = 1442, ["Desolace"] = 1443, ["Feralas"] = 1444,
        ["Dustwallow"] = 1445, ["Tanaris"] = 1446, ["Azshara"] = 1447, ["Felwood"] = 1448,
        ["Un'Goro"] = 1449, ["Moonglade"] = 1450, ["Silithus"] = 1451, ["Winterspring"] = 1452,
        ["Orgrimmar"] = 1454, ["Ironforge"] = 1455, ["Thunder Bluff"] = 1456, ["Darnassus"] = 1457,
        ["Undercity"] = 1458, ["Stormwind"] = 1453,
    }
    local function OpenFirstMatchingZoneMap(txt)
        local targetID, bestPos = nil, math.huge
        for zName, id in pairs(ZONE_MAP_IDS) do
            local pos = txt:find(zName, 1, true)
            if pos and pos < bestPos then
                bestPos = pos
                targetID = id
            end
        end
        if ToggleWorldMap and not (WorldMapFrame and WorldMapFrame:IsShown()) then
            ToggleWorldMap()
        end
        if targetID and WorldMapFrame and WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, targetID) end
    end

    local mapBtn = CreateFrame("Button", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    mapBtn:SetSize(88, 24); mapBtn:SetPoint("RIGHT", farmBtn, "LEFT", -6, 0); ns.UI:ApplyBackdrop(mapBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local mbt = mapBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); mbt:SetPoint("CENTER"); mbt:SetText("Open Map")
    mapBtn:SetScript("OnClick", function() OpenFirstMatchingZoneMap(gatheringView._displayStepZones or gatheringView.bannerText:GetText() or "") end)

    local gBanner = CreateFrame("Frame", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    gBanner:SetPoint("TOPLEFT", 12, -80); gBanner:SetSize(854, 72); ns.UI:ApplyBackdrop(gBanner, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    gatheringView.banner = gBanner
    gatheringView.headerTitle = gBanner:CreateFontString(nil, "ARTWORK", "GameFontNormal"); gatheringView.headerTitle:SetPoint("TOPLEFT", 12, -8); gatheringView.headerTitle:SetWidth(675); gatheringView.headerTitle:SetJustifyH("LEFT"); gatheringView.headerTitle:SetWordWrap(false)
    gatheringView.bannerText = gBanner:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); gatheringView.bannerText:SetPoint("TOPLEFT", gatheringView.headerTitle, "BOTTOMLEFT", 0, -5); gatheringView.bannerText:SetWidth(675); gatheringView.bannerText:SetJustifyH("LEFT")

    -- Required bag tool indicator (Mining Pick, Skinning Knife, Fishing Pole)
    local toolFrame = CreateFrame("Frame", nil, gBanner)
    toolFrame:SetSize(150, 34); toolFrame:SetPoint("TOPRIGHT", -12, -10)
    toolFrame:EnableMouse(true)
    toolFrame.iconHolder = ns.UI:CreateFramedIcon(toolFrame, 28)
    toolFrame.iconHolder:SetPoint("RIGHT", 0, 0)
    toolFrame.lbl = toolFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    toolFrame.lbl:SetPoint("RIGHT", toolFrame.iconHolder, "LEFT", -6, 0)
    toolFrame:SetScript("OnEnter", function(self)
        if not self._toolInfo then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(self._toolInfo.name or "Tool", 1, 0.85, 0.35)
        GameTooltip:AddLine(self._hasTool and "Found in your bags / equipped." or "Missing! Buy from any Trade Goods or Profession Supply vendor near your trainer.", self._hasTool and 0.3 or 1.0, self._hasTool and 0.9 or 0.35, 0.35, true)
        if self._toolInfo.tip then GameTooltip:AddLine(self._toolInfo.tip, 0.8, 0.8, 0.8, true) end
        GameTooltip:Show()
    end)
    toolFrame:SetScript("OnLeave", function() GameTooltip:Hide() end)
    gatheringView.toolFrame = toolFrame

    -- "What you can gather" color-coded node icon grid
    local nodesCard = CreateFrame("Frame", nil, gatheringView, BackdropTemplateMixin and "BackdropTemplate")
    nodesCard:SetPoint("TOPLEFT", 12, -156); nodesCard:SetSize(854, 86)
    ns.UI:ApplyBackdrop(nodesCard, { 0.08, 0.075, 0.06, 0.95 }, ns.UI.COLORS.borderSoft, 8)
    local nTitle = nodesCard:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nTitle:SetPoint("TOPLEFT", 12, -6); nTitle:SetText("What you can gather")
    local nLegend = nodesCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    nLegend:SetPoint("TOPRIGHT", -12, -7)
    nLegend:SetText("Skill color: |cffff4a44Red (locked)|r  |cffff852eOrange|r  |cffffe040Yellow|r  |cff4cd95cGreen|r  |cff8c8c8cGrey|r")

    local nodeButtons = {}
    for idx = 1, 28 do
        local nb = CreateFrame("Button", nil, nodesCard)
        nb:SetSize(48, 42)
        nb.iconHolder = ns.UI:CreateFramedIcon(nb, 28)
        nb.iconHolder:SetPoint("TOP", 0, 0)
        nb.reqTxt = nb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        nb.reqTxt:SetPoint("TOP", nb.iconHolder, "BOTTOM", 0, -2)
        nb:SetScript("OnEnter", function(self)
            local nd = self._node
            if not nd then return end
            local sk = self._curSkill or 0
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(nd.name, 1, 0.85, 0.35)
            if sk < nd.req then
                GameTooltip:AddLine(string.format("Requires Skill %d (need %d more)", nd.req, nd.req - sk), 1, 0.35, 0.35)
            else
                GameTooltip:AddLine(string.format("Can gather now! (Req %d)", nd.req), 0.3, 0.9, 0.4)
            end
            GameTooltip:AddLine(string.format("Skill-up: |cffff852e%d|r / |cffffe040%d|r / |cff4cd95c%d|r / |cff8c8c8c%d|r", nd.req, nd.yellow, nd.green, nd.gray), 0.85, 0.85, 0.85)
            if nd.zones then GameTooltip:AddLine("Zones: " .. nd.zones, 0.75, 0.85, 1.0, true) end
            local have = SafeGetItemCount(nd.id)
            local ah = ns.GetMarketPrice and ns:GetMarketPrice(nd.id) or 0
            if have > 0 or ah > 0 then
                GameTooltip:AddLine(string.format("In bags/bank: %d   •   AH: %s", have, ah > 0 and ns:FormatMoney(ah) or "--"), 0.85, 0.85, 0.85)
            end
            GameTooltip:Show()
        end)
        nb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        nb:Hide()
        nodeButtons[idx] = nb
    end
    gatheringView.nodesCard = nodesCard
    gatheringView.nodeButtons = nodeButtons

    local gScroll = CreateFrame("ScrollFrame", nil, gatheringView, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 12, -248); gScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    gatheringView.guideScroll = gScroll
    gatheringView.scrollChild = CreateFrame("Frame", nil, gScroll); gatheringView.scrollChild:SetSize(830, 1); gScroll:SetScrollChild(gatheringView.scrollChild)

    if ns.Trainers and ns.Trainers.CreatePanel then
        local gtp = ns.Trainers:CreatePanel(gatheringView)
        gtp:SetPoint("TOPLEFT", 12, -80)
        gtp:SetPoint("BOTTOMRIGHT", -12, 12)
        gatheringView.trainersPanel = gtp
    end

    -- LEGACY POINTS HOST SUB-VIEW
    legacyHostView = CreateFrame("Frame", nil, f)
    legacyHostView:SetPoint("TOPLEFT", 0, -40); legacyHostView:SetPoint("BOTTOMRIGHT", 0, 0)
    local lpPH = legacyHostView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); lpPH:SetPoint("TOPLEFT", 16, -16)
    lpPH:SetText("Legacy Points Cost Calculator will appear here once Modules\\LegacyPoints.lua is enabled."); lpPH:SetTextColor(0.7, 0.7, 0.7)

    -- LOCKPICKING SUB-VIEW
    lockpickingView = CreateFrame("Frame", nil, f)
    lockpickingView:SetPoint("TOPLEFT", 0, -40); lockpickingView:SetPoint("BOTTOMRIGHT", 0, 0)

    local lpBanner = CreateFrame("Frame", nil, lockpickingView, BackdropTemplateMixin and "BackdropTemplate")
    lpBanner:SetPoint("TOPLEFT", 12, -8); lpBanner:SetSize(854, 112); ns.UI:ApplyBackdrop(lpBanner, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    lockpickingView.headerTitle = lpBanner:CreateFontString(nil, "ARTWORK", "GameFontNormal"); lockpickingView.headerTitle:SetPoint("TOPLEFT", 12, -10)
    lockpickingView.capText = lpBanner:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); lockpickingView.capText:SetPoint("TOPLEFT", lockpickingView.headerTitle, "BOTTOMLEFT", 0, -4)
    lockpickingView.bannerText = lpBanner:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); lockpickingView.bannerText:SetPoint("TOPLEFT", lockpickingView.capText, "BOTTOMLEFT", 0, -6); lockpickingView.bannerText:SetWidth(735); lockpickingView.bannerText:SetJustifyH("LEFT")

    local lpMapBtn = CreateFrame("Button", nil, lpBanner, BackdropTemplateMixin and "BackdropTemplate")
    lpMapBtn:SetSize(86, 22); lpMapBtn:SetPoint("TOPRIGHT", -10, -10); ns.UI:ApplyBackdrop(lpMapBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local lpmbt = lpMapBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); lpmbt:SetPoint("CENTER"); lpmbt:SetText("Open Map")
    lpMapBtn:SetScript("OnClick", function() OpenFirstMatchingZoneMap(lockpickingView._displayStepZones or lockpickingView.bannerText:GetText() or "") end)

    local lpScroll = CreateFrame("ScrollFrame", nil, lockpickingView, "UIPanelScrollFrameTemplate")
    lpScroll:SetPoint("TOPLEFT", 12, -126); lpScroll:SetPoint("BOTTOMRIGHT", -30, 12)
    lockpickingView.scrollChild = CreateFrame("Frame", nil, lpScroll); lockpickingView.scrollChild:SetSize(830, 1); lpScroll:SetScrollChild(lockpickingView.scrollChild)

    anglerHostView = CreateFrame("Frame", nil, f)
    anglerHostView:SetPoint("TOPLEFT", 0, -40); anglerHostView:SetPoint("BOTTOMRIGHT", 0, 0)
    local placeholder = anglerHostView:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); placeholder:SetPoint("TOPLEFT", 16, -16)
    placeholder:SetText("Angler fishing suite will appear here once Modules\\Angler.lua is enabled."); placeholder:SetTextColor(0.7, 0.7, 0.7)

    SelectSubTab("CRAFTING")
    f:SetScript("OnShow", function() SelectSubTab(activeSubTab) end)
    return f
end

local function BuildSuggestionsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()

    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -14)
    title:SetText("Suggestions & Next Steps")

    local sub = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("LEFT", title, "RIGHT", 14, 0)
    sub:SetText("What you should work on right now across your professions, secondaries & Lockpicking.")
    sub:SetTextColor(0.7, 0.7, 0.7)

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -44)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    local scrollChild = CreateFrame("Frame", nil, scroll)
    scrollChild:SetSize(830, 1)
    scroll:SetScrollChild(scrollChild)

    local function RefreshSuggestions()
        local list = ns:GetNextStepSuggestions()
        for _, r in ipairs(suggRows) do r:Hide() end
        local y = 0
        for i, item in ipairs(list) do
            local row = suggRows[i]
            if not row then
                row = CreateFrame("Button", nil, scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(830, 64)
                suggRows[i] = row
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(32, 32)
                row.icon:SetPoint("LEFT", 12, 0)
                row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

                row.title = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
                row.title:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 12, 4)
                row.title:SetWidth(640)
                row.title:SetJustifyH("LEFT")

                row.detail = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                row.detail:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -4)
                row.detail:SetWidth(640)
                row.detail:SetJustifyH("LEFT")

                row.extra = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
                row.extra:SetPoint("TOPLEFT", row.detail, "BOTTOMLEFT", 0, -4)
                row.extra:SetWidth(640)
                row.extra:SetJustifyH("LEFT")

                row.shopBtn = CreateFrame("Button", nil, row, BackdropTemplateMixin and "BackdropTemplate")
                row.shopBtn:SetSize(106, 22)
                row.shopBtn:SetPoint("TOPRIGHT", -12, -10)
                ns.UI:ApplyBackdrop(row.shopBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
                local st = row.shopBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
                st:SetPoint("CENTER")
                st:SetText("Shopping List")

                row.openTxt = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
                row.openTxt:SetPoint("BOTTOMRIGHT", -14, 10)
                row.openTxt:SetText("OPEN GUIDE >")
            end

            ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, item.unlearned and ns.UI.COLORS.borderSoft or ns.UI.COLORS.border, 8)
            row.icon:SetTexture(item.icon or 134400)
            row.title:SetText(item.title)
            row.detail:SetText(item.detail)

            if item.mats and #item.mats > 0 then
                local matParts = {}
                for _, m in ipairs(item.mats) do
                    local have = SafeGetItemCount(m.id)
                    table.insert(matParts, string.format("%s%s %d/%d|r", have >= m.qty and "|cff44dd66" or "|cffffffff", m.name, have, m.qty))
                end
                row.extra:SetText("Materials: " .. table.concat(matParts, "   •   "))
                row.shopBtn:Show()
                row.shopBtn:SetScript("OnClick", function()
                    if not ns.TrackItem then return end
                    for _, m in ipairs(item.mats) do
                        ns:TrackItem(m.id, m.qty, item.stepName or item.profName)
                    end
                end)
            elseif item.tip and item.tip ~= "" then
                row.extra:SetText("Tip: " .. item.tip)
                row.shopBtn:Hide()
            else
                row.extra:SetText("Click to view trainer locations & step-by-step guide.")
                row.shopBtn:Hide()
            end

            row:SetScript("OnClick", function()
                ns:OpenProfessionGuide(item.profName, item.isGather)
            end)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            y = y + 70
            row:Show()
        end
        scrollChild:SetHeight(math.max(y, 1))
    end

    f:SetScript("OnShow", RefreshSuggestions)
    Professions._refreshSuggestions = RefreshSuggestions
    return f
end

-- Profession tier-cap popup, logon reminder & 300 mastery congratulatory alert
local capPopup = nil
local capPopupQueue = {}
local sessionCapNotified = {}
local loginBaselineDone = false

local function EnsureCapNotifyDB()
    JimJimCharDB = JimJimCharDB or {}
    JimJimCharDB.profCapNotify = JimJimCharDB.profCapNotify or {}
    JimJimCharDB.profCapNotify.congrats300 = JimJimCharDB.profCapNotify.congrats300 or {}
    return JimJimCharDB.profCapNotify
end

local function GetNextTierLabel(maxSkill)
    if maxSkill < 150 then return "Journeyman", 150
    elseif maxSkill < 225 then return "Expert", 225
    elseif maxSkill < 300 then return "Artisan", 300
    end
    return nil, nil
end

local function UpdateCapPopupDismissText()
    if not capPopup or not capPopup.dismissBtn or not capPopup.dismissBtn.txt then return end
    if #capPopupQueue > 0 then
        capPopup.dismissBtn.txt:SetText(string.format("Next (%d left)", #capPopupQueue))
    elseif capPopup._kind == "congrats300" then
        capPopup.dismissBtn.txt:SetText("Awesome!")
    else
        capPopup.dismissBtn.txt:SetText("Dismiss")
    end
end

local function ShowNextCapPopup()
    if capPopup and capPopup:IsShown() then
        UpdateCapPopupDismissText()
        return
    end
    local item = table.remove(capPopupQueue, 1)
    if not item then return end

    if not capPopup then
        local f = CreateFrame("Frame", "JimJimProfCapPopup", UIParent, BackdropTemplateMixin and "BackdropTemplate")
        f:SetSize(420, 134)
        f:SetPoint("TOP", UIParent, "TOP", 0, -135)
        f:SetFrameStrata("DIALOG")
        f:SetClampedToScreen(true)
        f:SetMovable(true)
        f:EnableMouse(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        ns.UI:ApplyBackdrop(f, ns.UI.COLORS.bg, ns.UI.COLORS.gold, 12)

        f.iconHolder = ns.UI:CreateFramedIcon(f, 40)
        f.iconHolder:SetPoint("TOPLEFT", 14, -16)

        f.title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        f.title:SetPoint("TOPLEFT", f.iconHolder, "TOPRIGHT", 12, 2)
        f.title:SetPoint("RIGHT", -32, 0)
        f.title:SetJustifyH("LEFT")
        f.title:SetWordWrap(false)

        f.body = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        f.body:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -6)
        f.body:SetPoint("RIGHT", -16, 0)
        f.body:SetJustifyH("LEFT")
        f.body:SetWordWrap(true)

        local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        closeBtn:SetSize(22, 22)
        closeBtn:SetPoint("TOPRIGHT", -4, -4)
        closeBtn:SetScript("OnClick", function()
            f:Hide()
            ShowNextCapPopup()
        end)

        local trainersBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        trainersBtn:SetSize(134, 24)
        trainersBtn:SetPoint("BOTTOMRIGHT", -118, 12)
        ns.UI:ApplyBackdrop(trainersBtn, { 0.24, 0.18, 0.06, 0.95 }, ns.UI.COLORS.gold, 6)
        trainersBtn.txt = trainersBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        trainersBtn.txt:SetPoint("CENTER")
        trainersBtn.txt:SetText("Open Trainers")
        trainersBtn.txt:SetTextColor(1, 0.88, 0.35)
        trainersBtn:SetScript("OnClick", function()
            local pName = f._profName
            f:Hide()
            if pName and ns.OpenProfessionTrainers then
                ns:OpenProfessionTrainers(pName)
            end
            ShowNextCapPopup()
        end)
        f.trainersBtn = trainersBtn

        local dismissBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        dismissBtn:SetSize(96, 24)
        dismissBtn:SetPoint("BOTTOMRIGHT", -14, 12)
        ns.UI:ApplyBackdrop(dismissBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        dismissBtn.txt = dismissBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        dismissBtn.txt:SetPoint("CENTER")
        dismissBtn.txt:SetText("Dismiss")
        dismissBtn:SetScript("OnClick", function()
            f:Hide()
            ShowNextCapPopup()
        end)
        f.dismissBtn = dismissBtn

        capPopup = f
    end

    capPopup._profName = item.profName
    capPopup._kind = item.kind
    capPopup.iconHolder.tex:SetTexture(item.icon or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[item.profName]) or 134400)
    capPopup.title:SetText(item.title)
    capPopup.body:SetText(item.body)

    if item.kind == "congrats300" then
        ns.UI:SetBackdropColors(capPopup, { 0.06, 0.14, 0.08, 0.97 }, { 0.35, 0.92, 0.48, 1.0 })
        capPopup.title:SetTextColor(0.35, 1.0, 0.50)
        capPopup.trainersBtn:Hide()
    else
        ns.UI:SetBackdropColors(capPopup, ns.UI.COLORS.bg, ns.UI.COLORS.gold)
        capPopup.title:SetTextColor(1.0, 0.85, 0.30)
        capPopup.trainersBtn:Show()
    end
    UpdateCapPopupDismissText()
    capPopup:Show()

    if PlaySound and SOUNDKIT then
        local soundID = (item.kind == "congrats300") and (SOUNDKIT.LEVELUP or 888) or (SOUNDKIT.READY_CHECK or 8960)
        pcall(PlaySound, soundID)
    end
end

local function EnqueueCapPopup(entry)
    if capPopup and capPopup:IsShown() and capPopup._profName == entry.profName and capPopup._kind == entry.kind then
        return
    end
    for _, q in ipairs(capPopupQueue) do
        if q.profName == entry.profName and q.kind == entry.kind then
            return
        end
    end
    table.insert(capPopupQueue, entry)
    ShowNextCapPopup()
end

local function CheckProfessionCapNotifications(isLoginCheck)
    if not Professions._enabled then return end
    local db = EnsureCapNotifyDB()
    local profs = GetMyProfessions()

    if isLoginCheck and #profs == 0 and not Professions._loginRetryDone then
        Professions._loginRetryDone = true
        if C_Timer and C_Timer.After then
            C_Timer.After(3, function() CheckProfessionCapNotifications(true) end)
        end
        return
    end

    for _, p in ipairs(profs) do
        local name = p.name
        local skill = p.skill or 0
        local maxSkill = p.maxSkill or 0
        local icon = p.icon
        if name and maxSkill > 0 then
            if skill < 250 and db.congrats300[name] then
                db.congrats300[name] = nil
            end

            if skill >= 300 then
                sessionCapNotified[name] = nil
                if isLoginCheck then
                    db.congrats300[name] = true
                elseif not db.congrats300[name] and loginBaselineDone then
                    db.congrats300[name] = true
                    ns:Print(string.format("|cff44ff66Congratulations!|r You reached |cffffd700300|r in |cffe6c052%s|r!", name))
                    EnqueueCapPopup({
                        kind = "congrats300",
                        profName = name,
                        icon = icon,
                        title = string.format("Congratulations! %s %d!", name, skill),
                        body = string.format("You have mastered %s and reached maximum skill (%d / %d)! Well done!", name, skill, maxSkill),
                    })
                end
            elseif maxSkill < 300 and skill >= maxSkill then
                if sessionCapNotified[name] ~= maxSkill then
                    sessionCapNotified[name] = maxSkill
                    local nextRank, nextCap = GetNextTierLabel(maxSkill)
                    local nextStr = nextRank and string.format("%s (%d)", nextRank, nextCap) or "the next tier"
                    local title, body
                    if isLoginCheck then
                        title = string.format("Reminder: %s Capped (%d / %d)", name, skill, maxSkill)
                        body = string.format("Your %s skill is at its current max (%d / %d). Train %s to continue leveling.\n\nVisit the Trainers tab for %s in JimJim for trainer locations.", name, skill, maxSkill, nextStr, name)
                    else
                        title = string.format("%s Max Reached (%d / %d)!", name, skill, maxSkill)
                        body = string.format("You have reached the max for your current tier of %s! Train %s to keep leveling.\n\nVisit the Trainers tab for %s in JimJim for trainer locations.", name, nextStr, name)
                    end
                    EnqueueCapPopup({
                        kind = isLoginCheck and "reminder" or "cap",
                        profName = name,
                        icon = icon,
                        title = title,
                        body = body,
                    })
                end
            else
                sessionCapNotified[name] = nil
                if capPopup and capPopup:IsShown() and capPopup._profName == name and capPopup._kind ~= "congrats300" then
                    capPopup:Hide()
                    ShowNextCapPopup()
                end
            end
        end
    end

    if isLoginCheck then
        loginBaselineDone = true
    end
end

local lootFrame = CreateFrame("Frame")
lootFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if not Professions._enabled then return end
    if event == "PLAYER_ENTERING_WORLD" then
        local isInitialLogin, isReloadingUi = arg1, arg2
        if not loginBaselineDone and (isInitialLogin or isReloadingUi) then
            if C_Timer and C_Timer.After then
                C_Timer.After(2.5, function() CheckProfessionCapNotifications(true) end)
            else
                CheckProfessionCapNotifications(true)
            end
        end
        return
    end
    if event == "BAG_UPDATE_DELAYED" or event == "SKILL_LINES_CHANGED" or event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        if profFrame and profFrame:IsShown() then
            if activeSubTab == "CRAFTING" then RefreshCraftingView()
            elseif activeSubTab == "GATHERING" then RefreshGatheringView()
            elseif activeSubTab == "LOCKPICKING" then RefreshLockpickingView()
            elseif activeSubTab == "LEGACY" and Professions._legacyRefresh then Professions._legacyRefresh() end
        end
        if (event == "BAG_UPDATE_DELAYED" or event == "SKILL_LINES_CHANGED") and Professions._refreshSuggestions and ns.mainFrame and ns.mainFrame:IsShown() and ns.activeTab == "Suggestions" then
            Professions._refreshSuggestions()
        end
        if event == "SKILL_LINES_CHANGED" then
            CheckProfessionCapNotifications(false)
        end
        return
    end
    local msg = arg1
    if event ~= "CHAT_MSG_LOOT" or not farming.active then return end
    if issecretvalue and issecretvalue(msg) then return end
    if not msg or not msg:find("You receive", 1, true) then return end

    local link = msg:match("(|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r)") or msg:match("(|Hitem:[^|]+|h%[[^%]]+%]|h)")
    if not link then return end
    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID then return end

    local qty = tonumber(msg:match("|h|rx(%d+)") or msg:match("x(%d+)%.?$")) or 1
    local name, _, _, _, _, _, _, _, _, tex = ns:SafeGetItemInfo(itemID)
    local unitPrice = GetAuctionOrVendorPrice(itemID, link)

    if not farming.items[itemID] then
        farming.items[itemID] = { itemID = itemID, name = name or ("Item #" .. itemID), link = link, icon = tex or SafeGetItemIcon(itemID), count = 0, unitPrice = unitPrice }
    else
        if name then farming.items[itemID].name = name end
        if unitPrice > 0 and farming.items[itemID].unitPrice == 0 then farming.items[itemID].unitPrice = unitPrice end
    end
    farming.items[itemID].count = farming.items[itemID].count + qty
    farming.totalItems = farming.totalItems + qty
    farming.totalValue = farming.totalValue + (unitPrice * qty)
    RefreshFarmingWindow()
end)

function Professions:OnEnable()
    lootFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    lootFrame:RegisterEvent("CHAT_MSG_LOOT")
    lootFrame:RegisterEvent("BAG_UPDATE_DELAYED")
    lootFrame:RegisterEvent("SKILL_LINES_CHANGED")
    lootFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    lootFrame:RegisterEvent("ZONE_CHANGED")
    ns:RegisterTab("Professions", BuildProfessionsTab, function()
        if profFrame and profFrame.SelectSubTab then profFrame.SelectSubTab(activeSubTab) end
    end)
    ns:RegisterTab("Suggestions", BuildSuggestionsTab, function()
        if Professions._refreshSuggestions then Professions._refreshSuggestions() end
    end)
end

function Professions:OnDisable()
    lootFrame:UnregisterAllEvents()
    if capPopup then capPopup:Hide() end
    if farming.active then
        farming.elapsedBeforePause = GetFarmElapsed()
        farming.active = false
    end
    if farmFrame then farmFrame:Hide() end
end