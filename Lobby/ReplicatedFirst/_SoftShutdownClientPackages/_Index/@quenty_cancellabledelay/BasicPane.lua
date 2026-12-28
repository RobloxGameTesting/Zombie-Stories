local loaded = require(script.Parent.loader).load(script)

local Signal = loaded("Signal")
local Maid = loaded("Maid")

local BasicPane = {}
BasicPane.__index = BasicPane
BasicPane.ClassName = "BasicPane"

function BasicPane:isBasicPane()
	return type(self) == "table"
		and Maid.isMaid(self._maid)
		and Signal.isSignal(self.VisibleChanged)
		and type(self.SetVisible) == "function"
		and type(self.IsVisible) == "function"
		and type(self.Show) == "function"
		and type(self.Hide) == "function"
		and type(self.Toggle) == "function"
		and type(self.Destroy) == "function"
end

function BasicPane.new(gui)
	local self = setmetatable({}, BasicPane)

	self._maid = Maid.new()
	self.Maid = self._maid

	self._visible = false

	self.VisibleChanged = Signal.new()
	self._maid:GiveTask(self.VisibleChanged)

	if gui then
		self._gui = gui
		self.Gui = gui
		self._maid:GiveTask(gui)
	end

	return self
end

function BasicPane:SetVisible(isVisible, p)
	assert(type(isVisible) == "boolean", "Bad isVisible")

	if self._visible ~= isVisible then
		self._visible = isVisible

		local maid = Maid.new()
		self._maid._paneVisibleMaid = maid
		self.VisibleChanged:Fire(self._visible, p, maid)
	end
end

function BasicPane:Show(p)
	self:SetVisible(true, p)
end

function BasicPane:Hide(p)
	self:SetVisible(false, p)
end

function BasicPane:Toggle(p)
	self:SetVisible(not self._visible, p)
end

function BasicPane:IsVisible()
	return self._visible
end

function BasicPane:Destroy()
	self._maid:DoCleaning()
	self._maid = nil
	setmetatable(self, nil)
end

return BasicPane