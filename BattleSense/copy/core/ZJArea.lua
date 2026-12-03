--[[
+--------------------------------------------------------------------------------------------------------------+
| ZJArea - The area a spell / item ability affects, read from its projectile, (shared by the modules)         |
+--------------------------------------------------------------------------------------------------------------+
|   An area is { range = radius in pixels, coneSize = degrees or nil, onCaster = boolean or nil, targets =     |
|   "enemies" / "allies" / nil, (the side of the caster it affects, nil = everyone) }. The engine             |
|   measures distances in pixels, with the vertical axis stretched by 4/3.                                    |
|                                                                                                              |
|   It also marks an area on the ground for the modules, (ZJArea.menu): each module that has one adds a        |
|   provider with ZJArea_AddAreaProvider(), and every frame the first provider with an area is drawn.          |
+--------------------------------------------------------------------------------------------------------------+
--]]

-- Loaded by every module that uses areas, only the first one does anything
if ZJArea_Loaded then return end
ZJArea_Loaded = true

-- The colors the areas are drawn in
Infinity_DoFile("ZJBarCol")

-- The area a projectile affects where it lands, read once per projectile:
-- [missile type] = { range, coneSize } / false if it has no area
ZJArea_Private_ProjectileAreas = ZJArea_Private_ProjectileAreas or {}
ZJArea_Private_ProjectileIDS = ZJArea_Private_ProjectileIDS -- PROJECTL.IDS, loaded when first needed

-- Returns nil if the projectile can't be determined
function ZJArea_Private_ReadProjectileArea(missileType)

	-- 1 = no projectile
	if missileType <= 1 then return false end

	if ZJArea_Private_ProjectileIDS == nil then
		ZJArea_Private_ProjectileIDS = EEex_Resource_LoadIDS("PROJECTL")
	end

	-- A missile type is its PROJECTL.IDS value + 1, the symbol is the resref of the .PRO
	local resref = ZJArea_Private_ProjectileIDS:getStart(missileType - 1)
	if resref == nil then return nil end

	resref = resref:gsub("%s+", ""):upper()
	if resref == "" then return nil end

	local projectile = EEex_Resource_Demand(resref, "PRO")
	if projectile == nil then return nil end

	-- 3 = area of effect
	if projectile.m_wFileType ~= 3 then return false end

	-- Bit 6 = affects only one side of the caster: its enemies, or with bit 7 its allies, (IESDP, PRO area flags)
	local targets = nil
	if EEex_IsBitSet(projectile.m_dwAreaFlags, 6) then
		targets = EEex_IsBitSet(projectile.m_dwAreaFlags, 7) and "allies" or "enemies"
	end

	return {
		["range"]    = projectile.m_explosionRange,
		-- Bit 11 = cone shaped, the cone starts at the caster
		["coneSize"] = EEex_IsBitSet(projectile.m_dwAreaFlags, 11) and projectile.m_coneSize or nil,
		["targets"]  = targets,
	}
end

-- The area of projectile `missileType`, (an ability's missile type), false if it has none, nil if unknown
function ZJArea_GetProjectileArea(missileType)
	local area = ZJArea_Private_ProjectileAreas[missileType]
	if area == nil then
		area = ZJArea_Private_ReadProjectileArea(missileType)
		ZJArea_Private_ProjectileAreas[missileType] = area
	end
	return area
end

function ZJArea_Private_ReadResref(address)
	local chars = {}
	for i = 0, 7 do
		local byte = EEex_ReadU8(address + i)
		if byte == 0 then break end
		chars[#chars + 1] = string.char(byte)
	end
	return table.concat(chars):upper()
end

-- A spell / item ability without an area of its own can cast a sub-spell that has one, (op146 "Cast spell", op148
-- "Cast spell at point"): Chant casts SPPR203D / SPPR203E on the priest, which affect everyone around the priest.
-- Returns the area of the first such sub-spell, with `onCaster` set if op146 casts it on the caster itself, false if there
-- is none, or nil if that can't be determined.
function ZJArea_Private_ReadSubSpellArea(headerAddress, abilityAddress)

	-- SPL and ITM files keep their effects offset at 0x6A, an ability its effect count at 0x1E and first effect at 0x20
	local effectsAddress = headerAddress + EEex_ReadU32(headerAddress + 0x6A)
	local count = EEex_ReadU16(abilityAddress + 0x1E)
	local first = EEex_ReadU16(abilityAddress + 0x20)
	local result = false

	for i = first, first + count - 1 do

		local effectAddress = effectsAddress + 0x30 * i
		local opcode = EEex_ReadU16(effectAddress)

		if opcode == 146 or opcode == 148 then

			local resref = ZJArea_Private_ReadResref(effectAddress + 0x14)
			local subHeader = resref ~= "" and EEex_Resource_Demand(resref, "SPL") or nil
			local subAbility = subHeader ~= nil and subHeader:getAbility(0) or nil

			if subAbility == nil then
				result = nil
			else
				local area = ZJArea_GetProjectileArea(subAbility.missileType)
				if area == nil then
					result = nil
				elseif area then
					return {
						["range"]    = area.range,
						["coneSize"] = area.coneSize,
						-- op146 with the effect's target, (0x02), 1 = cast on the caster itself. op148 with target 1 only
						-- means the caster casts it, it still lands on the point aimed at, (a Web scroll, SCRL99).
						["onCaster"] = opcode == 146 and EEex_ReadU8(effectAddress + 0x2) == 1,
					}
				end
			end
		end
	end

	return result
end

-- Returns the area of the ability at `abilityAddress` of the SPL / ITM at `headerAddress`, whose missile type is
-- `missileType`, (0x26 in an SPL ability, 0x2A in an ITM one): its projectile's, or else the one of a sub-spell it
-- casts. False if it has none, nil if that can't be determined.
function ZJArea_ReadAbilityArea(headerAddress, abilityAddress, missileType)
	local area = ZJArea_GetProjectileArea(missileType)
	if area == false then
		area = ZJArea_Private_ReadSubSpellArea(headerAddress, abilityAddress)
	end
	return area
end

-- Whether `area` is a cone, (it starts at the caster and points where the ability is aimed)
function ZJArea_IsCone(area)
	local coneSize = area.coneSize
	return coneSize ~= nil and coneSize > 0 and coneSize < 360
end

-- The radius in pixels around `sprite` that its turn undead / find traps modal action covers. The engine,
-- (CGameSprite::CheckModal()), uses half of GetVisualRange(), (m_nVisualRange * 32 pixels), for both: 224 pixels for
-- a sight of 14. Turn undead also needs the undead to be in sight.
function ZJArea_GetModalRange(sprite)
	local ok, visualRange = pcall(function() return sprite:virtual_GetVisualRange() end)
	if not ok or type(visualRange) ~= "number" then
		visualRange = sprite:getActiveStats().m_nVisualRange * 32
	end
	return math.floor(visualRange / 2)
end

-- Registers the color option of a modal action's area, (Thieving Info's find traps, Turn Undead Info's turn undead),
-- one of the bar colors, (ZJBarCol.lua), so it can match the "Modal Timer". Both used to share Casting Info's "Turn
-- Undead / Find Traps Area Color", a color picked there is where they start; else yellow.
function ZJArea_RegisterModalColorOption(optionID, storageKey)
	local oldValue = tonumber(Infinity_GetINIString("Battle Sense", "Casting Info Module: Modal Area Color", ""))
	if oldValue == nil or ZJBarColors_Colors[oldValue] == nil then oldValue = 3 end -- Yellow
	return ZJBarColors_RegisterColorOption(optionID, storageKey, oldValue)
end

-------------
-- Drawing --
-------------

-- The area a module marks on the ground, drawn by ZJArea_Menu_Area, (ZJArea.menu). A module adds a provider, (see
-- ZJArea_AddAreaProvider()); every frame on the world screen the providers are asked in order of priority, and the
-- first one that has an area is drawn, (one area at a time).
--
-- ZJCSTARE.BAM and ZJCSTCON.BAM are white. ZJArea.menu has one label for each of them per color, (the bar colors,
-- ZJBarCol.lua), that tints it with `overlayTint`, and only the label of the area's color is enabled.

-- The providers, in order of priority, (see ZJArea_AddAreaProvider())
ZJArea_Private_Providers = {}
ZJArea_Private_ErrorShown = {} -- [provider name] = true once its error was reported

ZJArea_Private_Menu_Area = { ["enabled"] = false, ["color"] = 1 }

-- ZJCSTCON.BAM has one sequence per cone width, (the widths of the game's cone projectiles, a cone of any other width
-- uses the closest), with a frame per direction, (see tools/make-cone-bam.ps1)
ZJArea_Private_ConeWidths = { 45, 90, 120, 140 }
ZJArea_Private_ConeDirections = 64
ZJArea_Private_Menu_Cone = { ["enabled"] = false, ["color"] = 1, ["sequence"] = 0, ["frame"] = 0 }
ZJArea_Private_Menu_AreaDrawing = false -- True while ZJArea_Menu_Area is being drawn
ZJArea_Private_Menu_AreaOpacity = 170 -- Of 255, on top of the see-through fill of ZJCSTARE.BAM

-- @bubb_doc { ZJArea_AddAreaProvider }
-- @summary: Adds a module's area to the ground. `provider` is a table:
--
--   "name"     - The module's name, (for error messages).
--   "priority" - Lower is asked first. Casting Info = 10, (a spell / item being aimed, or a spell button cast on the
--                caster), Thieving Info = 20, (the Find Traps button), Turn Undead Info = 30, (the Turn Undead button).
--   "getArea"  - function() returning the area to mark this frame, or nil. Only called on the world screen; the
--                module checks its own switch, options and the "Popup Key", (ZJPopup_IsOpenAllowed()). The area:
--
--                  gameX, gameY - Its center in game coordinates, or else
--                  uiX, uiY     - its center in menu coordinates, (the cursor)
--                  range        - Its radius in game pixels, (see ZJArea_GetModalRange(), ZJArea_ReadAbilityArea())
--                  color        - The option value of its bar color, (1 - 8, see ZJBarCol.lua)
--                  coneSize     - Optional: the cone's width in degrees, gameX, gameY is then the caster, and
--                  aimUIX, aimUIY - the point it is aimed at in menu coordinates
function ZJArea_AddAreaProvider(provider)
	table.insert(ZJArea_Private_Providers, provider)
	table.sort(ZJArea_Private_Providers, function(a, b) return a.priority < b.priority end)
end

-- Reports an error of a provider, once, (this runs every frame, don't flood the log)
function ZJArea_Private_ReportError(name, err)
	if not ZJArea_Private_ErrorShown[name] then
		ZJArea_Private_ErrorShown[name] = true
		print("[Battle Sense] "..tostring(name)..": "..tostring(err))
	end
end

-- Lays out the label of `area`, (see ZJArea_AddAreaProvider()), and enables it for this frame
function ZJArea_Private_Show(area)

	local entry = ZJArea_Private_Menu_Area
	local cone = ZJArea_Private_Menu_Cone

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
	local color = ZJBarColors_Colors[area.color] ~= nil and area.color or 1

	if area.coneSize ~= nil then

		-- The direction in the engine's stretched space, (the vertical axis stretched by 4/3)
		local aimX = area.aimUIX - centerX
		local aimY = (area.aimUIY - centerY) * 4 / 3

		-- Aimed at the caster's own spot the engine has no direction, and treats the cone as a circle, (see
		-- Creature Info's ZJCreatureInfo_Private_IsCastingSpellAt())
		if aimX ~= 0 or aimY ~= 0 then

			local angle = (math.atan2 or math.atan)(aimY, aimX)
			local directions = ZJArea_Private_ConeDirections
			cone.frame = math.floor(angle / (2 * math.pi) * directions + 0.5) % directions

			local closest, closestDiff = 1, math.huge
			for i, width in ipairs(ZJArea_Private_ConeWidths) do
				local diff = math.abs(width - area.coneSize)
				if diff < closestDiff then closest, closestDiff = i, diff end
			end
			cone.sequence = closest - 1

			Infinity_SetArea("ZJArea_Menu_AreaCone"..color, x, y, w, h)
			cone.enabled = true
			cone.color = color
			return
		end
	end

	Infinity_SetArea("ZJArea_Menu_AreaLabel"..color, x, y, w, h)
	entry.enabled = true
	entry.color = color
end

-- Asks the providers for the area of this frame and shows it, (or nothing)
function ZJArea_Private_Update()

	ZJArea_Private_Menu_Area.enabled = false
	ZJArea_Private_Menu_Cone.enabled = false

	if e:GetActiveEngine() ~= worldScreen then return end

	for _, provider in ipairs(ZJArea_Private_Providers) do
		local ok, area = pcall(provider.getArea)
		if not ok then
			ZJArea_Private_ReportError(provider.name, area)
		elseif area ~= nil then
			local shown, err = pcall(ZJArea_Private_Show, area)
			if not shown then
				ZJArea_Private_Menu_Area.enabled = false
				ZJArea_Private_Menu_Cone.enabled = false
				ZJArea_Private_ReportError(provider.name, err)
			end
			return
		end
	end
end

-- Called every frame by the ticker menu
function ZJArea_Private_Tick()
	local ok, err = pcall(ZJArea_Private_Update)
	if not ok then
		ZJArea_Private_Menu_Area.enabled = false
		ZJArea_Private_Menu_Cone.enabled = false
		ZJArea_Private_ReportError("Areas", err)
	end
end

-- Over an enabled item the engine doesn't pick the creature under the cursor, and a spell can't be cast on it. The
-- area is only enabled while its menu is being drawn, (see ZJArea.menu), so whenever the engine checks the mouse it
-- finds the area disabled.
function ZJArea_Private_Menu_AreaDrawBegin()
	ZJArea_Private_Menu_AreaDrawing = true
	return 0
end

function ZJArea_Private_Menu_AreaDrawEnd()
	ZJArea_Private_Menu_AreaDrawing = false
	return 0
end

-- Whether the area label of `color` is shown, (one label per color, see ZJArea.menu)
function ZJArea_Private_Menu_Area_Enabled(color)
	local entry = ZJArea_Private_Menu_Area
	return ZJArea_Private_Menu_AreaDrawing and entry.enabled and entry.color == color
end

function ZJArea_Private_Menu_Cone_Enabled(color)
	local cone = ZJArea_Private_Menu_Cone
	return ZJArea_Private_Menu_AreaDrawing and cone.enabled and cone.color == color
end

---------------
-- Listeners --
---------------

-- Opens the area and its ticker, (if a module added a provider). Opened when a game starts, before the popup's box of
-- text is ever opened, (it is only opened while it has something to show), so the area is drawn below the popup.
function ZJArea_Private_PushMenus()
	if ZJArea_Private_Providers[1] == nil then return end
	if not Infinity_IsMenuOnStack("ZJArea_Menu_Area") then
		Infinity_PushMenu("ZJArea_Menu_Area")
	end
	if not Infinity_IsMenuOnStack("ZJArea_Menu_Ticker") then
		Infinity_PushMenu("ZJArea_Menu_Ticker")
	end
end

EEex_Menu_AddMainFileLoadedListener(function()
	EEex_Menu_LoadFile("ZJArea")
end)

-- The ticker is always open while a game is running
EEex_GameState_AddInitializedListener(ZJArea_Private_PushMenus)
EEex_Menu_AddAfterMainFileReloadedListener(ZJArea_Private_PushMenus)
