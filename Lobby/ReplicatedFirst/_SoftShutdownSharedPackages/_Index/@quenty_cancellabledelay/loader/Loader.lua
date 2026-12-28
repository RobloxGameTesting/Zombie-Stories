local Loader = {}
Loader.ClassName = "Loader"
Loader.__index = Loader

function Loader.new(Script)
	return setmetatable({ _script = Script }, Loader)
end

local function waitForValue(objectValue)
	local value = objectValue.Value
	if value then
		return value
	end

	return objectValue.Changed:Wait()
end

function Loader:__call(moduleScript)
	if type(moduleScript) == "string" then
		local objectValue = self._script.Parent[moduleScript]
		if objectValue:IsA("ObjectValue") then
			return require(waitForValue(objectValue))
		end
		return require(objectValue)
	end

	return require(moduleScript)
end

function Loader:__index(key)
	if type(key) == "string" then
		local objectValue = self._script.Parent[key]
		if objectValue:IsA("ObjectValue") then
			return require(waitForValue(objectValue))
		end
		return require(objectValue)
	end

	return require(key)
end

return Loader