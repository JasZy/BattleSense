--[[
+--------------------------------------------------------------------------------------------------+
| ZJLockInfo - How hard a lock / trap is, when hovering a container, door or trap                  |
+--------------------------------------------------------------------------------------------------+
|   Hovering a locked container or door while the "Popup Key" allows it opens the popup with      |
|   its lock difficulty, and each selected character's chance to pick and to force it. A trap that |
|   has been detected, (on a container or door, or on the floor), adds its difficulty and each     |
|   selected character's chance to disarm it. Undetected traps are never mentioned.                |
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

EEex_Options_AddTab("ZJBattleSense_Options_TRANSLATION_LockInfo_TabTitle", function() return {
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

function ZJLockInfo_Private_DescribeTrap(lines, difficulty, characters)

	if difficulty == 100 then
		table.insert(lines, ZJLockInfo_Private_T("TrapImpossible"))
		return
	end

	table.insert(lines, string.format(ZJLockInfo_Private_T("Trap"), difficulty))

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
		ZJLockInfo_Private_DescribeTrap(lines, trapDifficulty, characters)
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
