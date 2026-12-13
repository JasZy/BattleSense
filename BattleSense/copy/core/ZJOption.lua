
--[[
+--------------------------------------------------------------------------------------------------+
| Battle Sense - Options tab                                                                       |
+--------------------------------------------------------------------------------------------------+
|   EEex lists every options tab in one sidebar. Battle Sense adds a single "Battle Sense" tab to  |
|   it, which has a sidebar of its own: "Modules", (every module's on / off switch and the shared  |
|   settings), and a tab for each module's settings.                                               |
|                                                                                                  |
|   EEex has no tabs inside tabs. The "Battle Sense" tab is laid out by a subclass of EEex's own   |
|   sidebar, (EEex_Options_Private_LayoutVerticalTabArea), so it looks and works the same. Its     |
|   list is in a menu of its own, (ZJBattleSense_Options_Sidebar), which is open while the tab is. |
+--------------------------------------------------------------------------------------------------+
--]]

ZJBattleSense_Private_OptionsTabLabel = "ZJBattleSense_Options_TRANSLATION_TabTitle"
ZJBattleSense_Private_ModulesTabLabel = "ZJBattleSense_Options_TRANSLATION_Modules_TabTitle"

-- The menu with the tab's list, (and the separator beside it)
ZJBattleSense_Private_OptionsSidebarMenu = "ZJBattleSense_Options_Sidebar"

-- EEex installs an empty menu again for every tab it has after the UI is reloaded, by the tab's "menuName". The tab's
-- own "menuName" is this one, which stays empty, so the sidebar menu isn't replaced.
ZJBattleSense_Private_OptionsTabMenu = "ZJBattleSense_Options_Tab"

-- Each module's tab, added by ZJBattleSense_AddTab(): { label, displayEntriesProvider }
ZJBattleSense_Private_OptionsTabProviders = {}

-- The tabs in the list, (the list's table): { label, layout }. Filled once the game state is initialized.
ZJBattleSense_Private_OptionsTabs = {}

-- The list's selection, and the tab area
ZJBattleSense_Private_OptionsCurrentTab = 0
ZJBattleSense_Private_OptionsTabArea = nil

-- Adds a tab to the "Battle Sense" tab, (in place of EEex_Options_AddTab()). The label is the name of its string.
function ZJBattleSense_AddTab(label, displayEntriesProvider)
	table.insert(ZJBattleSense_Private_OptionsTabProviders, { ["label"] = label, ["provider"] = displayEntriesProvider })
end

-------------------
-- The tab area  --
-------------------

ZJBattleSense_Private_LayoutTabArea = {}
ZJBattleSense_Private_LayoutTabArea.__index = ZJBattleSense_Private_LayoutTabArea
setmetatable(ZJBattleSense_Private_LayoutTabArea, EEex_Options_Private_LayoutVerticalTabArea)

ZJBattleSense_Private_LayoutTabArea.new = function(o)
	if o == nil then o = {} end
	setmetatable(o, ZJBattleSense_Private_LayoutTabArea)
	o:_init()
	return o
end

function ZJBattleSense_Private_LayoutTabArea:_init()
	if self.debugName == nil then self.debugName = "ZJBattleSense_LayoutTabArea" end
	EEex_Utility_CallSuper(ZJBattleSense_Private_LayoutTabArea, "_init", self)
	if self.sidebarMenuName == nil then EEex_Error("sidebarMenuName required") end
	-- Derived
	--   self._lastTabIndex
end

function ZJBattleSense_Private_LayoutTabArea:_contentLeft()
	return self._layoutLeft + self.sidebarWidth + self.separatorPad + self.separatorWidth + self.separatorPad
end

-- No taller than EEex's own sidebar, (its list scrolls instead)
function ZJBattleSense_Private_LayoutTabArea:calculateLayout(left, top, right, bottom)
	local mainArea = EEex_Options_Private_MainVerticalTabArea
	if mainArea ~= nil then
		self.maxHeight = mainArea.maxHeight
	end
	EEex_Utility_CallSuper(ZJBattleSense_Private_LayoutTabArea, "calculateLayout", self, left, top, right, bottom)
end

-- EEex's sidebar is as large as its largest tab: a module's tab fills that room, as EEex's own tabs do
function ZJBattleSense_Private_LayoutTabArea:_onParentLayoutCalculated(left, top, right, bottom)
	local contentLeft = self:_contentLeft()
	local dirty = false
	for _, tab in ipairs(self.tabs) do
		if tab.layout:_onParentLayoutCalculated(contentLeft, self._layoutTop, right, bottom) then
			dirty = true
		end
	end
	return dirty
end

-- As EEex's, but the list and the separator are in the sidebar menu
function ZJBattleSense_Private_LayoutTabArea:doLayout()

	EEex_Menu_DestroyAllTemplates(self.sidebarMenuName)

	Infinity_SetArea(self.tabsListName,
		self._layoutLeft,
		self._layoutTop + self.tabsListTopPad,
		self.sidebarWidth,
		self._layoutHeight - self.tabsListTopPad - self.tabsListBottomPad
	)

	EEex_Options_Private_CreateSeparator(self.sidebarMenuName, nil,
		self._layoutLeft + self.sidebarWidth + self.separatorPad, self._layoutTop, self.separatorWidth, self._layoutHeight)

	for _, tab in ipairs(self.tabs) do
		tab.layout:doLayout()
	end
end

function ZJBattleSense_Private_LayoutTabArea:_onTabSelected(index)
	if self.tabs[index] ~= nil then
		self._lastTabIndex = index
	end
	EEex_Utility_CallSuper(ZJBattleSense_Private_LayoutTabArea, "_onTabSelected", self, index)
end

-- Opening the "Battle Sense" tab opens the tab that was open last, (the first one the first time)
function ZJBattleSense_Private_LayoutTabArea:showBeforeLayout()
end

function ZJBattleSense_Private_LayoutTabArea:showAfterLayout()
	Infinity_PushMenu(self.sidebarMenuName)
	local index = self._lastTabIndex
	if self.tabs[index] == nil then index = 1 end
	_G[self.tabsSelectionVarName] = index
	self:_onTabSelected(index)
end

function ZJBattleSense_Private_LayoutTabArea:hide()
	self:closeCurrentTab()
	Infinity_PopMenu(self.sidebarMenuName)
end

-----------
-- Menus --
-----------

function ZJBattleSense_Private_InstallOptionsMenus()

	EEex_Menu_Eval([[
		menu
		{
			name "]] .. ZJBattleSense_Private_OptionsSidebarMenu .. [["
			ignoreEsc
			list
			{
				column
				{
					width 100
					label
					{
						area 0 0 -1 36
						text lua "getUiString(ZJBattleSense_Private_OptionsTabs[rowNumber].label)"
						text style "EEex_Options_Normal"
						text align left center
						text useFontZoom 0
					}
				}

				name "ZJBattleSense_Options_SidebarList"
				action "ZJBattleSense_Private_OptionsTabArea:_onTabSelected(ZJBattleSense_Private_OptionsCurrentTab)"
				actionAlt "ZJBattleSense_Private_OptionsTabArea:_onTabSelected(ZJBattleSense_Private_OptionsCurrentTab)"
				rowheight 36
				scrollbar "GUISCRC"
				scrollbar respectConstraints
				table "ZJBattleSense_Private_OptionsTabs"
				var "ZJBattleSense_Private_OptionsCurrentTab"
			}
		}
	]])

	EEex_Option_Private_InstallTabMenu(ZJBattleSense_Private_OptionsTabMenu)

	for _, tab in ipairs(ZJBattleSense_Private_OptionsTabs) do
		EEex_Option_Private_InstallTabMenu(tab.layout.menuName)
	end
end

-- Also when the UI is reloaded, (before EEex opens its options again if they were open)
EEex_Menu_AddAfterMainFileLoadedListener(ZJBattleSense_Private_InstallOptionsMenus)

-----------
-- Build --
-----------

-- Once every module has added its tab: "Modules" first, the others sorted by name, as EEex sorts its tabs
function ZJBattleSense_Private_BuildOptionsTab()

	local tabs = ZJBattleSense_Private_OptionsTabs
	if #ZJBattleSense_Private_OptionsTabProviders == 0 then return end

	for i, entry in ipairs(ZJBattleSense_Private_OptionsTabProviders) do

		local menuName = ZJBattleSense_Private_OptionsTabMenu .. i
		EEex_Option_Private_InstallTabMenu(menuName)

		local provider = entry.provider
		local displayEntries = type(provider) == "function" and provider() or provider

		table.insert(tabs, {
			["label"] = entry.label,
			["layout"] = EEex_Options_Private_LayoutOptionsPanel.new({
				["menuName"]       = menuName,
				["displayEntries"] = displayEntries,
			}),
		})
	end

	EEex_Utility_AlphanumericSortTable(tabs, function(tab) return getUiString(tab.label) end)
	for i, tab in ipairs(tabs) do
		if tab.label == ZJBattleSense_Private_ModulesTabLabel then
			table.insert(tabs, 1, table.remove(tabs, i))
			break
		end
	end

	ZJBattleSense_Private_OptionsTabArea = ZJBattleSense_Private_LayoutTabArea.new({
		["menuName"]               = ZJBattleSense_Private_OptionsTabMenu,
		["sidebarMenuName"]        = ZJBattleSense_Private_OptionsSidebarMenu,
		["tabs"]                   = tabs,
		["tabsListName"]           = "ZJBattleSense_Options_SidebarList",
		["tabsSelectionVarName"]   = "ZJBattleSense_Private_OptionsCurrentTab",
		["tabsListRowHeight"]      = 36,
		["separatorPad"]           = EEex_Options_Private_SeparatorPad,
		["tabsListTopPad"]         = 5,
		["tabsListBottomPad"]      = 5,
		["tabsListScrollbarWidth"] = 31,
	})

	-- As EEex_Options_AddTab() does
	EEex_Options_Private_Tabs[EEex_Options_Private_TabInsertIndex] = {
		["label"]  = ZJBattleSense_Private_OptionsTabLabel,
		["layout"] = ZJBattleSense_Private_OptionsTabArea,
	}
	EEex_Options_Private_TabInsertIndex = EEex_Options_Private_TabInsertIndex + 1
	EEex_Utility_AlphanumericSortTable(EEex_Options_Private_Tabs, function(tab) return getUiString(tab.label) end)
end

EEex_GameState_AddInitializedListener(ZJBattleSense_Private_BuildOptionsTab)

-- EEex sorts its options tabs by name. Once all tabs are in, EEex makes one last change to the order,
-- (EEex_Options_Private_SpecialSortTabs()); after it, the "Battle Sense" tab is moved behind Bubb's "Module: ..."
-- tabs, (or to the end if there are none).
function ZJBattleSense_Private_SortTabs()

	local tabs = EEex_Options_Private_Tabs
	local ours

	for i = #tabs, 1, -1 do
		if tabs[i].label == ZJBattleSense_Private_OptionsTabLabel then
			ours = table.remove(tabs, i)
			break
		end
	end

	if ours == nil then return end

	local insertAt = #tabs + 1
	for i, tab in ipairs(tabs) do
		local name = getUiString(tab.label)
		if name:sub(1, 8) == "Module: " then
			insertAt = i + 1
		end
	end

	table.insert(tabs, insertAt, ours)
end

if type(EEex_Options_Private_SpecialSortTabs) == "function" and type(EEex_Options_Private_Tabs) == "table" then
	local specialSortTabs = EEex_Options_Private_SpecialSortTabs
	EEex_Options_Private_SpecialSortTabs = function(...)
		specialSortTabs(...)
		EEex_Utility_TryIgnore(ZJBattleSense_Private_SortTabs)
	end
end
