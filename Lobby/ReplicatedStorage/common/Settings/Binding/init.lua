local BindGui = script.BindGui
local PressLabel = BindGui.PressLabel
local ClearLabel = BindGui.ClearLabel
local ConfirmationFrame = BindGui.ConfirmationFrame
local LabelFrame = ConfirmationFrame.SelectedInputFrame.LabelFrame
local UserInputService = game:GetService("UserInputService")
local common = game.ReplicatedStorage.common

local parentModule = require(script.Parent)
local DefaultSettings = require("./DefaultSettings")
local InputLabel = require(common.InputLabel)
local Signal = require(common.Signal)

local currentInputMethod = "MouseKeyboard"
local lastTime
local dict = {}
local dict2 = {
	Reload = {
		LayoutOrder = 2,
		DisplayText = "RELOAD",
		Description = nil,
	},
	PrimaryAttack = {
		LayoutOrder = 3,
		DisplayText = "PRIMARY ATTACK",
		Description = nil,
	},
	SecondaryAttack = {
		LayoutOrder = 4,
		DisplayText = "SECONDARY ATTACK",
		Description = nil,
	},
	ToggleSecondaryAttack = {
		LayoutOrder = 5,
		DisplayText = "TOGGLE SECONDARY ATTACK",
		Description = nil,
	},
	Firemode = {
		LayoutOrder = 6,
		DisplayText = "FIREMODE",
		Description = nil,
	},
	QuickMeleeAndBlock = {
		LayoutOrder = 7,
		DisplayText = "QUICK MELEE/BLOCK",
		Description = "TAP TO MELEE, HOLD TO BLOCK",
	},
	OffHandUse = {
		LayoutOrder = 8,
		DisplayText = "ABILITY/OFF-HAND",
		Description = "USE FOCUS OR OFF-HAND ITEM",
	},

	SprintHold = {
		LayoutOrder = 9,
		DisplayText = "SPRINT [HOLD]",
		Description = nil,
	},
	SprintToggle = {
		LayoutOrder = 10,
		DisplayText = "SPRINT [TOGGLE]",
		Description = nil,
	},
	CrouchHold = {
		LayoutOrder = 11,
		DisplayText = "CROUCH [HOLD]",
		Description = nil,
	},
	CrouchToggle = {
		LayoutOrder = 12,
		DisplayText = "CROUCH [TOGGLE]",
		Description = nil,
	},
	ProneToggle = {
		LayoutOrder = 13,
		DisplayText = "PRONE [TOGGLE]",
		Description = nil,
	},
	CrouchProneToggle = {
		LayoutOrder = 14,
		DisplayText = "CROUCH/PRONE [TOGGLE]",
		Description = "TAP TO CROUCH, HOLD TO PRONE",
	},

	ToggleControlHints = {
		LayoutOrder = 15,
		DisplayText = "CONTROL HINTS [TOGGLE]",
		Description = "Show or hide the control hints on the right side of the screen.",
	},
	Thirdperson = {
		LayoutOrder = 16,
		DisplayText = "THIRD PERSON",
		Description = nil,
	},
	PromptInteract = {
		LayoutOrder = 17,
		DisplayText = "INTERACT",
		Description = nil,
	},
	LeaderboardToggle = {
		LayoutOrder = 18,
		DisplayText = "LEADERBOARD [TOGGLE]",
		Description = nil,
	},
	LeaderboardHold = {
		LayoutOrder = 19,
		DisplayText = "LEADERBOARD [HOLD]",
		Description = nil,
	},
	NVGToggle = {
		LayoutOrder = 20,
		DisplayText = "NIGHT VISION GOOGLES [TOGGLE]",
		Description = nil,
	},
	QuickChat = {
		LayoutOrder = 21,
		DisplayText = "QUICK CHAT [TOGGLE]",
		Description = nil,
	},
}
local set = {
	[Enum.KeyCode.Escape] = true,
	[Enum.UserInputType.Focus] = true,
	[Enum.UserInputType.Touch] = true,
	[Enum.UserInputType.Gyro] = true,
	[Enum.UserInputType.Accelerometer] = true,
	[Enum.UserInputType.MouseMovement] = true,
}

local Binding = {}

Binding.IsBinding = false
Binding.BindingChanged = Signal.new()

function Binding.CreateSection(object)
	local section = object:Tab("BINDS")
	section:BindsHeader()

	for k, bind in parentModule.Controls.Binds do
		if not dict2[k] then
			continue
		end

		dict[k] = {}

		local guiObject = section:Bind(dict2[k].DisplayText, dict2[k].Description)
		local frame = guiObject:WaitForChild("Frame")

		guiObject.LayoutOrder = dict2[k].LayoutOrder

		for k2, buttonLabel in bind do
			local child = frame:WaitForChild(k2 .. "Button")
			setButtonLabel(child, buttonLabel)
		end

		local function setupInputDeviceButton(key: string, button) -- 3 equivalent calls inferred from this helper
			dict[k][key] = button

			button.MouseButton1Click:Connect(function()
				if not Binding.IsBinding and currentInputMethod ~= "Touch" then
					local now = os.clock()
					lastTime = now
					Binding.IsBinding = true

					BindGui.Parent = game.Players.LocalPlayer.PlayerGui
					BindGui.Enabled = true

					local nextInput = getNextInput()

					local flag = true
					if nextInput == parentModule.Controls.Binds[k][key] then
						nextInput = nil
					elseif nextInput ~= parentModule.Controls.Binds[k][key] and inputAlreadyInUse(nextInput) then
						PressLabel.Visible = false
						ClearLabel.Visible = false
						local inputLabel = InputLabel.new(nextInput, 3, nil, false)
						inputLabel.UIObject.Size = UDim2.new(1, 0, 1, 0)
						inputLabel.UIObject.Parent = LabelFrame
						ConfirmationFrame.Visible = true
						local nextInput2 = getNextInput()
						flag = nextInput2 == nextInput
						inputLabel:Destroy()
					end

					if flag then
						setBind(k, key, nextInput)
					end

					BindGui.Enabled = false
					BindGui.Parent = nil
					PressLabel.Visible = true
					ClearLabel.Visible = true
					ConfirmationFrame.Visible = false

					task.delay(1, function()
						if now == lastTime then
							Binding.IsBinding = false
						end
					end)
				end
			end)
		end

		setupInputDeviceButton("Keyboard", frame:WaitForChild("KeyboardButton")) -- inferred equivalent call
		setupInputDeviceButton("Mouse", frame:WaitForChild("MouseButton")) -- inferred equivalent call
		setupInputDeviceButton("Gamepad", frame:WaitForChild("GamepadButton")) -- inferred equivalent call
	end

	section:Button("RESET TO DEFAULT", "RESET", function()
		resetBinds()
	end, Color3.fromRGB(255, 73, 73), Color3.fromRGB(49, 49, 49), Color3.fromRGB(255, 73, 73)).LayoutOrder = 100

	return section
end

function Binding.SetInputMethod(inputMethod: string)
	currentInputMethod = inputMethod
end

function setButtonLabel(parent, buttonLabel)
	local guiObject = parent:FindFirstChildWhichIsA("GuiObject")
	if guiObject then
		guiObject:Destroy()
	end
	if buttonLabel then
		local inputLabel = InputLabel.new(buttonLabel, 3, nil, false)
		inputLabel.UIObject.AnchorPoint = Vector2.new(0.5, 0.5)
		inputLabel.UIObject.Position = UDim2.new(0.5, 0, 0.5, 0)
		inputLabel.UIObject.Size = UDim2.new(0.7, 0, 0.7, 0)
		inputLabel.UIObject.Parent = parent
	end
end

function setBind(key: string, key2: string, buttonLabel)
	local entry = parentModule.Controls.Binds[key][key2]
	parentModule.Controls.Binds[key][key2] = buttonLabel
	InputLabel.UpdateBind(key, parentModule.Controls.Binds[key])
	setButtonLabel(dict[key][key2], buttonLabel)
	Binding.BindingChanged:Fire(key, key2, entry, buttonLabel)
end

function resetBinds()
	for k, bind in parentModule.Controls.Binds do
		for _, v in { "Keyboard", "Mouse", "Gamepad" } do
			local entry = bind[v]
			local buttonLabel = DefaultSettings.Controls.Binds[k][v]
			if buttonLabel ~= entry then
				setBind(k, v, buttonLabel)
			end
		end
	end
end

function inputAlreadyInUse(nextInput): boolean
	for _, bind in parentModule.Controls.Binds do
		for _, v in bind do
			if v == nextInput then
				return true
			end
		end
	end
	return false
end

function getNextInput()
	local userInputType, keyCode
	repeat
		local input = UserInputService.InputBegan:Wait()
		userInputType = input.UserInputType
		keyCode = input.KeyCode
	until not set[userInputType] and not set[keyCode]
	return if keyCode == Enum.KeyCode.Unknown then userInputType else keyCode
end

for k, bind in parentModule.Controls.Binds do
	InputLabel.UpdateBind(k, bind)
end

Binding.BindingChanged:Connect(function(p, p2, _, p3)
	local list = { "Controls", "Binds", p, p2 }
	parentModule.SettingsChanged:Fire(list, p3)
end)

return Binding