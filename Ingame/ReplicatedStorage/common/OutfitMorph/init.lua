local RunService = game:GetService("RunService")

local AccessoryParts = require(script.AccessoryParts)
local Client = require(script.Backends.Client)
local Server = require(script.Backends.Server)
local OutfitVFX = require(script.OutfitVFX)
local SpecialMesh = require(script.SpecialMesh)
local Watcher = require(script.Watcher)

local OutfitMorph = {}

OutfitMorph.SpecialMeshTag = SpecialMesh.TAG
OutfitMorph.AccessoryParts = AccessoryParts

local function copyOptions(options)
	local options2 = {}
	for k, option in pairs(options or {}) do
		options2[k] = option
	end
	return options2
end

local function backendFor(p) -- 2 equivalent calls inferred from this helper
	local backend = p.Backend
	if backend == nil then
		backend = RunService:IsServer() and "Server" or "Client"
	end

	if backend == "Server" then
		return Server, backend
	elseif backend == "Client" then
		return Client, backend
	end

	error("Invalid OutfitMorph backend: " .. tostring(backend), 3)
end

local function cleanBrokenJoints(instance)
	for _, jointInstance in ipairs(instance:GetDescendants()) do
		if jointInstance:IsA("JointInstance") and (not jointInstance.Part0 or not jointInstance.Part1) then
			jointInstance:Destroy()
		end
	end
end

local function clearClothingAndAccessories(model)
	for _, child in ipairs(model:GetChildren()) do
		if
			child:IsA("Shirt")
			or child:IsA("Pants")
			or child:IsA("ShirtGraphic")
			or child:IsA("CharacterMesh")
			or AccessoryParts.IsAccessory(child)
			or child.ClassName == "Hat"
		then
			child:Destroy()
		end
	end
end

local object = setmetatable({}, { __mode = "k" })

local function restorePlayerBodyColors(parent) -- 1 equivalent call inferred from this helper
	local entry = object[parent]
	if not entry then
		return
	end
	object[parent] = nil

	local bodyColors = parent:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors:Destroy()
	end
	entry.Parent = parent
end

local function applySpecialBodyColors(parent, instance) -- 1 equivalent call inferred from this helper
	local bodyColors = instance:FindFirstChildOfClass("BodyColors")
	if not bodyColors then
		return
	end

	local bodyColors2 = parent:FindFirstChildOfClass("BodyColors")
	if bodyColors2 then
		if object[parent] then
			bodyColors2:Destroy()
		else
			bodyColors2.Parent = nil
			object[parent] = bodyColors2
		end
	end
	bodyColors:Clone().Parent = parent
end

local function cleanupArtifacts(a, b) -- 2 equivalent calls inferred from this helper
	SpecialMesh.Cleanup(a, b)
	OutfitVFX.Cleanup(a, b)
end

function OutfitMorph.Cleanup(p, options)
	Watcher.Cancel(p)
	cleanupArtifacts(p, options or {}) -- inferred equivalent call
end

function OutfitMorph.IsSpecialMeshOutfit(p)
	return SpecialMesh.Matches(p)
end

function OutfitMorph.VfxTagFor(p)
	return OutfitVFX.VfxTagFor(p)
end

function OutfitMorph.ApplyOutfitClothing(parent, instance, _)
	if not instance then
		return
	end

	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("Shirt") or child:IsA("Pants") then
			local firstChildOfClass = parent:FindFirstChildOfClass(child.ClassName)
			if firstChildOfClass then
				firstChildOfClass:Destroy()
			end

			local clone = child:Clone()
			Watcher.AllowCurrent(parent, clone)
			clone.Parent = parent
		end
	end
end

function OutfitMorph.ApplyOutfitAccessories(parent, instance, options)
	if not instance then
		return
	end

	local v, backend = backendFor(options or {}) -- inferred equivalent call
	local head = parent:FindFirstChild("Head")
	local clothing = script:FindFirstChild("Clothing")
	local headmesh = clothing and clothing:FindFirstChild("headmesh")
	if head and headmesh then
		local specialMesh = head:FindFirstChildOfClass("SpecialMesh")
		if specialMesh then
			specialMesh:Destroy()
		end
		headmesh:Clone().Parent = head
	end

	for _, accessory in ipairs(instance:GetChildren()) do
		if AccessoryParts.IsBareHandle(accessory) then
			local onto = AccessoryParts.CloneOnto(parent, accessory)
			if onto then
				Watcher.AllowCurrent(parent, onto)
			end
		elseif accessory:IsA("Accessory") then
			local accessoryClone = accessory:Clone()
			for _, part in ipairs(accessoryClone:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Anchored = false
				end
			end
			Watcher.AllowCurrent(parent, accessoryClone)
			if backend == "Client" then
				v.AttachAccessory(parent, accessoryClone)
			else
				accessoryClone.Parent = parent
			end
		end
	end
	cleanBrokenJoints(parent)
end

function OutfitMorph.Apply(model, instance, options)
	assert(model and model:IsA("Model"), "OutfitMorph.Apply requires a character Model")
	assert(type(options) == "table", "OutfitMorph.Apply requires options")

	local options2 = copyOptions(options)
	options2.Morph = options.Morph == true
	options2.UseOutfitHats = options.UseOutfitHats == true
	if options2.KeepPlayerFace == nil then
		options2.KeepPlayerFace = true
	end
	local v, backend = backendFor(options2) -- inferred equivalent call
	local hasParent = options2.Player ~= nil and options2.Player.Character == model and model.Parent ~= nil
	local result = Watcher.Begin(model)
	local function jobIsCurrent(): boolean -- 3 equivalent calls inferred from this helper
		if not Watcher.IsCurrent(result) then
			return false
		end
		if hasParent and (options2.Player.Character ~= model or model.Parent == nil) then
			Watcher.Finish(result)
			return false
		end
		return true
	end

	cleanupArtifacts(model, options2) -- inferred equivalent call
	if not jobIsCurrent() then -- inferred equivalent call
		return false, "superseded"
	end

	restorePlayerBodyColors(model) -- inferred equivalent call

	clearClothingAndAccessories(model)
	if not options2.Morph then
		Watcher.Arm(result, "Off")
		local v2, v3 = v.ApplyFullAvatar(model, options2)
		Watcher.Finish(result)
		return v2, v3
	end

	local matches = SpecialMesh.Matches(instance)

	local text = "Off"

	if backend == "Server" and hasParent then
		text = (matches or options2.UseOutfitHats) and "Strict" or "ClothingOnly"
	end
	Watcher.Arm(result, text)

	local v2 = options2
	if matches then
		v2 = copyOptions(options2)
		v2.UseOutfitHats = true
		v2.KeepPlayerFace = false
	end
	v.ApplyBaseAppearance(model, v2)
	if not jobIsCurrent() then -- inferred equivalent call
		return false, "superseded"
	end

	if matches then
		SpecialMesh.Apply(model, instance, v2)
		applySpecialBodyColors(model, instance) -- inferred equivalent call
		OutfitMorph.ApplyOutfitAccessories(model, instance, v2)
	else
		OutfitMorph.ApplyOutfitClothing(model, instance, options2)
		OutfitVFX.Apply(model, instance, options2)
		if options2.UseOutfitHats then
			OutfitMorph.ApplyOutfitAccessories(model, instance, options2)
		else
			v.ApplyPlayerAccessories(model, options2)
		end
	end

	if not jobIsCurrent() then -- inferred equivalent call
		return false, "superseded"
	end

	if text == "Off" then
		Watcher.Finish(result)
	else
		Watcher.FinishAfter(result, 5)
	end
	return true
end

function OutfitMorph.RestoreAvatar(model, options)
	local options2 = copyOptions(options or {})
	options2.Morph = false
	options2.UseOutfitHats = false
	return OutfitMorph.Apply(model, nil, options2)
end

return OutfitMorph