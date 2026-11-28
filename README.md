# JimJim
A stupid wow forever addon clone of Mastercraft.

Export folder to Interface/AddOns/. make sure folder name is JimJim.
If it didn't load, git probably renamed the folder JimJim-Main. Rename folder to JimJim.

Auctioneer, Auctionator, or TradeSkillMaster is needed for Gold data. 

# JimJim

A lightweight, modular crafting, gold-making, fishing, and profession suite built specifically for **WoW Forever** (`1.60.1` / Interface `16001`).

## Installation

Download or clone this repository so the folder sits inside your WoW Forever AddOns directory as **`JimJim`** (not `JimJim-main`):

```text
World of Warcraft\_forever_\Interface\AddOns\JimJim\
├── JimJim.toc
├── Core.lua
├── UI.lua
└── Modules\
    ├── Alts.lua
    ├── Angler.lua
    ├── Camping.lua
    ├── Codex.lua
    ├── Gold.lua
    ├── Home.lua
    ├── ItemTracker.lua
    ├── Professions.lua
    ├── Specializations.lua
    └── TradeBoard.lua
```

If using GitHub's **Download ZIP**, extract the archive and rename the folder from `JimJim-main` to `JimJim` before launching or reloading WoW Forever. Make sure **JimJim** is enabled on your AddOns screen.

## Slash Commands & Minimap Button

| Command / Action | Behavior |
| --- | --- |
| `/jj` or `/jimjim` | Toggle the main JimJim window |
| `/jj config` | Open the Settings tab |
| `/jj toggle <module>` | Enable or disable a specific module |
| `/jj status` | Print version and loaded module status in chat |
| **Minimap Left-Click** | Toggle the main JimJim window |
| **Minimap Right-Click** | Toggle Trade Board |
| **Minimap Shift+Click** | Toggle Item Tracker |
| **Minimap Ctrl+Click / Middle-Click** | Toggle the Floating Fishing Bar |
| **Minimap Drag** | Reposition the button around the minimap |

*(If you run a minimap collector like OneForAll, the button works directly on the minimap rim when parented to `UIParent` and can be hidden anytime in Settings.)*

---

## Modules Overview

### Home
Displays an interactive 3D character model (drag to rotate) alongside Gold, XP and Rested XP, Durability, Bag Space, and Time Played cards (click Time Played to query `/played`). Below the stats, JimJim shows live skill bars for your learned professions and clickable Next Steps that jump straight to the matching leveling guide.

### Professions & Suggestions
Professions is split into Gathering, Crafting, and Angler. Crafting provides 1–300 leveling brackets with recipe sources, live bag-and-bank material counts, and a Shopping List button that pushes materials into Item Tracker. Gathering covers Mining, Herbalism, Skinning, and Fishing ranges with an Open Map button and a Start Farming toggle that launches a floating session tracker calculating looted items and gold per hour. The Suggestions tab consolidates all active profession leveling goals with one-click shortcuts.

### Angler
Angler lives under Professions and includes a floating Fishing Bar that opens automatically when you equip a fishing pole. It provides one-click Cast, highest bag Lure application, Fishing and Combat gear swapping, and Louder Splash audio mode (raising SFX while muting Music and Ambience, then restoring your original audio settings when finished). You can bind any single key or mouse button to both cast and reel in your catch (when Enable Interact Key is enabled), auto-swap combat weapons if attacked, receive lure expiration warnings, view Session and Lifetime stats, browse the Fish, Gear, and Zone Codex, and track the Sunday Stranglethorn Fishing Extravaganza timer.

### Gold
Gold contains Crafts and Loot Advisor, pulling market data from Auctioneer (with Auctionator and TSM fallbacks) alongside JimJim's hourly price history snapshots. Crafts scans open profession windows—including unlearned recipes when Unknown recipes too is enabled—to display craft cost, AH sell value, net profit after the 5% AH cut, margin, and trend percentage. Clicking a recipe opens a detail card with Min, Max, Avg, Avg Buyout, Purchased Avg, and Seen counts, a craft stepper, Track materials, and Open in profession. Loot Advisor evaluates bag items as KEEP, DISENCHANT, AUCTION, or VENDOR and can append that advice directly to item tooltips.

### Trade Board
Trade Board is a floating Trade chat scanner that sorts posts into All, WTS, WTB, and LFG tabs, separating dungeon, raid, role, and quest group requests from buy/sell trade messages. It supports Only for my professions filtering, text search, click-to-whisper, linked item tooltips on hover, and comma-separated alert keywords that highlight matching listings in gold, play a chime, and display a clickable toast notification.

### Item Tracker
Item Tracker provides a floating checklist for farming and crafting goals. Add items by name or Item ID, Shift-click, drag-and-drop, or via Track and Shopping List buttons across the addon. Progress bars update live as you loot or craft, with an optional bank-count toggle and `+`/`-` target adjusters.

### Alts & Cooldowns
Alts automatically snapshots every character you log into on your account. Characters displays level, class colors, gold, rested XP, professions, and total account gold; Professions shows a cross-character skill matrix; and Send materials matches items in your bags against your alts' active guides or Item Tracker goals so you can click Fill Mail at a mailbox to address and attach stacks in one click. Cooldowns tracks live timers across characters for Alchemy transmutes, Mooncloth, Salt Shaker, and scanned recipe cooldowns.

### Codex
Codex is a searchable reference split into Materials, Recipes, and Guild. Materials shows vendor and AH prices, bag counts, gathering sources, recipe usage, and a Track button. Recipes combines your scanned recipes with notable Classic patterns and displays which characters know them. Guild lets you enter any recipe name and click Ask my guild to check your own characters and query online guildmates running JimJim, returning results with a Whisper button.

### Camping & Specializations
Camping tracks Merchant's Favor currency, Alliance and Horde Supply faction standing with quartermaster coordinates, Waylaid Crates in your bags (parsing crate tooltips to show required bundles and AH costs), Favor rewards, and Camping 101 plus dungeon camp blueprints with skill checks. Specializations documents permanent Blacksmithing, Engineering, and Leatherworking tracks with trainer locations, notable crafts, and learned indicators.

### Settings
Settings acts as the master switchboard to enable or disable individual modules in real time, toggle the minimap button, and reset saved window positions.

## Compatibility & Price Sources
Built for the WoW Forever (`1.60.1.16001`) client API (`C_Item`, `C_Container`, `C_TradeSkillUI`, `TooltipDataProcessor`, `C_TooltipInfo`). Compatible with **Auctioneer (`AucAdvanced`)**, **Auctionator**, and **TradeSkillMaster** for AH pricing, and **Enchantrix** for disenchant estimates.
