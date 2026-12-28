local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if RunService:IsServer() then
	if not ReplicatedStorage:FindFirstChild("ReliableRedEvent") then
		local reliableRedEvent = Instance.new("RemoteEvent")
		reliableRedEvent.Name = "ReliableRedEvent"
		reliableRedEvent.Parent = ReplicatedStorage
	end

	if not ReplicatedStorage:FindFirstChild("UnreliableRedEvent") then
		local unreliableRedEvent = Instance.new("UnreliableRemoteEvent")
		unreliableRedEvent.Name = "UnreliableRedEvent"
		unreliableRedEvent.Parent = ReplicatedStorage
	end

	require(script.Net).Server.Start()
else
	ReplicatedStorage:WaitForChild("ReliableRedEvent")
	ReplicatedStorage:WaitForChild("UnreliableRedEvent")

	require(script.Net).Client.Start()
end

local SharedEvent = require(script.SharedEvent)

return {
	Event = require(script.Event),
	Function = require(script.Function),
	SharedEvent = SharedEvent.SharedCallEvent,
	SharedSignalEvent = SharedEvent.SharedSignalEvent,
}