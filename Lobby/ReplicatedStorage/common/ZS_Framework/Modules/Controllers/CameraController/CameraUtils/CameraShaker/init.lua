-- 7 of 11 functions are the same as in CameraShaker (Sleitnick/RbxCameraShaker, MIT) and take their names from there; others: new, Start, the main chunk and 1 more

local CameraShaker = {}
CameraShaker.__index = CameraShaker

local profilebegin = debug.profilebegin
local profileend = debug.profileend

local newVector3 = Vector3.new
local CF = CFrame.new
local ANG = CFrame.Angles
local RAD = math.rad
local v3Zero = newVector3()

local CameraShakeInstance = require(script:WaitForChild("CameraShakeInstance"))
local CameraShakeState = CameraShakeInstance.CameraShakeState

CameraShaker.CameraShakeInstance = CameraShakeInstance
CameraShaker.Presets = require("@self/CameraShakePresets")

function CameraShaker.new(renderPriority, renderName)
	assert(type(renderPriority) == "number", "RenderPriority must be a number (e.g.: Enum.RenderPriority.Camera.Value)")

	return setmetatable({
		_running = false,
		_renderName = renderName or "EZCameraShake",
		_renderPriority = renderPriority,
		_posAddShake = v3Zero,
		_rotAddShake = v3Zero,
		_camShakeInstances = {},
		_removeInstances = {},
	}, CameraShaker)
end

function CameraShaker:Start()
	if self._running then return end
	self._running = true
	game:GetService("RunService"):BindToRenderStep(self._renderName, self._renderPriority, function(dt)
		profilebegin("CameraShakerUpdate")
		self:Update(dt)
		profileend()
	end)
end

function CameraShaker:Stop()
	if not self._running then return end
	game:GetService("RunService"):UnbindFromRenderStep(self._renderName)
	self._running = false
end

function CameraShaker:StopSustained(duration)
	for _, camShakeInstance in pairs(self._camShakeInstances) do
		if camShakeInstance.fadeOutDuration == 0 then
			camShakeInstance:StartFadeOut(duration or camShakeInstance.fadeInDuration)
		end
	end
end

function CameraShaker:Update(dt): CFrame
	local posAddShake = v3Zero
	local rotAddShake = v3Zero

	local instances = self._camShakeInstances

	for i = 1, #instances do
		local instance = instances[i]
		local state = instance:GetState()

		if state == CameraShakeState.Inactive and instance.DeleteOnInactive then
			self._removeInstances[#self._removeInstances + 1] = i
		elseif state ~= CameraShakeState.Inactive then
			local shake = instance:UpdateShake(dt)
			posAddShake += shake * instance.PositionInfluence
			rotAddShake += shake * instance.RotationInfluence
		end
	end

	for i = #self._removeInstances, 1, -1 do
		local instIndex = self._removeInstances[i]
		table.remove(instances, instIndex)
		self._removeInstances[i] = nil
	end

	return CF(posAddShake) * ANG(0, RAD(rotAddShake.Y), 0) * ANG(RAD(rotAddShake.X), 0, RAD(rotAddShake.Z))
end

function CameraShaker:Shake(shakeInstance)
	assert(
		type(shakeInstance) == "table" and shakeInstance._camShakeInstance,
		"ShakeInstance must be of type CameraShakeInstance"
	)
	self._camShakeInstances[#self._camShakeInstances + 1] = shakeInstance
	return shakeInstance
end

function CameraShaker:ShakeSustain(shakeInstance)
	assert(
		type(shakeInstance) == "table" and shakeInstance._camShakeInstance,
		"ShakeInstance must be of type CameraShakeInstance"
	)
	self._camShakeInstances[#self._camShakeInstances + 1] = shakeInstance
	shakeInstance:StartFadeIn(shakeInstance.fadeInDuration)
	return shakeInstance
end

function CameraShaker:ShakeOnce(magnitude, roughness, fadeInTime, fadeOutTime, posInfluence, rotInfluence)
	local shakeInstance = CameraShakeInstance.new(magnitude, roughness, fadeInTime, fadeOutTime)
	shakeInstance.PositionInfluence = typeof(posInfluence) == "Vector3" and posInfluence
		or Vector3.new(0.15, 0.15, 0.15)
	shakeInstance.RotationInfluence = typeof(rotInfluence) == "Vector3" and rotInfluence or Vector3.one
	self._camShakeInstances[#self._camShakeInstances + 1] = shakeInstance
	return shakeInstance
end

function CameraShaker:StartShake(magnitude, roughness, fadeInTime, posInfluence, rotInfluence)
	local shakeInstance = CameraShakeInstance.new(magnitude, roughness, fadeInTime)
	shakeInstance.PositionInfluence = typeof(posInfluence) == "Vector3" and posInfluence
		or Vector3.new(0.15, 0.15, 0.15)
	shakeInstance.RotationInfluence = typeof(rotInfluence) == "Vector3" and rotInfluence or Vector3.one
	shakeInstance:StartFadeIn(fadeInTime)
	self._camShakeInstances[#self._camShakeInstances + 1] = shakeInstance
	return shakeInstance
end

return CameraShaker