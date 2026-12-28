local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerDatabase = require("./PlayerDatabase")
local zap = require("@game/ReplicatedStorage/common/zap")

local peek = require(ReplicatedStorage.Packages.Fusion).peek

local Replicater = {}

function Replicater.SplitPath(path: string)
	local result = {}
	for match in string.gmatch(path, "[^.]+") do
		table.insert(result, match)
	end
	return result
end

local function findPosition(path: string)
	path = path:gsub("Public.", "")
	path = path:gsub("Profile.", "")

	if PlayerDatabase == nil then
		return nil
	end

	local result = Replicater.SplitPath(path)
	local v = PlayerDatabase

	for _, item in ipairs(result) do
		if v == nil then
			return nil
		end

		v = v[item]
	end

	return v
end

zap.UpdateValue.On(function(player)
	local path = player.path
	local value = player.value

	local position = findPosition(path)

	if not position then
		return
	end

	if position.type == "State" then
		position:set(value)
	end
end)

zap.RemoveIndex.On(function(player)
	local path = player.path
	local index = player.index

	local position = findPosition(path)

	if not position then
		return
	end

	if position.type == "State" then
		local currentPosition = peek(position)
		table.remove(currentPosition, index)
		position:set(currentPosition)
	else
		table.remove(position, index)
	end
end)

zap.InsertIndex.On(function(data)
	local path = data.path
	local index = data.index
	local value = data.value

	local position = findPosition(path)

	if not position then
		return
	end

	if position.type == "State" then
		local currentPosition = peek(position)
		table.insert(currentPosition, index, value)
		position:set(currentPosition)
	else
		table.insert(position, index, value)
	end
end)

zap.InsertKey.On(function(data)
	local path = data.path
	local key = data.key
	local value = data.value

	local position = findPosition(path)

	if not position then
		return
	end

	if position.type == "State" then
		local currentPosition = peek(position)
		currentPosition[key] = value
		position:set(currentPosition)
	else
		position[key] = value
	end
end)

zap.RemoveKey.On(function(player)
	local path = player.path
	local key = player.key

	local position = findPosition(path)

	if not position then
		return
	end

	if position.type == "State" then
		local currentPosition = peek(position)
		currentPosition[key] = nil
		position:set(currentPosition)
	else
		position[key] = nil
	end
end)

return Replicater