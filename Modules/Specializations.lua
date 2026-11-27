local _, ns = ...

local Specs = ns:RegisterModule("Specializations", {
    name = "Specializations",
    description = "Blacksmithing, Engineering, and Leatherworking specialization guides & permanent-choice warnings",
})

local SPEC_DATA = {
    ["Blacksmithing"] = {
        banner = "At Level 40 & Blacksmithing 200+, you can choose Armorsmith OR Weaponsmith (permanent!). Weaponsmiths later pick Swordsmith, Hammersmith, or Axesmith.",
        items = {
            { name = "Armorsmith",        req = "Lv 40, BS 200", spellID = 9788,  npc = "Grumnus Steelshaper (Ironforge) / Okothos (Orgrimmar)", notable = "Lionheart Helm, Titanic Leggings, Enchanted Thorium Plate, Imperial Plate" },
            { name = "Weaponsmith",       req = "Lv 40, BS 200", spellID = 9787,  npc = "Ironus Coldsteel (Ironforge) / Borgosh (Orgrimmar)",   notable = "Unlocks Master Swordsmith, Master Hammersmith, or Master Axesmith at Lv 50 / BS 250." },
            { name = "Master Swordsmith", req = "Lv 50, BS 250", spellID = 17039, npc = "Seril Scourgebane (Winterspring - Everlook)",         notable = "Blazefury Rapier, Corruption, Blackguard" },
            { name = "Master Hammersmith",req = "Lv 50, BS 250", spellID = 17041, npc = "Lilith the Lithe (Winterspring - Everlook)",          notable = "Sulfuron Hammer, Persuader, Masterwork Stormhammer" },
            { name = "Master Axesmith",   req = "Lv 50, BS 250", spellID = 17040, npc = "Kilram (Winterspring - Everlook)",                    notable = "Arcanite Reaper, Nightfall, Annihilator" },
        },
    },
    ["Engineering"] = {
        banner = "At Level 30 & Engineering 200+, choose Gnomish OR Goblin Engineering (permanent unless you drop Engineering and re-level!).",
        items = {
            { name = "Gnomish Engineering", req = "Lv 30, Eng 200", spellID = 20219, npc = "Tinkmaster Overspark (Ironforge) / Oglethorpe (Booty Bay)", notable = "Gnomish Battle Chicken, Gnomish Death Ray, Mind Control Cap, Net-o-Matic, Ultrasafe Transporter: Gadgetzan" },
            { name = "Goblin Engineering",  req = "Lv 30, Eng 200", spellID = 20222, npc = "Nixx Sprocketspring (Tanaris - Gadgetzan)",               notable = "Goblin Sapper Charge, Goblin Rocket Boots, Goblin Rocket Helmet, Dimensional Ripper: Everlook" },
        },
    },
    ["Leatherworking"] = {
        banner = "At Level 40 & Leatherworking 225+, choose Dragonscale, Elemental, OR Tribal Leatherworking (permanent per character!).",
        items = {
            { name = "Dragonscale Leatherworking", req = "Lv 40, LW 225", spellID = 10656, npc = "Peter Galen (Azshara) / Thorkaf Dragoneye (Badlands)", notable = "Black Dragonscale Set, Blue Dragonscale, Green Dragonscale (Mail armor)" },
            { name = "Elemental Leatherworking",   req = "Lv 40, LW 225", spellID = 10658, npc = "Sarah Tanner (Searing Gorge) / Brumn Winterhoof (Arathi)", notable = "Volcanic Set, Stormshroud Set, Living Shoulders, Helm of Fire" },
            { name = "Tribal Leatherworking",      req = "Lv 40, LW 225", spellID = 10660, npc = "Caryssia Moonhunter (Feralas) / Se'Jib (Stranglethorn)", notable = "Devilsaur Set (Gauntlets + Leggings), Wolfshead Helm, Hide of the Wild" },
        },
    },
}

local activeSpecProf = "Blacksmithing"
local specFrame, specCards = nil, {}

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
            card:SetSize(650, 72)
            specCards[i] = card
            card.title = card:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            card.title:SetPoint("TOPLEFT", 12, -10)
            card.status = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            card.status:SetPoint("TOPRIGHT", -12, -10)
            card.npc = card:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            card.npc:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -4)
            card.notable = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            card.notable:SetPoint("TOPLEFT", card.npc, "BOTTOMLEFT", 0, -6)
            card.notable:SetWidth(626)
            card.notable:SetJustifyH("LEFT")
        end

        local learned = IsSpellKnown and s.spellID and IsSpellKnown(s.spellID)
        ns.UI:ApplyBackdrop(card, learned and ns.UI.COLORS.active or ns.UI.COLORS.card, learned and ns.UI.COLORS.gold or ns.UI.COLORS.borderSoft, 8)
        card.title:SetText(string.format("%s   |cffaaaaaa(%s)|r", s.name, s.req))
        card.status:SetText(learned and "|cff44dd66[LEARNED]|r" or "|cff888888Not learned|r")
        card.npc:SetText("Quest / Trainer: " .. s.npc)
        card.notable:SetText("|cffe6c052Notable crafts:|r " .. s.notable)

        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", 0, -y)
        y = y + 78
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
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.active, ns.UI.COLORS.gold, 8)
                b.txt:SetTextColor(1, 0.85, 0.35)
            else
                ns.UI:ApplyBackdrop(b, ns.UI.COLORS.card, ns.UI.COLORS.borderSoft, 8)
                b.txt:SetTextColor(0.8, 0.8, 0.8)
            end
        end
        RefreshSpecsTab()
    end

    local prev
    for _, pname in ipairs({ "Blacksmithing", "Engineering", "Leatherworking" }) do
        local b = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate")
        b:SetSize(124, 24)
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
    warnBox:SetSize(670, 42)
    ns.UI:ApplyBackdrop(warnBox, { 0.22, 0.16, 0.06, 0.95 }, { 0.85, 0.65, 0.20, 0.95 }, 8)
    f.banner = warnBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    f.banner:SetPoint("LEFT", 12, 0)
    f.banner:SetWidth(646)
    f.banner:SetJustifyH("LEFT")

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -94)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    f.scrollChild = CreateFrame("Frame", nil, scroll)
    f.scrollChild:SetSize(650, 1)
    scroll:SetScrollChild(f.scrollChild)

    -- Default to player's own spec profession if they have one
    if GetProfessions and GetProfessionInfo then
        for i = 1, 6 do
            local idx = select(i, GetProfessions())
            if idx then
                local pname = GetProfessionInfo(idx)
                if pname and SPEC_DATA[pname] then
                    activeSpecProf = pname
                    break
                end
            end
        end
    end

    SelectProf(activeSpecProf)
    f:SetScript("OnShow", RefreshSpecsTab)
    return f
end

function Specs:OnEnable()
    ns:RegisterTab("Specializations", BuildSpecsTab, RefreshSpecsTab)
end