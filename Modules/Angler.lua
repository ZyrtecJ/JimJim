local _, ns = ...

local Angler = ns:RegisterModule("Angler", {
    name = "Angler (Fishing Suite)",
    description = "Floating fishing bar, Louder Splash audio, customizable 1-key cast & reel, gear swap, nearby fish stats & Codex",
})

local LURES = {
    { id = 6533, name = "Aquadynamic Fish Attractor", bonus = 100 },
    { id = 7307, name = "Flesh Eating Worm",          bonus = 75  },
    { id = 6532, name = "Bright Baubles",             bonus = 75  },
    { id = 6811, name = "Aquadynamic Fish Lens",      bonus = 50  },
    { id = 6530, name = "Nightcrawlers",              bonus = 50  },
    { id = 6529, name = "Shiny Bauble",               bonus = 25  },
}

local FISH_CODEX = {
    -- Common & Cooking / Alchemy Fish
    { id = 6291,  name = "Raw Brilliant Smallfish",   zone = "Starter Zones & Capital Cities (1-75)",                  pct = "50%",   cat = "Cooking" },
    { id = 6303,  name = "Raw Slitherskin Mackerel",  zone = "Durotar, Tirisfal, Teldrassil, Darkshore, Westfall",     pct = "45%",   cat = "Cooking" },
    { id = 6289,  name = "Raw Longjaw Mud Snapper",   zone = "Capitals, Barrens, Loch Modan, Wetlands, Silverpine",    pct = "40%",   cat = "Cooking" },
    { id = 6361,  name = "Raw Rainbow Fin Albacore",  zone = "Darkshore, Westfall, Wetlands, Ashenvale, Hillsbrad",    pct = "30%",   cat = "Cooking" },
    { id = 6317,  name = "Raw Loch Frenzy",           zone = "Loch Modan (The Loch)",                                  pct = "40%",   cat = "Cooking" },
    { id = 6308,  name = "Raw Bristle Whisker Catfish",zone = "Capitals, Barrens, Hillsbrad, Wetlands, Ashenvale, STV",pct = "35%",   cat = "Cooking" },
    { id = 6358,  name = "Oily Blackmouth",           zone = "Darkshore, Wetlands, Barrens, Silverpine, Westfall, STV",pct = "22%",   cat = "Alchemy" },
    { id = 6522,  name = "Deviate Fish",              zone = "The Barrens (Oasis Ponds & Wailing Caverns)",            pct = "35%",   cat = "Alchemy" },
    { id = 21071, name = "Raw Sagefish",              zone = "Silverpine, Loch Modan, Hillsbrad, Ashenvale, Arathi",   pct = "25%",   cat = "Cooking" },
    { id = 6359,  name = "Firefin Snapper",           zone = "Dustwallow, STV, Desolace, Arathi, Tanaris, 1k Needles", pct = "22%",   cat = "Alchemy" },
    { id = 8365,  name = "Raw Mithril Head Trout",    zone = "Dustwallow, Arathi, Alterac, Desolace, STV, Hinterlands",pct = "32%",   cat = "Cooking" },
    { id = 21153, name = "Raw Greater Sagefish",      zone = "Stranglethorn Vale, Feralas, Western Plaguelands",       pct = "20%",   cat = "Cooking" },
    { id = 4603,  name = "Raw Spotted Yellowtail",    zone = "Dustwallow, Tanaris, STV, Desolace, Swamp of Sorrows",   pct = "35%",   cat = "Cooking" },
    { id = 13758, name = "Raw Redgill",               zone = "Felwood, Feralas, Hinterlands, Un'Goro, WPL, EPL",       pct = "30%",   cat = "Cooking" },
    { id = 13759, name = "Raw Nightfin Snapper",      zone = "Felwood, Feralas, Moonglade, Un'Goro, Winterspring (Night)", pct = "26%", cat = "Cooking" },
    { id = 13760, name = "Raw Sunscale Salmon",       zone = "Felwood, Feralas, Un'Goro, Winterspring, WPL (Day)",     pct = "28%",   cat = "Cooking" },
    { id = 13757, name = "Raw Whitescale Salmon",     zone = "Winterspring, Eastern Plaguelands, Azshara",             pct = "24%",   cat = "Cooking" },
    { id = 13422, name = "Stonescale Eel",            zone = "Tanaris, Feralas, Azshara, STV Coast (especially Night)",pct = "18%",   cat = "Alchemy" },
    { id = 13754, name = "Raw Glossy Mightfish",      zone = "Tanaris, The Hinterlands, Azshara, Feralas Coast",       pct = "18%",   cat = "Cooking" },
    { id = 13755, name = "Winter Squid",              zone = "Tanaris, Azshara, STV, Hinterlands Coast (Oct-Mar)",     pct = "15%",   cat = "Cooking" },
    { id = 13756, name = "Raw Summer Bass",           zone = "Tanaris, Azshara, STV, Hinterlands Coast (Mar-Sep)",     pct = "15%",   cat = "Cooking" },
    { id = 13888, name = "Darkclaw Lobster",          zone = "Azshara (Bay of Storms)",                                pct = "18%",   cat = "Cooking" },

    -- Rare Fish
    { id = 6362,  name = "17 Pound Mud Snapper",      zone = "Hillsbrad Foothills, Wetlands, Loch Modan",              pct = "0.5%",  cat = "Rare" },
    { id = 13880, name = "22 Pound Lobster",          zone = "Azshara (Bay of Storms)",                                pct = "0.3%",  cat = "Rare" },

    -- Gear, Books & Forever Camp Items
    { id = 16083, name = "Expert Fishing - The Bass and You", zone = "Booty Bay: Old Man Heming (1g, Req Lv 20 & Skill 125)", pct = "Book", cat = "Gear" },
    { id = 19970, name = "Arcanite Fishing Pole",     zone = "STV Extravaganza 1st Place (+35 Fishing)",               pct = "Quest", cat = "Gear" },
    { id = 19022, name = "Nat Pagle's Extreme Angler FC-5000", zone = "Horde Quest: Snapjaws, Mon! in Revantusk, Hinterlands (+25)", pct = "Quest", cat = "Gear" },
    { id = 6367,  name = "Big Iron Fishing Pole",     zone = "Desolace: Underwater Shellfish Traps at Shadowprey (+20)",pct = "~3%",  cat = "Gear" },
    { id = 19972, name = "Lucky Fishing Hat",         zone = "STV Extravaganza Rare Fish: Keefer's Angelfish (+5)",    pct = "Quest", cat = "Gear" },
    { id = 19969, name = "Nat Pagle's Extreme Anglin' Boots", zone = "STV Extravaganza Rare Fish: Brownell's Racer (+5)", pct = "Quest", cat = "Gear" },
    { id = 19971, name = "High Test Eternium Fishing Line", zone = "STV Extravaganza Rare Fish: Dezian Queenfish (+5 Line)", pct = "Quest", cat = "Gear" },
    { id = 6291,  name = "Camp: Fish Bowl / Rack / Hut", zone = "Forever Camp: Bowl (20: +8% Stats), Rack (140: BFD), Hut (300: ST)", pct = "Camp", cat = "Gear", noBagPrice = true },

    -- Leveling Zones & Nat Pagle Quest Fish (Matches Professions -> Fishing 1-300 Guide)
    { id = 6529,  name = "1-75: Starter Zones (Use Shiny Bauble +25)", zone = "Elwynn, Dun Morogh, Teldrassil, Durotar, Mulgore, Tirisfal, Zephras", pct = "1-75", cat = "Zones" },
    { id = 6530,  name = "75-150: Capital Cities (Use Nightcrawlers +50)", zone = "SW, IF, Darnassus, Org, UC, TB (or Barrens, Darkshore, Loch Modan, Silverpine, Westfall)", pct = "75-150", cat = "Zones" },
    { id = 6532,  name = "150-225: Dustwallow Marsh (Use Bright Baubles +75)", zone = "Dustwallow Marsh (best), STV, Arathi, Desolace, Swamp of Sorrows, 1k Needles", pct = "150-225", cat = "Zones" },
    { id = 13876, name = "225 Quest: Savage Coast Blue Sailfin", zone = "STV West Coast (Savage Coast; move away from Grom'gol if only Trout/Catfish)", pct = "Quest", cat = "Zones" },
    { id = 13879, name = "225 Quest: Sar'theris Striker", zone = "Desolace Coast (Horde: Shadowprey Village | Alliance: North Tower coast)", pct = "Quest", cat = "Zones" },
    { id = 13877, name = "225 Quest: Misty Reed Mahi Mahi", zone = "Swamp of Sorrows East Coast (Misty Reed Strand small offshore islands)", pct = "Quest", cat = "Zones" },
    { id = 13878, name = "225 Quest: Feralas Ahi (Use Bright Bauble!)", zone = "Feralas: Verdantis River (just west of main road bridge - lure required!)", pct = "Quest", cat = "Zones" },
    { id = 13759, name = "225-300: High-Level Zones (Use Bright Baubles +75)", zone = "Felwood, Feralas, The Hinterlands, Tanaris, Un'Goro Crater, Western Plaguelands", pct = "225-300", cat = "Zones" },
}

local ZONE_FISH_DB = {
    -- Starter Zones (1-75)
    ["Elwynn Forest"]       = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "55%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" } },
    ["Dun Morogh"]          = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "55%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" } },
    ["Teldrassil"]          = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "50%" }, { id = 6303, name = "Raw Slitherskin Mackerel", pct = "40%" } },
    ["Durotar"]             = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "45%" }, { id = 6303, name = "Raw Slitherskin Mackerel", pct = "45%" } },
    ["Mulgore"]             = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "55%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" } },
    ["Tirisfal Glades"]     = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "45%" }, { id = 6303, name = "Raw Slitherskin Mackerel", pct = "40%" } },
    ["Zephras Isle"]        = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "50%" }, { id = 6303, name = "Raw Slitherskin Mackerel", pct = "40%" } },

    -- Capital Cities (75-150)
    ["Stormwind City"]      = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "40%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "20%" } },
    ["Ironforge"]           = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "45%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "40%" } },
    ["Darnassus"]           = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "45%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "40%" } },
    ["Orgrimmar"]           = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "40%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "20%" } },
    ["Undercity"]           = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "40%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "20%" } },
    ["Thunder Bluff"]       = { { id = 6291, name = "Raw Brilliant Smallfish", pct = "40%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "35%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "20%" } },

    -- 75-150 Zones
    ["Silverpine Forest"]   = { { id = 6303, name = "Raw Slitherskin Mackerel",pct = "35%" }, { id = 21071,name = "Raw Sagefish", pct = "25%" }, { id = 6358, name = "Oily Blackmouth", pct = "18%" }, { id = 6361, name = "Raw Rainbow Fin Albacore", pct = "15%" } },
    ["Westfall"]            = { { id = 6303, name = "Raw Slitherskin Mackerel",pct = "35%" }, { id = 6361, name = "Raw Rainbow Fin Albacore", pct = "25%" }, { id = 6358, name = "Oily Blackmouth", pct = "20%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "15%" } },
    ["Loch Modan"]          = { { id = 6317, name = "Raw Loch Frenzy",         pct = "40%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "30%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "15%" }, { id = 21071, name = "Raw Sagefish", pct = "15%" } },
    ["Darkshore"]           = { { id = 6303, name = "Raw Slitherskin Mackerel",pct = "35%" }, { id = 6361, name = "Raw Rainbow Fin Albacore", pct = "30%" }, { id = 6358, name = "Oily Blackmouth", pct = "25%" } },
    ["The Barrens"]         = { { id = 6522, name = "Deviate Fish",            pct = "30%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "25%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "20%" }, { id = 6358, name = "Oily Blackmouth", pct = "18%" } },
    ["Redridge Mountains"]  = { { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "40%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "35%" }, { id = 21071, name = "Raw Sagefish", pct = "18%" } },
    ["Duskwood"]            = { { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "45%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "40%" } },
    ["Ashenvale"]           = { { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "30%" }, { id = 6361, name = "Raw Rainbow Fin Albacore",pct = "25%" }, { id = 6358, name = "Oily Blackmouth", pct = "20%" }, { id = 21071, name = "Raw Sagefish", pct = "20%" } },
    ["Wetlands"]            = { { id = 6361, name = "Raw Rainbow Fin Albacore",pct = "30%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "25%" }, { id = 6358, name = "Oily Blackmouth", pct = "22%" }, { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "18%" } },
    ["Hillsbrad Foothills"] = { { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "30%" }, { id = 21071,name = "Raw Sagefish", pct = "25%" }, { id = 6361, name = "Raw Rainbow Fin Albacore", pct = "22%" }, { id = 6358, name = "Oily Blackmouth", pct = "18%" } },
    ["Stonetalon Mountains"]= { { id = 6289, name = "Raw Longjaw Mud Snapper", pct = "45%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "40%" } },

    -- 150-225 Zones
    ["Dustwallow Marsh"]    = { { id = 8365, name = "Raw Mithril Head Trout",  pct = "35%" }, { id = 4603, name = "Raw Spotted Yellowtail",  pct = "25%" }, { id = 6359, name = "Firefin Snapper", pct = "20%" }, { id = 6358, name = "Oily Blackmouth", pct = "15%" } },
    ["Thousand Needles"]    = { { id = 8365, name = "Raw Mithril Head Trout",  pct = "45%" }, { id = 6308, name = "Raw Bristle Whisker Catfish", pct = "35%" } },
    ["Alterac Mountains"]   = { { id = 8365, name = "Raw Mithril Head Trout",  pct = "45%" }, { id = 21071,name = "Raw Sagefish",            pct = "35%" } },
    ["Arathi Highlands"]    = { { id = 8365, name = "Raw Mithril Head Trout",  pct = "35%" }, { id = 6359, name = "Firefin Snapper",         pct = "22%" }, { id = 21071,name = "Raw Sagefish", pct = "22%" } },
    ["Desolace"]            = { { id = 4603, name = "Raw Spotted Yellowtail",  pct = "30%" }, { id = 8365, name = "Raw Mithril Head Trout",  pct = "25%" }, { id = 6359, name = "Firefin Snapper", pct = "22%" }, { id = 13879, name = "Sar'theris Striker (Quest)", pct = "Quest" } },
    ["Stranglethorn Vale"]  = { { id = 4603, name = "Raw Spotted Yellowtail",  pct = "28%" }, { id = 8365, name = "Raw Mithril Head Trout",  pct = "25%" }, { id = 6359, name = "Firefin Snapper", pct = "20%" }, { id = 13876, name = "Savage Coast Blue Sailfin (Quest)", pct = "Quest" } },
    ["Swamp of Sorrows"]    = { { id = 4603, name = "Raw Spotted Yellowtail",  pct = "32%" }, { id = 8365, name = "Raw Mithril Head Trout",  pct = "28%" }, { id = 6359, name = "Firefin Snapper", pct = "18%" }, { id = 13877, name = "Misty Reed Mahi Mahi (Quest)", pct = "Quest" } },

    -- 225-300 Zones
    ["Felwood"]             = { { id = 13758,name = "Raw Redgill",             pct = "35%" }, { id = 13759,name = "Raw Nightfin Snapper",    pct = "30%" }, { id = 13760,name = "Raw Sunscale Salmon", pct = "30%" } },
    ["Feralas"]             = { { id = 13758,name = "Raw Redgill",             pct = "28%" }, { id = 13759,name = "Raw Nightfin Snapper",    pct = "24%" }, { id = 13760,name = "Raw Sunscale Salmon", pct = "24%" }, { id = 13878, name = "Feralas Ahi (Verdantis River Quest)", pct = "Quest" } },
    ["The Hinterlands"]     = { { id = 13758,name = "Raw Redgill",             pct = "30%" }, { id = 8365, name = "Raw Mithril Head Trout",  pct = "25%" }, { id = 13754,name = "Raw Glossy Mightfish", pct = "18%" }, { id = 13755, name = "Winter Squid", pct = "15%" } },
    ["Tanaris"]             = { { id = 4603, name = "Raw Spotted Yellowtail",  pct = "32%" }, { id = 13422,name = "Stonescale Eel",          pct = "20%" }, { id = 13754,name = "Raw Glossy Mightfish", pct = "18%" }, { id = 13755, name = "Winter Squid", pct = "15%" } },
    ["Un'Goro Crater"]      = { { id = 13758,name = "Raw Redgill",             pct = "30%" }, { id = 13760,name = "Raw Sunscale Salmon",     pct = "32%" }, { id = 13759,name = "Raw Nightfin Snapper", pct = "28%" } },
    ["Western Plaguelands"] = { { id = 13758,name = "Raw Redgill",             pct = "35%" }, { id = 13760,name = "Raw Sunscale Salmon",     pct = "28%" }, { id = 21153,name = "Raw Greater Sagefish", pct = "20%" } },
    ["Azshara"]             = { { id = 13422,name = "Stonescale Eel",          pct = "22%" }, { id = 13888,name = "Darkclaw Lobster",        pct = "20%" }, { id = 13755,name = "Winter Squid", pct = "18%" }, { id = 13754, name = "Raw Glossy Mightfish", pct = "18%" } },
    ["Moonglade"]           = { { id = 13759,name = "Raw Nightfin Snapper",    pct = "35%" }, { id = 13760,name = "Raw Sunscale Salmon",     pct = "30%" }, { id = 13758,name = "Raw Redgill", pct = "25%" } },
    ["Winterspring"]        = { { id = 13760,name = "Raw Sunscale Salmon",     pct = "35%" }, { id = 13757,name = "Raw Whitescale Salmon",   pct = "30%" }, { id = 13759,name = "Raw Nightfin Snapper", pct = "25%" } },
    ["Eastern Plaguelands"] = { { id = 13757,name = "Raw Whitescale Salmon",   pct = "32%" }, { id = 13760,name = "Raw Sunscale Salmon",     pct = "28%" }, { id = 13758,name = "Raw Redgill", pct = "25%" } },
}

local GEAR_SLOTS = { 16, 17, 1, 10, 8, 5 }

local session = {
    startTime = nil,
    activeSeconds = 0,
    lastActivityStamp = nil,
    lastTickStamp = nil,
    skillUps = 0,
    catches = 0,
    vendorValue = 0,
    ahValue = 0,
    lastCatch = "--",
}

local activeAnglerSub = "SESSION"
local codexFilter = "ALL"
local codexSearch = ""
local splashActive = false
local swapBackAfterCombat = false
local swapToken = 0
local pendingCombatCleanup = false
local fishingLootWindowOpen = false
local lastFishingLootStamp = 0
local lastLureBtnID = false

local isChannelingFishing = false
local lootGraceUntil = 0 -- sparkles fix: brief post-reel grace window before flipping hotkey back to Cast
local lootGraceToken = 0 -- sparkles fix: cancels stale grace timers
local lastBindMode = nil
local lastBindKey = nil
local listeningForKey = false
local extravaganzaTicker = nil
local extravaganzaToast = nil

local anglerPanel, widgetFrame, castBtn, lureBtn, keyOwner, keyBindBtn
local anglerSecureOverlay, anglerSecureOwner
local widgetUnsparkleCB, panelUnsparkleCB
local IsFishingPoleEquipped, RefreshAnglerUI, RefreshWidget
local subPanels, subNavBtns, codexFilterBtns = {}, {}, {}
local codexRows, nearbyRows = {}, {}

-- =========================
-- HELPERS
-- =========================
local function GetDB()
    JimJimCharDB.angler = JimJimCharDB.angler or {
        fishingGear = {},
        combatGear = {},
        swapOnAggro = true,
        swapBack = true,
        louderSplash = false,
        boostSplashSfx = false,
        bgSound = true,
        catchSound = true,
        lureAlert = true,
        extravaganzaAlerts = true,
        unsparkle = true,
        prevSessionTime = 0,
        spaceCast = true,
        fishKey = "SPACE",
        lifetime = { time = 0, catches = 0, vendor = 0, ah = 0 },
    }
    if JimJimCharDB.angler.louderSplash == nil then
        JimJimCharDB.angler.louderSplash = false
    end
    if JimJimCharDB.angler.boostSplashSfx == nil then
        JimJimCharDB.angler.boostSplashSfx = false
    end
    if JimJimCharDB.angler.extravaganzaAlerts == nil then
        JimJimCharDB.angler.extravaganzaAlerts = true
    end
    if JimJimCharDB.angler.unsparkle == nil then
        JimJimCharDB.angler.unsparkle = true
    end
    if JimJimCharDB.angler.prevSessionTime == nil then
        JimJimCharDB.angler.prevSessionTime = 0
    end
    if not JimJimCharDB.angler.fishKey or JimJimCharDB.angler.fishKey == "" then
        JimJimCharDB.angler.fishKey = "SPACE"
    end
    return JimJimCharDB.angler
end

local function IsActivelyFishing(now)
    now = now or GetTime()
    if isChannelingFishing then return true end
    if session.lastActivityStamp and (now - session.lastActivityStamp) <= 45 then
        if widgetFrame and widgetFrame:IsShown() then return true end
        if IsFishingPoleEquipped and IsFishingPoleEquipped() then return true end
    end
    return false
end

local function TickSessionTimer()
    local now = GetTime()
    if session.lastTickStamp then
        local dt = now - session.lastTickStamp
        if dt > 0 and dt <= 5 and IsActivelyFishing(now) then
            session.activeSeconds = (session.activeSeconds or 0) + dt
        end
    end
    session.lastTickStamp = now
end

local function MarkFishingActivity()
    local now = GetTime()
    if not session.startTime then session.startTime = now end
    session.lastActivityStamp = now
    if not session.lastTickStamp then session.lastTickStamp = now end
end

local function StartNewFishingSession()
    TickSessionTimer()
    local db = GetDB()
    if (session.activeSeconds or 0) >= 1 then
        db.prevSessionTime = math.floor(session.activeSeconds + 0.5)
    end
    session.startTime = nil
    session.activeSeconds = 0
    session.lastActivityStamp = nil
    session.lastTickStamp = nil
    session.skillUps = 0
    session.catches = 0
    session.vendorValue = 0
    session.ahValue = 0
    session.lastCatch = "--"
end

local function GetZoneStatsDB()
    JimJimDB.anglerZoneStats = JimJimDB.anglerZoneStats or {}
    return JimJimDB.anglerZoneStats
end

local function GetCurrentZoneNames()
    local zone = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or "Unknown Zone"
    local sub = (GetSubZoneText and GetSubZoneText()) or ""
    if zone == "" then zone = "Unknown Zone" end
    return zone, sub
end

local function GetFishingSpellName()
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(7620)
        if info and info.name then return info.name end
    end
    return "Fishing"
end

local function GetItemPrice(itemID, link)
    local vendor = ns:SafeGetItemSellPrice(itemID)
    local ah = ns:GetMarketPrice(itemID, link) or 0
    return ah > 0 and ah or vendor, vendor
end

local function GetFishingSkill()
    local profs = ns:GetMyProfessions()
    local f = profs["Fishing"]
    if f then return f.skill or 0, f.max or 75 end
    return 0, 0
end

IsFishingPoleEquipped = function()
    local mhID = GetInventoryItemID("player", 16)
    if not mhID or not C_Item or not C_Item.GetItemInfo then return false end
    local _, _, _, _, _, _, itemSubType = C_Item.GetItemInfo(mhID)
    if itemSubType and string.lower(itemSubType):find("fishing", 1, true) then
        return true
    end
    local db = GetDB()
    if db.fishingGear and db.fishingGear[16] and db.fishingGear[16] == mhID then
        return true
    end
    return false
end

local function FindBestLureInBags()
    if not (C_Item and C_Item.GetItemCount) then return nil end
    for _, lure in ipairs(LURES) do
        if (C_Item.GetItemCount(lure.id) or 0) > 0 then
            return lure
        end
    end
    return nil
end

local function FormatClock(sec)
    sec = math.floor(sec or 0)
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then return string.format("%dh %dm", h, m) end
    return string.format("%02d:%02d", m, s)
end

local function FormatKeyName(key)
    if not key or key == "" then return "SPACE" end
    if GetBindingText then
        local pretty = GetBindingText(key)
        if pretty and pretty ~= "" then return pretty end
    end
    return key
end

local function GetTopZoneFishSummary(zoneName)
    local list = ZONE_FISH_DB[zoneName]
    if list and list[1] then
        return string.format("%s (%s)", list[1].name:gsub("^Raw ", ""), list[1].pct)
    end
    local zStats = GetZoneStatsDB()[zoneName]
    if zStats and zStats.catches and zStats.catches > 0 then
        local bestName, bestCnt = nil, 0
        for _, f in pairs(zStats.fish or {}) do
            if (f.count or 0) > bestCnt then bestName, bestCnt = f.name, f.count end
        end
        if bestName then
            return string.format("%s (%d%%)", bestName:gsub("^Raw ", ""), math.floor((bestCnt / zStats.catches) * 100 + 0.5))
        end
    end
    return "Cast to log local fish"
end

-- =========================
-- STV FISHING EXTRAVAGANZA ALERTS (1 hr, 20 min, 3 min)
-- =========================
local function GetServerCalendarTime()
    local wday, hour, minute, dayKey
    if C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime then
        local ct = C_DateAndTime.GetCurrentCalendarTime()
        if ct then
            wday, hour, minute = ct.weekday, ct.hour, ct.minute
            if ct.year and ct.month and ct.monthDay then
                dayKey = string.format("%04d-%02d-%02d", ct.year, ct.month, ct.monthDay)
            end
        end
    end
    if not wday then
        local d = date("*t")
        wday = d.wday
        dayKey = string.format("%04d-%02d-%02d", d.year, d.month, d.day)
        if GetGameTime then
            hour, minute = GetGameTime()
        else
            hour, minute = d.hour, d.minute
        end
    end
    return wday or 1, hour or 0, minute or 0, dayKey or date("%Y-%m-%d")
end

local function ShowExtravaganzaToast(titleText, bodyText, isUrgent)
    if not extravaganzaToast then
        local t = CreateFrame("Frame", "JimJimExtravaganzaToast", UIParent, BackdropTemplateMixin and "BackdropTemplate")
        t:SetSize(380, 74)
        t:SetPoint("TOP", UIParent, "TOP", 0, -110)
        t:SetFrameStrata("HIGH")
        t:SetClampedToScreen(true)
        ns.UI:ApplyBackdrop(t, ns.UI.COLORS.bg, ns.UI.COLORS.gold, 12)

        t.iconHolder = ns.UI:CreateFramedIcon(t, 36)
        t.iconHolder:SetPoint("LEFT", 12, 0)
        t.iconHolder.tex:SetTexture("Interface\\Icons\\INV_Misc_Fish_02")

        t.title = t:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        t.title:SetPoint("TOPLEFT", t.iconHolder, "TOPRIGHT", 10, 4)
        t.title:SetPoint("RIGHT", -96, 0)
        t.title:SetJustifyH("LEFT")

        t.body = t:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        t.body:SetPoint("TOPLEFT", t.title, "BOTTOMLEFT", 0, -4)
        t.body:SetPoint("RIGHT", -96, 0)
        t.body:SetJustifyH("LEFT")

        local mapBtn = CreateFrame("Button", nil, t, BackdropTemplateMixin and "BackdropTemplate")
        mapBtn:SetSize(74, 24)
        mapBtn:SetPoint("RIGHT", -26, 0)
        ns.UI:ApplyBackdrop(mapBtn, { 0.14, 0.22, 0.32, 0.95 }, { 0.35, 0.60, 0.92, 0.95 }, 6)
        local mt = mapBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        mt:SetPoint("CENTER")
        mt:SetText("STV Map")
        mapBtn:SetScript("OnClick", function()
            if ns.Trainers and ns.Trainers.ShowOnMap then
                ns.Trainers:ShowOnMap({ name = "Riggle Bassbait (Extravaganza)", zone = "Stranglethorn Vale", subzone = "Booty Bay", mapID = 1434, x = 27.2, y = 76.9, rank = "Tournament" })
            elseif ToggleWorldMap then
                if not (WorldMapFrame and WorldMapFrame:IsShown()) then pcall(ToggleWorldMap) end
                if WorldMapFrame and WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, 1434) end
            end
        end)

        local closeB = CreateFrame("Button", nil, t, "UIPanelCloseButton")
        closeB:SetSize(22, 22)
        closeB:SetPoint("TOPRIGHT", -2, -2)
        closeB:SetScript("OnClick", function() t:Hide() end)

        extravaganzaToast = t
    end

    extravaganzaToast.title:SetText(titleText)
    extravaganzaToast.body:SetText(bodyText)
    if isUrgent then
        ns.UI:SetBackdropColors(extravaganzaToast, { 0.16, 0.08, 0.05, 0.97 }, { 1.0, 0.72, 0.22, 1.0 })
    else
        ns.UI:SetBackdropColors(extravaganzaToast, ns.UI.COLORS.bg, ns.UI.COLORS.gold)
    end
    extravaganzaToast:Show()
    extravaganzaToast._stamp = (extravaganzaToast._stamp or 0) + 1
    local myStamp = extravaganzaToast._stamp
    C_Timer.After(14, function()
        if extravaganzaToast and extravaganzaToast._stamp == myStamp then
            extravaganzaToast:Hide()
        end
    end)
end

local function FireExtravaganzaNotice(minsRemaining, isUrgent, isTest)
    local timeLabel = minsRemaining >= 60 and "1 hour" or (minsRemaining .. " minute" .. (minsRemaining == 1 and "" or "s"))
    local prefix = isTest and "[TEST] " or ""
    local titleTxt = "|cffe6c052" .. prefix .. "STV Fishing Extravaganza in " .. timeLabel .. "!|r"
    local bodyTxt
    if isUrgent then
        bodyTxt = "Starts at 14:00 server time! Get to the Stranglethorn coast and ready your fishing pole!"
    elseif minsRemaining <= 20 then
        bodyTxt = "Starts at 14:00 server time. Grab your pole, lures, and head to Stranglethorn Vale."
    else
        bodyTxt = "Starts at 14:00 server time in Stranglethorn Vale. Turn in 40 Speckled Tastyfish in Booty Bay."
    end

    ns:Print(titleTxt .. " " .. bodyTxt)
    if RaidNotice_AddMessage and RaidWarningFrame then
        pcall(RaidNotice_AddMessage, RaidWarningFrame, prefix .. "Stranglethorn Fishing Extravaganza begins in " .. timeLabel .. "!", ChatTypeInfo and ChatTypeInfo["RAID_WARNING"] or { r = 1, g = 0.82, b = 0.2 })
    end
    if PlaySound then
        if isUrgent then
            PlaySound((SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959, "Master")
        else
            PlaySound((SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_3) or (SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE) or 878, "Master")
        end
    end
    ShowExtravaganzaToast(titleTxt, bodyTxt, isUrgent)
end

local EXTRAVAGANZA_THRESHOLDS = {
    { key = "60", minRem = 21, maxRem = 60, urgent = false }, -- 1-hour notice
    { key = "20", minRem = 4,  maxRem = 20, urgent = false }, -- 20-minute notice
    { key = "3",  minRem = 1,  maxRem = 3,  urgent = true  }, -- 3-minute notice
}

local function CheckExtravaganzaAlerts()
    if not Angler._enabled then return end
    local db = GetDB()
    if db.extravaganzaAlerts == false then return end

    local wday, hour, minute, dayKey = GetServerCalendarTime()
    if wday ~= 1 then return end -- Sunday only

    local minsUntil = (14 * 60) - (hour * 60 + minute)
    if minsUntil < 1 or minsUntil > 60 then return end

    JimJimDB.extravaganzaNotified = JimJimDB.extravaganzaNotified or {}
    -- Prune stale entries from prior Sundays
    for k in pairs(JimJimDB.extravaganzaNotified) do
        if not k:find("^" .. dayKey:gsub("%-", "%%-") .. ":") then
            JimJimDB.extravaganzaNotified[k] = nil
        end
    end

    for _, t in ipairs(EXTRAVAGANZA_THRESHOLDS) do
        if minsUntil >= t.minRem and minsUntil <= t.maxRem then
            local stampKey = dayKey .. ":" .. t.key
            if not JimJimDB.extravaganzaNotified[stampKey] then
                JimJimDB.extravaganzaNotified[stampKey] = true
                FireExtravaganzaNotice(minsUntil, t.urgent, false)
            end
            break
        end
    end
end

-- =========================
-- LOUDER SPLASH AUDIO (Crash-Safe Persisted CVars)
-- =========================
local function SafeGetCVar(name)
    if C_CVar and C_CVar.GetCVar then return C_CVar.GetCVar(name) end
    if GetCVar then return GetCVar(name) end
    return nil
end

local function SafeSetCVar(name, value)
    if C_CVar and C_CVar.SetCVar then
        return pcall(C_CVar.SetCVar, name, tostring(value))
    elseif SetCVar then
        return pcall(SetCVar, name, tostring(value))
    end
    return false
end

local function EnableLouderSplash(forceManual)
    local db = GetDB()
    if (not forceManual and not db.louderSplash) or splashActive then return end
    splashActive = true
    if JimJimDB and not JimJimDB.anglerSavedCVars then
        JimJimDB.anglerSavedCVars = {
            sfx        = SafeGetCVar("Sound_SFXVolume"),
            music      = SafeGetCVar("Sound_MusicVolume"),
            amb        = SafeGetCVar("Sound_AmbienceVolume"),
            dialog     = SafeGetCVar("Sound_DialogVolume"),
            enSfx      = SafeGetCVar("Sound_EnableSFX"),
            enMusic    = SafeGetCVar("Sound_EnableMusic"),
            enAmb      = SafeGetCVar("Sound_EnableAmbience"),
            enDialog   = SafeGetCVar("Sound_EnableDialog"),
            bg         = SafeGetCVar("Sound_EnableSoundWhenGameIsInBG"),
        }
    end
    SafeSetCVar("Sound_MusicVolume", "0")
    SafeSetCVar("Sound_EnableMusic", "0")
    SafeSetCVar("Sound_AmbienceVolume", "0")
    SafeSetCVar("Sound_EnableAmbience", "0")
    SafeSetCVar("Sound_DialogVolume", "0")
    SafeSetCVar("Sound_EnableDialog", "0")
    if db.boostSplashSfx then
        SafeSetCVar("Sound_EnableSFX", "1")
        SafeSetCVar("Sound_SFXVolume", "1.0")
    end
    if db.bgSound then
        SafeSetCVar("Sound_EnableSoundWhenGameIsInBG", "1")
    end
    if forceManual then
        if db.boostSplashSfx then
            ns:Print("|cff44dd66Louder Splash ON|r (Music, Ambience & Dialog muted; SFX boosted to 100%).")
        else
            ns:Print("|cff44dd66Louder Splash ON|r (Music, Ambience & Dialog muted; SFX volume unchanged).")
        end
    end
end

local function RestoreSplashAudio(forceFromSaved, announce)
    local saved = JimJimDB and JimJimDB.anglerSavedCVars
    if not saved then
        splashActive = false
        return
    end
    if not splashActive and not forceFromSaved then return end
    splashActive = false
    if saved.sfx      ~= nil then SafeSetCVar("Sound_SFXVolume", saved.sfx) end
    if saved.music    ~= nil then SafeSetCVar("Sound_MusicVolume", saved.music) end
    if saved.amb      ~= nil then SafeSetCVar("Sound_AmbienceVolume", saved.amb) end
    if saved.dialog   ~= nil then SafeSetCVar("Sound_DialogVolume", saved.dialog) end
    if saved.enSfx    ~= nil then SafeSetCVar("Sound_EnableSFX", saved.enSfx) end
    if saved.enMusic  ~= nil then SafeSetCVar("Sound_EnableMusic", saved.enMusic) end
    if saved.enAmb    ~= nil then SafeSetCVar("Sound_EnableAmbience", saved.enAmb) end
    if saved.enDialog ~= nil then SafeSetCVar("Sound_EnableDialog", saved.enDialog) end
    if saved.bg       ~= nil then SafeSetCVar("Sound_EnableSoundWhenGameIsInBG", saved.bg) end
    JimJimDB.anglerSavedCVars = nil
    if announce then
        ns:Print("Louder Splash OFF (audio settings restored).")
    end
end

--[[ presparkles fix
local function RestoreSoftInteractCVar()
    if JimJimDB and JimJimDB.anglerSavedSoftInteract ~= nil then
        if InCombatLockdown and InCombatLockdown() then return false end
        SafeSetCVar("SoftTargetInteract", JimJimDB.anglerSavedSoftInteract)
        JimJimDB.anglerSavedSoftInteract = nil
        return true
    end
    return true
end
]]

-- sparkles fix: cast-scoped SoftTargetInteract CVars so we never fight Sparkles / ForeverEarthSparkles / Leatrix while idle
local SOFT_INTERACT_CAST_CVARS = {
    SoftTargetInteract      = "3",  -- enable keyboard + mouseover soft-target interact
    SoftTargetInteractArc   = "2",  -- wide cone so steep dock angles stay locked on bobber
    SoftTargetInteractRange = "30", -- full fishing cast range
}

local function ApplyCastSoftInteractCVars()
    if not JimJimDB then return end
    if InCombatLockdown and InCombatLockdown() then return end
    if not JimJimDB.anglerSavedSoftInteractCVars then
        local saved = {}
        for k in pairs(SOFT_INTERACT_CAST_CVARS) do
            local cur = SafeGetCVar(k)
            if cur ~= nil then saved[k] = cur end
        end
        JimJimDB.anglerSavedSoftInteractCVars = saved
    end
    for k, v in pairs(SOFT_INTERACT_CAST_CVARS) do
        SafeSetCVar(k, v)
    end
end

local function RestoreSoftInteractCVar()
    if not JimJimDB then return true end
    if InCombatLockdown and InCombatLockdown() then return false end
    if JimJimDB.anglerSavedSoftInteractCVars then
        for k, v in pairs(JimJimDB.anglerSavedSoftInteractCVars) do
            SafeSetCVar(k, v)
        end
        JimJimDB.anglerSavedSoftInteractCVars = nil
    end
    -- Clean up legacy single-CVar backup if present from before sparkles fix
    if JimJimDB.anglerSavedSoftInteract ~= nil then
        SafeSetCVar("SoftTargetInteract", JimJimDB.anglerSavedSoftInteract)
        JimJimDB.anglerSavedSoftInteract = nil
    end
    return true
end

-- =========================
-- GEAR SAVING & SWAPPING
-- =========================
local isAutoSwapping = false

local function IsItemFishingPole(itemID)
    if not itemID or not C_Item or not C_Item.GetItemInfo then return false end
    local name, _, _, _, _, _, itemSubType = C_Item.GetItemInfo(itemID)
    if itemSubType and string.lower(itemSubType):find("fishing", 1, true) then return true end
    if name and string.lower(name):find("fishing pole", 1, true) then return true end
    return false
end

local function SaveCurrentGear(targetKey, silent)
    local db = GetDB()
    local oldSet = db[targetKey] or {}
    local newSet = {}
    local changed = false

    for _, slot in ipairs(GEAR_SLOTS) do
        local id = GetInventoryItemID("player", slot)
        if id then newSet[slot] = id end
        if oldSet[slot] ~= newSet[slot] then
            changed = true
        end
    end

    if not changed and next(oldSet) ~= nil then
        return false
    end

    db[targetKey] = newSet
    if not silent then
        ns:Print((targetKey == "fishingGear" and "Fishing" or "Combat") .. " gear set updated.")
    end
    return true
end

local function AutoSaveGearByState(changedSlot)
    if isAutoSwapping then return end
    if IsFishingPoleEquipped() then
        SaveCurrentGear("fishingGear", true)
    else
        -- Avoid overwriting saved combat gear if player puts on a fishing hat/boots before equipping their pole
        if changedSlot and changedSlot ~= 16 and changedSlot ~= 17 then return end
        local mhID = GetInventoryItemID("player", 16)
        if mhID and not IsItemFishingPole(mhID) then
            SaveCurrentGear("combatGear", true)
        end
    end
end

local function FindItemInBags(itemID)
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then return nil, nil end
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID == itemID then
                return bag, slot
            end
        end
    end
    return nil, nil
end

local function FindAnyFishingPoleInBags()
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then return nil, nil, nil end
    local maxBags = NUM_BAG_SLOTS or 4
    for bag = 0, maxBags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and IsItemFishingPole(info.itemID) then
                return info.itemID, bag, slot
            end
        end
    end
    return nil, nil, nil
end

local function EquipGearSet(targetKey, weaponsOnly)
    -- Weapons (slots 16 & 17) ARE swappable in combat; armor slots require out-of-combat
    if (not weaponsOnly) and InCombatLockdown and InCombatLockdown() then return false end
    local db = GetDB()
    local set = db[targetKey]

    -- If equipping fishingGear for the first time and no pole is saved yet, find one in bags
    if targetKey == "fishingGear" and (not set or not set[16]) then
        local poleID, bag, bagSlot = FindAnyFishingPoleInBags()
        if poleID and bag and bagSlot then
            swapToken = swapToken + 1
            local myToken = swapToken
            isAutoSwapping = true
            pcall(function()
                ClearCursor()
                C_Container.PickupContainerItem(bag, bagSlot)
                EquipCursorItem(16)
                ClearCursor()
            end)
            C_Timer.After(0.45, function()
                if swapToken == myToken then isAutoSwapping = false end
                if IsFishingPoleEquipped() then SaveCurrentGear("fishingGear", true) end
            end)
            return true
        end
        return false
    end

    if not set or not next(set) then return false end

    local slotsToSwap = weaponsOnly and { 16, 17 } or GEAR_SLOTS
    local swappedAny = false
    local swappedMHFrom2H = false
    local wantOH = set[17]
    swapToken = swapToken + 1
    local myToken = swapToken
    isAutoSwapping = true
    for _, slot in ipairs(slotsToSwap) do
        local wantID = set[slot]
        if wantID and GetInventoryItemID("player", slot) ~= wantID then
            local bag, bagSlot = FindItemInBags(wantID)
            if bag and bagSlot then
                local wasPole = (slot == 16) and IsFishingPoleEquipped()
                local ok = pcall(function()
                    ClearCursor()
                    C_Container.PickupContainerItem(bag, bagSlot)
                    EquipCursorItem(slot)
                    ClearCursor()
                end)
                if ok then
                    swappedAny = true
                    if wasPole then swappedMHFrom2H = true end
                end
            end
        end
    end
    -- When swapping from a 2H Fishing Pole to Dual-Wield (MH + OH) in combat,
    -- retry slot 17 briefly once slot 16 frees the off-hand slot.
    if swappedMHFrom2H and wantOH and GetInventoryItemID("player", 17) ~= wantOH and C_Timer and C_Timer.After then
        C_Timer.After(0.08, function()
            if GetInventoryItemID("player", 17) == wantOH then return end
            local bag, bagSlot = FindItemInBags(wantOH)
            if bag and bagSlot then
                pcall(function()
                    ClearCursor()
                    C_Container.PickupContainerItem(bag, bagSlot)
                    EquipCursorItem(17)
                    ClearCursor()
                end)
            end
        end)
    end
    C_Timer.After(0.45, function()
        if swapToken == myToken then isAutoSwapping = false end
    end)
    return swappedAny
end

-- Single UIParent-parented SecureActionButton overlay for Cast Line & Apply Lure
-- Keeps JimJimFishingWidget 100% free of protected children so it ALWAYS closes cleanly in combat!
local function HideAnglerSecureOverlay()
    anglerSecureOwner = nil
    if anglerSecureOverlay and not (InCombatLockdown and InCombatLockdown()) then
        anglerSecureOverlay:ClearAllPoints()
        anglerSecureOverlay:Hide()
    end
end

local function EnsureAnglerSecureOverlay()
    if anglerSecureOverlay then return anglerSecureOverlay end
    local ov = CreateFrame("Button", "JimJimAnglerSecureOverlay", UIParent, "SecureActionButtonTemplate")
    ov:SetFrameStrata("DIALOG")
    ov:SetFrameLevel(500)
    ov:RegisterForClicks("AnyDown", "AnyUp")
    ov:Hide()

    local hl = ov:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.92, 0.60, 0.14)

    ov:SetScript("OnLeave", function()
        GameTooltip:Hide()
        HideAnglerSecureOverlay()
    end)
    ov:SetScript("PostClick", function()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.25, RefreshWidget)
        end
    end)
    ov:SetScript("OnEnter", function(self)
        if self._ttTitle then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(self._ttTitle, 1, 0.85, 0.35)
            if self._ttBody then GameTooltip:AddLine(self._ttBody, 0.85, 0.85, 0.85, true) end
            GameTooltip:Show()
        end
    end)

    anglerSecureOverlay = ov
    return ov
end

local function BindAnglerSecureHover(btn, getAttrFn)
    btn:SetScript("OnEnter", function(self)
        if InCombatLockdown and InCombatLockdown() then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("In Combat", 1, 0.45, 0.35)
            GameTooltip:AddLine("Finish combat to cast or apply a lure.", 0.85, 0.85, 0.85)
            GameTooltip:Show()
            return
        end
        local attrType, attrKey, attrVal, ttTitle, ttBody = getAttrFn(self)
        if not attrType or not attrVal or attrVal == "" then
            if ttTitle then
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(ttTitle, 1, 0.85, 0.35)
                if ttBody then GameTooltip:AddLine(ttBody, 0.85, 0.85, 0.85, true) end
                GameTooltip:Show()
            end
            return
        end
        local ov = EnsureAnglerSecureOverlay()
        anglerSecureOwner = self
        ov._ttTitle = ttTitle
        ov._ttBody = ttBody
        ov:SetAttribute("type", attrType)
        ov:SetAttribute("spell", nil)
        ov:SetAttribute("macrotext", nil)
        ov:SetAttribute(attrKey, attrVal)
        ov:ClearAllPoints()
        ov:SetAllPoints(self)
        ov:SetFrameStrata("DIALOG")
        ov:SetFrameLevel(500)
        ov:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    btn:SetScript("OnHide", function(self)
        if anglerSecureOwner == self then HideAnglerSecureOverlay() end
    end)
end

-- =========================
-- CUSTOMIZABLE 1-KEY BINDING (CAST + REEL)
-- =========================
local function StopKeyCapture()
    listeningForKey = false
    if keyBindBtn then
        keyBindBtn:SetScript("OnKeyDown", nil)
        keyBindBtn:EnableKeyboard(false)
        if keyBindBtn.SetPropagateKeyboardInput and not (InCombatLockdown and InCombatLockdown()) then
            pcall(keyBindBtn.SetPropagateKeyboardInput, keyBindBtn, true)
        end
        keyBindBtn.txt:SetText(FormatKeyName(GetDB().fishKey))
    end
end

local isReapplyingBind = false

--[[ presparkles fix
local function UpdateFishKeyBinding(force)
    if InCombatLockdown and InCombatLockdown() then return end
    if not keyOwner then
        keyOwner = CreateFrame("Frame", "JimJimAnglerKeyOwner", UIParent)
    end

    -- Self-heal stale channeling state (e.g. after zone transfer, mount, or silent interrupt)
    if isChannelingFishing then
        local chName = UnitChannelInfo and UnitChannelInfo("player")
        if not chName then
            isChannelingFishing = false
            force = true
        end
    end

    local db = GetDB()
    local key = db.fishKey or "SPACE"
    local shouldBind = Angler._enabled and db.spaceCast and (not listeningForKey)
                       and widgetFrame and widgetFrame:IsShown()
    local wantMode = shouldBind and (isChannelingFishing and "INTERACT" or "CAST") or "NONE"

    if (not force) and wantMode == lastBindMode and key == lastBindKey then return end
    lastBindMode = wantMode
    lastBindKey = key

    isReapplyingBind = true
    ClearOverrideBindings(keyOwner)
    if wantMode == "INTERACT" then
        if JimJimDB and JimJimDB.anglerSavedSoftInteract == nil then
            JimJimDB.anglerSavedSoftInteract = SafeGetCVar("SoftTargetInteract")
            SafeSetCVar("SoftTargetInteract", "3")
        end
        SetOverrideBinding(keyOwner, true, key, "INTERACTTARGET")
    elseif wantMode == "CAST" then
        if JimJimDB and JimJimDB.anglerSavedSoftInteract == nil then
            JimJimDB.anglerSavedSoftInteract = SafeGetCVar("SoftTargetInteract")
            SafeSetCVar("SoftTargetInteract", "3")
        end
        local spellName = GetFishingSpellName()
        SetOverrideBindingSpell(keyOwner, true, key, spellName)
    else
        RestoreSoftInteractCVar()
    end
    isReapplyingBind = false
end
]]

-- sparkles fix (Un-sparkle ON by default) vs presparkles fix (fast recast when Un-sparkle is OFF)
local function UpdateFishKeyBinding(force)
    if InCombatLockdown and InCombatLockdown() then return end
    if not keyOwner then
        keyOwner = CreateFrame("Frame", "JimJimAnglerKeyOwner", UIParent)
    end

    -- Self-heal stale channeling state (e.g. after zone transfer, mount, or silent interrupt)
    if isChannelingFishing then
        local chName = UnitChannelInfo and UnitChannelInfo("player")
        if not chName then
            isChannelingFishing = false
            force = true
        end
    end

    local db = GetDB()
    local useUnsparkle = (db.unsparkle ~= false)
    local key = db.fishKey or "SPACE"
    local shouldBind = Angler._enabled and db.spaceCast and (not listeningForKey)
                       and widgetFrame and widgetFrame:IsShown()
    local inLootGrace = useUnsparkle and (not isChannelingFishing) and (lootGraceUntil > GetTime())
    local wantMode
    if not shouldBind then
        wantMode = "NONE"
    elseif isChannelingFishing then
        wantMode = "INTERACT"
    elseif inLootGrace then
        wantMode = "LOOT_GRACE"
    else
        wantMode = "CAST"
    end

    if (not force) and wantMode == lastBindMode and key == lastBindKey then return end
    lastBindMode = wantMode
    lastBindKey = key

    isReapplyingBind = true
    ClearOverrideBindings(keyOwner)
    if wantMode == "INTERACT" then
        if useUnsparkle then
            -- sparkles fix: cast-scoped SoftTargetInteract CVars
            ApplyCastSoftInteractCVars()
        else
            -- presparkles fix: lightweight persistent SoftTargetInteract = 3
            if JimJimDB and JimJimDB.anglerSavedSoftInteract == nil then
                JimJimDB.anglerSavedSoftInteract = SafeGetCVar("SoftTargetInteract")
                SafeSetCVar("SoftTargetInteract", "3")
            end
        end
        SetOverrideBinding(keyOwner, true, key, "INTERACTTARGET")
    elseif wantMode == "LOOT_GRACE" then
        -- sparkles fix: hold INTERACTTARGET briefly while auto-loot finishes so a bouncy press never aborts loot
        SetOverrideBinding(keyOwner, true, key, "INTERACTTARGET")
    elseif wantMode == "CAST" then
        if useUnsparkle then
            -- sparkles fix: release SoftTargetInteract CVars immediately between casts
            RestoreSoftInteractCVar()
        else
            -- presparkles fix: keep SoftTargetInteract = 3 active for instant rapid recasting
            if JimJimDB and JimJimDB.anglerSavedSoftInteract == nil then
                JimJimDB.anglerSavedSoftInteract = SafeGetCVar("SoftTargetInteract")
                SafeSetCVar("SoftTargetInteract", "3")
            end
        end
        local spellName = GetFishingSpellName()
        SetOverrideBindingSpell(keyOwner, true, key, spellName)
    else
        lootGraceUntil = 0
        RestoreSoftInteractCVar()
    end
    isReapplyingBind = false
end

local function SetUnsparkleEnabled(enabled)
    local db = GetDB()
    db.unsparkle = enabled and true or false
    lootGraceUntil = 0
    lootGraceToken = lootGraceToken + 1
    if widgetUnsparkleCB then widgetUnsparkleCB:SetChecked(db.unsparkle) end
    if panelUnsparkleCB then panelUnsparkleCB:SetChecked(db.unsparkle) end
    if not (InCombatLockdown and InCombatLockdown()) then
        RestoreSoftInteractCVar()
        lastBindMode = nil
        UpdateFishKeyBinding(true)
    end
end

-- =========================
-- FLOATING FISHING WIDGET
-- =========================
RefreshWidget = function()
    if not widgetFrame or not widgetFrame:IsShown() then return end
    TickSessionTimer()
    local db = GetDB()
    local skill, maxSkill = GetFishingSkill()
    widgetFrame.skillText:SetText(string.format("Fishing (%d / %d)", skill, maxSkill))

    local lure = FindBestLureInBags()
    local lureID = lure and lure.id or 0
    if lureBtn then
        lastLureBtnID = lureID
        lureBtn._lure = lure
    end

    local poleOn = IsFishingPoleEquipped()
    local hasEnchant, enchantMs = GetWeaponEnchantInfo()
    local lureActive = (poleOn and hasEnchant and enchantMs) and true or false
    if lureActive then
        Angler._hadLure = true
        widgetFrame.lureStatus:SetText(string.format("|cff44dd66Lure: %dm|r", math.ceil(enchantMs / 60000)))
    else
        if Angler._hadLure and db.lureAlert and poleOn then
            Angler._hadLure = false
            ns:Print("|cffffcc33Your fishing lure has expired!|r")
            if PlaySound then PlaySound((SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959, "Master") end
        else
            Angler._hadLure = false
        end
        widgetFrame.lureStatus:SetText(poleOn and "|cffff6666No active lure|r" or "|cff888888Equip pole|r")
    end

    if lureBtn then
        local lureTxt = lure and ("Apply Lure +" .. lure.bonus) or "No Lure"
        if lureActive then
            ns.UI:SetBackdropColors(lureBtn, { 0.10, 0.28, 0.14, 0.96 }, { 0.28, 0.85, 0.40, 0.98 })
            lureBtn.lbl:SetText("|cff66ff88" .. lureTxt .. "|r")
        else
            ns.UI:SetBackdropColors(lureBtn, { 0.30, 0.10, 0.10, 0.96 }, { 0.88, 0.28, 0.28, 0.98 })
            lureBtn.lbl:SetText("|cffff8888" .. lureTxt .. "|r")
        end
    end

    widgetFrame.gearBtn.lbl:SetText(poleOn and "Equip Combat" or "Equip Fishing")

    if splashActive then
        ns.UI:SetBackdropColors(widgetFrame.splashBtn, ns.UI.COLORS.active, ns.UI.COLORS.gold)
        widgetFrame.splashBtn.lbl:SetText("|cffe6c052Boost Splash SFX|r")
    else
        ns.UI:SetBackdropColors(widgetFrame.splashBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
        widgetFrame.splashBtn.lbl:SetText("Boost Splash SFX")
    end

    local activeSec = session.activeSeconds or 0
    local gph = activeSec >= 5 and math.floor((session.ahValue / activeSec) * 3600) or 0
    widgetFrame.statsText:SetText(string.format(
        "Skill-ups: |cff44dd66+%d|r   Catches: |cffffffff%d|r\nValue: %s   Est: %s/hr",
        session.skillUps, session.catches, ns:FormatMoney(session.ahValue), ns:FormatMoney(gph)
    ))
    if widgetFrame.timerText then
        local stateTag = IsActivelyFishing() and "|cff44dd66*|r " or ""
        local prevStr = (db.prevSessionTime and db.prevSessionTime > 0)
            and ("   |cffaaaaaaPrev: " .. FormatClock(db.prevSessionTime) .. "|r") or ""
        widgetFrame.timerText:SetText(string.format("%sSession: |cffffffff%s|r%s", stateTag, FormatClock(activeSec), prevStr))
    end
    widgetFrame.lastCatch:SetText("Last: " .. session.lastCatch)

    local zoneName = GetCurrentZoneNames()
    widgetFrame.zoneLine:SetText("|cffe6c052" .. zoneName .. ":|r " .. GetTopZoneFishSummary(zoneName))

    if widgetUnsparkleCB then widgetUnsparkleCB:SetChecked(db.unsparkle ~= false) end
    if keyBindBtn and not listeningForKey then
        keyBindBtn.txt:SetText(FormatKeyName(db.fishKey))
    end

    UpdateFishKeyBinding()
end

local function CreateFishingWidget()
    if widgetFrame then return widgetFrame end

    local db = GetDB()
    local f = CreateFrame("Frame", "JimJimFishingWidget", UIParent, BackdropTemplateMixin and "BackdropTemplate")
    f:SetSize(324, 244)
    f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -30, -140)
    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetClampedToScreen(true)
    f:Hide()
    ns.UI:ApplyBackdrop(f, ns.UI.COLORS.bg, ns.UI.COLORS.border, 12)

    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        db.widgetPos = { p, rp, x, y }
    end)
    if db.widgetPos then
        local p = db.widgetPos
        f:ClearAllPoints()
        f:SetPoint(p[1] or "TOPRIGHT", UIParent, p[2] or "TOPRIGHT", p[3] or -30, p[4] or -140)
    end

    f.skillText = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    f.skillText:SetPoint("TOPLEFT", 12, -10)

    f.lureStatus = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    f.lureStatus:SetPoint("TOPRIGHT", -28, -12)

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function()
        StopKeyCapture()
        HideAnglerSecureOverlay()
        f:Hide()
        RestoreSplashAudio()
        if InCombatLockdown and InCombatLockdown() then
            pendingCombatCleanup = true
        else
            UpdateFishKeyBinding()
        end
    end)

    -- 2x2 Action Button Grid (non-secure children + UIParent secure overlay so Fishing Bar closes cleanly in combat!)
    castBtn = CreateFrame("Button", "JimJimAnglerCastBtn", f, BackdropTemplateMixin and "BackdropTemplate")
    castBtn:SetSize(148, 26)
    castBtn:SetPoint("TOPLEFT", 11, -32)
    ns.UI:ApplyBackdrop(castBtn, { 0.14, 0.24, 0.34, 0.95 }, { 0.35, 0.65, 0.95, 0.95 }, 8)
    local ct = castBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    ct:SetPoint("CENTER")
    ct:SetText("Cast Line")
    castBtn:SetScript("OnClick", function()
        if InCombatLockdown and InCombatLockdown() then
            ns:Print("|cffff9933Cannot cast Fishing while in combat.|r")
        end
    end)
    BindAnglerSecureHover(castBtn, function()
        local sp = GetFishingSpellName()
        return "spell", "spell", sp, "Cast Line", "Click to cast " .. sp .. "."
    end)

    lureBtn = CreateFrame("Button", "JimJimAnglerLureBtn", f, BackdropTemplateMixin and "BackdropTemplate")
    lureBtn:SetSize(148, 26)
    lureBtn:SetPoint("LEFT", castBtn, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(lureBtn, { 0.30, 0.10, 0.10, 0.96 }, { 0.88, 0.28, 0.28, 0.98 }, 8)
    lureBtn.lbl = lureBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    lureBtn.lbl:SetPoint("CENTER")
    lureBtn.lbl:SetText("Apply Lure")
    lureBtn:SetScript("OnClick", function()
        if InCombatLockdown and InCombatLockdown() then
            ns:Print("|cffff9933Cannot apply a fishing lure while in combat.|r")
        elseif not lureBtn._lure then
            ns:Print("|cffffcc33No fishing lure found in your bags.|r")
        end
    end)
    BindAnglerSecureHover(lureBtn, function(self)
        local l = self._lure or FindBestLureInBags()
        if l then
            return "macro", "macrotext", "/use item:" .. l.id .. "\n/use 16",
                "Apply " .. l.name .. " (+" .. l.bonus .. ")",
                "Click to attach to your equipped Fishing Pole."
        end
        return nil, nil, nil, "No Lure in Bags", "Buy Shiny Baubles, Nightcrawlers, or Bright Baubles from a Fishing Supplies vendor."
    end)

    f.gearBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    f.gearBtn:SetSize(148, 26)
    f.gearBtn:SetPoint("TOPLEFT", castBtn, "BOTTOMLEFT", 0, -5)
    ns.UI:ApplyBackdrop(f.gearBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    f.gearBtn.lbl = f.gearBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.gearBtn.lbl:SetPoint("CENTER")
    f.gearBtn.lbl:SetText("Equip Fishing")
    f.gearBtn:SetScript("OnClick", function()
        local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
        if IsFishingPoleEquipped() then
            local ok = EquipGearSet("combatGear", inCombat)
            RestoreSplashAudio()
            if not ok then
                ns:Print("|cffffcc33No combat weapons saved yet — equip your weapons out of combat once (or click Save in Angler -> Your gear).|r")
            end
        else
            EquipGearSet("fishingGear", inCombat)
        end
        C_Timer.After(0.2, RefreshWidget)
    end)

    f.splashBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    f.splashBtn:SetSize(148, 26)
    f.splashBtn:SetPoint("LEFT", f.gearBtn, "RIGHT", 6, 0)
    ns.UI:ApplyBackdrop(f.splashBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    f.splashBtn.lbl = f.splashBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.splashBtn.lbl:SetPoint("CENTER")
    f.splashBtn.lbl:SetText("Boost Splash SFX")
    f.splashBtn:SetScript("OnClick", function()
        if splashActive then RestoreSplashAudio(false, true) else EnableLouderSplash(true) end
        RefreshWidget()
    end)
    f.splashBtn:SetScript("OnEnter", function(self)
        local curDB = GetDB()
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Boost Splash SFX", 1, 0.85, 0.35)
        if curDB.boostSplashSfx then
            GameTooltip:AddLine("Mutes Music, Ambience & Dialog and boosts SFX to 100%.", 0.85, 0.85, 0.85, true)
        else
            GameTooltip:AddLine("Mutes Music, Ambience & Dialog while keeping your SFX volume unchanged.", 0.85, 0.85, 0.85, true)
        end
        GameTooltip:AddLine("Click to toggle. Restores your original audio automatically when you stop fishing.", 0.65, 0.85, 1.0, true)
        GameTooltip:Show()
    end)
    f.splashBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    f.statsText = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.statsText:SetPoint("TOPLEFT", 12, -96)
    f.statsText:SetJustifyH("LEFT")

    f.timerText = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.timerText:SetPoint("TOPLEFT", 12, -126)
    f.timerText:SetWidth(232)
    f.timerText:SetJustifyH("LEFT")
    f.timerText:SetWordWrap(false)

    local newSessBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    newSessBtn:SetSize(64, 18)
    newSessBtn:SetPoint("TOPRIGHT", -11, -124)
    ns.UI:ApplyBackdrop(newSessBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local nst = newSessBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    nst:SetPoint("CENTER"); nst:SetText("New Sess")
    newSessBtn:SetScript("OnClick", function()
        StartNewFishingSession()
        RefreshWidget()
        RefreshAnglerUI()
    end)
    newSessBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Start New Fishing Session", 1, 0.85, 0.35)
        GameTooltip:AddLine("Saves your current session length as Previous Session and resets session counters.", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    newSessBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    f.lastCatch = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    f.lastCatch:SetPoint("TOPLEFT", 12, -146)
    f.lastCatch:SetWidth(300)
    f.lastCatch:SetJustifyH("LEFT")
    f.lastCatch:SetWordWrap(false)

    f.zoneLine = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    f.zoneLine:SetPoint("TOPLEFT", 12, -162)
    f.zoneLine:SetWidth(300)
    f.zoneLine:SetJustifyH("LEFT")
    f.zoneLine:SetWordWrap(false)

    widgetUnsparkleCB = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    widgetUnsparkleCB:SetSize(20, 20)
    widgetUnsparkleCB:SetPoint("BOTTOMLEFT", 10, 32)
    widgetUnsparkleCB:SetChecked(db.unsparkle ~= false)
    local usLbl = widgetUnsparkleCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    usLbl:SetPoint("LEFT", widgetUnsparkleCB, "RIGHT", 4, 0)
    usLbl:SetText("Un-sparkle (sparkle addon fix)")
    widgetUnsparkleCB:SetScript("OnClick", function(self)
        SetUnsparkleEnabled(self:GetChecked())
    end)
    widgetUnsparkleCB:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Un-sparkle Compatibility Mode", 1, 0.85, 0.35)
        GameTooltip:AddLine("ON (Default): Cast-scoped soft-target CVars + brief post-reel grace window to prevent conflicts with Sparkles / Leatrix Plus.", 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine("OFF: Instant rapid recast mode (no post-reel delay; best if you don't use sparkle addons).", 0.65, 0.90, 0.65, true)
        GameTooltip:Show()
    end)
    widgetUnsparkleCB:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local keyCB = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    keyCB:SetSize(20, 20)
    keyCB:SetPoint("BOTTOMLEFT", 10, 9)
    keyCB:SetChecked(db.spaceCast ~= false)
    local keyLbl = keyCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    keyLbl:SetPoint("LEFT", keyCB, "RIGHT", 4, 0)
    keyLbl:SetText("1-Key cast & reel:")
    keyCB:SetScript("OnClick", function(self)
        db.spaceCast = self:GetChecked() and true or false
        lastBindMode = nil
        UpdateFishKeyBinding()
    end)

    keyBindBtn = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    keyBindBtn:SetSize(116, 22)
    keyBindBtn:SetPoint("BOTTOMRIGHT", -10, 8)
    keyBindBtn:EnableKeyboard(false)
    if keyBindBtn.SetPropagateKeyboardInput then
        pcall(keyBindBtn.SetPropagateKeyboardInput, keyBindBtn, true)
    end
    ns.UI:ApplyBackdrop(keyBindBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    keyBindBtn.txt = keyBindBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    keyBindBtn.txt:SetPoint("CENTER")
    keyBindBtn.txt:SetText(FormatKeyName(db.fishKey))

    local function SaveCapturedBind(rawKey)
        local prefix = ""
        if IsAltKeyDown and IsAltKeyDown() then prefix = prefix .. "ALT-" end
        if IsControlKeyDown and IsControlKeyDown() then prefix = prefix .. "CTRL-" end
        if IsShiftKeyDown and IsShiftKeyDown() then prefix = prefix .. "SHIFT-" end
        db.fishKey = prefix .. rawKey
        StopKeyCapture()
        lastBindMode = nil
        UpdateFishKeyBinding()
        ns:Print("Fishing 1-key bound to: |cffe6c052" .. FormatKeyName(db.fishKey) .. "|r")
    end

    -- Attached ONLY while actively listening for a new keybind; leaving OnKeyDown attached
    -- implicitly enables keyboard capture and blocks all movement/UI hotkeys in WoW!
    local function OnKeyCaptureKeyDown(self, key)
        if not listeningForKey then
            StopKeyCapture()
            return
        end
        if key == "LSHIFT" or key == "RSHIFT" or key == "LCTRL" or key == "RCTRL" or key == "LALT" or key == "RALT" or key == "UNKNOWN" then
            return
        end
        if key == "ESCAPE" then
            StopKeyCapture()
            UpdateFishKeyBinding()
            return
        end
        SaveCapturedBind(key)
    end

    keyBindBtn:SetScript("OnClick", function(self)
        if InCombatLockdown and InCombatLockdown() then
            ns:Print("Cannot change keybind during combat.")
            return
        end
        if listeningForKey then
            StopKeyCapture()
            UpdateFishKeyBinding()
            return
        end
        listeningForKey = true
        lastBindMode = nil
        UpdateFishKeyBinding()
        self.txt:SetText("|cffffd700Press key...|r")
        self:SetScript("OnKeyDown", OnKeyCaptureKeyDown)
        self:EnableKeyboard(true)
        if self.SetPropagateKeyboardInput then
            pcall(self.SetPropagateKeyboardInput, self, false)
        end
    end)

    keyBindBtn:SetScript("OnMouseDown", function(_, button)
        if not listeningForKey then return end
        if button == "LeftButton" then return end
        if button == "RightButton" then
            StopKeyCapture()
            UpdateFishKeyBinding()
            return
        end
        local map = { MiddleButton = "BUTTON3", Button4 = "BUTTON4", Button5 = "BUTTON5" }
        local mapped = map[button] or string.upper(button)
        SaveCapturedBind(mapped)
    end)

    keyBindBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Click to bind fishing key", 1, 0.85, 0.35)
        GameTooltip:AddLine("Supports any key, Shift/Ctrl/Alt combos, or Mouse3/4/5.", 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine("Active while this Fishing Bar is open.", 0.65, 0.85, 1.0)
        GameTooltip:AddLine("Press ESC or Right-Click to cancel.", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    keyBindBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    f:SetScript("OnShow", function()
        if not (InCombatLockdown and InCombatLockdown()) then
            if not IsFishingPoleEquipped() then
                -- Save combat gear (only if changed), then auto-equip fishing gear
                AutoSaveGearByState()
                EquipGearSet("fishingGear", false)
            else
                -- Already wearing pole, make sure fishing gear is saved if changed
                AutoSaveGearByState()
            end
        end
        EnableLouderSplash(false)
        UpdateFishKeyBinding(true)
        RefreshWidget()
        C_Timer.After(0.35, function()
            UpdateFishKeyBinding(true)
            RefreshWidget()
        end)
    end)
    f:SetScript("OnHide", function()
        TickSessionTimer()
        session.lastTickStamp = nil
        StopKeyCapture()
        HideAnglerSecureOverlay()
        RestoreSplashAudio()
        local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
        if inCombat then
            pendingCombatCleanup = true
            if IsFishingPoleEquipped() then
                EquipGearSet("combatGear", true)
            end
        else
            UpdateFishKeyBinding()
            if IsFishingPoleEquipped() then
                -- Save any updates to fishing gear, then auto-equip combat gear on close
                AutoSaveGearByState()
                EquipGearSet("combatGear", false)
            end
        end
    end)       
    f:SetScript("OnUpdate", function(self, elapsed)
        self._tick = (self._tick or 0) + elapsed
        if self._tick >= 1 then
            self._tick = 0
            RefreshWidget()
        end
    end)

    widgetFrame = f
    if ns.RegisterFloatingWindow then
        ns:RegisterFloatingWindow(f, function(win)
            win:ClearAllPoints()
            win:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -30, -140)
        end)
    end
    return f
end

function ns:ToggleFishingWidget()
    if not Angler._enabled then
        ns:Print("Angler module is disabled in Settings.")
        return
    end
    local f = CreateFishingWidget()
    if f:IsShown() then
        f:Hide()
    else
        f:Show()
        f:Raise()
    end
end

-- =========================
-- ANGLER TAB UI (inside Professions -> Angler)
-- =========================
RefreshAnglerUI = function()
    if not anglerPanel or not anglerPanel:IsShown() then return end

    local db = GetDB()
    for k, b in pairs(subNavBtns) do
        if k == activeAnglerSub then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            b.txt:SetTextColor(0.82, 0.80, 0.75)
        end
    end
    for k, b in pairs(codexFilterBtns) do
        if k == codexFilter then
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
            b.txt:SetTextColor(1, 0.85, 0.35)
        else
            ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            b.txt:SetTextColor(0.82, 0.80, 0.75)
        end
    end
    for k, p in pairs(subPanels) do
        p:SetShown(k == activeAnglerSub)
    end

    if activeAnglerSub == "SESSION" and subPanels.SESSION then
        TickSessionTimer()
        local p = subPanels.SESSION
        local activeSec = session.activeSeconds or 0
        local fph = activeSec >= 5 and math.floor((session.catches / activeSec) * 3600) or 0
        local skill, maxSkill = GetFishingSkill()
        p.cards.time:SetText(FormatClock(activeSec))
        p.cards.catches:SetText(tostring(session.catches))
        p.cards.fph:SetText(tostring(fph))
        p.cards.skill:SetText(string.format("%d / %d (+%d)", skill, maxSkill, session.skillUps))
        p.cards.vendor:SetText(ns:FormatMoney(session.vendorValue))
        p.cards.ah:SetText(ns:FormatMoney(session.ahValue))
        if p.cards.prevTime then
            local pt = db.prevSessionTime or 0
            p.cards.prevTime:SetText(pt > 0 and FormatClock(pt) or "--")
        end

    elseif activeAnglerSub == "LIFETIME" and subPanels.LIFETIME then
        local p = subPanels.LIFETIME
        local lt = db.lifetime
        local fph = (lt.time or 0) >= 5 and math.floor(((lt.catches or 0) / lt.time) * 3600) or 0
        p.cards.time:SetText(FormatClock(lt.time or 0))
        p.cards.catches:SetText(tostring(lt.catches or 0))
        p.cards.fph:SetText(tostring(fph))
        p.cards.vendor:SetText(ns:FormatMoney(lt.vendor or 0))
        p.cards.ah:SetText(ns:FormatMoney(lt.ah or 0))

    elseif activeAnglerSub == "NEARBY" and subPanels.NEARBY then
        local p = subPanels.NEARBY
        local zoneName, subName = GetCurrentZoneNames()
        local zStats = GetZoneStatsDB()[zoneName]
        local casts = (zStats and zStats.casts) or 0
        local catches = (zStats and zStats.catches) or 0
        local totalVal = (zStats and zStats.totalValue) or 0
        local avgCatchVal = catches > 0 and math.floor(totalVal / catches) or 0

        p.zoneTitle:SetText(zoneName .. (subName ~= "" and ("  |cffaaaaaa- " .. subName .. "|r") or ""))
        p.zoneStats:SetText(string.format(
            "Logged Casts: |cffffffff%d|r   •   Catches: |cffffffff%d|r   •   Avg/Catch: %s",
            casts, catches, avgCatchVal > 0 and ns:FormatMoney(avgCatchVal) or "|cff888888--|r"
        ))

        local merged, seenIDs = {}, {}
        for _, f in ipairs(ZONE_FISH_DB[zoneName] or {}) do
            seenIDs[f.id] = {
                id = f.id,
                name = f.name,
                expectedPct = f.pct,
                caught = 0,
            }
            table.insert(merged, seenIDs[f.id])
        end
        if zStats and zStats.fish then
            for itemID, rec in pairs(zStats.fish) do
                if seenIDs[itemID] then
                    seenIDs[itemID].caught = rec.count or 0
                else
                    local entry = {
                        id = itemID,
                        name = rec.name or ("Item #" .. itemID),
                        expectedPct = "Observed",
                        caught = rec.count or 0,
                    }
                    seenIDs[itemID] = entry
                    table.insert(merged, entry)
                end
            end
        end

        table.sort(merged, function(a, b)
            if a.caught ~= b.caught then return a.caught > b.caught end
            return a.name < b.name
        end)

        for _, r in ipairs(nearbyRows) do r:Hide() end
        local y = 0
        for i, item in ipairs(merged) do
            local row = nearbyRows[i]
            if not row then
                row = CreateFrame("Frame", nil, p.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                row:SetSize(690, 30)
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
                nearbyRows[i] = row
                row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 8, 0)
                row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.name:SetWidth(310); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
                row.exp = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.exp:SetPoint("LEFT", 360, 0); row.exp:SetWidth(90); row.exp:SetJustifyH("RIGHT")
                row.yours = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.yours:SetPoint("LEFT", 465, 0); row.yours:SetWidth(115); row.yours:SetJustifyH("RIGHT")
                row.ah = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.ah:SetPoint("RIGHT", -10, 0); row.ah:SetWidth(90); row.ah:SetJustifyH("RIGHT")
            end
            row._itemID = item.id
            row.icon:SetTexture(ns:SafeGetItemIcon(item.id))
            row.name:SetText(item.name)
            row.exp:SetText(item.expectedPct)
            if catches > 0 and item.caught > 0 then
                local pct = math.floor((item.caught / catches) * 100 + 0.5)
                row.yours:SetText(string.format("|cff44dd66%d%%|r (%d)", pct, item.caught))
            else
                row.yours:SetText("|cff7777770% (0)|r")
            end
            local ah = GetItemPrice(item.id)
            row.ah:SetText(ah > 0 and ns:FormatMoney(ah) or "|cff777777--|r")
            row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
            y = y + 32; row:Show()
        end
        p.scrollChild:SetHeight(math.max(y, 1))
        p.emptyLbl:SetShown(#merged == 0)

    elseif activeAnglerSub == "CODEX" and subPanels.CODEX then
        local p = subPanels.CODEX
        local q = string.lower(strtrim(codexSearch or ""))
        for _, r in ipairs(codexRows) do r:Hide() end
        local y = 0
        local shown = 0
        for _, fish in ipairs(FISH_CODEX) do
            local catOk = (codexFilter == "ALL") or (codexFilter == fish.cat)
            local qOk = (q == "") or string.lower(fish.name):find(q, 1, true) or string.lower(fish.zone):find(q, 1, true)
            if catOk and qOk then
                shown = shown + 1
                local row = codexRows[shown]
                if not row then
                    row = CreateFrame("Frame", nil, p.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
                    row:SetSize(690, 30)
                    ns.UI:ApplyBackdrop(row, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
                    row:EnableMouse(true)
                    row:SetScript("OnEnter", function(self)
                        if self._itemID and not self._noTooltip then
                            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                            pcall(GameTooltip.SetItemByID, GameTooltip, self._itemID)
                            GameTooltip:Show()
                        end
                    end)
                    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
                    codexRows[shown] = row
                    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 8, 0)
                    row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.name:SetWidth(220); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
                    row.zone = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); row.zone:SetPoint("LEFT", 260, 0); row.zone:SetWidth(295); row.zone:SetJustifyH("LEFT"); row.zone:SetWordWrap(false)
                    row.pct = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.pct:SetPoint("LEFT", 565, 0)
                    row.ah = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); row.ah:SetPoint("RIGHT", -10, 0)
                end
                row._itemID = fish.id
                row._noTooltip = fish.noBagPrice or (fish.cat == "Zones")
                row.icon:SetTexture(ns:SafeGetItemIcon(fish.id))
                local showItemData = (fish.cat ~= "Zones") and not fish.noBagPrice
                local have = showItemData and ns:SafeGetItemCount(fish.id, true) or 0
                row.name:SetText(fish.name .. (have > 0 and (" |cff44dd66(" .. have .. ")|r") or ""))
                row.zone:SetText(fish.zone)
                row.pct:SetText(fish.pct)
                local ah = showItemData and GetItemPrice(fish.id) or 0
                row.ah:SetText(ah > 0 and ns:FormatMoney(ah) or "|cff777777--|r")
                row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
                y = y + 32; row:Show()
            end
        end
        p.scrollChild:SetHeight(math.max(y, 1))

    elseif activeAnglerSub == "GEAR" and subPanels.GEAR then
        local p = subPanels.GEAR
        local function DescribeSet(set)
            if not set or not set[16] then return "|cff888888Not saved yet (auto-saves when you open/close the Fishing Bar)|r" end
            local mhName = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(set[16])
            local count = 0
            for _ in pairs(set) do count = count + 1 end
            return string.format("%s (%d slots saved)", mhName or ("Item #" .. set[16]), count)
        end
        p.fishDesc:SetText(DescribeSet(db.fishingGear))
        p.combatDesc:SetText(DescribeSet(db.combatGear))

        local lureLines = {}
        for _, lure in ipairs(LURES) do
            local cnt = C_Item and C_Item.GetItemCount and (C_Item.GetItemCount(lure.id) or 0) or 0
            if cnt > 0 then
                table.insert(lureLines, string.format("• %s (+%d): |cff44dd66x%d|r", lure.name, lure.bonus, cnt))
            end
        end
        if p.luresText then
            p.luresText:SetText("|cffe6c052Lures in your bags:|r\n" .. (#lureLines > 0 and table.concat(lureLines, "\n") or "|cff888888None in bags right now|r"))
        end

    elseif activeAnglerSub == "EXTRAVAGANZA" and subPanels.EXTRAVAGANZA then
        local p = subPanels.EXTRAVAGANZA
        local wday, hour, minute = GetServerCalendarTime()
        if wday == 1 and hour >= 14 and hour < 16 then
            local minsLeft = (16 - hour) * 60 - minute
            p.status:SetText(string.format("|cff44dd66ACTIVE NOW in Stranglethorn Vale!|r (%dh %dm left, ends 16:00 server)", math.floor(minsLeft / 60), minsLeft % 60))
        else
            local daysUntilSun = (8 - wday) % 7
            if daysUntilSun == 0 and hour >= 16 then daysUntilSun = 7 end
            if daysUntilSun == 0 then
                local minsUntil = (14 - hour) * 60 - minute
                p.status:SetText(string.format("Next tournament: Today at 14:00 server time (in %dh %dm)", math.floor(minsUntil / 60), minsUntil % 60))
            else
                p.status:SetText(string.format("Next tournament: Sunday 14:00 server time (in %d day%s)", daysUntilSun, daysUntilSun == 1 and "" or "s"))
            end
        end
        if p.alertCB then
            p.alertCB:SetChecked(db.extravaganzaAlerts ~= false)
        end
    end
end

local function CreateStatBox(parent, label, x, y, w, h)
    local b = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate")
    b:SetSize(w, h)
    b:SetPoint("TOPLEFT", x, y)
    ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local l = b:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    l:SetPoint("TOPLEFT", 10, -8)
    l:SetText(label)
    local v = b:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    v:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -4)
    return v
end

local function BuildAnglerUI(host)
    for _, r in ipairs({ host:GetRegions() }) do
        if r.Hide then r:Hide() end
    end

    local db = GetDB()
    anglerPanel = host

    local openBarBtn = CreateFrame("Button", nil, host, BackdropTemplateMixin and "BackdropTemplate")
    openBarBtn:SetSize(130, 24)
    openBarBtn:SetPoint("TOPRIGHT", -14, -2)
    ns.UI:ApplyBackdrop(openBarBtn, { 0.14, 0.24, 0.34, 0.95 }, { 0.35, 0.65, 0.95, 0.95 }, 8)
    local obt = openBarBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    obt:SetPoint("CENTER")
    obt:SetText("Open Fishing Bar")
    openBarBtn:SetScript("OnClick", function() ns:ToggleFishingWidget() end)

    local navItems = {
        { key = "SESSION",      label = "This session" },
        { key = "LIFETIME",     label = "Lifetime" },
        { key = "NEARBY",       label = "Nearby fish" },
        { key = "CODEX",        label = "Codex" },
        { key = "GEAR",         label = "Your gear" },
        { key = "EXTRAVAGANZA", label = "Extravaganza" },
        { key = "SOUNDS",       label = "Sounds" },
    }
    local prev
    for _, item in ipairs(navItems) do
        local b = CreateFrame("Button", nil, host, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(124, 24)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        if not prev then
            b:SetPoint("TOPLEFT", 12, -10)
        else
            b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -4)
        end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        b.txt:SetPoint("LEFT", 10, 0)
        b.txt:SetText(item.label)
        b:SetScript("OnClick", function()
            activeAnglerSub = item.key
            RefreshAnglerUI()
        end)
        subNavBtns[item.key] = b
        prev = b
    end

    local content = CreateFrame("Frame", nil, host)
    content:SetPoint("TOPLEFT", 146, -28)
    content:SetPoint("BOTTOMRIGHT", -12, 12)

    local sp = CreateFrame("Frame", nil, content)
    sp:SetAllPoints()
    sp.cards = {
        time     = CreateStatBox(sp, "ACTIVE FISHING TIME", 0,   0,    230, 56),
        catches  = CreateStatBox(sp, "CATCHES",             240, 0,    230, 56),
        fph      = CreateStatBox(sp, "FISH PER HOUR",       480, 0,    230, 56),
        skill    = CreateStatBox(sp, "FISHING SKILL",       0,   -66,  230, 56),
        vendor   = CreateStatBox(sp, "WORTH AT VENDOR",     240, -66,  230, 56),
        ah       = CreateStatBox(sp, "WORTH ON AH",         480, -66,  230, 56),
        prevTime = CreateStatBox(sp, "PREVIOUS SESSION",    0,   -132, 230, 56),
    }
    local newSessTabBtn = CreateFrame("Button", nil, sp, BackdropTemplateMixin and "BackdropTemplate")
    newSessTabBtn:SetSize(140, 26); newSessTabBtn:SetPoint("TOPLEFT", 240, -146)
    ns.UI:ApplyBackdrop(newSessTabBtn, { 0.14, 0.24, 0.34, 0.95 }, { 0.35, 0.65, 0.95, 0.95 }, 8)
    local nstt = newSessTabBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nstt:SetPoint("CENTER"); nstt:SetText("Start New Session")
    newSessTabBtn:SetScript("OnClick", function()
        StartNewFishingSession()
        RefreshWidget()
        RefreshAnglerUI()
    end)
    subPanels.SESSION = sp

    local lp = CreateFrame("Frame", nil, content)
    lp:SetAllPoints()
    lp.cards = {
        time    = CreateStatBox(lp, "TIME FISHING",    0,   0,   230, 56),
        catches = CreateStatBox(lp, "CATCHES",         240, 0,   230, 56),
        fph     = CreateStatBox(lp, "FISH PER HOUR",   480, 0,   230, 56),
        vendor  = CreateStatBox(lp, "WORTH AT VENDOR", 0,   -66, 350, 56),
        ah      = CreateStatBox(lp, "WORTH ON AH",     360, -66, 350, 56),
    }
    subPanels.LIFETIME = lp

    -- NEARBY FISH PANEL
    local np = CreateFrame("Frame", nil, content)
    np:SetAllPoints()
    local nCard = CreateFrame("Frame", nil, np, BackdropTemplateMixin and "BackdropTemplate")
    nCard:SetPoint("TOPLEFT", 0, 0); nCard:SetSize(710, 54)
    ns.UI:ApplyBackdrop(nCard, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    np.zoneTitle = nCard:CreateFontString(nil, "ARTWORK", "GameFontNormal"); np.zoneTitle:SetPoint("TOPLEFT", 12, -10)
    np.zoneStats = nCard:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); np.zoneStats:SetPoint("TOPLEFT", np.zoneTitle, "BOTTOMLEFT", 0, -6)

    local resetZBtn = CreateFrame("Button", nil, nCard, BackdropTemplateMixin and "BackdropTemplate")
    resetZBtn:SetSize(92, 22); resetZBtn:SetPoint("TOPRIGHT", -10, -16)
    ns.UI:ApplyBackdrop(resetZBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    local rzt = resetZBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); rzt:SetPoint("CENTER"); rzt:SetText("Reset Zone")
    resetZBtn:SetScript("OnClick", function()
        local z = GetCurrentZoneNames()
        GetZoneStatsDB()[z] = nil
        RefreshAnglerUI()
        RefreshWidget()
    end)

    local nHdr = CreateFrame("Frame", nil, np); nHdr:SetPoint("TOPLEFT", 0, -60); nHdr:SetSize(690, 18)
    local function NH(txt, x, w, align)
        local t = nHdr:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); t:SetPoint("LEFT", x, 0); t:SetWidth(w); t:SetJustifyH(align or "LEFT"); t:SetText(txt)
    end
    NH("FISH / POOL", 8, 300, "LEFT"); NH("EXPECTED %", 360, 90, "RIGHT"); NH("YOUR % (CAUGHT)", 465, 115, "RIGHT"); NH("AH VALUE", 590, 90, "RIGHT")

    local nScroll = CreateFrame("ScrollFrame", nil, np, "UIPanelScrollFrameTemplate")
    nScroll:SetPoint("TOPLEFT", 0, -80); nScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    np.scrollChild = CreateFrame("Frame", nil, nScroll); np.scrollChild:SetSize(690, 1); nScroll:SetScrollChild(np.scrollChild)
    np.emptyLbl = np:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    np.emptyLbl:SetPoint("CENTER", nScroll, "CENTER", 0, 10)
    np.emptyLbl:SetText("No known fish data for this zone yet.\nCast your line to automatically log what bites here!")
    np.emptyLbl:SetTextColor(0.7, 0.7, 0.7)
    subPanels.NEARBY = np

    local cp = CreateFrame("Frame", nil, content)
    cp:SetAllPoints()
    local cSearch = CreateFrame("EditBox", nil, cp, "InputBoxTemplate")
    cSearch:SetSize(220, 20); cSearch:SetPoint("TOPLEFT", 4, 0); cSearch:SetAutoFocus(false)
    cSearch:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    cSearch:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    cSearch:SetScript("OnTextChanged", function(self) codexSearch = self:GetText() or ""; RefreshAnglerUI() end)
    local cPH = cSearch:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); cPH:SetPoint("LEFT", 4, 0); cPH:SetText("Search fish or zone...")
    cSearch:HookScript("OnTextChanged", function(self) cPH:SetShown((self:GetText() or "") == "") end)

    local prevCF
    for _, key in ipairs({ "ALL", "Cooking", "Alchemy", "Rare", "Gear", "Zones" }) do
        local b = CreateFrame("Button", nil, cp, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(64, 20)
        if not prevCF then b:SetPoint("LEFT", cSearch, "RIGHT", 8, 0) else b:SetPoint("LEFT", prevCF, "RIGHT", 4, 0) end
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); b.txt:SetPoint("CENTER"); b.txt:SetText(key == "ALL" and "All" or key)
        b:SetScript("OnClick", function() codexFilter = key; RefreshAnglerUI() end)
        codexFilterBtns[key] = b
        prevCF = b
    end

    local cScroll = CreateFrame("ScrollFrame", nil, cp, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 0, -28); cScroll:SetPoint("BOTTOMRIGHT", -22, 0)
    cp.scrollChild = CreateFrame("Frame", nil, cScroll); cp.scrollChild:SetSize(690, 1); cScroll:SetScrollChild(cp.scrollChild)
    subPanels.CODEX = cp

    local gp = CreateFrame("Frame", nil, content)
    gp:SetAllPoints()

    local function MakeGearCard(titleTxt, key, x)
        local card = CreateFrame("Frame", nil, gp, BackdropTemplateMixin and "BackdropTemplate")
        card:SetSize(350, 115); card:SetPoint("TOPLEFT", x, 0)
        ns.UI:ApplyBackdrop(card, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        local h = card:CreateFontString(nil, "ARTWORK", "GameFontNormal"); h:SetPoint("TOPLEFT", 12, -10); h:SetText(titleTxt)
        local desc = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); desc:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8); desc:SetWidth(326); desc:SetJustifyH("LEFT")

        local saveB = CreateFrame("Button", nil, card, BackdropTemplateMixin and "BackdropTemplate")
        saveB:SetSize(150, 22); saveB:SetPoint("BOTTOMLEFT", 10, 10)
        ns.UI:ApplyBackdrop(saveB, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
        local st = saveB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); st:SetPoint("CENTER"); st:SetText("Save what you wear")
        saveB:SetScript("OnClick", function() SaveCurrentGear(key, false); RefreshAnglerUI() end)

        local putB = CreateFrame("Button", nil, card, BackdropTemplateMixin and "BackdropTemplate")
        putB:SetSize(110, 22); putB:SetPoint("BOTTOMRIGHT", -10, 10)
        ns.UI:ApplyBackdrop(putB, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
        local pt = putB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); pt:SetPoint("CENTER"); pt:SetText("Put on")
        putB:SetScript("OnClick", function()
            local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
            EquipGearSet(key, inCombat)
            C_Timer.After(0.2, RefreshWidget)
        end)
        return desc
    end

    gp.fishDesc = MakeGearCard("Fishing Gear (Auto-equips on open)", "fishingGear", 0)
    gp.combatDesc = MakeGearCard("Combat Gear (Auto-equips on close)", "combatGear", 360)

    local aggroCB = CreateFrame("CheckButton", nil, gp, "UICheckButtonTemplate")
    aggroCB:SetSize(22, 22); aggroCB:SetPoint("TOPLEFT", 0, -130); aggroCB:SetChecked(db.swapOnAggro ~= false)
    local aggroLbl = aggroCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); aggroLbl:SetPoint("LEFT", aggroCB, "RIGHT", 4, 0); aggroLbl:SetText("Something attacks you: swap to combat weapons at once")
    aggroCB:SetScript("OnClick", function(self) db.swapOnAggro = self:GetChecked() and true or false end)

    local backCB = CreateFrame("CheckButton", nil, gp, "UICheckButtonTemplate")
    backCB:SetSize(22, 22); backCB:SetPoint("TOPLEFT", aggroCB, "BOTTOMLEFT", 0, -6); backCB:SetChecked(db.swapBack ~= false)
    local backLbl = backCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); backLbl:SetPoint("LEFT", backCB, "RIGHT", 4, 0); backLbl:SetText("After the fight: put your fishing gear back on")
    backCB:SetScript("OnClick", function(self) db.swapBack = self:GetChecked() and true or false end)

    gp.luresText = gp:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    gp.luresText:SetPoint("TOPLEFT", backCB, "BOTTOMLEFT", 0, -14); gp.luresText:SetWidth(700); gp.luresText:SetJustifyH("LEFT")
    subPanels.GEAR = gp

    local ep = CreateFrame("Frame", nil, content)
    ep:SetAllPoints()
    local eCard = CreateFrame("Frame", nil, ep, BackdropTemplateMixin and "BackdropTemplate")
    eCard:SetPoint("TOPLEFT", 0, 0); eCard:SetSize(710, 265)
    ns.UI:ApplyBackdrop(eCard, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
    local eh = eCard:CreateFontString(nil, "ARTWORK", "GameFontNormal"); eh:SetPoint("TOPLEFT", 12, -12); eh:SetText("Stranglethorn Fishing Extravaganza")
    ep.status = eCard:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); ep.status:SetPoint("TOPLEFT", eh, "BOTTOMLEFT", 0, -8)
    local eInfo = eCard:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); eInfo:SetPoint("TOPLEFT", ep.status, "BOTTOMLEFT", 0, -12); eInfo:SetWidth(680); eInfo:SetJustifyH("LEFT")
    eInfo:SetText("Catch 40 Speckled Tastyfish in Stranglethorn Vale on Sundays (14:00-16:00) and turn them in to Riggle Bassbait in Booty Bay.\n\nRewards:\n• Arcanite Fishing Pole (+35 Fishing)\n• Hook of the Master Angler (Aquatic Form trinket)\n• Lucky Fishing Hat (+5) / Nat Pagle's Extreme Anglin' Boots (+5) / High Test Eternium Fishing Line (+5)\n• Rare Fish (Turn in to Fishbot 5000 in Booty Bay): Keefer's Angelfish, Dezian Queenfish, Brownell's Blue Striped Racer")

    local exAlertCB = CreateFrame("CheckButton", nil, eCard, "UICheckButtonTemplate")
    exAlertCB:SetSize(22, 22); exAlertCB:SetPoint("BOTTOMLEFT", 10, 10)
    exAlertCB:SetChecked(db.extravaganzaAlerts ~= false)
    local exAlertLbl = exAlertCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    exAlertLbl:SetPoint("LEFT", exAlertCB, "RIGHT", 4, 0)
    exAlertLbl:SetText("Alert before tournament starts (1 hour, 20 minute, and 3 minute notices)")
    ep.alertCB = exAlertCB

    local testAlertBtn = CreateFrame("Button", nil, eCard, BackdropTemplateMixin and "BackdropTemplate")
    testAlertBtn:SetSize(96, 22); testAlertBtn:SetPoint("BOTTOMRIGHT", -12, 10)
    ns.UI:ApplyBackdrop(testAlertBtn, { 0.24, 0.18, 0.06, 0.95 }, ns.UI.COLORS.gold, 6)
    local tabt = testAlertBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    tabt:SetPoint("CENTER"); tabt:SetText("Test Alert")
    testAlertBtn:SetScript("OnClick", function()
        FireExtravaganzaNotice(3, true, true)
    end)
    subPanels.EXTRAVAGANZA = ep

    local sndp = CreateFrame("Frame", nil, content)
    sndp:SetAllPoints()
    local soundCheckboxes = {}
    local function AddSoundCB(label, key, y, xOff, defaultOn)
        local cb = CreateFrame("CheckButton", nil, sndp, "UICheckButtonTemplate")
        cb:SetSize(22, 22); cb:SetPoint("TOPLEFT", xOff or 0, y)
        cb:SetChecked(defaultOn and (db[key] ~= false) or (db[key] == true))
        local lbl = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); lbl:SetPoint("LEFT", cb, "RIGHT", 4, 0); lbl:SetText(label)
        cb:SetScript("OnClick", function(self)
            db[key] = self:GetChecked() and true or false
            if key == "louderSplash" and not db[key] and splashActive then
                RestoreSplashAudio()
                RefreshWidget()
            elseif key == "boostSplashSfx" and splashActive then
                if db[key] then
                    SafeSetCVar("Sound_EnableSFX", "1")
                    SafeSetCVar("Sound_SFXVolume", "1.0")
                else
                    local saved = JimJimDB and JimJimDB.anglerSavedCVars
                    if saved then
                        if saved.sfx ~= nil then SafeSetCVar("Sound_SFXVolume", saved.sfx) end
                        if saved.enSfx ~= nil then SafeSetCVar("Sound_EnableSFX", saved.enSfx) end
                    end
                end
            elseif key == "extravaganzaAlerts" and ep.alertCB then
                ep.alertCB:SetChecked(db[key])
            end
        end)
        soundCheckboxes[key] = cb
    end
    exAlertCB:SetScript("OnClick", function(self)
        db.extravaganzaAlerts = self:GetChecked() and true or false
        if soundCheckboxes.extravaganzaAlerts then
            soundCheckboxes.extravaganzaAlerts:SetChecked(db.extravaganzaAlerts)
        end
    end)
    AddSoundCB("Auto-mute Music, Ambience & Dialog while fishing (Louder Splash)", "louderSplash", 0, 0, false)
    AddSoundCB("Also boost Sound Effects (SFX) to 100% while Splash is active", "boostSplashSfx", -26, 20, false)
    AddSoundCB("Enable sound when game is in the background", "bgSound", -60, 0, true)
    AddSoundCB("Play chime when you catch a fish", "catchSound", -90, 0, true)
    AddSoundCB("Warn when your lure expires", "lureAlert", -120, 0, true)
    AddSoundCB("STV Fishing Extravaganza alerts (1 hr, 20 min, and 3 min before 14:00 Sunday)", "extravaganzaAlerts", -150, 0, true)

    panelUnsparkleCB = CreateFrame("CheckButton", nil, sndp, "UICheckButtonTemplate")
    panelUnsparkleCB:SetSize(22, 22); panelUnsparkleCB:SetPoint("TOPLEFT", 0, -184)
    panelUnsparkleCB:SetChecked(db.unsparkle ~= false)
    local pusLbl = panelUnsparkleCB:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    pusLbl:SetPoint("LEFT", panelUnsparkleCB, "RIGHT", 4, 0)
    pusLbl:SetText("Un-sparkle (fix Sparkles / Leatrix hotkey conflicts; uncheck for instant rapid recast)")
    panelUnsparkleCB:SetScript("OnClick", function(self)
        SetUnsparkleEnabled(self:GetChecked())
    end)
    subPanels.SOUNDS = sndp

    RefreshAnglerUI()
end

-- =========================
-- EVENTS
-- =========================
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", function(_, event, arg1, _, arg3)
    if event == "PLAYER_REGEN_ENABLED" and pendingCombatCleanup then
        pendingCombatCleanup = false
        if keyOwner then ClearOverrideBindings(keyOwner) end
        RestoreSoftInteractCVar()
        lastBindMode = nil
        lastBindKey = nil
        if not Angler._enabled then
            ev:UnregisterAllEvents()
            return
        end
    end

    if not Angler._enabled then return end
    local db = GetDB()

    if event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_START" then
        if arg1 ~= "player" then return end
        local spellName = UnitChannelInfo("player") or UnitCastingInfo("player")
        if (not spellName) and arg3 and C_Spell and C_Spell.GetSpellInfo then
            local info = C_Spell.GetSpellInfo(arg3)
            spellName = info and info.name
        end
        if spellName and string.lower(spellName):find("fishing", 1, true) then
            if not isChannelingFishing then
                MarkFishingActivity()
                TickSessionTimer()
                Angler._lastCastStamp = GetTime()
                isChannelingFishing = true
                lootGraceUntil = 0 -- sparkles fix: new cast started cleanly
                lootGraceToken = lootGraceToken + 1

                local zName = GetCurrentZoneNames()
                local zs = GetZoneStatsDB()
                zs[zName] = zs[zName] or { casts = 0, catches = 0, totalValue = 0, fish = {} }
                zs[zName].casts = (zs[zName].casts or 0) + 1
            end

            EnableLouderSplash(false)
            UpdateFishKeyBinding()
            RefreshWidget()
        end

    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
        if arg1 ~= "player" then return end
        if isChannelingFishing then
            local stillChanneling = UnitChannelInfo and UnitChannelInfo("player")
            if event == "UNIT_SPELLCAST_CHANNEL_STOP" or not stillChanneling then
                isChannelingFishing = false
                Angler._lastChannelEndStamp = GetTime()
                if Angler._lastCastStamp then
                    db.lifetime.time = (db.lifetime.time or 0) + math.max(0, GetTime() - Angler._lastCastStamp)
                    Angler._lastCastStamp = nil
                end
                MarkFishingActivity()
                TickSessionTimer()
                if (db.unsparkle ~= false) and event == "UNIT_SPELLCAST_CHANNEL_STOP" and C_Timer and C_Timer.After then
                    -- sparkles fix: 0.45s loot-safe grace window on normal channel stop (cleared early on LOOT_CLOSED)
                    lootGraceUntil = GetTime() + 0.45
                    lootGraceToken = lootGraceToken + 1
                    local myTok = lootGraceToken
                    UpdateFishKeyBinding(true)
                    C_Timer.After(0.46, function()
                        if lootGraceToken == myTok and not isChannelingFishing then
                            lootGraceUntil = 0
                            UpdateFishKeyBinding(true)
                        end
                    end)
                else
                    -- presparkles fix: instant recast mode (0ms delay)
                    lootGraceUntil = 0
                    UpdateFishKeyBinding(true)
                end
            end
        end

    elseif event == "LOOT_READY" or event == "LOOT_OPENED" then
        if IsFishingLoot and IsFishingLoot() then
            fishingLootWindowOpen = true
            lastFishingLootStamp = GetTime()
        elseif event == "LOOT_OPENED" then
            fishingLootWindowOpen = false
        end

    elseif event == "LOOT_CLOSED" then
        if fishingLootWindowOpen then
            lastFishingLootStamp = GetTime()
        end
        fishingLootWindowOpen = false
        -- sparkles fix: once fishing loot finishes, release the grace window promptly so next cast is snappy
        if lootGraceUntil > GetTime() then
            lootGraceToken = lootGraceToken + 1
            local myTok = lootGraceToken
            if C_Timer and C_Timer.After then
                C_Timer.After(0.08, function()
                    if lootGraceToken == myTok and not isChannelingFishing then
                        lootGraceUntil = 0
                        UpdateFishKeyBinding(true)
                    end
                end)
            else
                lootGraceUntil = 0
                UpdateFishKeyBinding(true)
            end
        end

    elseif event == "CHAT_MSG_LOOT" then
        if issecretvalue and issecretvalue(arg1) then return end
        local now = GetTime()
        local recentCast = isChannelingFishing
            or (Angler._lastChannelEndStamp and (now - Angler._lastChannelEndStamp) <= 4.5)
            or (Angler._lastCastStamp and (now - Angler._lastCastStamp) <= 30.0)
        local inNonFishUI = (MerchantFrame and MerchantFrame:IsShown())
            or (MailFrame and MailFrame:IsShown())
            or (AuctionFrame and AuctionFrame:IsShown())
            or (AuctionHouseFrame and AuctionHouseFrame:IsShown())
            or (TradeFrame and TradeFrame:IsShown())
            or (BankFrame and BankFrame:IsShown())
        local fromFishingLoot = fishingLootWindowOpen
            or (lastFishingLootStamp > 0 and (now - lastFishingLootStamp) <= 2.5)
            or (recentCast and not inNonFishUI)
            or (IsFishingPoleEquipped() and (not (InCombatLockdown and InCombatLockdown())) and (not inNonFishUI))
        if not fromFishingLoot then return end
        if not arg1 or not arg1:find("You receive", 1, true) then return end

        local link = arg1:match("(|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r)") or arg1:match("(|Hitem:[^|]+|h%[[^%]]+%]|h)")
        if not link then return end
        local itemID = tonumber(link:match("item:(%d+)"))
        if not itemID then return end
        local qty = tonumber(arg1:match("|h|rx(%d+)") or arg1:match("x(%d+)%.?$")) or 1
        local itemName = ns:SafeGetItemInfo(itemID) or ("Item #" .. itemID)

        MarkFishingActivity()
        TickSessionTimer()
        local ah, vendor = GetItemPrice(itemID, link)
        session.catches = session.catches + qty
        session.vendorValue = session.vendorValue + (vendor * qty)
        session.ahValue = session.ahValue + (ah * qty)
        session.lastCatch = link .. (qty > 1 and (" x" .. qty) or "")

        db.lifetime.catches = (db.lifetime.catches or 0) + qty
        db.lifetime.vendor = (db.lifetime.vendor or 0) + (vendor * qty)
        db.lifetime.ah = (db.lifetime.ah or 0) + (ah * qty)

        -- Record empirical catch stats for current zone
        local zName = GetCurrentZoneNames()
        local zs = GetZoneStatsDB()
        zs[zName] = zs[zName] or { casts = 0, catches = 0, totalValue = 0, fish = {} }
        local zr = zs[zName]
        zr.catches = (zr.catches or 0) + qty
        zr.totalValue = (zr.totalValue or 0) + (ah * qty)
        zr.fish[itemID] = zr.fish[itemID] or { name = itemName, count = 0 }
        zr.fish[itemID].name = itemName
        zr.fish[itemID].count = (zr.fish[itemID].count or 0) + qty

        if db.catchSound and PlaySound then
            PlaySound((SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) or 856, "Master")
        end
        RefreshWidget()
        RefreshAnglerUI()

    elseif event == "CHAT_MSG_SKILL" then
        if issecretvalue and issecretvalue(arg1) then return end
        if arg1 and string.lower(arg1):find("fishing", 1, true) then
            session.skillUps = session.skillUps + 1
            RefreshWidget()
            RefreshAnglerUI()
        end

    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
            if isChannelingFishing and not (UnitChannelInfo and UnitChannelInfo("player")) then
                isChannelingFishing = false
            end
            UpdateFishKeyBinding(true)
            if C_Timer and C_Timer.After then
                C_Timer.After(0.5, function() UpdateFishKeyBinding(true) end)
            end
        end
        RefreshWidget()
        RefreshAnglerUI()

    elseif event == "UPDATE_BINDINGS" then
        if (not isReapplyingBind) and widgetFrame and widgetFrame:IsShown() then
            if C_Timer and C_Timer.After then
                C_Timer.After(0.05, function() UpdateFishKeyBinding(true) end)
            else
                UpdateFishKeyBinding(true)
            end
        end

    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        AutoSaveGearByState(arg1)
        local poleOn = IsFishingPoleEquipped()
        if poleOn and not isAutoSwapping then
            local f = CreateFishingWidget()
            if not f:IsShown() then
                f:Show()
                f:Raise()
            end
            EnableLouderSplash(false)
            UpdateFishKeyBinding(true)
        elseif not poleOn and not isAutoSwapping then
            RestoreSplashAudio()
        end
        RefreshWidget()
        RefreshAnglerUI()

    elseif event == "PLAYER_REGEN_DISABLED" then
        StopKeyCapture()
        HideAnglerSecureOverlay()
        lootGraceUntil = 0
        lootGraceToken = lootGraceToken + 1
        if isChannelingFishing and Angler._lastCastStamp then
            db.lifetime.time = (db.lifetime.time or 0) + math.max(0, GetTime() - Angler._lastCastStamp)
            Angler._lastCastStamp = nil
        end
        isChannelingFishing = false
        if db.swapOnAggro and IsFishingPoleEquipped() and db.combatGear and db.combatGear[16] then
            if EquipGearSet("combatGear", true) then
                swapBackAfterCombat = true
            end
        end
        RefreshWidget()
        if C_Timer and C_Timer.After then C_Timer.After(0.25, RefreshWidget) end

    elseif event == "PLAYER_REGEN_ENABLED" then
        if not listeningForKey and keyBindBtn and keyBindBtn.SetPropagateKeyboardInput then
            pcall(keyBindBtn.SetPropagateKeyboardInput, keyBindBtn, true)
        end
        if swapBackAfterCombat and db.swapBack then
            swapBackAfterCombat = false
            if widgetFrame and widgetFrame:IsShown() then
                EquipGearSet("fishingGear", false)
            end
        end
        UpdateFishKeyBinding(true)

    elseif event == "PLAYER_LOGOUT" then
        TickSessionTimer()
        if (session.activeSeconds or 0) >= 10 then
            db.prevSessionTime = math.floor(session.activeSeconds + 0.5)
        end
        RestoreSplashAudio(true)
        RestoreSoftInteractCVar()
    end
end)

function Angler:OnEnable()
    GetDB()
    GetZoneStatsDB()
    -- Crash recovery: if a previous session exited abruptly while Louder Splash or SoftTargetInteract was modified, restore them
    if JimJimDB and JimJimDB.anglerSavedCVars then
        RestoreSplashAudio(true)
    end
    if JimJimDB and (JimJimDB.anglerSavedSoftInteractCVars ~= nil or JimJimDB.anglerSavedSoftInteract ~= nil) then
        RestoreSoftInteractCVar()
    end
    pendingCombatCleanup = false
    lastBindMode = nil
    lastBindKey = nil
    lastLureBtnID = false

    if ns.RegisterAnglerSubTab then
        ns:RegisterAnglerSubTab(BuildAnglerUI, RefreshAnglerUI)
    end
    ev:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
    ev:RegisterEvent("UNIT_SPELLCAST_START")
    ev:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    ev:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
    ev:RegisterEvent("UNIT_SPELLCAST_FAILED")
    ev:RegisterEvent("LOOT_READY")
    ev:RegisterEvent("LOOT_OPENED")
    ev:RegisterEvent("LOOT_CLOSED")
    ev:RegisterEvent("CHAT_MSG_LOOT")
    ev:RegisterEvent("CHAT_MSG_SKILL")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    ev:RegisterEvent("ZONE_CHANGED")
    ev:RegisterEvent("UPDATE_BINDINGS")
    ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    ev:RegisterEvent("PLAYER_REGEN_DISABLED")
    ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:RegisterEvent("PLAYER_LOGOUT")
    if extravaganzaTicker then extravaganzaTicker:Cancel(); extravaganzaTicker = nil end
    if C_Timer and C_Timer.NewTicker then
        extravaganzaTicker = C_Timer.NewTicker(30, CheckExtravaganzaAlerts)
        C_Timer.After(5, CheckExtravaganzaAlerts)
    end
end

function Angler:OnDisable()
    ev:UnregisterAllEvents()
    if extravaganzaTicker then extravaganzaTicker:Cancel(); extravaganzaTicker = nil end
    if extravaganzaToast then extravaganzaToast:Hide() end
    StopKeyCapture()
    HideAnglerSecureOverlay()
    RestoreSplashAudio(true)
    isChannelingFishing = false
    lootGraceUntil = 0
    lootGraceToken = lootGraceToken + 1
    fishingLootWindowOpen = false
    lastBindMode = nil
    lastBindKey = nil
    if InCombatLockdown and InCombatLockdown() then
        pendingCombatCleanup = true
        ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        if keyOwner then ClearOverrideBindings(keyOwner) end
        RestoreSoftInteractCVar()
    end
    if widgetFrame then widgetFrame:Hide() end
end