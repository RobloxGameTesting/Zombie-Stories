local Players = game:GetService("Players")

local UserInputService = game:GetService("UserInputService")

local GuiService = game:GetService("GuiService")

local RunService = game:GetService("RunService")

local TweenService = game:GetService("TweenService")

local userSettings = UserSettings()

local gameSettings = userSettings.GameSettings

local parentModule = require(script.Parent)

local DynamicThumbstick = {}

local flag = false

while not Players.LocalPlayer do
	Players.PlayerAdded:wait()
end

local LocalPlayer = Players.LocalPlayer

local v

local currentIsUserChoice = false

local gestureArea

local thumbstickStart

local thumbstickEnd

local imageLabels = {}

local inputObject

local dynamicThumbstickFrame

local fn

local touchMovedConnection

local touchEndedConnection

local v2

local renderSteppedConnection

local vector3 = Vector3.zero

local flag2 = true

local imageTransparencies = { 0.10999999999999999, 0.30000000000000004, 0.4, 0.5, 0.6, 0.7, 0.75 }

local len = #imageTransparencies

local flag3 = false

local flag4 = false

local lastTime

local startTime

local v3 = 0.3

local v4 = 0.5

local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local function isDynamicThumbstickEnabled() -- 1 equivalent call inferred from this helper
	return dynamicThumbstickFrame and dynamicThumbstickFrame.Visible
end

local function enableAutoJump(p) -- 3 equivalent calls inferred from this helper
	if p and isDynamicThumbstickEnabled() then -- inferred equivalent call
		local isUserChoice = p.AutoJumpEnabled == false
			and LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice

		currentIsUserChoice = isUserChoice

		p.AutoJumpEnabled = true
	end
end

local function onCharacterAdded(character)
	for _, tool in ipairs(LocalPlayer.Character:GetChildren()) do
		if tool:IsA("Tool") then
			v = tool
		end
	end

	character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			v = child
		elseif child:IsA("Humanoid") then
			enableAutoJump(child) -- inferred equivalent call
		end
	end)

	character.ChildRemoved:Connect(function(tool)
		if tool:IsA("Tool") and tool == v then
			v = nil
		end
	end)

	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		enableAutoJump(humanoid) -- inferred equivalent call
	end
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

if LocalPlayer.Character then
	onCharacterAdded(LocalPlayer.Character)
end

function DynamicThumbstick:Enable()
	if not dynamicThumbstickFrame then
		return
	end

	flag = true

	dynamicThumbstickFrame.Visible = true

	enableAutoJump(parentModule:GetHumanoid()) -- inferred equivalent call
end

function DynamicThumbstick:Disable()
	if not dynamicThumbstickFrame then
		return
	end

	flag = false

	if currentIsUserChoice then
		local humanoid = parentModule:GetHumanoid()

		if humanoid then
			humanoid.AutoJumpEnabled = false
		end
	end

	dynamicThumbstickFrame.Visible = false

	if fn then
		fn()
	end
end

function DynamicThumbstick:GetInputObject()
	return inputObject
end

function DynamicThumbstick.Create(_, parent)
	if dynamicThumbstickFrame then
		dynamicThumbstickFrame:Destroy()

		dynamicThumbstickFrame = nil

		if touchMovedConnection then
			touchMovedConnection:disconnect()

			touchMovedConnection = nil
		end

		if touchEndedConnection then
			touchEndedConnection:disconnect()

			touchEndedConnection = nil
		end

		if renderSteppedConnection then
			renderSteppedConnection:disconnect()

			renderSteppedConnection = nil
		end

		if v2 then
			v2:disconnect()

			v2 = nil
		end
	end

	local v = 45

	local v5 = 20

	local v6 = 10

	local v7 = v6 + 4

	local v8 = 2

	local v9 = 50

	local absoluteSize = parent.AbsoluteSize

	if math.min(absoluteSize.x, absoluteSize.y) > 500 then
		v *= 2

		v5 *= 2

		v6 *= 2

		v7 *= 2

		v8 *= 2

		v9 *= 2
	end

	local _ = Color3.fromRGB(255, 255, 255)

	local function layoutThumbstickFrame(flag)
		if flag then
			dynamicThumbstickFrame.Size = UDim2.new(1, 0, 0.4, 0)

			dynamicThumbstickFrame.Position = UDim2.new(0, 0, 0.6, 0)

			gestureArea.Size = UDim2.new(1, 0, 0.6, 0)
		else
			dynamicThumbstickFrame.Size = UDim2.new(0.4, 0, 2 / 3, 0)

			dynamicThumbstickFrame.Position = UDim2.new(0, 0, 1 / 3, 0)

			gestureArea.Size = UDim2.new(1, 0, 1, 0)
		end
		gestureArea.Position = UDim2.new(0, 0, 0, 0)
	end

	gestureArea = Instance.new("Frame")

	gestureArea.Name = "GestureArea"

	gestureArea.Active = false

	gestureArea.Visible = true

	gestureArea.BackgroundTransparency = 1

	gestureArea.BackgroundColor3 = Color3.fromRGB(0, 0, 0)

	dynamicThumbstickFrame = Instance.new("Frame")

	dynamicThumbstickFrame.Name = "DynamicThumbstickFrame"

	dynamicThumbstickFrame.Active = false

	dynamicThumbstickFrame.Visible = false

	dynamicThumbstickFrame.BackgroundTransparency = 1

	dynamicThumbstickFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)

	layoutThumbstickFrame()

	thumbstickStart = Instance.new("ImageLabel")

	thumbstickStart.Name = "ThumbstickStart"

	thumbstickStart.Visible = true

	thumbstickStart.BackgroundTransparency = 1

	thumbstickStart.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"

	thumbstickStart.ImageRectOffset = Vector2.new(1, 1)

	thumbstickStart.ImageRectSize = Vector2.new(144, 144)

	thumbstickStart.ImageColor3 = Color3.new(0, 0, 0)

	thumbstickStart.AnchorPoint = Vector2.new(0.5, 0.5)

	thumbstickStart.Position = UDim2.new(0, v5 * 3.3, 1, -v5 * 2.8)

	thumbstickStart.Size = UDim2.new(0, v5 * 3.7, 0, v5 * 3.7)

	thumbstickStart.ZIndex = 10

	thumbstickStart.Parent = dynamicThumbstickFrame

	thumbstickEnd = Instance.new("ImageLabel")

	thumbstickEnd.Name = "ThumbstickEnd"

	thumbstickEnd.Visible = true

	thumbstickEnd.BackgroundTransparency = 1

	thumbstickEnd.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"

	thumbstickEnd.ImageRectOffset = Vector2.new(1, 1)

	thumbstickEnd.ImageRectSize = Vector2.new(144, 144)

	thumbstickEnd.AnchorPoint = Vector2.new(0.5, 0.5)

	thumbstickEnd.Position = thumbstickStart.Position

	thumbstickEnd.Size = UDim2.new(0, v * 0.8, 0, v * 0.8)

	thumbstickEnd.ZIndex = 10

	thumbstickEnd.Parent = dynamicThumbstickFrame

	for i = 1, len do
		imageLabels[i] = Instance.new("ImageLabel")

		imageLabels[i].Name = "ThumbstickMiddle"

		imageLabels[i].Visible = false

		imageLabels[i].BackgroundTransparency = 1

		imageLabels[i].Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"

		imageLabels[i].ImageRectOffset = Vector2.new(1, 1)

		imageLabels[i].ImageRectSize = Vector2.new(144, 144)

		imageLabels[i].ImageTransparency = imageTransparencies[i]

		imageLabels[i].AnchorPoint = Vector2.new(0.5, 0.5)

		imageLabels[i].ZIndex = 9

		imageLabels[i].Parent = dynamicThumbstickFrame
	end

	local viewportSizeChangedConnection

	local function onCurrentCameraChanged()
		if viewportSizeChangedConnection then
			viewportSizeChangedConnection:Disconnect()

			viewportSizeChangedConnection = nil
		end

		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			local function onViewportSizeChanged() -- 1 equivalent call inferred from this helper
				local viewportSize = currentCamera.ViewportSize

				layoutThumbstickFrame(viewportSize.X < viewportSize.Y)
			end

			viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize")
				:Connect(onViewportSizeChanged)
			onViewportSizeChanged() -- inferred equivalent call
		end
	end

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(onCurrentCameraChanged)

	if workspace.CurrentCamera then
		onCurrentCameraChanged()
	end

	inputObject = nil

	local now

	local position

	local tween, tween2
	local tweens = {}

	local function fadeThumbstick(flag)
		if not flag and inputObject then
			return
		end

		if flag2 then return end

		if tween then
			tween:Cancel()
		end

		if tween2 then
			tween2:Cancel()
		end

		for i = 1, #imageLabels do
			if tweens[i] then
				tweens[i]:Cancel()
			end
		end

		if flag then
			tween = TweenService:Create(thumbstickStart, tweenInfo, { ImageTransparency = 0 })

			tween:Play()

			tween2 = TweenService:Create(thumbstickEnd, tweenInfo, { ImageTransparency = 0.2 })

			tween2:Play()

			for i = 1, #imageLabels do
				tweens[i] = TweenService:Create(imageLabels[i], tweenInfo, {
					ImageTransparency = imageTransparencies[i],
				})

				tweens[i]:Play()
			end
		else
			tween = TweenService:Create(thumbstickStart, tweenInfo, { ImageTransparency = 1 })

			tween:Play()

			tween2 = TweenService:Create(thumbstickEnd, tweenInfo, { ImageTransparency = 1 })

			tween2:Play()

			for i = 1, #imageLabels do
				tweens[i] = TweenService:Create(imageLabels[i], tweenInfo, { ImageTransparency = 1 })

				tweens[i]:Play()
			end
		end
	end

	local function fadeThumbstickFrame(p, p2)
		v3 = p * 0.5

		v4 = p2

		lastTime = tick()
	end

	local function doMove(vector2)
		parentModule:AddToPlayerMovement(-vector3)

		vector3 = vector2

		local magnitude = vector3.magnitude

		if v8 > magnitude then
			vector3 = Vector3.new()
		else
			vector3 = vector3.unit * (1 - math.max(0, (v9 - vector3.magnitude) / v9))

			vector3 = Vector3.new(vector3.x, 0, vector3.y)
		end

		parentModule:AddToPlayerMovement(vector3)
	end

	local function layoutMiddleImages(p, vector)
		local sum = v / 2 + v6

		local difference = vector - p

		local difference2 = difference.magnitude - v5 / 2 - v6

		local unit = difference.unit

		local product = v7 * len

		local v10 = v7

		if difference2 > product then
			v10 = difference2 / len
		end

		for i = 1, len do
			local imageLabel = imageLabels[i]

			local sum2 = sum + v10 * (i - 2)

			local sum3 = sum + v10 * (i - 1)

			if sum2 < difference2 then
				local vector_2 = vector - unit * sum3

				local remaining = math.clamp(1 - (sum3 - difference2) / v10, 0, 1)

				imageLabel.Visible = true

				imageLabel.Position = UDim2.new(0, vector_2.X, 0, vector_2.Y)

				imageLabel.Size = UDim2.new(0, v6 * remaining, 0, v6 * remaining)
			else
				imageLabel.Visible = false
			end
		end
	end

	local function moveStick(position2)
		local difference = Vector2.new(position.X, position.Y) - dynamicThumbstickFrame.AbsolutePosition

		local vector = Vector2.new(position2.X, position2.Y) - dynamicThumbstickFrame.AbsolutePosition

		local difference2 = vector - difference

		local magnitude = difference2.magnitude

		local x = dynamicThumbstickFrame.AbsoluteSize.X

		magnitude = math.min(magnitude, x)

		local _ = difference2 * magnitude

		thumbstickEnd.Position = UDim2.new(0, vector.X, 0, vector.Y)

		layoutMiddleImages(difference, vector)
	end

	dynamicThumbstickFrame.InputBegan:connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch or input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end

		if inputObject then
			return
		end

		if flag2 then
			flag2 = false

			local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0)

			TweenService:Create(thumbstickStart, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()

			TweenService:Create(thumbstickEnd, tweenInfo, {
				Size = UDim2.new(0, v, 0, v),
				ImageColor3 = Color3.new(0, 0, 0),
			}):Play()
		end

		inputObject = input

		now = tick()

		position = input.Position

		local vector2 = Vector2.new(
			input.Position.X - dynamicThumbstickFrame.AbsolutePosition.X,
			input.Position.Y - dynamicThumbstickFrame.AbsolutePosition.Y
		)

		thumbstickStart.Visible = true

		thumbstickStart.Position = UDim2.new(0, vector2.X, 0, vector2.Y)

		thumbstickEnd.Visible = true

		thumbstickEnd.Position = thumbstickStart.Position

		fadeThumbstick(true)

		moveStick(input.Position)

		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

		local v10 = false

		if playerGui then
			if
				playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeLeft
				or playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeRight
			then
				v10 = flag4

				flag4 = true
			elseif playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.Portrait then
				v10 = flag3

				flag3 = true
			end
		end

		if not v10 then
			v3 = 0.3

			v4 = 0.5

			lastTime = tick()
		end
	end)

	touchMovedConnection = UserInputService.TouchMoved:connect(function(p, _)
		if p == inputObject then
			local vector2 = Vector2.new(p.Position.x - position.x, p.Position.y - position.y)

			if math.abs(vector2.x) > 0 or math.abs(vector2.y) > 0 then
				doMove(vector2)

				moveStick(p.Position)
			end
		end
	end)

	fn = function(p)
		if p then
			local _ = Vector2.new(p.Position.x - position.x, p.Position.y - position.y)
		end

		inputObject = nil

		fadeThumbstick(false)

		parentModule:AddToPlayerMovement(-vector3)

		vector3 = Vector3.zero
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
		if lastTime ~= nil then
			local elapsed = tick() - lastTime

			local duration = v3 * 2 * v4

			dynamicThumbstickFrame.BackgroundTransparency = 1 - math.min(elapsed / duration, 1) * 0.35

			if elapsed > duration then
				startTime = tick()

				lastTime = nil
			end
		elseif startTime ~= nil then
			local elapsed = tick() - startTime

			local duration = v3 * 2 - v3 * 2 * v4

			dynamicThumbstickFrame.BackgroundTransparency = math.min(elapsed / duration, 1) * 0.35 + 0.65

			if elapsed > duration then
				startTime = nil
			end
		end
	end)

	touchEndedConnection = UserInputService.TouchEnded:connect(function(otherPart, _)
		if otherPart == inputObject then
			fn(otherPart)
		end
	end)

	GuiService.MenuOpened:connect(function()
		if inputObject then
			fn(nil)
		end
	end)

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	while not playerGui do
		LocalPlayer.ChildAdded:wait()

		playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end

	local changedConnection

	local isLandscapeLeft = playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeLeft
		or playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeRight

	local function longShowBackground() -- 3 equivalent calls inferred from this helper
		v3 = 2.5

		v4 = 0.05

		lastTime = tick()
	end

	changedConnection = playerGui.Changed:connect(function(kind)
		if
			kind == "CurrentScreenOrientation"
			and (
				isLandscapeLeft and playerGui.CurrentScreenOrientation == Enum.ScreenOrientation.Portrait
				or not isLandscapeLeft and playerGui.CurrentScreenOrientation ~= Enum.ScreenOrientation.Portrait
			)
		then
			changedConnection:disconnect()
			longShowBackground() -- inferred equivalent call

			if isLandscapeLeft then
				flag3 = true
			else
				flag4 = true
			end
		end
	end)

	gestureArea.Parent = parent.Parent

	dynamicThumbstickFrame.Parent = parent

	task.defer(function()
		if game:IsLoaded() then
			longShowBackground() -- inferred equivalent call
		else
			game.Loaded:wait()
			longShowBackground() -- inferred equivalent call
		end
	end)
end

return DynamicThumbstick