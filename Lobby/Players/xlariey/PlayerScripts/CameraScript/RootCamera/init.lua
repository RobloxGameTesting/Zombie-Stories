local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local VRService = game:GetService("VRService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui
if LocalPlayer then
	PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local isPortraitMode = false

local parent = script.Parent
local ShiftLockController = require(parent:WaitForChild("ShiftLockController"))

local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local function clamp(value, low, high) -- 7 equivalent calls inferred from this helper
	return low < high and low or value > high and value or high
end

local atan2 = math.atan2
local function findAngleBetweenXZVectors(direction, cameraLook): number -- 2 equivalent calls inferred from this helper
	return atan2(
		cameraLook.X * direction.Z - cameraLook.Z * direction.X,
		cameraLook.X * direction.X + cameraLook.Z * direction.Z
	)
end

local function IsFinite(value): boolean -- 4 equivalent calls inferred from this helper
	return value == value and value ~= math.huge and value ~= -math.huge
end

local humanoidsByPlayer = {}
local function findPlayerHumanoid(player) -- 2 equivalent calls inferred from this helper
	local character = player and player.Character
	if character then
		local humanoid = humanoidsByPlayer[player]
		if humanoid and humanoid.Parent == character then
			return humanoid
		end
		humanoidsByPlayer[player] = nil
		local characterHumanoid = character:FindFirstChildOfClass("Humanoid")
		if characterHumanoid then
			humanoidsByPlayer[player] = characterHumanoid
		end
		return characterHumanoid
	end
end

local vector2 = Vector2.new(math.rad(15), 0)
local vector2_2 = Vector2.new(math.rad(45), 0)

local vector2_3 = Vector2.new(0, 0)

local vector2_4 = Vector2.new(math.rad(405), 2 * math.pi)
local vector2_5 = Vector2.new(4 * math.pi, math.rad(342))

local flag = true

local flag2 = false

local guiObject
local flag3 = false

local function layoutGestureArea(isPortraitMode)
	if guiObject and not flag3 then
		if isPortraitMode then
			guiObject.Size = UDim2.new(1, 0, 0.6, 0)
		else
			guiObject.Size = UDim2.new(1, 0, 0.5, -18)
		end
		guiObject.Position = UDim2.new(0, 0, 0, 0)
	end
end

local flag4 = false

local function OnCharacterAdded(character)
	if UserInputService.TouchEnabled then
		for _, tool in ipairs(LocalPlayer.Character:GetChildren()) do
			if tool:IsA("Tool") then
				flag4 = true
			end
		end
		character.ChildAdded:Connect(function(tool)
			if tool:IsA("Tool") then
				flag4 = true
			end
		end)
		character.ChildRemoved:Connect(function(tool)
			if tool:IsA("Tool") then
				flag4 = false
			end
		end)

		if PlayerGui then
			local touchGui = PlayerGui:FindFirstChild("TouchGui")
			if touchGui and touchGui:WaitForChild("GestureArea", 0.5) then
				guiObject = touchGui.GestureArea
				flag3 = true
			else
				flag3 = false
				local gestureArea = Instance.new("ScreenGui")
				gestureArea.Name = "GestureArea"
				gestureArea.Parent = PlayerGui

				guiObject = Instance.new("Frame")
				guiObject.BackgroundTransparency = 1
				guiObject.Visible = true
				guiObject.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
				layoutGestureArea(isPortraitMode)
				guiObject.Parent = gestureArea
			end
		end
	end
end

if LocalPlayer then
	if LocalPlayer.Character ~= nil then
		OnCharacterAdded(LocalPlayer.Character)
	end
	LocalPlayer.CharacterAdded:connect(function(character)
		OnCharacterAdded(character)
	end)
end

local function positionIntersectsGuiObject(vector, guiObject): boolean
	return vector.X < guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
		and vector.X > guiObject.AbsolutePosition.X
		and vector.Y < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
		and vector.Y > guiObject.AbsolutePosition.Y
end

local function GetRenderCFrame(object) -- 5 equivalent calls inferred from this helper
	return object:GetRenderCFrame()
end

local v

local function CreateCamera()
	local camera = {}
	local vector3 = Vector3.new(0, 2, 0)
	function camera:GetActivateValue(): number
		return 0.7
	end

	function camera:IsPortraitMode()
		return isPortraitMode
	end

	function camera:GetRotateAmountValue(vrRotationIntensity): Vector2
		vrRotationIntensity = vrRotationIntensity or StarterGui:GetCore("VRRotationIntensity")
		if vrRotationIntensity then
			if vrRotationIntensity == "Low" then
				return vector2
			elseif vrRotationIntensity == "High" then
				return vector2_2
			end
		end
		return vector2_3
	end
	function camera:GetRepeatDelayValue(vrRotationIntensity): number
		vrRotationIntensity = vrRotationIntensity or StarterGui:GetCore("VRRotationIntensity")
		if vrRotationIntensity then
			if vrRotationIntensity == "Low" then
				return 0.1
			elseif vrRotationIntensity == "High" then
				return 0.4
			end
		end
		return 0
	end

	camera.ShiftLock = false
	camera.Enabled = false
	local isInFirstPerson = false
	local flag5 = false
	local flag6 = false
	camera.RotateInput = vector2_3
	camera.DefaultZoom = 12.5
	camera.activeGamepad = nil
	camera.currentZoom = nil

	local dict = {}

	camera.lastSubject = nil
	camera.lastSubjectPosition = Vector3.new(0, 5, 0)

	local lastTime = 0
	local set = {}

	local flag7 = false
	local dynamicThumbstickFrame

	local function getDynamicThumbstickFrame() -- 1 equivalent call inferred from this helper
		if dynamicThumbstickFrame and dynamicThumbstickFrame:IsDescendantOf(game) then
			return dynamicThumbstickFrame
		end
		local touchGui = PlayerGui:FindFirstChild("TouchGui")
		if not touchGui then return nil end

		local touchControlFrame = touchGui:FindFirstChild("TouchControlFrame")
		if not touchControlFrame then return nil end

		dynamicThumbstickFrame = touchControlFrame:FindFirstChild("DynamicThumbstickFrame")
		return dynamicThumbstickFrame
	end

	local viewportSizeChangedConnection

	local function onWorkspaceCameraChanged()
		if UserInputService.TouchEnabled then
			if viewportSizeChangedConnection then
				viewportSizeChangedConnection:Disconnect()
				viewportSizeChangedConnection = nil
			end
			local currentCamera = workspace.CurrentCamera
			if currentCamera then
				local viewportSize = currentCamera.ViewportSize
				isPortraitMode = viewportSize.X < viewportSize.Y
				layoutGestureArea(isPortraitMode)
				v = if isPortraitMode then 25 else 12.5
				viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize")
					:Connect(function()
						viewportSize = currentCamera.ViewportSize
						isPortraitMode = viewportSize.X < viewportSize.Y
						layoutGestureArea(isPortraitMode)
						v = if isPortraitMode then 25 else 12.5
					end)
			end
		end
	end
	local _currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera")
		:Connect(onWorkspaceCameraChanged)
	if workspace.CurrentCamera then
		onWorkspaceCameraChanged()
	end

	function camera:GetShiftLock()
		return ShiftLockController:IsShiftLocked()
	end

	function camera:GetHumanoid()
		local localPlayer = Players.LocalPlayer
		return findPlayerHumanoid(localPlayer)
	end

	function camera:GetHumanoidRootPart()
		local humanoid = camera:GetHumanoid()
		return humanoid and humanoid.Torso
	end

	function camera:GetRenderCFrame(object)
		GetRenderCFrame(object) -- inferred equivalent call
	end

	local dead = Enum.HumanoidStateType.Dead

	local function getHumanoidPartToFollow(cameraSubject, state) -- 1 equivalent call inferred from this helper
		if state == dead then
			local parent = cameraSubject.Parent
			if parent then
				return parent:FindFirstChild("Head") or cameraSubject.Torso
			end
			return cameraSubject.Torso
		end

		return cameraSubject.Torso
	end

	local _dead = Enum.HumanoidStateType.Dead

	function camera:GetSubjectPosition()
		local lastSubjectPosition
		local currentCamera = workspace.CurrentCamera
		local cameraSubject = currentCamera and currentCamera.CameraSubject
		if cameraSubject then
			if cameraSubject:IsA("Humanoid") then
				local state = cameraSubject:GetState()
				if VRService.VREnabled and state == dead and cameraSubject == camera.lastSubject then
					lastSubjectPosition = camera.lastSubjectPosition
				else
					local humanoidPartToFollow = getHumanoidPartToFollow(cameraSubject, state) -- inferred equivalent call
					if humanoidPartToFollow and humanoidPartToFollow:IsA("BasePart") then
						local renderCFrame = GetRenderCFrame(humanoidPartToFollow) -- inferred equivalent call
						local vector3_2 = Vector3.zero
						if state ~= dead then
							vector3_2 = cameraSubject.RigType == Enum.HumanoidRigType.R15 and vector3
								or Vector3.new(0, 1.5, 0)
						end

						if isPortraitMode then
							vector3_2 += Vector3.new(0, 2, 0)
						end

						local p = renderCFrame.p
						lastSubjectPosition = p
							+ renderCFrame:vectorToWorldSpace(vector3_2 + cameraSubject.CameraOffset)
					end
				end
			elseif cameraSubject:IsA("VehicleSeat") then
				local renderCFrame = GetRenderCFrame(cameraSubject) -- inferred equivalent call
				local vector3_2 = Vector3.new(0, 5, 0)
				if VRService.VREnabled then
					vector3_2 = Vector3.new(0, 4, 0)
				end
				lastSubjectPosition = renderCFrame.p + renderCFrame:vectorToWorldSpace(vector3_2)
			elseif cameraSubject:IsA("SkateboardPlatform") then
				local renderCFrame = GetRenderCFrame(cameraSubject) -- inferred equivalent call
				lastSubjectPosition = renderCFrame.p + Vector3.new(0, 5, 0)
			elseif cameraSubject:IsA("BasePart") then
				lastSubjectPosition = GetRenderCFrame(cameraSubject).p -- inferred equivalent call
			elseif cameraSubject:IsA("Model") then
				lastSubjectPosition = cameraSubject:GetModelCFrame().p
			end
		end
		camera.lastSubject = cameraSubject
		camera.lastSubjectPosition = lastSubjectPosition
		return lastSubjectPosition
	end

	function camera:ResetCameraLook() end

	function camera:GetCameraLook()
		return workspace.CurrentCamera and workspace.CurrentCamera.CoordinateFrame.lookVector or Vector3.zAxis
	end

	function camera:GetCameraZoom()
		local localPlayer = Players.LocalPlayer
		if camera.currentZoom == nil then
			camera.currentZoom = camera.DefaultZoom
		end
		if localPlayer and localPlayer.CameraMode ~= Enum.CameraMode.LockFirstPerson then
			clamp(localPlayer.CameraMinZoomDistance, localPlayer.CameraMaxZoomDistance, camera.currentZoom) -- inferred equivalent call
		end
		return camera.currentZoom
	end

	function camera:GetCameraActualZoom()
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			return (currentCamera.CoordinateFrame.p - currentCamera.Focus.p).magnitude
		end
	end

	function camera:GetCameraHeight()
		if VRService.VREnabled and not camera:IsInFirstPerson() then
			local cameraZoom = camera:GetCameraZoom()
			return 0.25881904510252074 * cameraZoom
		end
		return 0
	end

	function camera:ViewSizeX()
		local x = 1024
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			x = currentCamera.ViewportSize.X
		end
		return x
	end

	function camera:ViewSizeY()
		local y = 768
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			y = currentCamera.ViewportSize.Y
		end
		return y
	end

	local asin = math.asin
	local atan2 = math.atan2
	local floor = math.floor
	local max = math.max

	local newVector2 = Vector2.new
	local newVector3 = Vector3.new
	local angles = CFrame.Angles
	local newCFrame = CFrame.new

	function camera:ScreenTranslationToAngle(vector): Vector2
		local x = camera:ViewSizeX()
		local y = camera:ViewSizeY()
		local x2 = vector.x / x
		local y2 = vector.y / y
		return newVector2(x2, y2)
	end

	function camera:MouseTranslationToAngle(vector): Vector2
		local x = vector.x / 1920
		local y = vector.y / 1200
		return newVector2(x, y)
	end

	function camera:RotateVector(value: Vector3, vector): (Vector3, Vector2)
		local cframe = newCFrame(Vector3.zero, value)
		local lookVector = (angles(0, -vector.x, 0) * cframe * angles(-vector.y, 0, 0)).lookVector
		return lookVector, newVector2(vector.x, vector.y)
	end

	function camera:RotateCamera(p, vector)
		if VRService.VREnabled then
			local rotatedVector, v = self:RotateVector(p, Vector2.new(vector.x, 0))
			return newVector3(rotatedVector.x, 0, rotatedVector.z).unit, v
		end
		local v = asin(p.y)
		local y = clamp(v + math.rad(-80), v + math.rad(80), vector.y) -- inferred equivalent call
		return self:RotateVector(p, newVector2(vector.x, y))
	end

	function camera:IsInFirstPerson()
		return isInFirstPerson
	end

	function camera:UpdateMouseBehavior()
		local currentCamera = workspace.CurrentCamera
		if currentCamera.CameraType == Enum.CameraType.Scriptable then
			return
		end

		if isInFirstPerson or self:GetShiftLock() then
			pcall(function() gameSettings.RotationType = Enum.RotationType.CameraRelative end)
			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end
		else
			pcall(function() gameSettings.RotationType = Enum.RotationType.MovementRelative end)
			if flag5 or flag6 then
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			else
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end
	end

	function camera:ZoomCamera(p)
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			if localPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
				camera.currentZoom = 0
			else
				camera.currentZoom = clamp(localPlayer.CameraMinZoomDistance, localPlayer.CameraMaxZoomDistance, p) -- inferred equivalent call
			end
		end

		isInFirstPerson = self:GetCameraZoom() < 2

		ShiftLockController:SetIsInFirstPerson(isInFirstPerson)

		self:UpdateMouseBehavior()
		return self:GetCameraZoom()
	end

	function camera:rk4Integrator(cameraActualZoom, p, p2)
		local sign = if p < 0 then -1 else 1
		local function acceleration(p, _): number -- 4 equivalent calls inferred from this helper
			return sign * max(1, p / 3.3 + 0.5)
		end
		local acceleration2 = acceleration(cameraActualZoom) -- inferred equivalent call
		local sum = cameraActualZoom + p * (p2 / 2)
		local sum2 = p + acceleration2 * (p2 / 2)
		local acceleration3 = acceleration(sum) -- inferred equivalent call
		local sum3 = cameraActualZoom + sum2 * (p2 / 2)
		local sum4 = p + acceleration3 * (p2 / 2)
		local acceleration4 = acceleration(sum3) -- inferred equivalent call
		local sum5 = cameraActualZoom + sum4 * p2
		local sum6 = p + acceleration4 * p2
		local acceleration5 = acceleration(sum5) -- inferred equivalent call

		local sum7 = cameraActualZoom + (p + 2 * sum2 + 2 * sum4 + sum6) * (p2 / 6)
		local sum8 = p + (acceleration2 + 2 * acceleration3 + 2 * acceleration4 + acceleration5) * (p2 / 6)
		return sum7, sum8
	end

	function camera:ZoomCameraBy(p)
		local cameraActualZoom = camera:GetCameraActualZoom()

		if cameraActualZoom then
			cameraActualZoom = self:rk4Integrator(cameraActualZoom, p, 1)
			self:ZoomCamera(cameraActualZoom)
		end
		return self:GetCameraZoom()
	end

	function camera:ZoomCameraFixedBy(p)
		return self:ZoomCamera(self:GetCameraZoom() + p)
	end

	function camera:Update() end

	function camera:ApplyVRTransform()
		if not VRService.VREnabled then
			return
		end

		local localPlayer = Players.LocalPlayer
		if
			not (
				localPlayer
				and localPlayer.Character
				and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				and localPlayer.Character.HumanoidRootPart:FindFirstChild("RootJoint")
			)
		then
			return
		end

		local currentCamera = workspace.CurrentCamera
		local cameraSubject = currentCamera.CameraSubject
		local isVehicleSeat = cameraSubject and cameraSubject:IsA("VehicleSeat")

		if camera:IsInFirstPerson() and not isVehicleSeat then
			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local difference = userCFrame - userCFrame.p
			local rootJoint = localPlayer.Character.HumanoidRootPart.RootJoint
			rootJoint.C0 = CFrame.new(difference:vectorToObjectSpace(userCFrame.p))
				* CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0)
		else
			local rootJoint = localPlayer.Character.HumanoidRootPart.RootJoint
			rootJoint.C0 = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0)
		end
	end

	local v2 = true
	local lastTime2 = 0
	function camera:ShouldUseVRRotation()
		if not VRService.VREnabled then
			return false
		end
		if not v2 and tick() - lastTime2 < 1 then return false end

		local success, result = pcall(function() return StarterGui:GetCore("VRRotationIntensity") end)
		v2 = success and result ~= nil
		lastTime2 = tick()

		return success and result ~= nil and result ~= "Smooth"
	end

	function camera:GetVRRotationInput()
		local vrRotationInput = vector2_3

		local vrRotationIntensity = StarterGui:GetCore("VRRotationIntensity")

		local gamepadPanningCamera = self.GamepadPanningCamera or vector2_3
		local flag = tick() - lastTime >= self:GetRepeatDelayValue(vrRotationIntensity)

		if math.abs(gamepadPanningCamera.x) >= self:GetActivateValue() then
			if flag or not set[Enum.KeyCode.Thumbstick2] then
				local v = 1
				if gamepadPanningCamera.x < 0 then
					v = -1
				end
				vrRotationInput += self:GetRotateAmountValue(vrRotationIntensity) * v
				set[Enum.KeyCode.Thumbstick2] = true
			end
		elseif math.abs(gamepadPanningCamera.x) < self:GetActivateValue() - 0.1 then
			set[Enum.KeyCode.Thumbstick2] = nil
		end
		if self.TurningLeft then
			if flag or not set[Enum.KeyCode.Left] then
				vrRotationInput -= self:GetRotateAmountValue(vrRotationIntensity)
				set[Enum.KeyCode.Left] = true
			end
		else
			set[Enum.KeyCode.Left] = nil
		end
		if self.TurningRight then
			if flag or not set[Enum.KeyCode.Right] then
				vrRotationInput += self:GetRotateAmountValue(vrRotationIntensity)
				set[Enum.KeyCode.Right] = true
			end
		else
			set[Enum.KeyCode.Right] = nil
		end

		if vrRotationInput ~= vector2_3 then
			lastTime = tick()
		end

		return vrRotationInput
	end

	local vector3_2 = Vector3.one
	local currentSubjectPosition
	local currentCameraSubject
	local flag8 = false
	local stateChangedConnection
	local cameraSubjectChangedConnection
	local currentCameraChangedConnection
	local childAddedConnection
	local childRemovedConnection

	local function cancelCameraFreeze(flag) -- 4 equivalent calls inferred from this helper
		if not flag then
			vector3_2 = Vector3.new(vector3_2.x, 1, vector3_2.z)
		end
		if flag8 then
			currentCameraSubject = nil
			flag8 = false
		end
	end

	local function startCameraFreeze(subjectPosition, cameraSubject) -- 1 equivalent call inferred from this helper
		if not flag8 then
			currentSubjectPosition = subjectPosition
			currentCameraSubject = cameraSubject
			vector3_2 = Vector3.new(vector3_2.x, 0, vector3_2.z)
			flag8 = true
		end
	end

	local function rescaleCameraOffset(value) -- 1 equivalent call inferred from this helper
		vector3 = Vector3.new(0, 2, 0) * value
	end

	local changedConnection

	local function onHumanoidSubjectChildAdded(numberValue) -- 1 equivalent call inferred from this helper
		if numberValue.Name == "BodyHeightScale" and numberValue:IsA("NumberValue") then
			if changedConnection then
				changedConnection:disconnect()
			end
			changedConnection = numberValue.Changed:connect(rescaleCameraOffset)
			rescaleCameraOffset(numberValue.Value) -- inferred equivalent call
		end
	end

	local function onHumanoidSubjectChildRemoved(child)
		if child.Name == "BodyHeightScale" then
			vector3 = Vector3.new(0, 2, 0)

			if changedConnection then
				changedConnection:disconnect()
				changedConnection = nil
			end
		end
	end

	local function onNewCameraSubject()
		if stateChangedConnection then
			stateChangedConnection:disconnect()
			stateChangedConnection = nil
		end
		if childAddedConnection then
			childAddedConnection:disconnect()
			childAddedConnection = nil
		end
		if childRemovedConnection then
			childRemovedConnection:disconnect()
			childRemovedConnection = nil
		end
		if changedConnection then
			changedConnection:disconnect()
			changedConnection = nil
		end

		local cameraSubject = workspace.CurrentCamera and workspace.CurrentCamera.CameraSubject
		if currentCameraSubject ~= cameraSubject then
			cancelCameraFreeze(false) -- inferred equivalent call
		end
		if cameraSubject and cameraSubject:IsA("Humanoid") then
			childAddedConnection = cameraSubject.ChildAdded:connect(onHumanoidSubjectChildAdded)
			childRemovedConnection = cameraSubject.ChildRemoved:connect(onHumanoidSubjectChildRemoved)
			for _, child in pairs(cameraSubject:GetChildren()) do
				onHumanoidSubjectChildAdded(child) -- inferred equivalent call
			end

			stateChangedConnection = cameraSubject.StateChanged:connect(function(_, newState)
				if
					VRService.VREnabled
					and newState == Enum.HumanoidStateType.Jumping
					and not camera:IsInFirstPerson()
				then
					startCameraFreeze(camera:GetSubjectPosition(), cameraSubject) -- inferred equivalent call
				elseif newState ~= Enum.HumanoidStateType.Jumping and newState ~= Enum.HumanoidStateType.Freefall then
					cancelCameraFreeze(true) -- inferred equivalent call
				end
			end)
		end
	end

	local function onCurrentCameraChanged() -- 1 equivalent call inferred from this helper
		if cameraSubjectChangedConnection then
			cameraSubjectChangedConnection:disconnect()
			cameraSubjectChangedConnection = nil
		end
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			cameraSubjectChangedConnection = currentCamera:GetPropertyChangedSignal("CameraSubject")
				:connect(onNewCameraSubject)
			onNewCameraSubject()
		end
	end

	function camera:GetVRFocus(vector, p): CFrame
		local _currentCamera = workspace.CurrentCamera
		local lastCameraFocus = self.LastCameraFocus or vector
		if not flag8 then
			vector3_2 = Vector3.new(vector3_2.x, math.min(1, vector3_2.y + 0.42 * p), vector3_2.z)
		end
		local cframe
		if flag8 and currentSubjectPosition and currentSubjectPosition.y > lastCameraFocus.y then
			cframe = CFrame.new(Vector3.new(
				vector.x,
				math.min(currentSubjectPosition.y, lastCameraFocus.y + 5 * p),
				vector.z
			))
		else
			cframe = CFrame.new(Vector3.new(vector.x, lastCameraFocus.y, vector.z):Lerp(vector, vector3_2.y))
		end

		if flag8 then
			if self:IsInFirstPerson() then
				cancelCameraFreeze(false) -- inferred equivalent call
			end

			if currentSubjectPosition and vector.y < currentSubjectPosition.y - 0.5 then
				cancelCameraFreeze(false) -- inferred equivalent call
			end
		end

		return cframe
	end

	local v3
	local v4
	local v5

	local valuesByKey = {}
	local count = 0

	local positions = {}
	local nows = {}

	local currentDistance
	local cameraActualZoom

	camera.ZoomEnabled = true
	camera.PanEnabled = true
	camera.KeyPanEnabled = true
	camera.GamepadPanningCamera = nil

	local function OnTouchBegan(input, gameProcessed)
		getDynamicThumbstickFrame() -- inferred equivalent call

		local flag = false
		if flag7 then
			local controlScript = parent.Parent:FindFirstChild("ControlScript")
			if controlScript then
				local masterControl = controlScript:FindFirstChild("MasterControl")
				if masterControl then
					local dynamicThumbstick = masterControl:FindFirstChild("DynamicThumbstick")
					if dynamicThumbstick then
						dynamicThumbstick = require(dynamicThumbstick)
						local inputObject = dynamicThumbstick:GetInputObject()
						flag = inputObject == input
					end
				end
			end
		end

		if not flag then
			valuesByKey[input] = gameProcessed
			if not gameProcessed then
				positions[input] = input.Position
				nows[input] = tick()
				count += 1
			end
		end
	end

	local function OnTouchChanged(input, gameProcessed)
		if valuesByKey[input] == nil then
			if flag7 then
				return
			end
			valuesByKey[input] = gameProcessed
			if not gameProcessed then
				count += 1
			end
		end

		if count == 1 then
			if valuesByKey[input] == false then
				v5 = v5 or camera:GetCameraLook()
				v3 = v3 or input.Position
				v4 = v4 or v3
				camera.UserPanningTheCamera = true

				local vector = input.Position - v4

				vector = Vector2.new(vector.X, vector.Y * gameSettings:GetCameraYInvertValue())

				if camera.PanEnabled then
					local product = camera:ScreenTranslationToAngle(vector) * vector2_4
					camera.RotateInput += product
				end

				v4 = input.Position
			end
		else
			v5 = nil
			v3 = nil
			v4 = nil
			camera.UserPanningTheCamera = false
		end
		if count == 2 then
			local keys = {}
			for key, value in pairs(valuesByKey) do
				if not value then
					table.insert(keys, key)
				end
			end
			if #keys == 2 then
				local distance = (keys[1].Position - keys[2].Position).magnitude
				if currentDistance and cameraActualZoom then
					local ratio = distance / max(0.01, currentDistance)
					local clamped = clamp(0.1, 10, ratio) -- inferred equivalent call

					if camera.ZoomEnabled then
						camera:ZoomCamera(cameraActualZoom / clamped)
					end
				else
					currentDistance = distance
					cameraActualZoom = camera:GetCameraActualZoom()
				end
			end
		else
			currentDistance = nil
			cameraActualZoom = nil
		end
	end

	local function calcLookBehindRotateInput(p): Vector2?
		if p then
			local direction = (p.CFrame.lookVector - Vector3.new(0, 0.42261827, 0)).unit
			local angleBetweenXZVectors = findAngleBetweenXZVectors(direction, camera:GetCameraLook()) -- inferred equivalent call
			local y = math.asin(camera:GetCameraLook().y) - math.asin(direction.y)
			if not IsFinite(angleBetweenXZVectors) then -- inferred equivalent call
				angleBetweenXZVectors = 0
			end
			if not IsFinite(y) then -- inferred equivalent call
				y = 0
			end

			return Vector2.new(angleBetweenXZVectors, y)
		end
		return nil
	end

	local function IsTouchTap(input): boolean
		if positions[input] and (positions[input] - input.Position).magnitude < 15 and nows[input] - tick() < 0.75 then
			return true
		end

		return false
	end

	local function OnTouchEnded(input, _) -- 1 equivalent call inferred from this helper
		if valuesByKey[input] == false then
			if count == 1 then
				v5 = nil
				v3 = nil
				v4 = nil
				camera.UserPanningTheCamera = false
			elseif count == 2 then
				currentDistance = nil
				cameraActualZoom = nil
			end
		end

		if valuesByKey[input] ~= nil and valuesByKey[input] == false then
			count -= 1
		end
		valuesByKey[input] = nil
		positions[input] = nil
		nows[input] = nil
	end

	local function OnMousePanButtonPressed(input, gameProcessed) -- 2 equivalent calls inferred from this helper
		if gameProcessed then return end
		camera:UpdateMouseBehavior()
		v5 = v5 or camera:GetCameraLook()
		v3 = v3 or input.Position
		v4 = v4 or v3
		camera.UserPanningTheCamera = true
	end

	local function OnMousePanButtonReleased(_, _) -- 3 equivalent calls inferred from this helper
		camera:UpdateMouseBehavior()
		if not flag5 and not flag6 then
			v5 = nil
			v3 = nil
			v4 = nil
			camera.UserPanningTheCamera = false
		end
	end

	local function OnMouse2Down(input, gameProcessed) -- 1 equivalent call inferred from this helper
		if gameProcessed then return end

		flag5 = true
		OnMousePanButtonPressed(input, gameProcessed) -- inferred equivalent call
	end

	local function OnMouse2Up(_, _) -- 1 equivalent call inferred from this helper
		flag5 = false
		OnMousePanButtonReleased() -- inferred equivalent call
	end

	local function OnMouse3Down(input, gameProcessed) -- 1 equivalent call inferred from this helper
		if gameProcessed then return end

		flag6 = true
		OnMousePanButtonPressed(input, gameProcessed) -- inferred equivalent call
	end

	local function OnMouse3Up(_, _) -- 1 equivalent call inferred from this helper
		flag6 = false
		OnMousePanButtonReleased() -- inferred equivalent call
	end

	local function OnMouseMoved(input, _)
		if not flag2 and VRService.VREnabled then
			return
		end

		local delta = input.Delta
		delta = Vector2.new(delta.X, delta.Y * gameSettings:GetCameraYInvertValue())

		if v3 and v4 and v5 then
			local sum = v4 + input.Delta
			local _ = sum - v3
			if camera.PanEnabled then
				local product = camera:MouseTranslationToAngle(delta) * vector2_5
				camera.RotateInput += product
			end
			v4 = sum
		elseif (camera:IsInFirstPerson() or camera:GetShiftLock()) and camera.PanEnabled then
			local product = camera:MouseTranslationToAngle(delta) * vector2_5
			camera.RotateInput += product
		end
	end

	local function OnMouseWheel(input, gameProcessed) -- 1 equivalent call inferred from this helper
		if not flag2 and VRService.VREnabled then
			return
		end
		if not gameProcessed and camera.ZoomEnabled then
			camera:ZoomCameraBy(clamp(-1, 1, -input.Position.Z) * 1.4) -- inferred equivalent call
		end
	end

	local function round(x): number -- 1 equivalent call inferred from this helper
		return floor(x + 0.5)
	end

	local function rotateVectorByAngleAndRound(data, p: number, p2) -- 2 equivalent calls inferred from this helper
		if data ~= Vector3.zero then
			data = data.unit
			local v = atan2(data.z, data.x)
			local product = round((atan2(data.z, data.x) + p) / p2) * p2 -- inferred equivalent call
			return product - v
		end
		return 0
	end

	local function OnKeyDown(input, gameProcessed)
		if not flag2 and VRService.VREnabled then
			return
		end
		if gameProcessed then return end
		if camera.ZoomEnabled then
			if input.KeyCode == Enum.KeyCode.I then
				camera:ZoomCameraBy(-5)
			elseif input.KeyCode == Enum.KeyCode.O then
				camera:ZoomCameraBy(5)
			end
		end
		if v5 == nil and camera.KeyPanEnabled then
			if input.KeyCode == Enum.KeyCode.Left then
				camera.TurningLeft = true
			elseif input.KeyCode == Enum.KeyCode.Right then
				camera.TurningRight = true
			elseif input.KeyCode == Enum.KeyCode.Comma then
				local x = rotateVectorByAngleAndRound( -- inferred equivalent call
					camera:GetCameraLook() * Vector3.new(1, 0, 1),
					-0.5890486225480862,
					math.rad(45)
				)
				if x ~= 0 then
					camera.RotateInput += Vector2.new(x, 0)
					camera.LastUserPanCamera = tick()
					camera.LastCameraTransform = nil
				end
			elseif input.KeyCode == Enum.KeyCode.Period then
				local x = rotateVectorByAngleAndRound( -- inferred equivalent call
					camera:GetCameraLook() * Vector3.new(1, 0, 1),
					0.5890486225480862,
					math.rad(45)
				)
				if x ~= 0 then
					camera.RotateInput += Vector2.new(x, 0)
					camera.LastUserPanCamera = tick()
					camera.LastCameraTransform = nil
				end
			elseif input.KeyCode == Enum.KeyCode.PageUp then
				camera.RotateInput += Vector2.new(0, math.rad(15))
				camera.LastCameraTransform = nil
			elseif input.KeyCode == Enum.KeyCode.PageDown then
				camera.RotateInput += Vector2.new(0, math.rad(-15))
				camera.LastCameraTransform = nil
			end
		end
	end

	local function OnKeyUp(input, _) -- 1 equivalent call inferred from this helper
		if input.KeyCode == Enum.KeyCode.Left then
			camera.TurningLeft = false
		elseif input.KeyCode == Enum.KeyCode.Right then
			camera.TurningRight = false
		end
	end

	local function onWindowFocusReleased()
		camera:ResetInputStates()
	end

	local startTime

	local v6 = 0

	local lastVector = Vector2.new(0, 0)

	local ratio

	local function SCurveTranform(sCurveSpace) -- 1 equivalent call inferred from this helper
		sCurveSpace = clamp(-1, 1, sCurveSpace) -- inferred equivalent call
		if sCurveSpace >= 0 then
			return 0.35 * sCurveSpace / (0.35 - sCurveSpace + 1)
		end
		return -(0.8 * -sCurveSpace / (0.8 + sCurveSpace + 1))
	end

	local function toSCurveSpace(value: number): number -- 1 equivalent call inferred from this helper
		return (math.abs(value) * 2 - 1) * 1.1 - 0.1
	end

	local function fromSCurveSpace(sCurveTranform) -- 1 equivalent call inferred from this helper
		return sCurveTranform / 2 + 0.5
	end

	local function gamepadLinearToCurve(gamepadPanningCamera): Vector2 -- 1 equivalent call inferred from this helper
		local function onAxis(value: number) -- 2 equivalent calls inferred from this helper
			local v = 1
			if value < 0 then
				v = -1
			end

			local result = fromSCurveSpace(SCurveTranform(toSCurveSpace(math.abs(value)))) -- inferred equivalent call
			result *= v
			return clamp(-1, 1, result) -- inferred equivalent call
		end

		return newVector2(onAxis(gamepadPanningCamera.x), onAxis(gamepadPanningCamera.y)) -- inferred equivalent call
	end

	function camera:UpdateGamepad(): Vector2
		local gamepadPanningCamera = camera.GamepadPanningCamera
		if gamepadPanningCamera and (flag2 or not VRService.VREnabled) then
			local vector = gamepadLinearToCurve(gamepadPanningCamera) -- inferred equivalent call
			local now = tick()
			if vector.X ~= 0 or vector.Y ~= 0 then
				camera.userPanningTheCamera = true
			elseif vector == vector2_3 then
				startTime = nil
				if lastVector == vector2_3 then
					v6 = 0
				end
			end

			local v = 0

			if startTime then
				if VRService.VREnabled then
					v6 = 4
				else
					local v7 = (now - startTime) * 10
					v6 += 6 * (v7 * v7 / 0.7)

					if v6 > 6 then v6 = 6 end

					if ratio then
						local ratio2 = (vector - lastVector) / (now - startTime)
						local distance = (ratio2 - ratio).magnitude

						if distance > 12 then
							v6 *= 20 / distance
							if v6 > 6 then v6 = 6 end
						end
					end
				end

				local success, result = pcall(function()
					return gameSettings.GamepadCameraSensitivity
				end)
				v = success and result * v6 or v6
				ratio = (vector - lastVector) / (now - startTime)
			end

			lastVector = vector
			startTime = now

			return newVector2(vector.X * v, vector.Y * v * 0.65 * gameSettings:GetCameraYInvertValue())
		end

		return vector2_3
	end

	local inputBeganConnection, inputChangedConnection, inputEndedConnection
	local windowFocusReleasedConnection, menuOpenedConnection, eventConnection
	local gamepadDisconnectedConnection, gamepadConnectedConnection, v7

	function camera:DisconnectInputEvents()
		if inputBeganConnection then
			inputBeganConnection:disconnect()
			inputBeganConnection = nil
		end
		if inputChangedConnection then
			inputChangedConnection:disconnect()
			inputChangedConnection = nil
		end
		if inputEndedConnection then
			inputEndedConnection:disconnect()
			inputEndedConnection = nil
		end
		if windowFocusReleasedConnection then
			windowFocusReleasedConnection:disconnect()
			windowFocusReleasedConnection = nil
		end
		if menuOpenedConnection then
			menuOpenedConnection:disconnect()
			menuOpenedConnection = nil
		end
		if eventConnection then
			eventConnection:disconnect()
			eventConnection = nil
		end
		if gamepadDisconnectedConnection then
			gamepadDisconnectedConnection:disconnect()
			gamepadDisconnectedConnection = nil
		end
		if gamepadConnectedConnection then
			gamepadConnectedConnection:disconnect()
			gamepadConnectedConnection = nil
		end
		if stateChangedConnection then
			stateChangedConnection:disconnect()
			stateChangedConnection = nil
		end
		if currentCameraChangedConnection then
			currentCameraChangedConnection:disconnect()
			currentCameraChangedConnection = nil
		end
		if v7 then
			v7:disconnect()
			v7 = nil
		end

		camera.TurningLeft = false
		camera.TurningRight = false
		camera.LastCameraTransform = nil
		self.LastSubjectCFrame = nil
		camera.UserPanningTheCamera = false
		camera.RotateInput = Vector2.new()
		camera.GamepadPanningCamera = Vector2.new(0, 0)

		v3 = nil
		v4 = nil
		v5 = nil
		flag5 = false
		flag6 = false

		valuesByKey = {}
		count = 0

		currentDistance = nil
		cameraActualZoom = nil

		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end

	function camera:ResetInputStates()
		flag5 = false
		flag6 = false
		camera.TurningRight = false
		camera.TurningLeft = false
		OnMousePanButtonReleased() -- inferred equivalent call

		if UserInputService.TouchEnabled then
			for k, _ in pairs(valuesByKey) do
				valuesByKey[k] = nil
			end
			v5 = nil
			v3 = nil
			v4 = nil
			camera.UserPanningTheCamera = false
			currentDistance = nil
			cameraActualZoom = nil
			count = 0
		end
	end

	function camera:getGamepadPan(userInputState, input)
		if userInputState == Enum.UserInputState.Cancel then
			camera.GamepadPanningCamera = vector2_3
			return
		end

		if input.UserInputType == camera.activeGamepad and input.KeyCode == Enum.KeyCode.Thumbstick2 then
			local vector2 = Vector2.new(input.Position.X, -input.Position.Y)
			if vector2.magnitude > 0.2 then
				camera.GamepadPanningCamera = newVector2(input.Position.X, -input.Position.Y)
			else
				camera.GamepadPanningCamera = vector2_3
			end
		end
	end

	function camera:doGamepadZoom(userInputState, input)
		if
			input.UserInputType == camera.activeGamepad
			and input.KeyCode == Enum.KeyCode.ButtonR3
			and userInputState == Enum.UserInputState.Begin
			and camera.ZoomEnabled
		then
			if camera:GetCameraZoom() > 0.5 then
				camera:ZoomCamera(0)
			else
				camera:ZoomCamera(10)
			end
		end
	end

	function camera:BindGamepadInputActions()
		ContextActionService:BindAction("RootCamGamepadPan", camera.getGamepadPan, false, Enum.KeyCode.Thumbstick2)
		ContextActionService:BindAction("RootCamGamepadZoom", camera.doGamepadZoom, false, Enum.KeyCode.ButtonR3)
	end

	function camera:ConnectInputEvents()
		inputBeganConnection = UserInputService.InputBegan:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchBegan(input, gameProcessed)
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				OnMouse2Down(input, gameProcessed) -- inferred equivalent call
			elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
				OnMouse3Down(input, gameProcessed) -- inferred equivalent call
			end

			if input.UserInputType == Enum.UserInputType.Keyboard then
				OnKeyDown(input, gameProcessed)
			end
		end)

		inputChangedConnection = UserInputService.InputChanged:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchChanged(input, gameProcessed)
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				OnMouseMoved(input, gameProcessed)
			elseif input.UserInputType == Enum.UserInputType.MouseWheel then
				OnMouseWheel(input, gameProcessed) -- inferred equivalent call
			end
		end)

		inputEndedConnection = UserInputService.InputEnded:connect(function(input, _)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchEnded(input) -- inferred equivalent call
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				OnMouse2Up() -- inferred equivalent call
			elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
				OnMouse3Up() -- inferred equivalent call
			end

			if input.UserInputType == Enum.UserInputType.Keyboard then
				OnKeyUp(input) -- inferred equivalent call
			end
		end)

		windowFocusReleasedConnection = UserInputService.WindowFocusReleased:connect(onWindowFocusReleased)

		menuOpenedConnection = GuiService.MenuOpened:connect(function()
			camera:ResetInputStates()
		end)

		currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera")
			:Connect(onCurrentCameraChanged)
		if workspace.CurrentCamera then
			onCurrentCameraChanged() -- inferred equivalent call
		end

		eventConnection = ShiftLockController.OnShiftLockToggled.Event:connect(function()
			camera:UpdateMouseBehavior()
		end)

		camera.RotateInput = Vector2.new()

		camera.activeGamepad = nil
		local function assignActivateGamepad()
			local connectedGamepads = UserInputService:GetConnectedGamepads()
			if #connectedGamepads > 0 then
				for i = 1, #connectedGamepads do
					if camera.activeGamepad == nil or connectedGamepads[i].Value < camera.activeGamepad.Value then
						camera.activeGamepad = connectedGamepads[i]
					end
				end
			end

			if camera.activeGamepad == nil then
				camera.activeGamepad = Enum.UserInputType.Gamepad1
			end
		end

		gamepadDisconnectedConnection = UserInputService.GamepadDisconnected:connect(function(gamepad)
			if camera.activeGamepad ~= gamepad then return end
			camera.activeGamepad = nil
			assignActivateGamepad()
		end)

		gamepadConnectedConnection = UserInputService.GamepadConnected:connect(function(_)
			if camera.activeGamepad == nil then
				assignActivateGamepad()
			end
		end)

		self:BindGamepadInputActions()

		assignActivateGamepad()

		self:UpdateMouseBehavior()
	end

	function camera:ProcessTweens()
		for k, v in pairs(dict) do
			local progress = math.min(1, (tick() - v.start) / v.duration)
			v.to = v.func(v.from, v.to, progress)
			if math.abs(1 - progress) < 0.0001 then
				dict[k] = nil
			end
		end
	end

	function camera:SetEnabled(enabled)
		if enabled ~= self.Enabled then
			self.Enabled = enabled
			if self.Enabled then
				self:ConnectInputEvents()
				self.cframe = workspace.CurrentCamera.CFrame
			else
				self:DisconnectInputEvents()
			end
		end
	end

	local function OnPlayerAdded(player)
		player.Changed:connect(function(kind)
			if
				camera.Enabled
				and (kind == "CameraMode" or kind == "CameraMaxZoomDistance" or kind == "CameraMinZoomDistance")
			then
				camera:ZoomCameraFixedBy(0)
			end
		end)

		local function OnCharacterAdded2(character)
			local playerHumanoid = findPlayerHumanoid(player) -- inferred equivalent call
			local startTime = tick()
			while tick() - startTime < 0.3 and (playerHumanoid == nil or playerHumanoid.Torso == nil) do
				task.wait()
				playerHumanoid = findPlayerHumanoid(player) -- inferred equivalent call
			end

			if playerHumanoid and playerHumanoid.Torso and player.Character == character then
				local direction = (playerHumanoid.Torso.CFrame.lookVector - Vector3.new(0, 0.42261827, 0)).unit
				local angleBetweenXZVectors = findAngleBetweenXZVectors(direction, camera:GetCameraLook()) -- inferred equivalent call
				local y = math.asin(camera:GetCameraLook().y) - math.asin(direction.y)
				if not IsFinite(angleBetweenXZVectors) then -- inferred equivalent call
					angleBetweenXZVectors = 0
				end
				if not IsFinite(y) then -- inferred equivalent call
					y = 0
				end
				camera.RotateInput = Vector2.new(angleBetweenXZVectors, y)

				camera.LastCameraTransform = nil
			end

			task.wait()
			camera:ZoomCamera(camera.DefaultZoom)
		end

		player.CharacterAdded:connect(function(character)
			if camera.Enabled or flag then
				OnCharacterAdded2(character)
				flag = false
			end
		end)
		if player.Character then
			task.defer(function() OnCharacterAdded2(player.Character) end)
		end
	end
	if Players.LocalPlayer then
		OnPlayerAdded(Players.LocalPlayer)
	end
	Players.ChildAdded:connect(function(child)
		if child and Players.LocalPlayer == child then
			OnPlayerAdded(Players.LocalPlayer)
		end
	end)

	local function OnGameLoaded() -- 2 equivalent calls inferred from this helper
		flag2 = true
	end

	task.defer(function()
		if game:IsLoaded() then
			OnGameLoaded() -- inferred equivalent call
		else
			game.Loaded:wait()
			OnGameLoaded() -- inferred equivalent call
		end
	end)

	local function OnDynamicThumbstickEnabled() -- 2 equivalent calls inferred from this helper
		if UserInputService.TouchEnabled then
			flag7 = true
		end
	end

	local function OnDynamicThumbstickDisabled() -- 1 equivalent call inferred from this helper
		flag7 = false
	end

	local function OnGameSettingsTouchMovementModeChanged() -- 3 equivalent calls inferred from this helper
		if LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
			if gameSettings.TouchMovementMode.Name == "DynamicThumbstick" then
				OnDynamicThumbstickEnabled() -- inferred equivalent call
			else
				OnDynamicThumbstickDisabled() -- inferred equivalent call
			end
		end
	end

	local function OnDevTouchMovementModeChanged() -- 2 equivalent calls inferred from this helper
		if LocalPlayer.DevTouchMovementMode.Name == "DynamicThumbstick" then
			OnDynamicThumbstickEnabled() -- inferred equivalent call
		else
			OnGameSettingsTouchMovementModeChanged() -- inferred equivalent call
		end
	end

	if Players.LocalPlayer then
		Players.LocalPlayer.Changed:Connect(function(kind)
			if kind == "DevTouchMovementMode" then
				OnDevTouchMovementModeChanged() -- inferred equivalent call
			end
		end)
		OnDevTouchMovementModeChanged() -- inferred equivalent call
	end

	gameSettings.Changed:Connect(function(kind)
		if kind == "TouchMovementMode" then
			OnGameSettingsTouchMovementModeChanged() -- inferred equivalent call
		end
	end)
	OnGameSettingsTouchMovementModeChanged() -- inferred equivalent call
	gameSettings:SetCameraYInvertVisible()
	pcall(function() gameSettings:SetGamepadCameraSensitivityVisible() end)

	return camera
end

return CreateCamera