local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local parent = script.Parent

local Janitor = require(ReplicatedStorage.common:WaitForChild("Janitor"))
local AttachmentSystem = require(
	ReplicatedStorage.common.SharedResources:WaitForChild("Attachments"):WaitForChild("AttachmentSystem")
)
local DamageFalloffUtil = require(ReplicatedStorage.common.NPCs_Shared.Utils.DamageFalloffUtil)
local SlashTrailUtil = require(parent.Parent.Utils.SlashTrailUtil)
local IdleTrackWait = require(parent.Parent.Utils.IdleTrackWait)

local WorldViewmodel = {}
WorldViewmodel.__index = WorldViewmodel

function WorldViewmodel.new(model, weapon)
	local self = {}
	setmetatable(self, WorldViewmodel)

	self.Model = model
	self.Weapon = weapon

	self.Janitor = Janitor.new()

	setupViewmodel(self)

	return self
end

function WorldViewmodel:Destroy()
	self.IsDestroyed = true
	self.Model:Destroy()
	local janitor = self.Janitor
	if janitor then
		janitor:Destroy()
		self.Janitor = nil
	end
end

function WorldViewmodel:Shoot() end

function WorldViewmodel.StopAnimation(p, key: string, p2: number?)
	if p.Animations[key] then
		p.Animations[key]:Stop(p2)
	end
end

function WorldViewmodel.PlayAnimation(p, key: string, ...)
	local v, v2, v3 = unpack({ ... })
	v = v or 0
	v2 = v2 or 1
	v3 = v3 or 1

	if p.Animations[key] then
		p.Animations[key]:Play(v, v2, v3)
	else
		warn("[Viewmodel] Could not play animation " .. key)
	end
end

function createVM(model)
	local name = model.Model.Name
	local model2 = model.Model
	if model2 then
		for i = 1, model.Weapon.Config.BarrelCount or 1 do
			local instance = model2:WaitForChild("KeyParts"):FindFirstChild("Barrel" .. (i > 1 and i or ""))
				or model2.KeyParts.Handle
			if not instance:FindFirstChild("BarrelAttachment") then
				local barrelAttachment = Instance.new("Attachment")
				barrelAttachment.Name = "BarrelAttachment"
				barrelAttachment.Parent = instance
				for _, child in instance:GetChildren() do
					if
						child:IsA("ParticleEmitter")
						or child:IsA("Light")
						or child:IsA("Attachment") and child ~= barrelAttachment
					then
						child.Parent = barrelAttachment
					end
				end
			end
		end

		local humanoidRootPart = model2:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then
			warn("[Viewmodel]: Could not find HumanoidRootPart for weapon: " .. name)
			return
		end

		local animationController = model2:FindFirstChildWhichIsA("AnimationController")
		if not animationController then
			animationController = Instance.new("AnimationController")
			animationController.Parent = model2
		end
		local animator = animationController:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = animationController
		end
		for _, v in model2:QueryDescendants("BasePart") do
			v.CastShadow = false
		end
		return model2, humanoidRootPart, animator
	end
	warn("[Viewmodel] Could not find viewmodel for weapon: " .. name)
end

function loadAnimations(model, animator, animations)
	local tracksByName = {}
	for _, animation in pairs(animations:GetChildren()) do
		if animation:IsA("Animation") then
			local track = animator:LoadAnimation(animation)
			track.Looped = animation.Name == "Idle"

			model.Janitor:Add(track, "Destroy")
			model.Janitor:Add(
				track.KeyframeReached:Connect(function(keyframeName)
					if model.Weapon.Config.KeyFrameSounds[keyframeName] then
						local sound = Instance.new("Sound")
						sound.SoundId = "rbxassetid://"
							.. (
								model.Weapon.Config.KeyFrameSounds[keyframeName][1]
								or model.Weapon.Config.KeyFrameSounds[keyframeName].SoundId
							)
						sound.Volume = model.Weapon.Config.KeyFrameSounds[keyframeName][2]
							or model.Weapon.Config.KeyFrameSounds[keyframeName].Volume
						sound.Parent = model.PrimaryPart
						sound:Play()
						game.Debris:AddItem(sound, 10)
					end
					if not model.Weapon.LowPolyMode then
						if model.Weapon.Config.OnKeyframeReached then
							model.Weapon.Config.OnKeyframeReached(keyframeName, model.Weapon)
						end
						if model.Weapon.Config.CustomKF then
							model.Weapon.Config.CustomKF(keyframeName, model.Model, model.Weapon.Config)
						end
					end
				end),
				"Disconnect"
			)

			tracksByName[animation.Name] = track
		end
	end
	if tracksByName.Idle then
		tracksByName.Idle:Play()
	else
		local idle = model.Weapon.Config.IsMelee and animations.Swing1:Clone()
			or model.Weapon.Config.UsesLoadLoop and animations.LoadStart:Clone()
			or animations.Reload:Clone()

		idle.Name = "Idle"
		local track = animator:LoadAnimation(idle)
		track.Looped = true
		local result = IdleTrackWait.await(track, {
			isCancelled = function()
				return model.IsDestroyed or model.Weapon.IsDestroyed
			end,
			assetId = idle.AnimationId,
			label = model.Weapon.WeaponData.Name,
		})
		if result == "cancelled" then
			track:Destroy()
			return nil
		end
		model.Janitor:Add(track, "Destroy")
		track:Play()
		if result == "loaded" then
			track.TimePosition = track.Length
		end
		track:AdjustSpeed(0)
		if result == "timeout" and model.Janitor then
			local result2 = IdleTrackWait.bindLateLoad(track, function()
				if not model.IsDestroyed and not model.Weapon.IsDestroyed then
					track.TimePosition = track.Length
					track:AdjustSpeed(0)
				end
			end)
			if result2 then
				model.Janitor:Add(result2, "Disconnect")
			end
		end
		tracksByName.Idle = track
	end

	if tracksByName.IdleLayer then
		tracksByName.IdleLayer:Play()
	end
	return tracksByName
end

function setupViewmodel(model)
	local vm, primaryPart, animator = createVM(model)

	model.Model = vm
	model.PrimaryPart = primaryPart

	model.Barrel = vm:WaitForChild("KeyParts"):FindFirstChild("Barrel") or vm.KeyParts:FindFirstChild("Handle")
	model.BarrelAttachment = model.Barrel:WaitForChild("BarrelAttachment", 5)
	if not model.BarrelAttachment then
		error("[WorldViewmodel] Missing BarrelAttachment for weapon: " .. tostring(model.Weapon.WeaponId))
	end

	model.Aimpart = vm.KeyParts:FindFirstChild("Aimpart")

	model.Animator = animator

	vm.Parent = workspace.Ignore
	model.Animations = loadAnimations(model, animator, vm:WaitForChild("Animations"))
	if model.IsDestroyed or model.Animations == nil then
		return
	end
	vm.Parent = nil
	model.Animations.Idle.Priority = Enum.AnimationPriority.Core

	if model.Weapon.Config.MuzzleModule then
		local moduleScript = ReplicatedStorage.common.SharedResources.MuzzleFlash[model.Weapon.Config.MuzzleModule]
		moduleScript.Effects.MuzzleModuleFX:Clone().Parent = model.BarrelAttachment
		model.MuzzleModule = require(moduleScript)
	end

	if model.Weapon.Mods then
		AttachmentSystem.DressWeapon(
			vm.Name,
			model.Weapon.Mods,
			model.Weapon.Config.AttachmentNodeData,
			vm,
			function(_, p, moduleScript)
				local object
				if moduleScript then
					object = require(moduleScript).new(p, model.Weapon.Config, model)
					if object.SettingChanges then
						for k, barrelAttachment in object.SettingChanges do
							if
								k == "Damage"
								and model.Weapon.Config.DamageDropoff
								and not object.SettingChanges.DamageDropoff
							then
								model.Weapon.Config.DamageDropoff = DamageFalloffUtil.RescaleDropoff(
									model.Weapon.Config.DamageDropoff,
									model.Weapon.Config.Damage,
									barrelAttachment
								)
							end
							model.Weapon.Config[k] = barrelAttachment
							if k == "BarrelAttachment" then
								for _, child in model.BarrelAttachment:GetChildren() do
									child.Parent = barrelAttachment
								end
								model.BarrelAttachment = barrelAttachment
							elseif k == "MuzzleModule" then
								model.BarrelAttachment:ClearAllChildren()
								local moduleScript2 = ReplicatedStorage.common.SharedResources.MuzzleFlash[model.Weapon.Config.MuzzleModule]
								moduleScript2.Effects.MuzzleModuleFX:Clone().Parent = model.BarrelAttachment
								model.MuzzleModule = require(moduleScript2)
							end
						end
					end
				end
				return object
			end,
			true
		):expect()
		if model.IsDestroyed then
			return
		end
	end

	model.ViewmodelLoaded = true

	if model.Weapon.Config.IsMelee then
		SlashTrailUtil.CollectDeferred(model, vm)
	end
end

return WorldViewmodel