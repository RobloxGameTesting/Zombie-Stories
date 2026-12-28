return {
	Ammo = 50,
	StoredAmmo = 300,
	AmmoType = nil,

	Damage = 20,
	Multipliers = {
		Arms = 0.9,
		Torso = 1,
		Legs = 0.9,
		Head = 1.7,
	},

	Penetration = 0,
	PenetrationReduction = 0.5,

	FireMode = {
		"Auto",
		"Semi-Auto",
	},
	DelayPerShot = 12 / 175,

	BurstAmt = nil,
	BurstDelay = nil,

	ADSSpeed = 1,
	DrawSpeed = 1,
	HolsterSpeed = 2,

	ReloadTime = 2.63,
	ReloadTimeScale = 1,

	EmptyReloadTime = 3.3,
	EmptyReloadTimeScale = 1,

	EquippedWalkspeedChange = 0,
	HolsteredWalkspeedChange = 0,

	EquippedWalkspeedMultiplier = 1,
	HolsteredWalkspeedMultiplier = 1,

	BaseSpread = math.rad(6),

	CrouchSpreadReduction = nil,
	ProneSpreadReduction = nil,
	ADSSpreadReduction = 1,

	MovementSpread = nil,
	AirSpread = 5,
	SlidingSpread = nil,
	DivingSpread = nil,

	ShootingSpreadIncrement = nil,
	ShootingSpreadDecay = 0.1,

	FirstDrawAnimation = "ReloadEmpty",
	FirstDrawAnimationTime = 1.6,

	DrawAnimation = nil,
	DrawAnimationTime = nil,

	ShootSingle = {
		SoundId = "87534588983395",
		Volume = 0.25,
	},
	SuppressorShootSingle = {
		SoundId = "90324824146898",
		Volume = 0.35,
	},
	AutoLoop = nil,
	AutoLoopTail = nil,

	KeyFrameSounds = {
		mag_in = {
			SoundId = "6380367588",
			Volume = 1,
		},
		mag_out = {
			SoundId = "92062852955327",
			Volume = 1,
		},
		bolt_back = {
			SoundId = "126252469119047",
			Volume = 0.85,
		},
		bolt_forward = {
			SoundId = "101491589336010",
			Volume = 0.85,
		},
		mag_smack = {
			SoundId = "123609441660673",
			Volume = 1,
		},
	},

	DeploySFX = {
		SoundId = "485606203",
		Volume = 0.4,
	},

	IsAPistol = false,

	UsePistolIcon = true,

	BulletCasing = "pistol",
	WorldScaleValue = 0.74079326160881,

	NewSkinsSystem = false,
	NewSkinsSystemBlacklist = {},

	LODModel = "DefaultSMG",

	DynamicFOVOffsetConstant = 1.5,
	AimDynamicFOVOffsetConstant = 1,
	Offset = CFrame.new(),
	SprintOffset = CFrame.new(
		0.75, -0.0500000007, -0.0500000007,
		0.696706712, 0, 0.717356086,
		-0.142516658, 0.980066597, 0.138414249,
		-0.703056753, -0.198669329, 0.682818949
	),
	AimOffset = CFrame.new(0, 0, -0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1),

	GripOffset = CFrame.new(-1, -0.75, 0.25) * CFrame.Angles(0, 0, math.rad(45)),

	RecoilRollSpeed = 30,

	VerticalRecoil = 2.55,
	HorizontalRecoil = 2.1,

	AttachmentNodeData = require("@game/ReplicatedStorage/common/SharedResources/Attachments/Platforms/P90_Mods"),

	AttachedAttachment = function(instance, kind: string, _, instance2): boolean
		local CollectionService = game:GetService("CollectionService")
		if kind == "Barrel" then
			local weapon = instance:FindFirstChild("Weapon")
			if weapon then
				instance2:AddTag("P90_Barrel")
				local muzzle_Hide = weapon:FindFirstChild("Muzzle_Hide")
				local muzzle_Show = weapon:FindFirstChild("Muzzle_Show")
				for k, instance3 in pairs({ muzzle_Hide, muzzle_Show }) do
					for _, descendant in pairs(instance3:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
							descendant.Transparency = if k == 1 then 1 else 0
						elseif
							descendant:IsA("Beam")
							or descendant:IsA("ParticleEmitter")
							or descendant:IsA("Trail")
						then
							descendant.Enabled = false
						end
					end
				end
			end
		elseif kind == "Muzzle" then
			local p90Barrels = CollectionService:GetTagged("P90_Barrel")
			local foundP90Barrel
			for _, p90Barrel in p90Barrels do
				if p90Barrel:IsDescendantOf(instance) then
					foundP90Barrel = p90Barrel
					break
				end
			end

			if foundP90Barrel then
				local muzzle_Hide = foundP90Barrel:FindFirstChild("Muzzle_Hide")
				local muzzle_Show = foundP90Barrel:FindFirstChild("Muzzle_Show")
				for k, instance3 in pairs({ muzzle_Hide, muzzle_Show }) do
					for _, descendant in pairs(instance3:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
							descendant.Transparency = if k == 1 then 1 else 0
						elseif
							descendant:IsA("Beam")
							or descendant:IsA("ParticleEmitter")
							or descendant:IsA("Trail")
						then
							descendant.Enabled = false
						end
					end
				end
			end
		end

		return true
	end,

	DetachedAttachment = function(instance, kind: string, _, _): boolean
		local CollectionService = game:GetService("CollectionService")
		if kind == "Barrel" then
			local weapon = instance:FindFirstChild("Weapon")
			if weapon then
				local muzzle_Hide = weapon:FindFirstChild("Muzzle_Hide")
				local muzzle_Show = weapon:FindFirstChild("Muzzle_Show")
				for k, instance2 in pairs({ muzzle_Hide, muzzle_Show }) do
					for _, descendant in pairs(instance2:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
							descendant.Transparency = if k == 1 then descendant:GetAttribute("Transparency") or 0 else 1
						end
					end
				end
			end
		elseif kind == "Muzzle" then
			local p90Barrels = CollectionService:GetTagged("P90_Barrel")
			local foundP90Barrel
			for _, p90Barrel in p90Barrels do
				if p90Barrel:IsDescendantOf(instance) then
					foundP90Barrel = p90Barrel
					break
				end
			end
			if foundP90Barrel then
				local muzzle_Hide = foundP90Barrel:FindFirstChild("Muzzle_Hide")
				local muzzle_Show = foundP90Barrel:FindFirstChild("Muzzle_Show")
				for k, instance2 in pairs({ muzzle_Hide, muzzle_Show }) do
					for _, descendant in pairs(instance2:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
							descendant.Transparency = if k == 1 then descendant:GetAttribute("Transparency") or 0 else 1
						end
					end
				end
			end
		end

		return true
	end,
}