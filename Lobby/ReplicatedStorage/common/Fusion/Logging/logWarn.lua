local parent = script.Parent.Parent
local messages = require(parent.Logging.messages)

local function logWarn(key, ...)
	local message

	if messages[key] == nil then
		key = "unknownMessage"
	end
	message = messages[key]

	warn(string.format("[Fusion] " .. message .. "\n(ID: " .. key .. ")", ...))
end

return logWarn