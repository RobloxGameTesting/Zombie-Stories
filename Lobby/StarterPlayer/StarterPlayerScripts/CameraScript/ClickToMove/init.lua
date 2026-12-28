local NewClickToMove = script:FindFirstChild("NewClickToMove")
if NewClickToMove then
	return require(NewClickToMove)
end

local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent
local ClassicCamera = require(parent:WaitForChild("RootCamera"):WaitForChild("ClassicCamera"))

local localPlayer = Players.localPlayer
local mouse = localPlayer:GetMouse()

local vector2 = Vector2.new(0, 0)

local FindPartOnRayWithIgnoreList = workspace.FindPartOnRayWithIgnoreList
local FindPartsInRegion3 = workspace.FindPartsInRegion3

local min = math.min
local max = math.max

local floor = math.floor
local abs = math.abs
local deg = math.deg
local acos = math.acos
local sin = math.sin
local atan2 = math.atan2

local newVector3 = Vector3.new
local newVector2 = Vector2.new
local newCFrame = CFrame.new

local currentSeatPart
local currentPosition
local classicCamera

local onClickToMoveFailStateChange
local enableTouchJump
if UserInputService.TouchEnabled then
	onClickToMoveFailStateChange = Instance.new("BindableEvent")
	onClickToMoveFailStateChange.Name = "OnClickToMoveFailStateChange"
	enableTouchJump = Instance.new("BindableEvent")
	enableTouchJump.Name = "EnableTouchJump"
	local parent2 = script.Parent
	local parent3 = parent2.Parent
	onClickToMoveFailStateChange.Parent = parent3
	enableTouchJump.Parent = parent3
end

local function clamp(value, low, high) -- 2 equivalent calls inferred from this helper
	return low < high and low or value > high and value or high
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

local function ViewSizeX() -- 1 equivalent call inferred from this helper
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

v.ViewSizeX = ViewSizeX

local function ViewSizeY() -- 1 equivalent call inferred from this helper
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

v.ViewSizeY = ViewSizeY

function v.AspectRatio()
	return ViewSizeX() / ViewSizeY() -- inferred equivalent call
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

function v.GetUnitRay(x, y, _, _, currentCamera): Ray
	return currentCamera:ScreenPointToRay(x, y)
end

local function Raycast(origin, direction, options)
	local options2 = options or {}
	local part, v = FindPartOnRayWithIgnoreList(workspace, origin, options2)
	if part then
		if direction and part.CanCollide == false then
			table.insert(options2, part)
			return Raycast(origin, direction, options2)
		end
		return part, v
	end
	return nil, nil
end
v.Raycast = Raycast

function v.Round(number, value: number?)
	value = value or 1
	return floor((number + value / 2) / value) * value
end

function v.AveragePoints(list)
	local currentVector2 = vector2
	if #list > 0 then
		for i = 1, #list do
			currentVector2 += list[i]
		end
		currentVector2 /= #list
	end
	return currentVector2
end

function v.FuzzyEquals(y, y2): boolean
	return y2 < y + 0.1 and y2 > y - 0.1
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
local function findPlayerHumanoid(player) -- 16 equivalent calls inferred from this helper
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

local components = CFrame.new().components
local inverse = CFrame.new().inverse
local acos2 = math.acos

local function fn(cframe, p): number
	local _, _, _, v, _, _, _, v2, _, _, _, v3 = components(inverse(cframe) * p)
	local v4 = (v + v2 + v3 - 1) / 2

	if v4 >= 0.999 then
		return 0
	elseif v4 <= -0.999 then
		return math.pi
	end
	return acos2(v4)
end

local signal = v.Signal
local create = v.Create

local function CreateController()
	local controller = {}

	controller.TorsoLookPoint = nil

	function controller:SetTorsoLookPoint(torsoLookPoint)
		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		if playerHumanoid then
			playerHumanoid.AutoRotate = false
		end
		controller.TorsoLookPoint = torsoLookPoint
		self:UpdateTorso()
		task.delay(2, function()
			if controller.TorsoLookPoint == torsoLookPoint then
				controller.TorsoLookPoint = nil
				if playerHumanoid then
					playerHumanoid.AutoRotate = true
				end
			end
		end)
	end

	function controller:UpdateTorso(position)
		if controller.TorsoLookPoint then
			position = controller.TorsoLookPoint
		else
			return
		end

		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		if torso then
			local direction = (position - torso.CFrame.p).unit
			local unit = newVector3(direction.X, 0, direction.Z).unit
			torso.CFrame = CFrame.new(torso.CFrame.p, torso.CFrame.p + unit)
		end
	end

	return controller
end

local controller = CreateController()

local function GetCharacter() -- 1 equivalent call inferred from this helper
	return localPlayer and localPlayer.Character
end

local function GetTorso() -- 1 equivalent call inferred from this helper
	local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
	return playerHumanoid and playerHumanoid.Torso
end

local function IsPartAHumanoid(part) -- 1 equivalent call inferred from this helper
	return part and part.Parent and part.Parent:FindFirstChild("Humanoid") ~= nil
end

local function doAutoJump()
	local character = GetCharacter() -- inferred equivalent call
	if character == nil then
		return
	end

	local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
	if playerHumanoid == nil then
		return
	end
	local torso = GetTorso() -- inferred equivalent call
	if torso == nil then
		return
	end

	local cframe = torso.CFrame
	local lookVector = cframe.lookVector
	local p = cframe.p

	local ray = Ray.new(p + newVector3(0, -torso.Size.Y / 2, 0), lookVector * 1.5)
	local ray2 = Ray.new(p + newVector3(0, 7 - torso.Size.Y, 0), lookVector * 1.5)

	local part = FindPartOnRayWithIgnoreList(workspace, ray, { character }, false)
	local part2 = FindPartOnRayWithIgnoreList(workspace, ray2, { character }, false)

	if part and part2 == nil and part.CanCollide == true and not IsPartAHumanoid(part) then -- inferred equivalent call
		playerHumanoid.Jump = true
	end
end

local byState = {
	[Enum.HumanoidStateType.FallingDown] = false,
	[Enum.HumanoidStateType.Flying] = false,
	[Enum.HumanoidStateType.Freefall] = false,
	[Enum.HumanoidStateType.GettingUp] = false,
	[Enum.HumanoidStateType.Ragdoll] = false,
	[Enum.HumanoidStateType.Running] = false,
	[Enum.HumanoidStateType.Seated] = false,
	[Enum.HumanoidStateType.Swimming] = false,

	[Enum.HumanoidStateType.Climbing] = false,
}

local function enableAutoJump(): boolean -- 1 equivalent call inferred from this helper
	local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
	local state = playerHumanoid and playerHumanoid:GetState()
	if state then
		return byState[state] == nil
	end
	return false
end

local function getAutoJump(): boolean -- 1 equivalent call inferred from this helper
	return true
end

local function vec3IsZero(vector3): boolean -- 1 equivalent call inferred from this helper
	return vector3.magnitude < 0.05
end

local function calcDesiredWalkVelocity()
	return Vector3.one
end

local function preStepSimulatorSide(_) -- 1 equivalent call inferred from this helper
	if getAutoJump() and enableAutoJump() and not vec3IsZero(Vector3.one) then -- inferred equivalent call
		doAutoJump()
	end
end

local function AutoJumper()
	local class = {}
	local running = false
	local currentThread

	function class:Run()
		running = true
		local thread
		thread = coroutine.create(function()
			while running and thread == currentThread do
				class:Step()
				task.wait()
			end
		end)
		currentThread = thread
		coroutine.resume(thread)
	end

	function class:Stop()
		running = false
	end

	function class:Step()
		preStepSimulatorSide() -- inferred equivalent call
	end

	return class
end

local function CreateDestinationIndicator(position)
	local part = create("Part")(
		{
			Name = "PathGlobe",
			TopSurface = "Smooth",
			BottomSurface = "Smooth",
			Shape = "Ball",
			CanCollide = false,
			Size = Vector3.new(2, 2, 2),
			BrickColor = BrickColor.new("Institutional white"),
			Transparency = 0,
			Anchored = true,
			CFrame = CFrame.new(position),
		}
	)
	return part
end

local function Pather(character, position)
	local class = {}

	class.Cancelled = false
	class.Started = false

	class.Finished = signal.Create()
	class.PathFailed = signal.Create()
	class.PathStarted = signal.Create()

	class.PathComputed = false

	function class:YieldUntilPointReached(_, position, duration): boolean
		duration = duration or 10_000_000

		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		local startTime = tick()
		local lastTime = startTime
		while torso and duration > tick() - startTime and class.Cancelled == false do
			local offset = position - torso.CFrame.p
			local magnitude = (offset * Vector3.new(1, 0, 1)).magnitude
			if magnitude < 6 and offset.Y >= 2.2 then
				playerHumanoid.Jump = true
			end

			if magnitude < 2 then
				return true
			end

			if tick() - lastTime > 1.5 then
				playerHumanoid:MoveTo(position)
				lastTime = tick()
			end
			controller:UpdateTorso(position)
			task.wait()
		end
		return false
	end

	function class:Cancel()
		class.Cancelled = true
		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		if playerHumanoid and torso then
			playerHumanoid:MoveTo(torso.CFrame.p)
		end
	end

	function class:CheckOcclusion(origin, p, p2, p3): boolean
		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		if p3 == nil then
			p3 = torso and newVector3(torso.Size.X / 2, 0, torso.Size.Z / 2) or Vector3.new(1, 0, 1)
		end

		local direction = p - origin
		local unit = direction.unit

		local product = Vector3.yAxis:Cross(unit) * p3

		local raycast = v.Raycast(Ray.new(origin + product, direction + product), true, { p2 })
		local raycast2 = v.Raycast(Ray.new(origin, direction), true, { p2 })
		local raycast3 = v.Raycast(Ray.new(origin - product, direction - product), true, { p2 })

		if raycast or raycast2 or raycast3 then
			return false
		end

		local _ = (p + origin) / 2

		for i = 1, floor(direction.magnitude / 2) do
			local raycast4 = v.Raycast(Ray.new(origin + unit * i * 2, Vector3.new(0, -7, 0)), true, { p2 })
			if not raycast4 then
				return false
			end
		end

		return true
	end

	function class:SmoothPoints(pointList)
		local points = {}

		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		for i = 1, #pointList do
			table.insert(points, pointList[i])
		end

		for i = #points - 1, 1, -1 do
			local index = i
			if index + 1 <= #points then
				local point = points[index + 1]
				local point2 = points[index]

				local v2 = points[index - 1]
				if v2 == nil then
					v2 = torso and newVector3(torso.CFrame.p.X, point2.Y, torso.CFrame.p.Z)
				end

				if
					v2
					and v.FuzzyEquals(point2.Y, v2.Y)
					and v.FuzzyEquals(point2.Y, point.Y)
					and class:CheckOcclusion(v2, point, character)
				then
					table.remove(points, index)
				end
			end
		end

		return points
	end

	function class:CheckNeighboringCells(character)
		local result = {}
		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = character and playerHumanoid and playerHumanoid.Torso
		if torso then
			local cframe = torso.CFrame
			local p = cframe.p

			local vector3 = newVector3(v.Round(p.X - 2, 4) + 2, v.Round(p.Y - 2, 4) + 2, v.Round(p.Z - 2, 4) + 2)
			local list = {}

			table.insert(list, vector3 + Vector3.new(-4, 0, -4))
			table.insert(list, vector3 + Vector3.new(-4, 0, 4))
			table.insert(list, vector3 + Vector3.new(4, 0, -4))
			table.insert(list, vector3 + Vector3.new(4, 0, 4))

			for _, item in pairs(list) do
				local result2 = class:CheckOcclusion(vector3, item, character, Vector3.zero)
				if result2 then
					table.insert(result, item)
				end
			end
		end
		return result
	end

	function class:ComputeDirectPath()
		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		if torso then
			local cframePosition = torso.CFrame.p
			local currentPosition = position
			if (currentPosition - cframePosition).magnitude < 150 then
				currentPosition -= (currentPosition - cframePosition).unit * 2
				if class:CheckOcclusion(cframePosition, currentPosition, character, Vector3.zero) then
					local directPath = {}
					directPath.Status = Enum.PathStatus.Success
					function directPath:GetPointCoordinates()
						return { currentPosition }
					end
					return directPath
				end
			end
		end
	end

	local function AllAxisInThreshhold(position, point, p: number): boolean -- 1 equivalent call inferred from this helper
		return abs(position.X - point.X) <= p and abs(position.Y - point.Y) <= p and abs(position.Z - point.Z) <= p
	end

	function class:ComputePath()
		local flag = false
		local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
		local torso = playerHumanoid and playerHumanoid.Torso
		if torso then
			if class.PathComputed then return end
			class.PathComputed = true

			local success = pcall(function()
				class.pathResult = PathfindingService:ComputeSmoothPathAsync(
					torso.CFrame.p - Vector3.new(0, 3, 0),
					position,
					400
				)
				flag = true
			end)
			if not success then
				class.pathResult = PathfindingService:ComputeRawPathAsync(
					torso.CFrame.p - Vector3.new(0, 3, 0),
					position,
					400
				)
				flag = false
			end
			class.pointList = class.pathResult and class.pathResult:GetPointCoordinates()
			local flag2 = false
			if class.pathResult.Status == Enum.PathStatus.FailFinishNotEmpty then
				local difference = position - workspace.CurrentCamera.CoordinateFrame.p
				if difference.magnitude > 2 then
					local difference2 = position - difference.unit * 2.1
					local success2 = pcall(function()
						class.pathResult = PathfindingService:ComputeSmoothPathAsync(torso.CFrame.p, difference2, 400)
						flag = true
					end)
					if not success2 then
						class.pathResult = PathfindingService:ComputeRawPathAsync(torso.CFrame.p, difference2, 400)
						flag = false
					end
					class.pointList = class.pathResult and class.pathResult:GetPointCoordinates()
					flag2 = true
				end
			end
			if
				class.pathResult.Status == Enum.PathStatus.ClosestNoPath
				and #class.pointList >= 1
				and flag2 == false
			then
				local point = class.pointList[#class.pointList]
				if
					AllAxisInThreshhold(position, point, 4) -- inferred equivalent call
					and (torso.CFrame.p - position).magnitude > (point - position).magnitude
				then
					class.pathResult = {
						Status = Enum.PathStatus.Success,
						GetPointCoordinates = function(self)
							return { class.pointList }
						end,
					}
					flag2 = true
				end
			end
			if
				(
					class.pathResult.Status == Enum.PathStatus.FailStartNotEmpty
					or class.pathResult.Status == Enum.PathStatus.ClosestNoPath
				)
				and flag2 == false
			then
				local result = class:CheckNeighboringCells(character)
				for _, v in pairs(result) do
					local pathResult
					local success2 = pcall(function()
						pathResult = PathfindingService:ComputeSmoothPathAsync(v, position, 400)
						flag = true
					end)
					if not success2 then
						pathResult = PathfindingService:ComputeRawPathAsync(v, position, 400)
						flag = false
					end
					if pathResult and pathResult.Status == Enum.PathStatus.Success then
						class.pathResult = pathResult
						if class.pathResult then
							class.pointList = class.pathResult:GetPointCoordinates()
							table.insert(class.pointList, 1, v)
						end

						break
					end
				end
			end
		end

		return flag
	end

	function class:IsValidPath(): boolean
		class:ComputePath()
		local status = class.pathResult.Status
		return status == Enum.PathStatus.Success
	end

	function class:GetPathStatus()
		class:ComputePath()
		return class.pathResult.Status
	end

	function class:Start()
		if currentSeatPart then
			return
		end
		task.defer(function()
			local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call

			local torso = playerHumanoid and playerHumanoid.Torso
			if torso then
				if class.Started then return end
				class.Started = true

				local path = class:ComputePath()
				if class:IsValidPath() then
					class.PathStarted:fire()

					local positions = path and class.pointList or class:SmoothPoints(class.pointList)
					for k, position in pairs(positions) do
						if playerHumanoid then
							if class.Cancelled then
								return
							end

							playerHumanoid:MoveTo(position)

							local magnitude = ((torso.CFrame.p - position) * Vector3.new(1, 0, 1)).magnitude
							local v2 = 10
							if abs(playerHumanoid.WalkSpeed) > 0 then
								v2 = magnitude / abs(playerHumanoid.WalkSpeed)
							end

							local running = true

							if k == 1 and classicCamera then
								local lookAtPreserveHeight = classicCamera:LookAtPreserveHeight(positions[#positions])
								classicCamera:TweenCameraLook(lookAtPreserveHeight)
							end

							if (playerHumanoid.Torso.CFrame.p - position).magnitude > 9 then
								task.defer(function()
									while running and class.Cancelled == false do
										if classicCamera then
											local cameraLook = classicCamera:GetCameraLook()
											local unit = (cameraLook * Vector3.new(1, 0, 1)).unit
											local unit2 = (
												(position - classicCamera.cframe.p)
												* Vector3.new(1, 0, 1)
											).unit

											local v3 = deg(acos((unit:Dot(unit2))))

											if
												tick() - v.GetLastInput() > 2
												and v3 > workspace.CurrentCamera.FieldOfView / 2
											then
												local lookAtPreserveHeight = classicCamera:LookAtPreserveHeight(position)
												classicCamera:TweenCameraLook(lookAtPreserveHeight)
											end
										end

										task.wait(0.1)
									end
								end)
							end

							local result = class:YieldUntilPointReached(character, position, v2 * 3 + 1)

							running = false

							if not result then
								class.PathFailed:fire()
								return
							end
						end
					end

					class.Finished:fire()
					return
				end
			end
			class.PathFailed:fire()
		end)
	end

	return class
end

local function FlashRed(destinationIndicator) -- 2 equivalent calls inferred from this helper
	local brickColor = destinationIndicator.BrickColor
	local brickColor2 = BrickColor.new("Really red")
	local startTime = tick()

	task.defer(function()
		while destinationIndicator and tick() - startTime < 4 do
			destinationIndicator.BrickColor = brickColor
			task.wait(0.13)
			if destinationIndicator then
				destinationIndicator.BrickColor = brickColor2
			end
			task.wait(0.13)
		end
	end)
end

local function IsInBottomLeft(position): boolean -- 2 equivalent calls inferred from this helper
	local clamped = math.min(v.ViewSizeY() * 0.33, 250)

	return clamped >= position.X and position.Y > v.ViewSizeY() - clamped
end

local function IsInBottomRight(position): boolean -- 2 equivalent calls inferred from this helper
	local clamped = math.min(v.ViewSizeY() * 0.33, 250)

	return position.X >= v.ViewSizeX() - clamped and position.Y > v.ViewSizeY() - clamped
end

local function CheckAlive(_): boolean -- 1 equivalent call inferred from this helper
	local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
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

local function ExploreWithRayCast(origin, unit)
	local cframes = {}

	for i = 0, 15 do
		table.insert(cframes, CFrame.Angles(0, math.rad(22.5) * i, 0) * unit)
	end

	local result = {}

	local function ExploreHeuristic()
		for _, v in pairs(result) do
			local midpoint = ((-1 * unit):Dot(v.Vector) + 1) / 2
			local v2 = v.Distance / 40
			v.Value = midpoint * v2
		end
	end

	for _, vector in pairs(cframes) do
		local _, v2 = v.Raycast(Ray.new(origin, vector * 40), true, { localPlayer.Character })
		if v2 then
			table.insert(result, { Vector = vector, Distance = (v2 - origin).magnitude })
		else
			table.insert(result, { Vector = vector, Distance = 40 })
		end
	end

	ExploreHeuristic()

	table.sort(result, function(a, b) return a.Value > b.Value end)

	return result
end

local count = 1
local currentPather
local v2
local finishedConnection
local pathFailedConnection

local function CleanupPath() -- 5 equivalent calls inferred from this helper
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
		Debris:AddItem(v2, 0)
		v2 = nil
	end
end

local function getExtentsSize(connectedParts)
	local x = connectedParts[1].Position.X
	local y = connectedParts[1].Position.Y
	local z = connectedParts[1].Position.Z
	local x2 = connectedParts[1].Position.X
	local y2 = connectedParts[1].Position.Y
	local z2 = connectedParts[1].Position.Z
	for i = 2, #connectedParts do
		x = max(x, connectedParts[i].Position.X)
		y = max(y, connectedParts[i].Position.Y)
		z = max(z, connectedParts[i].Position.Z)
		x2 = min(x2, connectedParts[i].Position.X)
		y2 = min(y2, connectedParts[i].Position.Y)
		z2 = min(z2, connectedParts[i].Position.Z)
	end
	return Region3.new(newVector3(x2, y2, z2), newVector3(x, y, z))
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

local autoJumper
local count2 = 0
local count3 = 0
local function OnTap(list, p)
	count += 1

	local currentCamera = workspace.CurrentCamera
	local character = localPlayer.Character
	if not CheckAlive() then -- inferred equivalent call
		return
	end

	if #list == 1 or p then
		if currentCamera then
			local unitRay = v.GetUnitRay(list[1].x, list[1].y, mouse.ViewSizeX, mouse.ViewSizeY, currentCamera)
			local ray = Ray.new(unitRay.Origin, unitRay.Direction * 400)
			local raycast, position = v.Raycast(ray, true, { character })

			local chacterAncestor, v3 = v.FindChacterAncestor(raycast)
			local torso = character
				and character:FindFirstChild("Humanoid")
				and character:FindFirstChild("Humanoid").Torso
			local cframePosition = torso.CFrame.p
			if p then
				position = p
				chacterAncestor = nil
			end
			if chacterAncestor and v3 and v3.Torso and (v3.Torso.CFrame.p - torso.CFrame.p).magnitude < 7 then
				CleanupPath() -- inferred equivalent call

				local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
				if playerHumanoid then
					playerHumanoid:MoveTo(position)
				end

				count2 += 1

				local equippedTool = GetEquippedTool(character)
				if equippedTool then
					equippedTool:Activate()
				end
			elseif position and character and not currentSeatPart then
				local pather = Pather(character, position)
				if pather:IsValidPath() then
					count3 = 0

					localPlayer:Move(Vector3.xAxis)
					localPlayer:Move(Vector3.zero)
					pather:Start()
					if onClickToMoveFailStateChange then
						onClickToMoveFailStateChange:Fire(false)
					end
					CleanupPath() -- inferred equivalent call

					local destinationIndicator = CreateDestinationIndicator(position)
					destinationIndicator.Parent = currentCamera

					currentPather = pather
					v2 = destinationIndicator

					if autoJumper then
						autoJumper:Run()
					end

					finishedConnection = pather.Finished:connect(function()
						if autoJumper then
							autoJumper:Stop()
						end
						if destinationIndicator then
							if v2 == destinationIndicator then
								v2 = nil
							end
							Debris:AddItem(destinationIndicator, 0)
							destinationIndicator = nil
						end
						if chacterAncestor then
							local playerHumanoid = findPlayerHumanoid(localPlayer) -- inferred equivalent call
							count2 += 1

							local equippedTool = GetEquippedTool(character)
							if equippedTool then
								equippedTool:Activate()
							end
							if playerHumanoid then
								playerHumanoid:MoveTo(position)
							end
						end
						local position2 = torso and torso.CFrame.p
						if position2 and cframePosition and tick() - v.GetLastInput() > 2 then
							local exploreWithRayCast = ExploreWithRayCast(
								position2,
								((cframePosition - position2) * Vector3.new(1, 0, 1)).unit
							)

							if
								exploreWithRayCast[1]
								and exploreWithRayCast[1].Vector
								and exploreWithRayCast[1].Vector.magnitude >= 0.5
								and exploreWithRayCast[1].Distance > 3
								and classicCamera
							then
								local lookAtPreserveHeight = classicCamera:LookAtPreserveHeight(
									position2 + exploreWithRayCast[1].Vector * exploreWithRayCast[1].Distance
								)
								classicCamera:TweenCameraLook(lookAtPreserveHeight)
							end
						end
					end)
					pathFailedConnection = pather.PathFailed:connect(function()
						if autoJumper then
							autoJumper:Stop()
						end
						if destinationIndicator then
							FlashRed(destinationIndicator) -- inferred equivalent call
							Debris:AddItem(destinationIndicator, 3)
						end
					end)
				elseif position then
					local destinationIndicator = CreateDestinationIndicator(position)
					FlashRed(destinationIndicator) -- inferred equivalent call
					Debris:AddItem(destinationIndicator, 1)
					destinationIndicator.Parent = currentCamera
					if v2 == nil then
						count3 += 1
						if count3 >= 3 then
							if onClickToMoveFailStateChange then
								onClickToMoveFailStateChange:Fire(true)
							end
							CleanupPath() -- inferred equivalent call
						end
					end
				end
			elseif position and character and currentSeatPart then
				local destinationIndicator = CreateDestinationIndicator(position)
				destinationIndicator.Parent = currentCamera
				v2 = destinationIndicator
				currentPosition = position
				local connectedParts = currentSeatPart:GetConnectedParts(true)

				while wait() do
					if currentSeatPart and v2 == destinationIndicator then
						local extentsSize = getExtentsSize(connectedParts)
						if inExtents(extentsSize, destinationIndicator.Position) then
							Debris:AddItem(destinationIndicator, 0)

							currentPosition = nil
							break
						end
					else
						Debris:AddItem(destinationIndicator, 0)
						if currentSeatPart == nil and destinationIndicator == v2 then
							currentPosition = nil
							OnTap(list, position)
						end

						break
					end
				end
			end
		end
	elseif #list >= 2 and currentCamera then
		count2 += 1

		local averagePoints = v.AveragePoints(list)
		local _unitRay = v.GetUnitRay(averagePoints.x, averagePoints.y, mouse.ViewSizeX, mouse.ViewSizeY, currentCamera)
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
	local position = Vector2.new()
	local lastTime2 = tick()
	local position2 = Vector2.new()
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
	local renderSteppedConnection
	local seatedConnection

	local function disconnectEvent(connection) -- 11 equivalent calls inferred from this helper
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
		disconnectEvent(renderSteppedConnection) -- inferred equivalent call
		disconnectEvent(childRemovedConnection) -- inferred equivalent call
		pcall(function() RunService:UnbindFromRenderStep("ClickToMoveRenderUpdate") end)
		disconnectEvent(seatedConnection) -- inferred equivalent call
	end

	local function IsFinite(angleBetweenXZVectors): boolean -- 1 equivalent call inferred from this helper
		return angleBetweenXZVectors == angleBetweenXZVectors
			and angleBetweenXZVectors ~= math.huge
			and angleBetweenXZVectors ~= -math.huge
	end

	local function findAngleBetweenXZVectors(lookVector, cameraLook): number -- 1 equivalent call inferred from this helper
		return atan2(
			cameraLook.X * lookVector.Z - cameraLook.Z * lookVector.X,
			cameraLook.X * lookVector.X + cameraLook.Z * lookVector.Z
		)
	end

	classicCamera = ClassicCamera()

	function classicCamera:LookAtPreserveHeight(position): CFrame
		local currentCamera = workspace.CurrentCamera

		local p = currentCamera.Focus.p

		local cframe = classicCamera.cframe
		local magnitude = newVector3(cframe.lookVector.x, 0, cframe.lookVector.z).magnitude
		local sum = (newVector3(position.x, p.y, position.z) - p).unit * magnitude
			+ newVector3(0, cframe.lookVector.y, 0)

		local distance = (p - cframe.p).magnitude

		local difference = p - sum.unit * distance
		return CFrame.new(difference, difference + sum)
	end

	local lerp = CFrame.new().lerp
	function classicCamera:TweenCameraLook(lookAtPreserveHeight, p)
		local function SCurve(x) -- 1 equivalent call inferred from this helper
			return 1 / (1 + 2.718281828459 ^ (-x * 1.5))
		end

		local function easeOutSine(t, start, change, duration) -- 1 equivalent call inferred from this helper
			if t >= duration then return start + change end
			return change * sin(t / duration * (math.pi / 2)) + start
		end

		local cframe = newCFrame(Vector3.zero, self:GetCameraLook())
		local difference = lookAtPreserveHeight - lookAtPreserveHeight.p
		local result = fn(cframe, difference)
		local clamped = clamp(0, math.pi, result) -- inferred equivalent call
		local v = 0.65 * SCurve(clamped - math.rad(45)) + 0.15 -- inferred equivalent call
		if p then
			v = clamped / p
		end
		local startTime = tick()
		local duration = startTime + v

		function self.UpdateTweenFunction(): boolean
			local elapsed = tick() - startTime
			local clamped = clamp(0, 1, easeOutSine(elapsed, 0, 1, v)) -- inferred equivalent call
			local lerpedCFrame = lerp(cframe, difference, clamped)
			local angleBetweenXZVectors = findAngleBetweenXZVectors(lerpedCFrame.lookVector, self:GetCameraLook()) -- inferred equivalent call
			if IsFinite(angleBetweenXZVectors) and abs(angleBetweenXZVectors) > 0.0001 then -- inferred equivalent call
				self.RotateInput += newVector2(angleBetweenXZVectors, 0)
			end
			return elapsed >= duration or clamped >= 1
		end
	end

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
				CleanupPath() -- inferred equivalent call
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

		if not UserInputService.TouchEnabled then
			if autoJumper then
				autoJumper:Stop()
				autoJumper = nil
			end
			autoJumper = AutoJumper()
		end

		local function getThrottleAndSteer(currentSeatPart2, currentPosition2)
			local vector = currentPosition2 - currentSeatPart2.Position
			vector = newVector3(vector.X, 0, vector.Z).unit
			local unit = newVector3(currentSeatPart2.CFrame.lookVector.X, 0, currentSeatPart2.CFrame.lookVector.Z).unit
			local difference = vector - unit
			local magnitude = difference.magnitude
			local v = deg(acos((vector:Dot(unit))))
			local flag = currentSeatPart2.CFrame:pointToObjectSpace(currentPosition2).X > 0
			local v3 = 0
			if magnitude < 0.25 then
				v3 = 1
			end
			if magnitude > 1.8 then
				v3 = -1
			end
			local offset = currentSeatPart.Position - currentPosition
			local velocity = currentSeatPart.Velocity
			if velocity.magnitude * 1.5 > offset.magnitude then
				if velocity.magnitude * 0.5 > offset.magnitude then
					v3 = -v3
				else
					v3 = 0
				end
			end
			local v4 = 0
			if v > 5 and v < 175 then
				if flag then
					v4 = 1
				else
					v4 = -1
				end
			end
			local magnitude2 = deg(currentSeatPart.RotVelocity.magnitude)
			local clamped = max(min(v, 180 - v), 10)
			if (currentSeatPart.RotVelocity.X < 0) == (v4 < 0) and clamped < magnitude2 * 1.5 then
				if clamped < magnitude2 * 0.5 then
					v4 = -v4
				else
					v4 = 0
				end
			end

			return v3, v4
		end

		local function Update()
			if classicCamera then
				if
					classicCamera.UserPanningTheCamera
					or classicCamera.UpdateTweenFunction and classicCamera.UpdateTweenFunction()
				then
					classicCamera.UpdateTweenFunction = nil
				end

				classicCamera:Update()
			end

			if currentSeatPart and currentPosition then
				local throttleAndSteer, steer = getThrottleAndSteer(currentSeatPart, currentPosition)
				currentSeatPart.Throttle = throttleAndSteer
				currentSeatPart.Steer = steer
			end
		end

		local success = pcall(function()
			RunService:BindToRenderStep("ClickToMoveRenderUpdate", Enum.RenderPriority.Camera.Value - 1, Update)
		end)
		if not success then
			if renderSteppedConnection then
				renderSteppedConnection:disconnect()
			end
			renderSteppedConnection = RunService.RenderStepped:connect(Update)
		end

		local flag = false
		local flag2 = false
		local function onSeated(instance, active, seatPart) -- 1 equivalent call inferred from this helper
			if active then
				if enableTouchJump then
					enableTouchJump:Fire(true)
				end
				if seatPart and seatPart.ClassName == "VehicleSeat" then
					currentSeatPart = seatPart
					if autoJumper then
						autoJumper:Stop()
						autoJumper = nil
						flag = true
					else
						flag = false
					end
					if instance.AutoJumpEnabled then
						flag2 = true
						instance.AutoJumpEnabled = false
					end
				end
			else
				currentSeatPart = nil
				if enableTouchJump then
					enableTouchJump:Fire(false)
				end
				if flag then
					autoJumper = AutoJumper()
					flag = false
				end
				if flag2 then
					instance.AutoJumpEnabled = true
					flag2 = false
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
					Debris:AddItem(v2, 1)
					if autoJumper then
						autoJumper:Stop()
						autoJumper = nil
					end
				end)

				seatedConnection = instance.Seated:connect(function(active, seatPart)
					onSeated(instance, active, seatPart)
				end)
				if instance.SeatPart then
					onSeated(instance, true, instance.SeatPart) -- inferred equivalent call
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
			CleanupPath() -- inferred equivalent call
			if autoJumper then
				autoJumper:Stop()
				autoJumper = nil
			end
			if classicCamera then
				classicCamera.UpdateTweenFunction = nil
				classicCamera:SetEnabled(false)
			end

			if UserInputService.TouchEnabled then
				local character = localPlayer.Character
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
			if localPlayer.Character then
				OnCharacterAdded(localPlayer.Character)
			end
			characterAddedConnection = localPlayer.CharacterAdded:connect(OnCharacterAdded)
			if classicCamera then
				classicCamera:SetEnabled(true)
			end
			flag = true
		end
	end

	return clickToMoveModule
end

return CreateClickToMoveModule