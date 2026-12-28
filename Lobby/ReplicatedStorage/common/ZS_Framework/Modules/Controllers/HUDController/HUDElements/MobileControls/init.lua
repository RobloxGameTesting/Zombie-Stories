local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local peek = require(ReplicatedStorage.Packages.Fusion).peek

local HUDService = require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local Settings = require("@game/ReplicatedStorage/common/Settings")
local BindUtil = require("@game/ReplicatedStorage/common/BindUtil")
local Signal = require("@game/ReplicatedStorage/common/Signal")
local NVGs = require(script.Parent.Parent.Parent.Parent.Classes.Viewmodel.ViewmodelUtils:WaitForChild("NVGs"))
local HintSystem = require("@game/ReplicatedStorage/common/HintSystem")
local net = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")
local dataRemote = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("DataRemote")

local Sounds = script.Sounds
local ButtonTemplate = require(script.ButtonTemplate)
local Edit = require(script.Edit)

local Package = script.Parent.Parent.Parent
local LocalPlayer = game.Players.LocalPlayer

local LocalPlayerController, WeaponController, CameraController

local touchGui

local folder = Instance.new("Folder")

require(
	game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ControlScript"):WaitForChild("MasterControl")
)
local UserInputService = game:GetService("UserInputService")

local editData = {}
local positions = ({})
local clone

local flag = false
local flag2 = false

local currentTouchButton

local currentTouchButton2

local currentInput
local currentInput2

local dict = {}

local function isSuppressed(name): boolean -- 5 equivalent calls inferred from this helper
	if flag then
		return false
	end
	for _, v in dict do
		if v[name] then
			return true
		end
	end
	return false
end

local function setBaseVisible(button, baseVisible) -- 10 equivalent calls inferred from this helper
	button:SetAttribute("BaseVisible", baseVisible)
	button.Visible = baseVisible and not isSuppressed(button.Name) -- inferred equivalent call
end

local MobileControls = {}
MobileControls.IsShowing = false

MobileControls.EditData = {}
MobileControls.PresetData = {}

local function createTouchButton(name, image, text)
	local jumpButtonClone = touchGui.TouchControlFrame.JumpButton:Clone()
	if not jumpButtonClone:FindFirstChildWhichIsA("UIScale") then
		Instance.new("UIScale").Parent = jumpButtonClone
	end
	jumpButtonClone.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
	jumpButtonClone.Name = name
	jumpButtonClone.ImageRectOffset = Vector2.new(0, 0)
	jumpButtonClone.ImageRectSize = Vector2.new(146, 146)
	jumpButtonClone.ImageTransparency = 0.5
	jumpButtonClone.ImageColor3 = Color3.fromRGB(199, 223, 255)
	local textLabelClone = ButtonTemplate.TextLabel:Clone()
	textLabelClone.Text = text
	textLabelClone.Visible = false
	textLabelClone.Parent = jumpButtonClone
	local imageLabelClone = ButtonTemplate.ImageLabel:Clone()
	imageLabelClone.Image = image
	imageLabelClone.Parent = jumpButtonClone
	return jumpButtonClone, imageLabelClone, textLabelClone
end

local function touchPosToScreenPos(vector: UDim2): UDim2
	local height = GuiService.TopbarInset.Height
	return UDim2.new(vector.X.Scale, vector.X.Offset, vector.Y.Scale, vector.Y.Offset + height * (1 - vector.Y.Scale))
end

local function getFrameCenterInTouchGui(mainFrame): UDim2? -- 2 equivalent calls inferred from this helper
	if not mainFrame or mainFrame.AbsoluteSize.X == 0 then
		return nil
	end
	local absolutePosition = mainFrame.AbsolutePosition
	local absoluteSize = mainFrame.AbsoluteSize
	local xOffset = absolutePosition.X + absoluteSize.X / 2
	local y = absolutePosition.Y + absoluteSize.Y / 2
	local height = GuiService.TopbarInset.Height
	return UDim2.fromOffset(xOffset, y - height)
end

local function Generate(visible)
	if not flag2 then
		LocalPlayerController = require(Package.LocalPlayerController)
		WeaponController = require(Package.WeaponController)
		CameraController = require(Package.CameraController)
		touchGui = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("TouchGui")
		touchGui.DisplayOrder = 1
	end

	if visible then
		if flag then
			return
		end
		flag = true
		editData = {}
		if not clone then
			clone = if MobileControls.EditData then table.clone(MobileControls.EditData) else {}
		end
		folder:ClearAllChildren()
	end

	if MobileControls.EditData then
		for k, editData2 in pairs(MobileControls.EditData) do
			if typeof(editData2[2]) ~= "UDim2" and typeof(editData2[2]) == "table" then
				local entry = editData2[2]
				MobileControls.EditData[k] = { editData2[1], UDim2.new(entry[1], entry[2], entry[3], entry[4]) }
			end
		end
	end

	local jumpButton = touchGui:WaitForChild("TouchControlFrame"):WaitForChild("JumpButton")

	jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
		if jumpButton.Visible or isSuppressed("JumpButton") then -- inferred equivalent call
			return
		end
		jumpButton.Visible = true
	end)

	jumpButton.Visible = not isSuppressed("JumpButton") -- inferred equivalent call

	if not positions.JumpButton then
		positions.JumpButton = jumpButton.Position
	end
	jumpButton.Position = positions.JumpButton
	local uiScale = jumpButton:FindFirstChild("UIScale")
	if uiScale then
		uiScale.Scale = 1
	else
		Instance.new("UIScale").Parent = jumpButton
	end

	local touchButton, imageLabelClone = createTouchButton("SprintButton", "rbxassetid://6380639022", "Run: Off")
	currentTouchButton2 = touchButton

	local instance = touchGui.TouchControlFrame.ThumbstickFrame
	local visible2 = instance.Visible
	if not positions.ThumbstickFrame then
		positions.ThumbstickFrame = instance.Position
	end

	if instance.Parent:FindFirstChild("RealThumbStick") then
		local realThumbStick = instance.Parent.RealThumbStick
		instance:Destroy()
		instance = realThumbStick
		instance.Name = "ThumbstickFrame"
	end

	local clone2
	if visible then
		clone2 = instance:Clone()
		clone2.Parent = instance.Parent
		instance.Visible = false
		instance.Name = "RealThumbStick"
	else
		instance.Visible = visible2
	end
	instance.Position = positions.ThumbstickFrame
	local uiScale2 = instance:FindFirstChild("UIScale")
	if uiScale2 then
		uiScale2.Scale = 1
	else
		Instance.new("UIScale").Parent = instance
	end

	local touchButton2, imageLabelClone2 = createTouchButton("CrouchButton", "rbxassetid://6377495066", "Crouch: Off")

	touchButton2.Position += UDim2.new(0, jumpButton.Size.X.Offset * 0.5 - 15, 0, -jumpButton.Size.Y.Offset)
	positions.CrouchButton = touchButton2.Position
	touchButton2.Parent = folder
	setBaseVisible(touchButton2, true) -- inferred equivalent call
	if not visible then
		local elapsed = 0
		local flag3 = false
		touchButton2.MouseButton1Down:Connect(function()
			flag3 = true
		end)
		touchButton2.MouseButton1Up:Connect(function()
			if flag3 then
				flag3 = false
				if elapsed < 0.25 then
					LocalPlayerController.CrouchPressed = not LocalPlayerController.CrouchPressed
					if not LocalPlayerController.CrouchPressed then
						imageLabelClone2.Image = "rbxassetid://6377495066"
					end
				end
			end

			elapsed = 0
		end)
		task.spawn(function()
			while touchButton2.Parent do
				local dt = task.wait()
				if flag3 then
					elapsed += dt
					if elapsed >= 0.25 then
						LocalPlayerController.PronePressed = not LocalPlayerController.PronePressed
						flag3 = false
					end
				end
			end
		end)
	end

	local touchButton3 = createTouchButton("NVGButton", "rbxassetid://6381369551", "NVGs")

	local _localPlayer = game.Players.LocalPlayer

	local touchButton4 = createTouchButton("ThirdPersonButton", "rbxassetid://13646515215", "View")
	touchButton4.Position = UDim2.new(0, 0, 0, 0)
	positions.ThirdPersonButton = touchButton4.Position
	touchButton4.Parent = folder
	setBaseVisible(touchButton4, true) -- inferred equivalent call
	if not visible then
		local lastTime = 0
		touchButton4.MouseButton1Down:connect(function()
			Sounds.Tap:Play()
			LocalPlayerController.TPPressed = true
			lastTime = os.clock()
		end)
		touchButton4.MouseButton1Up:connect(function()
			LocalPlayerController.TPPressed = false
			local elapsed = os.clock() - lastTime
			if elapsed < 0.33 and not LocalPlayerController.ThirdPerson then
				HintSystem:Show("Hold this button to go into third person")
			end
		end)
	end

	touchButton3.Position = UDim2.new(0, touchButton4.Size.X.Offset, 0, 0)
	positions.NVGButton = touchButton3.Position
	touchButton3.Parent = folder
	setBaseVisible(touchButton3, true) -- inferred equivalent call
	if not visible then
		touchButton3.MouseButton1Click:connect(function()
			NVGs.ToggleActivate()
		end)
	end

	local touchButton5 = createTouchButton("EditButton", "rbxassetid://18582762591", "Edit")
	touchButton5.Position = UDim2.new(0, touchButton4.Size.X.Offset * 2, 0, 0)
	positions.EditButton = touchButton5.Position
	touchButton5.Parent = folder
	setBaseVisible(touchButton5, visible or peek(Settings.Controls.ShowEditButton)) -- inferred equivalent call
	if not visible then
		touchButton5.MouseButton1Click:connect(function()
			Sounds.Tap:Play()
			Generate(true)
		end)
	end

	local udim = UDim2.fromOffset(0, GuiService.TopbarInset.Height)
	local v = UDim2.fromScale(0.85, 0.4) + udim
	local v2 = UDim2.fromScale(0.75, 0.4) + udim

	local staminaDisplay = HUDService:GetElement("StaminaDisplay")
	if staminaDisplay then
		local mainFrame = staminaDisplay:GetMainFrame()
		if mainFrame then
			v = getFrameCenterInTouchGui(mainFrame) or v -- inferred equivalent call
		end
	end

	local abilityDisplay = HUDService:GetElement("AbilityDisplay")
	if abilityDisplay and abilityDisplay.GetMainFrame then
		local mainFrame = abilityDisplay:GetMainFrame()
		if mainFrame then
			v2 = getFrameCenterInTouchGui(mainFrame) or v2 -- inferred equivalent call
		end
	end

	v2 += udim
	v += udim

	local touchButton6 = createTouchButton("StaminaButton", "", "Stamina")
	touchButton6.AnchorPoint = Vector2.new(0.5, 0.5)
	touchButton6.Position = v
	touchButton6.ImageLabel.Visible = false
	touchButton6.TextLabel.Visible = true
	positions.StaminaButton = v
	touchButton6.Parent = folder
	touchButton6.Visible = visible

	local touchButton7 = createTouchButton("AbilityButton", "", "Ability")
	touchButton7.AnchorPoint = Vector2.new(0.5, 0.5)
	touchButton7.Position = v2
	touchButton7.ImageLabel.Visible = false
	touchButton7.TextLabel.Visible = true
	positions.AbilityButton = v2
	touchButton7.Parent = folder
	touchButton7.Visible = visible

	local staminaButton = MobileControls.EditData.StaminaButton
	if staminaButton then
		if typeof(staminaButton[2]) == "table" then
			touchButton6.Position = unpack(staminaButton[2])
		else
			touchButton6.Position = staminaButton[2]
		end
		touchButton6.UIScale.Scale = staminaButton[1]
	end
	local abilityButton = MobileControls.EditData.AbilityButton
	if abilityButton then
		if typeof(abilityButton[2]) == "table" then
			touchButton7.Position = unpack(abilityButton[2])
		else
			touchButton7.Position = abilityButton[2]
		end
		touchButton7.UIScale.Scale = abilityButton[1]
	end

	local touchButton8, imageLabelClone3, textLabelClone = createTouchButton(
		"AimButton",
		"rbxassetid://6380722466",
		"Aim: Off"
	)
	touchButton8.Position += UDim2.new(0, -jumpButton.Size.X.Offset * 0.5 - 15, 0, -jumpButton.Size.Y.Offset)
	positions.AimButton = touchButton8.Position
	touchButton8.Parent = folder
	setBaseVisible(touchButton8, true) -- inferred equivalent call
	if not visible then
		touchButton8.MouseButton1Click:connect(function()
			if textLabelClone.Text == "Aim: On" then
				WeaponController.SecondaryAttackDown = false

				textLabelClone.Text = "Aim: Off"
				imageLabelClone3.Image = "rbxassetid://6380722466"
			else
				WeaponController.SecondaryAttackDown = true
				LocalPlayerController.SprintPressed = false
				LocalPlayerController.AutoRun = false

				touchButton.TextLabel.Text = "Run: Off"
				touchButton.ImageLabel.Image = "rbxassetid://6380639022"
				textLabelClone.Text = "Aim: On"
				imageLabelClone3.Image = "rbxassetid://6380744738"
			end
		end)
	end

	local mobileSelectionMode = peek(Settings.Controls.MobileSelectionMode)

	local touchButton9, _, textLabelClone2 = createTouchButton("SwapButton", "rbxassetid://6380772911", "Swap")
	touchButton9.Position = touchButton8.Position + UDim2.new(0, 0, 0, -jumpButton.Size.Y.Offset)
	positions.SwapButton = touchButton9.Position
	touchButton9.Parent = folder
	setBaseVisible(touchButton9, mobileSelectionMode == 2 or mobileSelectionMode == 3) -- inferred equivalent call

	if not visible then
		touchButton9.MouseButton1Down:connect(function()
			if peek(Settings.Controls.MobileSelectionMode) == 3 then
				HUDService.Elements.DPadSelection:HoldingMobile()
			end
		end)
		touchButton9.MouseButton1Up:connect(function()
			if peek(Settings.Controls.MobileSelectionMode) == 3 then
				HUDService.Elements.DPadSelection:StopHoldingMobile()
			end
		end)
		touchButton9.MouseButton1Click:connect(function()
			if peek(Settings.Controls.MobileSelectionMode) == 2 then
				WeaponController:ClassicWeaponSwap()
			end
		end)
	end

	touchButton.Position = touchButton8.Position + UDim2.new(0, jumpButton.Size.X.Offset, 0, -jumpButton.Size.Y.Offset)
	positions.SprintButton = touchButton.Position
	touchButton.Parent = folder
	setBaseVisible(touchButton, true) -- inferred equivalent call
	if not visible then
		local function sprintToggle() -- 3 equivalent calls inferred from this helper
			if textLabelClone2.Text == "Run: On" then
				LocalPlayerController.SprintPressed = false
				LocalPlayerController.AutoRun = false

				textLabelClone2.Text = "Run: Off"
				imageLabelClone.Image = "rbxassetid://6380639022"
			else
				LocalPlayerController.SprintPressed = true
				WeaponController.SecondaryAttackDown = false

				touchButton8.TextLabel.Text = "Aim: Off"
				textLabelClone2.Text = "Run: On"
				imageLabelClone.Image = "rbxassetid://6380639117"
				touchButton8.ImageLabel.Image = "rbxassetid://6380722466"
			end
		end
		local flag3
		touchButton.InputBegan:Connect(function(input)
			if input == currentInput2 or input == currentInput then
				flag3 = true
			end
		end)

		touchButton.MouseLeave:Connect(function()
			flag3 = false
		end)
		touchButton.MouseButton1Up:Connect(function()
			if flag3 then
				if not LocalPlayerController.AutoRun then
					LocalPlayerController.AutoRun = true
					if not LocalPlayerController.SprintPressed then
						sprintToggle() -- inferred equivalent call
					end
				elseif LocalPlayerController.AutoRun then
					LocalPlayerController.AutoRun = false
					sprintToggle() -- inferred equivalent call
				end
			end
		end)
		touchButton.MouseButton1Click:connect(function()
			sprintToggle() -- inferred equivalent call
		end)
	end

	local touchButton10 = createTouchButton("ShootButton", "rbxassetid://6380700475", "Shoot")
	touchButton10.Position += UDim2.new(0, -jumpButton.Size.X.Offset, 0, 0)
	touchButton10.Parent = folder
	setBaseVisible(touchButton10, true) -- inferred equivalent call
	touchButton10.Active = false

	positions.ShootButton = touchButton10.Position

	local shootButton = MobileControls.EditData.ShootButton
	if shootButton then
		if typeof(shootButton[2]) == "table" then
			touchButton10.Position = unpack(shootButton[2])
		else
			touchButton10.Position = shootButton[2]
		end
		touchButton10.UIScale.Scale = shootButton[1]
	end
	local sprintButton = MobileControls.EditData.SprintButton
	if sprintButton then
		if typeof(sprintButton[2]) == "table" then
			touchButton.Position = unpack(sprintButton[2])
		else
			touchButton.Position = sprintButton[2]
		end
		touchButton.UIScale.Scale = sprintButton[1]
	end
	local swapButton = MobileControls.EditData.SwapButton
	if swapButton then
		if typeof(swapButton[2]) == "table" then
			touchButton9.Position = unpack(swapButton[2])
		else
			touchButton9.Position = swapButton[2]
		end
		touchButton9.UIScale.Scale = swapButton[1]
	end
	local aimButton = MobileControls.EditData.AimButton
	if aimButton then
		if typeof(aimButton[2]) == "table" then
			touchButton8.Position = unpack(aimButton[2])
		else
			touchButton8.Position = aimButton[2]
		end
		touchButton8.UIScale.Scale = aimButton[1]
	end
	local nvgButton = MobileControls.EditData.NVGButton
	if nvgButton then
		if typeof(nvgButton[2]) == "table" then
			touchButton3.Position = unpack(nvgButton[2])
		else
			touchButton3.Position = nvgButton[2]
		end
		touchButton3.UIScale.Scale = nvgButton[1]
	end
	local thirdPersonButton = MobileControls.EditData.ThirdPersonButton
	if thirdPersonButton then
		if typeof(thirdPersonButton[2]) == "table" then
			touchButton4.Position = unpack(thirdPersonButton[2])
		else
			touchButton4.Position = thirdPersonButton[2]
		end
		touchButton4.UIScale.Scale = thirdPersonButton[1]
	end
	local editDataJumpButton = MobileControls.EditData.JumpButton
	if editDataJumpButton then
		if typeof(editDataJumpButton[2]) == "table" then
			jumpButton.Position = unpack(editDataJumpButton[2])
		else
			jumpButton.Position = editDataJumpButton[2]
		end
		jumpButton.UIScale.Scale = editDataJumpButton[1]
	end
	local editButton = MobileControls.EditData.EditButton
	if editButton then
		if typeof(editButton[2]) == "table" then
			touchButton5.Position = unpack(editButton[2])
		else
			touchButton5.Position = editButton[2]
		end
		touchButton5.UIScale.Scale = editButton[1]
	end

	if instance:FindFirstChild("ModifiedPosition") then
		instance.ModifiedPosition:Destroy()
	end
	local modifiedPosition = Instance.new("Frame")
	modifiedPosition.Position = instance.Position
	modifiedPosition.Name = "ModifiedPosition"
	modifiedPosition.Visible = false
	modifiedPosition.Parent = instance

	local thumbstickFrame = MobileControls.EditData.ThumbstickFrame
	if thumbstickFrame then
		if typeof(thumbstickFrame[2]) == "table" then
			modifiedPosition.Position = unpack(thumbstickFrame[2])
			instance.Position = unpack(thumbstickFrame[2])
		else
			modifiedPosition.Position = thumbstickFrame[2]
			instance.Position = thumbstickFrame[2]
		end
		instance.UIScale.Scale = thumbstickFrame[1]
	end

	local crouchButton = MobileControls.EditData.CrouchButton
	if crouchButton then
		if typeof(crouchButton[2]) == "table" then
			touchButton2.Position = unpack(crouchButton[2])
		else
			touchButton2.Position = crouchButton[2]
		end
		touchButton2.UIScale.Scale = crouchButton[1]
	end

	if visible then
		local buttons = {
			touchButton10,
			touchButton,
			touchButton9,
			touchButton8,
			touchButton2,
			touchButton3,
			touchButton4,
			touchButton5,
			touchButton6,
			touchButton7,
			jumpButton,
			clone2,
		}
		local editClone = Edit:Clone()
		editClone.Parent = game.Players.LocalPlayer.PlayerGui
		editClone.Frame:TweenSize(UDim2.new(0, 405, 0, 50), "Out", "Quad", 0.25, true)
		editClone.Options:TweenSize(UDim2.new(0, 306, 0, 50), "Out", "Quad", 0.25, true)
		editClone.Presets:TweenSize(UDim2.new(0, 306, 0, 70), "Out", "Quad", 0.25, true)
		local v3, currentInput3, position, flag3, scale, position2, position3
		local connections = {}
		for _, button in pairs(buttons) do
			if button then
				button.Active = true
				button.BackgroundTransparency = 0.5
				button.BackgroundColor3 = Color3.new(0.5, 0, 0)
				if button ~= clone2 then
					connections[#connections + 1] = button.MouseButton1Click:connect(function()
						if v3 == nil then
							game.SoundService:PlayLocalSound(Sounds.Select)
							button.BackgroundColor3 = Color3.new(0, 0.75, 0)
							v3 = button
							position3 = button.Position
							scale = button.UIScale.Scale
							editClone.Frame.TextLabel.Text = "Editing " .. button.Name
							editClone.Frame:TweenSize(UDim2.new(0, 405, 0, 150), "Out", "Quad", 0.25, true)
							editClone.Options:TweenSize(UDim2.new(0, 306, 0, 0), "Out", "Quad", 0.25, true)
							editClone.Presets:TweenSize(UDim2.new(0, 306, 0, 0), "Out", "Quad", 0.25, true)
						end
					end)
				else
					connections[#connections + 1] = button.InputBegan:connect(function(input)
						if v3 == nil then
							input.Changed:Connect(function()
								if input.UserInputState == Enum.UserInputState.End and v3 == nil then
									game.SoundService:PlayLocalSound(Sounds.Select)
									button.BackgroundColor3 = Color3.new(0, 0.75, 0)
									v3 = button
									position3 = button.Position
									scale = button.UIScale.Scale
									editClone.Frame.TextLabel.Text = "Editing " .. button.Name
									editClone.Frame:TweenSize(UDim2.new(0, 405, 0, 150), "Out", "Quad", 0.25, true)
									editClone.Options:TweenSize(UDim2.new(0, 306, 0, 0), "Out", "Quad", 0.25, true)
									editClone.Presets:TweenSize(UDim2.new(0, 306, 0, 0), "Out", "Quad", 0.25, true)
								end
							end)
						end
					end)
				end
			end
		end
		local function positionIntersectsGuiObject(position, guiObject): boolean -- 1 equivalent call inferred from this helper
			return position.X < guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
				and position.X > guiObject.AbsolutePosition.X
				and position.Y < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
				and position.Y > guiObject.AbsolutePosition.Y
		end

		UserInputService.InputBegan:connect(function(input, _)
			if v3 and positionIntersectsGuiObject(input.Position, v3) then -- inferred equivalent call
				flag3 = true
				currentInput3 = input
				position = input.Position
				position2 = v3.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						flag3 = false
					end
				end)
			end
		end)
		local function update(input) -- 1 equivalent call inferred from this helper
			local offset = input.Position - position
			v3.Position = UDim2.new(
				position2.X.Scale,
				position2.X.Offset + offset.X,
				position2.Y.Scale,
				position2.Y.Offset + offset.Y
			)
		end
		UserInputService.InputChanged:connect(function(input, _)
			if input == currentInput3 and flag3 then
				update(input) -- inferred equivalent call
			end
		end)
		local function ended()
			editClone.Options:TweenSize(UDim2.new(0, 306, 0, 50), "Out", "Quad", 0.25, true)
			editClone.Presets:TweenSize(UDim2.new(0, 306, 0, 70), "Out", "Quad", 0.25, true)
			editClone.Frame:TweenSize(UDim2.new(0, 405, 0, 50), "Out", "Quad", 0.25, true)
			editClone.Frame.TextLabel.Text = "Tap on a button to edit"
		end
		local flag4 = false

		editClone.Options.Save.MouseButton1Click:connect(function()
			if (not editClone.Frame.Save.Text) == "Sure?" then
				flag4 = false
			end
			if not flag4 then
				game.SoundService:PlayLocalSound(Sounds.Tap)
				flag4 = true
				editClone.Options.Save.Text = "Sure?"
				local elapsed = 0
				repeat
					elapsed += task.wait()
				until elapsed >= 1.5 or flag4 == false
				if editClone.Parent then
					editClone.Options.Save.Text = "Save"
				end
				flag4 = false
				return
			end
			if not flag3 and not v3 and editClone.Options.Save.Text == "Sure?" then
				game.SoundService:PlayLocalSound(Sounds.Save)
				clone = nil
				for k, editData2 in pairs(editData) do
					MobileControls.EditData[k] = editData2
				end

				jumpButton.BackgroundTransparency = 1
				folder:ClearAllChildren()
				editClone:Destroy()
				flag = false
				for _, connection in pairs(connections) do
					connection:Disconnect()
				end
				table.clear(connections)
				MobileControls:MakeButtons()

				net:FireServer("MobileEditData", MobileControls.EditData)
			end
		end)

		editClone.Options.Reset.MouseButton1Click:connect(function()
			if (not editClone.Options.Reset.Text) == "Sure?" then
				flag4 = false
			end
			if not flag4 then
				game.SoundService:PlayLocalSound(Sounds.Tap)
				flag4 = true
				editClone.Options.Reset.Text = "Sure?"
				local elapsed = 0
				repeat
					elapsed += task.wait()
				until elapsed >= 1.5 or flag4 == false
				if not editClone.Parent then
					return
				end
				editClone.Options.Reset.Text = "Reset"
				flag4 = false
				return
			end
			if not flag3 and not v3 and editClone.Options.Reset.Text == "Sure?" then
				game.SoundService:PlayLocalSound(Sounds.Error)
				clone = nil
				MobileControls.EditData = {}
				jumpButton.BackgroundTransparency = 1
				folder:ClearAllChildren()
				editClone:Destroy()
				flag = false
				for _, connection in pairs(connections) do
					connection:Disconnect()
				end
				table.clear(connections)
				MobileControls:MakeButtons()

				net:FireServer("MobileEditData", MobileControls.EditData)
			end
		end)

		editClone.Options.Cancel.MouseButton1Click:connect(function()
			if (not editClone.Frame.Cancel.Text) == "Sure?" then
				flag4 = false
			end
			if not flag4 then
				game.SoundService:PlayLocalSound(Sounds.Tap)
				flag4 = true
				editClone.Options.Cancel.Text = "Sure?"
				local elapsed = 0
				repeat
					elapsed += task.wait()
				until elapsed >= 1.5 or flag4 == false
				if editClone.Parent then
					editClone.Options.Cancel.Text = "Cancel"
				end
				flag4 = false
				return
			end
			if not flag3 and not v3 and editClone.Options.Cancel.Text == "Sure?" then
				game.SoundService:PlayLocalSound(Sounds.Error)
				if clone then
					MobileControls.EditData = clone
				end
				clone = nil
				jumpButton.BackgroundTransparency = 1
				folder:ClearAllChildren()
				editClone:Destroy()
				flag = false
				for _, connection in pairs(connections) do
					connection:Disconnect()
				end
				table.clear(connections)
				MobileControls:MakeButtons()
			end
		end)

		editClone.Frame.Reset.MouseButton1Click:connect(function()
			if (not editClone.Frame.Reset.Text) == "Sure?" then
				flag4 = false
			end
			if not flag4 then
				game.SoundService:PlayLocalSound(Sounds.Tap)
				flag4 = true
				editClone.Frame.Reset.Text = "Sure?"
				local elapsed = 0
				repeat
					elapsed += task.wait()
				until elapsed >= 1.5 or flag4 == false
				if not editClone.Parent then return end
				editClone.Frame.Reset.Text = "Reset"
				flag4 = false
				return
			end
			if not flag3 and v3 and editClone.Frame.Reset.Text == "Sure?" then
				game.SoundService:PlayLocalSound(Sounds.Error)
				v3.BackgroundColor3 = Color3.new(0.5, 0, 0)
				v3.UIScale.Scale = 1
				v3.Position = positions[v3.Name]
				editData[v3.Name] = { 1, positions[v3.Name] }
				v3 = nil
				ended()
			end
		end)

		editClone.Frame.Save.MouseButton1Click:connect(function()
			if (not editClone.Frame.Save.Text) == "Sure?" then
				flag4 = false
			end
			if not flag4 then
				game.SoundService:PlayLocalSound(Sounds.Tap)
				flag4 = true
				editClone.Frame.Save.Text = "Sure?"
				local elapsed = 0
				repeat
					elapsed += task.wait()
				until elapsed >= 1.5 or flag4 == false
				if not editClone.Parent then return end
				editClone.Frame.Save.Text = "Save"
				flag4 = false
				return
			end
			if not flag3 and v3 and editClone.Frame.Save.Text == "Sure?" then
				game.SoundService:PlayLocalSound(Sounds.Save)
				v3.BackgroundColor3 = Color3.new(0.5, 0, 0)
				editData[v3.Name] = { v3.UIScale.Scale, v3.Position }
				v3 = nil
				ended()
			end
		end)

		editClone.Frame.Cancel.MouseButton1Click:connect(function()
			if (not editClone.Frame.Cancel.Text) == "Sure?" then
				flag4 = false
			end
			if not flag4 then
				game.SoundService:PlayLocalSound(Sounds.Tap)
				flag4 = true
				editClone.Frame.Cancel.Text = "Sure?"
				local elapsed = 0
				repeat
					elapsed += task.wait()
				until elapsed >= 1.5 or flag4 == false
				if not editClone.Parent then return end
				editClone.Frame.Cancel.Text = "Cancel"
				flag4 = false
				return
			end
			if not flag3 and v3 and editClone.Frame.Cancel.Text == "Sure?" then
				game.SoundService:PlayLocalSound(Sounds.Error)
				v3.BackgroundColor3 = Color3.new(0.5, 0, 0)
				v3.UIScale.Scale = scale
				v3.Position = position3
				v3 = nil
				ended()
			end
		end)

		local byName = {}

		editClone.Frame.Incr.InputBegan:connect(function(input)
			if v3 and not flag3 and not byName[v3.Name] then
				local running = true
				local changedConnection
				changedConnection = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						running = false
						changedConnection:Disconnect()
					end
				end)
				while running and v3 do
					local dt = task.wait()
					game.SoundService:PlayLocalSound(Sounds.Tap)
					if v3 then
						v3.UIScale.Scale = v3.UIScale.Scale + 0.05 * (dt * 60)
					end
				end
			end
		end)

		editClone.Frame.Dec.InputBegan:connect(function(input)
			if v3 and not flag3 and not byName[v3.Name] then
				local running = true
				local changedConnection
				changedConnection = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						running = false
						changedConnection:Disconnect()
					end
				end)
				while running and v3 do
					local dt = task.wait()
					game.SoundService:PlayLocalSound(Sounds.Tap)
					if v3 then
						v3.UIScale.Scale = math.max(v3.UIScale.Scale - 0.05 * (dt * 60), 0.05)
					end
				end
			end
		end)

		local function getPresetLabel(p) -- 2 equivalent calls inferred from this helper
			local presetData = MobileControls.PresetData[tostring(p)]
			if presetData and next(presetData) then
				return "Preset " .. p
			end
			return "Preset " .. p .. " (Empty)"
		end

		for i = 1, 3 do
			local preset = editClone.Presets["Preset" .. i]
			preset.Text = getPresetLabel(i) -- inferred equivalent call
			local startTime
			local flag5 = false
			preset.MouseButton1Down:Connect(function()
				startTime = os.clock()
				flag5 = true
				task.delay(0.6, function()
					if flag5 and startTime then
						flag5 = false
						game.SoundService:PlayLocalSound(Sounds.Save)
						local clone = table.clone(MobileControls.EditData)
						for k, v in pairs(editData) do
							clone[k] = v
						end
						MobileControls.PresetData[tostring(i)] = clone
						net:FireServer("MobilePresetSave", { slot = i, data = clone })
						preset.Text = "Saved!"
						task.delay(1, function()
							if preset.Parent then
								preset.Text = getPresetLabel(i) -- inferred equivalent call
							end
						end)
					end
				end)
			end)
			preset.MouseButton1Up:Connect(function()
				if flag5 and startTime and os.clock() - startTime < 0.6 then
					flag5 = false
					startTime = nil
					local presetData = MobileControls.PresetData[tostring(i)]
					if presetData and next(presetData) then
						game.SoundService:PlayLocalSound(Sounds.Tap)
						MobileControls.EditData = {}
						for k, editData in pairs(presetData) do
							if typeof(editData[2]) == "table" then
								MobileControls.EditData[k] = {
									editData[1],
									UDim2.new(editData[2][1], editData[2][2], editData[2][3], editData[2][4]),
								}
							else
								MobileControls.EditData[k] = editData
							end
						end

						jumpButton.BackgroundTransparency = 1
						folder:ClearAllChildren()
						editClone:Destroy()
						flag = false
						for _, connection in pairs(connections) do
							connection:Disconnect()
						end
						table.clear(connections)
						Generate(true)
					else
						game.SoundService:PlayLocalSound(Sounds.Error)
					end
				end
				flag5 = false
				startTime = nil
			end)
		end
	else
		local buttons = {
			touchButton10,
			touchButton,
			touchButton9,
			touchButton8,
			touchButton2,
			touchButton3,
			touchButton4,
			jumpButton,
		}
		for _, button in pairs(buttons) do
			if button then
				button.Active = false
			end
		end
	end

	currentTouchButton = touchButton10

	return touchGui, touchButton10
end

local function applyCustomPositions()
	local staminaDisplay = HUDService:GetElement("StaminaDisplay")
	local abilityDisplay = HUDService:GetElement("AbilityDisplay")

	local staminaButton = MobileControls.EditData.StaminaButton
	if staminaDisplay then
		if staminaButton then
			local v = staminaButton[2]
			if typeof(v) == "table" then
				v = UDim2.new(v[1], v[2], v[3], v[4])
			end
			staminaDisplay:SetCustomPosition(touchPosToScreenPos(v))
		else
			staminaDisplay:SetCustomPosition(nil)
		end
		staminaDisplay:SetDynamicStaminaEnabled(peek(Settings.Controls.DynamicStaminaUI))
		if staminaButton then
			staminaDisplay:SetUIScale(staminaButton[1] or 1)
		else
			staminaDisplay:SetUIScale(1)
		end
	end

	local abilityButton = MobileControls.EditData.AbilityButton
	if abilityDisplay then
		if abilityButton then
			local v = abilityButton[2]
			if typeof(v) == "table" then
				v = UDim2.new(v[1], v[2], v[3], v[4])
			end
			abilityDisplay:SetCustomPosition(touchPosToScreenPos(v))
		else
			abilityDisplay:SetCustomPosition(nil)
		end
		if abilityButton then
			abilityDisplay:SetUIScale(abilityButton[1] or 1)
		else
			abilityDisplay:SetUIScale(1)
		end
	end
end

function MobileControls:MakeButtons()
	MobileControls.Hidden = false
	local generate = Generate()
	folder.Parent = generate
	applyCustomPositions()
	if not flag2 then
		flag2 = true
		local _playerGui = game.Players.LocalPlayer.PlayerGui

		local dynamicThumbstickFrame = generate.TouchControlFrame.DynamicThumbstickFrame
		local _thumbstickStart = dynamicThumbstickFrame.ThumbstickStart

		dynamicThumbstickFrame.Size = UDim2.new(0.35, 0, 0.5, 0)
		dynamicThumbstickFrame.Position = UDim2.new(0, 0, 0.5, 0)

		local valuesByKey = {}

		local count = 0

		local v
		local v2, v3, v4

		local function GetCameraLookVector()
			return game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame.lookVector or Vector3.zAxis
		end

		local _ = Vector2.new(0, 0)

		local _ = Vector2.new(0.029688050576423545, 0.010602875205865551)

		local function isInThumbstickArea(position: Vector3): boolean
			local playerGui = game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			local touchGui = playerGui and playerGui:FindFirstChild("TouchGui")
			local touchControlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
			local thumbstickFrame = touchControlFrame and touchControlFrame:FindFirstChild("ThumbstickFrame")

			if not generate.TouchControlFrame.ThumbstickFrame.Visible then
				return false
			end

			if not thumbstickFrame then
				return false
			end

			if not touchGui.Enabled then
				return false
			end

			local absolutePosition = thumbstickFrame.AbsolutePosition
			local position2 = absolutePosition + thumbstickFrame.AbsoluteSize

			return position.X >= absolutePosition.X
				and position.Y >= absolutePosition.Y
				and position.X <= position2.X
				and position.Y <= position2.Y
		end

		local function isInDynamicThumbstickArea(position: Vector3): boolean
			local playerGui = game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			local touchGui = playerGui and playerGui:FindFirstChild("TouchGui")
			local touchControlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
			local dynamicThumbstickFrame = touchControlFrame
				and touchControlFrame:FindFirstChild("DynamicThumbstickFrame")

			if not generate.TouchControlFrame.DynamicThumbstickFrame.Visible then
				return false
			end

			if not dynamicThumbstickFrame then
				return false
			end

			if not touchGui.Enabled then
				return false
			end

			local absolutePosition = dynamicThumbstickFrame.AbsolutePosition
			local position2 = absolutePosition + dynamicThumbstickFrame.AbsoluteSize

			return position.X >= absolutePosition.X
				and position.Y >= absolutePosition.Y
				and position.X <= position2.X
				and position.Y <= position2.Y
		end

		local function AdjustTouchSensitivity(input, vector)
			local cframe = game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame
			if not cframe then
				return vector
			end
			local eulerAnglesYXZ = cframe:ToEulerAnglesYXZ()

			local v = 2.1
			if eulerAnglesYXZ > math.rad(30) and input.Y < 0 then
				local v5 = (eulerAnglesYXZ - math.rad(30)) / math.rad(50)
				v5 = 1 - (1 - v5) ^ 3

				v = 2.1 - v5 * 1.6
			elseif eulerAnglesYXZ < math.rad(-15) and input.Y > 0 then
				local v5 = (eulerAnglesYXZ - math.rad(-15)) / math.rad(-65)
				v5 = 1 - (1 - v5) ^ 3

				v = 2.1 - v5 * 1.6
			end

			return Vector2.new(vector.X, vector.Y * v)
		end

		local input
		local inputs = {}
		local byInput = {}

		local function OnTouchChanged(input2, gameProcessed)
			if input2 == currentInput then
				return
			end

			if valuesByKey[input2] == nil then
				valuesByKey[input2] = gameProcessed
				if not gameProcessed then
					input = input2
					table.insert(inputs, input2)
					byInput[input2] = {}
					v = nil
					v2 = nil
					v3 = nil
					v4 = false
					count += 1
				end
			end

			if count >= 1 then
				if valuesByKey[input2] == false then
					if input == input2 then
						if not byInput[input2][1] then
							byInput[input2][1] = input2.Position
						end
						if not byInput[input2][2] then
							byInput[input2][2] = byInput[input2][1]
						end
						local vector = input2.Position - byInput[input2][2]

						local sensitivity = CameraController:GetSensitivity()
						local product = CameraController:GetMagnificationSensitivity() * sensitivity

						vector = Vector2.new(
							vector.X * product,
							vector.Y * UserSettings().GameSettings:GetCameraYInvertValue() * product
						)

						CameraController.X = (CameraController.X - vector.X / 150 * 1) % (2 * math.pi)
						CameraController.Y = math.min(math.max(CameraController.Y - vector.Y / 150 * 1, -1.4), 1.4)
					else
						if not byInput[input2][1] then
							byInput[input2][1] = input2.Position
						end
						if not byInput[input2][2] then
							byInput[input2][2] = byInput[input2][1]
						end
						local vector = input2.Position - byInput[input2][2]

						CameraController.X = (CameraController.X - vector.X / 150 * 1) % (2 * math.pi)
						CameraController.Y = math.min(math.max(CameraController.Y - vector.Y / 150 * 1, -1.4), 1.4)
					end
					byInput[input2][2] = input2.Position
				end
			else
				v = nil
				v2 = nil
				v3 = nil
				v4 = false
			end
			if count == 2 then
				local keys = {}
				for key, value in pairs(valuesByKey) do
					if not value then
						table.insert(keys, key)
					end
				end
				if #keys == 2 then
					local distance = (keys[1].Position - keys[2].Position).magnitude
					if startingDiff and pinchBeginZoom then
						local value = distance / math.max(0.01, startingDiff)
						local _ = math.clamp(value, 0.1, 10)
					else
						startingDiff = distance
						pinchBeginZoom = 0.5
					end
				end
			else
				startingDiff = nil
				pinchBeginZoom = nil
			end
		end

		local flag
		local currentInput3

		local function touchBegan(input, gameProcessed: boolean)
			assert(input.UserInputType == Enum.UserInputType.Touch)
			assert(input.UserInputState == Enum.UserInputState.Begin)

			if currentInput == nil and isInDynamicThumbstickArea(input.Position) and not gameProcessed then
				currentInput = input
				return
			end

			if currentInput2 == nil and isInThumbstickArea(input.Position) then
				currentInput2 = input
			end
		end

		local function OnTouchEnded(input2, _)
			if input2 == currentInput3 and flag then
				flag = false
				WeaponController.MobileShootDown = false
			end

			if valuesByKey[input2] == false then
				if count == 1 then
					v = nil
					v2 = nil
					v3 = nil
					v4 = false
				elseif count == 2 then
					startingDiff = nil
					pinchBeginZoom = nil
				end
			end

			if valuesByKey[input2] ~= nil and valuesByKey[input2] == false then
				count -= 1
				local index = table.find(inputs, input2)
				if index then
					table.remove(inputs, index)
					byInput[input2] = nil
				end
				if input == input2 and #inputs >= 1 then
					v = nil
					v2 = nil
					v3 = nil
					v4 = false
					input = inputs[#inputs]
				end
			end
			valuesByKey[input2] = nil

			if input2 == currentInput then
				currentInput = nil
			end
			if input2 == currentInput2 then
				currentInput2 = nil
			end
		end
		local function positionIntersectsGuiObject(position, currentTouchButton): boolean -- 1 equivalent call inferred from this helper
			return position.X < currentTouchButton.AbsolutePosition.X + currentTouchButton.AbsoluteSize.X
				and position.X > currentTouchButton.AbsolutePosition.X
				and position.Y < currentTouchButton.AbsolutePosition.Y + currentTouchButton.AbsoluteSize.Y
				and position.Y > currentTouchButton.AbsolutePosition.Y
		end

		UserInputService.InputBegan:connect(function(input, gameProcessed)
			if
				input.UserInputType == Enum.UserInputType.Touch
				and currentTouchButton
				and positionIntersectsGuiObject(input.Position, currentTouchButton) -- inferred equivalent call
				and not flag
				and currentTouchButton.Visible
			then
				flag = true
				currentInput3 = input
				WeaponController.MobileShootDown = true
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End and flag and currentInput3 == input then
						flag = false
						WeaponController.MobileShootDown = false
					end
				end)
			elseif input.UserInputType == Enum.UserInputType.Touch then
				touchBegan(input, gameProcessed)
			end
		end)
		UserInputService.InputChanged:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchChanged(input, gameProcessed)
			end
		end)
		UserInputService.InputEnded:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Touch then
				OnTouchEnded(input, gameProcessed)
			end
		end)
	end
end

function MobileControls:HideCreatedButtons()
	MobileControls.Hidden = true
	folder.Parent = nil
end

function MobileControls:Show()
	if touchGui then
		if not flag2 then
			MobileControls:MakeButtons()
		end
		touchGui.Enabled = true
	end
	MobileControls.IsShowing = true
end

function MobileControls:Hide()
	if touchGui then
		touchGui.Enabled = false
	end
	MobileControls.IsShowing = false
end

BindUtil.InputMethodChanged:Connect(function(kind: string)
	if kind == "Touch" and not touchGui then
		touchGui = game.Players.LocalPlayer.PlayerGui:WaitForChild("TouchGui")
	end
end)
if game.UserInputService.TouchEnabled and not touchGui then
	touchGui = game.Players.LocalPlayer.PlayerGui:WaitForChild("TouchGui")
end

Settings.SettingsChanged:Connect(function(list)
	if list and list[1] == "Controls" then
		if list[2] == "MobileSelectionMode" then
			if flag2 and not flag then
				folder:ClearAllChildren()
				MobileControls:MakeButtons()
			end
		elseif list[2] == "DynamicStaminaUI" then
			local staminaDisplay = HUDService:GetElement("StaminaDisplay")
			if staminaDisplay then
				staminaDisplay:SetDynamicStaminaEnabled(peek(Settings.Controls.DynamicStaminaUI))
			end
		elseif list[2] == "ShowEditButton" and flag2 and not flag then
			local editButton = folder:FindFirstChild("EditButton")
			if editButton then
				setBaseVisible(editButton, peek(Settings.Controls.ShowEditButton)) -- inferred equivalent call
			end
		end
	end
end)

function MobileControls:SetButtonsSuppressed(key: string, items)
	dict[key] = if items and next(items) then items else nil
	for _, child in folder:GetChildren() do
		local baseVisible = child:GetAttribute("BaseVisible")
		if baseVisible ~= nil then
			child.Visible = baseVisible and not isSuppressed(child.Name) -- inferred equivalent call
		end
	end
	local touchControlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
	local jumpButton = touchControlFrame and touchControlFrame:FindFirstChild("JumpButton")
	if jumpButton then
		jumpButton.Visible = not isSuppressed("JumpButton") -- inferred equivalent call
	end
end

function MobileControls:AddActionButton(name: string, text: string, position: UDim2, onMouseButton1Down)
	if not touchGui or not touchGui:FindFirstChild("TouchControlFrame") or not folder.Parent then
		return nil
	end
	MobileControls:RemoveActionButton(name)
	local touchButton, imageLabelClone, textLabelClone = createTouchButton(name, "", text)
	touchButton.AnchorPoint = Vector2.new(0.5, 0.5)
	touchButton.Position = position
	imageLabelClone.Visible = false
	textLabelClone.Visible = true
	touchButton.MouseButton1Down:Connect(onMouseButton1Down)
	touchButton.Parent = folder
	setBaseVisible(touchButton, true) -- inferred equivalent call
	return touchButton
end

function MobileControls:RemoveActionButton(childName: string)
	local child = folder:FindFirstChild(childName)
	if child then
		child:Destroy()
	end
end

function MobileControls:EnterEditMode()
	if flag2 and not flag then
		Generate(true)
	end
end

return MobileControls