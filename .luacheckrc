-- Luacheck for all PaTi repositories. Run through tools/check.sh (from the code root, so the
-- per-addon patterns below match "PaTiAddons/<Addon>/...").
-- WoW runs Lua 5.1. Do not silence warnings globally; allow names deliberately.
std = "lua51"

-- Existing files use long one-line statements; wrapping them is a follow-up, not a lint failure.
-- New code should stay below ~120 characters (docs/ARCHITECTURE.md).
max_line_length = false

-- Unused `self` in WoW script handlers (e.g. OnEvent(self, event)) is the normal signature.
ignore = { "212/self" }

exclude_files = { "**/.git/**", "**/dist/**" }

-- WoW API used by the suite. Before adding a name, confirm it exists in the Interface 16001
-- client (docs/WOW_API_COMPAT.md). Keep alphabetical.
read_globals = {
    "C_AddOns", "C_Item", "C_NamePlate", "C_PaperDollInfo", "C_PartyInfo", "C_QuestLog", "C_Spell", "C_SpellBook",
    "C_Minimap", "C_TooltipInfo", "C_UnitAuras", "GetNumTrackingTypes", "GetTrackingInfo", "GetTrackingTexture",
    "CreateFrame", "CreateMacro", "DoReadyCheck", "EditMacro",
    "GameTooltip", "geterrorhandler", "GetAddOnMetadata", "GetBindingAction", "GetBuildInfo", "GetCurrentBindingSet", "GetInstanceInfo",
    "GetCursorPosition", "GetLocale", "GetMacroIndexByName", "GetMacroInfo", "GetNumGroupMembers", "GetSpellInfo", "GetSpellTexture", "SetPortraitTexture",
    "InCombatLockdown", "IsAltKeyDown", "IsControlKeyDown", "IsInGroup", "IsInInstance", "IsShiftKeyDown",
    "LOCALIZED_CLASS_NAMES_MALE", "RegisterUnitWatch", "UnregisterUnitWatch",
    "DebuffTypeColor", "Enum", "GetNumSpellTabs", "GetSpellBookItemInfo", "GetSpellBookItemName", "GetSpellTabInfo",
    "GetInventoryItemID", "GetInventoryItemTexture", "GetItemInfoInstant", "GetWeaponEnchantInfo",
    "ClearCursor", "GetCursorInfo", "GetSpellCooldown", "IsUsableSpell", "RegisterStateDriver", "SecureCmdOptionParse", "UnregisterStateDriver", "UnitCanAssist", "UnitIsPlayer", "UnitIsUnit", "UnitLevel",
    "GetTime", "UnitAura", "issecretvalue", "IsInRaid", "GetSpecialization", "GetSpecializationInfo", "GetRaidTargetIndex", "GetBindingKey", "RAID_CLASS_COLORS", "UnitIsVisible",
    "SaveBindings", "SetBinding", "SetBindingClick",
    "UIParent", "UISpecialFrames", "hooksecurefunc", "ShowUIPanel", "IsHarmfulSpell", "IsPassiveSpell",
    "UnitAffectingCombat", "UnitClass", "UnitDetailedThreatSituation", "UnitExists", "UnitGroupRolesAssigned",
    "UnitCanAttack", "UnitGUID", "UnitIsDead", "UnitThreatSituation",
    "UnitHealth", "UnitHealthMax", "UnitIsConnected", "UnitIsDeadOrGhost", "UnitIsGroupAssistant",
    "UnitIsGroupLeader", "UnitName", "UnitPower", "UnitPowerMax", "UnitPowerType",
    "tinsert", "unpack",
}

-- Slash command registration writes into this Blizzard table.
globals = { "SlashCmdList" }

-- Globals an addon may create: its SavedVariables, SLASH_* names and binding functions — nothing else.
-- PaTiAlertsAPI: the one cross-addon global (AGENTS.md §3) — created by PaTiAlerts, only read (optionally) by producers.
-- PaTiHeal SendChatMessage + DoEmote("OOM"): only the Mana button click (ManaCall.lua, owner 2026-10-14 / 2026-10-17).
files["**/PaTiHeal/**/*.lua"] = { globals = { "PaTiHealDB", "SLASH_PATIHEAL1", "SLASH_PATIHEAL2" },
    read_globals = { "PaTiAlertsAPI", "DoEmote", "SendChatMessage" } }
files["**/PaTiAggro/**/*.lua"] = { globals = { "PaTiAggroDB", "SLASH_PATIAGGRO1", "SLASH_PATIAGGRO2", "SLASH_PATIAGGRO3" },
    read_globals = { "PaTiAlertsAPI" } }
files["**/PaTiQuest/**/*.lua"] = { globals = { "PaTiQuestDB", "SLASH_PATIQUEST1", "SLASH_PATIQUEST2" } }
files["**/PaTiDungeon/**/*.lua"] = { globals = { "PaTiDungeonDB", "SLASH_PATIDUNGEON1", "SLASH_PATIDUNGEON2" } }
files["**/PaTiAuras/**/*.lua"] = { globals = { "PaTiAurasDB", "SLASH_PATIAURAS1", "SLASH_PATIAURAS2" }, read_globals = { "PaTiAlertsAPI" } }
files["**/PaTiAlerts/**/*.lua"] = { globals = { "PaTiAlertsDB", "SLASH_PATIALERTS1", "SLASH_PATIALERTS2", "PaTiAlertsAPI" } }
-- PaTiSuite: reload button at the minimap (owner 2026-11-29): Minimap anchor + ReloadUI on click (not in combat).
files["**/PaTiSuite/**/*.lua"] = { globals = { "PaTiSuiteDB", "SLASH_PATISUITE1", "SLASH_PATISUITE2" },
    read_globals = { "Minimap", "ReloadUI" } }
-- PaTiSocial: DoEmote and SendChatMessage only from a button click (one click = one action; owner 2026-10-02).
files["**/PaTiSocial/**/*.lua"] = { globals = { "PaTiSocialDB", "SLASH_PATISOCIAL1", "SLASH_PATISOCIAL2" },
    read_globals = { "DoEmote", "SendChatMessage" } }
-- PaTiFish (new 2026-11-20): fishing helper; secure cast/lure/gear buttons, nothing casts or equips by itself. The
-- sound CVars are changed only while fishing (setting "Louder splash") and restored afterwards; SoftTargetInteract
-- only by the player's click on its setting.
files["**/PaTiFish/**/*.lua"] = { globals = { "PaTiFishDB", "SLASH_PATIFISH1", "SLASH_PATIFISH2" },
    read_globals = { "PaTiAlertsAPI", "GetNumSkillLines", "GetSkillLineInfo", "C_Container", "GetContainerNumSlots",
        "GetContainerItemID", "GetItemCount", "GetItemCooldown", "GetBindingText", "GetCVar", "SetCVar", "UnitChannelInfo",
        "IsFishingLoot", "GetNumLootItems", "GetLootSlotInfo", "GetLootSlotLink", "GetItemIcon", "GetItemInfo",
        "Minimap", "GetItemSubClassInfo", "SetOverrideBindingClick", "ClearOverrideBindings" } }
-- PaTiSuiteWindows: the window registry (frames only) of the embedded PaTiShared copies (AGENTS.md §3).
files["**/Shared/Suite.lua"] = { globals = { "PaTiSuiteWindows" } }
files["**/PaTiShared/src/Suite.lua"] = { globals = { "PaTiSuiteWindows" } }
-- PaTiLead (the former PaTiGroup, renamed 2026-10-02): PaTiLead_Toggle is the key binding function (Bindings.xml).
-- SendChatMessage: only the click of the Sheep / Re-sheep buttons (one click = one line, owner 2026-11-18).
files["**/PaTiLead/**/*.lua"] = { globals = { "PaTiLeadDB", "SLASH_PATILEAD1", "SLASH_PATILEAD2", "PaTiLead_Toggle" },
    read_globals = { "SendChatMessage" } }
-- PaTiGroup (new 2026-10-02): party awareness, display only.
files["**/PaTiGroup/**/*.lua"] = { globals = { "PaTiGroupDB", "SLASH_PATIGROUP1", "SLASH_PATIGROUP2", "SLASH_PATIGROUP3" } }
-- PaTiRota (new 2026-10-02): own skill priority; fixed secure cast buttons, nothing casts by itself.
files["**/PaTiRota/**/*.lua"] = { globals = { "PaTiRotaDB", "SLASH_PATIROTA1", "SLASH_PATIROTA2" } }
-- PaTiChronicle (formerly PaTiCompetition, renamed 2026-10-19): dungeon run chronicle, display only. C_DamageMeter:
-- only checked for presence and read guarded (the combat log is reserved for the Blizzard UI in this client).
-- SLASH_PATICHRONICLE3 = the old /pcomp, kept until 0.3.0.
files["**/PaTiChronicle/**/*.lua"] = {
    globals = { "PaTiChronicleDB", "SLASH_PATICHRONICLE1", "SLASH_PATICHRONICLE2", "SLASH_PATICHRONICLE3",
        "PaTiChronicle_Toggle" },
    read_globals = { "C_DamageMeter", "time", "UnitIsGhost", "Minimap" } }

-- PaTiTest (developer tool, own repo, never released; owner 2026-11-08): self-check of the installed addons. Reads the addon list,
-- SLASH_* globals and the PaTiSuiteWindows registry; wraps the error handler to count Lua errors (AGENTS.md §3).
files["**/PaTiTest/**/*.lua"] = { globals = { "PaTiTestDB", "SLASH_PATITEST1" },
    read_globals = { "PaTiSuiteWindows", "seterrorhandler", "date", "time", "GetAddOnInfo", "IsAddOnLoaded",
        -- /patitest totem (owner 2026-11-21, F27): the player's own totem slots and whether /castsequence exists.
        "GetTotemInfo", "GetTotemTimeLeft", "DestroyTotem", "MAX_TOTEMS", "SLASH_CASTSEQUENCE1", "SecureCmdList" } }

-- PaTiTotem (owner 2026-11-21, F27; Call of the Elements multicast sync 2026-12-03).
files["**/PaTiTotem/**/*.lua"] = { globals = { "PaTiTotemDB", "SLASH_PATITOTEM1", "SLASH_PATITOTEM2" },
    read_globals = { "GetTotemInfo", "SetMultiCastSpell" } }

-- Specs run under tools/lua/test.lua (busted-compatible); mocks install WoW functions as globals.
files["**/tests/**/*.lua"] = { std = "+busted", globals = { "GetLocale", "InCombatLockdown" } }

-- Tooling runs outside WoW (plain Lua 5.1 / LuaJIT).
files["**/tools/**/*.lua"] = { std = "+luajit" }
