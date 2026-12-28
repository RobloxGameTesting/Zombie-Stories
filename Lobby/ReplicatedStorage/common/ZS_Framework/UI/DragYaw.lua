local UserInputService = game:GetService("UserInputService")

local DragYaw = {}

function DragYaw.bind(data)
	assert(type(data) == "table", "DragYaw.bind requires a config table")
	assert(type(data.OnChanged) == "function", "DragYaw.bind requires OnChanged")

	local surface = data.Surface
	if surface ~= nil then
		assert(typeof(surface) == "Instance" and surface:IsA("GuiObject"), "Surface must be a GuiObject")
	end

	local sensitivity = tonumber(data.Sensitivity) or 0.012
	local yaw = tonumber(data.InitialYaw) or 0
	local onChanged = data.OnChanged
	local connections = {}
	local flag = false
	local currentInput
	local position
	local flag2 = false

	local function beginDrag(input, gameProcessed)
		if not surface and gameProcessed then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag = true
			currentInput = input
			position = input.Position
		end
	end

	if surface then
		table.insert(connections, surface.InputBegan:Connect(beginDrag))
	else
		table.insert(connections, UserInputService.InputBegan:Connect(beginDrag))
	end

	table.insert(
		connections,
		UserInputService.InputChanged:Connect(function(input)
			if not flag then
				return
			end
			if input == currentInput or input.UserInputType == Enum.UserInputType.MouseMovement then
				local inputPosition = input.Position
				if position then
					yaw += (inputPosition.X - position.X) * sensitivity
					onChanged(yaw)
				end
				position = inputPosition
			end
		end)
	)

	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(input)
			if
				input == currentInput
				or input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				flag = false
				currentInput = nil
				position = nil
			end
		end)
	)

	local functions = {}

	function functions:GetYaw()
		return yaw
	end

	function functions:SetYaw(yaw2)
		yaw = tonumber(yaw2) or 0
		if not flag2 then
			onChanged(yaw)
		end
	end

	function functions:Destroy()
		if flag2 then
			return
		end
		flag2 = true
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		flag = false
		currentInput = nil
		position = nil
	end

	return functions
end

return DragYaw