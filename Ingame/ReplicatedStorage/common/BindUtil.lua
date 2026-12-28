local UserInputService = game:GetService("UserInputService")

local Binding = require("@game/ReplicatedStorage/common/Settings/Binding")
local InputLabel = require("@game/ReplicatedStorage/common/InputLabel")
local Signal = require("@game/ReplicatedStorage/common/Signal")

local valuesByKey = {}
local inputMethod = "MouseKeyboard"

local BindUtil = {}

function BindUtil.new(key: string, activate, deactivate)
	valuesByKey[key] = {
		Activate = activate,
		Deactivate = deactivate,
		Binds = {},
	}
end

function BindUtil.bind(userInputType, key: string, p, _: string)
	p = p or key

	local value = valuesByKey[key]
	if not value then
		error("NO BIND DATA FOR " .. key)
	end

	local connection
	local inputEndedConnection

	if value.Activate then
		local function onInput(input, gameProcessed)
			if not Binding.IsBinding then
				local inputUserInputType = input.UserInputType
				local keyCode = input.KeyCode

				if keyCode == userInputType or inputUserInputType == userInputType then
					value.Activate(p, gameProcessed, input)
				end
			end
		end

		if userInputType == Enum.UserInputType.MouseWheel then
			connection = UserInputService.InputChanged:Connect(onInput)
		else
			connection = UserInputService.InputBegan:Connect(onInput)
		end
	end

	if value.Deactivate then
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input, gameProcessed)
			if not Binding.IsBinding then
				local inputUserInputType = input.UserInputType
				local keyCode = input.KeyCode

				if keyCode == userInputType or inputUserInputType == userInputType then
					value.Deactivate(p, gameProcessed, input)
				end
			end
		end)
	end

	value.Binds[userInputType] = {
		ActivateConnection = connection,
		DeactivateConnection = inputEndedConnection,
	}
end

function BindUtil.unbindAction(key: string)
	local value = valuesByKey[key]
	if value then
		for _, bind in value.Binds do
			if bind.ActivateConnection then
				bind.ActivateConnection:Disconnect()
			end
			if bind.DeactivateConnection then
				bind.DeactivateConnection:Disconnect()
			end
		end
	end
end

function BindUtil.unbindActionInput(key: string, key2)
	local value = valuesByKey[key]
	if value then
		local bind = value.Binds[key2]
		if bind then
			if bind.ActivateConnection then
				bind.ActivateConnection:Disconnect()
			end
			if bind.DeactivateConnection then
				bind.DeactivateConnection:Disconnect()
			end
		end
	end
end

function BindUtil.unbindAllActions()
	for _, value in pairs(valuesByKey) do
		for _, bind in value.Binds do
			if bind.ActivateConnection then
				bind.ActivateConnection:Disconnect()
			end
			if bind.DeactivateConnection then
				bind.DeactivateConnection:Disconnect()
			end
		end
		table.clear(value.Binds)
	end
end

function BindUtil.getActionBinds(key: string)
	if valuesByKey[key] then
		return valuesByKey[key].Binds
	end
	return nil
end

function BindUtil.getInputMethod()
	return inputMethod
end

local signal = Signal.new()
BindUtil.InputMethodChanged = signal

local function updateInputMethod(lastInputType, _: boolean)
	local previousInputMethod = inputMethod
	local value = lastInputType.Value
	if value >= 0 and value <= 4 or value == 8 then
		inputMethod = "MouseKeyboard"
	elseif value == 7 then
		inputMethod = "Touch"
	elseif value >= 12 and value <= 19 then
		inputMethod = "Gamepad"
	end

	if inputMethod ~= previousInputMethod then
		InputLabel.SetInputMethod(inputMethod)
		Binding.SetInputMethod(inputMethod)
		signal:Fire(inputMethod)
	end
end

if UserInputService.GamepadEnabled then
	inputMethod = "Gamepad"
elseif UserInputService.KeyboardEnabled and UserInputService.MouseEnabled then
	inputMethod = "MouseKeyboard"
elseif UserInputService.TouchEnabled then
	inputMethod = "Touch"
end

InputLabel.SetInputMethod(inputMethod)
Binding.SetInputMethod(inputMethod)
signal:Fire(inputMethod)

UserInputService.LastInputTypeChanged:Connect(updateInputMethod)

return BindUtil