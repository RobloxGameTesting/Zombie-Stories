local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ReliableRedEvent = ReplicatedStorage:WaitForChild("ReliableRedEvent")
local UnreliableRedEvent = ReplicatedStorage:WaitForChild("UnreliableRedEvent")

local listeners = {}
local threads = {}

local state = {
	Reliable = {},
	Call = {},
}

local function SendReliableEvent(key: string, p)
	if not state.Reliable[key] then
		state.Reliable[key] = {}
	end

	table.insert(state.Reliable[key], p)
end

local function SendUnreliableEvent(id: string, p)
	UnreliableRedEvent:FireServer(id, p)
end

local function SetListener(key: string, listener)
	listeners[key] = listener
end

local function CallAsync(key: string, list)
	if not state.Call[key] then
		state.Call[key] = {}
	end

	table.insert(state.Call[key], list)
	threads[list[1]] = coroutine.running()

	return coroutine.yield()
end

local function Start()
	ReliableRedEvent.OnClientEvent:Connect(function(a, b)
		if a then
			for k, value in a do
				local listener = listeners[k]

				if listener then
					for _, v in value do
						listener(v)
					end
				end
			end
		end

		if b then
			for k, v in b do
				local thread = threads[k]

				if thread then
					threads[k] = nil
					coroutine.resume(thread, v)
				end
			end
		end
	end)

	UnreliableRedEvent.OnClientEvent:Connect(function(key, p)
		local listener = listeners[key]

		if listener then
			listener(p)
		end
	end)

	RunService.Heartbeat:Connect(function()
		if next(state.Reliable) or next(state.Call) then
			ReliableRedEvent:FireServer(state.Reliable, state.Call)

			state.Reliable = {}
			state.Call = {}
		end
	end)
end

return {
	SendReliableEvent = SendReliableEvent,
	SendUnreliableEvent = SendUnreliableEvent,
	SetListener = SetListener,
	CallAsync = CallAsync,
	Start = Start,
}