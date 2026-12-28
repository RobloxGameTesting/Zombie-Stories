local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local CandyPickupsModel = require(script:WaitForChild("CandyPickupsModel"))
local CandyCounterModel = require(script.Parent:WaitForChild("CandyCounter"):WaitForChild("CandyCounterModel"))
local CandyCounter = require(script.Parent:WaitForChild("CandyCounter"))
local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")

local tweenInfo = TweenInfo.new(CandyPickupsModel.Drop.MagnetTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(CandyPickupsModel.Drop.FadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local CandyPickups = {}
CandyPickups.IsShowing = false

local done = false
local folder
local parent
local sounds = {}
local statesById = {}
local list = {}
local states = {}
local list2 = {}
local flightQueue = CandyPickupsModel.NewFlightQueue()
local config = {
	ReachCharacter = { PlayedAt = nil },
	CounterArrive = { Pitch = nil, LastAt = nil, PlayedAt = nil },
	CountTick = { Pitch = nil, LastAt = nil, PlayedAt = nil },
}

local function rgb(list): Color3 -- 3 equivalent calls inferred from this helper
	return Color3.fromRGB(list[1], list[2], list[3])
end

local function make(className, items, options)
	local instance = Instance.new(className)
	for k, item in items do
		instance[k] = item
	end
	for _, option in options or {} do
		option.Parent = instance
	end
	if instance:IsA("GuiObject") then
		instance.Active = false
		instance.Selectable = false
	end
	return instance
end

local function hudKeys() -- 3 equivalent calls inferred from this helper
	if CandyCounter.HudKeys then
		return (CandyCounter.HudKeys())
	end
	return { EventId = "HALLOWEEN2026", Active = "HW26CandyActive", Drop = "HW26CandyDrop" }
end

local function allHudKeys() -- 6 equivalent calls inferred from this helper
	if CandyCounter.AllHudKeys then return (CandyCounter.AllHudKeys()) end
	return { hudKeys() } -- inferred equivalent call
end

local function styleFor(eventId) -- 3 equivalent calls inferred from this helper
	for _, v in allHudKeys() do -- inferred equivalent call
		if v.EventId == eventId then
			return v.Hud
		end
	end
	return nil
end

local function eventForKind(drop) -- 1 equivalent call inferred from this helper
	for _, v in allHudKeys() do -- inferred equivalent call
		if v.Drop == drop then
			return v.EventId
		end
	end
	return nil
end

local function dropKey(p, id): string -- 3 equivalent calls inferred from this helper
	return tostring(p) .. ":" .. tostring(id)
end

local function isActive(): boolean -- 3 equivalent calls inferred from this helper
	for _, v in allHudKeys() do -- inferred equivalent call
		if LocalPlayer:GetAttribute(v.Active) == true then
			return true
		end
	end
	return false
end

local function isPhone() -- 1 equivalent call inferred from this helper
	return CandyCounterModel.IsPhone(UserInputService.TouchEnabled, UserInputService.KeyboardEnabled)
end

local function reducedMotion() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return success and result == true
end

local function rootPart() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function magnetRoot() -- 1 equivalent call inferred from this helper
	local playerStateProperty = PlayerHandler:GetPlayerStateProperty(LocalPlayer, "IsDowned")
	local playerStateProperty2 = PlayerHandler:GetPlayerStateProperty(LocalPlayer, "IsDead")
	if not CandyPickupsModel.CanPull(playerStateProperty, playerStateProperty2) then
		return nil
	end
	return rootPart() -- inferred equivalent call
end

local function candyImage(name, items, eventId)
	local kind = if CandyCounter.IconFor then CandyCounter.IconFor(eventId) else CandyCounterModel.Icon
	local imageLabel = make("ImageLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Image = if kind ~= "rbxassetid://0" then kind else "",
	})
	for k, item in items do
		imageLabel[k] = item
	end
	if kind == "rbxassetid://0" then
		local v = styleFor(eventId) or {} -- inferred equivalent call
		make("TextLabel", {
			Name = "Fallback",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.GothamBlack,
			TextScaled = true,
			Text = v.Glyph or "🍬",
			TextColor3 = rgb(v.Glow or CandyCounterModel.Colors.Candy), -- inferred equivalent call
			Parent = imageLabel,
		})
	end
	return imageLabel
end

local function setImageTransparency(imageLabel, imageTransparency) -- 1 equivalent call inferred from this helper
	imageLabel.ImageTransparency = imageTransparency
	local fallback = imageLabel:FindFirstChild("Fallback")
	if fallback then
		fallback.TextTransparency = imageTransparency
	end
end

local function playHook(key: string, playbackSpeed, p)
	local sound = sounds[key]
	local hud = styleFor(p or hudKeys().EventId) -- inferred equivalent call
	local v = hud and hud[key]
	local soundId = CandyPickupsModel.Sound[key].Id
	if v and (v > 0 or key == "ReachCharacter") then
		soundId = "rbxassetid://" .. v
	end
	if not sound or CandyPickupsModel.IsMuted(soundId) then
		return
	end
	if sound.SoundId ~= soundId then
		sound.SoundId = soundId
	end
	sound.PlaybackSpeed = playbackSpeed or 1
	SoundService:PlayLocalSound(sound)
end

local function playReach(eventId) -- 1 equivalent call inferred from this helper
	local now = os.clock()
	local reachCharacter = config.ReachCharacter
	if not CandyPickupsModel.CanPlaySound(reachCharacter.PlayedAt, now, CandyPickupsModel.Sound.ReachCharacter) then
		return
	end
	reachCharacter.PlayedAt = now
	playHook("ReachCharacter", nil, eventId)
end

local function playPickup()
	local now = os.clock()
	local counterArrive = config.CounterArrive
	local soundCounterArrive = CandyPickupsModel.Sound.CounterArrive
	if not CandyPickupsModel.CanPlaySound(counterArrive.PlayedAt, now, soundCounterArrive) then
		return
	end
	counterArrive.Pitch = CandyPickupsModel.NextPitch(
		counterArrive.Pitch,
		counterArrive.LastAt,
		now,
		soundCounterArrive
	)
	counterArrive.LastAt = now
	counterArrive.PlayedAt = now
	playHook("CounterArrive", counterArrive.Pitch)
end

local function playTick()
	local now = os.clock()
	local countTick = config.CountTick
	if not CandyPickupsModel.CanTick(countTick.PlayedAt, now) then
		return
	end
	countTick.Pitch = CandyPickupsModel.NextPitch(
		countTick.Pitch,
		countTick.LastAt,
		now,
		CandyPickupsModel.Sound.CountTick
	)
	countTick.LastAt = now
	countTick.PlayedAt = now
	playHook("CountTick", countTick.Pitch)
end

local function ensureFolder() -- 2 equivalent calls inferred from this helper
	if not folder then
		folder = make("Folder", { Name = "HW26CandyDrops" })
	end
	return folder
end

local function buildDrop(position, eventId)
	local part = make("Part", {
		Name = "CandyDrop",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position),
	})
	local billboard = make("BillboardGui", {
		Name = "Candy",
		Size = UDim2.fromScale(CandyPickupsModel.Drop.Size, CandyPickupsModel.Drop.Size),
		AlwaysOnTop = false,
		LightInfluence = 0,
		MaxDistance = CandyPickupsModel.Drop.MaxDistance,
		ResetOnSpawn = false,
		Parent = part,
	})
	local frame = make("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = billboard,
	})
	local scale = make("UIScale", { Scale = 1, Parent = frame })
	local glow = make("ImageLabel", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(CandyPickupsModel.Drop.GlowScale, CandyPickupsModel.Drop.GlowScale),
		BackgroundColor3 = rgb((styleFor(eventId) or {}).Glow or CandyPickupsModel.Drop.GlowColor), -- inferred equivalent call
		BackgroundTransparency = CandyPickupsModel.Drop.GlowTransparency,
		ImageTransparency = 1,
		ZIndex = 1,
		Parent = frame,
	}, {
		make("UICorner", { CornerRadius = UDim.new(1, 0) }),
		make("UIStroke", {
			Name = "Rim",
			Color = rgb(CandyPickupsModel.Drop.ErrorColor), -- inferred equivalent call
			Thickness = 2,
			Transparency = 1,
		}),
	})
	local ring = make("Frame", {
		Name = "Ring",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.25, 1.25),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
		Parent = frame,
	}, {
		make("UICorner", { CornerRadius = UDim.new(1, 0) }),
		make("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1,
			Transparency = CandyPickupsModel.Drop.RingTransparency,
		}),
	})
	local image = candyImage("Image", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
		Parent = frame,
	}, eventId)
	part.Parent = ensureFolder() -- inferred equivalent call
	return { Part = part, Billboard = billboard, Scale = scale, Glow = glow, Ring = ring, Image = image }
end

local function destroyVisual(state) -- 2 equivalent calls inferred from this helper
	if state.Visual then
		state.Visual.Part:Destroy()
		state.Visual = nil
	end
end

local function forget(key) -- 3 equivalent calls inferred from this helper
	local state = statesById[key]
	if state then
		destroyVisual(state) -- inferred equivalent call
		statesById[key] = nil
	end
	local index = table.find(list, key)
	if index then
		table.remove(list, index)
	end
end

local function fadeOut(key)
	local state = statesById[key]
	if not state then
		return
	end
	if not state.Visual or state.State == "Fading" then
		forget(key) -- inferred equivalent call
		return
	end
	state.State = "Fading"
	local visual = state.Visual
	TweenService:Create(visual.Glow, tweenInfo2, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(visual.Image, tweenInfo2, { ImageTransparency = 1 }):Play()
	local fallback = visual.Image:FindFirstChild("Fallback")
	if fallback then
		TweenService:Create(fallback, tweenInfo2, { TextTransparency = 1 }):Play()
	end
	task.delay(CandyPickupsModel.Drop.FadeTime, function()
		if statesById[key] == state then
			forget(key) -- inferred equivalent call
		end
	end)
end

local function renderedCount()
	local count = 0
	for _, item in list do
		local state = statesById[item]
		if state.Visual and not state.Burst and not state.CullAt then
			count += 1
		end
	end
	return count
end

local function onSpawn(data, eventId)
	if typeof(data.Position) ~= "Vector3" or type(data.Id) ~= "number" then
		return
	end
	local now = os.clock()

	if not data.Burst and renderedCount() >= CandyPickupsModel.Drop.MaxRendered then
		for _, item in list do
			local state = statesById[item]
			if state.Visual and not state.Burst and not state.CullAt then
				state.CullAt = now + CandyPickupsModel.Drop.CullBlinkTime
				break
			end
		end
	end
	local lifetime = tonumber(data.Lifetime) or 30
	local state = {
		Id = dropKey(eventId, data.Id), -- inferred equivalent call
		Burst = data.Burst,
		EventId = eventId,
		Amount = tonumber(data.Amount) or 0,
		Home = data.Position,
		Position = data.Position,
		SpawnedAt = now,
		ExpiresAt = now + lifetime,
		State = "Idle",
		StateAt = now,
		Seed = math.random() * 10,
	}
	state.Visual = buildDrop(state.Position, eventId)
	statesById[state.Id] = state
	table.insert(list, state.Id)
end

local function landInstantly(amount, quiet) -- 3 equivalent calls inferred from this helper
	CandyCounter.Land(amount, { Quiet = quiet })
	playPickup()
end

local function flightStart(state)
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera or not state or not state.Visual then
		return nil
	end
	local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(state.Position)
	if not onScreen or viewportPoint.Z < 0 then
		return nil
	end
	local scale = state.Visual.Scale.Scale
	local projectedSize = CandyPickupsModel.ProjectedSize(
		CandyPickupsModel.Drop.Size * scale,
		viewportPoint.Z,
		currentCamera.ViewportSize.Y,
		currentCamera.FieldOfView,
		isPhone()
	)
	return Vector2.new(viewportPoint.X, viewportPoint.Y), projectedSize
end

local function flightTarget() -- 1 equivalent call inferred from this helper
	local iconCenter, v = CandyCounter.GetIconCenter()
	if not iconCenter then
		return nil, nil
	end
	local guiInset = GuiService:GetGuiInset()
	return iconCenter + guiInset, v
end

local function startFlight(state)
	local items = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(state.Start.X, state.Start.Y),
		Size = UDim2.fromOffset(state.StartSize, state.StartSize),
		ZIndex = 2,
		Parent = parent,
	}
	state.Image = candyImage("Flight", items, state.EventId)
	state.Ghosts = {}
	for i = 1, CandyPickupsModel.Flight.Ghosts do
		local imageLabel = candyImage("Ghost", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(state.StartSize, state.StartSize),
			Visible = false,
			ZIndex = 1,
			Parent = parent,
		}, state.EventId)
		setImageTransparency(imageLabel, CandyPickupsModel.GhostTransparency(i)) -- inferred equivalent call
		state.Ghosts[i] = imageLabel
	end
	state.History = {}
	state.SampledAt = state.StartAt
end

local function finishFlight(data)
	if data.Image then
		data.Image:Destroy()
	end
	for _, ghost in data.Ghosts or {} do
		ghost:Destroy()
	end
	CandyPickupsModel.FinishFlight(flightQueue)
	CandyCounter.Land(data.Amount)
	playPickup()
end

local function stepFlight(state, sampledAt): boolean
	if sampledAt < state.StartAt then
		return false
	end
	if state.Arrived then
		return true
	end
	if not state.Image then
		startFlight(state)
	end
	local vector, v = flightTarget() -- inferred equivalent call
	if not vector then
		return true
	end
	local v2 = v
	if not v2 then
		if isPhone() then -- inferred equivalent call
			v2 = CandyPickupsModel.Flight.EndSizePhone
		else
			v2 = CandyPickupsModel.Flight.EndSize
		end
	end

	local x, y, size, v3 = CandyPickupsModel.FlightFrame(
		state.Start.X,
		state.Start.Y,
		state.StartSize,
		vector.X,
		vector.Y,
		v2,
		sampledAt - state.StartAt
	)
	state.Image.Position = UDim2.fromOffset(x, y)
	state.Image.Size = UDim2.fromOffset(size, size)
	if sampledAt - state.SampledAt >= CandyPickupsModel.Flight.GhostInterval then
		state.SampledAt = sampledAt
		table.insert(state.History, 1, { X = x, Y = y, Size = size })
		if #state.History > CandyPickupsModel.Flight.Ghosts then
			table.remove(state.History)
		end
	end
	for k, ghost in state.Ghosts do
		local entry = state.History[k]
		ghost.Visible = entry ~= nil
		if entry then
			ghost.Position = UDim2.fromOffset(entry.X, entry.Y)
			ghost.Size = UDim2.fromOffset(entry.Size, entry.Size)
		end
	end
	if v3 then
		state.Arrived = true
	end
	return false
end

local function dispatch(state)
	if state.Silent then
		landInstantly(state.Amount, true) -- inferred equivalent call
		return
	end
	if state.Reduced or not state.Start or not parent or not isActive() then -- inferred equivalent call
		landInstantly(state.Amount, state.Reduced) -- inferred equivalent call
		return
	end
	local v, startAt = CandyPickupsModel.ScheduleFlight(flightQueue, os.clock(), state.Stagger)
	if v == "Instant" then
		landInstantly(state.Amount, false) -- inferred equivalent call
	else
		state.StartAt = startAt
		table.insert(states, state)
	end
end

local function hasWaiting(eventId): boolean -- 2 equivalent calls inferred from this helper
	for _, item in list2 do
		if item.EventId == eventId then
			return true
		end
	end
	return false
end

local function pump()
	if #list2 == 0 then
		return
	end
	local eventId = hudKeys().EventId -- inferred equivalent call
	local v = #states > 0 or CandyCounter.IsCounting ~= nil and CandyCounter.IsCounting()
	if not v and not hasWaiting(eventId) and CandyCounter.ShowEvent then -- inferred equivalent call
		for _, v2 in allHudKeys() do -- inferred equivalent call
			if hasWaiting(v2.EventId) then -- inferred equivalent call
				CandyCounter.ShowEvent(v2.EventId)
				eventId = v2.EventId
				break
			end
		end
	end
	for i = 1, #list2 do
		local state = list2[i]
		if state and state.EventId == eventId then
			list2[i] = false
			dispatch(state)
		end
	end
	for i = #list2, 1, -1 do
		if list2[i] == false then
			table.remove(list2, i)
		end
	end
end

local function flushWaiting()
	for _, v in allHudKeys() do -- inferred equivalent call
		for _, item in list2 do
			if item.EventId == v.EventId then
				if CandyCounter.ShowEvent then
					CandyCounter.ShowEvent(item.EventId)
				end
				CandyCounter.Land(item.Amount, { Quiet = true })
			end
		end
	end
	table.clear(list2)
end

local function onCollected(data, eventId)
	local amount = tonumber(data.Amount) or 0
	if amount <= 0 then
		return
	end
	local result = dropKey(eventId, data.Id) -- inferred equivalent call
	local state = statesById[result]

	CandyCounter.ExpectFlight(amount, eventId)
	if not data.Silent then
		playReach(eventId) -- inferred equivalent call
	end
	local start, startSize
	if state and state.Visual and state.State ~= "Fading" and not data.Silent then
		start, startSize = flightStart(state)
	end
	local reduced = reducedMotion() -- inferred equivalent call
	if state and state.Visual and reduced and not data.Silent then
		fadeOut(result)
	else
		forget(result) -- inferred equivalent call
	end

	table.insert(list2, {
		EventId = eventId,
		Amount = amount,
		Start = start,
		StartSize = startSize,
		Silent = data.Silent,
		Reduced = reduced,
		Stagger = tonumber(data.Stagger),
	})
	pump()
end

local function onRemoved(data, eventId) -- 1 equivalent call inferred from this helper
	fadeOut(dropKey(eventId, data.Id)) -- inferred equivalent call
end

local function setState(state, state2, stateAt) -- 6 equivalent calls inferred from this helper
	state.State = state2
	state.StateAt = stateAt
end

local function stepDrop(state, now, dt, instance)
	local visual = state.Visual
	if not visual or state.State == "Fading" then
		return
	end
	local sum = now - state.SpawnedAt + state.Seed
	if state.CullAt and state.CullAt <= now then
		destroyVisual(state) -- inferred equivalent call
		return
	end
	local timeLeft = state.ExpiresAt - now
	if state.CullAt then
		timeLeft = math.min(timeLeft, state.CullAt - now)
	end
	if timeLeft <= -1 then
		fadeOut(state.Id)
		return
	end
	local enabled, scale = CandyPickupsModel.BlinkPhase(timeLeft, 5)
	if state.CullAt then
		enabled, scale = CandyPickupsModel.BlinkPhase(math.min(timeLeft, CandyPickupsModel.Drop.FastBlinkAt), 5)
	end

	local position = instance and instance.Position
	local flag = position ~= nil and (position - state.Home).Magnitude <= 10
	if state.State == "Idle" and flag then
		setState(state, "Magnet", now) -- inferred equivalent call
		TweenService:Create(visual.Scale, tweenInfo, { Scale = CandyPickupsModel.Drop.MagnetScale }):Play()
		TweenService:Create(visual.Glow, tweenInfo, {
			BackgroundTransparency = CandyPickupsModel.Drop.GlowTransparencyNear,
		}):Play()
	elseif state.State == "Magnet" and not flag then
		setState(state, "Idle", now) -- inferred equivalent call
	end

	local pulse
	local xOffset = 0
	if not instance and (state.State == "Magnet" or state.State == "Wait") then
		setState(state, "Idle", now) -- inferred equivalent call
		visual.Ring.Visible = false
	end
	if state.State == "Magnet" or state.State == "Wait" then
		local position2 = (
			instance.CFrame
			* CFrame.new(0, CandyPickupsModel.Drop.HoldHeight, -CandyPickupsModel.Drop.HoldDistance)
		).Position
		local offset = position2 - state.Position
		local magnitude = offset.Magnitude
		local approach = CandyPickupsModel.Approach(magnitude, dt)
		if magnitude > 0 then
			state.Position = position2 - offset.Unit * approach
		end
		if state.State == "Magnet" and approach <= 0.05 then
			setState(state, "Wait", now) -- inferred equivalent call
		end
		if state.State == "Wait" then
			pulse = CandyPickupsModel.Pulse(now - state.StateAt)
			visual.Ring.Visible = true
			if now - state.StateAt >= CandyPickupsModel.Drop.WaitTimeout then
				setState(state, "Error", now) -- inferred equivalent call
				visual.Ring.Visible = false
				visual.Glow.Rim.Transparency = 0
			end
		end
	elseif state.State == "Error" then
		xOffset = CandyPickupsModel.Shake(now - state.StateAt)
		if now - state.StateAt >= CandyPickupsModel.Drop.ShakeTime then
			visual.Glow.Rim.Transparency = 1
			state.Position = state.Home
			setState(state, "Idle", now) -- inferred equivalent call
			TweenService:Create(visual.Scale, tweenInfo, { Scale = 1 }):Play()
			TweenService:Create(visual.Glow, tweenInfo, {
				BackgroundTransparency = CandyPickupsModel.Drop.GlowTransparency,
			}):Play()
		end
	else
		local difference = state.Home - state.Position
		local magnitude = difference.Magnitude
		if magnitude > 0.01 then
			state.Position = state.Home - difference.Unit * CandyPickupsModel.Approach(magnitude, dt)
		end
		if visual.Scale.Scale > 1 and state.State == "Idle" and not flag then
			visual.Scale.Scale = 1
			visual.Glow.BackgroundTransparency = CandyPickupsModel.Drop.GlowTransparency
		end
	end

	visual.Part.CFrame = CFrame.new(state.Position)
	visual.Billboard.StudsOffsetWorldSpace = Vector3.new(0, CandyPickupsModel.Bob(sum), 0)
	visual.Image.Rotation = CandyPickupsModel.Wobble(sum)
	visual.Image.Position = UDim2.new(0.5, xOffset, 0.5, 0)
	if pulse then
		visual.Scale.Scale = pulse * scale
	elseif scale ~= 1 then
		visual.Scale.Scale = scale
	end
	visual.Billboard.Enabled = enabled
end

local function onRenderStep(dt)
	if not CandyPickups.IsShowing or not isActive() then -- inferred equivalent call
		return
	end
	local now = os.clock()
	local instance = magnetRoot() -- inferred equivalent call
	for _, key in table.clone(list) do
		local state = statesById[key]
		if state then
			stepDrop(state, now, dt, instance)
		end
	end
	for i = #states, 1, -1 do
		local state = states[i]
		if stepFlight(state, now) then
			table.remove(states, i)
			finishFlight(state)
		end
	end
	pump()
end

local function applyVisibility()
	local active = CandyPickups.IsShowing and isActive() -- inferred equivalent call
	if parent then
		parent.Enabled = active
	end
	if folder then
		folder.Parent = if active then Workspace else nil
	end
	if not active then
		for i = #states, 1, -1 do
			local data = table.remove(states, i)
			finishFlight(data)
		end
		flushWaiting()
	end
end

local function connectNet() -- 1 equivalent call inferred from this helper
	task.spawn(function()
		local common = ReplicatedStorage:WaitForChild("common", 30)
		local remotes = common and common:WaitForChild("Remotes", 30)
		local net = remotes and remotes:WaitForChild("Net", 30)
		if not net then
			return
		end
		net.OnClientEvent:Connect(function(drop, data)
			local eventId = eventForKind(drop) -- inferred equivalent call
			if not eventId or type(data) ~= "table" then
				return
			end
			if data.Op == "Spawn" then
				onSpawn(data, eventId)
			elseif data.Op == "Collected" then
				onCollected(data, eventId)
			elseif data.Op == "Removed" then
				onRemoved(data, eventId) -- inferred equivalent call
			end
		end)
	end)
end

local function initialize()
	if done then
		return
	end
	done = true

	parent = make("ScreenGui", {
		Name = "CandyFlight",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 2,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	})
	for _, v in { "ReachCharacter", "CounterArrive", "CountTick" } do
		local entry = CandyPickupsModel.Sound[v]
		sounds[v] = make("Sound", {
			Name = v .. "Sound",
			SoundId = CandyPickupsModel.IsMuted(entry.Id) and "" or entry.Id,
			Volume = entry.Volume,
			Parent = parent,
		})
	end
	CandyCounter.OnCountTick = playTick
	parent.Parent = LocalPlayer:WaitForChild("PlayerGui")
	ensureFolder() -- inferred equivalent call
	connectNet() -- inferred equivalent call

	RunService.RenderStepped:Connect(onRenderStep)
	for _, v in allHudKeys() do -- inferred equivalent call
		LocalPlayer:GetAttributeChangedSignal(v.Active):Connect(applyVisibility)
	end
	LocalPlayer.CharacterAdded:Connect(function()
		for _, state in statesById do
			if state.State ~= "Fading" and state.Visual then
				state.Position = state.Home
				state.State = "Idle"
				state.Visual.Ring.Visible = false
				state.Visual.Glow.Rim.Transparency = 1
			end
		end
	end)
end

function CandyPickups:Show()
	CandyPickups.IsShowing = true
	initialize()
	applyVisibility()
end

function CandyPickups:Hide()
	CandyPickups.IsShowing = false
	applyVisibility()
end

return CandyPickups