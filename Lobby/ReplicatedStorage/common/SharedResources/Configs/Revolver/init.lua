return {
	Ammo = 6,
	StoredAmmo = 36,
	AmmoType = nil,

	Damage = 55,
	Multipliers = {
		Arms = 1,
		Torso = 1,
		Legs = 1,
		Head = 2,
	},

	Penetration = 1,
	PenetrationReduction = 1,

	FireMode = { "Semi-Auto" },
	DelayPerShot = 2 / 3,

	BurstAmt = nil,
	BurstDelay = nil,

	ADSSpeed = 1.5,
	DrawSpeed = 1,
	HolsterSpeed = 1,

	ReloadTime = 2,
	ReloadTimeScale = 1,

	EmptyReloadTime = 2,
	EmptyReloadTimeScale = 1,

	EquippedWalkspeedChange = 0,
	HolsteredWalkspeedChange = 0,

	EquippedWalkspeedMultiplier = 1,
	HolsteredWalkspeedMultiplier = 1,

	BaseSpread = math.rad(2),

	CrouchSpreadReduction = nil,
	ProneSpreadReduction = nil,
	ADSSpreadReduction = 0.2,

	MovementSpread = nil,
	AirSpread = nil,
	SlidingSpread = nil,
	DivingSpread = nil,

	ShootingSpreadIncrement = nil,
	ShootingSpreadDecay = nil,

	FirstDrawAnimation = nil,
	FirstDrawAnimationTime = nil,

	DrawAnimation = nil,
	DrawAnimationTime = nil,

	ShootSingle = {
		SoundId = "6784287172",
		Volume = 0.3,
	},

	AutoLoop = nil,
	AutoLoopTail = nil,

	KeyFrameSounds = {
		cylinder_close = {
			SoundId = "657519674",
			Volume = 0.5,
		},

		bullets_out = {
			SoundId = "1252000087",
			Volume = 0.5,
		},

		bullets_in = {
			SoundId = "504956429",
			Volume = 0.5,
		},
		open_cylinder = {
			SoundId = "504956498",
			Volume = 0.5,
		},
	},

	DeploySFX = nil,

	IsAPistol = true,

	UsePistolIcon = false,

	BulletCasing = "pistol",
	WorldScaleValue = 1.0884040867415,

	NewSkinsSystem = false,
	NewSkinsSystemBlacklist = {},

	DynamicFOVOffsetConstant = 2,
	AimDynamicFOVOffsetConstant = 0.5,
	Offset = CFrame.new(0.100000001, -0.150000006, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	SprintOffset = CFrame.new(
		-0.300000012, 0, -0.300000012,
		0.962250173, -0.0841859728, 0.258819044,
		-0.0299755037, 0.912392259, 0.408217907,
		-0.270510703, -0.400565982, 0.875426054
	),
	AimOffset = CFrame.new(0, 0, 0.100000001, 1, 0, 0, 0, 1, 0, 0, 0, 1),

	CustomKF = function(kind: string, instance, p)
		local _storedAmmo = p.StoredAmmo
		local ammo = p.Ammo
		if kind == "shell_in" then
			for i = 1, 6 do
				if instance.KeyParts.Shells["Shell" .. i].Transparency == 1 then
					instance.KeyParts.Shells["Shell" .. i].Transparency = 0
					return
				end
			end
		elseif kind == "loadStopStarted" then
			local keyParts = instance:WaitForChild("KeyParts")
			local shells = keyParts:WaitForChild("Shells")
			local _ = 6 - ammo
			for i = 1, 6 do
				if i > ammo then
					shells["Shell" .. i].Transparency = 1
				else
					shells["Shell" .. i].Transparency = 0
				end
			end
		elseif kind == "bullets_out2" then
			local keyParts = instance:WaitForChild("KeyParts")
			local shells = keyParts:WaitForChild("Shells")
			local _ = 6 - ammo
			for i = 1, 6 do
				if ammo < i then
					shells["Shell" .. i].Transparency = 1
				end
			end
		end
	end,

	CustomEquip = function(p: number, instance)
		local keyParts = instance:WaitForChild("KeyParts")
		local shells = keyParts:WaitForChild("Shells")
		local _ = 6 - p
		for i = 1, 6 do
			if i > p then
				shells["Shell" .. i].Transparency = 1
			else
				shells["Shell" .. i].Transparency = 0
			end
		end
	end,

	VerticalRecoil = 18,
	HorizontalRecoil = 10,

	AttachmentNodeData = require("@game/ReplicatedStorage/common/SharedResources/Attachments/Platforms/Revolver_Mods"),
}