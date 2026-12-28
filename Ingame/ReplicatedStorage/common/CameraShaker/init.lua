-- 7 of 10 functions are the same as in CameraShaker (Sleitnick/RbxCameraShaker, MIT) and take their names from there; others: new, Update, the main chunk

local CameraShaker = {}
CameraShaker.__index = CameraShaker

local profileBegin = debug.profilebegin
local profileEnd = debug.profileend

local newVector3 = Vector3.new
local newCFrame = CFrame.new
local Angles = CFrame.Angles
local rad = math.rad
local vector3 = newVector3()

local CameraShakeInstance = require("@self/CameraShakeInstance")
local CameraShakeState = CameraShakeInstance.CameraShakeState

CameraShaker.CameraShakeInstance = CameraShakeInstance
CameraShaker.Presets = require("@self/CameraShakePresets")

function CameraShaker.new(renderPriority, callback)
	assert(type(renderPriority) == "number", "RenderPriority must be a number (e.g.: Enum.RenderPriority.Camera.Value)")
	assert(type(callback) == "function", "Callback must be a function")

	return setmetatable({
		_running = false,
		_renderName = "CameraShakerCS",
		_renderPriority = renderPriority,
		_posAddShake = vector3,
		_rotAddShake = vector3,
		_camShakeInstances = {},
		_removeInstances = {},
		_callback = callback,
	}, CameraShaker)
end

function CameraShaker:Start()
	if self._running then return end
	self._running = true
	local callback = self._callback
	game:GetService("RunService"):BindToRenderStep(self._renderName, self._renderPriority, function(dt)
		profileBegin("CameraShakerUpdate")
		local cf = self:Update(dt)
		profileEnd()
		callback(cf)
	end)
end

function CameraShaker:Stop()
	if not self._running then return end
	game:GetService("RunService"):UnbindFromRenderStep(self._renderName)
	self._running = false
end

function CameraShaker:Update(dt): CFrame
	local position = vector3
	local currentVector3 = vector3

	local camShakeInstances = self._camShakeInstances

	for i = 1, #camShakeInstances do
		local camShakeInstance = camShakeInstances[i]
		local state = camShakeInstance:GetState()

		if state == CameraShakeState.Inactive and camShakeInstance.DeleteOnInactive then
			self._removeInstances[#self._removeInstances + 1] = i
		elseif state ~= CameraShakeState.Inactive then
			position += camShakeInstance:UpdateShake(dt) * camShakeInstance.PositionInfluence
			currentVector3 += camShakeInstance:UpdateShake(dt) * camShakeInstance.RotationInfluence
		end
	end

	for i = #self._removeInstances, 1, -1 do
		local removeInstance = self._removeInstances[i]
		table.remove(camShakeInstances, removeInstance)
		self._removeInstances[i] = nil
	end

	return newCFrame(position)
		* Angles(0, rad(currentVector3.Y), 0)
		* Angles(rad(currentVector3.X), 0, rad(currentVector3.Z))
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