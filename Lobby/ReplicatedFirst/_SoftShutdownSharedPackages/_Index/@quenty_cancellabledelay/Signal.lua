local HttpService = game:GetService("HttpService")

local Signal = {}
Signal.__index = Signal
Signal.ClassName = "Signal"

function Signal.isSignal(value): boolean
	return type(value) == "table" and getmetatable(value) == Signal
end

function Signal.new()
	local self = setmetatable({}, Signal)

	self._bindableEvent = Instance.new("BindableEvent")
	self._argMap = {}
	self._source = ""

	self._bindableEvent.Event:Connect(function(key)
		self._argMap[key] = nil

		if not self._bindableEvent and not next(self._argMap) then
			self._argMap = nil
		end
	end)

	return self
end

function Signal:Fire(...)
	if not self._bindableEvent then
		warn(("Signal is already destroyed. %s"):format(self._source))
		return
	end

	local args = table.pack(...)

	local guid = HttpService:GenerateGUID(false)
	self._argMap[guid] = args

	self._bindableEvent:Fire(guid)
end

function Signal:Connect(callback)
	if type(callback) ~= "function" then
		error(("connect(%s)"):format(typeof(callback)), 2)
	end

	return self._bindableEvent.Event:Connect(function(key)
		local arg = self._argMap[key]
		if arg then
			callback(table.unpack(arg, 1, arg.n))
		else
			error("Missing arg data, probably due to reentrance.")
		end
	end)
end

function Signal:Wait()
	local key = self._bindableEvent.Event:Wait()
	local arg = self._argMap[key]
	if arg then
		return table.unpack(arg, 1, arg.n)
	end
	error("Missing arg data, probably due to reentrance.")
	return nil
end

function Signal:Destroy()
	if self._bindableEvent then
		self._bindableEvent:Destroy()
		self._bindableEvent = nil
	end

	setmetatable(self, nil)
end

return Signal