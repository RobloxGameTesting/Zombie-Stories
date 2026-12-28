local Values = workspace:FindFirstChild("Values")
if
	workspace:GetAttribute("PlaceType") == "Tutorial"
	or Values and Values:FindFirstChild("IsLobby") and Values.IsLobby.Value
then
	return function() end
end

local common = game.ReplicatedStorage.common
local Util = require("../Shared/Util")
local redEvents = game.ReplicatedStorage.common.RedEvents
local playerSet = {}
local v = {}

local StateListEvent = require(redEvents.Story.StateListEvent)

if game:GetService("RunService"):IsServer() then
	local function isStoryDataModule(moduleScript): boolean -- 1 equivalent call inferred from this helper
		if moduleScript.Name ~= "StoryData" or not moduleScript:IsA("ModuleScript") then
			return false
		end
		local parent = moduleScript.Parent
		return parent == game.ServerStorage
			or parent ~= nil and parent.Name == "chapter" and parent.Parent == game.ServerStorage
	end

	local chapter = game.ServerStorage:FindFirstChild("chapter")
	local moduleScript = chapter and chapter:FindFirstChild("StoryData")
		or game.ServerStorage:FindFirstChild("StoryData")

	if moduleScript and not moduleScript:IsA("ModuleScript") then
		moduleScript = nil
	end

	local function updateStateList()
		local success, result = pcall(require, moduleScript)
		if not success then
			warn("StoryState type could not load StoryData:", result)
			return
		end
		local stateModules = result.StateModules
		v = {}
		if stateModules then
			for k, stateModule in stateModules do
				v[k] = stateModule.Name
			end
		end
		StateListEvent:FireAllClients(v)
	end

	if moduleScript then
		updateStateList()
	else
		local descendantAddedConnection
		descendantAddedConnection = game.ServerStorage.DescendantAdded:Connect(function(descendant)
			if isStoryDataModule(descendant) then -- inferred equivalent call
				descendantAddedConnection:Disconnect()
				moduleScript = descendant

				task.defer(updateStateList)
			end
		end)
	end

	StateListEvent:SetServerListener(function(player)
		if not playerSet[player] then
			StateListEvent:FireClient(player, v)
			playerSet[player] = true
		end
	end)
else
	StateListEvent:SetClientListener(function(p)
		v = p
	end)

	StateListEvent:FireServer()
end

local v2 = {
	DisplayName = "Story state",
	Prefixes = "",

	Transform = function(text)
		local fuzzyFinder = Util.MakeFuzzyFinder(v)
		local result = fuzzyFinder(text)
		if #result == 0 then
			local entry = v[tonumber(text)]
			return { entry }
		end
		return result
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No state with that identifier exists."
	end,

	Autocomplete = function(p)
		return Util.GetNames(p)
	end,

	Parse = function(list)
		local item = list[1]
		local key = tonumber(item)
		if key then
			return v[key]
		end
		return item
	end,
}

return function(registry)
	registry:RegisterType("storyState", v2)
end