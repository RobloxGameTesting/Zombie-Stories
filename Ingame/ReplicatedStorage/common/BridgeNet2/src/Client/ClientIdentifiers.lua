local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Types = require("../Types")
local Output = require("../Utilities/Output")

local identifierStorage
local keys = {}
local dict = {}
local dict2 = {}

local ClientIdentifiers = {}

function ClientIdentifiers.start()
	identifierStorage = ReplicatedStorage:WaitForChild("identifierStorage")

	for k, attribute in identifierStorage:GetAttributes() do
		keys[k] = attribute
		dict[attribute] = k
	end

	identifierStorage.AttributeChanged:Connect(function(attribute: string)
		local attribute2 = identifierStorage:GetAttribute(attribute)

		if attribute2 then
			local entry = dict2[attribute]
			if entry then
				for callback in entry do
					task.spawn(callback, attribute2)
				end

				dict2[attribute] = nil
			end

			keys[attribute] = attribute2
			dict[attribute2] = attribute
		else
			local key = keys[attribute]
			keys[attribute] = nil
			dict[key] = nil
		end
	end)

	ClientIdentifiers.ref("NIL_VALUE")
end

function ClientIdentifiers.ref(key: string, value: number?)
	Output.typecheck("string", "ReferenceIdentifier", "identifierName", key)

	if RunService:IsStudio() then
		keys[key] = key
		dict[key] = key
		return key
	end

	if value ~= nil then
		Output.typecheck("number", "ReferenceIdentifier", "maxWaitTime", value)
	end
	local duration = value or 1

	local key2 = keys[key]
	if key2 then
		return key2
	end

	local thread = coroutine.running()

	local v = dict2[key]
	if v then
		v[thread] = true
	else
		v = { [thread] = true }
		dict2[key] = v
	end

	local thread2 = task.delay(duration, function()
		v[thread] = nil

		task.spawn(thread, nil)
	end)

	local result = coroutine.yield()

	if result == nil then
		Output.fatal(
			`reached max wait time for identifier {key}, broke yield. Did you forget to implement it on the server?`
		)
	else
		task.cancel(thread2)
	end

	return result
end

function ClientIdentifiers.deser(value)
	Output.fatalAssert(
		typeof(value) == "string",
		string.format("Deserialize takes string, got %*", typeof(value))
	)
	return dict[value]
end

function ClientIdentifiers.ser(value)
	Output.fatalAssert(
		typeof(value) == "string",
		string.format("Serialize takes string, got %*", typeof(value))
	)
	return keys[value]
end

return ClientIdentifiers