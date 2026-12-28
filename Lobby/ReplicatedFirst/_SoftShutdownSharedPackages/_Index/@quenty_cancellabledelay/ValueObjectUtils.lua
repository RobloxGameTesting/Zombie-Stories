local loaded = require(script.Parent.loader).load(script)

local Maid = loaded("Maid")
local Brio = loaded("Brio")
local Observable = loaded("Observable")
local ValueObject = loaded("ValueObject")

local ValueObjectUtils = {}

function ValueObjectUtils.syncValue(p, p2)
	local maid = Maid.new()
	p2.Value = p.Value

	maid:GiveTask(p.Changed:Connect(function()
		p2.Value = p.Value
	end))

	return maid
end

function ValueObjectUtils.observeValue(valueObject)
	assert(ValueObject.isValueObject(valueObject), "Bad valueObject")

	return Observable.new(function(resolve)
		if not valueObject.Destroy then
			warn("[ValueObjectUtils.observeValue] - Connecting to dead ValueObject")

			resolve:Complete()
			return
		end

		local maid = Maid.new()

		maid:GiveTask(valueObject.Changed:Connect(function()
			resolve:Fire(valueObject.Value)
		end))

		resolve:Fire(valueObject.Value)

		return maid
	end)
end

function ValueObjectUtils.observeValueBrio(valueObject)
	assert(valueObject, "Bad valueObject")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		local function refire() -- 1 equivalent call inferred from this helper
			local brio = Brio.new(valueObject.Value)
			maid._lastBrio = brio
			resolve:Fire(brio)
		end

		maid:GiveTask(valueObject.Changed:Connect(refire))
		refire() -- inferred equivalent call

		return maid
	end)
end

return ValueObjectUtils