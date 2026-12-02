--[[
+--------------------------------------------------------------------------------------------------+
| ZJSplPty - The party and a spell: who knows it, who can learn it, and how an item casts it       |
+--------------------------------------------------------------------------------------------------+
|   Shared by Spell Info, (a spell hovered in the spellbook), and Item Info, (a scroll, or another  |
|   item that casts a spell):                                                                        |
|                                                                                                  |
|     * ZJSpellParty_GetPartyLines(): for each party member who casts that kind of spell, (or       |
|       knows it), whether they know it, can learn it now, (and their chance), from which class     |
|       level they can, or why they never can. With their caster level for the spell.              |
|     * ZJSpellParty_GetItemCastLines(): the spells an item's abilities cast, the caster level      |
|       they are cast at, and the saving throws they allow, with the save bonus / penalty.         |
|                                                                                                  |
|   The rules come from the game's tables, (MXSPL*.2DA, INTMOD.2DA), and the spell's exclusion      |
|   flags, so mods that change those are followed.                                                 |
+--------------------------------------------------------------------------------------------------+
--]]

-- Loaded by every module that uses it, only the first one does anything
if ZJSpellParty_Loaded then return end
ZJSpellParty_Loaded = true

-- The "Good" / "Bad" colors, (shared by every module)
Infinity_DoFile("ZJBarCol")

---------------
-- Constants --
---------------

ZJSpellParty_DimColorStr = "^0xFFA0A0A0"
ZJSpellParty_ColorEndStr = "^-"

-- The classes, (CLASS.IDS), that cast wizard spells => { the level field of their wizard class, its spell table }.
-- A multiclass keeps its levels in the order of its name, (Fighter/Mage: m_nLevel1 = fighter, m_nLevel2 = mage).
ZJSpellParty_Private_WizardCasters = {
	[1]  = { ["level"] = "m_nLevel1", ["table"] = "MXSPLWIZ", ["class"] = "Mage"     }, -- Mage
	[5]  = { ["level"] = "m_nLevel1", ["table"] = "MXSPLBRD", ["class"] = "Bard"     }, -- Bard
	[7]  = { ["level"] = "m_nLevel2", ["table"] = "MXSPLWIZ", ["class"] = "Mage"     }, -- Fighter/Mage
	[10] = { ["level"] = "m_nLevel2", ["table"] = "MXSPLWIZ", ["class"] = "Mage"     }, -- Fighter/Mage/Thief
	[13] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLWIZ", ["class"] = "Mage"     }, -- Mage/Thief
	[14] = { ["level"] = "m_nLevel2", ["table"] = "MXSPLWIZ", ["class"] = "Mage"     }, -- Cleric/Mage
	[17] = { ["level"] = "m_nLevel2", ["table"] = "MXSPLWIZ", ["class"] = "Mage"     }, -- Fighter/Mage/Cleric
	-- A sorcerer picks its spells when it levels up, it can't learn them from scrolls
	[19] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLSRC", ["class"] = "Sorcerer", ["noScrolls"] = true },
}

-- The classes that cast priest spells => { level field, spell table, the exclusion flag that keeps a spell from them }.
-- Priests don't learn spells: they know every spell of their list for the levels they can cast.
ZJSpellParty_Private_PriestCasters = {
	[3]  = { ["level"] = "m_nLevel1", ["table"] = "MXSPLPRS", ["class"] = "Cleric",  ["exclude"] = 0x40000000 }, -- Cleric
	[6]  = { ["level"] = "m_nLevel1", ["table"] = "MXSPLPAL", ["class"] = "Paladin", ["exclude"] = 0x40000000 }, -- Paladin
	[8]  = { ["level"] = "m_nLevel2", ["table"] = "MXSPLPRS", ["class"] = "Cleric",  ["exclude"] = 0x40000000 }, -- Fighter/Cleric
	[11] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLDRU", ["class"] = "Druid",   ["exclude"] = 0x80000000 }, -- Druid
	[12] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLRAN", ["class"] = "Ranger",  ["exclude"] = 0x80000000 }, -- Ranger
	[14] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLPRS", ["class"] = "Cleric",  ["exclude"] = 0x40000000 }, -- Cleric/Mage
	[15] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLPRS", ["class"] = "Cleric",  ["exclude"] = 0x40000000 }, -- Cleric/Thief
	[16] = { ["level"] = "m_nLevel2", ["table"] = "MXSPLDRU", ["class"] = "Druid",   ["exclude"] = 0x80000000 }, -- Fighter/Druid
	[17] = { ["level"] = "m_nLevel3", ["table"] = "MXSPLPRS", ["class"] = "Cleric",  ["exclude"] = 0x40000000 }, -- Fighter/Mage/Cleric
	[18] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLPRS", ["class"] = "Cleric",  ["exclude"] = 0x40000000 }, -- Cleric/Ranger
	[21] = { ["level"] = "m_nLevel1", ["table"] = "MXSPLSHM", ["class"] = "Shaman",  ["exclude"] = 0x80000000 }, -- Shaman
}

-- The specialist bits of a spell's exclusion flags, (Abjurer 0x40 ... Generalist 0x4000). A specialist's kit has its
-- own bit, (the low word of the kit, with a high word of 0), so a spell of an opposed school has that bit set.
ZJSpellParty_Private_SpecialistBits = 0x7FC0

-- Opcodes that cast another spell. Their resource is followed for the saving throws.
ZJSpellParty_Private_CastSpellOpcodes = {
	[146] = true, -- Cast spell
	[148] = true, -- Cast spell at point
	[326] = true, -- Apply effects list
}

-- Create magical weapon: its item's effects are followed too, (Chill Touch's hand)
ZJSpellParty_Private_CreateWeaponOpcode = 111

-- How many spells / items deep the saving throws are looked for: spell -> created weapon -> the spell it casts on a hit
ZJSpellParty_Private_MaxDepth = 3

-- { saving throw bit, translation key }
ZJSpellParty_Private_SaveTypes = {
	{ 0x01, "Spell"     },
	{ 0x02, "Breath"    },
	{ 0x04, "Death"     },
	{ 0x08, "Wand"      },
	{ 0x10, "Polymorph" },
}

-------------
-- Globals --
-------------

ZJSpellParty_Private_Tables = {} -- [resref] = C2DArray, or false if it couldn't be loaded

-------------
-- Reading --
-------------

function ZJSpellParty_Private_T(key)
	return uiStrings["ZJBattleSense_TRANSLATION_SpellParty_"..key] or key
end

function ZJSpellParty_Private_FetchString(strref)
	if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
	return Infinity_FetchString(strref) or ""
end

function ZJSpellParty_Private_ReadResref(address)
	local chars = {}
	for i = 0, 7 do
		local byte = EEex_ReadU8(address + i)
		if byte == 0 then break end
		chars[#chars + 1] = string.char(byte)
	end
	return table.concat(chars):upper()
end

function ZJSpellParty_Private_Get2DA(resref)
	local array = ZJSpellParty_Private_Tables[resref]
	if array == nil then
		local ok, loaded = pcall(EEex_Resource_Load2DA, resref)
		array = ok and loaded or false
		ZJSpellParty_Private_Tables[resref] = array
	end
	return array or nil
end

-- The lowest class level of the spell table `resref` that has a spell of `spellLevel`, or nil if none has
function ZJSpellParty_Private_GetFirstLevel(resref, spellLevel)
	local array = ZJSpellParty_Private_Get2DA(resref)
	if array == nil then return nil end
	local _, sizeY = array:getDimensions()
	for row = 0, sizeY - 1 do
		local count = tonumber(array:getAtLabels(tostring(spellLevel), array:getRowLabel(row)))
		if count ~= nil and count > 0 then
			return tonumber(array:getRowLabel(row))
		end
	end
	return nil
end

-- The chance in percent that a wizard with `intelligence` learns a spell from a scroll, (INTMOD.2DA)
function ZJSpellParty_Private_GetLearnChance(intelligence)
	local array = ZJSpellParty_Private_Get2DA("INTMOD")
	if array == nil then return nil end
	local chance = tonumber(array:getAtLabels("LEARN_SPELL", tostring(intelligence)))
	return chance -- Not clamped yet: a specialist's bonus / penalty is added first
end

-- The spell `resref`: { resref, name, type, (1 = wizard, 2 = priest), level, exclusion }, or nil
function ZJSpellParty_GetSpell(resref)
	if type(resref) ~= "string" or resref == "" then return nil end
	resref = resref:upper()
	local header = EEex_Resource_Demand(resref, "SPL")
	if header == nil then return nil end
	local address = EEex_UDToPtr(header)
	return {
		["resref"]    = resref,
		["name"]      = ZJSpellParty_Private_FetchString(header.genericName),
		["type"]      = EEex_ReadU16(address + 0x1C),
		["level"]     = EEex_ReadU32(address + 0x34),
		["exclusion"] = EEex_ReadU32(address + 0x1E),
		["school"]    = EEex_ReadU8(address + 0x25), -- 1 = Abjuration ... 7 = Necromancy, 8 = Alteration
	}
end

-- The school a specialist wizard's kit specializes in, (its bit of the exclusion flags => the spell school), the
-- kit descriptions: +15% to learn spells of that school, -15% for the others, and targets save at -2 against them
ZJSpellParty_Private_SpecialistSchools = {
	[0x40]   = 1, -- Abjurer
	[0x80]   = 2, -- Conjurer
	[0x100]  = 3, -- Diviner
	[0x200]  = 4, -- Enchanter
	[0x400]  = 5, -- Illusionist
	[0x800]  = 6, -- Invoker
	[0x1000] = 7, -- Necromancer
	[0x2000] = 8, -- Transmuter
}
ZJSpellParty_Private_SpecialistLearnBonus = 15
ZJSpellParty_Private_SpecialistSavePenalty = -2

-- The school `sprite` specializes in, or nil if it isn't a specialist wizard
function ZJSpellParty_Private_GetSpecialistSchool(sprite)
	local baseStats = sprite.m_baseStats
	if baseStats.m_mageSpecUpperWord ~= 0 then return nil end -- Not a wizard kit
	return ZJSpellParty_Private_SpecialistSchools[baseStats.m_mageSpecialization]
end

-- The party members, in the order of their portraits
function ZJSpellParty_Private_GetParty()
	local party = {}
	for portraitIndex = 0, 5 do
		local sprite = EEex_Sprite_GetInPortrait(portraitIndex)
		if EEex_GameObject_IsSprite(sprite) then
			table.insert(party, sprite)
		end
	end
	return party
end

-- Whether `sprite` knows `spell`
function ZJSpellParty_Private_Knows(sprite, spell)

	local level = spell.level
	local iterator
	if spell.type == 1 then
		if level < 1 or level > 9 then return false end
		iterator = sprite:getKnownMageSpellsIterator(level, level)
	elseif spell.type == 2 then
		if level < 1 or level > 7 then return false end
		iterator = sprite:getKnownPriestSpellsIterator(level, level)
	else
		return false
	end

	for _, _, resref in iterator do
		if resref:upper() == spell.resref then return true end
	end
	return false
end

-- Whether the spell's exclusion flags keep it from a creature of `alignment`, (ALIGNMEN.IDS: 0x11 = lawful good ...
-- 0x33 = chaotic evil)
function ZJSpellParty_Private_IsAlignmentExcluded(exclusion, alignment)
	local lawChaos = math.floor(alignment / 16) -- 1 = lawful, 2 = neutral, 3 = chaotic
	local goodEvil = alignment % 16             -- 1 = good, 2 = neutral, 3 = evil
	local bits = 0
	if lawChaos == 1 then bits = bits + 0x10 elseif lawChaos == 2 then bits = bits + 0x20 elseif lawChaos == 3 then bits = bits + 0x01 end
	if goodEvil == 1 then bits = bits + 0x04 elseif goodEvil == 2 then bits = bits + 0x08 elseif goodEvil == 3 then bits = bits + 0x02 end
	return EEex_BAnd(exclusion, bits) ~= 0
end

-- Whether a specialist's opposed school keeps `spell` from `sprite`
function ZJSpellParty_Private_IsSchoolExcluded(sprite, spell)
	local baseStats = sprite.m_baseStats
	if baseStats.m_mageSpecUpperWord ~= 0 then return false end -- Not a wizard kit
	local specialization = EEex_BAnd(baseStats.m_mageSpecialization, ZJSpellParty_Private_SpecialistBits)
	return EEex_BAnd(spell.exclusion, specialization) ~= 0
end

-- The caster level `sprite` casts `spell` at, (with the effects that raise it), or nil
function ZJSpellParty_Private_GetCasterLevel(sprite, spell)
	local ok, level = pcall(function() return sprite:getCasterLevelForSpell(spell.resref, true) end)
	if ok and type(level) == "number" and level > 0 then return level end
	return nil
end

-- The classes that cast any spell they know from the slots of its level, instead of preparing each spell: Sorcerer,
-- Shaman. The engine memorizes each spell they know once per slot, and casting one uses a copy of every spell of
-- that level, so the copies of one spell count the slots.
ZJSpellParty_Private_SpontaneousClasses = { [19] = true, [21] = true }

-- Entry `index`, (0-based), of an array of structs of the sprite, (m_memorizedSpellsMage). The bindings index an
-- array of the structs themselves, (not of pointers), with getReference()
function ZJSpellParty_Private_GetArrayEntry(array, index)
	if array.getReference ~= nil then return array:getReference(index) end
	return array:get(index)
end

-- How many copies of `spell` `sprite` has memorized, and how many of them it can still cast before resting.
-- CCreatureFileMemorizedSpell: the resref at 0x0, the flags at 0x8, (bit 0: not cast yet).
function ZJSpellParty_Private_GetMemorizedCount(sprite, spell)

	local lists = spell.type == 1 and sprite.m_memorizedSpellsMage
		or spell.type == 2 and sprite.m_memorizedSpellsPriest
		or nil
	if lists == nil then return 0, 0 end

	local total, castable = 0, 0
	EEex_Utility_IterateCPtrList(ZJSpellParty_Private_GetArrayEntry(lists, spell.level - 1), function(data)
		local address = EEex_UDToPtr(data)
		if ZJSpellParty_Private_ReadResref(address) == spell.resref then
			total = total + 1
			if EEex_BAnd(EEex_ReadU16(address + 0x8), 1) ~= 0 then castable = castable + 1 end
		end
	end)
	return total, castable
end

-- "1/3 usable today", (or "2/5 level 1 slots left" for a sorcerer), "not prepared", or nil if it can't be read
function ZJSpellParty_Private_GetMemorizedText(sprite, spell)

	local ok, total, castable = pcall(ZJSpellParty_Private_GetMemorizedCount, sprite, spell)
	if not ok then return nil end

	if total == 0 then
		return ZJSpellParty_DimColorStr..ZJSpellParty_Private_T("NotPrepared")..ZJSpellParty_ColorEndStr
	end

	local text
	if ZJSpellParty_Private_SpontaneousClasses[sprite.m_typeAI.m_Class] then
		text = string.format(ZJSpellParty_Private_T("SlotsLeft"), castable, total, spell.level)
	else
		text = string.format(ZJSpellParty_Private_T("UsableToday"), castable, total)
	end
	if castable == 0 then
		text = ZJBarColors_WorseColorStr()..text..ZJSpellParty_ColorEndStr
	end
	return text
end

-- What `sprite` has to do with `spell`: { status, text } or nil if nothing, (it doesn't cast that kind of spell).
-- status: "knows", "learn" = can learn / get it now, "later" = from a higher class level, "never".
function ZJSpellParty_Private_GetStatus(sprite, spell)

	if ZJSpellParty_Private_Knows(sprite, spell) then
		return "knows", ZJSpellParty_Private_T("Knows")
	end

	local stats = sprite:getActiveStats()
	local class = sprite.m_typeAI.m_Class
	local caster = spell.type == 1 and ZJSpellParty_Private_WizardCasters[class]
		or spell.type == 2 and ZJSpellParty_Private_PriestCasters[class]
		or nil
	if caster == nil then return nil end

	local className = ZJSpellParty_Private_T("Class"..caster.class)

	if spell.type == 1 then
		if caster.noScrolls then
			return "later", ZJSpellParty_Private_T("NoScrolls")
		end
		if ZJSpellParty_Private_IsSchoolExcluded(sprite, spell) then
			return "never", ZJSpellParty_Private_T("OpposedSchool")
		end
	elseif EEex_BAnd(spell.exclusion, caster.exclude) ~= 0 then
		return "never", string.format(ZJSpellParty_Private_T("NotForClass"), className)
	end

	if ZJSpellParty_Private_IsAlignmentExcluded(spell.exclusion, sprite.m_typeAI.m_Alignment) then
		return "never", ZJSpellParty_Private_T("NotForAlignment")
	end

	local classLevel = stats[caster.level] or 0
	local firstLevel = ZJSpellParty_Private_GetFirstLevel(caster.table, spell.level)
	if firstLevel == nil then
		return "never", string.format(ZJSpellParty_Private_T("NotForClass"), className)
	end

	if classLevel < firstLevel then
		local key = spell.type == 1 and "LearnFromLevel" or "GetsFromLevel"
		return "later", string.format(ZJSpellParty_Private_T(key), className, firstLevel, classLevel)
	end

	if spell.type == 2 then
		-- A priest knows every spell of its list for the levels it can cast: this one is kept from it by something
		-- not looked at here, (a kit)
		return "never", string.format(ZJSpellParty_Private_T("NotForClass"), className)
	end

	local chance = ZJSpellParty_Private_GetLearnChance(stats.m_nINT)
	if chance == nil then
		return "learn", ZJSpellParty_Private_T("CanLearn")
	end

	-- A specialist learns spells of its own school more easily, and the others less
	local specialistSchool = ZJSpellParty_Private_GetSpecialistSchool(sprite)
	if specialistSchool ~= nil then
		local bonus = ZJSpellParty_Private_SpecialistLearnBonus
		chance = chance + (spell.school == specialistSchool and bonus or -bonus)
	end
	chance = math.max(0, math.min(100, chance))

	return "learn", string.format(ZJSpellParty_Private_T("CanLearnChance"), chance)
end

-----------
-- Party --
-----------

-- "Wizard spell, level 3, Evocation" for the spell `resref`, (the school in the "Good" color if `sprite`, may be nil,
-- specializes in it), or nil
function ZJSpellParty_GetKindLine(resref, sprite)
	local spell = ZJSpellParty_GetSpell(resref)
	if spell == nil then return nil end
	local kind = spell.type == 1 and "WizardSpell" or spell.type == 2 and "PriestSpell" or nil
	if kind == nil or spell.level < 1 then return nil end
	local text = ZJSpellParty_DimColorStr..string.format(ZJSpellParty_Private_T(kind), spell.level)
	-- "Wizard spell, level 1, Conjuration"
	local school = ZJSpellParty_Private_GetColoredSchool(spell, sprite)
	if school ~= nil then text = text..", "..ZJSpellParty_ColorEndStr..school else text = text..ZJSpellParty_ColorEndStr end
	return text
end

-- The name of the school of `spell`, (SPL 0x25, 0 = none), in the "Good" color if it is the school `sprite`
-- specializes in, (may be nil), otherwise dimmed. nil if the spell has no school.
function ZJSpellParty_Private_GetColoredSchool(spell, sprite)
	local school = uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School"..spell.school]
	if school == nil then return nil end
	local isOwnSchool = sprite ~= nil and spell.type == 1
		and ZJSpellParty_Private_GetSpecialistSchool(sprite) == spell.school
	local color = isOwnSchool and ZJBarColors_BetterColorStr() or ZJSpellParty_DimColorStr
	return color..school..ZJSpellParty_ColorEndStr
end

-- "Conjuration", the school of the spell `resref`, (in the "Good" color if `sprite` specializes in it), or nil
function ZJSpellParty_GetSchoolLine(resref, sprite)
	local spell = ZJSpellParty_GetSpell(resref)
	if spell == nil then return nil end
	local ok, school = pcall(ZJSpellParty_Private_GetColoredSchool, spell, sprite)
	return ok and school or nil
end

ZJSpellParty_MaxDescriptionLength = 700 -- The same as Item Info's, so a spell reads like its scroll

function ZJSpellParty_Private_Trim(str)
	return (str:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- The description of the spell `resref`, as Item Info shows a scroll's: only the part under a heading in capitals,
-- ("STATISTICS:"), if it has one, and cut at the same length. "" if it has none.
function ZJSpellParty_GetDescription(resref)

	local header = EEex_Resource_Demand(resref, "SPL")
	if header == nil then return "" end

	local description = ZJSpellParty_Private_Trim(
		ZJSpellParty_Private_FetchString(EEex_Read32(EEex_UDToPtr(header) + 0x50))) -- The spell's description

	local _, headingEnd = ("\n"..description):find("\n[%u\128-\255][%u%s\128-\255]*:[ \t\r]*\n")
	if headingEnd ~= nil then
		local statistics = ZJSpellParty_Private_Trim(description:sub(headingEnd))
		if statistics ~= "" then description = statistics end
	end

	local maxLength = ZJSpellParty_MaxDescriptionLength
	if #description <= maxLength then return description end
	local cut = description:sub(1, maxLength)
	local lastSpace = cut:match(".*()%s")
	if lastSpace ~= nil and lastSpace > maxLength / 2 then
		cut = cut:sub(1, lastSpace - 1)
	end
	return ZJSpellParty_Private_Trim(cut):gsub("[,;:%.]+$", "").."..."
end

-- A save bonus for the popups: "0", or a bonus in the "Bad" color, (it helps the target), and a penalty in the "Good"
-- color. `displayType`, (Spell Info's "Save Display Type", nil = 0), shows it as the bonus to the d20 roll, ("-2"), as
-- what it does to the target's chance to save, ("-10%", 5% a point), or both, ("-2 (-10%)").
function ZJSpellParty_Private_FormatSaveMod(saveMod, displayType)
	if saveMod == 0 then return "0" end
	local color = saveMod > 0 and ZJBarColors_WorseColorStr() or ZJBarColors_BetterColorStr()
	local text
	if displayType == 1 then
		text = string.format("%+d%%", saveMod * 5)
	elseif displayType == 2 then
		text = string.format("%+d (%+d%%)", saveMod, saveMod * 5)
	else
		text = string.format("%+d", saveMod)
	end
	return color..text..ZJSpellParty_ColorEndStr
end

-- The saving throws `spell` allows when `sprite` casts it at `casterLevel`, with their total bonus / penalty, (the
-- spell's own, and a specialist's -2 for its school): an array of { save name, bonus }, empty if it allows no save
function ZJSpellParty_Private_GetCasterSaves(sprite, spell, casterLevel)

	local saves = {}
	ZJSpellParty_Private_AddSpellSaves(spell.resref, saves, 0, casterLevel)

	local specialistMod = 0
	if spell.type == 1 and ZJSpellParty_Private_GetSpecialistSchool(sprite) == spell.school then
		specialistMod = ZJSpellParty_Private_SpecialistSavePenalty
	end

	local result = {}
	for _, entry in ipairs(ZJSpellParty_Private_SaveTypes) do
		local spellMod = saves[entry[1]]
		if spellMod ~= nil then
			table.insert(result, { ZJSpellParty_Private_T("Save"..entry[2]), spellMod + specialistMod })
		end
	end
	return result
end

-- "save vs. Spell -2", (several joined by ", "), for the party lines, or nil if the spell allows no save
function ZJSpellParty_Private_GetCasterSaveText(sprite, spell, casterLevel, saveDisplayType)
	local parts = {}
	for _, save in ipairs(ZJSpellParty_Private_GetCasterSaves(sprite, spell, casterLevel)) do
		table.insert(parts, string.format(ZJSpellParty_Private_T("CasterSave"), save[1],
			ZJSpellParty_Private_FormatSaveMod(save[2], saveDisplayType)))
	end
	if #parts == 0 then return nil end
	return table.concat(parts, ", ")
end

-- The longest limited duration, (in seconds), of the effects of the ability at `abilityAddress`, following the spells
-- they cast, or 0 if none lasts, (an instant spell, or only permanent effects)
function ZJSpellParty_Private_GetAbilityDuration(headerAddress, abilityAddress, depth, casterLevel)

	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local count = EEex_ReadU16(abilityAddress + 0x1E)
	local first = EEex_ReadU16(abilityAddress + 0x20)
	local longest = 0

	for i = first, first + count - 1 do

		local address = effectsAddress + 0x30 * i
		local timing = EEex_ReadU8(address + 0xC)
		local duration = EEex_ReadU32(address + 0xE)

		if timing == 0 then
			longest = math.max(longest, duration)                 -- Seconds
		elseif timing == 10 then
			longest = math.max(longest, math.floor(duration / 15)) -- Ticks, 15 a second
		end

		if depth < ZJSpellParty_Private_MaxDepth
			and ZJSpellParty_Private_CastSpellOpcodes[EEex_ReadU16(address)]
		then
			local resref = ZJSpellParty_Private_ReadResref(address + 0x14)
			local header = resref ~= "" and EEex_Resource_Demand(resref, "SPL") or nil
			local ability = header and (header:getAbilityForLevel(math.max(casterLevel, 1)) or header:getAbility(0))
			if ability ~= nil then
				longest = math.max(longest, ZJSpellParty_Private_GetAbilityDuration(
					EEex_UDToPtr(header), EEex_UDToPtr(ability), depth + 1, casterLevel))
			end
		end
	end

	return longest
end

-- "10 turns", "3 rounds", "8 seconds", (a round is 6 seconds, a turn 10 rounds)
function ZJSpellParty_Private_FormatDuration(seconds)
	if seconds >= 60 and seconds % 60 == 0 then
		return string.format(ZJSpellParty_Private_T(seconds == 60 and "Turn" or "Turns"), seconds / 60)
	elseif seconds >= 6 and seconds % 6 == 0 then
		return string.format(ZJSpellParty_Private_T(seconds == 6 and "Round" or "Rounds"), seconds / 6)
	end
	return string.format(ZJSpellParty_Private_T("Seconds"), seconds)
end

-- "Casting time 3" and "Duration 8 rounds", (at `casterLevel`), for the spell `resref`. The duration is left out
-- when nothing it does lasts. An empty table if the spell can't be read.
function ZJSpellParty_Private_GetCastingLines(resref, casterLevel)

	local lines = {}
	local header = EEex_Resource_Demand(resref, "SPL")
	if header == nil then return lines end
	local ability = header:getAbilityForLevel(math.max(casterLevel, 1)) or header:getAbility(0)
	if ability == nil then return lines end

	local headerAddress, abilityAddress = EEex_UDToPtr(header), EEex_UDToPtr(ability)

	table.insert(lines, string.format(ZJSpellParty_Private_T("CastingTime"), EEex_ReadU16(abilityAddress + 0x12)))

	local duration = ZJSpellParty_Private_GetAbilityDuration(headerAddress, abilityAddress, 0, casterLevel)
	if duration > 0 then
		table.insert(lines, string.format(ZJSpellParty_Private_T("Duration"), ZJSpellParty_Private_FormatDuration(duration)))
	end

	return lines
end

-- The lines about `sprite` casting the spell `resref`, or nil if it isn't a spell:
--
--   Casting time 1
--   Duration 8 rounds
--   Caster level 5
--   Save vs. Spell -2
--
-- `options`, (may be nil): "hideCasting" leaves out the casting time and duration, "saveDisplayType" is passed to
-- ZJSpellParty_Private_FormatSaveMod()
function ZJSpellParty_GetCasterLine(sprite, resref, options)

	local spell = ZJSpellParty_GetSpell(resref)
	if spell == nil then return nil end

	options = options or {}
	local lines = {}

	local casterLevel = ZJSpellParty_Private_GetCasterLevel(sprite, spell)

	local okCasting, castingLines = true, {}
	if not options.hideCasting then
		okCasting, castingLines = pcall(ZJSpellParty_Private_GetCastingLines, spell.resref, casterLevel or 1)
	end
	if okCasting then
		for _, line in ipairs(castingLines) do table.insert(lines, line) end
	end

	if casterLevel ~= nil then
		table.insert(lines, string.format(ZJSpellParty_Private_T("CasterLevelLine"), casterLevel))
	end

	local okSaves, saves = pcall(ZJSpellParty_Private_GetCasterSaves, sprite, spell, casterLevel or 1)
	if okSaves then
		for _, save in ipairs(saves) do
			table.insert(lines, string.format(ZJSpellParty_Private_T("Save"), save[1],
				ZJSpellParty_Private_FormatSaveMod(save[2], options.saveDisplayType)))
		end
	end

	if #lines == 0 then return nil end
	return table.concat(lines, "\n")
end

-- The line shown instead of the party's lines when nobody in the party has anything to do with the spell
function ZJSpellParty_GetNoneInPartyLine()
	return ZJSpellParty_DimColorStr..ZJSpellParty_Private_T("NoneInParty")..ZJSpellParty_ColorEndStr
end

-- The lines about the spell `resref` for each party member who casts that kind of spell, or knows it:
--
--   Edwin (caster level 7): knows it, 1/3 usable today
--   Imoen (caster level 4): can learn it, 65%
--   Xan: can learn it from mage level 5 (now 3)
--
-- Returns an empty table if the spell isn't a wizard / priest spell, or nobody in the party has anything to do with it.
-- `saveDisplayType`, (may be nil), is passed to ZJSpellParty_Private_FormatSaveMod().
function ZJSpellParty_GetPartyLines(resref, saveDisplayType)

	local lines = {}
	local spell = ZJSpellParty_GetSpell(resref)
	if spell == nil or (spell.type ~= 1 and spell.type ~= 2) then return lines end

	local better, worse = ZJBarColors_BetterColorStr(), ZJBarColors_WorseColorStr()
	local colors = {
		["knows"] = "",
		["learn"] = better,
		["later"] = ZJSpellParty_DimColorStr,
		["never"] = worse,
	}

	for _, sprite in ipairs(ZJSpellParty_Private_GetParty()) do

		local ok, status, text = pcall(ZJSpellParty_Private_GetStatus, sprite, spell)

		if ok and status ~= nil then

			local okName, name = pcall(function() return sprite:getName() end)
			name = okName and name or "?"

			-- A specialist of the spell's school: the name in the "Good" color
			local okSchool, specialistSchool = pcall(ZJSpellParty_Private_GetSpecialistSchool, sprite)
			if spell.type == 1 and okSchool and specialistSchool == spell.school then
				name = better..name..ZJSpellParty_ColorEndStr
			end

			-- The caster level and the saves only matter to those who can cast it, (or soon can)
			-- Edwin (caster level 5): knows it, save vs. Spell 0
			local who, saves = name, ""
			if status == "knows" or status == "learn" then
				local casterLevel = ZJSpellParty_Private_GetCasterLevel(sprite, spell)
				if casterLevel ~= nil then
					who = string.format("%s (%s)", name, string.format(ZJSpellParty_Private_T("CasterLevel"), casterLevel))
				end
				local okSaves, saveText = pcall(ZJSpellParty_Private_GetCasterSaveText, sprite, spell, casterLevel or 1, saveDisplayType)
				if okSaves and saveText ~= nil then
					saves = ", "..saveText
				end
			end

			-- How many times they can still cast it today: Edwin: knows it, 1/3 usable today
			local prepared = ""
			if status == "knows" then
				local memorizedText = ZJSpellParty_Private_GetMemorizedText(sprite, spell)
				if memorizedText ~= nil then prepared = ", "..memorizedText end
			end

			local color = colors[status]
			table.insert(lines, string.format("%s: %s%s%s%s%s", who, color, text,
				color ~= "" and ZJSpellParty_ColorEndStr or "", prepared, saves))
		end
	end

	return lines
end

-----------
-- Items --
-----------

-- The saving throws the effects of the ability at `abilityAddress` allow, (following the spells they cast), added to
-- `saves`: [save bit] = the lowest save bonus seen, (a penalty is negative)
function ZJSpellParty_Private_AddAbilitySaves(headerAddress, abilityAddress, saves, depth, casterLevel)

	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local count = EEex_ReadU16(abilityAddress + 0x1E)
	local first = EEex_ReadU16(abilityAddress + 0x20)

	for i = first, first + count - 1 do

		local address = effectsAddress + 0x30 * i
		local opcode = EEex_ReadU16(address)
		local saveType = EEex_ReadU32(address + 0x24)
		local saveMod = EEex_Read32(address + 0x28)

		for _, entry in ipairs(ZJSpellParty_Private_SaveTypes) do
			local bit = entry[1]
			if EEex_BAnd(saveType, bit) ~= 0 and (saves[bit] == nil or saveMod < saves[bit]) then
				saves[bit] = saveMod
			end
		end

		if depth < ZJSpellParty_Private_MaxDepth then
			local resref = ZJSpellParty_Private_ReadResref(address + 0x14)
			if resref ~= "" then
				if ZJSpellParty_Private_CastSpellOpcodes[opcode] then
					ZJSpellParty_Private_AddSpellSaves(resref, saves, depth + 1, casterLevel)
				elseif opcode == ZJSpellParty_Private_CreateWeaponOpcode then
					ZJSpellParty_Private_AddItemSaves(resref, saves, depth + 1, casterLevel)
				end
			end
		end
	end
end

-- The saving throws the spell `resref` allows at `casterLevel`, added to `saves`
function ZJSpellParty_Private_AddSpellSaves(resref, saves, depth, casterLevel)
	local header = EEex_Resource_Demand(resref, "SPL")
	if header == nil then return end
	local ability = header:getAbilityForLevel(math.max(casterLevel, 1)) or header:getAbility(0)
	if ability == nil then return end
	ZJSpellParty_Private_AddAbilitySaves(EEex_UDToPtr(header), EEex_UDToPtr(ability), saves, depth, casterLevel)
end

-- The saving throws the abilities of the item `resref` allow, added to `saves`, (a weapon a spell creates: Chill Touch's
-- hand casts the spell with the save when it hits)
function ZJSpellParty_Private_AddItemSaves(resref, saves, depth, casterLevel)
	local header = EEex_Resource_Demand(resref, "ITM")
	if header == nil then return end
	local headerAddress = EEex_UDToPtr(header)
	for abilityIndex = 0, header.abilityCount - 1 do
		local abilityAddress = headerAddress + header.abilityOffset + 0x38 * abilityIndex
		ZJSpellParty_Private_AddAbilitySaves(headerAddress, abilityAddress, saves, depth, casterLevel)
	end
end

-- "Save vs. Breath -2", one line per saving throw in `saves`, or an empty table
function ZJSpellParty_Private_GetSaveLines(saves)
	local lines = {}
	for _, entry in ipairs(ZJSpellParty_Private_SaveTypes) do
		local saveMod = saves[entry[1]]
		if saveMod ~= nil then
			table.insert(lines, string.format(ZJSpellParty_Private_T("Save"), ZJSpellParty_Private_T("Save"..entry[2]),
				ZJSpellParty_Private_FormatSaveMod(saveMod)))
		end
	end
	return lines
end

-- The spells the abilities of the item `resref` cast: an array of { resref, level }, (level nil = the user's caster
-- level), in the order of the abilities, each spell once
function ZJSpellParty_Private_GetItemCasts(resref)

	local casts = {}
	local header = EEex_Resource_Demand(resref, "ITM")
	if header == nil then return casts end

	local headerAddress = EEex_UDToPtr(header)
	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local seen = {}

	for abilityIndex = 0, header.abilityCount - 1 do

		local abilityAddress = headerAddress + header.abilityOffset + 0x38 * abilityIndex
		local count = EEex_ReadU16(abilityAddress + 0x1E)
		local first = EEex_ReadU16(abilityAddress + 0x20)

		for i = first, first + count - 1 do
			local address = effectsAddress + 0x30 * i
			local opcode = EEex_ReadU16(address)
			if opcode == 146 or opcode == 148 then
				local spellResref = ZJSpellParty_Private_ReadResref(address + 0x14)
				if spellResref ~= "" and not seen[spellResref] then
					seen[spellResref] = true
					-- Parameter 1 is the casting level, parameter 2 the mode: 1 casts at the user's own level, and a
					-- casting level of 0 also means the user's
					local level = EEex_Read32(address + 0x4)
					local mode = EEex_ReadU32(address + 0x8)
					table.insert(casts, {
						["resref"] = spellResref,
						["level"]  = (mode ~= 1 and level > 0) and level or nil,
					})
				end
			end
		end
	end

	return casts
end

-- The spell the item `resref` teaches, (op147, Learn spell), or nil
function ZJSpellParty_GetItemLearnedSpell(resref)

	local header = EEex_Resource_Demand(resref, "ITM")
	if header == nil then return nil end

	local headerAddress = EEex_UDToPtr(header)
	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)

	for abilityIndex = 0, header.abilityCount - 1 do
		local abilityAddress = headerAddress + header.abilityOffset + 0x38 * abilityIndex
		local count = EEex_ReadU16(abilityAddress + 0x1E)
		local first = EEex_ReadU16(abilityAddress + 0x20)
		for i = first, first + count - 1 do
			local address = effectsAddress + 0x30 * i
			if EEex_ReadU16(address) == 147 then
				local spellResref = ZJSpellParty_Private_ReadResref(address + 0x14)
				if spellResref ~= "" then return spellResref end
			end
		end
	end

	return nil
end

-- The wizard / priest spell a scroll is about: the one it teaches, otherwise the first one it casts, or nil
function ZJSpellParty_GetItemSpell(resref)
	local learned = ZJSpellParty_GetItemLearnedSpell(resref)
	if learned ~= nil then return learned end
	for _, cast in ipairs(ZJSpellParty_Private_GetItemCasts(resref)) do
		local spell = ZJSpellParty_GetSpell(cast.resref)
		if spell ~= nil and (spell.type == 1 or spell.type == 2) then return spell.resref end
	end
	return nil
end

-- How the item `resref` casts its spells, for `sprite`, (the character it is for, may be nil):
--
--   Casts Skull Trap at caster level 10
--   Save vs. Breath (-2)
--
-- Spells without a name, (the engine's own helper spells), are left out. Returns an empty table if it casts none.
function ZJSpellParty_GetItemCastLines(resref, sprite)

	local lines = {}

	for _, cast in ipairs(ZJSpellParty_Private_GetItemCasts(resref)) do

		local spell = ZJSpellParty_GetSpell(cast.resref)

		if spell ~= nil and spell.name ~= "" then

			if cast.level ~= nil then
				table.insert(lines, string.format(ZJSpellParty_Private_T("CastsAtLevel"), spell.name, cast.level))
			else
				table.insert(lines, string.format(ZJSpellParty_Private_T("CastsAtUserLevel"), spell.name))
			end

			-- The saves of the ability the spell is cast with: at the item's level, or at the character's
			local casterLevel = cast.level
			if casterLevel == nil and sprite ~= nil then
				casterLevel = ZJSpellParty_Private_GetCasterLevel(sprite, spell)
			end

			local saves = {}
			local ok = pcall(ZJSpellParty_Private_AddSpellSaves, spell.resref, saves, 0, casterLevel or 1)
			if ok then
				for _, saveLine in ipairs(ZJSpellParty_Private_GetSaveLines(saves)) do
					table.insert(lines, saveLine)
				end
			end
		end
	end

	return lines
end
