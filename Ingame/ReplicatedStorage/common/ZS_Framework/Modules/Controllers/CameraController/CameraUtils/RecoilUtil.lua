local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local utils = parent2:WaitForChild("Utils")

local SpringUtil = require(utils:WaitForChild("SpringUtil"))
local LocalPlayerController = require(parent:WaitForChild("LocalPlayerController"))
local StatusCore = require(game.ReplicatedStorage.common.StatusCore)

local RecoilUtil = {}
RecoilUtil.__index = RecoilUtil

function RecoilUtil.new(weapon)
	local config = weapon.Config
	local self = {}
	self.Weapon = weapon

	self.ImpulsePitch = SpringUtil.new(0)
	self.ImpulsePitch.Target = 0
	self.ImpulsePitch.Speed = config.RecoilPitchSpeed or config.angularFrequency or 8
	self.ImpulsePitch.Damper = config.RecoilPitchDamp or config.dampingRatio or 0.6

	self.ImpulseYaw = SpringUtil.new(0)
	self.ImpulseYaw.Target = 0
	self.ImpulseYaw.Speed = config.RecoilYawSpeed or config.angularFrequency or 7
	self.ImpulseYaw.Damper = config.RecoilYawDamp or config.dampingRatio or 0.6

	self.ImpulseRoll = SpringUtil.new(0)
	self.ImpulseRoll.Target = 0
	self.ImpulseRoll.Speed = config.RecoilRollSpeed or config.angularFrequency or 15
	self.ImpulseRoll.Damper = config.RecoilRollDamp or config.dampingRatio or 0.6

	self.CameraPush = { 0, 0 }
	return setmetatable(self, RecoilUtil)
end

function RecoilUtil.RecoilImpulse(weapon, LocalPlayerController, p: number, p2, p3)
	local v = math.random() - 0.5

	return weapon + 0.03 * p2, LocalPlayerController + 0.02 * p3 * v, p + math.random(500, 1000) * 0.00008 * v
end

function RecoilUtil:Impulse()
	local config = self.Weapon.Config
	local recoilImpulse, v, v2
	local product = StatusCore.getWeaponMult(LocalPlayerController.States, config, "RecoilMult")
		* StatusCore.getStatMult(LocalPlayerController.States, "RecoilMult")
	local product2 = (config.VerticalRecoil or 3) * product
	local product3 = (config.HorizontalRecoil or 3) * product

	if config.RecoilImpulse then
		recoilImpulse, v, v2 = config.RecoilImpulse(
			self.Weapon, LocalPlayerController, self.ImpulsePitch.p, self.ImpulseYaw.p, self.ImpulseRoll.p, product2,
			product3
		)
	else
		recoilImpulse, v, v2 = RecoilUtil.RecoilImpulse(
			self.ImpulsePitch.p,
			self.ImpulseYaw.p,
			self.ImpulseRoll.p,
			product2,
			product3
		)
	end

	if config.RecoilMultiplier then
		if type(config.RecoilMultiplier) == "number" then
			recoilImpulse *= config.RecoilMultiplier
			v *= config.RecoilMultiplier
			v2 *= config.RecoilMultiplier
		elseif type(config.RecoilMultiplier) == "table" then
			recoilImpulse *= config.RecoilMultiplier[1]
			v *= config.RecoilMultiplier[2]
			v2 *= config.RecoilMultiplier[3]
		end
	end

	local recoilMultiplier
	if LocalPlayerController.States.Crouching or LocalPlayerController.States.Sliding then
		recoilMultiplier = self.Weapon.Config.CrouchRecoilMultiplier or 0.92
	elseif LocalPlayerController.States.Proning then
		recoilMultiplier = self.Weapon.Config.ProneRecoilMultiplier or 0.85
	else
		recoilMultiplier = self.Weapon.Config.StandardRecoilMultiplier or 1
	end

	recoilImpulse *= recoilMultiplier
	v *= recoilMultiplier
	v2 *= recoilMultiplier
	self.ImpulsePitch.p = recoilImpulse or self.ImpulsePitch.p
	self.ImpulseYaw.p = v or self.ImpulseYaw.p
	self.ImpulseRoll.p = v2 or self.ImpulseRoll.p + math.random(-1000, 1000) * 0.00007
end

return RecoilUtil