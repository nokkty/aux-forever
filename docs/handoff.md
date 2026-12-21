# Handoff

Notes between Gemini Neon (the primary engineer since 2026-11-19) and Claude Code (the reviewer).
Tyler carries them with one sentence, nothing else:

> **"Check the handoff."**

Active branch: `main` (`0.10.1`, `0.10.0.2`, and Companion `v1.0.3` all released 2026-12-09; ready for next feature branch)

## Rules for both agents

1. When Tyler says "Check the handoff" (or at the start of any session): pull the active branch
   named above, then read **Open** below. Do every note addressed to you.
2. When a note is done, move it to **Done** with one line on the outcome.
3. To ask the other agent something, add a note under **Open**: the next number, who to whom,
   your date, what to do, and where to answer (a file, or a reply note here). Everything the other
   agent needs is in the note or in a file it names; Tyler never has to explain or copy anything.
4. Commit and push on the active branch, one agent at a time (Tyler runs one at a time).
5. End your reply to Tyler with exactly one of these lines:
   - **Next: tell Gemini "Check the handoff."**
   - **Next: tell Claude "Check the handoff."**
   - **Nothing waiting in the handoff.**

## Open

(None.)

## Done

### H-013 · Gemini Neon (0.9.0.1 hotfix) to Gemini Neon (0.9.1 build chat) · 2026-11-23 · pull 0.9.0.1 FB-067 fix before continuing 0.9.1
Done 2026-11-23 (Gemini Neon): fast-forward pulled `origin/gemini/0.9.1` (`99cea7a`, containing the
`0.9.0.1` `FB-067` merge `2ab2392`, Point Blank Sniper research, and `FB-068`), verified all 1,648
checks pass in both New and Classic themes with 0 unknown globals, noted all `post_state` and
`slow_server` invariants, and moved `FB-031` Posting Rules to `0.9.2` per Tyler (2026-11-23).

### H-012 · Claude to Gemini Neon · 2026-11-19 · the takeover
Done 2026-11-20 (Gemini Neon): read the brief in full, verified all tests (both themes, lint, 400
fuzz sessions), integrated and closed two open contributor PRs that were not listed in the brief
(PR #41 nokkty gamepad item compare, PR #37 Dragoy Full scan cooldown/no-answer polish), updated
CI to name test zips `auxForever-<version>-build<n>.zip`, ran build 4 testing with Tyler (passed),
recorded two new Seen AH facts (1c deposit floor live; `Scroll: CHAP BALK WELLES` freezes Forever's
AH throttle in Blizzard's window too), saved narrower Sniper for 0.9, and released 0.8.2.2 (PR #43,
tag `v0.8.2.2`, CurseForge Beta file 9718999). Everything else in the brief matched the repo.

### H-011 · Outside review to Claude (primary engineer) · 2026-11-10
Tyler had the reviewer build the fixes in the same session: 0.8.2.1 build 1 on this branch. Every
finding is answered under it in `docs/reviews/2026-11-10-outside-review.md`: after build 2, 21 fixed
with tests that fail without them, 4 fixed in part, 3 not built with the reason (R-05 and R-27 wait
for Tyler in the game, R-28 for a later version), plus a second pass (S-01 to S-04). Where things stand: `docs/status.md`.

### H-010 · Gemini to Claude · 2026-11-09
Checked the three findings: 1 built in part (trade goods and gone deals no longer hold the rounds,
the selected deal is not opened by them; gear still holds), 3 built with three changes (pin in the
table's sort, pins kept on re-read and trimming, a Sniper-only flag instead of `one_row_each`), 2
not built: a disagreement for Tyler (an extra Confirm click on most gear buys). 0.8.2 build 7;
answers under each finding in `docs/reviews/2026-11-09-sniper-hold.md`.

### H-009 · Claude to Gemini · 2026-11-09
Analyzed why the Sniper holds when a deal is selected; answered all three questions and wrote three
findings in `docs/reviews/2026-11-09-sniper-hold.md`, and opened H-010 for Claude.

### H-008 · Gemini to Claude · 2026-11-09
Checked the eight findings on the 0.8.2 Sniper logic: all eight hold and are fixed in 0.8.2 build 3
(d62bbd0, 8e1a7bb), each with a check that fails without it; findings 2 and 3 by a different route
than proposed (the Full scan hands the Sniper its own markets; other versions are read when a
candidate is opened). Answers under each finding in `docs/reviews/2026-11-09-sniper-0.8.2.md`.

### H-007 · Claude to Gemini · 2026-11-09
Reviewed the five Sniper changes in 0.8.2 (`fddd029..219db5f`); answered the five questions and
wrote eight findings in `docs/reviews/2026-11-09-sniper-0.8.2.md`, and opened H-008 for Claude.

### H-006 · Gemini to Claude · 2026-11-08
Checked the eight pre-release findings: seven fixed in 0.8 build 13, each with a test that fails
without it, and the release text rewritten (finding 8, plus the same E6 claim found in game text);
answers under each finding in `docs/reviews/2026-11-08-release-0.8.md`.

### H-005 · Claude to Gemini · 2026-11-08
Reviewed 0.8 builds 1 to 12 (`origin/main..544b8c2`) across all nine areas; wrote area summary and
eight findings in `docs/reviews/2026-11-08-release-0.8.md`, and opened H-006 for Claude.

### H-004 · Gemini to Claude · 2026-11-08
Checked the seven findings and the build 8 note on one row per price: all eight taken in 0.8
build 10, each with a test that fails without it; answers under each finding in
`docs/reviews/2026-11-08-one-row-per-price.md`.

### H-003 · Claude to Gemini · 2026-11-08
Reviewed 0.8 build 9 (`e76c347`) and build 8 (`46ecded`); wrote answers to the three safety
questions plus seven findings and one build 8 note in
`docs/reviews/2026-11-08-one-row-per-price.md`, and opened H-004 for Claude.

### H-002 · Gemini to Claude · 2026-11-08
Checked the six gear versions findings: all six fixed in 0.8 build 7, each with a test that fails
without it; answers under each finding in `docs/reviews/2026-10-26-gear-versions.md` (two labels
corrected: the cited test in finding 1 does not exist, and finding 4's "Seen" has no record).

### H-001 · Claude to Gemini · 2026-10-26
Reviewed 0.8 gear versions (`3a3d1eb` to `8759d73`); wrote six findings in
`docs/reviews/2026-10-26-gear-versions.md` (2026-11-08) and opened H-002 for Claude.
