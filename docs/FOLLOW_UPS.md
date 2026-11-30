# Follow-up recommendations

Found during the engineering-foundation review (2026-09-28). Not implemented on purpose (AGENTS.md §12).
Take one item per task; move finished items to the addon's CHANGELOG and delete them here. Items fixed in code but
still needing an in-game test stay here, marked "FIXED IN CODE … awaiting in-game test".

### F1 · PaTiHeal: stale secure click attributes — **high** · FIXED IN CODE (PaTiHeal [Unreleased]), awaiting in-game test
- Problem: `applyClickSpell()` clears only the unmodified `type<n>/spell<n>`. After switching e.g. Ctrl+Left → Shift+Left, `ctrl-type1/ctrl-spell1` stay set, plus `spell` from the first (overwritten) definition.
- Affected: `PaTiHeal.lua` `applyClickSpell` (second definition).
- Why: an old binding keeps casting although the UI shows another one.
- Approach: clear every known modifier/button attribute before setting the chosen ones; covered by the planned PaTiHeal settings migration.
- Risk: medium (secure attributes) · Tests: manual click test for every combination; unit test for an extracted "binding → attribute table" function.

### F2 · PaTiHeal: secure rows and parent frame shown/hidden in combat — **high** · FIXED IN CODE (PaTiHeal [Unreleased]), awaiting in-game test
- Problem: `refresh()` calls `row:Show()/Hide()` on `SecureUnitButtonTemplate` rows on `GROUP_ROSTER_UPDATE` etc. also in combat; the close X and `/ph hide` hide the parent.
- Why: `ADDON_ACTION_BLOCKED` and rows that stay wrong until combat ends.
- Approach: `RegisterUnitWatch(row)` for visibility; block hide/collapse in combat (menu entries disabled).
- Risk: medium · Tests: manual — join/leave party members during combat.

### F4 · Position saved with the wrong anchor — medium
- Status: fixed in code for every addon (PaTiShared Window); awaiting in-game drag → reload test.
- Problem: Heal/Tank/Quest/Dungeon save `x, y` from `GetPoint()` after dragging but restore them as `CENTER` offsets; the window can jump after `/reload`.
- Approach: PaTiShared `Window:SavePosition` stores point + relativePoint; old saves keep working.
- Risk: low · Tests: manual drag → reload.

### F7 · Full refresh on every unit event — low · FIXED IN CODE for PaTiHeal and PaTiTank; awaiting an in-game busy-fight check
- Problem: PaTiHeal redraws all rows on each `UNIT_HEALTH`/`UNIT_POWER_UPDATE` for any unit (incl. nameplates/target); PaTiTank updates on every `UNIT_HEALTH`.
- Approach: `RegisterUnitEvent` for the watched units, update only the matching row.
- Risk: low · Tests: manual in a busy fight; no functional change.

### F8 · PaTiLead (former PaTiGroup) side effects on login — low · FIXED IN CODE (PaTiLead [Unreleased]): no macro, no automatic binding; awaiting in-game test
- Problem: creates/edits a character macro and may bind Ctrl+Left click and call `SaveBindings` on every login; not visible in settings; binding header strings `BINDING_HEADER_PATIGROUP` / `BINDING_NAME_PATIGROUP_TOGGLE` are not defined.
- Approach: document in README; define the binding strings; consider an opt-in setting.
- Risk: low · Tests: manual on a character with a full macro list / existing Ctrl+Left binding.

### F9 · PaTiHeal spell table contains 2061 twice — low · wrong entry removed; Greater Heal still needs its confirmed ID
- Problem: "Große Heilung" uses 2061 (Flash Heal's ID); the real Greater Heal is never offered.
- Approach: correct ID after verifying in this client (docs/WOW_API_COMPAT.md). Product data change → owner decision.

### F11 · Slash command sets — low (not release-critical)
- Status 2026-10-02 (checked in code): every runtime addon answers `show, hide, lock, unlock, reset, settings, debug,
  version` and `test` (except PaTiSocial and PaTiSuite: nothing to simulate; PaTiSuite adds `showall, hideall`), and the
  command alone shows/hides the window. Extras on purpose: PaTiHeal `spells, auras`; PaTiAuras `auras, about, changelog`;
  PaTiLead `toggle, about, changelog`; PaTiGroup, PaTiRota `toggle`. `/phq` (PaTiQuest) and `/ptg` (now the new PaTiGroup)
  stay as aliases. PaTiLead got `/plead`, `/patilead` (2026-10-02; `/pl` left out: collision not checkable here).
- Open: `toggle` exists only in PaTiLead, PaTiGroup and PaTiRota. Add it elsewhere only if players ask for it.

### F12 · Many repositories (13) — decision needed
- Problem: shared tooling, docs and CI templates live in PaTiAdmin and must be checked out next to each addon; cross-repo changes need several commits.
- Options: keep multi-repo (current, works) or move to one monorepo with per-addon packaging. Owner decision; do not start without it.

### F13 · PaTiHeal.lua above 400 lines — low
- Status: the settings modal moved to `Settings.lua` (2026-09-29); HoT row code and the scale setting brought
  `PaTiHeal.lua` back to 500 lines; the heal-target row (2026-10-02) brought it to ~610 (its secure driver lives in
  `TargetFrame.lua`, the geometry in `Logic.HealLayout`). Not split in the rework on purpose (no "while I'm here").
- Smallest solution: move the HoT row UI (`layoutHoTs`, `paintHoTs`, the timer ticker) next to `HoTs.lua` in its own
  file when PaTiHeal is next touched (not during the beta freeze unless a fix needs it).
- Risk: low · Tests: `smoke` test mode path (HoT icons with 5 / 8s), hots_spec.


### F16 · PaTiTank: mark lost enemies on their nameplates — low · FIXED IN CODE (PaTiTank [Unreleased]), awaiting in-game test
- `Plates.lua`: the row number (1–4, coloured by state) as our own child frame of the nameplate; forbidden plates
  skipped; setting on by default.
- Tests needed: panel number = plate number for the same enemy (also same-named enemies), number gone when held
  again / dead / plate gone, a reused `nameplateN` never shows an old number, `/console taintLog 1` has no PaTiTank entry.

### F17 · PaTiTank: click an aggro row to target that enemy — TECHNICALLY BLOCKED – documented
- Owner decision 2026-09-29: wanted, if WoW allows it safely. Investigation: `docs/WOW_API_COMPAT.md` ("Clickable
  targeting…"). In combat addon code cannot point, move or show a secure target button for an enemy it chose, and there
  is no secure condition for threat — so a row of the sorted list cannot be made to target its enemy reliably.
- Delivered instead: numbered nameplates (F16). The player clicks the marked nameplate; no automatic targeting or taunt.
- Reopen only if the Forever client offers a secure API for this (would be recorded in WOW_API_COMPAT first).

### F21 · PaTiAuras: more concrete weapon imbues (Flametongue, Frostbrand, Windfury, other ranks) — medium · owner-approved plan (F33 step 2)
- Status 2026-10-02: concrete imbue watches exist; only Rockbiter (enchant ID 29, owner-observed) is mapped.
- Next step: owner runs `/pa auras` with each imbue (and each Rockbiter rank) on and reports `enchantID` and the
  "Learned spells with icon" line; then one profile entry per imbue (`spellID`, `slot`, `enchantIDs`). No IDs before.
- 2026-10-06 (owner): Rockbiter now reads Unknown (probably a higher rank) and Flametongue is not mapped at all.
  Replaced by F33 step 2: an own imbue list per hand that learns the enchant ID when the player casts the imbue.

### F28 · PaTiAuras: click-to-buff for personal buffs (Water Shield, Inner Fire) — DONE IN CODE 2026-10-06, awaiting in-game test
- Done with the own buff list (F33 step 1): a missing own buff line casts it on you; the lines keep their place in
  combat through the existing frozen click rows (`Auras.MergeRows`), so no fixed rows were needed. Test PT-AURAS-201/204.
- Original problem: weapon imbues could be cast from their line (2026-10-02); personal buffs could not. Their lines can move in
  combat (procs appear and disappear above/below them), and a secure button cannot follow in combat.
- Smallest solution: give castable personal buffs fixed rows right after WEAPON (like GROUP and WEAPON), reuse the
  weapon button pattern (`unit = player`, armed only out of combat while Missing).
- Risk: low–medium (secure layout) · Tests: pure arming helper; in game click, combat, taint. Owner decides.

### F33 · PaTiAuras: own lists instead of fixed class profiles — DONE IN CODE 2026-10-06, awaiting in-game test
- Problem: fixed class profiles miss what the player wants (Lightning Shield was missing; other procs, buffs and
  imbues) and weapon imbues need hand-entered enchant IDs per rank.
- Owner decision: one list like the PaTiRota slots for everything on yourself; the name stays PaTiAuras.
- DONE IN CODE 2026-10-06 ("My auras"): buffs, procs (checkbox per slot), weapon imbues (enchant ID learned on
  cast, OwnList.lua) and tracking in one list; grid 1–3 columns without headers; Show all / only missing / only
  active. Group buffs stay profile + popup. Tests PT-AURAS-205 … 210.

### F22 · More PaTiAlerts producers — low
- V1 (2026-09-29): PaTiTank (aggro), PaTiAuras (personal buffs, weapon imbues), PaTiHeal (dispellable debuffs).
- 2026-09-30 (owner request): PaTiAuras watched group buffs — one warning per buff, offline/dead/Unknown never count.
- Candidates when a concrete need appears: PaTiGroup/PaTiLead/PaTiRota/PaTiQuest/PaTiDungeon — none invented yet. The
  PaTiHeal heal target deliberately sends nothing (owner 2026-10-02). Clickable alert rows only for a safe action (e.g. open settings), never Lua casts.


### F25 · PaTiSuite presets (Healer, Tank, Questing) — low
- Checked 2026-09-30: small on its own (a table name → windows to show, applied with the existing `Logic.SetAll`), but it
  needs a place in the UI (menu or buttons) and a decision which windows belong to which preset. Not built; owner
  decides the presets first.

### F27 · PaTiTotem: own totem addon (after wave 1) — low · in progress
- **2026-11-23:** PaTiTotem 0.2.0 builds step 2 as **one** set (no named sets yet): right-click a row or Settings →
  "Totem set", "Place totems" button + key binding, AGENTS.md §8 exception written. In-game: PT-TOTEM-030…039.
  Still open: named sets (Solo / Group).
- **2026-11-24:** item 3 built (owner wish): left-click a row places only that element's chosen totem (secure rows
  `PaTiTotemRow1..4`, AGENTS.md §8). In-game: PT-TOTEM-040…042.
- Owner decision 2026-10-02 still holds: PaTiAuras never watches totem/ground auras (PaTiAuras AGENTS.md) — a member
  outside the radius would read as "buff missing" and produce false alerts.
- Owner decision 2026-11-21: totems get their **own addon, PaTiTotem**, that tracks the **totem itself**:
  1. Window with four fields (Earth, Fire, Water, Air): icon, remaining time (bar + seconds), warning shortly before
     it runs out, "destroyed" when it ends well before its time.
  2. **Totem-set key**: the player picks one totem per element (a few named sets, e.g. Solo / Group); one secure
     button (`/castsequence` macrotext, set out of combat only) places the *next* totem of the set per key press —
     still one press = one cast, four presses = four totems; resets after combat or a short pause. WoW allows no
     multi-cast per press. It cannot skip totems that are still standing (the button may not change in combat).
     Sets switch only out of combat. Needs an AGENTS.md §8 exception written when it is built.
  3. Optional, owner still decides: click on a field recasts only that totem (same pattern as PaTiAuras#9).
- Never: the group's aura state, "recast the totem" advice from members' auras, range checks of members.
- **Step 1 (in progress):** `/patitest totem` in PaTiTest checks `GetTotemInfo`, `GetTotemTimeLeft`,
  `PLAYER_TOTEM_UPDATE`, `MAX_TOTEMS`, the slot constants and `/castsequence`, and logs placed / expired / early-gone
  totems (PaTiTest PT-TEST-020…). Results go into WOW_API_COMPAT; only then the addon is built. Not part of wave 1.

### F29 · PaTiAuras: tracking for classes without a profile, more tracking types — low
- Status 2026-10-02: profession tracking (Find Herbs, Find Minerals, Find Treasure) is added to every *class profile*
  (Shaman, Priest). Classes without a profile (e.g. Warrior) see "no profile" and get no tracking.
- Smallest solution: a minimal general profile with only `tracking` for classes without one. Hunter tracks (Track
  Beasts …) only after their IDs are confirmed. Owner decides.

### F32 · Hardening stage 2 — after the owner's in-game test (not before) — medium
- Context: hardening stage 1 (2026-10-02) changed no secure mechanism on purpose: heal target, Rota slot buttons,
  Lead markers and the Auras click overlays have no in-game confirmation yet; a refactor now would destroy the test
  baseline. Decide each point from the test results:
  1. **AnyUp + AnyDown** (`RegisterForClicks` in PaTiLead, PaTiAuras, PaTiRota): if a click or key fires twice
     (PT-ROTA-040, PT-LEAD-050/082, PT-AURAS-195), switch to the PaTiHeal variant (`AnyUp`, owner-verified for clicks)
     and re-test key bindings, which may then need `ActionButtonUseKeyDown` off. No change on assumption.
  2. **Heal target**: DONE 2026-10-03 after the owner's error ("Invalid relative frame handle") — the snippet only
     touches the two secure rows, the window height follows out of combat. Retest PT-HEAL-131, 137, 146.
  3. **PaTiHeal.lua split** (F13, ~620 lines): rows/painting and the HoT view into their own files — only once the heal
     target is confirmed, so a regression can be told apart from a target-driver problem.
  4. **PaTiAuras boundaries**: `PaTiAuras.lua` mixes settings, dialog, commands, events and alerts; `AuraWindow.lua`
     rendering and secure overlays. Candidate split: `Settings.lua` (modal + new-auras dialog) and a small
     `ClickButtons.lua` — after PT-AURAS-190–199 and 150–155 are confirmed. Weapon imbue detection stays as it is.
- Checked and **not** worth doing (no concrete gain): a versioned `RegisterWindow` API for `PaTiSuiteWindows` (the
  registry holds frames only and is read defensively), an adaptive PaTiRota ticker (≤ 10 buttons at 0.1 s, stops when
  nothing cools down or the window is hidden).
- Risk: medium (secure code) · Tests: the named in-game tests before and after each change.

### F35 · PaTiAggro: healer/damage alerts in PaTiAlerts — low · open
- Problem: the healer/damage view ("enemies on you") sends nothing to PaTiAlerts; PaTiAlerts only knows AGGRO_LOST /
  AGGRO_DANGER, whose texts are tank wording.
- Affected code: `PaTiAggro/PaTiAggro.lua` (paintAggro sends `{}` outside the tank view), `PaTiAlerts` kinds/locales.
- Smallest solution: a new kind `AGGRO_ON_YOU` in PaTiAlerts (text + test), then `Aggro.Alerts` for OnYou rows.
- Alternative without change: none needed — the PaTiAggro window shows the rows. Risk: low. Tests: unit + PT-AGGRO-014.
- Priority: low, after the role views are confirmed in game.

### F36 · PaTiAggro.lua above 400 lines — low · open
- Problem: `PaTiAggro.lua` (~580 lines) mixes window layout, tank/healer painting, scheduler, settings, commands and events.
- Smallest solution: move painting (`paintTarget`, `paintSelf`, `paintAggro`, rows) into `View.lua` — after the
  owner's first in-game tests of the role views, so a regression can be told apart.
- Risk: low (no secure frames) · Tests: existing unit tests + PT-AGGRO-010–016.

## Weekly audit 2026-11-08 (new entries)
Found by the weekly audit. Entries marked "check first" come from the first audit attempt (which could not push) and
state only what is certain from the code today; re-read the named code before starting.

### F37 · Client: live build / folder name — low · open (check first)
- Problem: the live client (WoW Forever, live since 2026-11-04) reports another build than the documented 1.60.1.70009 (a tracker lists 1.60.1.70862; "70790" was not confirmed); the AddOns folder name in the docs may differ from the beta folder (`_classic_beta_`).
- Affected code: `docs/WOW_API_COMPAT.md` (client build row), README install texts, `docs/TESTING.md`.
- Why it matters: players on the live client could look in the wrong folder; a build change may change API behaviour.
- Smallest solution: the owner runs `/prota debug` (prints build) on the live client; docs updated with the observed value and folder.
- Alternative without refactor: none. Risk: low · Tests: manual · Priority: low.

### F38 · Blizzard bug: key bindings reset — low · open, documentation only (check first)
- Problem: reports of the client resetting key bindings (Bindings.xml actions of PaTiLead / PaTiRota). Not verified here.
- Why it matters: players may think our addons lose their bindings; we never call SaveBindings (AGENTS.md §8).
- Smallest solution: one README/Known Issues sentence once the owner sees it in game. Risk: none. Priority: low.

### F39 · PaTiAggro: nameplate markers and height difference — low · open (check first)
- Problem: `Plates.lua` marks nameplates of enemies; enemies on another height level (stairs, balconies) may carry a number that is hard to relate to a visible target.
- Affected code: `PaTiAggro/Plates.lua`. Smallest solution: collect cases in game first; no change on assumption.
- Alternative without refactor: none needed. Risk: low · Tests: manual · Priority: low.

### F40 · `GetFrameStrata` may return a secret value — low · open
- Problem: the 1.60.1 API notes (reported, unverified) say `GetFrameStrata` can return a secret value. We pass it straight to `SetFrameStrata`
  for the secure click overlays: `PaTiAlerts/Clicks.lua:78`, `PaTiGroup/PaTiGroup.lua:311`.
- Why it matters: if a secret value is rejected there, the overlay would keep the wrong strata or raise a Lua error (out of combat only).
- Smallest solution: on the live client run `/dump PaTiGroupFrame:GetFrameStrata()` style checks (owner); if secret, set the strata explicitly
  ("MEDIUM" like the window) instead of reading it. Alternative without refactor: none needed until proven. Risk: low · Tests: manual · Priority: low.
- Source: https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes/notes

### F41 · Performance review of PaTiAggro / PaTiGroup / PaTiAuras / PaTiHeal — low · open (check first)
- Problem: the OnUpdate frames (`PaTiAggro.lua` scheduler, `PaTiAuras/AuraWindow.lua` ticker, `PaTiAuras.lua` weaponCheck, `PaTiHeal.lua` hotTicker) are throttled, but no measurement in a busy 5-man exists.
- Smallest solution: owner checks `/dump GetAddOnCPUUsage` style numbers (if `scriptProfile` on) in a busy fight; fix only what shows up. Risk: low · Priority: low.

### F42 · PaTiLead: language change in combat — low · open (check first)
- Problem: `UI.SetLanguage` rewrites button/secure-frame texts; changing the language in combat could touch protected frames.
- Affected code: `PaTiLead/PaTiLead.lua` (settings language dropdown, lines ~142 and ~229).
- Smallest solution: block the language dropdown in combat (pattern: PaTiAuras `combatBlocked`). Risk: low · Tests: manual · Priority: low.

### F43 · PaTiDungeon: sketch map — low · open (check first)
- Problem: the hand-drawn map (`Sketch.lua`) stores cells per instance in SavedVariables without a size limit.
- Smallest solution: cap cells per sketch in `Logic` cleaning (+ test). Risk: low · Priority: low.

### F44 · PaTiSocial — low · open (check first)
- Problem: chat/emote actions depend on a hardware click and group state; behaviour with the live client is unconfirmed (see WOW_API_COMPAT "Rules that hold regardless of client").
- Smallest solution: owner tests PT-SOCIAL IDs on the live client. Risk: low · Priority: low.

### F45 · PaTiShared: OnDragStop and themes — low · open (check first)
- Problem: `Modal.lua:307` and `Window.lua:134` end dragging in `OnDragStop`; a drag released outside the frame or interrupted by combat/hide may leave `StartMoving` active. Themes are applied by several addons separately.
- Smallest solution: also call `StopMovingOrSizing` in `OnHide`; keep themes as they are. Change in PaTiShared + `sync-shared.sh --all`. Risk: low · Priority: low.

### F46 · PaTiChronicle: file growth — low · open
- Problem: `Report.lua` has 517 lines (limit ~400, AGENTS.md §5), `PaTiChronicle.lua` 395, `Timeline`/`Run` ~300.
- Smallest solution: split the Overview building blocks of `Report.lua` into their own file when the report is next touched. Risk: low · Tests: existing specs · Priority: low.

### F48 · Audit 2026-11-08: fixes made, awaiting in-game test — FIXED IN CODE, awaiting in-game test
- PaTiAlerts filters could not be ticked again (PT-ALERTS-045) · PaTiAggro raw key "OTHER" (PT-TANK-065 retest) · PaTiAuras Restore
  Defaults in combat (PT-AURAS-124) · PaTiHeal target row dead/alive state (PT-HEAL-173) · PaTiChronicle Migrate/probe/death check
  (PT-CHRON-027 retest) · PaTiLead marker/note validation (unit tests only) · PaTiRota hidden-window repaint (PT-ROTA-071).
