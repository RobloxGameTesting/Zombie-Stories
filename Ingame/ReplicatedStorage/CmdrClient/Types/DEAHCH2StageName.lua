local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local function serverNames()
	local chapter = game:GetService("ServerStorage"):WaitForChild("chapter", 180)
	local storyData = chapter and chapter:WaitForChild("StoryData", 30)
	local Debug = storyData and storyData:FindFirstChild("Debug")
	local stageCommand = Debug and Debug:FindFirstChild("StageCommand")
	if stageCommand then
		return require(stageCommand).names()
	end
end

return function(registry)
	if RunService:IsStudio() and RunService:IsServer() then
		task.spawn(function()
			local value = serverNames()
			if value then
				ReplicatedStorage:SetAttribute("DEAHCH2StageNames", HttpService:JSONEncode(value))
			end
		end)
	end
	registry:RegisterType("deahch2StageName", {
		DisplayName = "CH2 stage",
		Transform = function(text)
			local deahch2StageNames = ReplicatedStorage:GetAttribute("DEAHCH2StageNames")
			local decoded = if deahch2StageNames then HttpService:JSONDecode(deahch2StageNames) else {}
			return registry.Cmdr.Util.MakeFuzzyFinder(decoded)(text)
		end,
		Validate = function(list): (boolean, string)
			return #list > 0, "No matching CH2 stage is available."
		end,
		Autocomplete = function(p)
			return p
		end,
		Parse = function(list)
			return list[1]
		end,
	})
end