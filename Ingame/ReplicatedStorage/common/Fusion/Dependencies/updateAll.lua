local parent = script.Parent.Parent
local PubTypes = require(parent.PubTypes)

local function updateAll(p)
	local dict = {}
	local set = {}
	local dict2 = {}
	local i = 0
	local i2 = 1

	for k in p.dependentSet do
		i += 1
		dict2[i] = k
		set[k] = true
	end

	while i >= i2 do
		local entry = dict2[i2]
		local entry2 = dict[entry]
		dict[entry] = if entry2 == nil then 1 else entry2 + 1
		if entry.dependentSet ~= nil then
			for k in entry.dependentSet do
				i += 1
				dict2[i] = k
			end
		end
		i2 += 1
	end

	local i3 = 1
	while i >= i3 do
		local entry = dict2[i3]
		local v = dict[entry] - 1
		dict[entry] = v
		if v == 0 and set[entry] and entry:update() and entry.dependentSet ~= nil then
			for k in entry.dependentSet do
				set[k] = true
			end
		end
		i3 += 1
	end
end

return updateAll