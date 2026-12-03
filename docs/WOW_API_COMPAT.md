# WoW API compatibility — WoW Forever, Interface 16001

The suite targets **one** client: WoW Forever build 1.60.1.70009, Interface 16001. It has a modern engine
(C_* namespaces, BackdropTemplate) with classic-era game rules — so neither Retail nor Classic Era
documentation is automatically right. Record every verified fact here; unverified assumptions must say so.

Status legend: **verified** (observed in this client, with date) · **in use** (shipped code relies on it, no
explicit test recorded) · **assumed** (not yet used/tested).

## Facts

| API / behaviour | Status | Notes |
|---|---|---|
| `SetRaidTarget` from addon Lua | verified protected (before 2026-09-28) | PaTiLead (former PaTiGroup) uses `SecureActionButtonTemplate` `type=raidtarget` and a `/tm` macro instead |
| `SecureUnitButtonTemplate` with `[mod-]type<n>=spell`, `[mod-]spell<n>` | **verified 2026-09-28** (owner: Left and Shift+Right cast the chosen spell) | other combinations still to test |
| `SecureActionButtonTemplate` `type=raidtarget`, `action=set` | in use (PaTiLead, former PaTiGroup <= 0.4) | |
| `type=raidtarget` with `marker=0` clears the target's marker | assumed (PaTiLead Clear) | test Clear button + binding |
| `type=macro` with `macrotext` running `/tm` lines | assumed (PaTiLead Reset All, replaces the character macro) | test Reset All |
| Bindings.xml `CLICK <Button>:LeftButton` + `BINDING_NAME_CLICK ...` names | assumed (PaTiLead, PaTiRota) | check the key binding menu |
| `RAID_TARGET_1..8` global marker names | assumed (PaTiLead) | fallback: own L.MARKER_n |
| `UnitPosition("player")` outside instances | **verified 2026-10-17** (owner /dump, Dun Morogh): y -5621.8, x -359.7, z **0**, instance 0 | height is always 0. **Inside a dungeon blocked, verified 2026-10-17** (Die Halle der Thanen): only the 4th value (instance 3065), no x/y → no walked-path map in PaTiDungeon |
| `C_Map.GetBestMapForUnit("player")` | **verified 2026-10-17** outside: 1426 (Dun Morogh) | C_Map exists in this client; **inside a dungeon empty result** (verified 2026-10-17) |
| Position inside dungeons via other APIs | **verified blocked 2026-10-17** (owner, Die Halle der Thanen) | `GetSubZoneText()` "" at the tested spot, `GetMinimapZoneText()` = dungeon name; `Minimap:GetPingPosition()` after a self-ping does not change while walking; `GetPlayerFacing` restricted in instances (wiki). No walked-path map possible |
| `GetCursorPosition` + `GetEffectiveScale` → grid cell; raid target icon textures `Interface\TargetingFrame\UI-RaidTargetingIcon_1..8`, arrow `Interface\Minimap\MinimapArrow` + `SetRotation` | **verified 2026-10-17** (owner: drawn map PT-DUNGEON-073–087) | cursor → cell accurate, raid icons and the rotated arrow show |
| `SetPortraitTexture(texture, "<unit>target")` | assumed (PaTiGroup tank target portrait, 2026-10-17) | Blizzard unit frames use it in every client; takes the token, reads no unit data. PT-GROUP-243 |
| `SetPortraitTexture(texture, "nameplateN" / "target")`; `UnitIsUnit("nameplateN", "target")` | assumed (PaTiAggro enemy cards, 2026-11-11) | portrait of an enemy by its nameplate token; drawn only when the token or GUID changes. UnitIsUnit secret/missing → target not matched, not added twice. PT-AGGRO-034 |
| Resurrection IDs 2006 (Priest) and 2008 (Shaman), cast by name = highest rank | assumed (PaTiHeal click resurrect, 2026-10-17) | `/ph auras`-style check: PT-HEAL-166 |
| SecureActionButton `type=macro`, `macrotext` `/target party1target` + `/startattack` | assumed (PaTiGroup tank-target right click, 2026-10-17) | classic assist macro; set out of combat, token read at click time. PT-GROUP-245 |
| `DoEmote("OOM")` (voice emote /oom) from a button click | **verified 2026-10-17** (owner: "/oom works", PaTiHeal Mana button) | out of combat in a group; in combat untested. PT-HEAL-170 |
| `DoReadyCheck`, `C_PartyInfo.DoCountdown` | in use (PaTiLead) | leader/assistant only, `pcall` |
| `C_SpellBook.IsSpellKnown`, `C_Spell.GetSpellInfo` | in use (PaTiHeal) | `pcall`/existence-guarded; fallback `GetSpellInfo` |
| Spellbook scan: `C_SpellBook.GetSpellBookItemInfo` (modern) or `GetSpellBookItemName/Info` (classic) | assumed (PaTiHeal ranks) | pcall-guarded; no ranks shown if neither works |
| Casting a rank via spell attribute "Name(Rank n)" with the client's localized rank text | assumed (PaTiHeal ranks) | classic behaviour; test by choosing a low rank |
| `C_UnitAuras.GetAuraDataByIndex` / `UnitAura` with filter `HARMFUL|RAID` (= dispellable by you) | assumed (PaTiHeal dispel icons) | secret values skipped |
| `RAID_CLASS_COLORS[classFile]` for name colours | assumed (PaTiHeal) | falls back to the normal text colour |
| Greater Heal spell ID (rank 1) | **unknown** — not in PaTiHeal's list until confirmed | `/run print(C_Spell.GetSpellInfo(2060).name, C_Spell.GetSpellInfo(2061).name)` and look up Greater Heal |
| `C_Spell.GetSpellTexture` | assumed (PaTiHeal dropdown icons) | fallback `GetSpellTexture`; missing icon only hides the icon |
| `RegisterUnitWatch` / `UnregisterUnitWatch` on `SecureUnitButtonTemplate` rows | assumed (PaTiHeal) | fallback: Show/Hide out of combat only |
| Unassigned modifier click (e.g. Shift+Left with only Left bound) falls back to the plain `type1` binding or does nothing | **unknown** (PaTiHeal, same in 0.6.0) | test: bind only Left, Shift+Left-click a row |
| `C_AddOns.GetAddOnMetadata` | assumed (PaTiHeal debug) | fallback `GetAddOnMetadata` |
| `C_AddOns.IsAddOnLoaded`, `C_AddOns.GetAddOnInfo` (5th value = reason, e.g. `MISSING`, `DISABLED`) | assumed (PaTiTest, dev tool) | fallbacks `IsAddOnLoaded` / `GetAddOnInfo`, pcall-guarded |
| `geterrorhandler` / `seterrorhandler` (wrap, then call the previous handler) | assumed (PaTiTest, dev tool) | without them no Lua errors are counted |
| `PLAYER_LOGOUT` also fires on `/reload` (SavedVariables are written after it) | assumed (PaTiTest "after /reload" check) | standard client behaviour |
| Priest spell IDs 588, 1243, 21562, 14752, 27681, 976, 27683 (`C_Spell.GetSpellInfo`) | **verified 2026-09-28** (owner, deDE client) | PaTiAuras Priest profile |
| `C_UnitAuras.GetAuraDataByIndex` present, `issecretvalue` present | **verified 2026-09-28** (owner: `/pa debug`) | aura data values themselves not yet observed |
| Shaman spell IDs 24398, 974, 61295, 53390 | assumed | `/pa auras` as Shaman |
| `SecureActionButtonTemplate` `type1=spell` + `unit` casts on that unit without changing the target | assumed (PaTiAuras click-to-buff) | same mechanism as PaTiHeal's verified unit clicks |
| `UnitIsVisible(unit)` | assumed (PaTiAuras: members out of sight are no click target) | missing API → everyone counts as reachable |
| Secure attributes cannot change in combat, so a buff button cannot move to the next member mid-combat | rule of the secure system | PaTiAuras keeps the pre-combat target |
| Heal profile IDs: Shaman 974 Earth Shield, 61295 Riptide, dispels 526, 2870, 51886; Priest 139 Renew, 17 Power Word: Shield, 33076 Prayer of Mending, dispels 527, 528, 552 | assumed (PaTiHeal; PaTiAuras has no healing category since 2026-10-02) | unknown IDs only hide their entry; confirm with `/ph auras` |
| Aura filter `HELPFUL|PLAYER` returns only auras you cast | assumed (PaTiHeal HoTs) | readable foreign `sourceUnit` is skipped as a second guard |
| Dispel spells cast via the `spell` click attribute on the clicked unit (click dispel) | assumed (PaTiHeal) | same mechanism as the verified click heals |
| Key binding menu path "ESC > Key Bindings (Tastaturbelegung) > PaTiLead" (also PaTiRota) | **unknown** (PaTiLead/PaTiRota settings notes) | settings also name "ESC > Options > Key Bindings"; owner: report the real path |
| `## Notes-deDE` in the TOC shown on a German client | assumed (all addons) | fallback is the English `## Notes` |
| `UnitDetailedThreatSituation` | in use (PaTiAggro) | 3rd return = threat percent; secret values only reach the bar. Also read for party1-4/pet on your target ("Next" line): isTanking + scaled percent (100 = pulls) — **assumed** for party units in Forever; secret/error → "unclear" |
| `UNIT_MAXHEALTH` event | no longer used (PaTiAggro has no health bar since 2026-10-10) | |
| `C_Item.GetWeaponEnchantInfo()` **without a slot**, read like the classic tuple | **observed wrong 2026-09-30** (owner: Main Hand "Unknown" with and without Rockbiter) | the function exists in this client but does not answer that way |
| `GetWeaponEnchantInfo()` classic tuple (hasMainHand, ms left, charges, enchantID, then the off hand) | **observed wrong 2026-10-02** (owner `/pa auras`, Rockbiter on): `hasMainHand=false`, the other main-hand values nil | unreliable in Forever: PaTiAuras uses it only where the modern API is missing or unreadable, and then only to confirm an imbue |
| `C_Item.GetWeaponEnchantInfo(Enum.WeaponSlot.MainHand)` | **observed 2026-10-02** (owner, Rockbiter on): several entries, one with `hasEnchant=true`, `timeLeft=3524825` (ms ≈ 58.7 min), `enchantType=3`, `enchantID=29`, `enchantIconID=136086` | the source PaTiAuras asks first. `hasEnchant=true` + positive `timeLeft` is the most reliable "temporary imbue" signal. `enchantID=29` is **not** a universal Rockbiter ID — see the mapping row below |
| `Enum.WeaponSlot` / `Enum.ItemEnchantType` | **observed 2026-10-02** (owner screenshot): WeaponSlot MainHand=0, OffHand=1, Ranged=2; ItemEnchantType None=0, Permanent=1, Temporary=2, **Imbue=3** | the active Rockbiter came with `enchantType=3` = `Imbue` (corrected 2026-10-02; an earlier note wrongly said 3 is not in the enum). PaTiAuras accepts Temporary and Imbue; a positive `timeLeft` stays the primary signal |
| Rockbiter Weapon ↔ temporary enchant ID 29 | **owner observed 2026-10-02** (Forever, one test, the rank the owner cast; enchantIconID 136086) | used by PaTiAuras as the Forever-only mapping for the concrete Rockbiter watch (`Profiles/Shaman.lua` `enchantIDs = { 29 }`). Not universal: other ranks/clients may differ — an unmapped ID reads Unknown, never Active or Missing |
| Rockbiter Weapon spell ID 8017 (rank 1, classic data) | **assumed** | used only if the client resolves it (`C_Spell.GetSpellInfo`) and the spell is known; cast by name = highest rank. Confirm: `/pa auras` → `weapon ROCKBITER_WEAPON id=8017` + "Learned spells with icon 136086" |
| Secure click on a weapon line (`SecureActionButtonTemplate`, `type1=spell`, `spell1=<name>`, `unit=player`) to cast a weapon imbue | **unknown** (PaTiAuras 2026-10-02) | attributes set out of combat only; PT-AURAS-150–155 |
| Secure `cancelaura` with `spell2=<buff name>` (own buff/proc) | **unknown** (PaTiAuras 2026-10-02) | PT-AURAS-163/164 |
| Secure `cancelaura` with `target-slot2=16` (weapon imbue) | **observed broken 2026-10-02** (owner): Blizzard error `SecureTemplates.lua:478: attempt to index global 'CANCELABLE_ITEMS' (a nil value)` | Forever client bug; PaTiAuras offers no imbue right-click. Defining the global from an addon would taint the secure handler — not done |
| Active tracking: `C_Minimap.GetTrackingInfo` / `GetTrackingInfo` (list with active flag, spellID) or `GetTrackingTexture` (icon), `MINIMAP_UPDATE_TRACKING` | **unknown** (PaTiAuras 2026-10-02) | `/pa auras` prints which API answers and every type; PT-AURAS-170 |
| Tracking spell IDs Find Herbs 2383, Find Minerals 2580, Find Treasure 2481 | **assumed** (classic data) | offered only if the client resolves the ID and the spell is learned |
| Result in PaTiAuras | 2026-09-30 "Missing" with and without Rockbiter (the wrong tuple won; `enchantType=3` was also rejected) · **fix 2026-10-02 not yet tested in game** (PT-AURAS-052–057) | |
| Equipping / removing the main-hand weapon is seen (GetInventoryItemID + PLAYER_EQUIPMENT_CHANGED) | **observed 2026-09-30** (owner) | |
| `WEAPON_ENCHANT_CHANGED`, `WEAPON_SLOT_CHANGED` events | assumed, pcall-registered | 1 s fallback check |
| How the client identifies *which* imbue is on a weapon (enchant ID, name) | **unknown** | V1 only watches "imbue present"; needs `/pa auras` output with Flametongue/Windfury on |
| `UNIT_INVENTORY_CHANGED` / `PLAYER_EQUIPMENT_CHANGED` fire when an imbue is applied, expires or the weapon changes | assumed (PaTiAuras) | 2 s change check as fallback |
| `C_PaperDollInfo.GetTemporaryEnchantmentInfo` | **unknown**, not used | only reported by `/pa debug` |
| `GetInventoryItemID` + `GetItemInfoInstant` classID 2 = weapon (shield/held item → no imbue) | assumed (PaTiAuras) | unreadable → UNKNOWN instead of "missing" |
| `RegisterStateDriver(frame, "visibility", "[combat] hide; show")` on a plain holder frame hides its secure children in combat without addon code | assumed (PaTiAlerts click rows, 2026-10-14) | PT-ALERTS-096 |
| SecureActionButtons positioned in UIParent coordinates over rows of a non-secure window (not anchored to it) keep the window movable/hideable in combat | assumed (PaTiAlerts) | PT-ALERTS-097/098 |
| `UnitThreatSituation(unit, enemy)` returns 0-3/nil per enemy | assumed (PaTiAggro aggro) | PaTiChronicle also calls `UnitThreatSituation(unit)` without an enemy (highest status) on `UNIT_THREAT_SITUATION_UPDATE` for aggro moments; readable or secret counted by its probe (PT-CHRON-012) · pcall + secret check; missing/secret → UNKNOWN; `/paggro debug` shows presence |
| Nameplate unit tokens `nameplateN` + `NAME_PLATE_UNIT_ADDED/REMOVED` | assumed (PaTiAggro aggro) | pcall-registered; without them only target and party targets count |
| `partyNtarget` tokens and `UNIT_TARGET` | assumed (PaTiAggro aggro) | enemies nobody targets and without a nameplate stay invisible |
| `UnitCanAttack`, `UnitIsDead`, `UnitGUID` | assumed (PaTiAggro aggro) | GUID used only for de-duplication, secret → skipped; missing APIs → no enemies |
| Which of these threat/unit values are secret in combat | **unknown** | PaTiAggro shows "unclear" rows then |
| Yes/no API flags (`IsInInstance`, `UnitAffectingCombat`, `UnitIsGroupLeader` …) return true/false or 1/nil | **unknown which** | PaTiDungeon/PaTiLead/PaTiGroup accept both |
| `C_QuestLog.GetSelectedQuest`, `GetTitleForQuestID`, `GetQuestObjectives` | in use (PaTiQuest) | all `pcall`-guarded |
| `GetInstanceInfo`, `IsInInstance`, `GetNumGroupMembers`, `UnitIsGroupLeader` | in use (PaTiDungeon) | |
| `COMBAT_LOG_EVENT_UNFILTERED` for addons | **forbidden — verified 2026-10-19** (owner screenshot: "PaTiCompetition wurde geblockt … der Blizzard-UI vorbehalten" after registering it; pcall does not prevent the popup) | never register it; PaTiCompetition removed it. PT-COMP-001/003 |
| `C_DamageMeter` (Blizzard damage meter data, Retail 12.0) | **present — verified 2026-10-19** (owner SavedVariables): `GetAvailableCombatSessions`, `GetCombatSessionFromID`, `GetCombatSessionFromType`, `GetCombatSessionSourceFromID`, `GetCombatSessionSourceFromType`, `GetSessionDurationSeconds`, `IsDamageMeterAvailable`, `ResetAllCombatSessions`. **Probe 2026-10-19** (owner SavedVariables, Hall of the Thanes, 31 fights): available; types Absorbs, AvoidableDamageTaken, DamageDone, DamageTaken, Deaths, Dispels, Dps, EnemyDamageTaken, HealingDone, Hps, Interrupts; session types Current, Expired, Overall; `GetAvailableCombatSessions` → { sessionID, name, durationSeconds }; a session has `combatSources` (name, totalAmount, amountPerSecond, classFilename, isLocalPlayer, sourceGUID, …). **After a fight every value is readable; during a fight amounts, names and GUIDs are secret.** `GetCombatSessionFromID(id, type)` assumed by analogy (pcall). **Owner run 2026-10-20:** read that way, every one of 80 sessions came back without a party member (cause unknown: empty sources or other names); `GetCombatSessionFromType(Current, type)` right after combat is the read the probe saw players with, now the fallback; `run.meter.diag` records both | PaTiChronicle `Meter.lua`: contribution, read only out of combat, never reset. PT-CHRON-017, 075–077 |
| `PlayerModel` + `SetUnit(unit)` (3D character), `NumberFontNormalHuge` / `GameFontHighlight(Large)` | assumed (PaTiChronicle group result, report fonts) | the probe records whether they work (PT-CHRON-018); fallback: portrait, next smaller font |
| `ENCOUNTER_START` / `ENCOUNTER_END` (id, name, difficulty, size, success) / `BOSS_KILL` in 5-player dungeons | **registerable — verified 2026-10-19** (owner SavedVariables: RegisterEvent succeeded); whether they fire in 5-player dungeons **unknown** | fallback: manual "end run". PaTiChronicle test T2 |
| `UNIT_THREAT_SITUATION_UPDATE` | **registerable — verified 2026-10-19** (owner SavedVariables) | firing for party1-4 and a readable status in combat unknown (test T1) |
| `CombatLogGetCurrentEventInfo` | **absent — verified 2026-10-19** (owner SavedVariables) | matches the forbidden combat log |
| `UnitIsDeadOrGhost(party1-4)` on `UNIT_HEALTH` / `PLAYER_DEAD`, `UnitIsGhost("player")` after leaving a dungeon | assumed (PaTiChronicle) | deaths and wipes in the run report; readable or secret counted by the probe (PT-CHRON-013); a ghost run-back keeps the run "without gaps" |
| `time()` (epoch seconds) | assumed (PaTiChronicle) | run times that survive `/reload`; `GetTime()` only for aggro durations in memory |
| Combat-log `SPELL_INTERRUPT` / `PARTY_KILL` | not reachable: the combat log is forbidden (see above) | PT-COMP-025 retired |
| Fonts `GameFontNormalHuge`, `GameFontHighlightHuge`, `GameFontHighlightLarge` | assumed (PaTiChronicle end screen) | looked up in `_G`, missing → next smaller font. PT-COMP-020 |
| `UnitGroupRolesAssigned` | in use (PaTiHeal, PaTiLead, PaTiGroup) | may return NONE without LFG roles (PaTiGroup then shows "without role", never guesses); checked for secret values first |
| `GetTotemInfo(slot)`, `GetTotemTimeLeft(slot)`, `DestroyTotem`, `MAX_TOTEMS`, `*_TOTEM_SLOT` | **verified 2026-11-21** (owner, `/patitest totem`, build 16001) | all present; MAX_TOTEMS 4; FIRE=1, EARTH=2, WATER=3, AIR=4; GetTotemInfo gives name, start, duration (Searing 30 s, Stoneskin II 300 s). Right after placing, the name reads "Unbekannt" for ~0.1 s, then the real name follows (same start) |
| `PLAYER_TOTEM_UPDATE` (arg: slot) on place, expiry and destruction | **place + expiry verified 2026-11-21** (owner log: expiry 0.2 s after start + duration) · destruction still to verify (PT-TEST-023) | "destroyed" = slot empties well before start + duration |
| `/castsequence` (also as secure button `macrotext`) | command exists, verified 2026-11-21 (`SLASH_CASTSEQUENCE1`) · behaviour with totems still to verify (PT-TEST-026) | planned totem-set key |
| `SetMultiCastSpell(actionID, spellID)` + Call of the Elements (66842) | **verified 2026-12-03** (owner screenshots, out of combat): `SetMultiCastSpell` exists and returns without error/block out of combat; Call of the Elements slots `133`=Fire, `134`=Earth, `135`=Water, `136`=Air (`132 + slot`); stores highest learned rank spell ID (e.g. 8154 Stoneskin Rank 2) | PaTiTotem syncs slots 133–136 out of combat on set switch/change (PT-TOTEM-053) |
| `issecretvalue` | assumed present only in clients with restricted values | code treats a missing function as "nothing is secret" |
| `BackdropTemplate` | in use (all) | |
| `GLOBAL_MOUSE_DOWN` event | assumed (PaTiShared popup, `pcall`-registered) | popup still closes by click/ESC without it |
| `Texture:SetRotation` | assumed (PaTiShared line icons) | verify × and ▾ render |
| `FontString:GetUnboundedStringWidth` | assumed, fallback `GetStringWidth` | |
| XML `<Script file>` inside an addon passes `(addonName, ns)` | **verified 2026-09-28** (PaTiHeal with embedded PaTiShared loaded without Lua errors) | |
| CJK glyphs via Blizzard font objects on a deDE client | assumed | manual font test |

## Clickable targeting from the PaTiAggro aggro panel (F17) — investigation 2026-09-29

Owner wish: click a "lost enemy" row → that enemy becomes the target. Investigated from the secure-system rules
(below); **nothing of this was tried in the Forever client** — each point is ASSUMPTION / NOT YET VERIFIED there.

| Question | Finding |
|---|---|
| `SecureActionButtonTemplate` with `type1=target`, `unit=nameplate3` | Targets on a hardware click, also in combat, if the attributes were set out of combat. The token is read at click time: the click hits whatever unit is `nameplate3` *then*. |
| Can nameplate tokens change their unit during combat? | Yes — a plate is released (NAME_PLATE_UNIT_REMOVED) and reused for another unit (…_ADDED). A button bound to a token follows the token, not the enemy. |
| Change `unit`/`type` of a secure button in combat | Not allowed from addon code (protected attributes; `ADDON_ACTION_BLOCKED`). |
| Move, show/hide, resize a secure button in combat | Not allowed from addon code (protected frame). |
| Tell secure code in combat which enemy is "lost" | No channel: threat is known only to addon (insecure) code; macro conditions and SecureHandler snippets have no threat or "target of" condition, and insecure code cannot write attributes of protected frames in combat. |
| Variant A — one fixed secure button per nameplate token | Possible, but its position is fixed at combat start while the aggro rows are sorted and change in combat → a row would sit over the button of a different token → **wrong enemy**. Showing all enemy plates as fixed rows avoids that, but is the "six bars" threat list the owner rejected, and still needs secure layout via state drivers (≈0.2 s lag). Rejected. |
| Variant B — stable tokens `target`, `party1target`…`party4target` | The same mapping problem: which row shows which token is decided in combat. Rejected. |
| Variant C — other official secure way | None found: every secure target path needs the unit decided out of combat or by the player (click on the unit itself). |
| `IsForbidden()` on nameplates | Blizzard can mark plates forbidden (e.g. friendly plates in instances on Retail). Addon code must not touch them; PaTiAggro skips them. |

**Result: TECHNICALLY BLOCKED** for "click a row of the compact, sorted aggro list in combat". Implemented instead
(the safe fallback): the problem row's number above the nameplate of that enemy, coloured by state (`PaTiAggro/Plates.lua`, our
own child frame of the plate). The player clicks that nameplate; Blizzard's own click targets exactly that enemy.

| API / behaviour | Status | Notes |
|---|---|---|
| `C_NamePlate.GetNamePlateForUnit(unit)` returns the plate frame | assumed (PaTiAggro markers) | pcall-guarded; missing API → no markers |
| A child frame of a nameplate moves and hides with it and does not taint | assumed (PaTiAggro markers) | taint log test required |

## Window opacity, snapping, PaTiSuite (2026-09-30)

| API / behaviour | Status | Notes |
|---|---|---|
| `SetBackdropColor` alpha on a frame with secure children, also in combat | assumed (all windows) | not a protected property; only changed from settings |
| Window snapping at drag end | **observed not working 2026-09-30** (owner) | removed instead of debugged (not needed) |
| PaTiSuite show/hide of single windows, Show all, Hide all | **observed working 2026-09-30** (owner) | the two buttons are now one dynamic button; compact entries, horizontal layout and collapse added 2026-10-02 (not yet tested) |
| `GameTooltip:SetOwner(frame, "ANCHOR_NONE")` + `SetPoint` beside the frame (PaTiShared `UI.SetTooltip`); GameTooltip stays on screen (clamped) | **assumed** (2026-10-02) | PT-SUITE-140–143, PT-AURAS-161/162 |
| PaTiSuite: show/hide at the first `PLAYER_ENTERING_WORLD` (after every addon's `PLAYER_LOGIN`) | **assumed** (2026-10-02) | restores the remembered visibility once per login; PT-SUITE-130–136 |
| A HIGHLIGHT-layer texture on a Button is drawn above its FontStrings | **observed 2026-09-30** (PaTiSuite hover unreadable) | use a BACKGROUND texture on OnEnter |
| `HookScript("OnShow"/"OnHide")` on another addon's window (also windows with secure children) | assumed (PaTiSuite) | post-hooks only, nothing secure is called |

## Suite rework 2026-10-02 — heal target, party awareness, skill priority

Everything here is **ASSUMPTION / NOT YET VERIFIED** in the Forever client (code review + CI only); each row names the
in-game test that confirms it.

| API / behaviour | Status | Notes |
|---|---|---|
| `SecureHandlerStateTemplate` + `RegisterStateDriver` / `UnregisterStateDriver` exist | **assumed** (PaTiHeal heal target) | the same Blizzard file as `RegisterUnitWatch`, which PaTiHeal already uses; `CreateFrame` is pcall-guarded — without it the heal target updates only out of combat. `/ph debug` prints "driver yes/no" (PT-HEAL-130) |
| Macro conditions `[@target,help,nodead]` in a state driver: friendly player or NPC you can assist, alive | **assumed** | PT-HEAL-131–135 |
| Restricted snippet (`_onstate-…`) may Show/Hide the target row, `ClearAllPoints`/`SetPoint` the player row and `SetHeight` the window (protected via its secure children) in combat | **assumed** — Blizzard's documented way for secure layout | if the client refused, the row would still appear but the window not grow until combat ends; PT-HEAL-137, taint PT-HEAL-146 |
| Party rows anchored to the row above them follow when the player row is moved by the snippet | **assumed** | PT-HEAL-137, PT-HEAL-144 |
| `UnitLevel("target")` (-1 / 0 = boss or unknown) | **assumed** | shown as "??"; secret → no number (PT-HEAL-142) |
| `UnitIsPlayer`, `UnitCanAssist` | **assumed** (PaTiHeal) | NPC targets get no "offline" and no class colour; `UnitCanAssist` only in the no-driver fallback |
| `HELPFUL|PLAYER` / `HARMFUL|RAID` aura filters on `target` | **assumed** | HoTs and dispels on the heal target (PT-HEAL-140/141) |
| `partyNtarget` / `raidNtarget` tokens, `UNIT_TARGET`, `UnitName`/`GetRaidTargetIndex` on them | **assumed** (PaTiGroup tank target) | out of range they may not exist → "no target" (PT-GROUP-231–234) |
| `PLAYER_ROLES_ASSIGNED`, `ROLE_CHANGED_INFORM` | **assumed**, pcall-registered (PaTiGroup) | roster events also repaint |
| `C_Spell.GetSpellCooldown(id)` → `{ startTime, duration }` or `GetSpellCooldown(id)` → start, duration | modern **present (owner 2026-10-03)**, readability in combat see below (PaTiRota) | pcall-guarded; secret → "unclear", never READY (PT-ROTA-004, 030–034) |
| `C_Spell.IsSpellHarmful(id)` / `IsHarmfulSpell(name)` | **works (owner 2026-10-07: Shadow Bolt reported as harmful)**; which of the two answered is not logged | PaTiAuras refuses attack spells in "My auras" (Shadow Bolt); pcall-guarded, missing API → accepted as before |
| `UNIT_SPELLCAST_SUCCEEDED` (player) + `GetWeaponEnchantInfo` enchant ID after the cast | **unverified** (2026-10-06) | PaTiAuras learns a listed weapon imbue's enchant ID from your own cast (OwnList.lua); secret IDs are never learned |
| Spell 61304 as the global-cooldown reference | **assumed** (modern-client convention) | unknown/unreadable → a cooldown ≤ 1.5 s counts as GCD (PT-ROTA-032) |
| `C_Spell.IsSpellUsable` (true/false) or `IsUsableSpell` (1/nil) | **assumed** (PaTiRota) | false → "not usable", never recommended (PT-ROTA-035) |
| `GetCursorInfo()` while dragging a spell from the spellbook: `"spell", index, bookType, spellID` | **assumed** (PaTiRota settings) | without the 4th value the spellbook index is resolved; `ClearCursor` afterwards (PT-ROTA-022) |
| `SecureActionButtonTemplate` `type1=spell`, `spell1=<name>` cast on the current target | **assumed** for PaTiRota | same mechanism as PaTiAuras' self casts; PT-ROTA-040–042 |
| A CLICK key binding on a hidden secure button (empty slot, hidden window) | **unknown** (PaTiRota) | PT-ROTA-045 |
| `UnitIsUnit("raidN", "player")` | **assumed** (PaTiGroup) | your own unit events arrive as `player` in a raid; secret → not matched |
| Restricted snippet acting on the PaTiHeal window (plain PaTiShared frame with secure children) | **observed failing 2026-10-03** (owner): `RestrictedFrames.lua:478: Invalid relative frame handle` — the window is no valid relative frame in the restricted environment | fixed: the snippet only shows/hides the target row and anchors the player row to it; the window height follows out of combat (PT-HEAL-131 retest, PT-HEAL-137) |
| `RegisterForClicks("AnyUp", "AnyDown")` on SecureActionButtons fires once (filtered by `ActionButtonUseKeyDown`) | **assumed** (PaTiLead, PaTiAuras, PaTiRota) | if it fired twice, a cast would repeat — watch for double casts in PT-ROTA-040, PT-LEAD-050 |
| PaTiRota, owner-observed 2026-10-03 (Blitzschlag 403, Erdschock 8042): `C_Spell.GetSpellCooldown` present; usable API `C_Spell` present; both spells `known=true`; out of combat both READY with the old adapter; GCD reference 61304 not readable; in combat both UNKNOWN with the old adapter, no API call error; the fixed secure cast buttons cast both spells in combat | **verified 2026-10-03** (owner) | PT-ROTA-004, PT-ROTA-040 |
| Cause of the UNKNOWN in combat | code: the old adapter returned `C_Spell.GetSpellCooldown`'s values as soon as a table came back and never asked `GetSpellCooldown` | fixed 2026-10-03: `Logic.ReadCooldown` — first source with readable numbers wins (modern, then legacy) |
| `C_Spell.GetSpellCooldown` returns secret values in combat | **strongly suspected**, not yet verified: matches the observed READY → UNKNOWN transition; the exact raw readability per API is pending the new `/prota debug` (per API: start/duration readable \| secret \| missing) | PT-ROTA-036; update this row after the owner's retest |
| `GetSpellCooldown` (legacy) | **not present (owner `/prota debug` 2026-10-03, build 70205: "legacy no")** — no fallback possible | if it is: PaTiRota uses it (`source legacy`); if not: no bypass, the state reads "unreadable in combat" (PT-ROTA-037) |
| `isActive` / `isOnGCD` fields of the modern cooldown info | **unknown** | only shown by `/prota debug` when present and readable; never used for a decision until confirmed |
| A Blizzard `Cooldown` widget (`CooldownFrameTemplate`) showing secret cooldown values (`SetCooldown` with the raw values, or `SetCooldownFromDurationObject` + `C_Spell.GetSpellCooldownDuration`) | **assumed** — the way Blizzard shows secret values to the player (widgets may take them) | PaTiRota cooldown clock; PT-ROTA-038 |
| Client build | **observed 2026-10-03: 1.60.1 build 70205** (owner `/prota debug`), was 70009 | Interface stays 16001 |
| `C_AssistedCombat` (Blizzard's own rotation helper) | **present but not available (owner `/dump` 2026-10-03)**: functions `IsAvailable`, `GetActionSpell`, `GetNextCastSpell`, `GetRotationSpells` exist; `IsAvailable()` → `false, "WRONG_WORLD_STATE_EXPRESSION"`, `GetNextCastSpell()` → empty | switched off in this client — not usable for PaTiRota |
| `Button:SetEnabled()` on a plain button inside a window with secure children, in combat | **observed blocked** (taint.log 2026-09-28: "An action was blocked in combat because of taint … Button:SetEnabled()") | PaTiLead fixed 2026-10-03: no `SetEnabled` in combat; rule for all windows with secure children |

## Client news (weekly audit)

Status of everything here: **assumed / reported** (web sources, not observed in this client) unless the owner confirms it.

- 2026-11-08 (research repeated with more searches; first attempt had only two):
  - WoW Forever is live since 2026-11-04. Blizzard posted hotfix notes "WoW: Forever Hotfixes" for Nov 5 and Nov 6 2026 — quests, loot,
    spawns, some class tweaks; **no addon-API item** (https://news.blizzard.com/en-gb/article/24315281/wow-forever-hotfixes-november-6-2026).
  - Build: a tracker lists 1.60.1.70862 as current with no notes (https://forevermastery.com/en/guides/wow-forever-patch-notes); the
    earlier "70790" could not be confirmed. Earlier betas: 69913, 69977, 70291. Interface 16001 is what addon authors list. See F37.
  - Midnight's addon restrictions (secret values; combat log closed to addons) carry over to Forever, per community guides
    (https://wowforevertierlist.com/addons/restrictions, https://wowforeverguides.com/addons/patterns) — matches our rules in AGENTS.md
    (§8 secret values, no `COMBAT_LOG_EVENT_UNFILTERED`). Testers report `UnitHealth("player")` secret in combat.
  - 1.60.1 API notes (via search summary; the wiki itself is not reachable from the audit session): trial accounts cannot send
    addon messages; **`GetFrameStrata` can return a secret value**; Edit Mode layouts per input device
    (https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes/notes). Relevant to F40: PaTiAlerts `Clicks.lua:78` and PaTiGroup
    `PaTiGroup.lua:311` pass `window:GetFrameStrata()` straight into `SetFrameStrata` (allowed for widgets, but unverified).
  - Known launch issues (PvP vendors, bank pages, a Razorfen Kraul cauldron) are not addon-related
    (https://www.warcrafttavern.com/forever/news/pvp-vendors-unavailable-other-known-issues-in-wow-forever/).
  - Retail/Classic Era notes are not applied.

## Rules that hold regardless of client

- Protected functions and secure attributes: never during `InCombatLockdown()`.
- Secret values: hand to widgets only; no arithmetic/comparison/string operations.
- No automation: one hardware click → one explicit action chosen earlier by the player.
- Aura APIs: `C_UnitAuras.GetAuraDataByIndex` if present, else `UnitAura` (PaTiAuras `AuraScan.lua`, PaTiHeal `Dispels.lua`).
  Which one this client offers is unconfirmed — `/pa auras` prints it.
- Addon communication (`C_ChatInfo.SendAddonMessage`, prefix registration): not used yet; verify limits in this client before designing a protocol.
- `SendChatMessage` (PaTiSocial buttons, PaTiHeal Mana button): only from a button click (hardware event; SAY needs one
  in modern clients), wrapped in `pcall`. Unconfirmed in this client: a party message from a click during combat, and
  whether `UnitPower("player", 0)` is readable (not secret) in combat — PT-HEAL-158 checks both.
- Secure child button with `useparent-unit = true` (PaTiHeal click dispel on the debuff icons): takes the unit of its
  secure parent row at click time, so it follows the row order. Standard SecureTemplates behaviour; unconfirmed in
  this client (PT-HEAL-163).

## How to verify something

In game: `/run print(C_X and C_X.Fn and "yes" or "no")`, or `/dump C_X.Fn(...)`. Record result + date + build in the table.
