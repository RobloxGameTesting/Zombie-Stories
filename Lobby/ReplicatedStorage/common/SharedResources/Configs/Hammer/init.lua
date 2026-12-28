local Hammer = {
	Damage = 100,
	Multipliers = {
		Arms = 1,
		Torso = 1,
		Legs = 1,
		Head = 1.4,
	},

	Penetration = 1,
	PenetrationReduction = 0.5,

	MaxEnemiesPerSwing = 3,
	MaxHitsPerEnemy = 1,

	StaminaRequired = 9,
	StaminaUsed = 9,

	DelayPerShot = 0.8,
	HeavyDelayPerShot = 1.5,

	SwingStart = 0.4,
	SwingEnd = 0.6,
	SwingComboEnd = 1.9,

	HeavyStaminaRequired = 200,
	HeavyStaminaCost = 10,
	HeavySwingStart = 0.3,
	HeavySwingEnd = 1,
	HeavyChargeStaminaDrain = 0.25,
	ChargeTime = 0.5,

	BlockStaminaDrain = 0.1,

	ParryWindow = 0.2,
	BlockReduction = 0.5,

	ADSSpeed = 1,
	DrawSpeed = 1.5,
	HolsterSpeed = 1.5,

	IsMelee = true,

	HitRegLeniency = 10,

	SwingData = {
		Swing1 = {
			start = 0.4,
			num_rays = 20,
			raysbeforedelay = 4,
			delaytime = 0.01,
			max_dist = 9,
			min_dist = 8.5,
			yaw = -120,
			pitch = 0,
			direction = -1,
		},
		Swing2 = {
			start = 0.4,
			num_rays = 20,
			raysbeforedelay = 4,
			delaytime = 0.01,
			max_dist = 9,
			min_dist = 8.5,
			yaw = 120,
			pitch = 0,
			direction = -1,
		},
	},

	EquippedWalkspeedChange = 0,
	HolsteredWalkspeedChange = 0,

	EquippedWalkspeedMultiplier = 1,
	HolsteredWalkspeedMultiplier = 1,

	FirstDrawAnimation = nil,
	FirstDrawAnimationTime = nil,

	DrawAnimation = nil,
	DrawAnimationTime = nil,

	KeyFrameSounds = {
		Swing = {
			SoundId = "6767836089",
			Volume = 0.5,
		},
	},

	UnequipSFX = {
		SoundId = "481731911",
		Volume = 0.5,
	},

	DeploySFX = {
		SoundId = "5752235534",
		Volume = 0.5,
	},

	HitSFX = { ID = "3521554607", PlaybackSpeed = 0.9, Volume = 0.75 },

	BlockSFX = {
		SoundId = "9125670740",
		Volume = 0.5,
	},

	StartBlockSFX = {
		SoundId = "9116844753",
		Volume = 0.5,
	},

	NewSkinsSystem = false,
	NewSkinsSystemBlacklist = {},

	Parried = function(p)
		local parry = p.Viewmodel.Model.KeyParts.Parry
		parry.ParrySparks:Emit(math.random(10, 25))
		parry.Attachment.ParryLargeSparkParticles:Emit(1)
	end,

	Blocked = function(p)
		local parry = p.Viewmodel.Model.KeyParts.Parry
		parry.ParrySparks:Emit(math.random(10, 25))
	end,

	OffTargetDamageMult = 0.5,
}
local function getMainTarget(p, config, p2)
	local timesHitEnemy = p.TimesHitEnemy
	if timesHitEnemy.MainTarget then
		return timesHitEnemy.MainTarget
	end

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RaycastUtil = require(ReplicatedStorage.common.ZS_Framework.Modules.Utils.RaycastUtil)
	local ClassMirror = require(
		ReplicatedStorage.common:WaitForChild("NPCs_Shared"):WaitForChild("Utils"):WaitForChild("ClassMirror")
	)

	local currentCamera = workspace.CurrentCamera
	local swing1 = config.SwingData and (config.SwingData[p.PreviouslyPlayed or "Swing1"] or config.SwingData.Swing1)
	local max_dist = swing1 and swing1.max_dist or 9

	local standardCast = RaycastUtil.StandardCast(
		currentCamera.CFrame.Position,
		currentCamera.CFrame.LookVector * max_dist
	)

	local model = standardCast and standardCast.Instance:FindFirstAncestorWhichIsA("Model")
	local obj = model and ClassMirror:GetObjFromModel(model)
	timesHitEnemy.MainTarget = if obj then model else p2
	local v = obj or ClassMirror:GetObjFromModel(p2)
	timesHitEnemy.MainTargetUID = v and v.UID
	return timesHitEnemy.MainTarget
end

function Hammer.OnHit(p, p2, object)
	local offTargetDamageMult = object.Config.OffTargetDamageMult or 1
	if object.IsServer then
		local mainTarget = p and p.MeleeReg and p.MeleeReg.MainTarget
		if mainTarget ~= nil and object.Target and tostring(object.Target.UID) ~= tostring(mainTarget) then
			object:AddDamageMult(offTargetDamageMult)
		end
		return
	end
	if not p2 then
		return
	end
	if getMainTarget(p, object.Config, p2) ~= p2 then
		object:AddDamageMult(offTargetDamageMult)
	end
end

Hammer.DynamicFOVOffsetConstant = 3
Hammer.Offset = CFrame.new()
Hammer.SprintOffset = CFrame.new()

Hammer.CrouchAnimation = CFrame.new()

Hammer.BlockOffset = CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(10), 0, math.rad(3))

Hammer.HolsterCF = CFrame.new(0, -2, 3) * CFrame.Angles(math.rad(-25), 0, 0)

Hammer.AttachmentNodeData = require("@game/ReplicatedStorage/common/SharedResources/Attachments/Platforms/Hammer_Mods")

Hammer.Passives = {
	{
		Name = "Secondary Impact",
		Description = "Targets other than the main target take 50% damage from melee swings.",
	},
}

return Hammer