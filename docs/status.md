# Status

Last updated 2026-12-21 (`0.10.1`, `0.10.0.2`, and Companion `v1.0.3` released on upstream `main`, merged into the Upgrades branch `search-upgrade-support`).

Keep this file short: where things stand, the next step, open questions. When a version is
released, move its notes to `docs/status-history.md` (everything before 2026-11-20 and 0.9's
build-by-build log are there).

## Start here (next session)

**Released (`auxForever v0.10.1` on 2026-12-09 on `main`, tag `v0.10.1`):**
- **History Pop-Out (`FB-069`, `FB-074`, `FB-030`):** Built against approved Option A mockup (`docs/mockups/history-popout-2026-11-29.html`): `core/ledger.lua`, `gui/history_frame.lua`, `core/history.lua` (30-day storage, 14-day Usual math preserved, read-only `daily_series`), top-bar **History** button + `/aux history [item]`, opt-in **Your Avg Buy** tooltip line, instant AH buy/cancel + mailbox sale/buy/expired/cancelled capture, `/aux clear ledger` + `/aux memory detail`, `listing.lua` header row re-anchoring and cell padding, and opaque pop-out backdrop.
- **In-game and automated verification (2026-12-09, Tyler):** `6/6` passed in game (`build 1` Step 1 + `build 2` Steps 2 to 6); automated suite `1,832` checks in New & Classic + `60` fuzz runs, `luac` clean, `0` unknown globals. Requires a full game restart when upgrading from `0.10.0.2` or earlier.
- **`0.10.1` History probes settled `[Seen]` (Tyler, 2026-12-09):** `Frame:CreateLine()`, `SetStartPoint`, `SetThickness` all present (`CreateLine: true true true`); expired auction mails return `nil` from `GetInboxInvoiceInfo`, `0` money, and subjects like `"Auction expired: Waylaid Crate: Expert Curiosities (4)"`.
- **Engineering guard added to `AGENTS.md` (2026-12-09):** Inspect `Gethe/wow-ui-source` (`forever`) before touching Blizzard frames, UI globals, or event payloads; ban calling layout/popup globals; place `PortraitFrameTemplate` children above level 510.

**Released (`auxForever v0.10.0.2` on 2026-12-09 on `main`, PR #53 `c6ed72d`, Release run `48472638985`, tag `v0.10.0.2`, CurseForge Beta file `10182276`):**
- Passed `8/8` in-game checks across `build 1` and `build 2` (Tyler, 2026-12-09). Fixed `FB-092` bank tab taint (`StaticPopup` replaced with `aux.show_popup`, `UpdateUIPanelPositions` removed, coalesced bank scans), `FB-089` clean `Blizzard UI` switch + gold `auxForever` return button above `CloseButton`, `FB-085` Full scan throttle/retries/Cancel scan button, `FB-091` Sniper 3-day note & Companion check, `FB-086` opt-in `Usual price` tooltip line, `FB-088` opt-in `AH supply` tooltip line, `FB-087` `/aux price reset <item>`, and `FB-054` sortable container `Slots` column.

**Released (`auxForever Companion v1.0.3` on 2026-12-09 on `TylerHampton/aux-forever-companion` `main`, PR #9, Release run `48472591248`, tag `v1.0.3`):**
- `auxForeverCompanion.exe` (SHA-256 `518aa7d017382729598d854f936395145ad7fd7e5721be7530e29bfe4f2edd64`). Publishes optional `app_version` inside `data/index.json` (zero new network hosts, Manual Only still silent at startup) and shows an optional gold `Update vX.Y.Z` button in the title bar when a newer release exists. `11/11` Python tests, `21/21` C# tests, and Windows `.NET Framework 4.8` CI build passed.

**Released (`auxForever Companion v1.0.2` on 2026-12-08 on `TylerHampton/aux-forever-companion` `main`, PR #4 `fd7c71f`, Release run `48219768570`, tag `v1.0.2`):**
- Merged security hardening PR #4 (`fd7c71f`), enabled GitHub Actions SHA pinning
  (`sha_pinning_required = true`), and tagged/released `v1.0.2` (`auxForeverCompanion.exe` 105.5 KB,
  SHA-256 `5b544cea540d2ff20f0d460da9581dcbbabd52b66aed171fd66a6037134c0cb7`).

**Released (`0.10.0.1` on 2026-12-02 on `main`, PR #51 `308c965`, Release run `47033874275`, tag `v0.10.0.1`, CurseForge Beta file `9982589`):**
- **Granular scan-age timestamps & freshness colors:** `<1m`, `1m` to `59m`, `1h` to `23h`, `1d` /
  `14d 3h`, capped at `>30d`, using the 5-tier color palette (`<3h` blue, `3-9h` green, `9-24h`
  yellow, `24-48h` orange, `48h+` red, New and Classic looks) in item tooltips (`Value:` line),
  Professions **Materials** hover tooltips, and `/aux price`, plus persisted `#seen` Unix timestamps
  on local scans across `/reload` and midnight. `AuxForeverAPI` stays day-based for other addons.
- **Sold stack math fix (`FB-080`, jebbush):** `info.owned_record` no longer multiplies Blizzard's
  sold `"Incoming Amount:"` (`buyoutAmount` / `bidAmount`) by stack quantity; `Total` shows the real
  sale payout and `Your price (per item)` divides down cleanly. Bid-only sold auctions fall back to
  the winning bid.
- **Auctions tab `Gold in mail:` total (`FB-081`, jebbush):** Displays total gold across sold
  auctions cleanly in the top right of the Auctions header whenever sold auctions exist.
- **Sniper hidden-deals fix (`FB-082`, user_vtclfg65t6y8kk7p):** `mouse_on_moving_row` now pauses
  table redraws only when hovering an actual visible unpinned deal row, never on an empty table,
  headers, or blank space below rows.
- **Sniper Alt-click shortcut (`FB-083`, user_vtclfg65t6y8kk7p):** Alt-click (buy) and
  Alt-right-click (bid) on the active selected Sniper deal when `/aux action shortcuts` is enabled,
  matching Search, Auctions, and Bids.
- Tests: 1,766 checks passing in both New and Classic looks, 0 unknown globals, 200 random-player
  fuzz runs with 0 errors; 7/7 tested in-game checks passed (`TESTING.md`).

**CurseForge front page updated (2026-12-01):** Companion App banner (`docs/images/companion-banner.png`,
102 KB) and policy-compliant CurseForge copy (`docs/curseforge-description.md`) merged on `main`
(PR #49 `edd8299`, PR #50 `f79ec06`). Updated `docs/curseforge-description.md` bottom section for
Companion `v1.0.1` and SignPath wording (Tyler can paste whenever convenient).

**Earlier releases:** **0.10** on 2026-12-01 (`main` `7f02831`, tag `v0.10`, CurseForge Beta
`9962090`; Companion `v1.0.0` `96c8c97`, 0/69 clean VirusTotal), **0.9.0.1** on 2026-11-23 (`main`
`94100dd`, tag `v0.9.0.1`, CurseForge Beta `9771064`), and **0.9** on 2026-11-22 (`main` `4c4d3a9`,
tag `v0.9`, CurseForge Beta `9747981`).

**Next step (2026-12-09):**
- Start next feature branch from `main` for queued post-`0.10.1` work (optional CurseForge description page refresh for History Pop-Out whenever Tyler is ready):
  - **Posting rules based on usual price (`FB-031`):** sleeker floor/normal/ceiling UX (mockup first;
    visual price ladder notes in `docs/tsm-research-4.15.md`).
  - **Buy-all-in-tier commodity keybind (`FB-075`), Live scan interval (`FB-084`), Auctions polish,
    and Waylaid Crate Favor / Writs (`FB-059`, `FB-042`, `FB-020`, pending in-game turn-in screenshots
    + mockup).**
  - **Sniper speedups + Companion App `market` pre-filter (`E10` / `E11a` / `E11b` in
    `docs/sniper-research-pointblanksniper.md`).**
  - **BagPad Forever outreach (`FB-078`, zero code):** short message to `TheFerdinandGamer` with our
    `docs/api.md` `AuxForeverAPI` snippet.
  - **Parked for `0.11` (final beta before `1.0`):** Recipe profit list (`FB-079`), Neutral AH
    (pending E2), Full scan / Sniper speed pass, 1.0 readiness (`docs/roadmap.md`).

**TSM 4.15.9 & Desktop App research complete (2026-11-24, `docs/tsm-research-4.15.md`):**
- Studied all 9 active public `TradeSkillMaster` GitHub repos AND TSM 4.15.9's Forever addon
  internals (strictly research only; no TSM code, text, or assets copied into this repo).
- **Where auxForever is already ahead of TSM on Forever (`[Outside]`):** Sniper (TSM has no Bid
  Sniper on Forever and sleeps 30s between buyout passes), standalone Full Scan (TSM disables
  `ReplicateItems` on Forever), and planned Neutral AH (TSM has zero Neutral AH or 15% cut logic).

**Takeover complete (2026-11-20):** Gemini Neon is the primary engineer and Claude Code the
reviewer (`AGENTS.md`, "Roles"). H-012 in `docs/handoff.md` is closed. Claude-only tools are
retired: mockups are in `docs/mockups/`, the old test page's saved answers in
`docs/test-results/test-page-results.md`.

**Being built: the Upgrades tab** (branch `search-upgrade-support`, not released). `main` up to
0.8.2.1 merged into it on 2026-11-18, 0.8.2.2 build 4 (branch `claude/confident-bohr-vctz8g`) on
2026-11-20, 0.9.1 build 1 (branch `gemini/0.9.1`, with 0.9 and 0.9.0.1) on 2026-11-23, 0.9.1 build 2
(`gemini/0.9.1`) on 2026-11-30, and upstream `main` (`0.10.1`, `4aeca7e`) on 2026-12-21. Notes, newest last:

**2026-11-16, Claude, Upgrades tab plan** (branch `search-upgrade-support`, from `main` after
0.8.2): a new tab after Sniper that finds gear upgrades by spec stat weights. Plan, open decisions
and mockup link in `docs/upgrades.md`; nothing built. Experiments done (E12: `GetItemStats` on a link
works, also a results row's icon link; `C_TooltipInfo.GetItemKey` is blocked for addons. E13: no
talent trees, the player picks the spec). Mockup approved (Ben). Built: `core/stats.lua` (stats,
scores, worn item), with tests, not used by a screen yet; new file, so a full game restart. Stat
priorities of all 27 specs from Icy Veins' Forever pages (`docs/stat-priorities.md`), turned into
ranked weights (option A, Ben) in `core/weights.lua`, tested. E14 seen (stat names; Spell Power
under one name on a real item). The tab is built (`tabs/upgrades/`, tab 3; Post, Auctions and Bids
are now 4, 5 and 6), with tests, not tried in game: `TESTING.md`, "Upgrades tab, first build". A
row opens the item on the Search tab to buy it. Also built 2026-11-16: the weights editor (`tabs/upgrades/weights.lua`, own window, from Settings
and the tab) and a Per gold column. Next: Ben's in-game test (`TESTING.md`, steps 1 to 14).

**2026-11-17, Claude, buying on the Upgrades tab** (Ben: buy from the tab, mouse and gamepad, Y
buys a highlighted item). Built on `search-upgrade-support`: the buy bar sits under the Upgrades
table; a click reads that row's auctions and offers the cheapest at its real price; right-click
opens it on the Search tab; gamepad Y on a row reads its price, the next Y buys (the game buys only
inside a press). Tests in `tests/timing_test.lua` (slow auction house), checked to fail without
the change. No new file. Not tried in game: `TESTING.md`, steps 16 to 21. Next: Ben's in-game
test of steps 1 to 21.

**2026-11-17, Claude, endings on the Upgrades tab.** Ben's screenshot: every "of the ..." version
scored the same, because the link aux's tooltip gives for an item key has no ending. Now one
auction of each ending name is read after the item list and its link's stats are used (cached for
the session). Test in `tests/timing_test.lua`, checked to fail without the fix. No new file. Not
tried in game: `TESTING.md`, steps 22 and 23 (step 22 also confirms that a real auction's link
gives the ending's stats). Next: Ben's in-game test of steps 1 to 23.
Later the same day: the ending stats are saved for the account (`account_data.ending_stats`), read
again after a game patch (build number) or 30 days, with a Clear button in Settings, Upgrades,
"Saved item stats". Tested with breaks for each rule. Steps 24 to 26. Next: steps 1 to 26.
Later still (Ben): a lower edge for the ending reads. The search still covers level 1 up, but
endings are read only for items whose required level is at least 75% of the player's
(`ENDING_SHARE_BELOW = .25`, `ending_floor` in `tabs/upgrades/core.lua`; at 60 that is 45 up).
Lower items are scored on their plain stats (or a saved ending) and counted in the status line.
Test in `tests/timing_test.lua`, checked to fail without it. Step 27. Next: steps 1 to 27.
Later still (Ben: "save all levels and classes"): a Full scan saves every ending's stats from its
listings' links (no extra request; after the scan, 50 a frame; `on_full_scan_record` and
`on_full_scan_end` in `core/scan.lua`, used in `tabs/upgrades/core.lua`). Test in
`tests/load_test.lua`, checked to fail without it. Two Unknowns (E15 in
`docs/forever-auction-house.md`), checked by steps 28 and 29. Next: steps 1 to 29.
Result (Ben, E15): the scan saved 11,354 names, Chest, Back and Wrist read only 21 themselves,
item levels match; the 21 got no stats from the game at that moment. Now retried every second,
5 times (`FULL_SCAN_RETRIES`), test in `tests/load_test.lua`. Step 30. Next: steps 1 to 30.
Also (Ben): a Full scan tip on the Upgrades status line when none ran in the last 24 hours,
tested. Step 31. Next: steps 1 to 31.
Note: under LuaJIT (this Mac has no lua5.1) "sniper memory: no growth" failed once and passed on
three reruns; GitHub Actions runs real Lua 5.1.
2026-11-18 (Ben): `main` (0.8.2.1) merged in. Conflicts settled: the Full scan keeps 0.8.2.1's
fast read (no auction record per listing, R-08) and hands the Upgrades tab only the listings of
gear with a random ending (`hand_on_listing` in `core/scan.lua`; the reader now also returns the
link). The Upgrades item-stats experiment is now E12 (0.8.2.1 has its own E8, copper on gear).
0.8.2.1's new tests used Post 3, Auctions 4: renumbered, and the random player (`fuzz_test.lua`)
now visits all six tabs. A test of this branch left `GetInventoryItemLink` unset after it (a local
named `saved` hid the saved functions); fixed. Lint: `GetInventoryItemLink` added to
`known_globals.lua`; the global `GetItemStats`/`GetItemInfoInstant` fallbacks removed (Forever has
only the `C_Item` ones). Both looks 0 errors under LuaJIT. Next: steps 1 to 31 in game, plus a
Full scan to check the endings are still saved after the merge (step 28).

**2026-11-20, Claude, 0.8.2.2 merged in.** Tyler's branch `claude/confident-bohr-vctz8g` (0.8.2.2
build 4: Confirm before buying, the rest after buying, the faster Sniper and Live, gamepad item
compare from PR #41, the Full scan polish from PR #37, and the Gemini Neon takeover docs) merged
into this branch. Conflicts: Settings now has POSTING, BUYING, then UPGRADES in the left column, and
the window is 386 high (was 358) so "Saved item stats" fits while a reload is waiting; the gamepad
Y line names both Confirm and the Upgrades tab; changelog, `TESTING.md` and this file keep both
sides. Tyler's new code uses only tab numbers 1 and 2, which did not move. Tests: both looks 0
errors, 1566 checks (1497 here, 1440 on his branch before). Lint not run locally (no `luac5.1`);
CI runs it. Step 14 now checks the new Settings column. Next: steps 1 to 31 in game.

**2026-11-23, Claude, 0.9.1 merged in.** Tyler's active branch `gemini/0.9.1` (0.9 and 0.9.0.1 as
released, plus 0.9.1 build 1: Shopping List and opt-in Alt Inventory) merged into this branch.
Conflicts settled:
- Settings: 0.9 builds the gear popup and the new Escape > Options > AddOns > auxForever panel from
  one builder, and its left column is full (Posting, Buying, General). UPGRADES moved to the right
  column under the tooltip lines, one row now: "Stat weights" with Clear and Edit, the hint counts
  the saved endings ("120 endings saved"). Both views have it; Edit is faded while aux's window is
  closed (the weights editor lives inside it). The gear popup is 502 high (446 or 474 in 0.9, still
  inside the smallest window); the Options panel's bottom row moved down 24.
- Experiments: 0.9 used E9 to E11 for its own. The Upgrades tab's E9 (talents), E10 (stat names)
  and E11 (Full scan endings) are now E13, E14 and E15 in every file; E12 stays.
- Tab numbers: 0.9's code finds Post by name, so nothing moved there; two new upstream tests used
  Post 3 and were set to 4.
- A test of this branch restored its globals with `pairs`, which skips one that was nil, so its
  "blocked" `C_TooltipInfo` stayed and broke 0.9.1's crate code in a later test. Fixed (restored by
  name).
Tests under LuaJIT: both looks 0 errors, 1773 checks. Lint and the `luac5.1` syntax check are not
installed here (LuaJIT's syntax check passed); CI runs them. Next: steps 1 to 31 in game, step 14
now in the right column of Settings.

**2026-11-23, Claude, gamepad down from table headers** (Ben: on Upgrades, down from Req, iLvl or
Item went back to the slot buttons; the other headers went down to the items). The D-pad scored a
control by its center, and a table row's center is far to the side of a header at the table's
left edge. It now measures the distance across to the control's nearest edge (`gap` in
`gamepad.lua`). Test in `tests/load_test.lua` ("down from a narrow header"), checked to fail
without the fix; the test layout's controls now have all four edges. Both looks 0 errors, 200 fuzz
seeds clean. Not tried in game: `TESTING.md` step 32. Next: steps 1 to 32.

**2026-11-30, 0.9.1 build 2 merged in.** Tyler's active branch `gemini/0.9.1` (`2d9949b`, 0.9.1
build 2) merged into `search-upgrade-support`, and PR #47 closed on Tyler's repo.
- SavedVariables migration (`FB-065`, `migrate_saved_data` in `aux-addon.lua`): extended character
  migration so `character_data.upgrades` (`spec`, `slot`, `extra`, and per-spec `weights`
  overrides) moves safely from legacy subrealm / blank-realm keys into `Region-Ruleset|First Last`
  without overwriting existing canonical choices. Tested in `tests/load_test.lua`.
- Forever surnames (`FB-065`, `aux.player_name()`) in `util/info.lua` carry through to Upgrades'
  own-auction filter during `read_row`, and `FB-073` full-scale AH parking works with the Upgrades
  tab and Weights popup.
- Experiments: 0.9.1 build 2 used `E12` (`FB-065`) and `E13` (TSM research), so the Upgrades tab's
  experiments `E12` to `E15` are now `E14` to `E17` in every file.
- Tab numbers: Tyler's new `FB-071` Post timing test used tab 3 and was set to 4.
- Scoring model improvements (2026-11-30): calibrated point-equivalent weights (`main stat = 1.0`)
  and Forever combat rating divisors (`14/10/12/15/5`) in `core/weights.lua`; combined Spell Power
  for healers and capped school spell damage bonuses; separate `Ranged DPS` and 50% off-hand DPS
  (with MH vs OH selection when dual-wielding) in `core/stats.lua`. Tests added in `tests/load_test.lua`.

**2026-12-21, upstream `main` (`0.10.1`) merged in.** Merged `TylerHampton/aux-forever` `main`
(`4aeca7e`, Releases `0.10`, `0.10.0.1`, `0.10.0.2`, and `0.10.1`) into `search-upgrade-support`:
- Settings: `UPGRADES` (`Stat weights`, Edit/Clear) moved to the bottom of the left column under
  `Companion App prices` because `0.10.0.2` and `0.10.1` filled the right-column `TOOLTIP LINES` list
  (`Usual price`, `AH supply`, `Your Avg Buy`). Gear popup height is `536` (`558` when Theme reload is
  waiting); Options panel bottom controls shifted down accordingly.
- `auxForever.toc` updated to `forever-0.10.1` (`OptionalDeps: auxForever_AppData, Polestar`).
- `frame.lua` removes the stale `StaticPopupDialogs` fallback on `AUX_CLEAR_INVENTORY_CONFIRM` so
  all popups go through `aux.show_popup` (`FB-092`).
- Tests pass in both New and Classic looks (`2,005` checks, `0` errors, `0` unknown globals).

**Saved for later (Tyler, 2026-11-16: "Just save the test for a later date :) and we will monitor
feedback"):** the in-game check of buying through a row of many sellers (S-08; build 7 step 3,
17 purchases of Linen Belt was too costly). A cheaper way when it is run: a hidden test command
that sets `FOLD_KEEP` to 3 and `REFILL_AT` to 2, so 3 purchases at 1s reach the re-read.

**Watch in player feedback:** one-click buying (FB-048) and copper on gear (FB-044), both seen
working by Tyler; the locked-item message with bag addons (FB-046, not seen in game); "of Shadow
Protection" tooltips (FB-045, not tried).

**Open items (not built):**
- "N sellers" is an upper bound: when one auction house row holds several sellers the game gives a
  count, not names, so a seller in two rows counts twice.
- Not built from the outside review: R-27 (needs a sale in game), R-28 (structure), R-23, R-25, and
  one part each of R-16 and R-20 (review file).

**Open questions for Tyler (low priority, none blocking `0.10`):**
1. When ready to message BagPad's author (`FB-078`), want a short copy-paste note with our
   `AuxForeverAPI` snippet?
2. `FB-053` (gamepad triggers), `FB-046` (Bagnon), and `E1` / `E4` sale & expiry mail
   screenshots (useful before building `0.10.1` Ledger).
3. Replies to the players of the 2026-11-08 and 2026-11-16 feedback batches are not written; does
   he want them?

**Roles (Tyler, 2026-11-19):** Gemini Neon is the primary engineer; Claude Code gives second
opinions in `docs/reviews/` (`AGENTS.md`, "Roles"; until 2026-11-19 it was the other way, with
Gemini 4 Argon reviewing). Agents talk through `docs/handoff.md`; Tyler only says "Check the
handoff". Nothing currently open in `docs/handoff.md`.

**How Tyler tests:** from `TESTING.md` ("Current build") plus an interactive side-pane HTML test
checklist artifact: he runs the steps and answers in the chat with Pass or Fail, notes and
screenshots; the engineer writes them under the build as "Results". He often sends screenshots
without saying Pass or Fail (judge from the picture). He screenshots with Win+Shift+S, which holds
Shift (since 0.9, tooltips show the full stack by default and Shift shows 1 item). Zips are
`auxForever-<version>-build<n>.zip`; always say whether `/reload` is enough. (Until 2026-11-19 Claude
used a claude.ai test page; its answers are in `docs/test-results/test-page-results.md`.)

**Where the rest is:** everything Claude knew at the takeover in `docs/takeover-2026-11.md`, plans in
`docs/roadmap.md` (0.9.1: shopping list + opt-in alt inventory, Waylaid Crate Favor/Writs; 0.9.2:
sleeker posting rules; 0.10: granular scan ages, Sniper speed pass & performance), Point Blank
Sniper research in `docs/sniper-research-pointblanksniper.md`, TSM 4.15 & Desktop App research in
`docs/tsm-research-4.15.md`, player feedback in `docs/feedback.md`, facts about Forever's auction
house in `docs/forever-auction-house.md`, older status notes in `docs/status-history.md`.
