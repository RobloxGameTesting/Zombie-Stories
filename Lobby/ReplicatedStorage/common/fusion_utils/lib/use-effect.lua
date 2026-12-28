local fusion = require("./types/fusion")

local function doNothing() end

local function useEffect(scope, callback)
	scope:Observer(scope:Computed(function(use, scope)
		callback(use, scope)
		return {}
	end))
		:onChange(doNothing)
end

return useEffect