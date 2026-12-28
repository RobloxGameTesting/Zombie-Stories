local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local ZT_Zombie_Client = require(script.Parent.ZT_Zombie_Client)

local ZTSpikeZombieClient = {}
ZTSpikeZombieClient._ClassName = script.Name
ZTSpikeZombieClient.__index = ZTSpikeZombieClient
setmetatable(ZTSpikeZombieClient, ZT_Zombie_Client)

function ZTSpikeZombieClient.new(p)
	local ZT_Zombie_Client2 = ZT_Zombie_Client.new(p)
	setmetatable(ZT_Zombie_Client2, ZTSpikeZombieClient)

	ZT_Zombie_Client2.AnimationInfo.Attack = {
		Id = "rbxassetid://14842115815",
		Priority = Enum.AnimationPriority.Movement,
	}

	ZT_Zombie_Client2.BaseModel = npcModels.ZT_SpikeZombie
	ZT_Zombie_Client2.HealthBarName = "Spike Zombie"

	return ZT_Zombie_Client2
end

function ZTSpikeZombieClient.ShowVariantVFX(data)
	local _model = data.Model
	local hrp = data.HRP

	local attachment = Instance.new("Attachment")
	attachment.Name = "Attachment"
	attachment.WorldAxis = Vector3.new(-1, -4.51e-6, -6.79e-6)
	attachment.WorldCFrame = CFrame.new(
		-0.247886658, 0.738235235, -0.0926361084,
		-1, -4.51136248e-6, 6.78747938e-6,
		-4.51133792e-6, 1, 3.60614013e-6,
		-6.78749575e-6, 3.60610943e-6, -1
	)
	attachment.WorldSecondaryAxis = Vector3.new(-4.51e-6, 1, 3.61e-6)

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "8x8-flippook-smoke"
	particleEmitter.Brightness = 5
	particleEmitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(139, 139, 139)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 139, 139)),
	})
	particleEmitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8
	particleEmitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	particleEmitter.Lifetime = NumberRange.new(1)
	particleEmitter.Rate = 2
	particleEmitter.LockedToPart = true
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 4),
		NumberSequenceKeypoint.new(1, 4),
	})
	particleEmitter.Speed = NumberRange.new(1)
	particleEmitter.Texture = "rbxassetid://8073306083"
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.0556, 0.845),
		NumberSequenceKeypoint.new(0.111, 0.708),
		NumberSequenceKeypoint.new(0.167, 0.589),
		NumberSequenceKeypoint.new(0.222, 0.488),
		NumberSequenceKeypoint.new(0.278, 0.406),
		NumberSequenceKeypoint.new(0.333, 0.341),
		NumberSequenceKeypoint.new(0.389, 0.294),
		NumberSequenceKeypoint.new(0.444, 0.266),
		NumberSequenceKeypoint.new(0.5, 0.256),
		NumberSequenceKeypoint.new(0.556, 0.265),
		NumberSequenceKeypoint.new(0.611, 0.292),
		NumberSequenceKeypoint.new(0.667, 0.337),
		NumberSequenceKeypoint.new(0.722, 0.401),
		NumberSequenceKeypoint.new(0.778, 0.483),
		NumberSequenceKeypoint.new(0.833, 0.585),
		NumberSequenceKeypoint.new(0.889, 0.704),
		NumberSequenceKeypoint.new(0.944, 0.843),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.ZOffset = 1
	particleEmitter.Parent = attachment

	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Name = "8x8-flippook-smoke"
	particleEmitter2.Brightness = 50
	particleEmitter2.LockedToPart = true
	particleEmitter2.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
	})
	particleEmitter2.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8
	particleEmitter2.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	particleEmitter2.Lifetime = NumberRange.new(1)
	particleEmitter2.LightEmission = 1
	particleEmitter2.Rate = 2
	particleEmitter2.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 3),
		NumberSequenceKeypoint.new(1, 3),
	})
	particleEmitter2.Speed = NumberRange.new(1)
	particleEmitter2.Texture = "rbxassetid://8073306083"
	particleEmitter2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.499, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter2.ZOffset = 1
	particleEmitter2.Parent = attachment

	local pointLight = Instance.new("PointLight")
	pointLight.Name = "PointLight"
	pointLight.Range = 6
	pointLight.Color = Color3.fromRGB(255, 0, 0)
	pointLight.Parent = attachment

	data.Died:Once(function()
		pointLight.Enabled = false
		particleEmitter.Enabled = false
		particleEmitter2.Enabled = false
	end)

	attachment.Parent = hrp
end

return ZTSpikeZombieClient