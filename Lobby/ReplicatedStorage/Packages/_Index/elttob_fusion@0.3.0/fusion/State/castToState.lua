-- 2 of 2 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)

local function castToState(target)
	if typeof(target) == "table" and target.type == "State" then
		return target
	end
	return nil
end

return castToState