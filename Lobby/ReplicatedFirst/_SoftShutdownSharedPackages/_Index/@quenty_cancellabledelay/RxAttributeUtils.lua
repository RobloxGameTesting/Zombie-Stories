local loaded = require(script.Parent.loader).load(script)

local Observable = loaded("Observable")
local Maid = loaded("Maid")

local RxAttributeUtils = {}

function RxAttributeUtils.observeAttribute(instance, attributeName, value)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(attributeName) == "string", "Bad attributeName")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		local function update() -- 1 equivalent call inferred from this helper
			local attribute = instance:GetAttribute(attributeName)
			if attribute == nil then
				resolve:Fire(value)
			else
				resolve:Fire(attribute)
			end
		end

		maid:GiveTask(instance:GetAttributeChangedSignal(attributeName):Connect(update))
		update() -- inferred equivalent call

		return maid
	end)
end

return RxAttributeUtils