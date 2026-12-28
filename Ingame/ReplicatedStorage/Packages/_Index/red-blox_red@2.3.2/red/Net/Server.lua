local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Guard = require(script.Parent.Parent.Parent.Guard)

local ReliableRedEvent = ReplicatedStorage:WaitForChild("ReliableRedEvent")
local UnreliableRedEvent = ReplicatedStorage:WaitForChild("UnreliableRedEvent")

local fn = Guard.Check(Guard.Map(Guard.String, Guard.List(Guard.Any)))
local fn2 = Guard.Check(Guard.Map(Guard.String, Guard.List(Guard.Any)))

local listeners = {}

local valuesByKey = {}

local function SendReliableEvent(key, key2: string, p)
	if not valuesByKey[key] then
		valuesByKey[key] = {
			Reliable = {},
			CallReturn = {},
		}
	end

	if not valuesByKey[key].Reliable[key2] then
		valuesByKey[key].Reliable[key2] = {}
	end

	table.insert(valuesByKey[key].Reliable[key2], p)
end

local function SendUnreliableEvent(player, p: string, data)
	UnreliableRedEvent:FireClient(player, p, data)
end

local function SetListener(key: string, listener)
	listeners[key] = listener
end

local function SendCallReturn(player, key: string, p)
	if not valuesByKey[player] then
		valuesByKey[player] = {
			Reliable = {},
			CallReturn = {},
		}
	end

	valuesByKey[player].CallReturn[key] = p
end

local function Start()
	ReliableRedEvent.OnServerEvent:Connect(function(player, p, p2)
		local success, result = fn(p)

		if success then
			for k, v in result do
				local listener = listeners[k]

				if listener then
					for _, v2 in v do
						listener(player, v2)
					end
				end
			end
		end

		local success2, result2 = fn2(p2)

		if success2 then
			for k, v in result2 do
				local listener = listeners[k]

				if listener then
					for _, v2 in v do
						listener(player, v2)
					end
				else
					for _, v2 in v do
						local entry = v2[1]

						SendCallReturn(player, entry, { false, "Event has no listener." })
					end
				end
			end
		end
	end)

	UnreliableRedEvent.OnServerEvent:Connect(function(player, value, p)
		if type(value) == "string" and type(p) == "table" then
			local listener = listeners[value]

			if listener then
				listener(player, p)
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		for player, value in valuesByKey do
			if next(value.Reliable) or next(value.CallReturn) then
				ReliableRedEvent:FireClient(player, value.Reliable, value.CallReturn)
			end

			valuesByKey[player] = nil
		end
	end)
end

return {
	SendReliableEvent = SendReliableEvent,
	SendUnreliableEvent = SendUnreliableEvent,
	SetListener = SetListener,
	SendCallReturn = SendCallReturn,
	Start = Start,
}