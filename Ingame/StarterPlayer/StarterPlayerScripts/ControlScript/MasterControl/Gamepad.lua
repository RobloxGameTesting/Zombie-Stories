local Gamepad = {}

local parentModule = require(script.Parent)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local StarterPlayer = game:GetService("StarterPlayer")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local vector3 = Vector3.zero
local gamepad

local gamepadDisconnectedConnection
local gamepadConnectedConnection

while not Players.LocalPlayer do
	task.wait()
end
local LocalPlayer = Players.LocalPlayer

function assignActivateGamepad()
	local connectedGamepads = UserInputService:GetConnectedGamepads()
	if #connectedGamepads > 0 then
		for i = 1, #connectedGamepads do
			if gamepad == nil or connectedGamepads[i].Value < gamepad.Value then
				gamepad = connectedGamepads[i]
			end
		end
	end

	if gamepad == nil then
		gamepad = Enum.UserInputType.Gamepad1
	end
end

function Gamepad:Enable()
	local v = 0
	local v2 = 0
	local v3 = 0
	local v4 = 0

	local _move = LocalPlayer.Move
	local gamepadSupports = UserInputService.GamepadSupports

	local function callback(_, userInputState, input)
		if userInputState == Enum.UserInputState.Cancel then
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.zero
			return
		end

		if gamepad ~= input.UserInputType then return end
		if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then return end

		if input.Position.magnitude > 0.22 then
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.new(input.Position.X, 0, -input.Position.Y)
			parentModule:AddToPlayerMovement(vector3)
		else
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.zero
		end
	end

	local function callback2(_, userInputState, input)
		if userInputState == Enum.UserInputState.Cancel then
			parentModule:SetIsJumping(false)
			return
		end

		if gamepad ~= input.UserInputType then return end
		if input.KeyCode ~= Enum.KeyCode.ButtonA then return end

		parentModule:SetIsJumping(input.UserInputState == Enum.UserInputState.Begin)
	end

	local function fn(_) -- 4 equivalent calls inferred from this helper
		if LocalPlayer and LocalPlayer.Character then
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.new(v3 + v4, 0, v + v2)
			parentModule:AddToPlayerMovement(vector3)
		end
	end

	local function callback3(_, userInputState, input)
		if userInputState == Enum.UserInputState.End then
			v = -1
		elseif userInputState == Enum.UserInputState.Begin or userInputState == Enum.UserInputState.Cancel then
			v = 0
		end

		local _userInputType = input.UserInputType
		fn() -- inferred equivalent call
	end

	local function callback4(_, userInputState, input)
		if userInputState == Enum.UserInputState.End then
			v2 = 1
		elseif userInputState == Enum.UserInputState.Begin or userInputState == Enum.UserInputState.Cancel then
			v2 = 0
		end

		local _userInputType = input.UserInputType
		fn() -- inferred equivalent call
	end

	local function callback5(_, userInputState, input)
		if userInputState == Enum.UserInputState.End then
			v3 = -1
		elseif userInputState == Enum.UserInputState.Begin or userInputState == Enum.UserInputState.Cancel then
			v3 = 0
		end

		local _userInputType = input.UserInputType
		fn() -- inferred equivalent call
	end

	local function callback6(_, userInputState, input)
		if userInputState == Enum.UserInputState.End then
			v4 = 1
		elseif userInputState == Enum.UserInputState.Begin or userInputState == Enum.UserInputState.Cancel then
			v4 = 0
		end

		local _userInputType = input.UserInputType
		fn() -- inferred equivalent call
	end

	local function setActivateGamepad() -- 3 equivalent calls inferred from this helper
		if gamepad then
			ContextActionService:UnbindActivate(gamepad, Enum.KeyCode.ButtonR2)
		end
		assignActivateGamepad()
		if gamepad then
			ContextActionService:BindActivate(gamepad, Enum.KeyCode.ButtonR2)
		end
	end

	ContextActionService:BindAction("JumpButton", callback2, false, Enum.KeyCode.ButtonA)
	ContextActionService:BindAction("MoveThumbstick", callback, false, Enum.KeyCode.Thumbstick1)
	setActivateGamepad() -- inferred equivalent call

	if not gamepadSupports(UserInputService, gamepad, Enum.KeyCode.Thumbstick1) then
		ContextActionService:BindAction("forwardDpad", callback3, false, Enum.KeyCode.DPadUp)
		ContextActionService:BindAction("backwardDpad", callback4, false, Enum.KeyCode.DPadDown)
		ContextActionService:BindAction("leftDpad", callback5, false, Enum.KeyCode.DPadLeft)
		ContextActionService:BindAction("rightDpad", callback6, false, Enum.KeyCode.DPadRight)
	end

	gamepadDisconnectedConnection = UserInputService.GamepadDisconnected:connect(function(gamepad2)
		if gamepad ~= gamepad2 then return end

		parentModule:AddToPlayerMovement(-vector3)
		vector3 = Vector3.zero

		gamepad = nil
		setActivateGamepad() -- inferred equivalent call
	end)

	gamepadConnectedConnection = UserInputService.GamepadConnected:connect(function(_)
		if gamepad == nil then
			setActivateGamepad() -- inferred equivalent call
		end
	end)
end

function Gamepad:Disable()
	ContextActionService:UnbindAction("forwardDpad")
	ContextActionService:UnbindAction("backwardDpad")
	ContextActionService:UnbindAction("leftDpad")
	ContextActionService:UnbindAction("rightDpad")

	ContextActionService:UnbindAction("MoveThumbstick")
	ContextActionService:UnbindAction("JumpButton")
	ContextActionService:UnbindActivate(gamepad, Enum.KeyCode.ButtonR2)

	if gamepadDisconnectedConnection then gamepadDisconnectedConnection:disconnect() end
	if gamepadConnectedConnection then gamepadConnectedConnection:disconnect() end

	gamepad = nil
	parentModule:AddToPlayerMovement(-vector3)
	vector3 = Vector3.zero
	parentModule:SetIsJumping(false)
end

return Gamepad