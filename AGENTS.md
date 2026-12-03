# AGENTS.md — PaTiSuite engineering rules

Binding for every coding agent (Claude Code, Codex, local LLMs) and for humans.
Short on purpose; details live in [`docs/`](docs/). If a rule here and a doc disagree, this file wins — then fix the doc.

## 0. Home OS Standards

Global rules: Home OS Standards (`~/.home-os/standards/`). WoW addon rules: `~/.home-os/standards/wow-addons.md`.
This file wins on conflict and also applies where Home OS is not installed. How the two fit together:

- **Default branch:** `main`. **Base branch:** `main`. **Deploying branches:** none; a pushed tag `v*.*.*` only creates
  a draft release, and the owner publishes it.
- **Git:** feature branch and pull request, conventional commit messages. Release commits follow
  [`docs/RELEASE.md`](docs/RELEASE.md) directly on `main`.
- **Work items:** [`docs/FOLLOW_UPS.md`](docs/FOLLOW_UPS.md) is the backlog; concrete tasks are GitHub issues. Agents
  implement only issues labelled `ready` or items the owner names.
- **Review:** §15 applies. Prefer a different agent or model; if none is available, use a fresh `code-reviewer`.
- **Final output:** §17 replaces the Home OS summary.

## 1. What this is

PaTiSuite = small, independent World of Warcraft addons for one player/developer, running on the
**WoW Forever client, Interface 16001** (build 1.60.1.70009) — not Retail, not Classic Era.

Principles, in this order: **small · focused · reliable · readable before clever · maintainability before
abstraction · existing patterns before new patterns · no bloat.**
One job per addon ([`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md#addon-responsibilities)): a feature goes into the addon whose job
it is — never into two, never into PaTiAdmin (not a player addon).

## 2. Repository layout (fifteen Git repos side by side: PaTiAdmin, PaTiShared, twelve gameplay addons, PaTiSuite)

```
<code>/                                  (any folder, not a repo; e.g. ~/code)
├── PaTiAdmin/     THIS repo: rules, docs, tools, CI templates, suite status (public)
├── PaTiShared/    design system + UI components, embedded into addons (not a WoW addon)
└── PaTiAddons/
    ├── PaTiHeal/     healing: party + heal-target frames, click casting (secure), own HoTs/shields, dispels  /ph
    ├── PaTiAggro/    aggro for every role: threat, who pulls next, lost enemies, enemies on you /paggro
    ├── PaTiRota/     own skill priority, cooldowns, fixed cast buttons (secure) /prota /patirota
    ├── PaTiGroup/    party awareness: tank, healer (click: target), tank target (click: target + attack) /pg /ptg /patigroup
    ├── PaTiLead/     lead: raid markers (secure), ready check, pull timer /plead /patilead
    ├── PaTiQuest/    selected quest + objectives                           /phq
    ├── PaTiDungeon/  instance name and type, hand-drawn dungeon map        /pd
    ├── PaTiAuras/    own buffs, procs, tracking, group buffs, weapon imbues    /pa /patiauras
    ├── PaTiAlerts/   open problems reported by the others (optional receiver) /pal /palerts
    ├── PaTiSocial/   "Party Social": quick emote and message buttons         /psocial /patisocial
    ├── PaTiFish/     simple fishing helper: cast, lure, pole/weapons, catch list /pfish /patifish
    ├── PaTiChronicle/ dungeon run chronicle: run report, best times, achievements (formerly PaTiCompetition) /pchron
    ├── PaTiSuite/    optional control panel: show/hide the others' windows   /psuite /patisuite
    └── PaTiTest/     developer self-check of the installed addons, never released /patitest
```
Each addon repo: `<Addon>.toc`, `<Addon>.lua` (+ `Logic.lua` and further files per responsibility), `Locales/`,
embedded `Shared/`, `tests/`, `README.md`, `CHANGELOG.md`, `AGENTS.md`, `INGAME_TESTING.md`,
`.github/workflows/ci.yml` + `release.yml`, `.github/ISSUE_TEMPLATE/`.
Releases (zip, tags, beta rules): [`docs/RELEASE.md`](docs/RELEASE.md).
Installed copies in `...\_classic_beta_\Interface\AddOns\` are **test targets only, never a source**.
Architecture and data flow: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## 3. Addon independence (hard rule)

- Every addon must load and work with no other PaTi addon installed. No `## Dependencies`, no
  `## OptionalDeps` on PaTi addons, no reading another addon's globals or SavedVariables.
- No runtime core/library addon. PaTiSuite is only an optional remote control (show/hide windows); nothing needs it.
- Shared UI is **embedded**: PaTiShared is copied into `<Addon>/Shared/` by
  `PaTiShared/scripts/sync-shared.sh`. Never edit `<Addon>/Shared/` by hand (CI detects it).
- Small duplication between addons is acceptable when it keeps them independent.
  Shared pattern ≠ shared runtime dependency.
- Owner-approved exception (2026-09-29): **`PaTiAlertsAPI`**, the versioned global of PaTiAlerts, may be *read* by
  producers (PaTiAggro, formerly PaTiTank; PaTiAuras, PaTiHeal; PaTiFish since 2026-11-21) — only as `local api = _G.PaTiAlertsAPI; if api and api.version == 1 …`,
  calls wrapped in `pcall`, alerts re-sent on every normal refresh (no load-order assumptions). Without PaTiAlerts
  nothing changes; PaTiAlerts never reads the producers.
- Owner-approved (2026-09-30): **`PaTiSuiteWindows`** — `[addonName] = main window frame`, written by every embedded
  PaTiShared (`UI.CreateWindow`), read for snapping and by PaTiSuite. Frames only: no settings, data or APIs.
  Other addons' frames are only read (position, visibility) or shown/hidden through their own `SetSuiteShown`;
  owner-approved (2026-10-03): the theme may be switched through their own `SetSuiteTheme(id)` (the addon stores it).
  No other cross-addon global.
- Owner-approved (2026-11-08): the developer tool PaTiTest (own repo `PaTiAddons/PaTiTest`, never released) reads
  the addon list, `SLASH_*` globals and `PaTiSuiteWindows`, and shows/hides windows through their own
  `SetSuiteShown` for `/patitest` ([README](https://github.com/patpaskoch/PaTiTest#readme)).

## 4. Before editing — every time

1. Read the files you will touch completely, plus the addon's `AGENTS.md` and `README.md`.
2. Understand the current implementation and why it is like that (`git log -p <file>`).
3. Search the other addons and PaTiShared for the same problem; reuse the pattern that exists.
4. Check existing tests (`tests/*_spec.lua`) and run `tools/check.sh` before and after.
5. Localization: will you add or change visible text? → [`docs/LOCALIZATION.md`](docs/LOCALIZATION.md).
6. Documentation that describes what you change (README, CHANGELOG, docs/).
7. SavedVariables: does the stored shape change? → migration (§9).
8. WoW API: secure/protected? combat? does the API exist in Interface 16001? → [`docs/WOW_API_COMPAT.md`](docs/WOW_API_COMPAT.md).

## 5. Coding style

- Lua 5.1. Clear names; small functions that do one thing; early returns over deep nesting.
- **Globals only** for: SavedVariables, `SLASH_*`, binding functions, and frame names WoW needs
  (e.g. for `UISpecialFrames`). Everything else `local` or in the addon namespace `local addonName, ns = ...`.
  `.luacheckrc` lists the allowed globals per addon — extending it needs a reason in the commit message.
- No hidden side effects (e.g. a getter that saves settings). Name side effects: `apply…`, `save…`, `set…`.
- No magic numbers without a name or a comment; UI numbers come from PaTiShared tokens (`UI.Sizes`, `UI.Spacing`).
- No metaprogramming beyond `setmetatable` for simple defaults/lookups. No classes/OOP frameworks.
- No new file above ~400 lines; split by responsibility, not per function. New lines ≤ 120 chars.
- Comments explain *why* (WoW quirks, combat rules), not what the next line does.
- No external libraries (Ace3, LibStub, …) without a written decision in `docs/ARCHITECTURE.md`.

## 6. Existing patterns first

Use what exists before inventing: event frame + `OnEvent` dispatch, `PLAYER_LOGIN` initialises the DB,
slash command table, `testMode` flag with fake data, `DB.locked` + drag to move, PaTiShared components
for any window/menu/modal/button/dropdown/checkbox/badge. **Never build a second mechanism for a problem
that already has one.** If the existing pattern is bad, write a follow-up (§12) instead of a parallel one.
Pattern catalogue: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md#existing-patterns).

## 7. Module boundaries

Target flow, applied to new and changed code (do not rewrite old code just for this):
`WoW event → read API (adapter) → normalized plain table → logic → UI update`.
Keep WoW calls at the edges so logic can be unit-tested with plain tables.
Split a file when it mixes responsibilities, not before. PaTiShared decides *how UI looks*; the addon decides *what it does*.

## 8. WoW API rules

- WoW Forever (Interface 16001) ≠ Retail. Never assume a Retail API exists — guard with
  `if C_X and C_X.Fn then` / `pcall`, and record verified facts in `docs/WOW_API_COMPAT.md`.
- **Combat lockdown:** never create, show/hide, move, resize, reparent secure frames or change their
  attributes while `InCombatLockdown()`; queue and apply on `PLAYER_REGEN_ENABLED`.
- Protected actions (casting, targeting, raid markers `SetRaidTarget`) only through
  `SecureActionButtonTemplate` / `SecureUnitButtonTemplate` attributes or secure macros — never from addon Lua.
- **Secret values** (restricted unit data): pass straight to widgets (`SetValue`, `SetText`); no arithmetic, comparisons or string ops.
- No gameplay automation: no automatic target, spell, marker or decision. The player clicks, the addon executes exactly that one click.
  Owner-approved exception (2026-09-28): PaTiAuras may pre-select *which* member a buff button casts on (the next one
  missing the buff, set out of combat and shown in the tooltip). Still one click = one cast; no target change, no loops.
  Owner-approved (2026-10-02): PaTiRota may *highlight* the highest-priority ready skill of the player's own list (display
  only). Every slot has its own fixed secure button whose spell changes only out of combat; never a button that
  switches its spell, never a cast without the click, never chains.
  Owner-approved (2026-10-17): PaTiHeal sets the plain left click of a *dead* member's frame to the class resurrection
  (out of combat only, when the dead state changes and after combat). Still one click = one cast on that member.
  Owner-approved (2026-10-14, extended 2026-10-17): PaTiGroup's tank-target line is one secure button — right click
  `/target <tank>target` + `/startattack` (the assist macro), left click only target.
  Owner-approved (2026-10-18): two more secure buttons over the tank and the healer name; a click targets that member. No other target or attack.
  Owner-approved (2026-11-23, extended 2026-12-03): PaTiTotem's totem-set button (+ its key binding) is one fixed secure
  button. When Call of the Elements (66842) is learned, PaTiTotem syncs Blizzard's multicast slots (133–136) out of
  combat via `SetMultiCastSpell` for the active named set and the button casts Call of the Elements in one click;
  otherwise it uses a `/castsequence` of the chosen totems (one per element, resets after combat or a 10 s pause).
  Macro and multicast slots change only out of combat; no loops, no skipping of standing totems.
  Owner-approved (2026-11-24): PaTiTotem's four totem rows are fixed secure buttons too; a left click casts that
  element's chosen totem (one click = one cast). The spell changes only out of combat.
  Owner-approved (2026-11-23, extended 2026-11-29): PaTiHeal shows up to five fixed secure item buttons — the two best
  mana potions, the two best healing potions and the best rejuvenation potion in the bags (best first). Which potion a button holds changes only out
  of combat; one click = one potion, nothing by itself.
- Never work around Blizzard protection (taint tricks, hidden click forwarding, OnUpdate spamming protected calls).
- Keybindings and macros are the player's: never bind keys, call SaveBindings or create/edit macros automatically.
  Offer bindings through `Bindings.xml` (PaTiLead is the pattern).
  Owner-approved (2026-11-20): PaTiFish sets temporary override bindings for the arrow keys (`SetOverrideBindingClick`,
  never saved) while the fishing pole is in the hand — up/right/left/down click its cast, lure, catches and weapons
  buttons; out of combat only, cleared when the pole leaves the hand, the bar is hidden or the setting is off.
- Addon messages (none exist yet): versioned prefix, validate every field, never trust remote data, no periodic full-state broadcasts. Document in `docs/PROTOCOL.md` before shipping.

## 9. SavedVariables

- Existing player data is sacred: never rename/delete keys silently. Read old keys, migrate, then write new ones.
- Schema changes: add `DB.schema = <n>` and a stepwise `migrate(DB)` run on `PLAYER_LOGIN`; cover it with a test.
- Defaults: `if DB.key == nil then DB.key = default end` — not `DB.key = DB.key or default`, which turns a saved `false` into the default.
- Runtime state (test mode, open panels, combat queues) is not persisted unless the player expects it.

## 10. Performance

Events over polling. `OnUpdate` only for real per-frame needs, throttled, and stopped when hidden.
Filter unit events by unit (`RegisterUnitEvent` where available) and update only the affected row instead
of full refreshes. Watch hot paths: `UNIT_HEALTH`, `UNIT_POWER_UPDATE`, `UNIT_AURA`, combat log.
No premature optimisation elsewhere.

## 11. Localization

English (enUS) is the source and fallback. Locales: **enUS, deDE, zhCN, zhTW, koKR** (enGB → enUS).
No visible text hard-coded in feature code — use `L.KEY` from `Locales/<code>.lua`.
Unsure translations: leave the key out (English fallback) rather than guess. Details: [`docs/LOCALIZATION.md`](docs/LOCALIZATION.md).
All addons use `Locales/` (enUS + deDE); new or touched UI text must use keys.

## 12. Refactoring rule

Small local refactors needed for the task: allowed. **No "while I'm here" changes.**
Cross-module or architecture refactors: do **not** implement. Add an entry to
[`docs/FOLLOW_UPS.md`](docs/FOLLOW_UPS.md) with Problem · Affected code · Why it matters · Smallest solution ·
Alternative without refactor · Risk · Tests needed · Priority, and ask the owner.

## 13. Testing

- `tools/check.sh` = syntax, luacheck, unit tests, locales, TOC/file references, workflow templates, Shared/ integrity,
  release zip (built and checked).
  Same script in CI. Run it before every commit. See [`docs/TESTING.md`](docs/TESTING.md).
- Unit-test pure logic: config/defaults, SavedVariables migrations, version parsing, localization,
  protocol encode/decode, quest comparison, state transformations. Specs: `tests/*_spec.lua` (busted-style).
- Mock only the WoW functions the code under test calls (`PaTiAdmin/tests/mocks/wow_api.lua`). No client emulation.
- Bug fix: reproduce → failing test (if the logic is testable) → fix → green → full `check.sh`.
- **Manual in-game tests** are required for: secure click casting, combat lockdown, protected actions, taint,
  raid markers, visuals/layout, fonts (zhCN/zhTW/koKR), real group/dungeon situations, addon communication.
  **Never claim an in-game test you did not perform.** Write them down as "Manual WoW tests still required".

### Ingame Verification Rule

Every runtime addon has `INGAME_TESTING.md` — the only record of what was tested in the real WoW client
(format, IDs `PT-<ADDON>-NNN`, states: [`docs/TESTING.md`](docs/TESTING.md#in-game-test-files); overview:
[`docs/INGAME_TEST_STATUS.md`](docs/INGAME_TEST_STATUS.md)).

- **A test may be marked `[x]` only when the owner performed it in the real World of Warcraft client and explicitly
  confirmed it as successful.** Not enough: unit tests, smoke tests, CI, code review, mocks, static analysis,
  packaging, an agent's assumption, "looks right in the code".
- Agents may: add tests, improve descriptions, record `❌ FAIL`, `🔧 FIX IMPLEMENTED` and `MANUAL RETEST REQUIRED`,
  and enter results the owner reported ("Rockbiter works now" → that test `[x]` + `✅ VERIFIED <date>`;
  "does not work" → box stays open + `❌ FAIL <date>`). If it is unclear which test the owner means: ask, do not tick.
- Agents must not: change `[ ]` → `[x]` on their own, count CI or unit tests as in-game tests, mark a fix VERIFIED.
- A failed test keeps an open box; a fix never ticks it. History lines stay. IDs are never renumbered or reused;
  obsolete tests are struck through and marked `RETIRED <date> – reason`.
- A feature or fix that needs new manual tests adds them to that addon's `INGAME_TESTING.md` in the same task.
  `tools/check.sh` checks the file (present, unique IDs, `[x]` only with a latest `✅ VERIFIED`).

## 14. Documentation and changelog

Change code and docs in the same commit. User-visible change → `CHANGELOG.md` of that repo under
`## [Unreleased]` with **Added / Changed / Fixed / Removed / Known Issues**.
Versions: `## Version` in the TOC is the source of truth (SemVer). Release steps: [`docs/RELEASE.md`](docs/RELEASE.md).

## 15. Workflow: builder + independent reviewer

Issue → **Builder agent** → `tools/check.sh` → CI → **Reviewer agent (a different agent/model than the builder)**
→ findings → fix → CI again → **WoW smoke test by the owner** → release. Details: [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md).
Commits: one topic per commit; never commit untested in-game behaviour as "tested".

## 16. Definition of Done

- [ ] Implementation complete, scoped to the task, no unrelated changes
- [ ] Existing architecture and patterns respected (or follow-up written)
- [ ] Tests added where logic is testable; `tools/check.sh` green (syntax, lint, tests, locales, TOC, package)
- [ ] Localization keys added (enUS at least); no new hard-coded visible text
- [ ] Docs + CHANGELOG updated (if user-visible)
- [ ] SavedVariables compatibility checked (migration + test if the shape changed)
- [ ] WoW API assumptions checked against Interface 16001 / documented
- [ ] Performance considered for event hot paths
- [ ] Independent review performed
- [ ] CI green
- [ ] Required manual WoW tests listed and added to the addon's `INGAME_TESTING.md` (open, never ticked by an agent)

## 17. Validation output (end every task with this; never invent results)

```
VALIDATION
Changed:                     - files / behaviour
Architecture:                - patterns used, boundaries kept or follow-ups written
Tests executed:              - exact commands + results
Tests not executable here:   - …
Lint:                        - luacheck result (or "not run: reason")
Localization:                - keys added / untranslated
Documentation:               - files updated
SavedVariables:              - unchanged / migrated how
WoW API assumptions:         - …
CI:                          - run link/result, or "not run"
Manual WoW tests still required: - test IDs from INGAME_TESTING.md (e.g. PT-AURAS-053) …
Known limitations:           - …
```
