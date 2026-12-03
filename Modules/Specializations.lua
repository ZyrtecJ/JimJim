local _, ns = ...

local Specs = ns:RegisterModule("Specializations", {
    name = "Specializations",
    description = "Blacksmithing, Engineering, and Leatherworking specialization quest items, faction NPCs, and Shopping List",
})

local function IsHorde()
    return (UnitFactionGroup and UnitFactionGroup("player")) == "Horde"
end

local function SafeGetItemCount(itemID)
    return (C_Item and C_Item.GetItemCount) and (C_Item.GetItemCount(itemID, true) or 0) or 0
end

local SPEC_DATA = {
    ["Blacksmithing"] = {
        banner = "At Level 40 & Blacksmithing 200+, choose Armorsmith OR Weaponsmith (permanent!). Weaponsmiths also choose Master Swordsmith, Hammersmith, or Axesmith at Lv 50 / BS 250.",
        items = {
            {
                name = "Armorsmith", req = "Lv 40, BS 200", spellID = 9788,
                allianceNpc = "Grumnus Steelshaper (Ironforge) -> Trenton Lighthammer (Gadgetzan, Tanaris)",
                hordeNpc    = "Okothos Ironrager (Orgrimmar) -> Krathok Moltenfist (Org) & McGavan (Booty Bay)",
                questNote   = "Final Turn-In: 4x Ornate Mithril Helm, 2x Ornate Mithril Boots, 1x Ornate Mithril Breastplate (learned from Trenton Lighthammer in Gadgetzan after Mithril Order quests).",
                notable     = "Lionheart Helm (BoE), Titanic Leggings (BoE), Stronghold Gauntlets (BoE), Invulnerable Mail (BoE), Enchanted Thorium Set, Wildthorn Mail",
                mats = {
                    { id = 7937, name = "Ornate Mithril Helm",        qty = 4 },
                    { id = 7936, name = "Ornate Mithril Boots",       qty = 2 },
                    { id = 7935, name = "Ornate Mithril Breastplate", qty = 1 },
                    { id = 3860, name = "Mithril Bar (Pre-quests)",   qty = 40 },
                },
            },
            {
                name = "Weaponsmith", req = "Lv 40, BS 200", spellID = 9787,
                allianceNpc = "Ironus Coldsteel (Ironforge)",
                hordeNpc    = "Borgosh Corebender (Orgrimmar)",
                questNote   = "Quest ('The Way of the Weaponsmith'): Craft & turn in 4x Moonsteel Broadsword, 4x Massive Iron Axe, 2x Heavy Mithril Axe, 2x Big Black Mace.",
                notable     = "Unlocks Master Swordsmith, Master Hammersmith, or Master Axesmith at Lv 50 & BS 250. (Plans: Moonsteel Broadsword & Massive Iron Axe are sold in Booty Bay / STV).",
                mats = {
                    { id = 3853, name = "Moonsteel Broadsword", qty = 4 },
                    { id = 3855, name = "Massive Iron Axe",     qty = 4 },
                    { id = 7941, name = "Heavy Mithril Axe",    qty = 2 },
                    { id = 7945, name = "Big Black Mace",       qty = 2 },
                },
            },
            {
                name = "Master Swordsmith", req = "Lv 50, BS 250 + Weaponsmith", spellID = 17039,
                npc       = "Seril Scourgebane (Everlook, Winterspring) -> Drop: Vosh'gajin's Snakestone (Voone in LBRS)",
                questNote = "Requires Weaponsmith. Defeat War Master Voone in Lower Blackrock Spire to complete 'The Great Silver Deceiver'.",
                notable   = "Arcanite Champion (BoE), Blackguard (BoE), Sageblade (BoE), Frostguard (BoE), Blazing Rapier (BoE), Corruption (BoP)",
                mats = {
                    { id = 12360, name = "Arcanite Bar (for 300 Swords)", qty = 15 },
                },
            },
            {
                name = "Master Hammersmith", req = "Lv 50, BS 250 + Weaponsmith", spellID = 17041,
                npc       = "Lilith the Lithe (Everlook, Winterspring) -> Drop: Crimson Hammersmith's Apron (Goraluk Anvilcrack in UBRS)",
                questNote = "Requires Weaponsmith. Defeat Goraluk Anvilcrack in Upper Blackrock Spire to complete 'Sweet Serenity'.",
                notable   = "Sulfuron Hammer (for Hand of Ragnaros!), Persuader (BoE), Masterwork Stormhammer (BoE), Hammer of the Titans (BoE), Ebon Hand (BoE)",
                mats = {
                    { id = 12360, name = "Arcanite Bar (for 300 Maces)", qty = 15 },
                },
            },
            {
                name = "Master Axesmith", req = "Lv 50, BS 250 + Weaponsmith", spellID = 17040,
                npc       = "Kilram (Everlook, Winterspring) -> Drop: Seared Mail (Bannok Grimaxe in LBRS)",
                questNote = "Requires Weaponsmith. Defeat Bannok Grimaxe in Lower Blackrock Spire to complete 'The Demon Forge'.",
                notable   = "Arcanite Reaper (BoE), Nightfall (BoE - raid spell dmg debuff!), Annihilator (BoE - armor shred!), Dawn's Edge (BoE), Dark Iron Pulverizer",
                mats = {
                    { id = 12360, name = "Arcanite Bar (for Arcanite Reaper)", qty = 20 },
                },
            },
        },
    },
    ["Engineering"] = {
        banner = "At Level 30 & Engineering 200+, choose Gnomish OR Goblin Engineering (permanent!). Tip: Most gadgets crafted by one spec can still be used by the other!",
        items = {
            {
                name = "Gnomish Engineering", req = "Lv 30, Eng 200", spellID = 20219,
                allianceNpc = "Lilliam Sparkspindle (SW) / Springspindle (IF) -> Tinkmaster Overspark (Ironforge)",
                hordeNpc    = "Roxxik (Orgrimmar) -> Oglethorpe Obnoticus (Booty Bay, Stranglethorn Vale)",
                questNote   = "Quest ('Show Your Work'): Turn in 6x Mithril Tube (saved from 195-200!), 2x Accurate Scope (Schematic from Mazk Snipeshot in Booty Bay), 1x Advanced Target Dummy.",
                notable     = "Gnomish-Only to Use: Ultrasafe Transporter: Gadgetzan, Gnomish Death Ray, Gnomish Battle Chicken, World Enlarger.\nCrafted by Gnomish (Usable by Goblin too!): Gnomish Mind Control Cap, Gnomish Net-o-Matic Projector, Gnomish Shrink Ray, Gnomish Cloaking Device.",
                mats = {
                    { id = 10559, name = "Mithril Tube",          qty = 6 },
                    { id = 4407,  name = "Accurate Scope",        qty = 2 },
                    { id = 4392,  name = "Advanced Target Dummy", qty = 1 },
                },
            },
            {
                name = "Goblin Engineering", req = "Lv 30, Eng 200", spellID = 20222,
                allianceNpc = "Springspindle Fizzlegear (Ironforge) -> Nixx Sprocketspring (Gadgetzan, Tanaris)",
                hordeNpc    = "Roxxik (Orgrimmar) -> Vazario Linkgrease (Ratchet) -> Nixx Sprocketspring (Gadgetzan, Tanaris)",
                questNote   = "Quest ('Show Your Work'): Turn in 20x Big Iron Bomb, 20x Solid Dynamite, 5x Explosive Sheep (saved from 160-175!).",
                notable     = "Goblin-Only to Use: Dimensional Ripper - Everlook, Goblin Dragon Gun, Goblin Mortar.\nCrafted by Goblin (Usable by Gnomish too!): Goblin Sapper Charge (huge for PvP/Raids!), Goblin Rocket Helmet, Goblin Rocket Boots, Goblin Jumper Cables XL.",
                mats = {
                    { id = 4394,  name = "Big Iron Bomb",   qty = 20 },
                    { id = 10507, name = "Solid Dynamite",  qty = 20 },
                    { id = 4384,  name = "Explosive Sheep", qty = 5 },
                },
            },
        },
    },
    ["Leatherworking"] = {
        banner = "At Level 40 & Leatherworking 225+, choose Dragonscale, Elemental, OR Tribal Leatherworking (permanent per character!).",
        items = {
            {
                name = "Dragonscale Leatherworking", req = "Lv 40, LW 225", spellID = 10656,
                allianceNpc = "Peter Galen (Ruins of Eldarath, Azshara 37.5, 65.5)",
                hordeNpc    = "Thorkaf Dragoneye (west of Kargath, Badlands 62.6, 57.6)",
                questNote   = "Quest: Turn in 2x Tough Scorpid Breastplate, 2x Tough Scorpid Gloves, 10x Worn Dragonscale. (Scorpid patterns drop from Wastewander mobs in Tanaris).",
                notable     = "Mail Gear (Hunters / Shamans): Black Dragonscale Set (4pc Attack Power / Fire Res / Crit), Blue Dragonscale Set (Intellect / Spirit / MP5), Green Dragonscale Set, Chromatic Gauntlets, Dreamscale Breastplate",
                mats = {
                    { id = 8203, name = "Tough Scorpid Breastplate", qty = 2 },
                    { id = 8204, name = "Tough Scorpid Gloves",      qty = 2 },
                    { id = 8165, name = "Worn Dragonscale",          qty = 10 },
                },
            },
            {
                name = "Elemental Leatherworking", req = "Lv 40, LW 225", spellID = 10658,
                allianceNpc = "Sarah Tanner (southern Searing Gorge 63.7, 75.8)",
                hordeNpc    = "Brumn Winterhoof (north of Hammerfall, Arathi Highlands 28.2, 45.0)",
                questNote   = "Quest: Turn in 2x Heart of Fire, 2x Core of Earth, 2x Globe of Water, 2x Breath of Wind (all can be bought on the Auction House!).",
                notable     = "Rogue / Feral / Fire Res Gear: Stormshroud Armor Set (Crit / Dodge / Energy proc), Shifting Cloak (BiS Tank/Rogue Agility cloak), Helm of Fire, Molten Helm, Molten Belt, Living Shoulders, Volcanic Set",
                mats = {
                    { id = 7077, name = "Heart of Fire",  qty = 2 },
                    { id = 7075, name = "Core of Earth",  qty = 2 },
                    { id = 7079, name = "Globe of Water", qty = 2 },
                    { id = 7081, name = "Breath of Wind", qty = 2 },
                },
            },
            {
                name = "Tribal Leatherworking", req = "Lv 40, LW 225", spellID = 10660,
                allianceNpc = "Pratt McGrubben (Feathermoon, Feralas) -> Caryssia Moonhunter (Thalanaar, Feralas)",
                hordeNpc    = "Jangdor Swiftstrider (Camp Mojache, Feralas) -> Se'Jib (north of Grom'gol, STV)",
                questNote   = "Complete the 'Wild Leather Armor' quests in Feralas first (needs Thick Leather, Cured Thick Hide, Turtle Scales), then turn in 1x Wild Leather Vest & 1x Wild Leather Helmet.",
                notable     = "Melee & Healer BiS Leather: Devilsaur Gauntlets + Devilsaur Leggings (2pc +2% Hit & Crit!), Hide of the Wild (BiS Healer cloak!), Corehound Boots, Core Armor Kit, Wolfshead Helm (Feral Druid powershifting BiS!)",
                mats = {
                    { id = 8214, name = "Wild Leather Vest",   qty = 1 },
                    { id = 8211, name = "Wild Leather Helmet", qty = 1 },
                    { id = 8172, name = "Cured Thick Hide (for Wild Leather)", qty = 4 },
                },
            },
        },
    },
}

local activeSpecProf = "Blacksmithing"
local specFrame, specCards = nil, {}

local function GetSpecNpcText(s)
    if IsHorde() then return s.hordeNpc or s.npc or "" end
    return s.allianceNpc or s.npc or ""
end

local SPEC_ICONS = {
    [9788]  = "Interface\\Icons\\INV_Chest_Plate04",
    [9787]  = "Interface\\Icons\\INV_Sword_25",
    [17039] = "Interface\\Icons\\INV_Sword_39",
    [17041] = "Interface\\Icons\\INV_Hammer_Unique_Sulfuras",
    [17040] = "Interface\\Icons\\INV_Axe_09",
    [20219] = "Interface\\Icons\\INV_Gizmo_02",
    [20222] = "Interface\\Icons\\Spell_Fire_SelfDestruct",
    [10656] = "Interface\\Icons\\INV_Misc_MonsterScales_03",
    [10658] = "Interface\\Icons\\Spell_Fire_Volcano",
    [10660] = "Interface\\Icons\\INV_Misc_Pelt_Bear_Ruin_02",
}

local function RefreshSpecsTab()
    if not specFrame or not specFrame:IsShown() then return end

    local data = SPEC_DATA[activeSpecProf]
    specFrame.banner:SetText("|cffffcc33Warning:|r " .. data.banner)

    for _, card in ipairs(specCards) do card:Hide() end
    local y = 0
    for i, s in ipairs(data.items) do
        local card = specCards[i]
        if not card then
            card = CreateFrame("Frame", nil, specFrame.scrollChild, BackdropTemplateMixin and "BackdropTemplate")
            card:SetSize(828, 114)
            ns.UI:ApplyBackdrop(card, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
            specCards[i] = card

            card.iconHolder = ns.UI:CreateFramedIcon(card, 38)
            card.iconHolder:SetPoint("TOPLEFT", 12, -12)

            card.title = card:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            card.title:SetPoint("TOPLEFT", card.iconHolder, "TOPRIGHT", 12, -1)

            card.status = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            card.status:SetPoint("LEFT", card.title, "RIGHT", 12, 0)

            card.shopBtn = CreateFrame("Button", nil, card, BackdropTemplateMixin and "BackdropTemplate")
            card.shopBtn:SetSize(112, 22)
            card.shopBtn:SetPoint("TOPRIGHT", -12, -10)
            ns.UI:ApplyBackdrop(card.shopBtn, { 0.16, 0.25, 0.14, 0.95 }, { 0.35, 0.65, 0.35, 0.95 }, 6)
            local st = card.shopBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            st:SetPoint("CENTER")
            st:SetText("Shopping List")

            card.npc = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            card.npc:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -5)
            card.npc:SetWidth(640)
            card.npc:SetJustifyH("LEFT")

            card.questMats = card:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            card.questMats:SetPoint("TOPLEFT", card.npc, "BOTTOMLEFT", 0, -4)
            card.questMats:SetWidth(752)
            card.questMats:SetJustifyH("LEFT")

            card.notable = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            card.notable:SetPoint("TOPLEFT", card.questMats, "BOTTOMLEFT", 0, -5)
            card.notable:SetWidth(752)
            card.notable:SetJustifyH("LEFT")
        end

        card.iconHolder.tex:SetTexture(SPEC_ICONS[s.spellID] or (ns.UI.PROF_ICONS and ns.UI.PROF_ICONS[activeSpecProf]) or 134400)

        local learned = s.spellID and ((IsSpellKnown and IsSpellKnown(s.spellID)) or (C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(s.spellID)))
        ns.UI:SetBackdropColors(card, learned and ns.UI.COLORS.active or ns.UI.COLORS.card, learned and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft)
        card.title:SetText(string.format("%s   |cffaaaaaa(%s)|r", s.name, s.req))
        card.status:SetText(learned and "|cff44dd66[LEARNED]|r" or "|cff888888Not learned|r")
        card.npc:SetText("|cffe6c052Quest / Trainer:|r " .. GetSpecNpcText(s))

        local matParts = {}
        for _, m in ipairs(s.mats or {}) do
            local have = ns:SafeGetItemCount(m.id, true)
            local mTex = ns:SafeGetItemIcon(m.id)
            local mIcon = ns.UI.FormatInlineIcon and ns.UI:FormatInlineIcon(mTex, 14) or ""
            table.insert(matParts, string.format("%s %s%s %d/%d|r", mIcon, have >= m.qty and "|cff44dd66" or "|cffffffff", m.name, have, m.qty))
        end
        local matSummary = (#matParts > 0) and ("\n|cffe6c052Turn-In / Key Items:|r  " .. table.concat(matParts, "   •   ")) or ""
        card.questMats:SetText((s.questNote or "") .. matSummary)
        card.notable:SetText("|cffe6c052Notable crafts:|r " .. s.notable)

        card.shopBtn:SetShown(s.mats and #s.mats > 0)
        card.shopBtn:SetScript("OnClick", function()
            if ns.TrackItemsBatch then
                ns:TrackItemsBatch(s.mats, s.name .. " Quest")
            elseif ns.TrackItem then
                for _, m in ipairs(s.mats or {}) do ns:TrackItem(m.id, m.qty, s.name .. " Quest") end
            end
        end)

        local h = math.max(106, 38 + (card.npc:GetStringHeight() or 14) + (card.questMats:GetStringHeight() or 14) + (card.notable:GetStringHeight() or 14) + 18)
        card:SetHeight(h)

        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", 0, -y)
        y = y + h + 8
        card:Show()
    end
    specFrame.scrollChild:SetHeight(math.max(y, 1))
end

local function BuildSpecsTab(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    specFrame = f

    local btns = {}
    local function SelectProf(pname)
        activeSpecProf = pname
        for k, b in pairs(btns) do
            if k == pname then
                ns.UI:SetBackdropColors(b, ns.UI.COLORS.active, ns.UI.COLORS.gold)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:SetBackdropColors(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        RefreshSpecsTab()
    end

    local prev
    for _, pname in ipairs({ "Blacksmithing", "Engineering", "Leatherworking" }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(134, 24)
        ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
        if not prev then b:SetPoint("TOPLEFT", 14, -12) else b:SetPoint("LEFT", prev, "RIGHT", 6, 0) end
        b.txt = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        b.txt:SetPoint("CENTER")
        b.txt:SetText(pname)
        b:SetScript("OnClick", function() SelectProf(pname) end)
        btns[pname] = b
        prev = b
    end

    local warnBox = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    warnBox:SetPoint("TOPLEFT", 14, -44)
    warnBox:SetSize(842, 42)
    ns.UI:ApplyBackdrop(warnBox, { 0.22, 0.16, 0.06, 0.95 }, { 0.85, 0.65, 0.20, 0.95 }, 8)
    f.banner = warnBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.banner:SetPoint("LEFT", 12, 0)
    f.banner:SetWidth(818)
    f.banner:SetJustifyH("LEFT")

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -94)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    f.scrollChild = CreateFrame("Frame", nil, scroll)
    f.scrollChild:SetSize(828, 1)
    scroll:SetScrollChild(f.scrollChild)

    -- Default to player's own spec profession if they have one
    for pname in pairs(ns:GetMyProfessions()) do
        if SPEC_DATA[pname] then
            activeSpecProf = pname
            break
        end
    end

    SelectProf(activeSpecProf)
    f:SetScript("OnShow", RefreshSpecsTab)
    return f
end

local specEv = CreateFrame("Frame")
specEv:SetScript("OnEvent", function()
    if Specs._enabled and specFrame and specFrame:IsShown() then
        RefreshSpecsTab()
    end
end)

function Specs:OnEnable()
    specEv:RegisterEvent("BAG_UPDATE_DELAYED")
    specEv:RegisterEvent("SPELLS_CHANGED")
    ns:RegisterTab("Specializations", BuildSpecsTab, RefreshSpecsTab)
end

function Specs:OnDisable()
    specEv:UnregisterAllEvents()
end