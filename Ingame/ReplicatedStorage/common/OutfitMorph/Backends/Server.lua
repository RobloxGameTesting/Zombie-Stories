local AssetService = game:GetService("AssetService")
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local AccessoryParts = require(script.Parent.Parent.AccessoryParts)

local Backends = {}
local instances = {}

local Tag = AccessoryParts.Tag

local accessoriesByAssetId = {}
local nows = {}

local object = setmetatable({}, { __mode = "k" })

local set = {
	[Enum.AccessoryType.Shirt] = true,
	[Enum.AccessoryType.Pants] = true,
	[Enum.AccessoryType.TShirt] = true,
	[Enum.AccessoryType.Jacket] = true,
	[Enum.AccessoryType.Sweater] = true,
	[Enum.AccessoryType.Shorts] = true,
	[Enum.AccessoryType.DressSkirt] = true,
	[Enum.AccessoryType.LeftShoe] = true,
	[Enum.AccessoryType.RightShoe] = true,
}

local function getPlayerDescription(player, userId: number?)
	userId = userId or player and player.UserId
	if not userId then
		return nil, "player unavailable"
	end
	local instance = instances[userId]
	if instance then
		return instance:Clone()
	end

	local success, result = pcall(function()
		return Players:GetHumanoidDescriptionFromUserId(userId)
	end)
	if not success then
		return nil, tostring(result)
	end
	instances[userId] = result
	return result:Clone()
end

Players.PlayerRemoving:Connect(function(player)
	local instance = instances[player.UserId]
	if instance then
		instance:Destroy()
		instances[player.UserId] = nil
	end
end)

local function applyDescription(instance, description) -- 3 equivalent calls inferred from this helper
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false, "humanoid unavailable"
	end

	local success, result = pcall(function()
		humanoid:ApplyDescriptionReset(description)
	end)
	if not success then
		return false, tostring(result)
	end
	return true
end

local function nextGeneration(key) -- 3 equivalent calls inferred from this helper
	local generation = (object[key] or 0) + 1
	object[key] = generation
	return generation
end

local function upgradeRenderFidelity(accessory)
	local handle = accessory:FindFirstChild("Handle")
	if not handle or not handle:IsA("MeshPart") or handle.RenderFidelity ~= Enum.RenderFidelity.Automatic then
		return
	end

	local textureID = handle.TextureID
	local success, result = pcall(function()
		local meshPartAsync = AssetService:CreateMeshPartAsync(handle.MeshContent, {
			RenderFidelity = Enum.RenderFidelity.Precise,
			CollisionFidelity = handle.CollisionFidelity,
		})
		handle:ApplyMesh(meshPartAsync)
		meshPartAsync:Destroy()
	end)
	handle.TextureID = textureID
	if not success then
		warn("[OutfitMorph] Could not raise render fidelity for " .. accessory.Name .. ": " .. tostring(result))
	end
end

local function vectorField(dict, key, vector3) -- 3 equivalent calls inferred from this helper
	local entry = dict[key]
	return if typeof(entry) == "Vector3" then entry else vector3
end

local function applyAdjustment(instance, p)
	local position = vectorField(p, "Position", Vector3.zero) -- inferred equivalent call
	local vector = vectorField(p, "Rotation", Vector3.zero) -- inferred equivalent call
	local scale = vectorField(p, "Scale", Vector3.one) -- inferred equivalent call
	if position == Vector3.zero and vector == Vector3.zero and scale == Vector3.one then
		return
	end

	local handle = instance:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then
		return
	end

	local attachments = {}
	for _, attachment in ipairs(handle:GetChildren()) do
		if attachment:IsA("Attachment") then
			table.insert(attachments, attachment)
		end
	end

	if scale ~= Vector3.one then
		local specialMesh = handle:FindFirstChildOfClass("SpecialMesh")
		if specialMesh then
			specialMesh.Scale *= scale
			specialMesh.Offset *= scale
		end
		local originalSize = handle:FindFirstChild("OriginalSize")
		if originalSize and originalSize:IsA("Vector3Value") then
			originalSize.Value *= scale
		end
		handle.Size *= scale
		for _, attachment in ipairs(attachments) do
			attachment.Position *= scale
		end
	end

	local cframe = CFrame.new(position)
		* CFrame.fromEulerAnglesXYZ(math.rad(vector.X), math.rad(vector.Y), math.rad(vector.Z))
	local inverse = cframe:Inverse()
	for _, attachment in ipairs(attachments) do
		attachment.CFrame *= inverse
	end
end

local function loadAccessoryTemplate(assetId)
	local accessory = accessoriesByAssetId[assetId]
	if accessory then
		return accessory
	end
	local now = nows[assetId]
	if now and os.clock() - now < 60 then
		return nil
	end

	local success, result = pcall(function()
		return InsertService:LoadAsset(assetId)
	end)
	local accessory2
	if success and result then
		accessory2 = result:FindFirstChildWhichIsA("Accessory", true)
		if accessory2 then
			accessory2.Parent = nil
			accessory2:SetAttribute(Tag, true)
		end
		result:Destroy()
		if accessory2 then
			upgradeRenderFidelity(accessory2)
		end
	end

	if accessory2 then
		accessoriesByAssetId[assetId] = accessory2
		nows[assetId] = nil
	else
		nows[assetId] = os.clock()
	end
	return accessory2
end

local function loadEntries(list)
	local count = #list
	local flag = false
	local thread = coroutine.running()

	local function resume() -- 1 equivalent call inferred from this helper
		if flag then
			flag = false
			task.spawn(thread)
		end
	end

	for _, item in ipairs(list) do
		task.spawn(function()
			local accessoryTemplate = loadAccessoryTemplate(item.AssetId)
			if accessoryTemplate then
				item.Template = accessoryTemplate:Clone()
				local success, result = pcall(applyAdjustment, item.Template, item.Info)
				if not success then
					warn(
						"[OutfitMorph] Could not apply accessory adjustment to " .. item.Template.Name .. ": "
							.. tostring(result)
					)
				end
			end
			count -= 1
			if count == 0 then
				resume() -- inferred equivalent call
			end
		end)
	end

	if count > 0 then
		flag = true
		task.delay(8, resume)
		coroutine.yield()
	end
end

local function prepareIndependentAccessories(object, flag: boolean?)
	local success, result = pcall(function()
		return object:GetAccessories(true)
	end)
	if not success or type(result) ~= "table" then
		return {}, false
	end

	local infos = {}
	local list = {}
	for _, info in ipairs(result) do
		local assetId = info.AssetId

		if info.IsLayered and not flag or set[info.AccessoryType] or type(assetId) ~= "number" or assetId <= 0 then
			table.insert(infos, info)
		else
			table.insert(list, { Info = info, AssetId = assetId })
		end
	end
	if #list == 0 then
		return {}, true
	end

	loadEntries(list)

	local templates = {}
	local flag2 = true
	for _, item in ipairs(list) do
		if item.Template then
			table.insert(templates, item.Template)
		else
			flag2 = false
			table.insert(infos, item.Info)
		end
	end

	if #templates > 0 and not pcall(function()
		object:SetAccessories(infos, true)
	end) then
		for _, template in ipairs(templates) do
			template:Destroy()
		end
		return {}, false
	end
	return templates, flag2
end

local function destroyAll(list) -- 3 equivalent calls inferred from this helper
	for _, instance in ipairs(list) do
		instance:Destroy()
	end
end

local function attachIndependentAccessories(instance, list, generation): boolean
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if object[instance] ~= generation or not instance.Parent or not humanoid then
		destroyAll(list) -- inferred equivalent call
		return false
	end

	for _, instance2 in ipairs(list) do
		for _, part in ipairs(instance2:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = false
			end
		end

		AccessoryParts.AttachBare(instance, instance2)
	end

	return true
end

local function isR6(instance): boolean -- 2 equivalent calls inferred from this helper
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.RigType == Enum.HumanoidRigType.R6
end

function Backends.ApplyBaseAppearance(instance, player)
	local generation = nextGeneration(instance) -- inferred equivalent call
	if player.UseOutfitHats then
		return true
	end

	local playerDescription, v = getPlayerDescription(player.Player, player.UserId)
	if not playerDescription then
		return false, v
	end

	local list = prepareIndependentAccessories(playerDescription, true)
	playerDescription:Destroy()
	attachIndependentAccessories(instance, list, generation)
	return true
end

function Backends.ApplyPlayerAccessories(): boolean
	return true
end

local function hasAppearanceItems(instance): boolean
	for _, child in ipairs(instance:GetChildren()) do
		if AccessoryParts.IsAccessory(child) or child:IsA("Shirt") or child:IsA("Pants") then
			return true
		end
	end
	return false
end

local function descriptionHasItems(playerDescription): boolean -- 1 equivalent call inferred from this helper
	return playerDescription.Shirt ~= 0 or playerDescription.Pants ~= 0 or #playerDescription:GetAccessories(true) > 0
end

function Backends.ApplyFullAvatar(instance, player)
	local generation = nextGeneration(instance) -- inferred equivalent call
	local playerDescription, v = getPlayerDescription(player.Player, player.UserId)
	if not playerDescription then
		return false, v
	end

	local list = prepareIndependentAccessories(playerDescription, isR6(instance)) -- inferred equivalent call
	local v2, v3 = applyDescription(instance, playerDescription) -- inferred equivalent call
	if v2 and descriptionHasItems(playerDescription) and not hasAppearanceItems(instance) then -- inferred equivalent call
		local humanoidDescription = Instance.new("HumanoidDescription")
		applyDescription(instance, humanoidDescription) -- inferred equivalent call
		humanoidDescription:Destroy()
		v2, v3 = applyDescription(instance, playerDescription) -- inferred equivalent call
	end

	playerDescription:Destroy()
	if v2 then
		attachIndependentAccessories(instance, list, generation)
	else
		destroyAll(list) -- inferred equivalent call
	end

	return v2, v3
end

function Backends.ReplaceDefaultAccessories(character)
	if object[character] ~= nil then
		return false
	end
	local generation = nextGeneration(character) -- inferred equivalent call
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	local success, result = pcall(function()
		return humanoid:GetAppliedDescription()
	end)
	if not success or not result then
		return false
	end
	local r6 = isR6(character) -- inferred equivalent call
	local accessories = {}
	for _, accessory in ipairs(character:GetChildren()) do
		if
			accessory:IsA("Accessory")
			and not accessory:GetAttribute(Tag)
			and (r6 or not accessory:FindFirstChildWhichIsA("WrapLayer", true))
		then
			table.insert(accessories, accessory)
		end
	end
	if #accessories == 0 then
		result:Destroy()
		return false
	end

	local list, v = prepareIndependentAccessories(result, r6)
	result:Destroy()
	if #list == 0 or not v or object[character] ~= generation or not character.Parent then
		destroyAll(list) -- inferred equivalent call
		return false
	end

	for _, accessory in ipairs(accessories) do
		if accessory.Parent == character then
			accessory:Destroy()
		end
	end
	return attachIndependentAccessories(character, list, generation)
end

local function watchCharacter(player, character)
	local characterAppearanceLoadedConnection
	characterAppearanceLoadedConnection = player.CharacterAppearanceLoaded:Connect(function(character2)
		if character2 ~= character then
			return
		end
		characterAppearanceLoadedConnection:Disconnect()
		task.spawn(function()
			if player.Character == character and character.Parent then
				Backends.ReplaceDefaultAccessories(character)
			end
		end)
	end)
	task.delay(30, function()
		if characterAppearanceLoadedConnection.Connected then
			characterAppearanceLoadedConnection:Disconnect()
		end
	end)
end

if RunService:IsServer() then
	local function watchPlayer(player) -- 1 equivalent call inferred from this helper
		player.CharacterAdded:Connect(function(character)
			watchCharacter(player, character)
		end)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in ipairs(Players:GetPlayers()) do
		watchPlayer(player) -- inferred equivalent call
	end
end

-- Functions the bytecode holds but nothing creates:
do
	local v, accessory -- captured from code that is gone
	local function unused()
		v:AddAccessory(accessory)
	end
end

return Backends