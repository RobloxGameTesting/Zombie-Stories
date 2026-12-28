local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local common = ReplicatedStorage.common

local ProximityPromptZS
pcall(function()
	ProximityPromptZS = require(common:WaitForChild("ProximityPromptZS"))
end)
local CustomHitEvent = require(common:WaitForChild("CustomHitEvent"))

local ShootingRangeConfig = require(script.Parent.ShootingRangeConfig)
local ShootingRangeController = require(script.Parent.ShootingRangeController)
local StreamingRebuild = require(ReplicatedStorage.place.Modules:WaitForChild("StreamingRebuild"))

local LocalPlayer = Players.LocalPlayer

local class = {}
class.__index = class

local function normalizeName(name: string): (string, number) -- 6 equivalent calls inferred from this helper
	return string.lower(name):gsub("[^%w]", "")
end

local function disconnectConnection(connection) -- 7 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function findNamedSound(instance, dict)
	for _, sound in ipairs(instance:GetDescendants()) do
		if sound:IsA("Sound") and dict[string.lower(sound.Name)] then
			return sound
		end
	end
	return nil
end

local function getPivot(instance)
	if instance:IsA("Model") then
		local success, pivot = pcall(instance.GetPivot, instance)
		if success and typeof(pivot) == "CFrame" then
			return pivot
		end
		if instance.PrimaryPart then
			return instance.PrimaryPart.CFrame
		end
		local basePart = instance:FindFirstChildWhichIsA("BasePart", true)
		if basePart then
			return basePart.CFrame
		end
	elseif instance:IsA("BasePart") then
		return instance.CFrame
	end
	return CFrame.new()
end

local function getHingePart(instance): Instance?
	for _, childName in ipairs({ "Hinge", "mount" }) do
		local part = instance:FindFirstChild(childName, true)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

local function getPromptPart(instance)
	if instance:IsA("BasePart") then
		return instance
	end

	for _, childName in ipairs({ "Interact", "MainPart" }) do
		local part = instance:FindFirstChild(childName, true)
		if part and part:IsA("BasePart") then
			return part
		end
	end

	if instance:IsA("Model") and instance.PrimaryPart then
		return instance.PrimaryPart
	end

	return instance:FindFirstChildWhichIsA("BasePart", true)
end

local function findChildModelByNormalizedName(instance, p: string)
	for _, model in ipairs(instance:GetChildren()) do
		if model:IsA("Model") and normalizeName(model.Name) == p then -- inferred equivalent call
			return model
		end
	end
	return nil
end

local function getLightModel(instance) -- 2 equivalent calls inferred from this helper
	return findChildModelByNormalizedName(instance, "light") or findChildModelByNormalizedName(instance, "lights")
end

local function getTargetPart(model)
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and normalizeName(part.Name) == "target" then -- inferred equivalent call
			return part
		end
	end

	if model.PrimaryPart then
		return model.PrimaryPart
	end

	local hingePart = getHingePart(model)
	local lightModel = getLightModel(model) -- inferred equivalent call

	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and part ~= hingePart and (not lightModel or not part:IsDescendantOf(lightModel)) then
			return part
		end
	end

	return nil
end

local function getLightPart(key)
	local lightModel = getLightModel(key) -- inferred equivalent call
	if not lightModel then
		return nil
	end

	for _, part in ipairs(lightModel:GetDescendants()) do
		if part:IsA("BasePart") and part:FindFirstChildWhichIsA("SpotLight", true) then
			return part
		end
	end

	for _, part in ipairs(lightModel:GetDescendants()) do
		if part:IsA("BasePart") then
			local name = normalizeName(part.Name) -- inferred equivalent call
			if name == "light" or name == "lights" then
				return part
			end
		end
	end

	return nil
end

local function collectSpotLights(lightPart)
	local lights = {}
	for _, light in ipairs(lightPart:GetDescendants()) do
		if light:IsA("SpotLight") then
			table.insert(lights, light)
		end
	end
	return lights
end

local function getConfiguredNormalId(tv)
	local rangeDisplayFace = tv:GetAttribute("RangeDisplayFace")
	if typeof(rangeDisplayFace) == "string" then
		local success, result = pcall(function()
			return Enum.NormalId[rangeDisplayFace]
		end)
		if success and result then
			return result
		end
	end

	local surfaceGui = tv:FindFirstChildWhichIsA("SurfaceGui")

	return if surfaceGui then surfaceGui.Face else Enum.NormalId.Front
end

local function getFaceSize(tv, configuredNormalId) -- 1 equivalent call inferred from this helper
	local size = tv.Size
	if configuredNormalId == Enum.NormalId.Left or configuredNormalId == Enum.NormalId.Right then
		return size.Z, size.Y
	elseif configuredNormalId == Enum.NormalId.Top or configuredNormalId == Enum.NormalId.Bottom then
		return size.X, size.Z
	end
	return size.X, size.Y
end

local function getCanvasSize(tv, configuredNormalId): Vector2
	local faceSize, v = getFaceSize(tv, configuredNormalId) -- inferred equivalent call
	if faceSize <= 0 or v <= 0 then
		return Vector2.new(1280, 720)
	end

	local y = math.floor(1280 * (v / faceSize))
	if y <= 0 then
		y = 720
	end

	return Vector2.new(1280, y)
end

local function hideExistingSurfaceGuis(tv)
	local result = {}
	for _, surfaceGui in ipairs(tv:GetChildren()) do
		if surfaceGui:IsA("SurfaceGui") then
			table.insert(result, {
				SurfaceGui = surfaceGui,
				Enabled = surfaceGui.Enabled,
			})
			surfaceGui.Enabled = false
		end
	end
	return result
end

local function restoreHiddenSurfaceGuis(hiddenSurfaceGuis) -- 1 equivalent call inferred from this helper
	for _, item in ipairs(hiddenSurfaceGuis) do
		if item.SurfaceGui.Parent then
			item.SurfaceGui.Enabled = item.Enabled
		end
	end
end

function class.new()
	local self = setmetatable({}, class)

	self.Initialized = false
	self.RangeModel = nil
	self.TargetEntries = {}
	self.TargetState = {}
	self.ActiveTargets = {}
	self.RemainingTargets = 0

	self.Prompts = {}
	self.PromptConnections = {}
	self.MapAddedConnection = nil
	self.StopRangeWatch = nil
	self.WatchedRange = nil
	self.StreamRebuildPending = false
	self.ZoneExitConnection = nil
	self.TVDecalConnection = nil
	self.TVPart = nil
	self.SurfaceGui = nil
	self.HiddenSurfaceGuis = {}

	self.RoundActive = false
	self.RoundStartTime = 0
	self.RoundHeartbeat = nil
	self.RoundSettings = nil
	self.RoundEffectiveCount = 0
	self.Settings = ShootingRangeConfig.CloneDefaults()
	self.BestTimes = {}
	self.Random = Random.new()
	self.StartSound = nil
	self.FallbackStartSound = nil
	self.FallbackHitSound = nil

	return self
end

function class:_clearRoundTracking()
	self.ActiveTargets = {}
	self.RemainingTargets = 0
end

function class:_getEnabledTargets(settings)
	return ShootingRangeConfig.GetEnabledTargets(self.TargetEntries, settings)
end

function class:_getSetupText(settings, p: number?): string
	local v = p or math.min(settings.TargetCount, #self:_getEnabledTargets(settings))
	return string.format(
		"TOP TARGETS: %s | BOTTOM TARGETS: %s | %d TARGETS TOTAL",
		settings.TopEnabled and "ON" or "OFF",
		settings.BottomEnabled and "ON" or "OFF",
		v
	)
end

function class:_getBestTime(settings, p: number)
	local setupKey = ShootingRangeConfig.GetSetupKey(settings, p)
	return self.BestTimes[setupKey]
end

function class:GetCurrentBestTime()
	local settings = self.Settings
	local len = #self:_getEnabledTargets(settings)
	local min = math.min(settings.TargetCount, len)
	return self:_getBestTime(settings, min)
end

function class:_updateSettings(p)
	self.Settings = ShootingRangeConfig.Sanitize(p)
	local availableTargets = #self:_getEnabledTargets(self.Settings)
	local min = math.min(self.Settings.TargetCount, availableTargets)
	ShootingRangeController:SetAvailableTargets(availableTargets)
	ShootingRangeController:SetSetupText(self:_getSetupText(self.Settings, min))
	ShootingRangeController:SetBestTime(self:_getBestTime(self.Settings, min))
end

function class:_setReadyState()
	local settings = self.Settings
	local len = #self:_getEnabledTargets(settings)
	local min = math.min(settings.TargetCount, len)
	ShootingRangeController:SetSetupText(self:_getSetupText(settings, min))
	ShootingRangeController:SetRoundState("READY", 0, 0, self:_getBestTime(settings, min))
end

function class:_setRunningState(speed: number)
	local roundSettings = self.RoundSettings or self.Settings
	ShootingRangeController:SetSetupText(self:_getSetupText(roundSettings, self.RoundEffectiveCount))
	ShootingRangeController:SetRoundState(
		"RUNNING",
		speed,
		self.RemainingTargets,
		self:_getBestTime(roundSettings, self.RoundEffectiveCount)
	)
end

function class:_setFinishedState(flag: boolean, elapsed: number)
	local roundSettings = self.RoundSettings or self.Settings
	local bestTime = self:_getBestTime(roundSettings, self.RoundEffectiveCount)
	ShootingRangeController:SetSetupText(self:_getSetupText(roundSettings, self.RoundEffectiveCount))
	ShootingRangeController:SetRoundState(
		flag and "COMPLETE" or "STOPPED",
		elapsed,
		if flag then 0 else self.RemainingTargets,
		bestTime
	)
end

function class:_playStartSound()
	if not self.StartSound or not self.StartSound.Parent then
		if not self.FallbackStartSound then
			local shootingRangeStart = Instance.new("Sound")
			shootingRangeStart.Name = "ShootingRangeStart"
			shootingRangeStart.SoundId = "rbxassetid://6361782632"
			shootingRangeStart.Volume = 0.8
			shootingRangeStart.Parent = SoundService
			self.FallbackStartSound = shootingRangeStart
		end
		self.StartSound = self.FallbackStartSound
	end

	if self.StartSound then
		self.StartSound:Play()
	end
end

function class:_playTargetHitSound(key)
	local namedSound = findNamedSound(key, { hit = true })
	if namedSound then
		namedSound:Play()
		return
	end

	if not self.FallbackHitSound then
		local shootingRangeFallbackHit = Instance.new("Sound")
		shootingRangeFallbackHit.Name = "ShootingRangeFallbackHit"
		shootingRangeFallbackHit.SoundId = "rbxassetid://133820737544768"
		shootingRangeFallbackHit.Volume = 0.8
		shootingRangeFallbackHit.Parent = SoundService
		self.FallbackHitSound = shootingRangeFallbackHit
	end

	self.FallbackHitSound:Play()
end

function class:_removeTVDecals(tv)
	for _, decal in ipairs(tv:GetChildren()) do
		if decal:IsA("Decal") then
			decal:Destroy()
			if decal.Parent then
				decal.Parent = nil
			end
		end
	end
end

local function removeTVDecal(decal) -- 1 equivalent call inferred from this helper
	if not decal:IsA("Decal") then
		return
	end

	decal:Destroy()
	if decal.Parent then
		decal.Parent = nil
	end
end

function class:_destroySurface()
	disconnectConnection(self.TVDecalConnection) -- inferred equivalent call
	self.TVDecalConnection = nil

	ShootingRangeController:Detach()
	if self.SurfaceGui then
		self.SurfaceGui:Destroy()
		self.SurfaceGui = nil
	end

	restoreHiddenSurfaceGuis(self.HiddenSurfaceGuis) -- inferred equivalent call
	table.clear(self.HiddenSurfaceGuis)
	self.TVPart = nil
end

function class:_createSurface()
	self:_destroySurface()

	if not self.RangeModel then
		return
	end

	local tv = self.RangeModel:FindFirstChild("TV", true)
	if not tv or not tv:IsA("BasePart") then
		return
	end

	self.TVPart = tv
	self.HiddenSurfaceGuis = hideExistingSurfaceGuis(tv)
	self:_removeTVDecals(tv)
	self.TVDecalConnection = tv.ChildAdded:Connect(function(child)
		removeTVDecal(child) -- inferred equivalent call
	end)

	local configuredNormalId = getConfiguredNormalId(tv)
	local lobbyRangeFusionSurfaceGui = Instance.new("SurfaceGui")
	lobbyRangeFusionSurfaceGui.Name = "LobbyRangeFusionSurfaceGui"
	lobbyRangeFusionSurfaceGui.Adornee = tv
	lobbyRangeFusionSurfaceGui.Face = configuredNormalId
	lobbyRangeFusionSurfaceGui.Active = true
	lobbyRangeFusionSurfaceGui.LightInfluence = 0
	lobbyRangeFusionSurfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	lobbyRangeFusionSurfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	lobbyRangeFusionSurfaceGui.PixelsPerStud = 50
	lobbyRangeFusionSurfaceGui.CanvasSize = getCanvasSize(tv, configuredNormalId)
	lobbyRangeFusionSurfaceGui.AlwaysOnTop = false
	pcall(function()
		lobbyRangeFusionSurfaceGui.ResetOnSpawn = false
	end)
	lobbyRangeFusionSurfaceGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	if not ShootingRangeController:MountToSurface(lobbyRangeFusionSurfaceGui) then
		lobbyRangeFusionSurfaceGui:Destroy()
		self:_destroySurface()
		return
	end

	self.SurfaceGui = lobbyRangeFusionSurfaceGui
	self:_setReadyState()
end

function class:_getTargetConfig(instance)
	local rangeTargetUpAngle = instance:GetAttribute("RangeTargetUpAngle")
	if typeof(rangeTargetUpAngle) ~= "number" then
		rangeTargetUpAngle = 90
	end

	local rangeTargetTweenTime = instance:GetAttribute("RangeTargetTweenTime")
	if typeof(rangeTargetTweenTime) ~= "number" then
		rangeTargetTweenTime = 0.4
	end

	return math.rad(rangeTargetUpAngle), rangeTargetTweenTime
end

function class:_isBottomTarget(model): boolean
	for _, targetEntry in ipairs(self.TargetEntries) do
		if targetEntry.Model == model then
			return targetEntry.Kind == "Bottom"
		end
	end

	return normalizeName(model.Name) == "groundtarget" -- inferred equivalent call
end

function class:_ensureTargetState(key)
	local entry = self.TargetState[key]
	if entry then
		return entry
	end

	local targetPart = getTargetPart(key)
	local closedCF = if targetPart then targetPart.CFrame else getPivot(key)
	local hingePart = getHingePart(key)
	local cframe = hingePart and hingePart.CFrame
	local hingeToClosed
	if cframe and targetPart then
		hingeToClosed = cframe:ToObjectSpace(closedCF)
	end

	local lightPart = getLightPart(key)
	local spotLights = if lightPart then collectSpotLights(lightPart) else {}
	local spotEnabled = {}
	for _, spotLight in ipairs(spotLights) do
		table.insert(spotEnabled, spotLight.Enabled)
	end

	local v = {
		TargetPart = targetPart,
		ClosedCF = closedCF,
		HingeCF = cframe,
		HingeToClosed = hingeToClosed,
		LightPart = lightPart,
		LightMaterial = if lightPart then lightPart.Material else nil,
		LightColor = if lightPart then lightPart.Color else nil,
		SpotLights = spotLights,
		SpotEnabled = spotEnabled,
		Open = false,
		TweenValue = nil,
	}
	self.TargetState[key] = v
	return v
end

function class:_setTargetLit(key, open: boolean)
	local entry = self.TargetState[key]
	if not entry then
		return
	end

	local lightPart = entry.LightPart
	if lightPart and lightPart.Parent then
		if open then
			lightPart.Material = Enum.Material.Neon
			lightPart.Color = Color3.new(1, 1, 1)
		else
			if entry.LightMaterial then
				lightPart.Material = entry.LightMaterial
			end
			if entry.LightColor then
				lightPart.Color = entry.LightColor
			end
		end
	end

	for i, spotLight in ipairs(entry.SpotLights) do
		if spotLight.Parent then
			spotLight.Enabled = if open then true else entry.SpotEnabled[i]
		end
	end
end

function class:_tweenTarget(p, open: boolean)
	if not p.Parent then
		return
	end

	local targetState = self:_ensureTargetState(p)
	local targetPart = targetState.TargetPart
	if not targetPart or not targetPart.Parent then
		return
	end

	if targetState.Open == open then
		return
	end
	targetState.Open = open
	self:_setTargetLit(p, open)

	if targetState.TweenValue then
		targetState.TweenValue:Destroy()
		targetState.TweenValue = nil
	end

	local targetConfig, duration = self:_getTargetConfig(p)
	local bottomTarget = self:_isBottomTarget(p)
	local rx = if bottomTarget then targetConfig else -targetConfig
	local value = targetState.ClosedCF
	if open then
		if targetState.HingeCF and targetState.HingeToClosed then
			value = targetState.HingeCF * CFrame.Angles(rx, 0, 0) * targetState.HingeToClosed
		else
			value = targetState.ClosedCF * CFrame.Angles(rx, 0, 0)
		end
	end

	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = targetPart.CFrame
	targetState.TweenValue = cframeValue

	local changedConnection
	changedConnection = cframeValue.Changed:Connect(function(cframe: CFrame)
		local targetPart = targetState.TargetPart
		if targetPart and targetPart.Parent then
			targetPart.CFrame = cframe
		else
			disconnectConnection(changedConnection) -- inferred equivalent call
		end
	end)

	local tween = TweenService:Create(
		cframeValue,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Value = value }
	)

	tween.Completed:Connect(function()
		disconnectConnection(changedConnection) -- inferred equivalent call
		if targetState.TweenValue == cframeValue then
			targetState.TweenValue = nil
		end
		cframeValue:Destroy()
	end)

	tween:Play()
end

function class:_clearAllTargets()
	for k in pairs(self.TargetState) do
		self:_tweenTarget(k, false)
	end
end

function class:_handleTargetHit(childModel, player)
	if not self.RoundActive or player ~= LocalPlayer then
		return
	end

	local activeTarget = self.ActiveTargets[childModel]
	if not activeTarget or activeTarget.Hit then
		return
	end

	activeTarget.Hit = true
	self.RemainingTargets = math.max(0, self.RemainingTargets - 1)
	self:_playTargetHitSound(childModel)
	self:_tweenTarget(childModel, false)

	if self.RemainingTargets <= 0 then
		self:FinishRound(true)
	else
		self:_setRunningState(os.clock() - self.RoundStartTime)
	end
end

function class:_registerTargetHit(childModel)
	if self.TargetState[childModel] then
		return
	end

	self:_ensureTargetState(childModel)

	local _, v = CustomHitEvent:RegisterModel("BaseEvent", childModel)
	if v then
		function v.onActivate(player)
			self:_handleTargetHit(childModel, player)
		end
	end
end

function class:_collectTargets()
	table.clear(self.TargetEntries)
	table.clear(self.TargetState)

	if not self.RangeModel then
		return
	end

	local targets = self.RangeModel:FindFirstChild("targets", true) or self.RangeModel:FindFirstChild("Targets", true)

	if not targets then
		return
	end

	for _, model in ipairs(targets:GetDescendants()) do
		if model:IsA("Model") and normalizeName(model.Name) == "set" then -- inferred equivalent call
			local childModel = findChildModelByNormalizedName(model, "airbornetarget")
			local childModel2 = findChildModelByNormalizedName(model, "groundtarget")

			if childModel then
				table.insert(self.TargetEntries, {
					Model = childModel,
					SetModel = model,
					Kind = "Top",
				})
				self:_registerTargetHit(childModel)
			end

			if childModel2 then
				table.insert(self.TargetEntries, {
					Model = childModel2,
					SetModel = model,
					Kind = "Bottom",
				})
				self:_registerTargetHit(childModel2)
			end
		end
	end

	self:_updateSettings(self.Settings)
end

function class:_destroyPrompts()
	for _, promptConnection in ipairs(self.PromptConnections) do
		disconnectConnection(promptConnection) -- inferred equivalent call
	end

	table.clear(self.PromptConnections)

	for _, prompt in ipairs(self.Prompts) do
		prompt:Destroy()
	end
	table.clear(self.Prompts)
end

function class:_setPromptActionText(actionText: string)
	for _, prompt in ipairs(self.Prompts) do
		prompt.ActionText = actionText
	end
end

function class:_buildCounterPrompts()
	self:_destroyPrompts()

	if not self.RangeModel then
		return
	end

	for _, model in ipairs(self.RangeModel:GetDescendants()) do
		if model:IsA("Model") and string.find(normalizeName(model.Name), "counter", 1, true) then -- inferred equivalent call
			local promptPart = getPromptPart(model)
			if promptPart then
				local v = {
					LocalOnly = true,
					ActionText = "START",
					ObjectText = "RANGE ROUND",
					Part = promptPart,
					Range = 8,
					Obstructable = false,
					HoldTime = 0.2,
				}
				local prompt
				if ProximityPromptZS then
					local success, result = pcall(function()
						return ProximityPromptZS.new(
							v,
							"LobbyRangeRound_" .. HttpService:GenerateGUID(false)
						)
					end)
					if success then
						prompt = result
					end
				end

				if not prompt then
					local proximityPrompt = Instance.new("ProximityPrompt")
					proximityPrompt.ActionText = v.ActionText
					proximityPrompt.ObjectText = v.ObjectText
					proximityPrompt.MaxActivationDistance = v.Range
					proximityPrompt.RequiresLineOfSight = v.Obstructable
					proximityPrompt.HoldDuration = v.HoldTime
					proximityPrompt.Parent = promptPart
					prompt = proximityPrompt
				end

				table.insert(self.Prompts, prompt)
				table.insert(
					self.PromptConnections,
					prompt.Triggered:Connect(function(player)
						if player == LocalPlayer then
							if self.RoundActive then
								self:FinishRound(false)
							else
								self:StartRound()
							end
						end
					end)
				)
			end
		end
	end
end

function class:FinishRound(flag: boolean)
	if not self.RoundActive then
		return
	end

	self.RoundActive = false
	self:_setPromptActionText("START")
	disconnectConnection(self.RoundHeartbeat) -- inferred equivalent call
	self.RoundHeartbeat = nil

	local elapsed = os.clock() - self.RoundStartTime
	for k in pairs(self.ActiveTargets) do
		self:_tweenTarget(k, false)
	end

	if flag then
		local roundSettings = self.RoundSettings or self.Settings
		local setupKey = ShootingRangeConfig.GetSetupKey(roundSettings, self.RoundEffectiveCount)
		local bestTime = self.BestTimes[setupKey]
		if not bestTime or elapsed < bestTime then
			self.BestTimes[setupKey] = elapsed
		end
	end

	self:_setFinishedState(flag, elapsed)
	self:_clearRoundTracking()

	if self.StreamRebuildPending then
		self.StreamRebuildPending = false
		task.defer(function()
			if self.Initialized and not self.RoundActive then
				self:_buildFromMap()
			end
		end)
	end
end

function class:StartRound()
	if self.RoundActive then
		return
	end

	self.Settings = ShootingRangeConfig.Sanitize(ShootingRangeController:GetSettings())

	local targets, roundEffectiveCount = ShootingRangeConfig.SelectTargets(
		self.TargetEntries,
		self.Settings,
		self.Random
	)
	if roundEffectiveCount <= 0 then
		return
	end

	self:_clearAllTargets()
	self:_clearRoundTracking()

	self.RoundSettings = table.clone(self.Settings)
	self.RoundEffectiveCount = roundEffectiveCount
	self.RoundActive = true
	self.RoundStartTime = os.clock()
	self:_setPromptActionText("STOP")
	self:_playStartSound()

	for _, target in ipairs(targets) do
		self.ActiveTargets[target.Model] = {
			SetModel = target.SetModel,
			Kind = target.Kind,
			Hit = false,
		}
		self:_tweenTarget(target.Model, true)
		self.RemainingTargets += 1
	end

	self:_setRunningState(0)
	self.RoundHeartbeat = RunService.Heartbeat:Connect(function()
		if self.RoundActive then
			self:_setRunningState(os.clock() - self.RoundStartTime)
		end
	end)
end

function class:_resolveRangeModel()
	local map = workspace:FindFirstChild("Map")
	if not map then
		self.RangeModel = nil
		return
	end

	self.RangeModel = map:FindFirstChild("Range") or map:FindFirstChild("range")
	if self.RangeModel then
		self.StartSound = findNamedSound(self.RangeModel, {
			press = true,
			start = true,
			startsound = true,
		})
	else
		self.StartSound = nil
	end
end

function class:_watchRangeStreaming()
	if self.WatchedRange == self.RangeModel then
		return
	end
	if self.StopRangeWatch then
		self.StopRangeWatch()
		self.StopRangeWatch = nil
	end
	self.WatchedRange = self.RangeModel
	if not self.RangeModel then
		return
	end
	self.StopRangeWatch = StreamingRebuild.watch(self.RangeModel, function()
		if self.RoundActive then
			self.StreamRebuildPending = true
		else
			self:_buildFromMap()
		end
	end)
end

function class:_buildFromMap()
	self:_resolveRangeModel()
	self:_watchRangeStreaming()
	if not self.RangeModel then
		self:_destroyPrompts()
		self:_destroySurface()
		return
	end

	self:_collectTargets()
	self:_buildCounterPrompts()
	self:_createSurface()
end

function class:Init()
	if self.Initialized then
		return
	end
	self.Initialized = true

	ShootingRangeController:Init({
		OnSettingsChanged = function(p)
			self:_updateSettings(p)
		end,
	})

	self:_buildFromMap()

	self.MapAddedConnection = workspace.ChildAdded:Connect(function(child)
		if child.Name == "Map" then
			task.defer(function()
				self:_buildFromMap()
			end)
		end
	end)

	self.ZoneExitConnection = LocalPlayer:GetAttributeChangedSignal("InShootingRange"):Connect(function()
		if self.RoundActive and not LocalPlayer:GetAttribute("InShootingRange") then
			self:FinishRound(false)
		end
	end)
end

function class:Destroy()
	self:FinishRound(false)
	self.RoundActive = false
	self:_clearAllTargets()

	disconnectConnection(self.MapAddedConnection) -- inferred equivalent call
	self.MapAddedConnection = nil
	if self.StopRangeWatch then
		self.StopRangeWatch()
		self.StopRangeWatch = nil
	end
	self.WatchedRange = nil
	self.StreamRebuildPending = false
	disconnectConnection(self.ZoneExitConnection) -- inferred equivalent call
	self.ZoneExitConnection = nil

	self:_destroyPrompts()
	self:_destroySurface()
	if self.FallbackHitSound then
		self.FallbackHitSound:Destroy()
		self.FallbackHitSound = nil
	end
	if self.FallbackStartSound then
		self.FallbackStartSound:Destroy()
		self.FallbackStartSound = nil
	end
	self.StartSound = nil

	for _, state in pairs(self.TargetState) do
		if state.TweenValue then
			state.TweenValue:Destroy()
			state.TweenValue = nil
		end
	end

	table.clear(self.TargetEntries)
	table.clear(self.TargetState)
	table.clear(self.BestTimes)
	self:_clearRoundTracking()
	self.Settings = ShootingRangeConfig.CloneDefaults()
	ShootingRangeController:ResetDefaults()
	ShootingRangeController:SetRoundState("READY", 0, 0, nil)
	self.RoundSettings = nil
	self.RoundEffectiveCount = 0
	self.Initialized = false
end

local object = class.new()

return object