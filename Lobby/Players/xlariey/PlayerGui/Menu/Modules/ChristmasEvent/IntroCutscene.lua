local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local common = ReplicatedStorage.common
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyCutsceneView = require(ReplicatedStorage.place.Modules.LobbyCutsceneView)
local PopupQueue = require(common.ZS_Framework.UI.PopupQueue)
local Theme = require(common.ZS_Framework.UI.Theme)
local IntroAudio = require(script.Parent.IntroAudio)
local SaintNickBody = require(ReplicatedStorage.place.SaintNickBody)
local SaintNickRig = require(script.Parent.SaintNickRig)
local Sounds = require(script.Parent.Sounds)
local Stage = require(script.Parent.Stage)
local IntroTimeline = require(script.Parent.IntroTimeline)
local View = require(script.Parent.View)
local Colors = require(script.Parent.Theme).Colors
local net = common.Remotes.Net

local IntroCutscene = {}
local Schedule = require(script.Parent.Schedule)
local player, v
local currentState
local currentValue, done, failure
local count = 0

local keyCodeSet = {
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.ButtonX] = true,
	[Enum.KeyCode.ButtonA] = true,
}
local cframe = CFrame.new(-0.15, 5.7, 0.45)
local legs = { LegLB = 0, LegRB = 0.5, LegLF = 2.6, LegRF = 3.1 }

local function lerp(a, b, t) -- 7 equivalent calls inferred from this helper
	return a + (b - a) * t
end

local function seen(): boolean -- 2 equivalent calls inferred from this helper
	return View.Row(if player then player.Data else v, Schedule.Config()).IntroSeen == true
end

local function markSeen() -- 1 equivalent call inferred from this helper
	count += 1
	net:FireServer("XmasIntroSeen")
end

function IntroCutscene.OnSeen(p)
	if type(p) == "table" and p.Code ~= "Ok" and count < 5 then
		task.delay(2, markSeen)
	end
end

local function sleighRig(parent)
	local saintNickSleighClone = ReplicatedStorage.place.SaintNickSleigh:Clone()
	saintNickSleighClone.Parent = parent
	local list = {}
	local parts = {}
	local cframes = {}
	local function group(instance, p)
		p.Items = {}
		for _, part in instance:GetChildren() do
			if part:IsA("BasePart") then
				table.insert(parts, part)
				table.insert(p.Items, { Index = #parts, Offset = part.CFrame })
			end
		end
		table.insert(list, p)
	end
	group(saintNickSleighClone.Sleigh, { Phase = 0 })
	for _, child in saintNickSleighClone:GetChildren() do
		local number = tonumber(string.match(child.Name, "^Reindeer(%d+)$"))
		if not number then
			continue
		end
		group(child, { Deer = true, Phase = number * 0.9 })
		for childName, leg in legs do
			local child2 = child:FindFirstChild(childName)
			local joint = child2 and (child2:FindFirstChild("Joint") or child2:FindFirstChild("Shoulder"))
			if joint then
				group(child2, { Deer = true, Phase = number * 0.9, Leg = leg, Pivot = CFrame.new(joint.Position) })
			end
		end
	end
	return {
		Model = saintNickSleighClone,
		Move = function(cframe, gallop, p)
			for _, item in list do
				local currentCFrame = cframe
				if item.Deer then
					currentCFrame *= CFrame.new(0, math.abs(math.sin(gallop + item.Phase)) * 0.45 * p, 0)
				end
				if item.Leg then
					local rx = math.sin(gallop + item.Phase + item.Leg) * math.rad(38) * p
					currentCFrame *= item.Pivot * CFrame.Angles(rx, 0, 0) * item.Pivot:Inverse()
				end
				for _, item2 in item.Items do
					cframes[item2.Index] = currentCFrame * item2.Offset
				end
			end
			Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end,
	}
end

local function rider(parent)
	local character = SaintNickBody.Dress(common.SharedResources.Outfits["Saint Nick Commando"]:Clone())
	local humanoidRootPart = character.HumanoidRootPart
	for _, descendant in character:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = descendant == humanoidRootPart
			descendant.CanCollide, descendant.CanTouch, descendant.CanQuery = false, false, false
			descendant.Massless = true
		elseif descendant:IsA("Humanoid") then
			descendant.EvaluateStateMachine = false
			descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			descendant.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end
	end

	local giftSack = character:FindFirstChild("GiftSack", true)
	if giftSack then
		giftSack:Destroy()
	end
	character.Parent = parent
	return character
end

local function emitter(parent, items) -- 2 equivalent calls inferred from this helper
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Enabled = false
	for k, item in items do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

local function effects(parent)
	local effects2 = Instance.new("Part")
	effects2.Name = "Effects"
	effects2.Size = Vector3.new(5, 0.2, 9)
	effects2.Anchored, effects2.Transparency = true, 1
	effects2.CanCollide = false
	effects2.CanTouch = false
	effects2.CanQuery = false
	effects2.Parent = parent

	for _, z in { 1, -17, -33 } do
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 9, z)
		attachment.Parent = effects2
		local pointLight = Instance.new("PointLight")
		pointLight.Color = Color3.fromRGB(255, 214, 150)
		pointLight.Range = 44
		pointLight.Brightness = 1.9
		pointLight.Parent = attachment
	end
	return {
		Anchor = effects2,
		Sparkle = emitter(effects2, { -- inferred equivalent call
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Lifetime = NumberRange.new(0.8, 1.6),
			Speed = NumberRange.new(1, 5),
			SpreadAngle = Vector2.new(180, 180),
			Rate = 170,
			LightEmission = 1,
			Brightness = 3,
			Size = NumberSequence.new(1.7, 0),
			Color = ColorSequence.new(Colors.Gold, Colors.Ice),
		}),
		Spray = emitter(effects2, { -- inferred equivalent call
			Texture = "rbxasset://textures/particles/smoke_main.dds",
			Lifetime = NumberRange.new(0.5, 1.2),
			Speed = NumberRange.new(10, 24),
			SpreadAngle = Vector2.new(70, 70),
			Rate = 150,
			Acceleration = Vector3.new(0, -26, 0),
			Size = NumberSequence.new(1.4, 4.6),
			Transparency = NumberSequence.new(0.35, 1),
			Color = ColorSequence.new(Colors.Snow),
		}),
	}
end

local function overlay(data)
	local scope = data.Scope
	local touchEnabled = UserInputService.TouchEnabled
	local function bar(name, y)
		return scope:New("Frame")({
			Name = name,
			AnchorPoint = Vector2.new(0, y),
			Position = UDim2.fromScale(0, y),
			Size = UDim2.fromScale(1, 0.125),
			BackgroundColor3 = Color3.new(),
			BorderSizePixel = 0,
		})
	end
	return scope:New("ScreenGui")({
		Name = "XmasIntro",
		DisplayOrder = 60,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player.PlayerGui,
		[scope.Children] = {
			bar("Top", 0),
			bar("Bottom", 1),
			scope:New("TextLabel")({
				Name = "Title",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 0.86),
				Size = UDim2.fromScale(0.8, 0.12),
				BackgroundTransparency = 1,
				Font = Theme.Menu.Fonts.Title,
				Text = "SAINT NICK HAS ARRIVED",
				TextColor3 = Colors.Snow,
				TextScaled = true,
				TextTransparency = scope:Computed(function(use)
					return 1 - use(data.Title)
				end),
				ZIndex = 2,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = if touchEnabled then 40 else 72 }),
					scope:New("UIStroke")({
						Color = Color3.fromRGB(92, 14, 22),
						Thickness = if touchEnabled then 3 else 5,
						Transparency = scope:Computed(function(use)
							return 1 - use(data.Title)
						end),
					}),
					scope:New("UIScale")({
						Scale = scope:Computed(function(use)
							return 1.25 - 0.25 * use(data.Title)
						end),
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Fade",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = scope:Computed(function(use)
					return 1 - use(data.Fade)
				end),
				BorderSizePixel = 0,
				ZIndex = 3,
			}),

			scope:New("TextLabel")({
				Name = "Skip",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.9375),
				Size = UDim2.fromScale(0.4, 0.065),
				BackgroundTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold),
				Text = "HOLD TO SKIP",
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				ZIndex = 4,
				[scope.Children] = scope:New("UIGradient")({
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 255, 0)),
						ColorSequenceKeypoint.new(0.946, Color3.fromRGB(38, 255, 0)),
						ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
					}),
					Offset = scope:Computed(function(use)
						return Vector2.new(use(data.Skip) - 1, 0)
					end),
				}),
			}),
		},
	})
end

local function camera(state, position)
	local shot, v = IntroTimeline.Shot(state.Time)
	if shot == "Flyby" then
		return CFrame.lookAt(Vector3.new(-822, 62.5, 64), position + Vector3.new(14, 4, 0)), lerp(34, 66, v * v) -- inferred equivalent call
	elseif shot == "Slide" then
		local t = v * v * (3 - 2 * v)
		local position2 = position + Vector3.new(lerp(46, -17, t), lerp(3.4, 7.5, t), lerp(-27, -21, t)) -- inferred equivalent call
		return CFrame.lookAt(position2, position + Vector3.new(lerp(17, 13, t), 4.6, 0)), 60 -- inferred equivalent call
	end
	local nick = state.Nick
	local t = 1 - (1 - v) * (1 - v)
	local position2 = nick * Vector3.new(lerp(-3.4, -2.5, t), 0.5, lerp(-12.5, -9.5, t)) -- inferred equivalent call
	return CFrame.lookAt(position2, nick * Vector3.new(0, 0.7, 0)), 50
end

local function step(state, dt)
	state.Time += dt
	local time = state.Time
	state.Audio.Sync(time)
	if time >= IntroTimeline.Length or player.InQueue() then
		task.defer(IntroCutscene.Stop)
		return nil
	end
	local value = Fusion.peek(state.Skip) + (state.Holding and 0.6 or -0.45) * dt
	state.Skip:set(math.clamp(value, 0, 1))
	if value >= 1 then
		Sounds.Play("Skip")
		task.defer(IntroCutscene.Stop)
		return nil
	end
	state.Fade:set(IntroTimeline.Fade(time))
	state.Title:set(math.clamp((time - IntroTimeline.Title) / 0.25, 0, 1))
	local position = IntroTimeline.Position(time)
	local speed = IntroTimeline.Speed(time)
	if time < IntroTimeline.Cuts.Tree then
		local cframe2 = CFrame.lookAt(position, position + IntroTimeline.Direction(time))
		state.Gallop += dt * (4 + 13 * speed)
		state.Sleigh.Move(cframe2, state.Gallop, math.min(1, speed * 1.4))
		state.Rider.HumanoidRootPart.CFrame = cframe2 * cframe
		state.Effects.Anchor.CFrame = cframe2 * CFrame.new(0, 0.4, 2)
		state.Effects.Sparkle.Enabled = time < IntroTimeline.Touchdown + 0.4
		state.Effects.Spray.Enabled = time >= IntroTimeline.Touchdown and speed > 0.08
	elseif not state.AtTree then
		state.AtTree = true
		state.Sleigh.Model.Parent, state.Rider.Parent = nil, nil
		state.Effects.Spray.Enabled = false
		state.StopWave = SaintNickRig.Play(SaintNickRig.Find(), "Greet")
	end
	if time >= IntroTimeline.Touchdown and not state.Landed then
		state.Landed = true
		state.Effects.Spray:Emit(50)
	end
	return camera(state, position)
end

function IntroCutscene.IsPlaying(): boolean
	return currentState ~= nil
end

function IntroCutscene.Stop()
	local previousState = currentState
	if not previousState then
		return
	end
	currentState = nil
	previousState.Release()
	previousState.StopRide()
	if previousState.StopWave then
		previousState.StopWave()
	end
	previousState.Audio.Stop()
	previousState.SkipSound:Destroy()
	previousState.Scope:doCleanup()
	previousState.Sleigh.Model:Destroy()
	previousState.Rider:Destroy()
	previousState.Folder:Destroy()
	player.SuspendInput(false)
	PopupQueue.Leave()
	count = 0
	markSeen() -- inferred equivalent call
end

local function buildScene(state) -- 1 equivalent call inferred from this helper
	local xmasIntro = Instance.new("Folder")
	xmasIntro.Name = "XmasIntro"
	state.Folder = xmasIntro
	state.Sleigh = sleighRig(xmasIntro)
	state.Rider = rider(xmasIntro)
	state.Effects = effects(xmasIntro)
end

local function start(): boolean
	local currentValue2 = currentValue
	local scope = Fusion.scoped(Fusion)
	local state = {
		Scope = scope,
		Folder = currentValue2.Folder,
		Nick = currentValue2.Root.CFrame,
		Sleigh = currentValue2.Sleigh,
		Rider = currentValue2.Rider,
		Effects = currentValue2.Effects,
		SkipSound = currentValue2.SkipSound,
		Fade = scope:Value(1),
		Title = scope:Value(0),
		Skip = scope:Value(0),
		Holding = false,
		Time = 0,
		Gallop = 0,
	}
	currentState = state
	state.Folder.Parent = Workspace:FindFirstChild("Ignore") or Workspace
	player.SuspendInput(true)
	state.StopRide = SaintNickRig.Play(state.Rider, "Ride")
	local overlay2 = overlay(state)
	local function hold(object, holding) -- 2 equivalent calls inferred from this helper
		table.insert(
			scope,
			object:Connect(function(input)
				local userInputType = input.UserInputType

				if
					userInputType == Enum.UserInputType.MouseButton1
					or userInputType == Enum.UserInputType.Touch
					or keyCodeSet[input.KeyCode]
				then
					state.Holding = holding
				end
			end)
		)
	end
	hold(UserInputService.InputBegan, true) -- inferred equivalent call
	hold(UserInputService.InputEnded, false) -- inferred equivalent call
	state.Audio = IntroAudio.Start()
	state.Release = Stage.Take({
		HideUI = true,
		Keep = { overlay2 },
		HidePlayers = true,
		Step = function(dt)
			return step(state, dt)
		end,
	})
	return true
end

local function cancel(p, p2) -- 5 equivalent calls inferred from this helper
	if currentValue ~= p then
		return
	end
	currentValue = nil
	failure = p2
	if p2 then
		warn("[XmasIntro] Skipping arrival this join: " .. tostring(p2))
	end
	net:FireServer("XmasIntroPrepare", "Release")
	IntroAudio.Discard()
	if p.SkipSound then
		p.SkipSound:Destroy()
	end
	if p.Folder then
		p.Folder:Destroy()
	end
end

local function fetch(dict, contentIds, key)
	local text
	local success, result = pcall(function()
		ContentProvider:PreloadAsync(contentIds, function(a, b)
			if a ~= "" and b ~= Enum.AssetFetchStatus.Success then
				text = tostring(a) .. " " .. tostring(b)
			end
		end)
	end)
	if not success or text then
		cancel(dict, text or result)
	else
		dict[key] = true
	end
end

local function valid(p) -- 3 equivalent calls inferred from this helper
	return Schedule.IsActive() and (p.Replay or not seen()) -- inferred equivalent call
end
local function complete(data) -- 2 equivalent calls inferred from this helper
	return IntroAudio.Ready()
		and data.SkipSound.IsLoaded
		and SaintNickRig.Find() == data.Nick
		and data.Root.Parent == data.Nick
		and LobbyCutsceneView.ArrivalScene() ~= nil
end

local function present(data)
	PopupQueue.Enter(PopupQueue.Priority.Cutscene)
	local endTime = os.clock() + 2
	while currentValue == data and not done and os.clock() < endTime do
		task.wait()
	end
	if currentValue == data and done and player.LobbyIsClear() and valid(data) and complete(data) then -- inferred equivalent call
		start()
		currentValue = nil
	else
		cancel(data) -- inferred equivalent call

		PopupQueue.Leave()
	end
end

local function prepare(state)
	if not state.Replay then
		net:FireServer("XmasIntroPrepare")
	end
	local clone = table.clone(IntroAudio.Build())
	state.SkipSound = Sounds.Create("Skip")
	table.insert(clone, state.SkipSound)
	task.spawn(fetch, state, clone, "AudioLoaded")
	if currentValue ~= state then
		return
	end
	buildScene(state) -- inferred equivalent call
	task.spawn(fetch, state, { state.Folder }, "ModelsLoaded")

	while currentValue == state and not state.Ready do
		if not valid(state) then -- inferred equivalent call
			cancel(state) -- inferred equivalent call
			return
		end
		if os.clock() >= state.Deadline then
			local text = not state.Accepted and "server"
				or (not state.AudioLoaded or not IntroAudio.Ready() or not state.SkipSound.IsLoaded) and "audio"
				or not state.ModelsLoaded and "sleigh and rider"
				or not state.SceneryLoaded and "scenery"
				or "menu or scene changed"

			cancel(state, "preparation timed out waiting for " .. text)
			return
		end
		if state.Accepted and not state.Root then
			local nick = SaintNickRig.Find()
			local humanoidRootPart = nick and nick:FindFirstChild("HumanoidRootPart")
			local list = humanoidRootPart and LobbyCutsceneView.ArrivalScene()
			if list then
				state.Nick = nick
				state.Root = humanoidRootPart
				table.insert(list, nick)
				task.spawn(fetch, state, list, "SceneryLoaded")
			end
		end
		if player and state.AudioLoaded and state.ModelsLoaded and state.SceneryLoaded and complete(state) then -- inferred equivalent call
			state.Ready = true
			task.spawn(present, state)
			return
		end
		task.wait(0.2)
	end
end

local function begin(p) -- 1 equivalent call inferred from this helper
	failure = nil
	local v = { Deadline = os.clock() + 45, Replay = p, Accepted = p }
	currentValue = v
	task.spawn(function()
		local success, result = pcall(prepare, v)
		if not success then
			cancel(v, result)
		end
	end)
	if not p then
		task.spawn(function()
			while currentValue == v do
				task.wait(20)
				if currentValue == v then
					if not valid(v) then -- inferred equivalent call
						cancel(v) -- inferred equivalent call
						break
					end
					net:FireServer("XmasIntroPrepare")
				end
			end
		end)
	end
end

function IntroCutscene.Prepare(p): boolean
	v = p
	if not Schedule.IsActive() or seen() then -- inferred equivalent call
		return false
	end
	begin(false)
	return true
end

function IntroCutscene.Init(p)
	player = p
	v = nil
end

function IntroCutscene.Cancel()
	if currentValue then
		cancel(currentValue) -- inferred equivalent call
	end
end

function IntroCutscene.IsPreparing(): boolean
	return currentValue ~= nil and not currentValue.Ready
end

function IntroCutscene.IsReady(): boolean
	return currentValue ~= nil and currentValue.Ready == true
end

function IntroCutscene.AwaitReady()
	while IntroCutscene.IsPreparing() do
		task.wait()
	end
	return IntroCutscene.IsReady()
end

function IntroCutscene.Request()
	done = true
end

function IntroCutscene.OnPrepared(p)
	if type(p) ~= "table" or currentState then
		return
	end
	if p.Replay and p.Code == "Ok" and not currentValue then
		begin(true) -- inferred equivalent call
	elseif currentValue and not currentValue.Replay then
		if p.Code == "Ok" then
			currentValue.Accepted = true
		else
			cancel(currentValue) -- inferred equivalent call
		end
	end
end

net.OnClientEvent:Connect(function(kind, p)
	if kind == "XmasIntroPrepareResult" then
		IntroCutscene.OnPrepared(p)
	elseif kind == "XmasIntroSeenResult" then
		IntroCutscene.OnSeen(p)
	end
end)

function IntroCutscene.Snapshot()
	return {
		Playing = currentState ~= nil,
		Failure = failure,
		Time = currentState and currentState.Time,
		Ready = IntroCutscene.IsReady(),
		Preparing = IntroCutscene.IsPreparing(),
	}
end

return IntroCutscene