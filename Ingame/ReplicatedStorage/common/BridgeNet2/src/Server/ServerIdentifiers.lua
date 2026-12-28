local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Constants = require("../Constants")
local Types = require("../Types")
local Output = require("../Utilities/Output")

local ServerIdentifiers = {}

local count = 0
local dict = {}
local attributeNames = {}
local identifierStorage

function ServerIdentifiers.start()
	identifierStorage = Instance.new("Folder")
	identifierStorage.Name = "identifierStorage"
	identifierStorage.Parent = ReplicatedStorage

	ServerIdentifiers.ref("NIL_VALUE")
	ServerIdentifiers.ref("REQUEST")
end

function ServerIdentifiers.ref(attributeName: string)
	if RunService:IsStudio() then
		dict[attributeName] = attributeName
		attributeNames[attributeName] = attributeName
		return attributeName
	end

	if dict[attributeName] ~= nil then
		return dict[attributeName]
	end

	Output.fatalAssert(
		count <= Constants.IDENTIFIER_CAP,
		`cannot create any more identifiers - over {Constants.IDENTIFIER_CAP_STRING} cap.`
	)
	Output.silent(`creating identifier: {attributeName}, identifier count: {count + 1}`)

	local v = if count <= 255 then string.pack("B", count) else string.pack("H", count)

	count += 1
	identifierStorage:SetAttribute(attributeName, v)

	dict[attributeName] = v
	attributeNames[v] = attributeName

	return v
end

function ServerIdentifiers.deser(value)
	Output.fatalAssert(
		typeof(value) == "string",
		string.format("Deserialize takes string, got %*", typeof(value))
	)
	return attributeNames[value]
end

function ServerIdentifiers.ser(value)
	Output.fatalAssert(
		typeof(value) == "string",
		string.format("Serialize takes string, got %*", typeof(value))
	)
	return dict[value]
end

return ServerIdentifiers