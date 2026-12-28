local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer

local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local function CreateVRCamera()
	local vrCamera = parentModule()
	vrCamera.AllowOcclusion = false

	local lastTime = tick()

	local flag = true
	local vector
	local vector3 = Vector3.new(0, 0, -1)

	local eventConnection

	local count = 0
	local flag2 = false
	local p = VRService:GetUserCFrame(Enum.UserCFrame.Head).p
	local flag3 = false
	local stateChanged = false
	local flag4 = false

	local v

	local function forceSnapTo(p) -- 5 equivalent calls inferred from this helper
		flag = true
		vector = p
		count += 1
		flag2 = false
	end

	local function onMovementUpdateEvent(kind: string, p: number, p2) -- 1 equivalent call inferred from this helper
		if kind == "targetPoint" then
			v = p
		end
		if kind == "timing" then
			if flag2 and p > math.huge then
				flag2 = false
				count += 1
			end

			if p < 5 and p > 0.5 then
				flag2 = true
				count += 1
				local thisCount = count

				local duration = p - 0.5
				coroutine.wrap(function()
					task.wait(duration)
					if flag2 and count == thisCount then
						flag2 = false
						flag = true
						vector = p2
					end
				end)()
			end
		elseif kind == "shortPath" or kind == "pathFailure" or kind == "offtrack" and not flag4 then
			if stateChanged then
				flag3 = true
				return
			end
			forceSnapTo(p) -- inferred equivalent call
		elseif kind == "force" then
			flag3 = false
			stateChanged = false
			forceSnapTo(nil) -- inferred equivalent call
		end
	end

	local function onResetCameraAction(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			flag4 = true
			onMovementUpdateEvent("force") -- inferred equivalent call
		else
			flag4 = false
		end
	end

	local function bindActions(vrEnabled) -- 1 equivalent call inferred from this helper
		if vrEnabled then
			ContextActionService:BindActionAtPriority(
				"ResetCameraVR",
				onResetCameraAction,
				false,
				Enum.ContextActionPriority.Low.Value,
				Enum.KeyCode.ButtonL2
			)
		else
			flag4 = false
			ContextActionService:UnbindAction("ResetCameraVR")
		end
	end

	local position = Vector3.new()
	local function onCharacterAdded(character) -- 1 equivalent call inferred from this helper
		local humanoid = character:WaitForChild("Humanoid")

		humanoid.StateChanged:connect(function(_, newState)
			local currentCamera = workspace.CurrentCamera
			if not currentCamera or currentCamera.CameraSubject ~= humanoid or not VRService.VREnabled then
				return
			end
			if newState == Enum.HumanoidStateType.Jumping then
				stateChanged = true
			elseif newState == Enum.HumanoidStateType.Landed then
				if flag3 then
					forceSnapTo(nil) -- inferred equivalent call
					flag3 = false
				end
				stateChanged = false
			elseif newState == Enum.HumanoidStateType.Dead then
				forceSnapTo(nil) -- inferred equivalent call
			elseif newState == Enum.HumanoidStateType.Swimming then
				if stateChanged and flag3 then
					forceSnapTo(nil) -- inferred equivalent call

					flag3 = false
				end
				stateChanged = false
			end
		end)
	end

	if LocalPlayer.Character then
		onCharacterAdded(LocalPlayer.Character) -- inferred equivalent call
	end
	LocalPlayer.CharacterAdded:connect(onCharacterAdded)

	task.defer(function()
		local parent = script.Parent
		if not parent then return end

		local parent2 = parent.Parent
		if not parent2 then return end

		local parent3 = parent2.Parent
		if not parent3 then return end

		local controlScript = parent3:WaitForChild("ControlScript")
		local masterControl = controlScript:WaitForChild("MasterControl")
		local vrNavigation = masterControl:WaitForChild("VRNavigation")
		local movementUpdate = vrNavigation:WaitForChild("MovementUpdate")

		eventConnection = movementUpdate.Event:connect(onMovementUpdateEvent)
	end)

	local cameraSubjectChangedConnection
	local function onCameraSubjectChanged() -- 1 equivalent call inferred from this helper
		local currentCamera = workspace.CurrentCamera
		if currentCamera and currentCamera.CameraSubject then
			task.delay(1, function() flag = true end)
		end
	end

	local function onCurrentCameraChanged() -- 1 equivalent call inferred from this helper
		if cameraSubjectChangedConnection then
			cameraSubjectChangedConnection:disconnect()
			cameraSubjectChangedConnection = nil
		end
		if workspace.CurrentCamera then
			cameraSubjectChangedConnection = workspace.CurrentCamera
				:GetPropertyChangedSignal("CameraSubject")
				:connect(onCameraSubjectChanged)
			onCameraSubjectChanged() -- inferred equivalent call
		end
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):connect(onCurrentCameraChanged)
	onCurrentCameraChanged() -- inferred equivalent call

	local function onVREnabled()
		bindActions(VRService.VREnabled) -- inferred equivalent call
	end
	VRService:GetPropertyChangedSignal("VREnabled"):connect(onVREnabled)

	function vrCamera:Update()
		local now = tick()
		local _elapsed = now - lastTime

		local currentCamera = workspace.CurrentCamera
		local cameraSubject = currentCamera and currentCamera.CameraSubject
		local localPlayer = Players.LocalPlayer
		local _subjectPosition = self:GetSubjectPosition()
		local _cameraZoom = self:GetCameraZoom()

		local subjectPosition = self:GetSubjectPosition()
		self:UpdateGamepad()

		if subjectPosition and v and (v - subjectPosition).magnitude < 10 then
			flag = true
			vector = v
			v = nil
		end

		if cameraSubject and cameraSubject:IsA("Humanoid") then
			local rootPart = cameraSubject.RootPart
			if rootPart then
				position = rootPart.Position
			end
		end

		local currentVector3 = vector3
		if subjectPosition and flag then
			flag = false

			local position2 = subjectPosition
			if vector then
				position2 = Vector3.new(vector.X, subjectPosition.Y, vector.Z)
			end

			currentCamera.Focus = CFrame.new(position2)
			vector = nil
			currentVector3 = currentCamera:GetRenderCFrame().lookVector
			p = VRService:GetUserCFrame(Enum.UserCFrame.Head).p
		end
		if subjectPosition and localPlayer and currentCamera then
			local p2 = currentCamera.Focus.p
			self.RotateInput = vector2
			currentVector3 = (currentVector3 * Vector3.new(1, 0, 1)).unit
			currentCamera.CFrame = CFrame.new(p2 - currentVector3 * 4) + Vector3.new(0, 3, 0) - p

			self.LastCameraTransform = currentCamera.CFrame
			self.LastCameraFocus = currentCamera.Focus
		end
		vector3 = currentVector3

		lastTime = now
	end

	return vrCamera
end

return CreateVRCamera