# CurseForge page for auxForever

Everything below the line is the page description, written in Markdown. The ready-to-paste copy is
`docs/curseforge-description.md`: the same text with the header image linked from this repository
(the link points at `main`). Keep the two in
step when editing.

Project settings, modeled on shirsig's aux page:

| Field | Value |
|---|---|
| Name | auxForever |
| Summary | The aux auction house addon by shirsig, brought to World of Warcraft: Forever. |
| Logo (avatar) | `docs/images/logo.png` (1024 x 1024, made in Recraft, recolored to the addon gold; `logo.svg` is the vector) |
| Categories | Auction & Economy (main), Tooltip |
| Game version | Forever (interface 16001) |
| License | All Rights Reserved. The download includes Simon's code, which has no open license. The GitHub repository stays MIT, which covers only the changes made there. |
| Source link | https://github.com/TylerHampton/aux-forever |
| Issues link | https://github.com/TylerHampton/aux-forever/issues |
| Visibility | Unlisted for now |

Each new file is uploaded by the Release workflow (since after 0.5, 2026-10-07): the same zip as
the GitHub Release, display name `auxForever <version>`, release type Beta, the game version
CurseForge lists for the TOC's Interface (16001 is 1.60.1), and the version's changelog from
`docs/changelog.md`. It needs the repository secret `CF_API_KEY` (a CurseForge API token, set up
by Tyler). If that upload fails, upload by hand with the same values. The description below is
not part of an upload: paste `docs/curseforge-description.md` by hand when it changes.

---

[banner]

**aux by shirsig, re-imagined by a fan.**

auxForever is [aux](https://www.curseforge.com/wow/addons/aux), the auction house addon by
shirsig (Simon), rebuilt to run on World of Warcraft: Forever. The search filter language, saved
searches, price history and the way aux works are his. auxForever adapts them to Forever's modern
auction house and gives the window a new look.

## Get the most out of it: run a Full scan

**Every time you visit the auction house, click Full scan (top right of the aux window).** It reads
every auction at once and records the price of everything listed. After that, anywhere in the
world:

- item tooltips show what an item sells for (Value, with how long ago aux saw it),
- the profession window shows what a recipe's materials cost,
- the Sniper and the search results know what a good deal is.

Prices are only as fresh as your last scan, so aux tells you at login when your last Full scan
was. The game allows one Full scan every 15 minutes. *(Prefer automatic hourly prices without manual
Full scans? See the optional open-source **auxForever Companion** project at the bottom of this
page.)*

## Beta

auxForever is in beta. Searching, buying, posting and the price history all work in game; each
file's changelog lists what changed.
Please report anything that breaks on the [issue tracker](https://github.com/TylerHampton/aux-forever/issues),
with the error text if BugSack or the game shows one. Do not report auxForever problems to Simon:
he is not involved in this version.

## What is different on Forever

Forever runs on the modern client and its modern auction house, so some things work differently
from aux on Classic:

- **Trade goods are "commodities".** Herbs, cloth, ore and the like are bought by quantity and the
  game always sells the cheapest units first. The buy bar offers quantities with their total cost,
  asks the server for the real price when you click Buy and buys only if it is no higher than the
  price on the button. If the price went up in the meantime, nothing is bought and the listings
  are read again. It starts at 1 by default (switch to a full stack in Settings or `/aux buy quantity`).
- **Gear is bought one at a time** at the price on the button, and can still be bid on.
- **One click buys.** For a second click first, turn on "Confirm before buying" in Settings
  (`/aux buy confirm`): Buy then shows the price on a Confirm button, for trade goods and gear.
- **Match the lowest price by default.** The Post tab starts at the cheapest listing's price, so
  prices do not slide one step lower with every new listing. On the modern auction house the newest
  listing at a price is said to sell first, which would make matching sell as fast as undercutting;
  that is not yet confirmed on Forever. Undercut mode (the goblin on the Post tab) goes one step
  below when you want it.
- **Gear with a random ending** ("of the Wolf") has its own price per ending, told apart by the
  item's name, as Blizzard's Sell window groups it.
- **Full scans** are allowed once every 15 minutes (optional **Auto Full scan** on AH open in Settings).

## Features

**General**

- Completely independent replacement for the Blizzard auction house window, one click away from
  the unaltered Blizzard interface.
- A resizable window that remembers its size and position.
- Settings behind the gear at the auction house, and anywhere in the world under **Escape > Options >
  AddOns > auxForever** (`/aux settings`): two themes (New, and Classic for the 0.5 look),
  background opacity, window scale, default auction length, buying and posting toggles, Auto Full
  scan, Professions cost line toggle, and an on/off switch for each tooltip line.
- Optional buying keybinds under **Options > Keybindings > auxForever** for Buy, Confirm, Cancel,
  and Buy or confirm (works on Search and Sniper).
- Many convenient shortcuts.
- Works with a controller in Forever's gamepad mode: the D-pad moves between controls, A presses,
  B goes back, X right-clicks, Y does the tab's main action (buy, post, start the Sniper), LB and
  RB switch tabs, and a strip under the window shows the buttons with your controller's icons.

**Search**

- Fast searches: a search over many items lists each item once with its lowest price, read in
  seconds. Click an item to see its auctions. Switch to Full to read every auction as aux always
  did.
- Live mode repeats a search every few seconds, with a countdown on the Live button, and alerts you
  when a new auction matches one of your alert favorites. It waits while you buy, and any new
  search ends it.
- Advanced search filters which can be combined with logical operators, with autocompletion.
- A Filter Builder that writes those searches for you: conditions in plain words, Match All or
  Any, "not", and groups inside groups, read back in plain English as you build.
- Quick searches: your recent searches with their cheapest price, and pinned favorites, one click
  away. Back and forward arrows step through earlier results like a web browser.
- Concise listings: level, item, how many are for sale at that price, time left, seller, bid,
  buyout and the percentage of the usual price.
- One row per price: auctions of an item at the same price share a row, with how many are for sale
  and how many sellers, whoever sells them and whatever their time left.
- Gear with a random ending is its own item: `medicine staff of the wolf/exact` finds that ending
  only, `medicine staff/exact` every ending.
- Sorting across all results, by unit price or by percentage of the historical value.
- A count of the results and a summary of what they hold: price levels, items for sale and when
  the search ran.
- A buy bar under the results that never spends more than the price you saw.

**Recipes & Crafting Shopping List**

- With aux open at the auction house, the profession window gets a "Search in aux" button (or
  Alt-click a recipe). aux opens the dedicated **Shopping List** sub-tab with a **Craft** count
  stepper, live **Have** and **Need** counts, **Best source** (**AH** vs cheaper unlimited
  **Vendor**), batch cost and profit, and 1-click buying that pre-fills the exact remaining
  quantity and auto-advances to the next needed auction house material.
- Right-click any material to inspect its full listings on **Search Results** without losing your
  Shopping List. Recipe searches also stay in your recent and saved searches, labeled "Recipe",
  with the last profit or loss in the quick search menu.

**Waylaid Crates**

- Hover a Waylaid Crate: its tooltip lists every bundle that fills it with what it costs, counting
  what is already in your bags, and names the cheapest.
- Alt-click a crate in your bags while aux is open to search every bundle's item at once; the bar
  under the results names the cheapest way to fill it at today's prices.

**Sniper**

- Watches the auction house round after round and lists deals as they appear: items below vendor
  price, or well under their usual price, with a minimum profit. You set the percentage and profit.
- Narrow the Watch bar to a single category (**Trade Goods**, **Consumables**, **Recipes**, or any
  category in **More...**), any pinned **Search Favorite**, and a minimum **Quality** (**Common+**
  to **Epic+**) for sub-second rounds.
- Every deal is checked against the item's real auctions before it is shown, and bought from the
  same buy bar as on the Search tab.
- Deals show up while a round is still running. A sound (at most once every 10 seconds) and a
  flashing game icon for new deals; deals that sell are marked gone and sit at the bottom, and
  items you never want can be ignored.
- The buy bar offers only the units that are a deal, and the Sniper waits while you buy.
- Gray items are never deals, and a usual price counts only after 3 days of Full scans (or
  multi-day Companion App history). The Sniper says how far along your price history is, and warns
  when your last scan is getting old.

**Post**

- Lists the auctionable items in your bags, the reagent bag included; hide the ones you never sell.
- Trade goods are posted as one listing of any quantity, up to everything you have. Typing a partial
  quantity keeps that number ready for your next post (clamped to remaining stock) instead of
  resetting to Max.
- Reads the existing auctions for the item and starts at the lowest price (or one step below in
  undercut mode). Click any listing to use its price instead.
- Gear with a random ending is priced against listings of the same name only. When nobody sells
  that name, aux suggests the cheapest other ending of the item, and says so.
- A receipt beside the price: the total, the auction house cut, what you get and the deposit, with
  a red warning you cannot miss when a vendor would pay more.
- Remembers your settings per item. Prices are typed the aux way (see Usage).
- After you post everything of an item, the next item in the list is selected.

**Auctions**

- Compares each of your auctions with the other sellers: undercut (and by how much), tied, lowest
  or sold, with a sortable **Total** column (`qty x price per item`) right next to your unit price.
- "Cancel undercut" cancels the undercut ones, one click each, and shows what each cancel costs.
  Cancelled items come back by mail.

**History & Opt-in Alt Inventory**

- Gathers price history from every search and scan (and blends optional Companion App hourly
  snapshots automatically while keeping newer in-game scans and random-suffix gear local).
- A single, simple but reliable historical value per item.
- Tooltip with the full-stack historical value and vendor price by default (hold Shift for 1 item),
  disenchant value and more.
- Optional **Alt Inventory** tracking (completely off by default until turned on in **Settings >
  Tooltip Lines > Inventory counts** or **Count alts** on the Shopping List) tracks bags, bank,
  active auctions, and mail per realm and faction.

## Slash commands

`/aux` and `/auxforever` both work.

**General**

- `/aux` lists the settings.
- `/aux settings` (or `/aux config`, `/aux options`) opens Options > AddOns > auxForever anywhere.
- `/aux companion [on|off]` checks Companion App status or switches companion prices on or off.
- `/aux price <item>` shows recorded price history (including Companion App breakdown when loaded).
- `/aux scale factor` scales the window.
- `/aux opacity N` sets the background opacity, from 50 to 100 percent.
- `/aux undercut` explains undercutting on Forever; `/aux undercut on|off` sets undercut mode.
  It always starts off when the auction house opens.
- `/aux buy confirm` turns the second Confirm click on or off before buying.
- `/aux buy quantity 1|stack` sets whether the Search buy bar starts at 1 unit or a full stack.
- `/aux right click post` controls whether right-clicking a bag item always opens the Post tab.
- `/aux auto scan` toggles automatic Full scan when opening the auction house.
- `/aux crafting cost` shows or hides the Materials and Profit line in the Professions window.
- `/aux inventory on|off` turns opt-in Alt Inventory tracking on or off (starts off).
- `/aux clear inventory` wipes saved Alt Inventory snapshots.
- `/aux ignore owner` stops waiting for owner names when scanning.
- `/aux action shortcuts` enables the Alt-click shortcuts for buyout, bid and cancel.
- `/aux post bid` adds a bid price to the Post tab.
- `/aux post duration hours` sets the default auction duration (2, 8 or 24).
- `/aux clear item cache` rebuilds the item list used for autocompletion.
- `/aux debug` turns the search timing log on or off: after each search, chat says where the time
  went. Useful for bug reports about slow searches.
- `/aux debug list` times the item list of the whole auction house.
- `/aux memory` says how much memory aux uses, and how much is left after a cleanup (the rest is
  garbage the game frees over time).
- `/aux memory detail` also lists what aux keeps: Sniper, price history, searches, Post, tooltips,
  inventory and events. Useful for bug reports about memory.

**Tooltip**

The same lines can be turned on and off in Settings (the gear or `/aux settings`), under Tooltip lines.

- `/aux tooltip stack` (show full-stack prices by default, hold Shift for 1 item)
- `/aux tooltip value`
- `/aux tooltip daily`
- `/aux tooltip disenchant value`
- `/aux tooltip disenchant distribution`
- `/aux tooltip merchant buy`
- `/aux tooltip merchant sell`
- `/aux tooltip inventory` (opt-in Owned counts across characters; off by default)
- `/aux tooltip money icons`

## Usage

**Listings (Search, Auctions and Bids)**

- Hover a row: a gray line at the bottom of its tooltip lists what its clicks do.
- Click a row to select it; click it again to let go of it.
- Double-click a row with a blue count to expand it.
- Right-click a row to search for that item.
- Shift-click a row to link the item in chat; Ctrl-click to preview it.
- Click a column header to sort.
- With action shortcuts on, Alt-click the selected row to buy or cancel.

**Search**

- Tab accepts an autocompletion.
- Shift-click or Alt-click an item in your bags to search for it (from the Sniper, Auctions or Bids
  tab too: aux switches to Search). Right-clicking a bag item opens the Post tab by default
  (turn off "Right-click bag to sell" in Settings if you prefer right-click to search).
- The clock button next to the arrows opens your quick searches. Pin the ones you use often.
- Alt-click a recipe in the profession window to search it with its materials.

**Post**

- Prices take `g`, `s` and `c` for gold, silver and copper. A number alone counts as gold, and
  decimals work (`1.5g` is 1g 50s).
- Right-click, Shift-click or Alt-click an item in your bags to select it.
- Right-click an item in the list, or a row in the price lists, to search for it.
- Click a price in the lists to use it; click it again to let go of it.

## Search filters

The filter language is the same as in aux. Parts of a query are separated by slashes, and
semicolons mean "or": `q1;q2` finds everything matching either. The first part is the item name
unless it matches a filter keyword, and `exact` matches the name exactly. Filters can be combined
with `and`, `or` and `not` in polish notation. The Filter Builder sub-tab builds queries for you, shows the search text it writes
and reads it back in plain English, so it is the easiest way to learn them. A few examples:

- `armor/cloth/50/intellect/stamina` finds cloth armor from level 50 with both intellect and
  stamina.
- `recipe/usable/not/libram` finds recipes you can use, skipping librams.
- `or/and2/profit/5g/percent/60/and3/bid-profit/5g/bid-percent/60/left/30m` finds auctions at
  least 5g and 40% below their usual price, or bids that are, with 30 minutes or less left.

Simon's [aux page](https://www.curseforge.com/wow/addons/aux) describes every filter in detail.

## Prices

- **Value** in tooltips is the market price from your latest look at an item (a Full scan or a
  search): the middle price of the cheapest twentieth of what was listed, so one odd cheap auction
  does not set it. It shows the full stack price by default (hold Shift for 1 item) with a compact
  scan age (`today`, `3d`, dimmed when older).
- **The usual price** is a median of up to 14 days, recent days counting more. The Sniper and the
  % columns compare against it, and tooltips show it as a percent after Value ("Value: 2s (67%)"),
  in the same colors as the % columns.
- **For addon authors:** other addons can read these prices through `AuxForeverAPI`
  (`GetLatestPrice`, `GetUsualPrice`); how to use it is in
  [docs/api.md](https://github.com/TylerHampton/aux-forever/blob/main/docs/api.md).

## Install

Install with the CurseForge app, or download the file, unzip it and copy the `auxForever` folder
into your Forever `Interface\AddOns` folder. If you tried an early test copy named `aux-addon`,
delete it so the two don't load together.

## Optional: auxForever Companion (Open-Source Project)

[![auxForever Companion](https://raw.githubusercontent.com/TylerHampton/aux-forever/main/docs/images/companion-banner.png)](https://github.com/TylerHampton/aux-forever-companion)

auxForever works completely standalone with its built-in Full scan. If you also want automatic
hourly price snapshots across US, EU, KR, and TW markets without running manual scans, see the
separate free MIT open-source **[auxForever Companion project on GitHub](https://github.com/TylerHampton/aux-forever-companion)**:

- **Open source and verifiable:** Built on GitHub Actions from public source code with a
  cryptographic [GitHub Build Provenance Attestation](https://github.com/TylerHampton/aux-forever-companion/attestations/75589315),
  published SHA-256 checksum, and a **[VirusTotal report](https://www.virustotal.com/gui/file/24957fa0fe91a4505ea9a9d999b5190f7e074288d4aba7b6e42f320e9fab7c32)**.
- **Transparent and read-only:** No login, no uploads, no telemetry, and no auto-updater. Fetches
  only public numeric price JSON over HTTPS `GET` and writes a static
  `Interface\AddOns\auxForever_AppData\prices.lua` table (never touches `WTF` or `SavedVariables`).
  Includes built-in buttons to inspect the last HTTP request, open `prices.lua`, or open Windows
  Resource Monitor.
- **Installs nothing in Windows by default:** Portable ~102 KB Windows utility defaulting to
  **System Tray (Hourly)** (exits cleanly with **Quit App**), with an optional opt-in **Start
  minimized in tray with Windows** checkbox (confirmation popup + 1-click removal), **Manual Only**,
  an explicitly confirmed opt-in **Windows Task** option, and a readable 30-line
  [PowerShell script](https://github.com/TylerHampton/aux-forever-companion/blob/main/scripts/update-prices.ps1)
  if you prefer not to run any executable. *(Unsigned open-source binary: if Windows SmartScreen
  prompts on first launch, check the SHA-256 hash and GitHub Build Attestation or use the
  PowerShell option.)*

## Credit and license

aux was created by [shirsig](https://github.com/shirsig) (Simon), who gave permission for this
version: "as far as I'm concerned you can feel free to use it, work on it and distribute it in any
way you please." auxForever is made by Tyler. Source code:
[TylerHampton/aux-forever](https://github.com/TylerHampton/aux-forever).
