--[[
+--------------------------------------------------------------------------------------------------+
| ZJSpellInfo - A spell and the party, when hovering a spell                                       |
+--------------------------------------------------------------------------------------------------+
|   Hovering a spell in the wizard / priest spellbook, a quick spell slot of the action bar, or     |
|   Bubb's Spell Menu shows the spell's school, its casting time and duration, the caster level     |
|   and saves the character casts it with, its damage at that level and at the higher levels, and  |
|   the party: who knows it, how many times they can still cast it today, and who can learn it,    |
|   (ZJSplPty.lua, shared with Item Info's scrolls).                                               |
|                                                                                                  |
|   What a spell will do to a creature, while it waits for a target, is Casting Info's.            |
+--------------------------------------------------------------------------------------------------+
--]]

-- The popup this module adds its panel to, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")
-- Who in the party knows / can learn a spell, and how they cast it, (shared with Item Info)
Infinity_DoFile("ZJSplPty")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
ZJSpellInfo_Private_OpenOn = EEex_Options_Register("ZJSpellInfo_Enable", ZJPopup_NewSwitch("Spell Info", {
	["onChange"] = function(self, oldValue) ZJSpellInfo_SetEnabled(self:get() ~= 0) end,
}))

ZJSpellInfo_Private_FontPoint = EEex_Options_Register("ZJSpellInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = 11,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Spell Info Module: Font Point" }),
}))

-- 0 = The bonus to the d20 roll, 1 = What it does to the chance to save, 2 = Both
ZJSpellInfo_Private_SaveDisplayType = EEex_Options_Register("ZJSpellInfo_SaveDisplayType", EEex_Options_Option.new({
	["default"]  = 0,
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 2 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Spell Info Module: Save Display Type" }),
}))

-- An on / off option of this module, (on by default), "Spell Info Module: <key>" in the ini
local registerToggle = function(name, key)
	return EEex_Options_Register("ZJSpellInfo_"..name, EEex_Options_Option.new({
		["default"]  = 1,
		["type"]     = EEex_Options_ToggleType.new(),
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Spell Info Module: "..key }),
	}))
end

ZJSpellInfo_Private_ShowCasting      = registerToggle("ShowCasting",      "Show Casting Time and Duration")
ZJSpellInfo_Private_ShowDamage       = registerToggle("ShowDamage",       "Show Damage")

-- Off by default: the description is long
ZJSpellInfo_Private_ShowDescription = EEex_Options_Register("ZJSpellInfo_ShowDescription", EEex_Options_Option.new({
	["default"]  = 0,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Spell Info Module: Show Description" }),
}))
ZJSpellInfo_Private_ShowParty        = registerToggle("ShowParty",        "Show Party List")
ZJSpellInfo_Private_ShowInSpellbook  = registerToggle("ShowInSpellbook",  "Show In Spellbook")
ZJSpellInfo_Private_ShowInQuickSpell = registerToggle("ShowInQuickSpell", "Show In Quick Spell Slots")
ZJSpellInfo_Private_ShowInBubbMenu   = registerToggle("ShowInBubbMenu",   "Show In Bubb's Spell Menu")

-- The entry of an on / off option of this module
local toggleEntry = function(name)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJSpellInfo_"..name,
		["label"]       = "ZJBattleSense_Options_TRANSLATION_SpellInfo_"..name,
		["description"] = "ZJBattleSense_Options_TRANSLATION_SpellInfo_"..name.."_Description",
		["widget"]      = EEex_Options_ToggleWidget.new(),
	})
end

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_SpellInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJSpellInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_SpellInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_SpellInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJSpellInfo_SaveDisplayType",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_SpellInfo_SaveDisplayType",
			["description"] = "ZJBattleSense_Options_TRANSLATION_SpellInfo_SaveDisplayType_Description",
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
		toggleEntry("ShowCasting"),
		toggleEntry("ShowDamage"),
		toggleEntry("ShowDescription"),
		toggleEntry("ShowParty"),
		toggleEntry("ShowInSpellbook"),
		toggleEntry("ShowInQuickSpell"),
		toggleEntry("ShowInBubbMenu"),
	},
} end)

-------------
-- Globals --
-------------

ZJSpellInfo_Private_Enabled = false -- Set by the "ZJSpellInfo_Enable" option, (the "Battle Sense Modules" tab), once the file has loaded

-----------
-- Panel --
-----------

-- @bubb_doc { ZJSpellInfo_SetEnabled }
-- @summary: Temporarily turns the panel on / off. To persist this, change the ``ZJSpellInfo_Enable`` option instead.
function ZJSpellInfo_SetEnabled(enabled)
	ZJSpellInfo_Private_Enabled = enabled
end

-- @bubb_doc { ZJSpellInfo_IsOpen }
-- @summary: Whether the popup shows this module's panel.
function ZJSpellInfo_IsOpen()
	return ZJPopup_GetCursorPanel() == "Spell Info"
end

ZJSpellInfo_Private_ActionbarMenuName = "WORLD_ACTIONBAR"
ZJSpellInfo_Private_ActionbarButtons = nil -- Array of { item, index }, the buttons of the action bar

-- The buttons of the action bar, (the ones with an "actionBar <index>"), see Casting Info's version
function ZJSpellInfo_Private_GetActionbarButtons()

	local buttons = ZJSpellInfo_Private_ActionbarButtons
	if buttons ~= nil then return buttons end

	buttons = {}
	local menu = EEex_Menu_Find(ZJSpellInfo_Private_ActionbarMenuName)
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

	ZJSpellInfo_Private_ActionbarButtons = buttons
	return buttons
end

---------------
-- Spellbook --
---------------

-- The spell grids of the wizard and priest spellbooks, (UI.menu): the list's name, the menu it is on, and the Lua table
-- it shows, four spells to a row. The lists' own tables only count the rows.
ZJSpellInfo_Private_SpellbookLists = {
	{ ["menu"] = "MAGE",   ["list"] = "bookListMage",        ["spells"] = function() return bookSpells end },
	{ ["menu"] = "MAGE",   ["list"] = "memorizedListMage",   ["spells"] = function() return bottomSpells end },
	{ ["menu"] = "PRIEST", ["list"] = "memorizedListPriest", ["spells"] = function() return bottomSpells end },
	{ ["menu"] = "PRIEST", ["list"] = "bookListPriest",      ["spells"] = function()
		return characters[id].priestSpells[currentSpellLevel]
	end },
}
ZJSpellInfo_Private_SpellbookColumns = 4

ZJSpellInfo_Private_SpellbookItems = nil -- [list name] = uiItem, (false if it isn't there), found again when the UI loads

ZJSpellInfo_Private_SpellbookText    = nil -- The panel's text, built again when the spell changes, (and every so often)
ZJSpellInfo_Private_SpellbookKey     = nil -- The spell the text was last built for
ZJSpellInfo_Private_SpellbookBuiltAt = 0
ZJSpellInfo_Private_SpellbookRefreshInterval = 500 -- Milliseconds
ZJSpellInfo_Private_SpellbookErrorReported = false

ZJSpellInfo_Private_TitleColorStr = "^0xFF64D7FF"

-- The list item named `listName` on the menu `menuName`, or nil
function ZJSpellInfo_Private_GetSpellbookItem(menuName, listName)

	if ZJSpellInfo_Private_SpellbookItems == nil then ZJSpellInfo_Private_SpellbookItems = {} end
	local found = ZJSpellInfo_Private_SpellbookItems[listName]
	if found ~= nil then return found or nil end

	found = false
	local menu = EEex_Menu_Find(menuName)
	if menu ~= nil then
		local item = menu.items
		while item do
			if item.type == uiItemType.ITEM_LIST and item.name:get() == listName then
				found = item
				break
			end
			item = item.next
		end
	end

	ZJSpellInfo_Private_SpellbookItems[listName] = found
	return found or nil
end

-- The spell of a spellbook grid under the cursor: its resref and the area of its cell, (x, y, w, h), or nil
function ZJSpellInfo_Private_FindHoveredSpellbookSpell()

	for _, entry in ipairs(ZJSpellInfo_Private_SpellbookLists) do

		if Infinity_IsMenuOnStack(entry.menu) then

			local item = ZJSpellInfo_Private_GetSpellbookItem(entry.menu, entry.list)

			if item then

				local x, y, w, h = item:getArea()

				if EEex_Menu_IsCursorWithinRect(x, y, w, h) then

					local okSpells, spells = pcall(entry.spells)
					if not okSpells or type(spells) ~= "table" then return nil end

					-- The cells are square, (as wide as a row is high), the scrollbar is to the right of them
					local cellSize = item.list.rowheight
					if cellSize <= 0 then return nil end

					-- The scrollbar moves the rows up by making their top negative
					local okTop, scrollTop = pcall(function() return item.scrollbar.top end)
					if not okTop or type(scrollTop) ~= "number" then scrollTop = 0 end

					local mouseX, mouseY = EEex_Menu_GetMousePos()
					local column = math.floor((mouseX - x) / cellSize) + 1
					local row = math.floor((mouseY - y - scrollTop) / cellSize) + 1
					if column < 1 or column > ZJSpellInfo_Private_SpellbookColumns or row < 1 then return nil end

					local spell = spells[ZJSpellInfo_Private_SpellbookColumns * (row - 1) + column]
					if type(spell) ~= "table" or type(spell.resref) ~= "string" or spell.resref == "" then return nil end

					local cellX = x + (column - 1) * cellSize
					local cellY = y + scrollTop + (row - 1) * cellSize
					return spell.resref:upper(), { cellX, cellY, cellSize, cellSize }
				end
			end
		end
	end

	return nil
end

-- The action bar's button types, (EEex_Actionbar_ButtonType), of the quick spell slots => their index in m_quickSpells
ZJSpellInfo_Private_QuickSpellButtonTypes = { [24] = 0, [25] = 1, [26] = 2 }


-- The action bar's states, (EEex_Actionbar_GetState), that list the character's spells as buttons: 102 = pick a quick
-- spell, 103 = cast a spell, 113 / 114 = the same for a cleric / mage
ZJSpellInfo_Private_SpellListStates = { [102] = true, [103] = true, [113] = true, [114] = true }

ZJSpellInfo_Private_SpellListCache = { ["key"] = nil, ["resref"] = nil }

-- Returns the resref of the memorized spell of `sprite` whose name is in the tooltip `text` of a button of the spell
-- list, ("F6 : Power Word, Sleep"; the engine's button data isn't in EEex's bindings, its tooltip is), the longest name
-- that matches, or nil. The same way Casting Info finds a hovered spell button.
function ZJSpellInfo_Private_FindSpellByTooltip(sprite, text)

	local best, bestLength = nil, 0

	-- 2 = the memorized spells
	local list = sprite:GetQuickButtons(2, false)
	EEex_Utility_IterateCPtrList(list, function(buttonData)
		local resref = buttonData.m_abilityId.m_res:get():upper()
		local header = resref ~= "" and EEex_Resource_Demand(resref, "SPL") or nil
		local name = header ~= nil and Infinity_FetchString(header.genericName) or ""
		if name ~= "" and #name > bestLength and text:find(name, 1, true) then
			best, bestLength = resref, #name
		end
	end)
	EEex_Utility_FreeCPtrList(list)

	return best
end

-- The spell of the spell list button `index`, (the action bar while it lists the spells), of `sprite`, or nil
function ZJSpellInfo_Private_GetSpellListSpell(sprite, index)

	if not ZJSpellInfo_Private_SpellListStates[EEex_Actionbar_GetState()] then return nil end

	-- Its tooltip, also while a popup hides it, (ZJPopup_HideActionbarTooltip())
	local text = ZJPopup_GetActionbarTooltip(index)
	if type(text) ~= "string" or text == "" then return nil end

	local cache = ZJSpellInfo_Private_SpellListCache
	local key = string.format("%d:%d:%s", sprite.m_id, index, text)
	if cache.key ~= key then
		cache.key = key
		cache.resref = ZJSpellInfo_Private_FindSpellByTooltip(sprite, text)
	end
	return cache.resref
end

-- The spell in a quick spell slot of the action bar under the cursor, or in the spell list the action bar shows after
-- Cast Spell: its resref, the area of its button, (x, y, w, h), and the button's index, or nil
function ZJSpellInfo_Private_FindHoveredQuickSpell()

	if e:GetActiveEngine() ~= worldScreen then return nil end
	if not Infinity_IsMenuOnStack(ZJSpellInfo_Private_ActionbarMenuName) then return nil end

	for _, button in ipairs(ZJSpellInfo_Private_GetActionbarButtons()) do

		local x, y, w, h = button.item:getArea()

		if EEex_Menu_IsCursorWithinRect(x, y, w, h) then

			local sprite = EEex_Sprite_GetSelected()
			if not EEex_GameObject_IsSprite(sprite) then return nil end

			local buttonType = EEex_Actionbar_GetArray().m_buttonTypes:get(button.index)
			local quickSpellIndex = ZJSpellInfo_Private_QuickSpellButtonTypes[buttonType]
			if quickSpellIndex == nil then
				-- Not a quick spell slot: a button of the spell list, (after Cast Spell), or no spell at all
				local resref = ZJSpellInfo_Private_GetSpellListSpell(sprite, button.index)
				if resref == nil then return nil end
				return resref, { x, y, w, h }, button.index
			end

			-- The quick slots are kept with the character's save data, (CGameSaveCharacter). It is an array of the buttons'
			-- data itself, (not of pointers), which the bindings index with getReference()
			local quickSpells = sprite.m_gameSaveData.m_quickSpells
			local buttonData = quickSpells.getReference ~= nil and quickSpells:getReference(quickSpellIndex)
				or quickSpells:get(quickSpellIndex)
			local resref = buttonData.m_abilityId.m_res:get()
			if resref == "" then return nil end

			return resref:upper(), { x, y, w, h }, button.index
		end
	end

	return nil
end

-- Bubb's Spell Menu, (bubb_spell_menu_extended): its spell buttons are instances of a template, each with the spell
-- in B3Spell_InstanceIDs[menu][template].instanceData[instanceId].spellData
ZJSpellInfo_Private_BubbMenuName = "B3Spell_Menu"
ZJSpellInfo_Private_BubbActionTemplate = "B3Spell_Menu_TEMPLATE_Action"

-- The instance data of Bubb's spell buttons, or nil if the mod isn't there
function ZJSpellInfo_Private_GetBubbInstances()
	if type(B3Spell_InstanceIDs) ~= "table" then return nil end
	local menuEntry = B3Spell_InstanceIDs[ZJSpellInfo_Private_BubbMenuName]
	local templateEntry = menuEntry and menuEntry[ZJSpellInfo_Private_BubbActionTemplate]
	return templateEntry and templateEntry.instanceData or nil
end

-- The spell of Bubb's Spell Menu under the cursor: its resref and the area of its button, (x, y, w, h), or nil
function ZJSpellInfo_Private_FindHoveredBubbSpell()

	if not Infinity_IsMenuOnStack(ZJSpellInfo_Private_BubbMenuName) then return nil end
	local instances = ZJSpellInfo_Private_GetBubbInstances()
	if instances == nil then return nil end

	local menu = EEex_Menu_Find(ZJSpellInfo_Private_BubbMenuName)
	if menu == nil then return nil end

	local item = menu.items
	while item do
		if item.templateName:get() == ZJSpellInfo_Private_BubbActionTemplate then
			local x, y, w, h = item:getArea()
			if EEex_Menu_IsCursorWithinRect(x, y, w, h) then
				-- An inline header, (a spell level's button), has no spell
				local instance = instances[item.instanceId]
				local spellData = instance and instance.enabled and instance.spellData
				local resref = spellData and spellData.spellResref
				if type(resref) ~= "string" or resref == "" then return nil end
				return resref:upper(), { x, y, w, h }
			end
		end
		item = item.next
	end

	return nil
end

-- The spell under the cursor, in a spellbook, a quick spell slot or Bubb's Spell Menu: its resref, the area to put the
-- popup above, the action bar button's index for a quick spell, and whether it is the selected character's, (not that
-- of the open spellbook), or nil
function ZJSpellInfo_Private_FindHoveredSpell()
	local resref, area, buttonIndex
	if ZJSpellInfo_Private_ShowInSpellbook:get() ~= 0 then
		resref, area = ZJSpellInfo_Private_FindHoveredSpellbookSpell()
		if resref ~= nil then return resref, area, nil, false end
	end
	if ZJSpellInfo_Private_ShowInQuickSpell:get() ~= 0 then
		resref, area, buttonIndex = ZJSpellInfo_Private_FindHoveredQuickSpell()
		if resref ~= nil then return resref, area, buttonIndex, true end
	end
	if ZJSpellInfo_Private_ShowInBubbMenu:get() ~= 0 then
		resref, area = ZJSpellInfo_Private_FindHoveredBubbSpell()
		if resref ~= nil then return resref, area, nil, true end
	end
	return nil
end

-- The character a hovered spell belongs to: the one whose spellbook is open, (UI.menu's global `id`), or for a quick
-- spell slot / Bubb's Spell Menu, the selected one. nil if there is none.
function ZJSpellInfo_Private_GetSpellbookSprite(ofSelected)
	local sprite = nil
	if not ofSelected and type(id) == "number" then
		local ok, bookSprite = pcall(EEex_GameObject_Get, id)
		if ok then sprite = bookSprite end
	end
	if not EEex_GameObject_IsSprite(sprite) then sprite = EEex_Sprite_GetSelected() end
	return EEex_GameObject_IsSprite(sprite) and sprite or nil
end

-- The text of the spellbook panel for the spell `resref` of `sprite`: its name and level, and the caster level and
-- saves `sprite` casts it with, and who in the party knows it, can learn it, and how many times they can still cast it
-- today, (a scroll also shows its description, Item Info)
function ZJSpellInfo_Private_BuildSpellbookText(resref, sprite)

	local spell = ZJSpellParty_GetSpell(resref)
	local name = spell ~= nil and spell.name ~= "" and spell.name or resref

	local text = ZJSpellInfo_Private_TitleColorStr..name.."^-"
	local schoolLine = ZJSpellParty_GetSchoolLine(resref, sprite)
	if schoolLine ~= nil then text = text.."\n"..schoolLine end

	local saveDisplayType = ZJSpellInfo_Private_SaveDisplayType:get()

	local casterLine = sprite ~= nil and ZJSpellParty_GetCasterLine(sprite, resref, {
		["hideCasting"]     = ZJSpellInfo_Private_ShowCasting:get() == 0,
		["saveDisplayType"] = saveDisplayType,
	}) or nil
	if casterLine ~= nil then text = text.."\n\n"..casterLine end

	-- Its damage and statuses at the caster level, and at the higher caster levels where they change
	if ZJSpellInfo_Private_ShowDamage:get() ~= 0 then
		local okEffects, effectLines = pcall(ZJSpellParty_GetSpellEffectLines, resref, sprite)
		if okEffects and #effectLines > 0 then
			text = text.."\n\n"..table.concat(effectLines, "\n")
		elseif not okEffects and not ZJSpellInfo_Private_SpellbookErrorReported then
			ZJSpellInfo_Private_SpellbookErrorReported = true
			Infinity_DisplayString("[Battle Sense] Spell Info, damage: "..tostring(effectLines))
		end
	end

	if ZJSpellInfo_Private_ShowParty:get() ~= 0 then
		local partyLines = ZJSpellParty_GetPartyLines(resref, saveDisplayType)
		if #partyLines > 0 then text = text.."\n\n"..table.concat(partyLines, "\n") end
	end

	-- Last, it is long: the spell's whole description
	if ZJSpellInfo_Private_ShowDescription:get() ~= 0 then
		local okDescription, description = pcall(ZJSpellParty_GetDescription, resref, true)
		if okDescription and description ~= "" then
			text = text.."\n\n"..description
		end
	end

	return text
end

-- The text of the spellbook panel, (see ZJPopup_AddPanel()), and the cell to put it above, or nil
function ZJSpellInfo_Private_GetSpellbookText()

	if not ZJSpellInfo_Private_Enabled then return nil end

	local ok, resref, area, buttonIndex, ofSelected = pcall(ZJSpellInfo_Private_FindHoveredSpell)
	if not ok then
		if not ZJSpellInfo_Private_SpellbookErrorReported then
			ZJSpellInfo_Private_SpellbookErrorReported = true
			Infinity_DisplayString("[Battle Sense] Spell Info: "..tostring(resref))
		end
		return nil
	end
	if resref == nil then return nil end

	local sprite = ZJSpellInfo_Private_GetSpellbookSprite(ofSelected)
	local key = resref.."|"..(sprite and sprite.m_id or -1)

	local curTick = Infinity_GetClockTicks()
	if key ~= ZJSpellInfo_Private_SpellbookKey
		or curTick - ZJSpellInfo_Private_SpellbookBuiltAt >= ZJSpellInfo_Private_SpellbookRefreshInterval
	then
		local okText, text = pcall(ZJSpellInfo_Private_BuildSpellbookText, resref, sprite)
		if not okText then
			if not ZJSpellInfo_Private_SpellbookErrorReported then
				ZJSpellInfo_Private_SpellbookErrorReported = true
				Infinity_DisplayString("[Battle Sense] Spell Info: "..tostring(text))
			end
			return nil
		end
		ZJSpellInfo_Private_SpellbookText = text
		ZJSpellInfo_Private_SpellbookKey = key
		ZJSpellInfo_Private_SpellbookBuiltAt = curTick
	end

	-- An action bar button's own tooltip, (the spell's name), would sit under the popup
	if buttonIndex ~= nil then ZJPopup_HideActionbarTooltip(buttonIndex) end

	return ZJSpellInfo_Private_SpellbookText, { ["above"] = area }
end

-- The spell's own tooltip, (its name), would sit under the popup. UI.menu defines spellTooltip() each time it loads, so
-- it is wrapped again every time.
function ZJSpellInfo_Private_WrapSpellTooltip()

	local original = spellTooltip
	if type(original) ~= "function" or original == ZJSpellInfo_Private_SpellTooltipWrapper then return end

	ZJSpellInfo_Private_SpellTooltipWrapper = function(...)
		if ZJPopup_GetCursorPanel() == "Spell Info" then return "" end
		return original(...)
	end

	spellTooltip = ZJSpellInfo_Private_SpellTooltipWrapper
end

-- Bubb's Spell Menu: its button's tooltip, (the spell's name), would sit under the popup too. And it can be modal, so
-- the popup is also updated by the menu itself, every frame while it is open.
function ZJSpellInfo_Private_WrapBubbMenu()

	local originalTooltip = B3Spell_Menu_TEMPLATE_Action_Tooltip
	if type(originalTooltip) == "function" and originalTooltip ~= ZJSpellInfo_Private_BubbTooltipWrapper then
		ZJSpellInfo_Private_BubbTooltipWrapper = function(...)
			if ZJPopup_GetCursorPanel() == "Spell Info" then return "" end
			return originalTooltip(...)
		end
		B3Spell_Menu_TEMPLATE_Action_Tooltip = ZJSpellInfo_Private_BubbTooltipWrapper
	end

	local originalTick = B3Spell_Menu_Tick
	if type(originalTick) == "function" and originalTick ~= ZJSpellInfo_Private_BubbTickWrapper then
		ZJSpellInfo_Private_BubbTickWrapper = function(...)
			ZJPopup_Tick()
			return originalTick(...)
		end
		B3Spell_Menu_Tick = ZJSpellInfo_Private_BubbTickWrapper
	end
end

-- The spellbook screens are on top of the game world, like an item
ZJPopup_AddPanel({
	["name"]         = "Spell Info",
	["priority"]     = 6,
	["getText"]      = ZJSpellInfo_Private_GetSpellbookText,
	["getFontPoint"] = function() return ZJSpellInfo_Private_FontPoint:get() end,
	["getOpacity"]   = function() return 92 end, -- Like Item Info's, the text is long
	["wrap"]         = true,
})

---------------
-- Listeners --
---------------

EEex_Menu_AddMainFileLoadedListener(function()
	-- The UI was (re)loaded, its items are new
	ZJSpellInfo_Private_ActionbarButtons = nil
	ZJSpellInfo_Private_SpellbookItems = nil
	ZJSpellInfo_Private_SpellbookKey = nil
	ZJSpellInfo_Private_WrapSpellTooltip()
	ZJSpellInfo_Private_WrapBubbMenu()

	-- The popup's ticker is opened when a game starts. Opening it again with the spellbooks makes sure it runs there,
	-- should something have closed it.
	for _, menuName in ipairs({ "MAGE", "PRIEST" }) do
		local menu = EEex_Menu_Find(menuName)
		if menu ~= nil then
			local oldOnOpen = EEex_Menu_GetItemFunction(menu.reference_onOpen) or function() end
			EEex_Menu_SetItemFunction(menu.reference_onOpen, function()
				local toReturn = oldOnOpen()
				ZJPopup_PushTicker()
				return toReturn
			end)
		end
	end
end)
