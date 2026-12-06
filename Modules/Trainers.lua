local _, ns = ...

local Trainers = {}
ns.Trainers = Trainers

-- Classic / WoW Forever Zone uiMapIDs and Continent lookup
local ZONE_MAP_IDS = {
    ["Durotar"]             = 1411, ["Mulgore"]             = 1412, ["The Barrens"]         = 1413,
    ["Barrens"]             = 1413, ["Alterac Mountains"]   = 1416, ["Arathi Highlands"]    = 1417,
    ["Badlands"]            = 1418, ["Blasted Lands"]       = 1419, ["Tirisfal Glades"]     = 1420,
    ["Silverpine Forest"]   = 1421, ["Western Plaguelands"] = 1422, ["Eastern Plaguelands"] = 1423,
    ["Hillsbrad Foothills"] = 1424, ["The Hinterlands"]     = 1425, ["Hinterlands"]         = 1425,
    ["Dun Morogh"]          = 1426, ["Searing Gorge"]       = 1427, ["Burning Steppes"]     = 1428,
    ["Elwynn Forest"]       = 1429, ["Duskwood"]            = 1431, ["Loch Modan"]          = 1432,
    ["Redridge Mountains"]  = 1433, ["Stranglethorn Vale"]  = 1434, ["Swamp of Sorrows"]    = 1435,
    ["Westfall"]            = 1436, ["Wetlands"]            = 1437, ["Teldrassil"]          = 1438,
    ["Darkshore"]           = 1439, ["Ashenvale"]           = 1440, ["Thousand Needles"]    = 1441,
    ["Stonetalon Mountains"]= 1442, ["Desolace"]            = 1443, ["Feralas"]             = 1444,
    ["Dustwallow Marsh"]    = 1445, ["Tanaris"]             = 1446, ["Azshara"]             = 1447,
    ["Felwood"]             = 1448, ["Un'Goro Crater"]      = 1449, ["Moonglade"]           = 1450,
    ["Silithus"]            = 1451, ["Winterspring"]        = 1452, ["Stormwind City"]      = 1453,
    ["Orgrimmar"]           = 1454, ["Ironforge"]           = 1455, ["Thunder Bluff"]       = 1456,
    ["Darnassus"]           = 1457, ["Undercity"]           = 1458,
}

local ZONE_CONTINENTS = {
    ["Stormwind City"] = "EK", ["Ironforge"] = "EK", ["Undercity"] = "EK",
    ["Elwynn Forest"] = "EK", ["Dun Morogh"] = "EK", ["Loch Modan"] = "EK",
    ["Westfall"] = "EK", ["Redridge Mountains"] = "EK", ["Duskwood"] = "EK",
    ["Wetlands"] = "EK", ["Hillsbrad Foothills"] = "EK", ["Alterac Mountains"] = "EK",
    ["Arathi Highlands"] = "EK", ["The Hinterlands"] = "EK", ["Tirisfal Glades"] = "EK",
    ["Silverpine Forest"] = "EK", ["Western Plaguelands"] = "EK", ["Eastern Plaguelands"] = "EK",
    ["Badlands"] = "EK", ["Searing Gorge"] = "EK", ["Burning Steppes"] = "EK",
    ["Swamp of Sorrows"] = "EK", ["Blasted Lands"] = "EK", ["Stranglethorn Vale"] = "EK",
    ["Dalaran"] = "EK",
    ["Darnassus"] = "Kalimdor", ["Orgrimmar"] = "Kalimdor", ["Thunder Bluff"] = "Kalimdor",
    ["Teldrassil"] = "Kalimdor", ["Darkshore"] = "Kalimdor", ["Ashenvale"] = "Kalimdor",
    ["Durotar"] = "Kalimdor", ["Mulgore"] = "Kalimdor", ["The Barrens"] = "Kalimdor",
    ["Stonetalon Mountains"] = "Kalimdor", ["Thousand Needles"] = "Kalimdor", ["Desolace"] = "Kalimdor",
    ["Dustwallow Marsh"] = "Kalimdor", ["Feralas"] = "Kalimdor", ["Tanaris"] = "Kalimdor",
    ["Azshara"] = "Kalimdor", ["Felwood"] = "Kalimdor", ["Un'Goro Crater"] = "Kalimdor",
    ["Moonglade"] = "Kalimdor", ["Silithus"] = "Kalimdor", ["Winterspring"] = "Kalimdor",
    ["Mount Hyjal"] = "Kalimdor", ["Riverglades"] = "Kalimdor",
    ["Zephras Isles"] = "Neutral",
}

local dynamicMapCache = nil

local function ResolveMapID(zoneName, explicitID)
    if explicitID then return explicitID end
    if not zoneName then return nil end
    if ZONE_MAP_IDS[zoneName] then return ZONE_MAP_IDS[zoneName] end
    local lz = string.lower(zoneName)
    for k, id in pairs(ZONE_MAP_IDS) do
        if string.lower(k) == lz then return id end
    end
    -- Dynamically discover WoW Forever custom zone uiMapIDs (Mount Hyjal, Riverglades, Zephras Isles, etc.)
    if not dynamicMapCache and C_Map and C_Map.GetMapChildrenInfo then
        dynamicMapCache = {}
        local ok, children = pcall(C_Map.GetMapChildrenInfo, 947, nil, true)
        if ok and children then
            for _, info in ipairs(children) do
                if info and info.name and info.mapID then
                    dynamicMapCache[string.lower(info.name)] = info.mapID
                end
            end
        end
    end
    if dynamicMapCache then
        if dynamicMapCache[lz] then return dynamicMapCache[lz] end
        for name, id in pairs(dynamicMapCache) do
            if name:find(lz, 1, true) or lz:find(name, 1, true) then
                return id
            end
        end
    end
    return nil
end

local function GetPlayerLocationInfo()
    local curZone = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or ""
    local curCont = ZONE_CONTINENTS[curZone]
    if (not curCont) and C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo then
        local mapID = C_Map.GetBestMapForUnit("player")
        local guard = 0
        while mapID and guard < 8 do
            guard = guard + 1
            if mapID == 1415 then curCont = "EK"; break
            elseif mapID == 1414 then curCont = "Kalimdor"; break end
            local info = C_Map.GetMapInfo(mapID)
            if not info or not info.parentMapID or info.parentMapID == mapID then break end
            mapID = info.parentMapID
        end
    end
    return curZone, curCont
end

function Trainers:ShowOnMap(entry)
    if not entry then return end
    local mapID = ResolveMapID(entry.zone, entry.mapID)
    local x, y = tonumber(entry.x), tonumber(entry.y)
    local coordText = (x and y) and string.format(" (%.1f, %.1f)", x, y) or ""
    local locText = entry.zone .. (entry.subzone and entry.subzone ~= "" and (" - " .. entry.subzone) or "") .. coordText

    -- Open World Map (works with default Blizzard WorldMap, OpenMap, Leatrix Maps, etc.)
    if OpenWorldMap and mapID then
        pcall(OpenWorldMap, mapID)
    elseif ToggleWorldMap and not (WorldMapFrame and WorldMapFrame:IsShown()) then
        pcall(ToggleWorldMap)
    end
    if mapID and WorldMapFrame and WorldMapFrame.SetMapID then
        pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
    end

    local pinnedNative = false
    if mapID and x and y and C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
        local canPin = (not C_Map.CanSetUserWaypointOnMap) or C_Map.CanSetUserWaypointOnMap(mapID)
        if canPin then
            local ok = pcall(function()
                local pt = UiMapPoint.CreateFromCoordinates(mapID, x / 100, y / 100)
                C_Map.SetUserWaypoint(pt)
                if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
                    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
                end
            end)
            if ok then pinnedNative = true end
        end
    end

    -- Optional TomTom waypoint if user has TomTom installed (never required)
    local pinnedTomTom = false
    if mapID and x and y and TomTom and TomTom.AddWaypoint then
        local ok = pcall(TomTom.AddWaypoint, TomTom, mapID, x / 100, y / 100, {
            title = entry.name .. " (" .. (entry.rank or "Trainer") .. ")",
            persistent = false,
            minimap = true,
            world = true,
        })
        if ok then pinnedTomTom = true end
    end

    local pinNote = ""
    if pinnedNative and pinnedTomTom then
        pinNote = " |cff44dd66[Map Pin + TomTom set]|r"
    elseif pinnedNative then
        pinNote = " |cff44dd66[Map Pin set]|r"
    elseif pinnedTomTom then
        pinNote = " |cff44dd66[TomTom waypoint set]|r"
    elseif not mapID then
        pinNote = " |cff888888(Custom zone - check coordinates)|r"
    end
    ns:Print("|cffe6c052" .. entry.name .. "|r - " .. locText .. pinNote)
end

-- =========================
-- TRAINER DATABASE (All 12 Professions — Classic + WoW Forever)
-- =========================
local STANDARD_STATION_TIP = "Tip: Forges, anvils, cooking fires, looms, and profession supply vendors can always be found near trainers in major towns. Ask any city guard for directions."

local PROF_TRAINERS = {
    ["Blacksmithing"] = {
        stationTip = "Tip: Forges, anvils, and Blacksmithing supply vendors (flux, coal, hammers) can always be found right beside town trainers. Ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice", cap = 75, reqSkill = 0, reqLevel = 5, cost = "10c",
                note = "Trains 1-75. Journeyman/Expert trainers in capitals also teach Apprentice.",
                trainers = {
                    { name = "Dane Lindgren",      faction = "Alliance", zone = "Stormwind City",  subzone = "Dwarven District",     x = 64.2, y = 37.2 },
                    { name = "Groum Whitebeard",   faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 51.0, y = 42.6 },
                    { name = "Argus",              faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 41.7, y = 65.6 },
                    { name = "Tognus Flintfire",   faction = "Alliance", zone = "Dun Morogh",      subzone = "Kharanos",             x = 45.3, y = 52.0 },
                    { name = "Ug'thok",            faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 80.2, y = 23.6 },
                    { name = "Basil Frye",         faction = "Horde",    zone = "Undercity",       subzone = "War Quarter",          x = 60.4, y = 29.6 },
                    { name = "Thrag Stonehoof",    faction = "Horde",    zone = "Thunder Bluff",   subzone = "Lower Rise",           x = 39.2, y = 55.6 },
                    { name = "Dwukk",              faction = "Horde",    zone = "Durotar",         subzone = "Razor Hill",           x = 52.0, y = 40.7 },
                },
            },
            {
                rank = "Journeyman", cap = 150, reqSkill = 50, reqLevel = 10, cost = "5s",
                note = "Trains 75-150 (and all Apprentice recipes).",
                trainers = {
                    { name = "Therum Deepforge",   faction = "Alliance", zone = "Stormwind City",  subzone = "Dwarven District",     x = 63.6, y = 37.0 },
                    { name = "Rotgath Stonebeard", faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 51.6, y = 43.2 },
                    { name = "Snarl",              faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 79.8, y = 23.0 },
                    { name = "James Van Brunt",    faction = "Horde",    zone = "Undercity",       subzone = "War Quarter",          x = 61.2, y = 29.9 },
                    { name = "Karn Stonehoof",     faction = "Horde",    zone = "Thunder Bluff",   subzone = "Lower Rise",           x = 39.4, y = 55.2 },
                },
            },
            {
                rank = "Expert", cap = 225, reqSkill = 125, reqLevel = 20, cost = "50s",
                note = "Trains 150-225.",
                trainers = {
                    { name = "Bengus Deepforge",   faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 52.4, y = 40.8 },
                    { name = "Saru Steelfury",     faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 81.8, y = 22.8 },
                },
            },
            {
                rank = "Artisan", cap = 300, reqSkill = 200, reqLevel = 35, cost = "5g",
                note = "Trains 225-300. Neutral trainer accessible to both factions.",
                trainers = {
                    { name = "Brikk Keencraft",    faction = "Neutral",  zone = "Stranglethorn Vale", subzone = "Booty Bay",         x = 29.0, y = 75.5, note = "Neutral - Both Factions" },
                },
            },
        },
        vendors = {
            { name = "Derotain Mudsipper", faction = "Neutral", zone = "Tanaris", subzone = "Gadgetzan", x = 51.4, y = 28.7, note = "Imperial Plate quests (Lv 50, Thorium Bars)" },
        },
    },

    ["Engineering"] = {
        stationTip = "Tip: Anvils, forges, and Engineering supply vendors (flux, wooden stocks, blasting supplies) can always be found right near town trainers. Ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice", cap = 75, reqSkill = 0, reqLevel = 5, cost = "10c",
                note = "Trains 1-75. Capital Journeyman/Expert trainers also teach Apprentice.",
                trainers = {
                    { name = "Sprite Jumpsprocket", faction = "Alliance", zone = "Stormwind City",  subzone = "Dwarven District",     x = 62.2, y = 32.2 },
                    { name = "Jemma Quikswitch",    faction = "Alliance", zone = "Ironforge",       subzone = "Tinker Town",          x = 68.8, y = 44.4 },
                    { name = "Bronk Guzzlegear",    faction = "Alliance", zone = "Dun Morogh",      subzone = "Steelgrill's Depot",   x = 50.2, y = 50.4 },
                    { name = "Jenna Lemkenilli",    faction = "Alliance", zone = "Darkshore",       subzone = "Auberdine",            x = 38.3, y = 41.1 },
                    { name = "Thund",               faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 75.8, y = 23.8 },
                    { name = "Graham Van Talen",    faction = "Horde",    zone = "Undercity",       subzone = "Rogues' Quarter",      x = 75.6, y = 73.6 },
                    { name = "Mukdrak",             faction = "Horde",    zone = "Durotar",         subzone = "Razor Hill",           x = 52.2, y = 40.8 },
                },
            },
            {
                rank = "Journeyman", cap = 150, reqSkill = 50, reqLevel = 10, cost = "5s",
                note = "Trains 75-150 (and Apprentice).",
                trainers = {
                    { name = "Lilliam Sparkspindle",faction = "Alliance", zone = "Stormwind City",  subzone = "Dwarven District",     x = 62.6, y = 31.8 },
                    { name = "Trixie Quikswitch",   faction = "Alliance", zone = "Ironforge",       subzone = "Tinker Town",          x = 68.2, y = 44.8 },
                    { name = "Finbus Geargrind",    faction = "Alliance", zone = "Duskwood",        subzone = "Darkshire",            x = 77.4, y = 48.6 },
                    { name = "Nogg",                faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 75.8, y = 25.2 },
                    { name = "Franklin Lloyd",      faction = "Horde",    zone = "Undercity",       subzone = "Rogues' Quarter",      x = 75.8, y = 74.6 },
                },
            },
            {
                rank = "Expert", cap = 225, reqSkill = 125, reqLevel = 20, cost = "50s",
                note = "Trains 150-225.",
                trainers = {
                    { name = "Springspindle Fizzlegear", faction = "Alliance", zone = "Ironforge",  subzone = "Tinker Town",          x = 68.4, y = 44.0 },
                    { name = "Roxxik",                   faction = "Horde",    zone = "Orgrimmar",  subzone = "Valley of Honor",      x = 76.0, y = 25.0 },
                },
            },
            {
                rank = "Artisan", cap = 300, reqSkill = 200, reqLevel = 35, cost = "5g",
                note = "Trains 225-300.",
                trainers = {
                    { name = "Buzzek Bracketswing", faction = "Neutral",  zone = "Tanaris",         subzone = "Gadgetzan",            x = 52.3, y = 27.7, note = "Neutral - Both Factions" },
                    { name = "Kaylaena",            faction = "Neutral",  zone = "Mount Hyjal",     subzone = "WoW Forever Trainer",  note = "WoW Forever Artisan Trainer" },
                },
            },
        },
        vendors = {
            { name = "Gearcutter Cogspinner", faction = "Alliance", zone = "Ironforge",    subzone = "Tinker Town",          x = 67.8, y = 42.8, note = "Schematic: Thorium Widget & Grenade" },
            { name = "Sovik",                 faction = "Horde",    zone = "Orgrimmar",    subzone = "Valley of Honor",      x = 75.6, y = 25.2, note = "Schematic: Thorium Widget & Grenade" },
            { name = "Xizzer Fizzbolt",       faction = "Neutral",  zone = "Winterspring", subzone = "Everlook",             x = 60.8, y = 38.6, note = "Schematic: Thorium Tube (BoP)" },
            { name = "Kor'gar",               faction = "Horde",    zone = "Riverglades",  subzone = "WoW Forever Vendor",   note = "Schematic: Thorium Tube (BoP)" },
        },
    },

    ["Alchemy"] = {
        stationTip = "Tip: Alchemy supply vendors (Empty, Leaded, and Crystal Vials) are always right next to town trainers. Ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice", cap = 75, reqSkill = 0, reqLevel = 5, cost = "10c",
                note = "Trains 1-75. Capital Journeyman/Expert trainers also teach Apprentice.",
                trainers = {
                    { name = "Tel'Athir",          faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 55.6, y = 85.4 },
                    { name = "Vosur Brakthel",     faction = "Alliance", zone = "Ironforge",       subzone = "Tinker Town",          x = 66.6, y = 55.2 },
                    { name = "Milla Fairancora",   faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 54.6, y = 22.0 },
                    { name = "Alchemist Mallory",  faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 39.8, y = 48.4 },
                    { name = "Cyndra Kindwhisper", faction = "Alliance", zone = "Teldrassil",      subzone = "Dolanaar",             x = 57.6, y = 60.7 },
                    { name = "Whuut",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 56.4, y = 34.0 },
                    { name = "Doctor Martin Felben",faction = "Horde",   zone = "Undercity",       subzone = "The Apothecarium",     x = 47.0, y = 73.2 },
                    { name = "Kray",               faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 47.6, y = 34.8 },
                    { name = "Miao'zan",           faction = "Horde",    zone = "Durotar",         subzone = "Sen'jin Village",      x = 55.5, y = 74.0 },
                    { name = "Carolai Anise",      faction = "Horde",    zone = "Tirisfal Glades", subzone = "Brill",                x = 59.5, y = 52.2 },
                },
            },
            {
                rank = "Journeyman", cap = 150, reqSkill = 50, reqLevel = 10, cost = "5s",
                note = "Trains 75-150 (and Apprentice).",
                trainers = {
                    { name = "Lilyssia Nightbreeze",faction = "Alliance", zone = "Stormwind City", subzone = "Mage Quarter",         x = 55.6, y = 85.8 },
                    { name = "Tally Berryfizz",    faction = "Alliance", zone = "Ironforge",       subzone = "Tinker Town",          x = 66.6, y = 55.2 },
                    { name = "Sylvanna Forestmoon",faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 55.6, y = 24.4 },
                    { name = "Yelmak",             faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 56.6, y = 33.2 },
                    { name = "Doctor Marsh",       faction = "Horde",    zone = "Undercity",       subzone = "The Apothecarium",     x = 51.8, y = 74.6 },
                    { name = "Bena Winterhoof",    faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 46.8, y = 33.6 },
                },
            },
            {
                rank = "Expert", cap = 225, reqSkill = 125, reqLevel = 20, cost = "50s",
                note = "Trains 150-225.",
                trainers = {
                    { name = "Ainethil",                  faction = "Alliance", zone = "Darnassus",  subzone = "Craftsmen's Terrace", x = 55.0, y = 23.8 },
                    { name = "Doctor Herbert Halsey",     faction = "Horde",    zone = "Undercity",  subzone = "The Apothecarium",    x = 47.6, y = 73.0 },
                    { name = "Master Mycologist Shurome", faction = "Neutral",  zone = "Felwood",    subzone = "WoW Forever Trainer", x = 51.0, y = 82.0, note = "Neutral - Also trains Artisan" },
                },
            },
            {
                rank = "Artisan", cap = 300, reqSkill = 200, reqLevel = 35, cost = "5g",
                note = "Trains 225-300.",
                trainers = {
                    { name = "Kylanna Windwhisper",       faction = "Alliance", zone = "Feralas",          subzone = "Feathermoon Stronghold", x = 32.6, y = 43.8 },
                    { name = "Rogvar",                    faction = "Horde",    zone = "Swamp of Sorrows", subzone = "Stonard",                x = 48.4, y = 55.8 },
                    { name = "Master Mycologist Shurome", faction = "Neutral",  zone = "Felwood",          subzone = "WoW Forever Trainer",    x = 51.0, y = 82.0, note = "Neutral - Both Factions" },
                },
            },
        },
        vendors = {
            { name = "Soolie Berryfizz", faction = "Alliance", zone = "Ironforge",   subzone = "Tinker Town",      x = 66.6, y = 55.2, note = "Alchemy supplies & recipes" },
            { name = "Kor'geld",         faction = "Horde",    zone = "Orgrimmar",   subzone = "The Drag",         x = 56.2, y = 34.4, note = "Alchemy supplies & recipes" },
            { name = "Ulthir",           faction = "Alliance", zone = "Darnassus",   subzone = "Craftsmen's Terrace", x = 55.6, y = 23.6, note = "Recipe: Superior Healing Potion" },
            { name = "Algernon",         faction = "Horde",    zone = "Undercity",   subzone = "The Apothecarium", x = 51.8, y = 74.6, note = "Recipe: Superior Healing Potion" },
        },
    },

    ["Tailoring"] = {
        stationTip = "Tip: Tailoring supply vendors (Thread, Dyes, and Bleach) are always right beside town trainers. Ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice", cap = 75, reqSkill = 0, reqLevel = 5, cost = "10c",
                note = "Trains 1-75. Capital Journeyman/Expert trainers also teach Apprentice.",
                trainers = {
                    { name = "Lawrence Schneider", faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 53.0, y = 81.4 },
                    { name = "Uthrar Threx",       faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 43.6, y = 28.8 },
                    { name = "Trianna",            faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 63.2, y = 21.8 },
                    { name = "Eldrin",             faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 79.3, y = 69.0 },
                    { name = "Snang",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 62.8, y = 50.0 },
                    { name = "Victor Ward",        faction = "Horde",    zone = "Undercity",       subzone = "Magic Quarter",        x = 70.6, y = 30.2 },
                    { name = "Vhan",               faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 44.0, y = 44.6 },
                    { name = "Bowen Brisboise",    faction = "Horde",    zone = "Tirisfal Glades", subzone = "Balnir Farmstead",     x = 52.6, y = 55.6 },
                },
            },
            {
                rank = "Journeyman", cap = 150, reqSkill = 50, reqLevel = 10, cost = "5s",
                note = "Trains 75-150 (and Apprentice).",
                trainers = {
                    { name = "Sellandus",          faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 52.2, y = 81.6 },
                    { name = "Jormund Stonebrow",  faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 43.2, y = 29.0 },
                    { name = "Me'lynn",            faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 61.4, y = 22.8 },
                    { name = "Magar",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 63.6, y = 50.0 },
                    { name = "Rhiannon Davis",     faction = "Horde",    zone = "Undercity",       subzone = "Magic Quarter",        x = 71.2, y = 29.8 },
                    { name = "Tepa",               faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 44.4, y = 45.2 },
                },
            },
            {
                rank = "Expert", cap = 225, reqSkill = 125, reqLevel = 20, cost = "50s",
                note = "Trains 150-225.",
                trainers = {
                    { name = "Georgio Bolero",     faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 53.2, y = 81.4 },
                    { name = "Josef Gregorian",    faction = "Horde",    zone = "Undercity",       subzone = "Magic Quarter",        x = 70.6, y = 30.6 },
                },
            },
            {
                rank = "Artisan", cap = 300, reqSkill = 200, reqLevel = 35, cost = "5g",
                note = "Trains 225-300.",
                trainers = {
                    { name = "Timothy Worthington",faction = "Alliance", zone = "Dustwallow Marsh",    subzone = "Theramore Isle",   x = 66.2, y = 51.6 },
                    { name = "Daryl Stack",        faction = "Horde",    zone = "Hillsbrad Foothills", subzone = "Tarren Mill",      x = 63.7, y = 20.8 },
                },
            },
        },
        vendors = {
            { name = "Pexmit",      faction = "Neutral", zone = "Mount Hyjal", subzone = "WoW Forever Vendor", note = "Runecloth Cuffs pattern (10g BoP)" },
            { name = "Kal'tinzan",  faction = "Horde",   zone = "Mount Hyjal", subzone = "Elderwild",          note = "Horde Runecloth Cuffs quest (Lv 54)" },
        },
    },

    ["Leatherworking"] = {
        stationTip = "Tip: Leatherworking supply vendors (Salt, Thread, and Dyes) are always right next to town trainers. Ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice", cap = 75, reqSkill = 0, reqLevel = 5, cost = "10c",
                note = "Trains 1-75. Capital Journeyman/Expert trainers also teach Apprentice.",
                trainers = {
                    { name = "Randal Worth",       faction = "Alliance", zone = "Stormwind City",  subzone = "Old Town",             x = 71.8, y = 62.6 },
                    { name = "Gretta Ganter",      faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 40.2, y = 33.4 },
                    { name = "Darianna",           faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 64.8, y = 21.6 },
                    { name = "Adele Fielder",      faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 46.4, y = 62.1 },
                    { name = "Kamari",             faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 63.2, y = 44.6 },
                    { name = "Dan Golthas",        faction = "Horde",    zone = "Undercity",       subzone = "Rogues' Quarter",      x = 70.8, y = 58.6 },
                    { name = "Mak",                faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 42.4, y = 43.2 },
                    { name = "Shelene Rhobart",    faction = "Horde",    zone = "Tirisfal Glades", subzone = "Brill",                x = 65.5, y = 61.0 },
                },
            },
            {
                rank = "Journeyman", cap = 150, reqSkill = 50, reqLevel = 10, cost = "5s",
                note = "Trains 75-150 (and Apprentice).",
                trainers = {
                    { name = "Simon Tanner",       faction = "Alliance", zone = "Stormwind City",  subzone = "Old Town",             x = 71.8, y = 62.8 },
                    { name = "Fimble Finespindle", faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 39.8, y = 33.4 },
                    { name = "Faldron",            faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 64.4, y = 21.4 },
                    { name = "Karolek",            faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 62.8, y = 44.6 },
                    { name = "Arthur Moore",       faction = "Horde",    zone = "Undercity",       subzone = "Rogues' Quarter",      x = 70.4, y = 58.6 },
                    { name = "Tarn",               faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 43.0, y = 43.4 },
                },
            },
            {
                rank = "Expert", cap = 225, reqSkill = 125, reqLevel = 20, cost = "50s",
                note = "Trains 150-225.",
                trainers = {
                    { name = "Telonis",            faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 64.5, y = 21.5 },
                    { name = "Una",                faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 41.8, y = 42.6 },
                },
            },
            {
                rank = "Artisan", cap = 300, reqSkill = 200, reqLevel = 35, cost = "5g",
                note = "Trains 225-300.",
                trainers = {
                    { name = "Drakk Stonehand",    faction = "Alliance", zone = "The Hinterlands", subzone = "Aerie Peak",           x = 13.4, y = 43.4 },
                    { name = "Hahrana Ironhide",   faction = "Horde",    zone = "Feralas",         subzone = "Camp Mojache",         x = 74.4, y = 43.0 },
                },
            },
        },
        vendors = {
            { name = "Saenorion", faction = "Alliance", zone = "Darnassus",     subzone = "Craftsmen's Terrace", x = 63.8, y = 22.0, note = "Leatherworking supplies & patterns" },
            { name = "Mahu",      faction = "Horde",    zone = "Thunder Bluff", subzone = "Middle Rise",         x = 43.8, y = 44.8, note = "Leatherworking supplies & patterns" },
        },
    },

    ["Enchanting"] = {
        stationTip = "Tip: Enchanting supply vendors (Copper Rods, Simple/Star Wood, Vials, and basic Formulas) are always right next to town trainers. Ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice", cap = 75, reqSkill = 0, reqLevel = 5, cost = "10c",
                note = "Trains 1-75. Capital Journeyman trainers also teach Apprentice.",
                trainers = {
                    { name = "Betty Quin",         faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 52.8, y = 74.6 },
                    { name = "Thonys Pillarstone", faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 60.6, y = 44.6 },
                    { name = "Lalina Summermoon",  faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 59.4, y = 14.2 },
                    { name = "Alanna Raveneye",    faction = "Alliance", zone = "Teldrassil",      subzone = "Near Darnassus Gate",  x = 36.8, y = 34.2 },
                    { name = "Jhag",               faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 53.8, y = 38.6 },
                    { name = "Malcomb Wynn",       faction = "Horde",    zone = "Undercity",       subzone = "Magic Quarter",        x = 61.8, y = 61.0 },
                    { name = "Mot Dawnstrider",    faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 45.4, y = 38.4 },
                    { name = "Pa'zula",            faction = "Horde",    zone = "Durotar",         subzone = "Sen'jin Village",      x = 55.8, y = 74.2 },
                    { name = "Vance Undergloom",   faction = "Horde",    zone = "Tirisfal Glades", subzone = "Brill",                x = 61.7, y = 51.6 },
                },
            },
            {
                rank = "Journeyman", cap = 150, reqSkill = 50, reqLevel = 10, cost = "5s",
                note = "Trains 75-150 (and Apprentice).",
                trainers = {
                    { name = "Lucan Cordell",      faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 53.0, y = 74.2 },
                    { name = "Gimble Thistlefuzz", faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 60.0, y = 45.2 },
                    { name = "Taladan",            faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 58.6, y = 13.6 },
                    { name = "Godan",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 53.8, y = 38.2 },
                    { name = "Lavinia Crowe",      faction = "Horde",    zone = "Undercity",       subzone = "Magic Quarter",        x = 62.2, y = 60.8 },
                    { name = "Teg Dawnstrider",    faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 45.2, y = 38.0 },
                },
            },
            {
                rank = "Expert", cap = 225, reqSkill = 125, reqLevel = 20, cost = "50s",
                note = "Trains 150-225.",
                trainers = {
                    { name = "Kitta Firewind",     faction = "Alliance", zone = "Elwynn Forest",        subzone = "Tower of Azora",      x = 64.9, y = 70.6 },
                    { name = "Hgarth",             faction = "Horde",    zone = "Stonetalon Mountains", subzone = "Sun Rock Retreat",    x = 49.2, y = 57.2 },
                    { name = "Vanessa",            faction = "Neutral",  zone = "Dalaran",              subzone = "WoW Forever Trainer", note = "WoW Forever Expert Trainer" },
                    { name = "Melanie",            faction = "Alliance", zone = "Riverglades",          subzone = "WoW Forever Trainer", note = "WoW Forever Expert Trainer" },
                },
            },
            {
                rank = "Artisan", cap = 300, reqSkill = 200, reqLevel = 35, cost = "5g",
                note = "Trains 225-300. Inside Uldaman dungeon (clear the scorpids in her alcove first).",
                trainers = {
                    { name = "Annora",             faction = "Neutral",  zone = "Badlands",             subzone = "Inside Uldaman",      x = 42.8, y = 13.4, note = "Neutral - Inside Uldaman dungeon" },
                },
            },
        },
        vendors = {
            { name = "Tilli Thistlefuzz", faction = "Alliance", zone = "Ironforge",     subzone = "The Great Forge", x = 60.4, y = 44.6, note = "Enchanting supplies & 2H Lesser Int formula" },
            { name = "Kithas",            faction = "Horde",    zone = "Orgrimmar",     subzone = "The Drag",        x = 53.6, y = 38.6, note = "Enchanting supplies & formulas" },
            { name = "Qia",               faction = "Neutral",  zone = "Winterspring",  subzone = "Everlook",        x = 61.2, y = 37.2, note = "Formula: Runed Arcanite Rod" },
        },
    },

    ["Cooking"] = {
        stationTip = "Tip: Cooking fires and spice/ingredient vendors can always be found near town inns and trainers — or place your own Basic Campfire anywhere in the world!",
        tiers = {
            {
                rank = "Apprentice & Journeyman", cap = 150, reqSkill = 0, reqLevel = 1, cost = "1s / 5s",
                note = "All capital & starter town Cooking trainers teach both Apprentice (1-75) and Journeyman (75-150).",
                trainers = {
                    { name = "Stephen Ryback",     faction = "Alliance", zone = "Stormwind City",  subzone = "Old Town (Pig & Whistle)", x = 77.6, y = 53.2 },
                    { name = "Daryl Riknussun",    faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",          x = 60.2, y = 36.8 },
                    { name = "Alegorn",            faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",      x = 49.2, y = 21.2 },
                    { name = "Tomas",              faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire Inn",            x = 44.3, y = 66.0 },
                    { name = "Zamja",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",                 x = 57.6, y = 53.6 },
                    { name = "Eunice Burch",       faction = "Horde",    zone = "Undercity",       subzone = "Trade Quarter",            x = 62.2, y = 44.6 },
                    { name = "Aska Mistrunner",    faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",              x = 51.2, y = 52.8 },
                    { name = "Cook Torka",         faction = "Horde",    zone = "Durotar",         subzone = "Razor Hill",               x = 51.1, y = 42.4 },
                },
            },
            {
                rank = "Expert (Book)", cap = 225, reqSkill = 125, reqLevel = 20, cost = "1g Book",
                note = "Buy and read 'Expert Cookbook' (no trainer required).",
                trainers = {
                    { name = "Shandrina",          faction = "Alliance", zone = "Ashenvale",       subzone = "Silverwind / Astranaar",   x = 49.6, y = 67.2, note = "Sells Expert Cookbook (1g)" },
                    { name = "Wulan",              faction = "Horde",    zone = "Desolace",        subzone = "Shadowprey Village",       x = 26.2, y = 69.7, note = "Sells Expert Cookbook (1g)" },
                },
            },
            {
                rank = "Artisan (Quest)", cap = 300, reqSkill = 225, reqLevel = 35, cost = "Quest",
                note = "Complete 'Clamlette Surprise' (needs 12 Giant Eggs, 10 Zesty Clam Meat, 20 Alterac Swiss).",
                trainers = {
                    { name = "Dirge Quikcleave",   faction = "Neutral",  zone = "Tanaris",         subzone = "Gadgetzan Inn",            x = 52.6, y = 28.0, note = "Neutral - Quest: Clamlette Surprise" },
                },
            },
        },
        vendors = {
            { name = "Ben Trias",          faction = "Alliance", zone = "Stormwind City",   subzone = "Trade District", x = 61.6, y = 76.2, note = "Sells Alterac Swiss" },
            { name = "Innkeeper Abeqwa",   faction = "Horde",    zone = "Thousand Needles", subzone = "Freewind Post",  x = 46.1, y = 51.5, note = "Sells Alterac Swiss" },
        },
    },

    ["First Aid"] = {
        stationTip = "Tip: First Aid trainers are located in every major city (usually near inns or infirmaries) — ask any city guard for directions.",
        tiers = {
            {
                rank = "Apprentice & Journeyman", cap = 150, reqSkill = 0, reqLevel = 1, cost = "1s / 5s",
                note = "Capital & town First Aid trainers teach both Apprentice (1-75) and Journeyman (75-150).",
                trainers = {
                    { name = "Shaina Fuller",      faction = "Alliance", zone = "Stormwind City",  subzone = "Cathedral Square",     x = 52.8, y = 45.6 },
                    { name = "Nissa Firestone",    faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 54.8, y = 58.6 },
                    { name = "Dannelor",           faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 51.8, y = 12.6 },
                    { name = "Michelle Belle",     faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 43.4, y = 65.6 },
                    { name = "Arnok",              faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Spirits",    x = 34.2, y = 84.4 },
                    { name = "Mary Edras",         faction = "Horde",    zone = "Undercity",       subzone = "Rogues' Quarter",      x = 73.6, y = 55.4 },
                    { name = "Pand Stonebinder",   faction = "Horde",    zone = "Thunder Bluff",   subzone = "Spirit Rise",          x = 29.6, y = 21.4 },
                    { name = "Rawrk",              faction = "Horde",    zone = "Durotar",         subzone = "Razor Hill",           x = 54.1, y = 42.0 },
                },
            },
            {
                rank = "Expert (Book)", cap = 225, reqSkill = 125, reqLevel = 20, cost = "1g Book",
                note = "Buy 'Expert First Aid - Under Wraps' plus Heavy Silk & Mageweave Bandage manuals at the same vendor.",
                trainers = {
                    { name = "Deneb Walker",       faction = "Alliance", zone = "Arathi Highlands", subzone = "Stromgarde Keep",     x = 27.0, y = 58.8, note = "Sells Expert Book + Silk/Mageweave manuals" },
                    { name = "Balai Lok'Wein",     faction = "Horde",    zone = "Dustwallow Marsh", subzone = "Brackenwall Village", x = 36.5, y = 30.4, note = "Sells Expert Book + Silk/Mageweave manuals" },
                },
            },
            {
                rank = "Artisan (Quest)", cap = 300, reqSkill = 225, reqLevel = 35, cost = "Quest",
                note = "Complete the 'Triage' quest (heal critically injured soldiers first!). Same doctor teaches Runecloth bandages.",
                trainers = {
                    { name = "Doctor Gustaf VanHowzen", faction = "Alliance", zone = "Dustwallow Marsh", subzone = "Theramore Isle", x = 67.8, y = 49.0, note = "Quest: Triage + Runecloth Bandages" },
                    { name = "Doctor Gregory Victor",   faction = "Horde",    zone = "Arathi Highlands", subzone = "Hammerfall",     x = 73.4, y = 36.8, note = "Quest: Triage + Runecloth Bandages" },
                },
            },
        },
        vendors = {
            { name = "Pexmit",       faction = "Neutral", zone = "Mount Hyjal", subzone = "WoW Forever Vendor", note = "Manual: Major Healing / Forever recipes (8g)" },
            { name = "Ortak Lomgok", faction = "Horde",   zone = "Mount Hyjal", subzone = "Elderwild",          note = "Horde Major Healing Manual quest" },
        },
    },

    ["Mining"] = {
        stationTip = "Tip: Forges for smelting ore into bars and Mining Pick vendors are ALWAYS right beside Mining trainers in every major town. Ask any city guard for directions.",
        tiers = {
            {
                rank = "All Ranks (1-300)", cap = 300, reqSkill = 0, reqLevel = 1, cost = "10c -> 5g",
                note = "Any capital Mining trainer teaches Apprentice (75), Journeyman (150), Expert (225), Artisan (300), and all Smelting recipes!",
                trainers = {
                    { name = "Gelman Stonehand",   faction = "Alliance", zone = "Stormwind City",  subzone = "Dwarven District",     x = 59.2, y = 37.8 },
                    { name = "Geofram Bouldertoe", faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 50.4, y = 26.0 },
                    { name = "Yarr Hammerstone",   faction = "Alliance", zone = "Dun Morogh",      subzone = "Steelgrill's Depot",   x = 50.0, y = 50.3, note = "Starter / Journeyman" },
                    { name = "Makaru",             faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 73.0, y = 27.0 },
                    { name = "Brom Killian",       faction = "Horde",    zone = "Undercity",       subzone = "War Quarter",          x = 56.0, y = 37.2 },
                    { name = "Brek Stonehoof",     faction = "Horde",    zone = "Thunder Bluff",   subzone = "Lower Rise",           x = 34.4, y = 57.6 },
                    { name = "Krunn",              faction = "Horde",    zone = "Durotar",         subzone = "Razor Hill",           x = 51.9, y = 40.9, note = "Starter / Journeyman" },
                    { name = "Pikkle",             faction = "Neutral",  zone = "Tanaris",         subzone = "Gadgetzan",            x = 51.0, y = 28.0, note = "Neutral - Both Factions" },
                },
            },
        },
        vendors = {
            { name = "Gloom'rel (Smelt Dark Iron)", faction = "Neutral", zone = "Searing Gorge", subzone = "Inside Blackrock Depths", x = 35.0, y = 85.0, note = "Quest in BRD (20 Gold, 2 Star Ruby, 10 Truesilver)" },
        },
    },

    ["Herbalism"] = {
        stationTip = "Tip: Herbalism trainers are usually right next to Alchemy trainers and herb/vial vendors in major cities — ask any city guard for directions.",
        tiers = {
            {
                rank = "All Ranks (1-300)", cap = 300, reqSkill = 0, reqLevel = 1, cost = "10c -> 5g",
                note = "Capital Herbalism trainers teach Apprentice (75), Journeyman (150), Expert (225), and Artisan (300) — no special trip needed!",
                trainers = {
                    { name = "Tannysa",            faction = "Alliance", zone = "Stormwind City",  subzone = "Mage Quarter",         x = 54.4, y = 84.0 },
                    { name = "Reyna Stonebranch",  faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 55.6, y = 59.0 },
                    { name = "Firodren Mooncaller",faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 48.2, y = 68.4 },
                    { name = "Herbalist Pomeroy",  faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 39.8, y = 48.4, note = "Starter / Journeyman" },
                    { name = "Jandi",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 55.4, y = 39.6 },
                    { name = "Martha Alliestar",   faction = "Horde",    zone = "Undercity",       subzone = "The Apothecarium",     x = 54.2, y = 49.8 },
                    { name = "Komin Winterhoof",   faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 49.8, y = 39.8 },
                    { name = "Faruza",             faction = "Horde",    zone = "Tirisfal Glades", subzone = "Brill",                x = 59.9, y = 52.2, note = "Starter / Journeyman" },
                    { name = "Flora Silverwind",   faction = "Neutral",  zone = "Stranglethorn Vale", subzone = "Booty Bay",         x = 27.6, y = 77.6, note = "Neutral - Both Factions" },
                },
            },
        },
    },

    ["Skinning"] = {
        stationTip = "Tip: Skinning Knives are always sold by Trade Goods or Leatherworking supply vendors right next to your Skinning trainer in town.",
        tiers = {
            {
                rank = "All Ranks (1-300)", cap = 300, reqSkill = 0, reqLevel = 1, cost = "10c -> 5g",
                note = "Capital Skinning trainers teach Apprentice (75), Journeyman (150), Expert (225), and Artisan (300)!",
                trainers = {
                    { name = "Maris Granger",      faction = "Alliance", zone = "Stormwind City",  subzone = "Old Town",             x = 72.2, y = 62.0 },
                    { name = "Balthus Stoneflayer",faction = "Alliance", zone = "Ironforge",       subzone = "The Great Forge",      x = 40.0, y = 32.6 },
                    { name = "Eladriel",           faction = "Alliance", zone = "Darnassus",       subzone = "Craftsmen's Terrace",  x = 64.4, y = 21.0 },
                    { name = "Helene Peltskinner", faction = "Alliance", zone = "Elwynn Forest",   subzone = "Goldshire",            x = 46.2, y = 62.2, note = "Starter / Journeyman" },
                    { name = "Thuwd",              faction = "Horde",    zone = "Orgrimmar",       subzone = "The Drag",             x = 63.2, y = 45.2 },
                    { name = "Killian Hagey",      faction = "Horde",    zone = "Undercity",       subzone = "Rogues' Quarter",      x = 70.6, y = 58.6 },
                    { name = "Mooranta",           faction = "Horde",    zone = "Thunder Bluff",   subzone = "Middle Rise",          x = 44.4, y = 43.2 },
                    { name = "Yonn Deepcut",       faction = "Horde",    zone = "Mulgore",         subzone = "Bloodhoof Village",    x = 45.5, y = 57.9, note = "Starter / Journeyman" },
                },
            },
        },
    },

    ["Fishing"] = {
        stationTip = "Tip: Fishing Poles and Lures (Shiny Baubles, Nightcrawlers, Bright Baubles) are always sold right next to town Fishing trainers by the water.",
        tiers = {
            {
                rank = "Apprentice & Journeyman", cap = 150, reqSkill = 0, reqLevel = 1, cost = "1s / 5s",
                note = "Capital & starter town Fishing trainers teach both Apprentice (1-75) and Journeyman (75-150).",
                trainers = {
                    { name = "Arnold Leland",      faction = "Alliance", zone = "Stormwind City",  subzone = "Canals (near Trade)",  x = 55.2, y = 69.8 },
                    { name = "Grimnur Stonebrand", faction = "Alliance", zone = "Ironforge",       subzone = "The Forlorn Cavern",   x = 48.2, y = 6.6 },
                    { name = "Astaia",             faction = "Alliance", zone = "Darnassus",       subzone = "Temple Gardens",       x = 47.4, y = 56.6 },
                    { name = "Lee Brown",          faction = "Alliance", zone = "Elwynn Forest",   subzone = "Crystal Lake",         x = 47.6, y = 62.0 },
                    { name = "Lumak",              faction = "Horde",    zone = "Orgrimmar",       subzone = "Valley of Honor",      x = 69.8, y = 29.6 },
                    { name = "Armand Cromwell",    faction = "Horde",    zone = "Undercity",       subzone = "Magic Quarter",        x = 80.8, y = 31.2 },
                    { name = "Kah Mistrunner",     faction = "Horde",    zone = "Thunder Bluff",   subzone = "Lower Rise",           x = 56.0, y = 46.8 },
                    { name = "Lau'Tiki",           faction = "Horde",    zone = "Durotar",         subzone = "Sen'jin Village",      x = 53.2, y = 81.5 },
                },
            },
            {
                rank = "Expert (Book)", cap = 225, reqSkill = 125, reqLevel = 20, cost = "1g Book",
                note = "Buy and read 'Expert Fishing - The Bass and You' (no trainer required).",
                trainers = {
                    { name = "Old Man Heming",     faction = "Neutral",  zone = "Stranglethorn Vale", subzone = "Booty Bay Docks",   x = 27.4, y = 77.0, note = "Neutral - Sells Expert Fishing Book (1g)" },
                },
            },
            {
                rank = "Artisan (Quest)", cap = 300, reqSkill = 225, reqLevel = 35, cost = "Quest",
                note = "Complete 'Nat Pagle, Angler Extreme' (catch 4 quest fish in STV, Desolace, Swamp of Sorrows & Feralas).",
                trainers = {
                    { name = "Nat Pagle",          faction = "Neutral",  zone = "Dustwallow Marsh",   subzone = "Nat's Landing Island", x = 58.6, y = 60.1, note = "Neutral - Quest: Nat Pagle, Angler Extreme" },
                },
            },
        },
    },
}

Trainers.DATA = PROF_TRAINERS

function Trainers:GetNextRankAlert(profName, skill, maxSkill, knows)
    local data = PROF_TRAINERS[profName]
    if not data then return nil end
    skill = skill or 0
    maxSkill = maxSkill or 0
    if not knows or maxSkill == 0 then
        return "Learn Apprentice (75)"
    end
    if maxSkill >= 300 then return nil end
    for _, tier in ipairs(data.tiers) do
        if tier.cap > maxSkill and skill >= tier.reqSkill then
            return string.format("Ready for %s (%d)!", tier.rank, tier.cap)
        end
    end
    -- Also catch professions using a single "All Ranks (1-300)" block (Mining/Herb/Skinning)
    if maxSkill == 75 and skill >= 50 then return "Ready for Journeyman (150)!" end
    if maxSkill == 150 and skill >= 125 then return "Ready for Expert (225)!" end
    if maxSkill == 225 and skill >= 200 then return "Ready for Artisan (300)!" end
    return nil
end

local function IsTrainerForPlayerFaction(trainer)
    if not trainer or not trainer.faction or trainer.faction == "Neutral" then return true end
    local fac = UnitFactionGroup and UnitFactionGroup("player")
    if not fac or fac == "Neutral" then return true end
    return trainer.faction == fac
end

local function GetTrainerProximity(trainer, curZone, curCont)
    local tz = trainer.zone or ""
    if curZone ~= "" and string.lower(tz) == string.lower(curZone) then
        return 2, "|cff44dd66[Here in this city]|r"
    end
    local tCont = trainer.continent or ZONE_CONTINENTS[tz]
    if curCont and tCont then
        if tCont == curCont then
            return 1, "|cff66ccff[In another nearby city]|r"
        else
            return 0, "|cff999999[On another continent]|r"
        end
    end
    return 0, nil
end

-- =========================
-- REUSABLE TRAINERS PANEL BUILDER
-- =========================
function Trainers:CreatePanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    panel:Hide()

    local nearbyOnly = false
    local rowPool = {}
    local hdrPool = {}

    -- Top info + Nearby Only toggle strip
    local topBar = CreateFrame("Frame", nil, panel, BackdropTemplateMixin and "BackdropTemplate")
    topBar:SetPoint("TOPLEFT", 0, 0)
    topBar:SetPoint("TOPRIGHT", 0, 0)
    topBar:SetHeight(42)
    ns.UI:ApplyBackdrop(topBar, { 0.08, 0.075, 0.06, 0.96 }, ns.UI.COLORS.borderSoft, 8)

    panel.tipText = topBar:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    panel.tipText:SetPoint("TOPLEFT", 10, -7)
    panel.tipText:SetPoint("RIGHT", -124, 0)
    panel.tipText:SetJustifyH("LEFT")
    panel.tipText:SetTextColor(0.86, 0.80, 0.65)

    local nearbyBtn = CreateFrame("Button", nil, topBar, BackdropTemplateMixin and "BackdropTemplate")
    nearbyBtn:SetSize(108, 24)
    nearbyBtn:SetPoint("RIGHT", -10, 0)
    ns.UI:ApplyBackdrop(nearbyBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)
    nearbyBtn.txt = nearbyBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nearbyBtn.txt:SetPoint("CENTER")
    nearbyBtn.txt:SetText("Nearby Only")
    nearbyBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Filter Nearby Trainers", 1, 0.85, 0.35)
        GameTooltip:AddLine("Show only trainers in your current zone or on your current continent.", 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    nearbyBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, -48)
    scroll:SetPoint("BOTTOMRIGHT", -18, 0)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(830, 1)
    scroll:SetScrollChild(child)

    local emptyLbl = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    emptyLbl:SetPoint("CENTER", scroll, "CENTER", 0, 10)
    emptyLbl:SetTextColor(0.75, 0.72, 0.65)
    emptyLbl:Hide()

    local function UpdateNearbyBtn()
        if nearbyOnly then
            ns.UI:SetBackdropColors(nearbyBtn, { 0.14, 0.25, 0.36, 0.95 }, { 0.38, 0.72, 0.98, 0.95 })
            nearbyBtn.txt:SetText("|cff88ddffNearby: ON|r")
        else
            ns.UI:SetBackdropColors(nearbyBtn, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
            nearbyBtn.txt:SetText("Nearby Only")
        end
    end
    UpdateNearbyBtn()

    local function GetHeader(idx)
        local h = hdrPool[idx]
        if not h then
            h = CreateFrame("Frame", nil, child, BackdropTemplateMixin and "BackdropTemplate")
            h:SetHeight(34)
            h:SetPoint("LEFT", 0, 0)
            h:SetPoint("RIGHT", 0, 0)
            h.title = h:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            h.title:SetPoint("TOPLEFT", 10, -5)
            h.badge = h:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            h.badge:SetPoint("TOPRIGHT", -10, -6)
            h.sub = h:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            h.sub:SetPoint("BOTTOMLEFT", 10, 4)
            h.sub:SetPoint("RIGHT", -10, 0)
            h.sub:SetJustifyH("LEFT")
            h.sub:SetWordWrap(false)
            hdrPool[idx] = h
        end
        return h
    end

    local function GetRow(idx)
        local r = rowPool[idx]
        if not r then
            r = CreateFrame("Frame", nil, child, BackdropTemplateMixin and "BackdropTemplate")
            r:SetHeight(42)
            r:SetPoint("LEFT", 0, 0)
            r:SetPoint("RIGHT", 0, 0)
            ns.UI:ApplyBackdrop(r, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 6)

            r.nameTxt = r:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
            r.nameTxt:SetPoint("TOPLEFT", 10, -6)
            r.nameTxt:SetPoint("RIGHT", -112, 0)
            r.nameTxt:SetJustifyH("LEFT")
            r.nameTxt:SetWordWrap(false)

            r.locTxt = r:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            r.locTxt:SetPoint("BOTTOMLEFT", 10, 6)
            r.locTxt:SetPoint("RIGHT", -112, 0)
            r.locTxt:SetJustifyH("LEFT")
            r.locTxt:SetWordWrap(false)

            r.mapBtn = CreateFrame("Button", nil, r, BackdropTemplateMixin and "BackdropTemplate")
            r.mapBtn:SetSize(94, 24)
            r.mapBtn:SetPoint("RIGHT", -8, 0)
            ns.UI:ApplyBackdrop(r.mapBtn, { 0.14, 0.22, 0.32, 0.95 }, { 0.35, 0.60, 0.92, 0.95 }, 6)
            r.mapBtn.txt = r.mapBtn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            r.mapBtn.txt:SetPoint("CENTER")
            r.mapBtn.txt:SetText("Show on Map")
            r.mapBtn:SetScript("OnClick", function(self)
                if self._entry then Trainers:ShowOnMap(self._entry) end
            end)
            r.mapBtn:SetScript("OnEnter", function(self)
                if not self._entry then return end
                local e = self._entry
                GameTooltip:SetOwner(self, "ANCHOR_LEFT")
                GameTooltip:SetText(e.name, 1, 0.85, 0.35)
                local coords = (e.x and e.y) and string.format(" (%.1f, %.1f)", e.x, e.y) or ""
                GameTooltip:AddLine(e.zone .. (e.subzone and (" - " .. e.subzone) or "") .. coords, 0.9, 0.9, 0.9, true)
                if e.note then GameTooltip:AddLine(e.note, 0.65, 0.85, 1.0, true) end
                GameTooltip:AddLine("Click to open World Map & drop a pin (TomTom optional).", 0.6, 0.6, 0.6, true)
                GameTooltip:Show()
            end)
            r.mapBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

            rowPool[idx] = r
        end
        return r
    end

    function panel:Render(profName, skill, maxSkill, knows)
        self._lastProf = profName
        self._lastSkill = skill or 0
        self._lastMax = maxSkill or 0
        self._lastKnows = knows == true

        for _, h in ipairs(hdrPool) do h:Hide() end
        for _, r in ipairs(rowPool) do r:Hide() end
        emptyLbl:Hide()

        local data = PROF_TRAINERS[profName]
        if not data then
            panel.tipText:SetText(STANDARD_STATION_TIP)
            emptyLbl:SetText("No trainer data available for " .. tostring(profName) .. ".")
            emptyLbl:Show()
            child:SetHeight(1)
            return
        end

        panel.tipText:SetText(data.stationTip or STANDARD_STATION_TIP)
        local curZone, curCont = GetPlayerLocationInfo()
        local y = 0
        local hdrIdx, rowIdx = 0, 0
        local totalShownRows = 0

        local function AddTrainerBlock(titleText, subText, badgeText, isHighlighted, isLearned, entries, rankLabel)
            local filtered = {}
            for _, t in ipairs(entries or {}) do
                if IsTrainerForPlayerFaction(t) then
                    local prox, proxTag = GetTrainerProximity(t, curZone, curCont)
                    if (not nearbyOnly) or prox > 0 then
                        table.insert(filtered, { entry = t, prox = prox, proxTag = proxTag })
                    end
                end
            end
            if #filtered == 0 then return end

            table.sort(filtered, function(a, b)
                if a.prox ~= b.prox then return a.prox > b.prox end
                return (a.entry.zone or "") < (b.entry.zone or "")
            end)

            hdrIdx = hdrIdx + 1
            local h = GetHeader(hdrIdx)
            h:ClearAllPoints()
            h:SetPoint("TOPLEFT", 0, -y)
            h:SetPoint("RIGHT", 0, 0)
            if isHighlighted then
                ns.UI:ApplyBackdrop(h, { 0.24, 0.18, 0.08, 0.96 }, ns.UI.COLORS.gold, 6)
            elseif isLearned then
                ns.UI:ApplyBackdrop(h, { 0.10, 0.16, 0.11, 0.95 }, { 0.28, 0.55, 0.32, 0.9 }, 6)
            else
                ns.UI:ApplyBackdrop(h, { 0.10, 0.09, 0.08, 0.95 }, ns.UI.COLORS.borderSoft, 6)
            end
            h.title:SetText(titleText)
            h.badge:SetText(badgeText or "")
            h.sub:SetText(subText or "")
            h:Show()
            y = y + 38

            for _, item in ipairs(filtered) do
                local t = item.entry
                rowIdx = rowIdx + 1
                totalShownRows = totalShownRows + 1
                local r = GetRow(rowIdx)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 0, -y)
                r:SetPoint("RIGHT", 0, 0)

                local facTag = ""
                if t.faction == "Neutral" then
                    facTag = "  |cffe6c052[Neutral]|r"
                end
                local proxStr = item.proxTag and ("  " .. item.proxTag) or ""
                r.nameTxt:SetText(t.name .. facTag .. proxStr)

                local coordStr = (t.x and t.y) and string.format(" (%.1f, %.1f)", t.x, t.y) or ""
                local subStr = (t.subzone and t.subzone ~= "") and (" - " .. t.subzone) or ""
                local noteStr = (t.note and t.note ~= "") and ("  |cff88bbff• " .. t.note .. "|r") or ""
                r.locTxt:SetText("|cffdddddd" .. (t.zone or "") .. "|r" .. subStr .. coordStr .. noteStr)

                r.mapBtn._entry = {
                    name = t.name, zone = t.zone, subzone = t.subzone,
                    mapID = t.mapID, x = t.x, y = t.y, note = t.note, rank = rankLabel,
                }
                r:Show()
                y = y + 46
            end
            y = y + 8
        end

        -- Find which tier is the player's NEXT needed tier
        local nextTierIdx = nil
        if not self._lastKnows or self._lastMax == 0 then
            nextTierIdx = 1
        elseif self._lastMax < 300 then
            for i, tier in ipairs(data.tiers) do
                if tier.cap > self._lastMax then
                    nextTierIdx = i
                    break
                end
            end
        end

        for i, tier in ipairs(data.tiers) do
            local isLearned = self._lastKnows and self._lastMax >= tier.cap
            local isNext = (i == nextTierIdx)
            local canLearnNow = isNext and (self._lastSkill >= tier.reqSkill)

            local badge
            if isLearned then
                badge = "|cff44dd66[LEARNED]|r"
            elseif canLearnNow then
                badge = "|cffe6c052[READY TO LEARN]|r"
            elseif isNext then
                badge = string.format("|cff66ccff[NEXT AT %d]|r", tier.reqSkill)
            else
                badge = "|cff888888[UPCOMING]|r"
            end

            local reqLine = string.format("Cap: %d  •  Req Skill: %d  •  Req Level: %d  •  Cost: %s", tier.cap, tier.reqSkill, tier.reqLevel, tier.cost)
            if tier.note and tier.note ~= "" then
                reqLine = reqLine .. "  •  " .. tier.note
            end

            AddTrainerBlock(
                string.format("%s (%s)", tier.rank, tier.cap <= 75 and "1-75" or ("up to " .. tier.cap)),
                reqLine,
                badge,
                canLearnNow or isNext,
                isLearned,
                tier.trainers,
                profName .. " " .. tier.rank
            )
        end

        if data.vendors and #data.vendors > 0 then
            AddTrainerBlock(
                "Key Leveling Vendors & Quest Unlocks",
                "Helpful recipe vendors and unlock NPCs along the 1-300 path",
                "|cff88bbff[OPTIONAL / RECIPES]|r",
                false,
                false,
                data.vendors,
                profName .. " Vendor"
            )
        end

        if totalShownRows == 0 and nearbyOnly then
            emptyLbl:SetText("No " .. profName .. " trainers found on your current continent.\nClick 'Nearby: ON' above to show all trainers across Azeroth.")
            emptyLbl:Show()
        end

        child:SetHeight(math.max(y, 1))
    end

    nearbyBtn:SetScript("OnClick", function()
        nearbyOnly = not nearbyOnly
        UpdateNearbyBtn()
        if panel._lastProf then
            panel:Render(panel._lastProf, panel._lastSkill, panel._lastMax, panel._lastKnows)
        end
    end)

    return panel
end
