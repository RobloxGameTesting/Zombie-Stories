local function cleanupOne(value)
	local typeName = typeof(value)

	if typeName == "Instance" then
		value:Destroy()
	elseif typeName == "RBXScriptConnection" then
		value:Disconnect()
	elseif typeName == "function" then
		value()
	elseif typeName == "table" then
		if typeof(value.destroy) == "function" then
			value:destroy()
		elseif typeof(value.Destroy) == "function" then
			value:Destroy()
		elseif value[1] ~= nil then
			for _, value2 in ipairs(value) do
				cleanupOne(value2)
			end
		end
	end
end

local function cleanup(...)
	for i = 1, select("#", ...) do
		cleanupOne(select(i, ...))
	end
end

return cleanup