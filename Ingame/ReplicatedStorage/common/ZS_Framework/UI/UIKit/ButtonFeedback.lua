local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UISounds = require(script.Parent.UISounds)

local ButtonFeedback = {}

local function getOverlay(button): (Instance?, Instance?)
	local screenGui = button:FindFirstAncestorWhichIsA("ScreenGui")
	if not screenGui then
		return nil, nil
	end

	local buttonRippleOverlay = screenGui:FindFirstChild("ButtonRippleOverlay")
	if buttonRippleOverlay and buttonRippleOverlay:IsA("Frame") then
		return buttonRippleOverlay, screenGui
	end

	local buttonRippleOverlay2 = Instance.new("Frame")
	buttonRippleOverlay2.Name = "ButtonRippleOverlay"
	buttonRippleOverlay2.Size = UDim2.fromScale(1, 1)
	buttonRippleOverlay2.BackgroundTransparency = 1
	buttonRippleOverlay2.BorderSizePixel = 0
	buttonRippleOverlay2.ClipsDescendants = false
	buttonRippleOverlay2.Active = false
	buttonRippleOverlay2.ZIndex = 1000
	buttonRippleOverlay2.Parent = screenGui
	return buttonRippleOverlay2, screenGui
end

local function getOverlayOrigin(p, guiObject) -- 1 equivalent call inferred from this helper
	if guiObject.AbsoluteSize.X > 0 then
		return guiObject.AbsolutePosition
	end
	return if p.IgnoreGuiInset then -GuiService:GetGuiInset() else Vector2.zero
end

local function screenToAbsolute(vector2: Vector2) -- 2 equivalent calls inferred from this helper
	local guiInset = GuiService:GetGuiInset()
	return vector2 - guiInset
end

function ButtonFeedback.PointerPoint()
	return screenToAbsolute(UserInputService:GetMouseLocation()) -- inferred equivalent call
end

function ButtonFeedback.PointFromMouseEvent(a: number?, b: number?)
	local x = tonumber(a)
	local y = tonumber(b)
	if x and y then
		return screenToAbsolute(Vector2.new(x, y)) -- inferred equivalent call
	end
	return nil
end

local function scaleOf(p)
	local v = 1
	local screenGui = p
	while screenGui and not screenGui:IsA("ScreenGui") do
		local uiScale = screenGui:FindFirstChildOfClass("UIScale")
		if uiScale then
			v *= uiScale.Scale
		end
		screenGui = screenGui.Parent
	end
	return if v > 0 then v else 1
end

function ButtonFeedback.Ripple(button, vector2: Vector2?, color: Color3?, value: number?, p, instance)
	local parent, v

	if instance then
		parent = instance
		v = instance:FindFirstAncestorWhichIsA("ScreenGui")
	else
		parent, v = getOverlay(button)
	end
	if not parent or not v then
		return
	end

	local vector = vector2 or ButtonFeedback.PointerPoint()
	local absolutePosition = button.AbsolutePosition
	local absoluteSize = button.AbsoluteSize

	if
		vector.X < absolutePosition.X
		or vector.Y < absolutePosition.Y
		or vector.X > absolutePosition.X + absoluteSize.X
		or vector.Y > absolutePosition.Y + absoluteSize.Y
	then
		vector = absolutePosition + absoluteSize / 2
	end
	local vector_2 = vector - getOverlayOrigin(v, parent) -- inferred equivalent call
	if instance then
		vector_2 /= scaleOf(parent)
	end
	local color2 = color or Color3.new(1, 1, 1)
	local duration = value or 0.52

	local function createRing(name: string, p: number, p2: number, transparency: number, duration: number)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset(vector_2.X, vector_2.Y)
		frame.Size = UDim2.fromOffset(p, p)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.ZIndex = button.ZIndex + 4
		frame.Parent = parent

		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color2
		uiStroke.Thickness = 1
		uiStroke.Transparency = transparency
		uiStroke.Parent = frame
		Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)

		local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(frame, tweenInfo, { Size = UDim2.fromOffset(p2, p2) })
		local uiStrokeTween = TweenService:Create(uiStroke, tweenInfo, { Transparency = 1 })
		tween.Completed:Connect(function()
			frame:Destroy()
		end)
		uiStrokeTween:Play()
		tween:Play()
	end

	createRing("ClickRippleOuter", 8, p and p.Outer or 56, 0.52, duration)
	createRing("ClickRippleInner", 4, p and p.Inner or 38, 0.68, duration * 0.82)
end

function ButtonFeedback.BindTree(instance)
	local function bind(button)
		if not button:IsA("GuiButton") or button:GetAttribute("UIKitFeedback") then
			return
		end
		if button:GetAttribute("ButtonFeedbackBound") then
			return
		end
		button:SetAttribute("ButtonFeedbackBound", true)
		button.MouseButton1Down:Connect(function()
			ButtonFeedback.Ripple(button)
		end)
		button.MouseEnter:Connect(UISounds.Hover)
	end

	for _, descendant in ipairs(instance:GetDescendants()) do
		bind(descendant)
	end
	return instance.DescendantAdded:Connect(bind)
end

return ButtonFeedback