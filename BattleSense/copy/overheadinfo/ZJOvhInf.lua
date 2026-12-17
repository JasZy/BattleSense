--[[
+--------------------------------------------------------------------------------------------------+
| ZJOverheadInfo - What creatures are doing, shown above their heads                               |
+--------------------------------------------------------------------------------------------------+
|   Cast icons: a creature that has begun casting a spell, or using an item, shows that spell's /   |
|   item ability's icon above its head until it is released, with the spell's / item's name       |
|   beside it on a dark band.                                                                      |
|                                                                                                  |
|   Floating text, in the shared "Bad Color" / "Good Color", (ZJBarCol.lua): the hit points a      |
|   creature loses, (bad), or gains, (good), rise from above its head, "Death" for a killing       |
|   blow, (bad: hit points stop at 0), and the name of a status it gets, (a portrait icon it        |
|   didn't show at the last look; bad or good by ZJOverheadInfo_Private_BadStatuses). "Miss" and   |
|   "Ineffective" for attacks that don't hurt it are in the mix of the two colors.                 |
|                                                                                                  |
|     * Hit points are compared between two looks, (ZJOverheadInfo_Private_CheckHitPoints()):       |
|       EEex's hooks around each damage effect only run while its own spell concentration check is |
|       on, which replaces the engine's. Damage that lands together shows as one number.           |
|     * EEex has no hook for a missed attack roll. A creature's attack round rolls on known frames,  |
|       (the Timer's markers): a roll that isn't followed by a hit, (a weapon hit reported by       |
|       EEex_Sprite_AddAlterBaseWeaponDamageListener()), is a miss. A critical hit reported there   |
|       shows "Critical" over its target.                                                          |
|     * "Ineffective" wraps EEex_Opcode_Hook_OnAfterSwingCheckedOp248() / ...Op249().              |
|                                                                                                  |
|   Several times a second the creatures of the visible area, (its m_lVertSort lists), are looked  |
|   at; the icons and texts follow them every frame. They are a fixed set of labels in             |
|   ZJOvhInf.menu, moved with EEex_Menu_TranslateXYFromGame(), like the areas of ZJArea.lua.       |
+--------------------------------------------------------------------------------------------------+
--]]

-------------
-- Options --
-------------

-- The module's on / off switch, in the "Battle Sense Modules" tab
EEex_Options_Register("ZJOverheadInfo_Enable", EEex_Options_Option.new({
	["default"]  = 1,
	["type"]     = EEex_Options_ToggleType.new(),
	["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
	["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Overhead Info" }),
	["onChange"] = function(self, oldValue) ZJOverheadInfo_SetEnabled(self:get() ~= 0) end,
}))

-- An on / off option of this module, "Overhead Info Module: <key>" in the ini
local registerToggle = function(name, key, default)
	return EEex_Options_Register("ZJOverheadInfo_"..name, EEex_Options_Option.new({
		["default"]  = default,
		["type"]     = EEex_Options_ToggleType.new(),
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = 1 }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Overhead Info Module: "..key }),
	}))
end

-- A number option of this module, "Overhead Info Module: <key>" in the ini
local registerNumber = function(name, key, default, min, max)
	return EEex_Options_Register("ZJOverheadInfo_"..name, EEex_Options_Option.new({
		["default"]  = default,
		["type"]     = EEex_Options_EditType.new(),
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = min, ["max"] = max }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Overhead Info Module: "..key }),
	}))
end

ZJOverheadInfo_Private_ShowAllies      = registerToggle("ShowAllies",      "Show Allies",       1)
ZJOverheadInfo_Private_ShowEnemies     = registerToggle("ShowEnemies",     "Show Enemies",      1)
ZJOverheadInfo_Private_ShowCastIcons   = registerToggle("ShowCastIcons",   "Show Cast Icons",   1)
ZJOverheadInfo_Private_ShowNames       = registerToggle("ShowNames",       "Show Spell Names",  1)
ZJOverheadInfo_Private_ShowDamage      = registerToggle("ShowDamage",      "Show Damage",       1)
ZJOverheadInfo_Private_ShowMisses      = registerToggle("ShowMisses",      "Show Misses",       1)
ZJOverheadInfo_Private_ShowIneffective = registerToggle("ShowIneffective", "Show Ineffective",  1)
ZJOverheadInfo_Private_ShowStatuses    = registerToggle("ShowStatuses",    "Show Statuses",     1)

ZJOverheadInfo_Private_IconSize    = registerNumber("IconSize",    "Icon Size",         28, 8, 99)
ZJOverheadInfo_Private_FontPoint   = registerNumber("FontPoint",   "Font Point",        10, 1, 99)
ZJOverheadInfo_Private_DamagePoint = registerNumber("DamagePoint", "Damage Font Point", 14, 1, 99)

-- The entry of an on / off option of this module
local toggleEntry = function(name)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJOverheadInfo_"..name,
		["label"]       = "ZJBattleSense_Options_TRANSLATION_OverheadInfo_"..name,
		["description"] = "ZJBattleSense_Options_TRANSLATION_OverheadInfo_"..name.."_Description",
		["widget"]      = EEex_Options_ToggleWidget.new(),
	})
end

-- The entry of a number option of this module, (two digits)
local numberEntry = function(name)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJOverheadInfo_"..name,
		["label"]       = "ZJBattleSense_Options_TRANSLATION_OverheadInfo_"..name,
		["description"] = "ZJBattleSense_Options_TRANSLATION_OverheadInfo_"..name.."_Description",
		["widget"]      = EEex_Options_EditWidget.new({
			["maxCharacters"] = 2,
			["number"]        = true,
		}),
	})
end

-- Two columns, (EEex lays each group out as a column of its own): who it shows and the cast icons, the floating texts
ZJBattleSense_AddTab("ZJBattleSense_Options_TRANSLATION_OverheadInfo_TabTitle", function() return {
	{
		toggleEntry("ShowAllies"),
		toggleEntry("ShowEnemies"),
		toggleEntry("ShowCastIcons"),
		numberEntry("IconSize"),
		toggleEntry("ShowNames"),
		numberEntry("FontPoint"),
	},
	{
		toggleEntry("ShowDamage"),
		toggleEntry("ShowMisses"),
		toggleEntry("ShowIneffective"),
		toggleEntry("ShowStatuses"),
		numberEntry("DamagePoint"),
	},
} end)

------------
-- Tuning --
------------

-- How often the creatures are looked at, (in ms): the icons and texts follow them every frame
ZJOverheadInfo_Private_ScanInterval = 33

-- The number of icon labels in ZJOvhInf.menu: no more casters than this get an icon at once
ZJOverheadInfo_Private_MaxIcons = 12

-- The menu pixels between the top of the creature and the bottom of its icon
ZJOverheadInfo_Private_IconGap = 2

-- The menu pixels between an icon and its name, and around the name inside its dark band
ZJOverheadInfo_Private_NameGap = 3
ZJOverheadInfo_Private_NamePaddingX = 4
ZJOverheadInfo_Private_NamePaddingY = 1

-- The height of a creature, (in game pixels), when its animation doesn't give one
ZJOverheadInfo_Private_DefaultHeight = 44

-- EA.IDS GOODCUTOFF: the party, its allies and its summons are at or below this
ZJOverheadInfo_Private_GoodCutoff = 30

-- SEQ.IDS SEQ_WALK: a caster walking into range of its target hasn't begun casting, an attacker doesn't swing
ZJOverheadInfo_Private_WalkSequence = 10

-- UseItem(), UseItemPoint()
ZJOverheadInfo_Private_ItemActions = {
	[34] = true,
	[97] = true,
}

-- The number of floating text labels in ZJOvhInf.menu: a new text takes the place of the oldest when all are in use
ZJOverheadInfo_Private_MaxFloats = 24

-- How long a floating text lasts, (in ms), how far it rises in that time, (in menu pixels), and from which part of
-- its lifetime on it fades out
ZJOverheadInfo_Private_FloatLifetime = 1000
ZJOverheadInfo_Private_FloatRise = 36
ZJOverheadInfo_Private_FloatFadeStart = 0.6

-- Texts that start within this many ms over the same creature are moved sideways by these menu pixels, in turn
ZJOverheadInfo_Private_FloatStaggerWindow = 400
ZJOverheadInfo_Private_FloatStagger = { 0, -18, 18, -36, 36 }


-- How long, (in ms), the hit points of a creature that isn't in the area's lists are remembered
ZJOverheadInfo_Private_HitPointsMemory = 5000

-- A miss is shown when no hit was reported this many ms after its attack roll was seen, counting hits from this many ms
-- before the look that saw the attacker's previous frame
ZJOverheadInfo_Private_MissWait = 200
ZJOverheadInfo_Private_MissSlack = 50

-- Where between the "Bad Color", (0), and the "Good Color", (1), each kind of floating text is
ZJOverheadInfo_Private_FloatKinds = {
	["bad"]  = 0,
	["good"] = 1,
	["mix"]  = 0.5,
}

-- A new status's name starts this many lines above the head, (above the damage), and the ones after it a line higher
-- each
ZJOverheadInfo_Private_StatusFirstRow = 1

-- The portrait icons, (STATDESC.2DA), of the statuses that are bad for the creature that gets them: [icon] = true. The
-- rest are good.
ZJOverheadInfo_Private_BadStatuses = {
	[0]   = true, -- Charm
	[1]   = true, -- Dire Charm
	[2]   = true, -- Rigid Thinking
	[3]   = true, -- Confused
	[4]   = true, -- Berzerk
	[5]   = true, -- Intoxicated
	[6]   = true, -- Poisoned
	[7]   = true, -- Diseased
	[8]   = true, -- Blind
	[13]  = true, -- Held
	[14]  = true, -- Sleep
	[33]  = true, -- Bad Luck
	[34]  = true, -- Silenced
	[35]  = true, -- Cursed
	[36]  = true, -- Panic
	[39]  = true, -- Fatigue
	[41]  = true, -- Slow
	[43]  = true, -- Domination
	[44]  = true, -- Hopelessness
	[45]  = true, -- Greater Malison
	[47]  = true, -- Chaos
	[48]  = true, -- Feebleminded
	[51]  = true, -- Dying
	[53]  = true, -- Energy Drain
	[55]  = true, -- Stun
	[59]  = true, -- Energy Drain
	[78]  = true, -- Maze
	[79]  = true, -- Imprisonment
	[83]  = true, -- Spell Failure
	[86]  = true, -- Intelligence drained by Mind Flayer
	[91]  = true, -- Ability Score Drained
	[94]  = true, -- Magnetized
	[97]  = true, -- Glass Dust
	[100] = true, -- Doom
	[101] = true, -- Decaying
	[102] = true, -- Acid
	[105] = true, -- Miscast Magic
	[106] = true, -- Magic Resistance Lowered
	[112] = true, -- Deaf
	[113] = true, -- Enfeebled
	[124] = true, -- Polymorphed
	[126] = true, -- Nauseated
	[128] = true, -- Glitterdust
	[129] = true, -- Webbed
	[130] = true, -- Unconscious
	[137] = true, -- Bleeding
	[144] = true, -- Entangled
	[145] = true, -- Grease
	[146] = true, -- Diseased
	[193] = true, -- Marek's Poison
	[208] = true, -- Unholy Blight
}

-- The portrait icons that aren't a status worth showing: [icon] = true
ZJOverheadInfo_Private_HiddenStatuses = {
	[88]  = true, -- In Dialog
	[89]  = true, -- In Store
	[209] = true, -- Out-of-combat Movement Speed
	[210] = true, -- Out-of-combat Casting Speed
}

-----------
-- State --
-----------

ZJOverheadInfo_Private_Enabled = false
ZJOverheadInfo_Private_NextScanTick = 0
ZJOverheadInfo_Private_ErrorShown = {} -- [message] = true once it was shown, (each error once)

-- The casters of the last look: array of { id = sprite id, bam = the icon, name = the spell / item's name }
ZJOverheadInfo_Private_Casters = {}

-- Reading an icon demands the spell / item, so it is kept for as long as the sprite executes the same action:
-- [sprite id] = { key, bam, name }
ZJOverheadInfo_Private_IconCache = {}

-- The floating texts: [slot] = { id = creature id, x / y = where it starts, (game pixels), text, color, point, start =
-- clock tick, offset = menu pixels sideways }
ZJOverheadInfo_Private_Floats = {}

-- [creature id] = true for the creatures the last look found in the area on screen
ZJOverheadInfo_Private_Seen = {}

-- [creature id] = { hp = its hit points at the last look, tick = the clock tick of that look }
ZJOverheadInfo_Private_HitPoints = {}


-- [creature id] = its portrait icons at the last look, [icon] = true
ZJOverheadInfo_Private_Statuses = {}

-- [portrait icon] = its name, (STATDESC.2DA), or false if it has none
ZJOverheadInfo_Private_StatusNames = {}

-- [attacker id] = clock tick of its last hit, (for the misses)
ZJOverheadInfo_Private_LastHit = {}

-- [attacker id] = { tableIndex, speedFactor, frames = the roll frames, halfIndex, halfSwingStart, frame = its attack
-- frame at the last look, tick = the clock tick of that look }
ZJOverheadInfo_Private_AttackStates = {}

-- Rolls waiting to see whether a hit was reported: array of { attacker, target, frame, since, due }
ZJOverheadInfo_Private_PendingRolls = {}

-- What the menu shows this frame: [i] = the icon's BAM / the name, [slot] = the floating text / its shadow, (with
-- their color and fade), nil if the label is off
ZJOverheadInfo_Private_Menu_Icons = {}
ZJOverheadInfo_Private_Menu_Names = {}
ZJOverheadInfo_Private_Menu_Floats = {}
ZJOverheadInfo_Private_Menu_FloatShadows = {}

-- The labels whose font point follows an option, (uiItem): [i] = name label, and the point they have now; [slot] = {
-- text, shadow, point } of a floating text
ZJOverheadInfo_Private_NameItems = {}
ZJOverheadInfo_Private_NameItemsPoint = nil
ZJOverheadInfo_Private_FloatItems = {}

-- The width of each text in menu pixels: [font point] = { [text] = width, [""] = height of a line }
ZJOverheadInfo_Private_TextWidths = {}

-- Everything that belongs to the creatures of a game, (also when the module is switched off)
function ZJOverheadInfo_Private_Reset()
	ZJOverheadInfo_Private_Casters = {}
	ZJOverheadInfo_Private_IconCache = {}
	ZJOverheadInfo_Private_Floats = {}
	ZJOverheadInfo_Private_Seen = {}
	ZJOverheadInfo_Private_HitPoints = {}
	ZJOverheadInfo_Private_Statuses = {}
	ZJOverheadInfo_Private_LastHit = {}
	ZJOverheadInfo_Private_AttackStates = {}
	ZJOverheadInfo_Private_PendingRolls = {}
	ZJOverheadInfo_Private_Menu_Icons = {}
	ZJOverheadInfo_Private_Menu_Names = {}
	ZJOverheadInfo_Private_Menu_Floats = {}
	ZJOverheadInfo_Private_Menu_FloatShadows = {}
end

function ZJOverheadInfo_SetEnabled(enabled)
	ZJOverheadInfo_Private_Enabled = enabled
	if not enabled then ZJOverheadInfo_Private_Reset() end
end

function ZJOverheadInfo_Private_T(key)
	return uiStrings["ZJBattleSense_TRANSLATION_OverheadInfo_"..key] or key
end

-- Shown in the combat log, each error once: print() goes nowhere in the game
function ZJOverheadInfo_Private_ReportError(err)
	local message = tostring(err)
	if ZJOverheadInfo_Private_ErrorShown[message] then return end
	ZJOverheadInfo_Private_ErrorShown[message] = true
	Infinity_DisplayString("[Battle Sense] Overhead Info: "..message)
end

-----------
-- Icons --
-----------

-- The text of `strref`, or "" if it has none
function ZJOverheadInfo_Private_FetchString(strref)
	if strref == nil or strref == -1 or strref == 0xFFFFFFFF then return "" end
	return Infinity_FetchString(strref) or ""
end

-- The icon of the ability of the item that `action` uses, (or the item's own icon), or nil, and the item's name
function ZJOverheadInfo_Private_ReadItemIcon(sprite, action)

	local resref = (action.m_string1.m_pchData:get() or ""):upper()
	local specificID = action.m_specificID
	local header, abilityNum = nil, specificID

	if resref ~= "" then
		header = EEex_Resource_Demand(resref, "ITM")
	elseif specificID >= 0 and specificID <= 38 then
		-- The item is given by its inventory slot, followed by the ability
		local item = sprite.m_equipment.m_items:get(specificID)
		if item ~= nil then
			header = EEex_Resource_Demand(item.cResRef:get():upper(), "ITM") -- (pRes.pHeader is stale while the file isn't loaded)
		end
		abilityNum = action.m_specificID2
	end

	if header == nil then return nil, "" end

	local name = ZJOverheadInfo_Private_FetchString(header.identifiedName)
	if name == "" then name = ZJOverheadInfo_Private_FetchString(header.genericName) end

	if abilityNum >= 0 and abilityNum < header.abilityCount then
		local ability = EEex_PtrToUD(
			EEex_UDToPtr(header) + header.abilityOffset + Item_ability_st.sizeof * abilityNum, "Item_ability_st")
		local icon = ability.quickSlotIcon:get()
		if icon ~= "" then return icon, name end
	end

	local icon = header.itemIcon:get()
	return icon ~= "" and icon or nil, name
end

-- The icon of the ability of spell `resref` that `sprite` casts, (or the spell's own icon), or nil, and the spell's name
function ZJOverheadInfo_Private_ReadSpellIcon(sprite, resref)

	local header = EEex_Resource_Demand(resref, "SPL")
	if header == nil then return nil, "" end

	local name = ZJOverheadInfo_Private_FetchString(header.genericName)
	if name == "" then
		-- A sub-spell without a name of its own borrows its parent's, (SPPR203D -> SPPR203)
		local parentResref = resref:match("^(.-%d)%a+$")
		local parent = parentResref and EEex_Resource_Demand(parentResref, "SPL")
		if parent ~= nil then name = ZJOverheadInfo_Private_FetchString(parent.genericName) end
	end

	local ability = header:getAbilityForLevel(sprite:getCasterLevelForSpell(resref, true))
	if ability ~= nil then
		local icon = ability.quickSlotIcon:get()
		if icon ~= "" then return icon, name end
	end

	-- A spell's header has the layout of an item's, its spellbook icon is the item's icon
	local icon = header.itemIcon:get()
	return icon ~= "" and icon or nil, name
end

-- The icon of the spell / item `sprite` is casting / using, or nil if it isn't, and its name
function ZJOverheadInfo_Private_GetCastIcon(sprite)

	local action = sprite.m_curAction
	local actionID = action.m_actionID

	local isItem = ZJOverheadInfo_Private_ItemActions[actionID] == true
	local spellResref = not isItem and ZJSprite_GetActionSpell(action) or nil
	if not isItem and spellResref == nil then return nil end

	-- Don't give away the spell / item a creature queued until the round it is used in begins, (as Creature Info)
	if not sprite:zjHasCastBegun() then return nil end
	if sprite.m_nSequence == ZJOverheadInfo_Private_WalkSequence then return nil end

	local key = string.format("%d:%s:%s:%d:%d", actionID, spellResref or "",
		(action.m_string1.m_pchData:get() or ""), action.m_specificID, action.m_specificID2)

	local id = sprite.m_id
	local cache = ZJOverheadInfo_Private_IconCache[id]
	if cache ~= nil and cache.key == key then return cache.bam, cache.name end

	local bam, name
	if isItem then
		bam, name = ZJOverheadInfo_Private_ReadItemIcon(sprite, action)
	else
		bam, name = ZJOverheadInfo_Private_ReadSpellIcon(sprite, spellResref)
	end

	ZJOverheadInfo_Private_IconCache[id] = { ["key"] = key, ["bam"] = bam, ["name"] = name or "" }
	return bam, name or ""
end

-- Whether a party member sees invisible creatures, (op193: See Invisible, Detect Invisibility, True Seeing), set by
-- ZJOverheadInfo_Private_Scan()
ZJOverheadInfo_Private_PartySeesInvisible = false

-- Whether a party member sees invisible creatures
function ZJOverheadInfo_Private_CheckPartySeesInvisible()
	for portraitIndex = 0, 5 do
		local sprite = EEex_Sprite_GetInPortrait(portraitIndex)
		if EEex_GameObject_IsSprite(sprite) and sprite:getActiveStats().m_bSeeInvisible ~= 0 then return true end
	end
	return false
end

-- Whether icons and texts are shown over `sprite`: the party can see it, and the options show its side. An invisible
-- enemy only shows while a party member sees invisible creatures: otherwise the texts would give away where it is.
function ZJOverheadInfo_Private_IsShownFor(sprite)
	if sprite.m_canBeSeen <= 0 then return false end
	if sprite.m_typeAI.m_EnemyAlly <= ZJOverheadInfo_Private_GoodCutoff then
		return ZJOverheadInfo_Private_ShowAllies:get() == 1
	end
	if sprite.m_bInvisible ~= 0 and not ZJOverheadInfo_Private_PartySeesInvisible then return false end
	return ZJOverheadInfo_Private_ShowEnemies:get() == 1
end

-- The point above the head of `sprite`, in game pixels
function ZJOverheadInfo_Private_GetHeadWorldPoint(sprite)

	local height = 0
	local animation = sprite.m_animation.m_animation
	if animation ~= nil then height = animation.m_nHeightOffset end
	if height <= 0 then height = ZJOverheadInfo_Private_DefaultHeight end

	local pos = sprite.m_pos
	return pos.x, pos.y - sprite.m_posZ - height
end

-- The point above the head of `sprite`, in menu pixels
function ZJOverheadInfo_Private_GetHeadPoint(sprite)
	return EEex_Menu_TranslateXYFromGame(ZJOverheadInfo_Private_GetHeadWorldPoint(sprite))
end

-- The width and height of `text` in menu pixels at font point `point`
function ZJOverheadInfo_Private_MeasureText(text, point)

	local widths = EEex_Utility_GetOrCreate(ZJOverheadInfo_Private_TextWidths, point, {})
	local style = styles["normal"]
	if widths[""] == nil then
		local _, h = EEex_Menu_GetTextWidthHeight("X", style.font, point, style.useFontZoom)
		widths[""] = math.ceil(h)
	end
	if widths[text] == nil then
		widths[text] = math.ceil((EEex_Menu_GetTextWidthHeight(text, style.font, point, style.useFontZoom)))
	end
	return widths[text], widths[""]
end

-- Gives the name labels the font point of the option, (only when it changed)
function ZJOverheadInfo_Private_SetNamePoint(point)
	if ZJOverheadInfo_Private_NameItemsPoint == point then return end
	ZJOverheadInfo_Private_NameItemsPoint = point
	for _, item in pairs(ZJOverheadInfo_Private_NameItems) do
		item.text.point = point
	end
end

-- Places the cast icons of this frame
function ZJOverheadInfo_Private_UpdateCastIcons(icons, names)

	local size = ZJOverheadInfo_Private_IconSize:get()
	local gap = ZJOverheadInfo_Private_IconGap
	local showNames = ZJOverheadInfo_Private_ShowNames:get() == 1
	local point = ZJOverheadInfo_Private_FontPoint:get()
	local nameGap = ZJOverheadInfo_Private_NameGap
	local padX, padY = ZJOverheadInfo_Private_NamePaddingX, ZJOverheadInfo_Private_NamePaddingY
	if showNames then ZJOverheadInfo_Private_SetNamePoint(point) end

	for i, caster in ipairs(ZJOverheadInfo_Private_Casters) do
		local sprite = EEex_GameObject_Get(caster.id)
		if EEex_GameObject_IsSprite(sprite) then

			local x, y = ZJOverheadInfo_Private_GetHeadPoint(sprite)
			local iconY = y - gap - size
			local hasName = showNames and caster.name ~= ""

			-- The icon and its name are centered over the creature together, the name beside the icon's middle
			local nameW, nameH = 0, 0
			local totalW = size
			if hasName then
				nameW, nameH = ZJOverheadInfo_Private_MeasureText(caster.name, point)
				nameW, nameH = nameW + 2 * padX, nameH + 2 * padY
				totalW = size + nameGap + nameW
			end

			local left = math.floor(x - totalW / 2)
			Infinity_SetArea("ZJOverheadInfo_Menu_Icon"..i, left, iconY, size, size)
			icons[i] = caster.bam

			if hasName then
				local nameX = left + size + nameGap
				local nameY = math.floor(iconY + (size - nameH) / 2)
				Infinity_SetArea("ZJOverheadInfo_Menu_NameBack"..i, nameX, nameY, nameW, nameH)
				Infinity_SetArea("ZJOverheadInfo_Menu_Name"..i, nameX + padX, nameY + padY, nameW - 2 * padX, nameH - 2 * padY)
				names[i] = caster.name
			end
		end
	end
end

-------------------
-- Floating text --
-------------------

-- The color, (BBGGRR, as the engine reads ^0xAABBGGRR), of a floating text of `kind`, (ZJOverheadInfo_Private_FloatKinds)
function ZJOverheadInfo_Private_FloatColor(kind)
	local r, g, b = ZJBarColors_BlendColor(ZJOverheadInfo_Private_FloatKinds[kind] or 0.5)
	return string.format("%02X%02X%02X", b, g, r)
end

-- Shows `text` rising from above the head of `sprite`, in the color of `kind`, (ZJOverheadInfo_Private_FloatKinds), at
-- font point `point`. Called from the engine's hooks too, so it only records it: the labels are placed every frame.
-- A `stacked` text, (a status name, wider than a number), goes above the others instead of beside them.
function ZJOverheadInfo_Private_AddFloat(sprite, text, kind, point, stacked)

	-- Only the creatures of the area on screen, (the last look found them in its lists)
	local id = sprite.m_id
	if not ZJOverheadInfo_Private_Seen[id] or not ZJOverheadInfo_Private_IsShownFor(sprite) then return end

	local now = Infinity_GetClockTicks()
	local x, y = ZJOverheadInfo_Private_GetHeadWorldPoint(sprite)

	-- Texts that start close together over the same creature are put side by side, stacked texts one above the other
	local recent = 0
	local slot, oldestSlot, oldestStart = nil, nil, math.huge
	for i = 1, ZJOverheadInfo_Private_MaxFloats do
		local float = ZJOverheadInfo_Private_Floats[i]
		if float == nil then
			if slot == nil then slot = i end
		else
			if float.id == id and (float.row ~= nil) == (stacked == true)
				and now - float.start < ZJOverheadInfo_Private_FloatStaggerWindow
			then
				recent = recent + 1
			end
			if float.start < oldestStart then oldestSlot, oldestStart = i, float.start end
		end
	end
	slot = slot or oldestSlot

	local stagger = ZJOverheadInfo_Private_FloatStagger
	ZJOverheadInfo_Private_Floats[slot] = {
		["id"]     = id,
		["x"]      = x,
		["y"]      = y,
		["text"]   = text,
		["color"]  = ZJOverheadInfo_Private_FloatColor(kind),
		["point"]  = point,
		["start"]  = now,
		["offset"] = stacked and 0 or stagger[recent % #stagger + 1],
		["row"]    = stacked and ZJOverheadInfo_Private_StatusFirstRow + recent or nil,
	}
end

-- Gives the labels of float `slot` font point `point`, (only when it changed)
function ZJOverheadInfo_Private_SetFloatPoint(slot, point)
	local items = ZJOverheadInfo_Private_FloatItems[slot]
	if items == nil or items.point == point then return end
	items.point = point
	items.text.text.point = point
	items.shadow.text.point = point
end

-- Places the floating texts of this frame: each rises and fades out over its lifetime
function ZJOverheadInfo_Private_UpdateFloats(texts, shadows, now)

	local life = ZJOverheadInfo_Private_FloatLifetime
	local fadeStart = ZJOverheadInfo_Private_FloatFadeStart

	for slot = 1, ZJOverheadInfo_Private_MaxFloats do
		local float = ZJOverheadInfo_Private_Floats[slot]
		if float ~= nil then
			-- A text added during this frame's look started after `now`, (read before it)
			local age = math.max(now - float.start, 0)
			if age >= life then
				ZJOverheadInfo_Private_Floats[slot] = nil
			else
				local progress = age / life
				local rise = ZJOverheadInfo_Private_FloatRise * (1 - (1 - progress) ^ 2)
				local alpha = 255
				if progress > fadeStart then
					alpha = math.floor(255 * (1 - (progress - fadeStart) / (1 - fadeStart)))
				end

				-- A space ends the color code: the digits of a number right after it are read as part of the code. The
				-- label is moved left by half that space, so the text itself is centered.
				ZJOverheadInfo_Private_SetFloatPoint(slot, float.point)
				local spaced = " "..float.text
				local w, h = ZJOverheadInfo_Private_MeasureText(spaced, float.point)
				local spaceW = w - ZJOverheadInfo_Private_MeasureText(float.text, float.point)
				local x, y = EEex_Menu_TranslateXYFromGame(float.x, float.y)
				local left = math.floor(x - w / 2 - spaceW / 2 + float.offset) - 2
				local top = math.floor(y - h * (1 + (float.row or 0)) - rise)

				-- Far wider and higher than measured, (the text is centered in it): a label a pixel too narrow wraps the
				-- text after its space, and the second line is cut off
				local padX, padY = h * 2, math.floor(h / 2)
				Infinity_SetArea("ZJOverheadInfo_Menu_FloatShadow"..slot, left - padX + 1, top - padY + 1, w + 4 + 2 * padX, h + 2 * padY)
				Infinity_SetArea("ZJOverheadInfo_Menu_Float"..slot, left - padX, top - padY, w + 4 + 2 * padX, h + 2 * padY)
				shadows[slot] = string.format("^0x%02X000000%s^-", alpha, spaced)
				texts[slot] = string.format("^0x%02X%s%s^-", alpha, float.color, spaced)
			end
		end
	end
end

------------
-- Damage --
------------

-- Called for every weapon hit, (EEex_Sprite_AddAlterBaseWeaponDamageListener()): it counts as a hit for the misses,
-- and a critical hit shows "Critical" over its target, (above the hit points it loses)
function ZJOverheadInfo_Private_OnAlterBaseWeaponDamage(context)
	local attacker, target = context.attacker, context.target
	if attacker ~= nil then ZJOverheadInfo_Private_LastHit[attacker.m_id] = Infinity_GetClockTicks() end
	if target ~= nil and context.isCritical and ZJOverheadInfo_Private_ShowDamage:get() == 1 then
		ZJOverheadInfo_Private_AddFloat(target, ZJOverheadInfo_Private_T("Critical"), "bad",
			ZJOverheadInfo_Private_DamagePoint:get(), true)
	end
end

-- Shows the hit points `sprite` lost, (bad), or gained, (good), since the last look
function ZJOverheadInfo_Private_CheckHitPoints(sprite, now)

	local id = sprite.m_id
	local hp = sprite.m_baseStats.m_hitPoints
	local entry = ZJOverheadInfo_Private_HitPoints[id]
	local previous = entry and entry.hp
	ZJOverheadInfo_Private_HitPoints[id] = { ["hp"] = hp, ["tick"] = now }

	if previous == nil or hp == previous or ZJOverheadInfo_Private_ShowDamage:get() ~= 1 then return end

	local point = ZJOverheadInfo_Private_DamagePoint:get()
	if hp > previous then
		ZJOverheadInfo_Private_AddFloat(sprite, "+"..(hp - previous), "good", point)
	elseif hp <= 0 then
		-- Hit points stop at 0: a killing blow's hit points lost are only what was left, so it shows that it killed
		ZJOverheadInfo_Private_AddFloat(sprite, ZJOverheadInfo_Private_T("Death"), "bad", point)
	else
		ZJOverheadInfo_Private_AddFloat(sprite, tostring(previous - hp), "bad", point)
	end
end

-- A weapon that can't hurt its target, (op120 immunity). The swing hit, (for the misses).
function ZJOverheadInfo_Private_OnWeaponBlocked(sprite, targetSprite)
	ZJOverheadInfo_Private_LastHit[sprite.m_id] = Infinity_GetClockTicks()
	if ZJOverheadInfo_Private_ShowIneffective:get() ~= 1 then return end
	ZJOverheadInfo_Private_AddFloat(targetSprite, ZJOverheadInfo_Private_T("Ineffective"), "mix",
		ZJOverheadInfo_Private_DamagePoint:get())
end

--------------
-- Statuses --
--------------

-- The portrait icons `sprite` shows, [icon] = true: a CPtrList of pointers to the icons, each starting with the
-- icon's number, (as ZJCreInf.lua reads them)
function ZJOverheadInfo_Private_ReadPortraitIcons(sprite)
	local icons = {}
	EEex_Utility_IterateCPtrList(sprite.m_portraitIcons, function(data)
		local ptr = type(data) == "number" and data or EEex_UDToPtr(data)
		if ptr ~= nil and ptr ~= 0 then icons[EEex_Read32(ptr)] = true end
	end)
	return icons
end

-- The name of portrait icon `icon`, (STATDESC.2DA), or false if it has none
function ZJOverheadInfo_Private_GetStatusName(icon)
	local name = ZJOverheadInfo_Private_StatusNames[icon]
	if name ~= nil then return name end
	name = false
	local strref = tonumber(EEex_Resource_Load2DA("STATDESC"):getAtPoint(0, icon))
	if strref ~= nil and strref >= 0 then
		local text = Infinity_FetchString(strref)
		if text ~= nil and text ~= "" then name = text end
	end
	ZJOverheadInfo_Private_StatusNames[icon] = name
	return name
end

-- Shows the name of each status `sprite` got since the last look, (a portrait icon it didn't show then)
function ZJOverheadInfo_Private_CheckStatuses(sprite)

	local id = sprite.m_id
	local icons = ZJOverheadInfo_Private_ReadPortraitIcons(sprite)
	local previous = ZJOverheadInfo_Private_Statuses[id]
	ZJOverheadInfo_Private_Statuses[id] = icons

	-- The first look only notes what the creature already has
	if previous == nil then return end

	local point = ZJOverheadInfo_Private_DamagePoint:get()
	for icon in pairs(icons) do
		if not previous[icon] and not ZJOverheadInfo_Private_HiddenStatuses[icon] then
			local name = ZJOverheadInfo_Private_GetStatusName(icon)
			if name then
				local kind = ZJOverheadInfo_Private_BadStatuses[icon] and "bad" or "good"
				ZJOverheadInfo_Private_AddFloat(sprite, name, kind, point, true)
			end
		end
	end
end

------------
-- Misses --
------------

-- Notes the attack rolls `sprite` made since the last look: its round rolls on known frames, (ZJSprite.lua)
function ZJOverheadInfo_Private_CheckRolls(sprite, now)

	local id = sprite.m_id
	local states = ZJOverheadInfo_Private_AttackStates

	-- Walking to its target, the round doesn't swing
	local targetID = sprite.m_curAction.m_acteeID.m_Instance
	if not sprite:zjIsAttacking() or sprite.m_nSequence == ZJOverheadInfo_Private_WalkSequence
		or not EEex_GameObject_IsSpriteID(targetID)
	then
		states[id] = nil
		return
	end

	local tableIndex = sprite:zjGetCombatRoundTableIndex()
	local speedFactor = sprite:zjGetAttackSpeedFactor()
	local frame = sprite:zjGetAttackTimer()
	local state = states[id]

	if state == nil or state.tableIndex ~= tableIndex or state.speedFactor ~= speedFactor then
		state = {
			["tableIndex"]  = tableIndex,
			["speedFactor"] = speedFactor,
			["frames"]      = sprite:zjGetAttackRollFrames(tableIndex, speedFactor),
			["frame"]       = frame,
			["tick"]        = now,
		}
		-- With a half attack, (1/2, 3/2, ...), the last roll of the table is only made every other round
		local lastFrame = state.frames[#state.frames]
		if lastFrame ~= nil and sprite:zjHasHalfAttack() then
			state.halfIndex = #state.frames
			state.halfSwingStart = sprite:zjGetAttackSwingStartFrame(lastFrame, tableIndex, speedFactor)
		end
		states[id] = state
		return
	end

	local previous = state.frame
	if frame ~= previous then
		for index, rollFrame in ipairs(state.frames) do
			-- The frame goes back to 0 when a new round starts
			local passed
			if frame > previous then
				passed = rollFrame > previous and rollFrame <= frame
			else
				passed = rollFrame > previous or rollFrame <= frame
			end
			if passed and index == state.halfIndex and not sprite:zjIsHalfAttackRealThisRound(state.halfSwingStart) then
				passed = false
			end
			if passed then
				table.insert(ZJOverheadInfo_Private_PendingRolls, {
					["attacker"] = id,
					["target"]   = targetID,
					["frame"]    = rollFrame,
					["since"]    = state.tick - ZJOverheadInfo_Private_MissSlack,
					["due"]      = now + ZJOverheadInfo_Private_MissWait,
				})
			end
		end
	end

	state.frame = frame
	state.tick = now
end

-- Shows the misses among the rolls that have waited long enough
function ZJOverheadInfo_Private_ResolveRolls(now)

	local pending = ZJOverheadInfo_Private_PendingRolls
	if pending[1] == nil then return end

	local waiting = {}
	for _, roll in ipairs(pending) do
		if now < roll.due then
			table.insert(waiting, roll)
		else
			local lastHit = ZJOverheadInfo_Private_LastHit[roll.attacker]
			local target = EEex_GameObject_Get(roll.target)
			if (lastHit == nil or lastHit < roll.since) and EEex_GameObject_IsSprite(target) then
				ZJOverheadInfo_Private_AddFloat(target, ZJOverheadInfo_Private_T("Miss"), "mix", ZJOverheadInfo_Private_DamagePoint:get())
			end
		end
	end
	ZJOverheadInfo_Private_PendingRolls = waiting
end

------------
-- Update --
------------

-- Looks at the creatures of the visible area: their hit points, the attack rolls they made and whether they cast
function ZJOverheadInfo_Private_Scan(area, now)

	local casters = {}
	-- Filled before the creatures are looked at: the damage shown during this look checks it
	local seen = {}
	ZJOverheadInfo_Private_Seen = seen
	local ok, seesInvisible = pcall(ZJOverheadInfo_Private_CheckPartySeesInvisible)
	ZJOverheadInfo_Private_PartySeesInvisible = ok and seesInvisible
	if not ok then ZJOverheadInfo_Private_ReportError(seesInvisible) end
	local showIcons = ZJOverheadInfo_Private_ShowCastIcons:get() == 1
	local showMisses = ZJOverheadInfo_Private_ShowMisses:get() == 1
	local showStatuses = ZJOverheadInfo_Private_ShowStatuses:get() == 1

	local checkSprite = function(sprite)
		ZJOverheadInfo_Private_CheckHitPoints(sprite, now)
		-- The dead don't swing, cast or get statuses
		if not EEex_GameObject_IsSprite(sprite) then return end
		-- The attacker of a miss doesn't have to be seen, its target does, (ZJOverheadInfo_Private_AddFloat())
		if showMisses then ZJOverheadInfo_Private_CheckRolls(sprite, now) end
		if showStatuses then ZJOverheadInfo_Private_CheckStatuses(sprite) end
		if showIcons and #casters < ZJOverheadInfo_Private_MaxIcons and ZJOverheadInfo_Private_IsShownFor(sprite) then
			local bam, name = ZJOverheadInfo_Private_GetCastIcon(sprite)
			if bam ~= nil then
				table.insert(casters, { ["id"] = sprite.m_id, ["bam"] = bam, ["name"] = name })
			end
		end
	end

	-- Each creature on its own: one that fails must not keep the creatures after it from being looked at
	local check = function(objectID)
		local sprite = EEex_GameObject_Get(objectID)
		-- The dead too: the killing blow
		if not EEex_GameObject_IsSprite(sprite, true) then return end
		seen[sprite.m_id] = true
		local ok, err = pcall(checkSprite, sprite)
		if not ok then ZJOverheadInfo_Private_ReportError(err) end
	end

	EEex_Utility_IterateCPtrList(area.m_lVertSort, check)
	EEex_Utility_IterateCPtrList(area.m_lVertSortFlight, check)
	-- A creature that dies moves to the list of the background, (its killing blow)
	EEex_Utility_IterateCPtrList(area.m_lVertSortBack, check)

	-- Forget the creatures that are gone, (a creature missing from the lists for a moment keeps its hit points: its
	-- next loss still shows)
	for id in pairs(ZJOverheadInfo_Private_IconCache) do
		if not seen[id] then ZJOverheadInfo_Private_IconCache[id] = nil end
	end
	for id in pairs(ZJOverheadInfo_Private_AttackStates) do
		if not seen[id] or not showMisses then ZJOverheadInfo_Private_AttackStates[id] = nil end
	end
	for id in pairs(ZJOverheadInfo_Private_LastHit) do
		if not seen[id] then ZJOverheadInfo_Private_LastHit[id] = nil end
	end
	-- Turned back on, or back in the area, a creature's statuses are noted again before new ones show
	for id in pairs(ZJOverheadInfo_Private_Statuses) do
		if not seen[id] or not showStatuses then ZJOverheadInfo_Private_Statuses[id] = nil end
	end
	for id, entry in pairs(ZJOverheadInfo_Private_HitPoints) do
		if not seen[id] and now - entry.tick > ZJOverheadInfo_Private_HitPointsMemory then
			ZJOverheadInfo_Private_HitPoints[id] = nil
		end
	end

	ZJOverheadInfo_Private_Casters = casters
end

-- Places the icons and texts of this frame, (called while the menu is drawn)
function ZJOverheadInfo_Private_Update()

	local icons, names, texts, shadows = {}, {}, {}, {}
	ZJOverheadInfo_Private_Menu_Icons = icons
	ZJOverheadInfo_Private_Menu_Names = names
	ZJOverheadInfo_Private_Menu_Floats = texts
	ZJOverheadInfo_Private_Menu_FloatShadows = shadows

	if not ZJOverheadInfo_Private_Enabled then return end
	if e:GetActiveEngine() ~= worldScreen then return end

	local area = EEex_Area_GetVisible()
	if area == nil then return end

	local now = Infinity_GetClockTicks()
	if now >= ZJOverheadInfo_Private_NextScanTick then
		ZJOverheadInfo_Private_NextScanTick = now + ZJOverheadInfo_Private_ScanInterval
		ZJOverheadInfo_Private_Scan(area, now)
	end

	ZJOverheadInfo_Private_ResolveRolls(now)

	if ZJOverheadInfo_Private_ShowCastIcons:get() == 1 then
		ZJOverheadInfo_Private_UpdateCastIcons(icons, names)
	end

	ZJOverheadInfo_Private_UpdateFloats(texts, shadows, now)
end

----------
-- Menu --
----------

-- Over an enabled item the engine doesn't pick the creature under the cursor, so the icons are only enabled while their
-- menu is being drawn, (as ZJArea.menu): the labels before and after them mark that.
function ZJOverheadInfo_Private_Menu_DrawBegin()
	local ok, err = pcall(ZJOverheadInfo_Private_Update)
	if not ok then
		ZJOverheadInfo_Private_Menu_Icons = {}
		ZJOverheadInfo_Private_Menu_Names = {}
		ZJOverheadInfo_Private_Menu_Floats = {}
		ZJOverheadInfo_Private_Menu_FloatShadows = {}
		ZJOverheadInfo_Private_ReportError(err)
	end
	ZJOverheadInfo_Private_Menu_Drawing = true
	return 0
end

function ZJOverheadInfo_Private_Menu_DrawEnd()
	ZJOverheadInfo_Private_Menu_Drawing = false
	return 0
end

function ZJOverheadInfo_Private_Menu_IconEnabled(i)
	return ZJOverheadInfo_Private_Menu_Drawing and ZJOverheadInfo_Private_Menu_Icons[i] ~= nil
end

function ZJOverheadInfo_Private_Menu_IconBam(i)
	return ZJOverheadInfo_Private_Menu_Icons[i] or "ZJCREELM"
end

function ZJOverheadInfo_Private_Menu_NameEnabled(i)
	return ZJOverheadInfo_Private_Menu_Drawing and ZJOverheadInfo_Private_Menu_Names[i] ~= nil
end

function ZJOverheadInfo_Private_Menu_Name(i)
	return ZJOverheadInfo_Private_Menu_Names[i] or ""
end

function ZJOverheadInfo_Private_Menu_FloatEnabled(slot)
	return ZJOverheadInfo_Private_Menu_Drawing and ZJOverheadInfo_Private_Menu_Floats[slot] ~= nil
end

function ZJOverheadInfo_Private_Menu_Float(slot)
	return ZJOverheadInfo_Private_Menu_Floats[slot] or ""
end

function ZJOverheadInfo_Private_Menu_FloatShadow(slot)
	return ZJOverheadInfo_Private_Menu_FloatShadows[slot] or ""
end

---------------
-- Listeners --
---------------

function ZJOverheadInfo_Private_PushMenu()
	if not Infinity_IsMenuOnStack("ZJOverheadInfo_Menu") then
		Infinity_PushMenu("ZJOverheadInfo_Menu")
	end
end

EEex_Menu_AddMainFileLoadedListener(function()
	EEex_Menu_LoadFile("ZJOvhInf")
	ZJOverheadInfo_Private_NameItems = {}
	ZJOverheadInfo_Private_NameItemsPoint = nil
	for i = 1, ZJOverheadInfo_Private_MaxIcons do
		ZJOverheadInfo_Private_NameItems[i] = EEex_Menu_GetItem("ZJOverheadInfo_Menu_Name"..i)
	end
	ZJOverheadInfo_Private_FloatItems = {}
	for slot = 1, ZJOverheadInfo_Private_MaxFloats do
		ZJOverheadInfo_Private_FloatItems[slot] = {
			["text"]   = EEex_Menu_GetItem("ZJOverheadInfo_Menu_Float"..slot),
			["shadow"] = EEex_Menu_GetItem("ZJOverheadInfo_Menu_FloatShadow"..slot),
		}
	end
end)

-- Open while a game is running
EEex_GameState_AddInitializedListener(ZJOverheadInfo_Private_PushMenu)
EEex_Menu_AddAfterMainFileReloadedListener(ZJOverheadInfo_Private_PushMenu)
EEex_GameState_AddDestroyedListener(ZJOverheadInfo_Private_Reset)

EEex_Sprite_AddAlterBaseWeaponDamageListener(ZJOverheadInfo_Private_OnAlterBaseWeaponDamage)

-- The engine's hooks are global functions: each is wrapped, and the one it replaces still runs, (Combat Log wraps the
-- same ones)
EEex_Utility_NewScope(function()

	local oldOp248 = EEex_Opcode_Hook_OnAfterSwingCheckedOp248
	EEex_Opcode_Hook_OnAfterSwingCheckedOp248 = function(sprite, targetSprite, bBlocked)
		if bBlocked then
			EEex_Utility_TryIgnore(ZJOverheadInfo_Private_OnWeaponBlocked, sprite, targetSprite)
		end
		return oldOp248(sprite, targetSprite, bBlocked)
	end

	local oldOp249 = EEex_Opcode_Hook_OnAfterSwingCheckedOp249
	EEex_Opcode_Hook_OnAfterSwingCheckedOp249 = function(sprite, targetSprite, bBlocked)
		if bBlocked then
			EEex_Utility_TryIgnore(ZJOverheadInfo_Private_OnWeaponBlocked, sprite, targetSprite)
		end
		return oldOp249(sprite, targetSprite, bBlocked)
	end
end)
