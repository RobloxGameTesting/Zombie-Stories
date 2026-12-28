local loaded = require(script.Parent.loader).load(script)

local RxInstanceUtils = loaded("RxInstanceUtils")
local RxBrioUtils = loaded("RxBrioUtils")

local RxValueBaseUtils = {}

function RxValueBaseUtils.observe(p, p2, p3)
	warn("[RxValueBaseUtils.observe] - Deprecated since 4.0.0. Use RxValueBaseUtils.observeBrio")

	return RxInstanceUtils.observeLastNamedChildBrio(p, p2, p3)
		:Pipe({
			RxBrioUtils.switchMap(function(p)
				return RxValueBaseUtils.observeValue(p)
			end),
		})
end

function RxValueBaseUtils.observeBrio(p, p2, p3)
	return RxInstanceUtils.observeLastNamedChildBrio(p, p2, p3)
		:Pipe({
			RxBrioUtils.switchMapBrio(function(p)
				return RxValueBaseUtils.observeValue(p)
			end),
		})
end

function RxValueBaseUtils.observeValue(value)
	return RxInstanceUtils.observeProperty(value, "Value")
end

return RxValueBaseUtils