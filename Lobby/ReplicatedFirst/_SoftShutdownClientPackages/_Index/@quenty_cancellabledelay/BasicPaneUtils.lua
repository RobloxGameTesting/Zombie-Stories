local loaded = require(script.Parent.loader).load(script)

local Observable = loaded("Observable")
local Maid = loaded("Maid")
local Rx = loaded("Rx")
local BasicPane = loaded("BasicPane")

local BasicPaneUtils = {}

function BasicPaneUtils.observeVisible(basicPane)
	assert(BasicPane.isBasicPane(basicPane), "Bad BasicPane")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		maid:GiveTask(basicPane.VisibleChanged:Connect(function(p)
			resolve:Fire(p)
		end))
		resolve:Fire(basicPane:IsVisible())

		return maid
	end)
end

function BasicPaneUtils.observePercentVisible(basicPane)
	assert(BasicPane.isBasicPane(basicPane), "Bad BasicPane")

	return BasicPaneUtils.observeVisible(basicPane):Pipe({
		Rx.map(function(value)
			return if value then 1 else 0
		end),
		Rx.startWith({ 0 }),
	})
end

BasicPaneUtils.toTransparency = Rx.map(function(value)
	return 1 - value
end)

function BasicPaneUtils.observeShow(basicPane)
	return BasicPaneUtils.observeVisible(basicPane):Pipe({
		Rx.where(function(p)
			return p
		end),
	})
end

return BasicPaneUtils