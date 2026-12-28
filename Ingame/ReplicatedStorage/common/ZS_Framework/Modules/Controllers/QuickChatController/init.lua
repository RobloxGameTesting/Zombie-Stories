local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local ContextActionService = game:GetService("ContextActionService")

local QuickChatUI = script.QuickChatUI
QuickChatUI.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local CurrentCamera = workspace.CurrentCamera
local net = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

local controllers = game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers

local Frame = QuickChatUI:WaitForChild("Frame")
Frame.Visible = false
local Buttons = Frame:WaitForChild("Buttons")
local Icons = Frame:WaitForChild("Icons")
local Circlerotatepart = Frame:WaitForChild("Circlerotatepart")
local buttonSelected = Frame:WaitForChild("buttonSelected")

local RBXSystem = TextChatService:WaitForChild("TextChannels")
	:WaitForChild("RBXSystem")

local lastButton
local icon
local closestPart
local v = 0
local v2 = false

local QuickChatConfig = require(game.ReplicatedStorage.common:WaitForChild("QuickChatConfig"))
local InputLabel = require(game.ReplicatedStorage.common:WaitForChild("InputLabel"))
local WeaponController = require(controllers:WaitForChild("WeaponController"))
local LocalPlayerController = require(controllers:WaitForChild("LocalPlayerController"))
local CameraController = require(controllers.CameraController)
local GlitchVisuals = require(game.ReplicatedStorage.common.StatusCore.Visuals.GlitchVisuals)

local SupplyHighlight = require(script.SupplyHighlight)

local Info = Frame:FindFirstChild("Info")
local imageLabel = Info and Info:FindFirstChildWhichIsA("ImageLabel")
if imageLabel then
	local quickChat = InputLabel.new("QuickChat", 3)
	quickChat.UIObject.SizeConstraint = Enum.SizeConstraint.RelativeYY
	quickChat.UIObject.Size = imageLabel.Size
	quickChat.UIObject.Position = imageLabel.Position
	quickChat.UIObject.Parent = Info
	imageLabel:Destroy()
end

local QuickChatController = {}

QuickChatController.Connections = {}
QuickChatController.Activated = false
QuickChatController.Cooldown = false

function QuickChatController.IsDisabled(): boolean
	return false
end

local function color3ToHex(color): string
	local clamped = math.clamp(math.floor(color.R * 255 + 0.5), 0, 255)
	local clamped2 = math.clamp(math.floor(color.G * 255 + 0.5), 0, 255)
	local clamped3 = math.clamp(math.floor(color.B * 255 + 0.5), 0, 255)
	return string.format("#%02X%02X%02X", clamped, clamped2, clamped3)
end

local function showMarker(image: string, vector3: Vector3?, instance, vector3_2: Vector3, p: number)
	local screenMarkerClone = script.ScreenMarker:Clone()
	screenMarkerClone.Parent = game.Players.LocalPlayer.PlayerGui

	local v = (vector3 or instance.Position + Vector3.new(0, 5, 0)) + vector3_2

	local currentCamera = workspace.CurrentCamera

	local frame = screenMarkerClone:WaitForChild("Frame")
	local onScreenPos = frame:WaitForChild("OnScreenPos")
	local offScreenPos = frame:WaitForChild("OffScreenPos")

	local tween = TweenService:Create(
		onScreenPos.UIScale,
		TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Scale = 0.9 }
	)
	tween:Play()
	local uiScaleTween = TweenService:Create(
		offScreenPos.UIScale,
		TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Scale = 0.9 }
	)
	uiScaleTween:Play()

	local alert = onScreenPos.Alert
	local imageLabel = onScreenPos.ImageLabel

	imageLabel.Image = image
	local v3 = 1

	local function Dot(lookVector, p) -- 1 equivalent call inferred from this helper
		return lookVector.X * p.X + lookVector.Y * p.Y + lookVector.Z * p.Z
	end

	local function WorldToScreenPointProjected(worldPoint): (Vector3, boolean) -- 1 equivalent call inferred from this helper
		local lookVector = currentCamera.CFrame.lookVector
		local difference = worldPoint - currentCamera.CFrame.p
		local dot = Dot(lookVector, difference) -- inferred equivalent call
		if dot <= 0 then
			local v = lookVector * dot * 1.01
			worldPoint = currentCamera.CFrame.p + (difference - v)
		end
		return currentCamera:WorldToScreenPoint(worldPoint)
	end

	local function ScreenPointEdgeClamp(vector2, y)
		local vector2_2 = Vector2.new(screenMarkerClone.AbsoluteSize.X / 2, screenMarkerClone.AbsoluteSize.Y / 2)
		local direction = (vector2 - vector2_2).Unit
		local v = math.atan2(direction.X, direction.Y)
		local v4 = math.abs((vector2_2.Y - y) / math.cos(v))
		local v5 = math.abs((vector2_2.X - y) / math.cos(v + math.pi / 2))
		local min = math.min(v4, v5)
		local v6 = -math.deg(v)
		return vector2_2 + direction * min, v6
	end

	local endTime = tick() + p
	local renderStepped = false
	local renderSteppedConnection

	renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function(_)
		if tick() > endTime then
			if not renderStepped then
				renderStepped = true
				if onScreenPos.Parent and offScreenPos.Parent then
					local tween = TweenService:Create(
						onScreenPos.UIScale,
						TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
						{ Scale = 0 }
					)
					tween:Play()
					local uiScaleTween = TweenService:Create(
						offScreenPos.UIScale,
						TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
						{ Scale = 0 }
					)
					uiScaleTween:Play()
				end
			elseif
				not onScreenPos
				or renderStepped and onScreenPos and onScreenPos.Parent and onScreenPos.UIScale.Scale < 0.01
			then
				renderSteppedConnection:Disconnect()
				screenMarkerClone:Destroy()
			end
		end
		if v3 == 1 and alert.ImageTransparency == 1 then
			local tween = TweenService:Create(
				alert,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ ImageTransparency = 0 }
			)
			tween:Play()
			local imageLabelTween = TweenService:Create(
				imageLabel,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ ImageTransparency = 1 }
			)
			imageLabelTween:Play()
			v3 = 2
		elseif v3 == 2 and alert.ImageTransparency == 0 then
			local tween = TweenService:Create(
				alert,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ ImageTransparency = 1 }
			)
			tween:Play()
			local imageLabelTween = TweenService:Create(
				imageLabel,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ ImageTransparency = 0 }
			)
			imageLabelTween:Play()
			v3 = 1
		end
		local worldToScreenPointProjected, v4 = WorldToScreenPointProjected(v) -- inferred equivalent call
		if not v4 and alert.Parent and imageLabel.Parent then
			onScreenPos.Visible = false
			offScreenPos.Visible = true
			local screenPointEdgeClamp = ScreenPointEdgeClamp(
				Vector2.new(worldToScreenPointProjected.X, worldToScreenPointProjected.Y),
				30
			)
			local xOffset = screenPointEdgeClamp.X - offScreenPos.Size.X.Offset / 2
			local yOffset = screenPointEdgeClamp.Y - offScreenPos.Size.Y.Offset / 2
			offScreenPos.Position = UDim2.new(0.25, xOffset, 0.25, yOffset)
			alert.Parent = offScreenPos
			imageLabel.Parent = offScreenPos
		elseif alert.Parent and imageLabel.Parent then
			alert.Parent = onScreenPos
			imageLabel.Parent = onScreenPos
			onScreenPos.Visible = true
			offScreenPos.Visible = false
			local xOffset = worldToScreenPointProjected.X - onScreenPos.Size.X.Offset / 2
			local yOffset = worldToScreenPointProjected.Y - onScreenPos.Size.Y.Offset / 2
			onScreenPos.Position = UDim2.new(0.25, xOffset, 0.25, yOffset)
		end
		if not onScreenPos or not onScreenPos.Parent or not vector3 and instance and not instance.Parent then
			renderSteppedConnection:Disconnect()
			screenMarkerClone:Destroy()
		elseif not vector3 and instance.Parent then
			v = instance.Position + Vector3.new(0, 4, 0) + vector3_2
		end
	end)
	return screenMarkerClone
end

function QuickChatController.Init()
	net.OnClientEvent:Connect(function(kind, player, key, value, p)
		if kind == "Quickchat" then
			local guiObject = Icons:FindFirstChild(tostring(key))
			if not player or not guiObject or type(value) ~= "string" then return end
			if typeof(p) ~= "Vector3" then
				p = nil
			end

			local vector3 = Vector3.zero
			if player ~= game.Players.LocalPlayer and GlitchVisuals.isScrambling() then
				value = GlitchVisuals.scramble(value)
				local guiObjects = {}
				for _, guiObject2 in Icons:GetChildren() do
					if guiObject2:IsA("ImageLabel") or guiObject2:IsA("ImageButton") then
						table.insert(guiObjects, guiObject2)
					end
				end
				if #guiObjects > 0 then guiObject = guiObjects[math.random(#guiObjects)] end

				vector3 = Vector3.new(40, 6, 40)
					* Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1)
			end

			local text = string.format(
				'<font face="SourceSansBold" size="11" color="%s">%s says: %s</font>',
				color3ToHex(Color3.new(0, 0.97647, 0.521568)),
				player.Name,
				value
			)
			RBXSystem:DisplaySystemMessage(text, "systemMessage")

			local beepclearClone = script.beepclear:Clone()
			beepclearClone.Parent = workspace
			beepclearClone:Play()
			game.Debris:AddItem(beepclearClone, 5)

			local supplyTag = QuickChatConfig.SupplyTags[key]
			if supplyTag and player == game.Players.LocalPlayer then
				local supplyHighlightDuration = QuickChatConfig.SupplyHighlightDuration
				SupplyHighlight.Show(supplyTag, supplyHighlightDuration, function(vector3: Vector3)
					return showMarker(guiObject.Image, vector3, nil, Vector3.zero, supplyHighlightDuration)
				end)
			end

			local character = player.Character

			if not character then return end
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if not humanoidRootPart then return end
			if player == game.Players.LocalPlayer and key ~= QuickChatConfig.PingId then return end
			showMarker(guiObject.Image, p, humanoidRootPart, vector3, 8)
		end
	end)
end

local function canBeOpen() -- 2 equivalent calls inferred from this helper
	return CameraController.Enabled and not LocalPlayerController.States.IsDead
end

local function closeWheel()
	if not QuickChatController.Activated then return end
	QuickChatController.Activated = false
	Frame.Visible = false
	ContextActionService:UnbindAction("QuickChatWheel")
	CameraController:SetLookInputLocked("QuickChat", false)
	CameraController:SetMouseLockPosition("QuickChat", false)
	for _, connection in QuickChatController.Connections do
		connection:Disconnect()
	end
	table.clear(QuickChatController.Connections)
end

local function getPingPosition()
	local vector = if v2 then CurrentCamera.ViewportSize / 2 else UserInputService:GetMouseLocation()
	local ray = CurrentCamera:ViewportPointToRay(vector.X, vector.Y)
	local direction = ray.Direction * QuickChatConfig.PingRange

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.IgnoreWater = true
	local filterDescendantsInstances = { CurrentCamera }
	table.insert(filterDescendantsInstances, game.Players.LocalPlayer.Character)
	table.insert(filterDescendantsInstances, workspace:FindFirstChild("Ignore"))
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances

	local raycastResult = workspace:Raycast(ray.Origin, direction, raycastParams)
	return if raycastResult then raycastResult.Position else ray.Origin + direction
end

local function sendSelection()
	local currentClosestPart = closestPart
	closeWheel()
	if not currentClosestPart or not QuickChatConfig.Messages[currentClosestPart] then return end

	QuickChatController.Cooldown = true
	task.delay(QuickChatConfig.Cooldown, function()
		QuickChatController.Cooldown = false
	end)

	if currentClosestPart == QuickChatConfig.PingId then
		net:FireServer("Quickchat", currentClosestPart, getPingPosition())
	else
		net:FireServer("Quickchat", currentClosestPart)
	end
end

local function onWheelInput(_, userInputState, input)
	if userInputState == Enum.UserInputState.Begin then
		if input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.ButtonB then
			closeWheel()
		else
			sendSelection()
		end
	end
	return Enum.ContextActionResult.Sink
end

local function updateSelection()
	if not canBeOpen() then -- inferred equivalent call
		closeWheel()
		return
	end

	local vector2
	local v3
	local v4

	if v2 then
		local gamepadState = UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)
		for _, state in gamepadState do
			if state.KeyCode == Enum.KeyCode.Thumbstick2 then
				local position = state.Position
				vector2 = Vector2.new(position.X, -position.Y)
				v4 = vector2.Magnitude * 50
				break
			end
		end
		v3 = vector2 or Vector2.new(0, 0)
		v4 = v4 or 0
	else
		v3 = UserInputService:GetMouseDelta()
		v4 = v3.Magnitude
	end

	local v5 = math.deg(math.atan2(v3.Y, v3.X))

	local result = angleDifference(v, v5)
	v = (v + result * (math.min(50, v4) * 0.4 / 50)) % 360
	Circlerotatepart.Rotation = v - 108
	closestPart = findClosestPart(v)
	if closestPart then
		local button = Buttons[closestPart]
		if lastButton ~= button then
			if lastButton then
				visibleButton(lastButton, false)
				icon.ImageTransparency = 0.5
			end
			lastButton = button
			icon = Icons[closestPart]
			visibleButton(button, true)
			icon.ImageTransparency = 0
			changeText(closestPart)
		end
	end
end

local function openWheel(enabled: boolean)
	QuickChatController.Activated = true
	v2 = enabled
	Frame.Visible = true

	WeaponController.PrimaryAttackDown = false

	CameraController:SetLookInputLocked("QuickChat", true)

	CameraController:SetMouseLockPosition("QuickChat", true)

	ContextActionService:BindActionAtPriority(
		"QuickChatWheel",
		onWheelInput,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.UserInputType.MouseButton1,
		Enum.UserInputType.MouseButton2,
		Enum.KeyCode.ButtonR2,
		Enum.KeyCode.ButtonA,
		Enum.KeyCode.ButtonB
	)

	table.insert(QuickChatController.Connections, RunService.RenderStepped:Connect(updateSelection))
end

function QuickChatController.Toggle(enabled: boolean)
	if QuickChatController.Activated then
		closeWheel()
	elseif not QuickChatController.Cooldown and canBeOpen() then -- inferred equivalent call
		openWheel(enabled)
	end
end

function angleDifference(p: number, p2: number)
	p %= 360
	p2 %= 360
	local difference = p2 - p
	return difference + (difference > 180 and -360 or difference < -180 and 360 or 0)
end

function findClosestPart(p)
	for i = 1, 10 do
		local currentIndex = i
		local remainder = ((currentIndex - 1) * 36 + 90) % 360

		local result = angleDifference(remainder, p)
		if result < 36 and result >= 0 then
			if currentIndex >= 4 and currentIndex < 8 then
				currentIndex = 11
			end
			local closestPart = tostring(currentIndex)
			if closestPart ~= nil then
				return closestPart
			end
		end
	end
end

function changeText(closestPart)
	if QuickChatConfig.Messages[closestPart] then
		buttonSelected.Text = QuickChatConfig.Messages[closestPart][1]
	end
end

function visibleButton(folder, visible)
	if folder:IsA("Folder") then
		for _, child in pairs(folder:GetChildren()) do
			child.Visible = visible
		end
	else
		folder.Visible = visible
	end
end

return QuickChatController