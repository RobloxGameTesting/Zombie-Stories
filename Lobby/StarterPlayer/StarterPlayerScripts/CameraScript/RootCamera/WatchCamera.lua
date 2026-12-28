local Players = game:GetService("Players")
local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local newCFrame = CFrame.new

local function CreateWatchCamera()
	local watchCamera = parentModule()
	watchCamera.PanEnabled = false

	local lastTime = tick()
	function watchCamera:Update()
		local now = tick()

		local currentCamera = workspace.CurrentCamera
		local localPlayer = Players.LocalPlayer

		if lastTime == nil or now - lastTime > 1 then
			watchCamera:ResetCameraLook()
			self.LastZoom = nil
		end

		local subjectPosition = self:GetSubjectPosition()
		if subjectPosition and localPlayer and currentCamera then
			local unit

			local humanoid = self:GetHumanoid()
			if humanoid and humanoid.Torso then
				local offset = subjectPosition - currentCamera.CFrame.p
				unit = offset.unit

				if self.LastZoom and self.LastZoom == self:GetCameraZoom() then
					local magnitude = offset.magnitude
					self:ZoomCamera(magnitude)
				end
			end

			local cameraZoom = self:GetCameraZoom()
			if cameraZoom <= 0 then
				cameraZoom = 0.1
			end

			local rotatedVector = self:RotateVector(unit or self:GetCameraLook(), self.RotateInput)
			self.RotateInput = vector2
			local focus = newCFrame(subjectPosition)
			local cframe = newCFrame(focus.p - cameraZoom * rotatedVector, subjectPosition)

			currentCamera.Focus = focus
			currentCamera.CFrame = cframe
			self.LastZoom = cameraZoom
		end
		lastTime = now
	end

	return watchCamera
end

return CreateWatchCamera