local Package = script.Parent.Parent
local Types = require(Package.Types)
local messages = require(Package.Logging.messages)

local function logError(key: string, err, ...)
	local message

	if messages[key] == nil then
		key = "unknownMessage"
	end
	message = messages[key]

	local text
	if err == nil then
		text = string.format("[Fusion] " .. message .. "\n(ID: " .. key .. ")", ...)
	else
		text = string.format(
			"[Fusion] " .. message:gsub("ERROR_MESSAGE", err.message) .. "\n(ID: " .. key
				.. ")\n---- Stack trace ----\n" .. err.trace,
			...
		)
	end

	error(text:gsub("\n", "\n    "), 0)
end

return logError