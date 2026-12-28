local SafeKeypadClient = {}
local result
function SafeKeypadClient.formatEntry(currentState, currentState2, masked)
	local count = math.max(currentState2 - #currentState, 0)
	return (if masked then string.rep("•", #currentState) else currentState) .. string.rep("-", count)
end
function SafeKeypadClient.start()
	if result then
		return result
	end
	result = SafeKeypadClient._start()
	return result
end
function SafeKeypadClient._start()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local SoundService = game:GetService("SoundService")
	local Workspace = game:GetService("Workspace")
	local ContextActionService = game:GetService("ContextActionService")
	local UserInputService = game:GetService("UserInputService")

	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui")

	local packages = ReplicatedStorage:WaitForChild("Packages")
	local Fusion = require(packages:WaitForChild("Fusion"))

	local scoped = Fusion.scoped
	local children = Fusion.Children
	local _new = Fusion.New
	local onEvent = Fusion.OnEvent
	local _ = Fusion.Value
	local _computed = Fusion.Computed
	local peek = Fusion.peek

	local redEvents = ReplicatedStorage.common:WaitForChild("RedEvents")
	local SafeKeypadEvent = require(redEvents:WaitForChild("Story"):WaitForChild("SafeKeypadEvent"))

	local masked = false
	local successFlash

	local white = Color3.fromRGB(255, 255, 255)
	local color = Color3.fromRGB(42, 61, 90)
	local color2 = Color3.fromRGB(86, 122, 171)

	local list = { "Important", "safe1", "safe", "keypad" }

	local function clonePath(path)
		local path2 = {}
		for _, item in ipairs(path) do
			if typeof(item) == "string" then
				path2[#path2 + 1] = item
			end
		end
		return path2
	end

	local path = clonePath(list)

	local safeKeypadSoundsBySoundId = {}

	local function normalizeSoundId(value) -- 1 equivalent call inferred from this helper
		if value == nil then
			return nil
		end

		local typeName = typeof(value)
		if typeName ~= "number" and typeName ~= "string" then
			return nil
		end

		local text = tostring(value)
		if text == "" then
			return nil
		end

		if not string.find(text, "rbxassetid://", 1, true) then
			text = "rbxassetid://" .. text
		end

		return text
	end

	local function getCachedSound(soundId) -- 1 equivalent call inferred from this helper
		local soundId2 = normalizeSoundId(soundId) -- inferred equivalent call
		if not soundId2 then
			return nil
		end

		local safeKeypadSound = safeKeypadSoundsBySoundId[soundId2]
		if not safeKeypadSound then
			safeKeypadSound = Instance.new("Sound")
			safeKeypadSound.Name = "SafeKeypadSound"
			safeKeypadSound.SoundId = soundId2
			safeKeypadSound.Volume = 0.5
			safeKeypadSound.RollOffMode = Enum.RollOffMode.InverseTapered
			safeKeypadSound.Parent = SoundService
			safeKeypadSoundsBySoundId[soundId2] = safeKeypadSound
		end

		return safeKeypadSound
	end

	local function playKeypadSound(soundId) -- 8 equivalent calls inferred from this helper
		local cachedSound = getCachedSound(soundId) -- inferred equivalent call
		if not cachedSound then
			return
		end

		cachedSound.TimePosition = 0
		SoundService:PlayLocalSound(cachedSound)
	end

	local currentScope
	local state
	local scopeState
	local text
	local textColor
	local state2
	local value
	local state3
	local value2
	local currentAdornee
	local pressDigit

	local thread
	local thread2
	local debounce = false
	local lastInputTypeChangedConnection

	local function cancelResetTask() -- 4 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end

	local function cancelKeypadProximityTask() -- 2 equivalent calls inferred from this helper
		if thread2 then
			task.cancel(thread2)
			thread2 = nil
		end
	end

	local function resolveKeypadPath(childNames)
		local part = Workspace
		childNames = childNames or path
		for _, childName in ipairs(childNames) do
			part = part and part:FindFirstChild(childName)
			if not part then
				return nil
			end
		end

		if part and part:IsA("BasePart") then
			return part
		end
		return nil
	end

	local function setCurrentKeypadPath(keypadPath) -- 2 equivalent calls inferred from this helper
		if typeof(keypadPath) ~= "table" or #keypadPath == 0 then
			path = clonePath(list)
			return
		end
		path = clonePath(keypadPath)
	end

	local function waitForKeypadPart(path, p: number?)
		local endTime = p and tick() + p or nil
		repeat
			local keypadPath = resolveKeypadPath(path)
			if keypadPath then
				return keypadPath
			end
			task.wait(0.1)
		until endTime and tick() >= endTime
		return nil
	end

	local function isGamepadInput(lastInputType): boolean -- 3 equivalent calls inferred from this helper
		return lastInputType == Enum.UserInputType.Gamepad1
			or lastInputType == Enum.UserInputType.Gamepad2
			or lastInputType == Enum.UserInputType.Gamepad3
			or lastInputType == Enum.UserInputType.Gamepad4
	end

	local function setUsingGamepad(gamepadInput: boolean) -- 8 equivalent calls inferred from this helper
		if value2 then
			value2:set(gamepadInput)
		end
	end

	local function moveSelection(a: number, b: number)
		if not state3 then
			return
		end

		local currentState = peek(state3)
		if typeof(currentState) ~= "number" then
			currentState = 1
		end

		local v = math.floor((currentState - 1) / 3) + 1
		local v2 = (currentState - 1) % 3 + 1

		v = math.clamp(v + a, 1, 3)
		v2 = math.clamp(v2 + b, 1, 3)

		local sum = (v - 1) * 3 + v2
		if sum ~= currentState then
			state3:set(sum)
		end
	end

	local function handleGamepadAction(_, userInputState, input)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		local keyCode = input.KeyCode
		if keyCode == Enum.KeyCode.DPadLeft then
			setUsingGamepad(true) -- inferred equivalent call
			moveSelection(0, -1)
			return Enum.ContextActionResult.Sink
		elseif keyCode == Enum.KeyCode.DPadRight then
			setUsingGamepad(true) -- inferred equivalent call
			moveSelection(0, 1)
			return Enum.ContextActionResult.Sink
		elseif keyCode == Enum.KeyCode.DPadUp then
			setUsingGamepad(true) -- inferred equivalent call
			moveSelection(-1, 0)
			return Enum.ContextActionResult.Sink
		elseif keyCode == Enum.KeyCode.DPadDown then
			setUsingGamepad(true) -- inferred equivalent call
			moveSelection(1, 0)
			return Enum.ContextActionResult.Sink
		elseif keyCode == Enum.KeyCode.ButtonA then
			setUsingGamepad(true) -- inferred equivalent call
			if state3 then
				local currentState = peek(state3)
				if typeof(currentState) == "number" then
					pressDigit(currentState)
				end
			end
			return Enum.ContextActionResult.Sink
		end

		return Enum.ContextActionResult.Pass
	end

	local function bindGamepadControls()
		if debounce then
			return
		end

		ContextActionService:BindActionAtPriority(
			"SafeKeypadGamepad",
			handleGamepadAction,
			false,
			Enum.ContextActionPriority.High.Value,
			Enum.KeyCode.DPadUp,
			Enum.KeyCode.DPadDown,
			Enum.KeyCode.DPadLeft,
			Enum.KeyCode.DPadRight,
			Enum.KeyCode.ButtonA
		)
		debounce = true

		if lastInputTypeChangedConnection then
			lastInputTypeChangedConnection:Disconnect()
		end

		lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
			setUsingGamepad(isGamepadInput(lastInputType)) -- inferred equivalent call
		end)

		setUsingGamepad(isGamepadInput(UserInputService:GetLastInputType())) -- inferred equivalent call
	end

	local function unbindGamepadControls() -- 2 equivalent calls inferred from this helper
		if lastInputTypeChangedConnection then
			lastInputTypeChangedConnection:Disconnect()
			lastInputTypeChangedConnection = nil
		end

		if not debounce then
			return
		end

		ContextActionService:UnbindAction("SafeKeypadGamepad")
		debounce = false
		setUsingGamepad(false) -- inferred equivalent call
	end

	local function updateGamepadControlsForProximity()
		local flag = false
		if currentAdornee and currentAdornee.Parent ~= nil and state2 and not peek(state2) then
			local character = localPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
				flag = (humanoidRootPart.Position - currentAdornee.Position).Magnitude <= 10
			end
		end

		if flag then
			bindGamepadControls()
		else
			unbindGamepadControls() -- inferred equivalent call
		end
	end

	local function startKeypadProximityLoop() -- 1 equivalent call inferred from this helper
		cancelKeypadProximityTask() -- inferred equivalent call
		thread2 = task.spawn(function()
			while true do
				updateGamepadControlsForProximity()
				task.wait(0.2)
			end
		end)
	end

	local fn
	local function stopInteraction() -- 1 equivalent call inferred from this helper
		if fn then
			fn()
			fn = nil
		end
	end

	local function startInteractionPrompt(part, scope)
		local controllers = ReplicatedStorage.common.ZS_Framework.Modules.Controllers
		local CameraController = require(controllers.CameraController)
		local WeaponController = require(controllers.WeaponController)
		local LocalPlayerController = require(controllers.LocalPlayerController)
		local proximityPromptZS = require(ReplicatedStorage.common.ProximityPromptZS).new({
			Part = part,
			Range = 12,
			HoldTime = 0,
			ActionText = "Use Keypad",
			ObjectText = "Keypad",
			LocalOnly = true,
		})
		local triggered = false
		local function release() -- 2 equivalent calls inferred from this helper
			if not triggered then
				return
			end
			triggered = false
			proximityPromptZS.Enabled = true
			CameraController:SetMouseUnlocked("SafeKeypad", false)
			CameraController:MouseIconEnabled("SafeKeypad", false)
			WeaponController.PrimaryAttackDown = false
			WeaponController.SecondaryAttackDown = false
			WeaponController:SetWeaponsEnabled(true)
		end
		fn = release
		table.insert(scope, function()
			release() -- inferred equivalent call
			proximityPromptZS:Destroy()
		end)

		local triggeredConnection
		table.insert(scope, function()
			if triggeredConnection then
				triggeredConnection:Disconnect()
				triggeredConnection = nil
			end
		end)
		triggeredConnection = proximityPromptZS.Triggered:Connect(function()
			local character = localPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if
				not humanoidRootPart
				or not humanoid
				or humanoid.Health <= 0
				or (LocalPlayerController.States.HP or 0) <= 0
				or (humanoidRootPart.Position - part.Position).Magnitude > 12
			then
				return
			end
			if triggered then
				return
			end
			triggered = true
			proximityPromptZS.Enabled = false
			WeaponController.PrimaryAttackDown = false
			WeaponController.SecondaryAttackDown = false
			WeaponController:SetWeaponsEnabled(false)
			CameraController:SetMouseUnlocked("SafeKeypad", true)
			CameraController:MouseIconEnabled("SafeKeypad", true)
		end)
		table.insert(
			scope,
			game:GetService("RunService").Heartbeat:Connect(function()
				local character = localPlayer.Character
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")

				if
					not part.Parent
					or not humanoidRootPart
					or not humanoid
					or humanoid.Health <= 0
					or (LocalPlayerController.States.HP or 0) <= 0
					or (humanoidRootPart.Position - part.Position).Magnitude > 12
				then
					release() -- inferred equivalent call
				end
			end)
		)
	end

	local function destroyKeypadGui()
		stopInteraction() -- inferred equivalent call
		cancelResetTask() -- inferred equivalent call
		cancelKeypadProximityTask() -- inferred equivalent call
		unbindGamepadControls() -- inferred equivalent call
		currentAdornee = nil

		if currentScope then
			currentScope:doCleanup()
			currentScope = nil
		end

		state = nil
		scopeState = nil
		text = nil
		textColor = nil
		state2 = nil
		value = nil
		state3 = nil
		value2 = nil
		setCurrentKeypadPath(nil) -- inferred equivalent call
	end

	local function setInputLocked(lockInput: boolean) -- 4 equivalent calls inferred from this helper
		if state2 then
			state2:set(lockInput)
		end
	end

	local function resetEntry()
		cancelResetTask() -- inferred equivalent call
		if state then
			state:set("")
		end
		if value then
			value:set(nil)
		end
		setInputLocked(false) -- inferred equivalent call
		if text then
			text:set("Enter Code")
		end
		if textColor then
			textColor:set(white)
		end
		if state3 then
			state3:set(1)
		end
	end

	pressDigit = function(p: number)
		if not state or not scopeState or not state2 then
			return
		end

		if peek(state2) then
			return
		end

		local currentState = peek(state)
		local currentState2 = peek(scopeState)
		if currentState2 <= #currentState then
			return
		end
		playKeypadSound("rbxassetid://1283290053") -- inferred equivalent call

		state:set(currentState .. tostring(p))
		value:set(nil)

		local code = peek(state)
		if currentState2 <= #code then
			setInputLocked(true) -- inferred equivalent call
			SafeKeypadEvent:FireServer({
				action = "Submit",
				code = code,
			})
		end
	end

	local function createKeypadGui(data)
		local adornee = waitForKeypadPart(path, 5)
		if not adornee then
			warn("[SafeKeypadClient] keypad part not found on client")
			return
		end

		local currentPath = path
		destroyKeypadGui()
		path = currentPath
		currentAdornee = adornee

		local scope = scoped(Fusion)
		currentScope = scope
		if data.useInteractionPrompt == true then
			startInteractionPrompt(adornee, scope)
		end

		local hints = if typeof(data.hints) == "table" then data.hints else {}
		local showHints = data.showHints
		local visible = if showHints == nil then #hints > 0 else showHints == true

		local logoAssetId
		if typeof(data.logoAssetId) == "string" and data.logoAssetId ~= "" then
			logoAssetId = data.logoAssetId
		end

		local v = #hints
		if typeof(data.codeLength) == "number" and data.codeLength > 0 then
			v = math.clamp(math.floor(data.codeLength), 1, 32)
		end

		state = scope:Value("")
		scopeState = scope:Value(math.max(v, 1))
		text = scope:Value(data.statusText or "Enter Code")
		textColor = scope:Value(data.statusColor or white)
		state2 = scope:Value(data.locked == true)
		value = scope:Value(data.displayText)
		state3 = scope:Value(1)
		value2 = scope:Value(isGamepadInput(UserInputService:GetLastInputType())) -- inferred equivalent call

		local scopeText = scope:Computed(function(use)
			local result = use(value)
			if result ~= nil then
				return result
			end
			local currentState = use(scopeState)
			local currentState2 = use(state)
			local _ = math.max(currentState - #currentState2, 0)
			return SafeKeypadClient.formatEntry(currentState2, currentState, masked)
		end)

		startKeypadProximityLoop() -- inferred equivalent call

		local surfaceGui = scope:New("SurfaceGui")
		local safeKeypadUI = {}
		safeKeypadUI.Name = "SafeKeypadUI"
		safeKeypadUI.Parent = playerGui
		safeKeypadUI.Adornee = adornee
		safeKeypadUI.Face = Enum.NormalId[data.face or "Right"]
		safeKeypadUI.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		safeKeypadUI.PixelsPerStud = 200
		safeKeypadUI.ToolPunchThroughDistance = 0
		safeKeypadUI.LightInfluence = 0
		safeKeypadUI.CanvasSize = Vector2.new(1024, 1024)
		safeKeypadUI.AlwaysOnTop = false
		safeKeypadUI.ClipsDescendants = true
		local children2 = children
		local frame = scope:New("Frame")
		local byChildren = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.95),
			BackgroundColor3 = Color3.fromRGB(12, 18, 28),
			BorderSizePixel = 0,
		}
		local children3 = children
		local uiCorner = scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) })
		local uiStroke = scope:New("UIStroke")({
			Thickness = 3,
			Color = Color3.fromRGB(58, 94, 140),
			Transparency = 0.2,
		})
		local frame2 = scope:New("Frame")({
			Name = "StatusDisplay",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.05),
			Size = UDim2.fromScale(0.9, 0.2),
			BackgroundTransparency = 1,
			[children] = {
				scope:New("TextLabel")({
					Name = "Status",
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromScale(1, 0.45),
					BackgroundTransparency = 1,
					Text = text,
					TextColor3 = textColor,
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Bold
					),
					TextScaled = true,
				}),
				scope:New("TextLabel")({
					Name = "Display",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(1, 0.45),
					BackgroundColor3 = Color3.fromRGB(8, 12, 18),
					BorderSizePixel = 0,
					Text = scopeText,
					TextColor3 = Color3.new(1, 1, 1),
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Medium
					),
					TextScaled = true,
					[children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					},
				}),
			},
		})
		local scopeFrame = scope:New("Frame")
		local framesByChildren = {
			Name = "ColorLegend",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.27),
			Size = UDim2.fromScale(0.9, 0.2),
			BackgroundTransparency = 1,
			Visible = visible,
		}
		local children4 = children
		local frames = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0.03, 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
		}

		for layoutOrder, hint in ipairs(hints) do
			frames[#frames + 1] = scope:New("Frame")({
				Name = string.format("Hint_%d", layoutOrder),
				BackgroundColor3 = hint.color,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(0.24, 1),
				LayoutOrder = layoutOrder,
				[children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					scope:New("TextLabel")({
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.9, 0.8),
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/SourceSansPro.json",
							Enum.FontWeight.Bold
						),
						TextScaled = true,
						TextColor3 = Color3.fromRGB(20, 34, 40),
						TextStrokeTransparency = 0.6,
						Text = hint.colorName,
					}),
				},
			})
		end

		framesByChildren[children4] = frames
		local result = scopeFrame(framesByChildren)

		local imageLabel = scope:New("ImageLabel")({
			Name = "SafeLogo",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.27),
			Size = UDim2.fromScale(0.3, 0.2),
			BackgroundTransparency = 1,
			Image = logoAssetId or "",
			ImageTransparency = if logoAssetId then 0 else 1,
			Visible = logoAssetId ~= nil and not visible,
			ScaleType = Enum.ScaleType.Fit,
		})
		local frame3 = scope:New("Frame")
		local byChildren2 = {
			Name = "ButtonGrid",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.96),
			Size = UDim2.fromScale(0.9, 0.55),
			BackgroundTransparency = 1,
		}
		local children5 = children
		local frame4 = scope:New("Frame")
		local props = {}
		props.AnchorPoint = Vector2.new(0.5, 0.5)
		props.Position = UDim2.fromScale(0.5, 0.5)
		props.Size = UDim2.new(1, -16, 1, -16)
		props.BackgroundTransparency = 1
		local children6 = children
		local uiGridLayout = scope:New("UIGridLayout")({
			CellSize = UDim2.new(1 / 3, -16, 1 / 3, -16),
			CellPadding = UDim2.fromOffset(8, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		})

		local textButtons = {}

		for i = 1, 9 do
			local backgroundColor = scope:Computed(function(use): Color3
				if use(value2) and use(state3) == i then
					return color2
				end
				return color
			end)

			textButtons[#textButtons + 1] = scope:New("TextButton")({
				Name = string.format("Digit_%d", i),
				Text = tostring(i),
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold
				),
				TextScaled = true,
				BackgroundColor3 = backgroundColor,
				TextColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				AutoButtonColor = true,
				[onEvent("Activated")] = function()
					pressDigit(i)
				end,
			})
		end

		local list = {
			uiGridLayout,
			textButtons,
		}
		props[children6] = list
		local list2 = { frame4(props) }
		byChildren2[children5] = list2

		local list3 = {
			uiCorner,
			uiStroke,
			frame2,
			result,
			imageLabel,
			frame3(byChildren2),
		}

		byChildren[children3] = list3
		local list4 = { frame(byChildren) }
		safeKeypadUI[children2] = list4
		local instance = surfaceGui(safeKeypadUI)

		if data.surfaceActive ~= nil then
			instance.Active = data.surfaceActive == true
			for _, button in instance:GetDescendants() do
				if button:IsA("GuiButton") then
					button.Active = data.surfaceActive == true
					button.ZIndex = 2
				end
			end
		end
		if typeof(data.maxDistance) == "number" then
			instance.MaxDistance = data.maxDistance
		end

		if data.locked then
			setInputLocked(true) -- inferred equivalent call
		else
			resetEntry()
		end
	end

	local function handleEnable(data) -- 1 equivalent call inferred from this helper
		masked = data.masked == true
		successFlash = data.successFlash
		setCurrentKeypadPath(data.keypadPath) -- inferred equivalent call
		createKeypadGui(data)
	end

	local function handleStatus(data)
		if not currentScope or not text or not textColor then
			return
		end

		local soundId = data and data.soundId
		if soundId ~= nil then
			playKeypadSound(soundId) -- inferred equivalent call
		elseif data and (data.statusText == "Unlocked" or data.statusText == "UNLOCKED") then
			playKeypadSound("rbxassetid://9095351597") -- inferred equivalent call
		elseif data and data.statusText == "Incorrect Code" then
			playKeypadSound("rbxassetid://97367190838793") -- inferred equivalent call
		elseif data and data.statusText == "Invalid Length" then
			playKeypadSound("rbxassetid://97367190838793") -- inferred equivalent call
		end

		cancelResetTask() -- inferred equivalent call

		if typeof(data.statusText) == "string" then
			text:set(data.statusText)
		end
		if typeof(data.statusColor) == "Color3" then
			textColor:set(data.statusColor)
		end
		if typeof(data.displayText) == "string" and value then
			value:set(data.displayText)
		end
		if data.lockInput ~= nil then
			setInputLocked(data.lockInput == true) -- inferred equivalent call
		end

		local duration = data.resetAfter
		if data.statusText == "UNLOCKED" and successFlash then
			textColor:set(Color3.fromRGB(90, 255, 130))
			duration = successFlash
		end
		if typeof(duration) == "number" and duration > 0 then
			thread = task.delay(duration, function()
				thread = nil
				resetEntry()
			end)
		end
	end

	local function handleReset(data)
		if not currentScope then
			return
		elseif data then
			if data.soundId ~= nil then
				playKeypadSound(data.soundId) -- inferred equivalent call
			elseif data.statusText == "Unlocked" or data.statusText == "UNLOCKED" then
				playKeypadSound("rbxassetid://9095351597") -- inferred equivalent call
			elseif data.statusText == "Incorrect Code" or data.statusText == "Invalid Length" then
				playKeypadSound("rbxassetid://97367190838793") -- inferred equivalent call
			end
		end

		cancelResetTask() -- inferred equivalent call

		resetEntry()

		if data then
			if typeof(data.displayText) == "string" and value then
				value:set(data.displayText)
			end
			if typeof(data.statusText) == "string" and text then
				text:set(data.statusText)
			end
			if typeof(data.statusColor) == "Color3" and textColor then
				textColor:set(data.statusColor)
			end
		end
	end

	SafeKeypadEvent:SetClientListener(function(data)
		local action = data.action
		if action == "Enable" then
			handleEnable(data) -- inferred equivalent call
		elseif action == "Status" then
			handleStatus(data)
		elseif action == "Reset" then
			handleReset(data)
		elseif action == "Disable" then
			destroyKeypadGui()
		end
	end)

	local function requestState() -- 1 equivalent call inferred from this helper
		SafeKeypadEvent:FireServer({ action = "RequestState" })
	end
	requestState() -- inferred equivalent call

	Players.PlayerAdded:Connect(function(player)
		if player == localPlayer then
			task.defer(requestState)
		end
	end)

	return { pressDigit = pressDigit }
end
return SafeKeypadClient