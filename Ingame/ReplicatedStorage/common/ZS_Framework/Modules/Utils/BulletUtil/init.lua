local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")

local common = ReplicatedStorage.common

local Ignore = workspace:WaitForChild("Ignore")
local Terrain = workspace:WaitForChild("Terrain")
local Resources = script:WaitForChild("Resources")
local Beam = Resources:WaitForChild("Beam")
local ImpactPart = Resources:WaitForChild("ImpactPart")

local BloodVFX = require("@self/BloodVFX")

local CurrentCamera = workspace.CurrentCamera

local materialSet = {
	[Enum.Material.Asphalt] = true,
	[Enum.Material.Basalt] = true,
	[Enum.Material.Brick] = true,
	[Enum.Material.Cobblestone] = true,
	[Enum.Material.CrackedLava] = true,
	[Enum.Material.Glacier] = true,
	[Enum.Material.Grass] = true,
	[Enum.Material.Ground] = true,
	[Enum.Material.Ice] = true,
	[Enum.Material.LeafyGrass] = true,
	[Enum.Material.Limestone] = true,
	[Enum.Material.Mud] = true,
	[Enum.Material.Pavement] = true,
	[Enum.Material.Rock] = true,
	[Enum.Material.Salt] = true,
	[Enum.Material.Sand] = true,
	[Enum.Material.Sandstone] = true,
	[Enum.Material.Slate] = true,
	[Enum.Material.Snow] = true,
	[Enum.Material.WoodPlanks] = true,
}

local PartCache = require(common:WaitForChild("PartCache"))
local Settings = require(common.Settings)
local Fusion = require(game:GetService("ReplicatedStorage").Packages.Fusion)
local peek = Fusion.peek
local ClassMirror = require(
	game.ReplicatedStorage.common:WaitForChild("NPCs_Shared"):WaitForChild("Utils"):WaitForChild("ClassMirror")
)
local Encoder_Util = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/Encoder_Util")

local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local partCache = PartCache.new(ImpactPart, 50, Ignore)

local particleQuality = peek(Settings.Graphics.ParticleQuality)
local tweens = {}

local function isInView(position: Vector3, p: number): boolean
	local lookVector = CurrentCamera.CFrame.LookVector
	local offset = position - CurrentCamera.CFrame.Position

	local v = CurrentCamera.FieldOfView + 2
	local angle = math.floor(math.deg(offset.Unit:Angle(lookVector)))

	if v >= angle then
		local offset2 = game.Players.LocalPlayer.Character
			and game.Players.LocalPlayer.Character.PrimaryPart
			and position - game.Players.LocalPlayer.Character.PrimaryPart.Position
			or offset
		local vector3 = Vector3.new(offset2.X, 0, offset2.Z)
		local magnitude = vector3.Magnitude

		return magnitude <= p
	end

	return false
end

Settings.SettingsChanged:Connect(function()
	particleQuality = peek(Settings.Graphics.ParticleQuality)
end)

local BulletUtil = {}

BulletUtil.BloodQueue = {}

function BulletUtil:BulletTrail(attachment1, worldPosition, p, p2)
	if not peek(Settings.Graphics.BulletTracers) then
		return
	end

	attachment1 = attachment1 or game.Players.LocalPlayer.Character.Head.FaceFrontAttachment

	local beamClone

	if p then
		if p.CustomTrailVFX then
			p.CustomTrailVFX(attachment1, worldPosition)
			return
		end
		beamClone = Beam:Clone()

		if p.Properties then
			for k, property in p.Properties do
				beamClone[k] = property
			end
		end
	else
		beamClone = Beam:Clone()
	end

	if p2 then
		beamClone.Color = if typeof(p2) == "Color3" then ColorSequence.new(p2) else p2
	end

	local attachment = Instance.new("Attachment")
	attachment.Parent = Terrain
	attachment.WorldPosition = worldPosition
	beamClone.Attachment0 = attachment
	beamClone.Attachment1 = attachment1
	beamClone.Parent = Terrain
	task.delay(0.07, function()
		beamClone:Destroy()
		attachment:Destroy()
	end)
end

function BulletUtil:BloodNPC(data, p: string, key: string, p2)
	if game:GetService("GuiService"):IsTenFootInterface() then return end
	local obj = ClassMirror:GetObjFromId(p)
	if obj then
		if not obj.UIDTable or not obj.UIDTable[key] then return end
		local entry = obj.UIDTable[key]
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. (data.HitSFX and data.HitSFX.ID or "358942915")
		sound.PlaybackSpeed = (data.HitSFX and data.HitSFX.PlaybackSpeed or 1) + math.random(-100, 100) * 0.002
		if data.HitSFX and data.HitSFX.Volume then
			sound.Volume = data.HitSFX.Volume
		elseif data.IsShotgun then
			sound.Volume = 1.5
		else
			sound.Volume = 1.5
		end
		if entry.Parent then
			sound.Parent = entry.Name == "Head" and entry.Parent.HumanoidRootPart or entry
			sound:Play()
		end

		if particleQuality == 1 then
			return
		end

		if data.CustomHitVFX then
			local vector3
			if p2 then
				local x, y, z = Encoder_Util.DecodePositioningData(p2)
				vector3 = Vector3.new(x, y, z)
			end

			data.CustomHitVFX(entry, vector3)
		else
			local vector3

			if p2 then
				local x, y, z = Encoder_Util.DecodePositioningData(p2)
				vector3 = Vector3.new(x, y, z)
			end

			table.insert(BulletUtil.BloodQueue, { entry, vector3 })
		end
	end
end

function BulletUtil:MakeImpact(p, data, data2, flag)
	if data and not data.Instance and not data2 then return end

	local part0, c0
	local material

	if data then
		part0 = data.Instance

		if not part0 then return end

		material = data.Instance.Material

		local position = data.Position
		local normal = data.Normal
		c0 = part0.CFrame:ToObjectSpace(CFrame.new(position, position + normal))
	else
		part0 = data2.h
		local position, v, s = data2.r, data2.p, data2.s

		if not part0 then return end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
		raycastParams.FilterDescendantsInstances = { part0 }
		raycastParams.IgnoreWater = true

		if not position and not v then
			position = Vector3.new()
		end

		if position then
			v = part0.CFrame:ToWorldSpace(CFrame.new(position)).Position
		end

		local raycastResult = workspace:Raycast(s, (v - s).Unit * 1000, raycastParams)

		if not raycastResult or not raycastResult.Position then
			return
		end

		local raycastResultPosition = raycastResult.Position
		local normal = raycastResult.Normal
		c0 = part0.CFrame:ToObjectSpace(CFrame.new(raycastResultPosition, raycastResultPosition + normal))
	end

	if not peek(Settings.Graphics.BulletHoles) then
		return c0
	end

	local part = partCache:GetPart()
	part.Size = Vector3.new(0.05, 0.05, 0.05)
	part.Decal.Texture = "rbxassetid://64291961"
	part.Decal.Transparency = 0

	local weld

	if flag then
		part.Anchored = true
		part.Decal.Transparency = 1
		part.CFrame = part0.CFrame * c0
	else
		weld = Instance.new("Weld")
		weld.Part0 = part0
		weld.Part1 = part
		weld.C0 = c0
		weld.Parent = part

		part.Anchored = false
	end

	local lerped
	if part0 == workspace.Terrain and material and materialSet[material] then
		lerped = workspace.Terrain:GetMaterialColor(material):Lerp(Color3.new(1, 1, 1), 0.5)
	else
		lerped = part0.Color:lerp(Color3.new(1, 1, 1), 0.5)
	end

	local sound = part.Sound

	if part0 and part0 ~= workspace.Terrain then
		local part0Material = part0.Material
		if
			part0Material == Enum.Material.Metal
			or part0Material == Enum.Material.Neon
			or part0Material == Enum.Material.CorrodedMetal
			or part0Material == Enum.Material.DiamondPlate
		then
			sound.SoundId = "rbxassetid://142082170"
		elseif part0Material == Enum.Material.Wood or part0Material == Enum.Material.WoodPlanks then
			sound.SoundId = "rbxassetid://142082171"
		elseif
			part0Material == Enum.Material.Grass
			or part0Material == Enum.Material.Sand
			or part0Material == Enum.Material.Pebble
			or part0Material == Enum.Material.Snow
			or part0Material == Enum.Material.Ground
		then
			sound.SoundId = "rbxassetid://4427231299"
		else
			sound.SoundId = "rbxassetid://142082166"
		end
	else
		sound.SoundId = "rbxassetid://142082166"
	end

	local parent = part0.Parent
	local parent2
	if parent then
		parent2 = parent.Parent
	end
	local impactSFX, impactTextureGun
	if parent then
		impactSFX = parent:GetAttribute("ImpactSFX")
		if not impactSFX and parent2 then
			impactSFX = parent2:GetAttribute("ImpactSFX")
		end
		if not p.isMelee then
			impactTextureGun = parent:GetAttribute("ImpactTextureGun")
			if not impactTextureGun and parent2 then
				impactTextureGun = parent2:GetAttribute("ImpactTextureGun")
			end
		end
	end
	if impactSFX then
		sound.SoundId = impactSFX
	end
	if impactTextureGun then
		part.Decal.Texture = impactTextureGun
	end

	if p.IsMelee then
		part.Decal.Transparency = 1
	end

	sound:Stop()
	sound:Play()

	part.Emitter1.Color = ColorSequence.new(lerped:lerp(Color3.new(1, 1, 1), 0.5))
	part.Emitter2.Color = ColorSequence.new(lerped)

	local currentParticleQuality = particleQuality

	local clientCPULoad = game.Players.LocalPlayer:GetAttribute("ClientCPULoad") or 0
	if clientCPULoad >= 25 then
		currentParticleQuality = 1
	end

	if isInView(part.Position, 150) then
		local count = 0
		if currentParticleQuality == 4 then
			count = math.random(10, 20)
			part.Emitter2:Emit(count)
		elseif currentParticleQuality == 3 then
			count = 3
			part.Emitter2:Emit(count)
		elseif currentParticleQuality == 2 then
			count = 3
			part.Emitter2:Emit(1)
		end

		part.Emitter1:Emit(count)
	end

	if currentParticleQuality >= 3 and weld then
		if not tweens[part] then
			tweens[part] = TweenService:Create(part.Decal, tweenInfo, { Transparency = 1 })
		end
		tweens[part]:Play()

		local completedConnection

		completedConnection = tweens[part].Completed:Connect(function(_)
			weld:Destroy()
			part.Anchored = true
			partCache:ReturnPart(part)
			completedConnection:Disconnect()
			completedConnection = nil
		end)
	else
		task.delay(3, function()
			if weld then
				weld:Destroy()
			end
			part.Anchored = true
			partCache:ReturnPart(part)
		end)
	end

	return c0
end

local count = 0

game:GetService("RunService").Heartbeat:Connect(function(_: number)
	local len = #BulletUtil.BloodQueue
	if len > 0 then
		local count2 = 0
		for _, list in BulletUtil.BloodQueue do
			count2 += 1

			if count2 > 24 then
				break
			end

			table.remove(BulletUtil.BloodQueue, 1)

			local parent, position = table.unpack(list)

			local bloodVFX = BloodVFX()
			bloodVFX.Parent = parent
			bloodVFX.Position = position or Vector3.zero

			count += 1

			bloodVFX.Destroying:Once(function()
				count -= 1
			end)

			local sum = len + count

			local v = if sum > 50 then 0.1 elseif sum > 10 then 0.25 else 1

			local product = v * (0.25 * particleQuality)

			local count3 = math.ceil(math.random(10, 15) * product)
			local count4 = math.ceil(math.random(5, 8) * product)

			Debris:AddItem(bloodVFX, 2)

			local smoke, dots = bloodVFX.Smoke, bloodVFX.Dots
			if particleQuality > 2 then
				dots:Emit(count3)
			end
			smoke:Emit(count4)
		end
	end
end)

return BulletUtil