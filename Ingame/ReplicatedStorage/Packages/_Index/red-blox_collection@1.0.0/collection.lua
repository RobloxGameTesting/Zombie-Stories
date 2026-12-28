local CollectionService = game:GetService("CollectionService")

local Spawn = require(script.Parent.Spawn)

return function(tag: string, callback)
	local valuesByKey = {}

	for _, instance in CollectionService:GetTagged(tag) do
		Spawn(function()
			valuesByKey[instance] = callback(instance)
		end)
	end

	local connection = CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		valuesByKey[instance] = callback(instance)
	end)

	local connection2 = CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance)
		local value = valuesByKey[instance]

		if value then
			valuesByKey[instance] = nil
			value()
		end
	end)

	return function()
		connection:Disconnect()
		connection2:Disconnect()

		for _, value in valuesByKey do
			Spawn(value)
		end
	end
end