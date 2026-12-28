local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserNavigationClickToMoveNoDirectPath")
end)
local v = success and result

local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerScripts = LocalPlayer.PlayerScripts

local CameraScript = script:FindFirstAncestor("CameraScript")
local Invisicam
if CameraScript then
	Invisicam = require(CameraScript:WaitForChild("Invisicam"))
end

local parent = script.Parent
local module = require(parent)
local module2
if module then
	local touchJump = parent:FindFirstChild("TouchJump")
	if touchJump then
		module2 = require(touchJump)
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

local clickToMoveFailStateChanged
if UserInputService.TouchEnabled then
	clickToMoveFailStateChanged = module:GetClickToMoveFailStateChanged()
end

local v2 = {}

function v2.ViewSizeX()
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

function v2.ViewSizeY()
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

local function FindCharacterAncestor(instance)
	if instance then
		local humanoid = instance:FindFirstChild("Humanoid")
		if humanoid then
			return instance, humanoid
		end
		return FindCharacterAncestor(instance.Parent)
	end
end
v2.FindCharacterAncestor = FindCharacterAncestor

local function Raycast(origin, direction, options)
	local options2 = options or {}
	local part, v, v3, v4 = FindPartOnRayWithIgnoreList(workspace, origin, options2)
	if part then
		if direction and part.CanCollide == false then
			table.insert(options2, part)
			return Raycast(origin, direction, options2)
		end
		return part, v, v3, v4
	end
	return nil, nil
end
v2.Raycast = Raycast

function v2.AveragePoints(list)
	local currentSize = size
	if #list > 0 then
		for i = 1, #list do
			currentSize += list[i]
		end
		currentSize /= #list
	end
	return currentSize
end

local humanoidsByPlayer = {}
local function findPlayerHumanoid(player) -- 7 equivalent calls inferred from this helper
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

local characters

local function GetCharacter() -- 1 equivalent call inferred from this helper
	return LocalPlayer and LocalPlayer.Character
end

local function GetTorso() -- 1 equivalent call inferred from this helper
	local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
	return playerHumanoid and playerHumanoid.RootPart
end

local function getIgnoreList() -- 2 equivalent calls inferred from this helper
	if characters then
		return characters
	end
	characters = {}
	table.insert(characters, GetCharacter()) -- inferred equivalent call
	return characters
end

local clickToMovePopupAdornee
local function getPopupAdorneePart() -- 1 equivalent call inferred from this helper
	if clickToMovePopupAdornee and not clickToMovePopupAdornee.Parent then
		clickToMovePopupAdornee = nil
	end

	if not clickToMovePopupAdornee then
		clickToMovePopupAdornee = Instance.new("Part")
		clickToMovePopupAdornee.Name = "ClickToMovePopupAdornee"
		clickToMovePopupAdornee.Transparency = 1
		clickToMovePopupAdornee.CanCollide = false
		clickToMovePopupAdornee.Anchored = true
		clickToMovePopupAdornee.Size = Vector3.new(2, 2, 2)
		clickToMovePopupAdornee.CFrame = CFrame.new()

		clickToMovePopupAdornee.Parent = workspace.CurrentCamera
	end

	return clickToMovePopupAdornee
end

local imageHandleAdornments = {}
local function createNewPopup(kind: string)
	local imageHandleAdornment = Instance.new("ImageHandleAdornment")

	imageHandleAdornment.AlwaysOnTop = false
	imageHandleAdornment.Transparency = 1
	imageHandleAdornment.Size = size
	imageHandleAdornment.SizeRelativeOffset = Vector3.zero
	imageHandleAdornment.Image = "rbxasset://textures/ui/move.png"
	imageHandleAdornment.ZIndex = 20

	local v = 0
	if kind == "DestinationPopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(0, 175, 255)
		v = 1.25
	elseif kind == "DirectWalkPopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(0, 175, 255)
		v = 1.25
	elseif kind == "FailurePopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(255, 100, 100)
		v = 1.25
	elseif kind == "PatherPopup" then
		imageHandleAdornment.Color3 = Color3.fromRGB(255, 255, 255)
		v = 1
		imageHandleAdornment.ZIndex = 10
	end
	imageHandleAdornment.Size = Vector2.new(5, 0.1) * v

	local newPopup = {}
	newPopup.Model = imageHandleAdornment

	imageHandleAdornments[#imageHandleAdornments + 1] = imageHandleAdornment

	function newPopup:TweenIn()
		local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
		local tween = TweenService:Create(imageHandleAdornment, tweenInfo, { Size = Vector2.new(2, 2) * v })
		tween:Play()
		TweenService:Create(
			imageHandleAdornment,
			TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0.1),
			{
				Transparency = 0,
				SizeRelativeOffset = Vector3.new(0, v * 1.5, 0),
			}
		):Play()
		return tween
	end

	function newPopup:TweenOut()
		local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tween = TweenService:Create(imageHandleAdornment, tweenInfo, { Size = size })
		tween:Play()

		coroutine.wrap(function()
			tween.Completed:Wait()

			for i = 1, #imageHandleAdornments do
				if imageHandleAdornments[i] == imageHandleAdornment then
					table.remove(imageHandleAdornments, i)
					return
				end
			end
		end)()
		return tween
	end

	function newPopup:Place(vector, _)
		if not self.Model.Parent then
			local popupAdorneePart = getPopupAdorneePart() -- inferred equivalent call
			self.Model.Parent = popupAdorneePart
			self.Model.Adornee = popupAdorneePart

			local ray = Ray.new(vector + Vector3.new(0, 2.5, 0), Vector3.new(0, -10, 0))
			local _, position = workspace:FindPartOnRayWithIgnoreList(ray, {
				workspace.CurrentCamera,
				LocalPlayer.Character,
			})

			self.Model.CFrame = CFrame.new(position) + Vector3.new(0, -v, 0)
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
					tweenOut.Completed:Wait()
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

	class.Finished = Instance.new("BindableEvent")
	class.PathFailed = Instance.new("BindableEvent")

	class.PathComputing = false
	class.PathComputed = false

	class.TargetPoint = targetPoint
	class.TargetSurfaceNormal = targetSurfaceNormal

	class.DiedConn = nil
	class.SeatedConn = nil
	class.MoveToConn = nil
	class.BlockedConn = nil
	class.CurrentPoint = 0

	function class:Cleanup()
		if class.stopTraverseFunc then
			class.stopTraverseFunc()
			class.stopTraverseFunc = nil
		end

		if class.MoveToConn then
			class.MoveToConn:Disconnect()
			class.MoveToConn = nil
		end

		if class.BlockedConn then
			class.BlockedConn:Disconnect()
			class.BlockedConn = nil
		end

		if class.DiedConn then
			class.DiedConn:Disconnect()
			class.DiedConn = nil
		end

		if class.SeatedConn then
			class.SeatedConn:Disconnect()
			class.SeatedConn = nil
		end

		class.humanoid = nil
	end

	function class:Cancel()
		class.Cancelled = true
		class:Cleanup()
	end

	function class:OnPathInterrupted()
		class.Cancelled = true
		class:OnPointReached(false)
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
			if class.pathResult then
				class.BlockedConn = class.pathResult.Blocked:Connect(function(p)
					class:OnPathBlocked(p)
				end)
			end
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

	class.Recomputing = false
	function class:OnPathBlocked(p)
		if not (class.CurrentPoint <= p) or class.Recomputing then
			return
		end

		class.Recomputing = true

		if class.stopTraverseFunc then
			class.stopTraverseFunc()
			class.stopTraverseFunc = nil
		end

		class.pathResult:ComputeAsync(class.humanoid.Torso.CFrame.p, class.TargetPoint)
		class.pointList = class.pathResult:GetWaypoints()
		class.PathComputed = class.pathResult and class.pathResult.Status == Enum.PathStatus.Success or false

		class.stopTraverseFunc, class.setPointFunc = createPopupPath(class.pointList, 4, true)

		if class.PathComputed then
			class.humanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
			class.CurrentPoint = 1
			class:OnPointReached(true)
		else
			class.PathFailed:Fire()
			class:Cleanup()
		end

		class.Recomputing = false
	end

	function class:OnPointReached(flag)
		if flag and not class.Cancelled then
			local v = class.CurrentPoint + 1

			if v > #class.pointList then
				if class.stopTraverseFunc then
					class.stopTraverseFunc()
				end
				class.Finished:Fire()
				class:Cleanup()
			else
				local point = class.pointList[class.CurrentPoint]
				local point2 = class.pointList[v]

				local state = class.humanoid:GetState()
				local isFallingDown = state == Enum.HumanoidStateType.FallingDown
					or state == Enum.HumanoidStateType.Freefall
					or state == Enum.HumanoidStateType.Jumping

				if isFallingDown then
					local isJump = point2.Action == Enum.PathWaypointAction.Jump
					if not isJump and class.CurrentPoint > 1 then
						local point3 = class.pointList[class.CurrentPoint - 1]

						local offset = point.Position - point3.Position
						local offset2 = point2.Position - point.Position

						local unit = Vector2.new(offset.x, offset.z).Unit
						local vector2 = Vector2.new(offset2.x, offset2.z)
						local vector2Unit = vector2.Unit

						isJump = unit:Dot(vector2Unit) < 0.996
					end

					if isJump then
						class.humanoid.FreeFalling:Wait()

						task.wait(0.1)
					end
				end

				local offset = point.Position - point2.Position
				local v3

				if offset.Magnitude > 1e-6 then
					offset = offset.Unit
					local dot = offset:Dot(point2.Position)

					local difference = class.humanoid.RootPart.Position
						- Vector3.new(0, 0.5 * class.humanoid.RootPart.Size.y + class.humanoid.HipHeight, 0)

					local difference2 = offset:Dot(difference) - dot

					v3 = difference2 < 1
				else
					v3 = true
				end

				if class.setPointFunc then
					class.setPointFunc(v)
				end
				class.CurrentPoint = v

				if v3 then
					class:OnPointReached(true)
				else
					if point2.Action == Enum.PathWaypointAction.Jump then
						class.humanoid.Jump = true
					end
					class.humanoid:MoveTo(point2.Position)
				end
			end
		else
			class.PathFailed:Fire()
			class:Cleanup()
		end
	end

	function class:Start()
		if currentSeatPart then
			return
		end

		class.humanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
		if not class.humanoid then
			class.PathFailed:Fire()
			return
		end

		if class.Started then return end
		class.Started = true

		class.stopTraverseFunc, class.setPointFunc = createPopupPath(class.pointList, 4)

		if #class.pointList > 0 then
			class.SeatedConn = class.humanoid.Seated:Connect(function(_) class:OnPathInterrupted() end)
			class.DiedConn = class.humanoid.Died:Connect(function(_) class:OnPathInterrupted() end)
			class.MoveToConn = class.humanoid.MoveToFinished:Connect(function(reached)
				class:OnPointReached(reached)
			end)

			class.CurrentPoint = 1
			class:OnPointReached(true)
		else
			class.PathFailed:Fire()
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
	local clamped = min(v2.ViewSizeY() * 0.33, 250)

	return clamped >= position.X and position.Y > v2.ViewSizeY() - clamped
end

local function IsInBottomRight(position): boolean -- 2 equivalent calls inferred from this helper
	local clamped = min(v2.ViewSizeY() * 0.33, 250)

	return position.X >= v2.ViewSizeX() - clamped and position.Y > v2.ViewSizeY() - clamped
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
local v3
local eventConnection
local eventConnection2

local function CleanupPath()
	currentPosition = nil
	if currentPather then
		currentPather:Cancel()
	end
	if eventConnection then
		eventConnection:Disconnect()
		eventConnection = nil
	end
	if eventConnection2 then
		eventConnection2:Disconnect()
		eventConnection2 = nil
	end
	if v3 then
		local v = v3
		local tweenOut = v:TweenOut()
		local completedConnection
		completedConnection = tweenOut.Completed:connect(function()
			completedConnection:Disconnect()
			v.Model:Destroy()
		end)
		v3 = nil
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

local function showQuickPopupAsync(p, p2)
	local newPopup = createNewPopup(p2)
	newPopup:Place(p, newVector3(0, p.y, 0))
	local tweenIn = newPopup:TweenIn()
	tweenIn.Completed:Wait()
	local tweenOut = newPopup:TweenOut()
	tweenOut.Completed:Wait()
	newPopup.Model:Destroy()
end

local v4 = 0
local function OnTap(list, p)
	local currentCamera = workspace.CurrentCamera
	local character = LocalPlayer.Character
	if not CheckAlive() then -- inferred equivalent call
		return
	end

	if #list == 1 or p then
		if currentCamera then
			local ray = currentCamera:ScreenPointToRay(list[1].x, list[1].y)
			local ray2 = Ray.new(ray.Origin, ray.Direction * 1000)
			local ignoreList = getIgnoreList() -- inferred equivalent call

			local obscuredParts = Invisicam and Invisicam:GetObscuredParts() or {}
			local list2 = {}

			for k, _ in pairs(obscuredParts) do
				list2[#list2 + 1] = k
			end
			for i = 1, #ignoreList do
				list2[#list2 + 1] = ignoreList[i]
			end

			local playerHumanoid = findPlayerHumanoid(LocalPlayer) -- inferred equivalent call
			local raycast, position, targetSurfaceNormal = v2.Raycast(ray2, true, list2)

			local characterAncestor, v5 = v2.FindCharacterAncestor(raycast)
			local torso = GetTorso() -- inferred equivalent call
			local cframePosition = torso.CFrame.p
			if p then
				position = p
				characterAncestor = nil
			end
			if
				not v
				and characterAncestor
				and v5
				and v5.RootPart
				and (v5.Torso.CFrame.p - torso.CFrame.p).magnitude < 7
			then
				local equippedTool = GetEquippedTool(character)
				if equippedTool then
					equippedTool:Activate()
				end
			elseif position and character and not currentSeatPart then
				local pather = Pather(character, position, targetSurfaceNormal)
				if pather:IsValidPath() then
					v4 = 0

					pather:Start()
					if clickToMoveFailStateChanged then
						clickToMoveFailStateChanged:Fire(false)
					end
					CleanupPath()

					local newPopup = createNewPopup("DestinationPopup")
					newPopup:Place(position, newVector3(0, position.y, 0))
					local newPopup2 = createNewPopup("FailurePopup")
					newPopup:TweenIn()

					currentPather = pather
					v3 = newPopup

					eventConnection = pather.Finished.Event:Connect(function()
						if newPopup then
							if v3 == newPopup then
								v3 = nil
							end
							local tweenOut = newPopup:TweenOut()
							local completedConnection
							completedConnection = tweenOut.Completed:Connect(function()
								completedConnection:Disconnect()
								newPopup.Model:Destroy()
								newPopup = nil
							end)
						end
						if v then
							if characterAncestor then
								local equippedTool = GetEquippedTool(character)
								if equippedTool then
									equippedTool:Activate()
								end
							end
						elseif characterAncestor then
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
					eventConnection2 = pather.PathFailed.Event:Connect(function()
						CleanupPath()
						if newPopup2 then
							newPopup2:Place(position, newVector3(0, position.y, 0))
							local tweenIn = newPopup2:TweenIn()
							tweenIn.Completed:Wait()
							local tweenOut = newPopup2:TweenOut()
							tweenOut.Completed:Wait()
							newPopup2.Model:Destroy()
							newPopup2 = nil
						end
					end)
				elseif not v and position then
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

					coroutine.wrap(showQuickPopupAsync)(position, flag and "DirectWalkPopup" or "FailurePopup")
				end
			elseif position and character and currentSeatPart then
				local newPopup = createNewPopup("DestinationPopup")
				v3 = newPopup
				newPopup:Place(position, newVector3(0, position.y, 0))
				newPopup:TweenIn()

				currentPosition = position
				local connectedParts = currentSeatPart:GetConnectedParts(true)

				while wait() do
					if currentSeatPart and v3 == newPopup then
						local extentsSize = getExtentsSize(connectedParts)
						if inExtents(extentsSize, position) then
							task.defer(function()
								local tweenOut = newPopup:TweenOut()
								tweenOut.Completed:Wait()
								newPopup.Model:Destroy()
							end)

							currentPosition = nil
							break
						end
					else
						if currentSeatPart == nil and newPopup == v3 then
							currentPosition = nil
							OnTap(list, position)
						end

						task.defer(function()
							local tweenOut = newPopup:TweenOut()
							tweenOut.Completed:Wait()
							newPopup.Model:Destroy()
						end)

						break
					end
				end
			end
		end
	elseif #list >= 2 and currentCamera then
		local averagePoints = v2.AveragePoints(list)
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
			connection:Disconnect()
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

		inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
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
								if clickToMoveFailStateChanged then
									clickToMoveFailStateChanged:Fire(true)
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

		inputChangedConnection = UserInputService.InputChanged:Connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchChanged(input, gameProcessed) -- inferred equivalent call
			end
		end)

		inputEndedConnection = UserInputService.InputEnded:Connect(function(input, _)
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

		touchTapConnection = UserInputService.TouchTap:Connect(function(touchPositions, gameProcessed)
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

		local lastValue = 0

		local function getThrottleAndSteer(currentSeatPart, currentPosition)
			local cframe = currentSeatPart.CFrame

			local localPoint = cframe:pointToObjectSpace(currentPosition)
			local v = -localPoint.z
			local magnitude = localPoint.magnitude

			local product = computeThrottle(min(1, magnitude / 50)) * math.sign(v) -- inferred equivalent call

			local v5 = -atan2(-localPoint.x, -localPoint.z) / math.rad(45)

			local _ = v5 - lastValue
			lastValue = v5
			local sum = v5 * 1 + v5 * 0.5
			return product, sum
		end

		local function Update()
			if currentSeatPart then
				if currentPosition then
					local throttleAndSteer, steerFloat = getThrottleAndSteer(currentSeatPart, currentPosition)
					currentSeatPart.ThrottleFloat = throttleAndSteer
					currentSeatPart.SteerFloat = steerFloat
				else
					currentSeatPart.ThrottleFloat = 0
					currentSeatPart.SteerFloat = 0
				end
			end

			local position = workspace.CurrentCamera.CFrame.p
			for i = 1, #imageHandleAdornments do
				local imageHandleAdornment = imageHandleAdornments[i]
				imageHandleAdornment.CFrame = CFrame.new(imageHandleAdornment.CFrame.p, position)
			end
		end

		RunService:BindToRenderStep("ClickToMoveRenderUpdate", Enum.RenderPriority.Camera.Value - 1, Update)

		local function onSeated(_, active, seatPart) -- 2 equivalent calls inferred from this helper
			if active then
				if module2 and UserInputService.TouchEnabled then
					module2:Enable()
				end
				if seatPart and seatPart.ClassName == "VehicleSeat" then
					currentSeatPart = seatPart
				end
			else
				currentSeatPart = nil
				if module2 and UserInputService.TouchEnabled then
					module2:Disable()
				end
			end
		end

		local function OnCharacterChildAdded(instance)
			if UserInputService.TouchEnabled and instance:IsA("Tool") then
				instance.ManualActivationOnly = true
			end

			if instance:IsA("Humanoid") then
				disconnectEvent(diedConnection) -- inferred equivalent call
				diedConnection = instance.Died:Connect(function()
					if v3 then
						Debris:AddItem(v3.Model, 1)
					end
				end)
				seatedConnection = instance.Seated:Connect(function(active, seatPart)
					onSeated(nil, active, seatPart) -- inferred equivalent call
				end)
				if instance.SeatPart then
					onSeated(nil, true, instance.SeatPart) -- inferred equivalent call
				end
			end
		end

		childAddedConnection = character.ChildAdded:Connect(function(child)
			OnCharacterChildAdded(child)
		end)
		childRemovedConnection = character.ChildRemoved:Connect(function(tool)
			if UserInputService.TouchEnabled and tool:IsA("Tool") then
				tool.ManualActivationOnly = false
			end
		end)
		for _, child in pairs(character:GetChildren()) do
			OnCharacterChildAdded(child)
		end
	end

	local flag = false

	function clickToMoveModule:Disable()
		if flag then
			DisconnectEvents()
			CleanupPath()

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
	function clickToMoveModule:Stop()
		clickToMoveModule:Disable()
	end

	function clickToMoveModule:Enable()
		if not flag then
			if LocalPlayer.Character then
				OnCharacterAdded(LocalPlayer.Character)
			end
			characterAddedConnection = LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)
			flag = true
		end
	end
	function clickToMoveModule:Start()
		clickToMoveModule:Enable()
	end

	function clickToMoveModule:GetName(): string
		return "ClickToMoveController"
	end

	return clickToMoveModule
end

return CreateClickToMoveModule()