local ContextActionService = game:GetService("ContextActionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local BindUtil = require("@game/ReplicatedStorage/common/BindUtil")
local StruggleConfig = require("@game/ReplicatedStorage/common/ZS_Shared/Data/StruggleConfig")
local Theme = require("@game/ReplicatedStorage/common/ZS_Framework/UI/Theme")

local StruggleMinigame = {}
StruggleMinigame.__index = StruggleMinigame

local vector2 = Vector2.new(0.018, 0.06)
local colors = {
	Color3.fromRGB(122, 74, 40),
	Color3.fromRGB(196, 120, 52),
	Color3.fromRGB(240, 222, 190),
	Color3.fromRGB(176, 52, 40),
}

local color = Color3.fromRGB(255, 214, 102)
local color2 = Color3.fromRGB(255, 73, 73)
local color3 = Color3.fromRGB(255, 214, 102)
local color4 = Color3.fromRGB(255, 73, 73)
local color5 = Color3.fromRGB(240, 240, 240)
local color6 = Color3.fromRGB(255, 214, 102)

local list = {
	Enum.KeyCode.Thumbstick1,
	Enum.KeyCode.ButtonA,
	Enum.KeyCode.ButtonB,
	Enum.KeyCode.ButtonX,
	Enum.KeyCode.ButtonY,
}

local random = Random.new()

local function isGamepad(): boolean -- 2 equivalent calls inferred from this helper
	return BindUtil.getInputMethod() == "Gamepad"
end

local function addCorner(parent, cornerRadius: UDim) -- 7 equivalent calls inferred from this helper
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = cornerRadius
	uiCorner.Parent = parent
end

local function cellCenter(item: number): Vector2
	local remainder = (item - 1) % 3
	local v = (item - 1) // 3
	local number = random:NextNumber(-0.08, 0.08)
	local number2 = random:NextNumber(-0.08, 0.08)

	return Vector2.new(
		0.08 + 0.84 * (remainder + 0.5 + number) / 3,
		0.08 + 0.84 * (v + 0.5 + number2) / 2
	)
end

local function playGobble() -- 1 equivalent call inferred from this helper
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://188831155"
	sound.Volume = 0.6
	sound.PlaybackSpeed = random:NextNumber(0.9, 1.15)
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 3)
end

function StruggleMinigame.new(p: number, onFilled)
	local self = setmetatable({}, StruggleMinigame)
	self._hitValue = 1 / p
	self._onFilled = onFilled
	self._bar = 0
	self._shownBar = 0
	self._turkeys = {}
	self._nextSpawn = os.clock() + StruggleConfig.FirstSpawnDelay
	self._shakeUntil = 0
	self._filled = false
	self._cursor = Vector2.new(0.5, 0.5)
	self._stick = Vector2.zero
	self:_build()

	self._connection = RunService.RenderStepped:Connect(function(dt: number)
		self:_update(dt)
	end)
	ContextActionService:BindActionAtPriority(
		"StruggleMinigame",
		function(_, userInputState, input)
			if input.KeyCode == Enum.KeyCode.Thumbstick1 then
				local v
				if userInputState == Enum.UserInputState.End then
					v = Vector2.zero
				else
					v = Vector2.new(input.Position.X, -input.Position.Y)
				end
				self._stick = if v.Magnitude < 0.2 then Vector2.zero else v
			elseif input.KeyCode == Enum.KeyCode.ButtonA and userInputState == Enum.UserInputState.Begin then
				self:_gamepadPress()
			end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.ContextActionPriority.High.Value + 100,
		table.unpack(list)
	)
	return self
end

function StruggleMinigame:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._connection:Disconnect()
	ContextActionService:UnbindAction("StruggleMinigame")
	for _, turkey in self._turkeys do
		turkey.Connection:Disconnect()
	end
	self._gui:Destroy()
end

function StruggleMinigame:_build()
	local struggleMinigame = Instance.new("ScreenGui")
	struggleMinigame.Name = "StruggleMinigame"
	struggleMinigame.ResetOnSpawn = false
	struggleMinigame.IgnoreGuiInset = true
	struggleMinigame.DisplayOrder = 50
	self._gui = struggleMinigame

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.55, 0.55)
	frame.BackgroundColor3 = Theme.Colors.MainBackground
	frame.BackgroundTransparency = 0.35
	frame.Parent = struggleMinigame
	addCorner(frame, UDim.new(0, Theme.Radius.Medium)) -- inferred equivalent call
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Color = Theme.Menu.Border
	uiStroke.Thickness = 3
	uiStroke.Parent = frame
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1.5
	uiAspectRatioConstraint.Parent = frame
	self._root = frame

	local frame2 = Instance.new("Frame")
	frame2.Size = UDim2.fromScale(1, 1)
	frame2.BackgroundTransparency = 1
	frame2.ClipsDescendants = true
	frame2.ZIndex = 6
	frame2.Parent = frame
	self._featherLayer = frame2

	local frame3 = Instance.new("Frame")
	frame3.AnchorPoint = Vector2.new(0.5, 0)
	frame3.Position = UDim2.fromScale(0.5, 1.05)
	frame3.Size = UDim2.fromScale(0.9, 0.07)
	frame3.BackgroundColor3 = Theme.Colors.MainBackground
	frame3.BackgroundTransparency = 0.3
	frame3.Parent = frame
	addCorner(frame3, UDim.new(1, 0)) -- inferred equivalent call
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 2
	uiStroke2.Color = Color3.new(0, 0, 0)
	uiStroke2.Transparency = 0.4
	uiStroke2.Parent = frame3
	self._barHolder = frame3

	local frame4 = Instance.new("Frame")
	frame4.Size = UDim2.fromScale(0, 1)
	frame4.BackgroundColor3 = color3
	frame4.Parent = frame3
	addCorner(frame4, UDim.new(1, 0)) -- inferred equivalent call
	self._barFill = frame4

	local textLabel = Instance.new("TextLabel")
	textLabel.AnchorPoint = Vector2.new(0.5, 1)
	textLabel.Position = UDim2.fromScale(0.5, -0.03)
	textLabel.Size = UDim2.fromScale(1, 0.12)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Theme.Fonts.Title
	textLabel.Text = "STRUGGLE"
	textLabel.TextScaled = true
	textLabel.TextColor3 = Theme.Colors.TextPrimary
	textLabel.TextStrokeTransparency = 0.4
	textLabel.Parent = frame

	local frame5 = Instance.new("Frame")
	frame5.AnchorPoint = Vector2.new(0.5, 0.5)
	frame5.Size = UDim2.fromScale(0.06, 0.09)
	frame5.BackgroundTransparency = 1
	frame5.ZIndex = 10
	frame5.Parent = frame
	addCorner(frame5, UDim.new(1, 0)) -- inferred equivalent call
	local uiStroke3 = Instance.new("UIStroke")
	uiStroke3.Thickness = 3
	uiStroke3.Color = color5
	uiStroke3.Parent = frame5
	local frame6 = Instance.new("Frame")
	frame6.AnchorPoint = Vector2.new(0.5, 0.5)
	frame6.Position = UDim2.fromScale(0.5, 0.5)
	frame6.Size = UDim2.fromScale(0.2, 0.2)
	frame6.BackgroundColor3 = color5
	frame6.ZIndex = 10
	frame6.Parent = frame5
	addCorner(frame6, UDim.new(1, 0)) -- inferred equivalent call
	self._cursorFrame = frame5
	self._cursorStroke = uiStroke3
	self._cursorDot = frame6

	struggleMinigame.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

function StruggleMinigame:_spawnTurkey(now: number)
	local list = {}
	for i = 1, 6 do
		if not self._turkeys[i] then
			table.insert(list, i)
		end
	end
	if #list == 0 then
		return
	end
	local item = list[random:NextInteger(1, #list)]
	local center = cellCenter(item)
	local v = if BindUtil.getInputMethod() == "Touch" then 0.75 else 0.62

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(center.X, center.Y)
	frame.Size = UDim2.fromScale(v / 3, v / 2)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 2
	frame.Parent = self._root
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0
	uiScale.Parent = frame

	local imageButton = Instance.new("ImageButton")
	imageButton.AnchorPoint = Vector2.new(0.5, 0.5)
	imageButton.Position = UDim2.fromScale(0.5, 0.5)
	imageButton.Size = UDim2.fromScale(1, 1)
	imageButton.BackgroundTransparency = 1
	imageButton.Image = "rbxassetid://95984262256654"
	imageButton.ScaleType = Enum.ScaleType.Fit
	imageButton.AutoButtonColor = false
	imageButton.ZIndex = 3
	imageButton.Parent = frame

	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Position = UDim2.fromScale(0.5, 0.5)
	frame2.Size = UDim2.fromScale(1.45, 1.45)
	frame2.BackgroundTransparency = 1
	frame2.ZIndex = 4
	frame2.Parent = frame
	addCorner(frame2, UDim.new(1, 0)) -- inferred equivalent call
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 4
	uiStroke.Color = color
	uiStroke.Parent = frame2

	TweenService:Create(
		uiScale,
		TweenInfo.new(StruggleConfig.PopInTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = 1 }
	):Play()
	local lifetime = if isGamepad() then StruggleConfig.GamepadLifetime else StruggleConfig.Lifetime -- inferred equivalent call
	local timerStart = now + StruggleConfig.PopInTime
	self._turkeys[item] = {
		Center = center,
		TimerStart = timerStart,
		Lifetime = lifetime,
		ExpireAt = timerStart + lifetime,
		Holder = frame,
		Scale = uiScale,
		Image = imageButton,
		Ring = frame2,
		RingStroke = uiStroke,
		Connection = imageButton.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			then
				self:_hit(item)
			end
		end),
	}
end

function StruggleMinigame:_takeTurkey(key: number)
	local turkey = self._turkeys[key]
	if not turkey then
		return nil
	end
	self._turkeys[key] = nil
	turkey.Connection:Disconnect()
	turkey.Ring:Destroy()
	turkey.Image.Interactable = false
	turkey.Holder.ZIndex = 1
	return turkey
end

function StruggleMinigame:_feathers(center: Vector2)
	for _ = 1, 7 do
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(center.X, center.Y)
		frame.Size = UDim2.fromScale(vector2.X, vector2.Y)
		frame.Rotation = random:NextNumber(0, 360)
		frame.BackgroundColor3 = colors[random:NextInteger(1, #colors)]
		frame.ZIndex = 6
		frame.Parent = self._featherLayer
		addCorner(frame, UDim.new(1, 0)) -- inferred equivalent call

		local angle = random:NextNumber(0, 2 * math.pi)
		local v = 0.14 * random:NextNumber(0.6, 1)
		local vector2_2 = Vector2.new(math.cos(angle) * v / 1.5, math.sin(angle) * v)

		local tween = TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(center.X + vector2_2.X, center.Y + vector2_2.Y),
			Rotation = frame.Rotation + random:NextNumber(-180, 180),
			BackgroundTransparency = 1,
		})
		tween.Completed:Once(function()
			frame:Destroy()
		end)
		tween:Play()
	end
end

function StruggleMinigame:_hit(key: number)
	if self._filled or self._destroyed or not self._turkeys[key] then
		return
	end
	self._bar = math.min(self._bar + self._hitValue, 1)
	playGobble() -- inferred equivalent call
	self:_burst(key)
end

function StruggleMinigame:_burst(p: number)
	local turkey = self:_takeTurkey(p)
	if not turkey then
		return
	end
	self:_feathers(turkey.Center)

	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	turkey.Image.Rotation = 0
	TweenService:Create(turkey.Image, tweenInfo, { ImageTransparency = 1 }):Play()
	local tween = TweenService:Create(turkey.Scale, tweenInfo, { Scale = 1.3 })
	tween.Completed:Once(function()
		turkey.Holder:Destroy()
	end)
	tween:Play()
end

function StruggleMinigame:_expire(p: number)
	local turkey = self:_takeTurkey(p)
	if not turkey then
		return
	end
	self._bar = math.max(self._bar - self._hitValue * StruggleConfig.ExpirePenalty, 0)
	self._shakeUntil = os.clock() + 0.25
	self._barFill.BackgroundColor3 = color4
	TweenService:Create(self._barFill, TweenInfo.new(0.25), { BackgroundColor3 = color3 }):Play()

	local tween = TweenService:Create(
		turkey.Scale,
		TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Scale = 0 }
	)
	tween.Completed:Once(function()
		turkey.Holder:Destroy()
	end)
	tween:Play()
end

function StruggleMinigame:_turkeyUnderCursor()
	local position = self._root.AbsolutePosition + self._root.AbsoluteSize * self._cursor
	local foundKey
	local minDistance = math.huge
	for k, turkey in self._turkeys do
		local image = turkey.Image
		local position2 = image.AbsolutePosition + image.AbsoluteSize / 2
		local distance = (position - position2).Magnitude
		if distance <= image.AbsoluteSize.X / 2 * 1.15 and distance < minDistance then
			foundKey = k
			minDistance = distance
		end
	end
	return foundKey
end

function StruggleMinigame:_gamepadPress()
	local foundKey = self:_turkeyUnderCursor()
	if foundKey then
		self:_hit(foundKey)
	end
end

function StruggleMinigame:_update(dt: number)
	local now = os.clock()
	local gamepad = isGamepad() -- inferred equivalent call
	if not self._filled then
		local count = 0
		for _ in self._turkeys do
			count += 1
		end

		if now >= self._nextSpawn and count < StruggleConfig.MaxTurkeys then
			self:_spawnTurkey(now)
			self._nextSpawn = now + random:NextNumber(StruggleConfig.SpawnIntervalMin, StruggleConfig.SpawnIntervalMax)
		end

		for k, turkey in self._turkeys do
			if now >= turkey.ExpireAt then
				self:_expire(k)
			else
				local alpha = math.clamp((now - turkey.TimerStart) / turkey.Lifetime, 0, 1)
				local v = alpha * -0.5 + 1.45
				turkey.Ring.Size = UDim2.fromScale(v, v)
				turkey.RingStroke.Color = color:Lerp(color2, alpha)
				local timeLeft = turkey.ExpireAt - now
				turkey.Image.Rotation = if timeLeft < 0.3 then math.sin(now * 45) * 14 else 0
			end
		end

		if self._bar >= 1 then
			self._filled = true
			for k in self._turkeys do
				self:_burst(k)
			end
			local success, result = pcall(self._onFilled)
			if not success then
				warn("[StruggleMinigame] " .. tostring(result))
			end
		end
	end

	self._cursorFrame.Visible = gamepad and not self._filled
	if gamepad then
		local vector = self._stick * 1.6 * dt
		self._cursor = Vector2.new(
			math.clamp(self._cursor.X + vector.X / 1.5, 0, 1),
			math.clamp(self._cursor.Y + vector.Y, 0, 1)
		)
		self._cursorFrame.Position = UDim2.fromScale(self._cursor.X, self._cursor.Y)
		local color7 = if self:_turkeyUnderCursor() then color6 else color5
		self._cursorStroke.Color = color7
		self._cursorDot.BackgroundColor3 = color7
	end

	self._shownBar += (self._bar - self._shownBar) * math.clamp(dt * 14, 0, 1)
	self._barFill.Size = UDim2.fromScale(self._shownBar, 1)

	local udim
	if now < self._shakeUntil then
		udim = UDim2.fromOffset(math.random(-8, 8), math.random(-8, 8))
	else
		udim = UDim2.new()
	end
	self._barHolder.Position = UDim2.fromScale(0.5, 1.05) + udim
end

return StruggleMinigame