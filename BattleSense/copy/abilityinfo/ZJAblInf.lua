--[[
+--------------------------------------------------------------------------------------------------+
| ZJAbilityInfo - What the ability scores give, on the abilities screen                            |
+--------------------------------------------------------------------------------------------------+
|   Hovering an ability on the abilities screen, (character creation), opens a popup with what    |
|   the character's current score gives a character of its class and race:                        |
|                                                                                                  |
|     Strength 16                                                                                  |
|     To-hit bonus 0                                                                               |
|     Damage bonus +1                                                                              |
|     Weight allowance 150                                                                         |
|     Bend bars / lift gates 16%                                                                   |
|                                                                                                  |
|   It follows the score as it is rerolled or changed with the + / - buttons.                      |
|                                                                                                  |
|   The values come from the game's own tables, (STRMOD, STRMODEX, DEXMOD, SKILLDEX, HPCONBON,     |
|   SAVECNDH, SAVECNG, INTMOD, LOREBON, MXSPLWIS, CHRMODST), so mods that change those tables are  |
|   followed. Values that only matter to some classes or races, (spells, thieving skills, the      |
|   saving throw bonus of dwarves, halflings and gnomes), are only listed for those.               |
|                                                                                                  |
|   Nothing in UI.menu is changed: the screen's help text comes from abilityOrGeneralHelp(), which |
|   the screen asks for every frame. It is wrapped every time the UI loads, to update the popup.   |
+--------------------------------------------------------------------------------------------------+
--]]

-- The popup key and the screen popup, (shared by every module with a popup)
Infinity_DoFile("ZJPopup")

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
EEex_Options_Register("ZJAbilityInfo_Enable", ZJPopup_NewSwitch("Ability Info", {
	["onChange"] = function(self, oldValue) ZJAbilityInfo_SetEnabled(self:get() ~= 0) end,
}))

ZJAbilityInfo_Private_FontPoint = EEex_Options_Register("ZJAbilityInfo_FontPoint", EEex_Options_Option.new({
	["default"]  = 11,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = 99 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Ability Info Module: Font Point" }),
}))

ZJAbilityInfo_Private_BackgroundOpacity = EEex_Options_Register("ZJAbilityInfo_BackgroundOpacity", EEex_Options_Option.new({
	["default"]  = 92,
	["type"]     = EEex_Options_EditType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 100 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Ability Info Module: Background Opacity" }),
}))

ZJAbilityInfo_Private_ShowNextScore = EEex_Options_Register("ZJAbilityInfo_ShowNextScore", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Ability Info Module: Show Next Score" }),
}))

ZJAbilityInfo_Private_ShowPreviousScore = EEex_Options_Register("ZJAbilityInfo_ShowPreviousScore", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Ability Info Module: Show Previous Score" }),
}))

ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_AbilityInfo_TabTitle", function() return {
	{
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJAbilityInfo_FontPoint",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_FontPoint",
			["description"] = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_FontPoint_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 2,
				["number"]        = true,
			}),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJAbilityInfo_BackgroundOpacity",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_BackgroundOpacity",
			["description"] = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_BackgroundOpacity_Description",
			["widget"]      = EEex_Options_EditWidget.new({
				["maxCharacters"] = 3,
				["number"]        = true,
			}),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJAbilityInfo_ShowNextScore",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowNextScore",
			["description"] = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowNextScore_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJAbilityInfo_ShowPreviousScore",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowPreviousScore",
			["description"] = "ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowPreviousScore_Description",
			["widget"]      = EEex_Options_ToggleWidget.new(),
		}),
	},
} end)

-------------
-- Globals --
-------------

ZJAbilityInfo_Private_Enabled = false

ZJAbilityInfo_Private_MenuName    = "CHARGEN_ABILITIES"

ZJAbilityInfo_Private_TitleColorStr = "^0xFF64D7FF"
ZJAbilityInfo_Private_ColorEndStr   = "^-"

-- The `name` of a chargen.ability row => the ability. UI.menu lists them in this order, which is used if a UI mod renamed them.
ZJAbilityInfo_Private_AbilityByLabel = {
	["STRENGTH_LABEL"]     = "STR",
	["DEXTERITY_LABEL"]    = "DEX",
	["CONSTITUTION_LABEL"] = "CON",
	["INTELLIGENCE_LABEL"] = "INT",
	["WISDOM_LABEL"]       = "WIS",
	["CHARISMA_LABEL"]     = "CHR",
}
ZJAbilityInfo_Private_AbilityOrder = { "STR", "DEX", "CON", "INT", "WIS", "CHR" }

-- CLASS.IDS values, by what they get from their abilities
ZJAbilityInfo_Private_WarriorClasses = { -- The WARRIOR column of HPCONBON.2DA
	[2] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true, [12] = true, [16] = true, [17] = true, [18] = true,
}
ZJAbilityInfo_Private_WizardClasses = { -- Learn spells from scrolls, (INTMOD.2DA)
	[1] = true, [5] = true, [7] = true, [10] = true, [13] = true, [14] = true, [17] = true,
}
ZJAbilityInfo_Private_PriestClasses = { -- Bonus priest spells, (MXSPLWIS.2DA)
	[3] = true, [6] = true, [8] = true, [11] = true, [12] = true, [14] = true, [15] = true, [16] = true, [17] = true, [18] = true, [21] = true,
}

-- RACE.IDS => the table of the saving throw bonus Constitution gives the race, (dwarves, halflings and gnomes)
ZJAbilityInfo_Private_SaveTableByRace = {
	[4] = "SAVECNDH", -- Dwarf
	[5] = "SAVECNDH", -- Halfling
	[6] = "SAVECNG",  -- Gnome
}
-- The rows of those tables, in the order they are listed
ZJAbilityInfo_Private_SaveRows = { "DEATH", "WANDS", "POLY", "BREATH", "SPELL" }

-- CLASS.IDS => the SKILLDEX.2DA columns of the thieving skills the class has
ZJAbilityInfo_Private_AllThiefSkills = { "PICK_POCKETS", "OPEN_LOCKS", "FIND_TRAPS", "MOVE_SILENTLY", "HIDE_IN_SHADOWS", "DETECT_ILLUSION", "SET_TRAPS" }
ZJAbilityInfo_Private_ThiefSkillsByClass = {
	[4]  = ZJAbilityInfo_Private_AllThiefSkills,
	[9]  = ZJAbilityInfo_Private_AllThiefSkills,
	[10] = ZJAbilityInfo_Private_AllThiefSkills,
	[13] = ZJAbilityInfo_Private_AllThiefSkills,
	[15] = ZJAbilityInfo_Private_AllThiefSkills,
	[5]  = { "PICK_POCKETS" },
	[12] = { "MOVE_SILENTLY", "HIDE_IN_SHADOWS" },
	[18] = { "MOVE_SILENTLY", "HIDE_IN_SHADOWS" },
}

-------------
-- General --
-------------

-- Temporarily changes whether the panel is shown.
-- To persist this change, instead modify the "ZJAbilityInfo_Enable" option.
function ZJAbilityInfo_SetEnabled(enabled)
	ZJAbilityInfo_Private_Enabled = enabled
end

function ZJAbilityInfo_Private_T(key)
	return uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_"..key] or key
end

------------
-- Tables --
------------

ZJAbilityInfo_Private_Tables = {} -- [resref] = C2DArray, loaded the first time it is needed

-- The number at `column`, `row` of the 2DA `resref`, (0 if it isn't a number)
function ZJAbilityInfo_Private_Get(resref, column, row)
	local array = ZJAbilityInfo_Private_Tables[resref]
	if array == nil then
		array = EEex_Resource_Load2DA(resref)
		ZJAbilityInfo_Private_Tables[resref] = array
	end
	return tonumber(array:getAtLabels(column, tostring(row))) or 0
end

-------------------
-- The character --
-------------------

-- The class, (CLASS.IDS), and race, (RACE.IDS), of the character being created, either nil if it isn't known
function ZJAbilityInfo_Private_GetClassAndRace()
	local createChar = EngineGlobals.g_pBaldurChitin.m_pEngineCreateChar
	if createChar == nil then return nil, nil end
	local sprite = EEex_GameObject_Get(createChar.m_nGameSprite)
	if sprite == nil then return nil, nil end
	-- The engine keeps three copies of a creature's type, a character being created may only have its class and race in
	-- some of them
	local class, race = nil, nil
	for _, typeAI in ipairs({ sprite.m_typeAI, sprite.m_liveTypeAI, sprite.m_startTypeAI }) do
		if class == nil and typeAI.m_Class ~= 0 then class = typeAI.m_Class end
		if race == nil and typeAI.m_Race ~= 0 then race = typeAI.m_Race end
	end
	return class, race
end

-- The score shown in an ability row, "16" or "18/76", => 16, 0 or 18, 76, (18/00 is 100)
function ZJAbilityInfo_Private_ParseRoll(roll)
	local score, extra = tostring(roll or ""):match("^%s*(%d+)%s*/%s*(%d+)")
	if score ~= nil then
		extra = tonumber(extra)
		if extra == 0 then extra = 100 end
		return tonumber(score), extra
	end
	return tonumber(roll), 0
end

-----------
-- Stats --
-----------

ZJAbilityInfo_Private_SaveRowsGiven = {} -- [resref] = the rows of a SAVECNDH-like table with a bonus at any score

-- The rows of the Constitution saving throw table `resref` that give a bonus at some score, (the others are never listed)
function ZJAbilityInfo_Private_GetSaveRowsGiven(resref)
	local rows = ZJAbilityInfo_Private_SaveRowsGiven[resref]
	if rows ~= nil then return rows end
	rows = {}
	for _, row in ipairs(ZJAbilityInfo_Private_SaveRows) do
		for score = ZJAbilityInfo_Private_MinScore, ZJAbilityInfo_Private_MaxScore do
			if ZJAbilityInfo_Private_Get(resref, tostring(score), row) ~= 0 then
				table.insert(rows, row)
				break
			end
		end
	end
	ZJAbilityInfo_Private_SaveRowsGiven[resref] = rows
	return rows
end

-- Returns what `ability` at `score`, (`extra` = exceptional strength), gives a character of `class` and `race`, as a list of
-- { label, value, format, lowerIsBetter }, where format is "signed", "plain", "percent", "signedPercent" or "spells".
-- Every value is the modifier the score adds, (what it adds to depends on weapons, armor and level). A value that is
-- only listed when it isn't the usual one is always listed if `keepAll`.
function ZJAbilityInfo_Private_GetStats(ability, score, extra, class, race, keepAll)

	local T = ZJAbilityInfo_Private_T
	local get = ZJAbilityInfo_Private_Get
	local stats = {}

	local add = function(key, value, format, lowerIsBetter)
		table.insert(stats, { ["label"] = T("Stat_"..key), ["value"] = value, ["format"] = format, ["lowerIsBetter"] = lowerIsBetter })
	end

	if ability == "STR" then

		local strengthMod = function(column)
			return get("STRMOD", column, score) + get("STRMODEX", column, extra)
		end

		add("ToHit",           strengthMod("TO_HIT"),               "signed")
		add("Damage",          strengthMod("DAMAGE"),               "signed")
		add("WeightAllowance", strengthMod("WEIGHT_ALLOWANCE"),     "plain")
		add("BendBars",        strengthMod("BEND_BARS_LIFT_GATES"), "percent")

	elseif ability == "DEX" then

		add("ArmorClass", get("DEXMOD", "AC", score),      "signed", true)
		add("Missile",    get("DEXMOD", "MISSILE", score), "signed")

		for _, skill in ipairs(ZJAbilityInfo_Private_ThiefSkillsByClass[class] or {}) do
			add(skill, get("SKILLDEX", skill, score), "signedPercent")
		end

	elseif ability == "CON" then

		local hitPointsColumn = ZJAbilityInfo_Private_WarriorClasses[class] and "WARRIOR" or "OTHER"
		add("HitPointsPerLevel", get("HPCONBON", hitPointsColumn, score), "signed")
		add("FatigueBonus",      get("HPCONBON", "FATIGUE_BONUS", score), "signed")

		-- Only differs from 1 at very high scores
		local minimumRoll = get("HPCONBON", "MIN_ROLL", score)
		if minimumRoll > 1 or keepAll then
			add("MinimumRoll", minimumRoll, "plain")
		end

		-- Dwarves, halflings and gnomes save better the higher their Constitution
		local saveTable = ZJAbilityInfo_Private_SaveTableByRace[race]
		if saveTable ~= nil then
			for _, row in ipairs(ZJAbilityInfo_Private_GetSaveRowsGiven(saveTable)) do
				add("Save_"..row, get(saveTable, tostring(score), row), "signed")
			end
		end

	elseif ability == "INT" then

		if ZJAbilityInfo_Private_WizardClasses[class] then
			add("LearnSpell",        get("INTMOD", "LEARN_SPELL", score),          "percent")
			add("MaxSpellsPerLevel", get("INTMOD", "MAX_SPELLS_PER_LEVEL", score), "plain")
		end
		add("Lore", get("LOREBON", "VALUE", score), "signed")

	elseif ability == "WIS" then

		if ZJAbilityInfo_Private_PriestClasses[class] then
			local counts = {}
			for level = 1, 7 do
				counts[level] = get("MXSPLWIS", tostring(level), score)
			end
			add("BonusPriestSpells", counts, "spells")
		end
		add("Lore", get("LOREBON", "VALUE", score), "signed")

	elseif ability == "CHR" then

		-- CHRMODST.2DA has a single row, "1", with a column for every score
		add("StorePrices", get("CHRMODST", tostring(score), 1), "signedPercent", true)
	end

	return stats
end

-- Bonus priest spells per level, { 2, 1, 0, ... } => "2/1", (up to the highest level with any), or "none"
function ZJAbilityInfo_Private_FormatSpellCounts(counts)
	local upToLevel = 0
	for level = 7, 1, -1 do
		if counts[level] ~= 0 then
			upToLevel = level
			break
		end
	end
	if upToLevel == 0 then return ZJAbilityInfo_Private_T("None") end
	local parts = {}
	for level = 1, upToLevel do
		table.insert(parts, tostring(counts[level]))
	end
	return table.concat(parts, "/")
end

-- A signed value is "+1" or "-1", but 0 is "0"
function ZJAbilityInfo_Private_FormatValue(value, format)
	if format == "spells"        then return ZJAbilityInfo_Private_FormatSpellCounts(value) end
	if format == "signed"        then return string.format(value == 0 and "%d" or "%+d", value) end
	if format == "percent"       then return string.format("%d%%", value) end
	if format == "signedPercent" then return string.format(value == 0 and "%d%%" or "%+d%%", value) end
	return tostring(value)
end

function ZJAbilityInfo_Private_FormatScore(score, extra)
	if extra > 0 then
		return string.format("%d/%02d", score, extra % 100)
	end
	return tostring(score)
end

ZJAbilityInfo_Private_MinScore = 1
ZJAbilityInfo_Private_MaxScore = 25

-- A stat's value as a number to compare, (bonus priest spells: all levels added up)
function ZJAbilityInfo_Private_CompareValue(value)
	if type(value) ~= "table" then return value end
	local total = 0
	for _, count in ipairs(value) do
		total = total + count
	end
	return total
end

-- What one point more, (`step` 1), or less, (`step` -1), in `ability` would change: a heading, ("At 17:"), and the values
-- that change, ("Damage bonus +0 -> +1", the new value in the "Good Color" / "Bad Color"), or "No change". A score of
-- 18 with exceptional strength goes to 19 or 17. Nil past the highest or lowest score.
function ZJAbilityInfo_Private_GetScoreChangeLines(ability, score, extra, class, race, step)

	local T = ZJAbilityInfo_Private_T
	local format = ZJAbilityInfo_Private_FormatValue
	local compare = ZJAbilityInfo_Private_CompareValue

	local otherScore = score + step
	if otherScore > ZJAbilityInfo_Private_MaxScore or otherScore < ZJAbilityInfo_Private_MinScore then return nil end

	local currentStats = {} -- [label] = the stat now
	for _, stat in ipairs(ZJAbilityInfo_Private_GetStats(ability, score, extra, class, race, true)) do
		currentStats[stat.label] = stat
	end

	local lines = { ZJAbilityInfo_Private_TitleColorStr..string.format(T("NextScore"), tostring(otherScore))..ZJAbilityInfo_Private_ColorEndStr }

	for _, stat in ipairs(ZJAbilityInfo_Private_GetStats(ability, otherScore, 0, class, race, true)) do
		local otherValue = format(stat.value, stat.format)
		local current = currentStats[stat.label]
		if current == nil then
			table.insert(lines, stat.label.." "..otherValue)
		else
			local currentValue = format(current.value, current.format)
			if currentValue ~= otherValue then
				local change = compare(stat.value) - compare(current.value)
				table.insert(lines, stat.label.." "..currentValue.." -> "..ZJBarColors_ColorChange(otherValue, change, stat.lowerIsBetter))
			end
		end
	end

	if #lines == 1 then
		table.insert(lines, T("NoChange"))
	end

	return lines
end

-----------
-- Popup --
-----------

ZJAbilityInfo_Private_PopupKey  = nil -- What the popup text was last built for
ZJAbilityInfo_Private_PopupText = nil

-- What the current score of the ability on `row` of the screen's list gives, or nil if it isn't known
function ZJAbilityInfo_Private_GetText(row)

	local rowEntry = chargen.ability[row]
	if type(rowEntry) ~= "table" then return nil end

	local okCharacter, class, race = pcall(ZJAbilityInfo_Private_GetClassAndRace)
	if not okCharacter then class, race = nil, nil end

	-- The popup is updated every frame, only build its text again when something changed
	local showNextScore = ZJAbilityInfo_Private_ShowNextScore:get() ~= 0
	local showPreviousScore = ZJAbilityInfo_Private_ShowPreviousScore:get() ~= 0
	local key = string.format("%d|%s|%s|%s|%s|%s|%d|%d", row, tostring(class), tostring(race), tostring(rowEntry.roll),
		tostring(showNextScore), tostring(showPreviousScore), ZJBarColors_BetterColor:get(), ZJBarColors_WorseColor:get())
	if key == ZJAbilityInfo_Private_PopupKey then return ZJAbilityInfo_Private_PopupText end

	local text = nil

	local ability = ZJAbilityInfo_Private_AbilityByLabel[rowEntry.name] or ZJAbilityInfo_Private_AbilityOrder[row]
	local score, extra = ZJAbilityInfo_Private_ParseRoll(rowEntry.roll)

	if ability ~= nil and score ~= nil then

		local name = type(rowEntry.name) == "string" and t(rowEntry.name) or ability

		local values = {}
		for _, stat in ipairs(ZJAbilityInfo_Private_GetStats(ability, score, extra, class, race)) do
			table.insert(values, stat.label.." "..ZJAbilityInfo_Private_FormatValue(stat.value, stat.format))
		end

		text = ZJAbilityInfo_Private_TitleColorStr..name.." "..ZJAbilityInfo_Private_FormatScore(score, extra)
			..ZJAbilityInfo_Private_ColorEndStr.."\n"..table.concat(values, "\n")

		-- One point less, then one point more
		for _, change in ipairs({ { showPreviousScore, -1 }, { showNextScore, 1 } }) do
			if change[1] then
				local changeLines = ZJAbilityInfo_Private_GetScoreChangeLines(ability, score, extra, class, race, change[2])
				if changeLines ~= nil then
					text = text.."\n\n"..table.concat(changeLines, "\n")
				end
			end
		end
	end

	ZJAbilityInfo_Private_PopupKey = key
	ZJAbilityInfo_Private_PopupText = text
	return text
end

-- The panel's text, (see ZJPopup_AddPanel()): what the ability under the cursor on the abilities screen gives, and the
-- height of its row to put the popup at, or nil
function ZJAbilityInfo_Private_GetPanelText()

	if not ZJAbilityInfo_Private_Enabled or type(chargen) ~= "table" then return nil end

	local row, _, rowY = ZJPopup_FindHoveredRow(ZJAbilityInfo_Private_MenuName, chargen.ability)
	local text = row and ZJAbilityInfo_Private_GetText(row)
	if text == nil then return nil end

	return text, rowY
end

---------------
-- Listeners --
---------------

ZJAbilityInfo_Private_HelpWrapper = nil

-- The abilities screen shows abilityOrGeneralHelp() as its help text, and asks for it every frame. Character creation
-- may close the popup's ticker, so the popup is updated from here as well. UI.menu defines it each time it loads, so it
-- is wrapped again every time.
function ZJAbilityInfo_Private_WrapHelp()

	local original = abilityOrGeneralHelp
	if type(original) ~= "function" or original == ZJAbilityInfo_Private_HelpWrapper then return end

	ZJAbilityInfo_Private_HelpWrapper = function(...)
		ZJPopup_Tick()
		return original(...)
	end

	abilityOrGeneralHelp = ZJAbilityInfo_Private_HelpWrapper
end

EEex_Menu_AddMainFileLoadedListener(function()

	ZJAbilityInfo_Private_PopupKey = nil
	ZJAbilityInfo_Private_WrapHelp()

	-- The popup closes with the screen, (its own onClose still runs first)
	local menu = EEex_Menu_Find(ZJAbilityInfo_Private_MenuName)
	if menu == nil then return end

	local oldOnClose = EEex_Menu_GetItemFunction(menu.reference_onClose) or function() end
	EEex_Menu_SetItemFunction(menu.reference_onClose, function()
		local toReturn = oldOnClose()
		ZJPopup_Close()
		return toReturn
	end)
end)

-- Only ever over the abilities screen, so it never competes with the panels of the game world
ZJPopup_AddPanel({
	["name"]         = "Ability Info",
	["priority"]     = 40,
	["getText"]      = ZJAbilityInfo_Private_GetPanelText,
	["getFontPoint"] = function() return ZJAbilityInfo_Private_FontPoint:get() end,
	["getOpacity"]   = function() return ZJAbilityInfo_Private_BackgroundOpacity:get() end,
	["wrap"]         = true,
})
