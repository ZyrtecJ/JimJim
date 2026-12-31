local ADDON_NAME, ns = ...

ns.addonTitle = "JimJim"
local rawVersion = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version"))
    or (GetAddOnMetadata and GetAddOnMetadata(ADDON_NAME, "Version"))
    or ""
-- Split the placeholder literal so BigWigsMods/packager does not replace it inside Core.lua
if rawVersion == ("@" .. "project-version@") or rawVersion == "" then
    rawVersion = "1.1.0-dev"
else
    rawVersion = rawVersion:gsub("^[vV]", "")
end
ns.version = rawVersion
ns.modules = {}
ns.moduleOrder = {}

-- Shared vendor buy prices (copper) for common Classic / WoW Forever crafting reagents
ns.VENDOR_BUY_PRICES = {
    [159]    = 25,    -- Refreshing Spring Water
    [1179]   = 125,   -- Ice Cold Milk
    [2320]   = 10,    -- Coarse Thread
    [2321]   = 100,   -- Fine Thread
    [4291]   = 500,   -- Silken Thread
    [8343]   = 2000,  -- Heavy Silken Thread
    [14341]  = 5000,  -- Rune Thread
    [2678]   = 10,    -- Mild Spices
    [2692]   = 40,    -- Hot Spices
    [3713]   = 160,   -- Soothing Spices
    [3371]   = 4,     -- Empty Vial
    [3372]   = 40,    -- Leaded Vial
    [8925]   = 500,   -- Crystal Vial
    [4289]   = 50,    -- Salt
    [8150]   = 500,   -- Deeprock Salt
    [2880]   = 100,   -- Weak Flux
    [3466]   = 2000,  -- Strong Flux
    [3857]   = 500,   -- Coal
    [4470]   = 38,    -- Simple Wood
    [11291]  = 4500,  -- Star Wood
    [17034]  = 200,   -- Maple Seed
    [17035]  = 400,   -- Stranglethorn Seed
    [247786] = 50,    -- Mote of Magic (WoW Forever)
    [6217]   = 124,   -- Copper Rod
    [2604]   = 50,    -- Red Dye
    [2605]   = 100,   -- Green Dye
    [4340]   = 350,   -- Gray Dye
    [4341]   = 500,   -- Yellow Dye
    [4342]   = 2500,  -- Purple Dye
    [6260]   = 50,    -- Blue Dye
    [6261]   = 1000,  -- Orange Dye
    [2324]   = 25,    -- Bleach
    [2325]   = 1000,  -- Black Dye
    [10290]  = 2500,  -- Pink Dye
    [2723]   = 50,    -- Bottle of Dalaran Noir
    [8932]   = 400,   -- Alterac Swiss
    [30817]  = 25,    -- Simple Flour
    [4399]   = 200,   -- Wooden Stock
    [4400]   = 2000,  -- Heavy Stock
    [5956]   = 18,    -- Blacksmith Hammer
    [6256]   = 23,    -- Fishing Pole
    [6530]   = 100,   -- Nightcrawlers
    [6529]   = 50,    -- Shiny Bauble
    [6532]   = 250,   -- Bright Baubles
    [16072]  = 10000, -- Expert Cookbook
    [16083]  = 10000, -- Expert Fishing - The Bass and You
    [16084]  = 10000, -- Expert First Aid - Under Wraps
    [16112]  = 2200,  -- Manual: Heavy Silk Bandage
    [16113]  = 5000,  -- Manual: Mageweave Bandage
}

-- Items occasionally stocked in LIMITED quantities by profession/trade vendors
-- (Not guaranteed unlimited stock, so NOT assumed as primary vendor supply — shown as a helpful tip)
ns.LIMITED_VENDOR_ITEMS = {
    [4357]   = 16,    -- Rough Blasting Powder (Engineering Supplies, limited stock)
    [4364]   = 48,    -- Coarse Blasting Powder (Engineering Supplies, limited stock)
    [4363]   = 200,   -- Copper Modulator (Engineering Supplies, limited stock)
    [4371]   = 200,   -- Bronze Tube (Engineering Supplies, limited stock)
}

function ns:IsHorde()
    return UnitFactionGroup("player") == "Horde"
end

function ns:GetRealmFactionKey()
    return (GetRealmName() or "Realm") .. ":" .. (UnitFactionGroup("player") or "Neutral")
end

function ns:SafeGetItemInfo(itemRef)
    if not itemRef then return nil end
    if C_Item and C_Item.GetItemInfo then return C_Item.GetItemInfo(itemRef) end
    if GetItemInfo then return GetItemInfo(itemRef) end
    return nil
end

function ns:SafeGetItemCount(itemID, includeBank)
    if not itemID then return 0 end
    if includeBank == nil then includeBank = true end
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, includeBank) or 0
    end
    if GetItemCount then
        return GetItemCount(itemID, includeBank) or 0
    end
    return 0
end

function ns:SafeGetItemIcon(itemID)
    if not itemID then return 134400 end
    if C_Item and C_Item.GetItemIconByID then
        local ic = C_Item.GetItemIconByID(itemID)
        if ic and ic ~= 134400 then return ic end
    end
    if GetItemIcon then
        local ic = GetItemIcon(itemID)
        if ic and ic ~= 134400 then return ic end
    end
    local _, _, _, _, _, _, _, _, _, tex = ns:SafeGetItemInfo(itemID)
    if tex and tex ~= 134400 then return tex end
    return 134400
end

function ns:SafeGetItemSellPrice(itemID)
    if not itemID then return 0 end
    local _, _, _, _, _, _, _, _, _, _, sellPrice = ns:SafeGetItemInfo(itemID)
    return tonumber(sellPrice) or 0
end

function ns:RequestItemData(itemID)
    if itemID and C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end
end

-- Real in-game crafted/output item IDs for Professions, Favorites, Codex, Legacy Points & Camping
ns.RECIPE_OUTPUT_IDS = {
    -- Blacksmithing
    ["Rough Sharpening Stone"]      = 2862,
    ["Rough Grinding Stone"]        = 3470,
    ["Copper Bracers"]              = 2853,
    ["Copper Chain Belt"]           = 2851,
    ["Coarse Sharpening Stone"]     = 2863,
    ["Coarse Grinding Stone"]       = 3478,
    ["Runed Copper Belt"]           = 2854,
    ["Rough Bronze Leggings"]       = 2865,
    ["Rough Bronze Boots"]          = 6350,
    ["Rough Bronze Shoulders"]      = 2868,
    ["Patterned Bronze Bracers"]    = 2869,
    ["Heavy Grinding Stone"]        = 3486,
    ["Silvered Bronze Shoulders"]   = 3481,
    ["Silvered Bronze Boots"]       = 3482,
    ["Bronze Warhammer"]            = 3487,
    ["Silvered Bronze Gauntlets"]   = 3483,
    ["Golden Rod"]                  = 11128,
    ["Green Iron Bracers"]          = 3835,
    ["Solid Grinding Stone"]        = 7966,
    ["Solid Sharpening Stone"]      = 7964,
    ["Solid Weightstone"]           = 7965,
    ["Golden Scale Bracers"]        = 6040,
    ["Mithril Plate Pants"]         = 7921,
    ["Mithril Spurs"]               = 7969,
    ["Heavy Mithril Axe"]           = 7941,
    ["Mithril Coif"]                = 7922,
    ["Heavy Mithril Boots"]         = 7936,
    ["Big Black Mace"]              = 7945,
    ["Dazzling Mithril Rapier"]     = 7944,
    ["Runed Mithril Hammer"]        = 7946,
    ["Imperial Plate Belt"]         = 12424,
    ["Imperial Plate Bracers"]      = 12425,
    ["Imperial Plate Boots"]        = 12426,
    ["Imperial Plate Leggings"]     = 12429,
    ["Dense Sharpening Stone"]      = 12404,
    ["Dense Weightstone"]           = 12643,
    ["Thorium Belt"]                = 12406,
    ["Thorium Bracers"]             = 12408,
    ["Thorium Leggings"]            = 12414,
    ["Radiant Boots"]               = 12419,
    ["Radiant Leggings"]            = 12420,
    ["Lionheart Helm"]              = 12640,
    ["Arcanite Reaper"]             = 12784,

    -- Engineering
    ["Rough Blasting Powder"]       = 4357,
    ["Rough Dynamite"]              = 4358,
    ["Handful of Copper Bolts"]     = 4359,
    ["Copper Tube"]                 = 4361,
    ["Arclight Spanner"]            = 6219,
    ["Gyromatic Micro-Adjustor"]    = 10498,
    ["Rough Copper Bomb"]           = 4360,
    ["Coarse Blasting Powder"]      = 4364,
    ["Coarse Dynamite"]             = 4365,
    ["Silver Contact"]              = 4404,
    ["Flying Tiger Goggles"]        = 4368,
    ["Bronze Tube"]                 = 4371,
    ["Small Bronze Bomb"]           = 4374,
    ["Standard Scope"]              = 4406,
    ["Heavy Blasting Powder"]       = 4377,
    ["Heavy Dynamite"]              = 4378,
    ["Whirring Bronze Gizmo"]       = 4375,
    ["Bronze Framework"]            = 4382,
    ["Explosive Sheep"]             = 4384,
    ["Solid Blasting Powder"]       = 10505,
    ["Iron Grenade"]                = 4390,
    ["Mithril Tube"]                = 10559,
    ["Unstable Trigger"]            = 10560,
    ["Mithril Casing"]              = 10561,
    ["Mithril Frag Bomb"]           = 10514,
    ["Hi-Explosive Bomb"]           = 10562,
    ["Dense Blasting Powder"]       = 15992,
    ["Thorium Widget"]              = 15994,
    ["Thorium Grenade"]             = 15993,
    ["Thorium Tube"]                = 16000,
    ["Thorium Shells"]              = 15997,

    -- Tailoring
    ["Bolt of Linen Cloth"]         = 2996,
    ["Linen Belt"]                  = 7026,
    ["Brown Linen Pants"]           = 4343,
    ["Heavy Linen Gloves"]          = 4307,
    ["Reinforced Linen Cape"]       = 2580,
    ["Bolt of Woolen Cloth"]        = 2997,
    ["Woolen Cape"]                 = 2584,
    ["Double-stitched Woolen Shoulders"] = 4314,
    ["Gray Woolen Shirt"]           = 2587,
    ["Bolt of Silk Cloth"]          = 4305,
    ["Azure Silk Hood"]             = 7048,
    ["Silk Headband"]               = 7050,
    ["Small Silk Pack"]             = 4245,
    ["Bolt of Mageweave"]           = 4339,
    ["Crimson Silk Vest"]           = 7058,
    ["Crimson Silk Pantaloons"]     = 7062,
    ["Black Mageweave Leggings"]    = 9999,
    ["Black Mageweave Shoulders"]   = 10028,
    ["Bolt of Runecloth"]           = 14048,
    ["Red Mageweave Bag"]           = 10050,
    ["Brightcloth Cloak"]           = 14103,
    ["Runecloth Belt"]              = 13856,
    ["Runecloth Gloves"]            = 13863,
    ["Runecloth Bag"]               = 14046,
    ["Runecloth Headband"]          = 13866,
    ["Runecloth Cuffs"]             = 254123,
    ["Runecloth Shoulders"]         = 13867,
    ["Wizardweave Turban"]          = 14130,
    ["Mooncloth"]                   = 14342,
    ["Swarmtender's Cord"]          = 275608,
    ["Swarmtender's Footpads"]      = 275609,
    ["Swarmtender's Gloves"]        = 275607,
    ["Venomspew Cord"]              = 275605,
    ["Venomspew Footpads"]          = 275606,
    ["Venomspew Gloves"]            = 275604,

    -- Leatherworking
    ["Light Armor Kit"]             = 2304,
    ["Light Leather"]               = 2318,
    ["Heavy Leather"]               = 4234,
    ["Handstitched Leather Cloak"]  = 7276,
    ["Embossed Leather Gloves"]     = 4239,
    ["Embossed Leather Pants"]      = 4242,
    ["Cured Light Hide"]            = 4231,
    ["Fine Leather Belt"]           = 4246,
    ["Cured Medium Hide"]           = 4233,
    ["Cured Heavy Hide"]            = 4236,
    ["Dark Leather Boots"]          = 2315,
    ["Dark Leather Belt"]           = 4249,
    ["Dark Leather Pants"]          = 5961,
    ["Hillman's Cloak"]             = 3719,
    ["Hillman's Leather Gloves"]    = 4247,
    ["Medium Armor Kit"]            = 2313,
    ["Heavy Armor Kit"]             = 4265,
    ["Thick Armor Kit"]             = 8173,
    ["Barbaric Shoulders"]          = 5964,
    ["Barbaric Leggings"]           = 5963,
    ["Barbaric Harness"]            = 5739,
    ["Guardian Gloves"]             = 5966,
    ["Nightscape Tunic"]            = 8175,
    ["Nightscape Headband"]         = 8176,
    ["Nightscape Pants"]            = 8193,
    ["Rugged Armor Kit"]            = 15564,
    ["Wicked Leather Bracers"]      = 15084,
    ["Wicked Leather Gauntlets"]    = 15083,
    ["Wicked Leather Headband"]     = 15086,
    ["Wicked Leather Belt"]         = 15088,
    ["Runic Leather Headband"]      = 15094,
    ["Blue Suede Shoes"]            = 252467,
    ["Blue Suede Bracers"]          = 252559,
    ["Blue Suede Shoulders"]        = 252554,
    ["Blue Suede Hat"]              = 252482,
    ["Tooled Leather Boots"]        = 252545,
    ["Tooled Leather Bracers"]      = 252557,

    -- Alchemy
    ["Minor Healing Potion"]        = 118,
    ["Elixir of Minor Force"]       = 2457,
    ["Elixir of Minor Defense"]     = 5997,
    ["Minor Mana Potion"]           = 2455,
    ["Lesser Healing Potion"]       = 858,
    ["Elixir of Minor Fortitude"]   = 2458,
    ["Rage Potion"]                 = 5631,
    ["Blackmouth Oil"]              = 6370,
    ["Elixir of Wisdom"]            = 3383,
    ["Elixir of Water Breathing"]   = 5996,
    ["Healing Potion"]              = 929,
    ["Lesser Mana Potion"]          = 3385,
    ["Elixir of Lesser Agility"]    = 3390,
    ["Fire Oil"]                    = 6371,
    ["Elixir of Fire Power"]        = 6373,
    ["Greater Healing Potion"]      = 1710,
    ["Mana Potion"]                 = 3827,
    ["Elixir of Agility"]           = 8949,
    ["Nature Protection Potion"]    = 6052,
    ["Philosopher's Stone"]         = 9149,
    ["Elixir of Detect Demon"]      = 9233,
    ["Elixir of Greater Intellect"] = 9179,
    ["Stonescale Oil"]              = 13423,
    ["Elixir of Greater Defense"]   = 13445,
    ["Elixir of Superior Defense"]  = 13445,
    ["Superior Mana Potion"]        = 13443,
    ["Major Healing Potion"]        = 13446,
    ["Transmute: Arcanite"]         = 12360,
    ["Transmute Arcanite"]          = 12360,
    ["Flask of the Titans"]         = 13510,

    -- First Aid
    ["Linen Bandage"]               = 1251,
    ["Heavy Linen Bandage"]         = 2581,
    ["Wool Bandage"]                = 3530,
    ["Anti-Venom"]                  = 6452,
    ["Simple Poultice"]             = 255716,
    ["Heavy Wool Bandage"]          = 3531,
    ["Expert First Aid - Under Wraps"] = 16084,
    ["Silk Bandage"]                = 6450,
    ["Heavy Silk Bandage"]          = 6451,
    ["Mageweave Bandage"]           = 8544,
    ["Heavy Mageweave Bandage"]     = 8545,
    ["Runecloth Bandage"]           = 14529,
    ["Heavy Runecloth Bandage"]     = 14530,

    -- Enchanting
    ["Runed Copper Rod"]            = 6218,
    ["Runed Silver Rod"]            = 6339,
    ["Runed Golden Rod"]            = 11130,
    ["Runed Truesilver Rod"]        = 11145,
    ["Runed Arcanite Rod"]          = 16207,
    ["Lesser Magic Wand"]           = 11287,
    ["Greater Magic Wand"]          = 11288,
    ["Minor Mana Oil"]              = 20745,
    ["Lesser Wizard Oil"]           = 20746,
    ["Lesser Mana Oil"]             = 20747,
    ["Wizard Oil"]                  = 20750,

    -- Cooking & Books
    ["Brilliant Smallfish"]         = 6290,
    ["Slitherskin Mackerel"]        = 787,
    ["Charred Wolf Meat"]           = 2679,
    ["Roasted Boar Meat"]           = 2681,
    ["Smoked Bear Meat"]            = 6890,
    ["Boiled Clams"]                = 5525,
    ["Coyote Steak"]                = 2684,
    ["Longjaw Mud Snapper"]         = 4592,
    ["Rainbow Fin Albacore"]        = 5095,
    ["Crab Cake"]                   = 2683,
    ["Dry Pork Ribs"]               = 2687,
    ["Bristle Whisker Catfish"]     = 4593,
    ["Expert Cookbook"]             = 16072,
    ["Expert Fishing - The Bass and You"] = 16083,
    ["Lean Wolf Steak"]             = 12209,
    ["Curiously Tasty Omelet"]      = 3665,
    ["Goblin Deviled Clams"]        = 5527,
    ["Roast Raptor"]                = 12210,
    ["Mithril Headed Trout"]        = 8364,
    ["Mithril Head Trout"]          = 8364,
    ["Spotted Yellowtail"]          = 6887,
    ["Filet of Redgill"]            = 13930,
    ["Nightfin Soup"]               = 13931,

    -- WoW Forever Camping Items & Stations
    ["Basic Campfire Kit"]          = 279981,
    ["Journeyman Campfire Kit"]     = 279961,
    ["Expert Campfire Kit"]         = 279974,
    ["Cookie's Feast"]              = 279957,
    ["Iron Oven"]                   = 279982,
    ["Mana Well"]                   = 279956,
    ["Fermenter"]                   = 279970,
    ["Alchemy Laboratory"]          = 279990,
    ["Sharpening Wheel"]            = 279944,
    ["Anvil"]                       = 279988,
    ["Master Forge"]                = 279955,
    ["Enchanted Lute"]              = 279976,
    ["Arcane Salvager"]             = 279985,
    ["Arcane Forge"]                = 279987,
    ["Reagent Bot"]                 = 279950,
    ["Repair Bot"]                  = 279949,
    ["Anarchist's Workbench"]       = 279989,
    ["Camp Tent"]                   = 279978,
    ["Tanning Rack"]                = 279941,
    ["Sewing Machine"]              = 279945,
    ["Faction Banner"]              = 279973,
    ["Spinning Wheel"]              = 279943,
    ["Loom"]                        = 279959,
    ["Incense Candle"]              = 279962,
    ["Greenhouse"]                  = 279964,
    ["Seed Hybridizer"]             = 279947,
    ["Lodestone"]                   = 279960,
    ["Rock Garden"]                 = 279948,
    ["Molten Foundry"]              = 279952,
    ["Camp Chair"]                  = 279979,
    ["Field Guide"]                 = 279969,
    ["Trapper's Workbench"]         = 279938,
    ["First Aid Kit"]               = 279968,
    ["Toxin Study"]                 = 279940,
    ["Plague Doctor's Laboratory"]  = 279951,
    ["Fish Bowl"]                   = 279967,
    ["Fishing Rack"]                = 279965,
    ["Fishing Hut"]                 = 279966,
}

local recipeOutputLower = nil
function ns:GetRecipeOutputItemID(name)
    if type(name) ~= "string" or name == "" then return nil end
    local direct = ns.RECIPE_OUTPUT_IDS[name]
    if direct then return direct end

    if not recipeOutputLower then
        recipeOutputLower = {}
        for k, v in pairs(ns.RECIPE_OUTPUT_IDS) do
            recipeOutputLower[string.lower(k)] = v
        end
    end

    local clean = strtrim and strtrim(name) or name:match("^%s*(.-)%s*$")
    clean = clean:gsub("^%[Prep Craft%]%s*", "")
    clean = clean:gsub("^Camp Station:%s*", "")
    clean = clean:gsub("^Recipe:%s*", "")
    while true do
        local stripped = clean:gsub("%s*%([^)]*%)%s*$", "")
        if stripped == clean then break end
        clean = stripped
    end
    clean = strtrim and strtrim(clean) or clean:match("^%s*(.-)%s*$")

    local found = ns.RECIPE_OUTPUT_IDS[clean] or recipeOutputLower[string.lower(clean)]
    if found then return found end

    -- Handle slash alternatives such as "Swarmtender's / Venomspew Gloves"
    local a, rest = clean:match("^([^/]+)%s*/%s*%S+%s+(.+)$")
    if a and rest then
        local first = (strtrim and strtrim(a) or a:match("^%s*(.-)%s*$")) .. " " .. rest
        found = ns.RECIPE_OUTPUT_IDS[first] or recipeOutputLower[string.lower(first)]
        if found then return found end
    end

    return nil
end

function ns:GetRecipeIcon(name, profName, explicitItemID, fallbackMatID)
    if explicitItemID then
        return ns:SafeGetItemIcon(explicitItemID)
    end
    local outID = ns:GetRecipeOutputItemID(name)
    if outID then
        return ns:SafeGetItemIcon(outID)
    end
    if type(name) == "string" then
        if name:match("^Enchant ") then
            return 135913
        end
        if name:find("Artisan Quest:", 1, true)
            or name:find("Artisan Fishing Quest:", 1, true)
            or name:find("Artisan Enchanting:", 1, true) then
            return (ns.UI and ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[profName]) or 134400
        end
    end
    if fallbackMatID then
        return ns:SafeGetItemIcon(fallbackMatID)
    end
    return (ns.UI and ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[profName]) or 134400
end

local PROF_SKILL_LINE_IDS = {
    ["Alchemy"]        = 171,
    ["Blacksmithing"]  = 164,
    ["Enchanting"]     = 333,
    ["Engineering"]    = 202,
    ["Leatherworking"] = 165,
    ["Tailoring"]      = 197,
    ["Cooking"]        = 185,
    ["First Aid"]      = 129,
    ["Mining"]         = 186,
    ["Smelting"]       = 186,
}

function ns:GetMyProfessions()
    local map = {}
    if GetProfessions and GetProfessionInfo then
        local p1, p2, arch, fish, cook, fa = GetProfessions()
        for _, idx in ipairs({ p1, p2, arch, fish, cook, fa }) do
            if idx then
                local name, icon, skill, maxSkill, _, _, skillLine = GetProfessionInfo(idx)
                if name then
                    map[name] = { skill = skill or 0, max = maxSkill or 0, icon = icon, index = idx, skillLine = skillLine or PROF_SKILL_LINE_IDS[name] }
                end
            end
        end
    elseif GetNumSkillLines and GetSkillLineInfo then
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, skillRank, _, _, skillMaxRank = GetSkillLineInfo(i)
            if name and not isHeader and skillMaxRank and skillMaxRank > 0 then
                map[name] = { skill = skillRank or 0, max = skillMaxRank or 0, icon = ns.UI and ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[name], skillLine = PROF_SKILL_LINE_IDS[name] }
            end
        end
    end
    return map
end

function ns:GetLockpickingSkill()
    local playerLevel = (UnitLevel and UnitLevel("player")) or 60
    local levelCap = math.min(300, playerLevel * 5)

    -- WoW Forever 1.60.1 (Dragonflight/Modern client): SkillLineID 633 = Lockpicking
    if C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID then
        local ok, info = pcall(C_TradeSkillUI.GetProfessionInfoBySkillLineID, 633)
        if ok and type(info) == "table" and ((info.skillLevel or 0) > 0 or ((info.maxSkillLevel or 0) > 0 and IsSpellKnown and IsSpellKnown(1804))) then
            return info.skillLevel or 0, (info.maxSkillLevel and info.maxSkillLevel > 0) and info.maxSkillLevel or levelCap, true
        end
    end

    -- Fallback: C_SkillInfo or legacy Classic GetNumSkillLines / GetSkillLineInfo
    local getNum = (C_SkillInfo and C_SkillInfo.GetNumSkillLines) or GetNumSkillLines
    local getInfo = (C_SkillInfo and C_SkillInfo.GetSkillLineInfo) or GetSkillLineInfo
    if getNum and getInfo then
        local okN, num = pcall(getNum)
        if okN and num then
            for i = 1, num do
                local okI, skillName, isHeader, _, skillRank, _, _, skillMaxRank = pcall(getInfo, i)
                if okI then
                    if type(skillName) == "table" then
                        if not skillName.isHeader and skillName.name == "Lockpicking" then
                            return skillName.rank or skillName.skillRank or 0, skillName.maxRank or skillName.skillMaxRank or levelCap, true
                        end
                    elseif not isHeader and skillName == "Lockpicking" then
                        return skillRank or 0, skillMaxRank or levelCap, true
                    end
                end
            end
        end
    end

    local knowsSpell = (IsSpellKnown and IsSpellKnown(1804)) or false
    return knowsSpell and 1 or 0, levelCap, knowsSpell
end

-- Single UIParent-parented SecureActionButton overlay so opening professions works
-- via genuine spell cast WITHOUT ever placing a protected child inside JimJimMainFrame
-- (keeping JimJimMainFrame 100% closable during combat!).
local profSecureOverlay = nil
local profSecureOwner = nil

local function HideProfSecureOverlay()
    profSecureOwner = nil
    if profSecureOverlay and not InCombatLockdown() then
        profSecureOverlay:ClearAllPoints()
        profSecureOverlay:Hide()
    end
end

local function EnsureProfSecureOverlay()
    if profSecureOverlay then return profSecureOverlay end
    local ov = CreateFrame("Button", "JimJimProfSecureOverlay", UIParent, "SecureActionButtonTemplate")
    ov:SetFrameStrata("FULLSCREEN_DIALOG")
    ov:RegisterForClicks("AnyDown", "AnyUp")
    ov:SetAttribute("type", "spell")
    ov:Hide()

    local hl = ov:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.90, 0.50, 0.14)

    ov:SetScript("OnLeave", function()
        GameTooltip:Hide()
        HideProfSecureOverlay()
    end)
    ov:SetScript("PostClick", function(self)
        local rID = self._recipeID
        if rID and C_TradeSkillUI and C_TradeSkillUI.OpenRecipe and C_Timer and C_Timer.After then
            C_Timer.After(0.12, function()
                pcall(C_TradeSkillUI.OpenRecipe, rID)
            end)
        end
    end)
    ov:SetScript("OnEnter", function(self)
        if self._profName then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("Open " .. self._profName, 1, 0.85, 0.35)
            GameTooltip:AddLine("Click to open your " .. self._profName .. " crafting window.", 0.85, 0.85, 0.85)
            GameTooltip:Show()
        end
    end)

    local combatEv = CreateFrame("Frame")
    combatEv:RegisterEvent("PLAYER_REGEN_DISABLED")
    combatEv:SetScript("OnEvent", function()
        HideProfSecureOverlay()
    end)

    profSecureOverlay = ov
    return ov
end

function ns:BindProfessionOpenOverlay(btn, getTargetFn)
    if not btn or btn._jjProfOverlayBound then return end
    btn._jjProfOverlayBound = true

    btn:HookScript("OnEnter", function(self)
        if InCombatLockdown() then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("In Combat", 1, 0.45, 0.35)
            GameTooltip:AddLine("Finish combat to open your crafting window.", 0.85, 0.85, 0.85)
            GameTooltip:Show()
            return
        end
        local profName, recipeID
        if type(getTargetFn) == "function" then
            profName, recipeID = getTargetFn(self)
        else
            profName = self._profName
            recipeID = self._recipeID
        end
        if not profName or profName == "" then return end

        local ov = EnsureProfSecureOverlay()
        profSecureOwner = self
        ov._profName = profName
        ov._recipeID = recipeID
        ov:SetAttribute("type", "spell")
        ov:SetAttribute("spell", profName)
        ov:ClearAllPoints()
        ov:SetAllPoints(self)
        ov:SetFrameStrata("DIALOG")
        ov:SetFrameLevel(500)
        ov:Show()
    end)

    btn:HookScript("OnHide", function(self)
        if profSecureOwner == self then
            HideProfSecureOverlay()
        end
    end)
end

function ns:OpenProfessionWindow(profName, recipeID)
    if InCombatLockdown() then
        ns:Print("|cffff9933Cannot open crafting window while in combat.|r")
        return false
    end
    if recipeID and C_TradeSkillUI and C_TradeSkillUI.OpenRecipe then
        local ok = pcall(C_TradeSkillUI.OpenRecipe, recipeID)
        if ok then return true end
    end
    local profs = ns:GetMyProfessions()
    local info = profName and profs[profName]
    local skillLineID = (info and info.skillLine) or (profName and PROF_SKILL_LINE_IDS[profName])
    if skillLineID and C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill then
        local ok, opened = pcall(C_TradeSkillUI.OpenTradeSkill, skillLineID)
        if ok and opened ~= false then return true end
    end
    if ToggleProfessionsBook then
        pcall(ToggleProfessionsBook)
        return true
    elseif ToggleSpellBook and BOOKTYPE_PROFESSION then
        pcall(ToggleSpellBook, BOOKTYPE_PROFESSION)
        return true
    end
    return false
end

-- =========================
-- SHARED FAVORITE RECIPES / CRAFTS
-- =========================
local function MakeFavKey(prof, name)
    return string.lower(tostring(prof or "Any")) .. "::" .. string.lower(tostring(name or ""))
end

function ns:IsFavoriteRecipe(prof, name)
    if not JimJimDB or not JimJimDB.favoriteRecipes or not name then return false end
    return JimJimDB.favoriteRecipes[MakeFavKey(prof, name)] ~= nil
end

function ns:ToggleFavoriteRecipe(entry)
    if not entry or not entry.name then return false end
    JimJimDB = JimJimDB or {}
    JimJimDB.favoriteRecipes = JimJimDB.favoriteRecipes or {}
    local key = MakeFavKey(entry.prof, entry.name)
    local nowFav
    if JimJimDB.favoriteRecipes[key] then
        JimJimDB.favoriteRecipes[key] = nil
        nowFav = false
    else
        local matsCopy = {}
        for _, m in ipairs(entry.mats or {}) do
            table.insert(matsCopy, { id = m.id or m.itemID, name = m.name, qty = m.qty or 1 })
        end
        JimJimDB.favoriteRecipes[key] = {
            key      = key,
            name     = entry.name,
            prof     = entry.prof or "Crafting",
            source   = entry.source or "",
            skill    = entry.skill or entry.min or 0,
            recipeID = entry.recipeID,
            icon     = entry.icon,
            mats     = matsCopy,
        }
        nowFav = true
    end
    if ns.OnFavoritesChanged then pcall(ns.OnFavoritesChanged, ns) end
    return nowFav
end

function ns:GetFavoriteRecipes(profFilter)
    local list = {}
    if not JimJimDB or not JimJimDB.favoriteRecipes then return list end
    local pf = profFilter and string.lower(profFilter) or nil
    for _, rec in pairs(JimJimDB.favoriteRecipes) do
        if (not pf) or pf == "all" or string.lower(rec.prof or "") == pf then
            table.insert(list, rec)
        end
    end
    table.sort(list, function(a, b)
        if (a.prof or "") ~= (b.prof or "") then return (a.prof or "") < (b.prof or "") end
        return (a.name or "") < (b.name or "")
    end)
    return list
end

function ns:GetPriceSourceName()
    if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then return "Auctioneer"
    elseif Auctionator and Auctionator.API and Auctionator.API.v1 then return "Auctionator"
    elseif TSM_API and TSM_API.GetCustomPriceValue then return "TSM"
    elseif GetAuctionBuyout then return "GetAuctionBuyout"
    end
    return "None (Vendor only)"
end

local function QueryAucStat(statName, ref)
    if not (AucAdvanced and AucAdvanced.Modules and AucAdvanced.Modules.Stat) then return nil end
    local mod = AucAdvanced.Modules.Stat[statName]
    if mod and mod.GetPriceArray then
        local ok, arr = pcall(mod.GetPriceArray, ref)
        if ok and type(arr) == "table" then return arr end
    end
    return nil
end

function ns:GetMarketPrice(itemID, itemLink)
    if not itemID then return nil end
    local ref = itemLink or ("item:" .. tostring(itemID))
    if AucAdvanced and AucAdvanced.API and AucAdvanced.API.GetMarketValue then
        local ok, mv = pcall(AucAdvanced.API.GetMarketValue, ref)
        if ok and mv and mv > 0 then return math.floor(mv) end
    end
    if AucAdvanced and AucAdvanced.Modules and AucAdvanced.Modules.Util
       and AucAdvanced.Modules.Util.Appraiser and AucAdvanced.Modules.Util.Appraiser.GetPrice then
        -- Appraiser.GetPrice returns (bid, buy, net, ...)
        local ok, bid, buy = pcall(AucAdvanced.Modules.Util.Appraiser.GetPrice, ref)
        local p = (ok and buy and buy > 0) and buy or (ok and bid and bid > 0 and bid)
        if p then return math.floor(p) end
    end
    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "JimJim", itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    if TSM_API and TSM_API.GetCustomPriceValue then
        local ok, p = pcall(TSM_API.GetCustomPriceValue, "DBMarket", "i:" .. tostring(itemID))
        if ok and p and p > 0 then return math.floor(p) end
    end
    if GetAuctionBuyout then
        local ok, p = pcall(GetAuctionBuyout, itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    -- Fallback to JimJim's own realm-scoped price snapshot
    if JimJimDB and JimJimDB.priceHistory then
        local rfKey = ns:GetRealmFactionKey()
        local bucket = JimJimDB.priceHistory[rfKey]
        local hist = (bucket and bucket[itemID]) or JimJimDB.priceHistory[itemID]
        if type(hist) == "table" and #hist > 0 then
            local last = hist[#hist]
            if last and (last.m or last.b) then return math.floor(last.m or last.b) end
        end
    end
    return nil
end

function ns:GetMinBuyoutPrice(itemID, itemLink)
    if not itemID then return nil end
    local ref = itemLink or ("item:" .. tostring(itemID))
    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "JimJim", itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    local simpleArr = QueryAucStat("Simple", ref)
    if simpleArr then
        local p = simpleArr.minBuyout or simpleArr.min
        if p and p > 0 then return math.floor(p) end
    end
    local histArr = QueryAucStat("Histogram", ref)
    if histArr and histArr.min and histArr.min > 0 then
        return math.floor(histArr.min)
    end
    if TSM_API and TSM_API.GetCustomPriceValue then
        local ok, p = pcall(TSM_API.GetCustomPriceValue, "DBMinBuyout", "i:" .. tostring(itemID))
        if ok and p and p > 0 then return math.floor(p) end
    end
    if GetAuctionBuyout then
        local ok, p = pcall(GetAuctionBuyout, itemID)
        if ok and p and p > 0 then return math.floor(p) end
    end
    if JimJimDB and JimJimDB.priceHistory then
        local rfKey = ns:GetRealmFactionKey()
        local bucket = JimJimDB.priceHistory[rfKey]
        local hist = (bucket and bucket[itemID]) or JimJimDB.priceHistory[itemID]
        if type(hist) == "table" and #hist > 0 then
            local last = hist[#hist]
            if last and (last.b or last.m) then return math.floor(last.b or last.m) end
        end
    end
    return ns:GetMarketPrice(itemID, itemLink)
end

-- Returns detailed price info comparing Vendor vs Auction House prices.
-- Always prefers Vendor price when available (unless AH is strictly cheaper),
-- while exposing BOTH prices so the UI can warn players against AH markups.
function ns:GetReagentPriceBreakdown(itemID, mode, itemLink)
    if not itemID then return nil end
    local vendorPrice = ns.VENDOR_BUY_PRICES[itemID]
    local limitedVendor = ns.LIMITED_VENDOR_ITEMS and ns.LIMITED_VENDOR_ITEMS[itemID] or nil
    local ahPrice = (mode == "min") and ns:GetMinBuyoutPrice(itemID, itemLink) or ns:GetMarketPrice(itemID, itemLink)
    if ahPrice and ahPrice <= 0 then ahPrice = nil end

    local bestPrice, bestSource
    if vendorPrice then
        -- Prefer vendor by default; only pick AH price if AH is strictly cheaper than vendor
        if ahPrice and ahPrice < vendorPrice then
            bestPrice, bestSource = ahPrice, "ah"
        else
            bestPrice, bestSource = vendorPrice, "vendor"
        end
    elseif ahPrice then
        bestPrice, bestSource = ahPrice, "ah"
    end

    return {
        bestPrice = bestPrice,
        bestSource = bestSource,
        vendorPrice = vendorPrice,
        ahPrice = ahPrice,
        isVendor = vendorPrice ~= nil,
        limitedVendorPrice = limitedVendor,
    }
end

-- Returns (copperPrice, sourceKind) where sourceKind is "vendor", "ah", or nil
function ns:GetReagentPrice(itemID, mode, itemLink)
    local info = ns:GetReagentPriceBreakdown(itemID, mode, itemLink)
    if not info then return nil, nil end
    return info.bestPrice, info.bestSource
end

function ns:GetMerchantsFavorCount()
    if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize and C_CurrencyInfo.GetCurrencyListInfo then
        local okSize, size = pcall(C_CurrencyInfo.GetCurrencyListSize)
        if okSize and size then
            for i = 1, size do
                local okInfo, info = pcall(C_CurrencyInfo.GetCurrencyListInfo, i)
                if okInfo and info and not info.isHeader and info.name and string.lower(info.name):find("favor", 1, true) then
                    return info.quantity or 0
                end
            end
        end
    end
    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        local maxBags = NUM_BAG_SLOTS or 4
        for bag = 0, maxBags do
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local item = C_Container.GetContainerItemInfo(bag, slot)
                if item and item.itemID then
                    local n = item.itemName or ns:SafeGetItemInfo(item.itemID)
                    if n and string.lower(n):find("merchant's favor", 1, true) then
                        return ns:SafeGetItemCount(item.itemID, true)
                    end
                end
            end
        end
    end
    return 0
end

function ns:GetSupplyReputation()
    local isHorde = ns:IsHorde()
    local targetName = isHorde and "durotar supply" or "azeroth commerce"
    local displayFaction = isHorde and "Durotar Supply and Logistics" or "Azeroth Commerce Authority"
    local npcHint = isHorde
        and "Camp: The Barrens (49.7, 29.4 - West of Crossroads)  •  Crates: Dokimi  •  Scribe: Kurvelk Shadowhoof"
        or  "Camp: Redridge (10.8, 72.7 - Three Corners)  •  Crates: Marcy Baker  •  Scribe: Dianne Softstep"

    if C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetFactionDataByIndex then
        local okN, n = pcall(C_Reputation.GetNumFactions)
        if okN and n then
            for i = 1, n do
                local okD, data = pcall(C_Reputation.GetFactionDataByIndex, i)
                if okD and data and data.name and string.lower(data.name):find(targetName, 1, true) then
                    local reaction = data.reaction or 4
                    local standingLabel = _G["FACTION_STANDING_LABEL" .. reaction] or "Neutral"
                    local minT = data.currentReactionThreshold or 0
                    local maxT = data.nextReactionThreshold or 3000
                    local rawCur = (data.currentStanding or 0) - minT
                    local span = maxT - minT
                    if reaction >= 8 or span <= 0 then
                        return data.name, standingLabel, 999, 999, npcHint, true
                    end
                    return data.name, standingLabel, math.max(0, rawCur), span, npcHint, false
                end
            end
        end
    elseif GetNumFactions and GetFactionInfo then
        for i = 1, GetNumFactions() do
            local name, _, standingID, barMin, barMax, barValue = GetFactionInfo(i)
            if name and string.lower(name):find(targetName, 1, true) then
                local reaction = standingID or 4
                local standingLabel = _G["FACTION_STANDING_LABEL" .. reaction] or "Neutral"
                local span = (barMax or 3000) - (barMin or 0)
                if reaction >= 8 or span <= 0 then
                    return name, standingLabel, 999, 999, npcHint, true
                end
                return name, standingLabel, math.max(0, (barValue or 0) - (barMin or 0)), span, npcHint, false
            end
        end
    end
    return displayFaction, "Neutral", 0, 3000, npcHint, false
end

function ns:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffd4af37[JimJim]|r " .. tostring(msg))
end

function ns:FormatMoney(copper)
    copper = math.floor(tonumber(copper) or 0)
    local neg = copper < 0
    copper = math.abs(copper)
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then table.insert(parts, string.format("|cffffd700%dg|r", g)) end
    if s > 0 or g > 0 then table.insert(parts, string.format("|cffc7c7cf%ds|r", s)) end
    table.insert(parts, string.format("|cffeda55f%dc|r", c))
    return (neg and "-" or "") .. table.concat(parts, " ")
end

function ns:RegisterModule(key, module)
    assert(type(key) == "string" and type(module) == "table", "RegisterModule(key, table) expected")
    module.key = key
    module.name = module.name or key
    module.description = module.description or ""
    ns.modules[key] = module
    table.insert(ns.moduleOrder, key)
    return module
end

function ns:IsModuleEnabled(key)
    if not JimJimDB or not JimJimDB.modules then return false end
    return JimJimDB.modules[key] == true
end

function ns:SetModuleEnabled(key, state)
    local mod = ns.modules[key]
    if not mod then return false end
    local enable = state and true or false
    JimJimDB.modules[key] = enable

    if enable and not mod._enabled then
        mod._enabled = true
        if mod.OnEnable then
            local ok, err = pcall(mod.OnEnable, mod)
            if not ok then geterrorhandler()(err) end
        end
    elseif not enable and mod._enabled then
        mod._enabled = false
        if mod.OnDisable then
            local ok, err = pcall(mod.OnDisable, mod)
            if not ok then geterrorhandler()(err) end
        end
    end
    if ns.OnModuleStateChanged then
        pcall(ns.OnModuleStateChanged, ns, key, enable)
    end
    return true
end

-- Peer-to-peer version checker (Guild / Party / Raid / Instance Chat)
local VERSION_PREFIX = "JJVER"
ns.newerVersion = nil
local versionAnnounced = {}
local lastBroadcastAt = {}
local lastReplyAt = {}

local function ParseSemver(v, allowSuffix)
    if type(v) ~= "string" then return nil end
    local clean = v:gsub("^[vV]", "")
    local nums, rest = clean:match("^([%d%.]+)(.*)$")
    if not nums or (rest ~= "" and not allowSuffix) then return nil end
    local parts = {}
    for n in nums:gmatch("%d+") do
        parts[#parts + 1] = tonumber(n)
    end
    return #parts > 0 and parts or nil
end

function ns:IsNewerVersion(remoteVer, localVer)
    local a = ParseSemver(remoteVer, false)
    local b = ParseSemver(localVer or ns.version, true)
    if not a or not b then return false end
    for i = 1, math.max(#a, #b) do
        local x = a[i] or 0
        local y = b[i] or 0
        if x ~= y then return x > y end
    end
    return false
end

function ns:NotifyNewerVersion(remoteVer, silent)
    if not ns:IsNewerVersion(remoteVer, ns.version) then return false end
    local clean = tostring(remoteVer):gsub("^[vV]", "")
    if not ns.newerVersion or ns:IsNewerVersion(clean, ns.newerVersion) then
        ns.newerVersion = clean
    end
    if JimJimDB then
        JimJimDB.seenNewerVersion = ns.newerVersion
    end
    if ns.UpdateVersionBadge then
        ns:UpdateVersionBadge()
    end
    if not silent and not versionAnnounced[ns.newerVersion] then
        versionAnnounced[ns.newerVersion] = true
        ns:Print(string.format("|cff44ff66New version available (v%s)!|r You are running v%s — update via WoWUp or GitHub (ZyrtecJ/JimJim).", ns.newerVersion, ns.version))
    end
    return true
end

local function SendVersionMsg(msg, dist, target)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
    pcall(C_ChatInfo.SendAddonMessage, VERSION_PREFIX, msg, dist, target)
end

function ns:BroadcastVersionCheck(force)
    local now = (GetTime and GetTime()) or 0
    local msg = "Q|" .. ns.version
    local channels = {}

    if IsInGuild and IsInGuild() then
        table.insert(channels, "GUILD")
    end
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        table.insert(channels, "INSTANCE_CHAT")
    elseif IsInRaid and IsInRaid() then
        table.insert(channels, "RAID")
    elseif IsInGroup and IsInGroup() then
        table.insert(channels, "PARTY")
    end

    for _, dist in ipairs(channels) do
        local last = lastBroadcastAt[dist] or 0
        if force or (now - last >= 60) then
            lastBroadcastAt[dist] = now
            SendVersionMsg(msg, dist)
        end
    end
end

local verFrame = CreateFrame("Frame")
verFrame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3, arg4)
    if event == "CHAT_MSG_ADDON" then
        local prefix, msg, dist, sender = arg1, arg2, arg3, arg4
        if prefix ~= VERSION_PREFIX then return end
        if issecretvalue and (issecretvalue(msg) or issecretvalue(sender)) then return end
        if type(msg) ~= "string" then return end

        local myName = UnitName and UnitName("player")
        local shortSender = (sender and Ambiguate and Ambiguate(sender, "short")) or sender
        if myName and shortSender == myName then return end

        local tag, ver = msg:match("^([QV])|(.+)$")
        if not tag or not ver then return end

        if ns:IsNewerVersion(ver, ns.version) then
            ns:NotifyNewerVersion(ver, false)
        elseif tag == "Q" and ParseSemver(ns.version, false) and ns:IsNewerVersion(ns.version, ver) then
            local now = (GetTime and GetTime()) or 0
            local throttleKey = (dist == "WHISPER" and shortSender) or dist or "GUILD"
            if (now - (lastReplyAt[throttleKey] or 0)) >= 120 then
                lastReplyAt[throttleKey] = now
                if dist == "WHISPER" and sender then
                    SendVersionMsg("V|" .. ns.version, "WHISPER", sender)
                else
                    SendVersionMsg("V|" .. ns.version, dist)
                end
            end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        local isInitialLogin, isReloadingUi = arg1, arg2
        if (isInitialLogin or isReloadingUi) and C_Timer and C_Timer.After then
            C_Timer.After(8, function() ns:BroadcastVersionCheck(false) end)
        end
    elseif event == "GROUP_ROSTER_UPDATE" then
        ns:BroadcastVersionCheck(false)
    end
end)

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("TIME_PLAYED_MSG")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        JimJimDB = JimJimDB or {}
        JimJimDB.modules = JimJimDB.modules or {}
        JimJimDB.windowPos = JimJimDB.windowPos or nil
        JimJimCharDB = JimJimCharDB or {}
        eventFrame:UnregisterEvent("ADDON_LOADED")

    elseif event == "PLAYER_LOGIN" then
        for _, key in ipairs(ns.moduleOrder) do
            local mod = ns.modules[key]
            if JimJimDB.modules[key] == nil then
                JimJimDB.modules[key] = (mod.defaultEnabled ~= false)
            end
            if JimJimDB.modules[key] then
                ns:SetModuleEnabled(key, true)
            end
        end

        if ns.InitUI then ns:InitUI() end

        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            pcall(C_ChatInfo.RegisterAddonMessagePrefix, VERSION_PREFIX)
        end
        verFrame:RegisterEvent("CHAT_MSG_ADDON")
        verFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
        verFrame:RegisterEvent("GROUP_ROSTER_UPDATE")

        if JimJimDB.seenNewerVersion and ns:IsNewerVersion(JimJimDB.seenNewerVersion, ns.version) then
            ns:NotifyNewerVersion(JimJimDB.seenNewerVersion, false)
        else
            JimJimDB.seenNewerVersion = nil
        end
        if ns.UpdateVersionBadge then ns:UpdateVersionBadge() end

        eventFrame:UnregisterEvent("PLAYER_LOGIN")

    elseif event == "TIME_PLAYED_MSG" then
        JimJimCharDB.timePlayed = tonumber(arg1) or 0
        if ns.OnTimePlayedUpdated then ns:OnTimePlayedUpdated() end
    end
end)

SLASH_JIMJIM1 = "/jj"
SLASH_JIMJIM2 = "/jimjim"
SlashCmdList["JIMJIM"] = function(msg)
    local cmd, rest = strsplit(" ", strtrim(msg or ""), 2)
    cmd = string.lower(cmd or "")

    if cmd == "" then
        if ns.ToggleMainWindow then ns:ToggleMainWindow() end
        return
    elseif cmd == "config" or cmd == "options" or cmd == "settings" then
        if ns.ShowMainWindow then ns:ShowMainWindow("Settings") end
        return
    elseif cmd == "list" or cmd == "shop" or cmd == "shopping" or cmd == "track" then
        if ns:IsModuleEnabled("ItemTracker") and ns.ToggleItemTracker then ns:ToggleItemTracker()
        else ns:Print("Shopping List module is disabled in Settings.") end
        return
    elseif cmd == "board" or cmd == "msg" or cmd == "messages" or cmd == "trade" then
        if ns:IsModuleEnabled("TradeBoard") and ns.ToggleTradeBoard then ns:ToggleTradeBoard()
        else ns:Print("Message Board module is disabled in Settings.") end
        return
    elseif cmd == "fish" or cmd == "fishing" or cmd == "angler" then
        if ns:IsModuleEnabled("Angler") and ns.ToggleFishingWidget then ns:ToggleFishingWidget()
        else ns:Print("Angler module is disabled in Settings.") end
        return
    elseif cmd == "farm" or cmd == "farming" then
        if ns:IsModuleEnabled("Professions") and ns.ToggleFarmingSession then ns:ToggleFarmingSession(false)
        else ns:Print("Professions module is disabled in Settings.") end
        return
    elseif cmd == "legacy" or cmd == "cost" or cmd == "150" or cmd == "225" or cmd == "300" then
        if ns:IsModuleEnabled("Professions") and ns.OpenLegacyPoints then
            local arg = (cmd == "150" or cmd == "225" or cmd == "300") and cmd or rest
            ns:OpenLegacyPoints(arg)
        else ns:Print("Professions module is disabled in Settings.") end
        return
    elseif cmd == "trainers" or cmd == "trainer" then
        if ns:IsModuleEnabled("Professions") and ns.OpenProfessionTrainers then
            ns:OpenProfessionTrainers(rest)
        else ns:Print("Professions module is disabled in Settings.") end
        return
    elseif cmd == "version" or cmd == "ver" then
        if ns.newerVersion and ns:IsNewerVersion(ns.newerVersion, ns.version) then
            ns:Print(string.format("|cff44ff66New version available (v%s)!|r Installed: v%s — update via WoWUp or GitHub (ZyrtecJ/JimJim).", ns.newerVersion, ns.version))
        else
            ns:Print("Running v" .. ns.version .. " — checking guild/group for newer versions...")
        end
        ns:BroadcastVersionCheck(true)
        return
    elseif cmd == "help" then
        ns:Print("Commands: |cffe6c052/jj|r (Main Window) | |cffe6c052/jj trainers [prof]|r (Profession Trainers) | |cffe6c052/jj legacy [150|225|300]|r (Legacy Point Shortcuts) | |cffe6c052/jj list|r (Shopping List) | |cffe6c052/jj board|r (Message Board) | |cffe6c052/jj fish|r (Fishing Bar) | |cffe6c052/jj farm|r (Farming Session) | |cffe6c052/jj config|r | |cffe6c052/jj status|r")
        return
    elseif cmd == "toggle" and rest then
        local target = string.lower(strtrim(rest))
        for _, key in ipairs(ns.moduleOrder) do
            if string.lower(key) == target then
                local newState = not ns:IsModuleEnabled(key)
                ns:SetModuleEnabled(key, newState)
                ns:Print(ns.modules[key].name .. " is now " .. (newState and "|cff00ff00ON|r" or "|cffff4444OFF|r"))
                return
            end
        end
        ns:Print("Unknown module: " .. rest)
        return
    elseif cmd == "status" then
        ns:Print("v" .. ns.version .. " (" .. #ns.moduleOrder .. " modules). Type |cffe6c052/jj help|r for all commands.")
        for _, key in ipairs(ns.moduleOrder) do
            local state = ns:IsModuleEnabled(key) and "|cff00ff00ON|r" or "|cffff4444OFF|r"
            ns:Print("  [" .. state .. "] " .. key .. " (" .. ns.modules[key].name .. ")")
        end
        return
    end

    if ns.ToggleMainWindow then ns:ToggleMainWindow() end
end