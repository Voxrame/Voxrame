local ipairs, pairs, table_concat, tonumber
    = ipairs, pairs, table.concat, tonumber

local Tab = require('base_classes.Form.Element.Tab')


--- @class base_classes.Form.Mixin.WithTabs: base_classes.Form.Mixin
--- @field public register_tab fun(name:string, tab_class:base_classes.Form.Element.Tab)
local WithTabs = {
	--- Maps tab names to their 1-based positions in `tabs`, e.g. `tab.MAIN = 1`.
	--- @static
	--- @protected
	--- @type table<string,number>
	tab             = nil, --- @diagnostic disable-line: assign-type-mismatch

	--- Tab classes instantiated in registration order for each new form.
	--- @static
	--- @protected
	--- @type base_classes.Form.Element.Tab[]
	registered_tabs = nil, --- @diagnostic disable-line: assign-type-mismatch

	--- Tab instances in display order, including those added dynamically via `add_tab()`.
	--- @protected
	--- @type base_classes.Form.Element.Tab[]
	tabs            = nil, --- @diagnostic disable-line: assign-type-mismatch

	--- Index of the tab that supplies the form content and handles input.
	--- @protected
	--- @type number
	current_tab     = nil, --- @diagnostic disable-line: assign-type-mismatch
}

--- @protected
--- @param tab_number number? one of self.tab.<CONST>'ants.
function WithTabs:switch_tab(tab_number)
	self.current_tab = tab_number
	self:open()
end

--- @public
--- @param tab base_classes.Form.Element.Tab
--- @return self
function WithTabs:add_tab(tab)
	tab = (tab.form ~= nil) and tab or Tab:new(self, tab)
	self.tabs[#self.tabs+1] = tab

	return self
end

--- @protected
--- @return string
function WithTabs:get_spec_head()
	return 'size[8,9]'
end

--- @protected
--- @param tab_number number? one of self.tab.<CONST>'ants. Default: `self.current_tab`
function WithTabs:get_tab_spec(tab_number)
	tab_number = tab_number or self.current_tab or 1

	local tab = self.tabs[tab_number]

	return tab and tab:get_spec() or ''
end

--- @protected
--- @return string
function WithTabs:get_spec()
	local tabs_titles = {}
	for _, tab in ipairs(self.tabs) do
		tabs_titles[#tabs_titles+1] = tab.title
	end

	local formspec = self:get_spec_head() ..
		'tabheader[0,0;current_tab;' .. table_concat(tabs_titles, ',') .. ';'.. (self.current_tab or 1) ..']'
	formspec = formspec .. self:get_tab_spec()

	return formspec
end

--- @param fields table
--- @return nil|boolean return `true` for stop propagation of handling
function WithTabs:handle(fields)
	local tab = self.tabs[self.current_tab]
	 --- @diagnostic disable-next-line: access-invisible (friendly class)
	local has_handle = tab and tab.handle and type(tab.handle) == 'function'
	if has_handle then
		--- @cast tab base_classes.Form.Element.Tab
		--- @diagnostic disable-next-line: need-check-nil
		return tab:handle(fields) --- @diagnostic disable-line: access-invisible (friendly class)
	end
end

--- @static
--- @param class base_classes.Form.Base|base_classes.Form.Mixin.WithTabs
--- @param tabs_numbers table<string,number>?
function WithTabs.mix_to(class, tabs_numbers)
	class.tab         = class.tab or tabs_numbers or {} -- constants `[TAB_NAME] = number`
	class.tabs        = class.tabs or {}
	class.current_tab = table.is_empty(class.tabs) and 0 or 1
	class.registered_tabs = {}

	--- Registered tabs are created before instantiate(), where add_tab() can append instance-specific tabs.
	--- @static
	--- @param name string Unique key in form.tab
	--- @param tab_class base_classes.Form.Element.Tab
	function class.register_tab(name, tab_class)
		assert(type(name) == 'string' and name ~= '', 'Expected a tab name')
		assert(not class.tab[name], 'Tab already registered: ' .. name)
		assert(
			type(tab_class) == 'table'
				and type(tab_class.new) == 'function'
				and type(tab_class.get_spec) == 'function',
			'Expected a tab class'
		)

		local index = #class.tabs + #class.registered_tabs + 1
		for key, number in pairs(class.tab) do
			assert(number ~= index, 'Tab index already reserved by ' .. key)
		end

		class.registered_tabs[#class.registered_tabs + 1] = tab_class
		class.tab[name] = index
	end

	--- @generic FormWithTabs: base_classes.Form.Mixin.WithTabs
	--- @param self FormWithTabs
	class.on_instance(function(self, _, _)
		self.current_tab = 1
		self.tabs = table.copy(self.tabs or class.tabs)
		for _, tab_class in ipairs(class.registered_tabs) do
			self:add_tab(tab_class:new(self))
		end
	end)
	--- @generic FormWithTabs: base_classes.Form.Mixin.WithTabs
	--- @param self   FormWithTabs
	--- @param _      Player
	--- @param fields table|{current_tab:number}
	class.on_handle(function(self, _, fields)
		if fields.current_tab then
			self:switch_tab(tonumber(fields.current_tab))

			return true -- stop handling propagation
		end
	end)
end


return WithTabs
