local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")

local SkinFormat = require(script.Parent.SkinFormat)

local ViewmodelServer = {}

local viewmodels = {}

function ViewmodelServer.init(data)
	local vModels = data.VModels
	local configs = data.Configs

	local customResources = ServerStorage:FindFirstChild("CustomResources")
	if customResources then
		for _, child in customResources:GetChildren() do
			for _, child2 in child:GetChildren() do
				child2.Parent = ServerStorage.common.ServerResources[child.Name]
			end
		end
		customResources:Destroy()
	end

	for _, instance in { vModels, configs } do
		local renameMap = instance:FindFirstChild("RenameMap")
		if renameMap and renameMap:IsA("StringValue") and renameMap.Value ~= "" then
			local decoded = HttpService:JSONDecode(renameMap.Value)
			for _, v in decoded do
				local instance2 = instance
				for _, childName in v.path do
					instance2 = instance2:FindFirstChild(childName)
					if not instance2 then
						break
					end
				end
				if instance2 and instance2.Name ~= v.name then
					instance2.Name = v.name
				end
			end
			renameMap:Destroy()
		end
	end

	local function Register(instance)
		if instance:IsA("Folder") then
			for _, child in instance:GetChildren() do
				Register(child)
			end
		elseif instance:IsA("Model") or instance:IsA("ModuleScript") or instance:IsA("Configuration") then
			viewmodels[instance.Name] = instance
		end
	end
	for _, child in vModels:GetChildren() do
		Register(child)
	end

	for _, viewmodel in viewmodels do
		SkinFormat.stampAttributes(viewmodel)
	end

	if not data.IsInEdit then
		local sharedResources = data.SharedResources
		local chunkSender = data.ChunkSender
		local getAttFolder = data.GetAttFolder
		local attCache = data.attCache

		for _, folder in ServerStorage.common.ServerResources.Attachments:GetChildren() do
			if folder:IsA("Folder") then
				for _, child in folder:GetChildren() do
					attCache[child.Name] = child
				end
				local folder2 = Instance.new("Folder", sharedResources.Attachments)
				folder2.Name = folder.Name
			end
		end

		getAttFolder:SetCallback(function(p, list)
			local item = list[1]
			if attCache[item] then
				chunkSender.Send(
					p,
					attCache[item],
					nil,
					sharedResources.Attachments[attCache[item].Parent.Name]
				)
			end
			return { attCache[item] and attCache[item].Parent.Name or nil }
		end)
	end
end

function ViewmodelServer.loadViewmodel(key: string)
	return viewmodels[key]
end

function ViewmodelServer.GetViewmodels()
	return viewmodels
end

function ViewmodelServer.GetViewmodel(key: string)
	return viewmodels[key]
end

return ViewmodelServer