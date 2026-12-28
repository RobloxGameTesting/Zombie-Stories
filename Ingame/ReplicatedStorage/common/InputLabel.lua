local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local common = game.ReplicatedStorage.common

local list = {}

local currentInputMethod = "MouseKeyboard"
local byActionName = {}
local useNativeControllerImages = true

local dict = {
	[Enum.KeyCode.Unknown] = "rbxassetid://4436536648",
	[Enum.KeyCode.ButtonX] = "rbxasset://textures/ui/Controls/xboxX.png",
	[Enum.KeyCode.ButtonY] = "rbxasset://textures/ui/Controls/xboxY.png",
	[Enum.KeyCode.ButtonA] = "rbxasset://textures/ui/Controls/xboxA.png",
	[Enum.KeyCode.ButtonB] = "rbxasset://textures/ui/Controls/xboxB.png",
	[Enum.KeyCode.DPadLeft] = "rbxasset://textures/ui/Controls/dpadLeft.png",
	[Enum.KeyCode.DPadRight] = "rbxasset://textures/ui/Controls/dpadRight.png",
	[Enum.KeyCode.DPadUp] = "rbxasset://textures/ui/Controls/dpadUp.png",
	[Enum.KeyCode.DPadDown] = "rbxasset://textures/ui/Controls/dpadDown.png",
	[Enum.KeyCode.ButtonSelect] = "rbxasset://textures/ui/Controls/xboxmenu.png",
	[Enum.KeyCode.ButtonStart] = "rbxasset://textures/ui/Controls/xboxView.png",
	[Enum.KeyCode.ButtonL1] = "rbxasset://textures/ui/Controls/xboxLB.png",
	[Enum.KeyCode.ButtonR1] = "rbxasset://textures/ui/Controls/xboxRB.png",
	[Enum.KeyCode.ButtonL2] = "rbxasset://textures/ui/Controls/xboxLT.png",
	[Enum.KeyCode.ButtonR2] = "rbxasset://textures/ui/Controls/xboxRT.png",
	[Enum.KeyCode.ButtonL3] = "rbxasset://textures/ui/Controls/xboxLS.png",
	[Enum.KeyCode.ButtonR3] = "rbxasset://textures/ui/Controls/xboxRS.png",
	[Enum.KeyCode.Thumbstick1] = "rbxasset://textures/ui/Controls/xboxLSDirectional.png",
	[Enum.KeyCode.Thumbstick2] = "rbxasset://textures/ui/Controls/xboxRSDirectional.png",
	[Enum.UserInputType.Touch] = "rbxasset://textures/ui/Controls/TouchTapIcon.png",
}

local texts = {
	[Enum.KeyCode.Backspace] = "rbxasset://textures/ui/Controls/backspace.png",
	[Enum.KeyCode.Return] = "rbxasset://textures/ui/Controls/return.png",
	[Enum.KeyCode.KeypadEnter] = "rbxasset://textures/ui/Controls/return.png",
	[Enum.KeyCode.LeftShift] = "rbxasset://textures/ui/Controls/shift.png",
	[Enum.KeyCode.RightShift] = "rbxasset://textures/ui/Controls/shift.png",
	[Enum.KeyCode.Tab] = "rbxasset://textures/ui/Controls/tab.png",
	[Enum.KeyCode.Quote] = "rbxasset://textures/ui/Controls/apostrophe.png",
	[Enum.KeyCode.Comma] = "rbxasset://textures/ui/Controls/comma.png",
	[Enum.KeyCode.Backquote] = "rbxasset://textures/ui/Controls/graveaccent.png",
	[Enum.KeyCode.Period] = "rbxasset://textures/ui/Controls/period.png",
	[Enum.KeyCode.Space] = "rbxasset://textures/ui/Controls/spacebar.png",
}

local dict2 = {
	[Enum.KeyCode.Escape] = "Esc",
	[Enum.KeyCode.QuotedDouble] = '"',
	[Enum.KeyCode.Hash] = "#",
	[Enum.KeyCode.Dollar] = "$",
	[Enum.KeyCode.Percent] = "%",
	[Enum.KeyCode.Ampersand] = "&",
	[Enum.KeyCode.LeftParenthesis] = "(",
	[Enum.KeyCode.RightParenthesis] = ")",
	[Enum.KeyCode.Asterisk] = "*",
	[Enum.KeyCode.Plus] = "+",
	[Enum.KeyCode.Comma] = ",",
	[Enum.KeyCode.Minus] = "-",
	[Enum.KeyCode.Period] = ".",
	[Enum.KeyCode.Slash] = "/",
	[Enum.KeyCode.Zero] = "0",
	[Enum.KeyCode.One] = "1",
	[Enum.KeyCode.Two] = "2",
	[Enum.KeyCode.Three] = "3",
	[Enum.KeyCode.Four] = "4",
	[Enum.KeyCode.Five] = "5",
	[Enum.KeyCode.Six] = "6",
	[Enum.KeyCode.Seven] = "7",
	[Enum.KeyCode.Eight] = "8",
	[Enum.KeyCode.Nine] = "9",
	[Enum.KeyCode.Colon] = ":",
	[Enum.KeyCode.Semicolon] = ";",
	[Enum.KeyCode.LessThan] = "<",
	[Enum.KeyCode.Equals] = "=",
	[Enum.KeyCode.GreaterThan] = ">",
	[Enum.KeyCode.Question] = "?",
	[Enum.KeyCode.At] = "@",
	[Enum.KeyCode.LeftBracket] = "[",
	[Enum.KeyCode.BackSlash] = "\\",
	[Enum.KeyCode.RightBracket] = "]",
	[Enum.KeyCode.Caret] = "^",
	[Enum.KeyCode.Underscore] = "_",
	[Enum.KeyCode.Backquote] = "`",
	[Enum.KeyCode.LeftCurly] = "{",
	[Enum.KeyCode.Pipe] = "|",
	[Enum.KeyCode.RightCurly] = "}",
	[Enum.KeyCode.Tilde] = "~",
	[Enum.KeyCode.Delete] = "Del",
	[Enum.KeyCode.KeypadZero] = "NP0",
	[Enum.KeyCode.KeypadOne] = "NP1",
	[Enum.KeyCode.KeypadTwo] = "NP2",
	[Enum.KeyCode.KeypadThree] = "NP3",
	[Enum.KeyCode.KeypadFour] = "NP4",
	[Enum.KeyCode.KeypadFive] = "NP5",
	[Enum.KeyCode.KeypadSix] = "NP6",
	[Enum.KeyCode.KeypadSeven] = "NP7",
	[Enum.KeyCode.KeypadEight] = "NP8",
	[Enum.KeyCode.KeypadNine] = "NP9",
	[Enum.KeyCode.KeypadPeriod] = ".",
	[Enum.KeyCode.KeypadDivide] = "/",
	[Enum.KeyCode.KeypadMultiply] = "*",
	[Enum.KeyCode.KeypadMinus] = "-",
	[Enum.KeyCode.KeypadPlus] = "+",
	[Enum.KeyCode.KeypadEnter] = "Ent",
	[Enum.KeyCode.KeypadEquals] = "=",
	[Enum.KeyCode.Up] = "↑",
	[Enum.KeyCode.Down] = "↓",
	[Enum.KeyCode.Right] = "→",
	[Enum.KeyCode.Left] = "←",
	[Enum.KeyCode.Insert] = "Ins",
	[Enum.KeyCode.Home] = "Hm",
	[Enum.KeyCode.End] = "End",
	[Enum.KeyCode.PageUp] = "PgU",
	[Enum.KeyCode.PageDown] = "PgD",
	[Enum.KeyCode.LeftShift] = "Sh",
	[Enum.KeyCode.RightShift] = "Sh",
	[Enum.KeyCode.LeftMeta] = "Me",
	[Enum.KeyCode.RightMeta] = "Me",
	[Enum.KeyCode.LeftAlt] = "Alt",
	[Enum.KeyCode.RightAlt] = "Alt",
	[Enum.KeyCode.LeftControl] = "Ctrl",
	[Enum.KeyCode.RightControl] = "Ctrl",
	[Enum.KeyCode.CapsLock] = "Caps",
	[Enum.KeyCode.NumLock] = "NL",
	[Enum.KeyCode.ScrollLock] = "SL",
	[Enum.KeyCode.LeftSuper] = "Sup",
	[Enum.KeyCode.RightSuper] = "Sup",

	[Enum.UserInputType.MouseButton1] = "M1",
	[Enum.UserInputType.MouseButton2] = "M2",
	[Enum.UserInputType.MouseButton3] = "M3",
}

local list2 = { "", "@2x", "@3x" }

local InputLabel = {}
InputLabel.__index = InputLabel

function InputLabel.new(p, iconSize: number?, color: Color3?, autoUpdate: boolean?)
	local self = {}
	setmetatable(self, InputLabel)

	local v, actionName
	if typeof(p) == "EnumItem" then
		v = p
	else
		actionName = p
	end

	if actionName then
		v = getActionInputDeviceCode(actionName)
	end

	if iconSize == nil then iconSize = 3 end
	if color == nil then color = Color3.new(1, 1, 1) end
	assert(iconSize == 1 or iconSize == 2 or iconSize == 3, "Icon size must be 1, 2, or 3 (SMALL, MEDIUM, or LARGE)")
	autoUpdate = autoUpdate or true

	local inputImage, kind = createInputImage(v, color, iconSize)
	self.Type = kind
	self.UIObject = inputImage
	self.IconSize = iconSize
	self.Color = color
	self.ActionName = actionName
	self.Transparency = 0
	self.AutoUpdate = autoUpdate or true

	table.insert(list, self)

	return self
end

function InputLabel.SetInputMethod(inputMethod: string)
	currentInputMethod = inputMethod
	for _, item in list do
		if item.AutoUpdate and item.ActionName then
			local actionInputDeviceCode = getActionInputDeviceCode(item.ActionName)
			item:_ChangeInput(actionInputDeviceCode)
		end
	end
end

function InputLabel.SetUseNativeControllerImages(useNativeControllerImages2: boolean)
	useNativeControllerImages = useNativeControllerImages2

	for _, item in list do
		if item.AutoUpdate and item.ActionName then
			local actionInputDeviceCode = getActionInputDeviceCode(item.ActionName)
			item:_ChangeInput(actionInputDeviceCode)
		end
	end
end

function InputLabel.GetUseNativeControllerImages()
	return useNativeControllerImages
end

function InputLabel.UpdateBind(actionName: string, p)
	byActionName[actionName] = p
	for _, item in list do
		if item.AutoUpdate and item.ActionName == actionName then
			local actionInputDeviceCode = getActionInputDeviceCode(item.ActionName)
			item:_ChangeInput(actionInputDeviceCode)
		end
	end
end

function InputLabel:Destroy()
	if self.UpdateConnection then
		self.UpdateConnection:Disconnect()
	end
	self.UIObject:Destroy()
	local index = table.find(list, self)
	if index then
		table.remove(list, index)
	end
end

function InputLabel:SetColor(color: Color3)
	self.Color = color
	if self.Type == "UniqueImage" then
		self.UIObject.ImageColor3 = color
	elseif self.Type == "KeyWithText" then
		self.UIObject.OutlineImageLabel.ImageColor3 = color
		self.UIObject.KeyTextLabel.TextColor3 = color
	elseif self.Type == "KeyWithImage" then
		self.UIObject.OutlineImageLabel.ImageColor3 = color
		self.UIObject.KeyImageLabel.ImageColor3 = color
	end
end

function InputLabel:SetTransparency(transparency: number)
	self.Transparency = transparency
	if self.Type == "UniqueImage" then
		self.UIObject.ImageTransparency = transparency
	elseif self.Type == "KeyWithText" then
		self.UIObject.OutlineImageLabel.ImageTransparency = transparency
		self.UIObject.KeyTextLabel.TextTransparency = transparency
	elseif self.Type == "KeyWithImage" then
		self.UIObject.OutlineImageLabel.ImageTransparency = transparency
		self.UIObject.KeyImageLabel.ImageTransparency = transparency
	end
end

function InputLabel:TweenTransparency(p: number, tweenInfo)
	local images = {}

	if self.Type == "UniqueImage" then
		table.insert(images, self.UIObject)
	elseif self.Type == "KeyWithText" then
		table.insert(images, self.UIObject.OutlineImageLabel)
		table.insert(images, self.UIObject.KeyTextLabel)
	elseif self.Type == "KeyWithImage" then
		table.insert(images, self.UIObject.OutlineImageLabel)
		table.insert(images, self.UIObject.KeyImageLabel)
	end

	local tweens = {}

	for _, image in images do
		local goal
		if image:IsA("ImageLabel") then
			goal = { ImageTransparency = p }
		else
			goal = { TextTransparency = p }
		end

		local tween = TweenService:Create(image, tweenInfo, goal)
		tween:Play()
		table.insert(tweens, tween)
	end

	return tweens
end

function InputLabel:_ChangeInput(actionInputDeviceCode)
	local iconSize = self.IconSize
	local color = self.Color

	local inputImage, kind = createInputImage(actionInputDeviceCode, color, iconSize)
	local uiObject = self.UIObject
	uiObject.BackgroundTransparency = 0.5

	local size = uiObject.Size
	local position = uiObject.Position
	local anchorPoint = uiObject.AnchorPoint
	local sizeConstraint = uiObject.SizeConstraint
	local automaticSize = uiObject.AutomaticSize
	local visible = uiObject.Visible
	inputImage.Size = size
	inputImage.Position = position
	inputImage.AnchorPoint = anchorPoint
	inputImage.SizeConstraint = sizeConstraint
	inputImage.AutomaticSize = automaticSize
	inputImage.Visible = visible
	inputImage.Parent = uiObject.Parent

	self.Type = kind
	self.UIObject = inputImage

	self:SetTransparency(self.Transparency)

	uiObject:Destroy()
end

function addSizeSuffix(text, iconSize)
	if string.sub(text, #text - 3, #text) ~= ".png" then
		return text
	end
	local text2 = string.sub(text, 1, #text - 4)
	local text3 = string.sub(text, #text - 3)
	return text2 .. list2[iconSize] .. text3
end

function createInputImage(value, color, iconSize)
	local entry = dict[value]
	if entry then
		local inputLabel = Instance.new("ImageLabel")
		inputLabel.Name = "InputLabel"
		inputLabel.BackgroundTransparency = 1
		inputLabel.ImageColor3 = color
		inputLabel.ScaleType = Enum.ScaleType.Fit

		local v = entry
		local flag = false
		if useNativeControllerImages and typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode then
			local image = UserInputService:GetImageForKeyCode(value)
			if image and image ~= "" then
				v = image
				flag = true
			end
		end

		inputLabel.Image = if flag then v else addSizeSuffix(v, iconSize)

		return inputLabel, "UniqueImage"
	end
	local inputLabel = Instance.new("Frame")
	inputLabel.Name = "InputLabel"
	inputLabel.BackgroundTransparency = 1

	local outlineImageLabel = Instance.new("ImageLabel")
	outlineImageLabel.Name = "OutlineImageLabel"
	outlineImageLabel.BackgroundTransparency = 1
	outlineImageLabel.Image = addSizeSuffix("rbxasset://textures/ui/Controls/key_single.png", iconSize)
	outlineImageLabel.ImageColor3 = color
	outlineImageLabel.Size = UDim2.new(1, 0, 1, 0)
	outlineImageLabel.Parent = inputLabel

	local text = texts[value]
	local text2

	if text then
		local keyImageLabel = Instance.new("ImageLabel")
		keyImageLabel.Name = "KeyImageLabel"
		keyImageLabel.BackgroundTransparency = 1
		keyImageLabel.Image = addSizeSuffix(text, iconSize)
		keyImageLabel.ImageColor3 = color
		keyImageLabel.Size = UDim2.new(1, 0, 1, 0)
		keyImageLabel.Parent = inputLabel

		text2 = "KeyWithImage"
	else
		local text3 = dict2[value]
		if text3 == nil then
			text3 = value.Name
		end

		local keyTextLabel = Instance.new("TextLabel")
		keyTextLabel.Name = "KeyTextLabel"
		keyTextLabel.BackgroundTransparency = 1
		keyTextLabel.FontFace = Font.new("SourceSansPro", Enum.FontWeight.Bold)
		keyTextLabel.Text = text3
		keyTextLabel.TextColor3 = color
		keyTextLabel.TextScaled = true
		keyTextLabel.Size = UDim2.new(0.8, 0, 0.8, 0)
		keyTextLabel.Position = UDim2.new(0.5, 0, 0.45, 0)
		keyTextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		keyTextLabel.Parent = inputLabel

		text2 = "KeyWithText"
	end

	return inputLabel, text2
end

function getActionInputDeviceCode(actionName: string)
	local v
	local entry = byActionName[actionName]
	if entry then
		if currentInputMethod == "MouseKeyboard" then
			local mouse = if entry.Mouse then entry.Mouse else nil

			v = mouse or (if entry.Keyboard then entry.Keyboard else nil)
		elseif currentInputMethod == "Gamepad" then
			v = if entry.Gamepad then entry.Gamepad else nil
		elseif currentInputMethod == "Touch" then
			v = Enum.UserInputType.Touch
		end
	end

	if v then return v end
	return Enum.KeyCode.Unknown
end

return InputLabel