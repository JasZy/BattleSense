--[[
+--------------------------------------------------------------------------------------------------------------+
| ZJCastingInfo - What a spell will do to the creature under the cursor, while the spell waits for a target    |
+--------------------------------------------------------------------------------------------------------------+
|   When a spell, or an item ability such as a wand or a scroll, is picked from the action bar, the game      |
|   waits for a target, (CInfGame.m_nState 1 / 2), and the selected caster's m_currentUseButton names it.     |
|   This popup reads the spell's effects for the caster's level, (following "cast spell" effects into the     |
|   spells they cast), and compares them with the creature under the cursor:                                 |
|                                                                                                              |
|     * Its magic resistance, and whether the spell can be resisted at all                                      |
|     * The saving throws it gets, and the roll it needs                                                        |
|     * The damage the spell does, with the creature's resistance to each element                              |
|     * The hit points it heals, (op17), and the spells on the creature it dispels, (op58), with the chance     |
|     * Why it would be unaffected: immunities to the effect / spell / level / school, the spell's own          |
|       exclusions, (SPLPROT.2DA checks, e.g. Sleep doesn't affect elves), and level limits                     |
|                                                                                                              |
|   Hovering the Turn Undead button of the action bar shows who in the party turns undead, best first, and     |
|   what the character whose button it is would do to the undead it can reach.                                 |
|                                                                                                              |
|   This is read-only: it never changes what the spell does.                                                   |
+--------------------------------------------------------------------------------------------------------------+
--]]

-- The popup this module adds its panel to, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")
-- The areas of spells / items, (shared with Creature Info)
Infinity_DoFile("ZJArea")
-- The colors, and the button that steps through them, (shared with Timer and Creature Info)
Infinity_DoFile("ZJBarCol")
-- The casting time and duration of a spell, (shared with Spell Info)
Infinity_DoFile("ZJSplPty")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
ZJCastingInfo_Private_OpenOn = EEex_Options_Register("ZJCastingInfo_Enable", ZJPopup_NewSwitch("Casting Info", {
	["onChange"] = function(self, oldValue) ZJCastingInfo_SetEnabled(self:get() ~= 0) end,
}))

ZJCastingInfo_Private_FontPoint = EEex_Options_Register("ZJCastingInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = 11,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Font Point" }),
}))

-- 0 = Minimum d20 roll needed to save, 1 = Chance to save, 2 = Both
ZJCastingInfo_Private_SaveDisplayType = EEex_Options_Register("ZJCastingInfo_SaveDisplayType", EEex_Options_Option.new({
	["default"]  = 2,
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 2 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Save Display Type" }),
}))

ZJCastingInfo_Private_ShowMagicResistance = EEex_Options_Register("ZJCastingInfo_ShowMagicResistance", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Magic Resistance" }),
}))

ZJCastingInfo_Private_ShowSavingThrows = EEex_Options_Register("ZJCastingInfo_ShowSavingThrows", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Saving Throws" }),
}))

ZJCastingInfo_Private_ShowDamage = EEex_Options_Register("ZJCastingInfo_ShowDamage", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Damage" }),
}))

ZJCastingInfo_Private_ShowStatChanges = EEex_Options_Register("ZJCastingInfo_ShowStatChanges", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Stat Changes" }),
}))

ZJCastingInfo_Private_ShowHealing = EEex_Options_Register("ZJCastingInfo_ShowHealing", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Healing" }),
}))

ZJCastingInfo_Private_ShowDispels = EEex_Options_Register("ZJCastingInfo_ShowDispels", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Dispels" }),
}))

ZJCastingInfo_Private_ShowAreaCreatures = EEex_Options_Register("ZJCastingInfo_ShowAreaCreatures", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Creatures In Area" }),
}))

ZJCastingInfo_Private_ShowOnActionbar = EEex_Options_Register("ZJCastingInfo_ShowOnActionbar", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show On Action Bar" }),
}))

ZJCastingInfo_Private_ShowImmunities = EEex_Options_Register("ZJCastingInfo_ShowImmunities", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Immunities" }),
}))

ZJCastingInfo_Private_ShowDistance = EEex_Options_Register("ZJCastingInfo_ShowDistance", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Distance" }),
}))

ZJCastingInfo_Private_ShowOnParty = EEex_Options_Register("ZJCastingInfo_ShowOnParty", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show On Party" }),
}))

ZJCastingInfo_Private_ShowAreas = EEex_Options_Register("ZJCastingInfo_ShowAreas", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Areas" }),
}))

ZJCastingInfo_Private_ShowTurnUndead = EEex_Options_Register("ZJCastingInfo_ShowTurnUndead", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Casting Info Module: Show Turn Undead" }),
}))

-- The colors of the areas, one of the bar colors, (ZJBarCol.lua), so an area can match its timer bar. No Off: "Show
-- Areas" turns them off.
local registerAreaColorOption = function(name, default)
	return ZJBarColors_RegisterColorOption("ZJCastingInfo_"..name.."AreaColor", "Casting Info Module: "..name.." Area Color", default)
end

-- [area type] = Its color option, "spell" = a spell / item ability, (and a cone), "modal" = turn undead / find traps
ZJCastingInfo_Private_AreaColors = {
	["spell"] = registerAreaColorOption("Spell", 6), -- Blue
	["modal"] = registerAreaColorOption("Modal", 3), -- Yellow
}

EEex_Options_AddTab("ZJBattleSense_Options_TRANSLATION_CastingInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_SaveDisplayType",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Description",
			["widget"]      = EEex_Options_HorizontalMultiToggleWidget.new({
				["toggles"] = {
					{
						["label"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Roll",
						["data"] = { ["toggleValue"] = 0 },
					},
					{
						["label"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Percentage",
						["data"] = { ["toggleValue"] = 1 },
					},
					{
						["label"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Both",
						["data"] = { ["toggleValue"] = 2 },
					},
				},
			}),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowMagicResistance",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowMagicResistance",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowMagicResistance_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowSavingThrows",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowSavingThrows",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowSavingThrows_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowDamage",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDamage",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDamage_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowStatChanges",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowStatChanges",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowStatChanges_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowHealing",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowHealing",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowHealing_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowDispels",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDispels",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDispels_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowAreaCreatures",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreaCreatures",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreaCreatures_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowOnActionbar",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnActionbar",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnActionbar_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowImmunities",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowImmunities",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowImmunities_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowDistance",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDistance",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDistance_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowOnParty",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnParty",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnParty_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowAreas",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreas",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreas_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ShowTurnUndead",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowTurnUndead",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowTurnUndead_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_SpellAreaColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SpellAreaColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SpellAreaColor_Description",
			["widget"]      = ZJBarColors_ColorWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCastingInfo_ModalAreaColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ModalAreaColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_ModalAreaColor_Description",
			["widget"]      = ZJBarColors_ColorWidget.new(),
		}),
	},
} end)

---------------
-- Constants --
---------------

ZJCastingInfo_Private_GreyColorStr  = "^0xFFA0A0A0"

-- Effect target types that land on the creature that was clicked, (not on the caster or the caster's party)
ZJCastingInfo_Private_TargetsCreature = {
	[2] = true, -- Preset target
	[4] = true, -- Everyone
	[5] = true, -- Everyone except party
	[7] = true, -- Target group
	[8] = true, -- Everyone except self
}

-- Opcodes that cast another spell on the target. Their resource is followed, so a wand that casts a spell, or a spell
-- that casts its effects through a sub-spell, (like Chant), is read the same way as the spell itself.
ZJCastingInfo_Private_CastSpellOpcodes = {
	[146] = true, -- Cast spell
	[148] = true, -- Cast spell at point
	[326] = true, -- Apply effects list
}

-- Opcodes that make the target immune to a spell when it matches a SPLPROT.2DA row
ZJCastingInfo_Private_SplprotOpcodes = {
	[318] = true, -- Protection from resource
	[324] = true, -- Immunity to resource and message
}

-- The opcodes worth naming in an immunity, and that can be limited to a level range by their dice fields
ZJCastingInfo_Private_OpcodeNames = {
	[  3] = "berserk",        [  5] = "charm",          [ 13] = "instant death",  [ 24] = "fear",
	[ 25] = "poison",         [ 38] = "silence",        [ 39] = "sleep",          [ 40] = "slow",
	[ 45] = "stun",           [ 55] = "instant death",  [ 74] = "blindness",      [ 76] = "feeblemind",
	[ 78] = "disease",        [ 80] = "deafness",       [109] = "hold",           [128] = "confusion",
	[134] = "petrification",  [135] = "polymorph",      [154] = "entangle",       [157] = "web",
	[158] = "grease",         [175] = "hold",           [185] = "hold",           [209] = "instant death",
	[211] = "imprisonment",   [213] = "maze",           [216] = "level drain",    [238] = "disintegration",
}

ZJCastingInfo_Private_SchoolNames = {
	[1] = "Abjuration", [2] = "Conjuration", [3] = "Divination", [4] = "Enchantment",
	[5] = "Illusion",   [6] = "Evocation",   [7] = "Necromancy", [8] = "Alteration",
}

-- { saving throw bit, translation key, stat field }
ZJCastingInfo_Private_SaveTypes = {
	{ 0x01, "Spell",     "m_nSaveVSSpell"  },
	{ 0x02, "Breath",    "m_nSaveVSBreath" },
	{ 0x04, "Death",     "m_nSaveVSDeath"  },
	{ 0x08, "Wand",      "m_nSaveVSWands"  },
	{ 0x10, "Polymorph", "m_nSaveVSPoly"   },
}

-- op12 damage type, (the high word of the second parameter) => { name, resistance stat field }
ZJCastingInfo_Private_DamageTypes = {
	[0x0]   = { "crushing",     "m_nResistCrushing"    },
	[0x1]   = { "acid",         "m_nResistAcid"        },
	[0x2]   = { "cold",         "m_nResistCold"        },
	[0x4]   = { "electricity",  "m_nResistElectricity" },
	[0x8]   = { "fire",         "m_nResistFire"        },
	[0x10]  = { "piercing",     "m_nResistPiercing"    },
	[0x20]  = { "poison",       nil                    },
	[0x40]  = { "magic",        nil                    },
	[0x80]  = { "missile",      "m_nResistMissile"     },
	[0x100] = { "slashing",     "m_nResistSlashing"    },
	[0x200] = { "magic fire",   "m_nResistMagicFire"   },
	[0x400] = { "magic cold",   "m_nResistMagicCold"   },
	[0x800] = { "stunning",     nil                    },
}

-- Projectiles, (MISSILE.IDS, the projectile field of an ability: 0x26 in SPL, 0x2A in ITM), that are several missiles,
-- each one doing the ability's damage: Magic Missile's, one more every other caster level
ZJCastingInfo_Private_MissileCounts = { [68] = 1, [69] = 2, [70] = 3, [71] = 4, [72] = 5, [73] = 6 }

-- SPLPROT.2DA stats above 0x100 that aren't plain creature stats => a function returning the creature's value
ZJCastingInfo_Private_SplprotSpecialStats = {
	[0x10a] = function(sprite) return sprite.m_typeAI.m_EnemyAlly end,
	[0x10b] = function(sprite) return sprite.m_typeAI.m_General   end,
	[0x10c] = function(sprite) return sprite.m_typeAI.m_Race      end,
	[0x10d] = function(sprite) return sprite.m_typeAI.m_Class     end,
}

-- The .IDS that names the values of a SPLPROT.2DA stat, (Hold Person excludes "GENERAL!=1", a creature that isn't a HUMANOID)
ZJCastingInfo_Private_SplprotStatIDS = {
	[0x10a] = "EA",
	[0x10b] = "GENERAL",
	[0x10c] = "RACE",
	[0x10d] = "CLASS",
}
ZJCastingInfo_Private_LoadedIDS = {} -- [IDS name] = CAIIdList, loaded the first time it is needed

-- SPLPROT.2DA relations that are simple comparisons, (the bitwise ones are left out, they decide nothing here)
ZJCastingInfo_Private_SplprotRelations = {
	[0] = function(a, b) return a <= b end,
	[1] = function(a, b) return a == b end,
	[2] = function(a, b) return a <  b end,
	[3] = function(a, b) return a >  b end,
	[4] = function(a, b) return a >= b end,
	[5] = function(a, b) return a ~= b end,
}

-------------
-- Globals --
-------------

ZJCastingInfo_Private_Enabled       = false -- Set by the "ZJCastingInfo_Enable" option, (the "Battle Sense Modules" tab), once the file has loaded
ZJCastingInfo_Private_ErrorReported = false
ZJCastingInfo_Private_Splprot     = nil -- C2DArray, loaded the first time it is needed
ZJCastingInfo_Private_NameCache   = {}  -- [resref] = display name ("" if none)

-------------
-- Reading --
-------------

function ZJCastingInfo_Private_T(key)
	return uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_"..key] or key
end

function ZJCastingInfo_Private_FetchString(strref)
	if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
	return Infinity_FetchString(strref) or ""
end

function ZJCastingInfo_Private_ReadResref(address)
	local chars = {}
	for i = 0, 7 do
		local byte = EEex_ReadU8(address + i)
		if byte == 0 then break end
		chars[#chars + 1] = string.char(byte)
	end
	return table.concat(chars):upper()
end

-- Returns the display name of the spell / item `resref`, or "" if it has none. A sub-spell without a name of its own
-- borrows its parent's, (the same resref without the letters at the end, SPPR203D -> SPPR203).
function ZJCastingInfo_Private_GetSourceName(resref)

	local cached = ZJCastingInfo_Private_NameCache[resref]
	if cached ~= nil then return cached end

	local lookup = function(toLookup)
		local spellHeader = EEex_Resource_Demand(toLookup, "SPL")
		if spellHeader ~= nil then
			local name = ZJCastingInfo_Private_FetchString(spellHeader.genericName)
			if name ~= "" then return name end
		end
		local itemHeader = EEex_Resource_Demand(toLookup, "ITM")
		if itemHeader ~= nil then
			local name = ZJCastingInfo_Private_FetchString(itemHeader.identifiedName)
			if name == "" then name = ZJCastingInfo_Private_FetchString(itemHeader.genericName) end
			return name
		end
		return ""
	end

	local name = lookup(resref)
	if name == "" then
		local parentResref = resref:match("^(.-%d)%a+$")
		if parentResref ~= nil then name = lookup(parentResref) end
	end

	ZJCastingInfo_Private_NameCache[resref] = name
	return name
end

-- Returns the name of the spell / item `resref` that a protection comes from, or "" if it isn't worth naming.
-- A creature's built-in immunities come from hidden items it can't drop, (a skeleton's "Ring"); naming those
-- would suggest it wears something that protects it.
function ZJCastingInfo_Private_GetProtectionSourceName(resref)
	if EEex_Resource_Demand(resref, "SPL") == nil then
		local itemHeader = EEex_Resource_Demand(resref, "ITM")
		if itemHeader ~= nil and (EEex_BAnd(itemHeader.itemFlags, 0x4) == 0 -- BIT2 = droppable
			or ZJCastingInfo_Private_FetchString(itemHeader.identifiedName) == "")
		then
			return ""
		end
	end
	return ZJCastingInfo_Private_GetSourceName(resref)
end

-- Effect target types that land on the caster itself, whatever the spell is aimed at
ZJCastingInfo_Private_TargetsCaster = {
	[1] = true, -- Self
	[9] = true, -- Original caster
}

-- Returns the filters of a spell / item ability whose projectile is `missileType`: the filters of what cast it,
-- (`parentFilters`, a sub-spell cast on a creature only reaches the creatures its parent reached), plus its own
-- projectile's "affect only enemies / allies", (ZJArea's area.targets)
function ZJCastingInfo_Private_GetFilters(parentFilters, missileType)
	local filters = {}
	for _, filter in ipairs(parentFilters or {}) do table.insert(filters, filter) end
	local area = missileType ~= nil and ZJArea_GetProjectileArea(missileType) or nil
	if area and area.targets ~= nil then table.insert(filters, area.targets) end
	return filters
end

-- Whether the projectile `missileType`, (nil = none), explodes in an area
function ZJCastingInfo_Private_HasProjectileArea(missileType)
	local area = missileType ~= nil and ZJArea_GetProjectileArea(missileType) or nil
	return area and area.range > 0 or false
end

-- Appends the effects of the ability at `abilityAddress`, (an SPL or ITM ability, both keep their effect count at
-- 0x1E and their first effect index at 0x20), to `effects`. `origin` is what the effects are blocked by: the spell's
-- resref, level, school and secondary type, and the filters of its projectiles, (origin.filters), and whether it was
-- cast on the caster, (origin.castOnCaster, a sub-spell cast by an op146 that targets the caster).
--
-- Each effect gets `lands`: "target" for an effect that lands on the creature the spell reaches, (or every creature in
-- its area), "caster" for one that lands on the caster itself, (see ZJCastingInfo_Private_EffectsLandingOn()).
function ZJCastingInfo_Private_ReadAbilityEffects(headerAddress, abilityAddress, origin, effects, depth, caster)

	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local count = EEex_ReadU16(abilityAddress + 0x1E)
	local first = EEex_ReadU16(abilityAddress + 0x20)

	for i = first, first + count - 1 do

		local address = effectsAddress + 0x30 * i

		local effect = {
			["opcode"]     = EEex_ReadU16(address),
			["target"]     = EEex_ReadU8(address + 0x2),
			["param1"]     = EEex_Read32(address + 0x4),
			["param2"]     = EEex_ReadU32(address + 0x8),
			["resist"]     = EEex_ReadU8(address + 0xD),
			["res"]        = ZJCastingInfo_Private_ReadResref(address + 0x14),
			["numDice"]    = EEex_ReadU32(address + 0x1C),
			["diceSize"]   = EEex_ReadU32(address + 0x20),
			["saveType"]   = EEex_ReadU32(address + 0x24),
			["saveMod"]    = EEex_Read32(address + 0x28),
			["special"]    = EEex_ReadU32(address + 0x2C),
			["origin"]     = origin,
		}

		local onTarget = ZJCastingInfo_Private_TargetsCreature[effect.target]
		local onCaster = ZJCastingInfo_Private_TargetsCaster[effect.target]

		if onTarget or onCaster then

			effect.lands = onTarget and "target" or "caster"
			table.insert(effects, effect)

			-- Follow a spell cast on the target, (or on the caster), into its own effects, one level deep is enough for
			-- wands and sub-spells. One cast on the creature only reaches the creatures this spell reaches, one cast on
			-- the caster starts afresh from the caster, (Chant casts SPPR203D / SPPR203E on the priest). op326 applies
			-- the effects without a projectile of their own.
			-- op148 casts it at the point aimed at whatever its target, (a Web scroll, SCRL99, has target 1): its own
			-- projectile decides who it reaches there.
			if ZJCastingInfo_Private_CastSpellOpcodes[effect.opcode] and depth < 2 and effect.res ~= "" then
				local atPoint = effect.opcode == 148
				ZJCastingInfo_Private_ReadSpell(effect.res, caster, effects, depth + 1, {
					["filters"]      = (onTarget and not atPoint) and origin.filters or {},
					["hasArea"]      = (onTarget and not atPoint) and origin.hasArea or false,
					["castOnCaster"] = (onCaster and not atPoint) or origin.castOnCaster,
					["noProjectile"] = effect.opcode == 326,
				})
			end
		end
	end
end

-- Appends the effects that the spell `resref` has for `caster`'s level to `effects`. `parent`, for a sub-spell, is
-- { filters, hasArea, castOnCaster, noProjectile }, (see ZJCastingInfo_Private_ReadAbilityEffects()). Returns the
-- spell's header and the address of the ability used, or nil.
--
-- origin.hasArea: its effects reach the creatures in an area, (its projectile explodes, or it was cast on a creature
-- that its parent's area reached).
function ZJCastingInfo_Private_ReadSpell(resref, caster, effects, depth, parent)

	local spellHeader = EEex_Resource_Demand(resref, "SPL")
	if spellHeader == nil then return nil end

	local casterLevel = math.max(caster:getCasterLevelForSpell(resref, true), 1)
	local ability = spellHeader:getAbilityForLevel(casterLevel) or spellHeader:getAbility(0)
	if ability == nil then return nil end

	local headerAddress = EEex_UDToPtr(spellHeader)
	local missileType = not (parent and parent.noProjectile) and ability.missileType or nil
	local abilityAddress = EEex_UDToPtr(ability)

	local origin = {
		["resref"]        = resref,
		["level"]         = EEex_ReadU32(headerAddress + 0x34),
		["school"]        = EEex_ReadU8(headerAddress + 0x25),
		["secondaryType"] = EEex_ReadU8(headerAddress + 0x27),
		["casterLevel"]   = casterLevel, -- The level its effects are cast at, (an op58 dispel "at caster level" uses it)
		["filters"]       = ZJCastingInfo_Private_GetFilters(parent and parent.filters, missileType),
		["hasArea"]       = (parent ~= nil and parent.hasArea) or ZJCastingInfo_Private_HasProjectileArea(missileType),
		["castOnCaster"]  = parent ~= nil and parent.castOnCaster or false,
		["missiles"]      = ZJCastingInfo_Private_MissileCounts[EEex_ReadU16(abilityAddress + 0x26)] or 1,
	}

	ZJCastingInfo_Private_ReadAbilityEffects(headerAddress, abilityAddress, origin, effects, depth, caster)
	return spellHeader, abilityAddress
end

-- Returns the name of what `caster` is about to use, its effects on a target and its range, (the ability's range field,
-- 0x0E in both SPL and ITM abilities), or nil if it isn't a spell / item ability
function ZJCastingInfo_Private_ReadUsed(caster)

	local abilityId = caster.m_currentUseButton.m_abilityId
	local effects = {}
	local resref = abilityId.m_res:get():upper()

	-- The item in the slot the button names, (a quick item button names the item's own resref, which is never a spell)
	local item, itemResref = nil, ""
	local itemNum = abilityId.m_itemNum
	if itemNum >= 0 then
		local ok, slotItem = pcall(function() return caster.m_equipment.m_items:get(itemNum) end)
		if ok and slotItem ~= nil then
			item = slotItem
			itemResref = slotItem.cResRef:get():upper()
		end
	end

	-- A spell, (from the spellbook, a special ability, an innate)
	if resref ~= "" and resref ~= itemResref then
		local spellHeader, spellAbilityAddress = ZJCastingInfo_Private_ReadSpell(resref, caster, effects, 0)
		if spellHeader ~= nil then
			local name = ZJCastingInfo_Private_GetSourceName(resref)
			return name ~= "" and name or resref, effects, EEex_ReadU16(spellAbilityAddress + 0x0E)
		end
	end

	-- An item ability, (a wand, a scroll, a potion thrown at someone)
	if item == nil or itemResref == "" then return nil end
	local itemHeader = EEex_Resource_Demand(itemResref, "ITM")
	if itemHeader == nil then return nil end

	local abilityNum = abilityId.m_abilityNum
	if abilityNum < 0 or abilityNum >= itemHeader.abilityCount then return nil end

	local headerAddress = EEex_UDToPtr(itemHeader)
	local abilityAddress = headerAddress + itemHeader.abilityOffset + 0x38 * abilityNum

	local origin = { ["resref"] = itemResref, ["level"] = 0, ["school"] = 0, ["secondaryType"] = 0,
		["filters"] = ZJCastingInfo_Private_GetFilters(nil, EEex_ReadU16(abilityAddress + 0x2A)),
		["hasArea"] = ZJCastingInfo_Private_HasProjectileArea(EEex_ReadU16(abilityAddress + 0x2A)), ["castOnCaster"] = false,
		["missiles"] = ZJCastingInfo_Private_MissileCounts[EEex_ReadU16(abilityAddress + 0x2A)] or 1 }
	ZJCastingInfo_Private_ReadAbilityEffects(headerAddress, abilityAddress, origin, effects, 0, caster)

	local name = ZJCastingInfo_Private_FetchString(itemHeader.identifiedName)
	if name == "" then name = ZJCastingInfo_Private_FetchString(itemHeader.genericName) end
	return name, effects, EEex_ReadU16(abilityAddress + 0x0E)
end

------------
-- Checks --
------------

-- Returns the name `value` has in `stat`'s .IDS, ("humanoid", "half elf"), or nil
function ZJCastingInfo_Private_SplprotValueName(stat, value)
	local idsName = ZJCastingInfo_Private_SplprotStatIDS[stat]
	if idsName == nil then return nil end
	local ids = ZJCastingInfo_Private_LoadedIDS[idsName]
	if ids == nil then
		ids = EEex_Resource_LoadIDS(idsName)
		ZJCastingInfo_Private_LoadedIDS[idsName] = ids
	end
	local symbol = ids and ids:getStart(value)
	if symbol == nil or symbol == "" then return nil end
	return ZJCastingInfo_Private_Plural((symbol:gsub("%s+", ""):gsub("_", " "):lower()))
end

-- Words that stay the same / don't follow the rules below
ZJCastingInfo_Private_PluralExceptions = {
	["undead"] = "undead", ["dead"] = "dead", ["frozen"] = "frozen", ["drow"] = "drow", ["sheep"] = "sheep",
	["fish"] = "fish", ["dwarf"] = "dwarves", ["elf"] = "elves", ["thief"] = "thieves", ["wolf"] = "wolves",
}

-- "humanoid" -> "humanoids", "half elf" -> "half elves", "enemy" -> "enemies", (the last word of the name)
function ZJCastingInfo_Private_Plural(name)
	local head, word = name:match("^(.-)(%a+)$")
	if word == nil then return name end
	local plural = ZJCastingInfo_Private_PluralExceptions[word]
	if plural == nil then
		if word:match("man$") then
			plural = word:sub(1, -4).."men"
		elseif word:match("[^aeiou]y$") then
			plural = word:sub(1, -2).."ies"
		elseif word:match("[sxz]$") or word:match("[cs]h$") then
			plural = word.."es"
		else
			plural = word.."s"
		end
	end
	return head..plural
end

-- Returns whether `sprite` matches row `row` of SPLPROT.2DA, (`value` is used where the row's VALUE is -1), what that means
-- for a spell that excludes the row, ("does not affect undead", "only affects humanoid", "excludes currenthp>=20"),
-- and nil if the check can't be worked out here
function ZJCastingInfo_Private_CheckSplprot(sprite, row, value)
	local matches, info = ZJCastingInfo_Private_EvalSplprot(sprite, row, value)
	if matches == nil then return nil end
	local T = ZJCastingInfo_Private_T
	local text
	if info.only ~= nil then
		text = string.format(T("SplprotOnly"), info.only)
	elseif info.notName ~= nil then
		text = string.format(T("SplprotNot"), info.notName)
	else
		text = string.format(T("SplprotExcludes"), info.raw)
	end
	return matches, text
end

-- Returns whether `sprite` matches row `row` of SPLPROT.2DA and what the row asks for: { notName = "undead" } for a
-- "is X" row, { only = "humanoid" } for an "is not X" row, else { raw = "currenthp>=20" }. nil if it can't be worked out.
function ZJCastingInfo_Private_EvalSplprot(sprite, row, value)

	if ZJCastingInfo_Private_Splprot == nil then
		ZJCastingInfo_Private_Splprot = EEex_Resource_Load2DA("SPLPROT")
	end

	local array = ZJCastingInfo_Private_Splprot
	local stat = tonumber(array:getAtPoint(0, row))
	local tableValue = tonumber(array:getAtPoint(1, row))
	local relation = tonumber(array:getAtPoint(2, row))
	if stat == nil or tableValue == nil or relation == nil then return nil end

	-- 0x103 / 0x104 combine two other rows, (VALUE and RELATION are row numbers): the sprite matches either of them,
	-- or neither of them. Larloch's Minor Drain excludes "ENTRIES=(1||27)", undead or golems.
	if stat == 0x103 or stat == 0x104 then
		if tableValue == row or relation == row then return nil end
		local matchesA, infoA = ZJCastingInfo_Private_EvalSplprot(sprite, tableValue, value)
		local matchesB, infoB = ZJCastingInfo_Private_EvalSplprot(sprite, relation, value)
		if stat == 0x103 then
			if matchesA then return true, infoA end
			if matchesB then return true, infoB end
			if matchesA == nil or matchesB == nil then return nil end
			return false, infoA
		end
		if matchesA == nil or matchesB == nil then return nil end
		-- Neither "is undead" nor "is a golem": the spell only affects undead or golems
		local info
		if infoA.notName ~= nil and infoB.notName ~= nil then
			info = { ["only"] = string.format(ZJCastingInfo_Private_T("SplprotOr"), infoA.notName, infoB.notName) }
		else
			local describe = function(i) return i.raw or i.notName or ("!"..i.only) end
			info = { ["raw"] = string.format("!(%s || %s)", describe(infoA), describe(infoB)) }
		end
		return not matchesA and not matchesB, info
	end

	if tableValue ~= -1 then value = tableValue end

	local compare = ZJCastingInfo_Private_SplprotRelations[relation]
	if compare == nil then return nil end

	local spriteValue
	if stat == 0 then
		-- Stat 0 isn't a STATS.IDS stat: SPLPROT uses it for current hit points, (Power Word, Sleep: "CURRENTHP>=n")
		spriteValue = sprite.m_baseStats.m_hitPoints
	elseif stat < 0x100 then
		spriteValue = sprite:getStat(stat)
	else
		local getter = ZJCastingInfo_Private_SplprotSpecialStats[stat]
		if getter == nil then return nil end
		spriteValue = getter(sprite)
	end

	local matches = compare(spriteValue, value)

	-- "GENERAL=n" with n = 4 is "is undead", "GENERAL!=n" with n = 1 is "isn't a humanoid"
	local valueName = (relation == 1 or relation == 5) and ZJCastingInfo_Private_SplprotValueName(stat, value) or nil
	if valueName ~= nil then
		if relation == 1 then return matches, { ["notName"] = valueName } end
		return matches, { ["only"] = valueName }
	end

	local label = EEex_Resource_Get2DARowLabel(array, row) or ""
	label = label:gsub("^%d+_", ""):gsub("_", " "):lower()
	-- A row that takes its value from the effect names it "n", ("currenthp>=n" -> "currenthp>=20")
	label = label:gsub("([<>=])n$", "%1"..tostring(value))

	return matches, { ["raw"] = label }
end

-- Returns why a creature of `level` is outside `effect`'s level range, or nil if the effect lands on it.
-- The named opcodes, and op318 / op324, use their dice fields as a level range, (Sleep only affects creatures up to level 4).
function ZJCastingInfo_Private_LevelExcludes(effect, level)

	local opcodeName = ZJCastingInfo_Private_OpcodeNames[effect.opcode]
	if opcodeName == nil and not ZJCastingInfo_Private_SplprotOpcodes[effect.opcode] then return nil end

	local maxLevel = effect.numDice
	local minLevel = effect.diceSize
	if maxLevel > 0 and level > maxLevel then
		return string.format(ZJCastingInfo_Private_T("AboveLevel"), opcodeName or "", level, maxLevel)
	end
	if minLevel > 0 and level < minLevel then
		return string.format(ZJCastingInfo_Private_T("BelowLevel"), opcodeName or "", level, minLevel)
	end
	return nil
end

-- Returns why `target` ignores `effect`, or nil, (level ranges are handled by ZJCastingInfo_Private_LevelExcludes)
function ZJCastingInfo_Private_FindBlocker(target, effect)

	local opcode = effect.opcode
	local origin = effect.origin
	local opcodeName = ZJCastingInfo_Private_OpcodeNames[opcode]

	local reason

	local scan = function(list)
		EEex_Utility_IterateCPtrList(list, function(protection)

			local protectionOpcode = protection.m_effectId

			if protectionOpcode == 101 then -- Immunity to effect
				if opcodeName ~= nil and protection.m_dWFlags == opcode then
					reason = string.format(ZJCastingInfo_Private_T("ImmuneTo"), opcodeName)
				end
			elseif protectionOpcode == 102 then -- Immunity to spell level
				if origin.level > 0 and protection.m_effectAmount == origin.level then
					reason = string.format(ZJCastingInfo_Private_T("ImmuneToLevel"), origin.level)
				end
			elseif protectionOpcode == 204 then -- Protection from spell school
				if origin.school > 0 and protection.m_dWFlags == origin.school then
					local schoolName = ZJCastingInfo_Private_SchoolNames[origin.school] or "?"
					reason = string.format(ZJCastingInfo_Private_T("ImmuneToSchool"), schoolName)
				end
			elseif protectionOpcode == 205 then -- Protection from spell type
				if origin.secondaryType > 0 and protection.m_dWFlags == origin.secondaryType then
					reason = ZJCastingInfo_Private_T("ImmuneToType")
				end
			elseif protectionOpcode == 206 then -- Protection from spell
				if protection.m_res:get():upper() == origin.resref then
					reason = ZJCastingInfo_Private_T("ProtectedFromSpell")
				end
			end

			if reason ~= nil then
				local sourceResref = protection.m_sourceRes:get()
				if sourceResref ~= "" then
					local sourceName = ZJCastingInfo_Private_GetProtectionSourceName(sourceResref:upper())
					if sourceName ~= "" then reason = string.format("%s (%s)", reason, sourceName) end
				end
				return true -- Break EEex_Utility_IterateCPtrList
			end
		end)
	end

	scan(target.m_equipedEffectList)
	if reason == nil then scan(target.m_timedEffectList) end

	return reason
end

-- Whether `target` is on the enemy side, (EA.IDS: EVILCUTOFF and up), so that hurting it is better for the caster
function ZJCastingInfo_Private_IsEnemy(target)
	return target.m_typeAI.m_EnemyAlly >= 200
end

-- The side of a creature, (EA.IDS): "good" up to GOODCUTOFF, (the party, its summons and allies), "evil" from
-- EVILCUTOFF, (enemies), "neutral" in between
function ZJCastingInfo_Private_GetSide(sprite)
	local ea = sprite.m_typeAI.m_EnemyAlly
	if ea <= 30 then return "good" end
	if ea >= 200 then return "evil" end
	return "neutral"
end

-- Whether `target` passes the projectile filter `filter`, ("enemies" / "allies"), of a spell `caster` casts. A
-- neutral creature is neither the caster's enemy nor its ally.
function ZJCastingInfo_Private_PassesFilter(caster, target, filter)
	if EEex_UDEqual(caster, target) then return filter == "allies" end
	local casterSide, targetSide = ZJCastingInfo_Private_GetSide(caster), ZJCastingInfo_Private_GetSide(target)
	if filter == "allies" then return targetSide == casterSide and targetSide ~= "neutral" end
	return targetSide ~= casterSide and targetSide ~= "neutral" and casterSide ~= "neutral"
end

-- Returns the effects of `effects`, (ZJCastingInfo_Private_ReadUsed() / ReadSpell()), that land on `target` when `caster`
-- casts them, in the context `context`:
--
--   "single" - `target` is the creature the spell is cast on, (aimed at, or the caster for a spell cast on itself)
--   "aim"    - `target` stands in the area of a spell aimed at a creature / point, (not the creature aimed at)
--   "around" - `target` stands in the area around the caster of a spell cast on the caster, (Chant)
--
--   * An effect that lands on the caster, (lands = "caster"), only on the caster
--   * In an area, only the effects of a spell / sub-spell whose projectile has an area, (origin.hasArea), reach a
--     creature; a sub-spell cast on the caster has its area around the caster, so not around the point aimed at
--   * Aimed at a creature, a sub-spell cast on the caster only lands on the caster
--   * Target type 5, (everyone except party), not on the party's side; 8, (everyone except self), not on the caster
--   * Only on the side of the caster that the projectiles of the spell and of what cast it affect, (origin.filters)
function ZJCastingInfo_Private_EffectsLandingOn(caster, target, effects, context)

	local isCaster = EEex_UDEqual(caster, target)
	local landing = {}

	for _, effect in ipairs(effects) do

		local origin = effect.origin
		local lands
		if effect.lands == "caster" then
			lands = isCaster
		elseif context == "single" and origin.castOnCaster then
			lands = isCaster
		elseif context == "aim" and (origin.castOnCaster or not origin.hasArea) then
			lands = false
		elseif context == "around" and not origin.hasArea then
			lands = isCaster
		elseif effect.target == 5 then
			lands = ZJCastingInfo_Private_GetSide(target) ~= "good"
		elseif effect.target == 8 then
			lands = not isCaster
		else
			lands = true
		end

		if lands and effect.lands ~= "caster" then
			for _, filter in ipairs(effect.origin.filters or {}) do
				if not ZJCastingInfo_Private_PassesFilter(caster, target, filter) then
					lands = false
					break
				end
			end
		end

		if lands then table.insert(landing, effect) end
	end

	return landing
end

ZJCastingInfo_Private_AnyoneObjectType = nil -- "[ANYONE]", parsed the first time it is needed and kept
ZJCastingInfo_Private_MaxAreaLines = 12

-- Whether the creature `sprite` should be listed in an area: alive, and seen, (an enemy that is invisible isn't listed)
function ZJCastingInfo_Private_IsListable(sprite)
	local state = sprite:getActiveStats().m_generalState
	if EEex_BAnd(state, 0x800) ~= 0 then return false end -- STATE_DEAD
	if EEex_BAnd(state, 0x10) ~= 0 and ZJCastingInfo_Private_GetSide(sprite) ~= "good" then return false end -- STATE_INVISIBLE
	return true
end

-- Returns one line per creature that `effects` reach in the area `area`, (ZJArea's), around (centerX, centerY) in game
-- coordinates, "Kobold: Save vs. Spell: saves on 14+ (35%)", nearest first. A cone, (area.coneSize), starts at the
-- caster, (centerX, centerY), and points at (aimX, aimY). `skip` is a creature that isn't listed, (the one under the
-- cursor, described in full above), `aroundCaster` is true for an area around the caster of a spell cast on itself,
-- (the "around" context of ZJCastingInfo_Private_EffectsLandingOn(), else "aim"). The area is measured
-- the way it is drawn, with the vertical axis stretched by 4/3.
function ZJCastingInfo_Private_DescribeArea(caster, effects, area, centerX, centerY, aimX, aimY, skip, aroundCaster)

	-- Built again when the spell, the caster or the spot changes, and every so often, (creatures move); not every frame
	local first = effects[1]
	local key = string.format("%d|%s|%d|%d|%d|%d|%d|%s|%d", caster.m_id, first and first.origin.resref or "", #effects,
		math.floor(centerX / 8), math.floor(centerY / 8), math.floor(aimX / 8), math.floor(aimY / 8),
		tostring(aroundCaster), skip ~= nil and skip.m_id or -1)
	local cache = ZJCastingInfo_Private_AreaLinesCache
	local now = Infinity_GetClockTicks()
	if cache.key == key and now - cache.builtAt < ZJCastingInfo_Private_AreaLinesRefreshInterval then
		return cache.lines
	end

	local lines = ZJCastingInfo_Private_BuildAreaLines(caster, effects, area, centerX, centerY, aimX, aimY, skip, aroundCaster)
	cache.key, cache.builtAt, cache.lines = key, now, lines
	return lines
end

ZJCastingInfo_Private_AreaLinesCache = { ["key"] = nil, ["builtAt"] = 0, ["lines"] = nil }
ZJCastingInfo_Private_AreaLinesRefreshInterval = 250 -- Milliseconds

-- ZJCastingInfo_Private_DescribeArea() without the cache
function ZJCastingInfo_Private_BuildAreaLines(caster, effects, area, centerX, centerY, aimX, aimY, skip, aroundCaster)

	if ZJCastingInfo_Private_AnyoneObjectType == nil then
		ZJCastingInfo_Private_AnyoneObjectType = EEex_Object_ParseString("[ANYONE]")
	end

	local gameArea = caster.m_pArea
	if gameArea == nil then return {} end

	local range = area.range
	-- Aimed at the caster's own spot the engine has no direction and treats a cone as a circle, (as it is drawn)
	local isCone = ZJArea_IsCone(area) and (aimX ~= centerX or aimY ~= centerY)
	local atan2 = math.atan2 or math.atan -- Lua 5.4 has only math.atan(y, x)
	local aimAngle = isCone and atan2((aimY - centerY) * 4 / 3, aimX - centerX) or 0
	local halfCone = isCone and math.rad(area.coneSize / 2) or 0

	local found = {}
	-- The engine's search is wider than the drawn area, the creatures are measured here; the explosion needs a line of
	-- sight from its center
	gameArea:forAllOfTypeInRange(centerX, centerY, ZJCastingInfo_Private_AnyoneObjectType, range + 64, function(sprite)

		if not EEex_GameObject_IsSprite(sprite) then return end
		if skip ~= nil and EEex_UDEqual(sprite, skip) then return end
		if isCone and EEex_UDEqual(sprite, caster) then return end -- A cone never hits its caster

		local offsetX = sprite.m_pos.x - centerX
		local offsetY = (sprite.m_pos.y - centerY) * 4 / 3
		local distance = math.sqrt(offsetX * offsetX + offsetY * offsetY)
		if distance > range then return end

		if isCone then
			local angle = math.abs(atan2(offsetY, offsetX) - aimAngle)
			if angle > math.pi then angle = 2 * math.pi - angle end
			if angle > halfCone then return end
		end

		if not ZJCastingInfo_Private_IsListable(sprite) then return end

		table.insert(found, { ["sprite"] = sprite, ["distance"] = distance })
	end)

	table.sort(found, function(a, b) return a.distance < b.distance end)

	local lines, listed = {}, 0
	local grey = ZJCastingInfo_Private_GreyColorStr

	for _, entry in ipairs(found) do
		local sprite = entry.sprite
		local landing = ZJCastingInfo_Private_EffectsLandingOn(caster, sprite, effects, aroundCaster and "around" or "aim")
		-- A creature the spell's projectile passes over, (an enemies-only area on an ally), isn't listed
		if #landing > 0 then
			listed = listed + 1
			if listed <= ZJCastingInfo_Private_MaxAreaLines then
				local parts = ZJCastingInfo_Private_Describe(sprite, landing, true)
				local text = #parts > 0 and table.concat(parts, ", ")
					or string.format("%s%s^-", grey, ZJCastingInfo_Private_T("NoSave"))
				table.insert(lines, string.format("%s: %s", sprite:getName(), text))
			end
		end
	end

	if listed > ZJCastingInfo_Private_MaxAreaLines then
		table.insert(lines, string.format("%s%s^-", grey,
			string.format(ZJCastingInfo_Private_T("MoreInArea"), listed - ZJCastingInfo_Private_MaxAreaLines)))
	end

	return lines
end

-- Returns the "Hit points: 12/40 -> 40/40 (+28)" line for the op17 effects in `effects`, or nil if there are none.
-- op17: parameter 2's low word is the type, 0 = add parameter 1, 1 = set to parameter 1, 2 = add parameter 1 percent of
-- the maximum hit points, (Heal, SPPR607, is type 2 with 100: a full heal; the same reading as Item Info's); the dice are
-- added to parameter 1. Its high word BIT0 raises the dead. The result stays between 0 and the maximum hit points. With
-- dice it is a range, "15-22/40".
function ZJCastingInfo_Private_DescribeHealing(target, effects)

	local stats = target:getActiveStats()
	local maxHitPoints = stats.m_nMaxHitPoints
	local oldHitPoints = target.m_baseStats.m_hitPoints
	local low, high = oldHitPoints, oldHitPoints
	local found, raises = false, false

	for _, effect in ipairs(effects) do
		if effect.opcode == 17 then
			found = true
			local mode = EEex_BAnd(effect.param2, 0xFFFF)
			if EEex_BAnd(EEex_RShift(effect.param2, 16), 0x1) ~= 0 then raises = true end
			local minAmount, maxAmount = effect.param1, effect.param1
			if effect.numDice > 0 and effect.diceSize > 0 then
				minAmount = minAmount + effect.numDice
				maxAmount = maxAmount + effect.numDice * effect.diceSize
			end
			if mode == 0 then
				low, high = low + minAmount, high + maxAmount
			elseif mode == 1 then
				low, high = minAmount, maxAmount
			elseif mode == 2 then
				low = low + math.floor(maxHitPoints * minAmount / 100)
				high = high + math.floor(maxHitPoints * maxAmount / 100)
			end
		end
	end
	if not found then return nil end

	local label = ZJCastingInfo_Private_T("HitPoints")
	local grey = ZJCastingInfo_Private_GreyColorStr

	-- STATE_DEAD: only an op17 that raises the dead does anything
	if EEex_BAnd(stats.m_generalState, 0x800) ~= 0 and not raises then
		return string.format("%s: %s%s^-", label, grey, ZJCastingInfo_Private_T("DeadNoHeal"))
	end

	local clamp = function(value) return math.max(0, math.min(value, maxHitPoints)) end
	low, high = clamp(math.min(low, high)), clamp(math.max(low, high))

	if low == oldHitPoints and high == oldHitPoints then
		return string.format("%s: %d/%d %s(%s)^-", label, oldHitPoints, maxHitPoints, grey,
			ZJCastingInfo_Private_T(oldHitPoints >= maxHitPoints and "AlreadyFull" or "NoChange"))
	end

	local newStr, changeStr
	if low == high then
		newStr = tostring(low)
		changeStr = string.format("%+d", low - oldHitPoints)
	else
		newStr = string.format("%d-%d", low, high)
		changeStr = string.format("%+d %s %+d", low - oldHitPoints, ZJCastingInfo_Private_T("To"), high - oldHitPoints)
	end

	-- Hit points gained are good on the party's side and bad on an enemy, (the "Good Color" / "Bad Color" options)
	local gains = (low + high) / 2 > oldHitPoints
	local good = gains ~= ZJCastingInfo_Private_IsEnemy(target)
	local color = good and ZJBarColors_BetterColorStr() or ZJBarColors_WorseColorStr()

	return string.format("%s: %d/%d -> %s%s/%d (%s)^-", label, oldHitPoints, maxHitPoints, color, newStr,
		maxHitPoints, changeStr)
end

-- Returns the chance in percent that a dispel at `dispelLevel` removes an effect cast at `effectLevel`. IESDP, op58:
-- "Base chance is 49%. [...] Each level below gives a -10% chance, each level above gives a +5% chance. Maximum is 99%
-- chance to dispel. [...] at 5 levels or more below it will always fail."
function ZJCastingInfo_Private_GetDispelChance(dispelLevel, effectLevel)
	local difference = dispelLevel - effectLevel
	local chance = difference >= 0 and 49 + 5 * difference or 49 + 10 * difference
	return math.max(0, math.min(chance, 99))
end

-- Returns the lines that list what the op58 effects in `effects` would dispel from `target`, or nil if there are none:
-- "Dispels at level 9:", then a line per spell on the target with the chance it is dispelled, likeliest first.
--
-- op58, (IESDP): parameter 2's low word is the type, 0 = always dispel, 1 = at the caster's level, 2 = at parameter 1's
-- level. It removes the target's effects whose Dispel/Resistance field, (CGameEffect.m_flags), has BIT0 set; those of
-- one spell share its caster level, (m_casterLevel), so the chance is per spell. Equipped effects aren't in the timed
-- list and aren't touched.
function ZJCastingInfo_Private_DescribeDispel(target, effects, compact)

	-- The strongest dispel among the effects: "always" beats any level, (nil = unknown level, an item "at caster level")
	local found, always, dispelLevel = false, false, nil
	for _, effect in ipairs(effects) do
		if effect.opcode == 58 then
			found = true
			local mode = EEex_BAnd(effect.param2, 0xFFFF)
			local level
			if mode == 0 then
				always = true
			elseif mode == 1 then
				level = effect.origin.casterLevel
			elseif mode == 2 then
				level = effect.param1
			end
			if level ~= nil and (dispelLevel == nil or level > dispelLevel) then dispelLevel = level end
		end
	end
	if not found then return nil end

	-- The spells / potions on the target that can be dispelled: [resref] = highest caster level of their effects
	local levels, order = {}, {}
	EEex_Utility_IterateCPtrList(target.m_timedEffectList, function(effect)
		if EEex_BAnd(effect.m_flags, 0x1) == 0 then return end
		local resref = effect.m_sourceRes:get():upper()
		if resref == "" then return end
		local level = effect.m_casterLevel
		if levels[resref] == nil then
			levels[resref] = level
			table.insert(order, resref)
		elseif level > levels[resref] then
			levels[resref] = level
		end
	end)

	-- One line per name, (a spell and its sub-spells share their parent's name), at the chance of its strongest part.
	-- A behind-the-scenes spell without a name isn't listed.
	local entries, byName = {}, {}
	for _, resref in ipairs(order) do
		local name = ZJCastingInfo_Private_GetSourceName(resref)
		if name ~= "" then
			local chance = 100
			if not always and dispelLevel ~= nil then
				chance = ZJCastingInfo_Private_GetDispelChance(dispelLevel, levels[resref])
			elseif not always then
				chance = nil
			end
			local entry = byName[name]
			if entry == nil then
				entry = { ["name"] = name, ["chance"] = chance, ["level"] = levels[resref] }
				byName[name] = entry
				table.insert(entries, entry)
			elseif chance ~= nil and entry.chance ~= nil and chance < entry.chance then
				entry.chance = chance
				entry.level = levels[resref]
			end
		end
	end

	table.sort(entries, function(a, b)
		local chanceA, chanceB = a.chance or -1, b.chance or -1
		if chanceA ~= chanceB then return chanceA > chanceB end
		return a.name < b.name
	end)

	local lines = {}
	local grey = ZJCastingInfo_Private_GreyColorStr

	local header
	if always then
		header = ZJCastingInfo_Private_T("DispelsAlways")
	elseif dispelLevel ~= nil then
		header = string.format(ZJCastingInfo_Private_T("DispelsAtLevel"), dispelLevel)
	else
		header = ZJCastingInfo_Private_T("DispelsUnknownLevel")
	end

	if #entries == 0 then
		table.insert(lines, string.format("%s %s%s^-", header, grey, ZJCastingInfo_Private_T("NothingToDispel")))
		return lines
	end
	table.insert(lines, header)

	-- Dispelling is good against an enemy and bad on the party's side
	local color = ZJCastingInfo_Private_IsEnemy(target) and ZJBarColors_BetterColorStr() or ZJBarColors_WorseColorStr()

	for _, entry in ipairs(entries) do
		local chanceStr
		if entry.chance == nil then
			chanceStr = string.format("%s?^-", grey)
		elseif entry.chance >= 100 then
			chanceStr = string.format("%s%s^-", color, ZJCastingInfo_Private_T("DispelCertain"))
		elseif entry.chance <= 0 then
			chanceStr = string.format("%s%s^-", grey, ZJCastingInfo_Private_T("DispelNever"))
		else
			chanceStr = string.format("%s%d%%^-", color, entry.chance)
		end
		local levelStr = (not always and entry.level > 0)
			and string.format(" %s(%s)^-", grey, string.format(ZJCastingInfo_Private_T("CastAtLevel"), entry.level)) or ""
		if compact then
			table.insert(lines, string.format("%s %s", entry.name, chanceStr))
		else
			table.insert(lines, string.format("  %s: %s%s", entry.name, chanceStr, levelStr))
		end
	end

	-- In an area's list, all on one line: "Dispels at level 9: Haste 74%, Bless 99%"
	if compact then
		local header = table.remove(lines, 1)
		return { header.." "..table.concat(lines, ", ") }
	end

	return lines
end

-- The stats a spell can change that are listed, (the same as Item Info's, its "Stat_<key>" strings name them):
--   field => the CDerivedStats field, lowerIsBetter => a lower value is better, suffix => what goes behind the value
ZJCastingInfo_Private_Stats = {
	{ ["key"] = "ArmorClass",        ["field"] = "m_nArmorClass",            ["lowerIsBetter"] = true },
	{ ["key"] = "THAC0",             ["field"] = "m_nTHAC0",                 ["lowerIsBetter"] = true },
	{ ["key"] = "MaxHitPoints",      ["field"] = "m_nMaxHitPoints"           },
	{ ["key"] = "DamageBonus",       ["field"] = "m_nDamageBonus"            },
	{ ["key"] = "SaveDeath",         ["field"] = "m_nSaveVSDeath",           ["lowerIsBetter"] = true, ["save"] = true },
	{ ["key"] = "SaveWands",         ["field"] = "m_nSaveVSWands",           ["lowerIsBetter"] = true, ["save"] = true },
	{ ["key"] = "SavePoly",          ["field"] = "m_nSaveVSPoly",            ["lowerIsBetter"] = true, ["save"] = true },
	{ ["key"] = "SaveBreath",        ["field"] = "m_nSaveVSBreath",          ["lowerIsBetter"] = true, ["save"] = true },
	{ ["key"] = "SaveSpell",         ["field"] = "m_nSaveVSSpell",           ["lowerIsBetter"] = true, ["save"] = true },
	{ ["key"] = "STR",               ["field"] = "m_nSTR"                    },
	{ ["key"] = "DEX",               ["field"] = "m_nDEX"                    },
	{ ["key"] = "CON",               ["field"] = "m_nCON"                    },
	{ ["key"] = "INT",               ["field"] = "m_nINT"                    },
	{ ["key"] = "WIS",               ["field"] = "m_nWIS"                    },
	{ ["key"] = "CHR",               ["field"] = "m_nCHR"                    },
	{ ["key"] = "Luck",              ["field"] = "m_nLuck"                   },
	{ ["key"] = "ResistMagic",       ["field"] = "m_nResistMagic",           ["suffix"] = "%" },
	{ ["key"] = "ResistFire",        ["field"] = "m_nResistFire",            ["suffix"] = "%" },
	{ ["key"] = "ResistCold",        ["field"] = "m_nResistCold",            ["suffix"] = "%" },
	{ ["key"] = "ResistElectricity", ["field"] = "m_nResistElectricity",     ["suffix"] = "%" },
	{ ["key"] = "ResistAcid",        ["field"] = "m_nResistAcid",            ["suffix"] = "%" },
	{ ["key"] = "ResistPoison",      ["field"] = "m_nResistPoison",          ["suffix"] = "%" },
	{ ["key"] = "ResistMagicDamage", ["field"] = "m_nMagicDamageResistance", ["suffix"] = "%" },
	{ ["key"] = "ResistMagicFire",   ["field"] = "m_nResistMagicFire",       ["suffix"] = "%" },
	{ ["key"] = "ResistMagicCold",   ["field"] = "m_nResistMagicCold",       ["suffix"] = "%" },
	{ ["key"] = "ResistSlashing",    ["field"] = "m_nResistSlashing",        ["suffix"] = "%" },
	{ ["key"] = "ResistCrushing",    ["field"] = "m_nResistCrushing",        ["suffix"] = "%" },
	{ ["key"] = "ResistPiercing",    ["field"] = "m_nResistPiercing",        ["suffix"] = "%" },
	{ ["key"] = "ResistMissile",     ["field"] = "m_nResistMissile",         ["suffix"] = "%" },
	{ ["key"] = "OpenLocks",         ["field"] = "m_nLockPicking",           ["suffix"] = "%" },
	{ ["key"] = "FindTraps",         ["field"] = "m_nTraps",                 ["suffix"] = "%" },
	{ ["key"] = "PickPockets",       ["field"] = "m_nPickPocket",            ["suffix"] = "%" },
	{ ["key"] = "MoveSilently",      ["field"] = "m_nMoveSilently",          ["suffix"] = "%" },
	{ ["key"] = "HideInShadows",     ["field"] = "m_nHideInShadows",         ["suffix"] = "%" },
}

-- The opcodes that change one of the stats above, (as Item Info reads them):
--   stats => the stat key(s), sign => -1 if a positive amount lowers the stat, (a bonus where lower is better),
--   canSet => its second parameter 1 sets the stat to the amount, (0 adds it, 2 is a percentage of it)
ZJCastingInfo_Private_OpcodeStats = {
	[6]   = { ["stats"] = { "CHR" }, ["canSet"] = true },
	[10]  = { ["stats"] = { "CON" }, ["canSet"] = true },
	[15]  = { ["stats"] = { "DEX" }, ["canSet"] = true },
	[19]  = { ["stats"] = { "INT" }, ["canSet"] = true },
	[44]  = { ["stats"] = { "STR" }, ["canSet"] = true },
	[49]  = { ["stats"] = { "WIS" }, ["canSet"] = true },
	[18]  = { ["stats"] = { "MaxHitPoints" } },
	[22]  = { ["stats"] = { "Luck" } },
	[27]  = { ["stats"] = { "ResistAcid" },        ["canSet"] = true },
	[28]  = { ["stats"] = { "ResistCold" },        ["canSet"] = true },
	[29]  = { ["stats"] = { "ResistElectricity" }, ["canSet"] = true },
	[30]  = { ["stats"] = { "ResistFire" },        ["canSet"] = true },
	[31]  = { ["stats"] = { "ResistMagicDamage" }, ["canSet"] = true },
	[84]  = { ["stats"] = { "ResistMagicFire" },   ["canSet"] = true },
	[85]  = { ["stats"] = { "ResistMagicCold" },   ["canSet"] = true },
	[86]  = { ["stats"] = { "ResistSlashing" },    ["canSet"] = true },
	[87]  = { ["stats"] = { "ResistCrushing" },    ["canSet"] = true },
	[88]  = { ["stats"] = { "ResistPiercing" },    ["canSet"] = true },
	[89]  = { ["stats"] = { "ResistMissile" },     ["canSet"] = true },
	[166] = { ["stats"] = { "ResistMagic" },       ["canSet"] = true },
	[173] = { ["stats"] = { "ResistPoison" },      ["canSet"] = true },
	[33]  = { ["stats"] = { "SaveDeath" },  ["sign"] = -1 },
	[34]  = { ["stats"] = { "SaveWands" },  ["sign"] = -1 },
	[35]  = { ["stats"] = { "SavePoly" },   ["sign"] = -1 },
	[36]  = { ["stats"] = { "SaveBreath" }, ["sign"] = -1 },
	[37]  = { ["stats"] = { "SaveSpell" },  ["sign"] = -1 },
	[325] = { ["stats"] = { "SaveDeath", "SaveWands", "SavePoly", "SaveBreath", "SaveSpell" }, ["sign"] = -1 },
	[54]  = { ["stats"] = { "THAC0" }, ["sign"] = -1 },
	[278] = { ["stats"] = { "THAC0" }, ["sign"] = -1 },
	[73]  = { ["stats"] = { "DamageBonus" } },
	[90]  = { ["stats"] = { "OpenLocks" },     ["canSet"] = true },
	[91]  = { ["stats"] = { "FindTraps" },     ["canSet"] = true },
	[92]  = { ["stats"] = { "PickPockets" },   ["canSet"] = true },
	[59]  = { ["stats"] = { "MoveSilently" },  ["canSet"] = true },
	[275] = { ["stats"] = { "HideInShadows" }, ["canSet"] = true },
}

-- The name of stat `key`, (Item Info's string, in the shared language file)
function ZJCastingInfo_Private_GetStatName(key)
	return uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_"..key] or key
end

-- Returns how `effects` change the stats of `target`: an array of { stat, (an entry of ZJCastingInfo_Private_Stats),
-- old, new }, in the order of that list, the stats an effect is about, (new == old when it doesn't change them: Armor
-- on a creature that has armor class 6 already). Worked out against the creature's current stats,
-- like Item Info does for a potion: op0's base armor class, (Armor), only counts if it is better than the one the
-- creature has; what a changed ability score does to other stats, and effects that don't stack, aren't looked at.
function ZJCastingInfo_Private_GetStatChanges(target, effects)

	local stats = target:getActiveStats()
	local values = {}
	for _, stat in ipairs(ZJCastingInfo_Private_Stats) do values[stat.key] = stats[stat.field] end

	local touched = {} -- [stat key] = true, the stats an effect is about, (listed even when they don't change)

	local apply = function(key, mode, amount, sign, canSet)
		local value = values[key]
		if value == nil then return end
		touched[key] = true
		if mode == 0 then
			values[key] = value + amount * (sign or 1)
		elseif mode == 1 and canSet then
			values[key] = amount
		elseif mode == 2 then
			values[key] = math.floor(value * amount / 100)
		end
	end

	local baseArmorClass = nil -- The best base armor class the creature has, found the first time it is needed

	for _, effect in ipairs(effects) do
		local opcode, amount, mode = effect.opcode, effect.param1, effect.param2
		if opcode == 0 then
			if mode == 0 then
				apply("ArmorClass", 0, -amount)
			elseif mode == 16 then
				if baseArmorClass == nil then
					baseArmorClass = target.m_baseStats.m_armorClass
					local scan = function(list)
						EEex_Utility_IterateCPtrList(list, function(active)
							if active.m_effectId == 0 and active.m_dWFlags == 16 and active.m_effectAmount < baseArmorClass then
								baseArmorClass = active.m_effectAmount
							end
						end)
					end
					scan(target.m_equipedEffectList)
					scan(target.m_timedEffectList)
				end
				touched["ArmorClass"] = true
				if amount < baseArmorClass then
					apply("ArmorClass", 0, amount - baseArmorClass)
					baseArmorClass = amount
				end
			end
		else
			local opcodeStats = ZJCastingInfo_Private_OpcodeStats[opcode]
			if opcodeStats ~= nil then
				for _, key in ipairs(opcodeStats.stats) do
					apply(key, mode, amount, opcodeStats.sign, opcodeStats.canSet)
				end
			end
		end
	end

	local changes = {}
	for _, stat in ipairs(ZJCastingInfo_Private_Stats) do
		local old, new = stats[stat.field], values[stat.key]
		if new ~= old or touched[stat.key] then table.insert(changes, { ["stat"] = stat, ["old"] = old, ["new"] = new }) end
	end
	return changes
end

-- Returns the lines for the stat changes of `effects` on `target`: "Armor Class: 10 -> 6 (-4)", or with `compact` the
-- short parts of an area's line, "Armor Class 10->6", with the five saves together when they change alike, "Saves -1".
-- Colored better / worse for the caster: a bonus is good on the party's side and bad on an enemy.
function ZJCastingInfo_Private_DescribeStatChanges(target, effects, compact)

	local changes = ZJCastingInfo_Private_GetStatChanges(target, effects)
	if #changes == 0 then return {} end

	local isEnemy = ZJCastingInfo_Private_IsEnemy(target)
	local color = function(text, change, lowerIsBetter)
		if isEnemy then lowerIsBetter = not lowerIsBetter end
		return ZJBarColors_ColorChange(text, change, lowerIsBetter)
	end

	-- The five saves changing by the same amount make one part in an area's line
	local saveChange, saveCount = nil, 0
	if compact then
		for _, change in ipairs(changes) do
			if change.stat.save and change.new ~= change.old then
				local delta = change.new - change.old
				if saveChange == nil then saveChange = delta elseif saveChange ~= delta then saveChange = false end
				saveCount = saveCount + 1
			end
		end
	end
	local groupSaves = compact and saveCount == 5 and saveChange

	local lines = {}
	for _, change in ipairs(changes) do
		local stat = change.stat
		local suffix = stat.suffix or ""
		local delta = change.new - change.old
		if delta == 0 then
			-- A stat the spell is about that it doesn't change, (Armor on a creature with a better armor class already):
			-- said in full, left out of an area's short line
			if not compact then
				table.insert(lines, string.format("%s: %d%s %s(%s)^-", ZJCastingInfo_Private_GetStatName(stat.key), change.old,
					suffix, ZJCastingInfo_Private_GreyColorStr, ZJCastingInfo_Private_T("NoChange")))
			end
		elseif stat.save and groupSaves then
			if stat.key == "SaveDeath" then
				table.insert(lines, color(string.format("%s %+d", ZJCastingInfo_Private_T("Saves"), delta), delta, true))
			end
		elseif compact then
			table.insert(lines, string.format("%s %d%s->%s", ZJCastingInfo_Private_GetStatName(stat.key), change.old, suffix,
				color(string.format("%d%s", change.new, suffix), delta, stat.lowerIsBetter)))
		else
			table.insert(lines, string.format("%s: %d%s -> %s", ZJCastingInfo_Private_GetStatName(stat.key), change.old, suffix,
				color(string.format("%d%s (%+d)", change.new, suffix, delta), delta, stat.lowerIsBetter)))
		end
	end
	return lines
end

-- Returns the lines that describe `effects` against `target`. `compact` gives the short parts of one line of an area's
-- list instead: magic resistance only when it can stop the spell, the dispels on one line, and only the reasons it is
-- unaffected when there are any.
-- `selfCast`: the spell is cast on the caster itself, (from the action bar), magic resistance isn't said.
function ZJCastingInfo_Private_Describe(target, effects, compact, selfCast)

	local lines = {}
	-- Worse / better for the caster, (the "Bad Color" / "Good Color" options, ZJBarCol.lua)
	local red, green, grey = ZJBarColors_WorseColorStr(), ZJBarColors_BetterColorStr(), ZJCastingInfo_Private_GreyColorStr
	local stats = target:getActiveStats()

	-- Keep only the effects that land on a creature of the target's level. Some spells have one version of an effect
	-- for low levels and another for high levels, (Command: no save up to level 5, a save from level 6), so an effect
	-- outside its range only makes the target unaffected when no other version of it applies.
	local level = stats.m_nLevel1
	local applying, levelReasons = {}, {}
	for _, effect in ipairs(effects) do
		local levelReason = ZJCastingInfo_Private_LevelExcludes(effect, level)
		if levelReason == nil then
			table.insert(applying, effect)
		elseif ZJCastingInfo_Private_OpcodeNames[effect.opcode] ~= nil then
			table.insert(levelReasons, { ["effect"] = effect, ["reason"] = levelReason })
		end
	end
	effects = applying

	-- The spell's own exclusions, (op318 / op324: "the target is immune to this spell if it matches SPLPROT row X")
	local excluded = {} -- [spell resref] = reason
	for _, effect in ipairs(effects) do
		if ZJCastingInfo_Private_SplprotOpcodes[effect.opcode] and excluded[effect.origin.resref] == nil then
			local ok, matches, label = pcall(ZJCastingInfo_Private_CheckSplprot, target, effect.param2, effect.param1)
			if ok and matches then
				local protectedResref = effect.res ~= "" and effect.res or effect.origin.resref
				excluded[protectedResref] = string.format(ZJCastingInfo_Private_T("Excludes"), label)
			end
		end
	end

	-- Magic resistance only stops the effects that can be resisted, (resistance field 1 / 2)
	local resistible, anyEffect = false, false
	for _, effect in ipairs(effects) do
		if not ZJCastingInfo_Private_SplprotOpcodes[effect.opcode] then
			anyEffect = true
			if effect.resist == 1 or effect.resist == 2 then resistible = true end
		end
	end

	local magicResistance = stats.m_nResistMagic
	if not anyEffect or selfCast or ZJCastingInfo_Private_ShowMagicResistance:get() == 0 then
		-- Nothing lands on the target, (a spell aimed at a point / the caster)
	elseif compact then
		if resistible and magicResistance > 0 then
			table.insert(lines, string.format("%s %s%d%%^-", ZJCastingInfo_Private_T("MagicResistanceShort"), red, magicResistance))
		end
	elseif not resistible then
		table.insert(lines, string.format("%s: %d%% %s(%s)^-", ZJCastingInfo_Private_T("MagicResistance"),
			magicResistance, grey, ZJCastingInfo_Private_T("Bypassed")))
	else
		table.insert(lines, string.format("%s: %s%d%%^-", ZJCastingInfo_Private_T("MagicResistance"),
			magicResistance > 0 and red or "", magicResistance))
	end

	-- Saving throws: the target saves when its d20 roll plus the save bonus reaches its save
	local seenSaves = {}
	local saveDisplayType = ZJCastingInfo_Private_SaveDisplayType:get()
	for _, effect in ipairs(ZJCastingInfo_Private_ShowSavingThrows:get() ~= 0 and effects or {}) do
		for _, saveType in ipairs(ZJCastingInfo_Private_SaveTypes) do
			local bit = saveType[1]
			if EEex_BAnd(effect.saveType, bit) ~= 0 and not seenSaves[bit] then
				seenSaves[bit] = true

				local need = stats[saveType[3]] - effect.saveMod
				local saveStr
				if need <= 1 then
					saveStr = red..ZJCastingInfo_Private_T("AlwaysSaves").."^-"
				elseif need > 20 then
					saveStr = green..ZJCastingInfo_Private_T("CannotSave").."^-"
				elseif saveDisplayType == 0 then
					saveStr = string.format(ZJCastingInfo_Private_T("SavesOnRoll"), need)
				elseif saveDisplayType == 1 then
					saveStr = string.format(ZJCastingInfo_Private_T("SavesChance"), (21 - need) * 5)
				else
					saveStr = string.format(ZJCastingInfo_Private_T("SavesOn"), need, (21 - need) * 5)
				end

				local modStr = (effect.saveMod ~= 0 and not compact)
					and string.format(" %s(%+d)^-", grey, effect.saveMod) or ""
				table.insert(lines, string.format("%s %s%s: %s", ZJCastingInfo_Private_T("SaveVs"),
					ZJCastingInfo_Private_T("Save"..saveType[2]), modStr, saveStr))
			end
		end
	end

	-- Damage, per element, with the target's resistance to it
	local damageOrder, damageByType = {}, {}
	for _, effect in ipairs(ZJCastingInfo_Private_ShowDamage:get() ~= 0 and effects or {}) do
		if effect.opcode == 12 then
			local damageType = EEex_RShift(effect.param2, 16)
			local amountStr = ""
			if effect.numDice > 0 and effect.diceSize > 0 then
				amountStr = string.format("%dD%d", effect.numDice, effect.diceSize)
				if effect.param1 ~= 0 then amountStr = amountStr..string.format("%+d", effect.param1) end
			elseif effect.param1 ~= 0 then
				amountStr = tostring(effect.param1)
			end

			local entry = damageByType[damageType]
			if entry == nil then
				entry = { ["amounts"] = {}, ["seen"] = {}, ["count"] = 0, ["missiles"] = 1, ["half"] = false }
				damageByType[damageType] = entry
				table.insert(damageOrder, damageType)
			end
			entry.count = entry.count + 1
			-- Each missile of Magic Missile's projectile does the damage, (the same effects, once per missile)
			entry.missiles = math.max(entry.missiles, effect.origin.missiles or 1)
			-- The special field's bit 8: a save halves the damage, instead of negating it, (EE)
			if effect.special ~= nil and EEex_BAnd(effect.special, 0x100) ~= 0 then entry.half = true end
			if amountStr ~= "" and not entry.seen[amountStr] then
				entry.seen[amountStr] = true
				table.insert(entry.amounts, amountStr)
			end
		end
	end

	for _, damageType in ipairs(damageOrder) do
		local entry = damageByType[damageType]
		local typeInfo = ZJCastingInfo_Private_DamageTypes[damageType] or { "damage", nil }
		local amountStr = table.concat(entry.amounts, "/")
		if entry.count > #entry.amounts and entry.count > 1 then
			amountStr = string.format("%s x%d", amountStr, entry.count)
		end
		if entry.missiles > 1 then
			amountStr = string.format(ZJCastingInfo_Private_T("Missiles"), entry.missiles, amountStr)
		end
		if entry.half then
			amountStr = string.format("%s %s(%s)^-", amountStr, grey, ZJCastingInfo_Private_T("HalfOnSave"))
		end

		local resistStr = ""
		if typeInfo[2] ~= nil then
			local resistance = math.min(stats[typeInfo[2]], 100)
			if resistance >= 100 then
				resistStr = string.format(" %s%s^-", red, ZJCastingInfo_Private_T("Immune"))
			elseif resistance > 0 then
				resistStr = string.format(" %s-%d%%^-", red, resistance)
			elseif resistance < 0 then
				resistStr = string.format(" %s+%d%%^-", green, -resistance)
			end
		end

		table.insert(lines, string.format("%s: %s%s", string.format(ZJCastingInfo_Private_T("Damage"), typeInfo[1]),
			amountStr, resistStr))
	end

	-- What it heals, and what it dispels, read from the effects, (op17 / op58), so a spell a mod changes is read as changed.
	-- Only the effects of spells that don't exclude the target, (a cure that skips the undead heals nothing).
	local landing = {}
	for _, effect in ipairs(effects) do
		if excluded[effect.origin.resref] == nil then table.insert(landing, effect) end
	end
	if ZJCastingInfo_Private_ShowStatChanges:get() ~= 0 then
		local ok, statLines = pcall(ZJCastingInfo_Private_DescribeStatChanges, target, landing, compact)
		if ok then
			for _, line in ipairs(statLines) do table.insert(lines, line) end
		end
	end
	if ZJCastingInfo_Private_ShowHealing:get() ~= 0 then
		local ok, healLine = pcall(ZJCastingInfo_Private_DescribeHealing, target, landing)
		if ok and healLine ~= nil then table.insert(lines, healLine) end
	end
	if ZJCastingInfo_Private_ShowDispels:get() ~= 0 then
		local ok, dispelLines = pcall(ZJCastingInfo_Private_DescribeDispel, target, landing, compact)
		if ok and dispelLines ~= nil then
			for _, line in ipairs(dispelLines) do table.insert(lines, line) end
		end
	end

	-- Why the target would be unaffected, one line per reason
	if ZJCastingInfo_Private_ShowImmunities:get() == 0 then return lines end

	local reasons, seenReasons = {}, {}
	local addReason = function(reason)
		if reason ~= nil and not seenReasons[reason] then
			seenReasons[reason] = true
			table.insert(reasons, reason)
		end
	end

	for _, reason in pairs(excluded) do
		addReason(reason)
	end

	for _, entry in ipairs(levelReasons) do
		local skipped = entry.effect
		local otherVersionApplies = false
		for _, effect in ipairs(effects) do
			if effect.opcode == skipped.opcode and effect.origin.resref == skipped.origin.resref then
				otherVersionApplies = true
				break
			end
		end
		if not otherVersionApplies and excluded[skipped.origin.resref] == nil then
			addReason(entry.reason)
		end
	end

	for _, effect in ipairs(effects) do
		if excluded[effect.origin.resref] == nil and (ZJCastingInfo_Private_OpcodeNames[effect.opcode] or effect.opcode == 12) then
			local ok, reason = pcall(ZJCastingInfo_Private_FindBlocker, target, effect)
			if ok then addReason(reason) end
		end
	end

	-- The spell / sub-spell itself can be blocked by level, school, type or name
	local seenOrigins = {}
	for _, effect in ipairs(effects) do
		local origin = effect.origin
		if not seenOrigins[origin.resref] and excluded[origin.resref] == nil then
			seenOrigins[origin.resref] = true
			local ok, reason = pcall(ZJCastingInfo_Private_FindBlocker, target,
				{ ["opcode"] = -1, ["origin"] = origin, ["numDice"] = 0, ["diceSize"] = 0 })
			if ok then addReason(reason) end
		end
	end

	-- In an area's list, a creature that is unaffected only says why
	if compact and #reasons > 0 then lines = {} end

	for _, reason in ipairs(reasons) do
		table.insert(lines, red..reason.."^-")
	end

	return lines
end

-- Returns the popup's text for `caster` using what it is about to use on `target`, or nil if there is nothing to show
function ZJCastingInfo_Private_BuildText(caster, target)

	local name, effects, range = ZJCastingInfo_Private_ReadUsed(caster)
	if name == nil then return nil end

	local title = string.format(ZJCastingInfo_Private_T("Title"), name, target:getName())
	local lines = ZJCastingInfo_Private_Describe(target, ZJCastingInfo_Private_EffectsLandingOn(caster, target, effects, "single"))
	if ZJCastingInfo_Private_ShowDistance:get() ~= 0 then
		table.insert(lines, 1, ZJCastingInfo_Private_DescribeDistance(caster, target.m_pos.x, target.m_pos.y, range, target))
	end
	table.insert(lines, 1, title)
	ZJCastingInfo_Private_AddAimAreaLines(lines, caster, effects, target)
	return table.concat(lines, "\n")
end

-- Returns the popup's text for `caster` aiming what it is about to use at the ground under the cursor: the distance
-- line, and the creatures in its area, or nil if there is nothing to show
function ZJCastingInfo_Private_BuildGroundText(caster)

	local name, effects, range = ZJCastingInfo_Private_ReadUsed(caster)
	if name == nil then return nil end

	local lines = { name }
	if ZJCastingInfo_Private_ShowDistance:get() ~= 0 then
		local cursorX, cursorY = ZJCastingInfo_Private_GetCursorGamePos()
		if cursorX ~= nil then
			table.insert(lines, ZJCastingInfo_Private_DescribeDistance(caster, cursorX, cursorY, range))
		end
	end
	ZJCastingInfo_Private_AddAimAreaLines(lines, caster, effects, nil)

	if #lines <= 1 then return nil end
	return table.concat(lines, "\n")
end

-- Returns the area of what `caster` is about to use, and where it lands in game coordinates: the area, (ZJArea's), its
-- center, (centerX, centerY), the point a cone points at, (aimX, aimY), and whether it is around the caster, or nil if
-- it has no area. `target` is the creature under the cursor, or nil.
function ZJCastingInfo_Private_GetAimGeometry(caster, target)

	local headerAddress, abilityAddress, missileType = ZJCastingInfo_Private_GetUsedAbility(caster)
	if headerAddress == nil then return nil end

	local area = ZJArea_ReadAbilityArea(headerAddress, abilityAddress, missileType)
	if not area or area.range <= 0 then return nil end

	-- 2 = aimed at a creature: the projectile goes to where it stands
	local onCreature = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_nState == 2 and target ~= nil
	local pointX, pointY
	if onCreature then
		pointX, pointY = target.m_pos.x, target.m_pos.y
	else
		pointX, pointY = ZJCastingInfo_Private_GetCursorGamePos()
		if pointX == nil then return nil end
	end

	local casterX, casterY = caster.m_pos.x, caster.m_pos.y
	if ZJArea_IsCone(area) then return area, casterX, casterY, pointX, pointY, false end
	if area.onCaster then return area, casterX, casterY, casterX, casterY, true end
	return area, pointX, pointY, pointX, pointY, false
end

-- Adds to `lines` a line per creature in the area of what `caster` is about to use, (the "Show Creatures In Area"
-- option), below an "In the area:" heading. `target`, the creature under the cursor, is described in full already.
function ZJCastingInfo_Private_AddAimAreaLines(lines, caster, effects, target)

	if ZJCastingInfo_Private_ShowAreaCreatures:get() == 0 then return end

	local area, centerX, centerY, aimX, aimY, aroundCaster = ZJCastingInfo_Private_GetAimGeometry(caster, target)
	if area == nil then return end

	local areaLines = ZJCastingInfo_Private_DescribeArea(caster, effects, area, centerX, centerY, aimX, aimY, target, aroundCaster)
	if #areaLines == 0 then return end

	table.insert(lines, ZJCastingInfo_Private_T(target ~= nil and "AlsoInArea" or "InArea"))
	for _, line in ipairs(areaLines) do table.insert(lines, line) end
end

-- Returns the game coordinates of the cursor, (the inverse of EEex_Menu_TranslateXYFromGame()), or nil
function ZJCastingInfo_Private_GetCursorGamePos()

	local game = EEex_EngineGlobal_CBaldurChitin.m_pObjectGame
	local area = game.m_gameAreas:get(game.m_visibleArea)
	if area == nil then return nil end

	local infinity = area.m_cInfinity
	local viewPort = infinity.rViewPort
	local screenW, screenH = Infinity_GetScreenSize()
	if screenW <= 0 or screenH <= 0 then return nil end

	local mouseX, mouseY = EEex_Menu_GetMousePos()
	local gameX = mouseX / screenW * viewPort.right + infinity.nNewX - viewPort.left
	local gameY = mouseY / screenH * viewPort.bottom + infinity.nNewY - viewPort.top
	return gameX, gameY
end

-- The world screen's menus that the cursor can be over instead of the ground
ZJCastingInfo_Private_WorldMenuNames = {
	"WORLD_ACTIONBAR",
	"LEFT_SIDEBAR", "LEFT_SIDEBAR_BOTTOM",
	"RIGHT_SIDEBAR", "RIGHT_SIDEBAR_BOTTOM",
	"WORLD_MESSAGES",
}

-- Whether the cursor is over an item of one of the world screen's menus, (the action bar, the portraits, ...)
function ZJCastingInfo_Private_IsCursorOverWorldMenu()
	for _, menuName in ipairs(ZJCastingInfo_Private_WorldMenuNames) do
		if Infinity_IsMenuOnStack(menuName) then
			local menu = EEex_Menu_Find(menuName)
			local item = menu ~= nil and menu.items or nil
			while item do
				local ok, x, y, w, h = pcall(function() return item:getArea() end)
				if ok and w ~= nil and w > 0 and h > 0 and EEex_Menu_IsCursorWithinRect(x, y, w, h) then
					return true
				end
				item = item.next
			end
		end
	end
	return false
end

-- Returns how far the point `targetX` / `targetY` is from `caster` and how far `caster` reaches with `range`, (an
-- ability's range field), both in the squares of CAIUtil::CountSquares(): the larger of the horizontal distance in
-- squares of 16 pixels and the vertical one in squares of 12. The reach is the range plus (personal space - 1) / 2 of
-- the caster and of `targetSprite`, (nil for a point on the ground), as an attack's, (see Creature Info's
-- ZJCreatureInfo_Private_GetAttackReach()): tested in game, Burning Hands, (range 5), is cast without walking at a
-- man-sized creature 6 squares away. Also returns the caster's sight, (its visual range, 14 by default, in units of
-- 32 pixels), which cuts the reach down when it is shorter: a caster has to see its target.
function ZJCastingInfo_Private_GetCastReach(caster, targetX, targetY, range, targetSprite)

	local casterPos = caster.m_pos
	local distance = math.max(
		math.abs(math.floor(casterPos.x / 16) - math.floor(targetX / 16)),
		math.abs(math.floor(casterPos.y / 12) - math.floor(targetY / 12)))

	local reach = range + math.floor((caster:getPersonalSpace() - 1) / 2)
	if targetSprite ~= nil then reach = reach + math.floor((targetSprite:getPersonalSpace() - 1) / 2) end

	local ok, visualRange = pcall(function() return caster:getActiveStats().m_nVisualRange end)
	if not ok or visualRange == nil or visualRange <= 0 then visualRange = 14 end

	return distance, reach, visualRange * 2
end

-- Returns the line with how far `targetX` / `targetY` is from `caster`, the range of what it uses and how far it reaches,
-- (see ZJCastingInfo_Private_GetCastReach()), and how far the target is out of reach. `targetSprite` is the creature
-- aimed at, or nil for a point on the ground.
function ZJCastingInfo_Private_DescribeDistance(caster, targetX, targetY, range, targetSprite)

	local distance, reach, sight = ZJCastingInfo_Private_GetCastReach(caster, targetX, targetY, range, targetSprite)

	local distanceStr
	if sight < reach then
		reach = sight
		distanceStr = string.format(ZJCastingInfo_Private_T("DistanceSight"), distance, range, sight)
	else
		distanceStr = string.format(ZJCastingInfo_Private_T("Distance"), distance, range, reach)
	end

	if distance <= reach then return distanceStr end
	return string.format("%s %s%s^-", distanceStr, ZJBarColors_WorseColorStr(),
		string.format(ZJCastingInfo_Private_T("OutOfRange"), distance - reach))
end

-----------
-- Panel --
-----------

-- @bubb_doc { ZJCastingInfo_SetEnabled }
-- @summary: Temporarily turns the panel on / off. To persist this, change the ``ZJCastingInfo_Enable`` option instead.
function ZJCastingInfo_SetEnabled(enabled)
	ZJCastingInfo_Private_Enabled = enabled
end

-- @bubb_doc { ZJCastingInfo_IsOpen }
-- @summary: Whether the popup shows this module's panel.
function ZJCastingInfo_IsOpen()
	return ZJPopup_GetCursorPanel() == "Casting Info"
end

-- The action bar's button types, (EEex_Actionbar_ButtonType), that aim a weapon rather than a spell / item ability
ZJCastingInfo_Private_AttackButtonTypes = {
	[8]  = true, -- ATTACK
	[27] = true, -- QUICK_WEAPON_1
	[28] = true, -- QUICK_WEAPON_2
	[29] = true, -- QUICK_WEAPON_3
	[30] = true, -- QUICK_WEAPON_4
}

-- Whether a spell / item ability waits for a target, (m_nState is 1 when it is aimed at a point, like Sleep, and 2 when
-- it is aimed at a creature, like Command). The attack button waits for a target too, (state 2, the sword cursor), but
-- then m_currentUseButton still names the last spell / ability used, so it is told apart by the button and the cursor.
function ZJCastingInfo_Private_IsAimingAbility()

	local chitin = EngineGlobals.g_pBaldurChitin
	local state = chitin.m_pObjectGame.m_nState
	if state ~= 1 and state ~= 2 then return false end

	local selectedButton = EEex_Actionbar_GetArray().m_nSelectedButton
	if ZJCastingInfo_Private_AttackButtonTypes[selectedButton] then return false end
	-- The thieving cursor, (pick pockets, open locks, disarm), isn't a spell either, (Thieving Info and Lock Info)
	if selectedButton == EEex_Actionbar_ButtonType.THIEVING then return false end

	local cursor = chitin.m_pObjectCursor.nCurrentCursor
	if cursor == 12 or (cursor == 101 and EEex.IsDefaultAttackCursor()) then return false end

	return true
end

-- The text of the panel for the creature under the cursor, or nil if this module has nothing to say about it
function ZJCastingInfo_Private_GetText()

	ZJCastingInfo_Private_HoveredTurnUndeadIndex = nil

	if not ZJCastingInfo_Private_Enabled then return nil end

	-- Only on the world screen, while a spell / item is waiting for a target, or over the Turn Undead button
	if e:GetActiveEngine() ~= worldScreen then return nil end
	if not ZJCastingInfo_Private_IsAimingAbility() then
		return ZJCastingInfo_Private_GetTurnUndeadText()
	end

	-- The selected creature that is about to use something
	local caster = nil
	EEex_Sprite_IterateSelected(function(sprite)
		if caster == nil then caster = sprite end
	end)
	if caster == nil then return nil end

	-- Over the ground, (or a door / container): only how far the cursor is, not over the action bar / portraits
	local target = EEex_GameObject_GetUnderCursor()
	if not EEex_GameObject_IsSprite(target) then
		if ZJCastingInfo_Private_IsCursorOverWorldMenu() then return nil end
		return ZJCastingInfo_Private_BuildGroundText(caster)
	end

	-- PC, FAMILIAR, ALLY, CONTROLLED, CHARMED, ... up to GOODCUTOFF, (EA.IDS)
	if ZJCastingInfo_Private_ShowOnParty:get() == 0 then
		local ea = target.m_typeAI.m_EnemyAlly
		if ea >= 2 and ea <= 30 then return nil end
	end

	return ZJCastingInfo_Private_BuildText(caster, target)
end

-- First: while a spell waits for a target, it describes the creature under the cursor instead of Creature Info
ZJPopup_AddPanel({
	["name"]         = "Casting Info",
	["priority"]     = 10,
	["getText"]      = ZJCastingInfo_Private_GetText,
	["getFontPoint"] = function() return ZJCastingInfo_Private_FontPoint:get() end,
})

-----------------
-- Turn Undead --
-----------------

-- Over the Turn Undead button of the action bar: who in the party turns undead, best first, and what the character
-- whose button it is would do to the undead it can reach. What the engine does, (read from Baldur.exe v2.6.6.0):
--
--   * The turning level is the TURNUNDEADLEVEL stat, (m_nTurnUndeadLevel). CGameSprite::ProcessEffectList() sets it to
--     CGameSprite::GetTurnUndeadLevel(): a paladin's level - 2, (at least 0), anyone else's priest level. Effects that
--     change the turning level, (of items, spells), are added to that.
--   * The button is disabled while GetTurnUndeadLevel() is below 1, (CInfButtonArray::UpdateButtons()).
--   * Every time the modal action fires, (CGameSprite::CheckModal()), every undead, (GENERAL = UNDEAD), within half the
--     character's sight, (ZJArea_GetModalRange()), that the character can see is tried, (CGameSprite::TryToTurn()),
--     unless it is immune to turning. With r a roll of 0 - 3 and L the undead's level, (LEVEL): a turning level of at
--     least L + r + 5 destroys it, (an evil character takes control of it instead), at least L + r turns it.

-- The classes, (CLASS.IDS), with a Turn Undead button => the level field of their cleric / paladin class, and the
-- levels GetTurnUndeadLevel() takes off. A druid gets a turning level too, (its priest level), but no button.
ZJCastingInfo_Private_TurningClasses = {
	[3]  = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric
	[6]  = { ["level"] = "m_nLevel1", ["minus"] = 2, ["class"] = "Paladin" }, -- Paladin
	[8]  = { ["level"] = "m_nLevel2", ["minus"] = 0, ["class"] = "Cleric"  }, -- Fighter/Cleric
	[14] = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric/Mage
	[15] = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric/Thief
	[17] = { ["level"] = "m_nLevel3", ["minus"] = 0, ["class"] = "Cleric"  }, -- Fighter/Mage/Cleric
	[18] = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric/Ranger
}

-- The Inquisitor, (KIT.IDS), a paladin that "may not turn undead", (its kit description)
ZJCastingInfo_Private_InquisitorKit = 0x4005

ZJCastingInfo_Private_TurnUndeadButtonType = 13 -- EEex_Actionbar_ButtonType.TURN_UNDEAD
ZJCastingInfo_Private_TurnUndeadMaxUndead = 8   -- Lines of undead, the rest are only counted
ZJCastingInfo_Private_TitleColorStr = "^0xFF64D7FF" -- Like Spell Info's title

ZJCastingInfo_Private_HoveredTurnUndeadIndex = nil -- The action bar button the popup is showing for, its tooltip is hidden
ZJCastingInfo_Private_UndeadObjectType = nil -- CAIObjectType of "[ANYONE.UNDEAD]", parsed the first time it is needed

ZJCastingInfo_Private_TurnUndeadText    = nil -- The panel's text, built again when the character changes, (and every so often)
ZJCastingInfo_Private_TurnUndeadKey     = nil -- The character the text was last built for
ZJCastingInfo_Private_TurnUndeadBuiltAt = 0
ZJCastingInfo_Private_TurnUndeadRefreshInterval = 500 -- Milliseconds

-- Whether `sprite`'s kit is `kit`, (in either word of the kit, a wizard specialist keeps its kit in the low word)
function ZJCastingInfo_Private_HasKit(sprite, kit)
	local baseStats = sprite.m_baseStats
	return baseStats.m_mageSpecialization == kit or baseStats.m_mageSpecUpperWord == kit
end

-- What `sprite` turns undead with: { sprite, level, base, classLevel, class }, (level = its turning level, base = the
-- part that comes from its class), or nil if it has no Turn Undead button
function ZJCastingInfo_Private_GetTurner(sprite)

	local class = ZJCastingInfo_Private_TurningClasses[sprite.m_typeAI.m_Class]
	if class == nil then return nil end
	if class.class == "Paladin" and ZJCastingInfo_Private_HasKit(sprite, ZJCastingInfo_Private_InquisitorKit) then
		return nil
	end

	local stats = sprite:getActiveStats()
	local classLevel = stats[class.level] or 0
	return {
		["sprite"]     = sprite,
		["level"]      = stats.m_nTurnUndeadLevel,
		["base"]       = math.max(0, classLevel - class.minus),
		["classLevel"] = classLevel,
		["class"]      = class.class,
	}
end

-- The line of `turner`, "Branwen: level 7 (cleric 6, +1)", with a marker if it is the character whose button it is
function ZJCastingInfo_Private_DescribeTurner(turner, isOwner)

	local okName, name = pcall(function() return turner.sprite:getName() end)
	name = okName and name or "?"
	if isOwner then
		name = ZJCastingInfo_Private_TitleColorStr..string.format(ZJCastingInfo_Private_T("TurnUndead_Owner"), name).."^-"
	end

	-- Its class level, and what effects add to it or take off
	local details = string.format(ZJCastingInfo_Private_T("TurnUndead_"..turner.class), turner.classLevel)
	local bonus = turner.level - turner.base
	if bonus ~= 0 then
		details = details..", "..ZJBarColors_ColorChange(string.format("%+d", bonus), bonus)
	end

	local line = string.format(ZJCastingInfo_Private_T("TurnUndead_Member"), name, turner.level, details)
	if turner.base < 1 then
		line = line.." "..ZJCastingInfo_Private_GreyColorStr..ZJCastingInfo_Private_T("TurnUndead_NotYet").."^-"
	end
	return line
end

-- The chance in percent that the roll, (0 - 3), is at most `margin`
function ZJCastingInfo_Private_TurnChance(margin)
	return math.max(0, math.min(4, margin + 1)) * 25
end

-- Whether `sprite` is evil, (ALIGNMEN.IDS 0x13, 0x23, 0x33): it takes control of the undead it would destroy
function ZJCastingInfo_Private_IsEvil(sprite)
	local alignment = sprite.m_typeAI.m_Alignment
	return alignment == 0x13 or alignment == 0x23 or alignment == 0x33
end

-- The line of the undead `undead` against `turningLevel`, "Skeleton (level 3): turned 75%, destroyed 25%", and its level
function ZJCastingInfo_Private_DescribeUndead(undead, turningLevel, evil)

	local okName, name = pcall(function() return undead:getName() end)
	name = okName and name or "?"
	local level = undead:getActiveStats().m_nLevel1

	local result
	-- TryToTurn() reads the immunity from m_derivedStats, (where the "immunity to turn undead" effect sets it)
	if undead.m_derivedStats.m_bImmuneToTurnUndead ~= 0 then
		result = ZJBarColors_WorseColorStr()..ZJCastingInfo_Private_T("TurnUndead_Immune").."^-"
	else
		local affected = ZJCastingInfo_Private_TurnChance(turningLevel - level)
		local destroyed = ZJCastingInfo_Private_TurnChance(turningLevel - level - 5)
		if affected == 0 then
			result = ZJBarColors_WorseColorStr()..ZJCastingInfo_Private_T("TurnUndead_TooStrong").."^-"
		else
			local parts = {}
			if affected > destroyed then
				table.insert(parts, string.format(ZJCastingInfo_Private_T("TurnUndead_Turned"), affected - destroyed))
			end
			if destroyed > 0 then
				local key = evil and "TurnUndead_Controlled" or "TurnUndead_Destroyed"
				table.insert(parts, ZJBarColors_BetterColorStr()..string.format(ZJCastingInfo_Private_T(key), destroyed).."^-")
			end
			if affected < 100 then
				table.insert(parts, ZJCastingInfo_Private_GreyColorStr
					..string.format(ZJCastingInfo_Private_T("TurnUndead_Fails"), 100 - affected).."^-")
			end
			result = table.concat(parts, ", ")
		end
	end

	return string.format(ZJCastingInfo_Private_T("TurnUndead_Undead"), name, level, result), level
end

-- The undead that `sprite`'s turn undead would try: within its modal range and in its sight, (see CheckModal() above)
function ZJCastingInfo_Private_GetUndeadInReach(sprite)

	if ZJCastingInfo_Private_UndeadObjectType == nil then
		-- Kept for the lifetime of the Lua state so the string isn't parsed every time
		ZJCastingInfo_Private_UndeadObjectType = EEex_Object_ParseString("[ANYONE.UNDEAD]")
	end

	local undead = {}
	sprite:forAllOfTypeInRange(ZJCastingInfo_Private_UndeadObjectType, ZJArea_GetModalRange(sprite), function(object)
		if EEex_GameObject_IsSprite(object)
			and not EEex_UDEqual(object, sprite)
			and object.m_typeAI.m_General == 4 -- UNDEAD
			and EEex_BAnd(object.m_baseStats.m_generalState, 0xFC0) == 0 -- Not dead
		then
			table.insert(undead, object)
		end
	end) -- Line of sight required, like the engine
	return undead
end

-- The panel's text for the Turn Undead button of `owner`
function ZJCastingInfo_Private_BuildTurnUndeadText(owner)

	local lines = { ZJCastingInfo_Private_TitleColorStr..ZJCastingInfo_Private_T("TurnUndead_Title").."^-" }

	-- The party, best first, (in the order of the portraits when they are level)
	local turners = {}
	for portraitIndex = 0, 5 do
		local sprite = EEex_Sprite_GetInPortrait(portraitIndex)
		if EEex_GameObject_IsSprite(sprite) then
			local ok, turner = pcall(ZJCastingInfo_Private_GetTurner, sprite)
			if ok and turner ~= nil then
				turner.order = portraitIndex
				table.insert(turners, turner)
			end
		end
	end
	table.sort(turners, function(a, b)
		if a.level ~= b.level then return a.level > b.level end
		return a.order < b.order
	end)

	local turningLevel = nil
	for _, turner in ipairs(turners) do
		local isOwner = EEex_UDEqual(turner.sprite, owner)
		if isOwner then turningLevel = turner.level end
		table.insert(lines, ZJCastingInfo_Private_DescribeTurner(turner, isOwner))
	end
	-- A class this module doesn't know with a Turn Undead button, (a mod's), still has the stat
	if turningLevel == nil then turningLevel = owner:getActiveStats().m_nTurnUndeadLevel end

	local okName, ownerName = pcall(function() return owner:getName() end)
	ownerName = okName and ownerName or "?"

	-- The undead in reach of the button's character, weakest first
	table.insert(lines, "")
	local undead = ZJCastingInfo_Private_GetUndeadInReach(owner)
	if #undead == 0 then
		table.insert(lines, ZJCastingInfo_Private_GreyColorStr
			..string.format(ZJCastingInfo_Private_T("TurnUndead_NoUndead"), ownerName).."^-")
		return table.concat(lines, "\n")
	end

	local evil = ZJCastingInfo_Private_IsEvil(owner)
	local entries = {}
	for _, sprite in ipairs(undead) do
		local ok, line, level = pcall(ZJCastingInfo_Private_DescribeUndead, sprite, turningLevel, evil)
		if ok then table.insert(entries, { ["line"] = line, ["level"] = level }) end
	end
	table.sort(entries, function(a, b)
		if a.level ~= b.level then return a.level < b.level end
		return a.line < b.line
	end)

	table.insert(lines, string.format(ZJCastingInfo_Private_T("TurnUndead_UndeadTitle"), ownerName))
	local shown = math.min(#entries, ZJCastingInfo_Private_TurnUndeadMaxUndead)
	for i = 1, shown do
		table.insert(lines, entries[i].line)
	end
	if #entries > shown then
		table.insert(lines, ZJCastingInfo_Private_GreyColorStr
			..string.format(ZJCastingInfo_Private_T("TurnUndead_More"), #entries - shown).."^-")
	end
	table.insert(lines, ZJCastingInfo_Private_GreyColorStr..ZJCastingInfo_Private_T("TurnUndead_EachTry").."^-")

	return table.concat(lines, "\n")
end

-- The Turn Undead button of the action bar under the cursor: its area, (x, y, w, h), and its index, or nil
function ZJCastingInfo_Private_FindHoveredTurnUndead()

	if not Infinity_IsMenuOnStack(ZJCastingInfo_Private_ActionbarMenuName) then return nil end

	for _, button in ipairs(ZJCastingInfo_Private_GetActionbarButtons()) do
		local x, y, w, h = button.item:getArea()
		if EEex_Menu_IsCursorWithinRect(x, y, w, h) then
			local buttonType = EEex_Actionbar_GetArray().m_buttonTypes:get(button.index)
			if buttonType ~= ZJCastingInfo_Private_TurnUndeadButtonType then return nil end
			return { x, y, w, h }, button.index
		end
	end

	return nil
end

-- The text of the panel over the Turn Undead button, and the button to put it above, or nil
function ZJCastingInfo_Private_GetTurnUndeadText()

	if ZJCastingInfo_Private_ShowTurnUndead:get() == 0 then return nil end

	local area, index = ZJCastingInfo_Private_FindHoveredTurnUndead()
	if area == nil then return nil end

	local owner = EEex_Sprite_GetSelected()
	if not EEex_GameObject_IsSprite(owner) then return nil end

	local curTick = Infinity_GetClockTicks()
	if owner.m_id ~= ZJCastingInfo_Private_TurnUndeadKey
		or curTick - ZJCastingInfo_Private_TurnUndeadBuiltAt >= ZJCastingInfo_Private_TurnUndeadRefreshInterval
	then
		ZJCastingInfo_Private_TurnUndeadText = ZJCastingInfo_Private_BuildTurnUndeadText(owner)
		ZJCastingInfo_Private_TurnUndeadKey = owner.m_id
		ZJCastingInfo_Private_TurnUndeadBuiltAt = curTick
	end

	ZJCastingInfo_Private_HoveredTurnUndeadIndex = index
	return ZJCastingInfo_Private_TurnUndeadText, { ["above"] = area }
end

-- The button's own tooltip, ("Turn Undead"), would sit under the popup. UI.menu defines getActionBarTooltip() each time
-- it loads, so it is wrapped again every time, (Spell Info wraps it too, for the quick spell slots).
function ZJCastingInfo_Private_WrapActionBarTooltip()

	local original = getActionBarTooltip
	if type(original) ~= "function" or original == ZJCastingInfo_Private_ActionBarTooltipWrapper then return end

	ZJCastingInfo_Private_ActionBarTooltipWrapper = function(index, ...)
		if ZJCastingInfo_Private_HoveredTurnUndeadIndex == index and ZJCastingInfo_IsOpen() then
			return ""
		end
		return original(index, ...)
	end

	getActionBarTooltip = ZJCastingInfo_Private_ActionBarTooltipWrapper
end

-----------
-- Areas --
-----------

-- The ground a spell / item ability will affect, drawn by ZJCastingInfo_Menu_Area:
--
--   * While a spell / item waits for a target: around the creature under the cursor, (or the cursor itself), or around
--     the caster if it casts its area on itself, (Chant)
--   * Over an action bar button: a spell cast on the caster, (Chant), around the character, and turn undead / find
--     traps around the character
--
-- Both only while the "Popup Key" allows the popup. A cone, (from the caster, while it is aimed), is drawn by its own label.

-- ZJCSTARE.BAM and ZJCSTCON.BAM are white. ZJCstInf.menu has one label for each of them per color, (the bar colors,
-- ZJBarCol.lua), that tints it with `overlayTint`, and only the label of the area's color is enabled.
ZJCastingInfo_Private_Menu_Area = { ["enabled"] = false, ["color"] = 1 }

-- ZJCSTCON.BAM has one sequence per cone width, (the widths of the game's cone projectiles, a cone of any other width
-- uses the closest), with a frame per direction, (see tools/make-cone-bam.ps1)
ZJCastingInfo_Private_ConeWidths = { 45, 90, 120, 140 }
ZJCastingInfo_Private_ConeDirections = 64
ZJCastingInfo_Private_Menu_Cone = { ["enabled"] = false, ["color"] = 1, ["sequence"] = 0, ["frame"] = 0 }
ZJCastingInfo_Private_Menu_AreaDrawing = false -- True while ZJCastingInfo_Menu_Area is being drawn
ZJCastingInfo_Private_Menu_AreaOpacity = 170 -- Of 255, on top of the see-through fill of ZJCSTARE.BAM

-- The action bar's button types, (EEex_Actionbar_ButtonType), whose modal action covers ZJArea_GetModalRange()
ZJCastingInfo_Private_ModalButtonTypes = {
	[4]  = true, -- FIND_TRAPS
	[13] = true, -- TURN_UNDEAD
}

-- An ability's target, (0x0C), that is the caster itself
ZJCastingInfo_Private_SelfTargets = {
	[5] = true, -- Caster
	[7] = true, -- Caster, (instant)
}

ZJCastingInfo_Private_ActionbarMenuName = "WORLD_ACTIONBAR"
ZJCastingInfo_Private_ActionbarButtons = nil -- Array of { item, index }, the buttons of the action bar
ZJCastingInfo_Private_HoverSpellCache = { ["key"] = nil, ["resref"] = nil }

-- Returns the address of the header and of the ability of what `caster` is about to use, and the ability's missile
-- type, (see ZJCastingInfo_Private_ReadUsed()), or nil
function ZJCastingInfo_Private_GetUsedAbility(caster)

	local abilityId = caster.m_currentUseButton.m_abilityId
	local resref = abilityId.m_res:get():upper()

	local itemResref = ""
	local itemNum = abilityId.m_itemNum
	if itemNum >= 0 then
		local ok, slotItem = pcall(function() return caster.m_equipment.m_items:get(itemNum) end)
		if ok and slotItem ~= nil then
			itemResref = slotItem.cResRef:get():upper()
		end
	end

	if resref ~= "" and resref ~= itemResref then
		local spellHeader = EEex_Resource_Demand(resref, "SPL")
		if spellHeader ~= nil then
			local casterLevel = math.max(caster:getCasterLevelForSpell(resref, true), 1)
			local ability = spellHeader:getAbilityForLevel(casterLevel) or spellHeader:getAbility(0)
			if ability == nil then return nil end
			local abilityAddress = EEex_UDToPtr(ability)
			return EEex_UDToPtr(spellHeader), abilityAddress, EEex_ReadU16(abilityAddress + 0x26)
		end
	end

	if itemResref == "" then return nil end
	local itemHeader = EEex_Resource_Demand(itemResref, "ITM")
	if itemHeader == nil then return nil end

	local abilityNum = abilityId.m_abilityNum
	if abilityNum < 0 or abilityNum >= itemHeader.abilityCount then return nil end

	local headerAddress = EEex_UDToPtr(itemHeader)
	local abilityAddress = headerAddress + itemHeader.abilityOffset + 0x38 * abilityNum
	return headerAddress, abilityAddress, EEex_ReadU16(abilityAddress + 0x2A)
end

-- Whether `area` can be drawn as a circle
function ZJCastingInfo_Private_IsDrawableArea(area)
	return area and area.range > 0 and not ZJArea_IsCone(area)
end

-- The area of the spell / item waiting for a target: { gameX, gameY } or { uiX, uiY }, range, areaType, (a key of
-- ZJCastingInfo_Private_AreaColors); or nil.
-- A cone also has coneSize and aimUIX, aimUIY, (the point it is aimed at), and gameX, gameY is the caster.
function ZJCastingInfo_Private_GetAimArea()

	if not ZJCastingInfo_Private_IsAimingAbility() then return nil end

	local caster = nil
	EEex_Sprite_IterateSelected(function(sprite)
		if caster == nil then caster = sprite end
	end)
	if caster == nil then return nil end

	local headerAddress, abilityAddress, missileType = ZJCastingInfo_Private_GetUsedAbility(caster)
	if headerAddress == nil then return nil end

	local area = ZJArea_ReadAbilityArea(headerAddress, abilityAddress, missileType)
	if not area or area.range <= 0 then return nil end

	local result = { ["range"] = area.range, ["areaType"] = "spell" }

	-- 2 = aimed at a creature, 1 = at a point, (see ZJCastingInfo_Private_IsAimingAbility())
	local state = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_nState
	local target = EEex_GameObject_GetUnderCursor()
	if ZJArea_IsCone(area) then
		-- A cone starts at the caster and points at the creature / point it is aimed at
		result.coneSize = area.coneSize
		result.gameX, result.gameY = caster.m_pos.x, caster.m_pos.y
		if state == 2 and EEex_GameObject_IsSprite(target) then
			result.aimUIX, result.aimUIY = EEex_Menu_TranslateXYFromGame(target.m_pos.x, target.m_pos.y)
		else
			result.aimUIX, result.aimUIY = EEex_Menu_GetMousePos()
		end
	elseif area.onCaster then
		result.gameX, result.gameY = caster.m_pos.x, caster.m_pos.y
	elseif state == 2 and EEex_GameObject_IsSprite(target) then
		-- The projectile explodes where the creature stands
		result.gameX, result.gameY = target.m_pos.x, target.m_pos.y
	else
		result.uiX, result.uiY = EEex_Menu_GetMousePos()
	end

	return result
end

-- The buttons of the action bar, (the ones with an "actionBar <index>"), see Item Info's version
function ZJCastingInfo_Private_GetActionbarButtons()

	local buttons = ZJCastingInfo_Private_ActionbarButtons
	if buttons ~= nil then return buttons end

	buttons = {}
	local menu = EEex_Menu_Find(ZJCastingInfo_Private_ActionbarMenuName)
	if menu ~= nil then
		local item = menu.items
		while item do
			local actionBar = item.button.actionBar
			if actionBar then
				local ok, index = pcall(EEex_Menu_GetItemVariant, actionBar)
				if ok and type(index) == "number" then
					table.insert(buttons, { ["item"] = item, ["index"] = index })
				end
			end
			item = item.next
		end
	end

	ZJCastingInfo_Private_ActionbarButtons = buttons
	return buttons
end

-- Returns the resref of the spell / innate of `sprite` whose name is in the tooltip `text` of an action bar button,
-- (the engine's button data isn't in EEex's bindings, its tooltip is), the longest name that matches, or nil
function ZJCastingInfo_Private_FindSpellByTooltip(sprite, text)

	local best, bestLength = nil, 0

	-- 2 = spells, 4 = innates / special abilities
	for _, buttonType in ipairs({ 2, 4 }) do
		local list = sprite:GetQuickButtons(buttonType, false)
		EEex_Utility_IterateCPtrList(list, function(buttonData)
			local resref = buttonData.m_abilityId.m_res:get():upper()
			local name = ZJCastingInfo_Private_GetSourceName(resref)
			if name ~= "" and #name > bestLength and text:find(name, 1, true) then
				best, bestLength = resref, #name
			end
		end)
		EEex_Utility_FreeCPtrList(list)
	end

	return best
end

-- The action bar's button types of the quick spell slots, (EEex_Actionbar_ButtonType QUICK_SPELL_1 - 3)
ZJCastingInfo_Private_QuickSpellButtonTypes = { [24] = true, [25] = true, [26] = true }

-- The action bar's states, (EEex_Actionbar_GetState), that list spells as buttons: 102 = pick a quick spell, 103 = cast
-- a spell, 106 = special abilities, 113 / 114 = the cast / pick lists of a cleric / mage
ZJCastingInfo_Private_SpellListStates = { [102] = true, [103] = true, [106] = true, [113] = true, [114] = true }

-- The spell of action bar button `index` of `sprite`: a quick spell slot, or a button of a spell list, found by the name
-- in its tooltip. nil for any other button, (a quick item named like a spell, "Wand of Sleep", isn't taken for it).
function ZJCastingInfo_Private_GetButtonSpell(sprite, index)

	local buttonType = EEex_Actionbar_GetArray().m_buttonTypes:get(index)
	if not ZJCastingInfo_Private_QuickSpellButtonTypes[buttonType]
		and not ZJCastingInfo_Private_SpellListStates[EEex_Actionbar_GetState()]
	then
		return nil
	end

	-- Its tooltip, also while a popup hides it, (ZJPopup_HideActionbarTooltip())
	local text = ZJPopup_GetActionbarTooltip(index)
	if type(text) ~= "string" or text == "" then return nil end

	local cache = ZJCastingInfo_Private_HoverSpellCache
	local key = string.format("%d:%d:%s", sprite.m_id, index, text)
	if cache.key ~= key then
		cache.key = key
		cache.resref = ZJCastingInfo_Private_FindSpellByTooltip(sprite, text)
	end
	return cache.resref
end

-- The action bar button under the cursor: its index and area, (x, y, w, h), or nil
function ZJCastingInfo_Private_FindHoveredButton()
	if not Infinity_IsMenuOnStack(ZJCastingInfo_Private_ActionbarMenuName) then return nil end
	for _, button in ipairs(ZJCastingInfo_Private_GetActionbarButtons()) do
		local x, y, w, h = button.item:getArea()
		if EEex_Menu_IsCursorWithinRect(x, y, w, h) then return button.index, x, y, w, h end
	end
	return nil
end


-- The text of the panel over an action bar button, (see ZJPopup_AddPanel()), and the button to put it above: what a
-- spell that needs no target, (its ability targets the caster), does when cast. A spell cast on the caster alone is
-- described in full on the caster, one with an area around the caster, (Chant), as a line per creature in the area.
-- nil for any other button, (Spell Info shows instead).
function ZJCastingInfo_Private_GetHoverText()

	if not ZJCastingInfo_Private_Enabled or ZJCastingInfo_Private_ShowOnActionbar:get() == 0 then return nil end
	if e:GetActiveEngine() ~= worldScreen then return nil end
	if ZJCastingInfo_Private_IsAimingAbility() then return nil end

	local index, x, y, w, h = ZJCastingInfo_Private_FindHoveredButton()
	if index == nil then return nil end

	local caster = EEex_Sprite_GetSelected()
	if not EEex_GameObject_IsSprite(caster) then return nil end

	local resref = ZJCastingInfo_Private_GetButtonSpell(caster, index)
	if resref == nil then return nil end

	local effects = {}
	local spellHeader, abilityAddress = ZJCastingInfo_Private_ReadSpell(resref, caster, effects, 0)
	if spellHeader == nil then return nil end

	-- Only a spell that needs no target, (an ability that targets the caster)
	if not ZJCastingInfo_Private_SelfTargets[EEex_ReadU8(abilityAddress + 0x0C)] then return nil end

	local name = ZJCastingInfo_Private_GetSourceName(resref)
	if name == "" then name = resref end

	local lines
	local area = ZJArea_ReadAbilityArea(EEex_UDToPtr(spellHeader), abilityAddress, EEex_ReadU16(abilityAddress + 0x26))
	if ZJCastingInfo_Private_IsDrawableArea(area) then
		local pos = caster.m_pos
		-- A copy: the area's lines are cached
		lines = { string.format(ZJCastingInfo_Private_T("AroundTitle"), name, caster:getName()) }
		for _, line in ipairs(ZJCastingInfo_Private_DescribeArea(caster, effects, area, pos.x, pos.y, pos.x, pos.y, nil, true)) do
			table.insert(lines, line)
		end
		if #lines == 1 then
			table.insert(lines, string.format("%s%s^-", ZJCastingInfo_Private_GreyColorStr, ZJCastingInfo_Private_T("NoOneInArea")))
		end
	else
		lines = ZJCastingInfo_Private_Describe(caster, ZJCastingInfo_Private_EffectsLandingOn(caster, caster, effects, "single"),
			false, true)
		table.insert(lines, 1, string.format(ZJCastingInfo_Private_T("Title"), name, caster:getName()))
	end

	-- Spell Info's casting time and duration, which this popup shows instead of it, (ZJSplPty.lua)
	local okCasting, castingLines = pcall(function()
		return ZJSpellParty_Private_GetCastingLines(resref, math.max(caster:getCasterLevelForSpell(resref, true), 1))
	end)
	if okCasting and type(castingLines) == "table" and #castingLines > 0 then
		table.insert(lines, "")
		for _, line in ipairs(castingLines) do table.insert(lines, line) end
	end

	-- The button's own tooltip, (the spell's name), would sit under the popup
	ZJPopup_HideActionbarTooltip(index)
	return table.concat(lines, "\n"), { ["above"] = { x, y, w, h } }
end

-- Over an action bar button, before Spell Info, (6): a spell that needs no target shows what it does instead
ZJPopup_AddPanel({
	["name"]         = "Casting Info",
	["priority"]     = 5.5,
	["getText"]      = ZJCastingInfo_Private_GetHoverText,
	["getFontPoint"] = function() return ZJCastingInfo_Private_FontPoint:get() end,
})

-- The area of the action bar button under the cursor while the "Popup Key" allows the popup, see ZJCastingInfo_Private_GetAimArea()
function ZJCastingInfo_Private_GetHoverArea()

	if not Infinity_IsMenuOnStack(ZJCastingInfo_Private_ActionbarMenuName) then return nil end

	local index = nil
	for _, button in ipairs(ZJCastingInfo_Private_GetActionbarButtons()) do
		local x, y, w, h = button.item:getArea()
		if EEex_Menu_IsCursorWithinRect(x, y, w, h) then
			index = button.index
			break
		end
	end
	if index == nil then return nil end

	local sprite = EEex_Sprite_GetSelected()
	if not EEex_GameObject_IsSprite(sprite) then return nil end
	local pos = sprite.m_pos

	local buttonType = EEex_Actionbar_GetArray().m_buttonTypes:get(index)
	if ZJCastingInfo_Private_ModalButtonTypes[buttonType] then
		return {
			["gameX"] = pos.x, ["gameY"] = pos.y,
			["range"] = ZJArea_GetModalRange(sprite),
			["areaType"] = "modal",
		}
	end

	local resref = ZJCastingInfo_Private_GetButtonSpell(sprite, index)
	if resref == nil then return nil end

	local spellHeader = EEex_Resource_Demand(resref, "SPL")
	if spellHeader == nil then return nil end
	local casterLevel = math.max(sprite:getCasterLevelForSpell(resref, true), 1)
	local ability = spellHeader:getAbilityForLevel(casterLevel) or spellHeader:getAbility(0)
	if ability == nil then return nil end
	local abilityAddress = EEex_UDToPtr(ability)

	-- A spell aimed elsewhere shows its area while it is being aimed
	if not ZJCastingInfo_Private_SelfTargets[EEex_ReadU8(abilityAddress + 0x0C)] then return nil end

	local area = ZJArea_ReadAbilityArea(EEex_UDToPtr(spellHeader), abilityAddress, EEex_ReadU16(abilityAddress + 0x26))
	if not ZJCastingInfo_Private_IsDrawableArea(area) then return nil end

	return {
		["gameX"] = pos.x, ["gameY"] = pos.y,
		["range"] = area.range,
		["areaType"] = "spell",
	}
end

-- Shows / hides the area label for this frame
function ZJCastingInfo_Private_UpdateArea()

	local entry = ZJCastingInfo_Private_Menu_Area
	local cone = ZJCastingInfo_Private_Menu_Cone
	local area = nil

	entry.enabled = false
	cone.enabled = false

	-- Only while the "Popup Key" allows the popup, like the popup
	if ZJCastingInfo_Private_Enabled and ZJCastingInfo_Private_ShowAreas:get() ~= 0 and e:GetActiveEngine() == worldScreen
		and ZJPopup_IsOpenAllowed(ZJCastingInfo_Private_OpenOn)
	then
		area = ZJCastingInfo_Private_GetAimArea() or ZJCastingInfo_Private_GetHoverArea()
	end

	if area == nil then return end

	-- Game pixels to menu pixels, (the vertical axis is stretched by 4/3, so the engine's circles are 4:3 ellipses)
	local originX = EEex_Menu_TranslateXYFromGame(0, 0)
	local edgeX = EEex_Menu_TranslateXYFromGame(area.range, 0)
	local radiusX = edgeX - originX
	local radiusY = math.floor(radiusX * 3 / 4 + 0.5)

	local centerX, centerY = area.uiX, area.uiY
	if area.gameX ~= nil then
		centerX, centerY = EEex_Menu_TranslateXYFromGame(area.gameX, area.gameY)
	end

	if radiusX <= 0 then return end
	local x, y, w, h = centerX - radiusX, centerY - radiusY, radiusX * 2, radiusY * 2
	local color = ZJCastingInfo_Private_AreaColors[area.areaType]:get()

	if area.coneSize ~= nil then

		-- The direction in the engine's stretched space, (the vertical axis stretched by 4/3)
		local aimX = area.aimUIX - centerX
		local aimY = (area.aimUIY - centerY) * 4 / 3

		-- Aimed at the caster's own spot the engine has no direction, and treats the cone as a circle, (see
		-- Creature Info's ZJCreatureInfo_Private_IsCastingSpellAt())
		if aimX ~= 0 or aimY ~= 0 then

			local angle = (math.atan2 or math.atan)(aimY, aimX)
			local directions = ZJCastingInfo_Private_ConeDirections
			cone.frame = math.floor(angle / (2 * math.pi) * directions + 0.5) % directions

			local closest, closestDiff = 1, math.huge
			for i, width in ipairs(ZJCastingInfo_Private_ConeWidths) do
				local diff = math.abs(width - area.coneSize)
				if diff < closestDiff then closest, closestDiff = i, diff end
			end
			cone.sequence = closest - 1

			Infinity_SetArea("ZJCastingInfo_Menu_AreaCone"..color, x, y, w, h)
			cone.enabled = true
			cone.color = color
			return
		end
	end

	Infinity_SetArea("ZJCastingInfo_Menu_AreaLabel"..color, x, y, w, h)
	entry.enabled = true
	entry.color = color
end

-- Over an enabled item the engine doesn't pick the creature under the cursor, and a spell can't be cast on it. The
-- area is only enabled while its menu is being drawn, (see ZJCstInf.menu), so whenever the engine checks the mouse it
-- finds the area disabled.
function ZJCastingInfo_Private_Menu_AreaDrawBegin()
	ZJCastingInfo_Private_Menu_AreaDrawing = true
	return 0
end

function ZJCastingInfo_Private_Menu_AreaDrawEnd()
	ZJCastingInfo_Private_Menu_AreaDrawing = false
	return 0
end

-- Whether the area label of `color` is shown, (one label per color, see ZJCstInf.menu)
function ZJCastingInfo_Private_Menu_Area_Enabled(color)
	local entry = ZJCastingInfo_Private_Menu_Area
	return ZJCastingInfo_Private_Menu_AreaDrawing and entry.enabled and entry.color == color
end

function ZJCastingInfo_Private_Menu_Cone_Enabled(color)
	local cone = ZJCastingInfo_Private_Menu_Cone
	return ZJCastingInfo_Private_Menu_AreaDrawing and cone.enabled and cone.color == color
end

-- Called every frame by the ticker menu, (the popup's text is asked for by the popup itself, see ZJPopup_AddPanel())
function ZJCastingInfo_Private_Tick()
	local ok, err = pcall(ZJCastingInfo_Private_UpdateArea)
	if not ok then
		ZJCastingInfo_Private_Menu_Area.enabled = false
		ZJCastingInfo_Private_Menu_Cone.enabled = false
		-- This runs every frame, don't flood the log
		if not ZJCastingInfo_Private_ErrorReported then
			ZJCastingInfo_Private_ErrorReported = true
			print("[Battle Sense] Casting Info: "..tostring(err))
		end
	end
end

---------------
-- Listeners --
---------------

function ZJCastingInfo_Private_PushTicker()
	-- Pushed before the popup is opened, so the area is drawn below it
	if not Infinity_IsMenuOnStack("ZJCastingInfo_Menu_Area") then
		Infinity_PushMenu("ZJCastingInfo_Menu_Area")
	end
	if not Infinity_IsMenuOnStack("ZJCastingInfo_Menu_Ticker") then
		Infinity_PushMenu("ZJCastingInfo_Menu_Ticker")
	end
end

EEex_Menu_AddMainFileLoadedListener(function()
	EEex_Menu_LoadFile("ZJCstInf")
	-- The UI was (re)loaded, its items are new
	ZJCastingInfo_Private_ActionbarButtons = nil
	ZJCastingInfo_Private_WrapActionBarTooltip()
end)

-- The ticker is always open while a game is running
EEex_GameState_AddInitializedListener(ZJCastingInfo_Private_PushTicker)
EEex_Menu_AddAfterMainFileReloadedListener(ZJCastingInfo_Private_PushTicker)
