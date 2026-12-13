
--[[
+----------------------------------------------------------------------------------------------------------------+
| ZJCombatLog - Adds explanatory lines to the combat log                                                         |
+----------------------------------------------------------------------------------------------------------------+
|   Effect ends        - "Imoen- Haste wore off" / "Gibberling- Blindness wore off"                              |
|   Failed saves       - "Gnoll- Failed save vs. Spell against Sleep"                                             |
|   Save rolls         - "Gnoll- Saved vs. Spell against Sleep: rolled 15 -2 spell = 13, needed 13"              |
|   Damage             - "Minsc- Hit by Fireball: ~24 fire, 50% resisted -> 12"                                  |
|   Immunities         - "Skeleton- Unaffected by Sleep: immune to sleep"                                        |
|   Weapon ineffective - "Minsc- Long Sword is ineffective against Werewolf: it requires a +1 weapon or better"  |
+----------------------------------------------------------------------------------------------------------------+
|   Everything here is built on existing EEex hooks:                                                             |
|                                                                                                                |
|     * Effect ends / failed saves compare each creature's timed effect list before and after the engine         |
|       resolves it (EEex_Opcode_AddDeferredListsResolvedListener). An effect that carries a saving throw and    |
|       shows up in the list can only have got there because the save was failed.                                |
|                                                                                                                |
|     * Immunities need to see effects the engine is about to throw away, so the module gives every creature     |
|       an op403 (ScreenEffects) effect that points at ZJCLSCRN(). That function never blocks anything, it only  |
|       looks. The op403 effect is saved with the creature like any other effect.                                |
|                                                                                                                |
|     * Failed saves against effects that never stay in the list, (damage, instant death), are worked out by     |
|       the same op403 screen, as the effect is added, (see ZJCombatLog_Private_RollSave()).                     |
|                                                                                                                |
|     * Save rolls use the same screen: it runs inside CGameEffect::CheckAdd, before CheckSave, which rolls      |
|       nothing itself but reads the d20s the creature keeps, (m_saveVSSpellRoll, ...), so they are the ones     |
|       about to be used.                                                                                        |
|                                                                                                                |
|     * Weapon ineffective wraps EEex_Opcode_Hook_OnAfterSwingCheckedOp248() / ...Op249().                       |
+----------------------------------------------------------------------------------------------------------------+
--]]

-------------
-- Options --
-------------

ZJCombatLog_Private_Enable = EEex_Options_Register("ZJCombatLog_Enable", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log" }),
	["onChange"] = function(self, oldValue) ZJCombatLog_Private_OnScreenOptionChanged() end,
}))

-- Report buffs / conditions ending
ZJCombatLog_Private_ReportEffectEnds = EEex_Options_Register("ZJCombatLog_ReportEffectEnds", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Effect Ends" }),
}))

-- Report failed saving throws
ZJCombatLog_Private_ReportFailedSaves = EEex_Options_Register("ZJCombatLog_ReportFailedSaves", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Failed Saves" }),
	["onChange"] = function(self, oldValue) ZJCombatLog_Private_OnScreenOptionChanged() end,
}))

-- Report every saving throw with its roll and modifiers, (uses the op403 effect of the immunities)
ZJCombatLog_Private_ReportSaveRolls = EEex_Options_Register("ZJCombatLog_ReportSaveRolls", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Save Rolls" }),
	["onChange"] = function(self, oldValue) ZJCombatLog_Private_OnScreenOptionChanged() end,
}))

-- Report damage by type, and how much resistance took off, (uses the op403 effect of the immunities)
ZJCombatLog_Private_ReportDamage = EEex_Options_Register("ZJCombatLog_ReportDamage", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Damage" }),
	["onChange"] = function(self, oldValue) ZJCombatLog_Private_OnScreenOptionChanged() end,
}))

-- Report why a spell did nothing, (adds an op403 effect to every creature)
ZJCombatLog_Private_ReportImmunities = EEex_Options_Register("ZJCombatLog_ReportImmunities", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Immunities" }),
	["onChange"] = function(self, oldValue) ZJCombatLog_Private_OnScreenOptionChanged() end,
}))

-- Report why a weapon is ineffective
ZJCombatLog_Private_ReportIneffectiveWeapons = EEex_Options_Register("ZJCombatLog_ReportIneffectiveWeapons", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Ineffective Weapons" }),
}))

-- Report how picking a pocket, setting a snare, opening a lock and disarming a trap went, with the chance it had
ZJCombatLog_Private_ReportThieving = EEex_Options_Register("ZJCombatLog_ReportThieving", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Report Thieving" }),
}))

-- Only print lines where the party is on one end of what happened
ZJCombatLog_Private_PartyOnly = EEex_Options_Register("ZJCombatLog_PartyOnly", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Party Only" }),
}))

-- Seconds before an identical line may be printed again. At least 1: a spell is made of many effects that all arrive
-- in the same tick, and each would print the same line.
ZJCombatLog_Private_RepeatDelay = EEex_Options_Register("ZJCombatLog_RepeatDelay", EEex_Options_Option.new({
	["default"]  = 20,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Combat Log Module: Repeat Delay" }),
}))

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_CombatLog_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportEffectEnds",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportEffectEnds",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportEffectEnds_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportFailedSaves",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportFailedSaves",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportFailedSaves_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportSaveRolls",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportSaveRolls",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportSaveRolls_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportDamage",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportDamage",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportDamage_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportImmunities",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportImmunities",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportImmunities_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportIneffectiveWeapons",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportIneffectiveWeapons",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportIneffectiveWeapons_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_ReportThieving",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportThieving",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_ReportThieving_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_PartyOnly",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_PartyOnly",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_PartyOnly_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCombatLog_RepeatDelay",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CombatLog_RepeatDelay",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CombatLog_RepeatDelay_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
	},
} end)

-- Whether a report option is on, (and the module itself)
function ZJCombatLog_Private_IsOn(option)
	return ZJCombatLog_Private_Enable:get() ~= 0 and option:get() ~= 0
end

---------------
-- Constants --
---------------

-- Name of the global function op403 calls; must be 8 characters or less, and ALL UPPERCASE
ZJCombatLog_Private_ScreenName = "ZJCLSCRN"

-- Opcodes worth naming on their own. Used to describe op101 immunities,
-- and to label effects that don't come from a named spell or item.
ZJCombatLog_Private_OpcodeNames = {
	[  3] = "berserk",
	[  5] = "charm",
	[ 13] = "instant death",
	[ 24] = "fear",
	[ 25] = "poison",
	[ 38] = "silence",
	[ 39] = "sleep",
	[ 40] = "slow",
	[ 45] = "stun",
	[ 55] = "instant death",
	[ 74] = "blindness",
	[ 76] = "feeblemind",
	[ 78] = "disease",
	[ 80] = "deafness",
	[109] = "hold",
	[128] = "confusion",
	[134] = "petrification",
	[135] = "polymorph",
	[154] = "entangle",
	[157] = "web",
	[158] = "grease",
	[175] = "hold",
	[185] = "hold",
	[209] = "instant death",
	[211] = "imprisonment",
	[213] = "maze",
	[216] = "level drain",
	[238] = "disintegration",
}

ZJCombatLog_Private_SchoolNames = {
	[1] = "Abjuration",
	[2] = "Conjuration",
	[3] = "Divination",
	[4] = "Enchantment",
	[5] = "Illusion",
	[6] = "Evocation",
	[7] = "Necromancy",
	[8] = "Alteration",
}

-- { m_savingThrow bit, display name, the save it has to reach, the creature's d20 for it }
ZJCombatLog_Private_SaveTypes = {
	{ 0x01, "Spell",     "m_nSaveVSSpell",  "m_saveVSSpellRoll"  },
	{ 0x02, "Breath",    "m_nSaveVSBreath", "m_saveVSBreathRoll" },
	{ 0x04, "Death",     "m_nSaveVSDeath",  "m_saveVSDeathRoll"  },
	{ 0x08, "Wand",      "m_nSaveVSWands",  "m_saveVSWandsRoll"  },
	{ 0x10, "Polymorph", "m_nSaveVSPoly",   "m_saveVSPolyRoll"   },
}

-- The school a specialist wizard's kit, (the low word of m_mageSpecialization), specializes in
ZJCombatLog_Private_SpecialistSchools = {
	[0x40]   = 1, -- Abjurer
	[0x80]   = 2, -- Conjurer
	[0x100]  = 3, -- Diviner
	[0x200]  = 4, -- Enchanter
	[0x400]  = 5, -- Illusionist
	[0x800]  = 6, -- Invoker
	[0x1000] = 7, -- Necromancer
	[0x2000] = 8, -- Transmuter
}

-- { m_savingThrow bit, display name, the save it has to reach, the creature's d20 roll for it },
-- in the order CGameEffect::CheckSave tries them
ZJCombatLog_Private_SaveCheckOrder = {
	{ 0x04, "Death",     "m_nSaveVSDeath",  "m_saveVSDeathRoll"  },
	{ 0x08, "Wand",      "m_nSaveVSWands",  "m_saveVSWandsRoll"  },
	{ 0x10, "Polymorph", "m_nSaveVSPoly",   "m_saveVSPolyRoll"   },
	{ 0x02, "Breath",    "m_nSaveVSBreath", "m_saveVSBreathRoll" },
	{ 0x01, "Spell",     "m_nSaveVSSpell",  "m_saveVSSpellRoll"  },
}

-- What CheckSave adds to the save of an improved invisible creature, (an engine constant: +4 to its saves)
ZJCombatLog_Private_ImprovedInvisibilitySave = -4

-- Where CDerivedStats keeps the list of save bonuses against the caster's creature type, (CSelectiveBonusList)
ZJCombatLog_Private_SelectiveSaveBonusOffset = 0xBE0

-- Protections that bounce or soak up a spell, (Spell Turning, Spell Deflection, Spell Trap, ...). The op403 screen sees
-- an effect before these are checked, so with one of them up a save can't be said to be failed.
ZJCombatLog_Private_DeflectionOpcodes = {
	[197] = true, [198] = true, [199] = true, [200] = true, [201] = true, [202] = true, [203] = true,
	[207] = true, [223] = true, [226] = true, [227] = true, [228] = true, [259] = true,
}

-------------
-- Globals --
-------------

ZJCombatLog_Private_Tracked       = {} -- [spriteID] = effect groups seen at the last list resolution
ZJCombatLog_Private_SaveRolls     = {} -- [spriteID][label] = { ["save"] = ZJCombatLog_Private_RollSave(), ["time"] = game time }
ZJCombatLog_Private_Excluded      = {} -- [spriteID][resref] = game time the spell's own exclusions, (op318 / op324), matched
ZJCombatLog_Private_ScreenChecked = {} -- [spriteID] = true once the op403 screen has been added / removed
ZJCombatLog_Private_Recent        = {} -- [key] = game time a line / check was last made
ZJCombatLog_Private_RecentCount   = 0
ZJCombatLog_Private_NameCache     = {} -- [resref] = display name ("" if none)
ZJCombatLog_Private_LevelCoverCache = {} -- ["resref|opcode|level"] = whether some version of the effect lands at that level
ZJCombatLog_Private_SaveRollSeen  = {} -- ["sprite|resref|save|roll"] = game time the save line was printed
ZJCombatLog_Private_SaveRollCount = 0
ZJCombatLog_Private_SaveRollShown = {} -- ["sprite|label"] = game time a save line was printed, (the failed save line then stays out)

-------------
-- General --
-------------

function ZJCombatLog_Private_GameTime()
	return EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_worldTime.m_gameTime
end

function ZJCombatLog_Private_Say(sprite, text)
	Infinity_DisplayString(string.format("%s- %s", sprite:getName(), text))
end

function ZJCombatLog_Private_GetSprite(objectID)
	if objectID == nil or objectID == -1 then return nil end
	local object = EEex_GameObject_Get(objectID)
	if object ~= nil and EEex_GameObject_IsSprite(object, true) then return object end
	return nil
end

-- PC, FAMILIAR, ALLY, CONTROLLED, CHARMED, ... up to GOODCUTOFF
function ZJCombatLog_Private_IsPartySide(sprite)
	local ea = sprite.m_typeAI.m_EnemyAlly
	return ea >= 2 and ea <= 30
end

-- Lines are only printed when the party is on one end of whatever happened, (unless the "Party Only" option is off).
-- This keeps the log readable, and doesn't leak what unseen creatures do to each other.
function ZJCombatLog_Private_InvolvesParty(sprite, otherID)
	if ZJCombatLog_Private_PartyOnly:get() == 0 then return true end
	if ZJCombatLog_Private_IsPartySide(sprite) then return true end
	local other = ZJCombatLog_Private_GetSprite(otherID)
	return other ~= nil and ZJCombatLog_Private_IsPartySide(other)
end

-- Returns true if `key` was already marked within the repeat delay; otherwise marks it
function ZJCombatLog_Private_WasRecent(key, now)

	local last = ZJCombatLog_Private_Recent[key]
	if last ~= nil and math.abs(now - last) < ZJCombatLog_Private_RepeatDelay:get() * 15 then -- 15 game ticks per second
		return true
	end

	if last == nil then
		if ZJCombatLog_Private_RecentCount >= 2000 then
			ZJCombatLog_Private_Recent = {}
			ZJCombatLog_Private_RecentCount = 0
		end
		ZJCombatLog_Private_RecentCount = ZJCombatLog_Private_RecentCount + 1
	end

	ZJCombatLog_Private_Recent[key] = now
	return false
end

function ZJCombatLog_Private_FetchString(strref)
	if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
	return Infinity_FetchString(strref) or ""
end

function ZJCombatLog_Private_GetItemName(itemHeader)
	local name = ZJCombatLog_Private_FetchString(itemHeader.identifiedName)
	if name == "" then name = ZJCombatLog_Private_FetchString(itemHeader.genericName) end
	return name
end

-- Returns the display name of the spell / item `resref`, or "" if it has none
function ZJCombatLog_Private_GetSourceName(resref, sourceType)

	local cached = ZJCombatLog_Private_NameCache[resref]
	if cached ~= nil then return cached end

	local lookup = function(toLookup)

		local trySpell = function()
			local spellHeader = EEex_Resource_Demand(toLookup, "SPL")
			return spellHeader and ZJCombatLog_Private_FetchString(spellHeader.genericName) or ""
		end

		local tryItem = function()
			local itemHeader = EEex_Resource_Demand(toLookup, "ITM")
			return itemHeader and ZJCombatLog_Private_GetItemName(itemHeader) or ""
		end

		local name
		if sourceType == 2 then
			name = tryItem()
			if name == "" then name = trySpell() end
		else
			name = trySpell()
			if name == "" then name = tryItem() end
		end
		return name
	end

	local name = lookup(resref)

	-- Subspells are conventionally named after their parent with a trailing letter, (SPWI112 -> SPWI112A)
	if name == "" and #resref == 8 then
		name = lookup(resref:sub(1, 7))
	end

	ZJCombatLog_Private_NameCache[resref] = name
	return name
end

-- Returns the name of the spell / item `resref` that a protection comes from, or "" if it isn't worth naming.
-- A creature's built-in immunities come from hidden items it can't drop, (a skeleton's "Ring"); naming those
-- would suggest it wears something that protects it.
function ZJCombatLog_Private_GetProtectionSourceName(resref, sourceType)
	if sourceType == 2 or EEex_Resource_Demand(resref, "SPL") == nil then
		local itemHeader = EEex_Resource_Demand(resref, "ITM")
		if itemHeader ~= nil and (EEex_BAnd(itemHeader.itemFlags, 0x4) == 0 -- BIT2 = droppable
			or ZJCombatLog_Private_FetchString(itemHeader.identifiedName) == "")
		then
			return ""
		end
	end
	return ZJCombatLog_Private_GetSourceName(resref, sourceType)
end

-------------------------------
-- Effect ends / Failed saves --
-------------------------------

-- Collapses the sprite's timed effects into one entry per spell / item / condition
function ZJCombatLog_Private_Snapshot(sprite)

	local groups = {}

	EEex_Utility_IterateCPtrList(sprite.m_timedEffectList, function(effect)

		-- Skip completely permanent effects (behind-the-scenes effects)
		local durationType = effect.m_durationType
		if durationType == 9 then return end -- Continue EEex_Utility_IterateCPtrList

		local label = ""

		local sourceResref = effect.m_sourceRes:get()
		if sourceResref ~= "" then
			label = ZJCombatLog_Private_GetSourceName(sourceResref, effect.m_sourceType)
		end

		if label == "" then
			local opcodeName = ZJCombatLog_Private_OpcodeNames[effect.m_effectId]
			if opcodeName == nil then return end -- Continue EEex_Utility_IterateCPtrList
			label = opcodeName:sub(1, 1):upper()..opcodeName:sub(2)
		end

		local group = groups[label]
		if group == nil then
			group = { ["label"] = label, ["sourceID"] = effect.m_sourceId }
			groups[label] = group
		end

		if durationType == 0x1000 then
			-- Applied timed effects store the game time they expire at
			local expiry = effect.m_duration
			if group.expiry == nil or expiry > group.expiry then group.expiry = expiry end
		else
			group.openEnded = true
		end

		if group.saveName == nil then
			local savingThrow = effect.m_savingThrow
			for _, saveType in ipairs(ZJCombatLog_Private_SaveTypes) do
				if EEex_BAnd(savingThrow, saveType[1]) ~= 0 then
					group.saveName = saveType[2]
					group.saveType = saveType
					group.saveMod = effect.m_saveMod
					break
				end
			end
		end
	end)

	return groups
end

function ZJCombatLog_Private_ReportEnded(sprite, oldGroups, newGroups, now)

	local woreOff = {}
	local ended = {}

	for label, group in pairs(oldGroups) do
		if newGroups[label] == nil and ZJCombatLog_Private_InvolvesParty(sprite, group.sourceID) then
			if not group.openEnded and group.expiry ~= nil and group.expiry <= now + 1 then
				table.insert(woreOff, label)
			else
				-- Dispelled, cured, used up (Stoneskin, Mirror Image), ...
				table.insert(ended, label)
			end
		end
	end

	if woreOff[1] ~= nil then
		table.sort(woreOff)
		ZJCombatLog_Private_Say(sprite, string.format("%s wore off", table.concat(woreOff, ", ")))
	end

	if ended[1] ~= nil then
		table.sort(ended)
		ZJCombatLog_Private_Say(sprite, string.format("%s ended", table.concat(ended, ", ")))
	end
end

-- Game ticks a save worked out by the op403 screen is kept for the effect to turn up in the list, (a second)
ZJCombatLog_Private_SaveRollTicks = 15

-- " (rolled 7, needed 12+)" for a save worked out by ZJCombatLog_Private_RollSave()
function ZJCombatLog_Private_DescribeRoll(save)
	if save.cannotSave then return " (can't save)" end
	return string.format(" (rolled %d, needed %d+)", save.roll, save.need)
end

-- The save `sprite` failed against `label` that the op403 screen worked out just now, or nil
function ZJCombatLog_Private_GetSaveRoll(sprite, label)
	local rolls = ZJCombatLog_Private_SaveRolls[sprite.m_id]
	local rolled = rolls and rolls[label]
	if rolled == nil or math.abs(ZJCombatLog_Private_GameTime() - rolled.time) > ZJCombatLog_Private_SaveRollTicks then
		return nil
	end
	return rolled.save
end

-- Returns " (needed 12+)" for the save `group` was let through by, or "" if it can't be read.
--
-- The creature saves when its d20 roll plus the effect's save bonus reaches its save, (the same sum Casting Info shows
-- before casting). The roll itself is only known when the op403 screen saw the effect being added: the one the engine
-- keeps on the creature has often been rerolled by the time the effect turns up in the list. The engine's own
-- "Save vs. Death : 12" line is a different thing: it is only printed when the creature *makes* its save, and shows
-- the roll plus the save bonus, (CGameEffect::CheckSave saves when roll + bonuses >= save).
function ZJCombatLog_Private_DescribeSaveNeed(sprite, group)

	local saveType = group.saveType
	if saveType == nil then return "" end

	local ok, need = pcall(function()
		return sprite:getActiveStats()[saveType[3]] - (group.saveMod or 0)
	end)
	if not ok or type(need) ~= "number" then return "" end

	return string.format(" (needed %d+)", need)
end

-- "Gnoll- Failed save vs. Spell against Sleep (rolled 7, needed 12+)", once per spell within the repeat delay: the
-- op403 screen and the timed effect list can both see the same failed save
function ZJCombatLog_Private_SayFailedSave(sprite, label, saveName, detail)
	if ZJCombatLog_Private_WasRecent(string.format("failedsave|%d|%s", sprite.m_id, label), ZJCombatLog_Private_GameTime()) then
		return
	end
	ZJCombatLog_Private_Say(sprite, string.format("Failed save vs. %s against %s%s", saveName, label, detail))
end

-- Whether a save line with the roll was printed for `label` just now, (Report Save Rolls): the failed save line then
-- stays out
function ZJCombatLog_Private_SaveRollWasShown(spriteID, label, now)
	local shown = ZJCombatLog_Private_SaveRollShown[string.format("%d|%s", spriteID, label)]
	return shown ~= nil and math.abs(now - shown) < 45 -- 3 seconds
end

-- (Not named ..._ReportFailedSaves: that is the option, and a function by the same name would replace it)
function ZJCombatLog_Private_PrintFailedSaves(sprite, oldGroups, newGroups)

	local spriteID = sprite.m_id
	local now = ZJCombatLog_Private_GameTime()
	local labels = {}

	for label, group in pairs(newGroups) do

		if oldGroups[label] == nil and group.saveName ~= nil and group.sourceID ~= spriteID
			and not ZJCombatLog_Private_SaveRollWasShown(spriteID, label, now)
			and ZJCombatLog_Private_InvolvesParty(sprite, group.sourceID)
		then
			table.insert(labels, label)
		end
	end

	table.sort(labels)
	for _, label in ipairs(labels) do
		local group = newGroups[label]
		local save = ZJCombatLog_Private_GetSaveRoll(sprite, label)
		if save ~= nil then
			ZJCombatLog_Private_SayFailedSave(sprite, label, save.saveName, ZJCombatLog_Private_DescribeRoll(save))
		else
			ZJCombatLog_Private_SayFailedSave(sprite, label, group.saveName, ZJCombatLog_Private_DescribeSaveNeed(sprite, group))
		end
	end
end

function ZJCombatLog_Private_OnListsResolved(sprite)

	-- The engine resolves effect lists on temporary copies of sprites, (item comparison); ignore those
	local spriteID = sprite.m_id
	local realSprite = EEex_GameObject_Get(spriteID)
	if realSprite == nil or not EEex_UDEqual(realSprite, sprite) then return end

	ZJCombatLog_Private_UpdateScreen(sprite)

	local reportFailedSaves = ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportFailedSaves)
	local reportEffectEnds = ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportEffectEnds)

	if not reportEffectEnds and not reportFailedSaves then
		-- What is tracked would be stale once a report is turned back on
		ZJCombatLog_Private_Tracked[spriteID] = nil
		return
	end

	-- Everything falls off a dying creature; that isn't news
	if EEex_BAnd(sprite.m_baseStats.m_generalState, 0xFC0) ~= 0 then
		ZJCombatLog_Private_Tracked[spriteID] = nil
		return
	end

	local newGroups = ZJCombatLog_Private_Snapshot(sprite)
	local oldGroups = ZJCombatLog_Private_Tracked[spriteID]
	ZJCombatLog_Private_Tracked[spriteID] = newGroups

	-- First time seeing this sprite, nothing to compare against
	if oldGroups == nil then return end

	if reportFailedSaves then
		ZJCombatLog_Private_PrintFailedSaves(sprite, oldGroups, newGroups)
	end

	if reportEffectEnds then
		ZJCombatLog_Private_ReportEnded(sprite, oldGroups, newGroups, ZJCombatLog_Private_GameTime())
	end
end

----------------
-- Immunities --
----------------

-- The op403 screen is on creatures while immunities, failed saves, save rolls or damage are reported
function ZJCombatLog_Private_WantsScreen()
	return ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportImmunities)
		or ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportFailedSaves)
		or ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportSaveRolls)
		or ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportDamage)
end

function ZJCombatLog_Private_HasScreen(sprite)
	local found = false
	EEex_Utility_IterateCPtrList(sprite.m_timedEffectList, function(effect)
		if effect.m_effectId == 403 and effect.m_res:get() == ZJCombatLog_Private_ScreenName then
			found = true
			return true -- Break EEex_Utility_IterateCPtrList
		end
	end)
	return found
end

-- Adds the op403 screen to a sprite the first time it is seen,
-- or removes a previously saved one if the feature has been turned off
function ZJCombatLog_Private_UpdateScreen(sprite)

	local spriteID = sprite.m_id
	if ZJCombatLog_Private_ScreenChecked[spriteID] then return end
	ZJCombatLog_Private_ScreenChecked[spriteID] = true

	local hasScreen = ZJCombatLog_Private_HasScreen(sprite)
	local wantScreen = ZJCombatLog_Private_WantsScreen()

	if wantScreen and not hasScreen then
		sprite:applyEffect({
			["effectID"]     = 403, -- ScreenEffects
			["durationType"] = 9,
			["res"]          = ZJCombatLog_Private_ScreenName,
			["m_sourceRes"]  = ZJCombatLog_Private_ScreenName,
			["sourceID"]     = spriteID,
		})
	elseif not wantScreen and hasScreen then
		sprite:applyEffect({
			["effectID"]     = 321, -- Remove effects by resource
			["durationType"] = 1,
			["res"]          = ZJCombatLog_Private_ScreenName,
			["sourceID"]     = spriteID,
		})
	end

	-- A save made with the EEex fork Battle Sense started in has that fork's version of the screen on every creature.
	-- It is removed, unless the fork's Combat Log is running and still uses it, (see M_ZJBSen.lua).
	if B3CLSCRN == ZJBattleSense_Private_LegacyCombatLogScreen then
		local legacyName = "B3CLSCRN"
		local hasLegacyScreen = false
		EEex_Utility_IterateCPtrList(sprite.m_timedEffectList, function(effect)
			if effect.m_effectId == 403 and effect.m_res:get() == legacyName then
				hasLegacyScreen = true
				return true -- Break EEex_Utility_IterateCPtrList
			end
		end)
		if hasLegacyScreen then
			sprite:applyEffect({
				["effectID"]     = 321, -- Remove effects by resource
				["durationType"] = 1,
				["res"]          = legacyName,
				["sourceID"]     = spriteID,
			})
		end
	end
end

-- Returns whether the spell / item `resref` has an effect with `opcode` whose level range includes `level`.
-- Some spells have one version of an effect for low levels and another for high levels, (Command: no save up to
-- level 5, a save from level 6), so an effect skipped for its level range only means the creature is unaffected
-- when no other version of it lands. Every ability is looked at, which can only make this say "covered" more often.
function ZJCombatLog_Private_SourceCoversLevel(resref, sourceType, opcode, level)

	local key = string.format("%s|%d|%d", resref, opcode, level)
	local cached = ZJCombatLog_Private_LevelCoverCache[key]
	if cached ~= nil then return cached end

	local scan = function(extension, abilitySize)

		local header = EEex_Resource_Demand(resref, extension)
		if header == nil then return nil end

		-- SPL and ITM headers share these offsets; only the size of an ability differs
		local headerAddress = EEex_UDToPtr(header)
		local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)

		local checkRange = function(first, count)
			for i = first, first + count - 1 do
				local address = effectsAddress + 0x30 * i
				if EEex_ReadU16(address) == opcode then
					local maxLevel = EEex_ReadU32(address + 0x1C)
					local minLevel = EEex_ReadU32(address + 0x20)
					if (maxLevel == 0 or level <= maxLevel) and (minLevel == 0 or level >= minLevel) then
						return true
					end
				end
			end
			return false
		end

		if checkRange(EEex_ReadU16(headerAddress + 0x6E), EEex_ReadU16(headerAddress + 0x70)) then return true end

		local abilitiesAddress = headerAddress + EEex_ReadU32(headerAddress + 0x64)
		for j = 0, EEex_ReadU16(headerAddress + 0x68) - 1 do
			local abilityAddress = abilitiesAddress + abilitySize * j
			if checkRange(EEex_ReadU16(abilityAddress + 0x20), EEex_ReadU16(abilityAddress + 0x1E)) then return true end
		end
		return false
	end

	local covers
	if sourceType == 2 then
		covers = scan("ITM", 0x38)
		if covers == nil then covers = scan("SPL", 0x28) end
	else
		covers = scan("SPL", 0x28)
		if covers == nil then covers = scan("ITM", 0x38) end
	end
	covers = covers == true

	ZJCombatLog_Private_LevelCoverCache[key] = covers
	return covers
end

-- Returns why `sprite` ignores `effect`, and the resref / source type of whatever grants that protection
function ZJCombatLog_Private_FindBlocker(sprite, effect, opcode, sourceResref)

	local opcodeName = ZJCombatLog_Private_OpcodeNames[opcode]

	-- The named effects can be limited to a level range, (Sleep only affects creatures up to level 4)
	if opcodeName ~= nil then

		local level = sprite.m_derivedStats.m_nLevel1
		local minLevel = effect.m_minLevel
		local maxLevel = effect.m_maxLevel
		local outside = (maxLevel > 0 and level > maxLevel) or (minLevel > 0 and level < minLevel)

		if outside then
			local ok, covered = pcall(ZJCombatLog_Private_SourceCoversLevel, sourceResref, effect.m_sourceType, opcode, level)
			if ok and covered then return nil end

			if maxLevel > 0 and level > maxLevel then
				return string.format("level %d is above the limit of %d", level, maxLevel)
			end
			return string.format("level %d is below the minimum of %d", level, minLevel)
		end
	end

	local spellLevel = effect.m_spellLevel
	local school = effect.m_school
	local secondaryType = effect.m_secondaryType

	local reason, blockerResref, blockerSourceType

	local scan = function(list)

		EEex_Utility_IterateCPtrList(list, function(protection)

			local protectionOpcode = protection.m_effectId

			if protectionOpcode == 101 then -- Immunity to effect
				if opcodeName ~= nil and protection.m_dWFlags == opcode then
					reason = string.format("immune to %s", opcodeName)
				end
			elseif protectionOpcode == 102 then -- Immunity to spell level
				if spellLevel > 0 and protection.m_effectAmount == spellLevel then
					reason = string.format("immune to level %d spells", spellLevel)
				end
			elseif protectionOpcode == 204 then -- Protection from spell school
				if school > 0 and protection.m_dWFlags == school then
					local schoolName = ZJCombatLog_Private_SchoolNames[school]
					reason = schoolName and string.format("immune to %s spells", schoolName) or "immune to this school of magic"
				end
			elseif protectionOpcode == 205 then -- Protection from spell type
				if secondaryType > 0 and protection.m_dWFlags == secondaryType then
					reason = "immune to this type of spell"
				end
			elseif protectionOpcode == 206 then -- Protection from spell
				if protection.m_res:get() == sourceResref then
					reason = "protected from this spell"
				end
			end

			if reason ~= nil then
				blockerResref = protection.m_sourceRes:get()
				blockerSourceType = protection.m_sourceType
				return true -- Break EEex_Utility_IterateCPtrList
			end
		end)
	end

	scan(sprite.m_equipedEffectList)
	if reason == nil then scan(sprite.m_timedEffectList) end

	return reason, blockerResref, blockerSourceType
end

function ZJCombatLog_Private_ScreenImmunity(effect, sprite, sourceResref)

	local spriteID = sprite.m_id
	local sourceID = effect.m_sourceId

	-- Spells are made of many effects, and area spells reapply every round; only look once in a while
	local opcode = effect.m_effectId
	-- op318 / op324 are the spell's own exclusions, a spell can have several, (Power Word, Sleep: one per SPLPROT row)
	local isExclusion = opcode == 318 or opcode == 324
	local checkKey = string.format("check|%d|%s|%d", spriteID, sourceResref, opcode)
	if isExclusion then checkKey = string.format("%s|%d", checkKey, effect.m_dWFlags) end
	local now = ZJCombatLog_Private_GameTime()
	if ZJCombatLog_Private_WasRecent(checkKey, now) then return end

	if not ZJCombatLog_Private_InvolvesParty(sprite, sourceID) then return end

	local reason, blockerResref, blockerSourceType
	if isExclusion then
		-- The target is immune to the spell when it matches the SPLPROT.2DA row, (worked out by the Casting Info module)
		if type(ZJCastingInfo_Private_CheckSplprot) ~= "function" then return end
		local ok, matches, rowLabel = pcall(ZJCastingInfo_Private_CheckSplprot, sprite, effect.m_dWFlags, effect.m_effectAmount)
		if not ok or not matches then return end
		reason = string.format("the spell %s", rowLabel or "excludes it")
	else
		reason, blockerResref, blockerSourceType = ZJCombatLog_Private_FindBlocker(sprite, effect, opcode, sourceResref)
	end
	if reason == nil then return end

	local label = ZJCombatLog_Private_GetSourceName(sourceResref, effect.m_sourceType)
	if label == "" then return end

	if ZJCombatLog_Private_WasRecent(string.format("line|%d|%s|%s", spriteID, label, reason), now) then return end

	local origin = ""
	if blockerResref ~= nil and blockerResref ~= "" then
		local blockerName = ZJCombatLog_Private_GetProtectionSourceName(blockerResref, blockerSourceType)
		if blockerName ~= "" then origin = string.format(" (%s)", blockerName) end
	end

	ZJCombatLog_Private_Say(sprite, string.format("Unaffected by %s: %s%s", label, reason, origin))
end

-- Works out the save `sprite` makes against `effect`, as CGameEffect::CheckSave does: { ["saveName"], ["roll"],
-- ["need"], ["saved"], ["cannotSave"] }, or nil if the effect doesn't get to a save, or its outcome can't be known.
--
-- CGameEffect::CheckAdd runs the op403 screen right after the effect's probability roll, before the immunity checks
-- and CheckSave. CGameSprite::AddEffect hands CheckAdd the rolls kept on the creature, (m_saveVSDeathRoll ...
-- m_magicResistRoll), and nothing rolls them again in between, so the rolls read here are the ones CheckSave uses.
-- The high bit of a roll only marks that its "Save vs." line was already shown.
--
-- CheckSave: magic resistance first, then the best of the saves the effect allows. The creature saves when its d20
-- roll + the effect's save bonus + 2 against its own specialist school + its save bonus against the school, (op346),
-- reaches that save.
function ZJCombatLog_Private_RollSave(effect, sprite)

	local savingThrow = effect.m_savingThrow
	if EEex_BAnd(savingThrow, 0x1F) == 0 then return nil end
	-- Bits 10 / 11 drop the effect on the primary / secondary target, it isn't saved against
	if EEex_BAnd(savingThrow, 0xC00) ~= 0 then return nil end

	local stats = sprite:getActiveStats()

	-- The resistance field: bit 0 = magic resistance applies, bit 1 = bypasses magic resistance
	local resistance = effect.m_flags
	if EEex_BAnd(resistance, 0x1) ~= 0 and EEex_BAnd(resistance, 0x2) == 0
		and stats.m_nResistMagic > EEex_BAnd(sprite.m_magicResistRoll, 0x7F)
	then
		return nil
	end

	-- A save bonus against the caster's creature type isn't worked out, (rare); with one the outcome is unsure
	if EEex_ReadPtr(EEex_UDToPtr(stats) + ZJCombatLog_Private_SelectiveSaveBonusOffset + 0x8) ~= 0 then return nil end

	local invisibility = EEex_BAnd(stats.m_generalState, 0x400000) ~= 0 and ZJCombatLog_Private_ImprovedInvisibilitySave or 0

	-- CheckSave keeps the first save that is lower than the best so far, (starting at 20). The improved invisibility
	-- bonus is applied to the best so far before the next save is compared to it, just like the engine does.
	local save, roll, saveName, firstName = 20, 0, nil, nil
	for _, saveType in ipairs(ZJCombatLog_Private_SaveCheckOrder) do
		if EEex_BAnd(savingThrow, saveType[1]) ~= 0 then
			firstName = firstName or saveType[2]
			local value = stats[saveType[3]]
			if value < save then
				save = value + invisibility
				roll = EEex_BAnd(sprite[saveType[4]], 0x7F)
				saveName = saveType[2]
			end
		end
	end

	local bonus = effect.m_saveMod
	local school = effect.m_school
	if school ~= 0 and ZJSpellParty_Private_GetSpecialistSchool(sprite) == school then bonus = bonus + 2 end
	if school < 12 then bonus = bonus + stats.m_nSchoolSaveBonus:get(school) end

	-- No save below 20: the roll CheckSave adds the bonuses to is 0
	if saveName == nil then
		return { ["saveName"] = firstName, ["roll"] = 0, ["need"] = save - bonus, ["saved"] = bonus >= save, ["cannotSave"] = true }
	end

	local need = save - bonus
	return { ["saveName"] = saveName, ["roll"] = roll, ["need"] = need, ["saved"] = roll >= need }
end

-- Whether anything other than its save could still stop `effect` reaching `sprite`, (the op403 screen sees it before
-- the immunity checks)
function ZJCombatLog_Private_MayBeBlocked(effect, sprite, sourceResref, now)

	-- The spell's own exclusions, (op318 / op324), come before its other effects; see ZJCombatLog_Private_Screen()
	local exclusions = ZJCombatLog_Private_Excluded[sprite.m_id]
	local excluded = exclusions and exclusions[sourceResref]
	if excluded ~= nil and math.abs(now - excluded) <= ZJCombatLog_Private_SaveRollTicks then return true end

	local opcode = effect.m_effectId

	-- The level range of this very effect, (FindBlocker() lets one through when another version of it lands at the
	-- creature's level, and that version may have no save at all: Command)
	if ZJCombatLog_Private_OpcodeNames[opcode] ~= nil then
		local level = sprite.m_derivedStats.m_nLevel1
		local minLevel = effect.m_minLevel
		local maxLevel = effect.m_maxLevel
		if (maxLevel > 0 and level > maxLevel) or (minLevel > 0 and level < minLevel) then return true end
	end

	if ZJCombatLog_Private_FindBlocker(sprite, effect, opcode, sourceResref) ~= nil then return true end

	local blocked = false
	local scan = function(list)
		EEex_Utility_IterateCPtrList(list, function(protection)
			if ZJCombatLog_Private_DeflectionOpcodes[protection.m_effectId] then
				blocked = true
				return true -- Break EEex_Utility_IterateCPtrList
			end
		end)
	end
	scan(sprite.m_equipedEffectList)
	if not blocked then scan(sprite.m_timedEffectList) end
	return blocked
end

-- Reports a failed save against an effect that is about to be added. Effects that stay in the timed effect list are
-- reported by ZJCombatLog_Private_PrintFailedSaves() once they are there, (with the roll worked out here); the others,
-- (damage, instant death), never show up in it, and are reported right away.
function ZJCombatLog_Private_ScreenSave(effect, sprite, sourceResref)

	if EEex_BAnd(effect.m_savingThrow, 0x1F) == 0 then return end

	local sourceID = effect.m_sourceId
	if not ZJCombatLog_Private_InvolvesParty(sprite, sourceID) then return end

	-- Nothing to save on a dead creature
	if EEex_BAnd(sprite:getActiveStats().m_generalState, 0x800) ~= 0 then return end

	local save = ZJCombatLog_Private_RollSave(effect, sprite)
	if save == nil or save.saved then return end

	local label = ZJCombatLog_Private_GetSourceName(sourceResref, effect.m_sourceType)
	if label == "" then return end

	local now = ZJCombatLog_Private_GameTime()
	if ZJCombatLog_Private_MayBeBlocked(effect, sprite, sourceResref, now) then return end

	local rolls = ZJCombatLog_Private_SaveRolls[sprite.m_id]
	if rolls == nil then
		rolls = {}
		ZJCombatLog_Private_SaveRolls[sprite.m_id] = rolls
	end
	rolls[label] = { ["save"] = save, ["time"] = now }

	-- Instant effects, (timing mode 1: permanent / instant), are done with before the list is looked at again
	if effect.m_durationType == 1 and not ZJCombatLog_Private_SaveRollWasShown(sprite.m_id, label, now) then
		ZJCombatLog_Private_SayFailedSave(sprite, label, save.saveName, ZJCombatLog_Private_DescribeRoll(save))
	end
end

function ZJCombatLog_Private_Screen(effect, sprite)

	-- Only spell / item effects
	local sourceResref = effect.m_sourceRes:get()
	if sourceResref == "" then return end

	-- Only effects coming from someone else
	if effect.m_sourceId == sprite.m_id then return end

	local reportSaves = ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportFailedSaves)

	-- A spell's own exclusions, (op318 / op324), keep its other effects off a creature that matches the SPLPROT.2DA row.
	-- They are listed first, so whether they match is known by the time the effects with a save are screened.
	local opcode = effect.m_effectId
	if reportSaves and (opcode == 318 or opcode == 324) and type(ZJCastingInfo_Private_CheckSplprot) == "function" then
		local ok, matches = pcall(ZJCastingInfo_Private_CheckSplprot, sprite, effect.m_dWFlags, effect.m_effectAmount)
		if ok and matches then
			local exclusions = ZJCombatLog_Private_Excluded[sprite.m_id]
			if exclusions == nil then
				exclusions = {}
				ZJCombatLog_Private_Excluded[sprite.m_id] = exclusions
			end
			exclusions[sourceResref] = ZJCombatLog_Private_GameTime()
		end
	end

	if ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportImmunities) then
		EEex_Utility_TryIgnore(ZJCombatLog_Private_ScreenImmunity, effect, sprite, sourceResref)
	end

	if reportSaves then
		EEex_Utility_TryIgnore(ZJCombatLog_Private_ScreenSave, effect, sprite, sourceResref)
	end
end

-- Called by op403 for every effect about to be added to a creature; never blocks anything.
-- This must stay defined even when the feature is off, as saved creatures may still reference it.
function ZJCLSCRN(op403, effect, sprite)
	-- The save roll line first: a failed save it printed isn't printed again by Report Failed Saves
	if ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportSaveRolls) then
		EEex_Utility_TryIgnore(ZJCombatLog_Private_ScreenRolls, effect, sprite)
	end
	if ZJCombatLog_Private_WantsScreen() then
		EEex_Utility_TryIgnore(ZJCombatLog_Private_Screen, effect, sprite)
	end
	if ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportDamage) then
		EEex_Utility_TryIgnore(ZJCombatLog_Private_ScreenDamage, effect, sprite)
	end
	return false
end

----------------
-- Save rolls --
----------------

-- What CGameEffect::CheckSave does, (read from the 2.6 engine): the creature saves when
--
--   d20 + the effect's save bonus + 2 if it specializes in the effect's school + its save bonus against that school
--       + its protection bonus against the caster, (op219) >= its save, (the best of the effect's save types, at most 20)
--
-- and Improved Invisibility, (STATE_IMPROVEDINVISIBILITY), lowers the save by 4. A specialist caster's -2 is already
-- part of the effect's save bonus, (CSpell::GetAbilityEffect). Magic resistance is rolled first: an effect it stops
-- never gets a save. The d20s, (and the magic resistance roll), are kept on the creature; their top bit is a flag.

-- Whether `typeAI`, (a CAIObjectType), is of the creature type op219 names with IDS file `ids` and `value`
function ZJCombatLog_Private_MatchesIDS(typeAI, ids, value)
	if value == 0 then return true end
	if ids == 2 then -- EA
		local ea = typeAI.m_EnemyAlly
		if value == 30 then return ea <= 30 end   -- GOODCUTOFF
		if value == 200 then return ea >= 200 end -- EVILCUTOFF
		return ea == value
	elseif ids == 3 then return typeAI.m_General == value
	elseif ids == 4 then return typeAI.m_Race == value
	elseif ids == 5 then return typeAI.m_Class == value
	elseif ids == 6 then return typeAI.m_Specifics == value
	elseif ids == 7 then return typeAI.m_Gender == value
	elseif ids == 8 then -- ALIGNMENT, MASK_GOOD (0x01) ... MASK_CHAOTIC (0x30) compare one half
		local alignment = typeAI.m_Alignment
		local high, low = math.floor(value / 16), value % 16
		if high == 0 then return alignment % 16 == low end
		if low == 0 then return math.floor(alignment / 16) == high end
		return alignment == value
	end
	return false
end

-- The save bonus `sprite` has against the creature `sourceID` from protections against creature types, (op219,
-- Protection from Evil: +2, or param3)
function ZJCombatLog_Private_GetProtectionBonus(sprite, sourceID)
	local source = ZJCombatLog_Private_GetSprite(sourceID)
	if source == nil then return 0 end
	local typeAI = source.m_typeAI
	local bonus = 0
	local scan = function(list)
		EEex_Utility_IterateCPtrList(list, function(effect)
			if effect.m_effectId == 219 and ZJCombatLog_Private_MatchesIDS(typeAI, effect.m_dWFlags, effect.m_effectAmount) then
				local amount = effect.m_effectAmount2
				bonus = bonus + (amount ~= 0 and amount or 2)
			end
		end)
	end
	scan(sprite.m_equipedEffectList)
	scan(sprite.m_timedEffectList)
	return bonus
end

-- Whether `sprite`'s magic resistance stops `effect`: it is dispellable, (resistance field BIT0), doesn't bypass it,
-- (BIT1), and the creature's d100 roll is below its magic resistance
function ZJCombatLog_Private_IsResistedByMagic(sprite, effect)
	local ok, resisted = pcall(function()
		local flags = effect.m_flags
		if EEex_BAnd(flags, 0x1) == 0 or EEex_BAnd(flags, 0x2) ~= 0 then return false end
		return sprite:getActiveStats().m_nResistMagic > EEex_BAnd(sprite.m_magicResistRoll, 0x7F)
	end)
	return ok and resisted
end

-- The saving throw `sprite` makes against `effect`, (see above), or nil if it has none:
-- { saveType, roll, mods = { { value, name }, ... }, total, need, saved }
function ZJCombatLog_Private_WorkOutSaveRoll(sprite, effect)

	local savingThrow = effect.m_savingThrow
	local stats = sprite:getActiveStats()

	-- The best, (lowest), save of the effect's save types, at most 20
	local saveType, need = nil, 20
	for _, candidate in ipairs(ZJCombatLog_Private_SaveTypes) do
		if EEex_BAnd(savingThrow, candidate[1]) ~= 0 then
			if saveType == nil then saveType = candidate end
			if stats[candidate[3]] < need then
				saveType = candidate
				need = stats[candidate[3]]
			end
		end
	end
	if saveType == nil then return nil end

	local mods = {}
	local add = function(value, name)
		if type(value) == "number" and value ~= 0 then table.insert(mods, { value, name }) end
	end

	add(effect.m_saveMod, effect.m_sourceType == 2 and "item" or "spell")

	local school = effect.m_school
	if school > 0 then
		local specialization = EEex_BAnd(sprite.m_baseStats.m_mageSpecialization, 0xFFFF)
		if ZJCombatLog_Private_SpecialistSchools[specialization] == school then add(2, "specialist") end
		if school < 12 then
			local ok, bonus = pcall(function() return stats.m_nSchoolSaveBonus:get(school) end)
			if ok then add(bonus, "school") end
		end
	end

	add(ZJCombatLog_Private_GetProtectionBonus(sprite, effect.m_sourceId), "protection")

	if need < 20 and EEex_BAnd(stats.m_generalState, 0x400000) ~= 0 then add(4, "improved invisibility") end

	local roll = EEex_BAnd(sprite[saveType[4]], 0x7F)
	local total = roll
	for _, mod in ipairs(mods) do total = total + mod[1] end

	return {
		["saveType"] = saveType,
		["roll"]     = roll,
		["mods"]     = mods,
		["total"]    = total,
		["need"]     = need,
		["saved"]    = total >= need,
	}
end

-- "Saved vs. Spell against Sleep: rolled 15 -2 spell = 13, needed 13"
function ZJCombatLog_Private_PrintSaveRoll(sprite, label, sourceResref, save)

	local spriteID = sprite.m_id
	local now = ZJCombatLog_Private_GameTime()

	-- A spell is made of many effects, that all share the creature's roll; print it once
	local key = string.format("%d|%s|%d|%d", spriteID, sourceResref, save.saveType[1], save.roll)
	local last = ZJCombatLog_Private_SaveRollSeen[key]
	if last ~= nil and math.abs(now - last) < 15 then return end
	if last == nil then
		if ZJCombatLog_Private_SaveRollCount >= 500 then
			ZJCombatLog_Private_SaveRollSeen = {}
			ZJCombatLog_Private_SaveRollShown = {}
			ZJCombatLog_Private_SaveRollCount = 0
		end
		ZJCombatLog_Private_SaveRollCount = ZJCombatLog_Private_SaveRollCount + 1
	end
	ZJCombatLog_Private_SaveRollSeen[key] = now
	ZJCombatLog_Private_SaveRollShown[string.format("%d|%s", spriteID, label)] = now

	local sum = tostring(save.roll)
	for _, mod in ipairs(save.mods) do
		sum = string.format("%s %+d %s", sum, mod[1], mod[2])
	end
	if save.mods[1] ~= nil then sum = string.format("%s = %d", sum, save.total) end

	local saveName = save.saveType[2]
	local head = save.saved and string.format("Saved vs. %s", saveName) or string.format("Failed save vs. %s", saveName)
	ZJCombatLog_Private_Say(sprite, string.format("%s against %s: rolled %s, needed %d", head, label, sum, save.need))
end

-- Looks at every effect about to be added to a creature, (op403), for the saving throw it is about to make
function ZJCombatLog_Private_ScreenRolls(effect, sprite)

	if EEex_BAnd(effect.m_savingThrow, 0x1F) == 0 then return end

	local sourceResref = effect.m_sourceRes:get()
	if sourceResref == "" then return end

	local spriteID = sprite.m_id
	local sourceID = effect.m_sourceId
	if sourceID == spriteID then return end
	if not ZJCombatLog_Private_InvolvesParty(sprite, sourceID) then return end

	-- The engine throws these away before any save is rolled
	if ZJCombatLog_Private_IsResistedByMagic(sprite, effect) then return end
	local opcode = effect.m_effectId
	if ZJCombatLog_Private_FindBlocker(sprite, effect, opcode, sourceResref) ~= nil then return end

	local label = ZJCombatLog_Private_GetSourceName(sourceResref, effect.m_sourceType)
	if label == "" then return end

	local save = ZJCombatLog_Private_WorkOutSaveRoll(sprite, effect)
	if save ~= nil then
		ZJCombatLog_Private_PrintSaveRoll(sprite, label, sourceResref, save)
	end
end

------------
-- Damage --
------------

-- The screen sees each op12 effect before it lands: its type, the target's resistance to it, and whether a save
-- halves it. The dice are only rolled when the effect is applied, (CGameEffectDamage::ApplyEffect), and EEex's hooks
-- there only run in its custom concentration mode, so the damage itself is read from the target's hit points: they
-- are noted when the first damage effect is screened, and compared each time the target's effect lists are resolved.
-- Damage that lands in the same moment, (a weapon's own damage and its fire), is reported together.
--
--   "Minsc- Hit by Fireball: ~24 fire, 50% resisted -> 12"
--   "Minsc- Hit by Fireball: 9 fire (halved by save)"
--   "Minsc- Hit by Flame Tongue: 9 slashing + fire, fire 50% resisted"
--   "Minsc- Hit by Fireball: no fire damage, 100% resisted"
--
-- A plain weapon hit no resistance changed gets no line, the game reports hits itself.

-- op12 damage type, (the high word of param2) => { name, resistance stat }
ZJCombatLog_Private_DamageTypes = {
	[0x0]   = { "crushing",    "m_nResistCrushing"        },
	[0x1]   = { "acid",        "m_nResistAcid"            },
	[0x2]   = { "cold",        "m_nResistCold"            },
	[0x4]   = { "electricity", "m_nResistElectricity"     },
	[0x8]   = { "fire",        "m_nResistFire"            },
	[0x10]  = { "piercing",    "m_nResistPiercing"        },
	[0x20]  = { "poison",      "m_nResistPoison"          },
	[0x40]  = { "magic",       "m_nMagicDamageResistance" },
	[0x80]  = { "missile",     "m_nResistMissile"         },
	[0x100] = { "slashing",    "m_nResistSlashing"        },
	[0x200] = { "magic fire",  "m_nResistMagicFire"       },
	[0x400] = { "magic cold",  "m_nResistMagicCold"       },
	[0x800] = { "stunning",    nil                        },
}

ZJCombatLog_Private_Damage = {} -- [spriteID] = { hp, time, entries = { { label, typeName, resistance, halved, weapon } } }

-- Game ticks to wait for the hit points to drop, (two seconds)
ZJCombatLog_Private_DamageWaitTicks = 30

-- Whether `resref` is the weapon, (or its launcher), the creature that applied `effect` is attacking with
function ZJCombatLog_Private_IsWeaponHit(effect, resref)
	local source = ZJCombatLog_Private_GetSprite(effect.m_sourceId)
	if source == nil then return false end
	local ok, isWeapon = pcall(function()
		local equipment = source.m_equipment
		local items = equipment.m_items
		local matches = function(item) return item ~= nil and item.cResRef:get():upper() == resref end
		local selected = items:get(equipment.m_selectedWeapon)
		if matches(selected) or matches(items:get(9)) then return true end
		if selected ~= nil then
			local ability = selected:getAbility(equipment.m_selectedWeaponAbility)
			if ability ~= nil and matches(source:getLauncher(ability)) then return true end
		end
		return false
	end)
	return ok and isWeapon
end

-- "50% resisted" / "25% extra"
function ZJCombatLog_Private_DescribeResistance(resistance)
	if resistance < 0 then return string.format("%d%% extra", -resistance) end
	return string.format("%d%% resisted", math.min(resistance, 100))
end

-- The damage types of one source, (its entries, one per type), and the `lost` hit points they did
function ZJCombatLog_Private_DescribeDamage(group, lost)

	local halved = group.halved and " (halved by save)" or ""

	if group.types[2] == nil then
		local entry = group.types[1]
		local name = entry.typeName ~= "" and entry.typeName or "damage"
		local resistance = math.min(entry.resistance, 100)
		if resistance ~= 0 and resistance < 100 then
			-- Only the damage after resistance is known, (the hit points lost); the roll is worked back from it
			local before = math.floor(lost * 100 / (100 - resistance) + 0.5)
			return string.format("~%d %s, %s -> %d%s", before, name,
				ZJCombatLog_Private_DescribeResistance(resistance), lost, halved)
		end
		return string.format("%d %s%s", lost, name, halved)
	end

	local names, resistances = {}, {}
	for _, entry in ipairs(group.types) do
		local name = entry.typeName ~= "" and entry.typeName or "other"
		table.insert(names, name)
		if entry.resistance ~= 0 then
			table.insert(resistances, string.format("%s %s", name, ZJCombatLog_Private_DescribeResistance(entry.resistance)))
		end
	end
	local text = string.format("%d %s", lost, table.concat(names, " + "))
	if resistances[1] ~= nil then text = string.format("%s, %s", text, table.concat(resistances, ", ")) end
	return text..halved
end

function ZJCombatLog_Private_PrintDamage(sprite, entries, lost)

	-- A plain weapon hit is left to the game's own lines
	local worthIt = false
	for _, entry in ipairs(entries) do
		if not entry.weapon or entry.resistance ~= 0 or entry.halved then
			worthIt = true
			break
		end
	end
	if not worthIt then return end

	-- One group per source, one entry per damage type
	local groups, byLabel = {}, {}
	for _, entry in ipairs(entries) do
		local group = byLabel[entry.label]
		if group == nil then
			group = { ["label"] = entry.label, ["types"] = {}, ["seen"] = {}, ["halved"] = false }
			byLabel[entry.label] = group
			table.insert(groups, group)
		end
		if not group.seen[entry.typeName] then
			group.seen[entry.typeName] = true
			table.insert(group.types, entry)
		end
		if entry.halved then group.halved = true end
	end

	if groups[2] == nil then
		ZJCombatLog_Private_Say(sprite, string.format("Hit by %s: %s", groups[1].label,
			ZJCombatLog_Private_DescribeDamage(groups[1], lost)))
		return
	end

	-- The hit points lost can't be split between the sources
	local parts = {}
	for _, group in ipairs(groups) do
		local types = {}
		for _, entry in ipairs(group.types) do
			local name = entry.typeName ~= "" and entry.typeName or "other"
			if entry.resistance ~= 0 then
				name = string.format("%s %s", name, ZJCombatLog_Private_DescribeResistance(entry.resistance))
			end
			table.insert(types, name)
		end
		if group.halved then table.insert(types, "halved by save") end
		table.insert(parts, string.format("%s (%s)", group.label, table.concat(types, ", ")))
	end
	ZJCombatLog_Private_Say(sprite, string.format("Took %d damage: %s", lost, table.concat(parts, ", ")))
end

-- Looks at every effect about to be added to a creature, (op403), for damage
function ZJCombatLog_Private_ScreenDamage(effect, sprite)

	if effect.m_effectId ~= 12 then return end

	local sourceResref = effect.m_sourceRes:get()
	if sourceResref == "" then return end

	local spriteID = sprite.m_id
	local sourceID = effect.m_sourceId
	if sourceID == spriteID then return end
	if not ZJCombatLog_Private_InvolvesParty(sprite, sourceID) then return end

	-- The engine throws these away before they do anything
	if ZJCombatLog_Private_IsResistedByMagic(sprite, effect) then return end
	if ZJCombatLog_Private_FindBlocker(sprite, effect, 12, sourceResref) ~= nil then return end

	local label = ZJCombatLog_Private_GetSourceName(sourceResref, effect.m_sourceType)
	if label == "" then return end

	-- A made save negates the damage, or halves it, (the special field's BIT8)
	local halved = false
	if EEex_BAnd(effect.m_savingThrow, 0x1F) ~= 0 then
		local save = ZJCombatLog_Private_WorkOutSaveRoll(sprite, effect)
		if save ~= nil and save.saved then
			if EEex_BAnd(effect.m_special, 0x100) == 0 then return end
			halved = true
		end
	end

	local typeInfo = ZJCombatLog_Private_DamageTypes[EEex_RShift(effect.m_dWFlags, 16)]
	local typeName = typeInfo ~= nil and typeInfo[1] or ""
	local resistance = 0
	if typeInfo ~= nil and typeInfo[2] ~= nil then
		local ok, value = pcall(function() return sprite:getActiveStats()[typeInfo[2]] end)
		if ok and type(value) == "number" then resistance = value end
	end

	local now = ZJCombatLog_Private_GameTime()

	-- Fully resisted: nothing to wait for
	if resistance >= 100 then
		local key = string.format("nodamage|%d|%s|%s", spriteID, sourceResref, typeName)
		if not ZJCombatLog_Private_WasRecent(key, now) then
			local what = typeName ~= "" and string.format("%s damage", typeName) or "damage"
			ZJCombatLog_Private_Say(sprite, string.format("Hit by %s: no %s, %d%% resisted", label, what, resistance))
		end
		return
	end

	local pending = ZJCombatLog_Private_Damage[spriteID]
	if pending == nil then
		pending = { ["hp"] = sprite.m_baseStats.m_hitPoints, ["time"] = now, ["entries"] = {} }
		ZJCombatLog_Private_Damage[spriteID] = pending
	end
	table.insert(pending.entries, {
		["label"]      = label,
		["typeName"]   = typeName,
		["resistance"] = resistance,
		["halved"]     = halved,
		["weapon"]     = ZJCombatLog_Private_IsWeaponHit(effect, sourceResref:upper()),
	})
end

-- Compares the hit points of a creature that damage was screened for, each time its effect lists are resolved
function ZJCombatLog_Private_CheckDamage(sprite)

	local spriteID = sprite.m_id
	local pending = ZJCombatLog_Private_Damage[spriteID]
	if pending == nil then return end

	-- The engine resolves effect lists on temporary copies of sprites, (item comparison); ignore those
	local realSprite = EEex_GameObject_Get(spriteID)
	if realSprite == nil or not EEex_UDEqual(realSprite, sprite) then return end

	local hp = sprite.m_baseStats.m_hitPoints
	local lost = pending.hp - hp

	if lost > 0 then
		ZJCombatLog_Private_Damage[spriteID] = nil
		if ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportDamage) then
			ZJCombatLog_Private_PrintDamage(sprite, pending.entries, lost)
		end
		return
	end

	-- Healed meanwhile, the damage still to come is counted from here
	if lost < 0 then pending.hp = hp end

	-- Bounced, turned, or the hit points never dropped
	if math.abs(ZJCombatLog_Private_GameTime() - pending.time) > ZJCombatLog_Private_DamageWaitTicks then
		ZJCombatLog_Private_Damage[spriteID] = nil
	end
end

------------------------
-- Weapon ineffective --
------------------------

-- Returns why op120 (immunity to weapons) with the given parameters stops a weapon, or nil if it doesn't
function ZJCombatLog_Private_DescribeWeaponImmunity(immunityType, immunityEnchantment, itemFlags, enchantment)

	local magical   = EEex_BAnd(itemFlags, 0x40)  ~= 0
	local silver    = EEex_BAnd(itemFlags, 0x100) ~= 0
	local coldIron  = EEex_BAnd(itemFlags, 0x200) ~= 0
	local twoHanded = EEex_BAnd(itemFlags, 0x2)   ~= 0
	local cursed    = EEex_BAnd(itemFlags, 0x10)  ~= 0

	if immunityType == 0 then
		if enchantment <= immunityEnchantment then
			return string.format("it requires a +%d weapon or better, (this is +%d)", immunityEnchantment + 1, enchantment)
		end
	elseif immunityType == 1 then
		if magical then return "it is immune to magical weapons" end
	elseif immunityType == 2 then
		if not magical then return "it requires a magical weapon" end
	elseif immunityType == 3 then
		if silver then return "it is immune to silver weapons" end
	elseif immunityType == 4 then
		if not silver then return "it requires a silver weapon" end
	elseif immunityType == 5 then
		if not silver and not magical then return "it requires a silver or magical weapon" end
	elseif immunityType == 6 then
		if twoHanded then return "it is immune to two-handed weapons" end
	elseif immunityType == 7 then
		if not twoHanded then return "it is immune to one-handed weapons" end
	elseif immunityType == 8 then
		if cursed then return "it is immune to cursed weapons" end
	elseif immunityType == 9 then
		if not cursed then return "it is immune to non-cursed weapons" end
	elseif immunityType == 10 then
		if coldIron then return "it is immune to cold iron weapons" end
	elseif immunityType == 11 then
		if not coldIron then return "it requires a cold iron weapon" end
	end

	return nil
end

function ZJCombatLog_Private_ExplainWeapon(sprite, targetSprite, item, abilityNum)

	if item == nil then return false end

	local pRes = item.pRes
	if pRes == nil then return false end

	local itemHeader = pRes.pHeader
	if itemHeader == nil then return false end

	local itemFlags = itemHeader.itemFlags
	local enchantment = itemHeader.attributes

	-- A launcher lends its enchantment to its ammunition
	local ability = item:getAbility(abilityNum)
	if ability ~= nil then
		local launcher = sprite:getLauncher(ability)
		local launcherRes = launcher and launcher.pRes
		local launcherHeader = launcherRes and launcherRes.pHeader
		if launcherHeader and launcherHeader.attributes > enchantment then
			enchantment = launcherHeader.attributes
		end
	end

	local reason

	local scan = function(list)
		EEex_Utility_IterateCPtrList(list, function(effect)
			if effect.m_effectId == 120 then
				reason = ZJCombatLog_Private_DescribeWeaponImmunity(effect.m_dWFlags, effect.m_effectAmount, itemFlags, enchantment)
				if reason ~= nil then return true end -- Break EEex_Utility_IterateCPtrList
			end
		end)
	end

	scan(targetSprite.m_equipedEffectList)
	if reason == nil then scan(targetSprite.m_timedEffectList) end
	if reason == nil then return false end

	local itemName = ZJCombatLog_Private_GetItemName(itemHeader)
	if itemName == "" then itemName = "Weapon" end

	local targetName = targetSprite:getName()
	local key = string.format("weapon|%d|%d|%s|%s", sprite.m_id, targetSprite.m_id, itemName, reason)

	if not ZJCombatLog_Private_WasRecent(key, ZJCombatLog_Private_GameTime()) then
		ZJCombatLog_Private_Say(sprite, string.format("%s is ineffective against %s: %s", itemName, targetName, reason))
	end

	return true
end

function ZJCombatLog_Private_OnWeaponBlocked(sprite, targetSprite)

	if not ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportIneffectiveWeapons) then return end
	if not ZJCombatLog_Private_InvolvesParty(sprite, targetSprite.m_id) then return end

	local equipment = sprite.m_equipment
	local items = equipment.m_items

	-- The hook doesn't say which hand swung; explain whichever weapon(s) the target shrugs off
	ZJCombatLog_Private_ExplainWeapon(sprite, targetSprite, items:get(equipment.m_selectedWeapon), equipment.m_selectedWeaponAbility)

	if EEex.CanAttackWithLeftHand(sprite) then
		ZJCombatLog_Private_ExplainWeapon(sprite, targetSprite, items:get(9), 0)
	end
end

--------------
-- Thieving --
--------------

-- Picking a pocket and setting a snare: when one starts, (EEex_Action_AddSpriteStartedActionListener), the thief's
-- inventory and the length of the message log are noted. Once the action is over, (and the engine has had a moment to
-- settle), the game's own feedback line in the log, (combatLog, the table of the message log), tells how it went. The
-- feedback strings are found by their names in ENGINEST.2DA, so they are right in every game. The chances are worked out
-- by ZJSprite.lua, as Thieving Info shows them.
--
--   Pick Pockets - "Imoen- Stole Ring of Protection +1 from Guard (54% chance)", (the item the thief's inventory
--                  gained), or "Imoen- Failed to pick Guard's pocket (54% chance)"
--   Set Snare    - "Imoen- Set Snare succeeded (75% chance)" or "Imoen- Set Snare failed (75% chance)"
--   Locks, traps - "Imoen- Picked the lock (60% chance: 45 + d10 vs 50)", (see ZJCombatLog_Private_LockActions)
--
-- The d10 itself is never shown: the engine rolls it inside the action and doesn't keep it. Finding traps isn't
-- reported: it is a mode that keeps checking every trap nearby, not one roll.
--
-- An attempt the game refuses, (a hostile target, too heavy armor, an enemy in view, too many snares), gets no line: the
-- game says why itself, and nothing was rolled.

ZJCombatLog_Private_Thieving = {} -- [spriteID] = what the sprite is trying, see ZJCombatLog_Private_OnStartedAction()

-- Game ticks to wait after the action is over before reading the outcome, (a second)
ZJCombatLog_Private_ThievingSettleTicks = 15
-- Inventory slots, (m_equipment.m_items)
ZJCombatLog_Private_SlotCount = 39
-- How many of the newest log lines are searched when the log was trimmed meanwhile
ZJCombatLog_Private_LogSearchLines = 30

-- The game's feedback lines, by their names in ENGINEST.2DA => the outcome they mean
ZJCombatLog_Private_PickPocketsFeedback = {
	["STRREF_FEEDBACK_PICKPOCKETSUCCEEDED"]    = "succeeded",
	["STRREF_FEEDBACK_PICKPOCKETFAILED_SKILL"] = "failed",
}
ZJCombatLog_Private_SnareFeedback = {
	["STRREF_FEEDBACK_SNARESUCCEEDED"] = "succeeded",
	["STRREF_FEEDBACK_SNAREFAILED"]    = "failed",
}

-- Picking a lock, forcing it and disarming a trap, by their ACTION.IDS number: PickLock(O:Object*),
-- BashDoor(O:Object), RemoveTraps(O:Trap*). Each rolls once, (see ZJSprite_GetLockChance()):
--
--   "Imoen- Picked the lock (60% chance: 45 + d10 vs 50)"
--   "Minsc- Failed to force the lock (20% chance: 42 + d10 vs 50)"
--   "Imoen- Disarmed the trap (40% chance: 35 + d10 vs 40)"
ZJCombatLog_Private_LockActions = {
	[145] = {
		["kind"]     = "pick",
		["feedback"] = {
			["STRREF_FEEDBACK_LOCKPICKSUCCEEDED"] = "succeeded",
			["STRREF_FEEDBACK_LOCKPICKFAILED"]    = "failed",
		},
		["succeeded"] = "Picked the lock",
		["failed"]    = "Failed to pick the lock",
	},
	[148] = {
		["kind"]     = "force",
		["feedback"] = {
			["STRREF_FEEDBACK_BASHDOORSUCCEEDED"]  = "succeeded",
			["STRREF_FEEDBACK_BASHCHESTSUCCEEDED"] = "succeeded",
			["STRREF_FEEDBACK_BASHDOORFAILED"]     = "failed",
			["STRREF_FEEDBACK_BASHCHESTFAILED"]    = "failed",
		},
		["succeeded"] = "Forced the lock",
		["failed"]    = "Failed to force the lock",
	},
	[28] = {
		["kind"]     = "disarm",
		["feedback"] = {
			["STRREF_FEEDBACK_TRAPDISARMED"]       = "succeeded",
			["STRREF_FEEDBACK_TRAPDISARMEDFAILED"] = "failed",
		},
		["succeeded"] = "Disarmed the trap",
		["failed"]    = "Failed to disarm the trap",
	},
}

-- The locked flag of each object type's m_dwFlags, (the flags of the area file)
ZJCombatLog_Private_LockedFlags = {
	[CGameObjectType.CONTAINER] = 0x1, -- BIT0
	[CGameObjectType.DOOR]      = 0x2, -- BIT1
}

ZJCombatLog_Private_EngineStrings = {} -- [ENGINEST.2DA name] = its text, "" if it has none

-- The text of the engine string `name`, (ENGINEST.2DA)
function ZJCombatLog_Private_GetEngineString(name)
	local text = ZJCombatLog_Private_EngineStrings[name]
	if text ~= nil then return text end
	local ok, strref = pcall(function() return tonumber(EEex_Resource_Load2DA("ENGINEST"):getAtLabels("StrRef", name)) end)
	text = ok and strref ~= nil and ZJCombatLog_Private_FetchString(strref) or ""
	ZJCombatLog_Private_EngineStrings[name] = text
	return text
end

-- The number of lines in the message log
function ZJCombatLog_Private_GetLogLength()
	return type(combatLog) == "table" and #combatLog or 0
end

-- The outcome of the newest feedback line of `feedback`, (see above), that the log got for `sprite` since it had
-- `startLength` lines, or nil if there is none. With `anyName`, a line without the sprite's name also counts when
-- none has it, (forcing a lock: "You have failed to force the door.").
function ZJCombatLog_Private_FindFeedback(sprite, feedback, startLength, anyName)
	local outcome = ZJCombatLog_Private_SearchFeedback(sprite:getName(), feedback, startLength)
	if outcome == nil and anyName then
		outcome = ZJCombatLog_Private_SearchFeedback(nil, feedback, startLength)
	end
	return outcome
end

-- The outcome of the newest feedback line of `feedback` since the log had `startLength` lines, (with `name` in it,
-- unless it is nil)
function ZJCombatLog_Private_SearchFeedback(name, feedback, startLength)

	if type(combatLog) ~= "table" then return nil end
	local length = #combatLog
	-- The log keeps a limited number of lines: if it was trimmed, search its newest lines
	local first = startLength + 1
	if length < startLength or length - startLength > ZJCombatLog_Private_LogSearchLines then
		first = math.max(1, length - ZJCombatLog_Private_LogSearchLines + 1)
	end

	for index = length, first, -1 do
		local line = combatLog[index]
		if type(line) == "string" and (name == nil or line:find(name, 1, true)) then
			for key, outcome in pairs(feedback) do
				local text = ZJCombatLog_Private_GetEngineString(key)
				if text ~= "" and line:find(text, 1, true) then
					return outcome
				end
			end
		end
	end
	return nil
end

-- The item and its count per slot of `sprite`'s inventory
function ZJCombatLog_Private_SnapshotItems(sprite)
	local slots = {}
	local items = sprite.m_equipment.m_items
	for slot = 0, ZJCombatLog_Private_SlotCount - 1 do
		local ok, item = pcall(function() return items:get(slot) end)
		if ok and item ~= nil then
			slots[slot] = { ["resref"] = item.cResRef:get():upper(), ["count"] = item.m_useCount1, ["item"] = item }
		end
	end
	return slots
end

-- The item that is new in `after` compared to `before`, (a slot that holds a different item, or more of the same), or nil
function ZJCombatLog_Private_FindGainedItem(before, after)
	for slot, now in pairs(after) do
		local was = before[slot]
		if was == nil or was.resref ~= now.resref or now.count > was.count then
			return now.item, now.resref
		end
	end
	return nil
end

-- The name the party sees for `item`, (the identified name only once it is identified)
function ZJCombatLog_Private_GetHeldItemName(item, resref)
	local header = EEex_Resource_Demand(resref, "ITM")
	if header == nil then return resref end
	local identified = EEex_BAnd(item.m_flags, 0x1) ~= 0
	local name = identified and ZJCombatLog_Private_FetchString(header.identifiedName) or ""
	if name == "" then name = ZJCombatLog_Private_FetchString(header.genericName) end
	return name ~= "" and name or resref
end

function ZJCombatLog_Private_OnStartedAction(sprite, action)

	-- A new action ends whatever the sprite was trying before
	local pending = ZJCombatLog_Private_Thieving[sprite.m_id]
	if pending ~= nil and pending.doneAt == nil then
		pending.doneAt = ZJCombatLog_Private_GameTime()
	end

	if not ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportThieving) then return end
	if not EEex_GameObject_IsSprite(sprite, true) then return end

	local actionID = action.m_actionID

	if actionID == ZJSprite_PickPocketsAction then

		local target = ZJCombatLog_Private_GetSprite(action.m_acteeID.m_Instance)
		if target == nil or not ZJCombatLog_Private_InvolvesParty(sprite, target.m_id) then return end

		ZJCombatLog_Private_Thieving[sprite.m_id] = {
			["kind"]       = "pickPockets",
			["actionID"]   = actionID,
			["targetName"] = target:getName(),
			["chance"]     = (ZJSprite_GetPickPocketChance(sprite, target)),
			["items"]      = ZJCombatLog_Private_SnapshotItems(sprite),
			["logLength"]  = ZJCombatLog_Private_GetLogLength(),
		}
		return
	end

	local lockAction = ZJCombatLog_Private_LockActions[actionID]
	if lockAction ~= nil then

		if not ZJCombatLog_Private_InvolvesParty(sprite, nil) then return end
		local target = EEex_GameObject_Get(action.m_acteeID.m_Instance)
		if target == nil then return end

		local stats = sprite:getActiveStats()
		local difficulty, skill
		if lockAction.kind == "disarm" then
			difficulty = ZJCombatLog_Private_GetTrapDifficulty(target)
			skill = stats.m_nTraps
		else
			difficulty = ZJCombatLog_Private_GetLockDifficulty(target)
			skill = lockAction.kind == "pick" and stats.m_nLockPicking or ZJSprite_GetForceSkill(stats)
		end
		-- Not locked / trapped, or it can't be done at all: the game says so itself
		if difficulty == nil or difficulty == 100 then return end

		ZJCombatLog_Private_Thieving[sprite.m_id] = {
			["kind"]       = "lock",
			["lockAction"] = lockAction,
			["actionID"]   = actionID,
			["chance"]     = ZJSprite_GetLockChance(skill, stats.m_nLuck, difficulty),
			["skill"]      = skill,
			["luck"]       = stats.m_nLuck,
			["difficulty"] = difficulty,
			["logLength"]  = ZJCombatLog_Private_GetLogLength(),
		}
		return
	end

	local resref = ZJSprite_GetActionSpell(action)
	if resref ~= nil and ZJSprite_IsSnareSpell(resref) then

		if not ZJCombatLog_Private_InvolvesParty(sprite, nil) then return end

		ZJCombatLog_Private_Thieving[sprite.m_id] = {
			["kind"]      = "snare",
			["actionID"]  = actionID,
			["chance"]    = (ZJSprite_GetSnareChance(sprite)),
			["logLength"] = ZJCombatLog_Private_GetLogLength(),
		}
	end
end

-- Reads the outcome of what `sprite` was trying, once its action is over and the engine has settled
function ZJCombatLog_Private_CheckThieving(sprite)

	-- The store's steal is wrapped as soon as the store screen exists
	if not ZJCombatLog_Private_StoreStealWrapped then pcall(ZJCombatLog_Private_WrapStoreSteal) end

	local pending = ZJCombatLog_Private_Thieving[sprite.m_id]
	if pending == nil then return end

	local now = ZJCombatLog_Private_GameTime()
	if pending.doneAt == nil then
		if sprite.m_curAction.m_actionID == pending.actionID then return end
		pending.doneAt = now
	end
	if now - pending.doneAt < ZJCombatLog_Private_ThievingSettleTicks then return end

	ZJCombatLog_Private_Thieving[sprite.m_id] = nil

	if pending.kind == "pickPockets" then

		local outcome = ZJCombatLog_Private_FindFeedback(sprite, ZJCombatLog_Private_PickPocketsFeedback, pending.logLength)
		if outcome == "succeeded" then
			local item, resref = ZJCombatLog_Private_FindGainedItem(pending.items, ZJCombatLog_Private_SnapshotItems(sprite))
			local itemName = item ~= nil and ZJCombatLog_Private_GetHeldItemName(item, resref) or "an item"
			ZJCombatLog_Private_Say(sprite, string.format("Stole %s from %s (%d%% chance)", itemName, pending.targetName, pending.chance))
		elseif outcome == "failed" then
			ZJCombatLog_Private_Say(sprite, string.format("Failed to pick %s's pocket (%d%% chance)", pending.targetName, pending.chance))
		end

	elseif pending.kind == "snare" then

		local outcome = ZJCombatLog_Private_FindFeedback(sprite, ZJCombatLog_Private_SnareFeedback, pending.logLength)
		if outcome ~= nil then
			ZJCombatLog_Private_Say(sprite, string.format("Set Snare %s (%d%% chance)", outcome, pending.chance))
		end

	elseif pending.kind == "lock" then

		local lockAction = pending.lockAction
		local outcome = ZJCombatLog_Private_FindFeedback(sprite, lockAction.feedback, pending.logLength, true)
		if outcome ~= nil then
			local luck = pending.luck ~= 0 and string.format(" %+d luck", pending.luck) or ""
			ZJCombatLog_Private_Say(sprite, string.format("%s (%d%% chance: %d + d10%s vs %d)", lockAction[outcome],
				pending.chance, pending.skill, luck, pending.difficulty))
		end
	end
end

-- The lock difficulty of `object`, nil if it isn't a locked container / door
function ZJCombatLog_Private_GetLockDifficulty(object)
	local flag = ZJCombatLog_Private_LockedFlags[object.m_objectType]
	if flag == nil then return nil end
	local flags = ZJCombatLog_Private_GetField(object, "m_dwFlags")
	if flags == nil or EEex_BAnd(flags, flag) == 0 then return nil end
	return ZJCombatLog_Private_GetField(object, "m_lockDifficulty")
end

-- The removal difficulty of the trap on / of `object`, nil if it has no armed trap that has been detected
function ZJCombatLog_Private_GetTrapDifficulty(object)
	local objectType = object.m_objectType
	if objectType ~= CGameObjectType.CONTAINER and objectType ~= CGameObjectType.DOOR and objectType ~= CGameObjectType.TRIGGER then
		return nil
	end
	if (ZJCombatLog_Private_GetField(object, "m_trapActivated") or 0) == 0 then return nil end
	if (ZJCombatLog_Private_GetField(object, "m_trapDetected") or 0) == 0 then return nil end
	-- A container / door names it m_trapRemovalDifficulty, a trap on the floor, (a trigger), m_trapDisarmingDifficulty
	return ZJCombatLog_Private_GetField(object, "m_trapRemovalDifficulty")
		or ZJCombatLog_Private_GetField(object, "m_trapDisarmingDifficulty")
end

-- A number field of an engine object, nil if the object doesn't have it
function ZJCombatLog_Private_GetField(object, name)
	local ok, value = pcall(function() return object[name] end)
	return ok and type(value) == "number" and value or nil
end

-- Stealing from a store: the game steals the selected item in CScreenStore::OnStealItemButtonClick, (called by the Steal
-- button once per item). The item moving to the thief's inventory is a success, (a failure turns the owner hostile and
-- closes the store), "Imoen- Stole Flail from the store (35% chance)" / "Imoen- Failed to steal from the store (35% chance)".
function ZJCombatLog_Private_OnStoreSteal(steal, store, ...)

	local report = ZJCombatLog_Private_IsOn(ZJCombatLog_Private_ReportThieving)
	local thief = report and ZJSprite_GetStoreCharacter() or nil
	local difficulty = ZJSprite_GetStoreStealDifficulty()
	if thief == nil or difficulty == nil then
		return steal(store, ...)
	end

	local chance = ZJSprite_GetStoreStealChance(thief, difficulty)
	local before = ZJCombatLog_Private_SnapshotItems(thief)

	local results = { steal(store, ...) }

	-- Reporting is cosmetic, never let it get in the way of the steal
	pcall(function()
		local item, resref = ZJCombatLog_Private_FindGainedItem(before, ZJCombatLog_Private_SnapshotItems(thief))
		if item ~= nil then
			ZJCombatLog_Private_Say(thief, string.format("Stole %s from the store (%d%% chance)",
				ZJCombatLog_Private_GetHeldItemName(item, resref), chance))
		else
			ZJCombatLog_Private_Say(thief, string.format("Failed to steal from the store (%d%% chance)", chance))
		end
	end)

	return unpack(results)
end

-- Wraps the store screen's steal once a game runs, (the store class isn't there yet while the modules load): through the
-- class table, or else the metatable of the UI's storeScreen
ZJCombatLog_Private_StoreStealWrapped = false
function ZJCombatLog_Private_WrapStoreSteal()
	if ZJCombatLog_Private_StoreStealWrapped then return end
	local class = type(CScreenStore) == "table" and CScreenStore or nil
	if class == nil and storeScreen ~= nil then class = getmetatable(storeScreen) end
	local steal = type(class) == "table" and rawget(class, "OnStealItemButtonClick") or nil
	if type(steal) ~= "function" then return end
	rawset(class, "OnStealItemButtonClick", function(store, ...)
		return ZJCombatLog_Private_OnStoreSteal(steal, store, ...)
	end)
	ZJCombatLog_Private_StoreStealWrapped = true
end
EEex_GameState_AddInitializedListener(function() pcall(ZJCombatLog_Private_WrapStoreSteal) end)

---------------
-- Listeners --
---------------

function ZJCombatLog_Private_Reset()
	ZJCombatLog_Private_Tracked       = {}
	ZJCombatLog_Private_ScreenChecked = {}
	ZJCombatLog_Private_Recent        = {}
	ZJCombatLog_Private_RecentCount   = 0
	ZJCombatLog_Private_Thieving      = {}
	ZJCombatLog_Private_SaveRolls     = {}
	ZJCombatLog_Private_Excluded      = {}
	ZJCombatLog_Private_SaveRollSeen  = {}
	ZJCombatLog_Private_SaveRollCount = 0
	ZJCombatLog_Private_SaveRollShown = {}
	ZJCombatLog_Private_Damage        = {}
end

-- The op403 screen is only on creatures while immunities are reported; have every creature checked again
function ZJCombatLog_Private_OnScreenOptionChanged()
	ZJCombatLog_Private_ScreenChecked = {}
end

function ZJCombatLog_Private_Forget(spriteID)
	ZJCombatLog_Private_Tracked[spriteID] = nil
	ZJCombatLog_Private_ScreenChecked[spriteID] = nil
	ZJCombatLog_Private_Thieving[spriteID] = nil
	ZJCombatLog_Private_SaveRolls[spriteID] = nil
	ZJCombatLog_Private_Excluded[spriteID] = nil
	ZJCombatLog_Private_Damage[spriteID] = nil
end

EEex_Opcode_AddDeferredListsResolvedListener(ZJCombatLog_Private_OnListsResolved)
EEex_Opcode_AddDeferredListsResolvedListener(ZJCombatLog_Private_CheckDamage)
EEex_Opcode_AddDeferredListsResolvedListener(ZJCombatLog_Private_CheckThieving)
EEex_Action_AddSpriteStartedActionListener(ZJCombatLog_Private_OnStartedAction)
EEex_GameState_AddDestroyedListener(ZJCombatLog_Private_Reset)

EEex_Utility_NewScope(function()

	-- Object ids are reused, forget what was known about a deleted object
	local oldOnDeleting = EEex_GameObject_Hook_OnDeleting
	EEex_GameObject_Hook_OnDeleting = function(objectID)
		ZJCombatLog_Private_Forget(objectID)
		return oldOnDeleting(objectID)
	end

	local oldOp248 = EEex_Opcode_Hook_OnAfterSwingCheckedOp248
	EEex_Opcode_Hook_OnAfterSwingCheckedOp248 = function(sprite, targetSprite, bBlocked)
		if bBlocked then
			EEex_Utility_TryIgnore(ZJCombatLog_Private_OnWeaponBlocked, sprite, targetSprite)
		end
		return oldOp248(sprite, targetSprite, bBlocked)
	end

	local oldOp249 = EEex_Opcode_Hook_OnAfterSwingCheckedOp249
	EEex_Opcode_Hook_OnAfterSwingCheckedOp249 = function(sprite, targetSprite, bBlocked)
		if bBlocked then
			EEex_Utility_TryIgnore(ZJCombatLog_Private_OnWeaponBlocked, sprite, targetSprite)
		end
		return oldOp249(sprite, targetSprite, bBlocked)
	end
end)
