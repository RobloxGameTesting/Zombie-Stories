-- 4 of 4 functions are the same as in streamable 1.2.4 (Sleitnick/RbxUtil, MIT) and take their names from there

local Trove = require(script.Parent.Parent.Trove)
local _Streamable = require(script.Parent.Streamable)

local StreamableUtil = {}

function StreamableUtil.Compound(streamables, handler)
	local compoundTrove = Trove.new()
	local observeAllTrove = Trove.new()
	local allAvailable = false
	local function Check() -- 1 equivalent call inferred from this helper
		if allAvailable then
			return
		end
		for _, streamable in pairs(streamables) do
			if not streamable.Instance then
				return
			end
		end
		allAvailable = true
		handler(streamables, observeAllTrove)
	end
	local function Cleanup()
		if not allAvailable then
			return
		end
		allAvailable = false
		observeAllTrove:Clean()
	end
	for _, streamable in pairs(streamables) do
		compoundTrove:Add(streamable:Observe(function(_, object)
			Check() -- inferred equivalent call
			object:Add(Cleanup)
		end))
	end
	compoundTrove:Add(Cleanup)
	return compoundTrove
end

return StreamableUtil