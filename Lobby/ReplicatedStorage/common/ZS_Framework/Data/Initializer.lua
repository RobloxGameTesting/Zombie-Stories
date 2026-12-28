local ReplicatedStorage = game:GetService("ReplicatedStorage")

local peek = require(ReplicatedStorage.Packages.Fusion).peek

local zap = require("@game/ReplicatedStorage/common/zap")
local PlayerDatabase = require("./PlayerDatabase")

local Scope = PlayerDatabase.Scope

local dict = {}
local function deepCopy(items)
	local result = {}
	for k, item in pairs(items) do
		if type(item) == "table" then
			if typeof(k) == "string" and (k:match("Table") or dict[k]) then
				result[k] = Scope:Value(deepCopy(item))
			else
				result[k] = deepCopy(item)
			end
		else
			result[k] = Scope:Value(item)
		end
	end
	return result
end

zap.InitUser.On(function(data)
	print(data.Data, data.State)
	PlayerDatabase.Data = deepCopy(data.Data)
	PlayerDatabase.State = deepCopy(data.State)
	PlayerDatabase.Game = deepCopy(data.Game)

	require("./Replicater")
	PlayerDatabase.Loaded:set(true)
end)

return {}