local CollectionService = game:GetService("CollectionService")

local fusion = require("./types/fusion")
local lockvalue = require(script.Parent.utils["lock-value"])
local useeventlistener = require(script.Parent["use-event-listener"])

local function useTagged(scope, tag: string)
	local peek = scope.peek
	local state = scope:Value(CollectionService:GetTagged(tag))

	useeventlistener(scope, CollectionService:GetInstanceAddedSignal(tag), function(p)
		local clone = table.clone(peek(state))
		table.insert(clone, p)
		state:set(clone)
	end)

	useeventlistener(scope, CollectionService:GetInstanceRemovedSignal(tag), function(p)
		local clone = table.clone(peek(state))
		local index = table.find(clone, p)
		if index then
			table.remove(clone, index)
		end
		state:set(clone)
	end)

	return lockvalue(state)
end

return useTagged