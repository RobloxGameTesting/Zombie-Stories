local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local success, result = pcall(function()
	return game:GetService("TextService")
end)
if not success then
	result = nil
end

local LocalPlayer = Players.LocalPlayer

local CandyCounterModel = require(script:WaitForChild("CandyCounterModel"))

local Icon = CandyCounterModel.Icon

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.075, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(CandyCounterModel.Landing.PunchTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(CandyCounterModel.Landing.RingTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo5 = TweenInfo.new(CandyCounterModel.Landing.FlashTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo6 = TweenInfo.new(CandyCounterModel.Landing.PlusFade, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local CandyCounter = {}
CandyCounter.IsShowing = false
CandyCounter.OnCountTick = nil

local done = false
local result2
local sizesFor
local lastValue = false
local floor = 0
local currentNumberValue
local v = 0
local lastValue2
local currentOtherPlayers
local lastHealthUIFrame

local state = { InFlight = 0, Floor = nil, Token = 0, Plus = nil, PlusAt = nil, PlusToken = 0 }

local function rgb(list): Color3 -- 12 equivalent calls inferred from this helper
	return Color3.fromRGB(list[1], list[2], list[3])
end

local function udim(list): UDim2 -- 3 equivalent calls inferred from this helper
	return UDim2.new(list[1], list[2], list[3], list[4])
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

local function strokedLabel(name, font, textSize, textColor, layoutOrder)
	return make("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, sizesFor.Height),
		Font = font,
		TextSize = textSize,
		TextColor3 = textColor,
		TextStrokeColor3 = Color3.new(0, 0, 0),
		TextStrokeTransparency = 0,
		RichText = false,
		Text = "",
		LayoutOrder = layoutOrder,
	})
end

local result3, lastKeys
local inFlights = {}
local function allHudKeys()
	if not result3 then
		local success, result = pcall(function()
			local ZS_Shared = game:GetService("ReplicatedStorage").common.ZS_Shared
			return require(ZS_Shared.EventHud).ResolveAll(require(ZS_Shared.EventData))
		end)
		if success and type(result) == "table" and #result > 0 then
			result3 = result
		else
			result3 = {
				{
					EventId = "HALLOWEEN2026",
					Active = "HW26CandyActive",
					RunTotal = "HW26RunCandy",
					DropToday = "HW26DropToday",
					DropCap = "HW26DropCap",
					Bonus = "HW26CandyBonus",
					Drop = "HW26CandyDrop",
				},
			}
		end
		lastKeys = result3[1]
	end
	return result3
end

local function hudKeys() -- 13 equivalent calls inferred from this helper
	allHudKeys()
	return lastKeys
end

local function keysFor(eventId) -- 2 equivalent calls inferred from this helper
	for _, v in allHudKeys() do
		if v.EventId == eventId then
			return v
		end
	end
	return nil
end

local function iconFor(p) -- 3 equivalent calls inferred from this helper
	if p and p.Hud and p.Hud.Glyph then
		return "rbxassetid://0"
	end
	return p and p.Icon or Icon
end

local function attr(attributeName) -- 12 equivalent calls inferred from this helper
	return if attributeName then LocalPlayer:GetAttribute(attributeName) else nil
end

local function isActive(): boolean -- 1 equivalent call inferred from this helper
	for _, v in allHudKeys() do
		if attr(v.Active) == true then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function buildLockGlyph(glyph)
	local color = rgb(CandyCounterModel.Colors.Muted) -- inferred equivalent call
	local thickness = math.max(1, math.floor(glyph * 0.11 + 0.5))
	return make("Frame", {
		Name = "Lock",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(glyph, glyph),
		LayoutOrder = 2,
		Visible = false,
	}, {
		make("Frame", {
			Name = "ShackleClip",
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 0.44),
		}, {
			make("Frame", {
				Name = "Shackle",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.34, 0.25),
				Size = UDim2.new(0.32, 0, 1.6, 0),
			}, {
				make("UICorner", { CornerRadius = UDim.new(1, 0) }),
				make("UIStroke", { Color = color, Thickness = thickness }),
			}),
		}),
		make("Frame", {
			Name = "Body",
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.19, 0.44),
			Size = UDim2.fromScale(0.62, 0.44),
		}, {
			make("UICorner", { CornerRadius = UDim.new(0, math.max(1, math.floor(glyph * 0.09))) }),
			make("UIStroke", { Color = color, Thickness = thickness }),
		}),
	})
end

local function buildIcon()
	local icon = iconFor(hudKeys()) -- inferred equivalent call

	local icon2 = make("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, sizesFor.IconX, 0.5, 0),
		Size = UDim2.fromOffset(sizesFor.Icon, sizesFor.Icon),
		Image = if icon ~= "rbxassetid://0" then icon else "",
		LayoutOrder = 1,
	})

	local hud = hudKeys().Hud or {} -- inferred equivalent call
	make("TextLabel", {
		Name = "Fallback",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		Text = hud.Glyph or "🍬",
		TextColor3 = rgb(hud.Glow or CandyCounterModel.Colors.Candy), -- inferred equivalent call
		Visible = icon == "rbxassetid://0",
		Parent = icon2,
	})

	make("UIScale", { Name = "Punch", Scale = 1, Parent = icon2 })
	local landingFor = CandyCounterModel.LandingFor(sizesFor.Icon)
	make("Frame", {
		Name = "Ring",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(landingFor.RingFrom, landingFor.RingFrom),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = icon2,
	}, {
		make("UICorner", { CornerRadius = UDim.new(1, 0) }),
		make("UIStroke", {
			Color = rgb(hud.Glow or CandyCounterModel.Colors.Gold), -- inferred equivalent call
			Thickness = landingFor.RingThickness,
			Transparency = 0,
		}),
	})
	return icon2
end

local function build()
	local screenGui = make("ScreenGui", {
		Name = "CandyHud",
		IgnoreGuiInset = false,
		ResetOnSpawn = false,
		DisplayOrder = 1,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	})

	local row = make("Frame", {
		Name = "Row",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, sizesFor.Height),
		Position = udim(CandyCounterModel.SoloPosition(lastValue, nil, sizesFor.SoloGap)), -- inferred equivalent call
		Parent = screenGui,
	}, {
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, sizesFor.Gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local scale = make("UIScale", { Scale = 1 })
	local counter = make("Frame", {
		Name = "Counter",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(sizesFor.Width, sizesFor.Height),
		LayoutOrder = 1,
		Parent = row,
	}, { scale })

	local icon = buildIcon()
	icon.Parent = counter

	local count = strokedLabel("Count", Enum.Font.GothamBlack, sizesFor.Text, Color3.new(1, 1, 1), 3)
	count.AutomaticSize = Enum.AutomaticSize.None
	count.TextXAlignment = Enum.TextXAlignment.Left
	count.TextYAlignment = Enum.TextYAlignment.Center
	make("UIScale", { Name = "TextScale", Scale = 1, Parent = count })
	count.Position = UDim2.fromOffset(sizesFor.CountX, 0)
	count.Size = UDim2.fromOffset(sizesFor.CountWidth, sizesFor.Height)
	count.Parent = counter

	local lockGlyph = buildLockGlyph(sizesFor.Glyph)
	lockGlyph.Parent = row

	local capReached = strokedLabel(
		"CapReached",
		Enum.Font.GothamBlack,
		sizesFor.Bonus,
		rgb(CandyCounterModel.Colors.Muted), -- inferred equivalent call
		3
	)
	capReached.Text = CandyCounterModel.CapReachedText
	capReached.Visible = false
	capReached.Parent = row

	local bonus = strokedLabel("Bonus", Enum.Font.GothamBlack, sizesFor.Bonus, rgb(CandyCounterModel.Colors.Purple), 4) -- inferred equivalent call
	bonus.Visible = false
	bonus.Parent = row

	local plus = strokedLabel("Plus", Enum.Font.GothamBlack, sizesFor.Plus, rgb(CandyCounterModel.Colors.Positive), 5) -- inferred equivalent call
	plus.Visible = false
	plus.Parent = row

	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	return {
		ScreenGui = screenGui,
		Row = row,
		Counter = counter,
		Scale = scale,
		Icon = icon,
		Count = count,
		Lock = lockGlyph,
		CapReached = capReached,
		Bonus = bonus,
		Plus = plus,
	}
end

local function counterInput()
	local attr2 = attr(hudKeys().RunTotal) -- inferred equivalent call
	local capText = CandyCounterModel.CapText(
		attr(hudKeys().DropToday), -- inferred equivalent call
		attr(hudKeys().DropCap), -- inferred equivalent call
		attr2,
		attr(hudKeys().RunCap) -- inferred equivalent call
	)
	return {
		Loaded = type(attr2) == "number",
		Total = if type(attr2) == "number" then attr2 else 0,
		Locked = capText ~= nil,
		CapText = capText,
		Bonus = attr(hudKeys().Bonus), -- inferred equivalent call
	}
end

local applySizes, updatePlacement, fn

local function measureEm(text)
	if result then
		local success, result4 = pcall(function()
			return result:GetTextSize(
				text,
				CandyCounterModel.MaxTextSize,
				Enum.Font.GothamBlack,
				Vector2.new(100_000, 100_000)
			)
		end)
		if success and result4 and result4.X > 0 then
			return result4.X / CandyCounterModel.MaxTextSize
		end
	end
	return CandyCounterModel.EmWidth(text)
end

local function measureCount(text, p)
	return measureEm(text) * p
end

local function setCountText(countText)
	v = countText
	local text = CandyCounterModel.FormatCount(countText, sizesFor and sizesFor.Compact)

	local attr2 = attr(hudKeys().RunCap) -- inferred equivalent call
	if type(attr2) == "number" and attr2 > 0 then
		text ..= " / " .. CandyCounterModel.FormatCount(attr2, sizesFor and sizesFor.Compact)
	end
	local em = measureEm(text)

	local v2 = if fn then fn() else nil
	sizesFor = CandyCounterModel.SizesFor(v2, lastValue, text, em)
	result2.Row.Size = UDim2.fromOffset(0, sizesFor.Height)
	result2.Row.UIListLayout.Padding = UDim.new(0, sizesFor.Gap)
	result2.Counter.Size = UDim2.fromOffset(sizesFor.Width, sizesFor.Height)
	result2.Icon.Position = UDim2.new(0, sizesFor.IconX, 0.5, 0)
	result2.Icon.Size = UDim2.fromOffset(sizesFor.Icon, sizesFor.Icon)
	local landingFor = CandyCounterModel.LandingFor(sizesFor.Icon)
	if not result2.Icon.Ring.Visible then
		result2.Icon.Ring.Size = UDim2.fromOffset(landingFor.RingFrom, landingFor.RingFrom)
	end
	result2.Icon.Ring.UIStroke.Thickness = landingFor.RingThickness
	result2.Count.Text = text
	result2.Count.Position = UDim2.fromOffset(sizesFor.CountX, 0)

	local textSize, scale = CandyCounterModel.TextScaleFor(sizesFor.Text)
	result2.Count.TextSize = textSize
	result2.Count.TextScale.Scale = scale

	result2.Count.Size = UDim2.fromOffset(sizesFor.CountWidth / scale, sizesFor.Height / scale)
end

local function render()
	if not result2 then
		return
	end
	local counterInput2 = counterInput()
	local state = CandyCounterModel.SelectState(counterInput2)
	local stateStyle = CandyCounterModel.StateStyle(state)
	local isLoading = state == "Loading"

	result2.Count.Visible = true
	result2.Icon.ImageTransparency = stateStyle.IconTransparency
	local fallback = result2.Icon:FindFirstChild("Fallback")
	if fallback then
		fallback.TextTransparency = stateStyle.IconTransparency
	end
	result2.Count.TextColor3 = rgb(stateStyle.Color) -- inferred equivalent call
	if currentNumberValue == nil then
		setCountText(floor)
	end
	result2.Lock.Visible = not isLoading and counterInput2.Locked
	result2.CapReached.Visible = result2.Lock.Visible
	if counterInput2.CapText then
		result2.CapReached.Text = counterInput2.CapText
	end
	local bonus = counterInput2.Bonus
	result2.Bonus.Visible = not isLoading and type(bonus) == "number" and bonus > 0
	if result2.Bonus.Visible then
		result2.Bonus.Text = CandyCounterModel.BonusText(bonus)
	end
end

local function applyVisibility() -- 4 equivalent calls inferred from this helper
	if result2 then
		result2.ScreenGui.Enabled = CandyCounter.IsShowing and isActive() -- inferred equivalent call
	end
end

local function watchRing(healthUIFrame)
	if healthUIFrame == lastHealthUIFrame then
		return
	end
	lastHealthUIFrame = healthUIFrame
	healthUIFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if lastHealthUIFrame == healthUIFrame then
			applySizes()
		end
	end)
	healthUIFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		if lastHealthUIFrame == healthUIFrame then
			updatePlacement(false)
		end
	end)

	applySizes()
end

local function findRing()
	if lastHealthUIFrame and lastHealthUIFrame.Parent then
		return lastHealthUIFrame
	end
	local parent = result2 and result2.ScreenGui.Parent
	local healthUI = parent and parent:FindFirstChild("HealthUI")
	local healthUIFrame = healthUI and healthUI:FindFirstChild("Frame")
	if healthUIFrame and healthUIFrame:IsA("GuiObject") then
		watchRing(healthUIFrame)
		return healthUIFrame
	end
	return nil
end

local function targetPosition()
	if currentOtherPlayers and currentOtherPlayers.Parent and currentOtherPlayers.Visible then
		return udim(CandyCounterModel.SquadPosition(lastValue)), false -- inferred equivalent call
	end
	local ring = findRing()
	local dy, visibleRing
	if ring and ring.AbsoluteSize.Y > 0 then
		dy = ring.AbsolutePosition.Y - result2.ScreenGui.AbsolutePosition.Y

		visibleRing = CandyCounterModel.VisibleRing(
			ring.AbsolutePosition.X - result2.ScreenGui.AbsolutePosition.X,
			ring.AbsoluteSize.X
		)
	end
	return udim(CandyCounterModel.SoloPosition(lastValue, dy, sizesFor.SoloGap, visibleRing)), true -- inferred equivalent call
end

function updatePlacement(flag)
	if not result2 then
		return
	end
	local position, v = targetPosition()
	if flag and lastValue2 ~= nil and v ~= lastValue2 then
		TweenService:Create(result2.Row, tweenInfo, { Position = position }):Play()
	else
		result2.Row.Position = position
	end
	lastValue2 = v
end

fn = function()
	local ring = findRing()
	if ring and ring.AbsoluteSize.X > 0 then
		return ring.AbsoluteSize.X
	end

	local success, result = pcall(function()
		return result2.ScreenGui.AbsoluteSize
	end)
	return if success and result then 0.15 * result.Y else 0
end

function applySizes()
	if not result2 then
		return
	end

	setCountText(v)
	result2.Bonus.Size = UDim2.fromOffset(0, sizesFor.Height)
	result2.Bonus.TextSize = sizesFor.Bonus
	result2.Plus.Size = UDim2.fromOffset(0, sizesFor.Height)
	result2.Plus.TextSize = sizesFor.Plus
	result2.CapReached.Size = UDim2.fromOffset(0, sizesFor.Height)
	result2.CapReached.TextSize = sizesFor.Bonus
	result2.Lock.Size = UDim2.fromOffset(sizesFor.Glyph, sizesFor.Glyph)
	local thickness = math.max(1, math.floor(sizesFor.Glyph * 0.11 + 0.5))
	result2.Lock.ShackleClip.Shackle.UIStroke.Thickness = thickness
	result2.Lock.Body.UIStroke.Thickness = thickness
	result2.Lock.Body.UICorner.CornerRadius = UDim.new(0, math.max(1, math.floor(sizesFor.Glyph * 0.09)))
	updatePlacement(false)
end

local function updateDevice()
	local isPhone = CandyCounterModel.IsPhone(UserInputService.TouchEnabled, UserInputService.KeyboardEnabled)
	if isPhone == lastValue then
		return
	end
	lastValue = isPhone
	applySizes()
end

local function watchSquadList() -- 1 equivalent call inferred from this helper
	task.spawn(function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local healthUI = playerGui:WaitForChild("HealthUI", 10)
		local healthUIFrame = healthUI and healthUI:WaitForChild("Frame", 10)
		if healthUIFrame and healthUIFrame:IsA("GuiObject") then
			watchRing(healthUIFrame)
			applySizes()
		end
		local otherPlayers = healthUI and healthUI:WaitForChild("OtherPlayers", 10)
		if not otherPlayers then
			return
		end
		currentOtherPlayers = otherPlayers
		otherPlayers:GetPropertyChangedSignal("Visible"):Connect(function()
			updatePlacement(true)
		end)
		updatePlacement(false)
	end)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applySizes)
	end
end

local function pulse()
	local tween = TweenService:Create(result2.Scale, tweenInfo2, { Scale = 1.08 })
	tween.Completed:Once(function()
		TweenService:Create(result2.Scale, tweenInfo2, { Scale = 1 }):Play()
	end)
	tween:Play()
end

local function onRunCandyChanged()
	local value = attr(hudKeys().RunTotal) -- inferred equivalent call
	if type(value) ~= "number" then
		render()
		return
	end
	value = CandyCounterModel.DisplayTotal(value, state.InFlight, state.Floor)
	local previousFloor = floor
	floor = value
	if value > previousFloor then
		if currentNumberValue then
			currentNumberValue:Destroy()
		end
		local numberValue = Instance.new("NumberValue")
		numberValue.Value = previousFloor
		currentNumberValue = numberValue
		local currentFloor = previousFloor
		numberValue.Changed:Connect(function(x)
			if currentNumberValue == numberValue then
				local countText = math.floor(x + 0.5)
				setCountText(countText)
				if currentFloor < countText then
					currentFloor = countText
					if CandyCounter.OnCountTick then
						CandyCounter.OnCountTick()
					end
				end
			end
		end)
		local tweenInfo = TweenInfo.new(CandyCounterModel.CountDuration(value - previousFloor), Enum.EasingStyle.Linear)
		local tween = TweenService:Create(numberValue, tweenInfo, { Value = value })
		tween.Completed:Once(function()
			if currentNumberValue == numberValue then
				currentNumberValue = nil
				numberValue:Destroy()
				render()
			end
		end)
		tween:Play()
		pulse()
	elseif currentNumberValue then
		currentNumberValue:Destroy()
		currentNumberValue = nil
	end

	render()
end

local function clearInFlight() -- 2 equivalent calls inferred from this helper
	state.InFlight = 0
	state.Floor = nil
end

local function armInFlightTimeout() -- 3 equivalent calls inferred from this helper
	state.Token += 1
	local token = state.Token
	task.delay(CandyCounterModel.Landing.InFlightTimeout, function()
		if state.Token == token and state.InFlight > 0 then
			clearInFlight() -- inferred equivalent call
			onRunCandyChanged()
		end
	end)
end

local function showPlus(value)
	local now = os.clock()
	state.Plus = CandyCounterModel.AccumulatePlus(state.Plus, state.PlusAt, now, value)
	state.PlusAt = now
	state.PlusToken += 1
	local plusToken = state.PlusToken
	result2.Plus.Text = CandyCounterModel.PlusText(state.Plus)
	result2.Plus.TextTransparency = 0
	result2.Plus.TextStrokeTransparency = 0
	result2.Plus.Visible = true
	task.delay(CandyCounterModel.Landing.PlusWindow, function()
		if state.PlusToken ~= plusToken then
			return
		end
		local tween = TweenService:Create(result2.Plus, tweenInfo6, {
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		})
		tween.Completed:Once(function()
			if state.PlusToken == plusToken then
				result2.Plus.Visible = false
				state.Plus = nil
			end
		end)
		tween:Play()
	end)
end

local function landingEffect()
	local icon = result2.Icon
	if lastValue then
		local fallback = icon:FindFirstChild("Fallback")
		icon.ImageColor3 = rgb(CandyCounterModel.Colors.Flash) -- inferred equivalent call
		TweenService:Create(icon, tweenInfo5, { ImageColor3 = Color3.new(1, 1, 1) }):Play()
		if fallback then
			fallback.TextColor3 = rgb(CandyCounterModel.Colors.Flash) -- inferred equivalent call

			TweenService:Create(fallback, tweenInfo5, {
				TextColor3 = rgb((hudKeys().Hud or {}).Glow or CandyCounterModel.Colors.Candy), -- inferred equivalent call
			}):Play()
		end
		return
	end
	icon.Punch.Scale = CandyCounterModel.Landing.PunchScale
	TweenService:Create(icon.Punch, tweenInfo3, { Scale = 1 }):Play()
	local ring = icon.Ring
	local landingFor = CandyCounterModel.LandingFor(sizesFor.Icon)
	ring.Size = UDim2.fromOffset(landingFor.RingFrom, landingFor.RingFrom)
	ring.UIStroke.Thickness = landingFor.RingThickness
	ring.UIStroke.Transparency = 0
	ring.Visible = true
	TweenService:Create(ring, tweenInfo4, { Size = UDim2.fromOffset(landingFor.RingTo, landingFor.RingTo) }):Play()
	local tween = TweenService:Create(ring.UIStroke, tweenInfo4, { Transparency = 1 })
	tween.Completed:Once(function()
		ring.Visible = false
	end)
	tween:Play()
end

function CandyCounter.ExpectFlight(value, eventId)
	if type(value) ~= "number" or value <= 0 then
		return
	end
	if eventId and eventId ~= hudKeys().EventId then -- inferred equivalent call
		inFlights[eventId] = (inFlights[eventId] or 0) + value
		return
	end
	if state.InFlight <= 0 then
		state.Floor = floor
	end
	state.InFlight += value
	armInFlightTimeout() -- inferred equivalent call
end

function CandyCounter.Land(value, p)
	if type(value) ~= "number" or value <= 0 then
		return
	end
	state.InFlight = math.max(0, state.InFlight - value)
	if state.InFlight <= 0 then
		clearInFlight() -- inferred equivalent call
	else
		armInFlightTimeout() -- inferred equivalent call
	end

	if not result2 then
		return
	end

	if state.Floor then
		state.Floor += value
	end
	onRunCandyChanged()
	if not p or not p.Quiet then
		landingEffect()
		showPlus(value)
	end
end

CandyCounter.HudKeys = hudKeys
CandyCounter.AllHudKeys = allHudKeys

function CandyCounter.IconFor(eventId)
	return iconFor(keysFor(eventId)) -- inferred equivalent call
end

function CandyCounter.IsCounting(): boolean
	return currentNumberValue ~= nil
end

function CandyCounter.ShowEvent(eventId)
	local keys = keysFor(eventId) -- inferred equivalent call
	if not keys or keys == lastKeys then
		return
	end
	if state.InFlight > 0 then
		inFlights[lastKeys.EventId] = (inFlights[lastKeys.EventId] or 0) + state.InFlight
	end
	lastKeys = keys
	state.InFlight = inFlights[eventId] or 0
	inFlights[eventId] = nil
	state.Floor = nil
	state.Token += 1
	state.Plus = nil
	state.PlusToken += 1
	if currentNumberValue then
		currentNumberValue:Destroy()
		currentNumberValue = nil
	end
	floor = CandyCounterModel.DisplayTotal(attr(lastKeys.RunTotal), state.InFlight, nil) -- inferred equivalent call
	if state.InFlight > 0 then
		state.Floor = floor
		armInFlightTimeout() -- inferred equivalent call
	end
	if not result2 then
		return
	end
	local icon = iconFor(lastKeys) -- inferred equivalent call
	result2.Icon.Image = if icon ~= "rbxassetid://0" then icon else ""
	local hud = lastKeys.Hud or {}
	result2.Icon.Fallback.Visible = icon == "rbxassetid://0"
	result2.Icon.Fallback.Text = hud.Glyph or "🍬"
	result2.Icon.Fallback.TextColor3 = rgb(hud.Glow or CandyCounterModel.Colors.Candy) -- inferred equivalent call
	result2.Icon.Ring.UIStroke.Color = rgb(hud.Glow or CandyCounterModel.Colors.Gold) -- inferred equivalent call
	result2.Plus.Visible = false
	setCountText(floor)
	render()
	applyVisibility() -- inferred equivalent call
end

local function pickActive()
	if attr(lastKeys.Active) == true or state.InFlight > 0 then -- inferred equivalent call
		return
	end
	for _, v in allHudKeys() do
		if attr(v.Active) == true then -- inferred equivalent call
			CandyCounter.ShowEvent(v.EventId)
			return
		end
	end
end

function CandyCounter.GetIconCenter()
	if not result2 or not result2.ScreenGui.Enabled then
		return nil, nil
	end
	local icon = result2.Icon
	return icon.AbsolutePosition + icon.AbsoluteSize / 2, sizesFor.Icon
end

local function initialize()
	if done then
		return
	end
	done = true
	hudKeys() -- inferred equivalent call

	lastValue = CandyCounterModel.IsPhone(UserInputService.TouchEnabled, UserInputService.KeyboardEnabled)
	sizesFor = CandyCounterModel.SizesFor(nil, lastValue)
	result2 = build()
	floor = attr(hudKeys().RunTotal) or 0 -- inferred equivalent call
	v = floor

	UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(updateDevice)
	UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(updateDevice)
	applySizes()

	for _, v2 in allHudKeys() do
		LocalPlayer:GetAttributeChangedSignal(v2.RunTotal):Connect(function()
			if v2 == lastKeys then
				onRunCandyChanged()
			end
		end)
		for _, attributeName in { v2.DropToday, v2.DropCap, v2.Bonus } do
			LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
				if v2 == lastKeys then
					render()
				end
			end)
		end
		if v2.RunCap then
			LocalPlayer:GetAttributeChangedSignal(v2.RunCap):Connect(function()
				if v2 == lastKeys and result2 then
					setCountText(v)
					render()
				end
			end)
		end
		LocalPlayer:GetAttributeChangedSignal(v2.Active):Connect(function()
			pickActive()
			applyVisibility() -- inferred equivalent call
		end)
	end
	pickActive()
	watchSquadList() -- inferred equivalent call

	updatePlacement(false)
	render()
end

function CandyCounter.Show(_)
	CandyCounter.IsShowing = true
	initialize()
	applyVisibility() -- inferred equivalent call
end

function CandyCounter.Hide(_)
	CandyCounter.IsShowing = false
	applyVisibility() -- inferred equivalent call
end

return CandyCounter