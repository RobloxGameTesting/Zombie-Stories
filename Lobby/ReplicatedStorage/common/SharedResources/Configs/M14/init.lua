return {
	Ammo = 30,
	StoredAmmo = 240,
	AmmoType = nil,

	Damage = 28,
	Multipliers = {
		Arms = 1,
		Torso = 1,
		Legs = 1,
		Head = 1.5,
	},

	Penetration = 1,
	PenetrationReduction = 0.6,

	FireMode = { "Semi-Auto" },
	DelayPerShot = 4 / 35,

	BurstAmt = nil,
	BurstDelay = nil,

	ADSSpeed = 1,
	DrawSpeed = 1,
	HolsterSpeed = 1,

	ReloadTime = 2.88,
	ReloadTimeScale = 1.25,

	EmptyReloadTime = 3.68,
	EmptyReloadTimeScale = 1.25,

	EquippedWalkspeedChange = 0,
	HolsteredWalkspeedChange = 0,

	EquippedWalkspeedMultiplier = 1,
	HolsteredWalkspeedMultiplier = 1,

	BaseSpread = math.rad(5),

	CrouchSpreadReduction = 0.5,
	ProneSpreadReduction = 0.1,
	ADSSpreadReduction = 0.15,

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
		SoundId = "1453748271",
		Volume = 0.25,
	},

	AutoLoop = nil,
	AutoLoopTail = nil,

	KeyFrameSounds = {
		mag_in = {
			SoundId = "421415910",
			Volume = 0.5,
		},
		mag_out = {
			SoundId = "268445237",
			Volume = 0.5,
		},
		bolt_pull = {
			SoundId = "936403709",
			Volume = 0.5,
		},
	},

	DeploySFX = nil,

	IsAPistol = false,

	UsePistolIcon = false,

	BulletCasing = "rifle",
	WorldScaleValue = 0.79792407422172,

	NewSkinsSystem = false,
	NewSkinsSystemBlacklist = {},

	DynamicFOVOffsetConstant = 4,
	AimDynamicFOVOffsetConstant = 0.1,
	Offset = CFrame.new(0, -0.25, 0.100000001, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	SprintOffset = CFrame.new(
		1, 0.200000003, 0,
		0.696706712, 0, 0.717356086,
		-0.142516658, 0.980066597, 0.138414249,
		-0.703056753, -0.198669329, 0.682818949
	),
	AimOffset = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),

	VerticalRecoil = 4.2,
	HorizontalRecoil = 3,

	AttachmentNodeData = require("@game/ReplicatedStorage/common/SharedResources/Attachments/Platforms/Base"),
}