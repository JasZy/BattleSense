--[[
+--------------------------------------------------------------------------------------------------+
| ZJBarCol - The colors of the timer bars, and the "Good" / "Bad" colors of every module           |
+--------------------------------------------------------------------------------------------------+
|   Every bar type, (cast, contingency, modal, attack), has one option: Off, or one of the colors  |
|   below. It applies to the bars beside the portraits and to the ones in the creature info popup. |
|   The options menu shows it as a button with the color's name, clicking it steps to the next.    |
+--------------------------------------------------------------------------------------------------+
--]]

-- Loaded by every module that has bars, only the first one does anything
if ZJBarColors_Loaded then return end
ZJBarColors_Loaded = true

------------
-- Colors --
------------

-- [option value] = The color, option value 0 is Off.
-- The menus that draw a white / grey BAM in these colors have a label per color, in this order, with the color as its
-- `overlayTint`: ZJTimer.menu, (resistance rings), ZJCreInf.menu, (weapon icons) and ZJArea.menu, (areas). Change a
-- color there too. The bars are fills, (ZJBarColors_Fill()).
ZJBarColors_Colors = {
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Red",    ["r"] = 230, ["g"] = 0,   ["b"] = 0   },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Orange", ["r"] = 255, ["g"] = 145, ["b"] = 0   },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Yellow", ["r"] = 255, ["g"] = 225, ["b"] = 0   },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Green",  ["r"] = 0,   ["g"] = 210, ["b"] = 0   },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Cyan",   ["r"] = 0,   ["g"] = 225, ["b"] = 225 },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Blue",   ["r"] = 40,  ["g"] = 110, ["b"] = 255 },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Purple", ["r"] = 175, ["g"] = 80,  ["b"] = 255 },
	{ ["name"] = "ZJBattleSense_TRANSLATION_BarColor_Pink",   ["r"] = 255, ["g"] = 100, ["b"] = 200 },
}

ZJBarColors_OffName = "ZJBattleSense_TRANSLATION_BarColor_Off"

-- The engine's packed colors: 0xAABBGGRR. An opaque color, (alpha 0xFF), is above 2^31, which the engine doesn't read
-- correctly from a Lua number, (EEex's own fills only use alpha 0x40). It is given as the signed 32-bit number with the
-- same bits instead.
local packColor = function(alpha, color)
	local packed = alpha * 0x1000000 + color.b * 0x10000 + color.g * 0x100 + color.r
	if packed >= 0x80000000 then packed = packed - 0x100000000 end
	return packed
end

for _, color in ipairs(ZJBarColors_Colors) do
	color.packed = packColor(0, color)
	color.fill = packColor(255, color)
end

-------------
-- Options --
-------------

-- [bar name] = The bar's option, and the color it starts with
ZJBarColors_Private_Options = {}

local registerBarOption = function(barName, default)
	ZJBarColors_Private_Options[barName] = EEex_Options_Register("ZJBarColors_"..barName, EEex_Options_Option.new({
		["default"]  = default,
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 0, ["max"] = #ZJBarColors_Colors }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = "Bar Color: "..barName }),
	}))
end

registerBarOption("Cast",        5) -- Cyan
registerBarOption("Contingency", 4) -- Green
registerBarOption("Modal",       1) -- Red
registerBarOption("Attack",      2) -- Orange

-- The option value of a bar, 0 = Off
function ZJBarColors_Get(barName)
	return ZJBarColors_Private_Options[barName]:get()
end

function ZJBarColors_IsShown(barName)
	return ZJBarColors_Get(barName) ~= 0
end

-- For a menu item's `fill lua`
function ZJBarColors_Fill(barName)
	local color = ZJBarColors_Colors[ZJBarColors_Get(barName)]
	return color and color.fill or 0
end

------------
-- Widget --
------------

-- A button that shows the name of the option's color, in that color. Clicking it steps to the next color, and from
-- the last one back to Off.
--
-- Other modules subclass it for other values that step on click, by overriding _getCount, _getText and _getColor,
-- (and _getMin, for values that don't start at 0).
ZJBarColors_CycleWidget = {}
ZJBarColors_CycleWidget.__index = ZJBarColors_CycleWidget
setmetatable(ZJBarColors_CycleWidget, EEex_Options_Widget)

ZJBarColors_CycleWidget.new = function(o)
	if o == nil then o = {} end
	setmetatable(o, ZJBarColors_CycleWidget)
	o:_init()
	return o
end

function ZJBarColors_CycleWidget:_init()
	EEex_Utility_CallSuper(ZJBarColors_CycleWidget, "_init", self)
	-- Derived
	--   self._instanceData => The button in the options menu, (EEex_Options_TEMPLATE_TextButton instance)
end

-- The values are _getMin(), (0 = Off), up to and including this
function ZJBarColors_CycleWidget:_getCount()
	return #ZJBarColors_Colors
end

-- The first value, (clicking the last one steps back to it)
function ZJBarColors_CycleWidget:_getMin()
	return 0
end

function ZJBarColors_CycleWidget:_getText(value)
	local color = ZJBarColors_Colors[value]
	return getUiString(color and color.name or ZJBarColors_OffName)
end

function ZJBarColors_CycleWidget:_getColor(value)
	local color = ZJBarColors_Colors[value]
	return color and color.packed or EEex_Options_Private_GetFontStyleColor(styles["EEex_Options_Normal"])
end

function ZJBarColors_CycleWidget:_update(value)
	local instanceData = self._instanceData
	if instanceData == nil then return end
	instanceData.text = self:_getText(value)
	instanceData.color = self:_getColor(value)
end

function ZJBarColors_CycleWidget:_buildLayout(displayEntry, menuName)

	local widget = self
	local style = styles["EEex_Options_Normal"]

	-- Wide enough for the longest text, so the options don't move around while clicking through the values
	local count = self:_getCount()
	local min = self:_getMin()
	local maxW = 0
	for value = min, count do
		local w = EEex_Options_Private_GetTextWidthHeight(style.font, style.point, self:_getText(value))
		maxW = math.max(maxW, w)
	end

	local layout = EEex_Options_Private_LayoutText.new({
		["menuName"]      = menuName,
		["font"]          = style.font,
		["point"]         = style.point,
		["color"]         = self:_getColor(min),
		["text"]          = self:_getText(min),
		["width"]         = maxW,
		["verticalAlign"] = EEex_Options_Private_LayoutText_VerticalAlign.CENTER,
		["action"]        = function(instanceData)
			local value = displayEntry:_getWorkingValue()
			displayEntry:_setWorkingValue((value >= count or value < min) and min or value + 1)
		end,
	})

	-- EEex_Options_Private_LayoutText:doLayout() doesn't keep the button it makes, which this needs to change its text
	layout.doLayout = function(self)
		widget._instanceData = EEex_Options_Private_CreateText(self.menuName, "", self._layoutLeft, self._layoutTop, self._layoutWidth, self._layoutHeight, {
			["action"]        = self.action,
			["font"]          = self.font,
			["point"]         = self.point,
			["verticalAlign"] = self.verticalAlign,
		})
		widget:_update(displayEntry:_getWorkingValue())
	end

	return layout
end

function ZJBarColors_CycleWidget:_onShowBeforeLayout(displayEntry)
	self:_update(displayEntry:_getWorkingValue())
end

function ZJBarColors_CycleWidget:_onWorkingValueChanged(newValue)
	self:_update(newValue)
end

-- The same button without Off, for a color that is always shown
ZJBarColors_ColorWidget = {}
ZJBarColors_ColorWidget.__index = ZJBarColors_ColorWidget
setmetatable(ZJBarColors_ColorWidget, ZJBarColors_CycleWidget)

ZJBarColors_ColorWidget.new = function(o)
	if o == nil then o = {} end
	setmetatable(o, ZJBarColors_ColorWidget)
	o:_init()
	return o
end

function ZJBarColors_ColorWidget:_getMin()
	return 1
end

-- The same button for a choice between names: ZJBarColors_NamesWidget.new({ ["names"] = { [0] = "uiString", ... } }),
-- one uiString per option value from 0. It shows the name of the option's value, clicking it steps to the next one. The
-- Roll / Percentage / Both choices use it: one short button keeps a tab narrow enough for two columns.
ZJBarColors_NamesWidget = {}
ZJBarColors_NamesWidget.__index = ZJBarColors_NamesWidget
setmetatable(ZJBarColors_NamesWidget, ZJBarColors_CycleWidget)

ZJBarColors_NamesWidget.new = function(o)
	if o == nil then o = {} end
	setmetatable(o, ZJBarColors_NamesWidget)
	o:_init()
	return o
end

function ZJBarColors_NamesWidget:_getCount()
	return #self.names
end

function ZJBarColors_NamesWidget:_getText(value)
	return getUiString(self.names[value] or self.names[0])
end

function ZJBarColors_NamesWidget:_getColor(value)
	return EEex_Options_Private_GetFontStyleColor(styles["EEex_Options_Normal"])
end

-- The Roll / Percentage / Both names of a "Display Type" option, (0 = Roll, 1 = Percentage, 2 = Both)
ZJBarColors_DisplayTypeNames = {
	[0] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Roll",
	[1] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Percentage",
	[2] = "ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Both",
}

-- Registers a color option without Off, (1 - #ZJBarColors_Colors), shown with ZJBarColors_ColorWidget
function ZJBarColors_RegisterColorOption(optionID, storageKey, default)
	return EEex_Options_Register(optionID, EEex_Options_Option.new({
		["default"]  = default,
		["accessor"] = EEex_Options_ClampedAccessor.new({ ["min"] = 1, ["max"] = #ZJBarColors_Colors }),
		["storage"]  = EEex_Options_NumberLuaStorage.new({ ["section"] = "Battle Sense", ["key"] = storageKey }),
	}))
end

-- The text color code, (^0xAABBGGRR), of option value `value`, its brightness multiplied by `scale`, (default 1)
function ZJBarColors_TextColorStr(value, scale)
	local color = ZJBarColors_Colors[value]
	if color == nil then return "" end
	scale = scale or 1
	return string.format("^0xFF%02X%02X%02X", math.floor(color.b * scale), math.floor(color.g * scale), math.floor(color.r * scale))
end

-------------------------
-- Better / worse text --
-------------------------

-- The colors of a value that is better / worse for the party, shared by every module, (in the "Battle Sense Modules"
-- tab): a stat that goes up or down, a resistance that adds or takes away damage, a roll that can't fail, ... Item Info
-- had these two options for itself, its settings are where they start.
local registerBetterWorseOption = function(name, default)
	local oldValue = tonumber(Infinity_GetINIString("Battle Sense", "Item Info Module: "..name.." Color", ""))
	if oldValue == nil or ZJBarColors_Colors[oldValue] == nil then oldValue = default end
	return ZJBarColors_RegisterColorOption("ZJBattleSense_"..name.."Color", name.." Color", oldValue)
end

ZJBarColors_BetterColor = registerBetterWorseOption("Better", 4) -- Green
ZJBarColors_WorseColor  = registerBetterWorseOption("Worse",  1) -- Red

-- The text color codes of the "Good Color" / "Bad Color" options, (half as bright if `dim`)
function ZJBarColors_BetterColorStr(dim)
	return ZJBarColors_TextColorStr(ZJBarColors_BetterColor:get(), dim and 0.5 or 1)
end

function ZJBarColors_WorseColorStr(dim)
	return ZJBarColors_TextColorStr(ZJBarColors_WorseColor:get(), dim and 0.5 or 1)
end

-- The red, green and blue of a color between the "Bad Color", (`t` = 0), and the "Good Color", (`t` = 1). A straight
-- mix is darker in the middle, (red and green give dark olive), so the mix is brightened back up until its brightest
-- channel is as bright as the two colors' brightest channels, mixed the same way, (red and green give yellow).
function ZJBarColors_BlendColor(t)
	t = math.max(0, math.min(1, t))
	local bad = ZJBarColors_Colors[ZJBarColors_WorseColor:get()]
	local good = ZJBarColors_Colors[ZJBarColors_BetterColor:get()]
	local mix = function(a, b) return a + (b - a) * t end
	local r, g, b = mix(bad.r, good.r), mix(bad.g, good.g), mix(bad.b, good.b)
	local peak = math.max(r, g, b)
	local wanted = mix(math.max(bad.r, bad.g, bad.b), math.max(good.r, good.g, good.b))
	local scale = peak > 0 and wanted / peak or 1
	local channel = function(v) return math.min(255, math.floor(v * scale + 0.5)) end
	return channel(r), channel(g), channel(b)
end

-- The text color code of ZJBarColors_BlendColor(`t`)
function ZJBarColors_BlendColorStr(t)
	local r, g, b = ZJBarColors_BlendColor(t)
	return string.format("^0xFF%02X%02X%02X", b, g, r)
end

-- The packed color, (0xAABBGGRR, signed, see packColor()), of ZJBarColors_BlendColor(`t`) at `alpha`, for a `fill lua`
function ZJBarColors_BlendColorFill(t, alpha)
	local r, g, b = ZJBarColors_BlendColor(t)
	return packColor(alpha, { ["r"] = r, ["g"] = g, ["b"] = b })
end

-- `text` in the color that says whether `change` is better or worse, (unchanged if `change` is 0)
function ZJBarColors_ColorChange(text, change, lowerIsBetter)
	if change == 0 then return text end
	local better = (change < 0) == (lowerIsBetter == true)
	return (better and ZJBarColors_BetterColorStr() or ZJBarColors_WorseColorStr())..text.."^-"
end

-- The "Good Color" and "Bad Color" entries of the "Battle Sense Modules" tab
function ZJBarColors_BetterWorseDisplayEntries()
	return {
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJBattleSense_BetterColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_BetterColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_BetterColor_Description",
			["widget"]      = ZJBarColors_ColorWidget.new(),
		}),
		EEex_Options_DisplayEntry.new({
			["optionID"]    = "ZJBattleSense_WorseColor",
			["label"]       = "ZJBattleSense_Options_TRANSLATION_WorseColor",
			["description"] = "ZJBattleSense_Options_TRANSLATION_WorseColor_Description",
			["widget"]      = ZJBarColors_ColorWidget.new(),
		}),
	}
end

-- An options menu entry for the color of `barName`. The same option can be in more than one tab, each with its own
-- label and description.
function ZJBarColors_DisplayEntry(barName, label, description)
	return EEex_Options_DisplayEntry.new({
		["optionID"]    = "ZJBarColors_"..barName,
		["label"]       = label,
		["description"] = description,
		["widget"]      = ZJBarColors_CycleWidget.new(),
	})
end
