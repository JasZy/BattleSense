--[[
+--------------------------------------------------------------------------------------------------+
| ZJLockInfo - How hard a lock / trap is, when hovering a container, door or trap                  |
+--------------------------------------------------------------------------------------------------+
|   Hovering a locked container or door while the "Popup Key" allows it opens the popup with      |
|   its lock difficulty, and each selected character's chance to pick and to force it. A trap that |
|   has been detected, (on a container or door, or on the floor), adds its difficulty and each     |
|   selected character's chance to disarm it. Undetected traps are never mentioned.                |
|                                                                                                  |
|   A trap's damage is read from its script: the spells it casts, (ForceSpell and the like), and    |
|   their damage effects, with the saving throw that halves or prevents them.                      |
|                                                                                                  |
|     Lock difficulty 50                                                                           |
|     Imoen: pick 40% (45 + d10), force 0% (15 + d10)                                              |
|     Minsc: force 0% (35 + d10)                                                                   |
|                                                                                                  |
|   The engine's rules, (CGameSprite::PickLock, ::BashDoor and ::RemoveTraps), are all the same:   |
|                                                                                                  |
|     skill + clamp(d10 - 1 + luck, 0, 9) > difficulty                                             |
|                                                                                                  |
|   and a difficulty of exactly 100 always fails. The skill is:                                    |
|                                                                                                  |
|     * Pick:   Open Locks, (LOCKPICKING)                                                          |
|     * Force:  BEND_BARS_LIFT_GATES of STRMOD.2DA, (row STR), plus that of STRMODEX.2DA, (row      |
|               STREXTRA). Compared with the same lock difficulty as picking.                      |
|     * Disarm: Remove Traps, (TRAPS)                                                              |
|                                                                                                  |
|   Picking is only listed for characters with Open Locks, disarming only for characters with      |
|   Remove Traps.                                                                                  |
+--------------------------------------------------------------------------------------------------+
--]]

-- The popup this module adds its panel to, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
EEex_Options_Register("ZJLockInfo_Enable", ZJPopup_NewSwitch("Lock Info", {
	["onChange"] = function(self, oldValue) ZJLockInfo_SetEnabled(self:get() ~= 0) end,
}))

ZJLockInfo_Private_FontPoint = EEex_Options_Register("ZJLockInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = 11,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Lock Info Module: Font Point" }),
}))

-- An on / off option of this module, "Lock Info Module: <key>" in the ini
local registerToggle = function(name, key, default)
	return EEex_Options_Register("ZJLockInfo_"..name, EEex_Options_Option.new({
		["default"]  = default,
		["type"]     = EEex_Options_ToggleType.new(),
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Lock Info Module: "..key }),
	}))
end

ZJLockInfo_Private_ShowPick   = registerToggle("ShowPick",   "Show Pick Chance",      1)
ZJLockInfo_Private_ShowForce  = registerToggle("ShowForce",  "Show Force Chance",     1)
ZJLockInfo_Private_ShowTraps  = registerToggle("ShowTraps",  "Show Traps",            1)
ZJLockInfo_Private_ShowTrapDamage = registerToggle("ShowTrapDamage", "Show Trap Damage", 1)
ZJLockInfo_Private_ShowSkill  = registerToggle("ShowSkill",  "Show Skill",            1)
ZJLockInfo_Private_BestOnly   = registerToggle("BestOnly",   "Best Character Only",   0)

-- The entry of an on / off option of this module
local toggleEntry = function(name)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJLockInfo_"..name,
		["label"]       = "ZJBattleSense_Options_TRANSLATION_LockInfo_"..name,
		["description"] = "ZJBattleSense_Options_TRANSLATION_LockInfo_"..name.."_Description",
		["widget"]      = EEex_Options_ToggleWidget.new(),
	})
end

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_LockInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJLockInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_LockInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_LockInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		toggleEntry("ShowPick"),
		toggleEntry("ShowForce"),
		toggleEntry("ShowTraps"),
		toggleEntry("ShowTrapDamage"),
		toggleEntry("ShowSkill"),
		toggleEntry("BestOnly"),
	},
} end)

-----------
-- State --
-----------

ZJLockInfo_Private_Enabled = true


function ZJLockInfo_Private_T(key)
	return getUiString("ZJBattleSense_TRANSLATION_LockInfo_"..key)
end

-------------
-- Objects --
-------------

-- The locked flag of each object type's m_dwFlags, (the flags of the area file)
ZJLockInfo_Private_LockedFlags = {
	[CGameObjectType.CONTAINER] = 0x1, -- BIT0
	[CGameObjectType.DOOR]      = 0x2, -- BIT1
}

-- A number field of an engine object, nil if the object doesn't have it
function ZJLockInfo_Private_Field(object, name)
	local ok, value = pcall(function() return object[name] end)
	return ok and type(value) == "number" and value or nil
end

-- The lock difficulty of `object`, nil if it isn't a locked container / door
function ZJLockInfo_Private_GetLockDifficulty(object)
	local flag = ZJLockInfo_Private_LockedFlags[object.m_objectType]
	if flag == nil then return nil end
	local flags = ZJLockInfo_Private_Field(object, "m_dwFlags")
	if flags == nil or EEex_BAnd(flags, flag) == 0 then return nil end
	return ZJLockInfo_Private_Field(object, "m_lockDifficulty")
end

-- The removal difficulty of the trap on / of `object`, nil if it has no armed trap that has been detected
function ZJLockInfo_Private_GetTrapDifficulty(object)
	local type = object.m_objectType
	if type ~= CGameObjectType.CONTAINER and type ~= CGameObjectType.DOOR and type ~= CGameObjectType.TRIGGER then
		return nil
	end
	if (ZJLockInfo_Private_Field(object, "m_trapActivated") or 0) == 0 then return nil end
	if (ZJLockInfo_Private_Field(object, "m_trapDetected") or 0) == 0 then return nil end
	-- A container / door names it m_trapRemovalDifficulty, a trap on the floor, (a trigger), m_trapDisarmingDifficulty
	return ZJLockInfo_Private_Field(object, "m_trapRemovalDifficulty")
		or ZJLockInfo_Private_Field(object, "m_trapDisarmingDifficulty")
end

-----------------
-- Trap damage --
-----------------

-- A trap is a script on the container / door / trigger that casts a spell on whoever springs it, (BPTRAP01:
-- "ForceSpell(LastTrigger,WIZARD_GREASE)", URNTRAP1: "ForceSpell([PC],TRAP_LIGHTNING_BOLT)"). The damage the trap does
-- is the damage of those spells. A spell that does no damage, (GTWEB: Web), is named.

-- The actions that cast a spell, (ACTION.IDS), each with its RES version under the same id
ZJLockInfo_Private_SpellActions = {
	[31]  = true, -- Spell
	[95]  = true, -- SpellPoint
	[113] = true, -- ForceSpell
	[114] = true, -- ForceSpellPoint
	[160] = true, -- ApplySpell
	[181] = true, -- ReallyForceSpell
	[191] = true, -- SpellNoDec
	[192] = true, -- SpellPointNoDec
	[240] = true, -- ReallyForceSpellDead
	[318] = true, -- ForceSpellRange
	[319] = true, -- ForceSpellPointRange
	[337] = true, -- ReallyForceSpellPoint
}

-- The resref of a spell number, (SPELL.IDS): the thousands its type, the rest its number, 2001 = SPWI001
ZJLockInfo_Private_SpellPrefixes = { [1] = "SPPR", [2] = "SPWI", [3] = "SPIN", [4] = "SPCL" }

-- op12 damage type, (the high word of the second parameter) => its translation key
ZJLockInfo_Private_DamageTypes = {
	[0x0]   = "Crushing",
	[0x1]   = "Acid",
	[0x2]   = "Cold",
	[0x4]   = "Electricity",
	[0x8]   = "Fire",
	[0x10]  = "Piercing",
	[0x20]  = "Poison",
	[0x40]  = "Magic",
	[0x80]  = "Missile",
	[0x100] = "Slashing",
	[0x200] = "MagicFire",
	[0x400] = "MagicCold",
	[0x800] = "Stunning",
}

-- { saving throw bit, translation key }, (the saving throw type of an effect)
ZJLockInfo_Private_SaveTypes = {
	{ 0x01, "SaveSpell"     },
	{ 0x02, "SaveBreath"    },
	{ 0x04, "SaveDeath"     },
	{ 0x08, "SaveWand"      },
	{ 0x10, "SavePolymorph" },
}

-- [script resref] = { damage = Array of the op12 effects its spells do, names = Array of the names of its spells that do
-- no damage, (GTWEB: "Web") }
ZJLockInfo_Private_ScriptSpells = {}

function ZJLockInfo_Private_ReadResref(address)
	local chars = {}
	for i = 0, 7 do
		local byte = EEex_ReadU8(address + i)
		if byte == 0 then break end
		chars[#chars + 1] = string.char(byte)
	end
	return table.concat(chars):upper()
end

-- Appends the damage effects, (op12), of the spell `resref` to `effects`, following the spells it casts, (op146 / op148),
-- one level deep. A trap has no caster level: its spell uses the first ability, (trap spells have only one).
function ZJLockInfo_Private_ReadSpellDamage(resref, effects, depth)

	local spellHeader = EEex_Resource_Demand(resref, "SPL")
	local ability = spellHeader ~= nil and spellHeader:getAbility(0) or nil
	if ability == nil then return end

	-- SPL files keep their effects offset at 0x6A, an ability its effect count at 0x1E and first effect at 0x20
	local headerAddress = EEex_UDToPtr(spellHeader)
	local abilityAddress = EEex_UDToPtr(ability)
	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local count = EEex_ReadU16(abilityAddress + 0x1E)
	local first = EEex_ReadU16(abilityAddress + 0x20)

	for i = first, first + count - 1 do
		local address = effectsAddress + 0x30 * i
		local opcode = EEex_ReadU16(address)
		-- Target 1 is the caster, (for a trap the container / door / trigger itself, never who springs it)
		if opcode == 12 and EEex_ReadU8(address + 0x2) ~= 1 then
			table.insert(effects, {
				["param1"]   = EEex_Read32(address + 0x4),
				["param2"]   = EEex_ReadU32(address + 0x8),
				["numDice"]  = EEex_ReadU32(address + 0x1C),
				["diceSize"] = EEex_ReadU32(address + 0x20),
				["saveType"] = EEex_ReadU32(address + 0x24),
				-- Special bit 8: a successful save halves the damage, else it prevents it
				["saveHalf"] = EEex_BAnd(EEex_ReadU32(address + 0x2C), 0x100) ~= 0,
			})
		elseif (opcode == 146 or opcode == 148) and depth < 1 then
			local subResref = ZJLockInfo_Private_ReadResref(address + 0x14)
			if subResref ~= "" then
				ZJLockInfo_Private_ReadSpellDamage(subResref, effects, depth + 1)
			end
		end
	end
end

-- The resref of the spell `action` casts, or nil if it doesn't cast one
function ZJLockInfo_Private_GetActionSpell(action)
	if not ZJLockInfo_Private_SpellActions[action.m_actionID] then return nil end
	-- The RES versions name the spell, the others give its number
	local resref = action.m_string1.m_pchData:get()
	if resref ~= nil and resref ~= "" then return resref:upper() end
	local number = action.m_specificID
	local prefix = ZJLockInfo_Private_SpellPrefixes[math.floor(number / 1000)]
	if prefix == nil then return nil end
	return string.format("%s%03d", prefix, number % 1000)
end

-- The name of spell `resref`, or its resref if it has none
function ZJLockInfo_Private_GetSpellName(resref)
	local spellHeader = EEex_Resource_Demand(resref, "SPL")
	local strref = spellHeader ~= nil and spellHeader.genericName or -1
	if strref >= 0 and strref < 0x7FFFFFFF then
		local name = Infinity_FetchString(strref)
		if name ~= nil and name ~= "" then return name end
	end
	return resref
end

-- The damage effects of the spells `script` casts, and the names of those that do no damage, (read once per script)
function ZJLockInfo_Private_GetScriptSpells(script)

	local scriptResref = script.cResRef:get():upper()
	local cached = ZJLockInfo_Private_ScriptSpells[scriptResref]
	if cached ~= nil then return cached end

	local effects, names, seen = {}, {}, {}
	EEex_Utility_IterateCPtrList(script.m_caList, function(conditionResponse)
		EEex_Utility_IterateCPtrList(conditionResponse.m_responseSet.m_responseList, function(response)
			EEex_Utility_IterateCPtrList(response.m_actionList, function(action)
				local resref = ZJLockInfo_Private_GetActionSpell(action)
				-- A trap that casts the same spell from two responses, (sprung and disarmed), does it once
				if resref ~= nil and not seen[resref] then
					seen[resref] = true
					local spellEffects = {}
					ZJLockInfo_Private_ReadSpellDamage(resref, spellEffects, 0)
					if #spellEffects > 0 then
						for _, effect in ipairs(spellEffects) do table.insert(effects, effect) end
					else
						-- A spell that holds, sickens or blinds, (Web, Stinking Cloud), is named instead
						table.insert(names, ZJLockInfo_Private_GetSpellName(resref))
					end
				end
			end)
		end)
	end)

	local spells = { ["damage"] = effects, ["names"] = names }
	ZJLockInfo_Private_ScriptSpells[scriptResref] = spells
	return spells
end

-- The script levels a container / door / trigger can keep its trap script in, (SCRLEV.IDS)
ZJLockInfo_Private_ScriptLevels = { 0, 1, 2, 4, 5, 6, 7 }

-- The damage effects of the trap on / of `object`, and the names of its spells that do no damage, (each once)
function ZJLockInfo_Private_GetTrapSpells(object)
	local effects, names, named = {}, {}, {}
	for _, level in ipairs(ZJLockInfo_Private_ScriptLevels) do
		local ok, script = pcall(function() return object:getScriptLevel(level) end)
		if ok and script ~= nil then
			local okRead, spells = pcall(ZJLockInfo_Private_GetScriptSpells, script)
			if okRead then
				for _, effect in ipairs(spells.damage) do table.insert(effects, effect) end
				for _, name in ipairs(spells.names) do
					if not named[name] then
						named[name] = true
						table.insert(names, name)
					end
				end
			end
		end
	end
	return effects, names
end

-- "10D6 fire" and ", half on save vs. Spell", (or ""), one damage effect
function ZJLockInfo_Private_FormatDamage(effect)

	local amount
	local mode = EEex_BAnd(effect.param2, 0xFFFF)
	if mode == 2 then
		-- A percentage of the hit points
		amount = string.format("%d%%", effect.param1)
	elseif effect.numDice > 0 and effect.diceSize > 0 then
		amount = string.format("%dD%d", effect.numDice, effect.diceSize)
		if effect.param1 ~= 0 then amount = amount..string.format("%+d", effect.param1) end
	else
		amount = tostring(effect.param1)
	end

	local typeKey = ZJLockInfo_Private_DamageTypes[EEex_RShift(effect.param2, 16)]
	local text = typeKey ~= nil and string.format("%s %s", amount, ZJLockInfo_Private_T("Damage"..typeKey)) or amount

	for _, saveType in ipairs(ZJLockInfo_Private_SaveTypes) do
		if EEex_BAnd(effect.saveType, saveType[1]) ~= 0 then
			local key = effect.saveHalf and "SaveHalf" or "SaveNegates"
			return text, ", "..string.format(ZJLockInfo_Private_T(key), ZJLockInfo_Private_T(saveType[2]))
		end
	end
	return text, ""
end

-- Appends what springing the trap on / of `object` does to `lines`: "Damage: 10D6 fire, half on save vs. Spell; 1D6
-- piercing x2", then "Effect: Web" for its spells that do no damage. Nothing for a trap that casts no spell.
function ZJLockInfo_Private_DescribeTrapSpells(lines, object)
	local effects, names = ZJLockInfo_Private_GetTrapSpells(object)
	local damage = ZJLockInfo_Private_DescribeTrapDamage(effects)
	if damage ~= nil then table.insert(lines, damage) end
	if #names > 0 then
		table.insert(lines, string.format(ZJLockInfo_Private_T("TrapEffect"), table.concat(names, ", ")))
	end
end

-- "Damage: 10D6 fire, half on save vs. Spell; 1D6 piercing x2", or nil if `effects`, (op12), is empty
function ZJLockInfo_Private_DescribeTrapDamage(effects)
	local parts, byKey = {}, {}
	for _, effect in ipairs(effects) do
		local text, save = ZJLockInfo_Private_FormatDamage(effect)
		local key = text..save
		local part = byKey[key]
		if part == nil then
			part = { ["text"] = text, ["save"] = save, ["count"] = 0 }
			byKey[key] = part
			table.insert(parts, part)
		end
		part.count = part.count + 1
	end
	if #parts == 0 then return nil end
	local texts = {}
	for _, part in ipairs(parts) do
		local count = part.count > 1 and string.format(" x%d", part.count) or ""
		table.insert(texts, part.text..count..part.save)
	end
	return string.format(ZJLockInfo_Private_T("TrapDamage"), table.concat(texts, "; "))
end

-------------
-- Chances --
-------------

-- The rolls are shared with Container Info, (ZJSprite.lua)
ZJLockInfo_Private_Chance     = ZJSprite_GetLockChance
ZJLockInfo_Private_ForceSkill = ZJSprite_GetForceSkill

-- "pick 60% (45 + d10)", the chance of `skill` against `difficulty`, with the roll it makes unless "Show Skill" is off,
-- (Good / Bad Color)
function ZJLockInfo_Private_FormatChance(key, skill, luck, difficulty)
	local chance = ZJLockInfo_Private_Chance(skill, luck, difficulty)
	local text = string.format(ZJLockInfo_Private_T(key), chance)
	if ZJLockInfo_Private_ShowSkill:get() ~= 0 then
		local roll = luck ~= 0 and string.format(ZJLockInfo_Private_T("RollLuck"), skill, luck)
			or string.format(ZJLockInfo_Private_T("Roll"), skill)
		text = text.." "..roll
	end
	-- No chance in the "Bad Color", any chance in the "Good Color", (ZJBarCol.lua)
	return (chance == 0 and ZJBarColors_WorseColorStr() or ZJBarColors_BetterColorStr())..text.."^-"
end

-- With "Best Character Only": [sprite] = true for the first of `characters` with the best chance of `skillOf`,
-- (a function(stats) giving the skill, or nil if the character can't try). Without it every character who can try.
function ZJLockInfo_Private_GetShown(characters, skillOf, difficulty)
	local shown = {}
	local best, bestChance = nil, -1
	for _, sprite in ipairs(characters) do
		local stats = sprite:getActiveStats()
		local skill = skillOf(stats)
		if skill ~= nil then
			shown[sprite] = true
			local chance = ZJLockInfo_Private_Chance(skill, stats.m_nLuck, difficulty)
			if chance > bestChance then best, bestChance = sprite, chance end
		end
	end
	if ZJLockInfo_Private_BestOnly:get() ~= 0 then
		return best ~= nil and { [best] = true } or {}
	end
	return shown
end

-- The skills of the chances, nil if the character can't try, (picking needs Open Locks, disarming Remove Traps)
function ZJLockInfo_Private_PickSkill(stats)
	return stats.m_nLockPicking > 0 and stats.m_nLockPicking or nil
end
function ZJLockInfo_Private_DisarmSkill(stats)
	return stats.m_nTraps > 0 and stats.m_nTraps or nil
end

-- The selected characters, (in selection order)
function ZJLockInfo_Private_GetCharacters()
	local characters = {}
	EEex_Sprite_IterateSelected(function(sprite)
		table.insert(characters, sprite)
	end)
	return characters
end

----------
-- Text --
----------

function ZJLockInfo_Private_DescribeLock(lines, difficulty, characters)

	if difficulty == 100 then
		table.insert(lines, ZJLockInfo_Private_T("LockImpossible"))
		return
	end

	table.insert(lines, string.format(ZJLockInfo_Private_T("Lock"), difficulty))

	local showPick = ZJLockInfo_Private_ShowPick:get() ~= 0
		and ZJLockInfo_Private_GetShown(characters, ZJLockInfo_Private_PickSkill, difficulty) or {}
	local showForce = ZJLockInfo_Private_ShowForce:get() ~= 0
		and ZJLockInfo_Private_GetShown(characters, ZJLockInfo_Private_ForceSkill, difficulty) or {}

	for _, sprite in ipairs(characters) do
		local stats = sprite:getActiveStats()
		local luck = stats.m_nLuck
		local parts = {}
		if showPick[sprite] then
			table.insert(parts, ZJLockInfo_Private_FormatChance("Pick", stats.m_nLockPicking, luck, difficulty))
		end
		if showForce[sprite] then
			table.insert(parts, ZJLockInfo_Private_FormatChance("Force", ZJLockInfo_Private_ForceSkill(stats), luck, difficulty))
		end
		if #parts > 0 then
			table.insert(lines, string.format("%s: %s", sprite:getName(), table.concat(parts, ", ")))
		end
	end
end

function ZJLockInfo_Private_DescribeTrap(lines, difficulty, characters, object)

	table.insert(lines, difficulty == 100 and ZJLockInfo_Private_T("TrapImpossible")
		or string.format(ZJLockInfo_Private_T("Trap"), difficulty))

	-- What springing it does, (also for a trap that can't be disarmed: it is the one to walk around)
	if ZJLockInfo_Private_ShowTrapDamage:get() ~= 0 then
		ZJLockInfo_Private_DescribeTrapSpells(lines, object)
	end

	if difficulty == 100 then return end

	local shown = ZJLockInfo_Private_GetShown(characters, ZJLockInfo_Private_DisarmSkill, difficulty)

	for _, sprite in ipairs(characters) do
		local stats = sprite:getActiveStats()
		if shown[sprite] then
			table.insert(lines, string.format("%s: %s", sprite:getName(),
				ZJLockInfo_Private_FormatChance("Disarm", stats.m_nTraps, stats.m_nLuck, difficulty)))
		end
	end
end

-- The text of the panel for the object under the cursor, or nil if this module has nothing to say about it
function ZJLockInfo_Private_GetText()

	if not ZJLockInfo_Private_Enabled then return nil end
	if e:GetActiveEngine() ~= worldScreen then return nil end

	local object = EEex_GameObject_GetUnderCursor()
	if object == nil then return nil end

	local lockDifficulty = ZJLockInfo_Private_GetLockDifficulty(object)
	local trapDifficulty = ZJLockInfo_Private_ShowTraps:get() ~= 0 and ZJLockInfo_Private_GetTrapDifficulty(object) or nil
	if lockDifficulty == nil and trapDifficulty == nil then return nil end

	local characters = ZJLockInfo_Private_GetCharacters()
	local lines = {}

	if lockDifficulty ~= nil then
		ZJLockInfo_Private_DescribeLock(lines, lockDifficulty, characters)
	end
	if trapDifficulty ~= nil then
		ZJLockInfo_Private_DescribeTrap(lines, trapDifficulty, characters, object)
	end

	return table.concat(lines, "\n")
end

-- @bubb_doc { ZJLockInfo_SetEnabled }
-- @summary: Temporarily turns the panel on / off. To persist this, change the ``ZJLockInfo_Enable`` option instead.
function ZJLockInfo_SetEnabled(enabled)
	ZJLockInfo_Private_Enabled = enabled
end

-----------
-- Panel --
-----------

-- After Casting Info and Creature Info: a creature is never a container, door or trap, so they never compete
ZJPopup_AddPanel({
	["name"]         = "Lock Info",
	["priority"]     = 30,
	["getText"]      = ZJLockInfo_Private_GetText,
	["getFontPoint"] = function() return ZJLockInfo_Private_FontPoint:get() end,
})
