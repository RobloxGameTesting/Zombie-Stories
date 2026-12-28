local RunService = game:GetService("RunService")
local isClient = RunService:IsClient()
local isServer = RunService:IsServer()
local success = pcall(RunService.IsEdit, RunService)

if RunService:IsStudio() and success and RunService:IsRunning() ~= true and not RunService:IsRunMode() then
	isClient = false
	isServer = true
	success = true
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = isServer and game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")

local IsLobby = workspace:WaitForChild("Values"):WaitForChild("IsLobby")
local redEvents = ReplicatedStorage.common.RedEvents

local sharedResources = ReplicatedStorage.common:WaitForChild("SharedResources")
local common = ReplicatedStorage.common
local configs = isServer and ServerStorage.common.ServerResources.Configs or sharedResources:WaitForChild("Configs")
local vModels = isServer and ServerStorage.common.ServerResources.VModels or sharedResources:WaitForChild("VModels")

local ItemData = require(common:WaitForChild("ItemData"))

local ChunkReceiver = isClient and require(common:WaitForChild("ChunkReceiver"))

local ChunkSender = if isServer and not success then require("@game/ServerStorage/common/ChunkSender") else nil

local SkinFormat = require(script.SkinFormat)

if isClient then
	if configs:GetAttribute("NonExisting") == "" then
		configs:GetAttributeChangedSignal("NonExisting"):Wait()
	end
	if configs:GetAttribute("NonExistingVMs") == "" then
		configs:GetAttributeChangedSignal("NonExistingVMs"):Wait()
	end
end
local decoded = isClient and HttpService:JSONDecode(configs:GetAttribute("NonExisting"))
local httpServiceDecoded = isClient and HttpService:JSONDecode(configs:GetAttribute("NonExistingVMs"))
local byWeaponId = {}
local config = { Configs = {}, VModels = {} }
local attCache = {}

local StreamItemEvent = isClient and require(redEvents.Framework.StreamItemEvent) or nil
local GetAttFolder = not success and require(redEvents.Framework.GetAttFolder)

local fn
local ViewmodelClient

local WepConfig = {}
local modelResidency
if isClient and IsLobby.Value then
	modelResidency = require(script.ModelResidency).new(40, 6000, function(p)
		p.Parent = nil
	end)

	local function track(child) -- 1 equivalent call inferred from this helper
		if child.Parent == vModels then modelResidency:Touch(child, child.Name) end
	end
	vModels.ChildAdded:Connect(track)
	vModels.ChildRemoved:Connect(function(child) modelResidency:Remove(child) end)
	for _, child in vModels:GetChildren() do
		track(child) -- inferred equivalent call
	end
end

function WepConfig:LobbyCacheStatus()
	if modelResidency then return modelResidency:Status(), ViewmodelClient.cacheStatus() end
end

local function streamOrFindVModel(childName: string)
	local v
	if isClient then
		v = vModels:FindFirstChild(childName)
	else
		v = WepConfig.GetViewmodel(childName)
	end

	if not v and isClient then
		if not config.VModels[childName] then
			config.VModels[childName] = true
			StreamItemEvent:FireServer({ "VModels", childName })
		end
		v = vModels:WaitForChild(childName, 15)

		config.VModels[childName] = nil
	end
	if modelResidency and v and v.Parent == vModels then
		modelResidency:Touch(v, childName)
	end
	return v
end

local loadViewmodel

if isClient then
	ChunkReceiver.Main()

	ViewmodelClient = require(script.ViewmodelClient)
	ViewmodelClient.init({
		sources = modelResidency,
		WepConfig = WepConfig,
		streamOrFindVModel = streamOrFindVModel,
	})
	loadViewmodel = ViewmodelClient.loadViewmodel
	ViewmodelClient.setupGunGameListeners()
else
	local ViewmodelServer = require(script.ViewmodelServer)
	ViewmodelServer.init({
		VModels = vModels,
		Configs = configs,
		SharedResources = sharedResources,
		ChunkSender = ChunkSender,
		GetAttFolder = GetAttFolder,
		attCache = attCache,
		IsInEdit = success,
	})
	loadViewmodel = ViewmodelServer.loadViewmodel
	WepConfig.GetViewmodels = ViewmodelServer.GetViewmodels
	WepConfig.GetViewmodel = ViewmodelServer.GetViewmodel
end

function WepConfig:PreloadWeapon(key)
	local v = key
	if ItemData.List[key] then
		v = ItemData.List[key].Name
	end
	loadViewmodel(v, require(fn(v)))
end

function WepConfig:StreamViewmodel(key)
	local v = key
	if ItemData.List[key] then
		v = ItemData.List[key].Name
	end
	return loadViewmodel(v)
end

function WepConfig:GetStockBasePoints(p): Instance?
	local baseNameSet = {}
	local weaponConfig = self:GetWeaponConfig(p)
	assert(weaponConfig, "Missing weapon config for mount validation: " .. tostring(p))
	while weaponConfig.BaseName and not self:IsStock(p) do
		assert(not baseNameSet[weaponConfig.BaseName], "Cyclic stock weapon reference")
		baseNameSet[weaponConfig.BaseName] = true
		p = weaponConfig.BaseName
		weaponConfig = assert(self:GetWeaponConfig(p), "Missing stock weapon config")
	end
	local model = streamOrFindVModel(weaponConfig.WeaponName or p)
	assert(model and model:IsA("Model"), "Stock weapon model unavailable for mount validation")
	local globalParts = model:FindFirstChild("GlobalParts")
	return globalParts and globalParts:FindFirstChild("BasePoints")
end

function WepConfig:GetAttachmentFolder(childName)
	if isClient then
		if attCache[childName] then
			if attCache[childName] == "nil" then
				return
			end
			return attCache[childName]
		end
		local _, v = GetAttFolder:Call({ childName }):Await()
		local entry = v[1]
		if entry then
			attCache[childName] = sharedResources.Attachments[entry]:WaitForChild(childName, 10)
			if not attCache[childName] then
				warn("Failed to load attachment: " .. childName .. " from parent: " .. entry)
				attCache[childName] = "nil"
				return
			end
			return attCache[childName]
		end
		attCache[childName] = "nil"
		return
	end

	return attCache[childName]
end

function WepConfig:IsStock(key: string)
	local item = ItemData.List[key] or ItemData.List[ItemData:GetItemIdFromName(key)]
	if item then
		return item.Rarity and item.Rarity == "Stock"
	end
end

function WepConfig:GetWeaponConfig(weaponId, p)
	if byWeaponId[weaponId] then
		if byWeaponId[weaponId] == "nil" then
			return
		end
		return byWeaponId[weaponId]
	end

	local item = ItemData.List[weaponId] or ItemData.List[ItemData:GetItemIdFromName(weaponId)]
	local id
	local weaponName

	if item then
		id = item.BaseWeaponId
		weaponName = item.Name
	else
		weaponName = weaponId
	end

	if not item then
		local result = streamOrFindVModel(weaponName)
		if result then
			local baseWeapon = SkinFormat.getBaseWeapon(result)
			if baseWeapon then
				id = ItemData:GetItemIdFromName(baseWeapon) or ItemData.List[baseWeapon] and baseWeapon or nil
			end
		end
	end

	local instance, module
	if item or not id then
		instance = fn(weaponName)
		if instance then
			module = if p then require(instance:Clone()) else require(instance)

			if module.BaseConfig then
				id = ItemData:GetItemIdFromName(module.BaseConfig)
					or ItemData.List[module.BaseConfig] and module.BaseConfig
					or nil
			end
		end
	end

	local v

	if id then
		local weaponConfig = WepConfig:GetWeaponConfig(id, p)
		if not weaponConfig then
			warn("[WepConfig] Base config not found for: " .. tostring(id))
			byWeaponId[weaponId] = module or "nil"
			v = module
		else
			local dict = {}

			for k, value in pairs(weaponConfig) do
				dict[k] = value
			end

			if module then
				for k, v2 in module do
					dict[k] = v2
				end
			end

			dict.WeaponName = weaponName
			dict.WeaponId = weaponId
			dict.BaseName = ItemData.List[id].Name
			if not IsLobby.Value and not success then
				if isClient then
					if httpServiceDecoded[weaponName] then
						dict.UseVModel = dict.BaseName
					end
					loadViewmodel(weaponName, dict):andThen(function(viewmodel)
						dict.Viewmodel = viewmodel
					end)
				else
					dict.Viewmodel = loadViewmodel(weaponName)
					if not dict.Viewmodel then
						dict.UseVModel = id
					end
				end
			end

			byWeaponId[weaponId] = dict

			v = dict
		end
	elseif module then
		module.WeaponName = weaponName
		module.WeaponId = weaponId
		module.DelayPerShot = module.DelayPerShot or 0
		if not IsLobby.Value and not success then
			if isClient then
				loadViewmodel(weaponName, module):andThen(function(viewmodel)
					module.Viewmodel = viewmodel
				end)
			else
				module.Viewmodel = loadViewmodel(weaponName)
			end
		end
		byWeaponId[weaponId] = module or "nil"
		v = module
	end

	if v then
		local superClass = instance and instance:GetAttribute("SuperClass")
		if superClass then
			local child = sharedResources.Configs.SuperClass:FindFirstChild(superClass)
			if child then
				local module2 = require(child)
				for k, v2 in module2 do
					if not v[k] then
						v[k] = v2
					end
				end
			end
		end

		if v then
			local BaseConfig = require(sharedResources.Configs.SuperClass.BaseConfig)
			for k, value in BaseConfig do
				if not v[k] then
					v[k] = value
				end
			end
		end

		return v
	end
end

function WepConfig.GetWeaponAttachmentProperties(weaponId: string)
	local weaponConfig = WepConfig:GetWeaponConfig(weaponId)
	if weaponConfig then
		local potentialAttachmentsById = {}
		local attachmentNodeData = weaponConfig.AttachmentNodeData
		for _, v in attachmentNodeData do
			for _, potentialAttachment in v.PotentialAttachments do
				potentialAttachmentsById[potentialAttachment.ID] = potentialAttachment
			end
		end
		return potentialAttachmentsById
	end
	return nil
end

function WepConfig:ClearCache()
	table.clear(byWeaponId)
	if isClient then
		ViewmodelClient.clearCache()
	end
end

function WepConfig:ClearModels()
	if isClient then
		ViewmodelClient.clearCache()
	end
	for _, child in sharedResources.VModels:GetChildren() do
		child:Destroy()
	end
end

fn = function(childName)
	if ItemData:GetItemFromName(childName) and ItemData:GetItemFromName(childName).Slot == "Outfit" then
		return nil
	end
	if isServer then
		return configs:FindFirstChild(childName, true)
	elseif isClient then
		if not decoded[childName] then
			if not config.Configs[childName] then
				config.Configs[childName] = true
				StreamItemEvent:FireServer({ "Configs", childName })
			end
			local config2 = configs:WaitForChild(childName, 15)
			if not config2 then
				config.Configs[childName] = nil
				error("Failed to load config: " .. childName)
			end
			return config2
		end
		return configs:FindFirstChild(childName)
	end
end

return WepConfig