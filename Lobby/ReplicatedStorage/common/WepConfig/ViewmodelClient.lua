local ReplicatedStorage = game:GetService("ReplicatedStorage")
local common = ReplicatedStorage.common

local SkinApplier = require(script.Parent.SkinApplier)
local SkinFormat = require(script.Parent.SkinFormat)
local SkinUtil = require(common:WaitForChild("SkinUtil"))
local Promise = require(common:WaitForChild("Promise"))

local wepConfig
local streamOrFindVModel

local ViewmodelClient = {}

local statesByName = {}
local promisesByBaseName = {}
local wepConfigPreparedViewmodels
local age = 0
local modelResidency, sources

local function getPreparedFolder() -- 1 equivalent call inferred from this helper
	if wepConfigPreparedViewmodels and wepConfigPreparedViewmodels.Parent then
		return wepConfigPreparedViewmodels
	end
	wepConfigPreparedViewmodels = Instance.new("Folder")
	wepConfigPreparedViewmodels.Name = "WepConfigPreparedViewmodels"
	wepConfigPreparedViewmodels.Parent = ReplicatedStorage
	return wepConfigPreparedViewmodels
end

local function touch(state) -- 4 equivalent calls inferred from this helper
	age += 1
	state.age = age
	if modelResidency and state.model.Parent then modelResidency:Touch(state.model, state.key) end
end

local function cachePrepared(name, instance)
	local state = statesByName[name]
	if state and state.model then
		if modelResidency then modelResidency:Remove(state.model) end
		state.model:Destroy()
	end
	local clone = instance:Clone()
	clone.Name = name
	clone.Parent = getPreparedFolder() -- inferred equivalent call
	local state2 = { model = clone, key = name, age = 0 }
	statesByName[name] = state2
	touch(state2) -- inferred equivalent call
	if modelResidency then return state2 end

	local count = 0
	local foundKey
	local age
	for k, state3 in pairs(statesByName) do
		count += 1
		if not age or age > state3.age then
			foundKey = k
			age = state3.age
		end
	end
	if count > 40 and foundKey then
		local state3 = statesByName[foundKey]
		if state3 and state3.model then
			state3.model:Destroy()
		end
		statesByName[foundKey] = nil
	end
	return state2
end

function ViewmodelClient.cacheStatus()
	return modelResidency:Status()
end

function ViewmodelClient.clearCache()
	for k, state in pairs(statesByName) do
		if state.model then
			if modelResidency then modelResidency:Remove(state.model) end
			state.model:Destroy()
		end
		statesByName[k] = nil
	end
	table.clear(promisesByBaseName)
	if wepConfigPreparedViewmodels then
		wepConfigPreparedViewmodels:Destroy()
		wepConfigPreparedViewmodels = nil
	end
end

function ViewmodelClient.init(data)
	sources = data.sources
	if sources then
		modelResidency = require(script.Parent.ModelResidency).new(32, 5000, function(p, key)
			statesByName[key] = nil
			p.Parent = nil
		end)
	end
	wepConfig = data.WepConfig
	streamOrFindVModel = data.streamOrFindVModel
end

local function applySkinToViewmodel(moduleScript, p, _)
	local viewmodelOverride = ReplicatedStorage:FindFirstChild("ViewmodelOverride")
	if viewmodelOverride and viewmodelOverride:GetAttribute("SkinSDKVersion") then
		local viewmodelOverrideClone = viewmodelOverride:Clone()
		viewmodelOverride:Destroy()

		local skinCreatorOverride = ReplicatedStorage:FindFirstChild("SkinCreatorOverride")
		if skinCreatorOverride then
			skinCreatorOverride:Destroy()
		end

		local baseName = p.BaseName or p.WeaponName
		local clone = ViewmodelClient.loadViewmodel(baseName):expect():Clone()
		clone.Name = moduleScript.Name
		SkinApplier:ApplyCreatorSkin(clone, viewmodelOverrideClone)
		viewmodelOverrideClone:Destroy()
		clone:SetAttribute("GlobalPartsApplied", true)
		clone:SetAttribute("BaseWeaponName", p.WeaponName)
		clone.Name = "SkinCreatorOverride"
		clone.Parent = ReplicatedStorage
		return clone
	end

	local classify = SkinFormat.classify(moduleScript)

	if classify.type == "skinsdk_model" then
		local baseName = p.BaseName or p.WeaponName
		local clone = ViewmodelClient.loadViewmodel(baseName):expect():Clone()
		clone.Name = moduleScript.Name
		SkinApplier:ApplyCreatorSkin(clone, moduleScript)
		clone:SetAttribute("GlobalPartsApplied", true)
		return clone
	end
	if moduleScript:IsA("ModuleScript") then
		local baseName = p.BaseName or p.WeaponName
		local clone = ViewmodelClient.loadViewmodel(baseName):expect():Clone()
		clone.Name = moduleScript.Name

		local module = require(moduleScript)
		SkinApplier:DecodeSkin(clone, moduleScript)
		if module then
			module(clone, SkinUtil)
		end

		clone:SetAttribute("GlobalPartsApplied", true)
		return clone
	end
	if classify.type == "configuration" then
		local clone = ViewmodelClient.loadViewmodel(p.BaseName):expect():Clone()
		clone.Name = moduleScript.Name
		SkinApplier:ApplyFolder(clone, moduleScript)
		clone:SetAttribute("GlobalPartsApplied", true)
		return clone
	end
	if classify.type == "derived_model" then
		if
			p
			and p.BaseName
			and p.BaseName ~= p.WeaponName
			and moduleScript.Name ~= p.BaseName
			and not moduleScript:GetAttribute("GlobalPartsApplied")
		then
			moduleScript:SetAttribute("GlobalPartsApplied", true)
			local result = ViewmodelClient.loadViewmodel(p.BaseName):expect()
			SkinApplier:AddGlobalParts(moduleScript, result)
		end

		return moduleScript
	end

	return moduleScript
end

local function applyStockGlobalParts(model, p)
	if not model:GetAttribute("GlobalPartsApplied") and (not p.BaseName or p.BaseName == p.WeaponName) then
		model:SetAttribute("GlobalPartsApplied", true)
		if model:FindFirstChild("GlobalParts") and model.GlobalParts:FindFirstChild("ToWeapon") then
			local toWeaponClone = model.GlobalParts.ToWeapon:Clone()
			local handle = model.KeyParts.Handle

			for _, part1 in toWeaponClone:QueryDescendants("BasePart") do
				local weld = Instance.new("Weld")
				weld.Name = handle.Name .. ":" .. part1.Name
				weld.Part0 = handle
				weld.Part1 = part1
				weld.C0 = CFrame.new()
				weld.C1 = part1.CFrame:toObjectSpace(handle.CFrame)
				weld.Parent = handle
			end

			for _, child in toWeaponClone:GetChildren() do
				child.Parent = model.Weapon
			end

			toWeaponClone:Destroy()
		end
	end
end

function ViewmodelClient.loadViewmodel(baseName: string, p)
	if not p then
		local success, result = pcall(function()
			return wepConfig:GetWeaponConfig(baseName)
		end)
		if not success then
			return Promise.reject(result)
		end
		p = result
	end
	if p == nil then
		return Promise.reject("No config found for " .. baseName)
	end

	local viewmodelOverride = ReplicatedStorage:FindFirstChild("ViewmodelOverride")
	if not viewmodelOverride or not viewmodelOverride:GetAttribute("SkinSDKVersion") then
		local state = statesByName[baseName]
		if state and state.model and state.model.Parent then
			touch(state) -- inferred equivalent call
			return Promise.resolve(state.model:Clone())
		end

		local promise = promisesByBaseName[baseName]
		if promise then
			return promise:andThen(function(state)
				touch(state) -- inferred equivalent call
				return state.model:Clone()
			end)
		end
	end

	local v = p

	local flag = false
	local promise = Promise.new(function(resolve, reject, _)
		local useVModel = v.UseVModel or baseName

		local moduleScript = streamOrFindVModel(useVModel)
		if not moduleScript then
			reject("Failed to load model: " .. useVModel .. " (timeout)")
			return
		end

		local model = applySkinToViewmodel(moduleScript, v, useVModel)

		applyStockGlobalParts(model, v)

		if sources and model == moduleScript then
			sources:Refresh(moduleScript)
		end

		if model and model.PrimaryPart then
			model.PrimaryPart.Anchored = true
		end

		local skinCreatorOverride = ReplicatedStorage:FindFirstChild("SkinCreatorOverride")
		if skinCreatorOverride and skinCreatorOverride:GetAttribute("BaseWeaponName") == v.WeaponName then
			model = skinCreatorOverride
		end

		resolve(model)
	end)

	local promise2
	promise2 = promise:andThen(function(instance)
		flag = true
		local state = cachePrepared(baseName, instance)
		if promisesByBaseName[baseName] == promise2 then
			promisesByBaseName[baseName] = nil
		end
		return state
	end, function(err)
		flag = true
		if promisesByBaseName[baseName] == promise2 then
			promisesByBaseName[baseName] = nil
		end
		return Promise.reject(err)
	end)
	promisesByBaseName[baseName] = promise2
	if flag and promisesByBaseName[baseName] == promise2 then
		promisesByBaseName[baseName] = nil
	end

	return promise2:andThen(function(state)
		touch(state) -- inferred equivalent call
		return state.model:Clone()
	end)
end

function ViewmodelClient.setupGunGameListeners()
	local zap = require("@game/ReplicatedStorage/common/zap")

	local clones = {}

	zap.PreloadWeapons.On(function(player)
		local weapons = player.Weapons
		for _, name in weapons do
			wepConfig:StreamViewmodel(name):andThen(function(model)
				if model:IsA("Model") then
					local clone = model:Clone()
					clone.Name = name
					clone:PivotTo(CFrame.new(0, -1000, 0))
					clone.Parent = workspace

					table.insert(clones, clone)
				end
			end)
		end
	end)

	zap.ClearPreloadedWeapons.On(function(_)
		for _, clone in clones do
			clone:Destroy()
		end

		wepConfig:ClearCache()
	end)
end

return ViewmodelClient