local Utils = script.Parent.Parent.Parent.Parent.Utils
local SpringUtil = require(Utils.SpringUtil)
local PointRotationUtil = require("./PointRotationUtil")
local Controllers = script.Parent.Parent.Parent.Parent.Controllers
local LocalPlayerController = require(Controllers:WaitForChild("LocalPlayerController"))
local StatusCore = require(game.ReplicatedStorage.common.StatusCore)

local cframe = CFrame.new(0.588401794, 0.546500206, -4.0329895)

local function null(x): boolean -- 5 equivalent calls inferred from this helper
	return x <= 0.0001 and x >= -0.0001
end

local class = {}
class.__index = class

local dict = {}

function class.new(weapon)
	local self = setmetatable({}, class)

	self.Weapon = weapon

	self.SpringPos = SpringUtil.new(Vector3.new())
	self.SpringPos.Target = Vector3.new()
	self.SpringPos.Speed = 15
	self.SpringPos.Damper = 0.6

	self.SpringRot = SpringUtil.new(Vector3.new())
	self.SpringRot.Target = Vector3.new()
	self.SpringRot.Speed = 7
	self.SpringRot.Damper = 0.6

	self.BackImpulse = CFrame.new()

	dict[weapon] = self
	return self
end

function class.getOrCreate(weapon)
	if not dict[weapon] then
		return class.new(weapon)
	end
	return dict[weapon]
end

function class.remove(key)
	dict[key] = nil
end

function class.VMImpulse(x, y, z, x2, y2, z2, verticalRecoil, horizontalRecoil)
	local v = math.random() - 0.5

	return
		x + math.random() * 0.02 * horizontalRecoil,
		math.min(y + 0.075 * verticalRecoil, 0.3),
		math.min(z + 0.09 + math.random() * 0.01 * horizontalRecoil * verticalRecoil, 0.6),
		math.min(x2 + 0.015 * verticalRecoil, 0.06),
		y2 + math.rad(v * 0.1 * horizontalRecoil),
		z2 + 0.01 * v * (horizontalRecoil * 0.5)
end

function class:Impulse()
	local config = self.Weapon.Config
	local x = self.SpringPos.Position.X
	local y = self.SpringPos.Position.Y
	local z = self.SpringPos.Position.Z
	local x2 = self.SpringRot.Position.X
	local y2 = self.SpringRot.Position.Y
	local z2 = self.SpringRot.Position.Z
	local verticalRecoil, horizontalRecoil = config.VerticalRecoil, config.HorizontalRecoil
	if verticalRecoil and horizontalRecoil then
		local product = StatusCore.getWeaponMult(LocalPlayerController.States, config, "RecoilMult")
			* StatusCore.getStatMult(LocalPlayerController.States, "RecoilMult")
		verticalRecoil *= product
		horizontalRecoil *= product
	end

	if config.VMImpulse then
		x, y, z, x2, y2, z2 = config.VMImpulse(
			self.Weapon, LocalPlayerController, x, y, z, x2, y2, z2, verticalRecoil, horizontalRecoil
		)
	elseif verticalRecoil and horizontalRecoil then
		x, y, z, x2, y2, z2 = class.VMImpulse(x, y, z, x2, y2, z2, verticalRecoil, horizontalRecoil)
	else
		local sum = x + math.random(0, 1000) * 0.00007
		local v = y + math.random(0, 1000) * 0.00007 + 0.05
		z += 0.12
		x2 = x + 0.025
		y2 = y + math.rad(math.random(-500, 500) * 0.003)
		z2 = 0.01
		x = sum
		y = v
	end

	local recoilMultiplier
	if LocalPlayerController.States.Crouching or LocalPlayerController.States.Sliding then
		recoilMultiplier = config.CrouchRecoilMultiplier or 0.92
	elseif LocalPlayerController.States.Proning then
		recoilMultiplier = config.ProneRecoilMultiplier or 0.85
	else
		recoilMultiplier = config.StandardRecoilMultiplier or 1
	end

	x *= recoilMultiplier
	y *= recoilMultiplier
	z *= recoilMultiplier
	x2 *= recoilMultiplier
	y2 *= recoilMultiplier
	z2 *= recoilMultiplier

	self.SpringPos.Position = Vector3.new(x, y, z)
	self.SpringRot.Position = Vector3.new(x2, y2, z2)
end

function class:GetPitchRecoil()
	return self.SpringRot.Position.X * 0.6
end

function class:Update(p, p2, p3)
	local x = self.SpringPos.Position.X
	local y = self.SpringPos.Position.Y
	local z = self.SpringPos.Position.Z
	local x2 = self.SpringRot.Position.X
	local y2 = self.SpringRot.Position.Y
	local positionZ = self.SpringRot.Position.Z

	self.BackImpulse = self.BackImpulse:Lerp(
		CFrame.new(x, y - x2 / 1.5, 0) * CFrame.Angles(x2 / 3, y2, positionZ),
		math.min(1, p * 10)
	)

	if
		null(math.acos(CFrame.new().LookVector:Dot(self.BackImpulse.LookVector))) -- inferred equivalent call
		and null(self.BackImpulse.Position.Magnitude) -- inferred equivalent call
	then
		self.BackImpulse = CFrame.new()
	end

	local lerped = (self.BackImpulse * CFrame.new(0, 0, if null(z) then 0 else z)):Lerp(CFrame.new(), p2.Position) -- inferred equivalent call

	local rx = x2 * 0.6
	if null(rx) then -- inferred equivalent call
		rx = 0
	end

	local cframe2 = CFrame.new(0, 0, if null(z) then 0 else z / (self.Weapon.Aiming and 2 or 1)) -- inferred equivalent call

	local lerped2 = CFrame.Angles(rx, 0, 0):Lerp(lerped * CFrame.Angles(rx, 0, 0), p3.Position)

	PointRotationUtil.UpdateRotation("Recoil", cframe, lerped2:Lerp(cframe2 * CFrame.Angles(0, 0, y2), p2.Position))

	return lerped:Lerp(CFrame.new(), p3.Position)
end

class.CurrentWeapon = nil

return setmetatable({}, {
	__index = function(self, key)
		if key == "CurrentWeapon" then
			return class.CurrentWeapon
		elseif key == "Impulse" then
			return function()
				if class.CurrentWeapon then
					local entry = dict[class.CurrentWeapon]
					if entry then
						entry:Impulse()
					end
				end
			end
		elseif key == "VMImpulse" then
			return class.VMImpulse
		elseif key == "Update" then
			return function(_, p, p2, p3)
				if class.CurrentWeapon then
					local entry = dict[class.CurrentWeapon]
					if entry then
						return entry:Update(p, p2, p3)
					end
				end
				return CFrame.new()
			end
		elseif key == "GetPitchRecoil" then
			return function()
				if class.CurrentWeapon then
					local entry = dict[class.CurrentWeapon]
					if entry then
						return entry:GetPitchRecoil()
					end
				end
				return 0
			end
		elseif key == "new" then
			return class.new
		elseif key == "getOrCreate" then
			return class.getOrCreate
		elseif key == "remove" then
			return class.remove
		end
		return class[key]
	end,
	__newindex = function(self, key, value)
		if key == "CurrentWeapon" then
			class.CurrentWeapon = value
		else
			rawset(self, key, value)
		end
	end,
})