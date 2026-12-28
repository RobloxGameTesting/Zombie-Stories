local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local v = {
	High = { maxTracks = 20, radius = 140, frustum = false, lineOfSight = false },
	Medium = { maxTracks = 10, radius = 90, frustum = true, lineOfSight = false },

	Low = {
		maxTracks = 6,
		radius = 55,
		frustum = true,
		lineOfSight = true,
	},
}

local NpcAnimation = {}
NpcAnimation.__index = NpcAnimation

local function disconnect(connection) -- 5 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function findCaseInsensitiveChild(parent, containerName)
	local lowerContainerName = string.lower(containerName)
	for _, child in ipairs(parent:GetChildren()) do
		if string.lower(child.Name) == lowerContainerName then
			return child
		end
	end
	return nil
end

local function getRoot(model) -- 1 equivalent call inferred from this helper
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		return humanoidRootPart
	end
	return model:FindFirstChildWhichIsA("BasePart", true)
end

local function getLookAtTarget(instance)
	if typeof(instance) ~= "Instance" then
		return nil
	end
	if instance:IsA("BasePart") then
		return instance
	end
	if instance:IsA("Model") then
		local head = instance:FindFirstChild("Head", true)
		if head and head:IsA("BasePart") then
			return head
		end
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart", true)
		if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
			return humanoidRootPart
		end
	end
	return nil
end

local function getHeadNeck(instance)
	local head = instance:FindFirstChild("Head", true)
	if not head or not head:IsA("BasePart") then
		return nil, nil
	end

	for _, motor6D in ipairs(instance:GetDescendants()) do
		if motor6D:IsA("Motor6D") and motor6D.Part1 == head and motor6D.Part0 and motor6D.Part0:IsA("BasePart") then
			return head, motor6D
		end
	end

	return head, nil
end

local function getIdleId(model, npcs)
	local npcIdleAnimation = model:GetAttribute("NpcIdleAnimation")
	if typeof(npcIdleAnimation) == "string" and npcIdleAnimation ~= "" then
		return npcIdleAnimation
	end
	local npc = npcs[model.Name]
	local idleByOccurrence = npc and npc.idleByOccurrence
	if type(idleByOccurrence) == "table" and model.Parent then
		local i = 0
		for _, model2 in ipairs(model.Parent:GetChildren()) do
			if model2:IsA("Model") and model2.Name == model.Name then
				i += 1
				if model2 == model then
					local entry = idleByOccurrence[i]
					if typeof(entry) ~= "string" or entry == "" then
						break
					end
					return entry
				end
			end
		end
	end

	local idle = npc and npc.idle
	return if typeof(idle) == "string" and idle ~= "" then idle else nil
end

local function resolveAutoTier(player): string -- 1 equivalent call inferred from this helper
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local clientCPULoad = tonumber(player:GetAttribute("ClientCPULoad")) or 0
	if v or clientCPULoad >= 60 then
		return "Low"
	elseif clientCPULoad >= 35 then
		return "Medium"
	end
	return "High"
end

function NpcAnimation.new(data)
	local self = setmetatable({}, NpcAnimation)
	self.Player = data.Player or Players.LocalPlayer
	self.ContainerNames = data.Containers or data.containerNames or {}
	self.Npcs = data.Npcs or data.npcs or {}
	self.Tiers = data.Tiers or data.tiers or v
	self.Enabled = data.Enabled ~= false
	self.States = {}
	self.StateByModel = {}
	self.Connections = {}
	self.NpcContainers = {}
	self.LosParams = RaycastParams.new()
	self.LosParams.FilterType = Enum.RaycastFilterType.Exclude
	self.LosParams.IgnoreWater = true
	self.LosFilterCharacter = nil
	self.LosFilterIgnore = nil
	self.Accumulator = 0
	self.CurrentTier = nil
	self.Warned = {}
	self.Initialized = false
	return self
end

function NpcAnimation:_warnOnce(key, text)
	if self.Warned[key] then
		return
	end
	self.Warned[key] = true
	warn("[NpcAnimation] " .. text)
end

function NpcAnimation:_refreshTier()
	local qualityTier
	if workspace:GetAttribute("LobbyQualityTiers") then
		qualityTier = self.Player:GetAttribute("ResolvedQualityTier")
	else
		qualityTier = self.Player:GetAttribute("QualityTier")
	end
	local currentTier
	if qualityTier == "High" or qualityTier == "Medium" or qualityTier == "Low" then
		currentTier = qualityTier
	else
		currentTier = resolveAutoTier(self.Player) -- inferred equivalent call
	end
	if not self.Tiers[currentTier] then
		currentTier = "High"
	end
	if currentTier == self.CurrentTier then
		return
	end
	self.CurrentTier = currentTier
	self:_applyBudget(os.clock(), true)
end

function NpcAnimation:_registerModel(model)
	if not model:IsA("Model") or self.StateByModel[model] then
		return
	end
	local idleId = getIdleId(model, self.Npcs)
	if not idleId then
		return
	end
	local humanoid = model:FindFirstChildWhichIsA("Humanoid", true)
	local root = getRoot(model) -- inferred equivalent call
	if not humanoid or not root then
		self:_warnOnce(model, string.format("Skipping %s because it has no Humanoid/root part", model:GetFullName()))
		return
	end
	local v = {
		Model = model,
		Humanoid = humanoid,
		Root = root,
		IdleId = idleId,
		IdleAnimation = nil,
		IdleTrack = nil,
		IdleActive = false,
		IdleStartedAt = 0,
		SavedTimePosition = nil,
		SeededTimePosition = false,
		Eligible = false,
		DistanceFrustumEligible = false,
		DistanceSq = math.huge,
		LineOfSight = false,
		LosMisses = 0,
		LosCheckedAt = 0,
		IneligibleSince = nil,
		IdleStoppedAt = nil,
		SeedGeneration = 0,
		Override = nil,
		OverrideTracks = {},
		OverrideGeneration = 0,
		LookAt = nil,
		Animator = nil,
		CreatedAnimator = false,
		PreloadAnimationIds = self.Npcs[model.Name] and self.Npcs[model.Name].preloadAnimations,
	}
	self.StateByModel[model] = v
	table.insert(self.States, v)
end

function NpcAnimation:_releaseState(state)
	self:_stopIdle(state, true)
	self:_stopLookAt(state, true)
	state.OverrideGeneration += 1
	if state.Override then
		pcall(function()
			state.Override.track:Stop(0)
		end)
		state.Override = nil
	end
	if state.IdleAnimation then
		state.IdleAnimation:Destroy()
	end
	for _, overrideTrack in pairs(state.OverrideTracks) do
		pcall(function()
			overrideTrack.track:Stop(0)
		end)
		overrideTrack.animation:Destroy()
	end
	if state.CreatedAnimator and state.Animator and state.Animator.Parent then
		state.Animator:Destroy()
	end
end

function NpcAnimation:_unregisterModel(child)
	local state = self.StateByModel[child]
	if not state then
		return
	end
	self:_releaseState(state)
	self.StateByModel[child] = nil
	local index = table.find(self.States, state)
	if index then
		table.remove(self.States, index)
	end
end

function NpcAnimation:_preloadConfiguredAnimations()
	local npcPreloads = {}
	local animationIdSet = {}
	for _, state in ipairs(self.States) do
		for _, animationId in ipairs(state.PreloadAnimationIds or {}) do
			if typeof(animationId) == "string" and animationId ~= "" and not animationIdSet[animationId] then
				animationIdSet[animationId] = true
				local npcPreload = Instance.new("Animation")
				npcPreload.Name = "NpcPreload"
				npcPreload.AnimationId = animationId
				table.insert(npcPreloads, npcPreload)
			end
		end
	end
	if #npcPreloads == 0 then
		return
	end

	local success, result = pcall(function()
		ContentProvider:PreloadAsync(npcPreloads)
	end)
	for _, npcPreload in ipairs(npcPreloads) do
		npcPreload:Destroy()
	end
	if not success then
		self:_warnOnce("configured-preload", "Could not preload configured NPC animations (" .. tostring(result) .. ")")
	end
end

function NpcAnimation:_scanModels()
	for _, containerName in ipairs(self.ContainerNames) do
		local caseInsensitiveChild = findCaseInsensitiveChild(workspace, containerName)
		if caseInsensitiveChild then
			table.insert(self.NpcContainers, caseInsensitiveChild)
			for _, child in ipairs(caseInsensitiveChild:GetChildren()) do
				self:_registerModel(child)
			end

			table.insert(
				self.Connections,
				caseInsensitiveChild.ChildAdded:Connect(function(child)
					task.defer(function()
						if self.Initialized and child.Parent == caseInsensitiveChild then
							self:_registerModel(child)
						end
					end)
				end)
			)

			table.insert(
				self.Connections,
				caseInsensitiveChild.ChildRemoved:Connect(function(child)
					self:_unregisterModel(child)
				end)
			)
		else
			self:_warnOnce("container:" .. containerName, string.format("Container %s was not found", containerName))
		end
	end
end

function NpcAnimation:_refreshLosFilters(losFilterCharacter, flag)
	local ignore = workspace:FindFirstChild("Ignore")
	if not flag and self.LosFilterCharacter == losFilterCharacter and self.LosFilterIgnore == ignore then
		return
	end

	local filterDescendantsInstances = {}
	if losFilterCharacter then
		table.insert(filterDescendantsInstances, losFilterCharacter)
	end
	if ignore then
		table.insert(filterDescendantsInstances, ignore)
	end

	for _, npcContainer in ipairs(self.NpcContainers) do
		if npcContainer.Parent then
			table.insert(filterDescendantsInstances, npcContainer)
		end
	end
	self.LosParams.FilterDescendantsInstances = filterDescendantsInstances
	self.LosFilterCharacter = losFilterCharacter
	self.LosFilterIgnore = ignore
end

function NpcAnimation:_getAnimator(instance)
	if instance.Animator and instance.Animator.Parent then
		return instance.Animator
	end
	local npcAnimationDirectorAnimator = instance.Humanoid:FindFirstChildOfClass("Animator")
	if not npcAnimationDirectorAnimator then
		npcAnimationDirectorAnimator = Instance.new("Animator")
		npcAnimationDirectorAnimator.Name = "NpcAnimationDirectorAnimator"
		npcAnimationDirectorAnimator.Parent = instance.Humanoid
		instance.CreatedAnimator = true
	end
	instance.Animator = npcAnimationDirectorAnimator
	return npcAnimationDirectorAnimator
end

function NpcAnimation:_loadTrack(instance, animationId, priority, name, p)
	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = animationId
	local success, result = pcall(function()
		return self:_getAnimator(instance):LoadAnimation(animation)
	end)
	if not success or not result then
		animation:Destroy()
		self:_warnOnce(
			instance.Model:GetFullName() .. ":" .. animationId,
			string.format("Could not load %s for %s (%s)", animationId, instance.Model:GetFullName(), tostring(result))
		)
		return nil, nil
	end
	result.Priority = priority
	result.Looped = p == nil or p == true
	return result, animation
end

function NpcAnimation:_seedOrRestorePosition(state, idleTrack)
	local seedGeneration = state.SeedGeneration
	local function seedOrRestore() -- 2 equivalent calls inferred from this helper
		pcall(function()
			if state.SavedTimePosition then
				idleTrack.TimePosition = math.min(state.SavedTimePosition, math.max(idleTrack.Length - 0.01, 0))
			elseif not state.SeededTimePosition then
				idleTrack.TimePosition = math.random() * math.max(idleTrack.Length - 0.01, 0)
				state.SeededTimePosition = true
			end
		end)
	end

	if idleTrack.Length > 0 then
		seedOrRestore() -- inferred equivalent call
	else
		task.spawn(function()
			local endTime = os.clock() + 2
			while self.Initialized and idleTrack.Length <= 0 and os.clock() < endTime do
				task.wait()
			end
			if
				not self.Initialized
				or state.SeedGeneration ~= seedGeneration
				or idleTrack.Length <= 0
				or not idleTrack.IsPlaying
			then
				return
			end
			seedOrRestore() -- inferred equivalent call
		end)
	end
end

function NpcAnimation:_startIdle(state, idleStartedAt, flag)
	if state.IdleActive or state.Override or not state.Model.Parent then
		return
	end
	if not flag and state.IdleStoppedAt and idleStartedAt - state.IdleStoppedAt < 0.5 then
		return
	end
	if not state.IdleTrack then
		local idleTrack, idleAnimation = self:_loadTrack(state, state.IdleId, Enum.AnimationPriority.Idle, "NpcIdle")
		if not idleTrack then
			state.Eligible = false
			return
		end
		state.IdleTrack = idleTrack
		state.IdleAnimation = idleAnimation
	end
	local success = pcall(function()
		state.IdleTrack:Play(0.2, 1, 1)
	end)
	if not success then
		self:_warnOnce(state.Model:GetFullName() .. ":play", "Could not play idle for " .. state.Model:GetFullName())
		return
	end
	state.IdleActive = true
	state.IdleStartedAt = idleStartedAt
	state.SeedGeneration += 1
	self:_seedOrRestorePosition(state, state.IdleTrack)
end

function NpcAnimation:_stopIdle(state, flag, idleStoppedAt)
	if not state.IdleActive or not state.IdleTrack then
		return
	end
	pcall(function()
		if state.IdleTrack.Length > 0 then
			state.SavedTimePosition = state.IdleTrack.TimePosition
		end
		state.IdleTrack:Stop(if flag then 0 else 0.35)
	end)
	state.IdleActive = false
	state.IdleStoppedAt = idleStoppedAt or os.clock()
end

function NpcAnimation:_hasLineOfSight(state, currentCamera): boolean
	local position = currentCamera.CFrame.Position
	local offset = state.Root.Position - position
	if offset.Magnitude <= 0 then
		return true
	end
	return workspace:Raycast(position, offset, self.LosParams) == nil
end

function NpcAnimation:_scoreDistanceAndFrustum(state, high, position, currentCamera)
	if not state.Model.Parent or not state.Root.Parent then
		state.Eligible = false
		state.DistanceFrustumEligible = false
		state.DistanceSq = math.huge
		return
	end
	local offset = state.Root.Position - position
	local distanceSq = offset:Dot(offset)
	local product = high.radius * (state.IdleActive and 1.15 or 1)
	local distanceFrustumEligible = distanceSq <= product * product

	if distanceFrustumEligible and high.frustum then
		if currentCamera then
			local offset2 = state.Root.Position - currentCamera.CFrame.Position
			if offset2.Magnitude > 0 and offset2.Unit:Dot(currentCamera.CFrame.LookVector) < -0.2 then
				distanceFrustumEligible = false
			end
		else
			distanceFrustumEligible = false
		end
	end

	if not distanceFrustumEligible or not high.lineOfSight then
		state.LineOfSight = true
		state.LosMisses = 0
	end

	state.DistanceSq = distanceSq
	state.DistanceFrustumEligible = distanceFrustumEligible
	state.Eligible = distanceFrustumEligible and state.LineOfSight
end

function NpcAnimation:_refreshLineOfSight(state, currentCamera, losCheckedAt)
	local lineOfSight = self:_hasLineOfSight(state, currentCamera)
	state.LosCheckedAt = losCheckedAt
	if lineOfSight then
		state.LineOfSight = true
		state.LosMisses = 0
	else
		state.LosMisses += 1
		if state.LosMisses >= 3 then
			state.LineOfSight = false
		end
	end
	state.Eligible = state.DistanceFrustumEligible and state.LineOfSight
end

function NpcAnimation:_idleStatesSorted()
	local states = {}
	for _, state in ipairs(self.States) do
		if state.Eligible and not state.Override then
			table.insert(states, state)
		end
	end
	table.sort(states, function(a, b): boolean
		if a.DistanceSq == b.DistanceSq then
			return a.Model.Name < b.Model.Name
		end
		return a.DistanceSq < b.DistanceSq
	end)
	return states
end

function NpcAnimation:_activeIdleStatesSortedWorstFirst()
	local states = {}
	for _, state in ipairs(self.States) do
		if state.IdleActive then
			table.insert(states, state)
		end
	end
	table.sort(states, function(a, b)
		return a.DistanceSq > b.DistanceSq
	end)
	return states
end

function NpcAnimation:_overrideCount()
	local count = 0
	for _, state in ipairs(self.States) do
		if state.Override then
			count += 1
		end
	end
	return count
end

function NpcAnimation:_applyBudget(now, p)
	local high = self.Tiers[self.CurrentTier] or v.High
	local clamped = math.max(0, high.maxTracks - self:_overrideCount())
	local states = self:_idleStatesSorted()
	local stateSet = {}
	for i = 1, math.min(clamped, #states) do
		stateSet[states[i]] = true
	end

	local count = 0
	for _, state in ipairs(self.States) do
		if state.IdleActive then
			count += 1
		end
	end
	if count > clamped then
		for _, state in ipairs(self:_activeIdleStatesSortedWorstFirst()) do
			if count <= clamped then
				break
			end
			self:_stopIdle(state, p == true, now)
			count -= 1
		end
	end

	for _, state in ipairs(self.States) do
		if
			state.IdleActive
			and not stateSet[state]
			and now - state.IdleStartedAt >= 1.5
			and (state.Eligible or state.IneligibleSince and now - state.IneligibleSince >= 0.75)
		then
			self:_stopIdle(state, false, now)
			count -= 1
		end
	end

	if not self.Enabled then
		return
	end
	for _, state in ipairs(states) do
		if count >= clamped then
			break
		end
		if stateSet[state] and not state.IdleActive then
			self:_startIdle(state, now)
			if state.IdleActive then
				count += 1
			end
		end
	end
end

function NpcAnimation:_update()
	if not self.Enabled then
		return
	end
	local character = self.Player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
		return
	end
	if #self.States == 0 then
		return
	end
	local high = self.Tiers[self.CurrentTier] or v.High
	local currentCamera = workspace.CurrentCamera
	local now = os.clock()
	self:_refreshLosFilters(character)
	local states = {}
	for _, state in ipairs(self.States) do
		self:_scoreDistanceAndFrustum(state, high, humanoidRootPart.Position, currentCamera)
		if high.lineOfSight and currentCamera and state.DistanceFrustumEligible then
			table.insert(states, state)
		end
	end
	table.sort(states, function(a, b): boolean
		if a.DistanceSq == b.DistanceSq then
			return a.Model.Name < b.Model.Name
		end
		return a.DistanceSq < b.DistanceSq
	end)
	while #states > high.maxTracks * 2 do
		table.remove(states)
	end
	table.sort(states, function(a, b): boolean
		if a.LosCheckedAt == b.LosCheckedAt then
			if a.DistanceSq == b.DistanceSq then
				return a.Model.Name < b.Model.Name
			end
			return a.DistanceSq < b.DistanceSq
		end
		return a.LosCheckedAt < b.LosCheckedAt
	end)
	for i = 1, math.min(4, #states) do
		self:_refreshLineOfSight(states[i], currentCamera, now)
	end
	for _, state in ipairs(self.States) do
		if state.Eligible then
			state.IneligibleSince = nil
		elseif not state.IneligibleSince then
			state.IneligibleSince = now
		end
	end
	self:_applyBudget(now, false)
end

function NpcAnimation:Init()
	if self.Initialized then
		return self
	end
	self.Initialized = true
	self:_scanModels()
	self:_refreshLosFilters(self.Player.Character, true)
	self:_preloadConfiguredAnimations()
	table.insert(
		self.Connections,
		self.Player.CharacterAdded:Connect(function(character)
			self:_refreshLosFilters(character, true)
		end)
	)

	table.insert(
		self.Connections,
		self.Player
			:GetAttributeChangedSignal(
				workspace:GetAttribute("LobbyQualityTiers") and "ResolvedQualityTier" or "QualityTier"
			):Connect(function()
				self:_refreshTier()
			end)
	)

	table.insert(
		self.Connections,
		self.Player:GetAttributeChangedSignal("ClientCPULoad"):Connect(function()
			if
				not workspace:GetAttribute("LobbyQualityTiers")
				and (
					self.Player:GetAttribute("QualityTier") == nil
					or self.Player:GetAttribute("QualityTier") == "Auto"
				)
			then
				self:_refreshTier()
			end
		end)
	)

	table.insert(
		self.Connections,
		RunService.Heartbeat:Connect(function(dt)
			self.Accumulator += dt
			if self.Accumulator < 0.2 then
				return
			end
			self.Accumulator = 0
			self:_update()
		end)
	)

	self:_refreshTier()
	return self
end

function NpcAnimation:SetEnabled(enabled)
	self.Enabled = enabled == true
	if self.Enabled then
		self:_update()
	else
		for _, state in ipairs(self.States) do
			self:_stopIdle(state, false)
			self:_stopLookAt(state, false)
			if state.Override then
				state.OverrideGeneration += 1
				pcall(function()
					state.Override.track:Stop(0.35)
				end)
				state.Override = nil
			end
		end
	end
end

function NpcAnimation:_stopLookAt(p, flag)
	local lookAt = p.LookAt
	if not lookAt then
		return
	end
	if lookAt.BlendingOut and not flag then
		return
	end

	if flag or not lookAt.Neck.Parent then
		disconnect(lookAt.Connection) -- inferred equivalent call
		lookAt.Connection = nil
		if lookAt.Neck.Parent then
			lookAt.Neck.C0 = lookAt.BaseC0
		end
		p.LookAt = nil
		return
	end
	lookAt.BlendingOut = true
end

function NpcAnimation:StartLookAt(instance, instance2)
	local entry = self.StateByModel[instance]
	local lookAtTarget = getLookAtTarget(instance2)
	if not self.Enabled or not entry or not lookAtTarget then
		return function() end
	end
	local headNeck, neck = getHeadNeck(instance)
	if not headNeck or not neck then
		self:_warnOnce(
			instance:GetFullName() .. ":look-at",
			"Could not resolve a neck chain for " .. instance:GetFullName()
		)
		return function() end
	end

	self:_stopLookAt(entry, true)
	local lookAt = {
		Neck = neck,
		BaseC0 = neck.C0,
		Blend = 0,
		BlendingOut = false,
		Connection = nil,
	}
	entry.LookAt = lookAt
	lookAt.Connection = RunService.RenderStepped:Connect(function(dt)
		if entry.LookAt ~= lookAt then
			return
		end
		if not (headNeck.Parent and neck.Parent and neck.Part0 and lookAtTarget.Parent) then
			self:_stopLookAt(entry, true)
			return
		end

		if lookAt.BlendingOut then
			lookAt.Blend = math.max(0, lookAt.Blend - dt / 0.3)
		else
			lookAt.Blend = math.min(1, lookAt.Blend + dt / 0.25)
		end

		local offset = lookAtTarget.Position - headNeck.Position
		if offset.Magnitude > 0 then
			local localVector = neck.Part0.CFrame:VectorToObjectSpace(offset.Unit)
			local ry = math.clamp(math.atan2(-localVector.X, -localVector.Z), math.rad(-70), math.rad(70))

			local rx = math.clamp(math.asin(math.clamp(localVector.Y, -1, 1)), math.rad(-25), math.rad(25))
			local cframe = lookAt.BaseC0 * CFrame.Angles(rx, ry, 0)
			local value = TweenService:GetValue(lookAt.Blend, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			neck.C0 = lookAt.BaseC0:Lerp(cframe, value)
		end

		if lookAt.BlendingOut and lookAt.Blend <= 0 then
			self:_stopLookAt(entry, true)
		end
	end)

	local done = false
	return function()
		if done then
			return
		end
		done = true
		if entry.LookAt == lookAt then
			self:_stopLookAt(entry, false)
		end
	end
end

function NpcAnimation:PlayOverride(key, idleId, priority)
	local state = self.StateByModel[key]
	if not self.Enabled or not state or typeof(idleId) ~= "string" or idleId == "" then
		return function() end
	end

	if idleId == state.IdleId then
		if not state.IdleActive then
			self:_startIdle(state, os.clock(), true)
		end
		return function() end
	end
	state.OverrideGeneration += 1
	if state.Override then
		pcall(function()
			state.Override.track:Stop(0.15)
		end)
		state.Override = nil
	end
	self:_stopIdle(state, false)

	local override = state.OverrideTracks[idleId]
	if override then
		override.track.Priority = priority or Enum.AnimationPriority.Action
		override.track.Looped = true
		pcall(function()
			override.track:AdjustSpeed(1)
		end)
	else
		local track, animation = self:_loadTrack(
			state,
			idleId,
			priority or Enum.AnimationPriority.Action,
			"NpcDialogueOverride"
		)
		if not track then
			return function() end
		end
		override = { track = track, animation = animation }
		state.OverrideTracks[idleId] = override
	end

	local high = self.Tiers[self.CurrentTier] or v.High
	local clamped = math.max(0, high.maxTracks - (self:_overrideCount() + 1))
	local states = self:_activeIdleStatesSortedWorstFirst()
	for i = 1, math.max(0, #states - clamped) do
		self:_stopIdle(states[i], true)
	end

	local success = pcall(function()
		override.track:Play(0.15, 1, 1)
	end)
	if not success then
		self:_warnOnce(
			state.Model:GetFullName() .. ":override-play",
			"Could not play dialogue override for " .. state.Model:GetFullName()
		)
		return function() end
	end
	state.Override = override
	local done = false
	return function()
		if done then
			return
		end
		done = true
		if state.Override ~= override then
			return
		end
		pcall(function()
			override.track:Stop(0.2)
		end)
		state.Override = nil
		self:_applyBudget(os.clock(), false)
	end
end

function NpcAnimation:PlaySequence(key, list, priority)
	local bindableEvent = Instance.new("BindableEvent")
	local bindableEvent2 = Instance.new("BindableEvent")
	local state = self.StateByModel[key]
	if not self.Enabled or not state or type(list) ~= "table" or #list == 0 then
		task.defer(function()
			pcall(bindableEvent.Fire, bindableEvent, "invalid")
		end)
		return function()
			bindableEvent:Destroy()
			bindableEvent2:Destroy()
		end, bindableEvent.Event, bindableEvent2.Event
	end

	local list2 = {}
	for _, item in ipairs(list) do
		if type(item) == "table" and typeof(item.id) == "string" and item.id ~= "" then
			table.insert(list2, item)
		end
	end
	if #list2 == 0 then
		task.defer(function()
			pcall(bindableEvent.Fire, bindableEvent, "invalid")
		end)
		return function()
			bindableEvent:Destroy()
			bindableEvent2:Destroy()
		end, bindableEvent.Event, bindableEvent2.Event
	end

	state.OverrideGeneration += 1
	local overrideGeneration = state.OverrideGeneration
	if state.Override then
		pcall(function()
			state.Override.track:Stop(0.15)
		end)
		state.Override = nil
	end
	self:_stopIdle(state, false)

	local high = self.Tiers[self.CurrentTier] or v.High
	local clamped = math.max(0, high.maxTracks - (self:_overrideCount() + 1))
	local states = self:_activeIdleStatesSortedWorstFirst()
	for i = 1, math.max(0, #states - clamped) do
		self:_stopIdle(states[i], true)
	end

	local flag = true
	local connection
	local currentOverride
	local done = false

	local function fireFinished(p) -- 2 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		bindableEvent:Fire(p)
	end

	local function callback(index)
		if not flag or state.OverrideGeneration ~= overrideGeneration then
			return
		end
		disconnect(connection) -- inferred equivalent call
		connection = nil

		local item = list2[index]
		if not item then
			if state.Override == currentOverride then
				state.Override = nil
			end
			self:_applyBudget(os.clock(), false)
			fireFinished("completed") -- inferred equivalent call
			return
		end

		local looped = item.looped == true
		local override = state.OverrideTracks[item.id]
		if not override then
			local track, animation = self:_loadTrack(
				state,
				item.id,
				priority or Enum.AnimationPriority.Action,
				"NpcSequenceOverride",
				looped
			)
			if not track then
				callback(index + 1)
				return
			end
			override = { track = track, animation = animation }
			state.OverrideTracks[item.id] = override
		end

		currentOverride = override
		override.track.Priority = priority or Enum.AnimationPriority.Action
		override.track.Looped = looped
		pcall(function()
			override.track:AdjustSpeed(1)
			override.track.TimePosition = 0
		end)
		state.Override = override

		if not looped then
			local v = if item.waitForEnded == true then override.track.Ended else override.track.Stopped
			connection = v:Connect(function()
				if not flag or state.OverrideGeneration ~= overrideGeneration or state.Override ~= override then
					return
				end
				disconnect(connection) -- inferred equivalent call
				connection = nil
				if item.hold == true then
					local success = pcall(function()
						override.track:Play(0, 1, 1)
						override.track.TimePosition = math.max(override.track.Length - 1 / 60, 0)
						override.track:AdjustSpeed(0)
					end)
					if not success then
						self:_warnOnce(
							state.Model:GetFullName() .. ":sequence-hold",
							"Could not hold the final sequence pose for " .. state.Model:GetFullName()
						)
					end
					fireFinished("held") -- inferred equivalent call
				else
					callback(index + 1)
				end
			end)
		end

		local success = pcall(function()
			override.track:Play(0.15, 1, 1)
		end)
		if success then
			bindableEvent2:Fire(index, item.id)
		else
			self:_warnOnce(
				state.Model:GetFullName() .. ":sequence-play:" .. item.id,
				"Could not play an animation sequence step for " .. state.Model:GetFullName()
			)
			callback(index + 1)
		end
	end

	task.defer(callback, 1)

	local done2 = false
	return function()
		if done2 then
			return
		end
		done2 = true
		flag = false
		disconnect(connection) -- inferred equivalent call
		connection = nil
		if state.OverrideGeneration == overrideGeneration then
			state.OverrideGeneration += 1
			if state.Override == currentOverride and currentOverride then
				pcall(function()
					currentOverride.track:AdjustSpeed(1)
					currentOverride.track:Stop(0.2)
				end)
				state.Override = nil
			end
			self:_applyBudget(os.clock(), false)
		end
		bindableEvent:Destroy()
		bindableEvent2:Destroy()
	end, bindableEvent.Event, bindableEvent2.Event
end

function NpcAnimation:GetActiveCount()
	local count = 0
	for _, state in ipairs(self.States) do
		if state.IdleActive or state.Override then
			count += 1
		end
	end
	return count
end

function NpcAnimation:GetTier()
	return self.CurrentTier
end

function NpcAnimation:Destroy()
	if not self.Initialized then
		return
	end
	self.Initialized = false
	for _, connection in ipairs(self.Connections) do
		disconnect(connection) -- inferred equivalent call
	end

	table.clear(self.Connections)
	for _, state in ipairs(self.States) do
		self:_releaseState(state)
	end
	table.clear(self.States)
	table.clear(self.StateByModel)
end

return NpcAnimation