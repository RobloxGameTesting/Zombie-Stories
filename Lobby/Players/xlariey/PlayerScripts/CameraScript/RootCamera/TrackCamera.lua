local Players = game:GetService("Players")
local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local newCFrame = CFrame.new
local min = math.min

local function CreateTrackCamera()
	local trackCamera = parentModule()

	local lastTime = tick()
	function trackCamera:Update()
		local now = tick()

		local _userPanningTheCamera = self.UserPanningTheCamera
		local currentCamera = workspace.CurrentCamera
		local localPlayer = Players.LocalPlayer

		if lastTime == nil or now - lastTime > 1 then
			trackCamera:ResetCameraLook()
			self.LastCameraTransform = nil
		end

		if lastTime then
			local elapsed = min(0.1, now - lastTime)
			local result = self:UpdateGamepad()
			if result ~= vector2 then
				self.RotateInput += result * elapsed
			end
		end

		local subjectPosition = self:GetSubjectPosition()
		if subjectPosition and localPlayer and currentCamera then
			local cameraZoom = self:GetCameraZoom()
			if cameraZoom <= 0 then
				cameraZoom = 0.1
			end
			local rotatedCamera = self:RotateCamera(self:GetCameraLook(), self.RotateInput)
			self.RotateInput = vector2

			currentCamera.Focus = newCFrame(subjectPosition)
			currentCamera.CFrame = newCFrame(subjectPosition - cameraZoom * rotatedCamera, subjectPosition)
			self.LastCameraTransform = currentCamera.CoordinateFrame
		end
		lastTime = now
	end

	return trackCamera
end

return CreateTrackCamera