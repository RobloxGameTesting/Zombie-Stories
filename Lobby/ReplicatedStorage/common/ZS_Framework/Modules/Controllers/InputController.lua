local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = script.Parent.Parent:WaitForChild("Classes")
local Utils = script.Parent.Parent:WaitForChild("Utils")
local Controllers = script.Parent.Parent:WaitForChild("Controllers")
local GuiService = game:GetService("GuiService")
local common = ReplicatedStorage.common

local peek = require(ReplicatedStorage.Packages.Fusion).peek
local BindUtil = require(common:WaitForChild("BindUtil"))
local WeaponController = require(Controllers:WaitForChild("WeaponController"))
local LocalPlayerController = require(Controllers:WaitForChild("LocalPlayerController"))
local CameraController = require(Controllers.CameraController)
local HUDService = require(common:WaitForChild("HUDService"))
local Settings = require(common.Settings)
local Binding = require(common.Settings.Binding)
local ProximityPromptZS = require(common.ProximityPromptZS)
local HUDOverlayController = require(Controllers:WaitForChild("HUDOverlayController"))
local NVGs = require(Classes.Viewmodel.ViewmodelUtils:WaitForChild("NVGs"))
local QuickChatController = require(Controllers.QuickChatController)
local GamepadService = game:GetService("GamepadService")

local v = false
local inputMethod = BindUtil.getInputMethod()

local flag = false
local onVisibilityChanged

local InputController = {}

local v2

local function getDialogueSystem() -- 3 equivalent calls inferred from this helper
	if v2 == nil then
		local dialogueSystem = common:FindFirstChild("DialogueSystem")
		if not dialogueSystem or not dialogueSystem:IsA("ModuleScript") then
			return nil
		end
		local success, result = pcall(require, dialogueSystem)
		if not success then
			return nil
		end
		v2 = result
	end
	return v2
end

local function isDialogueBlockingGameplayInput() -- 4 equivalent calls inferred from this helper
	local dialogueSystem = getDialogueSystem() -- inferred equivalent call
	if not dialogueSystem then
		return false
	end
	if dialogueSystem.BlocksGameplayInput then
		return dialogueSystem.BlocksGameplayInput()
	end
	return dialogueSystem.IsActive()
end

local function isDialogueActive() -- 4 equivalent calls inferred from this helper
	local dialogueSystem = getDialogueSystem() -- inferred equivalent call
	return dialogueSystem ~= nil and dialogueSystem.IsActive and dialogueSystem.IsActive()
end

function InputController:Init()
	local dialogueSystem = getDialogueSystem() -- inferred equivalent call
	if dialogueSystem and dialogueSystem.ActiveChanged then
		dialogueSystem.ActiveChanged:Connect(function()
			onVisibilityChanged()

			if flag and not isDialogueActive() then -- inferred equivalent call
				GamepadService:EnableGamepadCursor(nil)
			end
		end)
	end

	BindUtil.new("Reload", function(_, flag)
		if BindUtil.getInputMethod() == "Gamepad" and ProximityPromptZS.openedPrompt ~= nil then
			return
		end
		if not flag and not isDialogueBlockingGameplayInput() then -- inferred equivalent call
			WeaponController:Reload()
		end
	end)

	BindUtil.new("Swap", function(p, flag, input)
		if not flag and not isDialogueBlockingGameplayInput() then -- inferred equivalent call
			if input then
				local actionBinds = BindUtil.getActionBinds("OffHandUse")
				if actionBinds and actionBinds[input.KeyCode] then
					return
				end
			end
			WeaponController:SwapWeapon(p)
		end
	end)

	BindUtil.new("XboxSwap", function(kind, flag)
		if not flag and not isDialogueBlockingGameplayInput() then -- inferred equivalent call
			if peek(Settings.Controls.GamepadSelectionMode) == 2 then
				local dPadSelection = HUDService:GetElement("DPadSelection")
				if dPadSelection then
					local interact = dPadSelection:Interact(kind)
					if interact then
						WeaponController:SwapWeapon(dPadSelection:GetHotbarSlot(interact), nil)
					end
				end
			else
				local sign = if kind == "Left" then -1 else 1
				WeaponController:SwapWeaponXbox(sign)
			end
		end
	end)

	BindUtil.new("PrimaryAttack", function(_, flag)
		if not flag then
			WeaponController.PrimaryAttackDown = true
		end
	end, function(_, _)
		WeaponController.PrimaryAttackDown = false
	end)

	BindUtil.new("SecondaryAttack", function(_, flag)
		if not flag then
			WeaponController.SecondaryAttackDown = true
		end
	end, function(_, _)
		WeaponController.SecondaryAttackDown = false
	end)

	BindUtil.new("ToggleSecondaryAttack", function(_, flag)
		if not flag then
			WeaponController.SecondaryAttackDown = not WeaponController.SecondaryAttackDown
		end
	end)

	BindUtil.new("Firemode", function(_, flag)
		if not flag then
			WeaponController:CycleFiremode()
		end
	end)

	BindUtil.new("QuickMeleeAndBlock", function(_, flag)
		if not flag then
			LocalPlayerController.BlockPressed = true
		end
	end, function(_, _)
		LocalPlayerController.BlockPressed = false
	end)

	BindUtil.new("OffHandUse", function(_, flag)
		if not flag then
			LocalPlayerController.OffHandPressed = true
			WeaponController:UseOffHand()
		end
	end, function(_, _)
		LocalPlayerController.OffHandPressed = false
		WeaponController:CancelOffHand()
	end)

	local function startSprint() -- 2 equivalent calls inferred from this helper
		WeaponController.SecondaryAttackDown = false
		LocalPlayerController.CrouchPressed = false
		LocalPlayerController.PronePressed = false
		if LocalPlayerController.States.Sliding then
			LocalPlayerController.RequestCancel = true
		end
	end

	BindUtil.new("SprintHold", function(_, flag)
		if not flag then
			LocalPlayerController.SprintPressed = true
			startSprint() -- inferred equivalent call
		end
	end, function(_, _)
		LocalPlayerController.SprintPressed = false
	end)

	BindUtil.new("SprintToggle", function(_, flag)
		if not flag then
			LocalPlayerController.SprintPressed = not LocalPlayerController.SprintPressed
			if LocalPlayerController.SprintPressed then
				startSprint() -- inferred equivalent call
			end
		end
	end)

	BindUtil.new("Thirdperson", function(_, flag)
		if not CameraController.Enabled then
			return
		end
		if not flag or BindUtil.getInputMethod() == "Gamepad" then
			LocalPlayerController.TPPressed = true
		end
	end, function(_, _)
		LocalPlayerController.TPPressed = false
	end)

	BindUtil.new("CrouchToggle", function(_, flag)
		if not flag then
			LocalPlayerController.CrouchPressed = not LocalPlayerController.CrouchPressed
		end
	end)

	local running

	BindUtil.new("CrouchProneToggle", function(_, flag)
		if not flag then
			running = true
			task.spawn(function()
				local elapsed = 0
				while running and elapsed < 0.25 do
					elapsed += task.wait()
				end
				if elapsed < 0.25 then
					LocalPlayerController.CrouchPressed = not LocalPlayerController.CrouchPressed
				else
					LocalPlayerController.PronePressed = not LocalPlayerController.PronePressed
				end
			end)
		end
	end, function(_, _)
		running = false
	end)

	BindUtil.new("DiveAndProneToggle", function(_, flag)
		if not flag and not LocalPlayerController.States.Diving then
			LocalPlayerController.PronePressed = not LocalPlayerController.PronePressed
		end
	end)

	BindUtil.new("CrouchHold", function(_, flag)
		if not flag then
			LocalPlayerController.CrouchPressed = true
		end
	end, function(_, _)
		LocalPlayerController.CrouchPressed = false
	end)

	BindUtil.new("ProneToggle", function(_, flag)
		if not flag and not LocalPlayerController.States.Diving then
			LocalPlayerController.PronePressed = not LocalPlayerController.PronePressed
		end
	end)

	BindUtil.new("LeaderboardToggle", function(_, flag: boolean)
		if not flag then
			HUDOverlayController:SetVisible(not HUDOverlayController:IsVisible())
		end
	end)

	BindUtil.new("LeaderboardHold", function(_, flag: boolean)
		if not flag then
			HUDOverlayController:SetVisible(true)
		end
	end, function(_, _: boolean)
		HUDOverlayController:SetVisible(false)
	end)

	BindUtil.new("ToggleControlHints", function(_, flag: boolean)
		if flag then
			return
		end

		local controlHints = HUDService:GetElement("ControlHints")
		if controlHints then
			controlHints:Toggle()
		end
	end)

	BindUtil.new("VirtualCursor", function(_, flag: boolean)
		if not workspace:FindFirstChild("Values") then
			return
		end

		if not workspace.Values:FindFirstChild("IsLobby") then
			return
		end

		if not workspace.Values.IsLobby.Value then
			return
		end

		if flag then
			return
		end

		if GamepadService.GamepadCursorEnabled then
			game.GamepadService:DisableGamepadCursor()
		else
			game.GamepadService:EnableGamepadCursor(nil)
		end
	end, function() end)

	NVGs.Init()

	BindUtil.new("NVGToggle", function(_, flag: boolean)
		if not flag then
			if
				workspace:FindFirstChild("Values")
				and workspace.Values:FindFirstChild("IsLobby")
				and workspace.Values.IsLobby.Value == true
			then
				return
			end

			NVGs.ToggleActivate()
		end
	end)

	QuickChatController.Init()

	BindUtil.new("QuickChat", function(_, flag: boolean)
		if not flag and not isDialogueBlockingGameplayInput() then -- inferred equivalent call
			if
				workspace:FindFirstChild("Values")
				and workspace.Values:FindFirstChild("IsLobby")
				and workspace.Values.IsLobby.Value == true
			then
				return
			end

			QuickChatController.Toggle(BindUtil.getInputMethod() == "Gamepad")
		end
	end)

	local UserInputService = game:GetService("UserInputService")

	local endTime = os.clock() + 1
	local endTime2 = 0

	UserInputService.JumpRequest:Connect(function()
		if not LocalPlayerController.MovementEnabled then
			return
		end
		if LocalPlayerController.States.Sliding then
			LocalPlayerController.RequestSlideJump = true
		else
			local humanoid = LocalPlayerController.humanoid.Humanoid
			if LocalPlayerController.States.IsDead or LocalPlayerController.States.IsDowned then
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
				return
			end
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)

			if humanoid.Sit or humanoid.SeatPart ~= nil then
				if endTime2 > os.clock() then
					return
				end
				endTime2 = os.clock() + 0.1
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				humanoid.Jump = true
				return
			end
			if not LocalPlayerController.States.Diving then
				if LocalPlayerController.PronePressed then
					LocalPlayerController.PronePressed = false
					LocalPlayerController.CrouchPressed = true
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
				elseif LocalPlayerController.CrouchPressed then
					LocalPlayerController.CrouchPressed = false
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
				else
					LocalPlayerController.RequestVault = true
					if humanoid.FloorMaterial == Enum.Material.Air or endTime > os.clock() then
						humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
						return
					end
					endTime = os.clock() + 0.05
					humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end
		end
	end)
end

task.spawn(function()
	if not workspace:FindFirstChild("Values") then
		return
	end

	if not workspace.Values:FindFirstChild("IsLobby") then
		return
	end

	if not workspace.Values.IsLobby.Value then
		return
	end

	GuiService.GuiNavigationEnabled = false
	GuiService.AutoSelectGuiEnabled = false

	flag = true
	if not isDialogueActive() then -- inferred equivalent call
		GamepadService:EnableGamepadCursor(nil)
	end
end)

function InputController:SetupBinds()
	BindUtil.unbindAllActions()

	BindUtil.bind(Enum.KeyCode.One, "Swap", 1)
	BindUtil.bind(Enum.KeyCode.Two, "Swap", 2)
	BindUtil.bind(Enum.KeyCode.Three, "Swap", 3)
	BindUtil.bind(Enum.KeyCode.Four, "Swap", 4)
	BindUtil.bind(Enum.KeyCode.Five, "Swap", 5)
	BindUtil.bind(Enum.KeyCode.Six, "Swap", 6)
	BindUtil.bind(Enum.KeyCode.Seven, "Swap", 7)
	BindUtil.bind(Enum.KeyCode.Eight, "Swap", 8)
	BindUtil.bind(Enum.KeyCode.Nine, "Swap", 9)
	BindUtil.bind(Enum.KeyCode.Zero, "Swap", 0)

	BindUtil.bind(Enum.KeyCode.DPadLeft, "XboxSwap", "Left")
	BindUtil.bind(Enum.KeyCode.DPadRight, "XboxSwap", "Right")
	if peek(Settings.Controls.GamepadSelectionMode) == 2 then
		BindUtil.bind(Enum.KeyCode.DPadUp, "XboxSwap", "Up")
		BindUtil.bind(Enum.KeyCode.DPadDown, "XboxSwap", "Down")
	end

	BindUtil.bind(Enum.KeyCode.ButtonSelect, "VirtualCursor", "Select")

	for k, bind in Settings.Controls.Binds do
		for _, v in bind do
			BindUtil.bind(v, k)
		end
	end
end

onVisibilityChanged = function()
	if (not HUDService.Visible or v) and inputMethod == "Gamepad" and not isDialogueActive() then -- inferred equivalent call
		game.GamepadService:EnableGamepadCursor(nil)
	else
		game.GamepadService:DisableGamepadCursor()
	end
end

Binding.BindingChanged:Connect(function(p, _, p2, p3)
	BindUtil.unbindActionInput(p, p2)
	if p3 then
		BindUtil.bind(p3, p)
	end
end)

BindUtil.InputMethodChanged:Connect(function(inputMethod2: string)
	inputMethod = inputMethod2
	WeaponController:SetInputMethod(inputMethod2)
	onVisibilityChanged()

	if flag and not isDialogueActive() then -- inferred equivalent call
		GamepadService:EnableGamepadCursor(nil)
	end
end)

Settings.OpenChanged:Connect(function(flag: boolean)
	v = flag
	onVisibilityChanged()
end)

HUDService.VisibilityChanged:Connect(onVisibilityChanged)

Settings.SettingsChanged:Connect(function(list)
	if list and list[1] == "Controls" and list[2] == "GamepadSelectionMode" then
		if peek(Settings.Controls.GamepadSelectionMode) == 2 then
			BindUtil.bind(Enum.KeyCode.DPadUp, "XboxSwap", "Up")
			BindUtil.bind(Enum.KeyCode.DPadDown, "XboxSwap", "Down")
		else
			BindUtil.unbindActionInput("XboxSwap", Enum.KeyCode.DPadUp)
			BindUtil.unbindActionInput("XboxSwap", Enum.KeyCode.DPadDown)
		end
	end
end)

return InputController