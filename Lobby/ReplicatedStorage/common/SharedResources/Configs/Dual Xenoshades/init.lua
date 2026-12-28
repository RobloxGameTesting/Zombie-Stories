local DualXenoshades = {}

DualXenoshades.FireMode = { "Auto" }
DualXenoshades.DelayPerShot = 4 / 27
DualXenoshades.Damage = 45

DualXenoshades.Multipliers = {
	Arms = 1,
	Torso = 1.5,
	Legs = 1,
	Head = 1.7,
}
DualXenoshades.ADSSpeed = 0.88
DualXenoshades.DrawSpeed = 0.75
DualXenoshades.HolsterSpeed = 0.75
DualXenoshades.Penetration = 3
DualXenoshades.PenetrationReduction = -1.1

DualXenoshades.LayeredSFXs = {
	["0"] = {
		{
			SoundId = "7432030294",
			Volume = 0.4,
		},
	},
}

DualXenoshades.ShootSingle = {
	SoundId = "13975566037",
	Volume = 0.5,
}
DualXenoshades.KeyFrameSounds = {
	BoltBack = {
		SoundId = "6977615287",
		Volume = 0.5,
	},
	BoltForward = {
		SoundId = "4537482895",
		Volume = 0.5,
	},
	MagOut = {
		SoundId = "7176529849",
		Volume = 0.5,
	},
	MagIn = {
		SoundId = "7176529220",
		Volume = 0.5,
	},
}
DualXenoshades.KeyFrameSounds = {
	MagOut = { 7176529849, 0.5 },
	MagIn = { 7176529220, 0.5 },
	BoltBack = { 6977615287, 0.5 },
	BoltForward = { 4537482895, 0.5 },
}
DualXenoshades.MuzzleModule = "Overheat"
DualXenoshades.Ammo = 44
DualXenoshades.StoredAmmo = 352
DualXenoshades.BaseSpread = math.rad(2)
DualXenoshades.ADSSpreadReduction = 0.2
DualXenoshades.ReloadTimeScale = 0.8
DualXenoshades.ReloadTime = 2.16
DualXenoshades.EmptyReloadTime = 2.64
DualXenoshades.EmptyReloadTimeScale = 0.8
DualXenoshades.IsAPistol = false
DualXenoshades.FirstDrawAnimation = "ReloadEmpty"
DualXenoshades.FirstDrawAnimationTime = 1

DualXenoshades.BarrelCount = 2
DualXenoshades.IsDualWieldedWeapon = true
local LocalPlayer = game:GetService("Players").LocalPlayer

local function impulsePlayer(vector3: Vector3, p: number): boolean
	local character = LocalPlayer.Character
	local LocalPlayerController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.LocalPlayerController)
	local physBall = LocalPlayerController.PhysBall
	local humanoidRootPart = character.HumanoidRootPart

	local function getMass(character)
		local mass = 0
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") and not part.Massless then
				mass += part.Mass
			end
		end
		return mass
	end

	local _states = LocalPlayerController.States

	if physBall.isActive then
		physBall.chasis:ApplyImpulse(vector3 * physBall.chasis.Mass * p)
	else
		humanoidRootPart:ApplyImpulse(vector3 * getMass(character) * p)
		return true
	end
	return false
end

local function decreaseStamina() -- 1 equivalent call inferred from this helper
	local LocalPlayerController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.LocalPlayerController)
	LocalPlayerController:DrainStamina(1.2, 5)
end

function DualXenoshades.CustomShouldFire(_): boolean
	local LocalPlayerController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.LocalPlayerController)
	return LocalPlayerController:GetStamina() > 0
end

local function createExplosion()
	local _ReplicatedStorage = game:GetService("ReplicatedStorage")
	local zap = require("@game/ReplicatedStorage/common/zap")

	local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
	local hp = PlayerHandler:WaitForPlayerState(LocalPlayer).HP

	if hp > 50 then
		print("explosion fired")
		zap.TriggerSelfExplosionEvent.Fire({ ExplosionType = "XenoHeal" })
	else
		print("didnt fire")
		zap.TriggerSelfExplosionEvent.Fire({ ExplosionType = "XenoDMG" })
	end
end

local lastTime = 0

function DualXenoshades.CustomShootAnimation(self)
	if not self.ShootAnim or self.ShootAnim > 2 then
		self.ShootAnim = 1
	end

	local shootAnim = self.ShootAnim > 1 and self.ShootAnim or ""

	self.Viewmodel:PlayAnimation("Shoot" .. shootAnim, 0, 1, 1)

	if not self.CachedEffects then
		self.CachedEffects = {}
	end

	local keyParts = self.Viewmodel.Model:FindFirstChild("KeyParts")
	local keyPart = keyParts and keyParts:FindFirstChild("Barrel" .. shootAnim)
	local barrelAttachment = keyPart and keyPart:FindFirstChild("BarrelAttachment")

	if barrelAttachment then
		if not self.CachedEffects["Barrel" .. shootAnim] then
			if not barrelAttachment:FindFirstChild("MuzzleModuleFX") then
				for _, child in self.Viewmodel.BarrelAttachment:GetChildren() do
					local clone = child:Clone()
					clone.Parent = barrelAttachment
				end
			end
			local children = barrelAttachment.MuzzleModuleFX:GetChildren()
			self.CachedEffects["Barrel" .. shootAnim] = children
		end

		self.Viewmodel.BarrelAttachment = barrelAttachment

		self.Viewmodel.MuzzleEffects = self.CachedEffects["Barrel" .. shootAnim]
	end
	self.ShootAnim += 1

	if self.Slot then
		local LocalPlayerController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.LocalPlayerController)
		local elapsed = os.clock() - lastTime

		if elapsed > 10.5 and LocalPlayerController:GetStamina() < 2 then
			lastTime = os.clock()
			createExplosion()
			local _currentCamera = workspace.CurrentCamera

			local _hrp = LocalPlayerController.hrp
		end
		decreaseStamina() -- inferred equivalent call
	end
end

function DualXenoshades.OnWeaponReload(p)
	p.Viewmodel.Animations.Shoot:Stop()
	p.Viewmodel.Animations.Shoot2:Stop()
end

DualXenoshades.CrouchAnimation = CFrame.new()

DualXenoshades.VerticalRecoil = 1
DualXenoshades.HorizontalRecoil = 4.95

DualXenoshades.Offset = CFrame.new()
DualXenoshades.SprintOffset = CFrame.new(0, 0.2, 0) * CFrame.Angles(-0.5, 0, 0)
DualXenoshades.AimOffset = CFrame.new(0, 0, 0.5)

return DualXenoshades