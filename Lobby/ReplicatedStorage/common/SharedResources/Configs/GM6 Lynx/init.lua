local GM6Lynx = {
	Ammo = 5,
	StoredAmmo = 50,
	AmmoType = nil,

	Damage = 110,
	Multipliers = {
		Arms = 1.1,
		Torso = 1,
		Legs = 1.1,
		Head = 4,
	},

	Penetration = 6,
	PenetrationReduction = 0.91,

	FireMode = { "Semi-Auto" },

	DelayPerShot = 0.6315789473684211,

	BurstAmt = 3,
	BurstDelay = 0.1,

	ADSSpeed = 0.42,
	DrawSpeed = 0.25,
	HolsterSpeed = 0.25,

	ReloadTime = 4.5,
	ReloadTimeScale = 0.4,

	EmptyReloadTime = 6.576,
	EmptyReloadTimeScale = 0.5,

	EquippedWalkspeedChange = 0,
	HolsteredWalkspeedChange = 0,

	EquippedWalkspeedMultiplier = 0.75,
	HolsteredWalkspeedMultiplier = 0.9,

	AimFOVMultiplier = 0.233,

	BaseSpread = math.rad(25),

	CrouchSpreadReduction = nil,
	ProneSpreadReduction = nil,
	ADSSpreadReduction = 0.001,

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
		SoundId = "11947450575",
		Volume = 0.5,
	},
	SuppressorShootSingle = {
		SoundId = "10978329762",
		Volume = 0.5,
	},
	AutoLoop = nil,
	AutoLoopTail = nil,

	KeyFrameSounds = {
		bolt_forward = {
			SoundId = "18899814743",
			Volume = 1.7,
		},
		bolt_back = {
			SoundId = "18899812869",
			Volume = 1.7,
		},
		mag_in = {
			SoundId = "18899809022",
			Volume = 1.3,
		},
		mag_out = {
			SoundId = "18899807231",
			Volume = 1.8,
		},
		mag_tap = {
			SoundId = "515215936",
			Volume = 0.7,
		},
	},

	DeploySFX = nil,

	IsAPistol = false,

	UsePistolIcon = false,

	BulletCasing = "rifle",
	WorldScaleValue = 1,

	NewSkinsSystem = false,
	NewSkinsSystemBlacklist = {},

	DynamicFOVOffsetConstant = 2,
	AimDynamicFOVOffsetConstant = 0.5,
	Offset = CFrame.new(0.100000001, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	SprintOffset = CFrame.new(
		0, 0, -0.300000012,
		0.962250173, -0.0841859728, 0.258819044,
		-0.0299755037, 0.912392259, 0.408217907,
		-0.270510703, -0.400565982, 0.875426054
	),
	AimOffset = CFrame.new(),

	VerticalRecoil = 16,
	HorizontalRecoil = 5,

	AttachmentNodeData = require("@game/ReplicatedStorage/common/SharedResources/Attachments/Platforms/GM6_Mods"),

	Lense = true,
	Shadow = true,
}
local LocalPlayer = game:GetService("Players").LocalPlayer

local function getViewmodelModel(p)
	if not p or not p.Viewmodel then
		return nil
	end

	if p.Viewmodel.Model then
		return p.Viewmodel.Model
	end

	local flag = false
	if p.Viewmodel.ConfigLoaded and p.Viewmodel.ConfigLoaded.Wait then
		flag = true
		pcall(function()
			p.Viewmodel.ConfigLoaded:Wait()
		end)
	end

	if p.Viewmodel.Model then
		return p.Viewmodel.Model
	end

	local startTime = os.clock()
	while not p.IsDestroyed and not p.Viewmodel.Model and os.clock() - startTime < 6 do
		task.wait()
	end

	if not p.Viewmodel.Model and flag then
		warn("[GM6 Lynx] Viewmodel failed to load before OnEquipped finished")
	end

	return p.Viewmodel.Model
end

function GM6Lynx.VMImpulse(_, _, p, p2: number, p3: number, p4: number, p5: number, p6, _, p7)
	local v = math.random() - 0.5

	return
		p + math.random() * 0.02 * p7,
		p2 + 0.075,
		p3 + 0.75 + math.random() * 0.25,
		p4 + 0.1 - math.random() * 0.05,
		p5 + math.rad(v * 0.1 * p7),
		p6 + 0.01 * v * (p7 * 0.5)
end

function GM6Lynx.AttachedAttachment(instance, kind: string, _, _): boolean
	if kind == "Top Rail" then
		local weapon = instance:WaitForChild("Weapon")
		local _keyParts = instance:WaitForChild("KeyParts")
		local topRail_Hide = weapon:WaitForChild("Top Rail_Hide")

		for _, part in topRail_Hide:GetChildren() do
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
		end
	end
	return true
end

function GM6Lynx.OnEquipped(p)
	local Optics = require("@game/ReplicatedStorage/common/SharedResources/Attachments/AttachmentProperties/Optics")
	local viewmodelModel = getViewmodelModel(p)
	if not viewmodelModel then
		return
	end
	local weapon = viewmodelModel:WaitForChild("Weapon")
	local keyParts = viewmodelModel:WaitForChild("KeyParts")
	local topRail_Hide = weapon:WaitForChild("Top Rail_Hide")

	local handle = keyParts:WaitForChild("Handle")
	local sound = handle:FindFirstChildOfClass("Sound")

	if sound then
		sound:Play()
	end

	task.defer(function()
		repeat
			task.wait()
		until
			not viewmodelModel.Parent
			or viewmodelModel:FindFirstChild("Attachments")
				and #viewmodelModel:FindFirstChild("Attachments"):GetChildren() > 0
		if not viewmodelModel.Parent then
			return
		end
		for _, child in viewmodelModel:FindFirstChild("Attachments"):GetChildren() do
			if Optics[child.Name] then
				p.Config.HideScopeModel = nil
				return
			end
		end
	end)
	p.Config.HideScopeModel = topRail_Hide
end

return GM6Lynx