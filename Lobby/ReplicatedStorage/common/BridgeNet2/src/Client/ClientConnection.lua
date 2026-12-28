local ClientProcess = require("./ClientProcess")

local class = {}

local class2 = { __index = class }

function class2:__tostring(): string
	return "ClientConnection"
end

function class:Disconnect()
	self.Connected = nil

	self._disconnectCallback()

	table.clear(self)
	setmetatable(self, nil)
end

return function(a, b)
	local self = setmetatable({
		Connected = true,

		_disconnectCallback = function() end,
	}, class2)

	self._disconnectCallback = ClientProcess.connect(a, b)

	return self
end