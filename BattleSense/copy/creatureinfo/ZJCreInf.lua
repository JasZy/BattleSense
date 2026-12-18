
-- The bar colors, (set in the Timer tab)
Infinity_DoFile("ZJBarCol")
-- The popup and its key, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")
-- The areas of spells / items, (shared with Casting Info)
Infinity_DoFile("ZJArea")
-- Reading memorized spells, (shared with Spell Info and Item Info)
Infinity_DoFile("ZJSplPty")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
EEex_Options_Register("ZJCreatureInfo_Enable", ZJPopup_NewSwitch("Creature Info", {
	["onChange"] = function(self, oldValue) ZJCreatureInfo_SetEnabled(self:get() ~= 0) end,
}))

-- "Enabled For Friendly": the compact popup, over party members and allies that are in a fight
ZJCreatureInfo_Private_CompactForAllies = EEex_Options_Register("ZJCreatureInfo_CompactForAllies", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Compact For Allies" }),
}))

ZJCreatureInfo_Private_FontPoint = EEex_Options_Register("ZJCreatureInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = 11,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Font Point" }),
}))

-- 0 = Minimum d20 roll needed to hit, 1 = Hit chance percentage, 2 = Both
ZJCreatureInfo_Private_HitDisplayType = EEex_Options_Register("ZJCreatureInfo_HitDisplayType", EEex_Options_Option.new({
	["default"]  = 0,
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 2 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Hit Display Type" }),
}))

-- The color of the immunity label, one of the bar colors, (ZJBarCol.lua), option value 0 is Off: the damage is shown as
-- if the target had no immunity
ZJCreatureInfo_Private_ImmunityColor = EEex_Options_Register("ZJCreatureInfo_ImmunityColor", EEex_Options_Option.new({
	["default"]  = 7, -- Purple
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = #ZJBarColors_Colors }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Immunity Color" }),
}))

-- Whether the resistances are shown, in the "Good Color" / "Bad Color", (ZJBarCol.lua). Off: the damage is shown as
-- if the target had no resistances. It used to pick the color of the resistances, (0 was Off), so it is still stored
-- there: any color counts as on.
ZJCreatureInfo_Private_ResistanceColor = EEex_Options_Register("ZJCreatureInfo_ResistanceColor", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Resistance Color" }),
}))


-- Over which creatures the ground their weapon reaches is shaded, (see ZJCreatureInfo_Private_UpdateRange()), in the
-- "Good Color" / "Bad Color" by its range penalty: one of the values below
ZJCreatureInfo_Private_ShowRange_Off      = 0
ZJCreatureInfo_Private_ShowRange_Enemies  = 1
ZJCreatureInfo_Private_ShowRange_Neutrals = 2 -- Enemies and neutrals
ZJCreatureInfo_Private_ShowRange_All      = 3
ZJCreatureInfo_Private_ShowRangeNames = {
	[0] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Off",
	[1] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Enemies",
	[2] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Neutrals",
	[3] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_All",
}
ZJCreatureInfo_Private_ShowRange = EEex_Options_Register("ZJCreatureInfo_ShowRange", EEex_Options_Option.new({
	["default"]  = ZJCreatureInfo_Private_ShowRange_All,
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 3 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Range For" }),
}))

-- A button showing which creatures get the range, clicking it steps Off, Enemies, Enemies And Neutrals, All Creatures
ZJCreatureInfo_ShowRangeWidget = {}
ZJCreatureInfo_ShowRangeWidget.__index = ZJCreatureInfo_ShowRangeWidget
setmetatable(ZJCreatureInfo_ShowRangeWidget, ZJBarColors_CycleWidget)

ZJCreatureInfo_ShowRangeWidget.new = function(o)
	if o == nil then o = {} end
	setmetatable(o, ZJCreatureInfo_ShowRangeWidget)
	o:_init()
	return o
end

function ZJCreatureInfo_ShowRangeWidget:_getCount()
	return ZJCreatureInfo_Private_ShowRange_All
end

function ZJCreatureInfo_ShowRangeWidget:_getText(value)
	return getUiString(ZJCreatureInfo_Private_ShowRangeNames[value] or ZJCreatureInfo_Private_ShowRangeNames[0])
end

function ZJCreatureInfo_ShowRangeWidget:_getColor(value)
	return EEex_Options_Private_GetFontStyleColor(styles["EEex_Options_Normal"])
end

-- The text color code of a label color option's value, (half as bright if `dim`), "" if it is Off
function ZJCreatureInfo_Private_LabelColorStr(value, dim)
	local color = ZJBarColors_Colors[value]
	if color == nil then return "" end
	local scale = dim and 0.5 or 1
	return string.format("^0xFF%02X%02X%02X", math.floor(color.b * scale), math.floor(color.g * scale), math.floor(color.r * scale))
end

ZJCreatureInfo_Private_ShowSpellEffects = EEex_Options_Register("ZJCreatureInfo_ShowSpellEffects", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Spell Effects" }),
}))

-- The items an enemy carries that it can use, (potions, wands, scrolls), at the end of the effect list
ZJCreatureInfo_Private_ShowUsableItems = EEex_Options_Register("ZJCreatureInfo_ShowUsableItems", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Usable Items" }),
}))

-- The wizard / priest spells an enemy has left, in the order its scripts cast them
ZJCreatureInfo_Private_ShowSpellsLeft = EEex_Options_Register("ZJCreatureInfo_ShowSpellsLeft", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Spells Left" }),
}))

-- Each spell / condition line also says what cast it at which caster level, its school and what removes it
ZJCreatureInfo_Private_ShowEffectDetails = EEex_Options_Register("ZJCreatureInfo_ShowEffectDetails", EEex_Options_Option.new({
	["default"]  = 0,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Effect Details" }),
}))

-- The conditions the creature is immune to, after its resistances in the effect list: 0 = Off, 1 = only the
-- immunities, 2 = also the conditions it isn't immune to
ZJCreatureInfo_Private_ShowImmunities = EEex_Options_Register("ZJCreatureInfo_ShowImmunities", EEex_Options_Option.new({
	["default"]  = 1,
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 2 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Immunities" }),
}))

-- The popup with a party member's effects, (with their details), over its portrait and over the status rows of the
-- character record
ZJCreatureInfo_Private_PartyEffects = EEex_Options_Register("ZJCreatureInfo_PartyEffects", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Party Effects" }),
}))

ZJCreatureInfo_Private_ShowRowTimers = EEex_Options_Register("ZJCreatureInfo_ShowRowTimers", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Row Timers" }),
}))

-- The right panel's last column: how far every listed creature is from the target, and how far it can attack it from
ZJCreatureInfo_Private_ShowDistance = EEex_Options_Register("ZJCreatureInfo_ShowDistance", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Distance" }),
}))

-- 1 = Include the party's summons and other allies, 0 = Only the party members, (companions)
ZJCreatureInfo_Private_ShowAllies = EEex_Options_Register("ZJCreatureInfo_ShowAllies", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Show Allies" }),
}))

-- The most creatures listed in the popup: [option value] = the limit, option value 0 is Off, (no limit)
ZJCreatureInfo_Private_MaxRowsChoices = { 6, 10, 15, 20 } -- 6 = a full party
ZJCreatureInfo_Private_MaxRows = EEex_Options_Register("ZJCreatureInfo_MaxRows", EEex_Options_Option.new({
	["default"]  = 0,
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = #ZJCreatureInfo_Private_MaxRowsChoices }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Creature Info Module: Max Creatures" }),
}))

-- A button showing "Off" or the limit, clicking it steps Off, 6, 10, 15, 20, and back to Off
ZJCreatureInfo_MaxRowsWidget = {}
ZJCreatureInfo_MaxRowsWidget.__index = ZJCreatureInfo_MaxRowsWidget
setmetatable(ZJCreatureInfo_MaxRowsWidget, ZJBarColors_CycleWidget)

ZJCreatureInfo_MaxRowsWidget.new = function(o)
	if o == nil then o = {} end
	setmetatable(o, ZJCreatureInfo_MaxRowsWidget)
	o:_init()
	return o
end

function ZJCreatureInfo_MaxRowsWidget:_getCount()
	return #ZJCreatureInfo_Private_MaxRowsChoices
end

function ZJCreatureInfo_MaxRowsWidget:_getText(value)
	local maxRows = ZJCreatureInfo_Private_MaxRowsChoices[value]
	return maxRows and tostring(maxRows) or getUiString(ZJBarColors_OffName)
end

function ZJCreatureInfo_MaxRowsWidget:_getColor(value)
	return EEex_Options_Private_GetFontStyleColor(styles["EEex_Options_Normal"])
end

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_CreatureInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_CompactForAllies",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_CompactForAllies",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_CompactForAllies_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowAllies",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowAllies",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowAllies_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_MaxRows",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_MaxRows",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_MaxRows_Description",
			["widget"]      = ZJCreatureInfo_MaxRowsWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_HitDisplayType",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Description",
			["widget"]      = ZJBarColors_NamesWidget.new({ ["names"] = {
				[0] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Roll",
				[1] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Percentage",
				[2] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Both",
			} }),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ResistanceColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ResistanceColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ResistanceColor_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ImmunityColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ImmunityColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ImmunityColor_Description",
			["widget"]      = ZJBarColors_CycleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowSpellEffects",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellEffects",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellEffects_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowImmunities",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Description",
			["widget"]      = ZJBarColors_NamesWidget.new({ ["names"] = {
				[0] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Off",
				[1] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Immune",
				[2] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Both",
			} }),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowSpellsLeft",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellsLeft",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellsLeft_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowUsableItems",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowUsableItems",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowUsableItems_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowEffectDetails",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowEffectDetails",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowEffectDetails_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_PartyEffects",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_PartyEffects",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_PartyEffects_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowDistance",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowDistance",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowDistance_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowRange",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Description",
			["widget"]      = ZJCreatureInfo_ShowRangeWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJCreatureInfo_ShowRowTimers",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRowTimers",
			["description"] = "ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRowTimers_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
	},
} end)

-------------
-- Globals --
-------------

ZJCreatureInfo_Private_CombatantSearchRange = 896 -- Twice a sprite's default visual range
ZJCreatureInfo_Private_GoodCutoff = 30 -- EA.IDS, everything up to this value is on the party's side
ZJCreatureInfo_Private_EvilCutoff = 200 -- EA.IDS, everything from this value is hostile
ZJCreatureInfo_Private_ObjectTypes = {} -- [script object string] = CAIObjectType
ZJCreatureInfo_Private_CurrentTargetID = -1
ZJCreatureInfo_Private_Enabled = false
ZJCreatureInfo_Private_LastTargetID = -1
ZJCreatureInfo_Private_OpenDelayTarget = -1

-------------
-- General --
-------------

-- @bubb_doc { ZJCreatureInfo_SetEnabled }
--
-- @summary: Temporarily changes the enable state of the creature info popup.
--
-- @note: To persist this change, instead modify the ``ZJCreatureInfo_Enable`` option.
--
-- @param { enabled / type=boolean }: The enable / disable state to set.

function ZJCreatureInfo_SetEnabled(enabled)
	ZJCreatureInfo_Private_Enabled = enabled
	if not enabled then ZJCreatureInfo_Private_Menu_SetOpen(false) end
end

-- Whether `sprite` is a party member, (has a portrait), as opposed to a summon or other ally
function ZJCreatureInfo_Private_IsPartyMember(sprite)
	return EEex_Sprite_GetPortraitIndex(sprite) ~= -1
end

-- Whether `sprite` is neutral, (EA.IDS: above GOODCUTOFF and below EVILCUTOFF)
function ZJCreatureInfo_Private_IsNeutral(sprite)
	local ea = sprite.m_typeAI.m_EnemyAlly
	return ea > ZJCreatureInfo_Private_GoodCutoff and ea < ZJCreatureInfo_Private_EvilCutoff
end

-- Whether the popup may open over `targetSprite`, (`compact` = the target is on the party's side). Over a neutral it
-- only opens with the attack cursor.
function ZJCreatureInfo_Private_IsPopupAllowed(compact, targetSprite, attackCursor)
	if not compact then
		return attackCursor or not ZJCreatureInfo_Private_IsNeutral(targetSprite)
	end
	return ZJCreatureInfo_Private_CompactForAllies:get() ~= 0
		and (ZJCreatureInfo_Private_ShowAllies:get() ~= 0 or ZJCreatureInfo_Private_IsPartyMember(targetSprite))
end

----------
-- Misc --
----------

function ZJCreatureInfo_Private_GetCursorRenderData()

	local vidMode = EngineGlobals.g_pBaldurChitin.cVideo.pCurrentMode
	local cursorCell = vidMode.pPointerVidCell
	if cursorCell == nil then return end

	local centerX, centerY = cursorCell:GetCurrentCenterPoint()
	local w, h = cursorCell:GetCurrentFrameSize()
	return EEex_Menu_ScaleX(centerX), EEex_Menu_ScaleY(centerY), EEex_Menu_ScaleX(w), EEex_Menu_ScaleY(h)
end

function ZJCreatureInfo_Private_GetSelectedSprites(targetSprite)

	local selectedSprites = {}
	local addedIDs = {}
	local showAllies = ZJCreatureInfo_Private_ShowAllies:get() ~= 0

	local add = function(sprite)
		if sprite == nil or EEex_UDEqual(sprite, targetSprite) then return end
		-- With "Show Allies" off, selected summons are left out too
		if not showAllies and not ZJCreatureInfo_Private_IsPartyMember(sprite) then return end
		local id = sprite.m_id
		if addedIDs[id] then return end
		addedIDs[id] = true
		table.insert(selectedSprites, sprite)
	end

	EEex_Sprite_IterateSelected(function(sprite)
		add(sprite)
	end)

	-- Always include party members that are attacking the target, or are being attacked by it, even if they aren't selected
	for portraitIndex = 0, 5 do
		local sprite = EEex_Sprite_GetInPortrait(portraitIndex)
		if EEex_GameObject_IsSprite(sprite)
			and (ZJCreatureInfo_Private_IsEngaging(sprite, targetSprite) or ZJCreatureInfo_Private_IsEngaging(targetSprite, sprite))
		then
			add(sprite)
		end
	end

	-- The same goes for the party's summons and other allies near the target
	if showAllies then
		ZJCreatureInfo_Private_IterateCombatants(targetSprite, "[GOODCUTOFF]", add)
	end

	EEex_Utility_AlphanumericSortTable(selectedSprites, function(sprite)
		return sprite:getName()
	end)

	return selectedSprites
end

-- Calls `func` for every creature near `targetSprite` that matches `objectTypeString`, (as per a script object),
-- and is attacking `targetSprite` or is being attacked by it
function ZJCreatureInfo_Private_IterateCombatants(targetSprite, objectTypeString, func)

	local objectType = ZJCreatureInfo_Private_ObjectTypes[objectTypeString]
	if objectType == nil then
		-- Kept for the lifetime of the Lua state so the string isn't parsed every tick
		objectType = EEex_Object_ParseString(objectTypeString)
		ZJCreatureInfo_Private_ObjectTypes[objectTypeString] = objectType
	end

	targetSprite:forAllOfTypeInRange(objectType, ZJCreatureInfo_Private_CombatantSearchRange, function(sprite)
		if EEex_GameObject_IsSprite(sprite)
			and not EEex_UDEqual(sprite, targetSprite)
			and (ZJCreatureInfo_Private_IsEngaging(sprite, targetSprite) or ZJCreatureInfo_Private_IsEngaging(targetSprite, sprite))
		then
			func(sprite)
		end
	end, 0) -- 0 = Don't require line of sight from the target
end

-- Returns every creature that `targetSprite` is attacking or is being attacked by
function ZJCreatureInfo_Private_GetCombatants(targetSprite)

	local combatants = {}

	ZJCreatureInfo_Private_IterateCombatants(targetSprite, "[ANYONE]", function(sprite)
		table.insert(combatants, sprite)
	end)

	EEex_Utility_AlphanumericSortTable(combatants, function(sprite)
		return sprite:getName()
	end)

	return combatants
end

-- The compact popup is used for the party and its summons / allies. Instead of the selected party members,
-- it lists the creatures the target is fighting.
function ZJCreatureInfo_Private_IsCompactTarget(targetSprite)
	return targetSprite.m_typeAI.m_EnemyAlly <= ZJCreatureInfo_Private_GoodCutoff
end

-- With the "Max Creatures" option set, keeps that many of `sprites`: the ones closest to `targetSprite`,
-- still in alphabetical order
function ZJCreatureInfo_Private_LimitRowSprites(sprites, targetSprite)

	local maxRows = ZJCreatureInfo_Private_MaxRowsChoices[ZJCreatureInfo_Private_MaxRows:get()]
	if maxRows == nil or #sprites <= maxRows then return sprites end

	local targetPos = targetSprite.m_pos
	local targetX, targetY = targetPos.x, targetPos.y
	local distances = {}
	for _, sprite in ipairs(sprites) do
		local pos = sprite.m_pos
		local dx, dy = pos.x - targetX, pos.y - targetY
		distances[sprite.m_id] = dx * dx + dy * dy
	end

	local byDistance = {}
	for i, sprite in ipairs(sprites) do byDistance[i] = sprite end
	table.sort(byDistance, function(a, b) return distances[a.m_id] < distances[b.m_id] end)

	local kept = {}
	for i = 1, maxRows do kept[byDistance[i].m_id] = true end

	local limited = {}
	for _, sprite in ipairs(sprites) do
		if kept[sprite.m_id] then table.insert(limited, sprite) end
	end
	return limited
end

-- Without the attack cursor the full popup leaves out its rows, (the hit chances): only its headers. Returns the rows
-- of `selectedSprites` that are shown.
function ZJCreatureInfo_Private_GetShownRowSprites(selectedSprites, compact, attackCursor)
	if compact or attackCursor then return selectedSprites end
	return {}
end

-- Returns the sprites to list for `targetSprite`, and whether the compact popup should be used
-- `attackCursor`: the cursor is an attack cursor, the full popup is used then, (the selected creatures attacking an ally)
function ZJCreatureInfo_Private_GetRowSprites(targetSprite, attackCursor)
	if not attackCursor and ZJCreatureInfo_Private_IsCompactTarget(targetSprite) then
		return ZJCreatureInfo_Private_LimitRowSprites(ZJCreatureInfo_Private_GetCombatants(targetSprite), targetSprite), true
	end
	return ZJCreatureInfo_Private_LimitRowSprites(ZJCreatureInfo_Private_GetSelectedSprites(targetSprite), targetSprite), false
end

-- Returns the range field, (0x0E), of an item ability
function ZJCreatureInfo_Private_GetAbilityRange(ability)
	return EEex_ReadU16(EEex_UDToPtr(ability) + 0x0E)
end

-- Returns how far `sprite` is from `targetSprite`, how far away it can attack it with its selected weapon from, and its
-- sight when that is shorter than the weapon's reach, (the reach is cut down to it then); or nil.
--
-- This follows CGameSprite::Attack(): it swings once CAIUtil::CountSquares() between the two, (the larger of the
-- horizontal distance in squares of 16 pixels and the vertical one in squares of 12), is at most the range of the
-- weapon's ability, (or of its launcher, if that is longer), plus (personal space - 1) / 2 of both. Until then it walks.
-- An attacker has to see its target too, (as with spells, see Casting Info's ZJCastingInfo_Private_DescribeDistance()).
function ZJCreatureInfo_Private_GetAttackReach(sprite, targetSprite)

	local range = ZJCreatureInfo_Private_GetWeaponRange(sprite)
	if range == nil then return nil end

	local reach = range + math.floor((sprite:getPersonalSpace() - 1) / 2) + math.floor((targetSprite:getPersonalSpace() - 1) / 2)

	local pos, targetPos = sprite.m_pos, targetSprite.m_pos
	local distance = math.max(
		math.abs(math.floor(pos.x / 16) - math.floor(targetPos.x / 16)),
		math.abs(math.floor(pos.y / 12) - math.floor(targetPos.y / 12)))

	local sight = ZJCreatureInfo_Private_GetSightSquares(sprite)
	return distance, reach, sight < reach and sight or nil
end

-- How far `sprite` sees, in the squares of CAIUtil::CountSquares()
function ZJCreatureInfo_Private_GetSightSquares(sprite)
	local ok, visualRange = pcall(function() return sprite:getActiveStats().m_nVisualRange end)
	if not ok or visualRange == nil or visualRange <= 0 then visualRange = 14 end
	return visualRange * 2
end

-- Returns the range of the selected weapon of `sprite`, (its ability's, or its launcher's if that is longer), the
-- weapon's item, its selected ability and that ability's number; or nil
function ZJCreatureInfo_Private_GetWeaponRange(sprite)

	local equipment = sprite.m_equipment
	local weapon = equipment.m_items:get(equipment.m_selectedWeapon)
	local weaponRes = weapon and weapon.pRes
	local weaponHeader = weaponRes and weaponRes.pHeader
	local abilityNum = equipment.m_selectedWeaponAbility
	if weaponHeader == nil or abilityNum < 0 or abilityNum >= weaponHeader.abilityCount then return nil end

	local ability = weapon:getAbility(abilityNum)
	if ability == nil then return nil end
	local range = ZJCreatureInfo_Private_GetAbilityRange(ability)

	local launcher = sprite:getLauncher(ability)
	local launcherRes = launcher and launcher.pRes
	local launcherHeader = launcherRes and launcherRes.pHeader
	if launcherHeader ~= nil and launcherHeader.abilityCount > 0 then
		local launcherAbility = launcher:getAbility(0)
		if launcherAbility ~= nil then
			range = math.max(range, ZJCreatureInfo_Private_GetAbilityRange(launcherAbility))
		end
	end

	return range, weapon, ability, abilityNum
end

-- Returns the text of the distance column for `sprite` attacking `targetSprite`: how far it has to walk before it can
-- attack, e.g. "walk 11", or "" if it can attack from where it is
function ZJCreatureInfo_Private_GetAttackReachText(sprite, targetSprite, walkColorStr)

	local ok, distance, reach, sight = pcall(ZJCreatureInfo_Private_GetAttackReach, sprite, targetSprite)
	if not ok or distance == nil then return "" end

	-- It has to see its target too
	if sight ~= nil then reach = sight end

	if distance <= reach then return "" end
	return walkColorStr..string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Walk"], distance - reach)
end

---------------------------
-- 3E-style sneak attack --
---------------------------

-- With the game option "3E Thief Sneak Attack" on, (Baldur.lua: 'Game Options','3E Thief Sneak Attack'), a thief's
-- backstab is replaced by a sneak attack. Read from the 2.6 engine, (CGameSprite::Damage(), CRuleTables::GetSneakAttack()):
--
--   * Every hit with a melee weapon that a single-class thief can use, (ITM "not usable by" bit 22), and that does damage.
--     The attacker doesn't have to be invisible.
--   * Extra damage: N D6, N from SNEAKATT.2DA, (row: the kit, or THIEF without one, column: the class's level; a Stalker
--     uses its ranger level). 0 for every other class.
--   * The party's side, (EA <= GOODCUTOFF), has to attack from behind: the target faces within 2 of its 16 directions of
--     the direction from the attacker to the target. Op303 (ASSASSINATE) with bit 0 or bit 2 drops this. Enemies and
--     neutrals sneak attack from anywhere.
--   * None against a Barbarian, or a target with op292 (immunity to backstab).
--   * The hit also casts BACKSTAB.SPL on the target, at the CRIPPSTR.2DA level + 1, if the game has that spell.
--
-- Tweaks Anthology's "NWN-style Sneak Attack / Crippling Strike" (cdtweaks 6270, needs BACKSTAB.SPL) puts an op402 into
-- BACKSTAB.SPL that calls its Lua: a crippling strike, and at most one sneak attack per round, (a 6 second
-- "gtNWNSneakAttRogueTimer" LOCALS timer; while it runs the target gets op292 for the hit), unless ASSASSINATE is set.

ZJCreatureInfo_Private_SneakAttackTable = nil -- SNEAKATT.2DA, loaded on first use
ZJCreatureInfo_Private_SneakAttackTweak = nil -- true / false: cdtweaks' once-per-round sneak attack is installed, read on first use

-- The class => { the level field its sneak attack uses, the 2DA row without a kit, (nil: only a kit's own row),
-- true if a kit has its own row }. A multiclass has no kit.
ZJCreatureInfo_Private_SneakAttackClasses = {
	[4]  = { "m_nLevel1", "THIEF", true }, -- Thief
	[9]  = { "m_nLevel2", "THIEF"       }, -- Fighter/Thief
	[10] = { "m_nLevel3", "THIEF"       }, -- Fighter/Mage/Thief
	[12] = { "m_nLevel1", nil,     true }, -- Ranger, (Stalker)
	[13] = { "m_nLevel2", "THIEF"       }, -- Mage/Thief
	[15] = { "m_nLevel2", "THIEF"       }, -- Cleric/Thief
}
ZJCreatureInfo_Private_TrueClassKit = 0x4000 -- KITLIST.2DA: TRUECLASS, no kit

-- Returns true if the game option "3E Thief Sneak Attack" is on
function ZJCreatureInfo_Private_IsSneakAttackOn()
	local value = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_options.m_b3ESneakAttack
	return value == 1 or value == true
end

-- Returns true if cdtweaks' sneak attack is installed: BACKSTAB.SPL has an op402 that calls a Lua function of the tweak
function ZJCreatureInfo_Private_HasSneakAttackTweak()

	if ZJCreatureInfo_Private_SneakAttackTweak ~= nil then return ZJCreatureInfo_Private_SneakAttackTweak end
	ZJCreatureInfo_Private_SneakAttackTweak = false

	local header = EEex_Resource_Demand("BACKSTAB", "SPL")
	if header == nil or type(GT_EvalConditional) ~= "table" then return false end

	local headerAddress = EEex_UDToPtr(header)
	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local abilityAddress = headerAddress + EEex_ReadU32(headerAddress + 0x64)
	local count = EEex_ReadU16(abilityAddress + 0x1E)
	local first = EEex_ReadU16(abilityAddress + 0x20)

	for i = first, first + count - 1 do
		local address = effectsAddress + 0x30 * i
		if EEex_ReadU16(address) == 402 then
			local chars = {}
			for j = 0, 7 do
				local byte = EEex_ReadU8(address + 0x14 + j)
				if byte == 0 then break end
				chars[#chars + 1] = string.char(byte)
			end
			if type(_G[table.concat(chars)]) == "function" then
				ZJCreatureInfo_Private_SneakAttackTweak = true
			end
		end
	end

	return ZJCreatureInfo_Private_SneakAttackTweak
end

-- The number of D6 a sneak attack of `sprite` does, (0 if it has none)
function ZJCreatureInfo_Private_GetSneakAttackDice(sprite)

	local classInfo = ZJCreatureInfo_Private_SneakAttackClasses[sprite.m_typeAI.m_Class]
	if classInfo == nil then return 0 end

	local stats = sprite:getActiveStats()
	local row = classInfo[2]
	local kit = stats.m_nKit
	if classInfo[3] and kit ~= 0 and kit ~= ZJCreatureInfo_Private_TrueClassKit then
		row = EEex_Resource_KitIDSToSymbol(kit) or row
	end
	if row == nil then return 0 end

	if ZJCreatureInfo_Private_SneakAttackTable == nil then
		ZJCreatureInfo_Private_SneakAttackTable = EEex_Resource_Load2DA("SNEAKATT")
	end

	-- A level the file doesn't have, (above 40), gives its default, as in the engine
	return tonumber(ZJCreatureInfo_Private_SneakAttackTable:getAtLabels(tostring(stats[classInfo[1]]), row)) or 0
end

-- The direction from `fromPos` to `toPos`, as a sprite's facing: 0 = south, then clockwise on the screen, (4 = west,
-- 8 = north, 12 = east). An approximation of CGameSprite::GetDirection().
function ZJCreatureInfo_Private_GetDirection(fromPos, toPos)
	local atan2 = math.atan2 or math.atan
	local angle = atan2(fromPos.x - toPos.x, toPos.y - fromPos.y)
	return math.floor(angle / (math.pi / 8) + 0.5) % 16
end

-- The sneak attack `sourceSprite`'s hit with `weapon` / `abilityNum` would do to `targetSprite` now, as an extra damage
-- entry, (see ZJCreatureInfo_Private_GetOnHitDamage()), or nil if it wouldn't do one
function ZJCreatureInfo_Private_GetSneakAttackExtra(sourceSprite, targetSprite, weapon, abilityNum)

	if weapon == nil or not ZJCreatureInfo_Private_IsSneakAttackOn() then return nil end

	local weaponHeader = weapon.pRes and weapon.pRes.pHeader
	local ability = weaponHeader and weapon:getAbility(abilityNum)
	if ability == nil or ability.type ~= 1 then return nil end -- Melee only
	if EEex_IsBitSet(weaponHeader.notUsableBy, 22) then return nil end -- Not usable by single-class thieves

	local dice = ZJCreatureInfo_Private_GetSneakAttackDice(sourceSprite)
	if dice <= 0 then return nil end

	local targetStats = targetSprite:getActiveStats()
	if targetStats.m_bImmunityToBackStab ~= 0 then return nil end
	if EEex_Resource_KitIDSToSymbol(targetStats.m_nKit) == "BARBARIAN" then return nil end

	local text = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SneakAttack"]
	local assassinate = sourceSprite:getActiveStats().m_nAssassinate

	if sourceSprite.m_typeAI.m_EnemyAlly <= ZJCreatureInfo_Private_GoodCutoff and EEex_BAnd(assassinate, 0x5) == 0 then
		local diff = (targetSprite.m_nDirection - ZJCreatureInfo_Private_GetDirection(sourceSprite.m_pos, targetSprite.m_pos)) % 16
		if diff > 2 and diff < 14 then
			text = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SneakAttackFromBehind"]
		end
	end

	-- cdtweaks: one per round
	if assassinate == 0 and ZJCreatureInfo_Private_HasSneakAttackTweak() then
		local ok, ready = pcall(GT_EvalConditional["parseConditionalString"], sourceSprite, nil,
			'!GlobalTimerNotExpired("gtNWNSneakAttRogueTimer","LOCALS")')
		if ok and not ready then
			text = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SneakAttackNextRound"]
		end
	end

	return { ["amount"] = string.format("%dD6", dice), ["typeID"] = nil, ["typeName"] = text }
end

function ZJCreatureInfo_Private_GetWeaponHitChance(sourceSprite, targetSprite, leftHand)

	local sourceSpriteEquipment = sourceSprite.m_equipment

	local nSourceSpriteSelectedWeapon
	local nSourceSpriteSelectedWeaponAbility
	local sourceSpriteSelectedWeapon

	if leftHand then
		nSourceSpriteSelectedWeapon = 9
		nSourceSpriteSelectedWeaponAbility = 0
		sourceSpriteSelectedWeapon = sourceSpriteEquipment.m_items:get(nSourceSpriteSelectedWeapon)
	else
		nSourceSpriteSelectedWeapon = sourceSpriteEquipment.m_selectedWeapon
		nSourceSpriteSelectedWeaponAbility = sourceSpriteEquipment.m_selectedWeaponAbility
		sourceSpriteSelectedWeapon = sourceSpriteEquipment.m_items:get(nSourceSpriteSelectedWeapon)
	end

	-- With the "Immunity Color" option Off, an immune target is shown as if it weren't immune
	local isImmune = ZJCreatureInfo_Private_ImmunityColor:get() ~= 0
		and EEex.IsImmuneToWeapon(sourceSprite, targetSprite, nSourceSpriteSelectedWeapon, sourceSpriteSelectedWeapon, nSourceSpriteSelectedWeaponAbility)
	local hitChance, reasoning = EEex.GetWeaponHitChance(sourceSprite, targetSprite, sourceSpriteSelectedWeapon, nSourceSpriteSelectedWeaponAbility, leftHand)

	-- Reading the weapon's damage is cosmetic, never let it take the popup down
	local ok, damageStr, extras, damageType, iconDamageType = pcall(ZJCreatureInfo_Private_GetWeaponDamageString,
		sourceSprite, sourceSpriteSelectedWeapon, nSourceSpriteSelectedWeaponAbility, leftHand)

	if not ok or damageStr == nil then
		return hitChance, isImmune, reasoning, nil, nil
	end

	-- A thief's 3E-style sneak attack, an extra like the weapon's own
	local okSneak, sneakExtra = pcall(ZJCreatureInfo_Private_GetSneakAttackExtra,
		sourceSprite, targetSprite, sourceSpriteSelectedWeapon, nSourceSpriteSelectedWeaponAbility)
	if okSneak and sneakExtra ~= nil then
		table.insert(extras, sneakExtra)
	end

	-- The target's resistance to the weapon's damage type reduces what a hit does, (or increases it, if it is negative).
	-- If the target is immune to the weapon, a hit does nothing at all, the resistance makes no difference then and
	-- "Immune" is shown in its place. With the "Show Resistances" option off, the resistance isn't shown.
	local okResistance, resistance = pcall(ZJCreatureInfo_Private_GetDamageResistance, targetSprite, damageType)
	if isImmune then
		damageStr = string.format("%s %s", damageStr, uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Immune"])
	elseif okResistance and resistance ~= 0 and ZJCreatureInfo_Private_ResistanceColor:get() ~= 0 then
		damageStr = string.format("%s %s", damageStr, ZJCreatureInfo_Private_FormatResistance(resistance))
	end

	-- The icons and the extra damage that go behind the damage
	local okDisplay, handDisplay = pcall(ZJCreatureInfo_Private_GetHandDisplay, iconDamageType, extras, targetSprite)

	return hitChance, isImmune, reasoning, damageStr, okDisplay and handDisplay or nil
end

-- ITM ability damage type => the icon(s) that show it, (ZJCREDMG.BAM: frame = icon * 2 + facing, the icon's shape,
-- tinted by the menu with the color of its option: facing 0 = the target's attacks, 1 = attacks on the target, which
-- face the other way, see ZJCreatureInfo_Private_IconFrame()).
--   0 = sword (slashing), 1 = mace (crushing), 2 = spear (piercing), 3 = bow (missile), 4 = slingshot (sling ammunition), 5 = fist
-- The file also has: 6 = spell, 7 = item
ZJCreatureInfo_Private_DamageTypeIcons = {
	[1] = { 2 },
	[2] = { 1 },
	[3] = { 0 },
	[4] = { 3 },
	[5] = { 5 },
	[6] = { 2, 1 },
	[7] = { 2, 0 },
	[8] = { 1, 0 },
	[9] = { 4 },
}

-- op12 damage type => { the icon of its element, the resistance stat of the target that applies to it }
-- The icon is the frame in ZJCREELM.BAM: 0 = fire, 1 = cold, 2 = electricity, 3 = acid, 4 = magic, 5 = poison, (the
-- middle of the game's Protection From Fire / Cold / Electricity / Acid / Magic / Poison portrait icons)
ZJCreatureInfo_Private_EffectDamageTypeIcons = {
	[0x8]   = { 0, "m_nResistFire" },
	[0x200] = { 0, "m_nResistMagicFire" },
	[0x2]   = { 1, "m_nResistCold" },
	[0x400] = { 1, "m_nResistMagicCold" },
	[0x4]   = { 2, "m_nResistElectricity" },
	[0x1]   = { 3, "m_nResistAcid" },
	[0x40]  = { 4, "m_nResistMagic" },
	[0x20]  = { 5, "m_nResistPoison" },
}

ZJCreatureInfo_Private_MaxHandIcons = 2 -- The menu has this many damage type icons, and this many extra damage icons, per hand

-- Returns what is shown behind a weapon's damage:
--
--   typeIcons  => Array of the icons of its damage type(s), (see ZJCreatureInfo_Private_DamageTypeIcons)
--   extraTexts => The extra damage it applies on a hit, in three parts around the element icons: the first part, the
--                 first icon, the second part, the second icon, the third part. "+1D6 [cold] -50% +poison" is
--                 { "+1D6", "-50% +poison", "" }, ("" for a part that is empty)
--   extraIcons => Array of the icons of the elements of that extra damage, (see ZJCreatureInfo_Private_EffectDamageTypeIcons)
--
-- If `targetSprite` is given, its resistance to an element is shown behind the icon of that element, as its
-- resistance to the weapon's damage type is behind the weapon's damage: "-50%" does half, "+25%" does a quarter more.
function ZJCreatureInfo_Private_GetHandDisplay(damageType, extras, targetSprite)

	local display = {
		["typeIcons"]  = ZJCreatureInfo_Private_DamageTypeIcons[damageType] or {},
		["extraTexts"] = ZJCreatureInfo_Private_NoExtraTexts(),
		["extraIcons"] = {},
	}

	-- With the "Show Resistances" option off, the resistances aren't shown
	local targetStats = targetSprite and ZJCreatureInfo_Private_ResistanceColor:get() ~= 0 and targetSprite:getActiveStats() or nil

	-- The part that text is added to: each icon starts the next one
	local part = 1
	local addText = function(text)
		local current = display.extraTexts[part]
		display.extraTexts[part] = current == "" and text or current.." "..text
	end

	-- The extra damage that has an icon comes first, each amount in front of its icon and the resistance behind it
	for pass = 1, 2 do
		for _, extra in ipairs(extras) do

			local iconInfo = ZJCreatureInfo_Private_EffectDamageTypeIcons[extra.typeID]
			local useIcon = iconInfo ~= nil and #display.extraIcons < ZJCreatureInfo_Private_MaxHandIcons

			if pass == 1 and useIcon then

				addText("+"..extra.amount)
				table.insert(display.extraIcons, iconInfo[1])
				part = part + 1

				local resistance = targetStats and math.min(targetStats[iconInfo[2]], 100) or 0
				if resistance ~= 0 then
					addText(ZJCreatureInfo_Private_FormatResistance(resistance))
				end
				extra.shown = true

			elseif pass == 2 and not extra.shown then
				addText("+"..(extra.amount ~= "" and extra.amount.." " or "")..extra.typeName)
			end
		end
	end

	for _, extra in ipairs(extras) do
		extra.shown = nil
	end

	return display
end

-- The number of parts of the extra damage, (see ZJCreatureInfo_Private_GetHandDisplay())
ZJCreatureInfo_Private_ExtraTextParts = ZJCreatureInfo_Private_MaxHandIcons + 1

-- The extra damage of a hand without any
function ZJCreatureInfo_Private_NoExtraTexts()
	local texts = {}
	for part = 1, ZJCreatureInfo_Private_ExtraTextParts do
		texts[part] = ""
	end
	return texts
end

-- The colors are seen from the player: a resistance that takes damage away is shown in the "Bad Color" on an enemy, in
-- the "Good Color" on the party's side, a negative resistance, (it adds damage), the other way around.
-- The colors depend on the row the text ends up in, (a greyed out row has darker colors), so the text is marked
-- here and colored by ZJCreatureInfo_Private_ColorResistance().
ZJCreatureInfo_Private_ResistanceLessStart = "\1"
ZJCreatureInfo_Private_ResistanceMoreStart = "\3"
ZJCreatureInfo_Private_ResistanceColorEnd  = "\2"

-- Formats what a resistance of `resistance` percent does to damage, e.g. "-50%", or "+25%" for a negative resistance
function ZJCreatureInfo_Private_FormatResistance(resistance)
	local text = string.format("%+d%%", -resistance)
	if resistance > 0 then
		text = ZJCreatureInfo_Private_ResistanceLessStart..text..ZJCreatureInfo_Private_ResistanceColorEnd
	elseif resistance < 0 then
		text = ZJCreatureInfo_Private_ResistanceMoreStart..text..ZJCreatureInfo_Private_ResistanceColorEnd
	end
	return text
end

-- Colors the resistances that ZJCreatureInfo_Private_FormatResistance() marked in `text`:
--   lessColorStr => The color code for the ones that take damage away
--   moreColorStr => The color code for the ones that add damage
--   baseColorStr => The color code of the text around them, ("" if it has the item's own color)
function ZJCreatureInfo_Private_ColorResistance(text, lessColorStr, moreColorStr, baseColorStr)
	text = text:gsub(ZJCreatureInfo_Private_ResistanceLessStart, lessColorStr)
	text = text:gsub(ZJCreatureInfo_Private_ResistanceMoreStart, moreColorStr)
	text = text:gsub(ZJCreatureInfo_Private_ResistanceColorEnd, baseColorStr ~= "" and baseColorStr or "^-")
	return text
end

-- op12 damage types, (the high word of the effect's second parameter)
ZJCreatureInfo_Private_EffectDamageTypeNames = {
	[0x0]   = "crushing",
	[0x1]   = "acid",
	[0x2]   = "cold",
	[0x4]   = "electricity",
	[0x8]   = "fire",
	[0x10]  = "piercing",
	[0x20]  = "poison",
	[0x40]  = "magic",
	[0x80]  = "missile",
	[0x100] = "slashing",
	[0x200] = "magic fire",
	[0x400] = "magic cold",
	[0x800] = "stunning",
}

-- Returns an array of the extra damage the weapon's ability applies to what it hits, each:
--
--   amount   => e.g. "1D6+1", ("" if it has none)
--   typeID   => The op12 damage type, (nil for poison)
--   typeName => e.g. "fire"
--
-- These are effects of the item: saving throws and their chance to apply aren't looked at.
function ZJCreatureInfo_Private_GetOnHitDamage(weaponHeader, ability)

	local extras = {}
	local seen = {}

	local add = function(amount, typeID, typeName)
		local key = amount.." "..typeName
		if not seen[key] then
			seen[key] = true
			table.insert(extras, { ["amount"] = amount, ["typeID"] = typeID, ["typeName"] = typeName })
		end
	end

	local effectsAddress = EEex_UDToPtr(weaponHeader) + weaponHeader.effectsOffset

	for i = ability.startingEffect, ability.startingEffect + ability.effectCount - 1 do

		local effect = EEex_PtrToUD(effectsAddress + Item_effect_st.sizeof * i, "Item_effect_st")
		local opcode = effect.effectID

		if opcode == 12 then -- Damage

			local typeID = EEex_RShift(effect.dwFlags, 16)
			local typeName = ZJCreatureInfo_Private_EffectDamageTypeNames[typeID] or "damage"
			local numDice = effect.numDice
			local diceSize = effect.diceSize
			local amount = effect.effectAmount

			local amountStr = ""
			if numDice > 0 and diceSize > 0 then
				amountStr = string.format("%dD%d", numDice, diceSize)
				if amount ~= 0 then
					amountStr = amountStr..string.format("%+d", amount)
				end
			elseif amount ~= 0 then
				amountStr = string.format("%d", amount)
			end

			add(amountStr, typeID, typeName)

		elseif opcode == 25 then -- Poison
			add("", nil, uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Poison"])
		end
	end

	return extras
end

-- ITM ability damage type => the resistance stat(s) of the target that apply to it. An attack with two damage types
-- uses the one the target resists least.
ZJCreatureInfo_Private_DamageTypeResistances = {
	[1] = { "m_nResistPiercing" },
	[2] = { "m_nResistCrushing" },
	[3] = { "m_nResistSlashing" },
	[4] = { "m_nResistMissile" },
	[5] = { "m_nResistCrushing" },
	[6] = { "m_nResistPiercing", "m_nResistCrushing" },
	[7] = { "m_nResistPiercing", "m_nResistSlashing" },
	[8] = { "m_nResistCrushing", "m_nResistSlashing" },
	[9] = { "m_nResistCrushing" },
}

-- Returns the percentage of a weapon's damage of `damageType` that `targetSprite` resists, (at most 100, can be negative)
function ZJCreatureInfo_Private_GetDamageResistance(targetSprite, damageType)

	local statNames = ZJCreatureInfo_Private_DamageTypeResistances[damageType]
	if statNames == nil then return 0 end

	local stats = targetSprite:getActiveStats()
	local resistance = nil

	for _, statName in ipairs(statNames) do
		local statResistance = stats[statName]
		if resistance == nil or statResistance < resistance then
			resistance = statResistance
		end
	end

	return math.min(resistance or 0, 100)
end

-- Returns the lowest d20 roll that lands the attack, derived from the hit chance, (every face of the die is worth 5%).
-- Returns 21 if no roll can hit, and 1 if every roll hits.
function ZJCreatureInfo_Private_GetMinimumHitRoll(hitChance)
	local hittingFaces = math.floor(hitChance / 5 + 0.5)
	return math.max(1, math.min(21 - hittingFaces, 21))
end

ZJCreatureInfo_Private_StrengthDamageBonusCache = {} -- [STR * 1000 + exceptional STR] = bonus

-- The STRMOD.2DA + STRMODEX.2DA damage bonus of `stats`
function ZJCreatureInfo_Private_GetStrengthDamageBonus(stats)

	local strength = stats.m_nSTR
	local strengthExtra = stats.m_nSTRExtra

	local cacheKey = strength * 1000 + strengthExtra
	local bonus = ZJCreatureInfo_Private_StrengthDamageBonusCache[cacheKey]

	if bonus == nil then
		local ruleTables = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_ruleTables
		bonus = (tonumber(ruleTables.m_tStrengthMod:getAtLabels("DAMAGE", tostring(strength))) or 0)
		      + (tonumber(ruleTables.m_tStrengthModExtra:getAtLabels("DAMAGE", tostring(strengthExtra))) or 0)
		ZJCreatureInfo_Private_StrengthDamageBonusCache[cacheKey] = bonus
	end

	return bonus
end

-- Returns, for the weapon `sprite` attacks with, (nil if the ability doesn't deal damage):
--
--   * The damage it rolls on a hit, e.g. "1D8+4"
--   * The extra damage it applies on a hit, see ZJCreatureInfo_Private_GetOnHitDamage()
--   * The ITM damage type
--   * The ITM damage type to show the icon(s) of, (see below)
--
-- This follows CGameSprite::Damage(), the dice and bonus of the weapon, (and of its launcher), are increased by:
--
--   * The attacker's damage bonus, (op73, etc.)
--
--   * The attacker's bonus for the hand the weapon is in. The engine maintains this, it holds the bonus from the weapon's
--     proficiency, (WSPECIAL.2DA), the weapon style, (STYLBONU.2DA), and the melee / missile / fist damage bonuses.
--
--   * The attacker's strength, if the weapon / launcher asks for it
--
--   * Being berserk
--
-- Not included: Everything that depends on the roll or the target, (critical hits, backstabs, damage bonuses against specific
-- creatures, the target's resistances), and the effects the weapon applies on hit, (e.g. extra elemental damage).
function ZJCreatureInfo_Private_GetWeaponDamageString(sprite, weapon, abilityNum, leftHand)

	if weapon == nil then return nil end

	local weaponRes = weapon.pRes
	local weaponHeader = weaponRes and weaponRes.pHeader
	if weaponHeader == nil or abilityNum < 0 or abilityNum >= weaponHeader.abilityCount then return nil end

	local ability = weapon:getAbility(abilityNum)
	if ability == nil then return nil end

	local diceCount = ability.damageDiceCount
	local diceSize = ability.damageDice
	local bonus = ability.damageDiceBonus

	local hasDice = diceCount > 0 and diceSize > 0
	if not hasDice and bonus == 0 then
		return nil -- Not a damaging ability
	end

	local diceStr = hasDice and string.format("%dD%d", diceCount, diceSize) or nil
	local addStrength = EEex_BAnd(ability.abilityFlags, 0x5) ~= 0 -- BIT0 = strength bonus, BIT2 = strength bonus to damage only

	-- Only the main hand fires a launcher
	if not leftHand then

		local launcher = sprite:getLauncher(ability)
		local launcherRes = launcher and launcher.pRes
		local launcherHeader = launcherRes and launcherRes.pHeader
		local launcherAbility = launcherHeader and launcherHeader.abilityCount > 0 and launcher:getAbility(0) or nil

		if launcherAbility ~= nil then

			bonus = bonus + launcherAbility.damageDiceBonus

			local launcherDiceCount = launcherAbility.damageDiceCount
			local launcherDiceSize = launcherAbility.damageDice

			if launcherDiceCount > 0 and launcherDiceSize > 0 then
				if diceStr == nil then
					diceStr = string.format("%dD%d", launcherDiceCount, launcherDiceSize)
				elseif launcherDiceSize == diceSize then
					diceStr = string.format("%dD%d", diceCount + launcherDiceCount, diceSize)
				else
					diceStr = string.format("%s+%dD%d", diceStr, launcherDiceCount, launcherDiceSize)
				end
			end

			if EEex_BAnd(launcherAbility.abilityFlags, 0x5) ~= 0 then
				addStrength = true
			end
		end
	end

	local stats = sprite:getActiveStats()

	bonus = bonus + stats.m_nDamageBonus + (leftHand and stats.m_DamageBonusLeft or stats.m_DamageBonusRight)

	if addStrength then
		bonus = bonus + ZJCreatureInfo_Private_GetStrengthDamageBonus(stats)
	end

	if EEex_BAnd(stats.m_generalState, 0x2) ~= 0 then -- STATE_BERSERK
		bonus = bonus + 2
	end

	local damageStr

	if diceStr == nil then
		damageStr = tostring(bonus)
	elseif bonus ~= 0 then
		damageStr = diceStr..string.format("%+d", bonus)
	else
		damageStr = diceStr
	end

	local damageType = ability.damageType

	-- Elemental damage, poison, etc. that the weapon applies on a hit. This is an extra, it may not take the damage down with it.
	local okOnHit, extras = pcall(ZJCreatureInfo_Private_GetOnHitDamage, weaponHeader, ability)
	if not okOnHit then
		extras = {}
	end

	-- The game's sling bullets do missile damage like arrows, the "blunt missile" type isn't used by its items.
	-- A sling's ammunition is shown with that type's icon anyway, to tell it from a bow's.
	local iconDamageType = damageType
	if damageType == 4 and ability.launcherType == 3 then -- 3 = Sling
		iconDamageType = 9
	end

	return damageStr, extras, damageType, iconDamageType
end

-- Attack(), GroupAttack(), AttackNoSound(), AttackOneRound(), AttackReevaluate()
ZJCreatureInfo_Private_AttackActions = {
	[  3] = true,
	[ 94] = true,
	[ 98] = true,
	[105] = true,
	[134] = true,
}

-- Returns true if `attackerSprite` is currently executing an attack action against `targetSprite`
function ZJCreatureInfo_Private_IsAttacking(attackerSprite, targetSprite)

	local curAction = attackerSprite.m_curAction
	if not ZJCreatureInfo_Private_AttackActions[curAction.m_actionID] then return false end

	local acteeId = curAction.m_acteeID.m_Instance
	if acteeId == nil or acteeId <= 0 then
		-- The action's object hasn't been resolved to an instance, fall back to the sprite's attack target
		acteeId = attackerSprite.m_targetId
	end

	return acteeId == targetSprite.m_id
end

-- Spell(), UseItem(), ForceSpell(), SpellNoDec(), ForceSpellRange(), (and their RES / slot variants)
ZJCreatureInfo_Private_TargetedCastActions = {
	[ 31] = true,
	[ 34] = true,
	[113] = true,
	[191] = true,
	[318] = true,
}

-- SpellPoint(), ForceSpellPoint(), SpellPointNoDec(), ForceSpellPointRange(), (and their RES variants)
ZJCreatureInfo_Private_PointCastActions = {
	[ 95] = true,
	[114] = true,
	[192] = true,
	[319] = true,
}

-- The spell action ends before the caster's spell cooldown does, so the creature a sprite cast at is remembered for
-- as long as that cooldown runs.
ZJCreatureInfo_Private_CastTargets = {} -- [caster id] = target id, emptied when the popup closes

-- Returns true if `casterSprite` is casting a spell / using an item on `targetSprite`, or is still in the
-- cooldown of having done so
function ZJCreatureInfo_Private_IsCastingAt(casterSprite, targetSprite)

	local casterId = casterSprite.m_id
	local curAction = casterSprite.m_curAction
	local actionID = curAction.m_actionID
	-- A queued spell that waits for the cooldown of the earlier one doesn't count yet, that cooldown still belongs to
	-- the earlier spell's target
	local begun = casterSprite:zjHasCastBegun()

	if begun and ZJCreatureInfo_Private_TargetedCastActions[actionID] then
		ZJCreatureInfo_Private_CastTargets[casterId] = curAction.m_acteeID.m_Instance
	elseif (begun and ZJCreatureInfo_Private_PointCastActions[actionID]) or casterSprite:getCastTimerPercentage() <= 0 then
		ZJCreatureInfo_Private_CastTargets[casterId] = nil
	end

	return ZJCreatureInfo_Private_CastTargets[casterId] == targetSprite.m_id
end

-- UseItem(), UseItemPoint()
ZJCreatureInfo_Private_ItemActions = {
	[ 34] = true,
	[ 97] = true,
}

-- Returns what `sprite` is doing: 1 = attacking, 2 = casting a spell, 3 = using an item, false = something else
function ZJCreatureInfo_Private_GetActionIcon(sprite)
	local actionID = sprite.m_curAction.m_actionID
	if ZJCreatureInfo_Private_AttackActions[actionID] then return 1 end
	-- Don't give away the spell / item a creature queued until the round it is used in begins
	if not sprite:zjHasCastBegun() then return false end
	if ZJCreatureInfo_Private_ItemActions[actionID] then return 3 end
	if ZJCreatureInfo_Private_TargetedCastActions[actionID] or ZJCreatureInfo_Private_PointCastActions[actionID] then return 2 end
	return false
end

-- SPELL.IDS prefixes, [spell id / 1000]
ZJCreatureInfo_Private_SpellIDPrefixes = { [1] = "SPPR", [2] = "SPWI", [3] = "SPIN", [4] = "SPCL" }

-- Reading a name demands the spell / item, so it is kept for as long as the sprite executes the same action
ZJCreatureInfo_Private_ActionNameCaches = {} -- [sprite id] = { key, name }, emptied when the popup closes

-- Returns the first of the given strrefs that has text
function ZJCreatureInfo_Private_FetchName(...)
	for _, strref in ipairs({...}) do
		if strref >= 0 and strref < 0x7FFFFFFF then
			local name = Infinity_FetchString(strref)
			if name ~= nil and name ~= "" then return name end
		end
	end
	return nil
end

function ZJCreatureInfo_Private_ReadActionName(sprite)

	local curAction = sprite.m_curAction
	local actionID = curAction.m_actionID
	local resref = (curAction.m_string1.m_pchData:get() or ""):upper()
	local specificID = curAction.m_specificID

	local cacheKey = string.format("%d:%s:%d", actionID, resref, specificID)
	local id = sprite.m_id
	local cache = ZJCreatureInfo_Private_ActionNameCaches[id]

	if cache ~= nil and cache.key == cacheKey then
		return cache.name
	end

	cache = { ["key"] = cacheKey }
	ZJCreatureInfo_Private_ActionNameCaches[id] = cache

	if ZJCreatureInfo_Private_ItemActions[actionID] then

		local itemHeader = nil
		local identified = true

		if resref ~= "" then
			itemHeader = EEex_Resource_Demand(resref, "ITM")
		elseif specificID >= 0 and specificID <= 38 then
			-- The item is given by its inventory slot
			local item = sprite.m_equipment.m_items:get(specificID)
			if item ~= nil then
				itemHeader = EEex_Resource_Demand(item.cResRef:get():upper(), "ITM") -- (pRes.pHeader is stale while the file isn't loaded)
				identified = EEex_IsBitSet(item.m_flags, 0)
			end
		end

		if itemHeader ~= nil then
			if identified then
				cache.name = ZJCreatureInfo_Private_FetchName(itemHeader.identifiedName, itemHeader.genericName)
			else
				cache.name = ZJCreatureInfo_Private_FetchName(itemHeader.genericName)
			end
		end
	else
		if resref == "" then
			-- The spell is given by its SPELL.IDS value
			local prefix = ZJCreatureInfo_Private_SpellIDPrefixes[math.floor(specificID / 1000)]
			if prefix ~= nil then
				resref = string.format("%s%03d", prefix, specificID % 1000)
			end
		end

		if resref ~= "" then
			local spellHeader = EEex_Resource_Demand(resref, "SPL")
			if spellHeader ~= nil then
				cache.name = ZJCreatureInfo_Private_FetchName(spellHeader.genericName)
			end
		end
	end

	-- A spell / item without a name is shown by its resref
	if cache.name == nil and resref ~= "" then
		cache.name = resref
	end

	return cache.name
end

-- Returns the name of the spell `sprite` is casting / the item it is using, or nil if that can't be determined.
-- Only meaningful while ZJCreatureInfo_Private_GetActionIcon() returns 2 or 3 for `sprite`.
function ZJCreatureInfo_Private_GetActionName(sprite)
	-- The name is cosmetic, never let it take the popup down
	local ok, name = pcall(ZJCreatureInfo_Private_ReadActionName, sprite)
	return ok and name or nil
end

-------------------
-- Spells left   --
-------------------

-- The script levels a creature runs on every AI pass, in that order, (SCRLEV.IDS): override, area, specifics, class,
-- race, general, default. The engine runs the first block whose conditions hold, so the spell that an earlier block
-- casts is the one the creature goes for first when it can.
ZJCreatureInfo_Private_ScriptLevels = { 0, 1, 2, 4, 5, 6, 7 }

-- The spell `action` casts, (its resref), or nil if it doesn't cast one. UseItem() uses an item, not a spell.
function ZJCreatureInfo_Private_GetActionSpellResref(action)

	local actionID = action.m_actionID
	if ZJCreatureInfo_Private_ItemActions[actionID] then return nil end
	if not ZJCreatureInfo_Private_TargetedCastActions[actionID] and not ZJCreatureInfo_Private_PointCastActions[actionID] then
		return nil
	end

	-- SpellRES() gives the resref, Spell() its SPELL.IDS value
	local resref = (action.m_string1.m_pchData:get() or ""):upper()
	if resref == "" then
		local specificID = action.m_specificID
		local prefix = ZJCreatureInfo_Private_SpellIDPrefixes[math.floor(specificID / 1000)]
		if prefix ~= nil then
			resref = string.format("%s%03d", prefix, specificID % 1000)
		end
	end
	return resref ~= "" and resref or nil
end

-- The item `action` uses: its resref, or nil and the inventory slot it names, (UseItem() with a slot number), or nil
-- if it doesn't use an item.
function ZJCreatureInfo_Private_GetActionItem(action)
	if not ZJCreatureInfo_Private_ItemActions[action.m_actionID] then return nil end
	local resref = (action.m_string1.m_pchData:get() or ""):upper()
	if resref ~= "" then return resref end
	local specificID = action.m_specificID
	if specificID >= 0 and specificID < ZJCreatureInfo_Private_InventorySlotCount then return nil, specificID end
	return nil
end

-- Where spells and items come in a creature's scripts, by the block that first casts / uses them:
--     spells    => [spell resref] = position
--     items     => [item resref] = position
--     itemSlots => [inventory slot] = position, the items a script names by their slot
-- Kept for the whole session per combination of scripts, ["<resref of each script level>"] = orders. A script
-- doesn't change, a creature that gets another one has another combination.
ZJCreatureInfo_Private_ScriptOrders = {}

function ZJCreatureInfo_Private_GetScriptOrders(sprite)

	local scripts = {}
	local resrefs = {}
	for _, level in ipairs(ZJCreatureInfo_Private_ScriptLevels) do
		local script = EEex_AIBase_GetScriptLevel(sprite, level)
		if script ~= nil then
			table.insert(scripts, script)
			table.insert(resrefs, script.cResRef:get())
		else
			table.insert(resrefs, "")
		end
	end

	local cacheKey = table.concat(resrefs, ",")
	local orders = ZJCreatureInfo_Private_ScriptOrders[cacheKey]
	if orders ~= nil then return orders end

	orders = { ["spells"] = {}, ["items"] = {}, ["itemSlots"] = {} }
	local position = 0
	local add = function(order, key)
		if order[key] == nil then
			position = position + 1
			order[key] = position
		end
	end

	for _, script in ipairs(scripts) do
		EEex_Utility_IterateCPtrList(script.m_caList, function(conditionResponse)
			EEex_Utility_IterateCPtrList(conditionResponse.m_responseSet.m_responseList, function(response)
				EEex_Utility_IterateCPtrList(response.m_actionList, function(action)
					local spellResref = ZJCreatureInfo_Private_GetActionSpellResref(action)
					if spellResref ~= nil then
						add(orders.spells, spellResref)
					else
						local itemResref, itemSlot = ZJCreatureInfo_Private_GetActionItem(action)
						if itemResref ~= nil then
							add(orders.items, itemResref)
						elseif itemSlot ~= nil then
							add(orders.itemSlots, itemSlot)
						end
					end
				end)
			end)
		end)
	end

	ZJCreatureInfo_Private_ScriptOrders[cacheKey] = orders
	return orders
end

-- The name of spell `resref`, or its resref if it has none: [resref] = name. Kept for the whole session.
ZJCreatureInfo_Private_SpellNames = {}

function ZJCreatureInfo_Private_GetSpellName(resref)
	local name = ZJCreatureInfo_Private_SpellNames[resref]
	if name == nil then
		local spellHeader = EEex_Resource_Demand(resref, "SPL")
		name = spellHeader ~= nil and ZJCreatureInfo_Private_FetchName(spellHeader.genericName) or resref
		ZJCreatureInfo_Private_SpellNames[resref] = name
	end
	return name
end

-- The wizard and priest spells `sprite` has memorized and not cast yet, in the order its scripts cast them.
-- Returns:
--     spells    => Array of { resref, name, level, count, position }, position = nil for a spell no script casts.
--                  Those come last, from the highest level down.
--     memorized => How many spells it had memorized in all, cast or not, (0: it isn't a caster)
-- CCreatureFileMemorizedSpell: the resref at 0x0, the flags at 0x8, (bit 0: not cast yet).
function ZJCreatureInfo_Private_GetSpellsLeft(sprite)

	local spells = {}
	local byResref = {}
	local memorized = 0

	for _, kind in ipairs({ { sprite.m_memorizedSpellsMage, 9 }, { sprite.m_memorizedSpellsPriest, 7 } }) do
		for level = 1, kind[2] do
			EEex_Utility_IterateCPtrList(ZJSpellParty_Private_GetArrayEntry(kind[1], level - 1), function(data)
				local address = EEex_UDToPtr(data)
				memorized = memorized + 1
				if EEex_BAnd(EEex_ReadU16(address + 0x8), 1) ~= 0 then
					local resref = ZJSpellParty_Private_ReadResref(address)
					local spell = byResref[resref]
					if spell == nil then
						spell = { ["resref"] = resref, ["level"] = level, ["count"] = 0 }
						byResref[resref] = spell
						table.insert(spells, spell)
					end
					spell.count = spell.count + 1
				end
			end)
		end
	end

	if #spells == 0 then return spells, memorized end

	local order = ZJCreatureInfo_Private_GetScriptOrders(sprite).spells
	for _, spell in ipairs(spells) do
		spell.position = order[spell.resref]
		spell.name = ZJCreatureInfo_Private_GetSpellName(spell.resref)
	end

	table.sort(spells, function(a, b)
		if a.position ~= nil and b.position ~= nil then return a.position < b.position end
		if a.position ~= nil or b.position ~= nil then return a.position ~= nil end
		if a.level ~= b.level then return a.level > b.level end
		return a.name < b.name
	end)

	return spells, memorized
end

-- The lines that list the spells `sprite` has left, (see ZJCreatureInfo_Private_GetSpellsLeft()), or an empty array
-- if it isn't a caster. Array of { text, indented }, a heading isn't indented:
--     "Spells left, most likely first:", "Magic Missile x2", "Web", ..., (dim:) "Not cast by its scripts:", "Sleep"
--     "Spells left: none", once it has cast them all
function ZJCreatureInfo_Private_GetSpellsLeftLines(sprite)

	local spells, memorized = ZJCreatureInfo_Private_GetSpellsLeft(sprite)
	if memorized == 0 then return {} end

	if #spells == 0 then
		return { { uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_NoSpellsLeft"], false } }
	end

	local lines = {}
	local scriptedHeadingAdded = false
	local unscriptedHeadingAdded = false

	for _, spell in ipairs(spells) do
		local text = spell.name
		if spell.count > 1 then
			text = text..string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SpellCount"], spell.count)
		end
		if spell.position ~= nil then
			if not scriptedHeadingAdded then
				scriptedHeadingAdded = true
				table.insert(lines, { uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SpellsLeft"], false })
			end
		else
			if not unscriptedHeadingAdded then
				unscriptedHeadingAdded = true
				table.insert(lines, { ZJSpellParty_DimColorStr..uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SpellsUnscripted"]..ZJSpellParty_ColorEndStr, false })
			end
			text = ZJSpellParty_DimColorStr..text..ZJSpellParty_ColorEndStr
		end
		table.insert(lines, { text, true })
	end

	return lines
end

-- Reading an area demands the spell / item, so it is kept for as long as the sprite executes the same action
ZJCreatureInfo_Private_ActionAreaCaches = {} -- [sprite id] = { key, area }, emptied when the popup closes

-- Returns the area, (see ZJArea.lua), of the spell `sprite` is casting / the item it is using, false if it has none,
-- or nil if that can't be determined.
function ZJCreatureInfo_Private_ReadActionArea(sprite)

	local curAction = sprite.m_curAction
	local actionID = curAction.m_actionID
	local resref = (curAction.m_string1.m_pchData:get() or ""):upper()
	local specificID = curAction.m_specificID
	local specificID2 = curAction.m_specificID2

	local cacheKey = string.format("%d:%s:%d:%d", actionID, resref, specificID, specificID2)
	local id = sprite.m_id
	local cache = ZJCreatureInfo_Private_ActionAreaCaches[id]

	if cache ~= nil and cache.key == cacheKey then
		return cache.area
	end

	cache = { ["key"] = cacheKey }
	ZJCreatureInfo_Private_ActionAreaCaches[id] = cache

	local missileType = nil
	local header, ability = nil, nil

	if actionID == 97 or actionID == 34 then -- UseItemPoint(), UseItem()

		local itemHeader = nil
		local abilityNum = specificID

		if resref ~= "" then
			itemHeader = EEex_Resource_Demand(resref, "ITM")
		elseif specificID >= 0 and specificID <= 38 then
			-- The item is given by its inventory slot, followed by the ability
			local item = sprite.m_equipment.m_items:get(specificID)
			if item ~= nil then
				itemHeader = EEex_Resource_Demand(item.cResRef:get():upper(), "ITM") -- (pRes.pHeader is stale while the file isn't loaded)
			end
			abilityNum = specificID2
		end

		if itemHeader ~= nil and abilityNum >= 0 and abilityNum < itemHeader.abilityCount then
			header = itemHeader
			ability = EEex_PtrToUD(
				EEex_UDToPtr(itemHeader) + itemHeader.abilityOffset + Item_ability_st.sizeof * abilityNum, "Item_ability_st")
			missileType = ability.missileType
		end
	else
		if resref == "" then
			-- The spell is given by its SPELL.IDS value
			local prefix = ZJCreatureInfo_Private_SpellIDPrefixes[math.floor(specificID / 1000)]
			if prefix ~= nil then
				resref = string.format("%s%03d", prefix, specificID % 1000)
			end
		end

		if resref ~= "" then
			local spellHeader = EEex_Resource_Demand(resref, "SPL")
			if spellHeader ~= nil then
				ability = spellHeader:getAbilityForLevel(sprite:getCasterLevelForSpell(resref, true))
				if ability ~= nil then
					header = spellHeader
					missileType = ability.missileType
				end
			end
		end
	end

	if missileType ~= nil then
		-- The ability's range field, (0x0E in both SPL and ITM abilities), for ZJCreatureInfo_Private_GetCastReachText()
		cache.range = EEex_ReadU16(EEex_UDToPtr(ability) + 0x0E)
		cache.area = ZJArea_ReadAbilityArea(EEex_UDToPtr(header), EEex_UDToPtr(ability), missileType)
	end

	return cache.area
end

-- Returns the range of the spell `sprite` is casting / the item it is using, (search map squares of 16 pixels), or nil
-- if that can't be determined
function ZJCreatureInfo_Private_GetActionRange(sprite)
	ZJCreatureInfo_Private_ReadActionArea(sprite)
	local cache = ZJCreatureInfo_Private_ActionAreaCaches[sprite.m_id]
	return cache and cache.range or nil
end

-- Returns the text of the distance column for `sprite` casting a spell / using an item: how far it has to walk before
-- it can cast, e.g. "walk 11", or "" if it can cast from where it is. It is measured to what the spell is aimed at,
-- (a creature, or a point), the way Casting Info's "Show Distance" measures it, (ZJCastingInfo_Private_GetCastReach()):
-- in the squares of CAIUtil::CountSquares(), against the range plus (personal space - 1) / 2 of the caster and of a
-- targeted creature, cut down to the caster's sight.
function ZJCreatureInfo_Private_GetCastReachText(sprite, walkColorStr)

	local ok, text = pcall(function()

		local range = ZJCreatureInfo_Private_GetActionRange(sprite)
		if range == nil then return "" end

		local reach = range + math.floor((sprite:getPersonalSpace() - 1) / 2)
		local curAction = sprite.m_curAction
		local aimX, aimY = curAction.m_dest.x, curAction.m_dest.y
		if ZJCreatureInfo_Private_TargetedCastActions[curAction.m_actionID] then
			local target = EEex_GameObject_Get(curAction.m_acteeID.m_Instance)
			if not EEex_GameObject_IsSprite(target) then return "" end
			aimX, aimY = target.m_pos.x, target.m_pos.y
			reach = reach + math.floor((target:getPersonalSpace() - 1) / 2)
		end

		local pos = sprite.m_pos
		local distance = math.max(
			math.abs(math.floor(pos.x / 16) - math.floor(aimX / 16)),
			math.abs(math.floor(pos.y / 12) - math.floor(aimY / 12)))

		reach = math.min(reach, ZJCreatureInfo_Private_GetSightSquares(sprite))
		if distance <= reach then return "" end
		return walkColorStr..string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Walk"], distance - reach)
	end)

	return ok and text or ""
end

-- Returns true if `casterSprite` is currently executing a spell / item action that is aimed at `targetSprite`, or at a
-- point with `targetSprite` standing in the area the spell / item affects. That is where the creature stands now: it
-- can still walk in or out before the spell lands.
function ZJCreatureInfo_Private_IsCastingSpellAt(casterSprite, targetSprite)

	local curAction = casterSprite.m_curAction
	local actionID = curAction.m_actionID

	-- A queued spell that waits for the cooldown of the earlier one isn't aimed at anything yet
	if not casterSprite:zjHasCastBegun() then return false end

	if ZJCreatureInfo_Private_TargetedCastActions[actionID] then
		return curAction.m_acteeID.m_Instance == targetSprite.m_id
	end

	if not ZJCreatureInfo_Private_PointCastActions[actionID] and actionID ~= 97 then -- UseItemPoint()
		return false
	end

	-- An area that can't be determined counts for everyone, never let it take the popup down
	local ok, area = pcall(ZJCreatureInfo_Private_ReadActionArea, casterSprite)
	if not ok or area == nil then return true end

	-- Nothing lands on a creature, (a summon, a teleport)
	if area == false then return false end

	-- The engine measures distances in pixels, with the vertical axis stretched by 4/3
	local casterPos = casterSprite.m_pos
	local targetPos = targetSprite.m_pos
	local dest = curAction.m_dest

	local aimX = dest.x - casterPos.x
	local aimY = (dest.y - casterPos.y) * 4 / 3
	local aimLength = math.sqrt(aimX * aimX + aimY * aimY)

	-- A cone starts at the caster and points at the destination, everything else is centered on the destination
	local coneSize = area.coneSize
	-- A sub-spell cast on the caster, (Chant), is centered on the caster too
	local isCone = coneSize ~= nil and coneSize > 0 and coneSize < 360 and aimLength > 0
	local origin = (isCone or area.onCaster) and casterPos or dest

	local offsetX = targetPos.x - origin.x
	local offsetY = (targetPos.y - origin.y) * 4 / 3
	local distance = math.sqrt(offsetX * offsetX + offsetY * offsetY)

	if distance > area.range then return false end
	if not isCone or distance == 0 then return true end

	-- Inside the cone if the angle between the aim and the creature is at most half the cone's width
	local cosAngle = (offsetX * aimX + offsetY * aimY) / (distance * aimLength)
	return cosAngle >= math.cos(math.rad(coneSize / 2))
end

-- Returns true if `sprite` is attacking or casting at `targetSprite`
function ZJCreatureInfo_Private_IsEngaging(sprite, targetSprite)
	return ZJCreatureInfo_Private_IsAttacking(sprite, targetSprite) or ZJCreatureInfo_Private_IsCastingAt(sprite, targetSprite)
end

-- The attack roll frames only change when the sprite's attacks per round / weapon speed / animation changes.
-- Reading them takes a hundred engine calls, so the result is kept per sprite and refreshed periodically.
ZJCreatureInfo_Private_AttackRollFramesCaches = {} -- [sprite id] = cache, emptied when the popup closes
ZJCreatureInfo_Private_TargetAttackRollFramesLifetime = 2000 -- Milliseconds
ZJCreatureInfo_Private_MaxTargetAttackMarkers = 5

-- Returns the attack frames [0-99] on which `sprite` makes an attack roll in its current round
function ZJCreatureInfo_Private_GetAttackRollFrames(sprite)

	local curTick = Infinity_GetClockTicks()

	local id = sprite.m_id
	local tableIndex = sprite:zjGetCombatRoundTableIndex()
	local speedFactor = sprite:zjGetAttackSpeedFactor()

	local cache = ZJCreatureInfo_Private_AttackRollFramesCaches[id]
	if cache == nil then
		cache = {}
		ZJCreatureInfo_Private_AttackRollFramesCaches[id] = cache
	end

	if cache.frames == nil
		or cache.tableIndex ~= tableIndex
		or cache.speedFactor ~= speedFactor
		or curTick >= cache.expireTick
	then
		cache.tableIndex = tableIndex
		cache.speedFactor = speedFactor
		cache.expireTick = curTick + ZJCreatureInfo_Private_TargetAttackRollFramesLifetime
		cache.frames = sprite:zjGetAttackRollFrames(tableIndex, speedFactor)

		-- With a half attack, (1/2, 3/2, etc.), the last attack roll in the table is only made every other round
		local lastFrame = cache.frames[#cache.frames]
		if lastFrame and sprite:zjHasHalfAttack() then
			cache.halfIndex = #cache.frames
			cache.halfSwingStartFrame = sprite:zjGetAttackSwingStartFrame(lastFrame, tableIndex, speedFactor)
		else
			cache.halfIndex = nil
			cache.halfSwingStartFrame = nil
		end
	end

	-- Leave out the half attack during the rounds where its swing is cosmetic
	if cache.halfIndex and not sprite:zjIsHalfAttackRealThisRound(cache.halfSwingStartFrame) then
		local frames = {}
		for i, frame in ipairs(cache.frames) do
			if i ~= cache.halfIndex then table.insert(frames, frame) end
		end
		return frames
	end

	return cache.frames
end

-- The bars that can be shown for the target, in the order they are stacked, and how many markers each one has in the menu
ZJCreatureInfo_Private_TargetBarNames = { "Attack", "Cast", "Modal", "Contingency" }
ZJCreatureInfo_Private_TargetBarMaxMarkers = {
	["Attack"]      = ZJCreatureInfo_Private_MaxTargetAttackMarkers,
	["Cast"]        = 1,
	["Modal"]       = 0,
	["Contingency"] = 0,
}

-- The rows of the right panel that can have timer bars at the same time, (the menu has this many sets of bar items)
ZJCreatureInfo_Private_MaxRowBars = 8
ZJCreatureInfo_Private_RowBarNames = { "Attack", "Cast" }

-- Where `sprite` is in its attack round, the ticks are its attack rolls. Returns nil if the sprite isn't attacking,
-- or the attack bar's color is Off.
function ZJCreatureInfo_Private_GetAttackBar(sprite)
	if not ZJBarColors_IsShown("Attack") or not sprite:zjIsAttacking() then return nil end
	return {
		["name"]       = "Attack",
		["percentage"] = sprite:zjGetAttackTimerPercentage(),
		["markers"]    = ZJCreatureInfo_Private_GetAttackRollFrames(sprite),
	}
end

-- The spell / item cooldown of `sprite`, the tick is where the spell being cast is released.
-- Returns nil if the cooldown isn't running, or the cast bar's color is Off.
function ZJCreatureInfo_Private_GetCastBar(sprite)
	if not ZJBarColors_IsShown("Cast") then return nil end
	local percentage = sprite:getCastTimerPercentage()
	if percentage <= 0 then return nil end
	local releaseTimer = sprite:zjGetCastReleaseTimer()
	return {
		["name"]       = "Cast",
		-- The cast bar is (cast timer + 1) / 100 full, see EEex_Sprite_GetCastTimerPercentage()
		["percentage"] = percentage,
		["markers"]    = releaseTimer and { releaseTimer + 1 } or {},
	}
end

-- Returns the attack and cast bars that currently apply to a sprite listed in the right panel, (same format as below)
-- The attack bar is only included if `includeAttack`, (the sprite is attacking the target)
function ZJCreatureInfo_Private_GetRowBars(sprite, includeAttack)
	local bars = {}
	if includeAttack then
		bars[#bars + 1] = ZJCreatureInfo_Private_GetAttackBar(sprite)
	end
	bars[#bars + 1] = ZJCreatureInfo_Private_GetCastBar(sprite)
	return bars
end

-- Returns an array of the timer bars that currently apply to `sprite`:
--   name       => The bar's name in ZJCreatureInfo_Private_TargetBarNames
--   percentage => [0-1], how full the bar is
--   markers    => Array of the points [0-100] along the bar that have a tick
function ZJCreatureInfo_Private_GetTargetBars(sprite)

	local bars = {}

	bars[#bars + 1] = ZJCreatureInfo_Private_GetAttackBar(sprite)
	bars[#bars + 1] = ZJCreatureInfo_Private_GetCastBar(sprite)

	-- The interval of the sprite's modal action
	if ZJBarColors_IsShown("Modal") and sprite:getModalState() ~= 0 then
		table.insert(bars, {
			["name"]       = "Modal",
			["percentage"] = sprite:getModalTimerPercentage(),
			["markers"]    = {},
		})
	end

	-- The interval at which the sprite's contingency conditions are checked
	if ZJBarColors_IsShown("Contingency") and sprite:getActiveStats().m_cContingencyList.m_nCount > 0 then
		table.insert(bars, {
			["name"]       = "Contingency",
			["percentage"] = sprite:getContingencyTimerPercentage(),
			["markers"]    = {},
		})
	end

	return bars
end

-- The name of a spell as the Effect Menu module of EEex shows it, or false if it hides the spell:
-- ["<resref>:<caster level>"] = name / false. Kept for the whole session, a spell's name doesn't change.
ZJCreatureInfo_Private_SpellEffectNames = {}

function ZJCreatureInfo_Private_ReadSpellEffectName(resref, casterLevel)

	local spellHeader = EEex_Resource_Demand(resref, "SPL")
	if spellHeader == nil then return false end

	-- If the caster shouldn't have been able to cast the spell, the first ability is used
	local ability = spellHeader:getAbilityForLevel(casterLevel) or spellHeader:getAbility(0)
	if ability == nil then return false end

	-- A spell without an icon is a behind-the-scenes spell
	if ability.quickSlotIcon:get() == "" then return false end

	local name = Infinity_FetchString(spellHeader.genericName)

	if name == "" then
		-- A sub-spell often has no name of its own, like Chant's SPPR203D that it casts on every creature around.
		-- Its parent spell has the same resref without the letters at the end.
		local parentResref = resref:match("^(.-%d)%a+$")
		if parentResref == nil then return false end

		local parentHeader = EEex_Resource_Demand(parentResref, "SPL")
		if parentHeader == nil then return false end

		name = Infinity_FetchString(parentHeader.genericName)
		if name == "" then return false end
	end

	return name
end

-- Whether the item `resref` is a potion, (ITM category 9): [resref] = true / false
ZJCreatureInfo_Private_PotionResrefs = {}

function ZJCreatureInfo_Private_IsPotion(resref)
	local isPotion = ZJCreatureInfo_Private_PotionResrefs[resref]
	if isPotion == nil then
		local header = EEex_Resource_Demand(resref, "ITM")
		isPotion = header ~= nil and header.itemType == 9
		ZJCreatureInfo_Private_PotionResrefs[resref] = isPotion
	end
	return isPotion
end

-- The name of the potion `resref`, (its identified name, a drunk potion is known), or false if it has none
function ZJCreatureInfo_Private_ReadPotionName(resref)
	local header = EEex_Resource_Demand(resref, "ITM")
	if header == nil then return false end
	local name = Infinity_FetchString(header.identifiedName)
	if name == "" then name = Infinity_FetchString(header.genericName) end
	return name ~= "" and name or false
end

-- The name of portrait icon `icon` as the character record shows it, (STATDESC.2DA), or false if it has none:
-- [icon] = name / false
ZJCreatureInfo_Private_StatusIconNames = {}

function ZJCreatureInfo_Private_GetStatusIconName(icon)
	local name = ZJCreatureInfo_Private_StatusIconNames[icon]
	if name ~= nil then return name end
	name = false
	local ok, strref = pcall(function() return tonumber(EEex_Resource_Load2DA("STATDESC"):getAtPoint(0, icon)) end)
	if ok and strref ~= nil and strref >= 0 then
		local str = Infinity_FetchString(strref)
		if str ~= nil and str ~= "" then name = str end
	end
	ZJCreatureInfo_Private_StatusIconNames[icon] = name
	return name
end

-- The name of the item or spell `resref` that a lasting condition comes from, or false if it isn't worth naming:
-- ["<source type>:<resref>"] = name / false
ZJCreatureInfo_Private_EffectSourceNames = {}

function ZJCreatureInfo_Private_ReadEffectSourceName(resref, sourceType)

	local cacheKey = sourceType..":"..resref
	local name = ZJCreatureInfo_Private_EffectSourceNames[cacheKey]
	if name ~= nil then return name end

	local fetch = function(strref)
		if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
		return Infinity_FetchString(strref) or ""
	end

	local tryItem = function(toLookup)
		local header = EEex_Resource_Demand(toLookup, "ITM")
		if header == nil then return nil end
		-- A creature's built-in conditions come from hidden items it can't drop, (BIT2 = droppable); naming those
		-- would suggest it wears something
		if EEex_BAnd(header.itemFlags, 0x4) == 0 then return "" end
		local itemName = fetch(header.identifiedName)
		if itemName == "" then itemName = fetch(header.genericName) end
		return itemName
	end

	local trySpell = function(toLookup)
		local header = EEex_Resource_Demand(toLookup, "SPL")
		if header == nil then return nil end
		return fetch(header.genericName)
	end

	-- 2 = item
	if sourceType == 2 then
		name = tryItem(resref) or trySpell(resref)
	else
		name = trySpell(resref) or tryItem(resref)
	end

	-- A sub-spell often has no name of its own, its parent spell has the same resref without the letters at the end
	if name == nil or name == "" then
		local parentResref = resref:match("^(.-%d)%a+$")
		if parentResref ~= nil then
			local parentName = trySpell(parentResref)
			if parentName ~= nil and parentName ~= "" then name = parentName end
		end
	end

	if name == nil or name == "" then name = false end
	ZJCreatureInfo_Private_EffectSourceNames[cacheKey] = name
	return name
end

-- Whether the item `resref` is cursed, (ITM flag BIT4): it can't be taken off until Remove Curse. [resref] = true / false
ZJCreatureInfo_Private_CursedItems = {}

function ZJCreatureInfo_Private_IsCursedItem(resref)
	local cursed = ZJCreatureInfo_Private_CursedItems[resref]
	if cursed == nil then
		local header = EEex_Resource_Demand(resref, "ITM")
		cursed = header ~= nil and EEex_BAnd(header.itemFlags, 0x10) ~= 0
		ZJCreatureInfo_Private_CursedItems[resref] = cursed
	end
	return cursed
end

function ZJCreatureInfo_Private_EffectT(key)
	return uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Effect"..key] or key
end

-- The details of a spell or potion that affects a creature, put together from what its effects say, (see
-- ZJCreatureInfo_Private_GetSpellEffectNames()), as "caster level 9, Alteration, dispellable":
--   info   => { casterLevel, school, isSpell, dispellable, undispellable, permanent }
--   hasEnd => Whether the line already shows the time it has left, (then it isn't "permanent")
-- The removal is what the effects' dispel bit, (EFF v2 0x5C BIT0, CGameEffect.m_flags), says: "dispellable" if all of
-- them have it, "partly dispellable" if only some do, "not dispellable" if none does.
function ZJCreatureInfo_Private_DescribeEffectSource(info, hasEnd)
	local T = ZJCreatureInfo_Private_EffectT
	local parts = {}
	-- An item's effects have the item's level, not a caster's
	if info.isSpell and info.casterLevel > 0 then
		table.insert(parts, string.format(T("CasterLevel"), info.casterLevel))
	end
	-- EFF v2 0x4C, the spell's school, (MSCHOOL.2DA: 1 = Abjuration ... 8 = Alteration, 0 = none)
	local school = info.school >= 1 and info.school <= 8 and uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School"..info.school]
	if school then table.insert(parts, school) end
	if info.permanent and not hasEnd then table.insert(parts, T("Permanent")) end
	if info.dispellable and info.undispellable then
		table.insert(parts, T("PartlyDispellable"))
	elseif info.dispellable then
		table.insert(parts, T("Dispellable"))
	else
		table.insert(parts, T("NotDispellable"))
	end
	return table.concat(parts, ", ")
end

-- Returns the names of the spells affecting `sprite`, sorted, with the same spells the Effect Menu module of EEex lists:
-- no item effects, no permanent spells, no spells without an icon. Spells that give stoneskins or mirror images are left
-- out, their count is shown on its own. Unlike the Effect Menu, a drunk potion is listed too, by its name.
--
-- A condition from something that isn't listed, (a creature's or weapon's on-hit effect, a hidden spell), is listed by
-- the name of its portrait icon instead, (op142, "Confused", "Feebleminded"), as the character record shows it.
--
-- After the spells come the lasting conditions: the portrait icons of permanent effects and of equipped items,
-- (an innate ability, a ring's "Free Action"), each with what gives it, "Free Action: Ring of Free Action".
--
-- With `details`, each line also says what its spell's effects say, (ZJCreatureInfo_Private_DescribeEffectSource()):
-- "Haste (0,4): caster level 10, Alteration, dispellable". A condition known by its portrait icon names its source
-- when it has a name, a lasting condition's source says "permanent" for a permanent spell and "cursed, Remove Curse"
-- for a cursed item.
--
-- With `filter`, ({ icon, name }), only the lines of that portrait icon, (or that have that name), are returned,
-- without the resistance lines: what a status row of the character record stands for.
function ZJCreatureInfo_Private_GetSpellEffectNames(sprite, details, filter)

	local names = {}
	local seenResrefs = {}
	local skipResrefs = {}
	local expiries = {}     -- [resref] = latest game time one of the spell's timed effects expires at
	local icons = {}        -- [icon] = { resref = the source, sourceType, expiry = game time it expires at, or false if it has no end }
	local lastingIcons = {} -- Array of { icon, resref, sourceType, equipped, durationType, dispellable }

	-- What the timed effects of each source say, (see ZJCreatureInfo_Private_DescribeEffectSource()):
	--   [resref] = { casterLevel, school, isSpell, dispellable, undispellable, permanent, icons = { [icon] = true } }
	local sourceInfo = {}

	local noteSource = function(effect, resref)
		local info = sourceInfo[resref]
		if info == nil then
			info = {
				["casterLevel"] = 0, ["school"] = 0, ["isSpell"] = effect.m_sourceType ~= 2,
				["dispellable"] = false, ["undispellable"] = false, ["permanent"] = false, ["icons"] = {},
			}
			sourceInfo[resref] = info
		end
		info.casterLevel = math.max(info.casterLevel, effect.m_casterLevel)
		if info.school == 0 then info.school = effect.m_school end
		-- EFF v2 0x5C BIT0: Dispel Magic removes the effect
		if EEex_BAnd(effect.m_flags, 0x1) ~= 0 then
			info.dispellable = true
		else
			info.undispellable = true
		end
		-- 9 = permanent
		if effect.m_durationType == 9 then info.permanent = true end
		-- 142 = display portrait icon
		if effect.m_effectId == 142 then info.icons[effect.m_dWFlags] = true end
	end

	-- What gives each resistance, (see ZJCreatureInfo_Private_ResistanceOpcodes):
	--   [opcode] = Array of { resref, sourceType, amount }, one per source, amount nil if one of its effects doesn't
	--              add to the resistance, (sets it, or changes it by a percentage)
	local resistanceSources = {}
	local potionResrefs = {} -- [resref] = true, the drunk potions

	local collectResistance = function(effect)
		local opcode = effect.m_effectId
		if ZJCreatureInfo_Private_ResistanceOpcodes[opcode] == nil then return end
		-- 1 = a one-time effect, its change is already in the creature's base value
		if effect.m_durationType == 1 then return end
		local resref = effect.m_sourceRes:get()
		local sources = resistanceSources[opcode]
		if sources == nil then
			sources = {}
			resistanceSources[opcode] = sources
		end
		local source = nil
		for _, known in ipairs(sources) do
			if known.resref == resref then source = known end
		end
		if source == nil then
			source = { ["resref"] = resref, ["sourceType"] = effect.m_sourceType, ["amount"] = 0 }
			table.insert(sources, source)
		end
		-- Parameter 2 = how parameter 1 changes the resistance, 0 = adds to it
		if effect.m_dWFlags == 0 and source.amount ~= nil then
			source.amount = source.amount + effect.m_effectAmount
		else
			source.amount = nil
		end
	end

	-- 142 = display portrait icon
	local collectLasting = function(effect, equipped)
		if effect.m_effectId == 142 then
			table.insert(lastingIcons, {
				["icon"]         = effect.m_dWFlags,
				["resref"]       = effect.m_sourceRes:get(),
				["sourceType"]   = effect.m_sourceType,
				["equipped"]     = equipped,
				["durationType"] = effect.m_durationType,
				["dispellable"]  = EEex_BAnd(effect.m_flags, 0x1) ~= 0,
			})
		end
	end

	EEex_Utility_IterateCPtrList(sprite.m_equipedEffectList, function(effect)
		collectLasting(effect, true)
		collectResistance(effect)
	end)

	EEex_Utility_IterateCPtrList(sprite.m_timedEffectList, function(effect)

		collectResistance(effect)

		-- 9 = permanent
		if effect.m_durationType == 9 then
			collectLasting(effect, false)
		elseif effect.m_effectId == 142 then
			local icon = effect.m_dWFlags
			local expiry = effect.m_durationType == 0x1000 and effect.m_duration or false
			local known = icons[icon]
			if known == nil then
				icons[icon] = { ["resref"] = effect.m_sourceRes:get(), ["sourceType"] = effect.m_sourceType, ["expiry"] = expiry }
			elseif known.expiry ~= false and (expiry == false or expiry > known.expiry) then
				known.expiry = expiry
			end
		end

		local resref = effect.m_sourceRes:get()
		if resref == "" then return end

		noteSource(effect, resref)

		-- 2 = item: only a potion is listed, (by its name). Other items' effects are their equipped effects, or what a
		-- weapon does on a hit, which is listed by its portrait icon below.
		local isItem = effect.m_sourceType == 2
		if isItem and not ZJCreatureInfo_Private_IsPotion(resref) then return end
		if isItem then potionResrefs[resref] = true end

		-- 218 = stoneskin, 119 = mirror image
		local effectId = effect.m_effectId
		if effectId == 218 or effectId == 119 then
			skipResrefs[resref] = true
		end

		-- 9 = permanent
		local durationType = effect.m_durationType
		if durationType == 9 then return end

		-- 0x1000 = applied timed effect, which stores the game time it expires at
		if durationType == 0x1000 then
			local expiry = effect.m_duration
			if expiries[resref] == nil or expiry > expiries[resref] then expiries[resref] = expiry end
		end

		if seenResrefs[resref] ~= nil then return end

		local casterLevel = math.max(effect.m_casterLevel, 1)
		local cacheKey = isItem and "ITM:"..resref or resref..":"..casterLevel
		local name = ZJCreatureInfo_Private_SpellEffectNames[cacheKey]

		if name == nil then
			if isItem then
				name = ZJCreatureInfo_Private_ReadPotionName(resref)
			else
				name = ZJCreatureInfo_Private_ReadSpellEffectName(resref, casterLevel)
			end
			ZJCreatureInfo_Private_SpellEffectNames[cacheKey] = name
		end

		seenResrefs[resref] = name
	end)

	-- One line per name. A spell and a lasting condition with the same name, (Protection From Fire cast on a character
	-- wearing a Mage Robe of Fire Resistance), share a line.
	--   [name] = {
	--     expiry      => Latest expiry of what has that name, false if one of them has no end, nil if only lasting
	--     sources     => Names of the items / spells of the lasting conditions, (seenSources: [source name] = true)
	--     lastingOnly => Only a lasting condition has the name, (these are listed after the others)
	--     resrefs     => The spells / potions listed by that name, (for the details)
	--     iconSources => Array of { resref, sourceType }, the sources of the conditions known by their portrait icon
	--     icons       => [icon] = true, the portrait icons of what has that name, (for `filter`)
	--   }
	local lines = {}
	local lineNames = {}

	local addLine = function(name, lasting)
		local line = lines[name]
		if line == nil then
			line = {
				["sources"] = {}, ["seenSources"] = {}, ["lastingOnly"] = true,
				["resrefs"] = {}, ["iconSources"] = {}, ["icons"] = {},
			}
			lines[name] = line
			table.insert(lineNames, name)
		end
		if not lasting then line.lastingOnly = false end
		return line
	end

	-- The portrait icons of the spell `resref` and of its sub-spells, (SPPR203D of SPPR203), added to `line`
	local addSpellIcons = function(line, resref)
		for otherResref, info in pairs(sourceInfo) do
			if otherResref == resref or otherResref:match("^(.-%d)%a+$") == resref then
				for icon in pairs(info.icons) do line.icons[icon] = true end
			end
		end
	end

	local addExpiry = function(line, expiry)
		if line.expiry == nil or (line.expiry ~= false and (expiry == false or expiry > line.expiry)) then
			line.expiry = expiry
		end
	end

	for resref, name in pairs(seenResrefs) do
		-- A potion is only listed while one of its effects still has time left: what is left of it after that, (a
		-- cure's permanent leftovers, Potion of Freedom), does nothing that lasts
		local spentPotion = potionResrefs[resref] and expiries[resref] == nil
		if name and not skipResrefs[resref] and not spentPotion then
			-- A spell with a timed effect lasts as long as that effect: its "until dispelled" effects are often only
			-- visuals that go with it, (Invisibility's glow). Only a spell with nothing timed has no end.
			local expiry = expiries[resref]
			if expiry == nil then expiry = false end
			local line = addLine(name, false)
			addExpiry(line, expiry)
			table.insert(line.resrefs, resref)
			addSpellIcons(line, resref)
		end
	end

	-- A condition that is only known by its portrait icon is only listed while the portrait shows that icon: an
	-- effect can be in the lists without doing anything, (an item effect for another class / race)
	local shownIcons = ZJCreatureInfo_Private_GetShownPortraitIcons(sprite)
	local isShown = function(icon)
		return shownIcons == nil or shownIcons[icon] == true
	end

	-- The conditions whose source isn't listed above, (a sub-spell counts as its parent spell, SPPR203D as SPPR203)
	local isListed = function(resref)
		return resref ~= nil and seenResrefs[resref] and not skipResrefs[resref]
	end
	for icon, entry in pairs(icons) do
		if isShown(icon) and not isListed(entry.resref) and not isListed(entry.resref:match("^(.-%d)%a+$")) then
			local name = ZJCreatureInfo_Private_GetStatusIconName(icon)
			if name then
				local line = addLine(name, false)
				addExpiry(line, entry.expiry)
				table.insert(line.iconSources, { ["resref"] = entry.resref, ["sourceType"] = entry.sourceType })
				line.icons[icon] = true
			end
		end
	end

	-- The lasting conditions, by portrait icon name, with the names of their sources. A permanent icon of a spell that
	-- is listed above belongs to that spell.
	for _, entry in ipairs(lastingIcons) do
		local resref = entry.resref
		if isShown(entry.icon) and not isListed(resref) and not isListed(resref:match("^(.-%d)%a+$")) then
			local name = ZJCreatureInfo_Private_GetStatusIconName(entry.icon)
			if name then
				local line = addLine(name, true)
				line.icons[entry.icon] = true
				local sourceName = resref ~= "" and ZJCreatureInfo_Private_ReadEffectSourceName(resref, entry.sourceType)
				if sourceName and not line.seenSources[sourceName] then
					line.seenSources[sourceName] = true
					-- What removes it: an equipped item goes when it is taken off, unless it is cursed; a permanent
					-- effect stays, unless it can be dispelled
					local suffix = ""
					if details then
						if entry.equipped then
							if ZJCreatureInfo_Private_IsCursedItem(resref) then
								suffix = " ("..ZJCreatureInfo_Private_EffectT("RemoveCurse")..")"
							end
						else
							suffix = " ("..ZJCreatureInfo_Private_EffectT("Permanent")
								..(entry.dispellable and ", "..ZJCreatureInfo_Private_EffectT("Dispellable") or "")..")"
						end
					end
					table.insert(line.sources, sourceName..suffix)
				end
			end
		end
	end

	-- The details of a line's spells / potions, or of the sources of the conditions known by their portrait icon,
	-- (their names first, when they have one), "" if there are none
	local describeLine = function(line, name)
		local parts = {}
		local infos = {}
		line.seenSources[name] = true -- "Sleep: Sleep" says nothing
		local addInfo = function(resref)
			local info = sourceInfo[resref]
			if info ~= nil then table.insert(infos, info) end
		end
		for _, resref in ipairs(line.resrefs) do
			addInfo(resref)
		end
		for _, source in ipairs(line.iconSources) do
			local sourceName = source.resref ~= "" and ZJCreatureInfo_Private_ReadEffectSourceName(source.resref, source.sourceType)
			if sourceName and not line.seenSources[sourceName] then
				line.seenSources[sourceName] = true
				table.insert(parts, sourceName)
			end
			addInfo(source.resref)
		end
		if #infos == 0 then return table.concat(parts, ", ") end
		local merged = { ["casterLevel"] = 0, ["school"] = 0, ["isSpell"] = false, ["dispellable"] = false,
			["undispellable"] = false, ["permanent"] = false }
		for _, info in ipairs(infos) do
			merged.casterLevel = math.max(merged.casterLevel, info.isSpell and info.casterLevel or 0)
			if merged.school == 0 then merged.school = info.school end
			merged.isSpell = merged.isSpell or info.isSpell
			merged.dispellable = merged.dispellable or info.dispellable
			merged.undispellable = merged.undispellable or info.undispellable
			merged.permanent = merged.permanent or info.permanent
		end
		table.insert(parts, ZJCreatureInfo_Private_DescribeEffectSource(merged, type(line.expiry) == "number"))
		return table.concat(parts, ", ")
	end

	-- The spells and conditions with a duration first, then the lasting ones, each alphabetically
	table.sort(lineNames, function(a, b)
		local lastingA, lastingB = lines[a].lastingOnly, lines[b].lastingOnly
		if lastingA ~= lastingB then return not lastingA end
		return a < b
	end)

	local now = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_worldTime.m_gameTime

	for _, name in ipairs(lineNames) do
		local line = lines[name]
		if filter == nil or line.icons[filter.icon] or name == filter.name then
			local remaining = line.expiry and " "..ZJCreatureInfo_Private_FormatRemaining(line.expiry - now) or ""
			local detail = (details and not line.lastingOnly) and describeLine(line, name) or ""
			local text
			if #line.sources == 0 then
				text = name..remaining
				if detail ~= "" then text = text..": "..detail end
			elseif line.lastingOnly then
				text = name..": "..table.concat(line.sources, ", ")
			else
				-- A spell that shares its name with a lasting condition, (Protection From Fire cast on a character with
				-- Batalista's Passport): the spell is one of the sources, with its duration,
				-- "Protection From Fire: spell (0,9), Batalista's Passport"
				text = name..": "..uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectSpell"]..remaining
					..(detail ~= "" and " ("..detail..")" or "")..", "..table.concat(line.sources, ", ")
			end
			table.insert(names, text)
		end
	end

	-- The resistance lines come first: a line per resistance the creature has, its total and what gives it. These lines
	-- get the element's or weapon's icon in front, (lineIcons: [index in the result] = the icon of
	-- ZJCreatureInfo_Private_GetResistanceLines()).
	local result = {}
	local lineIcons = {}
	-- [index in the result] = the immunity line's info, (see ZJCreatureInfo_Private_PackImmunityLine()): the creature
	-- popup breaks it to fit its panel
	local lineWraps = {}
	local ok, resistanceLines = false, nil
	if filter == nil then
		ok, resistanceLines = pcall(ZJCreatureInfo_Private_GetResistanceLines, sprite:getActiveStats(), resistanceSources)
	end
	if ok then
		for _, entry in ipairs(resistanceLines) do
			table.insert(result, entry.text)
			lineIcons[#result] = entry.icon
		end
	end
	-- Below them, the conditions it is immune to, (and those it isn't, see ZJCreatureInfo_Private_GetImmunityLines())
	local showImmunities = ZJCreatureInfo_Private_ShowImmunities:get()
	if filter == nil and showImmunities ~= 0 then
		local okImmunities, immunityLines = pcall(ZJCreatureInfo_Private_GetImmunityLines, sprite, details, showImmunities == 2)
		if okImmunities then
			for _, entry in ipairs(immunityLines) do
				table.insert(result, entry.text)
				lineWraps[#result] = entry.info
			end
		end
	end
	for _, name in ipairs(names) do
		table.insert(result, name)
	end

	return result, lineIcons, lineWraps
end

-- The inventory slots of a creature, (armor to the last backpack slot), that are searched for items it can use
ZJCreatureInfo_Private_InventorySlotCount = 39

-- What is read from an .ITM file to list it as a usable item, kept for the lifetime of the Lua state:
-- [resref] = false if the creature can't use it, else {
--   identifiedName, genericName, lore => As in the file
--   stackable                         => It stacks, (a potion, a scroll): its first charge count is how many there are
--   scroll                            => It is a scroll, (category 11), whose name is only that of its spell
--   abilities                        => Array of { index, charges }, its abilities used from a quick item slot, (the
--                                        magical ones), index from 0, charges from the file, 0 = it has no charges
-- }
ZJCreatureInfo_Private_UsableItemInfos = {}

function ZJCreatureInfo_Private_ReadUsableItemInfo(resref)

	local header = EEex_Resource_Demand(resref, "ITM")
	if header == nil then return false end

	-- A creature's built-in abilities come from hidden items it can't drop, (BIT2 = droppable); listing those would
	-- suggest it carries something
	if EEex_BAnd(header.itemFlags, 0x4) == 0 then return false end

	local headerAddress = EEex_UDToPtr(header)
	local abilitiesAddress = headerAddress + header.abilityOffset
	local abilities = {}

	for i = 0, header.abilityCount - 1 do
		local address = abilitiesAddress + 0x38 * i
		-- 0x00 = attack type, 3 = magical, (used from a quick item slot: a potion, a wand, a scroll)
		if EEex_ReadU8(address) == 3 then
			table.insert(abilities, { ["index"] = i, ["charges"] = EEex_ReadU16(address + 0x22) })
		end
	end

	if #abilities == 0 then return false end

	return {
		["identifiedName"] = header.identifiedName,
		["genericName"]    = header.genericName,
		["lore"]           = header.loreValue,
		["stackable"]      = EEex_ReadU16(headerAddress + 0x38) > 1, -- 0x38 = max stack size
		["scroll"]         = EEex_ReadU16(headerAddress + 0x1C) == 11, -- 0x1C = category, 11 = scroll
		["abilities"]      = abilities,
	}
end

function ZJCreatureInfo_Private_GetUsableItemInfo(resref)
	local info = ZJCreatureInfo_Private_UsableItemInfos[resref]
	if info == nil then
		local ok, readInfo = pcall(ZJCreatureInfo_Private_ReadUsableItemInfo, resref)
		info = ok and readInfo or false
		ZJCreatureInfo_Private_UsableItemInfos[resref] = info
	end
	return info
end

-- Returns the items `sprite` carries that it can use right now: the items with a magical ability, (potions, wands,
-- scrolls, a ring's or weapon's ability), that has a charge left or doesn't use charges. An item whose charges are
-- spent, (one that recharges after resting), isn't listed. Array of { text, position }, position = where its scripts
-- first use it, nil if they never do. The scripted items come first, in script order, the others after them by name.
--
-- The name is the one the party sees, (the identified name only once it is identified, or if it needs no lore), with
-- how many there are, "Potion of Healing x3", or the charges left, "Wand of Fire (9 charges)". The same item in several
-- slots shares a line.
function ZJCreatureInfo_Private_GetUsableItems(sprite)

	local entries = {}   -- [name] = { count, charges, position }
	local names = {}
	local orders = ZJCreatureInfo_Private_GetScriptOrders(sprite)

	local fetch = function(strref)
		if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
		return Infinity_FetchString(strref) or ""
	end

	local items = sprite.m_equipment.m_items

	for slot = 0, ZJCreatureInfo_Private_InventorySlotCount - 1 do

		local ok, item = pcall(function() return items:get(slot) end)

		if ok and item ~= nil then

			local resref = item.cResRef:get():upper()
			local info = ZJCreatureInfo_Private_GetUsableItemInfo(resref)

			if info then

				-- The engine keeps a charge count for each of the first three abilities
				local useCounts = { [0] = item.m_useCount1, [1] = item.m_useCount2, [2] = item.m_useCount3 }

				local available = false
				local charges = nil -- The charges left of its first usable ability that has charges

				for _, ability in ipairs(info.abilities) do
					if ability.charges == 0 then
						available = true
					else
						local left = useCounts[ability.index]
						if left == nil then
							available = true -- No count is kept for it
						elseif left > 0 then
							available = true
							if charges == nil then charges = left end
						end
					end
				end

				if available then

					local identified = EEex_BAnd(item.m_flags, 0x1) ~= 0 or info.lore == 0
					local name = identified and fetch(info.identifiedName) or ""
					if name == "" then name = fetch(info.genericName) end

					-- A scroll is named after its spell, "Armor", which reads as a spell; an unidentified one's generic
					-- name, "Scroll", already says what it is
					local scrollWord = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ScrollWord"]
					if info.scroll and name ~= "" and not name:lower():find(scrollWord:lower(), 1, true) then
						name = string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ScrollName"], name)
					end

					if name ~= "" then
						local entry = entries[name]
						if entry == nil then
							entry = { ["count"] = 0, ["charges"] = nil }
							entries[name] = entry
							table.insert(names, name)
						end
						-- Its scripts name it by resref or by the slot it is in
						for _, position in ipairs({ orders.items[resref] or false, orders.itemSlots[slot] or false }) do
							if position and (entry.position == nil or position < entry.position) then
								entry.position = position
							end
						end
						if info.stackable then
							entry.count = entry.count + math.max(item.m_useCount1, 1)
						else
							entry.count = entry.count + 1
							if charges ~= nil then entry.charges = (entry.charges or 0) + charges end
						end
					end
				end
			end
		end
	end

	table.sort(names, function(a, b)
		local positionA, positionB = entries[a].position, entries[b].position
		if positionA ~= nil and positionB ~= nil and positionA ~= positionB then return positionA < positionB end
		if (positionA ~= nil) ~= (positionB ~= nil) then return positionA ~= nil end
		return a < b
	end)

	local items = {}
	for _, name in ipairs(names) do
		local entry = entries[name]
		local text = name
		if entry.count > 1 then
			text = text..string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ItemCount"], entry.count)
		end
		if entry.charges ~= nil then
			local key = entry.charges == 1 and "ZJBattleSense_TRANSLATION_CreatureInfo_ItemCharge"
				or "ZJBattleSense_TRANSLATION_CreatureInfo_ItemCharges"
			text = text.." "..string.format(uiStrings[key], entry.charges)
		end
		table.insert(items, { ["text"] = text, ["position"] = entry.position })
	end

	return items
end

-- The lines that list the items `sprite` can use, (see ZJCreatureInfo_Private_GetUsableItems()), like the spells it
-- has left: array of { text, indented }, a heading isn't indented.
--     "Usable items, most likely first:", "Potion of Healing x2", ..., (dim:) "Items not used by its scripts:", "Wand of Fire"
function ZJCreatureInfo_Private_GetUsableItemLines(sprite)

	local lines = {}
	local scriptedHeadingAdded = false
	local unscriptedHeadingAdded = false

	for _, item in ipairs(ZJCreatureInfo_Private_GetUsableItems(sprite)) do
		local text = item.text
		if item.position ~= nil then
			if not scriptedHeadingAdded then
				scriptedHeadingAdded = true
				table.insert(lines, { uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_UsableItems"], false })
			end
		else
			if not unscriptedHeadingAdded then
				unscriptedHeadingAdded = true
				table.insert(lines, { ZJSpellParty_DimColorStr..uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ItemsUnscripted"]..ZJSpellParty_ColorEndStr, false })
			end
			text = ZJSpellParty_DimColorStr..text..ZJSpellParty_ColorEndStr
		end
		table.insert(lines, { text, true })
	end

	return lines
end

-- The highest a resistance can be, (the engine keeps it in a signed byte)
ZJCreatureInfo_Private_MaxResistance = 127

-- The resistances that get a line in the effect list: [opcode] = { stat field, string key, order, icon, weapon icon }.
-- The icon is the frame in ZJCREELM.BAM, (false: it has none), the weapon icon that of the physical damage types, (an
-- icon of ZJCreatureInfo_Private_DamageTypeIcons, false: it has none). Magic fire / magic cold aren't listed, they go
-- with fire / cold.
ZJCreatureInfo_Private_ResistanceOpcodes = {
	[30]  = { "m_nResistFire",        "Fire",        1,  0,     false },
	[28]  = { "m_nResistCold",        "Cold",        2,  1,     false },
	[29]  = { "m_nResistElectricity", "Electricity", 3,  2,     false },
	[27]  = { "m_nResistAcid",        "Acid",        4,  3,     false },
	[173] = { "m_nResistPoison",      "Poison",      5,  5,     false },
	[86]  = { "m_nResistSlashing",    "Slashing",    6,  false, 0     },
	[87]  = { "m_nResistCrushing",    "Crushing",    7,  false, 1     },
	[88]  = { "m_nResistPiercing",    "Piercing",    8,  false, 2     },
	[89]  = { "m_nResistMissile",     "Missile",     9,  false, 3     },
	[166] = { "m_nResistMagic",       "Magic",       10, 4,     false },
}

-- The physical damage types of the armor class line, in order: { weapon icons, the armor class modifier field }. The
-- creature's armor class against a type is its armor class plus the modifier.
--
-- The roll picks the modifier by the ITM damage type, (EEex's copy of it, adjustFakeAttackRoll() in InfinityLoader's
-- EEex.cpp): a fist, (non-lethal), uses the crushing one, so it shares the mace's value, (their icons side by side). Sling
-- bullets, (blunt missile), get no modifier at all, they are against the plain armor class: the sling, without a field.
ZJCreatureInfo_Private_ArmorClassTypes = {
	{ { 0 },    "m_nACSlashingMod" },
	{ { 1, 5 }, "m_nACCrushingMod" },
	{ { 2 },    "m_nACPiercingMod" },
	{ { 3 },    "m_nACMissileMod"  },
	{ { 4 },    nil                },
}

-- The creature's armor class against each physical damage type, as an array of { weapon icons, armor class }, (see
-- ZJCreatureInfo_Private_ArmorClassTypes), a type that can't be read left out
function ZJCreatureInfo_Private_GetArmorClasses(stats)
	local armorClasses = {}
	for _, entry in ipairs(ZJCreatureInfo_Private_ArmorClassTypes) do
		local base = stats.m_nArmorClass
		local mod = entry[2] == nil and 0 or stats[entry[2]]
		if type(base) == "number" and type(mod) == "number" then
			table.insert(armorClasses, { entry[1], base + mod })
		end
	end
	return armorClasses
end

-- The creature's THAC0 with the weapon in its main hand, and in its off hand if it fights with two, ("3 / 5"). The
-- THAC0 stat leaves out what the weapon adds to it, (its own bonus, strength, proficiency, weapon style), the engine
-- keeps that apart per hand.
function ZJCreatureInfo_Private_GetTHAC0Text(sprite)
	local stats = sprite:getActiveStats()
	local thac0 = stats.m_nTHAC0
	local hand = function(bonus)
		return tostring(thac0 - (type(bonus) == "number" and bonus or 0))
	end
	local text = hand(stats.m_THAC0BonusRight)
	if EEex.CanAttackWithLeftHand(sprite) then
		text = text.." / "..hand(stats.m_THAC0BonusLeft)
	end
	return text
end

-- Magic resistance is a chance to shrug a spell off, not less damage: it keeps its name and its percentage as it is
ZJCreatureInfo_Private_MagicResistanceOpcode = 166

-- The menu has this many icon items for the resistance lines, (the resistances with an element icon), and this many for
-- the weapon icons, (the armor class line and the physical resistance lines)
ZJCreatureInfo_Private_MaxEffectIcons = 6
ZJCreatureInfo_Private_MaxEffectWeaponIcons = 10 -- 6 on the armor class line, 4 physical resistances

-- A line per resistance the creature has, in the order of ZJCreatureInfo_Private_ResistanceOpcodes, as { text, icon }:
-- "[fire icon] Fire -90%: Resist Fire and Cold -50%, Batalista's Passport -40%", and the element's icon, (the frame in
-- ZJCREELM.BAM), or for a physical damage type its weapon icon, ({ ["weapon"] = icon }), or false. The total is what
-- it does to the damage, as behind a weapon's damage, (marked by ZJCreatureInfo_Private_FormatResistance() for
-- coloring, the name stays in the text's own color). `sources` is resistanceSources
-- of ZJCreatureInfo_Private_GetSpellEffectNames(). What the named sources don't account for, (the creature's own
-- resistance, a source without a name), is "other"; without any named source the line is only the total. A resistance
-- with a total of 0% isn't listed. Magic resistance is "Magic resistance 60%", (see
-- ZJCreatureInfo_Private_MagicResistanceOpcode).
function ZJCreatureInfo_Private_GetResistanceLines(stats, sources)

	-- Every resistance the creature has, also its own, (a drow's magic resistance), not only what effects change
	local opcodes = {}
	for opcode in pairs(ZJCreatureInfo_Private_ResistanceOpcodes) do
		table.insert(opcodes, opcode)
	end
	table.sort(opcodes, function(a, b)
		return ZJCreatureInfo_Private_ResistanceOpcodes[a][3] < ZJCreatureInfo_Private_ResistanceOpcodes[b][3]
	end)

	local lines = {}

	for _, opcode in ipairs(opcodes) do
		local info = ZJCreatureInfo_Private_ResistanceOpcodes[opcode]
		local total = stats[info[1]]
		if type(total) == "number" and total ~= 0 then

			local parts = {}
			local seenNames = {}   -- [source name] = its part in `parts`
			local accounted = 0

			for _, source in ipairs(sources[opcode] or {}) do
				local name = source.resref ~= "" and ZJCreatureInfo_Private_ReadEffectSourceName(source.resref, source.sourceType)
				if name then
					local part = seenNames[name]
					if part == nil then
						part = { ["name"] = name, ["amount"] = 0 }
						seenNames[name] = part
						table.insert(parts, part)
					end
					if source.amount ~= nil and part.amount ~= nil then
						part.amount = part.amount + source.amount
						accounted = accounted + source.amount
					else
						part.amount = nil
						accounted = nil
					end
				end
			end

			-- A damage resistance is shown as what it does to the damage, (50 => "-50%"), magic resistance as it is
			local isMagicResistance = opcode == ZJCreatureInfo_Private_MagicResistanceOpcode
			local formatAmount = function(amount)
				return string.format("%d%%", isMagicResistance and amount or -amount)
			end

			local texts = {}
			for _, part in ipairs(parts) do
				if part.amount == nil then
					table.insert(texts, part.name)
				elseif part.amount ~= 0 then
					table.insert(texts, part.name.." "..formatAmount(part.amount))
				end
			end
			-- The engine keeps a resistance in a signed byte: above 127 the rest is lost, which isn't "other"
			local capped = total >= ZJCreatureInfo_Private_MaxResistance and (accounted == nil or accounted > total)
			-- Without a named source the total speaks for itself: "-60%", not "-60%: other -60%"
			if #parts > 0 and accounted ~= nil and total ~= accounted and not capped then
				table.insert(texts, uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ResistanceOther"].." "..formatAmount(total - accounted))
			end

			local label
			if isMagicResistance then
				label = string.format("%s %d%%", uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_"..info[2]], total)
			else
				label = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_"..info[2]].." "
					..ZJCreatureInfo_Private_FormatResistance(total)
			end
			if capped then
				label = label.." "..uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ResistanceMax"]
			end
			table.insert(lines, {
				["text"] = #texts > 0 and label..": "..table.concat(texts, ", ") or label,
				["icon"] = info[5] ~= false and { ["weapon"] = info[5] } or info[4],
			})
		end
	end

	return lines
end

-- The conditions of the immunity lines: { the opcode the engine blocks, string key, (CreatureInfo_Condition_<key>) }.
-- Each is known by the opcode its spells use: Hold Person is op175, a ghoul's touch op109, Finger of Death op13.
ZJCreatureInfo_Private_ImmunityConditions = {
	{ 74,  "Blindness"     }, { 5,   "Charm"       }, { 128, "Confusion" }, { 80,  "Deafness"   },
	{ 13,  "Death"         }, { 78,  "Disease"     }, { 154, "Entangle"  }, { 24,  "Fear"       },
	{ 76,  "Feeblemind"    }, { 175, "Hold"        }, { 216, "LevelDrain"}, { 109, "Paralysis"  },
	{ 134, "Petrification" }, { 25,  "Poison"      }, { 135, "Polymorph" }, { 38,  "Silence"    },
	{ 39,  "Sleep"         }, { 40,  "Slow"        }, { 45,  "Stun"      }, { 157, "Web"        },
}

-- An immunity line, (see ZJCreatureInfo_Private_GetImmunityLines()), `info` = { label, parts, colorStr, colorEndStr },
-- as lines of at most `maxW` wide, (by `measure(text)`), the ones after the first indented. Without `maxW` it is one
-- line: the party's popup wraps its text itself.
function ZJCreatureInfo_Private_PackImmunityLine(info, measure, maxW)
	local lines = {}
	local line = info.label
	local lineHasPart = false
	for i, part in ipairs(info.parts) do
		local text = part..(i < #info.parts and "," or "")
		local longer = line.." "..text
		if maxW ~= nil and lineHasPart and measure(longer) > maxW then
			table.insert(lines, info.colorStr..line..info.colorEndStr)
			line = "    "..text
		else
			line = longer
		end
		lineHasPart = true
	end
	table.insert(lines, info.colorStr..line..info.colorEndStr)
	return lines
end

-- The immunity lines of the effect list, as an array of { text, info }, (info for
-- ZJCreatureInfo_Private_PackImmunityLine(), text is it as one line): "Immune: Charm, Fear, Sleep", and with
-- `showSusceptible` the conditions of ZJCreatureInfo_Private_ImmunityConditions it isn't immune to, dimmed,
-- "Susceptible: Blindness, Confusion, ...". With `details`, the immunities are grouped by what gives them,
-- "Immune: Poison, Charm, Fear (Chaotic Commands)": those without a named source, (the creature's own), come first.
--
-- The immunities are the engine's own list, (the op101 effects in force, CDerivedStats.m_cImmunitiesEffect, an entry's
-- m_effectId is the opcode it blocks), not the effect lists: a spent potion's op101 stays there without doing anything.
function ZJCreatureInfo_Private_GetImmunityLines(sprite, details, showSusceptible)

	local blocked = {} -- [opcode] = { sourceNames = in the order they were found, seen = [source name] = true }
	EEex_Utility_IterateCPtrList(sprite:getActiveStats().m_cImmunitiesEffect, function(effect)
		local entry = blocked[effect.m_effectId]
		if entry == nil then
			entry = { ["sourceNames"] = {}, ["seen"] = {} }
			blocked[effect.m_effectId] = entry
		end
		if details then
			local resref = effect.m_sourceRes:get()
			local name = resref ~= "" and ZJCreatureInfo_Private_ReadEffectSourceName(resref, effect.m_sourceType)
			if name and not entry.seen[name] then
				entry.seen[name] = true
				table.insert(entry.sourceNames, name)
			end
		end
	end)

	local immune = {}      -- Array of { name, sources = "Chaotic Commands, Ring of Free Action" or "" }
	local susceptible = {} -- Array of names
	for _, condition in ipairs(ZJCreatureInfo_Private_ImmunityConditions) do
		local name = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_"..condition[2]] or condition[2]
		local entry = blocked[condition[1]]
		if entry ~= nil then
			table.sort(entry.sourceNames)
			table.insert(immune, { ["name"] = name, ["sources"] = table.concat(entry.sourceNames, ", ") })
		else
			table.insert(susceptible, name)
		end
	end

	-- Grouped by their sources, the unnamed first, then by the first name of each group; by name within a group
	table.sort(immune, function(a, b)
		if a.sources ~= b.sources then
			if a.sources == "" or b.sources == "" then return a.sources == "" end
			return a.sources < b.sources
		end
		return a.name < b.name
	end)
	table.sort(susceptible)

	-- The parts of the immune line: the names, the last one of a group with its sources behind it
	local immuneParts = {}
	for i, entry in ipairs(immune) do
		local nextEntry = immune[i + 1]
		local text = entry.name
		if entry.sources ~= "" and (nextEntry == nil or nextEntry.sources ~= entry.sources) then
			text = text.." ("..entry.sources..")"
		end
		table.insert(immuneParts, text)
	end

	local lines = {}

	local addLine = function(label, parts, colorStr, colorEndStr)
		local info = { ["label"] = label, ["parts"] = parts, ["colorStr"] = colorStr, ["colorEndStr"] = colorEndStr }
		table.insert(lines, { ["text"] = ZJCreatureInfo_Private_PackImmunityLine(info)[1], ["info"] = info })
	end

	if #immuneParts > 0 then
		addLine(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ImmuneTo"], immuneParts, "", "")
	end
	if showSusceptible and #susceptible > 0 then
		addLine(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SusceptibleTo"], susceptible,
			ZJSpellParty_DimColorStr, ZJSpellParty_ColorEndStr)
	end

	return lines
end

-- The portrait icons the creature shows, [icon] = true, or nil if they can't be read, (then every icon counts as shown).
-- A creature that shows no icons at all is also nil: the engine may not keep the list for every creature.
function ZJCreatureInfo_Private_GetShownPortraitIcons(sprite)
	local ok, shown = pcall(function()
		local icons = {}
		local any = false
		-- A CPtrList of pointers to the shown icons, each starting with the icon's number
		EEex_Utility_IterateCPtrList(sprite.m_portraitIcons, function(data)
			local icon = nil
			if type(data) == "number" then
				icon = EEex_Read32(data)
			else
				local okPtr, ptr = pcall(EEex_UDToPtr, data)
				if okPtr and ptr ~= nil and ptr ~= 0 then icon = EEex_Read32(ptr) end
			end
			if type(icon) == "number" then
				icons[icon] = true
				any = true
			end
		end)
		return any and icons or nil
	end)
	return ok and shown or nil
end

-- Formats the game ticks an effect still lasts as "(<turns>,<rounds>)". 15 ticks are a second, a round is 6 seconds
-- and a turn 10 rounds. Rounds are rounded up, so an effect that is about to end still shows "(0,1)".
function ZJCreatureInfo_Private_FormatRemaining(ticks)
	local totalRounds = math.max(math.ceil(ticks / 90), 0)
	return string.format("(%d,%d)", math.floor(totalRounds / 10), totalRounds % 10)
end

-----------
-- Panel --
-----------

-- Whether the world screen's action bar is open: the panel only shows while it is, (see the listeners at the end)
ZJCreatureInfo_Private_ActionbarOpen = false

-- The popup has two panels next to each other: the left one lists the attacks of `targetSprite` on `selectedSprites`,
-- the right one lists their attacks on the target.
--
-- `compact` is used for the party and its summons / allies: `selectedSprites` are then the creatures the target is fighting.
function ZJCreatureInfo_Private_Layout(selectedSprites, targetSprite, compact)

	--------------------------
	--     Read options     --
	--------------------------

	local fontPoint                     = ZJCreatureInfo_Private_FontPoint:get()
	local hitDisplayType                = ZJCreatureInfo_Private_HitDisplayType:get()
	local immunityColor                 = ZJCreatureInfo_Private_ImmunityColor:get()
	local showRowTimers                 = ZJCreatureInfo_Private_ShowRowTimers:get() ~= 0
	local showDistance                  = ZJCreatureInfo_Private_ShowDistance:get() ~= 0

	------------------------------
	--     Layout constants     --
	------------------------------

	local measure = function(text)
		return EEex_Menu_GetTextWidthHeight(text, styles["normal"].font, fontPoint, styles["normal"].useFontZoom)
	end

	local spaceW, spaceH = measure(" ")

	-----------
	-- Popup --
	-----------

	local popupLeftSideAdjust  = 5
	local popupRightSideAdjust = 5

	----------------
	-- Background --
	----------------

	local backgroundPad = 12

	------------
	-- Panels --
	------------

	local panelGap        = 10 -- On both sides of the separator between the panels
	local panelSeparatorW = 2

	------------
	-- Header --
	------------

	local headerHorizontalSepPadTop    = 5
	local headerHorizontalSepH         = 2
	local headerHorizontalSepPadBottom = 8

	-----------------
	-- Target bars --
	-----------------

	-- Below the left panel's header
	local targetBarsPadTop = 4
	local targetBarH       = 6
	local targetBarGap     = 3
	local targetBarMarkerW = 2

	--------------
	-- Row bars --
	--------------

	-- Below the names in the right panel
	local rowBarsPadTop    = 1
	local rowBarH          = 4
	local rowBarGap        = 2
	local rowBarsPadBottom = 4
	local rowBarMarkerW    = 2

	---------------
	-- List rows --
	---------------

	local rowHeightPad = 0

	------------------
	-- List columns --
	------------------

	local divider1ColumnW       = 3
	local divider2ColumnPadLeft = spaceW
	local divider2ColumnW       = 2
	local divider3ColumnPadLeft = spaceW
	local divider3ColumnW       = 2

	local nameColumnIndex       = 1
	local mainHandColumnIndex   = 2
	local offHandColumnIndex    = 3

	local divider1ColumnIndex   = 2
	local divider2ColumnIndex   = 3
	local divider3ColumnIndex   = 4

	-- Extra (non-text) field in each list entry: false, or the icon to show in front of the name, (left list only):
	-- what the target is doing to the creature on that row. It is an icon of ZJCREDMG.BAM, see
	-- ZJCreatureInfo_Private_DamageTypeIcons.
	local attackIconEntryIndex  = 4
	local attackIconPadRight    = 4

	-- Extra fields in each list entry: the weapon damage of each hand, which is drawn right-aligned in the hand's column
	local mainHandDamageEntryIndex = 5
	local offHandDamageEntryIndex  = 6

	-- A hand's column has two sub-columns: the roll, and to the right of the widest roll, the damage. Both are
	-- left-aligned, so the rolls line up with each other and so do the damages. This is the room between the two.
	local hitDamageGapStr = "   "
	local hitDamageGapW = measure(hitDamageGapStr)

	-- Behind the damage are more sub-columns: the icons of the damage type(s), the extra damage the weapon applies on a
	-- hit, and the icons of the elements of that extra damage. Each is as wide as the row that needs the most of it.
	local _, handIconSize = measure("X")
	local handIconGapW = 3

	-- Extra fields in each list entry: what is behind the damage of each hand, (see ZJCreatureInfo_Private_GetHandDisplay()),
	-- with `reverse`, (the target's attacks, else attacks on the target), and `dim` added: how the damage type icons look
	local handDisplayEntryIndexes = { [mainHandColumnIndex] = 8, [offHandColumnIndex] = 9 }

	-- Extra field in each entry of the right list: the distance to the target and the reach of the weapon, drawn in the
	-- last column, behind its divider
	local reachEntryIndex = 10

	local panels = ZJCreatureInfo_Private_Menu_Panels

	---------------------------------------
	--     Calculate header labels       --
	---------------------------------------

	-- 1 = attacking, 2 = casting a spell, 3 = using an item, false = something else
	local targetActionIcon = ZJCreatureInfo_Private_GetActionIcon(targetSprite)
	local targetIsCasting = targetActionIcon == 2 or targetActionIcon == 3

	-- The left panel's header has the target's name and what it attacks with, the right panel's header has the text below
	local labelTexts = { "", "" }
	local targetDefensesText = "" -- The target's stoneskins and mirror images, "Mirror images: 5"

	-- The right panel's header shows what stands between the attacks on the target and its hit points
	do
		local ok, defensesStr = pcall(function()

			local defenses = {}

			local targetStats = targetSprite:getActiveStats()
			local stoneSkins = targetStats.m_nStoneSkins + targetStats.m_nStoneSkinsGolem
			if stoneSkins > 0 then
				table.insert(defenses, string.format("%s: %d", uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Stoneskins"], stoneSkins))
			end

			local mirrorImages = targetSprite.m_nMirrorImages
			if mirrorImages > 0 then
				table.insert(defenses, string.format("%s: %d", uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_MirrorImages"], mirrorImages))
			end

			return table.concat(defenses, ", ")
		end)

		-- Listed below the armor class line, (see "Lay out spell effects"), the right header's own line stays empty
		if ok then
			targetDefensesText = defensesStr
		end
	end

	-- The spells affecting the target are listed below the right panel's header, (see "Lay out spell effects")
	local spellEffectNames = {}
	local spellEffectIcons = {} -- [line index] = frame in ZJCREELM.BAM / false, the resistance lines
	local spellEffectWraps = {} -- [line index] = the immunity line's info, broken to fit the panel, (see "Lay out spell effects")

	if ZJCreatureInfo_Private_ShowSpellEffects:get() ~= 0 then
		local ok, names, lineIcons, lineWraps = pcall(ZJCreatureInfo_Private_GetSpellEffectNames, targetSprite,
			ZJCreatureInfo_Private_ShowEffectDetails:get() ~= 0)
		if ok then
			spellEffectNames = names
			spellEffectIcons = lineIcons or {}
			spellEffectWraps = lineWraps or {}
		end
	end

	-- Below them: the wizard / priest spells an enemy has left, in the order its scripts cast them. Not for the party
	-- and its allies, the spellbook shows those.
	local spellsLeftLines = {}

	if ZJCreatureInfo_Private_ShowSpellsLeft:get() ~= 0 and not ZJCreatureInfo_Private_IsCompactTarget(targetSprite) then
		local ok, lines = pcall(ZJCreatureInfo_Private_GetSpellsLeftLines, targetSprite)
		if ok then spellsLeftLines = lines end
	end

	-- Above them: the target's armor class against each physical damage type, (see "Lay out spell effects"). Its THAC0
	-- and damage are in the left panel's header, (see "Lay out attack lines").
	local targetArmorClasses = {}
	do
		local ok, armorClasses = pcall(function()
			return ZJCreatureInfo_Private_GetArmorClasses(targetSprite:getActiveStats())
		end)
		if ok then targetArmorClasses = armorClasses end
	end

	local targetTHAC0Text = nil
	do
		local ok, text = pcall(ZJCreatureInfo_Private_GetTHAC0Text, targetSprite)
		if ok then targetTHAC0Text = text end
	end

	-- The target is the attacker on every row of the left panel, so what it attacks with isn't repeated on the rows.
	-- It is on the damage line below the target's name, (see "Lay out attack lines"): the spell it is casting / the
	-- item it is using, or else, for each hand, its weapon damage, the icons of the damage type(s) and the extra damage.
	--
	-- `targetAttackHands` => Array of { text, icons, extras, extraIcons, textX, textW, iconsX, extraXs, extraWs,
	--                        extraIconXs }, the x's from the start of the damage, (extras / extraXs / extraWs per part
	--                        of the extra damage, extraIconXs per icon)
	-- `targetAttackW`     => The width of all of it
	local targetAttackHands = {}
	local targetAttackSeparatorStr = " / "
	local targetAttackSeparatorXs = {}
	local targetAttackW = 0

	if targetIsCasting then
		local actionName = ZJCreatureInfo_Private_GetActionName(targetSprite)
		if actionName ~= nil then
			table.insert(targetAttackHands, { ["text"] = actionName, ["icons"] = {}, ["extras"] = ZJCreatureInfo_Private_NoExtraTexts(), ["extraIcons"] = {} })
		end
	else
		local equipment = targetSprite.m_equipment
		local items = equipment.m_items

		local addHand = function(weapon, abilityNum, leftHand)

			-- Reading the weapon's damage is cosmetic, never let it take the popup down
			local ok, damageStr, extras, _, iconDamageType = pcall(ZJCreatureInfo_Private_GetWeaponDamageString,
				targetSprite, weapon, abilityNum, leftHand)

			if not ok or damageStr == nil then return end

			local okDisplay, handDisplay = pcall(ZJCreatureInfo_Private_GetHandDisplay, iconDamageType, extras)

			table.insert(targetAttackHands, {
				["text"]       = damageStr,
				["icons"]      = okDisplay and handDisplay.typeIcons or {},
				["extras"]     = okDisplay and handDisplay.extraTexts or ZJCreatureInfo_Private_NoExtraTexts(),
				["extraIcons"] = okDisplay and handDisplay.extraIcons or {},
			})
		end

		addHand(items:get(equipment.m_selectedWeapon), equipment.m_selectedWeaponAbility, false)

		if EEex.CanAttackWithLeftHand(targetSprite) then
			addHand(items:get(9), 0, true)
		end
	end

	for i, hand in ipairs(targetAttackHands) do

		if i > 1 then
			targetAttackSeparatorXs[i - 1] = targetAttackW
			targetAttackW = targetAttackW + measure(targetAttackSeparatorStr)
		end

		hand.textX = targetAttackW
		hand.textW = measure(hand.text)
		targetAttackW = hand.textX + hand.textW

		hand.iconsX = targetAttackW + handIconGapW
		if #hand.icons > 0 then
			targetAttackW = hand.iconsX + #hand.icons * handIconSize
		end

		-- The parts of the extra damage with the element icons between them, "+1D6 [cold] -50%"
		hand.extraXs, hand.extraWs, hand.extraIconXs = {}, {}, {}
		for part = 1, ZJCreatureInfo_Private_ExtraTextParts do
			hand.extraXs[part] = targetAttackW + (part == 1 and spaceW or handIconGapW)
			hand.extraWs[part] = 0
			if hand.extras[part] ~= "" then
				hand.extraWs[part] = measure(hand.extras[part])
				targetAttackW = hand.extraXs[part] + hand.extraWs[part]
			end
			if part <= ZJCreatureInfo_Private_MaxHandIcons then
				hand.extraIconXs[part] = targetAttackW + handIconGapW
				if hand.extraIcons[part] ~= nil then
					targetAttackW = hand.extraIconXs[part] + handIconSize
				end
			end
		end
	end

	-- The icon of what the target attacks with, (the first damage type of its main hand weapon), for the rows of the
	-- left list where it is attacking
	local targetTypeIcon = targetAttackHands[1] and targetAttackHands[1].icons[1] or 0

	-- The left header starts with the target's name, in front of the icon and the text above
	-- `targetNameText` used in layout
	local targetNameText = ""
	do
		local ok, name = pcall(function()
			return targetSprite:getName()
		end)

		if ok and type(name) == "string" then
			targetNameText = name
		end
	end

	-------------------------------------
	--     Calculate panel lists       --
	-------------------------------------

	-- A row is greyed out if its attack isn't taking place. That is per panel: on the left, the rows of the creatures
	-- the target isn't attacking / casting at, on the right, the rows of the creatures that aren't attacking / casting
	-- at the target. A creature that is being attacked without fighting back is white on the left and grey on the right.
	local dimColorStr       = "^0xFF808080"
	-- The "Good Color" / "Bad Color" options, (ZJBarCol.lua). The colors are seen from the player: what is good for the
	-- party's side, (the party and its summons / allies), is in the "Good Color", what is good for the other side in the
	-- "Bad Color". So the resistances of an enemy are in the "Bad Color", those of a party member in the "Good Color".
	local betterColorStr    = ZJBarColors_BetterColorStr(false)
	local dimBetterColorStr = ZJBarColors_BetterColorStr(true)
	local worseColorStr     = ZJBarColors_WorseColorStr(false)
	local dimWorseColorStr  = ZJBarColors_WorseColorStr(true)

	local targetIsFriendly = ZJCreatureInfo_Private_IsCompactTarget(targetSprite)
	ZJCreatureInfo_Private_Menu_TargetIsFriendly = targetIsFriendly

	-- The target's resistance that takes damage away / a negative one that adds it, (ZJCreatureInfo_Private_ColorResistance())
	local resistLessColorStr    = targetIsFriendly and betterColorStr    or worseColorStr
	local dimResistLessColorStr = targetIsFriendly and dimBetterColorStr or dimWorseColorStr
	local resistMoreColorStr    = targetIsFriendly and worseColorStr     or betterColorStr
	local dimResistMoreColorStr = targetIsFriendly and dimWorseColorStr  or dimBetterColorStr

	-- The "Immunity Color" option. When Off, there is nothing to color: ZJCreatureInfo_Private_GetWeaponHitChance()
	-- leaves the immunity out, (as it leaves the resistances out with "Show Resistances" off).
	local immuneColorStr       = ZJCreatureInfo_Private_LabelColorStr(immunityColor, false)
	local dimImmuneColorStr    = ZJCreatureInfo_Private_LabelColorStr(immunityColor, true)

	local dimRowsLeft  = {} -- [index in selectedSprites] = true
	local dimRowsRight = {} -- [index in selectedSprites] = true

	do
		local rows = {}

		for spriteIndex, selectedSprite in ipairs(selectedSprites) do
			rows[spriteIndex] = {
				["sprite"] = selectedSprite,
				["index"]  = spriteIndex,
				["dimLeft"]  = not (
					   ZJCreatureInfo_Private_IsEngaging(targetSprite, selectedSprite)
					or ZJCreatureInfo_Private_IsCastingSpellAt(targetSprite, selectedSprite)
				),
				["dimRight"] = not (
					   ZJCreatureInfo_Private_IsEngaging(selectedSprite, targetSprite)
					or ZJCreatureInfo_Private_IsCastingSpellAt(selectedSprite, targetSprite)
				),
			}

			-- 1 = party member, 2 = the party's summons / allies, 3 = everything else
			local portraitIndex = selectedSprite:getPortraitIndex()
			rows[spriteIndex].portraitIndex = portraitIndex
			rows[spriteIndex].group = portraitIndex ~= -1 and 1
				or selectedSprite.m_typeAI.m_EnemyAlly <= ZJCreatureInfo_Private_GoodCutoff and 2
				or 3
		end

		-- The party members are listed first, in the order of their portraits, then the party's summons / allies, then
		-- everything else. Within the last two groups the order stays as it was, (by name). A creature keeps its row
		-- whether it is fighting the target or not, that is what the greying out shows.
		table.sort(rows, function(a, b)
			if a.group ~= b.group then return a.group < b.group end
			if a.group == 1 and a.portraitIndex ~= b.portraitIndex then return a.portraitIndex < b.portraitIndex end
			return a.index < b.index
		end)

		selectedSprites = {}
		for spriteIndex, row in ipairs(rows) do
			selectedSprites[spriteIndex] = row.sprite
			dimRowsLeft[spriteIndex] = row.dimLeft
			dimRowsRight[spriteIndex] = row.dimRight
		end
	end

	-- Formats a hand's column as the minimum roll needed to hit, (or the hit chance, depending on the "Hit Display Type"
	-- option), and the weapon's damage, e.g. " 14+" and "1D8+1 C". The roll is on the left of the column, the damage
	-- to the right of it. The damage is left out of the left panel, where it is the same on every row and shown in the header.
	-- Returns:
	--   The text that is measured to size the column
	--   The roll text
	--   The damage text
	--   Whether the roll text isn't a roll, (it then doesn't push the damage of the other rows to the right)
	-- `dim` => The row isn't part of the fight, its text is greyed out
	local formatChanceStr = function(chance, immune, weaponDamageStr, dim)

		local rollStr

		if hitDisplayType == 1 then
			rollStr = string.format("%d%%", chance)
		else
			local minimumRoll = ZJCreatureInfo_Private_GetMinimumHitRoll(chance)
			if minimumRoll > 20 then
				rollStr = "-" -- No roll can hit
			elseif hitDisplayType == 2 then
				rollStr = string.format("%d+ (%d%%)", minimumRoll, chance)
			else
				rollStr = string.format("%d+", minimumRoll)
			end
		end

		local colorStr
		if immune then
			colorStr = dim and dimImmuneColorStr or immuneColorStr
		else
			colorStr = dim and dimColorStr or ""
		end
		rollStr = string.format(" %s%s", colorStr, rollStr)

		if weaponDamageStr == nil then
			if not immune then
				return rollStr, rollStr, "", false
			end
			-- Without the damage, (the left panel), "Immune" still takes its place
			weaponDamageStr = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Immune"]
		end

		weaponDamageStr = ZJCreatureInfo_Private_ColorResistance(weaponDamageStr,
			dim and dimResistLessColorStr or resistLessColorStr, dim and dimResistMoreColorStr or resistMoreColorStr, colorStr)

		return rollStr..hitDamageGapStr..weaponDamageStr, rollStr, colorStr..weaponDamageStr, false
	end

	-- Builds the list of a panel. `reverse` => the target's attacks on the listed sprites, (the left panel).
	-- Returns:
	--   entries          => The list's rows, (ZJCreatureInfo_Private_Menu_InfoList[2]_Table)
	--   columnWidths     => The width every column needs
	--   tallestRowHeight => The height of the tallest row
	--   anyAttackIcon    => Whether any row shows the "currently attacking" icon
	--   rowBars          => [index in selectedSprites] = The timer bars below that sprite's name, (right panel only)
	--   maxRowBars       => The highest number of timer bars any row has
	local buildPanel = function(panel, reverse)

		local build = {
			["entries"]          = {},
			["columnWidths"]     = {},
			["tallestRowHeight"] = 0,
			["anyAttackIcon"]    = false,
			["rowBars"]          = {},
			["maxRowBars"]       = 0,
			["reachW"]           = 0, -- The widest text of the distance column, (right panel only)
		}

		local rowBarsCount = 0

		local columnWidths = build.columnWidths
		for i = 1, panel.columnUDsSize do
			columnWidths[i] = 0
		end

		-- The widest roll and the widest damage of each hand's column, [column index] = width
		build.rollWidths   = { [mainHandColumnIndex] = 0, [offHandColumnIndex] = 0 }
		build.damageWidths = { [mainHandColumnIndex] = 0, [offHandColumnIndex] = 0 }

		-- Around the roll and the damage: the most icons in front of the roll, (damage types / spell / item), the widest
		-- part of the extra damage, (per part), the most extra damage icons
		build.typeIconCounts  = { [mainHandColumnIndex] = 0, [offHandColumnIndex] = 0 }
		build.extraWidths     = { [mainHandColumnIndex] = {}, [offHandColumnIndex] = {} }
		for part = 1, ZJCreatureInfo_Private_ExtraTextParts do
			build.extraWidths[mainHandColumnIndex][part] = 0
			build.extraWidths[offHandColumnIndex][part] = 0
		end
		build.extraIconCounts = { [mainHandColumnIndex] = 0, [offHandColumnIndex] = 0 }

		-- The widest text that isn't a roll, (a spell / item name, "Immune"): it starts where the rolls
		-- do, and runs over the sub-columns behind them
		build.spanWidths = { [mainHandColumnIndex] = 0, [offHandColumnIndex] = 0 }

		local measureHand = function(columnIndex, rollString, damageString, spans, handDisplay)
			if not spans then
				build.rollWidths[columnIndex] = math.max(build.rollWidths[columnIndex], (measure(rollString)))
			elseif rollString ~= "" then
				build.spanWidths[columnIndex] = math.max(build.spanWidths[columnIndex], (measure(rollString)))
			end
			if damageString ~= "" then
				build.damageWidths[columnIndex] = math.max(build.damageWidths[columnIndex], (measure(damageString)))
			end
			if handDisplay ~= nil then
				build.typeIconCounts[columnIndex] = math.max(build.typeIconCounts[columnIndex], #handDisplay.typeIcons)
				build.extraIconCounts[columnIndex] = math.max(build.extraIconCounts[columnIndex], #handDisplay.extraIcons)
				local widths = build.extraWidths[columnIndex]
				for part, text in ipairs(handDisplay.extraTexts) do
					if text ~= "" then
						widths[part] = math.max(widths[part], (measure(text)))
					end
				end
			end
		end

		-- Stores the icons and extra damage of a hand in a list entry. `dim` => greyed out, like the row's text
		local setHandDisplay = function(entry, columnIndex, handDisplay, dim)
			if handDisplay == nil then return end
			handDisplay.reverse = reverse
			handDisplay.dim = dim
			if dim then
				for part, text in ipairs(handDisplay.extraTexts) do
					if text ~= "" then
						handDisplay.extraTexts[part] = dimColorStr..text
					end
				end
			end
			entry[handDisplayEntryIndexes[columnIndex]] = handDisplay
		end

		-- Measures a row, and returns its list entry
		local calculate = function(columnsText)

			---------------------------------
			-- Calculate column dimensions --
			---------------------------------

			local columnsDimensions = {}
			local infoListTableEntry = {}

			for i, columnText in ipairs(columnsText) do
				local columnW, columnH = measure(columnText)
				columnsDimensions[i] = { columnW, columnH }
				infoListTableEntry[i] = columnText
			end

			infoListTableEntry[mainHandDamageEntryIndex] = ""
			infoListTableEntry[offHandDamageEntryIndex] = ""
			infoListTableEntry[reachEntryIndex] = ""

			-----------------------
			-- Apply column pads --
			-----------------------

			local divider1ColumnDimensions = columnsDimensions[divider1ColumnIndex]
			divider1ColumnDimensions[1] = divider1ColumnDimensions[1] + divider1ColumnW

			local divider2ColumnDimensions = columnsDimensions[divider2ColumnIndex]
			if divider2ColumnDimensions[1] > 0 then
				divider2ColumnDimensions[1] = divider2ColumnPadLeft + divider2ColumnW + divider2ColumnDimensions[1]
			end

			---------------------------------------------
			-- Calculate max column widths and heights --
			---------------------------------------------

			for i, columnDimensions in ipairs(columnsDimensions) do

				if columnDimensions[1] > columnWidths[i] then
					columnWidths[i] = columnDimensions[1]
				end

				if columnDimensions[2] > build.tallestRowHeight then
					build.tallestRowHeight = columnDimensions[2]
				end
			end

			return infoListTableEntry
		end

		-- Both panels have a row for every listed sprite, in the same order, so a sprite is on the same row in both
		for spriteIndex, selectedSprite in ipairs(selectedSprites) do

			-- Left panel:  Target vs Listed sprite
			-- Right panel: Listed sprite vs Target
			local attackerSprite = reverse and targetSprite or selectedSprite
			local defenderSprite = reverse and selectedSprite or targetSprite

			-- Left panel:  Is the target currently attacking this sprite?
			-- Right panel: Is this sprite currently attacking the target?
			local isAttacking = ZJCreatureInfo_Private_IsAttacking(attackerSprite, defenderSprite)

			-- Casting a spell at the defender counts as fighting it too, (for the timer bars and the compact popup)
			local isEngaging = isAttacking or ZJCreatureInfo_Private_IsCastingAt(attackerSprite, defenderSprite)

			local entry

			if compact and not isEngaging and not reverse then

				-- The compact popup lists the creatures fighting the target. The left panel has the target's chance to hit
				-- every one of them, greyed out for those it isn't attacking / casting at. The right panel only has the
				-- ones attacking it: a creature the target attacks without it fighting back leaves its row there empty.
				entry = calculate({"", "", ""})
				entry[attackIconEntryIndex] = false
			else
				local dim = (reverse and dimRowsLeft or dimRowsRight)[spriteIndex]

				local rightHandString, rightHandRollString, rightHandDamageString, rightHandSpans = "", "", "", true
				local leftHandString, leftHandRollString, leftHandDamageString, leftHandSpans = "", "", "", true
				local rightHandDisplay, leftHandDisplay = nil, nil
				local rightHandIneffective, leftHandIneffective = false, false

				local attackerIsCasting = targetIsCasting
				local attackerActionIcon = targetActionIcon
				if not reverse then
					attackerActionIcon = ZJCreatureInfo_Private_GetActionIcon(attackerSprite)
					attackerIsCasting = attackerActionIcon == 2 or attackerActionIcon == 3
				end

				if attackerIsCasting then

					-- A creature that is casting a spell / using an item isn't swinging its weapon: the roll it needs to hit and
					-- its weapon damage are replaced by the name of the spell / item. In the left panel that name is in the header.
					if not reverse then
						local actionName = ZJCreatureInfo_Private_GetActionName(attackerSprite)
						if actionName ~= nil then
							rightHandString = string.format(" %s%s", dim and dimColorStr or "", actionName)
							rightHandRollString = rightHandString
						end

						-- With the spell / item icon in front of it
						rightHandDisplay = {
							["typeIcons"]  = { attackerActionIcon == 3 and 7 or 6 },
							["extraTexts"] = ZJCreatureInfo_Private_NoExtraTexts(),
							["extraIcons"] = {},
						}
					end
				else
					local rightHandChance, rightHandDamage
					rightHandChance, rightHandIneffective, _, rightHandDamage, rightHandDisplay =
						ZJCreatureInfo_Private_GetWeaponHitChance(attackerSprite, defenderSprite, false)

					rightHandString, rightHandRollString, rightHandDamageString, rightHandSpans = formatChanceStr(
						rightHandChance, rightHandIneffective, not reverse and rightHandDamage or nil, dim)

					if EEex.CanAttackWithLeftHand(attackerSprite) then

						local leftHandChance, leftHandDamage
						leftHandChance, leftHandIneffective, _, leftHandDamage, leftHandDisplay =
							ZJCreatureInfo_Private_GetWeaponHitChance(attackerSprite, defenderSprite, true)

						leftHandString, leftHandRollString, leftHandDamageString, leftHandSpans = formatChanceStr(
							leftHandChance, leftHandIneffective, not reverse and leftHandDamage or nil, dim)
					end

					-- What is behind the damage is left out with it: in the left panel, and where "Immune" replaces it
					if reverse or rightHandDamageString == "" then rightHandDisplay = nil end
					if reverse or leftHandDamageString == "" then leftHandDisplay = nil end

					-- An immune target isn't hurt by the extra damage of a hit either
					if rightHandIneffective and rightHandDisplay ~= nil then
						rightHandDisplay.extraTexts, rightHandDisplay.extraIcons = ZJCreatureInfo_Private_NoExtraTexts(), {}
					end
					if leftHandIneffective and leftHandDisplay ~= nil then
						leftHandDisplay.extraTexts, leftHandDisplay.extraIcons = ZJCreatureInfo_Private_NoExtraTexts(), {}
					end

					for _, handDisplay in pairs({ rightHandDisplay, leftHandDisplay }) do
						for part, text in ipairs(handDisplay.extraTexts) do
							handDisplay.extraTexts[part] = ZJCreatureInfo_Private_ColorResistance(text,
								dim and dimResistLessColorStr or resistLessColorStr, dim and dimResistMoreColorStr or resistMoreColorStr, dim and dimColorStr or "")
						end
					end
				end

				measureHand(mainHandColumnIndex, rightHandRollString, rightHandDamageString, rightHandSpans, rightHandDisplay)
				measureHand(offHandColumnIndex, leftHandRollString, leftHandDamageString, leftHandSpans, leftHandDisplay)

				-- The columns are sized for the roll and the damage next to each other
				entry = calculate({
					[nameColumnIndex]     = string.format("%s%s ", dim and dimColorStr or "", selectedSprite:getName()),
					[mainHandColumnIndex] = rightHandString,
					[offHandColumnIndex]  = leftHandString,
				})

				setHandDisplay(entry, mainHandColumnIndex, rightHandDisplay, dim)
				setHandDisplay(entry, offHandColumnIndex, leftHandDisplay, dim)

				-- They are drawn by separate items
				entry[mainHandColumnIndex]      = rightHandRollString
				entry[mainHandDamageEntryIndex] = rightHandDamageString
				entry[offHandColumnIndex]       = leftHandRollString
				entry[offHandDamageEntryIndex]  = leftHandDamageString

				-- The right panel ends with how far the creature has to walk before it can attack the target. A creature that
				-- is casting a spell / using an item, (its row shows the spell), how far before it can cast it, measured with
				-- the spell's range to what the spell is aimed at.
				if showDistance and not reverse and not compact then
					-- Having to walk first is bad for the attacker: the "Bad Color" for the party's side
					local attackerIsFriendly = ZJCreatureInfo_Private_IsCompactTarget(attackerSprite)
					local walkColorStr = attackerIsFriendly
						and (dim and dimWorseColorStr or worseColorStr)
						or  (dim and dimBetterColorStr or betterColorStr)
					local reachString = attackerIsCasting
						and ZJCreatureInfo_Private_GetCastReachText(attackerSprite, walkColorStr)
						or  ZJCreatureInfo_Private_GetAttackReachText(attackerSprite, defenderSprite, walkColorStr)
					entry[reachEntryIndex] = reachString
					if reachString ~= "" then
						build.reachW = math.max(build.reachW, (measure(reachString)))
					end
				end

				-- The left list has an icon in front of the names the target is attacking / casting at, for what it attacks
				-- them with. The right list has no need for it: there the icon of each hand is in front of its roll.
				-- Every row of the compact popup is an ongoing attack / cast, the icon would only repeat that.
				local attackIcon = false
				if reverse and not compact then
					if isAttacking then
						attackIcon = targetTypeIcon
					elseif ZJCreatureInfo_Private_IsCastingSpellAt(attackerSprite, defenderSprite) then
						attackIcon = targetActionIcon == 3 and 7 or 6
					end
				end

				entry[attackIconEntryIndex] = attackIcon
				build.anyAttackIcon = build.anyAttackIcon or attackIcon ~= false

				-- The left panel shows the target's timer bars below the sprite it is attacking / casting at
				if reverse and isEngaging and build.targetBarsSpriteIndex == nil then
					build.targetBarsSpriteIndex = spriteIndex
				end

				-- The right panel shows the attack round of every listed sprite that is attacking the target, and the
				-- spell cooldown of every listed sprite, (a spell cast at a point has no target to check against)
				if showRowTimers and not reverse and rowBarsCount < ZJCreatureInfo_Private_MaxRowBars then
					local rowBars = ZJCreatureInfo_Private_GetRowBars(selectedSprite, isAttacking)
					if rowBars[1] ~= nil then
						rowBarsCount = rowBarsCount + 1
						build.rowBars[spriteIndex] = rowBars
						build.maxRowBars = math.max(build.maxRowBars, #rowBars)
					end
				end
			end

			table.insert(build.entries, entry)
		end

		-- A hand's column has to fit the widest of each of its sub-columns next to each other, which can be on different
		-- rows. Stores where each sub-column starts, (from the left of the column), for the layout of its items.
		local fitHand = function(columnIndex, padW)

			local x = padW
			local offsets = {}

			-- The icons come first: the damage type(s) of the weapon, or the spell / item icon
			offsets.typeIcons = x + spaceW
			if build.typeIconCounts[columnIndex] > 0 then
				x = offsets.typeIcons + build.typeIconCounts[columnIndex] * handIconSize
			end

			offsets.roll = x
			x = offsets.roll + build.rollWidths[columnIndex]

			offsets.damage = x + hitDamageGapW
			if build.damageWidths[columnIndex] > 0 then
				x = offsets.damage + build.damageWidths[columnIndex]
			end

			-- The parts of the extra damage with the element icons between them, "+1D6 [cold] -50%"
			offsets.extraTexts, offsets.extraIcons = {}, {}
			for part = 1, ZJCreatureInfo_Private_ExtraTextParts do
				offsets.extraTexts[part] = x + (part == 1 and hitDamageGapW or handIconGapW)
				if build.extraWidths[columnIndex][part] > 0 then
					x = offsets.extraTexts[part] + build.extraWidths[columnIndex][part]
				end
				if part <= ZJCreatureInfo_Private_MaxHandIcons then
					offsets.extraIcons[part] = x + handIconGapW
					if build.extraIconCounts[columnIndex] >= part then
						x = offsets.extraIcons[part] + handIconSize
					end
				end
			end

			build.handOffsets[columnIndex] = offsets

			-- The text that isn't a roll starts where the rolls do
			x = math.max(x, offsets.roll + build.spanWidths[columnIndex])

			-- Only widen the column if it has something besides the rolls
			if x > padW + build.rollWidths[columnIndex] then
				columnWidths[columnIndex] = math.max(columnWidths[columnIndex], x)
			end
		end

		build.handOffsets = {}
		fitHand(mainHandColumnIndex, divider1ColumnW)
		fitHand(offHandColumnIndex, divider2ColumnPadLeft + divider2ColumnW)

		return build
	end

	local builds = {}
	for panelIndex, panel in ipairs(panels) do
		builds[panelIndex] = buildPanel(panel, panelIndex == 1)
	end

	-----------------------------------------
	--     Calculate shared dimensions     --
	-----------------------------------------

	-- The header keeps its height when it has no text
	-- `maxHeaderLabelH` used in layout
	local _, minHeaderLabelH = measure("X")
	local maxHeaderLabelH = minHeaderLabelH

	-- The rows of both panels are the same height so they line up
	local tallestRowHeight = 0

	for panelIndex, build in ipairs(builds) do

		build.labelText = labelTexts[panelIndex]

		local labelW, labelH = measure(build.labelText)
		build.labelW = labelW

		maxHeaderLabelH = math.max(maxHeaderLabelH, labelH)
		tallestRowHeight = math.max(tallestRowHeight, build.tallestRowHeight)
	end

	-- The target's name is the left header's first line, its attack lines are below it. The right header's line is
	-- empty, its spell effects, (armor class, defenses, spells), start at the top.
	-- `targetNameW` and `headerTextH` used in layout
	local targetNameW = 0

	if targetNameText ~= "" then
		local nameW, nameH = measure(targetNameText)
		targetNameW = nameW
		maxHeaderLabelH = math.max(maxHeaderLabelH, nameH)
	end

	local headerTextH = maxHeaderLabelH

	-- The text of a row is at its top, the room below it is for the timer bars of the right panel.
	-- Every row is as tall as the row with the most bars, as a list's rows are all the same height.
	-- `textRowHeight` used in layout
	local textRowHeight = tallestRowHeight + rowHeightPad
	local maxRowBars = builds[2].maxRowBars

	-- The bars show where the target is in its attack round, spell cast, etc. Each is only present while it applies.
	-- They are stacked below the name of the sprite the target is attacking, in the left panel. If it isn't attacking
	-- any of the listed sprites, they are stacked below the left panel's header, which makes that header taller.
	-- `targetBars` and `targetBarsSpriteIndex` used in layout
	local targetBars = ZJCreatureInfo_Private_GetTargetBars(targetSprite)
	local targetBarsCount = #targetBars
	local targetBarsSpriteIndex = builds[1].targetBarsSpriteIndex
	local targetBarsHeaderH = 0

	if targetBarsCount > 0 then
		if targetBarsSpriteIndex ~= nil then
			maxRowBars = math.max(maxRowBars, targetBarsCount)
		else
			targetBarsHeaderH = targetBarsPadTop + targetBarsCount * targetBarH + (targetBarsCount - 1) * targetBarGap
		end
	end
	local rowBarsTotalH = 0

	if maxRowBars > 0 then
		rowBarsTotalH = rowBarsPadTop + maxRowBars * rowBarH + (maxRowBars - 1) * rowBarGap + rowBarsPadBottom
	end

	-- `rowHeight` and `attackIconSize` used in layout
	local rowHeight = textRowHeight + rowBarsTotalH
	local attackIconSize = textRowHeight


	-- Both lists have a row for every listed sprite
	-- `infoListH` used in layout
	local infoListH = #builds[1].entries * rowHeight

	-----------------------------------
	--     Finalize panel lists      --
	-----------------------------------

	ZJCreatureInfo_Private_Menu_TargetName = targetNameText
	ZJCreatureInfo_Private_Menu_TargetNameUD.text.point = fontPoint

	for _, textItemUD in ipairs(ZJCreatureInfo_Private_Menu_TargetAttackTextUDs) do
		textItemUD.text.point = fontPoint
	end

	for panelIndex, panel in ipairs(panels) do

		local build = builds[panelIndex]
		local columnWidths = build.columnWidths
		local columnUDs = panel.columnUDs

		_G[panel.tableVarName] = build.entries
		_G[panel.labelVarName] = build.labelText

		panel.labelUD.text.point = fontPoint
		panel.listUD.list.rowheight = rowHeight

		-- `totalHeaderW` used in layout
		local totalHeaderW = build.labelW

		if panelIndex == 1 then
			totalHeaderW = targetNameW
		end

		----------------------------------
		-- Reserve room for attack icon --
		----------------------------------

		if build.anyAttackIcon then
			columnWidths[nameColumnIndex] = columnWidths[nameColumnIndex] + attackIconSize + attackIconPadRight
		end

		-------------------------
		-- Calculate row width --
		-------------------------

		local rowWidth = 0
		for _, columnWidth in ipairs(columnWidths) do
			rowWidth = rowWidth + columnWidth
		end

		-- Close the list with a divider if the header is wide enough to leave room for it
		local divider3ColumnNeededW = divider3ColumnPadLeft + divider3ColumnW
		local divider3NeededRowWidth = rowWidth + divider3ColumnNeededW

		-- The distance column is behind that divider, so the divider is always there with it
		local reachTextX = divider3ColumnNeededW + spaceW
		if build.reachW > 0 then
			columnWidths[divider3ColumnIndex] = reachTextX + build.reachW
			rowWidth = rowWidth + columnWidths[divider3ColumnIndex]
		elseif totalHeaderW >= divider3NeededRowWidth then
			columnWidths[divider3ColumnIndex] = divider3ColumnNeededW
			rowWidth = divider3NeededRowWidth
		end

		local infoListW = math.max(rowWidth, 1) -- The width is divided by below

		---------------------------
		-- Adjust column layouts --
		---------------------------

		local nameColumnTextItem = columnUDs[nameColumnIndex].items
		nameColumnTextItem.text.point = fontPoint
		nameColumnTextItem.area.y = 0
		nameColumnTextItem.area.h = textRowHeight

		-- Only the left list has an icon in front of the names, (one label per color and the highlights, see
		-- ZJCreatureInfo_Private_IconFrame())
		if panelIndex == 1 then
			local nameColumnIconItem = nameColumnTextItem
			for _ = 1, ZJCreatureInfo_Private_IconLabelCount do
				nameColumnIconItem = nameColumnIconItem.next
				nameColumnIconItem.area.x = 0
				nameColumnIconItem.area.y = 0
				nameColumnIconItem.area.w = attackIconSize
				nameColumnIconItem.area.h = attackIconSize
			end
		end

		local divider1Item = columnUDs[divider1ColumnIndex].items
		divider1Item.area.w = divider1ColumnW

		local diver1TextItem = divider1Item.next
		diver1TextItem.area.x = divider1ColumnW

		local mainHandColumnTextItem = columnUDs[mainHandColumnIndex].items.next
		mainHandColumnTextItem.text.point = fontPoint
		mainHandColumnTextItem.area.y = 0
		mainHandColumnTextItem.area.h = textRowHeight

		-- Places the items of a hand's column: the icons in front of the roll, the roll, the damage, the extra damage
		-- and the extra damage icons. Returns the last of them.
		local layoutHandItems = function(rollTextItem, columnIndex)

			local offsets = build.handOffsets[columnIndex]
			local iconY = math.floor((textRowHeight - handIconSize) / 2)

			rollTextItem.area.x = offsets.roll

			local damageItem = rollTextItem.next
			damageItem.text.point = fontPoint
			damageItem.area.x = offsets.damage
			damageItem.area.y = 0
			damageItem.area.h = textRowHeight

			local item = damageItem

			-- One label per color and the highlights for every slot, (see ZJCreatureInfo_Private_IconFrame())
			for slot = 1, ZJCreatureInfo_Private_MaxHandIcons do
				for _ = 1, ZJCreatureInfo_Private_IconLabelCount do
					item = item.next
					item.area.x = offsets.typeIcons + (slot - 1) * handIconSize
					item.area.y = iconY
					item.area.w = handIconSize
					item.area.h = handIconSize
				end
			end

			-- The extra damage: its first part, the element icons, then the other parts, (the order of the menu's items)
			item = item.next
			item.text.point = fontPoint
			item.area.x = offsets.extraTexts[1]
			item.area.y = 0
			item.area.h = textRowHeight

			for slot = 1, ZJCreatureInfo_Private_MaxHandIcons do
				item = item.next
				item.area.x = offsets.extraIcons[slot]
				item.area.y = iconY
				item.area.w = handIconSize
				item.area.h = handIconSize
			end

			for part = 2, ZJCreatureInfo_Private_ExtraTextParts do
				item = item.next
				item.text.point = fontPoint
				item.area.x = offsets.extraTexts[part]
				item.area.y = 0
				item.area.h = textRowHeight
			end

			return item
		end

		layoutHandItems(mainHandColumnTextItem, mainHandColumnIndex)

		local divider2Item = columnUDs[divider2ColumnIndex].items
		divider2Item.area.x = columnWidths[divider2ColumnIndex] > 0 and divider2ColumnPadLeft or 0
		divider2Item.area.w = columnWidths[divider2ColumnIndex] > 0 and divider2ColumnW or 0

		local diver2TextItem = divider2Item.next
		diver2TextItem.area.x = divider2ColumnPadLeft + divider2ColumnW

		local offHandColumnTextItem = columnUDs[offHandColumnIndex].items.next
		offHandColumnTextItem.text.point = fontPoint
		offHandColumnTextItem.area.y = 0
		offHandColumnTextItem.area.h = textRowHeight

		layoutHandItems(offHandColumnTextItem, offHandColumnIndex)

		local divider3Item = columnUDs[divider3ColumnIndex].items
		divider3Item.area.x = columnWidths[divider3ColumnIndex] > 0 and divider3ColumnPadLeft or 0
		divider3Item.area.w = columnWidths[divider3ColumnIndex] > 0 and divider3ColumnW or 0

		-- The right list's distance column
		local reachTextItem = divider3Item.next
		if reachTextItem ~= nil then
			reachTextItem.text.point = fontPoint
			reachTextItem.area.x = reachTextX
			reachTextItem.area.y = 0
			reachTextItem.area.h = textRowHeight
		end

		-----------------------------------------------------------------------------
		-- Convert and set calculated column lengths to percentages for the engine --
		-----------------------------------------------------------------------------

		local columnWidthPercentages = {}

		while true do

			local needGrow = false
			local totalPercent = 0

			for i, columnWidth in ipairs(columnWidths) do

				local columnWidthPercent = math.ceil(columnWidth * 100 / infoListW)
				local resultingColumnWidth = math.floor(infoListW * columnWidthPercent / 100)

				columnWidthPercentages[i] = columnWidthPercent
				totalPercent = totalPercent + columnWidthPercent

				if resultingColumnWidth < columnWidth then
					needGrow = true
					break
				end
			end

			if needGrow or totalPercent > 100 then
				infoListW = infoListW + 1
			else
				break
			end
		end

		for i, columnUD in ipairs(columnUDs) do
			EEex_Menu_SetItemVariant(columnUD.reference_width, columnWidthPercentages[i])
		end

		build.infoListW = infoListW
		build.panelW = math.max(totalHeaderW, infoListW)
	end

	----------------------------------
	--      Lay out spell effects    --
	----------------------------------

	-- Below the right panel's header, one per line: the target's armor class against each physical damage type,
	-- "AC: [sword]:5 [mace]:3 [spear]:5 [bow]:5", its resistances, and the spells affecting it.
	-- A line that is wider than the panel widens it.
	-- `spellEffectsText`, `spellEffectsW` and `spellEffectsH` used in layout
	local spellEffectsText = ""
	local spellEffectsW = 0
	local spellEffectsH = 0
	local spellEffectsLineH = 0
	local spellEffectIconSlots = {}       -- Array of { frame, line index }, the element icons in front of the resistance lines
	local spellEffectWeaponIconSlots = {} -- Array of { icon, line index, x }, the weapon icons, x from the start of the line

	-- Spaces where an icon goes
	local iconIndent = nil
	local getIconIndent = function()
		if iconIndent == nil then
			local spaceW = math.max(1, measure("X X") - measure("XX"))
			iconIndent = string.rep(" ", math.ceil((handIconSize + 3) / spaceW))
		end
		return iconIndent
	end

	-- The width of `text` with its trailing spaces, (where the next icon / text on the line starts)
	local measureStart = function(text)
		return measure(text.."X") - measure("X")
	end

	local lines = {}

	if #targetArmorClasses > 0 then
		local lineText = uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ArmorClass"]
		for _, entry in ipairs(targetArmorClasses) do
			lineText = lineText.." "
			-- Damage types that share a value, (mace and fist), have their icons side by side
			for _, icon in ipairs(entry[1]) do
				if #spellEffectWeaponIconSlots < ZJCreatureInfo_Private_MaxEffectWeaponIcons then
					table.insert(spellEffectWeaponIconSlots, { icon, #lines + 1, measureStart(lineText) })
				end
				lineText = lineText..getIconIndent()
			end
			lineText = lineText..string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ArmorClassValue"], entry[2])
		end
		table.insert(lines, lineText)
	end

	-- The stoneskins and mirror images below it
	if targetDefensesText ~= "" then
		table.insert(lines, targetDefensesText)
	end

	-- The immunity lines, (array of { line index, info }), are broken to fit the panel once the other lines are in
	local wrapEntries = {}

	-- The resistance lines start with spaces where their element's icon goes, (a line without an icon too, so they
	-- line up)
	for i, lineText in ipairs(spellEffectNames) do
		if spellEffectWraps[i] ~= nil then
			table.insert(wrapEntries, { #lines + 1, spellEffectWraps[i] })
		end
		-- A resistance takes damage away, ("-50%"), a negative one adds it, ("+25%"), colored for the target's side as
		-- behind a weapon's damage
		lineText = ZJCreatureInfo_Private_ColorResistance(lineText, resistLessColorStr, resistMoreColorStr, "")
		local lineIndex = #lines + 1
		local icon = spellEffectIcons[i]
		if icon ~= nil then
			lineText = getIconIndent()..lineText
			if type(icon) == "number" and #spellEffectIconSlots < ZJCreatureInfo_Private_MaxEffectIcons then
				table.insert(spellEffectIconSlots, { icon, lineIndex })
			elseif type(icon) == "table" and #spellEffectWeaponIconSlots < ZJCreatureInfo_Private_MaxEffectWeaponIcons then
				table.insert(spellEffectWeaponIconSlots, { icon.weapon, lineIndex, 0 })
			end
		end
		lines[lineIndex] = lineText
	end

	-- Then the spells an enemy has left, in the order its scripts cast them, below a heading and indented
	for _, entry in ipairs(spellsLeftLines) do
		table.insert(lines, entry[2] and getIconIndent()..entry[1] or entry[1])
	end

	-- Last, the items an enemy carries that it can use, (potions, wands, scrolls), in the order its scripts use them,
	-- below a heading and indented. The party's side isn't given them: its inventory is there to look at.
	if not targetIsFriendly and ZJCreatureInfo_Private_ShowUsableItems:get() ~= 0 then
		local ok, itemLines = pcall(ZJCreatureInfo_Private_GetUsableItemLines, targetSprite)
		if ok then
			for _, entry in ipairs(itemLines) do
				table.insert(lines, entry[2] and getIconIndent()..entry[1] or entry[1])
			end
		end
	end

	-- An immunity line doesn't widen the panel: it is broken to the width of the panel and the other lines, (at least 20
	-- font points wide), into indented lines, (see ZJCreatureInfo_Private_PackImmunityLine()). Nothing that comes after
	-- them has an icon slot, so the indexes stay right.
	if #wrapEntries > 0 then
		local wrapAt = {}
		for _, entry in ipairs(wrapEntries) do wrapAt[entry[1]] = entry[2] end
		local wrapW = math.max(builds[2].panelW or 0, fontPoint * 20)
		for i, lineText in ipairs(lines) do
			if wrapAt[i] == nil then wrapW = math.max(wrapW, (measure(lineText))) end
		end
		local measureW = function(text) return (measure(text)) end
		local newLines = {}
		for i, lineText in ipairs(lines) do
			local info = wrapAt[i]
			if info == nil then
				table.insert(newLines, lineText)
			else
				for _, packedText in ipairs(ZJCreatureInfo_Private_PackImmunityLine(info, measureW, wrapW)) do
					table.insert(newLines, packedText)
				end
			end
		end
		lines = newLines
	end

	if #lines > 0 then

		for _, lineText in ipairs(lines) do
			spellEffectsW = math.max(spellEffectsW, (measure(lineText)))
		end

		-- Room for rounding, so the engine doesn't wrap a line that just fits a second time
		spellEffectsW = spellEffectsW + 2
		spellEffectsText = table.concat(lines, "\n")

		local _, textH = EEex_Menu_GetTextWidthHeight(spellEffectsText, styles["normal"].font, fontPoint,
			styles["normal"].useFontZoom, spellEffectsW)
		spellEffectsH = textH
		spellEffectsLineH = textH / #lines

		builds[2].panelW = math.max(builds[2].panelW, spellEffectsW)
	end

	ZJCreatureInfo_Private_Menu_EffectIcons = {}
	for slot, entry in ipairs(spellEffectIconSlots) do
		ZJCreatureInfo_Private_Menu_EffectIcons[slot] = entry[1]
	end
	ZJCreatureInfo_Private_Menu_EffectWeaponIcons = {}
	for slot, entry in ipairs(spellEffectWeaponIconSlots) do
		ZJCreatureInfo_Private_Menu_EffectWeaponIcons[slot] = entry[1]
	end

	ZJCreatureInfo_Private_Menu_SpellEffects = spellEffectsText
	ZJCreatureInfo_Private_Menu_SpellEffectsUD.text.point = fontPoint

	----------------------------------
	--      Lay out attack lines     --
	----------------------------------

	-- Attacks are on the left, defenses on the right: below the target's name in the left panel's header, its THAC0
	-- and its damage, (what it attacks with, see targetAttackHands, is drawn on the damage line by its own items).
	-- A line that is wider than the panel widens it.
	-- `attackLinesText`, `attackLinesW`, `attackLinesH`, `attackLinesLineH`, `damageLineIndex` and `damageLineX` used in layout
	local attackLines = {}
	local attackLinesText = ""
	local attackLinesW = 0
	local attackLinesH = 0
	local attackLinesLineH = 0
	local damageLineIndex = nil -- The line the target's damage, (targetAttackHands), is drawn on
	local damageLineX = 0       -- Where on that line the damage starts

	if targetTHAC0Text ~= nil then
		table.insert(attackLines, string.format(uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_THAC0"], targetTHAC0Text))
	end

	-- A spell / item the target is using takes the place of its damage, without the label
	if #targetAttackHands > 0 then
		-- (A space keeps the line, an empty one could be dropped)
		local lineText = targetIsCasting and " " or uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Damage"].." "
		table.insert(attackLines, lineText)
		damageLineIndex = #attackLines
		damageLineX = targetIsCasting and 0 or measureStart(lineText)
	end

	if #attackLines > 0 then

		for i, lineText in ipairs(attackLines) do
			local lineW = measure(lineText)
			if i == damageLineIndex then
				lineW = damageLineX + targetAttackW
			end
			attackLinesW = math.max(attackLinesW, lineW)
		end

		-- Room for rounding, so the engine doesn't wrap a line that just fits a second time
		attackLinesW = attackLinesW + 2
		attackLinesText = table.concat(attackLines, "\n")

		local _, textH = EEex_Menu_GetTextWidthHeight(attackLinesText, styles["normal"].font, fontPoint,
			styles["normal"].useFontZoom, attackLinesW)
		attackLinesH = textH
		attackLinesLineH = textH / #attackLines

		builds[1].panelW = math.max(builds[1].panelW, attackLinesW)
	end

	ZJCreatureInfo_Private_Menu_AttackLines = attackLinesText
	ZJCreatureInfo_Private_Menu_AttackLinesUD.text.point = fontPoint

	----------------------------
	--     Layout panels      --
	----------------------------

	local headerY = backgroundPad

	-- The left header's lines are followed by its target bars, the right header's line by its spell effects, the
	-- separator is below whichever side is taller
	-- `headerHorizontalSepY` and `infoListY` used in layout
	-- The right header's line is empty, (the defenses are below the armor class line), the spell effects take its place
	-- `spellEffectsY` used in layout
	local rightHeaderLineH = labelTexts[2] ~= "" and maxHeaderLabelH or 0
	local spellEffectsY = headerY + rightHeaderLineH
	-- The attack lines are below the target's name, the target bars below them
	-- `attackLinesY` and `leftHeaderBottomY` used in layout
	local attackLinesY = headerY + headerTextH
	local leftHeaderBottomY = attackLinesY + attackLinesH
	local headerHorizontalSepY = math.max(leftHeaderBottomY + targetBarsHeaderH, spellEffectsY + spellEffectsH)
		+ headerHorizontalSepPadTop
	local infoListY = headerHorizontalSepY + headerHorizontalSepH + headerHorizontalSepPadBottom

	local panelX = backgroundPad

	for panelIndex, panel in ipairs(panels) do

		local build = builds[panelIndex]

		if panelIndex > 1 then
			-- The separator runs from the top of the headers to the bottom of the lists
			local panelSeparatorX = panelX + panelGap
			local panelSeparatorH = infoListY + infoListH - headerY
			Infinity_SetArea("ZJCreatureInfo_Menu_PanelSeparator", panelSeparatorX, headerY, panelSeparatorW, panelSeparatorH)
			panelX = panelSeparatorX + panelSeparatorW + panelGap
		end

		build.panelX = panelX

		local headerLabelX = panelX
		local headerLabelY = headerY

		Infinity_SetArea(panel.labelName, headerLabelX, headerLabelY, build.labelW, maxHeaderLabelH)

		if panelIndex == 1 then

			Infinity_SetArea("ZJCreatureInfo_Menu_TargetName", panelX, headerY, targetNameW, maxHeaderLabelH)
			Infinity_SetArea("ZJCreatureInfo_Menu_AttackLines", panelX, attackLinesY, attackLinesW, attackLinesH)

			-- What the target attacks with is on the damage line of the attack lines
			local attackX = panelX + damageLineX
			local lineH = attackLinesLineH
			local line2Y = math.floor(attackLinesY + ((damageLineIndex or 1) - 1) * lineH)
			local iconY = line2Y + math.floor((lineH - handIconSize) / 2)

			for handIndex = 1, 2 do

				local hand = targetAttackHands[handIndex]
				local handState = ZJCreatureInfo_Private_Menu_TargetAttack[handIndex]
				local itemPrefix = "ZJCreatureInfo_Menu_TargetAttack"..handIndex

				handState.text  = hand and hand.text or ""
				handState.icons = hand and hand.icons or {}
				handState.extras = hand and hand.extras or ZJCreatureInfo_Private_NoExtraTexts()
				handState.extraIcons = hand and hand.extraIcons or {}

				if hand ~= nil then
					Infinity_SetArea(itemPrefix.."Text", attackX + hand.textX, line2Y, hand.textW, lineH)
					for part = 1, ZJCreatureInfo_Private_ExtraTextParts do
						Infinity_SetArea(itemPrefix.."Extra"..part, attackX + hand.extraXs[part], line2Y, hand.extraWs[part], lineH)
					end
					for slot = 1, ZJCreatureInfo_Private_MaxHandIcons do
						-- One label per color and the highlights, (see ZJCreatureInfo_Private_IconFrame())
						for color = 1, #ZJBarColors_Colors + 1 do
							local suffix = color <= #ZJBarColors_Colors and color or "H"
							Infinity_SetArea(itemPrefix.."Icon"..slot.."_"..suffix, attackX + hand.iconsX + (slot - 1) * handIconSize, iconY, handIconSize, handIconSize)
						end
						Infinity_SetArea(itemPrefix.."ExtraIcon"..slot, attackX + hand.extraIconXs[slot], iconY, handIconSize, handIconSize)
					end
				end
			end

			local separatorX = targetAttackSeparatorXs[1]
			ZJCreatureInfo_Private_Menu_TargetAttackSeparator = separatorX and targetAttackSeparatorStr or ""
			if separatorX ~= nil then
				Infinity_SetArea("ZJCreatureInfo_Menu_TargetAttackSeparator", attackX + separatorX, line2Y,
					measure(targetAttackSeparatorStr), lineH)
			end
		end

		if panelIndex == 2 then

			Infinity_SetArea("ZJCreatureInfo_Menu_SpellEffects", panelX, spellEffectsY, spellEffectsW, spellEffectsH)
			-- The element icons, in the room the resistance lines leave in front, centered on their line
			for slot, entry in ipairs(spellEffectIconSlots) do
				local iconY = spellEffectsY + (entry[2] - 1) * spellEffectsLineH + (spellEffectsLineH - handIconSize) / 2
				Infinity_SetArea("ZJCreatureInfo_Menu_EffectIcon"..slot, panelX, math.floor(iconY), handIconSize, handIconSize)
			end
			-- The weapon icons the same way, (on the armor class line between the values), one label per color and the
			-- highlights, (see ZJCreatureInfo_Private_IconFrame())
			for slot, entry in ipairs(spellEffectWeaponIconSlots) do
				local iconY = spellEffectsY + (entry[2] - 1) * spellEffectsLineH + (spellEffectsLineH - handIconSize) / 2
				for color = 1, #ZJBarColors_Colors + 1 do
					local suffix = color <= #ZJBarColors_Colors and color or "H"
					Infinity_SetArea("ZJCreatureInfo_Menu_EffectWeaponIcon"..slot.."_"..suffix, panelX + math.floor(entry[3]), math.floor(iconY), handIconSize, handIconSize)
				end
			end
		end

		Infinity_SetArea(panel.listName, panelX, infoListY, build.infoListW, infoListH)

		panelX = panelX + build.panelW
	end

	-- `backgroundWidth` used in layout
	local backgroundWidth = panelX + backgroundPad

	------------------------------------
	--     Layout label separator     --
	------------------------------------

	local headerHorizontalSepX = backgroundPad
	local headerHorizontalSepW = backgroundWidth - backgroundPad * 2

	Infinity_SetArea("ZJCreatureInfo_Menu_LabelSeparator", headerHorizontalSepX, headerHorizontalSepY, headerHorizontalSepW, headerHorizontalSepH)

	-------------------------------
	--     Layout background     --
	-------------------------------

	local backgroundHeight = infoListY + infoListH + backgroundPad

	local cursorX, cursorY = EEex_Menu_GetMousePos()
	local cursorCenterX, cursorCenterY, cursorW, cursorH = ZJCreatureInfo_Private_GetCursorRenderData()

	local cursorRenderX = cursorX - cursorCenterX
	local cursorRenderY = cursorY - cursorCenterY

	local backgroundX = cursorRenderX + cursorW + popupRightSideAdjust
	local backgroundY = cursorRenderY

	local screenW, screenH = Infinity_GetScreenSize()

	if backgroundX + backgroundWidth > screenW then
		backgroundX = cursorRenderX - backgroundWidth - popupLeftSideAdjust
	end

	-- Two panels can be wider than the room on either side of the cursor
	if backgroundX < 0 then
		backgroundX = math.max(0, screenW - backgroundWidth)
	end

	local backgroundBottom = backgroundY + backgroundHeight

	if backgroundBottom > screenH then
		backgroundY = backgroundY - (backgroundBottom - screenH)
	end

	Infinity_SetOffset("ZJCreatureInfo_Menu", backgroundX, backgroundY)
	Infinity_SetArea("ZJCreatureInfo_Menu_BackgroundRect", 0, 0, backgroundWidth, backgroundHeight)

	-------------------------
	--     Layout bars     --
	-------------------------

	local hideBar = function(barState)
		barState.track = false
		barState.fill = false
		for i in pairs(barState.markers) do
			barState.markers[i] = false
		end
	end

	-- Places the items of a bar, (`itemPrefix`.."Track" / "Fill" / "Marker<n>"), and enables them through `barState`
	local layoutBar = function(itemPrefix, barState, bar, barX, barY, barW, barH, markerW)

		barState.track = true
		Infinity_SetArea(itemPrefix.."Track", barX, barY, barW, barH)

		-- The bar fills from left to right
		local percentage = math.max(0, math.min(bar.percentage, 1))
		local fillW = math.floor(barW * percentage + 0.5)

		if fillW > 0 then
			barState.fill = true
			Infinity_SetArea(itemPrefix.."Fill", barX, barY, fillW, barH)
		end

		-- White ticks, (attack rolls / spell release)
		for i, value in ipairs(bar.markers) do

			if i > ZJCreatureInfo_Private_TargetBarMaxMarkers[bar.name] then break end

			local markerX = barX + math.floor(barW * value / 100 + 0.5) - math.floor(markerW / 2)
			markerX = math.max(barX, math.min(markerX, barX + barW - markerW))

			barState.markers[i] = true
			Infinity_SetArea(itemPrefix.."Marker"..i, markerX, barY, markerW, barH)
		end
	end

	-----------------
	-- Target bars --
	-----------------

	local targetBarStates = ZJCreatureInfo_Private_Menu_TargetBars

	for _, barName in ipairs(ZJCreatureInfo_Private_TargetBarNames) do
		hideBar(targetBarStates[barName])
	end

	-- The bars belong to the target, so they are in the left panel, which lists its attacks
	local targetBarX = builds[1].panelX
	local targetBarY, targetBarW, targetBarStepH, targetBarStepGap, targetBarStepMarkerW

	if targetBarsSpriteIndex ~= nil then
		-- Below the name of the sprite the target is attacking, laid out like the row bars of the right panel
		local rowY = infoListY + (targetBarsSpriteIndex - 1) * rowHeight
		targetBarY = rowY + textRowHeight + rowBarsPadTop
		targetBarW = math.max(builds[1].columnWidths[nameColumnIndex] - spaceW, 1)
		targetBarStepH, targetBarStepGap, targetBarStepMarkerW = rowBarH, rowBarGap, rowBarMarkerW
	else
		-- Below the panel's header, as wide as the panel
		targetBarY = leftHeaderBottomY + targetBarsPadTop
		targetBarW = builds[1].panelW
		targetBarStepH, targetBarStepGap, targetBarStepMarkerW = targetBarH, targetBarGap, targetBarMarkerW
	end

	for _, targetBar in ipairs(targetBars) do
		local barName = targetBar.name
		layoutBar("ZJCreatureInfo_Menu_Target"..barName.."Bar", targetBarStates[barName], targetBar,
			targetBarX, targetBarY, targetBarW, targetBarStepH, targetBarStepMarkerW)
		targetBarY = targetBarY + targetBarStepH + targetBarStepGap
	end

	--------------
	-- Row bars --
	--------------

	local rowBarStates = ZJCreatureInfo_Private_Menu_RowBars

	for _, rowBarState in ipairs(rowBarStates) do
		for _, barName in ipairs(ZJCreatureInfo_Private_RowBarNames) do
			hideBar(rowBarState[barName])
		end
	end

	-- The bars of a row are below its name in the right panel, and as wide as the name column, (less its trailing space)
	local rowBarX = builds[2].panelX
	local rowBarW = math.max(builds[2].columnWidths[nameColumnIndex] - spaceW, 1)

	-- Every row with bars uses the next set of bar items in the menu
	local rowBarSet = 0

	for spriteIndex = 1, #selectedSprites do

		local rowBars = builds[2].rowBars[spriteIndex]

		if rowBars ~= nil then

			rowBarSet = rowBarSet + 1

			local rowY = infoListY + (spriteIndex - 1) * rowHeight
			local rowBarY = rowY + textRowHeight + rowBarsPadTop

			for _, rowBar in ipairs(rowBars) do
				local barName = rowBar.name
				layoutBar("ZJCreatureInfo_Menu_Row"..rowBarSet..barName.."Bar", rowBarStates[rowBarSet][barName], rowBar,
					rowBarX, rowBarY, rowBarW, rowBarH, rowBarMarkerW)
				rowBarY = rowBarY + rowBarH + rowBarGap
			end
		end
	end
end

-- The panel's "show", (see ZJPopup_AddPanel()): called every frame while the "Popup Key" allows the popup and no panel that
-- comes first, (Casting Info), shows. Lays out and opens the popup over the creature under the cursor and returns true, or
-- closes it and returns false if there is nothing to show. The popup opens over any creature: the compact popup over an
-- ally, the full one over a hostile, (whatever the cursor's shape; its rows with the hit chances only with the attack
-- cursor), and over a neutral only with the attack cursor.
function ZJCreatureInfo_Private_Panel_Show()

	-- Only on the world screen, while its action bar is open
	if not ZJCreatureInfo_Private_Enabled or not ZJCreatureInfo_Private_ActionbarOpen then
		ZJCreatureInfo_Private_Menu_SetOpen(false)
		return false
	end

	local targetSprite = EEex_GameObject_GetUnderCursor()

	if not EEex_GameObject_IsSprite(targetSprite) then
		-- Hide the popup if no sprite is under the cursor
		ZJCreatureInfo_Private_LastTargetID = -1
		ZJCreatureInfo_Private_Menu_SetOpen(false)
		return false
	end

	local lastTargetId = ZJCreatureInfo_Private_LastTargetID
	local targetId = targetSprite.m_id
	ZJCreatureInfo_Private_LastTargetID = targetId

	local chitin = EngineGlobals.g_pBaldurChitin

	if (chitin.m_pObjectGame.m_nState ~= 2 and EEex_Key_IsDown(SDL_Keycode.SDLK_TAB)) or (B3EffectMenu_IsOpen ~= nil and B3EffectMenu_IsOpen()) then
		-- Hide the popup if a tooltip is being forced or the effect menu popup is open
		ZJCreatureInfo_Private_Menu_SetOpen(false)
		return false
	end

	local nCurrentCursor = chitin.m_pObjectCursor.nCurrentCursor
	local attackCursor = nCurrentCursor == 12 or (nCurrentCursor == 101 and EEex.IsDefaultAttackCursor())

	local selectedSprites, compact = ZJCreatureInfo_Private_GetRowSprites(targetSprite, attackCursor)

	if (selectedSprites[1] == nil and not compact) or not ZJCreatureInfo_Private_IsPopupAllowed(compact, targetSprite, attackCursor) then
		-- Hide the popup if no currently selected sprites are eligible, or the popup is turned off for this side, (or
		-- the target is a neutral without the attack cursor).
		-- The compact popup also opens over an ally that isn't fighting anyone: it then only has its headers, (the
		-- ally's weapon damage, timers and the spells affecting it).
		ZJCreatureInfo_Private_Menu_SetOpen(false)
		return false
	end

	local waiting = true

	-- Delay opening by 1 tick to wait for the cursor shape to update
	if targetId ~= lastTargetId or ZJCreatureInfo_Private_OpenDelayTarget == -1 then
		ZJCreatureInfo_Private_OpenDelayTarget = Infinity_GetFrameCounter() + 1
	elseif Infinity_GetFrameCounter() >= ZJCreatureInfo_Private_OpenDelayTarget then
		waiting = false
	end

	if waiting then

		-- Attempt to layout with the previous target if we are currently waiting
		local lastTarget = EEex_GameObject_Get(ZJCreatureInfo_Private_CurrentTargetID)
		local lastSelectedSprites, lastCompact
		if EEex_GameObject_IsSprite(lastTarget) then
			lastSelectedSprites, lastCompact = ZJCreatureInfo_Private_GetRowSprites(lastTarget, attackCursor)
		end

		if lastSelectedSprites ~= nil and (lastSelectedSprites[1] ~= nil or lastCompact)
			and ZJCreatureInfo_Private_IsPopupAllowed(lastCompact, lastTarget, attackCursor)
		then
			ZJCreatureInfo_Private_Layout(
				ZJCreatureInfo_Private_GetShownRowSprites(lastSelectedSprites, lastCompact, attackCursor), lastTarget, lastCompact)
		else
			ZJCreatureInfo_Private_Menu_SetOpen(false, true)
		end

		-- The creature is this panel's, even while it waits: no panel after it describes creatures
		return true
	end

	ZJCreatureInfo_Private_CurrentTargetID = targetId
	ZJCreatureInfo_Private_Layout(
		ZJCreatureInfo_Private_GetShownRowSprites(selectedSprites, compact, attackCursor), targetSprite, compact)
	ZJCreatureInfo_Private_Menu_SetOpen(true)
	return true
end

-- The panel's "hide": another panel shows, or the "Popup Key" doesn't allow the popup
function ZJCreatureInfo_Private_Panel_Hide()
	ZJCreatureInfo_Private_Menu_SetOpen(false)
end

-----------------------
-- ZJCreatureInfo_Menu --
-----------------------

ZJCreatureInfo_Private_Menu_AttackLines           = ""    -- The target's THAC0 and the "Damage:" label, below its name
ZJCreatureInfo_Private_Menu_TargetIsFriendly      = false -- Whether the target is on the party's side, (the colors are seen from the player)
ZJCreatureInfo_Private_Menu_AttackLinesUD         = nil   -- uiItem
ZJCreatureInfo_Private_Menu_SpellEffects          = ""    -- The spells affecting the target, one or more lines
ZJCreatureInfo_Private_Menu_SpellEffectsUD        = nil   -- uiItem
ZJCreatureInfo_Private_Menu_EffectIcons           = {}    -- [slot] = frame in ZJCREELM.BAM, the icons of the resistance lines
ZJCreatureInfo_Private_Menu_EffectWeaponIcons     = {}    -- [slot] = icon in ZJCREDMG.BAM, the weapon icons of the resistance lines
ZJCreatureInfo_Private_Menu_InfoList_SelectedRow  = 0
ZJCreatureInfo_Private_Menu_InfoList_Table        = {}    -- Left panel:  The target's attacks on the listed sprites
ZJCreatureInfo_Private_Menu_InfoList2_SelectedRow = 0
ZJCreatureInfo_Private_Menu_InfoList2_Table       = {}    -- Right panel: The listed sprites' attacks on the target
ZJCreatureInfo_Private_Menu_IsOpen                = false
ZJCreatureInfo_Private_Menu_Label                 = ""    -- Left panel's header
ZJCreatureInfo_Private_Menu_Label2                = ""    -- Right panel's header
ZJCreatureInfo_Private_Menu_Panels                = nil   -- table, see the main file loaded listener
ZJCreatureInfo_Private_Menu_TargetName            = ""    -- The target's name, at the start of the left panel's header
ZJCreatureInfo_Private_Menu_TargetNameUD          = nil   -- uiItem

-- What the target attacks with, below the target's name in the left panel's header: for each hand, its damage, the icons of
-- the damage type(s), (see ZJCreatureInfo_Private_DamageTypeIcons), the extra damage, and the icons of the elements
-- of that extra damage, (frames in ZJCREELM.BAM)
ZJCreatureInfo_Private_Menu_TargetAttack = {
	{ ["text"] = "", ["icons"] = {}, ["extras"] = ZJCreatureInfo_Private_NoExtraTexts(), ["extraIcons"] = {} },
	{ ["text"] = "", ["icons"] = {}, ["extras"] = ZJCreatureInfo_Private_NoExtraTexts(), ["extraIcons"] = {} },
}
ZJCreatureInfo_Private_Menu_TargetAttackSeparator = ""    -- Between the two hands
ZJCreatureInfo_Private_Menu_TargetAttackTextUDs   = {}    -- Array of uiItem, the text items of the above

-- Which items of a timer bar are shown: { track = boolean, fill = boolean, markers = { [markerIndex] = boolean } }
ZJCreatureInfo_Private_Menu_TargetBars            = {}    -- table, [barName] = bar state, below the left panel's header
ZJCreatureInfo_Private_Menu_RowBars               = {}    -- table, [bar set][barName] = bar state, below the right panel's names

for _, barName in ipairs(ZJCreatureInfo_Private_TargetBarNames) do
	ZJCreatureInfo_Private_Menu_TargetBars[barName] = { ["track"] = false, ["fill"] = false, ["markers"] = {} }
end

for rowBarSet = 1, ZJCreatureInfo_Private_MaxRowBars do
	local rowBarState = {}
	for _, barName in ipairs(ZJCreatureInfo_Private_RowBarNames) do
		rowBarState[barName] = { ["track"] = false, ["fill"] = false, ["markers"] = {} }
	end
	ZJCreatureInfo_Private_Menu_RowBars[rowBarSet] = rowBarState
end

-- The weapon / spell / item icons are plain white shapes in ZJCREDMG.BAM. ZJCreInf.menu has every icon label once per
-- color, (the bar colors, ZJBarCol.lua), each tinted with its color, and only the one of the icon's color option is
-- enabled. After them comes one more label with the icon's shading and highlights, (ZJCREDMH.BAM: partly see-through
-- greys, not tinted).
ZJCreatureInfo_Private_IconLabelCount = #ZJBarColors_Colors + 1

-- The frame in ZJCREDMG.BAM of `icon`: the target's attacks, (`reverse`), face one way, attacks on the target the other
function ZJCreatureInfo_Private_IconFrame(icon, reverse)
	return icon * 2 + (reverse and 0 or 1)
end

-- The color option value of an icon, (ZJCREDMG.BAM, tinted with one of the bar colors). The colors are seen from the
-- player: the attacks of the party's side are in the "Good Color", the attacks of the other side in the "Bad Color",
-- (ZJBarCol.lua). `reverse` => the target's attacks, else the attacks on the target.
function ZJCreatureInfo_Private_IconColor(reverse)
	local good = reverse == ZJCreatureInfo_Private_Menu_TargetIsFriendly
	return (good and ZJBarColors_BetterColor or ZJBarColors_WorseColor):get()
end

-- The color of the attacks on the target, for the weapon icons of the armor class / resistance lines: they work against them
function ZJCreatureInfo_Private_Menu_EffectWeaponIconColor()
	return ZJCreatureInfo_Private_IconColor(false)
end

-- The color of the target's attacks, for the icons on the damage line of the left panel's header
function ZJCreatureInfo_Private_Menu_TargetAttackIconColor()
	return ZJCreatureInfo_Private_IconColor(true)
end

-- The frame in ZJCREDMG.BAM of the icon in front of a name in the left list, nil if the row has none
function ZJCreatureInfo_Private_Menu_InfoList_RowIcon(infoListTable, rowNumber)
	local entry = infoListTable[rowNumber]
	local icon = entry and entry[4]
	if not icon then return nil end
	return ZJCreatureInfo_Private_IconFrame(icon, true) -- What the target does to the creature on the row
end

-- The frame in ZJCREDMG.BAM of an icon in front of the roll of a hand, nil if that slot isn't used
function ZJCreatureInfo_Private_Menu_InfoList_TypeIcon(infoListTable, rowNumber, handEntryIndex, slot)
	local entry = infoListTable[rowNumber]
	local handDisplay = entry and entry[handEntryIndex]
	local icon = handDisplay and handDisplay.typeIcons[slot]
	if icon == nil then return nil end
	return ZJCreatureInfo_Private_IconFrame(icon, handDisplay.reverse)
end

-- The color option value of the icons in front of the roll of a hand, (nil if the row has none)
function ZJCreatureInfo_Private_Menu_InfoList_TypeIconColor(infoListTable, rowNumber, handEntryIndex)
	local entry = infoListTable[rowNumber]
	local handDisplay = entry and entry[handEntryIndex]
	if handDisplay == nil then return nil end
	return ZJCreatureInfo_Private_IconColor(handDisplay.reverse)
end

-- The opacity of the icons in front of the roll of a hand: half on a greyed out row, so they look dimmed
function ZJCreatureInfo_Private_Menu_InfoList_TypeIconOpacity(infoListTable, rowNumber, handEntryIndex)
	local entry = infoListTable[rowNumber]
	local handDisplay = entry and entry[handEntryIndex]
	return (handDisplay and handDisplay.dim) and 128 or 255
end

-- Part `part` of the extra damage behind the damage of a hand, (see ZJCreatureInfo_Private_GetHandDisplay())
function ZJCreatureInfo_Private_Menu_InfoList_ExtraText(infoListTable, rowNumber, handEntryIndex, part)
	local entry = infoListTable[rowNumber]
	local handDisplay = entry and entry[handEntryIndex]
	return handDisplay and handDisplay.extraTexts[part] or ""
end

-- The frame in ZJCREELM.BAM of an extra damage icon behind the damage of a hand, nil if that slot isn't used
function ZJCreatureInfo_Private_Menu_InfoList_ExtraIcon(infoListTable, rowNumber, handEntryIndex, slot)
	local entry = infoListTable[rowNumber]
	local handDisplay = entry and entry[handEntryIndex]
	return handDisplay and handDisplay.extraIcons[slot] or nil
end

-----------
-- Range --
-----------

-- The ground the target's selected weapon reaches, drawn by ZJCreatureInfo_Menu_Range as a rectangle, (the engine's
-- CAIUtil::CountSquares() takes the larger of the horizontal distance in squares of 16 pixels and the vertical one in
-- squares of 12, see ZJCreatureInfo_Private_GetAttackReach()): an attacker swings at anyone standing in it.
--
-- A ranged attack, (ability type 2), gets a to-hit modifier for the distance to its target, which the rectangle is
-- split into bands of, square by square. This follows EEex's copy of the engine's roll, (adjustFakeAttackRoll() in
-- InfinityLoader's EEex.cpp, behind EEex.GetWeaponHitChance()): with dx / dy the difference in squares, (16 x 12 px)
-- and S = (personal space - 1) / 2 of both, less 1, (a byte, so -1 wraps to 255), D = dx*dx + dy*dy - S is
--   D < 4*4 => -8, D <= 32*32 => 0, D <= 64*64 => -2, further => -5
-- The -8 is the engine's "meleeing with a ranged weapon" penalty, which X-CLSERG.2DA lets some kits ignore for some
-- launchers, (EEex_Sprite_Hook_ShouldIgnoreMeleeingWithRangedPenalty()).
ZJCreatureInfo_Private_Menu_Range = { ["enabled"] = false }
ZJCreatureInfo_Private_Menu_RangeDrawing = false -- True while ZJCreatureInfo_Menu_Range is being drawn
ZJCreatureInfo_Private_RangeTargetPersonalSpace = 3 -- The reach depends on the target's size too: drawn for a man-sized one
ZJCreatureInfo_Private_RangeEdge = 2 -- The width of the rectangle's edges, in menu pixels
ZJCreatureInfo_Private_RangeFillAlpha = 40
ZJCreatureInfo_Private_RangeEdgeAlpha = 200
ZJCreatureInfo_Private_RangeMaxPenalty = 8 -- The biggest range penalty: the end of the "Bad Color" to "Good Color" scale

-- The bands are injected instances of ZJCreatureInfo_TEMPLATE_RangeBand, (ZJCreatureInfo_Private_InjectRangeBands()),
-- this many: a band the pool has no room for isn't drawn
ZJCreatureInfo_Private_RangeBandPoolSize = 384
ZJCreatureInfo_Private_RangeBandItems = {} -- [instance ID] = The injected uiItem
ZJCreatureInfo_Private_RangeBandFills = {} -- [instance ID] = The packed color of the band drawn by that instance
ZJCreatureInfo_Private_RangeBandCount = 0 -- The instances in use this frame, (1 to this)
ZJCreatureInfo_Private_RangeLayoutCache = {} -- The last ZJCreatureInfo_Private_GetRangeLayout(), by its arguments

-- Injects the band instances, (they go to the end of the menu, after its own items). Called whenever the menu file is
-- loaded.
function ZJCreatureInfo_Private_InjectRangeBands()
	ZJCreatureInfo_Private_RangeBandItems = {}
	ZJCreatureInfo_Private_RangeBandCount = 0
	for id = 1, ZJCreatureInfo_Private_RangeBandPoolSize do
		ZJCreatureInfo_Private_RangeBandItems[id] = EEex_Menu_InjectTemplateInstance(
			"ZJCreatureInfo_Menu_Range", "ZJCreatureInfo_TEMPLATE_RangeBand", id, 0, 0, 0, 0)
	end
end

-- The to-hit modifier of a ranged attack on a target `dx` / `dy` squares away, (see above). `closeModifier` is the
-- modifier up close: -8, or 0 for a kit that ignores it.
function ZJCreatureInfo_Private_GetRangeModifier(dx, dy, personalSpaceSum, closeModifier)
	local d = dx * dx + dy * dy - personalSpaceSum
	if d < 16 then return closeModifier end
	if d <= 1024 then return 0 end
	if d <= 4096 then return -2 end
	return -5
end

-- The bands of the ground within `reach` squares, as rectangles of squares around the attacker's, (offsets from it,
-- right / bottom included): { x1, x2, y1, y2, modifier }. A melee attack, (`ranged` false), is one band. A row of
-- squares is split where the modifier changes, and a row the same as the one above it adds to that one's rectangles.
function ZJCreatureInfo_Private_GetRangeLayout(reach, ranged, personalSpaceSum, closeModifier)

	local cache = ZJCreatureInfo_Private_RangeLayoutCache
	if cache.reach == reach and cache.ranged == ranged and cache.personalSpaceSum == personalSpaceSum
		and cache.closeModifier == closeModifier
	then
		return cache.rects
	end

	local rects = {}
	if not ranged then
		rects[1] = { -reach, reach, -reach, reach, 0 }
	else
		local previous = nil -- The rectangles the row above ended up in
		local previousKey = nil
		for dy = -reach, reach do
			-- The row's runs of squares with the same modifier
			local runs = {}
			local key = {}
			local runStart, runModifier = -reach, nil
			for dx = -reach, reach + 1 do
				local modifier = dx <= reach and ZJCreatureInfo_Private_GetRangeModifier(dx, dy, personalSpaceSum, closeModifier) or nil
				if runModifier == nil then
					runModifier = modifier
				elseif modifier ~= runModifier then
					runs[#runs + 1] = { runStart, dx - 1, runModifier }
					key[#key + 1] = runStart..":"..runModifier
					runStart, runModifier = dx, modifier
				end
			end
			key = table.concat(key, ",")
			if key == previousKey then
				for _, rect in ipairs(previous) do rect[4] = dy end
			else
				previous = {}
				for _, run in ipairs(runs) do
					local rect = { run[1], run[2], dy, dy, run[3] }
					rects[#rects + 1] = rect
					previous[#previous + 1] = rect
				end
				previousKey = key
			end
		end
	end

	cache.reach, cache.ranged, cache.personalSpaceSum, cache.closeModifier, cache.rects =
		reach, ranged, personalSpaceSum, closeModifier, rects
	return rects
end

function ZJCreatureInfo_Private_UpdateRange()

	local entry = ZJCreatureInfo_Private_Menu_Range
	entry.enabled = false
	ZJCreatureInfo_Private_RangeBandCount = 0

	local showRange = ZJCreatureInfo_Private_ShowRange:get()
	if not ZJCreatureInfo_Private_Menu_IsOpen or showRange == ZJCreatureInfo_Private_ShowRange_Off then return end
	local sprite = EEex_GameObject_Get(ZJCreatureInfo_Private_CurrentTargetID)
	if not EEex_GameObject_IsSprite(sprite) then return end

	-- Only for the creatures the option picks, (EA.IDS: an enemy from EVILCUTOFF, a neutral between the cutoffs)
	local ea = sprite.m_typeAI.m_EnemyAlly
	if showRange == ZJCreatureInfo_Private_ShowRange_Enemies and ea < ZJCreatureInfo_Private_EvilCutoff then return end
	if showRange == ZJCreatureInfo_Private_ShowRange_Neutrals and ea <= ZJCreatureInfo_Private_GoodCutoff then return end

	-- Not while hovering a portrait, (or anything else on the world screen's panels): the creature may be far away
	local panels = ZJCreatureInfo_Private_GetWorldPanelRects()
	for _, panel in ipairs(panels) do
		if EEex_Menu_IsCursorWithinRect(panel[1], panel[2], panel[3] - panel[1], panel[4] - panel[2]) then return end
	end

	local range, weapon, ability, abilityNum = ZJCreatureInfo_Private_GetWeaponRange(sprite)
	if range == nil then return end

	local personalSpace = sprite:getPersonalSpace()
	local targetPersonalSpace = ZJCreatureInfo_Private_RangeTargetPersonalSpace
	local reach = range + math.floor((personalSpace - 1) / 2) + math.floor((targetPersonalSpace - 1) / 2)
	reach = math.min(reach, ZJCreatureInfo_Private_GetSightSquares(sprite))

	-- The ability's type, (0x00): 2 = ranged
	local ranged = EEex_ReadU8(EEex_UDToPtr(ability)) == 2
	local personalSpaceSum = (math.floor((targetPersonalSpace - 1) / 2) + math.floor((personalSpace - 1) / 2) - 1) % 256
	local closeModifier = -8
	if ranged and type(EEex_Sprite_Hook_ShouldIgnoreMeleeingWithRangedPenalty) == "function" then
		local ok, ignore = pcall(EEex_Sprite_Hook_ShouldIgnoreMeleeingWithRangedPenalty, sprite, weapon, abilityNum)
		if ok and ignore then closeModifier = 0 end
	end

	-- The colors are seen from the player: a bigger penalty is better for the party the further the creature is on the
	-- other side, (the "Good Color" on an enemy, the "Bad Color" on the party's side)
	local friendly = ZJCreatureInfo_Private_IsCompactTarget(sprite)
	local colorOf = function(modifier, alpha)
		local t = -modifier / ZJCreatureInfo_Private_RangeMaxPenalty
		return ZJBarColors_BlendColorFill(friendly and 1 - t or t, alpha)
	end

	-- Anyone whose square is at most `reach` squares away
	local pos = sprite.m_pos
	local squareX, squareY = math.floor(pos.x / 16), math.floor(pos.y / 12)
	local left, top = EEex_Menu_TranslateXYFromGame((squareX - reach) * 16, (squareY - reach) * 12)
	local right, bottom = EEex_Menu_TranslateXYFromGame((squareX + reach + 1) * 16, (squareY + reach + 1) * 12)
	local w, h = right - left, bottom - top
	local edge = ZJCreatureInfo_Private_RangeEdge
	if w <= edge * 2 or h <= edge * 2 then return end

	-- The pieces to draw: { x1, y1, x2, y2, fill }, in menu pixels, (right / bottom excluded)
	local pieces = {}

	-- The bands, (the corners of a square line up with its neighbours', they are translated the same)
	local fills = {}
	for _, rect in ipairs(ZJCreatureInfo_Private_GetRangeLayout(reach, ranged, personalSpaceSum, closeModifier)) do
		local x1, y1 = EEex_Menu_TranslateXYFromGame((squareX + rect[1]) * 16, (squareY + rect[3]) * 12)
		local x2, y2 = EEex_Menu_TranslateXYFromGame((squareX + rect[2] + 1) * 16, (squareY + rect[4] + 1) * 12)
		fills[rect[5]] = fills[rect[5]] or colorOf(rect[5], ZJCreatureInfo_Private_RangeFillAlpha)
		pieces[#pieces + 1] = { x1, y1, x2, y2, fills[rect[5]] }
	end

	-- The edges, on top of the bands
	local edgeFill = colorOf(0, ZJCreatureInfo_Private_RangeEdgeAlpha)
	pieces[#pieces + 1] = { left, top, right, top + edge, edgeFill }
	pieces[#pieces + 1] = { left, bottom - edge, right, bottom, edgeFill }
	pieces[#pieces + 1] = { left, top + edge, left + edge, bottom - edge, edgeFill }
	pieces[#pieces + 1] = { right - edge, top + edge, right, bottom - edge, edgeFill }

	-- Kept off the world screen's panels, (the action bar, the sidebars, the combat log)
	local items = ZJCreatureInfo_Private_RangeBandItems
	local count = 0
	for _, piece in ipairs(pieces) do
		for _, part in ipairs(ZJCreatureInfo_Private_SubtractRects(piece, panels)) do
			local item = items[count + 1]
			if item == nil then break end
			count = count + 1
			local area = item.area
			area.x, area.y, area.w, area.h = part[1], part[2], part[3] - part[1], part[4] - part[2]
			ZJCreatureInfo_Private_RangeBandFills[count] = piece[5]
		end
	end
	ZJCreatureInfo_Private_RangeBandCount = count
	entry.enabled = true
end

-- The world screen's menus that cover the ground, which the range isn't drawn over
ZJCreatureInfo_Private_WorldPanelMenuNames = {
	"WORLD_ACTIONBAR",
	"LEFT_SIDEBAR", "LEFT_SIDEBAR_BOTTOM",
	"RIGHT_SIDEBAR", "RIGHT_SIDEBAR_BOTTOM",
	"WORLD_MESSAGES",
}

-- The rectangles, { x1, y1, x2, y2 } in menu pixels, of the world screen's panels that are open: each the box around
-- its menu's items. An item that covers nearly the whole screen, (a backdrop), isn't counted.
function ZJCreatureInfo_Private_GetWorldPanelRects()
	local screenW, screenH = Infinity_GetScreenSize()
	local rects = {}
	for _, menuName in ipairs(ZJCreatureInfo_Private_WorldPanelMenuNames) do
		if Infinity_IsMenuOnStack(menuName) then
			local menu = EEex_Menu_Find(menuName)
			local item = menu ~= nil and menu.items or nil
			local x1, y1, x2, y2
			while item do
				local ok, x, y, w, h = pcall(function() return item:getArea() end)
				if ok and w ~= nil and w > 0 and h > 0 and not (w >= screenW * 0.9 and h >= screenH * 0.9) then
					x1 = x1 and math.min(x1, x) or x
					y1 = y1 and math.min(y1, y) or y
					x2 = x2 and math.max(x2, x + w) or x + w
					y2 = y2 and math.max(y2, y + h) or y + h
				end
				item = item.next
			end
			if x1 ~= nil then rects[#rects + 1] = { x1, y1, x2, y2 } end
		end
	end
	return rects
end

-- The parts of the rectangle `rect`, { x1, y1, x2, y2, ... }, outside all of `holes`, as rectangles { x1, y1, x2, y2 }
function ZJCreatureInfo_Private_SubtractRects(rect, holes)
	local parts = { { rect[1], rect[2], rect[3], rect[4] } }
	for _, hole in ipairs(holes) do
		local hx1, hy1, hx2, hy2 = hole[1], hole[2], hole[3], hole[4]
		local remaining = {}
		for _, p in ipairs(parts) do
			local x1, y1, x2, y2 = p[1], p[2], p[3], p[4]
			if hx2 <= x1 or hx1 >= x2 or hy2 <= y1 or hy1 >= y2 then
				remaining[#remaining + 1] = p
			else
				-- Above and below the hole, full width, then left and right of it, between those
				if hy1 > y1 then remaining[#remaining + 1] = { x1, y1, x2, hy1 } end
				if hy2 < y2 then remaining[#remaining + 1] = { x1, hy2, x2, y2 } end
				local my1, my2 = math.max(y1, hy1), math.min(y2, hy2)
				if hx1 > x1 then remaining[#remaining + 1] = { x1, my1, hx1, my2 } end
				if hx2 < x2 then remaining[#remaining + 1] = { hx2, my1, x2, my2 } end
			end
		end
		parts = remaining
	end
	local nonEmpty = {}
	for _, p in ipairs(parts) do
		if p[3] > p[1] and p[4] > p[2] then nonEmpty[#nonEmpty + 1] = p end
	end
	return nonEmpty
end

-- The packed color of the band drawn by the instance `id` of ZJCreatureInfo_TEMPLATE_RangeBand
function ZJCreatureInfo_Private_Menu_RangeBandFill(id)
	return ZJCreatureInfo_Private_RangeBandFills[id] or 0
end

-- Over an enabled item the engine doesn't pick the creature under the cursor, so the range is only enabled while its
-- menu is being drawn, (as the areas of the modules, see ZJArea_Private_Menu_AreaDrawBegin())
function ZJCreatureInfo_Private_Menu_RangeDrawBegin()
	ZJCreatureInfo_Private_Menu_RangeDrawing = true
	local ok, err = pcall(ZJCreatureInfo_Private_UpdateRange)
	if not ok then
		ZJCreatureInfo_Private_Menu_Range.enabled = false
		ZJCreatureInfo_Private_RangeBandCount = 0
		if not ZJCreatureInfo_Private_RangeErrorReported then
			ZJCreatureInfo_Private_RangeErrorReported = true
			print("[Battle Sense] Creature Info: "..tostring(err))
		end
	end
	return 0
end

-- Called by the first label of ZJCreatureInfo_Menu, which is drawn right after ZJCreatureInfo_Menu_Range, (an item
-- after the injected bands would have to be injected too)
function ZJCreatureInfo_Private_Menu_RangeDrawEnd()
	ZJCreatureInfo_Private_Menu_RangeDrawing = false
	return 0
end

function ZJCreatureInfo_Private_Menu_Range_Enabled()
	return ZJCreatureInfo_Private_Menu_RangeDrawing and ZJCreatureInfo_Private_Menu_Range.enabled
end

function ZJCreatureInfo_Private_Menu_RangeBand_Enabled(id)
	return ZJCreatureInfo_Private_Menu_Range_Enabled() and id ~= nil and id <= ZJCreatureInfo_Private_RangeBandCount
end

function ZJCreatureInfo_Private_Menu_Open()
	EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_tempCursor = 4 -- Clear tooltip
	-- Below the popup
	Infinity_PushMenu("ZJCreatureInfo_Menu_Range")
	Infinity_PushMenu("ZJCreatureInfo_Menu")
	ZJCreatureInfo_Private_Menu_IsOpen = true
end

function ZJCreatureInfo_Private_Menu_Close()
	Infinity_PopMenu("ZJCreatureInfo_Menu")
	Infinity_PopMenu("ZJCreatureInfo_Menu_Range")
	ZJCreatureInfo_Private_Menu_Range.enabled = false
	ZJCreatureInfo_Private_Menu_IsOpen = false
	ZJCreatureInfo_Private_AttackRollFramesCaches = {}
	ZJCreatureInfo_Private_CastTargets = {}
	ZJCreatureInfo_Private_ActionNameCaches = {}
	ZJCreatureInfo_Private_ActionAreaCaches = {}
end

function ZJCreatureInfo_Private_Menu_SetOpen(open, dontResetOpenDelay)
	if open then
		if not ZJCreatureInfo_Private_Menu_IsOpen then
			ZJCreatureInfo_Private_Menu_Open()
		end
	elseif ZJCreatureInfo_Private_Menu_IsOpen then
		if not dontResetOpenDelay then
			ZJCreatureInfo_Private_OpenDelayTarget = -1
		end
		ZJCreatureInfo_Private_CurrentTargetID = -1
		ZJCreatureInfo_Private_Menu_Close()
	end
end

---------------------
-- Other Listeners --
---------------------

function ZJCreatureInfo_Private_OnActionbarOpened()
	ZJCreatureInfo_Private_ActionbarOpen = true
end

function ZJCreatureInfo_Private_OnActionbarClosed()
	ZJCreatureInfo_Private_ActionbarOpen = false
	ZJCreatureInfo_Private_Menu_SetOpen(false)
end

EEex_Menu_AddMainFileLoadedListener(function()

	EEex_Menu_LoadFile("ZJCreInf")
	ZJCreatureInfo_Private_InjectRangeBands()

	---------------
	-- Store UDs --
	---------------

	ZJCreatureInfo_Private_Menu_TargetNameUD = EEex_Menu_GetItem("ZJCreatureInfo_Menu_TargetName")
	ZJCreatureInfo_Private_Menu_SpellEffectsUD = EEex_Menu_GetItem("ZJCreatureInfo_Menu_SpellEffects")
	ZJCreatureInfo_Private_Menu_AttackLinesUD = EEex_Menu_GetItem("ZJCreatureInfo_Menu_AttackLines")

	ZJCreatureInfo_Private_Menu_TargetAttackTextUDs = {
		EEex_Menu_GetItem("ZJCreatureInfo_Menu_TargetAttack1Text"),
		EEex_Menu_GetItem("ZJCreatureInfo_Menu_TargetAttack1Extra"),
		EEex_Menu_GetItem("ZJCreatureInfo_Menu_TargetAttack2Text"),
		EEex_Menu_GetItem("ZJCreatureInfo_Menu_TargetAttack2Extra"),
		EEex_Menu_GetItem("ZJCreatureInfo_Menu_TargetAttackSeparator"),
	}
	-- The left and right panel, whose items and variables only differ by a suffix
	ZJCreatureInfo_Private_Menu_Panels = {}

	for panelIndex, suffix in ipairs({ "", "2" }) do

		local listUD = EEex_Menu_GetItem("ZJCreatureInfo_Menu_InfoList"..suffix)

		local columnUDs = {}
		local columnUDsSize = 0

		local columnUD = listUD.list.columns
		while true do
			if columnUD == nil then break end
			columnUDsSize = columnUDsSize + 1
			columnUDs[columnUDsSize] = columnUD
			columnUD = columnUD.next
		end

		ZJCreatureInfo_Private_Menu_Panels[panelIndex] = {
			["labelName"]     = "ZJCreatureInfo_Menu_Label"..suffix,
			["labelUD"]       = EEex_Menu_GetItem("ZJCreatureInfo_Menu_Label"..suffix),
			["labelVarName"]  = "ZJCreatureInfo_Private_Menu_Label"..suffix,
			["listName"]      = "ZJCreatureInfo_Menu_InfoList"..suffix,
			["listUD"]        = listUD,
			["columnUDs"]     = columnUDs,
			["columnUDsSize"] = columnUDsSize,
			["tableVarName"]  = "ZJCreatureInfo_Private_Menu_InfoList"..suffix.."_Table",
		}
	end

	--------------------------------------
	-- Listen to actionbar open / close --
	--------------------------------------

	local listenToEngineEvent = function(eventRef, listener)
		local oldFunc = EEex_Menu_GetItemFunction(eventRef) or function() end
		EEex_Menu_SetItemFunction(eventRef, function()
			local toReturn = oldFunc()
			listener()
			return toReturn
		end)
	end

	local menu = EEex_Menu_Find("WORLD_ACTIONBAR")
	listenToEngineEvent(menu.reference_onOpen, ZJCreatureInfo_Private_OnActionbarOpened)
	listenToEngineEvent(menu.reference_onClose, ZJCreatureInfo_Private_OnActionbarClosed)
end)

EEex.RegisterSlicedRect("ZJCreatureInfo_BackgroundRect", {
	["topLeft"]     = {  0,  0, 32, 32 },
	["top"]         = { 16,  0, 32, 32 },
	["topRight"]    = { 32,  0, 32, 32 },
	["right"]       = { 32, 16, 32, 32 },
	["bottomRight"] = { 32, 32, 32, 32 },
	["bottom"]      = { 16, 32, 32, 32 },
	["bottomLeft"]  = {  0, 32, 32, 32 },
	["left"]        = {  0, 16, 32, 32 },
	["center"]      = { 16, 16, 32, 32 },
	["dimensions"]  = { 64, 64 },
	["resref"]      = "X-OPTBOX",
	["flags"]       = 0,
})

function ZJCreatureInfo_Private_Background_Render(item)
	EEex.DrawSlicedRect("ZJCreatureInfo_BackgroundRect", { item:getArea() }, 255 * 0.85)
end

EEex_Menu_AddBeforeUIItemRenderListener("ZJCreatureInfo_Menu_BackgroundRect", ZJCreatureInfo_Private_Background_Render)

EEex_Utility_NewScope(function()
	local old = EEex_Sprite_Hook_CheckSuppressTooltip
	EEex_Sprite_Hook_CheckSuppressTooltip = function()
		return ZJCreatureInfo_Private_Menu_IsOpen or old()
	end
end)

-- Between Casting Info, (a spell waiting for a target describes the creature instead), and Lock Info, (never a creature)
ZJPopup_AddPanel({
	["name"]     = "Creature Info",
	["priority"] = 20,
	["show"]     = ZJCreatureInfo_Private_Panel_Show,
	["hide"]     = ZJCreatureInfo_Private_Panel_Hide,
})

-------------------
-- Party effects --
-------------------

-- A text panel with the effects on a party member, each with its details, (see
-- ZJCreatureInfo_Private_GetSpellEffectNames()):
--
--   * Over a portrait of the sidebar, (any screen that has it: the world, the inventory, the character record): every
--     spell and condition on that character, and its resistances, under its name.
--   * Over a status row of the character record, ("Hasted", "Free Action"): what gives that condition.

ZJCreatureInfo_Private_PartyTitleColorStr = "^0xFF64D7FF"
ZJCreatureInfo_Private_RecordMenuName = "CHARACTER"
ZJCreatureInfo_Private_SidebarMenuName = "RIGHT_SIDEBAR"

-- The lines of `sprite`'s effects with their details, (`filter` see ZJCreatureInfo_Private_GetSpellEffectNames()), with
-- the marks of the resistances taken out, or nil if it has none. Also the icons of the resistance lines for the popup,
-- (see ZJPopup_AddPanel()), with the first line as line `firstLine`: the element's icon, a physical damage type gets the
-- room for one without it, (its weapon icon is tinted for the attacker, which means nothing here).
function ZJCreatureInfo_Private_GetPartyEffectLines(sprite, filter, firstLine)
	local names, lineIcons = ZJCreatureInfo_Private_GetSpellEffectNames(sprite, true, filter)
	if names[1] == nil then return nil end
	local lines = {}
	local icons = {}
	for i, text in ipairs(names) do
		table.insert(lines, (text:gsub("[\1\2\3]", "")))
		local icon = lineIcons and lineIcons[i]
		if icon ~= nil then
			icons[firstLine + i - 1] = type(icon) == "number" and { "ZJCREELM", icon } or false
		end
	end
	return lines, icons
end

-- The party member whose portrait of the sidebar is under the cursor, or nil. UI.menu's portrait buttons keep the
-- hovered one in `mouseOverPortrait`, (-1 when none is).
function ZJCreatureInfo_Private_GetHoveredPortraitSprite()
	if type(mouseOverPortrait) ~= "number" or mouseOverPortrait < 0 or mouseOverPortrait > 5 then return nil end
	if draggedPortrait then return nil end
	-- The variable is only cleared when the cursor leaves the button, (not when the sidebar closes)
	if not Infinity_IsMenuOnStack(ZJCreatureInfo_Private_SidebarMenuName) then return nil end
	local x, y, w, h = EEex_Menu_GetArea(ZJCreatureInfo_Private_SidebarMenuName)
	if x == nil or not EEex_Menu_IsCursorWithinRect(x, y, w, h) then return nil end
	local sprite = EEex_Sprite_GetInPortrait(mouseOverPortrait)
	return EEex_GameObject_IsSprite(sprite) and sprite or nil
end

-- The character the character record shows, (UI.menu's `currentID`), or nil
function ZJCreatureInfo_Private_GetRecordSprite()
	if type(currentID) ~= "number" then return nil end
	local ok, sprite = pcall(EEex_GameObject_Get, currentID)
	return ok and EEex_GameObject_IsSprite(sprite) and sprite or nil
end

-- The panel's text, (see ZJPopup_AddPanel()), and the height to put it at, or nil
function ZJCreatureInfo_Private_GetPartyPanelText()

	if not ZJCreatureInfo_Private_Enabled or ZJCreatureInfo_Private_PartyEffects:get() == 0 then return nil end

	local sprite = ZJCreatureInfo_Private_GetHoveredPortraitSprite()
	if sprite ~= nil then
		-- Below the name
		local lines, icons = ZJCreatureInfo_Private_GetPartyEffectLines(sprite, nil, 2)
		if lines == nil then return nil end
		return ZJCreatureInfo_Private_PartyTitleColorStr..sprite:getName().."^-\n"..table.concat(lines, "\n"), nil, icons
	end

	-- A status row of the character record: { 2, { bam, current = its portrait icon, strRef = its name } }
	if type(recordInfos) ~= "table" then return nil end
	local row, _, rowY = ZJPopup_FindHoveredRow(ZJCreatureInfo_Private_RecordMenuName, recordInfos)
	local entry = row and recordInfos[row]
	if type(entry) ~= "table" or entry[1] ~= 2 or type(entry[2]) ~= "table" then return nil end

	sprite = ZJCreatureInfo_Private_GetRecordSprite()
	if sprite == nil then return nil end

	local status = entry[2]
	local name = nil
	if type(status.strRef) == "number" then
		local ok, text = pcall(getStatusString, status.strRef)
		if not ok or type(text) ~= "string" then text = Infinity_FetchString(status.strRef) end
		if text ~= "" then name = text end
	end

	local lines, icons = ZJCreatureInfo_Private_GetPartyEffectLines(sprite, { ["icon"] = status.current, ["name"] = name }, 1)
	if lines == nil then return nil end
	return table.concat(lines, "\n"), rowY, icons
end

EEex_Menu_AddMainFileLoadedListener(function()
	-- The popup's ticker is opened when a game starts; opening it again with the character record makes sure it runs
	-- there, should something have closed it
	local menu = EEex_Menu_Find(ZJCreatureInfo_Private_RecordMenuName)
	if menu == nil then return end
	local oldOnOpen = EEex_Menu_GetItemFunction(menu.reference_onOpen) or function() end
	EEex_Menu_SetItemFunction(menu.reference_onOpen, function()
		local toReturn = oldOnOpen()
		ZJPopup_PushTicker()
		return toReturn
	end)
end)

-- Before Creature Info: over a portrait or the character record, never over the game world
ZJPopup_AddPanel({
	["name"]         = "Creature Info: party effects",
	["priority"]     = 15,
	["getText"]      = ZJCreatureInfo_Private_GetPartyPanelText,
	["getFontPoint"] = function() return ZJCreatureInfo_Private_FontPoint:get() end,
	["wrap"]         = true,
})
