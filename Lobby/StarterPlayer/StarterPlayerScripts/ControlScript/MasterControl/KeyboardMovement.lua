local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local StarterPlayer = game:GetService("StarterPlayer")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local KeyboardMovement = {}

while not Players.LocalPlayer do
	task.wait()
end
local LocalPlayer = Players.LocalPlayer
local humanoid
local inputBeganConnection
local textBoxFocusReleasedConnection
local textBoxFocusedConnection
local windowFocusReleasedConnection

local parentModule = require(script.Parent)
local vector3 = Vector3.zero

local function getHumanoid()
	local character = LocalPlayer and LocalPlayer.Character
	if character then
		if humanoid and humanoid.Parent == character then
			return humanoid
		end
		humanoid = nil
		for _, humanoid2 in pairs(character:GetChildren()) do
			if humanoid2:IsA("Humanoid") then
				humanoid = humanoid2
				return humanoid
			end
		end
	end
end

function KeyboardMovement:Enable()
	if not UserInputService.KeyboardEnabled then
		return
	end

	local v = 0
	local v2 = 0
	local v3 = 0
	local v4 = 0

	local function fn(userInputState) -- 4 equivalent calls inferred from this helper
		if userInputState == Enum.UserInputState.Cancel then
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.zero
		else
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.new(v3 + v4, 0, v + v2)
			parentModule:AddToPlayerMovement(vector3)
		end
	end

	local function fn2(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			v = -1
		elseif userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
			v = 0
		end
		fn(userInputState) -- inferred equivalent call
	end

	local function fn3(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			v2 = 1
		elseif userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
			v2 = 0
		end
		fn(userInputState) -- inferred equivalent call
	end

	local function fn4(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			v3 = -1
		elseif userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
			v3 = 0
		end
		fn(userInputState) -- inferred equivalent call
	end

	local function fn5(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			v4 = 1
		elseif userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
			v4 = 0
		end
		fn(userInputState) -- inferred equivalent call
	end

	local function fn6(_, userInputState, _)
		parentModule:SetIsJumping(userInputState == Enum.UserInputState.Begin)
	end

	ContextActionService:BindActionToInputTypes("forwardMovement", fn2, false, Enum.PlayerActions.CharacterForward)
	ContextActionService:BindActionToInputTypes("backwardMovement", fn3, false, Enum.PlayerActions.CharacterBackward)
	ContextActionService:BindActionToInputTypes("leftMovement", fn4, false, Enum.PlayerActions.CharacterLeft)
	ContextActionService:BindActionToInputTypes("rightMovement", fn5, false, Enum.PlayerActions.CharacterRight)
	ContextActionService:BindActionToInputTypes("jumpAction", fn6, false, Enum.PlayerActions.CharacterJump)

	local function onFocusReleased()
		local humanoid = getHumanoid()
		if humanoid then
			parentModule:AddToPlayerMovement(-vector3)
			vector3 = Vector3.zero
			v, v2, v3, v4 = 0, 0, 0, 0
			parentModule:SetIsJumping(false)
		end
	end

	local function onTextFocusGained(_)
		parentModule:SetIsJumping(false)
	end

	inputBeganConnection = UserInputService.InputBegan:connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Backspace and not gameProcessed then
			local humanoid = getHumanoid()
			if humanoid and (humanoid.Sit or humanoid.PlatformStand) then
				parentModule:DoJump()
			end
		end
	end)

	textBoxFocusReleasedConnection = UserInputService.TextBoxFocusReleased:connect(onFocusReleased)
	textBoxFocusedConnection = UserInputService.TextBoxFocused:connect(onTextFocusGained)

	windowFocusReleasedConnection = UserInputService.WindowFocusReleased:connect(onFocusReleased)
end

function KeyboardMovement:Disable()
	ContextActionService:UnbindAction("forwardMovement")
	ContextActionService:UnbindAction("backwardMovement")
	ContextActionService:UnbindAction("leftMovement")
	ContextActionService:UnbindAction("rightMovement")
	ContextActionService:UnbindAction("jumpAction")

	if inputBeganConnection then
		inputBeganConnection:disconnect()
		inputBeganConnection = nil
	end
	if textBoxFocusReleasedConnection then
		textBoxFocusReleasedConnection:disconnect()
		textBoxFocusReleasedConnection = nil
	end
	if textBoxFocusedConnection then
		textBoxFocusedConnection:disconnect()
		textBoxFocusedConnection = nil
	end
	if windowFocusReleasedConnection then
		windowFocusReleasedConnection:disconnect()
		windowFocusReleasedConnection = nil
	end

	parentModule:AddToPlayerMovement(-vector3)
	vector3 = Vector3.zero
	parentModule:SetIsJumping(false)
end

return KeyboardMovement