--[[
+--------------------------------------------------------------------------------------------------+
| ZJTurnUndeadInfo - What turn undead will do, before it is used                                   |
+--------------------------------------------------------------------------------------------------+
|   While the "Popup Key" allows it, hovering the Turn Undead button of the action bar:            |
|                                                                                                  |
|     * Shows who in the party turns undead, best first, and what the character whose button it    |
|       is would do to each undead it can reach: the chances to turn, destroy, (or control), it    |
|     * Marks the ground turn undead covers around that character, (ZJArea.lua)                    |
|                                                                                                  |
|   This used to be part of Casting Info; turn undead isn't casting, so it has its own module.     |
+--------------------------------------------------------------------------------------------------+
--]]

-- The popup this module adds its panel to, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")
-- The area of turn undead and its drawing on the ground, (shared with Casting Info and Thieving Info)
Infinity_DoFile("ZJArea")
-- The colors, and the button that steps through them
Infinity_DoFile("ZJBarCol")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
ZJTurnUndeadInfo_Private_Switch = EEex_Options_Register("ZJTurnUndeadInfo_Enable", ZJPopup_NewSwitch("Turn Undead Info", {
	["onChange"] = function(self, oldValue) ZJTurnUndeadInfo_SetEnabled(self:get() ~= 0) end,
}))

-- This module's options start from the Casting Info options they used to share, if those were set
local oldCastingInfoValue = function(key, default)
	local value = tonumber(Infinity_GetINIString("Battle Sense", "Casting Info Module: "..key, ""))
	if value == nil then return default end
	return value
end

ZJTurnUndeadInfo_Private_FontPoint = EEex_Options_Register("ZJTurnUndeadInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = math.max(1, math.min(99, math.floor(oldCastingInfoValue("Font Point", 11)))),
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Turn Undead Info Module: Font Point" }),
}))

-- An on / off option of this module, "Turn Undead Info Module: <key>" in the ini
local registerToggle = function(name, key, default)
	return EEex_Options_Register("ZJTurnUndeadInfo_"..name, EEex_Options_Option.new({
		["default"]  = default,
		["type"]     = EEex_Options_ToggleType.new(),
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Turn Undead Info Module: "..key }),
	}))
end

-- Casting Info's old "Show Turn Undead"
ZJTurnUndeadInfo_Private_ShowPopup = registerToggle("ShowPopup", "Show Popup", oldCastingInfoValue("Show Turn Undead", 1) == 0 and 0 or 1)
ZJTurnUndeadInfo_Private_ShowArea  = registerToggle("ShowArea",  "Show Area",  1)

-- The color of the area, one of the bar colors, (ZJBarCol.lua), so it can match the "Modal Timer". It starts from
-- Casting Info's old "Turn Undead / Find Traps Area Color".
ZJTurnUndeadInfo_Private_AreaColor = ZJArea_RegisterModalColorOption("ZJTurnUndeadInfo_AreaColor", "Turn Undead Info Module: Area Color")

-- The entry of an on / off option of this module
local toggleEntry = function(name)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJTurnUndeadInfo_"..name,
		["label"]       = "ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_"..name,
		["description"] = "ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_"..name.."_Description",
		["widget"]      = EEex_Options_ToggleWidget.new(),
	})
end

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJTurnUndeadInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		toggleEntry("ShowPopup"),
		toggleEntry("ShowArea"),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJTurnUndeadInfo_AreaColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_AreaColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_AreaColor_Description",
			["widget"]      = ZJBarColors_ColorWidget.new(),
		}),
	},
} end)

-----------
-- State --
-----------

ZJTurnUndeadInfo_Private_Enabled = false -- Set by the "ZJTurnUndeadInfo_Enable" option once the file has loaded

ZJTurnUndeadInfo_Private_GreyColorStr = "^0xFFA0A0A0"

function ZJTurnUndeadInfo_Private_T(key)
	return uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_"..key] or key
end

ZJTurnUndeadInfo_Private_ActionbarMenuName = "WORLD_ACTIONBAR"
ZJTurnUndeadInfo_Private_ActionbarButtons = nil -- Array of { item, index }, the buttons of the action bar

-- The buttons of the action bar, (the ones with an "actionBar <index>"), see Casting Info's version
function ZJTurnUndeadInfo_Private_GetActionbarButtons()
	local buttons = ZJTurnUndeadInfo_Private_ActionbarButtons
	if buttons ~= nil then return buttons end
	buttons = {}
	local menu = EEex_Menu_Find(ZJTurnUndeadInfo_Private_ActionbarMenuName)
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
	ZJTurnUndeadInfo_Private_ActionbarButtons = buttons
	return buttons
end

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
ZJTurnUndeadInfo_Private_TurningClasses = {
	[3]  = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric
	[6]  = { ["level"] = "m_nLevel1", ["minus"] = 2, ["class"] = "Paladin" }, -- Paladin
	[8]  = { ["level"] = "m_nLevel2", ["minus"] = 0, ["class"] = "Cleric"  }, -- Fighter/Cleric
	[14] = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric/Mage
	[15] = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric/Thief
	[17] = { ["level"] = "m_nLevel3", ["minus"] = 0, ["class"] = "Cleric"  }, -- Fighter/Mage/Cleric
	[18] = { ["level"] = "m_nLevel1", ["minus"] = 0, ["class"] = "Cleric"  }, -- Cleric/Ranger
}

-- The Inquisitor, (KIT.IDS), a paladin that "may not turn undead", (its kit description)
ZJTurnUndeadInfo_Private_InquisitorKit = 0x4005

ZJTurnUndeadInfo_Private_ButtonType = 13 -- EEex_Actionbar_ButtonType.TURN_UNDEAD
ZJTurnUndeadInfo_Private_MaxUndead = 8 -- Lines of undead, the rest are only counted
ZJTurnUndeadInfo_Private_TitleColorStr = "^0xFF64D7FF" -- Like Spell Info's title

ZJTurnUndeadInfo_Private_HoveredIndex = nil -- The action bar button the popup is showing for, its tooltip is hidden
ZJTurnUndeadInfo_Private_UndeadObjectType = nil -- CAIObjectType of "[ANYONE.UNDEAD]", parsed the first time it is needed

ZJTurnUndeadInfo_Private_Text            = nil -- The panel's text, built again when the character changes, (and every so often)
ZJTurnUndeadInfo_Private_TextKey         = nil -- The character the text was last built for
ZJTurnUndeadInfo_Private_TextBuiltAt     = 0
ZJTurnUndeadInfo_Private_RefreshInterval = 500 -- Milliseconds

-- Whether `sprite`'s kit is `kit`, (in either word of the kit, a wizard specialist keeps its kit in the low word)
function ZJTurnUndeadInfo_Private_HasKit(sprite, kit)
	local baseStats = sprite.m_baseStats
	return baseStats.m_mageSpecialization == kit or baseStats.m_mageSpecUpperWord == kit
end

-- What `sprite` turns undead with: { sprite, level, base, classLevel, class }, (level = its turning level, base = the
-- part that comes from its class), or nil if it has no Turn Undead button
function ZJTurnUndeadInfo_Private_GetTurner(sprite)

	local class = ZJTurnUndeadInfo_Private_TurningClasses[sprite.m_typeAI.m_Class]
	if class == nil then return nil end
	if class.class == "Paladin" and ZJTurnUndeadInfo_Private_HasKit(sprite, ZJTurnUndeadInfo_Private_InquisitorKit) then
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
function ZJTurnUndeadInfo_Private_DescribeTurner(turner, isOwner)

	local okName, name = pcall(function() return turner.sprite:getName() end)
	name = okName and name or "?"
	if isOwner then
		name = ZJTurnUndeadInfo_Private_TitleColorStr..string.format(ZJTurnUndeadInfo_Private_T("Owner"), name).."^-"
	end

	-- Its class level, and what effects add to it or take off
	local details = string.format(ZJTurnUndeadInfo_Private_T(turner.class), turner.classLevel)
	local bonus = turner.level - turner.base
	if bonus ~= 0 then
		details = details..", "..ZJBarColors_ColorChange(string.format("%+d", bonus), bonus)
	end

	local line = string.format(ZJTurnUndeadInfo_Private_T("Member"), name, turner.level, details)
	if turner.base < 1 then
		line = line.." "..ZJTurnUndeadInfo_Private_GreyColorStr..ZJTurnUndeadInfo_Private_T("NotYet").."^-"
	end
	return line
end

-- The chance in percent that the roll, (0 - 3), is at most `margin`
function ZJTurnUndeadInfo_Private_TurnChance(margin)
	return math.max(0, math.min(4, margin + 1)) * 25
end

-- Whether `sprite` is evil, (ALIGNMEN.IDS 0x13, 0x23, 0x33): it takes control of the undead it would destroy
function ZJTurnUndeadInfo_Private_IsEvil(sprite)
	local alignment = sprite.m_typeAI.m_Alignment
	return alignment == 0x13 or alignment == 0x23 or alignment == 0x33
end

-- The line of the undead `undead` against `turningLevel`, "Skeleton (level 3): turned 75%, destroyed 25%", and its level
function ZJTurnUndeadInfo_Private_DescribeUndead(undead, turningLevel, evil)

	local okName, name = pcall(function() return undead:getName() end)
	name = okName and name or "?"
	local level = undead:getActiveStats().m_nLevel1

	local result
	-- TryToTurn() reads the immunity from m_derivedStats, (where the "immunity to turn undead" effect sets it)
	if undead.m_derivedStats.m_bImmuneToTurnUndead ~= 0 then
		result = ZJBarColors_WorseColorStr()..ZJTurnUndeadInfo_Private_T("Immune").."^-"
	else
		local affected = ZJTurnUndeadInfo_Private_TurnChance(turningLevel - level)
		local destroyed = ZJTurnUndeadInfo_Private_TurnChance(turningLevel - level - 5)
		if affected == 0 then
			result = ZJBarColors_WorseColorStr()..ZJTurnUndeadInfo_Private_T("TooStrong").."^-"
		else
			local parts = {}
			if affected > destroyed then
				table.insert(parts, string.format(ZJTurnUndeadInfo_Private_T("Turned"), affected - destroyed))
			end
			if destroyed > 0 then
				local key = evil and "Controlled" or "Destroyed"
				table.insert(parts, ZJBarColors_BetterColorStr()..string.format(ZJTurnUndeadInfo_Private_T(key), destroyed).."^-")
			end
			if affected < 100 then
				table.insert(parts, ZJTurnUndeadInfo_Private_GreyColorStr
					..string.format(ZJTurnUndeadInfo_Private_T("Fails"), 100 - affected).."^-")
			end
			result = table.concat(parts, ", ")
		end
	end

	return string.format(ZJTurnUndeadInfo_Private_T("Undead"), name, level, result), level
end

-- The undead that `sprite`'s turn undead would try: within its modal range and in its sight, (see CheckModal() above)
function ZJTurnUndeadInfo_Private_GetUndeadInReach(sprite)

	if ZJTurnUndeadInfo_Private_UndeadObjectType == nil then
		-- Kept for the lifetime of the Lua state so the string isn't parsed every time
		ZJTurnUndeadInfo_Private_UndeadObjectType = EEex_Object_ParseString("[ANYONE.UNDEAD]")
	end

	local undead = {}
	sprite:forAllOfTypeInRange(ZJTurnUndeadInfo_Private_UndeadObjectType, ZJArea_GetModalRange(sprite), function(object)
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
function ZJTurnUndeadInfo_Private_BuildText(owner)

	local lines = { ZJTurnUndeadInfo_Private_TitleColorStr..ZJTurnUndeadInfo_Private_T("Title").."^-" }

	-- The party, best first, (in the order of the portraits when they are level)
	local turners = {}
	for portraitIndex = 0, 5 do
		local sprite = EEex_Sprite_GetInPortrait(portraitIndex)
		if EEex_GameObject_IsSprite(sprite) then
			local ok, turner = pcall(ZJTurnUndeadInfo_Private_GetTurner, sprite)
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
		table.insert(lines, ZJTurnUndeadInfo_Private_DescribeTurner(turner, isOwner))
	end
	-- A class this module doesn't know with a Turn Undead button, (a mod's), still has the stat
	if turningLevel == nil then turningLevel = owner:getActiveStats().m_nTurnUndeadLevel end

	local okName, ownerName = pcall(function() return owner:getName() end)
	ownerName = okName and ownerName or "?"

	-- The undead in reach of the button's character, weakest first
	table.insert(lines, "")
	local undead = ZJTurnUndeadInfo_Private_GetUndeadInReach(owner)
	if #undead == 0 then
		table.insert(lines, ZJTurnUndeadInfo_Private_GreyColorStr
			..string.format(ZJTurnUndeadInfo_Private_T("NoUndead"), ownerName).."^-")
		return table.concat(lines, "\n")
	end

	local evil = ZJTurnUndeadInfo_Private_IsEvil(owner)
	local entries = {}
	for _, sprite in ipairs(undead) do
		local ok, line, level = pcall(ZJTurnUndeadInfo_Private_DescribeUndead, sprite, turningLevel, evil)
		if ok then table.insert(entries, { ["line"] = line, ["level"] = level }) end
	end
	table.sort(entries, function(a, b)
		if a.level ~= b.level then return a.level < b.level end
		return a.line < b.line
	end)

	table.insert(lines, string.format(ZJTurnUndeadInfo_Private_T("UndeadTitle"), ownerName))
	local shown = math.min(#entries, ZJTurnUndeadInfo_Private_MaxUndead)
	for i = 1, shown do
		table.insert(lines, entries[i].line)
	end
	if #entries > shown then
		table.insert(lines, ZJTurnUndeadInfo_Private_GreyColorStr
			..string.format(ZJTurnUndeadInfo_Private_T("More"), #entries - shown).."^-")
	end
	table.insert(lines, ZJTurnUndeadInfo_Private_GreyColorStr..ZJTurnUndeadInfo_Private_T("EachTry").."^-")

	return table.concat(lines, "\n")
end

-- The Turn Undead button of the action bar under the cursor: its area, (x, y, w, h), and its index, or nil
function ZJTurnUndeadInfo_Private_FindHoveredButton()

	if not Infinity_IsMenuOnStack(ZJTurnUndeadInfo_Private_ActionbarMenuName) then return nil end

	for _, button in ipairs(ZJTurnUndeadInfo_Private_GetActionbarButtons()) do
		local x, y, w, h = button.item:getArea()
		if EEex_Menu_IsCursorWithinRect(x, y, w, h) then
			local buttonType = EEex_Actionbar_GetArray().m_buttonTypes:get(button.index)
			if buttonType ~= ZJTurnUndeadInfo_Private_ButtonType then return nil end
			return { x, y, w, h }, button.index
		end
	end

	return nil
end

-----------
-- Panel --
-----------

-- @bubb_doc { ZJTurnUndeadInfo_SetEnabled }
-- @summary: Temporarily turns the module on / off. To persist this, change the ``ZJTurnUndeadInfo_Enable`` option instead.
function ZJTurnUndeadInfo_SetEnabled(enabled)
	ZJTurnUndeadInfo_Private_Enabled = enabled
end

-- @bubb_doc { ZJTurnUndeadInfo_IsOpen }
-- @summary: Whether the popup shows this module's panel.
function ZJTurnUndeadInfo_IsOpen()
	return ZJPopup_GetCursorPanel() == "Turn Undead Info"
end

-- The text of the panel over the Turn Undead button, and the button to put it above, or nil
function ZJTurnUndeadInfo_Private_GetText()

	ZJTurnUndeadInfo_Private_HoveredIndex = nil

	if not ZJTurnUndeadInfo_Private_Enabled then return nil end
	if ZJTurnUndeadInfo_Private_ShowPopup:get() == 0 then return nil end
	if e:GetActiveEngine() ~= worldScreen then return nil end

	local area, index = ZJTurnUndeadInfo_Private_FindHoveredButton()
	if area == nil then return nil end

	local owner = EEex_Sprite_GetSelected()
	if not EEex_GameObject_IsSprite(owner) then return nil end

	local curTick = Infinity_GetClockTicks()
	if owner.m_id ~= ZJTurnUndeadInfo_Private_TextKey
		or curTick - ZJTurnUndeadInfo_Private_TextBuiltAt >= ZJTurnUndeadInfo_Private_RefreshInterval
	then
		ZJTurnUndeadInfo_Private_Text = ZJTurnUndeadInfo_Private_BuildText(owner)
		ZJTurnUndeadInfo_Private_TextKey = owner.m_id
		ZJTurnUndeadInfo_Private_TextBuiltAt = curTick
	end

	ZJTurnUndeadInfo_Private_HoveredIndex = index
	return ZJTurnUndeadInfo_Private_Text, { ["above"] = area }
end

-- After Casting Info: while a spell waits for a target, the creature under the cursor is Casting Info's
ZJPopup_AddPanel({
	["name"]         = "Turn Undead Info",
	["priority"]     = 11,
	["getText"]      = ZJTurnUndeadInfo_Private_GetText,
	["getFontPoint"] = function() return ZJTurnUndeadInfo_Private_FontPoint:get() end,
})

-- The button's own tooltip, ("Turn Undead"), would sit under the popup. UI.menu defines getActionBarTooltip() each time
-- it loads, so it is wrapped again every time, (Spell Info and Item Info wrap it too, for the quick slots).
function ZJTurnUndeadInfo_Private_WrapActionBarTooltip()

	local original = getActionBarTooltip
	if type(original) ~= "function" or original == ZJTurnUndeadInfo_Private_ActionBarTooltipWrapper then return end

	ZJTurnUndeadInfo_Private_ActionBarTooltipWrapper = function(index, ...)
		if ZJTurnUndeadInfo_Private_HoveredIndex == index and ZJTurnUndeadInfo_IsOpen() then
			return ""
		end
		return original(index, ...)
	end

	getActionBarTooltip = ZJTurnUndeadInfo_Private_ActionBarTooltipWrapper
end

----------
-- Area --
----------

-- The ground turn undead covers, around the selected character while the Turn Undead button is under the cursor, (see
-- ZJArea_AddAreaProvider()), or nil. Only while the "Popup Key" allows the popup, like the popup.
function ZJTurnUndeadInfo_Private_GetArea()

	if not ZJTurnUndeadInfo_Private_Enabled or ZJTurnUndeadInfo_Private_ShowArea:get() == 0
		or not ZJPopup_IsOpenAllowed(ZJTurnUndeadInfo_Private_Switch)
	then
		return nil
	end

	if ZJTurnUndeadInfo_Private_FindHoveredButton() == nil then return nil end

	local sprite = EEex_Sprite_GetSelected()
	if not EEex_GameObject_IsSprite(sprite) then return nil end

	return {
		["gameX"] = sprite.m_pos.x, ["gameY"] = sprite.m_pos.y,
		["range"] = ZJArea_GetModalRange(sprite),
		["color"] = ZJTurnUndeadInfo_Private_AreaColor:get(),
	}
end

-- After Casting Info: a spell being aimed comes first
ZJArea_AddAreaProvider({
	["name"]     = "Turn Undead Info",
	["priority"] = 30,
	["getArea"]  = ZJTurnUndeadInfo_Private_GetArea,
})

---------------
-- Listeners --
---------------

EEex_Menu_AddMainFileLoadedListener(function()
	-- The UI was (re)loaded, its items are new
	ZJTurnUndeadInfo_Private_ActionbarButtons = nil
	ZJTurnUndeadInfo_Private_WrapActionBarTooltip()
end)
