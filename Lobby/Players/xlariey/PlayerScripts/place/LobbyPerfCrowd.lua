local LocalPlayer = game:GetService("Players").LocalPlayer
local HolsterVisibility = require(script.Parent.HolsterVisibility)
local LobbyMetrics = require(script.Parent.LobbyMetrics)
local LobbyPerfCrowd = {}
local list = {}
local lobbyPerfCrowd
local currentState

local function startBenchmark(key, cframe)
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return
	end
	local currentCameraCFrame = currentCamera.CFrame
	local viewportSize = currentCamera.ViewportSize
	local fieldOfView = currentCamera.FieldOfView
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Name
	end)
	local UserInputService = game:GetService("UserInputService")
	local resolvedQualityTier = LocalPlayer:GetAttribute("ResolvedQualityTier")
	local state = { start = os.clock(), seen = {}, times = {}, observations = "Sampling for 9 s" }
	currentState = state
	local list2 = {}
	local elapsed = 0
	local renderStepped = false
	local renderStepped2 = false
	local renderStepped3 = false
	state.connection = game:GetService("RunService").RenderStepped:Connect(function(dt)
		if currentState ~= state then
			return
		end

		if
			workspace.CurrentCamera ~= currentCamera
			or currentCamera.ViewportSize ~= viewportSize
			or math.abs(currentCamera.FieldOfView - fieldOfView) > 0.1
			or (currentCamera.CFrame.Position - currentCameraCFrame.Position).Magnitude > 0.25
			or currentCamera.CFrame.LookVector:Dot(currentCameraCFrame.LookVector) < 0.9998
			or currentCamera.CFrame.UpVector:Dot(currentCameraCFrame.UpVector) < 0.9998
		then
			renderStepped = true
		end
		if LocalPlayer:GetAttribute("ResolvedQualityTier") ~= resolvedQualityTier then
			renderStepped2 = true
		end
		if dt > 0.5 then
			renderStepped3 = true
		end
		if elapsed >= 5 then
			table.insert(list2, dt * 1000)
		end
		elapsed += dt
		if elapsed < 9 then
			return
		end
		state.connection:Disconnect()
		state.connection = nil
		state.observations = string.format(
			"%d %s / %s / %s / %s / %dx%d / FOV %.1f / %.1f MB%s%s%s\n%s\nOrigin %s / camera %s",
			#list,
			key,
			UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "touch" or "other",
			if success then result else "unknown",
			tostring(resolvedQualityTier),
			viewportSize.X,
			viewportSize.Y,
			fieldOfView,
			game:GetService("Stats"):GetTotalMemoryUsageMb(),
			renderStepped and " / view changed" or "",
			renderStepped2 and " / tier changed" or "",
			renderStepped3 and " / interrupted" or "",
			LobbyMetrics.Summary(list2),
			tostring(cframe),
			tostring(currentCameraCFrame)
		)
	end)
end

function LobbyPerfCrowd.Installed(key)
	local currentState2 = currentState
	if not currentState2 or not currentState2.connection or type(key) ~= "table" or currentState2.seen[key] then
		return
	end
	currentState2.seen[key] = true
	table.insert(currentState2.times, math.round((os.clock() - currentState2.start) * 1000))
end

function LobbyPerfCrowd.Report(): string?
	if not currentState then
		return nil
	end
	local times = currentState.times
	return string.format(
		"Time to 1 / 3 / 5 dressed rigs (ms) %s / %s / %s\n%s",
		times[1] or "-",
		times[3] or "-",
		times[5] or "-",
		currentState.observations
	)
end

function LobbyPerfCrowd.Count()
	return #list
end

function LobbyPerfCrowd.Clear()
	if currentState and currentState.connection then
		currentState.connection:Disconnect()
	end
	currentState = nil
	for _, item in list do
		if LobbyPerfCrowd.Forget then
			LobbyPerfCrowd.Forget(item.key)
		end
	end
	table.clear(list)
	if lobbyPerfCrowd then
		lobbyPerfCrowd:Destroy()
		lobbyPerfCrowd = nil
	end
end

function LobbyPerfCrowd.Stage(count, key): string
	if count == 0 then
		LobbyPerfCrowd.Clear()
		return "Crowd cleared."
	end
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return "Wait for your lobby character to spawn."
	end
	local entry = require(script.Parent.LobbyPerfWeaponSets)[key]
	local cframe = humanoidRootPart.CFrame
	local archivable = character.Archivable
	character.Archivable = true
	local characterClone = character:Clone()
	character.Archivable = archivable
	if not characterClone then
		return "Character clone unavailable."
	end

	for _, descendant in characterClone:GetDescendants() do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Tool")
			or descendant:IsA("Sound")
			or descendant:IsA("ForceField")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide, descendant.CanTouch, descendant.CanQuery = false, false, false
		end
		for _, tag in descendant:GetTags() do
			descendant:RemoveTag(tag)
		end
	end
	for _, tag in characterClone:GetTags() do
		characterClone:RemoveTag(tag)
	end
	characterClone.HumanoidRootPart.Anchored = true
	local humanoid = characterClone:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		characterClone:Destroy()
		return "Character has no Humanoid."
	end
	if not humanoid:FindFirstChildOfClass("Animator") then
		Instance.new("Animator", humanoid)
	end

	LobbyPerfCrowd.Clear()
	lobbyPerfCrowd = Instance.new("Folder")
	lobbyPerfCrowd.Name = "LobbyPerfCrowd"
	lobbyPerfCrowd.Parent = workspace.Ignore
	local animation = Instance.new("Animation")
	animation.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R6 and "rbxassetid://180435571"
		or "rbxassetid://507766666"

	animation.Parent = lobbyPerfCrowd
	for i = 1, count do
		local characterClone2 = characterClone:Clone()
		characterClone2.Name = "PerfRig" .. i
		local rounded = math.floor((i - 1) / 6)
		local v = rounded * 8 + 8
		local clamped = math.min(6, count - rounded * 6)
		local angle = (((i - 1) % 6 + 0.5) / clamped - 0.5) * math.rad(70)

		local worldPoint = cframe:PointToWorldSpace(Vector3.new(math.sin(angle) * v, 0, -math.cos(angle) * v))
		characterClone2:PivotTo(CFrame.lookAt(worldPoint, cframe.Position) * CFrame.Angles(0, i % 2 * math.pi, 0))
		characterClone2.Parent = lobbyPerfCrowd
		local animator = characterClone2:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
		local success, result = pcall(function()
			return animator:LoadAnimation(animation)
		end)
		if success then
			result.Looped = true
			result:Play()
		end
		table.insert(list, {
			key = { Character = characterClone2 },
			id = -i,
			character = characterClone2,
			desired = entry[(i - 1) % #entry + 1],
		})
	end
	characterClone:Destroy()
	startBenchmark(key, cframe)
	return string.format("Staged %d rigs (%s).", count, key)
end

function LobbyPerfCrowd.Append(list2, cframe, p, p2)
	for _, item in list do
		local localPoint = cframe:PointToObjectSpace(item.character.HumanoidRootPart.Position)
		item.distance = localPoint.Magnitude
		item.edgePenalty = HolsterVisibility.EdgePenalty(localPoint.X, -localPoint.Z, p, p2)
		item.visibility = HolsterVisibility.Classify(localPoint.X, localPoint.Y, -localPoint.Z, p, p2)
		table.insert(list2, item)
	end
end

LocalPlayer.CharacterRemoving:Connect(LobbyPerfCrowd.Clear)
return LobbyPerfCrowd