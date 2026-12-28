local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local common = ReplicatedStorage.common
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(common.ZS_Framework.UI.UIKit)
local Theme = require(common.ZS_Framework.UI.Theme)
local Parts = require(script.Parent.Parent.HalloweenEvent.Parts)
local Art = require(script.Parent.Art)
local IntroAudio = require(script.Parent.IntroAudio)
local RollBackdrop = require(script.Parent.RollBackdrop)
local PrizeModel = require(script.Parent.PrizeModel)
local SaintNickRig = require(script.Parent.SaintNickRig)
local Sounds = require(script.Parent.Sounds)
local Stage = require(script.Parent.Stage)
local RollTimeline = require(script.Parent.RollTimeline)
local Colors = require(script.Parent.Theme).Colors
local peek = Fusion.peek

local RollReveal = {}
local currentState

local cframe = CFrame.lookAt(Vector3.new(-159, 63.25, 90), Vector3.new(-182, 63.25, 88.36))

local function lerp(a, b, t) -- 1 equivalent call inferred from this helper
	return a + (b - a) * t
end

local function ease(t) -- 2 equivalent calls inferred from this helper
	return t * t * (3 - 2 * t)
end

local function reducedMotion() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return success and result
end

local function typing() -- 1 equivalent call inferred from this helper
	local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	return UserInputService:GetFocusedTextBox() ~= nil
		or chatInputBarConfiguration ~= nil and chatInputBarConfiguration.IsFocused
end

local function emitter(parent, texture, items) -- 2 equivalent calls inferred from this helper
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = texture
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
	effects2.Anchored, effects2.Transparency = true, 1
	effects2.CanCollide, effects2.CanTouch, effects2.CanQuery = false, false, false
	effects2.Size = Vector3.new(0.2, 0.2, 0.2)
	effects2.Parent = parent
	local attachment = Instance.new("Attachment")
	attachment.Parent = effects2
	local pointLight = Instance.new("PointLight")
	pointLight.Range = 16
	pointLight.Brightness = 0
	pointLight.Parent = effects2

	local attachment2 = Instance.new("Attachment")
	attachment2.Parent = effects2
	local pointLight2 = Instance.new("PointLight")
	pointLight2.Range = 11
	pointLight2.Brightness = 1.8
	pointLight2.Parent = attachment2
	return {
		Anchor = effects2,
		Light = pointLight,
		Key = attachment2,
		Snow = emitter(attachment, "rbxasset://textures/particles/smoke_main.dds", { -- inferred equivalent call
			Lifetime = NumberRange.new(0.4, 0.8),
			Speed = NumberRange.new(4, 8),
			SpreadAngle = Vector2.new(80, 80),
			Size = NumberSequence.new(0.5, 1.6),
			Transparency = NumberSequence.new(0.5, 1),
			Color = ColorSequence.new(Colors.Frost),
		}),
		Burst = emitter(attachment, "rbxasset://textures/particles/sparkles_main.dds", { -- inferred equivalent call
			Lifetime = NumberRange.new(0.6, 1.3),
			Speed = NumberRange.new(9, 17),
			SpreadAngle = Vector2.new(180, 180),
			Drag = 3,
			Acceleration = Vector3.new(0, -9, 0),
			LightEmission = 0.9,
			Size = NumberSequence.new(0.55, 0),
		}),
	}
end

local function overlay(player)
	local scope = player.Scope
	local touchEnabled = UserInputService.TouchEnabled
	local yOffset = if touchEnabled then 46 else 54
	local v = if touchEnabled then 15 else 18

	local function action(state) -- 2 equivalent calls inferred from this helper
		state.scope = scope
		state.Size = UDim2.fromOffset(state.Width, yOffset)
		state.Width = nil
		state.TextSize = v
		return UIKit.MenuAction(state)
	end
	local computed = scope:Computed(function(use)
		return use(player.Button).State == "Ready"
	end)
	local function priceText(name, layoutOrder, text)
		return Parts.Text(scope, {
			Name = name,
			LayoutOrder = layoutOrder,
			Text = text,
			TextSize = v,
			Size = UDim2.fromOffset(0, yOffset),
			AutomaticSize = Enum.AutomaticSize.X,
			TextColor3 = Colors.Snow,
		})
	end
	local function line(data)
		return scope:New("TextLabel")({
			Name = data.Name,
			LayoutOrder = data.Order,
			Size = UDim2.new(1, 0, 0, data.Height),
			BackgroundTransparency = 1,
			Font = Theme.Menu.Fonts.Title,
			Text = scope:Computed(function(use)
				return use(player.Label)[data.Name] or ""
			end),
			Visible = scope:Computed(function(use)
				return (use(player.Label)[data.Name] or "") ~= ""
			end),
			TextColor3 = scope:Computed(function(use)
				return use(player.Label)[data.Name .. "Color"] or Colors.Snow
			end),
			TextScaled = true,
			[scope.Children] = {
				scope:New("UITextSizeConstraint")({ MaxTextSize = data.Height }),
				scope:New("UIStroke")({ Color = Color3.new(), Thickness = 2 }),
			},
		})
	end

	player.TagLayout = scope:New("UIListLayout")({
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 2),
	})
	player.Tag = scope:New("Frame")({
		Name = "Tag",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = if touchEnabled then UDim2.fromOffset(340, 74) else UDim2.fromOffset(620, 104),
		BackgroundTransparency = 1,
		Visible = false,
		[scope.Children] = {
			player.TagLayout,
			line({ Name = "Name", Order = 1, Height = if touchEnabled then 30 else 42 }),
			line({ Name = "Odds", Order = 2, Height = if touchEnabled then 20 else 28 }),
			line({ Name = "Note", Order = 3, Height = if touchEnabled then 16 else 20 }),
		},
	})
	player.TagScreen = scope:New("ScreenGui")({
		Name = "XmasRollLabel",
		DisplayOrder = 39,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		Parent = player.PlayerGui,
		[scope.Children] = {
			player.Tag,
			scope:New("Frame")({
				Name = "Flash",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Colors.Snow,
				BackgroundTransparency = player.Flash,
				BorderSizePixel = 0,
				ZIndex = 0,
			}),
		},
	})
	scope:New("ScreenGui")({
		Name = "XmasRollReveal",
		DisplayOrder = 40,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player.PlayerGui,
		[scope.Children] = {
			scope:New("TextLabel")({
				Name = "Guarantee",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, (touchEnabled and -14 or -46) - yOffset - 10),
				Size = UDim2.new(1, -20, 0, if touchEnabled then 16 else 22),
				BackgroundTransparency = 1,
				Font = Theme.Menu.Fonts.Button,
				Text = player.Guarantee,
				TextColor3 = Colors.Snow,
				TextScaled = true,
				Visible = player.Done,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Color3.new(), Thickness = 1.5 }),
				},
			}),
			scope:New("Frame")({
				Name = "Actions",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, if touchEnabled then -14 else -46),
				Size = UDim2.new(1, 0, 0, yOffset + 4),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 14),
					}),
					action({ -- inferred equivalent call
						Name = "Skip",
						Text = "SKIP",
						Width = if touchEnabled then 130 else 170,
						Visible = scope:Computed(function(use)
							return not use(player.Done)
						end),
						OnClick = RollReveal.Skip,
					}),
					action({ -- inferred equivalent call
						Name = "Back",
						LayoutOrder = 1,
						Text = "BACK",
						Width = if touchEnabled then 130 else 170,
						Visible = player.Done,
						OnClick = RollReveal.Back,
					}),
					action({
						Name = "Again",
						LayoutOrder = 2,
						Width = if touchEnabled then 230 else 300,
						Visible = player.Done,
						Style = scope:Computed(function(use)
							return use(player.Button).State == "Ready" and "Positive" or "Neutral"
						end),
						Enabled = computed,
						Text = scope:Computed(function(use)
							return use(computed) and "" or use(player.Button).Text
						end),
						OnClick = player.OnAgain,

						Children = {
							scope:New("Frame")({
								Name = "Price",
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = 1,
								Visible = computed,
								ZIndex = Theme.ZIndex.Content,
								[scope.Children] = {
									scope:New("UIListLayout")({
										FillDirection = Enum.FillDirection.Horizontal,
										HorizontalAlignment = Enum.HorizontalAlignment.Center,
										VerticalAlignment = Enum.VerticalAlignment.Center,
										Padding = UDim.new(0, v / 3),
										SortOrder = Enum.SortOrder.LayoutOrder,
									}),
									priceText("Verb", 1, "ROLL AGAIN FOR"),
									Art.Snowflake(scope, {
										LayoutOrder = 2,
										Size = UDim2.fromOffset(v, v),
										Height = v,
									}),
									priceText("Cost", 3, tostring(player.Cost)),
								},
							}),
						},
					}),
				},
			}),
		},
	})
end

local function show(state, shown)
	if state.Shown == shown then
		return
	end
	if state.Shown then
		state.Shown.Built.Model.Parent = nil
	end
	state.Shown = shown
	if shown then
		shown.Built.Model.Parent = state.Folder
		state.Label:set({
			Name = string.upper(shown.Prize.Name),
			NameColor = shown.Prize.Color,
			Odds = shown.Prize.Odds,
			Note = shown.Note,
			NoteColor = Colors.ZText,
		})
	end
	state.Tag.Visible = shown ~= nil
end

local function placeTag(gui, cframe, position, p)
	local absoluteSize = gui.TagScreen.AbsoluteSize
	local localPoint = cframe:PointToObjectSpace(position)
	if absoluteSize.Y <= 0 or localPoint.Z > -0.1 then
		return
	end
	local ratio = absoluteSize.Y / (math.tan(math.rad(p / 2)) * 2 * -localPoint.Z)
	local tagAbsoluteSize = gui.Tag.AbsoluteSize
	gui.Tag.Position = UDim2.fromOffset(
		math.clamp(
			absoluteSize.X / 2 + localPoint.X * ratio,
			tagAbsoluteSize.X / 2,
			math.max(tagAbsoluteSize.X / 2, absoluteSize.X - tagAbsoluteSize.X / 2)
		),
		math.max(absoluteSize.Y / 2 - localPoint.Y * ratio, gui.TagLayout.AbsoluteContentSize.Y + 8)
	)
end

local function entryFor(state, p) -- 1 equivalent call inferred from this helper
	if p.Kind == "Haul" then
		return nil
	elseif p.Kind == "Burst" or p.Kind == "Hold" then
		return state.Final
	end
	local fillers = state.Fillers
	return fillers[p.Filler % #fillers + 1]
end

local function stopRising(p) -- 3 equivalent calls inferred from this helper
	if p.Rising then
		p.Rising:Stop()
		p.Rising = nil
	end
end

local function restoreMusic(data) -- 1 equivalent call inferred from this helper
	if data.RestoreMusic then
		data.RestoreMusic()
		data.RestoreMusic = nil
	end
end

local function cue(state, p)
	local cue2 = p.Kind .. (p.Index or "")
	if state.Cue == cue2 then
		return
	end
	state.Cue = cue2
	local kind = p.Kind
	if kind == "Throw" then
		Sounds.Play("Toss")
	elseif kind == "Settle" then
		Sounds.Play("Bounce")
	elseif kind == "Swap" then
		Sounds.Play("Tick", RollTimeline.Pitch(p.Index))
	elseif kind == "Pulse" then
		local index, pulses = p.Index, state.Timeline.Pulses
		local color = state.Glows[index]
		if index == 1 then
			state.Rising = Sounds.Rise(pulses >= 4 and "Riser" or "Swell", state.Timeline.PulseLength)
			if pulses >= 4 then
				state.RestoreMusic = IntroAudio.Duck(-16)
			end
		end
		Sounds.Play("Pulse", 1 + 0.12 * (index - 1))

		Sounds.Play("Tick", RollTimeline.Pitch(RollTimeline.Swaps) + 0.1 * index)
		state.Effects.Burst.Color = ColorSequence.new(color, Colors.Snow)
		state.Effects.Burst:Emit(6 + 6 * index)
		state.Effects.Light.Color = color
		state.Effects.Light.Brightness = 2 + index
		state.Backdrop:Pulse(color, 3 + 0.7 * index, 0.55)
	elseif kind == "Hush" then
		stopRising(state) -- inferred equivalent call
		state.Effects.Light.Brightness = 0
	elseif kind == "Burst" then
		local pulses = state.Timeline.Pulses
		stopRising(state) -- inferred equivalent call
		if pulses >= 4 then
			Sounds.Play("Boom")
			state.Glow = Sounds.Hold("Glow", 2.5)
		end
		state.Fanfare = Sounds.Play(pulses == RollTimeline.MaxPulses and "Legend" or pulses >= 4 and "Epic" or "Win")
		state.Effects.Burst.Color = ColorSequence.new(state.Prize.Color, Colors.Snow)
		state.Effects.Burst:Emit(24 * pulses)
		state.Effects.Light.Color = state.Prize.Color
		state.Effects.Light.Brightness = 3 + pulses
		state.Backdrop:Pulse(state.Prize.Color, 4 + 1.5 * pulses, 0.7)
		if pulses >= 5 then
			SaintNickRig.Play(state.Nick, "Greet")
		end
	elseif kind == "Hold" then
		state.Done:set(true)
	end
end

local function pose(state, p)
	local timeline = state.Timeline
	local v = timeline.Segments[1].Length - 0.05

	if state.Final or v > state.Time then
		state.Time += p
		if not state.Final then
			state.Time = math.min(state.Time, v)
		end
	end
	if state.Final and state.Skipped and state.Time < timeline.BurstAt then
		state.Time = timeline.BurstAt
	end
	local v2, t = timeline:At(state.Time)
	local kind = v2.Kind
	local root = state.Root
	local vector = (root * CFrame.new(Vector3.new(-3.6, 0, -7.6))).Position - Vector3.new(0, 3, 0)
	local vector_2 = vector + Vector3.new(0, 2.7, 0)
	show(state, entryFor(state, v2)) -- inferred equivalent call
	cue(state, v2)

	local position, degrees = vector_2, 0
	if kind == "Throw" then
		local product, sum = root * Vector3.new(0.3, 1.7, 1.2), vector + Vector3.new(0, 0.9, 0)
		local difference = sum - root.LookVector * 1.6
		if t < 0.72 then
			local alpha = t / 0.72
			position = product:Lerp(difference, alpha) + Vector3.new(0, 17.6 * alpha * (1 - alpha) * 0.6, 0)
		else
			local alpha = (t - 0.72) / 0.28
			if not state.Landed then
				state.Landed = true
				state.Effects.Snow:Emit(14)
				Sounds.Play("Bounce")
			end
			position = difference:Lerp(sum, alpha) + Vector3.new(0, 4.4 * alpha * (1 - alpha), 0)
		end
		degrees = (1 - t) * -540
	elseif kind == "Settle" then
		position = vector + Vector3.new(0, lerp(0.9, 2.7, ease(t)), 0) -- inferred equivalent call
	elseif kind == "Hold" then
		position = vector_2 + Vector3.new(0, math.sin((state.Time - timeline.Length) * 2) * 0.12, 0)
	end
	state.Effects.Anchor.Position = position
	state.Effects.Light.Brightness *= math.exp(-p * 2.2)

	local alpha = ease(math.clamp((state.Time - 0.35) / 1.25, 0, 1)) -- inferred equivalent call
	if state.Again or state.Skipped and state.Time >= timeline.BurstAt then
		alpha = 1
	end
	local product, product2, product3 = root * Vector3.new(-4.2, 1.7, 3.4), root * Vector3.new(-7, 2.4, -5), root * Vector3.new(-2.2, 0.6, -15.4)
	local position2 = product:Lerp(product2, alpha):Lerp(product2:Lerp(product3, alpha), alpha)
	local position3 = (root * CFrame.new(0, 1, 0)).Position
	local v3 = if kind == "Haul" then position3 else position
	if state.Again then
		v3 = if kind == "Haul" then position3:Lerp(vector_2, 0.5) else position:Lerp(vector_2, 0.5)
	end
	state.Focus = if state.Focus then state.Focus:Lerp(v3, 1 - math.exp(-p * 11)) else v3
	local shake = if state.Reduced then 0 else timeline:Shake(v2, t)
	if shake > 0 then
		position2 += Vector3.new(math.noise(state.Time * 24, 1), math.noise(state.Time * 24, 9), 0) * 0.3 * shake
	end

	local tension = timeline:Tension(v2, t)
	local pulses = timeline.Pulses
	local v4 = 58
	if pulses >= 4 and not state.Reduced then
		v4 -= 5 * tension
	end
	local v5 = if kind == "Haul" then 0 else 0.7 + 0.2 * tension * pulses / RollTimeline.MaxPulses
	local halfTension = 0
	if pulses >= 5 then
		if kind == "Pulse" then
			halfTension = 0.5 * tension
		elseif kind == "Burst" then
			halfTension = 1
		elseif kind == "Hold" then
			halfTension = 0.6
		else
			halfTension = 0
		end
	end
	state.Backdrop:Step(p, position2, position, vector.Y, v5, halfTension)
	if pulses >= 5 and not state.Reduced and kind == "Burst" then
		state.Flash:set(math.min(1, t * 1.4) * 0.5 + 0.5)
	elseif kind == "Hold" then
		state.Flash:set(1)
	end

	local cframe = CFrame.lookAt(position2, state.Focus)
	state.Effects.Key.WorldPosition = position + (position2 - position).Unit * 3 + Vector3.new(0, 1.6, 0)
	local shown = state.Shown
	if shown then
		local built = shown.Built
		local cframe2 = CFrame.lookAt(position, Vector3.new(position2.X, position.Y, position2.Z))
		local cframe3 = CFrame.Angles(math.rad(degrees), 0, 0)
		if kind == "Hold" and not state.Reduced then
			cframe3 = CFrame.Angles(0, math.sin((state.Time - timeline.Length) * 0.9) * math.rad(22), 0)
		elseif shake > 0 then
			cframe3 = CFrame.Angles(0, 0, math.rad(9) * shake * math.sin(state.Time * 46))
		end
		local v6 = timeline:Scale(v2, t)
		if v6 > 1 and (kind == "Pulse" or kind == "Hush" or kind == "Collapse") then
			local value = (6.6 / (2 * built.Top) - 1) / (RollTimeline.MaxScale - 1)
			v6 = 1 + (v6 - 1) * math.clamp(value, 0, 1)
		end
		built.Model:ScaleTo(math.max(0.02, built.Scale * v6))
		built.Model:PivotTo(cframe2 * cframe3 * built.Turn)
		local y = built.Top * math.max(0.6, v6) + 0.3
		placeTag(state, cframe, position + Vector3.new(0, y, 0), v4)
	end
	return cframe, v4
end

local function build(_, prize) -- 3 equivalent calls inferred from this helper
	return { Prize = prize, Built = PrizeModel.Build(prize) }
end

local function prepare(state)
	local fillers = {}
	local count = 0
	for _, fillerPrize in state.FillerPrizes do
		count += 1
		task.spawn(function()
			local filler = build(nil, fillerPrize) -- inferred equivalent call
			count -= 1
			if currentState == state and not state.Final and filler.Built.Kind ~= "Gift" then
				table.insert(fillers, filler)
			else
				filler.Built.Model:Destroy()
			end
		end)
	end
	local final
	task.spawn(function()
		final = build(nil, state.Prize) -- inferred equivalent call
	end)
	local endTime = os.clock() + 4
	while
		currentState == state
		and os.clock() < endTime
		and not (final and (count == 0 or state.Skipped or #fillers >= 3))
	do
		task.wait()
	end
	if currentState ~= state then
		return
	end
	if not final then
		final = {
			Prize = state.Prize,
			Built = PrizeModel.Build({ ZBucks = 0, Color = state.Prize.Color }),
		}
	end
	if #fillers == 0 then
		local mysteryGift = { ZBucks = 0, Color = Colors.Gold, Name = "Mystery Gift" }
		table.insert(fillers, build(nil, mysteryGift)) -- inferred equivalent call
	end
	final.Note = state.Note
	state.Fillers = fillers
	state.Final = final
end

local function clear(currentState)
	if currentState.Release then
		currentState.Release()
	end
	if currentState.StopRig then
		currentState.StopRig()
	end
	for _, connection in currentState.Connections or {} do
		connection:Disconnect()
	end
	for _, filler in currentState.Fillers or {} do
		filler.Built.Model:Destroy()
	end
	if currentState.Final then
		currentState.Final.Built.Model:Destroy()
	end
	stopRising(currentState) -- inferred equivalent call

	for _, v in { currentState.Glow or false, currentState.Fanfare or false } do
		if v then
			Sounds.Fade(v)
		end
	end
	restoreMusic(currentState) -- inferred equivalent call
	currentState.Backdrop:Destroy()
	currentState.Scope:doCleanup()
	currentState.Folder:Destroy()
end

function RollReveal.IsPlaying(): boolean
	return currentState ~= nil
end

function RollReveal.Skip()
	if currentState and not peek(currentState.Done) then
		currentState.Skipped = true
	end
end

function RollReveal.Stop()
	local previousState = currentState
	currentState = nil
	if not previousState then
		return nil
	end
	local prize = if peek(previousState.Done) then nil else previousState.Prize
	clear(previousState)
	return prize
end

function RollReveal.Back()
	local currentState2 = currentState
	if currentState2 and peek(currentState2.Done) then
		RollReveal.Stop()
		currentState2.OnBack()
	end
end

function RollReveal.Play(player)
	local again = currentState ~= nil
	RollReveal.Stop()
	local scope = Fusion.scoped(Fusion)
	local nick = SaintNickRig.Find()
	local humanoidRootPart = nick and nick:FindFirstChild("HumanoidRootPart")
	local xmasRollReveal = Instance.new("Folder")
	xmasRollReveal.Name = "XmasRollReveal"
	xmasRollReveal.Parent = Workspace:FindFirstChild("Ignore") or Workspace
	local reduced = reducedMotion() -- inferred equivalent call
	local state = {
		Scope = scope,
		Prize = player.Prize,
		Note = player.Note,
		FillerPrizes = player.Fillers,
		PlayerGui = player.PlayerGui,
		Button = player.Button,
		Guarantee = player.Guarantee,
		Cost = player.Cost,
		OnAgain = player.OnAgain,
		OnBack = player.OnBack,
		Again = again,
		Nick = nick,
		Root = if humanoidRootPart then humanoidRootPart.CFrame else cframe,
		Folder = xmasRollReveal,
		Effects = effects(xmasRollReveal),
		Label = scope:Value({}),
		Done = scope:Value(false),
		Flash = scope:Value(1),
		Reduced = reduced,
		Backdrop = RollBackdrop.new(xmasRollReveal, reduced),
		Timeline = RollTimeline.For(player.Pulses),
		Glows = player.Glows,
		Time = 0,
	}
	currentState = state
	overlay(state)
	state.StopRig = SaintNickRig.Play(nick, "Toss", function()
		return state.Time
	end)
	state.Connections = {
		UserInputService.InputBegan:Connect(function(input)
			if typing() then -- inferred equivalent call
				return
			end
			local keyCode = input.KeyCode
			if keyCode == Enum.KeyCode.Space or keyCode == Enum.KeyCode.ButtonA then
				if peek(state.Done) then
					if peek(state.Button).State == "Ready" then
						state.OnAgain()
					end
				else
					RollReveal.Skip()
				end
			elseif keyCode == Enum.KeyCode.ButtonB then
				if peek(state.Done) then
					RollReveal.Back()
				else
					RollReveal.Skip()
				end
			end
		end),
	}
	state.Release = Stage.Take({
		HidePlayers = true,
		Step = function(self)
			return pose(state, self)
		end,
	})
	task.spawn(prepare, state)
end

function RollReveal.Snapshot()
	local currentState2 = currentState
	if not currentState2 then
		return { Playing = false }
	end
	local result = currentState2.Timeline:At(currentState2.Time)
	return {
		Playing = true,
		Kind = result.Kind,
		Pulses = currentState2.Timeline.Pulses,
		Pulse = result.Kind == "Pulse" and result.Index or nil,
		Time = currentState2.Time,
		Done = peek(currentState2.Done),
		Shown = currentState2.Shown and currentState2.Shown.Prize.Key,
		Prize = currentState2.Prize.Key,
		Label = peek(currentState2.Label),
		Models = #currentState2.Folder:QueryDescendants("> Model"),
	}
end

return RollReveal