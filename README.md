# JimJim

A lightweight, modular crafting, Legacy Points, gold-making, fishing, and profession companion suite built specifically for **WoW Forever** (`1.60.1` / Interface `16001`).

> **Pricing Addons (Optional, Recommended):** Install **Auctioneer**, **Auctionator**, or **TradeSkillMaster (TSM)** for live Auction House prices in **Legacy Point Shortcuts**, **Gold & Loot Advisor**, **Codex**, **Camping**, and **Angler**. Install **Enchantrix** for enhanced Disenchant value estimates.

---

## Installation

### Option 1: Auto-Update with WoWUp (Recommended)

This addon is distributed via GitHub Releases (unlisted — not searchable in WoWUp, CurseForge, or Wago):

1. Remove any older manual `JimJim` folder from `World of Warcraft\_forever_\Interface\AddOns\`.
2. Open **WoWUp** and select your **WoW Forever** client from the top dropdown.
3. Go to **Get Addons → Install from URL**, paste `https://github.com/ZyrtecJ/JimJim`, and click **Import → Install**.
4. In **My Addons**, right-click **JimJim** and check **Auto Update** to receive new updates automatically.

### Option 2: Manual Install

Download the latest release `.zip` from **Releases** (or clone this repository) into your WoW Forever `Interface\AddOns\` directory and make sure the folder is named **`JimJim`** (if GitHub named an extracted source ZIP `JimJim-main`, rename it to `JimJim`):

```text
World of Warcraft\_forever_\Interface\AddOns\JimJim\
├── JimJim.toc
├── Core.lua
├── UI.lua
├── README.md
└── Modules\
    ├── Alts.lua
    ├── Angler.lua
    ├── Camping.lua
    ├── Codex.lua
    ├── Gold.lua
    ├── Home.lua
    ├── ItemTracker.lua
    ├── LegacyPoints.lua
    ├── Professions.lua
    ├── Specializations.lua
    ├── TradeBoard.lua
    └── Trainers.lua
```

Launch or `/reload` WoW Forever and make sure **JimJim** is enabled on your AddOns screen.

---

## Slash Commands & Minimap Button

| Command / Action | Behavior |
| --- | --- |
| `/jj` or `/jimjim` | Toggle the main JimJim window |
| `/jj trainers [profession]` | Open the **Trainers** tab for a profession (with **Show on Map** pins & **Nearby Only** filter) |
| `/jj legacy [150\|225\|300]` | Open **Legacy Point Shortcuts** (optionally targeting 150, 225, 300, or a profession name) |
| `/jj 150`, `/jj 225`, `/jj 300` | Jump straight to the matching Legacy Point milestone |
| `/jj list` *(or `shop`, `track`)* | Toggle the floating **Shopping List** window |
| `/jj board` *(or `msg`, `trade`)* | Toggle the floating **Message Board** window |
| `/jj fish` *(or `fishing`, `angler`)* | Toggle the floating **Fishing Bar** |
| `/jj farm` *(or `farming`)* | Toggle the floating **Farming Session** tracker |
| `/jj config` *(or `settings`)* | Open the Settings tab |
| `/jj toggle <module>` | Enable or disable a specific module in real time |
| `/jj status` | Print JimJim version and module status in chat |
| `/jj help` | List all slash commands in chat |
| **Minimap Left-Click** | Toggle the main JimJim window |
| **Minimap Right-Click** | Toggle Message Board |
| **Minimap Shift+Click** | Toggle Shopping List |
| **Minimap Ctrl+Click / Middle-Click** | Toggle the Floating Fishing Bar |
| **Minimap Drag** | Reposition the button around the minimap |

*(The minimap button can be hidden anytime in **Settings**, and you can choose whether it stays standalone on the minimap rim or allows minimap bucket/collector addons like MBB, OneForAll, or HidingBar to gather it.)*

---

## Modules Overview

### Home
Displays an interactive 3D character model (drag to rotate) set against **custom-painted race, faction, and dynamic portrait backdrops** for all 9 WoW Forever races (including **Skyborne / Zephras Isles**), with **Auto** (reacts to your race homeland, capital/zone, equipped fishing pole, Camp Benefits warm campfire glow, Rested glow, and server day/night lighting), **Auto-Rotate**, and `< >` scene selection saved per character. Alongside the portrait sit live-updating **Gold** (with session net), **XP & Rested XP**, **Durability**, **Bag Space** (including Waylaid Crate count), **Merchant's Favor & Supply Reputation**, **Camp Benefits** buff status, and **Time Played** cards (click Time Played to query `/played`), plus clickable profession bars and **Next Steps**.

### Professions & Suggestions
**Professions** is organized into **Gathering**, **Crafting**, **Legacy Point Shortcuts**, **Lockpicking**, and **Angler**:
* **Crafting**: Skill-adjusted 1–300 WoW Forever leveling brackets (automatically scales remaining crafts and materials to your current skill level), faction-aware trainer/vendor sources, live bag-and-bank material counts, one-click **Shopping List** tracking, a non-protected **Open Profession** button (never locks the window in combat), a **Legacy Point Shortcut** jump button, and dedicated **Leveling Guide / Favorites / Trainers** tabs.
* **Gathering**: Mining, Herbalism, Skinning, and Fishing 1–300 guides featuring a **"What you can gather"** color-coded node/herb/leather icon grid (red = locked, orange/yellow/green/grey = skill-up chance, with rich tooltips), a **Needed in your bags** tool indicator (Mining Pick, Skinning Knife, Fishing Pole), zone brackets with **Open Map** and a **Start Farming** session tracker, plus a **Trainers** tab.
* **Favorite Recipes (Account-Wide)**: Star any craft in **Professions → Crafting**, **Codex → Recipes**, or **Gold → Crafting Profit** and manage them together in **Professions → Crafting → Favorites** (or filter by **`* Fav`** in Codex) with live bag/bank mat counts, **Shopping List**, and **Open Prof**.
* **Profession Trainers (All 12 Professions)**: Every Crafting and Gathering profession includes a dedicated **Trainers** tab featuring a **4-card Ranks strip** (**Apprentice**, **Journeyman**, **Expert**, **Artisan** with live `READY`/`NEXT`/`LEARNED` highlights), trainers ordered highest-cap first with **`[75][150][225][300]`** skill-cap badges, a **`Nearby Only`** filter with clear proximity tags (**`[Here in this city]`**, **`[In another nearby city]`**, **`[On another continent]`**), town crafting-station tips (forges, anvils, cooking fires, and supply vendors), and a map pin button on every trainer (works standalone with default World Map or OpenMap, plus optional TomTom waypoints if installed).
* **Lockpicking**: Rogue 1–300 routes with `5× Level` skill cap tracking and map shortcuts.
* **Suggestions**: Consolidates all of your character's active leveling next steps across primary professions, secondaries, and Lockpicking into one screen.

### Legacy Point Shortcuts (`150` / `225` / `300`)
Built specifically for earning WoW Forever's **150**, **225**, and **300** profession Legacy Points as cheaply as possible:
* **Dynamic Cheapest-Path Optimizer**: Calculates the lowest net-cost route (`Cheapest` vs `Standard 1–300`) across any `From → To` skill range, evaluating alternate and shortcut recipes (including non-fishing Cooking meat routes and cheaper 1–150 / 150–225 / 225–300 brackets) using your realm's live AH prices.
* **True Net Cost & Intermediate Netting**: Automatically credits crafted intermediates (*Bolts of Cloth*, *Blasting Powder*, *Grinding Stones*, *Fire Oil*, *Cured Hides*, etc.) so raw and intermediate mats are never double-counted, and subtracts **vendor sell-back** on unused crafted outputs.
* **Flexible Pricing & Inventory Controls**: Switch between **Market Value** and **Min Buyout**, toggle **Subtract bags/bank**, and jump between presets (`Cur→150`, `Cur→225`, `Cur→300`, `1→150`, `1→225`, `1→300`, `150→225`, `225→300`).
* **Split Route & Shopping List**: Shows the step-by-step route alongside an aggregated Shopping List split into **Auction House** vs **Vendor Reagents** with **Exact** and **Safe (+10%)** quantities and one-click **`Track Exact`** / **`Track +10%`** buttons.
* **Compare All Profs Leaderboard**: Ranks all 8 main crafting professions side-by-side by net gold cost to reach **150**, **225**, or **300** from your character's current skill while tracking earned Legacy Points (`0/3 LP` – `3/3 LP`).

### Angler
Lives under **Professions → Angler** and includes a floating **Fishing Bar** that opens automatically when you equip a fishing pole:
* One-click **Cast**, automatic highest bag **Lure** application (including *Aquadynamic Fish Lens*), **Fishing / Combat** gear swapping, and optional **Louder Splash** audio mode (opt-in; mutes Music, Ambience & Dialog without raising your SFX volume unless you also enable the optional SFX boost, with crash-safe SavedVariables CVar recovery).
* Bind any single key, modifier combo, or mouse button (`Mouse3`/`4`/`5`) to both cast and reel in your catch when *Enable Interact Key* is active.
* Auto-swaps to your saved **combat weapons** immediately if attacked while fishing and swaps back after combat.
* Tracks Session, Lifetime, and per-zone fishing catches and gold/hour (using fishing-loot attribution so non-fishing drops aren't mixed in), warns when a lure expires, includes a 40-entry Fish/Gear/Zone **Codex**, and displays a server-time **Stranglethorn Fishing Extravaganza** countdown with automatic **1-hour, 20-minute, and 3-minute** pre-tournament alerts (chat, raid-warning banner, audio chime, and a clickable **STV Map** toast popup).

### Gold & Loot Advisor
* **Crafting Profit**: Scans open profession windows (preserving full recipe lists even when filters are active, plus Enchanting gear enchants) and combines Auctioneer/Auctionator/TSM prices with realm-scoped hourly price snapshots to show craft cost, AH sell value, net profit after the 5% AH cut, margin, and market trend percentage. Click any recipe for Min/Max/Avg/Buyout stats, a quantity stepper, batch Shopping List tracking, and **Open in profession**.
* **Loot Advisor**: Scans your bags (keeping bound and unbound stacks separate) and recommends **KEEP**, **DISENCHANT** (using Enchantrix or accurate Classic ilvl brackets, respecting realm/faction Enchanters and Soulbound rules), **AUCTION**, or **VENDOR**, with an optional **item tooltip** line.

### Message Board
A floating chat scanner listening to Trade, General, LFG, World, and Services channels:
* Automatically categorizes posts into **All**, **WTS**, **WTB**, and **LFG** tabs with channel tags.
* Word-boundary **Only for my professions** filter, text/player search, click-to-whisper, item/enchant link tooltips on hover, and comma-separated **alert keywords** that highlight matching posts in gold, play an alert chime, and show a clickable toast notification.

### Shopping List
A floating, grouped checklist for farming and crafting goals:
* Add items by name or Item ID (with autocomplete), Shift-click, drag-and-drop onto the window, or via batch **Shopping List** / **Track** buttons across JimJim.
* Live progress bars update automatically on bag and bank changes, with **Include bank**, **Clear Done**, **Clear All**, `+/-` steppers (`Shift+Click` for ±5), and click-to-search when the Auction House is open.

### Alts & Cooldowns
* **Characters**: Automatically snapshots every character you log into — displaying class color, level, faction, realm gold vs account gold, rested XP percentage, Merchant's Favor, and professions.
* **Professions Matrix**: Cross-character overview of every alt's profession levels.
* **Send Materials**: Matches non-soulbound items in your bags against same-realm, same-faction alts' active guides and Shopping Lists; click **Fill Mail** at an open mailbox to address the mail and attach only the needed stacks into open mail slots.
* **Cooldowns**: Tracks live ready timers across characters for Alchemy Transmutes, Mooncloth, Salt Shaker, Engineering cooldowns, and more, alongside a full Cooldowns Directory with material tracking.

### Codex
* **Materials**: Searchable material reference (with a working **In Bags** filter) showing vendor and AH prices, bag/bank counts, gathering sources, Waylaid Crate uses, a scrollable **Used in** recipe list, and Shopping List tracking.
* **Recipes**: Merges your scanned recipes with notable Classic & WoW Forever patterns in a combat-safe browser with a dedicated **Open Profession** button.
* **Ask My Guild**: Searches your current character, your scanned alts, and online guildmates running JimJim (via whispered addon replies) and returns crafters with a direct **Whisper** button.

### Camping & Specializations
* **Supplies & Favor**: Tracks your **Merchant's Favor** balance, **Azeroth Commerce Authority** / **Durotar Supply and Logistics** reputation with quartermaster coordinates, live **Waylaid Crates** in your bags (parsing crate tooltips with AH bundle cost estimates), a **30-crate directory**, and a searchable **Spend Your Favor** rewards & recipe catalog.
* **Camping & Stations**: Features a **Camping 101** quick-reference with live **Camp Benefits** status plus all **38** WoW Forever camp blueprints and **12** crafting stations with skill status badges.
* **Specializations**: Covers permanent Blacksmithing, Engineering, and Leatherworking specialization tracks with faction-specific NPCs, turn-in materials, notable crafts, and live `[LEARNED]` indicators.

### Settings
Master switchboard to toggle individual modules on or off in real time (immediately stopping background listeners, hiding floating windows, and showing a clean re-enable overlay on disabled tabs), show or hide the minimap button, choose whether minimap bucket addons (MBB, OneForAll, HidingBar, etc.) can collect it, toggle Loot Advisor tooltips, clear your character recipe cache, or instantly reset all window positions back to defaults.

---

## Compatibility & Price Sources

Built for the **WoW Forever** (`1.60.1` / Interface `16001`) client API (`C_Item`, `C_Container`, `C_TradeSkillUI`, `C_CurrencyInfo`, `C_Reputation`, `C_UnitAuras`, `TooltipDataProcessor`, `C_TooltipInfo`).

* **Auction Pricing**: **Auctioneer (`AucAdvanced`)**, **Auctionator**, **TradeSkillMaster (`TSM_API`)**, `GetAuctionBuyout`, and JimJim's own realm-scoped price snapshots.
* **Disenchant Estimates**: **Enchantrix** (`GetItemDisenchantTotals`) with built-in Classic item-level dust/essence/shard/crystal fallback tables.
