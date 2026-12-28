local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")

local BaseNPCv2_Client = require(npcs_Shared.AIClasses.BaseNPCv2_Client)

local BaseNPCv2TemplateClient = {}
BaseNPCv2TemplateClient._ClassName = script.Name
BaseNPCv2TemplateClient.__index = BaseNPCv2TemplateClient
setmetatable(BaseNPCv2TemplateClient, BaseNPCv2_Client)

function BaseNPCv2TemplateClient.new(p)
	local baseNPCv2_Client = BaseNPCv2_Client.new(p)
	setmetatable(baseNPCv2_Client, BaseNPCv2TemplateClient)

	return baseNPCv2_Client
end

return BaseNPCv2TemplateClient