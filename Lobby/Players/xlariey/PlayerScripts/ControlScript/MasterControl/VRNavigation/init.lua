local VRService = game:GetService("VRService")

local UserInputService = game:GetService("UserInputService")

local RunService = game:GetService("RunService")

local Players = game:GetService("Players")

local PathfindingService = game:GetService("PathfindingService")

local ContextActionService = game:GetService("ContextActionService")

local StarterGui = game:GetService("StarterGui")

local parentModule = require(script.Parent)

local module

local LocalPlayer = Players.LocalPlayer

local VRNavigation = {}

local navigationRequestedConnection

local heartbeatConnection

local pointCoordinate

local currentPath

local pointCoordinates

local count = 0

local lastValue = Vector3.zero

local v = 0

local lastTime = tick()

local movementUpdate = Instance.new("BindableEvent")

movementUpdate.Name = "MovementUpdate"

movementUpdate.Parent = script

coroutine.wrap(function()
	local pathDisplay = script.Parent.Parent:WaitForChild("PathDisplay")

	if pathDisplay then
		module = require(pathDisplay)
	end
end)()

local function setLaserPointerMode(laserPointerMode) -- 5 equivalent calls inferred from this helper
	pcall(function()
		StarterGui:SetCore("VRLaserPointerMode", laserPointerMode)
	end)
end

local function getLocalHumanoid()
	local character = LocalPlayer.Character

	if not character then
		return
	end

	for _, humanoid in pairs(character:GetChildren()) do
		if humanoid:IsA("Humanoid") then
			return humanoid
		end
	end

	return nil
end

local function hasBothHandControllers() -- 1 equivalent call inferred from this helper
	return VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
		and VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
end

local function hasAnyHandControllers() -- 1 equivalent call inferred from this helper
	return VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
		or VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
end

local function isMobileVR() -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled
end

local function hasGamepad() -- 1 equivalent call inferred from this helper
	return UserInputService.GamepadEnabled
end

local function shouldUseNavigationLaser(): boolean -- 3 equivalent calls inferred from this helper
	if isMobileVR() then -- inferred equivalent call
		return true
	elseif hasBothHandControllers() then -- inferred equivalent call
		return false
	elseif not hasAnyHandControllers() then -- inferred equivalent call
		return not hasGamepad() -- inferred equivalent call
	end
	return true
end

local function IsFinite(value): boolean -- 3 equivalent calls inferred from this helper
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function IsFiniteVector3(vector) -- 2 equivalent calls inferred from this helper
	return IsFinite(vector.x) and IsFinite(vector.y) and IsFinite(vector.z) -- inferred equivalent call
end

local flag = false

local function startFollowingPath(path)
	currentPath = path

	pointCoordinates = currentPath:GetPointCoordinates()

	count = 1

	flag = true

	lastTime = tick()

	local localHumanoid = getLocalHumanoid()

	if localHumanoid and localHumanoid.Torso and #pointCoordinates >= 1 then
		local distance = (pointCoordinates[1] - localHumanoid.Torso.Position).magnitude

		v = distance / localHumanoid.WalkSpeed
	end

	movementUpdate:Fire("targetPoint", pointCoordinate)
end

local function goToPoint(pointCoordinate)
	currentPath = true

	pointCoordinates = { pointCoordinate }

	count = 1

	flag = true

	local localHumanoid = getLocalHumanoid()

	local distance = (localHumanoid.Torso.Position - pointCoordinate).magnitude

	local ratio = distance / localHumanoid.WalkSpeed

	lastTime = tick()

	v = ratio

	movementUpdate:Fire("targetPoint", pointCoordinate)
end

local function stopFollowingPath() -- 5 equivalent calls inferred from this helper
	currentPath = nil

	pointCoordinates = nil

	count = 0

	flag = false

	parentModule:AddToPlayerMovement(-lastValue)

	lastValue = Vector3.zero
end

local function tryComputePath(position, pointCoordinate)
	local count = 0

	local smoothPathAsync

	while not smoothPathAsync and count < 5 do
		smoothPathAsync = PathfindingService:ComputeSmoothPathAsync(position, pointCoordinate, 200)

		count += 1

		if
			smoothPathAsync.Status == Enum.PathStatus.ClosestNoPath
			or smoothPathAsync.Status == Enum.PathStatus.ClosestOutOfRange
		then
			smoothPathAsync = nil
			break
		end

		if smoothPathAsync and smoothPathAsync.Status == Enum.PathStatus.FailStartNotEmpty then
			position += (pointCoordinate - position).unit

			smoothPathAsync = nil
		end

		if smoothPathAsync and smoothPathAsync.Status == Enum.PathStatus.FailFinishNotEmpty then
			pointCoordinate += Vector3.yAxis

			smoothPathAsync = nil
		end
	end

	return smoothPathAsync
end

local function onNavigationRequest(p, _)
	local p2 = p.p

	local previousPointCoordinate = pointCoordinate
	if not IsFiniteVector3(p2) then -- inferred equivalent call
		return
	end

	pointCoordinate = p2

	local localHumanoid = getLocalHumanoid()

	if not localHumanoid or not localHumanoid.Torso then
		return
	end

	local position = localHumanoid.Torso.Position

	local distance = (pointCoordinate - position).magnitude

	if distance < 12 then
		goToPoint(pointCoordinate)

		return
	end

	if not previousPointCoordinate or (pointCoordinate - previousPointCoordinate).magnitude > 4 then
		local path = tryComputePath(position, pointCoordinate)

		if path then
			startFollowingPath(path)

			if module then
				module.setCurrentPoints(pointCoordinates)

				module.renderPath()
			end
		else
			stopFollowingPath() -- inferred equivalent call

			if module then
				module.clearRenderedPath()
			end
		end
	elseif flag then
		pointCoordinates[#pointCoordinates] = pointCoordinate
	else
		goToPoint(pointCoordinate)
	end
end

local flag2 = false

local function onJumpAction(_, userInputState, _)
	if userInputState == Enum.UserInputState.Begin then
		parentModule:DoJump()
	end
end

local function bindJumpAction(flag) -- 5 equivalent calls inferred from this helper
	if flag then
		if not flag2 then
			flag2 = true

			ContextActionService:BindAction("VRJumpAction", onJumpAction, false, Enum.KeyCode.ButtonA)
		end
	elseif flag2 then
		flag2 = false

		ContextActionService:UnbindAction("VRJumpAction")
	end
end

local flag3 = false

local function callback(_, userInputState, input)
	if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then return end

	if userInputState == Enum.UserInputState.Cancel then
		parentModule:AddToPlayerMovement(-lastValue)

		lastValue = Vector3.zero

		return
	end

	if userInputState ~= Enum.UserInputState.End then
		stopFollowingPath() -- inferred equivalent call

		if module then
			module.clearRenderedPath()
		end
		if shouldUseNavigationLaser() then -- inferred equivalent call
			bindJumpAction(true) -- inferred equivalent call
			setLaserPointerMode("Hidden") -- inferred equivalent call
		end

		if input.Position.magnitude > 0.22 then
			parentModule:AddToPlayerMovement(-lastValue)

			lastValue = Vector3.new(input.Position.X, 0, -input.Position.Y)

			if lastValue.magnitude > 0 then
				lastValue = lastValue.unit * math.min(1, input.Position.magnitude)
			end

			parentModule:AddToPlayerMovement(lastValue)

			flag3 = true
		end
	else
		parentModule:AddToPlayerMovement(-lastValue)

		lastValue = Vector3.zero
		if shouldUseNavigationLaser() then -- inferred equivalent call
			bindJumpAction(false) -- inferred equivalent call
			setLaserPointerMode("Navigation") -- inferred equivalent call
		end

		if flag3 then
			flag3 = false

			movementUpdate:Fire("offtrack")
		end
	end
end

local function onHeartbeat(dt)
	local v2 = lastValue

	local localHumanoid = getLocalHumanoid()

	if not localHumanoid or not localHumanoid.Torso then
		return
	end

	if flag and pointCoordinates then
		local position = localHumanoid.Torso.Position

		local pointCoordinate = pointCoordinates[1]

		local product = (pointCoordinate - position) * Vector3.new(1, 0, 1)

		local magnitude = product.magnitude

		local ratio = product / magnitude

		if magnitude < 1 then
			local sum = 0

			local lastPointCoordinate = pointCoordinates[1]

			for k, pointCoordinate2 in pairs(pointCoordinates) do
				if k ~= 1 then
					local distance = (pointCoordinate2 - lastPointCoordinate).magnitude

					lastPointCoordinate = pointCoordinate2

					sum += distance / localHumanoid.WalkSpeed
				end
			end

			table.remove(pointCoordinates, 1)

			count += 1

			if #pointCoordinates == 0 then
				stopFollowingPath() -- inferred equivalent call

				if module then
					module.clearRenderedPath()
				end

				return
			end

			if module then
				module.setCurrentPoints(pointCoordinates)

				module.renderPath()
			end

			local distance = (pointCoordinates[1] - position).magnitude

			v = distance / localHumanoid.WalkSpeed

			lastTime = tick()
		else
			local ignoreList = {
				game.Players.LocalPlayer.Character,

				workspace.CurrentCamera,
			}

			local ray = Ray.new(position - Vector3.yAxis, ratio * 3)

			local part, position2 = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)

			if part then
				local ray2 = Ray.new(position2 + ratio * 0.5 + Vector3.new(0, 100, 0), -Vector3.new(0, 100, 0))

				local _, position3 = workspace:FindPartOnRayWithIgnoreList(ray2, ignoreList)

				local dy = position3.Y - position.Y

				if dy < 6 and dy > -2 then
					localHumanoid.Jump = true
				end
			end

			local elapsed = tick() - lastTime

			if elapsed > v + 2 then
				stopFollowingPath() -- inferred equivalent call

				if module then
					module.clearRenderedPath()
				end

				movementUpdate:Fire("offtrack")
			end

			v2 = lastValue:Lerp(ratio, dt * 10)
		end
	end

	if IsFiniteVector3(v2) then -- inferred equivalent call
		parentModule:AddToPlayerMovement(v2 - lastValue)

		lastValue = v2
	end
end

local userCFrameEnabledConnection

local function onUserCFrameEnabled() -- 1 equivalent call inferred from this helper
	if shouldUseNavigationLaser() then -- inferred equivalent call
		bindJumpAction(false) -- inferred equivalent call
		setLaserPointerMode("Navigation") -- inferred equivalent call
	else
		bindJumpAction(true) -- inferred equivalent call
		setLaserPointerMode("Hidden") -- inferred equivalent call
	end
end

function VRNavigation:Enable()
	navigationRequestedConnection = VRService.NavigationRequested:connect(onNavigationRequest)

	heartbeatConnection = RunService.Heartbeat:connect(onHeartbeat)

	ContextActionService:BindAction("MoveThumbstick", callback, false, Enum.KeyCode.Thumbstick1)

	ContextActionService:BindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)

	userCFrameEnabledConnection = VRService.UserCFrameEnabled:connect(onUserCFrameEnabled)
	onUserCFrameEnabled() -- inferred equivalent call

	pcall(function()
		VRService:SetTouchpadMode(Enum.VRTouchpad.Left, Enum.VRTouchpadMode.VirtualThumbstick)

		VRService:SetTouchpadMode(Enum.VRTouchpad.Right, Enum.VRTouchpadMode.ABXY)
	end)
end

function VRNavigation:Disable()
	stopFollowingPath() -- inferred equivalent call

	ContextActionService:UnbindAction("MoveThumbstick")

	ContextActionService:UnbindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
	bindJumpAction(false) -- inferred equivalent call
	setLaserPointerMode("Disabled") -- inferred equivalent call

	if navigationRequestedConnection then
		navigationRequestedConnection:disconnect()

		navigationRequestedConnection = nil
	end

	if heartbeatConnection then
		heartbeatConnection:disconnect()

		heartbeatConnection = nil
	end

	if userCFrameEnabledConnection then
		userCFrameEnabledConnection:disconnect()

		userCFrameEnabledConnection = nil
	end
end

return VRNavigation