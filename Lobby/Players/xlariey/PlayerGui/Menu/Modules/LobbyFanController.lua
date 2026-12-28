local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyUIFlags = require(script.Parent:WaitForChild("LobbyUIFlags"))
local LobbyFanConfig = require(ReplicatedStorage.place:WaitForChild("Modules"):WaitForChild("LobbyFanConfig"))

local LobbyFanController = {}

local debounce = false
local LocalPlayer = Players.LocalPlayer
local list = {}
local dict = {}
local list2 = {}
local groupsById = {}
local connections = {}
local elapsed = 0
local count = 0
local lastTier

local function disconnect(connection) -- 1 equivalent call inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function resolveAutoTier(): string -- 1 equivalent call inferred from this helper
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local clientCPULoad = tonumber(LocalPlayer:GetAttribute("ClientCPULoad")) or 0
	if v or clientCPULoad >= 60 then
		return "Low"
	elseif clientCPULoad >= 35 then
		return "Medium"
	end
	return "High"
end

local function resolveTier() -- 1 equivalent call inferred from this helper
	local qualityTier
	if workspace:GetAttribute("LobbyQualityTiers") then
		qualityTier = LocalPlayer:GetAttribute("ResolvedQualityTier")
	else
		qualityTier = LocalPlayer:GetAttribute("QualityTier")
	end
	if qualityTier == "High" or qualityTier == "Medium" or qualityTier == "Low" then
		return qualityTier
	end
	return resolveAutoTier() -- inferred equivalent call
end

local function getGroup(group) -- 3 equivalent calls inferred from this helper
	return groupsById[group] or {}
end

local function getAnimatedParts(instance)
	if instance:IsA("BasePart") then
		return instance, { instance }
	end
	if instance:IsA("Model") then
		local primaryPart = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
		if primaryPart then
			local parts = {}
			for _, part in ipairs(instance:GetDescendants()) do
				if part:IsA("BasePart") then
					table.insert(parts, part)
				end
			end
			return primaryPart, parts
		end
	end
	return nil, nil
end

local function getParentWorldCFrame(instance) -- 1 equivalent call inferred from this helper
	if instance:IsA("Attachment") then
		return instance.WorldCFrame
	elseif instance:IsA("BasePart") then
		return instance.CFrame
	end
	return nil
end

local function resolveLightHost(model, animatedParts, group)
	local instance = model:IsA("Model") and model or model.Parent
	if not instance then
		return nil
	end
	local part = group.lightHost and instance:FindFirstChild(group.lightHost)
	if part and part:IsA("BasePart") then
		return part
	end
	for _, part2 in ipairs(instance:GetChildren()) do
		if part2:IsA("BasePart") then
			local found = false
			for _, animatedPart in ipairs(animatedParts) do
				if part2 == animatedPart then
					found = true
					break
				end
			end
			if not found then
				return part2
			end
		end
	end
	return nil
end

local function detachRotorLights(data)
	if not data.DetachRotorLights then
		return
	end
	local lightHost = resolveLightHost(data.Rotor, data.AnimatedParts, getGroup(data.Group)) -- inferred equivalent call
	if not lightHost then
		warn("[LobbyFanController] Could not resolve a static light host for", data.Rotor:GetFullName())
		return
	end
	for _, light in ipairs(data.Rotor:GetDescendants()) do
		if light:IsA("Light") then
			local parent = light.Parent
			local parentWorldCFrame = parent and getParentWorldCFrame(parent) -- inferred equivalent call
			if parentWorldCFrame then
				local lobbyFanLightHost = Instance.new("Attachment")
				lobbyFanLightHost.Name = "LobbyFanLightHost"
				lobbyFanLightHost.Parent = lightHost
				lobbyFanLightHost.WorldCFrame = parentWorldCFrame
				light.Parent = lobbyFanLightHost
				table.insert(data.LightRestore, {
					Light = light,
					Parent = parent,
					Host = lobbyFanLightHost,
				})
			end
		end
	end
end

local function restoreRotorLights(p)
	for _, v in ipairs(p.LightRestore) do
		if v.Light.Parent and v.Parent and v.Parent.Parent then
			v.Light.Parent = v.Parent
		end
		if v.Host.Parent then
			v.Host:Destroy()
		end
	end
	table.clear(p.LightRestore)
end

local function unregisterRotor(instance)
	local entry = dict[instance]
	if not entry then
		return
	end
	dict[instance] = nil
	for _, part in ipairs(entry.Parts) do
		if part.Part.Parent then
			part.Part.CFrame = entry.BaseCF * part.OffsetCF
		end
	end
	restoreRotorLights(entry)
	for i = #list, 1, -1 do
		if list[i] == entry then
			table.remove(list, i)
			break
		end
	end
	for i = #list2, 1, -1 do
		if list2[i] == entry then
			table.remove(list2, i)
			return
		end
	end
end

local function registerRotor(rotor)
	if dict[rotor] or not rotor:IsDescendantOf(workspace) then
		return
	end
	local fanSpeed = rotor:GetAttribute("FanSpeed")
	local fanPhase = rotor:GetAttribute("FanPhase")
	local fanAxis = rotor:GetAttribute("FanAxis")
	if
		typeof(fanSpeed) ~= "number"
		or typeof(fanPhase) ~= "number"
		or fanAxis ~= "X" and fanAxis ~= "Y" and fanAxis ~= "Z"
	then
		return
	end

	local animatedParts, animatedParts2 = getAnimatedParts(rotor)
	if not animatedParts or not animatedParts2 or #animatedParts2 == 0 then
		return
	end
	local cframe = animatedParts.CFrame
	local parts = {}
	for _, part in ipairs(animatedParts2) do
		table.insert(parts, {
			Part = part,
			OffsetCF = cframe:ToObjectSpace(part.CFrame),
		})
	end
	local fanGroup = rotor:GetAttribute("FanGroup")
	local group = getGroup(fanGroup) -- inferred equivalent call
	local data = {
		Rotor = rotor,
		AxisPart = animatedParts,
		AnimatedParts = animatedParts2,
		Parts = parts,
		BaseCF = cframe,
		Axis = fanAxis,
		Speed = fanSpeed,
		Phase = fanPhase,
		Group = fanGroup,
		Wobble = tonumber(group.wobble) or 0,
		DetachRotorLights = group.detachRotorLights == true,
		DistanceSq = math.huge,
		Active = false,
		ActiveSince = 0,
		IneligibleSince = nil,
		Stagger = #list,
		FrameStep = 1,
		LightRestore = {},
	}
	dict[rotor] = data
	table.insert(list, data)
	detachRotorLights(data)
end

local function rebuildActive()
	table.clear(list2)
	for _, item in ipairs(list) do
		if item.Active then
			table.insert(list2, item)
		end
	end
	table.sort(list2, function(a, b): boolean
		if a.DistanceSq == b.DistanceSq then
			return a.Rotor:GetFullName() < b.Rotor:GetFullName()
		end
		return a.DistanceSq < b.DistanceSq
	end)
end

local function updateSelection()
	if not debounce or #list == 0 then
		return
	end
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
		return
	end
	local tier = resolveTier() -- inferred equivalent call
	local high = LobbyFanConfig.Tiers[tier] or LobbyFanConfig.Tiers.High
	if tier ~= lastTier then
		lastTier = tier
	end

	local currentCamera = workspace.CurrentCamera
	local position = humanoidRootPart.Position
	local list3 = {}
	for _, item in ipairs(list) do
		if not item.Rotor.Parent or not item.AxisPart or not item.AxisPart.Parent then
			item.DistanceSq = math.huge
		else
			local offset = item.AxisPart.Position - position
			local distanceSq = offset:Dot(offset)
			local product = high.radius * (item.Active and 1.15 or 1)
			local flag = distanceSq <= product * product
			if flag and high.frustum then
				if currentCamera then
					local offset2 = item.AxisPart.Position - currentCamera.CFrame.Position
					if offset2.Magnitude > 0 and offset2.Unit:Dot(currentCamera.CFrame.LookVector) < -0.2 then
						flag = false
					end
				else
					flag = false
				end
			end

			item.DistanceSq = distanceSq
			if flag then
				table.insert(list3, item)
			end
		end
	end
	table.sort(list3, function(a, b): boolean
		if a.DistanceSq == b.DistanceSq then
			return a.Rotor:GetFullName() < b.Rotor:GetFullName()
		end
		return a.DistanceSq < b.DistanceSq
	end)

	local set = {}
	for i = 1, math.min(high.maxFans, #list3) do
		local item = list3[i]
		set[item] = true
		local product = high.radius * high.nearFraction
		local step = if item.DistanceSq <= product * product then high.nearStep else high.farStep
		local maxFrameStep = tonumber(getGroup(item.Group).maxFrameStep) -- inferred equivalent call
		item.FrameStep = if maxFrameStep then math.min(step, maxFrameStep) else step
	end

	local now = os.clock()
	for _, item in ipairs(list) do
		if set[item] then
			item.IneligibleSince = nil
			if not item.Active then
				item.Active = true
				item.ActiveSince = now
			end
		elseif item.Active then
			if not item.IneligibleSince then
				item.IneligibleSince = now
			elseif now - item.ActiveSince >= 1 and now - item.IneligibleSince >= 0.5 then
				item.Active = false
				item.IneligibleSince = nil
			end
		end
	end
	rebuildActive()
end

local function spinForAxis(axis, p: number): CFrame
	if axis == "X" then
		return CFrame.Angles(p, 0, 0)
	elseif axis == "Z" then
		return CFrame.Angles(0, 0, p)
	end
	return CFrame.Angles(0, p, 0)
end

local function applySpin(data, now)
	local result = spinForAxis(data.Axis, data.Phase + data.Speed * now)
	if data.Wobble ~= 0 then
		local product = math.sin(now + data.Phase) * data.Wobble
		if data.Axis == "X" then
			result *= CFrame.Angles(0, product, 0)
		elseif data.Axis == "Z" then
			result *= CFrame.Angles(product, 0, 0)
		else
			result *= CFrame.Angles(product, 0, 0)
		end
	end
	local product = data.BaseCF * result
	for _, part in ipairs(data.Parts) do
		if part.Part.Parent then
			part.Part.CFrame = product * part.OffsetCF
		end
	end
end

function LobbyFanController.Init(p)
	if debounce or not LobbyUIFlags.LobbyFans then
		return p
	end
	debounce = true
	for _, group in ipairs(LobbyFanConfig.Groups) do
		groupsById[group.id] = group
	end
	for _, instance in ipairs(CollectionService:GetTagged(LobbyFanConfig.Tag)) do
		registerRotor(instance)
	end

	table.insert(
		connections,
		CollectionService:GetInstanceAddedSignal(LobbyFanConfig.Tag):Connect(function(instance)
			task.defer(registerRotor, instance)
		end)
	)

	table.insert(connections, CollectionService:GetInstanceRemovedSignal(LobbyFanConfig.Tag):Connect(unregisterRotor))
	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("ResolvedQualityTier"):Connect(updateSelection))
	table.insert(
		connections,
		LocalPlayer:GetAttributeChangedSignal("ClientCPULoad"):Connect(function()
			if not workspace:GetAttribute("LobbyQualityTiers") then
				updateSelection()
			end
		end)
	)

	table.insert(
		connections,
		RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.25 then
				return
			end
			elapsed = 0
			updateSelection()
		end)
	)

	table.insert(
		connections,
		RunService.PreRender:Connect(function()
			count += 1
			local sum = 0
			local now = os.clock()
			for _, item in ipairs(list2) do
				local len = #item.Parts
				if (count + item.Stagger) % item.FrameStep == 0 then
					if sum + len > 24 then
						break
					end
					applySpin(item, now)
					sum += len
				end
			end
		end)
	)

	updateSelection()
	return p
end

function LobbyFanController.Destroy(_)
	if not debounce then
		return
	end
	debounce = false
	for _, connection in ipairs(connections) do
		disconnect(connection) -- inferred equivalent call
	end

	table.clear(connections)
	for i = #list, 1, -1 do
		unregisterRotor(list[i].Rotor)
	end
	table.clear(list)
	table.clear(dict)
	table.clear(list2)
	table.clear(groupsById)
	elapsed = 0
	count = 0
	lastTier = nil
end

return LobbyFanController