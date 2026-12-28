local MenuModule = {}
MenuModule.__index = MenuModule
local dict = {}

local dict2 = {}

function MenuModule.new(ui, closeWithParent, zone, isOpen)
	local self = {
		SubMenus = {},
		CloseWithParent = closeWithParent or false,
		UI = ui,
		IsOpen = isOpen,
	}
	setmetatable(self, MenuModule)

	if zone then
		self:SetZone(zone)
	end

	return self
end

function MenuModule.closeByZone(key)
	if dict[key] then
		for _, v in pairs(dict[key]) do
			if v.IsOpen then
				v.IsOpen = false
				v:Close()
			end
		end
	end
	if dict2[key] then
		for _, guiObject in pairs(dict2[key]) do
			guiObject.Visible = false
		end
	end
end

function MenuModule.hideWhenZoneClosed(p, key)
	if not dict2[key] then
		dict2[key] = {}
	end
	table.insert(dict2[key], p)
end

function MenuModule:SetOpenFunction(openFunction)
	self.OpenFunction = openFunction
end

function MenuModule:SetCloseFunction(closeFunction)
	self.CloseFunction = closeFunction
end

function MenuModule:Open()
	if self.OpenFunction then
		self.IsOpen = true
		self.OpenFunction()
	end
end

function MenuModule:Close()
	if self.CloseFunction then
		self.IsOpen = false
		self.CloseFunction()
	end
	for _, v in pairs(self.SubMenus) do
		if v.CloseWithParent then
			self.IsOpen = false
			v:Close()
		end
	end
end

function MenuModule:AddSubMenu(p)
	table.insert(self.SubMenus, p)
end

function MenuModule:SetZone(zone)
	self.Zone = zone
	if not dict[zone] then dict[zone] = {} end
	table.insert(dict[zone], self)
end

function MenuModule:SetUI(ui)
	self.UI = ui
end

function MenuModule:GetUI()
	return self.UI
end

return MenuModule