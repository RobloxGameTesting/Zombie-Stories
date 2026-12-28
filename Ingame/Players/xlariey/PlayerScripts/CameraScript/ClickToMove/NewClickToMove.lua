local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CameraScript = script:FindFirstAncestor("CameraScript")
local Invisicam = require(CameraScript:WaitForChild("Invisicam"))
local OrbitalCamera = require(CameraScript:WaitForChild("RootCamera"):WaitForChild("OrbitalCamera"))

local LocalPlayer = Players.LocalPlayer
local PlayerScripts = LocalPlayer.PlayerScripts

local ControlScript = PlayerScripts:FindFirstChild("ControlScript")
local module
if ControlScript then
	local masterControl = ControlScript:FindFirstChild("MasterControl")
	if masterControl then
		local touchJump = masterControl:FindFirstChild("TouchJump")
		if touchJump then
			module = require(touchJump)
		end
	end
end

local FindPartOnRayWithIgnoreList = workspace.FindPartOnRayWithIgnoreList

local min = math.min
local max = math.max

local atan2 = math.atan2

local newVector3 = Vector3.new
local newVector2 = Vector2.new

local currentSeatPart
local currentPosition

local size = newVector2(0, 0)

local onClickToMoveFailStateChange
if UserInputService.TouchEnabled then
	onClickToMoveFailStateChange = Instance.new("BindableEvent")
	onClickToMoveFailStateChange.Name = "OnClickToMoveFailStateChange"
	onClickToMoveFailStateChange.Parent = PlayerScripts
end

local v = {}

v.Signal = {
	Create = function()
		local functions = {}

		local bindableEvent = Instance.new("BindableEvent")

		local args
		local last

		function functions:fire(...)
			args = { ... }
			last = select("#", ...)
			bindableEvent:Fire()
		end

		function functions:connect(callback)
			if not callback then error("connect(nil)", 2) end
			return bindableEvent.Event:connect(function()
				callback(unpack(args, 1, last))
			end)
		end

		function functions:wait()
			bindableEvent.Event:wait()
			assert(args, "Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")
			return unpack(args, 1, last)
		end

		return functions
	end,
}

function v.Create(className)
	return function(items)
		local instance = Instance.new(className)
		for k, item in pairs(items) do
			if type(k) == "number" then
				item.Parent = instance
			else
				instance[k] = item
			end
		end
		return instance
	end
end

function v.ViewSizeX()
	local currentCamera = workspace.CurrentCamera
	local x = currentCamera and currentCamera.ViewportSize.X or 0
	local y = currentCamera and currentCamera.ViewportSize.Y or 0
	if x == 0 then
		return 1024
	end
	if x > y then
		return x
	end
	return y
end

function v.ViewSizeY()
	local currentCamera = workspace.CurrentCamera
	local x = currentCamera and currentCamera.ViewportSize.X or 0
	local y = currentCamera and currentCamera.ViewportSize.Y or 0
	if y == 0 then
		return 768
	end
	if x > y then
		return y
	end
	return x
end

local function FindChacterAncestor(instance)
	if instance then
		local humanoid = instance:FindFirstChild("Humanoid")
		if humanoid then
			return instance, humanoid
		end
		return FindChacterAncestor(instance.Parent)
	end
end
v.FindChacterAncestor = FindChacterAncestor

local function Raycast(origin, direction, options)
	local options2 = options or {}
	local part, v, v2, v3 = FindPartOnRayWithIgnoreList(workspace, origin, options2)
	if part then
		if direction and part.CanCollide == false then
			table.insert(options2, part)
			return Raycast(origin, direction, options2)
		end
		return part, v, v2, v3
	end
	return nil, nil
end
v.Raycast = Raycast

function v.AveragePoints(list)
	local currentSize = size
	if #list > 0 then
		for i = 1, #list do
			currentSize += list[i]
		end
		currentSize /= #list
	end
	return currentSize
end

function v.FuzzyEquals(p: number, p2): boolean
	return p2 < p + 0.1 and p2 > p - 0.1
end

local lastTime = 0
UserInputService.InputBegan:connect(function(input, gameProcessed)
	if
		not gameProcessed
		and (
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.MouseButton2
		)
	then
		lastTime = tick()
	end
end)
function v.GetLastInput()
	return lastTime
end

local humanoidsByPlayer = {}
local function findPlayerHumanoid(player) -- 6 equivalent calls inferred from this helper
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

local signal = v.Signal
local create = v.Create

local characters

local function GetCharacter() -- 1 equivalent call inferred from this helper
	return LocalPlayer and LocalPlayer.Character
end

local function GetTorso() -- 1 equivalent call inferred from this helper
	local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
	return playerHumanoid and playerHumanoid.Torso
end

local function getIgnoreList() -- 2 equivalent calls inferred from this helper
	if characters then
		return characters
	end
	characters = {}
	table.insert(characters, GetCharacter()) -- inferred equivalent call
	return characters
end

local function createNewPopup(kind: string)
	local imageHandleAdornment = Instance.new("ImageHandleAdornment")

	imageHandleAdornment.AlwaysOnTop = false
	imageHandleAdornment.Image = "rbxasset://textures/Cursors/Gamepad/Pointer@2x.png"
	imageHandleAdornment.ZIndex = 2

	local size2 = size
	if kind == "DestinationPopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(0, 175, 255)
		size2 = Vector2.new(4, 4)
	elseif kind == "DirectWalkPopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(255, 255, 100)
		size2 = Vector2.new(4, 4)
	elseif kind == "FailurePopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(255, 100, 100)
		size2 = Vector2.new(4, 4)
	elseif kind == "PatherPopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(255, 255, 255)
		size2 = Vector2.new(3, 3)
		imageHandleAdornment.ZIndex = 1
	end

	local newPopup = {}
	newPopup.Model = imageHandleAdornment

	function newPopup:TweenIn()
		local tween = TweenService:Create(
			self.Model,
			TweenInfo.new(
				1,
				Enum.EasingStyle.Elastic,
				Enum.EasingDirection.Out,
				0,
				false,
				0
			),
			{ Size = size2 }
		)

		tween:Play()
		return tween
	end

	function newPopup:TweenOut()
		local tween = TweenService:Create(
			self.Model,
			TweenInfo.new(
				0.25,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In,
				0,
				false,
				0
			),
			{ Size = size }
		)

		tween:Play()
		return tween
	end

	function newPopup:Place(position, p: Vector3)
		if not self.Model.Parent then
			self.Model.Parent = workspace.Terrain
			self.Model.Adornee = workspace.Terrain
			self.Model.CFrame = CFrame.new(position, p) * CFrame.Angles(math.rad(90), 0, 0) - Vector3.new(0, -0.2, 0)
		end
	end

	return newPopup
end

local function createPopupPath(pointList, p: number)
	local newPopups = {}
	local flag = false

	local function killPopup(len)
		for i, newPopup in pairs(newPopups) do
			if i <= len then
				local tweenOut = newPopup:TweenOut()
				task.defer(function()
					tweenOut.Completed:wait()
					newPopup.Model:Destroy()
				end)
				newPopups[i] = nil
			end
		end
	end

	task.defer(function()
		for i = 1, #pointList do
			if flag then
				break
			end

			local flag2 = i % p == 0
				and i < #pointList
				and (pointList[#pointList].Position - pointList[i].Position).magnitude > 4
			if flag2 then
				local newPopup = createNewPopup("PatherPopup")
				newPopups[i] = newPopup
				local point = pointList[i + 1]
				newPopup:Place(pointList[i].Position, point and point.Position or pointList[#pointList].Position)
				newPopup:TweenIn()
				task.wait(0.2)
			end
		end
	end)

	return function()
		flag = true
		killPopup(#pointList)
	end, killPopup
end

local function Pather(_, targetPoint, targetSurfaceNormal)
	local class = {}

	class.Cancelled = false
	class.Started = false

	class.Finished = signal.Create()
	class.PathFailed = signal.Create()
	class.PathStarted = signal.Create()

	class.PathComputing = false
	class.PathComputed = false

	class.TargetPoint = targetPoint
	class.TargetSurfaceNormal = targetSurfaceNormal

	class.MoveToConn = nil
	class.CurrentPoint = 0

	function class:Cleanup()
		if class.stopTraverseFunc then
			class.stopTraverseFunc()
		end

		if class.MoveToConn then
			class.MoveToConn:disconnect()
			class.MoveToConn = nil
			class.humanoid = nil
		end

		class.humanoid = nil
	end

	function class:Cancel()
		class.Cancelled = true
		class:Cleanup()
	end

	function class:ComputePath()
		local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso

		if torso then
			if class.PathComputed or class.PathComputing then return end
			class.PathComputing = true
			local _success = pcall(function()
				class.pathResult = PathfindingService:FindPathAsync(torso.CFrame.p, class.TargetPoint)
			end)
			class.pointList = class.pathResult and class.pathResult:GetWaypoints()
			class.PathComputing = false
			class.PathComputed = class.pathResult and class.pathResult.Status == Enum.PathStatus.Success or false
		end
		return true
	end

	function class:IsValidPath(): boolean
		if not class.pathResult then
			class:ComputePath()
		end
		return class.pathResult.Status == Enum.PathStatus.Success
	end

	function class:OnPointReached(flag)
		if flag and not class.Cancelled then
			class.CurrentPoint += 1

			if class.CurrentPoint > #class.pointList then
				if class.stopTraverseFunc then
					class.stopTraverseFunc()
				end
				class.Finished:fire()
				class:Cleanup()
			else
				if
					class.CurrentPoint + 1 <= #class.pointList
					and class.pointList[class.CurrentPoint + 1].Action == Enum.PathWaypointAction.Jump
				then
					local state = class.humanoid:GetState()
					if
						state == Enum.HumanoidStateType.FallingDown
						or state == Enum.HumanoidStateType.Freefall
						or state == Enum.HumanoidStateType.Jumping
					then
						class.humanoid.FreeFalling:wait()

						wait(0.1)
					end
				end

				if class.setPointFunc then
					class.setPointFunc(class.CurrentPoint)
				end

				local point = class.pointList[class.CurrentPoint]

				if point.Action == Enum.PathWaypointAction.Jump then
					class.humanoid.Jump = true
				end
				class.humanoid:MoveTo(point.Position)
			end
		else
			class.PathFailed:fire()
			class:Cleanup()
		end
	end

	function class:Start()
		if currentSeatPart then
			return
		end

		class.humanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
		if class.Started then return end
		class.Started = true

		class.stopTraverseFunc, class.setPointFunc = createPopupPath(class.pointList, 4)

		if #class.pointList > 0 then
			class.MoveToConn = class.humanoid.MoveToFinished:connect(function(reached)
				class:OnPointReached(reached)
			end)
			class.CurrentPoint = 1
			class:OnPointReached(true)
		else
			class.PathFailed:fire()
			if class.stopTraverseFunc then
				class.stopTraverseFunc()
			end
		end
	end

	class:ComputePath()
	if not class.PathComputed then
		local origin = class.TargetPoint + class.TargetSurfaceNormal * 1.5
		local ray = Ray.new(origin, Vector3.new(0, -50, 0))
		local part, targetPoint2 = FindPartOnRayWithIgnoreList(workspace, ray, getIgnoreList()) -- inferred equivalent call
		if part then
			class.TargetPoint = targetPoint2
		end

		class:ComputePath()
	end

	return class
end

local function IsInBottomLeft(position): boolean -- 2 equivalent calls inferred from this helper
	local clamped = min(v.ViewSizeY() * 0.33, 250)

	return clamped >= position.X and position.Y > v.ViewSizeY() - clamped
end

local function IsInBottomRight(position): boolean -- 2 equivalent calls inferred from this helper
	local clamped = min(v.ViewSizeY() * 0.33, 250)

	return position.X >= v.ViewSizeX() - clamped and position.Y > v.ViewSizeY() - clamped
end

local function CheckAlive(_): boolean -- 1 equivalent call inferred from this helper
	local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
	return playerHumanoid ~= nil and playerHumanoid.Health > 0
end

local function GetEquippedTool(character)
	if character ~= nil then
		for _, tool in pairs(character:GetChildren()) do
			if tool:IsA("Tool") then
				return tool
			end
		end
	end
end

local currentPather
local v2
local finishedConnection
local pathFailedConnection

local function CleanupPath()
	currentPosition = nil
	if currentPather then
		currentPather:Cancel()
	end
	if finishedConnection then
		finishedConnection:disconnect()
		finishedConnection = nil
	end
	if pathFailedConnection then
		pathFailedConnection:disconnect()
		pathFailedConnection = nil
	end
	if v2 then
		local v = v2
		local tweenOut = v:TweenOut()
		local completedConnection
		completedConnection = tweenOut.Completed:connect(function()
			completedConnection:disconnect()
			v.Model:Destroy()
		end)
		v2 = nil
	end
end

local function getExtentsSize(connectedParts)
	local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
	local minX, minY, minZ = math.huge, math.huge, math.huge
	for i = 1, #connectedParts do
		maxX = max(maxX, connectedParts[i].Position.X)
		maxY = max(maxY, connectedParts[i].Position.Y)
		maxZ = max(maxZ, connectedParts[i].Position.Z)
		minX = min(minX, connectedParts[i].Position.X)
		minY = min(minY, connectedParts[i].Position.Y)
		minZ = min(minZ, connectedParts[i].Position.Z)
	end
	return Region3.new(newVector3(minX, minY, minZ), newVector3(maxX, maxY, maxZ))
end

local function inExtents(extentsSize, position): boolean
	if
		position.X < extentsSize.CFrame.p.X - extentsSize.Size.X / 2
		or position.X > extentsSize.CFrame.p.X + extentsSize.Size.X / 2
	then
		return false
	end
	if
		position.Z < extentsSize.CFrame.p.Z - extentsSize.Size.Z / 2
		or position.Z > extentsSize.CFrame.p.Z + extentsSize.Size.Z / 2
	then
		return false
	end

	return true
end

local v3 = 0
local function OnTap(list, p)
	local currentCamera = workspace.CurrentCamera
	local character = LocalPlayer.Character
	if not CheckAlive() then -- inferred equivalent call
		return
	end

	if #list == 1 or p then
		if currentCamera then
			local ray = currentCamera:ScreenPointToRay(list[1].x, list[1].y)
			local ray2 = Ray.new(ray.Origin, ray.Direction * 400)
			local ignoreList = getIgnoreList() -- inferred equivalent call

			local obscuredParts = Invisicam:GetObscuredParts()
			local list2 = {}

			for k, _ in pairs(obscuredParts) do
				list2[#list2 + 1] = k
			end
			for i = 1, #ignoreList do
				list2[#list2 + 1] = ignoreList[i]
			end

			local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
			local raycast, position, targetSurfaceNormal = v.Raycast(ray2, true, list2)

			local chacterAncestor, v4 = v.FindChacterAncestor(raycast)
			local torso = GetTorso() -- inferred equivalent call
			local cframePosition = torso.CFrame.p
			if p then
				position = p
				chacterAncestor = nil
			end
			if chacterAncestor and v4 and v4.Torso and (v4.Torso.CFrame.p - torso.CFrame.p).magnitude < 7 then
				CleanupPath()

				if playerHumanoid then
					playerHumanoid:MoveTo(position)
				end

				local equippedTool = GetEquippedTool(character)
				if equippedTool then
					equippedTool:Activate()
				end
			elseif position and character and not currentSeatPart then
				local pather = Pather(character, position, targetSurfaceNormal)
				if pather:IsValidPath() then
					v3 = 0

					pather:Start()
					if onClickToMoveFailStateChange then
						onClickToMoveFailStateChange:Fire(false)
					end
					CleanupPath()

					local newPopup = createNewPopup("DestinationPopup")
					newPopup:Place(position, newVector3(0, position.y, 0))
					local newPopup2 = createNewPopup("FailurePopup")
					newPopup:TweenIn()

					currentPather = pather
					v2 = newPopup

					finishedConnection = pather.Finished:connect(function()
						if newPopup then
							if v2 == newPopup then
								v2 = nil
							end
							local tweenOut = newPopup:TweenOut()
							local completedConnection
							completedConnection = tweenOut.Completed:connect(function()
								completedConnection:disconnect()
								newPopup.Model:Destroy()
								newPopup = nil
							end)
						end
						if chacterAncestor then
							local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
							local equippedTool = GetEquippedTool(character)
							if equippedTool then
								equippedTool:Activate()
							end
							if playerHumanoid then
								playerHumanoid:MoveTo(position)
							end
						end
					end)
					pathFailedConnection = pather.PathFailed:connect(function()
						if newPopup2 then
							newPopup2:Place(position, newVector3(0, position.y, 0))
							local tweenIn = newPopup2:TweenIn()
							tweenIn.Completed:wait()
							local tweenOut = newPopup2:TweenOut()
							tweenOut.Completed:wait()
							newPopup2.Model:Destroy()
							newPopup2 = nil
						end
					end)
				elseif position then
					local flag = false
					if
						(position - cframePosition).Magnitude < 25
						and cframePosition.y - position.y > -3
						and playerHumanoid
					then
						if playerHumanoid.Sit then
							playerHumanoid.Jump = true
						end
						playerHumanoid:MoveTo(position)
						flag = true
					end

					task.defer(function()
						local newPopup = createNewPopup(flag and "DirectWalkPopup" or "FailurePopup")
						newPopup:Place(position, newVector3(0, position.y, 0))
						local tweenIn = newPopup:TweenIn()
						tweenIn.Completed:wait()
						local tweenOut = newPopup:TweenOut()
						tweenOut.Completed:wait()
						newPopup.Model:Destroy()
					end)
				end
			elseif position and character and currentSeatPart then
				local newPopup = createNewPopup("DestinationPopup")
				v2 = newPopup
				newPopup:Place(position, newVector3(0, position.y, 0))
				newPopup:TweenIn()

				currentPosition = position
				local connectedParts = currentSeatPart:GetConnectedParts(true)

				while wait() do
					if currentSeatPart and v2 == newPopup then
						local extentsSize = getExtentsSize(connectedParts)
						if inExtents(extentsSize, position) then
							task.defer(function()
								local tweenOut = newPopup:TweenOut()
								tweenOut.Completed:wait()
								newPopup.Model:Destroy()
							end)

							currentPosition = nil
							break
						end
					else
						if currentSeatPart == nil and newPopup == v2 then
							currentPosition = nil
							OnTap(list, position)
						end

						task.defer(function()
							local tweenOut = newPopup:TweenOut()
							tweenOut.Completed:wait()
							newPopup.Model:Destroy()
						end)

						break
					end
				end
			end
		end
	elseif #list >= 2 and currentCamera then
		local averagePoints = v.AveragePoints(list)
		local _ = currentCamera:ScreenPointToRay(averagePoints.x, averagePoints.y)
		local equippedTool = GetEquippedTool(character)
		if equippedTool then
			equippedTool:Activate()
		end
	end
end

local function CreateClickToMoveModule()
	local clickToMoveModule = {}

	local _running = Enum.HumanoidStateType.Running
	local valuesByKey = {}
	local count = 0

	local lastTime = tick()
	local position = newVector2()
	local lastTime2 = tick()
	local position2 = newVector2()
	local lastTime3 = tick()

	local keyCodeSet = {
		[Enum.KeyCode.W] = true,
		[Enum.KeyCode.A] = true,
		[Enum.KeyCode.S] = true,
		[Enum.KeyCode.D] = true,
		[Enum.KeyCode.Up] = true,
		[Enum.KeyCode.Down] = true,
	}

	local touchTapConnection
	local inputBeganConnection
	local inputChangedConnection
	local inputEndedConnection
	local diedConnection
	local childAddedConnection
	local characterAddedConnection
	local childRemovedConnection

	local seatedConnection

	local function disconnectEvent(connection) -- 10 equivalent calls inferred from this helper
		if connection then
			connection:disconnect()
		end
	end

	local function DisconnectEvents()
		disconnectEvent(touchTapConnection) -- inferred equivalent call
		disconnectEvent(inputBeganConnection) -- inferred equivalent call
		disconnectEvent(inputChangedConnection) -- inferred equivalent call
		disconnectEvent(inputEndedConnection) -- inferred equivalent call
		disconnectEvent(diedConnection) -- inferred equivalent call
		disconnectEvent(childAddedConnection) -- inferred equivalent call
		disconnectEvent(characterAddedConnection) -- inferred equivalent call

		disconnectEvent(childRemovedConnection) -- inferred equivalent call
		pcall(function() RunService:UnbindFromRenderStep("ClickToMoveRenderUpdate") end)
		disconnectEvent(seatedConnection) -- inferred equivalent call
	end

	local function IsFinite(value): boolean
		return value == value and value ~= math.huge and value ~= -math.huge
	end

	local function findAngleBetweenXZVectors(a, b): number
		return atan2(b.X * a.Z - b.Z * a.X, b.X * a.X + b.Z * a.Z)
	end

	local orbitalCamera = OrbitalCamera()

	local function OnTouchBegan(input, gameProcessed) -- 1 equivalent call inferred from this helper
		if valuesByKey[input] == nil and not gameProcessed then
			count += 1
		end
		valuesByKey[input] = gameProcessed
	end

	local function OnTouchChanged(input, gameProcessed) -- 1 equivalent call inferred from this helper
		if valuesByKey[input] == nil then
			valuesByKey[input] = gameProcessed
			if not gameProcessed then
				count += 1
			end
		end
	end

	local function OnTouchEnded(input, _) -- 1 equivalent call inferred from this helper
		if valuesByKey[input] ~= nil and valuesByKey[input] == false then
			count -= 1
		end
		valuesByKey[input] = nil
	end

	local function OnCharacterAdded(character)
		DisconnectEvents()

		inputBeganConnection = UserInputService.InputBegan:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchBegan(input, gameProcessed) -- inferred equivalent call

				local inBottomLeft = IsInBottomLeft(input.Position) -- inferred equivalent call
				local inBottomRight = IsInBottomRight(input.Position) -- inferred equivalent call
				if inBottomRight or inBottomLeft then
					for k, _ in pairs(valuesByKey) do
						if k ~= input then
							local inBottomLeft2 = IsInBottomLeft(k.Position) -- inferred equivalent call
							local inBottomRight2 = IsInBottomRight(k.Position) -- inferred equivalent call
							if
								k.UserInputState ~= Enum.UserInputState.End
								and (inBottomLeft and inBottomRight2 or inBottomRight and inBottomLeft2)
							then
								if onClickToMoveFailStateChange then
									onClickToMoveFailStateChange:Fire(true)
								end
								return
							end
						end
					end
				end
			end

			if
				gameProcessed == false
				and input.UserInputType == Enum.UserInputType.Keyboard
				and keyCodeSet[input.KeyCode]
			then
				CleanupPath()
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				lastTime = tick()
				position = input.Position
			end
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				lastTime2 = tick()
				position2 = input.Position
			end
		end)

		inputChangedConnection = UserInputService.InputChanged:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchChanged(input, gameProcessed) -- inferred equivalent call
			end
		end)

		inputEndedConnection = UserInputService.InputEnded:connect(function(input, _)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchEnded(input) -- inferred equivalent call
			end

			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				lastTime3 = tick()
				local position = input.Position
				if lastTime3 - lastTime2 < 0.25 and (position - position2).magnitude < 5 then
					local list = { position }
					OnTap(list)
				end
			end
		end)

		touchTapConnection = UserInputService.TouchTap:connect(function(touchPositions, gameProcessed)
			if not gameProcessed then
				OnTap(touchPositions)
			end
		end)

		local function computeThrottle(x) -- 1 equivalent call inferred from this helper
			if x > 0.2 then
				return 0.5 + x ^ 2 / 2
			end
			return 0
		end

		local function getThrottleAndSteer(currentSeatPart, currentPosition) -- 1 equivalent call inferred from this helper
			local cframe = currentSeatPart.CFrame

			local localPoint = cframe:pointToObjectSpace(currentPosition)
			local v = -localPoint.z
			local magnitude = localPoint.magnitude

			local product = computeThrottle(min(1, magnitude / 50)) * math.sign(v) -- inferred equivalent call

			local v4 = -atan2(-localPoint.x, -localPoint.z) / math.rad(45)
			return product, v4
		end

		local function Update()
			if orbitalCamera then
				orbitalCamera.UserPanningTheCamera = true
				if
					orbitalCamera.UserPanningTheCamera
					or orbitalCamera.UpdateTweenFunction and orbitalCamera.UpdateTweenFunction()
				then
					orbitalCamera.UpdateTweenFunction = nil
				end

				orbitalCamera:Update()
			end

			if currentSeatPart then
				if currentPosition then
					local throttleAndSteer, steerFloat = getThrottleAndSteer(currentSeatPart, currentPosition) -- inferred equivalent call
					currentSeatPart.ThrottleFloat = throttleAndSteer
					currentSeatPart.SteerFloat = steerFloat
				else
					currentSeatPart.ThrottleFloat = 0
					currentSeatPart.SteerFloat = 0
				end
			end
		end

		RunService:BindToRenderStep("ClickToMoveRenderUpdate", Enum.RenderPriority.Camera.Value - 1, Update)

		local function onSeated(_, active, seatPart) -- 2 equivalent calls inferred from this helper
			if active then
				if module and UserInputService.TouchEnabled then
					module:Enable()
				end
				if seatPart and seatPart.ClassName == "VehicleSeat" then
					currentSeatPart = seatPart
				end
			else
				currentSeatPart = nil
				if module and UserInputService.TouchEnabled then
					module:Disable()
				end
			end
		end

		local function OnCharacterChildAdded(instance)
			if UserInputService.TouchEnabled and instance:IsA("Tool") then
				instance.ManualActivationOnly = true
			end

			if instance:IsA("Humanoid") then
				disconnectEvent(diedConnection) -- inferred equivalent call
				diedConnection = instance.Died:connect(function()
					if v2 then
						Debris:AddItem(v2.Model, 1)
					end
				end)
				seatedConnection = instance.Seated:connect(function(active, seatPart)
					onSeated(nil, active, seatPart) -- inferred equivalent call
				end)
				if instance.SeatPart then
					onSeated(nil, true, instance.SeatPart) -- inferred equivalent call
				end
			end
		end

		childAddedConnection = character.ChildAdded:connect(function(child)
			OnCharacterChildAdded(child)
		end)
		childRemovedConnection = character.ChildRemoved:connect(function(tool)
			if UserInputService.TouchEnabled and tool:IsA("Tool") then
				tool.ManualActivationOnly = false
			end
		end)
		for _, child in pairs(character:GetChildren()) do
			OnCharacterChildAdded(child)
		end
	end

	local flag = false

	function clickToMoveModule:Stop()
		if flag then
			DisconnectEvents()
			CleanupPath()
			if orbitalCamera then
				orbitalCamera.UpdateTweenFunction = nil
				orbitalCamera:SetEnabled(false)
			end

			if UserInputService.TouchEnabled then
				local character = LocalPlayer.Character
				if character then
					for _, tool in pairs(character:GetChildren()) do
						if tool:IsA("Tool") then
							tool.ManualActivationOnly = false
						end
					end
				end
			end
			currentPosition = nil
			flag = false
		end
	end

	function clickToMoveModule:Start()
		if not flag then
			if LocalPlayer.Character then
				OnCharacterAdded(LocalPlayer.Character)
			end
			characterAddedConnection = LocalPlayer.CharacterAdded:connect(OnCharacterAdded)
			if orbitalCamera then
				orbitalCamera:SetEnabled(true)
			end
			flag = true
		end
	end

	return clickToMoveModule
end

return CreateClickToMoveModule