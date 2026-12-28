local function needsDestruction(instance): boolean
	return typeof(instance) == "Instance"
end

return needsDestruction