# Roadmap and versions

Set by Tyler on 2026-10-04. Version numbers are `0.MINOR.PATCH`, written `forever-0.2.1` in the
TOC. Every release gets an entry in `docs/changelog.md`. Numbering (Tyler, 2026-10-09): a bug fix
raises the fourth number (0.6 -> 0.6.0.1 -> 0.6.0.2); a bigger update within the same version
raises the third (0.6.1); new features are the next minor version (0.7).

0.8 was released on 2026-11-08 (tag `v0.8`).

## After 0.8: the plan for the next versions (Tyler, 2026-11-08: "go with your version plan")

From the player feedback logged on 2026-11-08 (FB-024 to FB-034, `docs/feedback.md`):

- **0.8.1 (released 2026-11-09, PR #39):** the two bug fixes first built as 0.8.0.1: an exact search for a cloak
  finds nothing (FB-024, GregoryWW); opening aux moves the Professions window to the right (FB-034,
  Chawitsch). Plus profit or loss on the profession window's Materials line (FB-026,
  deep_structure; Tyler, 2026-11-08, reverses FB-007's "cost only, no profit"; option A of the
  mockup). The profit line was built while 0.8.0.1 was in testing, so the two ship together as
  0.8.1 (Claude's proposal, 2026-11-08; Tyler can keep 0.8.0.1 separate instead).
- **0.8.2 (speed and small things; building 2026-11-09, Tyler: "let's fix all these issues"):** a search with a tooltip word reads every auction and takes
  minutes (FB-025, RushJet1); the full scan takes 5+ minutes (FB-027) and the Sniper 30+ seconds
  from its sound to the purchase (FB-028, both user_ayzkr6rhvrlna3ya), measure first; a hint in
  the tooltip that Shift shows the whole stack (FB-033, Chawitsch); a "Usually" switch for tooltips
  (FB-035, deep_structure). Proposed 2026-11-09, Tyler to confirm: the Sniper calling a flat market
  a deal because the usual price lags after launch (FB-036, Swiftwren), and "i cant scan today"
  (FB-037, deep_structure).
- **0.8.2.1 (released 2026-11-16, PR #42):** fixes and speed from the outside review of the code
  (`docs/reviews/2026-11-10-outside-review.md`): the Sniper losing its deals after an unanswered
  round, partly arrived item lists, a faster Full scan read, forgetting prices not seen for 90
  days, the gamepad handed back in a fight, big searches folding auctions per price, one-click
  buying, and copper on gear.
- **0.8.2.2 (released 2026-11-20, PR #43):** buying fixes (start at 1 on Search, quarter-second rest after
  buying, optional Confirm before buying for trade goods and gear), faster Sniper and Live (skip
  grays, 1 s Sniper pause, 2 s Live), `/aux post bid on`, gamepad item comparison (PR #41, nokkty),
  and Full scan cooldown/no-answer polish (PR #37, Dragoy).
- **0.9 (released 2026-11-22):** Narrower Sniper (FB-055), Blizzard Options > AddOns settings
  panel and `/aux settings` (FB-057), buying keybinds (FB-063), Auto Full scan (FB-032),
  full-stack tooltips by default (FB-058), minimalist tooltips and UI trims, Professions cost line
  toggle (FB-061), right-click bag to sell default on (FB-062), default buy quantity 1 / Stack
  (FB-066), Fast green random-suffix search fix (FB-064), dungeon/tooltip hardening (FB-056), and
  the 2026-11-21 reliability foundation.
- **0.10 (released 2026-12-01, PR #48; promoted from 0.9.1):** optional **auxForever Companion
  `v1.0.0`** hourly price integration (`TylerHampton/aux-forever-companion`, System Tray default,
  opt-in Windows Task, PowerShell alternative, GitHub Attestation, `0/69` VirusTotal), crafting
  shopping list and opt-in alt inventory tracking including active AH listings (`FB-023`, `FB-070`),
  four bug fixes (`FB-065` Forever parent realm/ruleset SavedVariables & surnames + 32-bit overflow
  guard, `FB-076` recipe tooltip crafted-item bug, `FB-073` Blizzard UI 1% scale distortion, `FB-072`
  Waylaid Crate Apprentice Curiosities tooltip), Auctions tab `Total` column (`FB-077`), and keeping
  typed partial quantity after posting on the Post tab (`FB-071`).
- **0.10.0.1 (released 2026-12-02, PR #51) and Companion `v1.0.1` (PR #3):** granular scan-age
  timestamps (`<1m` to `>30d`) with 5-tier freshness colors and persisted `#seen` local timestamps,
  Auctions sold stack math fix (`FB-080`), Auctions `Gold in mail:` total (`FB-081`), Sniper empty
  table hover fix (`FB-082`), Sniper Alt-click shortcut (`FB-083`), and Companion App opt-in Start
  minimized in tray with Windows (`v1.0.1`).
- **0.10.1 (planned by Tyler 2026-11-23, 2026-11-29, and 2026-12-02; shifted from 0.9.2):** Sniper
  speedups and Companion App pre-filter/notice integration (`docs/sniper-research-pointblanksniper.md`),
  sleeker Posting Rules based on usual price (`FB-031`, floor/normal/ceiling, mockup first), the
  History pop-out window combining Ledger (`FB-069`) + 30-day Price History graphs (`FB-074`,
  `FB-030`; Option A mockup approved 2026-11-29), buy-all-in-tier commodity keybind (`FB-075`),
  configurable Live scan interval (`FB-084`), Waylaid Crate Merchant's Favor / Craftsman's Writs
  (`FB-059`, `FB-042`, `FB-020`, pending in-game screenshots + mockup), and BagPad Forever outreach
  (`FB-078`).
- **0.11 (final beta before 1.0, shifted from 0.10):** recipe profit list across known recipes
  (`FB-079`), Neutral AH (pending E2), Full scan / Sniper speed pass, and 1.0 readiness.

## 0.8: released 2026-11-08 (planned by Tyler, 2026-10-17)

Only these three (Tyler, 2026-10-20): gamepad support, Waylaid crates, gear versions.

- **Gamepad support** (built, testing): contributed by nokkty (GitHub issue #27, fork branch
  `gamepad-navigation`, built and tested in game by them on 0.7, 2026-10-13), not planned by
  Tyler, who chose to take it (2026-10-20). Brought onto 0.7.1.1 as 0.8 build 1. Details:
  `docs/gamepad.md`.
- **Waylaid crates** (built, 0.8 build 2; tooltip and Alt-click search, mockup options A and C)
  (FB-020, Harro22): the cheapest way to fill a crate from the auction house.
  Tyler: Forever has them, "We could plan that for 0.8." Needs first: what each crate asks for
  (a crate's tooltip, from Tyler) and whether the game says it in a form the addon can read.
  "Writs" still unknown.
- **Gear versions** (built, 0.8 build 3: prices, Post and Auctions per name; Tyler 2026-10-20: same
  name, same stats) (below, "After 0.6"), with what 0.7.1 build 3 showed (2026-10-17,
  `docs/forever-auction-house.md`, section 4): one name can have several versions (Ritual Belt of
  Arcane Protection under four suffix numbers, all 6s). aux's Auctions tab and Post tab compare
  with the exact version only; Blizzard's Sell window compares with every version together. The
  "Only one listed" seen in build 2 is most likely this (the other Ritual Bands of Spirit were
  other versions, and Tyler had just bought the 9s one), not a broken check: in build 3 the check
  counted the exact version right ("Tied with 4 others"). To decide for 0.8: compare with the
  exact version, every version of the same name, or show both (mockup first).

## 0.9: released 2026-11-22 (builds 1 to 4, all tested in game by Tyler)

- **Narrower Sniper** (FB-055, build 4): slim Watch bar (Option A) with quick chips (All, Trade
  Goods, Consumables, Recipes), More... menu with Forever Categories + pinned Search Favorites, and
  minimum Quality picker, restarting immediately on mid-round scope switch (Trade Goods verified at
  491 items in 0.1s to 0.2s in game).
- **Settings outside the auction house** (FB-057, LLanwrst and jebbush, build 3): registered an
  `auxForever` panel in Blizzard's Options > AddOns (`Settings.RegisterCanvasLayoutCategory`,
  confirmed Seen on Forever) synced with the auction house Settings popup, added `/aux settings`
  and Clear post prices / Clear item cache buttons with confirmation, and listed `/aux settings` in
  `/aux` help.
- **Buying, confirming and declining keybinds** (FB-063, khorrs, build 2): added `Bindings.xml`
  (full game restart on first install) for Buy, Confirm, Cancel/Decline, and Buy or confirm on the
  active Search or Sniper buy bar through WoW's Options > Keybindings > auxForever.
- **Settings, tooltips, and QoL (builds 2 to 4):**
  - Full-stack tooltip prices by default with Shift for 1 item, plus `/aux tooltip stack` (FB-058,
    jebbush; build 2, minimalist Option B in build 3).
  - Removed `seen` and `for N` from tooltips, aligned Professions crafting hover tooltips,
    left-anchored right-column Settings tooltips, and trimmed UI wording (T1 to T6, builds 3 & 4).
  - Auto Full scan toggle on AH open + `/aux auto scan` (FB-032, Chawitsch; build 2).
  - Toggle to hide the Professions window Materials / profit line + `/aux crafting cost`, on by
    default (FB-061, LLanwrst; build 2).
  - Right-click bag item to sell from any tab + `/aux right click post`, on by default (FB-062,
    rokstar8872, deep_structure, bubbledn42; build 2, default on build 3).
  - Default buy quantity (`1` or `Stack`, default `1`) under Settings > Buying + `/aux buy quantity`
    (FB-066, user_ivpyccljovcjne72; build 4).
- **Bug fixes and reliability foundation (builds 1, 2, 4):**
  - Fast tooltip-word search fix for generic green random-suffix gear with `Equip:` stats (FB-064,
    RushJet1; build 4).
  - Dungeon / tooltip error hardening against secret values and conjured items (FB-056,
    user_kc0ds7pqedmptpep; build 1).
  - Sniper multi-version K^2 fix, Search split gear-ending rows fix, Sniper bought confirmation fix,
    synchronous Buy/Post/Cancel events, throttle-freeze timeouts, timeout-safe refreshes, scan
    priority coordinator, unified Post state machine, S-09 trade-good receipt cleanup, crate
    Equip/proc caching fix, and 7 missing tooltip stack-count getters.

## 0.10: active (milestone release; build 1 awaiting in-game testing)

Promoted from `0.9.1` to `0.10` on 2026-11-30 (Tyler) to mark the Companion App integration milestone.

- **Companion App integration (optional, built 2026-11-30):** paired with the standalone open-source
  `TylerHampton/aux-forever-companion` repo (hourly Blizzard Battle.net API publisher across US, EU,
  KR, and TW on an orphan `data` branch + zero-background 87 KB Windows `.exe` + ~30-line PowerShell
  option). `auxForever` auto-detects `auxForever_AppData\prices.lua` (`AUX_COMPANION_DATA`) matched
  to `Region-Ruleset` + Faction, supplies plain-item market and 14-day usual prices right on login,
  keeps random-suffix gear and newer in-game scans on local data, leaves Full Scan available as a
  fallback while skipping redundant Auto Full scans when companion data is fresh (< 3 hours), and
  adds **Settings > General > Companion App prices** + `/aux companion [on|off]`.
- **Shopping list for crafting** (FB-023, Kortan): pick a recipe, type how many to craft, see what
  is still needed (bags counted, bank/AH/mail once opened) and where each material is cheaper,
  auction house or vendor, then buy down the list. One recipe at a time.
- **What your other characters hold** (FB-023, Kortan; FB-070, deep_structure): opt-in per-character
  tracking (off by default) recording bags, bank (once opened), active AH listings
  (`OWNED_AUCTIONS_UPDATED`), and mail (once opened); the shopping list and tooltips count them when
  enabled (`bags, bank, AH, mail`).
- **Parent realm / ruleset SavedVariables key & Forever surnames fix (`FB-065`, marcus4555):**
  Forever returns `""` from `GetRealmName()` (E12 `[Seen]`, 2026-11-25) and previously rotated
  backend subrealms under one shared region + ruleset auction house. Saved data is now keyed by
  `Region-Ruleset` (`US-Normal`, `US-PvP`, `US-RP`, `US-RPPvP`, `US-Hardcore`) using
  `GetCurrentRegionName()` / `C_CVar.GetCVar("Portal")` + `C_GameRules.IsGameRuleActive(...)`,
  character keys include Forever surnames (`CHARACTERNAME_SURNAME_SEPARATOR`), and a safe one-time
  migration merges prior subrealm + blank-realm history points, post prices, searches, settings, and
  inventory without touching other rulesets.
- **Recipe item tooltip fix (`FB-076`, reebs071):** `tooltip_link` in `core/tooltip.lua` now prefers
  `data.guid` before `data.hyperlink` and validates any resolved link against `data.id`, so recipe
  tooltips price the recipe item itself instead of its nested crafted item.
- **Blizzard UI full-scale off-screen parking (`FB-073`, user_dukecs8kvla8mj40 & marstech1):**
  leaves `AuctionHouseFrame` at full scale and parks it off-screen (`x = -20000`) via panel and
  `SetPoint` hooks (zero per-frame `OnUpdate` cost) instead of shrinking to 1% scale, fixing warped
  Blizzard UI tabs, UI skins (EllesmereUI), and TSM's AH tab.
- **Waylaid Crate tooltip fix (`FB-072`, sarrathsilentstrider):** strips Forever's named color tags
  (`|cnIQ1:`), stops early bag hovers from locking a Waylaid Crate to non-crate for the session, and
  falls back to rendered tooltip lines when `data.lines` omits the Use description.
- **Auctions tab `Total` column (`FB-077`, ThePurplePhoenixx):** sortable `Total` column
  (`qty x price per item`) right next to `Your price (per item)`.
- **Post tab partial quantity persistence (`FB-071`, user_xfnva6wai40ziruy):** posting part of a
  stack keeps the player's typed quantity (clamped to remaining stock) instead of resetting back to
  Max after every post.

## 0.10.1: planned (previously 0.9.2; Tyler, 2026-11-23, 2026-11-29, and 2026-11-30)

- **Posting rules based on usual price, like TSM** (FB-031, user_yt0k9lezehn1ukm993387): design a
  sleeker way to handle floor, normal, and ceiling posting rules on the Post tab (mockup first;
  deferred by Tyler on 2026-11-23). Informed by TSM 4.15 research (`docs/tsm-research-4.15.md`):
  render a live price ladder inside the Post tab's existing listings table (highlighted "Your post"
  row + inline `Floor`, `Normal`, and `Ceiling` markers, click any listing to override) plus an
  optional Bag Post Scan queue, with zero Groups or formula syntax.
- **History pop-out window: Ledger + 30-day Price History graphs** (`FB-069`, slobbylimulator6900;
  `FB-074`, user_ocz0x8hzb0rkl7me; `FB-030`, user_yt0k9lezehn1ukm993387; approved Option A mockup
  `docs/mockups/history-popout-2026-11-29.html`, Tyler 2026-11-29):
  - Movable floating pop-out opened from a **History** button next to the top-right Settings gear
    and via `/aux history` anywhere in the world. Always opens to **Ledger** first, with **Price
    History** as the second sub-tab.
  - **Ledger (`FB-069`):** clean layout (3 summary cards for Earned, Spent, Net Cash Flow + Trades /
    By Item table; no Ledger chart). Records auction buys and sales automatically (on by default,
    180-day auto-trim) plus an expired/cancelled count per item and `Smart Avg Buy`, with an opt-in
    **Your Avg Buy** switch under Settings > Tooltip Lines (off by default). Clicking any row jumps
    to that item's Price History chart. Depends on `FB-065` and Experiment E1/E4 mail formats
    (mailbox edge cases documented in `docs/tsm-research-4.15.md` Section 7.4).
  - **Price History (`FB-074`, `FB-030`):** 30 days of daily price history by default (once Full
    Scan SavedVariables memory impact is checked), daily Market Price chart (verify
    `Frame:CreateLine()` on Forever with bar-texture fallback), toggleable Usual and Your Avg Buy
    reference lines, bottom Supply bars from existing daily `units`, and a **Follow selection**
    toggle so players can pin an item when comparing.
- **Auctions tab polish (from TSM 4.15 research):** flag your lowest auctions that can be cancelled
  and reposted significantly higher ("Underpriced"), plus an optional guard against cancelling
  auctions that already have bids.
- **Buy-all-in-tier commodity keybind (`FB-075`, larilille):** optional keybind to buy all units at
  the selected/cheapest commodity price tier without typing the quantity.
- **Waylaid Crate Merchant's Favor & silver reward + Craftsman's Writs** (`FB-059`,
  sarrathsilentstrider; `FB-042`, user_tdsvrjvpe8rufw54; `FB-020`, Harro22): waiting on in-game
  turn-in screenshots and tooltip mockups.
- **Candidate (not decided by Tyler):** a controller button to search (`FB-053`; first an
  experiment: can an addon bind the triggers), and a sortable Recipe Profit list (`FB-079`).

## 0.11: final beta (previously 0.10; deep performance, polish, and 1.0 readiness)

- **Granular scan-age timestamps and cleaner tooltip presentation (Tyler, 2026-11-21):** replace
  coarse day-only scan ages (`today`, `3d`, `9d`) with finer intervals (such as minutes and hours
  from the real scan timestamp), optional active supply count (`record.units`, like TSM 4.15's
  `DBNumAuctions`), and a cleaner visual presentation in tooltips (mockup first).
- **Full scan speed and memory pass:** direct history serializer/parser replacing generic
  `persistence.read`/`write` on the hot path, skip per-auction `process_price` during Full scans,
  skip `GetReplicateItemLink` on non-gear, share the sorted price array with Sniper, and test
  `SendSellSearchQuery` (Experiment E9) to skip browse queries on known gear lists.
- **Zero-cost idle UI and combat/background cleanup:** dirty-flag Search results summary and cached
  `GetSelection()`, dirty-flag Post validation and skip bag tooltip scans when the AH is open,
  skip empty midnight rollovers in `core/history.lua`, table-chain `libs/package.lua` `__index`,
  unregister `GLOBAL_MOUSE_DOWN` on hidden popups, bucket event dispatch in `control.lua`, cache
  gamepad popup lookup, and compact the 30,000-entry SavedVariables item cache.
- **Remaining Tier 2 polish fixes:** vendor scan `hasExtendedCost`/0c guard, `gui/listing.lua` stale
  rows on shortened scrolled lists, `gui/core.lua` unfocused right-click `block_focus`, `color.lua`
  `|cFF` alpha byte, slash commands refreshing Settings, tab lookup by name instead of index,
  Auctions tab `"Sold, money in the mail"` text, optional gold/percent threshold for "Confirm
  before buying" (from TSM 4.15 research), and splitting the monolithic `tests/load_test.lua`.
- **Sniper speed & workflow pass (from Point Blank Sniper research, 2026-11-23,
  `docs/sniper-research-pointblanksniper.md`):** Price-Cap Early-Stop mode (whole-AH sniping under
  a price cap in ~1 to 5s once E11a confirms ascending browse prices), streaming page-by-page
  browse checks (pending E11b), `SearchForItemKeys` 100-item batch sniping for Search Favorites
  (pending E10), opt-in "Stop & select on first deal" for 1-hotkey buying with `FB-063`, sorting
  gear searches by `Buyout` (4) instead of `Price` (0), and "New" deal row highlights.
- **Neutral auction house support (Booty Bay, Gadgetzan, Everlook; Tyler, 2026-11-23):** detect
  when the player is at a neutral goblin auctioneer (pending Experiment E2 in-game check of the
  `"npc"` unit token and zone; `C_AuctionHouse` has no neutral/cut API, `GetAuctionHouseDepositRate`
  does not exist on Forever **[Code]**, and TSM 4.15.9 has zero neutral AH support **[Outside]**),
  keep neutral scans out of faction price history (separate neutral history or skip recording),
  separate remembered Post prices, and use the neutral 15% cut in the Post receipt and Sniper
  profit math (once E2 confirms 15% in game).
- **Settle remaining Forever AH unknowns** (E1: exact 5% cut and sale mail delay; E2: neutral
  auction house listings, 15% cut, and `"npc"` detection; E4: expired auction deposit; E9:
  `SendSellSearchQuery` suffixed gear; E10: `SearchForItemKeys`; E11: browse price order and
  mid-browse search; E13: `C_EncodingUtil`).

## 1.0: exit beta (agreed with Tyler 2026-11-21)

- Bug fixes only from 0.11 testing, update `.github/workflows/release.yml` and
  `.github/scripts/curseforge.sh` from prerelease/beta to full release, refresh CurseForge page
  copy and screenshots, and ship 1.0.

## Future ideas (post-1.0 / outside auxForever)

- **auxForever Companion App follow-ups (`TylerHampton/aux-forever-companion`):** v1 shipped into
  `0.10` with hourly US/EU/KR/TW Battle.net snapshots, a zero-background Windows Task Scheduler app,
  and a plain-text PowerShell option. Future signing and polish: Microsoft Store MSIX ($0, zero
  SmartScreen warning) and/or SignPath Foundation open-source code signing ($0), macOS/Linux
  builds, and optional local SavedVariables backup.
- **Best items to farm / GoldScout-style companion addon** (FB-060, XtreamCoder; Tyler, 2026-11-20:
  do not build into auxForever, keep in mind for a potential separate addon later with `auxForever`
  as an optional dependency reading prices through `AuxForeverAPI`).

## After 0.6: candidates for the next version (none decided)

0.6 and 0.6.0.1 were released on 2026-10-09, 0.6.0.2 on 2026-10-10 (`docs/changelog.md`). Carried over or raised since:

- **0.6.1** (released 2026-10-11): weapon slots in Search (FB-010) and the fixes of the Classic
  code audit (`docs/audit-classic-code.md`). Named 0.6.1 by Tyler instead of a 0.6.0.3 bug fix.

- **Sniper:** the hold on a selected deal and a clear outcome for each buy in a fast market (from
  0.5, still open); a rule for items with a single listing (Tyler to decide, `docs/status.md`).
- **Auctions tab:** the starting bid of your own auctions, if `GetOwnedAuctionInfo` gives it
  (unverified).
- **New theme tweaks** from Tyler (screenshots promised).
- **Three ways to see the auction house by 1.0** (Tyler, 2026-10-09): Blizzard's (the Blizzard UI
  button), Classic (the 0.5 look) and New (webster's). Two of the three are in 0.6.
- **Gear versions on the Post tab** (found by Tyler, 2026-10-10, 0.6.0.2 build 4): gear with
  random endings ("Merc Sword of the Eagle", "of Strength") is one item on the Post tab, and its
  listings stop after the first version found, so a sword is priced against another version
  (11s for Eagle while Strength sells at 60s). To work out first: which version each bag item is
  (its link), how to read one version's listings (build 3's search by the bag item's key found
  nothing; Blizzard uses `SendSellSearchQuery` for gear), and how the bag list and table should
  name versions (a visual change: mockup first).
- **0.7 build 1 (in progress, 2026-10-13):** a public price API for other addons (FB-012,
  `AuxForeverAPI`) and the Req and iLvl columns (FB-013). Tyler asked for both at once.
- Whatever players report on 0.6 (`docs/feedback.md`, from FB-010).


## 0.4.1: performance first, then common-sense UX (released 2026-10-05)

0.4 was released on 2026-10-05. Tyler: 0.4.1 is mainly performance, partly UX/UI common-sense
changes; no new features (those are written down for 0.5). A bad bug (spends money wrongly,
errors over and over, a tab that does not work) gets its own hotfix release at once; everything
else is batched, about a week of real use.

1. Confirm in game what never was (`TESTING.md`, Current build): the recipe cost line in the bottom
   bar, buying from the Sniper, posting from the reagent bag, suffix names on fast rows, the
   Auctions tab cancel flow, the Bids tab, a full scan, posting gear with a bid, Filter Builder
   dropdowns, Shift-click on a recipe.
2. Feedback from the two testers (Darkhorse, Hotpocket), on recipe search and the Auctions tab.
3. Performance:
   - Done: Simon's login walk over item numbers 1 to 30000 (`fetch_item_data`) skips numbers the
     game says are no item and pauses every 500 numbers; `/aux memory` says how far it is.
   - Done: `core/crafting.lua` removed (Classic profession frames only; on by default, did nothing
     on Forever) with its `/aux crafting cost` setting.
   - Done: the per-frame audit. Every `OnUpdate` and thread was read. Fixed: Saved Searches checked
     the Alt key every frame, the Bids tab set its buttons every frame, quick menu rows set the
     pin's alpha every frame. The buy bar was already at ten times a second in 0.4 and only while
     a row is selected; left as is.
   - To do: `/aux memory` at Sniper round 10 and round 40 (after a cleanup should match).
4. Housekeeping, done: tests run once per change on GitHub (a pull request from this repository
   reuses the branch's run; the duplicate was cancelled while queued at the 0.4 merge and GitHub
   mailed it as a failure).
5. UX/UI common sense. Tyler picked (2026-10-05): prices without zero parts ("7s", not "7s 00c")
   and sold Sniper deals at the bottom; both done. Not picked for now: a dash instead of "?" in
   the Sniper's Usual column, and "?" in the Search tab's Seller column.

## After 0.5: candidates for 0.5.1 and 0.6 (superseded by After 0.6)

0.5 was released on 2026-10-07 (`docs/changelog.md`). Not built in 0.5, carried over:

- **Sniper rework (0.6):** the hold on a selected deal (released by itself after a purchase, after
  a while, or when the mouse leaves the window?), and an obvious outcome for each buy in a fast
  market. Tyler's notes in the 0.5 section below. Claude suggested on 2026-10-07 to leave it for
  after 0.5; Tyler did not decide.
- **Auctions tab:** the starting bid of your own auctions, if `GetOwnedAuctionInfo` gives it
  (unverified).
- **Redesign (0.6 or later):** with Tyler's designer friend; not in the repository yet.
- **0.5.1 material** (fixes and small things only): the loose ends in `docs/status.md`, "Open after
  0.5", and whatever players report on 0.5 (`docs/feedback.md`, from FB-008).

## 0.5: notes for planning, built and released 2026-10-07 (from Tyler's 0.4.1 testing)

- No 0.4.2 (Tyler, 2026-10-07): fixes and small things found after 0.4.1 go into 0.5, unless one
  is bad enough for a hotfix. Player feedback planned or proposed for 0.5: `docs/feedback.md`
  (index), so far FB-001, FB-002, FB-003, FB-006 (planned), FB-007 (planned, design decided).
- Consistent clicks (Tyler, 2026-10-07: predictable clicks "across all of the different
  modules"): click map, findings and proposed standard in `docs/clicks.md`. Includes FB-002
  (right-click from the bags). Tyler approves the standard before it is built.
- Better price data (decided by Tyler, 2026-10-07: "I do want you to make changes to the data and
  make it better"): a market price per day that one cheap auction cannot set, recent days counting
  more, the age of a price shown. Plan, cost, risks and tests: `docs/price-data.md`, "Plan for
  0.5". Build it first: the recipe cost (FB-007), the Sniper and the Post tab rest on it.

- Redesign (Tyler, told to Darkhorse on 2026-10-07): Tyler and a UI designer friend are working on
  "a massive .5-.6 update". The friend has "a whole design concept laid out"; prototypes to be
  shown to testers. Tyler: "quite transformative, it's geared toward TSM users", "more visually
  simple", "It's too confusing rn". Direction decided by Tyler on 2026-10-07: it follows TSM and
  the original aux, not Blizzard's auction house or Auctionator ("This should much more closely
  resemble TSM and the original aux like it already does"; a request for the opposite was rejected,
  `docs/feedback.md` FB-004). Player feedback that bears on it: FB-001 to FB-005. Not yet in the
  repository; mockup before building, as for every visual change.

- Sniper rework ("a big work in progress"): Tyler is unsure about the hold until the selected deal
  is clicked again; consider releasing it by itself (after a purchase, after a while, when the
  mouse leaves the window). Buying in a fast market: hard to tell whether you got the item while
  others snipe it too; make the outcome of each click obvious.
- Auctions tab: show the starting bid of your own auctions, if the game gives it (unverified).

## 0.3.x: fixes after 0.3 (done)

0.3 was released on 2026-10-05. 0.3.x is bug fixes, speed and other small things that come up,
no new features (Tyler, 2026-10-05). To confirm in game: buying from the Sniper, posting from the
reagent bag, suffix names on fast mode rows (`docs/testing-history.md` section 15).

## 0.4: selling tools (released 2026-10-05)

Tyler chose selling tools (other candidates, not chosen for now: price history from Sniper rounds,
a price history chart, crafting profit). Searching and buying are strong since 0.3; the Auctions
tab is still a list with Cancel.

Decisions (Tyler, 2026-10-05):
- Auctions tab shows, for each of your auctions, the lowest price of other sellers and a status:
  lowest, tied, undercut by how much, sold.
- Undercut (someone else lower) is red and goes through "Cancel undercut". Tied (someone else at
  your price; on Forever the newest listing at a price sells first) is amber, shown but not
  cancelled.
- Cancelled items come back by mail on Forever (Tyler), so reposting is: cancel at the auction
  house, collect the mail, post again (the Post tab already starts at the lowest price).
- Every cancel and every post needs its own click (Blizzard marks CancelAuction, PostItem and
  PostCommodity as restricted), so Cancel undercut steps through one auction per click.
- Posting several items: after posting an item, the Post tab selects the next item in the list
  (no separate queue mode).

Facts to check while building: the cost of cancelling on Forever (`GetCancelCost`, likely the
deposit), and how fast the per-item checks are for a typical number of auctions (about 0.5s per
item, measured for searches).

Recipe search (added by Tyler 2026-10-05 after two guild testers asked for it; retail and
Auctionator users expect it): Shift-click or Alt-click a recipe in the profession window while aux is
open, and the Search tab searches the item it makes and every material, as one search with one exact
query per item ("linen bag/exact;bolt of linen cloth/exact;..."). Facts from Blizzard's Forever code:
- Forever uses the modern profession window (Blizzard_Professions), not Classic's TradeSkillFrame.
  aux's `core/crafting.lua` hooks only the Classic frames, so its material cost label and its
  right-click search on materials never run on Forever.
- The recipe list passes a click to `HandleModifiedItemClick(C_TradeSkillUI.GetRecipeLink(id))`,
  which aux already hooks for items; recipe links are not item links, so they are ignored today.
- `C_TradeSkillUI.GetRecipeSchematic(recipeID, false)` gives `outputItemID` and
  `reagentSlotSchematics` (each with its `reagents` item IDs and `quantityRequired`).
To check in game: the recipe link format (likely `enchant:` plus the recipe ID), whether Shift-click
also tracks the recipe (Blizzard does that when the click is not taken), and whether links from
other players' recipes in chat work too.

Recommended design (Claude, 2026-10-05, waiting for Tyler; mockup board "Recipe" in the 0.4
canvas): no Recipes tab and no copy of the player's recipes. A "Search in aux" button on the
profession window's recipe panel, shown only while aux is open at the auction house, plus
Shift-click or Alt-click on a recipe in the list. Either one reads that one recipe
(`GetRecipeSchematic`) at the moment of the click and runs one Search tab search for the item and
its materials; a line above the results adds up materials, sale price after the cut, and profit.
Nothing runs or is stored until the click. In Blizzard's Forever code the only built-in link from
the profession window to the auction house is a gamepad-only "search the auction house" for a
single reagent; the "search every ingredient" Hotpocket knows from retail is, as far as we know,
from Auctionator (not confirmed).

Found in Blizzard's Forever code (2026-10-05): Shift-click on a recipe is also "track recipe"
(`RECIPEWATCHTOGGLE`, default Shift) whenever the click is not taken by chat, and aux's hook cannot
take it, so Shift-click would search and track at once. Use Alt-click and the button instead.
The selected recipe is `ProfessionsFrame.CraftingPage.SchematicForm:GetRecipeInfo()`.
Waiting for Tyler's in-game check of the recipe link and `GetRecipeSchematic` (two /run lines).

Performance work planned with 0.4 (Tyler: performance matters most; change Simon's code where it
makes sense):
- Item tooltips anywhere in the game build a hidden tooltip on every hover to decide whether the
  item can be auctioned (`info.auctionable(info.tooltip(...))` in `core/tooltip.lua`): cache it per
  item.
- The Post tab re-reads its price boxes and asks the game for the deposit every frame while open
  (`validate_parameters`, `deposit_amount`): only when something changed.
- The buy bar sets its texts every frame while a row is selected: only on change.
- Price history unpacks and repacks an item's saved text for every auction a scan sees
  (`history.process_auction`): keep records unpacked in memory and save once.
Not worth changing: the idle thread loop in `control.lua` (an empty table per frame), the event
dispatch (about 30 listeners per event), the module system's lookups (rewriting all of aux to
locals would be churn with no measurable gain at these call rates).

Order: Auctions tab (mockup approved by Tyler 2026-10-05:
https://claude.ai/artifact/A6L3eNDURLpJUMBd1aVucY), the Post tab jump, recipe search.

## 0.2.x: everything that is there works (done)

The goal of the 0.2 line is that every feature in the addon works without issues: no new
features, only bug fixes and speed. A 0.2.x goes to CurseForge once the filters work well in
Tyler's test runs (`docs/test-scenario-0.2.md`).

Open for 0.2.x:

- Blizzard UI button unreliable (fix in 0.2.1, needs confirming in game).
- Anything found in the test scenario.
- Speed of broad searches where it can be improved without new features (Forever answers one
  item per request, so a search over hundreds of items takes minutes; the big speedup is 0.3).
- Still not tried in game: Auctions tab cancel, Bids tab, full scan, posting gear with a bid.

## 0.3: fast mode and sniper (planning, 2026-10-04)

### What the game gives us (Blizzard's API documentation)

- **Item list** (`GetBrowseResults`, 0.1s for 335 items; the whole auction house, 7718 items, in
  8.5s and 16 requests): per item
  only the item, how many are for sale (`totalQuantity`), the lowest price (`minPrice`) and
  whether some are yours. No bids, sellers, time left or individual auctions.
- **One item's auctions** (`SendSearchQuery` per item): everything, but Blizzard's request limit
  allows about one every 0.4s. This is what full mode does for every item.
- **Full scan** (`ReplicateItems`, once per 15 minutes): every auction with price and seller,
  but no auction IDs, so nothing can be bought from it directly.

### Fast mode

- A search that only reads the item list: one row per item with Lvl, Item, For sale, Lowest
  price (each) and % of usual. Seconds instead of minutes for broad searches.
- Selecting a row loads that item's auctions (one request, about half a second) into the buy bar,
  which buys exactly as today and keeps its price guarantee.
- Conditions that need more than the list (bid, seller, time left, tooltip text) cannot be
  checked on the list. Proposal: they are checked when an item is opened, and the Filter Builder
  marks them; or a search that uses them runs in full mode. To be decided.
- Lightweight: no new saved data; the list is what the game already sends.

### Sniper

- Goes through the whole auction house's item list again and again and lists items whose lowest
  price is a good margin under their usual price, newest finds on top, with a sound when one
  appears. Selecting one loads its auctions into the buy bar as above.
- A deal: lowest price at most X% of usual and at least Y profit. Items with too little price
  history are skipped, so a thin "usual price" does not fake deals.
- How often it can go round depends on how long the whole list takes on Forever: to be measured
  first (a debug command that times an item list of everything, without opening items).
- The full scan stays separate: it feeds price history, which is what makes deals trustworthy.

### Decisions (Tyler, 2026-10-04)

- Fast mode is automatic: searches over many items use the item list; a search for one exact
  item stays full. A small Fast / Full switch can force full.
- The Sniper gets its own top tab (Search, Sniper, Post, Auctions, Bids).
- Default deal rule, chosen by Claude for a full release rather than the beta economy (Tyler left
  the call to Claude; TSM players' sniper setups combine "below vendor price" with "a share of the
  market price, never below vendor price"; the exact TSM defaults could not be checked):
  - always a deal: lowest price below what a vendor pays (a sure profit, no history needed);
  - otherwise a deal when the lowest price is at most 60% of the usual price, the profit after the
    auction house cut is at least 5s, and the usual price rests on at least 3 days of history;
  - the usual price used here is never below the vendor price.
  Players can change the percentage and the minimum profit. A percentage scales from level 20 to
  60 on its own; the 5s floor only hides trivial finds.

### Built (2026-10-04, first build for testing)

- Fast mode as planned. Rows from the item list are not price history (the list's lowest price may
  be a bid); opened items are. Conditions the list cannot check (seller, time left, bid, tooltip
  text) make a search full, and the summary line says so (Tyler's choice).
- Live mode kept as Simon's real time mode, made visible (Tyler: "make it work how it sounds"):
  a round, then a 5 second countdown on the Live button, "Paused" only when paused, held while on
  another tab.
- Sniper: only while its tab is open (Tyler's choice). An item that looks like a deal on the list
  is opened once to check its real auctions, so a bid shown as the lowest price never makes a
  false deal. The minimum profit also applies to below-vendor deals, so 1 copper finds are hidden.
  Known limit: profit is per item, so cheap trade goods (Wool Cloth 2s, usual 6s) rarely pass 5s
  even when buying 80 would be worth it. To revisit after testing.
- Fast mode and the Sniper were delivered together in one zip (Tyler's choice).

### Order

1. Measure the whole-auction-house item list (time, number of items, number of requests).
   Done (Tyler, 2026-10-04, `/aux debug list`): 7718 items in 8.5s, 16 requests (the game sends
   the list in pages of about 500). Reading every item's auctions instead would take about 75
   minutes at 0.58s per item. One sniper round is therefore about 8.5s. Not yet known: whether
   it changes at busy times, and whether the server objects to rounds back to back for a long time.
2. Mockups for fast mode and the sniper, then build fast mode (the sniper is built on it).
3. Sniper.

Every visible change gets a mockup first.
