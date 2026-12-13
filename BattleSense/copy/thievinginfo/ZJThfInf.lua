--[[
+--------------------------------------------------------------------------------------------------+
| ZJThievingInfo - The chances of the thieving skills, before they are used                       |
+--------------------------------------------------------------------------------------------------+
|   While the "Popup Key" allows it, the popup shows:                                              |
|                                                                                                  |
|     * Pick Pockets: hovering a creature with the thieving cursor, each selected character's      |
|       chance to steal from it, the slots its skill reaches, and the items it can take from them  |
|     * Set Snare: while a snare waits for its spot, the caster's chance to set it                 |
|     * Hide in Shadows: hovering the Stealth button, the chance in the dark and in daylight       |
|     * Find Traps: hovering the Find Traps button, the traps the skill finds                      |
|     * Steal: hovering a store's Steal button, the chance to steal from the store                 |
|                                                                                                  |
|   Hovering the Find Traps button also marks the ground the search covers, (ZJArea.lua).          |
|                                                                                                  |
|   The rules, (tested on the 2.6 engine, see "A Guide to Thieving Abilities" on the Beamdog       |
|   forums, partly checked in the engine by Bubb):                                                 |
|                                                                                                  |
|     * Pick Pockets: d100 < thief's skill - target's skill, a roll of 100 always fails, Luck      |
|       doesn't count. A target with 255 can't be robbed. A thief / bard target uses its full      |
|       skill, any other creature the value of its creature file. The thief's skill alone decides   |
|       which slots it can take from, (SKILL column of SLTSTEAL.2DA). The item taken is one of the |
|       items in those slots that can be stolen, (not flagged unstealable on the creature,          |
|       droppable in its item file, and not the weapon the target holds); with none the theft      |
|       fails with "nothing to steal". Every theft rolls the full chance, whichever item it takes.  |
|     * Hide in Shadows: d100 - 1 - Luck < (Move Silently + Hide in Shadows) / 2 / light, where    |
|       light is 1 in the dark up to 2 in bright daylight. A roll of 100 always fails, unless      |
|       Luck lowers it. Hiding always fails while an enemy is in view.                              |
|     * Set Snare: d100 - 1 - Luck < Set Traps. Set Traps 0 always fails, 100 or more always       |
|       succeeds. A failed basic snare hurts the trapper when a second d100 rolls above 75.        |
|       Setting one always fails while an enemy is in view.                                         |
|     * Find Traps: no roll, a trap is found when Find Traps is at least its detection difficulty, |
|       (100 is never found).                                                                      |
+--------------------------------------------------------------------------------------------------+
--]]

-- The popup this module adds its panel to, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")
-- The area of find traps and its drawing on the ground, (shared with Casting Info and Turn Undead Info)
Infinity_DoFile("ZJArea")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
ZJThievingInfo_Private_Switch = EEex_Options_Register("ZJThievingInfo_Enable", ZJPopup_NewSwitch("Thieving Info", {
	["onChange"] = function(self, oldValue) ZJThievingInfo_SetEnabled(self:get() ~= 0) end,
}))

ZJThievingInfo_Private_FontPoint = EEex_Options_Register("ZJThievingInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = 11,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Thieving Info Module: Font Point" }),
}))

-- An on / off option of this module, (on by default), "Thieving Info Module: <key>" in the ini
local registerToggle = function(name, key)
	return EEex_Options_Register("ZJThievingInfo_"..name, EEex_Options_Option.new({
		["default"]  = 1,
		["type"]     = EEex_Options_ToggleType.new(),
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Thieving Info Module: "..key }),
	}))
end

ZJThievingInfo_Private_ShowPickPockets   = registerToggle("ShowPickPockets",   "Show Pick Pockets")
ZJThievingInfo_Private_ShowSlots         = registerToggle("ShowSlots",         "Show Reachable Slots")
ZJThievingInfo_Private_ShowItems         = registerToggle("ShowItems",         "Show Stealable Items")
ZJThievingInfo_Private_ShowSnare         = registerToggle("ShowSnare",         "Show Set Snare")
ZJThievingInfo_Private_ShowHide          = registerToggle("ShowHide",          "Show Hide in Shadows")
ZJThievingInfo_Private_ShowFindTraps     = registerToggle("ShowFindTraps",     "Show Find Traps")
ZJThievingInfo_Private_ShowFindTrapsArea = registerToggle("ShowFindTrapsArea", "Show Find Traps Area")
ZJThievingInfo_Private_ShowSteal         = registerToggle("ShowSteal",         "Show Steal")
ZJThievingInfo_Private_ColorChances      = registerToggle("ColorChances",      "Color Chances")

-- The color of the find traps area, one of the bar colors, (ZJBarCol.lua), so it can match the "Modal Timer". It
-- starts from Casting Info's old "Turn Undead / Find Traps Area Color".
ZJThievingInfo_Private_FindTrapsAreaColor = ZJArea_RegisterModalColorOption("ZJThievingInfo_FindTrapsAreaColor",
	"Thieving Info Module: Find Traps Area Color")

-- The entry of an on / off option of this module
local toggleEntry = function(name)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJThievingInfo_"..name,
		["label"]       = "ZJBattleSense_Options_TRANSLATION_ThievingInfo_"..name,
		["description"] = "ZJBattleSense_Options_TRANSLATION_ThievingInfo_"..name.."_Description",
		["widget"]      = EEex_Options_ToggleWidget.new(),
	})
end

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_ThievingInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJThievingInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_ThievingInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_ThievingInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		toggleEntry("ShowPickPockets"),
		toggleEntry("ShowSlots"),
		toggleEntry("ShowItems"),
		toggleEntry("ShowSnare"),
		toggleEntry("ShowHide"),
		toggleEntry("ShowFindTraps"),
		toggleEntry("ShowFindTrapsArea"),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJThievingInfo_FindTrapsAreaColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_ThievingInfo_FindTrapsAreaColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_ThievingInfo_FindTrapsAreaColor_Description",
			["widget"]      = ZJBarColors_ColorWidget.new(),
		}),
		toggleEntry("ShowSteal"),
		toggleEntry("ColorChances"),
	},
} end)

-----------
-- State --
-----------

ZJThievingInfo_Private_Enabled = true

function ZJThievingInfo_Private_T(key)
	return getUiString("ZJBattleSense_TRANSLATION_ThievingInfo_"..key)
end

-- `text` in the "Good Color" if `good`, else in the "Bad Color", (ZJBarCol.lua)
function ZJThievingInfo_Private_Color(text, good)
	return (good and ZJBarColors_BetterColorStr() or ZJBarColors_WorseColorStr())..text.."^-"
end

-- A chance in percent, 0% in the "Bad Color", any other chance in the "Good Color", (no color with "Color Chances" off)
function ZJThievingInfo_Private_FormatChance(chance)
	if ZJThievingInfo_Private_ColorChances:get() == 0 then return string.format("%d%%", chance) end
	return ZJThievingInfo_Private_Color(string.format("%d%%", chance), chance > 0)
end

-- A chance in percent for a try where one failure costs something, (the victim turns hostile, a snare hurts the
-- thief): up to 50% in the "Bad Color", from there blending into the "Good Color" at 100%, (no color with "Color
-- Chances" off)
function ZJThievingInfo_Private_FormatRiskyChance(chance)
	if ZJThievingInfo_Private_ColorChances:get() == 0 then return string.format("%d%%", chance) end
	return ZJBarColors_BlendColorStr((chance - 50) / 50)..string.format("%d%%", chance).."^-"
end

-- The selected characters, (in selection order)
function ZJThievingInfo_Private_GetCharacters()
	local characters = {}
	EEex_Sprite_IterateSelected(function(sprite)
		table.insert(characters, sprite)
	end)
	return characters
end

-- The rules are shared with Combat Log, (ZJSprite.lua)
ZJThievingInfo_Private_IsEnemyInView = ZJSprite_IsEnemyInView
ZJThievingInfo_Private_RollChance    = ZJSprite_GetRollChance

------------------
-- Pick Pockets --
------------------

-- The slots a thief can take from, by the rows of SLTSTEAL.2DA: the lowest SKILL of the rows is what the group needs
ZJThievingInfo_Private_SlotGroups = {
	{ ["key"] = "SlotsBackpack",   ["rows"] = { "INV1" } },
	{ ["key"] = "SlotsQuickItems", ["rows"] = { "MISC1", "AMMO1" } },
	{ ["key"] = "SlotsRings",      ["rows"] = { "RING_LEFT", "RING_RIGHT" } },
	{ ["key"] = "SlotsWorn",       ["rows"] = { "AMULET", "BELT", "CLOAK", "GAUNTLETS" } },
	{ ["key"] = "SlotsWeapons",    ["rows"] = { "WEAPON1" } },
}

ZJThievingInfo_Private_SlotSkills = nil -- [group index] = the skill it needs, or false if it can't be stolen from

function ZJThievingInfo_Private_GetSlotSkills()
	local skills = ZJThievingInfo_Private_SlotSkills
	if skills ~= nil then return skills end
	skills = {}
	local ok, array = pcall(EEex_Resource_Load2DA, "SLTSTEAL")
	for index, group in ipairs(ZJThievingInfo_Private_SlotGroups) do
		local lowest = nil
		for _, row in ipairs(group.rows) do
			local value = ok and tonumber(array:getAtLabels("SKILL", row)) or nil
			-- 0 is a slot that can't be stolen from
			if value ~= nil and value > 0 and (lowest == nil or value < lowest) then
				lowest = value
			end
		end
		skills[index] = lowest or false
	end
	ZJThievingInfo_Private_SlotSkills = skills
	return skills
end

-- The slots `skill` can take from, "backpack, quick items, rings", or nil if none
function ZJThievingInfo_Private_DescribeSlots(skill)
	local names = {}
	for index, needed in ipairs(ZJThievingInfo_Private_GetSlotSkills()) do
		if needed and skill >= needed then
			table.insert(names, ZJThievingInfo_Private_T(ZJThievingInfo_Private_SlotGroups[index].key))
		end
	end
	return #names > 0 and table.concat(names, ", ") or nil
end

-- The rows of SLTSTEAL.2DA in the order of a creature's inventory slots, (m_equipment.m_items, SLOTS.IDS): the first is
-- slot 0
ZJThievingInfo_Private_SlotRows = {
	"AMULET", "ARMOUR", "BELT", "BOOTS", "CLOAK", "GAUNTLETS", "HELMET", "RING_LEFT", "RING_RIGHT", "SHIELD", "FIST",
	"AMMO1", "AMMO2", "AMMO3", "AMMO4", "MISC1", "MISC2", "MISC3",
	"INV1", "INV2", "INV3", "INV4", "INV5", "INV6", "INV7", "INV8",
	"INV9", "INV10", "INV11", "INV12", "INV13", "INV14", "INV15", "INV16",
	"SUMMONED", "WEAPON1", "WEAPON2", "WEAPON3", "WEAPON4",
}

ZJThievingInfo_Private_SlotRowSkills = nil -- [slot] = the skill it needs, or false if it can't be stolen from

function ZJThievingInfo_Private_GetSlotRowSkills()
	local skills = ZJThievingInfo_Private_SlotRowSkills
	if skills ~= nil then return skills end
	skills = {}
	local ok, array = pcall(EEex_Resource_Load2DA, "SLTSTEAL")
	for index, row in ipairs(ZJThievingInfo_Private_SlotRows) do
		local value = ok and tonumber(array:getAtLabels("SKILL", row)) or nil
		-- 0 is a slot that can't be stolen from
		skills[index - 1] = value ~= nil and value > 0 and value or false
	end
	ZJThievingInfo_Private_SlotRowSkills = skills
	return skills
end

-- The most items listed per thief, the rest are counted in one line
ZJThievingInfo_Private_MaxItemLines = 8

ZJThievingInfo_Private_ItemHeaders = {} -- [resref] = { droppable, identifiedName, genericName }, or false if not found

function ZJThievingInfo_Private_FetchString(strref)
	if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
	return Infinity_FetchString(strref) or ""
end

-- What the popup needs of the item file `resref`, or nil if there is none
function ZJThievingInfo_Private_GetItemHeader(resref)
	local cached = ZJThievingInfo_Private_ItemHeaders[resref]
	if cached ~= nil then return cached or nil end
	local header = EEex_Resource_Demand(resref, "ITM")
	cached = header ~= nil and {
		["droppable"]      = EEex_BAnd(header.itemFlags, 0x4) ~= 0, -- BIT2 = droppable
		["identifiedName"] = ZJThievingInfo_Private_FetchString(header.identifiedName),
		["genericName"]    = ZJThievingInfo_Private_FetchString(header.genericName),
	} or false
	ZJThievingInfo_Private_ItemHeaders[resref] = cached
	return cached or nil
end

-- The name of a carried item `item`, (its unidentified name until it is identified), or nil if it can't be stolen:
-- flagged unstealable on the creature, (BIT1 of its flags), or not droppable in its item file
function ZJThievingInfo_Private_GetStealableItemName(item)
	if EEex_BAnd(item.m_flags, 0x2) ~= 0 then return nil end
	local resref = item.cResRef:get():upper()
	local header = ZJThievingInfo_Private_GetItemHeader(resref)
	if header == nil or not header.droppable then return nil end
	local name = EEex_BAnd(item.m_flags, 0x1) ~= 0 and header.identifiedName or ""
	if name == "" then name = header.genericName end
	return name ~= "" and name or resref
end

-- The items of `target` that a thief with `skill` can take, in slot order, as a list of { name, count }, (items with
-- the same name are listed once, count = the slots holding one), and the number of slots they are in. The weapon the
-- target holds, (its selected weapon slot), is never taken.
function ZJThievingInfo_Private_GetStealableItems(target, skill)
	local list, byName, total = {}, {}, 0
	local equipment = target.m_equipment
	local items = equipment.m_items
	local selectedWeapon = equipment.m_selectedWeapon
	local skills = ZJThievingInfo_Private_GetSlotRowSkills()
	for slot = 0, #ZJThievingInfo_Private_SlotRows - 1 do
		local needed = skills[slot]
		if needed and skill >= needed and slot ~= selectedWeapon then
			local ok, item = pcall(function() return items:get(slot) end)
			local name = ok and item ~= nil and ZJThievingInfo_Private_GetStealableItemName(item) or nil
			if name ~= nil then
				total = total + 1
				local entry = byName[name]
				if entry == nil then
					entry = { ["name"] = name, ["count"] = 0 }
					byName[name] = entry
					table.insert(list, entry)
				end
				entry.count = entry.count + 1
			end
		end
	end
	return list, total
end

-- The lines of the items `skill` can take from `target`, "Potion of Healing x2". Every theft rolls the thief's full
-- chance, (the item it takes doesn't change it), so the items have no chance of their own.
function ZJThievingInfo_Private_DescribeItems(target, skill)
	local list, total = ZJThievingInfo_Private_GetStealableItems(target, skill)
	if total == 0 then
		return { "   "..ZJThievingInfo_Private_Color(ZJThievingInfo_Private_T("PickPocketsNoItems"), false) }
	end
	local lines = {}
	for index, entry in ipairs(list) do
		if index > ZJThievingInfo_Private_MaxItemLines then
			table.insert(lines, "   "..string.format(ZJThievingInfo_Private_T("PickPocketsMoreItems"), #list - index + 1))
			break
		end
		local count = entry.count > 1 and string.format(" x%d", entry.count) or ""
		table.insert(lines, "   "..entry.name..count)
	end
	return lines
end

-- Whether a failure turns the target hostile, (TURN_HOSTILE of PPBEHAVE.2DA)
function ZJThievingInfo_Private_FailureTurnsHostile()
	local ok, hostile = pcall(function() return EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_ruleTables.m_bPPHostile end)
	if not ok then return true end
	return hostile ~= 0 and hostile ~= false
end

function ZJThievingInfo_Private_DescribePickPockets(target)

	local lines = { string.format(ZJThievingInfo_Private_T("PickPocketsOn"), target:getName()) }
	local targetSkill = ZJSprite_GetPickPocketDefense(target)

	if targetSkill == 255 then
		table.insert(lines, ZJThievingInfo_Private_Color(string.format(ZJThievingInfo_Private_T("PickPocketsImpossible"), target:getName()), false))
		return table.concat(lines, "\n")
	end

	local anyThief = false
	for _, sprite in ipairs(ZJThievingInfo_Private_GetCharacters()) do
		local chance, skill = ZJSprite_GetPickPocketChance(sprite, target)
		if skill > 0 then
			anyThief = true
			local roll = targetSkill ~= 0 and string.format(ZJThievingInfo_Private_T("PickPocketsRollTarget"), skill, targetSkill)
				or string.format(ZJThievingInfo_Private_T("PickPocketsRoll"), skill)
			local line = string.format("%s: %s %s", sprite:getName(), ZJThievingInfo_Private_FormatRiskyChance(chance), roll)
			local slots = ZJThievingInfo_Private_ShowSlots:get() ~= 0 and ZJThievingInfo_Private_DescribeSlots(skill) or nil
			if slots ~= nil then
				line = line..", "..string.format(ZJThievingInfo_Private_T("PickPocketsSlots"), slots)
			end
			table.insert(lines, line)
			if chance > 0 and ZJThievingInfo_Private_ShowItems:get() ~= 0 then
				for _, itemLine in ipairs(ZJThievingInfo_Private_DescribeItems(target, skill)) do
					table.insert(lines, itemLine)
				end
			end
		end
	end
	if not anyThief then return nil end

	if ZJThievingInfo_Private_FailureTurnsHostile() then
		table.insert(lines, string.format(ZJThievingInfo_Private_T("PickPocketsHostile"), target:getName()))
	end

	return table.concat(lines, "\n")
end

-- Whether the thieving cursor, (pick pockets / open locks / disarm), waits for a target
function ZJThievingInfo_Private_IsThieving()
	local state = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_nState
	if state ~= 1 and state ~= 2 then return false end
	return EEex_Actionbar_GetArray().m_nSelectedButton == EEex_Actionbar_ButtonType.THIEVING
end

---------------
-- Set Snare --
---------------

-- The basic snare, the only one a failure can hurt the trapper with, (a special snare never does)
ZJThievingInfo_Private_BasicSnares = { ["SPCL412"] = true }

ZJThievingInfo_Private_IsSnareSpell = ZJSprite_IsSnareSpell

-- The snare the first selected character waits to set, (its resref), or nil
function ZJThievingInfo_Private_GetAimedSnare(caster)
	local state = EngineGlobals.g_pBaldurChitin.m_pObjectGame.m_nState
	if state ~= 1 and state ~= 2 then return nil end
	if EEex_Actionbar_GetArray().m_nSelectedButton == EEex_Actionbar_ButtonType.THIEVING then return nil end
	local resref = caster.m_currentUseButton.m_abilityId.m_res:get():upper()
	if resref == "" or not ZJThievingInfo_Private_IsSnareSpell(resref) then return nil end
	return resref
end

function ZJThievingInfo_Private_DescribeSnare(caster, resref)

	local chance, skill = ZJSprite_GetSnareChance(caster)
	local luck = caster:getActiveStats().m_nLuck

	local roll = luck ~= 0 and string.format(ZJThievingInfo_Private_T("SetTrapsRollLuck"), skill, luck)
		or string.format(ZJThievingInfo_Private_T("SetTrapsRoll"), skill)
	local lines = { string.format("%s: %s %s", caster:getName(), ZJThievingInfo_Private_FormatRiskyChance(chance), roll) }

	if ZJThievingInfo_Private_IsEnemyInView(caster) then
		table.insert(lines, ZJThievingInfo_Private_Color(ZJThievingInfo_Private_T("SnareEnemyInView"), false))
	elseif chance < 100 and ZJThievingInfo_Private_BasicSnares[resref] then
		table.insert(lines, string.format(ZJThievingInfo_Private_T("SnareHurts"), caster:getName()))
	end

	return table.concat(lines, "\n")
end

---------------------------------
-- Hide in Shadows, Find Traps --
---------------------------------

ZJThievingInfo_Private_ActionbarMenuName = "WORLD_ACTIONBAR"
ZJThievingInfo_Private_ActionbarButtons = nil -- Array of { item, index }, the buttons of the action bar

-- The buttons of the action bar, (the ones with an "actionBar <index>"), see Casting Info's version
function ZJThievingInfo_Private_GetActionbarButtons()
	local buttons = ZJThievingInfo_Private_ActionbarButtons
	if buttons ~= nil then return buttons end
	buttons = {}
	local menu = EEex_Menu_Find(ZJThievingInfo_Private_ActionbarMenuName)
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
	ZJThievingInfo_Private_ActionbarButtons = buttons
	return buttons
end

-- The button type, (EEex_Actionbar_ButtonType), of the action bar button under the cursor, or nil
function ZJThievingInfo_Private_GetHoveredButtonType()
	if not Infinity_IsMenuOnStack(ZJThievingInfo_Private_ActionbarMenuName) then return nil end
	for _, button in ipairs(ZJThievingInfo_Private_GetActionbarButtons()) do
		local x, y, w, h = button.item:getArea()
		if EEex_Menu_IsCursorWithinRect(x, y, w, h) then
			return EEex_Actionbar_GetArray().m_buttonTypes:get(button.index)
		end
	end
	return nil
end

-- The light divides the skill by 1 in the dark up to 2 in bright daylight
ZJThievingInfo_Private_DarkDivider = 1
ZJThievingInfo_Private_DaylightDivider = 2

function ZJThievingInfo_Private_DescribeHide(sprite)

	local stats = sprite:getActiveStats()
	local moveSilently = stats.m_nMoveSilently
	local hideInShadows = stats.m_nHideInShadows
	local luck = stats.m_nLuck
	local combined = moveSilently + hideInShadows

	local chanceAt = function(divider)
		local threshold = math.floor(combined / (2 * divider))
		return ZJThievingInfo_Private_RollChance(threshold, luck, true)
	end

	local lines = {
		string.format(ZJThievingInfo_Private_T("Hide"), sprite:getName(),
			ZJThievingInfo_Private_FormatChance(chanceAt(ZJThievingInfo_Private_DarkDivider)),
			ZJThievingInfo_Private_FormatChance(chanceAt(ZJThievingInfo_Private_DaylightDivider))),
		luck ~= 0 and string.format(ZJThievingInfo_Private_T("HideRollLuck"), moveSilently, hideInShadows, luck)
			or string.format(ZJThievingInfo_Private_T("HideRoll"), moveSilently, hideInShadows),
	}

	if ZJThievingInfo_Private_IsEnemyInView(sprite) then
		table.insert(lines, ZJThievingInfo_Private_Color(ZJThievingInfo_Private_T("HideEnemyInView"), false))
	end

	return table.concat(lines, "\n")
end

function ZJThievingInfo_Private_DescribeFindTraps(sprite)
	local skill = sprite:getActiveStats().m_nTraps
	if skill <= 0 then return nil end
	return string.format(ZJThievingInfo_Private_T("FindTraps"), sprite:getName(), skill, math.min(skill, 99))
end

-- The ground find traps searches, around the selected character while the Find Traps button is under the cursor, (see
-- ZJArea_AddAreaProvider()), or nil. Only while the "Popup Key" allows the popup, like the popup.
function ZJThievingInfo_Private_GetFindTrapsArea()

	if not ZJThievingInfo_Private_Enabled or ZJThievingInfo_Private_ShowFindTrapsArea:get() == 0
		or not ZJPopup_IsOpenAllowed(ZJThievingInfo_Private_Switch)
	then
		return nil
	end

	if ZJThievingInfo_Private_GetHoveredButtonType() ~= EEex_Actionbar_ButtonType.FIND_TRAPS then return nil end

	local sprite = EEex_Sprite_GetSelected()
	if not EEex_GameObject_IsSprite(sprite) then return nil end

	return {
		["gameX"] = sprite.m_pos.x, ["gameY"] = sprite.m_pos.y,
		["range"] = ZJArea_GetModalRange(sprite),
		["color"] = ZJThievingInfo_Private_FindTrapsAreaColor:get(),
	}
end

-----------
-- Steal --
-----------

-- Stealing from a store, (the "Steal" button of its Buy and Sell panel): d100 <= Pick Pockets - the store's stealing
-- difficulty, Luck doesn't count. A difficulty of exactly 100 always fails. A failure turns the owner hostile.

ZJThievingInfo_Private_StoreMenuName = "STORE_BUYSELL"
ZJThievingInfo_Private_StealButtonText = "STEAL_BUTTON"
ZJThievingInfo_Private_StealButton = nil -- The Steal button's item, false if the menu has none, nil until looked up

-- Whether the store screen is the active one
function ZJThievingInfo_Private_IsStoreOpen()
	local chitin = EngineGlobals.g_pBaldurChitin
	local activeEngine = chitin.pActiveEngine
	local storeEngine = chitin.m_pEngineStore
	return activeEngine ~= nil and storeEngine ~= nil and EEex_UDToPtr(activeEngine) == EEex_UDToPtr(storeEngine)
end

-- The text of a menu item, (its text variant, which the engine keeps translated, or a function giving it), or nil
function ZJThievingInfo_Private_GetItemText(item)
	local ok, text = pcall(function() return EEex_Menu_GetItemVariant(item.text.text) end)
	if not ok then return nil end
	if type(text) == "function" then
		local okCall, result = pcall(text)
		text = okCall and result or nil
	end
	return type(text) == "string" and text or nil
end

-- The Steal button of the store's Buy and Sell panel, (the button with the text of STEAL_BUTTON), or nil
function ZJThievingInfo_Private_GetStealButton()
	local button = ZJThievingInfo_Private_StealButton
	if button ~= nil then return button end
	local key = ZJThievingInfo_Private_StealButtonText
	local translated = getUiString(key)
	local menu = EEex_Menu_Find(ZJThievingInfo_Private_StoreMenuName)
	local item = menu ~= nil and menu.items or nil
	while item do
		local text = ZJThievingInfo_Private_GetItemText(item)
		if text ~= nil and (text == key or text == translated) then
			-- Found once, kept until the UI is reloaded
			ZJThievingInfo_Private_StealButton = item
			return item
		end
		item = item.next
	end
	return nil
end

-- Whether the cursor is over the store's Steal button, while it is shown
function ZJThievingInfo_Private_IsOverStealButton()
	if not ZJThievingInfo_Private_IsStoreOpen() then return false end
	if not Infinity_IsMenuOnStack(ZJThievingInfo_Private_StoreMenuName) then return false end
	local ok, shown = pcall(function() return (not storeScreen:IsContainer()) and storeScreen:IsStealEnabled() end)
	if not ok or not shown then return false end
	local button = ZJThievingInfo_Private_GetStealButton()
	if button == nil then return false end
	local x, y, w, h = button:getArea()
	return EEex_Menu_IsCursorWithinRect(x, y, w, h)
end

function ZJThievingInfo_Private_DescribeSteal()

	local difficulty = ZJSprite_GetStoreStealDifficulty()
	if difficulty == nil then return nil end

	local sprite = ZJSprite_GetStoreCharacter()
	if sprite == nil then return nil end

	if difficulty == 100 then
		return ZJThievingInfo_Private_Color(ZJThievingInfo_Private_T("StealImpossible"), false)
	end

	local chance, skill = ZJSprite_GetStoreStealChance(sprite, difficulty)

	return table.concat({
		string.format(ZJThievingInfo_Private_T("Steal"), difficulty),
		string.format("%s: %s %s", sprite:getName(), ZJThievingInfo_Private_FormatRiskyChance(chance),
			string.format(ZJThievingInfo_Private_T("PickPocketsRollTarget"), skill, difficulty)),
		ZJThievingInfo_Private_T("StealHostile"),
	}, "\n")
end

----------
-- Text --
----------

-- The text of the panel for what is under the cursor, or nil if this module has nothing to say about it
function ZJThievingInfo_Private_GetText()

	if not ZJThievingInfo_Private_Enabled then return nil end

	-- Over the Steal button of a store
	if ZJThievingInfo_Private_IsOverStealButton() then
		if ZJThievingInfo_Private_ShowSteal:get() == 0 then return nil end
		return ZJThievingInfo_Private_DescribeSteal()
	end

	if e:GetActiveEngine() ~= worldScreen then return nil end

	-- Over the Stealth or Find Traps button
	local buttonType = ZJThievingInfo_Private_GetHoveredButtonType()
	if buttonType ~= nil then
		local sprite = EEex_Sprite_GetSelected()
		if not EEex_GameObject_IsSprite(sprite) then return nil end
		if buttonType == EEex_Actionbar_ButtonType.STEALTH then
			if ZJThievingInfo_Private_ShowHide:get() == 0 then return nil end
			return ZJThievingInfo_Private_DescribeHide(sprite)
		elseif buttonType == EEex_Actionbar_ButtonType.FIND_TRAPS then
			if ZJThievingInfo_Private_ShowFindTraps:get() == 0 then return nil end
			return ZJThievingInfo_Private_DescribeFindTraps(sprite)
		end
		return nil
	end

	-- A creature with the thieving cursor, (Casting Info stays closed for it either way)
	if ZJThievingInfo_Private_IsThieving() then
		if ZJThievingInfo_Private_ShowPickPockets:get() == 0 then return nil end
		local target = EEex_GameObject_GetUnderCursor()
		if not EEex_GameObject_IsSprite(target) then return nil end
		return ZJThievingInfo_Private_DescribePickPockets(target)
	end

	-- A snare waiting for its spot
	local caster = nil
	EEex_Sprite_IterateSelected(function(sprite)
		if caster == nil then caster = sprite end
	end)
	if caster == nil then return nil end
	local snare = ZJThievingInfo_Private_GetAimedSnare(caster)
	if snare ~= nil and ZJThievingInfo_Private_ShowSnare:get() ~= 0 then
		return ZJThievingInfo_Private_DescribeSnare(caster, snare)
	end

	return nil
end

-- @bubb_doc { ZJThievingInfo_SetEnabled }
-- @summary: Temporarily turns the panel on / off. To persist this, change the ``ZJThievingInfo_Enable`` option instead.
function ZJThievingInfo_SetEnabled(enabled)
	ZJThievingInfo_Private_Enabled = enabled
end


-- The action bar's menu is reloaded with the UI
EEex_Menu_AddAfterMainFileReloadedListener(function()
	ZJThievingInfo_Private_ActionbarButtons = nil
	ZJThievingInfo_Private_StealButton = nil
end)

-----------
-- Panel --
-----------

-- Before Casting Info: a snare is aimed like a spell, and the thieving cursor would otherwise show the last spell used
ZJPopup_AddPanel({
	["name"]         = "Thieving Info",
	["priority"]     = 8,
	["getText"]      = ZJThievingInfo_Private_GetText,
	["getFontPoint"] = function() return ZJThievingInfo_Private_FontPoint:get() end,
})

-- After Casting Info: a spell being aimed comes first
ZJArea_AddAreaProvider({
	["name"]     = "Thieving Info",
	["priority"] = 20,
	["getArea"]  = ZJThievingInfo_Private_GetFindTrapsArea,
})
