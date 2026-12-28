local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local ShiftLockController = {}

while not Players.LocalPlayer do
	Players.PlayerAdded:wait()
end

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local controlGui
local mouseLockLabel
local inputBeganConnection
local shiftLockMode = false
local flag = false
local flag2 = false
local currentIsInFirstPerson = false

ShiftLockController.OnShiftLockToggled = Instance.new("BindableEvent")

local function isShiftLockMode() -- 3 equivalent calls inferred from this helper
	return LocalPlayer.DevEnableMouseLock
		and gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
		and LocalPlayer.DevComputerMovementMode ~= Enum.DevComputerMovementMode.ClickToMove
		and gameSettings.ComputerMovementMode ~= Enum.ComputerMovementMode.ClickToMove
		and LocalPlayer.DevComputerMovementMode ~= Enum.DevComputerMovementMode.Scriptable
end

if not UserInputService.TouchEnabled then
	shiftLockMode = isShiftLockMode() -- inferred equivalent call
end

local function onShiftLockToggled() -- 1 equivalent call inferred from this helper
	flag = not flag
	if flag then
		mouseLockLabel.Image = "rbxasset://textures/ui/mouseLock_on.png"
		mouse.Icon = "rbxasset://textures/MouseLockedCursor.png"
	else
		mouseLockLabel.Image = "rbxasset://textures/ui/mouseLock_off.png"
		mouse.Icon = ""
	end
	ShiftLockController.OnShiftLockToggled:Fire()
end

local function initialize()
	if controlGui then
		controlGui:Destroy()
		controlGui = nil
	end
	controlGui = Instance.new("ScreenGui")
	controlGui.Name = "ControlGui"

	local bottomLeftControl = Instance.new("Frame")
	bottomLeftControl.Name = "BottomLeftControl"
	bottomLeftControl.Size = UDim2.new(0, 130, 0, 46)
	bottomLeftControl.Position = UDim2.new(0, 0, 1, -46)
	bottomLeftControl.BackgroundTransparency = 1
	bottomLeftControl.Parent = controlGui

	mouseLockLabel = Instance.new("ImageButton")
	mouseLockLabel.Name = "MouseLockLabel"
	mouseLockLabel.Size = UDim2.new(0, 31, 0, 31)
	mouseLockLabel.Position = UDim2.new(0, 12, 0, 2)
	mouseLockLabel.BackgroundTransparency = 1
	mouseLockLabel.Image = flag and "rbxasset://textures/ui/mouseLock_on.png"
		or "rbxasset://textures/ui/mouseLock_off.png"
	mouseLockLabel.Visible = true
	mouseLockLabel.Parent = bottomLeftControl

	mouseLockLabel.MouseButton1Click:connect(onShiftLockToggled)

	controlGui.Parent = shiftLockMode and PlayerGui or nil
end

function ShiftLockController:IsShiftLocked()
	return shiftLockMode and flag
end

function ShiftLockController:SetIsInFirstPerson(isInFirstPerson)
	currentIsInFirstPerson = isInFirstPerson
end

local function fn(_, _, _) -- 1 equivalent call inferred from this helper
	if shiftLockMode then
		onShiftLockToggled() -- inferred equivalent call
	end
end

local function disableShiftLock() -- 4 equivalent calls inferred from this helper
	if controlGui then controlGui.Parent = nil end
	shiftLockMode = false
	mouse.Icon = ""
	if inputBeganConnection then
		inputBeganConnection:disconnect()
		inputBeganConnection = nil
	end
	flag2 = false
	ShiftLockController.OnShiftLockToggled:Fire()
end

local function onShiftInputBegan(input, gameProcessed)
	if gameProcessed then return end
	if
		input.UserInputType == Enum.UserInputType.Keyboard
		and (input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift)
	then
		fn() -- inferred equivalent call
	end
end

local function enableShiftLock() -- 4 equivalent calls inferred from this helper
	shiftLockMode = isShiftLockMode() -- inferred equivalent call
	if shiftLockMode then
		if controlGui then
			controlGui.Parent = PlayerGui
		end
		if flag then
			mouse.Icon = "rbxasset://textures/MouseLockedCursor.png"
			ShiftLockController.OnShiftLockToggled:Fire()
		end
		if not flag2 then
			inputBeganConnection = UserInputService.InputBegan:connect(onShiftInputBegan)
			flag2 = true
		end
	end
end

gameSettings.Changed:connect(function(kind)
	if kind == "ControlMode" then
		if gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch then
			enableShiftLock() -- inferred equivalent call
		else
			disableShiftLock() -- inferred equivalent call
		end
	elseif kind == "ComputerMovementMode" then
		if gameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove then
			disableShiftLock() -- inferred equivalent call
		else
			enableShiftLock() -- inferred equivalent call
		end
	end
end)

LocalPlayer.Changed:connect(function(kind)
	if kind == "DevEnableMouseLock" then
		if LocalPlayer.DevEnableMouseLock then
			enableShiftLock() -- inferred equivalent call
		else
			disableShiftLock() -- inferred equivalent call
		end
	elseif kind == "DevComputerMovementMode" then
		if
			LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.ClickToMove
			or LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
		then
			disableShiftLock() -- inferred equivalent call
		else
			enableShiftLock() -- inferred equivalent call
		end
	end
end)

LocalPlayer.CharacterAdded:connect(function(_)
	if not UserInputService.TouchEnabled then
		initialize()
	end
end)

if not UserInputService.TouchEnabled then
	initialize()
	if isShiftLockMode() then -- inferred equivalent call
		inputBeganConnection = UserInputService.InputBegan:connect(onShiftInputBegan)
		flag2 = true
	end
end

return ShiftLockController