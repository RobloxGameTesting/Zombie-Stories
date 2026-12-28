local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local TouchLayout = {
	IsTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
	ENTRY_HEIGHT = 36,
	TEXT_SIZE = 20,
	SUGGESTION_HEIGHT = 40,
	KEYBOARD_WINDOW_HEIGHT = 80,
	TAP_SLOP = 12,
	TOOLBAR_WIDTH = 72,
	TOOLBAR_BUTTON_HEIGHT = 36,
	TOOLBAR_GAP = 6,
}

function TouchLayout.GetKeyboardTop(object)
	if not TouchLayout.IsTouch then
		return nil
	end
	local y = GuiService:GetGuiInset().Y
	if UserInputService.OnScreenKeyboardVisible and UserInputService.OnScreenKeyboardPosition.Y > 0 then
		return UserInputService.OnScreenKeyboardPosition.Y - y
	end
	if object and object:IsFocused() then
		return workspace.CurrentCamera.ViewportSize.Y * 0.45 - y
	end
	return nil
end

function TouchLayout.OnKeyboardChanged(textBox, p)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(p)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(p)
	textBox.Focused:Connect(p)
	textBox.FocusLost:Connect(p)
end

function TouchLayout.ApplyToWindow(p, state, p2)
	local textBox = state.TextBox
	local textLabel = state.TextLabel
	local offset = state.UIListLayout.Padding.Offset

	state.Size = UDim2.new(1, 0, 0, TouchLayout.ENTRY_HEIGHT)
	textLabel.Size = UDim2.new(0, 0, 0, TouchLayout.ENTRY_HEIGHT)
	textLabel.TextSize = TouchLayout.TEXT_SIZE
	textBox.TextSize = TouchLayout.TEXT_SIZE

	local function fitTextBox() -- 1 equivalent call inferred from this helper
		textBox.Size = UDim2.new(1, -(textLabel.AbsoluteSize.X + offset), 0, TouchLayout.ENTRY_HEIGHT)
	end
	textLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitTextBox)
	fitTextBox() -- inferred equivalent call

	p2.Interactable = false

	p.Size = UDim2.new(p.Size.X.Scale, -(TouchLayout.TOOLBAR_WIDTH + TouchLayout.TOOLBAR_GAP), 0, p.Size.Y.Offset)
end

function TouchLayout.CreateToolbar(instance, list)
	local touchToolbar = Instance.new("Frame")
	touchToolbar.Name = "TouchToolbar"
	touchToolbar.BackgroundTransparency = 1
	touchToolbar.Visible = false
	touchToolbar.Position = UDim2.new(
		instance.Position.X.Scale + instance.Size.X.Scale,
		-TouchLayout.TOOLBAR_WIDTH,
		0,
		instance.Position.Y.Offset
	)
	touchToolbar.Size = UDim2.new(
		0,
		TouchLayout.TOOLBAR_WIDTH,
		0,
		#list * (TouchLayout.TOOLBAR_BUTTON_HEIGHT + TouchLayout.TOOLBAR_GAP)
	)

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, TouchLayout.TOOLBAR_GAP)
	uiListLayout.Parent = touchToolbar

	for layoutOrder, item in list do
		local textButton = Instance.new("TextButton")
		textButton.Name = item[1]
		textButton.LayoutOrder = layoutOrder
		textButton.BackgroundColor3 = Color3.fromRGB(59, 59, 59)
		textButton.BackgroundTransparency = 0.2
		textButton.BorderSizePixel = 0
		textButton.Font = Enum.Font.Code
		textButton.Text = item[1]
		textButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		textButton.TextSize = 18
		textButton.Size = UDim2.new(1, 0, 0, TouchLayout.TOOLBAR_BUTTON_HEIGHT)
		textButton.Activated:Connect(item[2])
		textButton.Parent = touchToolbar
	end

	touchToolbar.Parent = instance.Parent
	return touchToolbar
end

return TouchLayout