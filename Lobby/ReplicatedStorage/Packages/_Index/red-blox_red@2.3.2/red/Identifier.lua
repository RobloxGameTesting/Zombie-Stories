local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Future = require(script.Parent.Parent.Future)

local ReliableRedEvent = ReplicatedStorage:WaitForChild("ReliableRedEvent")
local Identifier = {}

local count = 0
local count2 = 0

local function UInt(count: number) -- 1 equivalent call inferred from this helper
	return string.pack(`I{math.ceil(math.log(count + 1, 2) / 8)}`, count)
end

function Identifier.Shared(p: string)
	return Future.new(function(attributeName: string)
		if RunService:IsServer() then
			if ReliableRedEvent:GetAttribute(attributeName) then
				return ReliableRedEvent:GetAttribute(attributeName)
			end
			count += 1
			local uInt = UInt(count) -- inferred equivalent call

			ReliableRedEvent:SetAttribute(attributeName, uInt)

			return uInt
		end

		local thread = task.delay(5, function()
			warn(`Yielded while initializing identifier: {attributeName}. It may not exist on the server!`)
		end)

		while not ReliableRedEvent:GetAttribute(attributeName) do
			ReliableRedEvent.AttributeChanged:Wait()
		end

		task.cancel(thread)

		return ReliableRedEvent:GetAttribute(attributeName)
	end, p)
end

function Identifier.Exists(attributeName: string): boolean
	return RunService:IsServer() and ReliableRedEvent:GetAttribute(attributeName) ~= nil
end

function Identifier.Unique()
	count2 += 1

	if count2 == 65535 then
		count2 = 0
	end

	return UInt(count2)
end

return Identifier