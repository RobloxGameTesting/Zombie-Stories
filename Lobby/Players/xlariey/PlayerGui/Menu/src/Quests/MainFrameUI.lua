local common = game.ReplicatedStorage.common
local modules = game.ReplicatedStorage.place.Modules
local TweenService = game:GetService("TweenService")

local MouseModule = require(modules.MouseModule)
local Fusion = require(common:WaitForChild("Fusion"))
local Renderer = require(common:WaitForChild("Romarkable"):WaitForChild("Renderer"))
local New = Fusion.New
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local OnChange = Fusion.OnChange
local Out = Fusion.Out
local Ref = Fusion.Ref
local Value = Fusion.Value
local Observer = Fusion.Observer
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs
local Spring = Fusion.Spring
local UISounds = require(
	common:WaitForChild("ZS_Framework"):WaitForChild("UI"):WaitForChild("UIKit"):WaitForChild("UISounds")
)

local value = Value()
local value2 = Value()
local dict = {}
local v

local function pressEffectAndClickEvent(guiObject, p, _) -- 1 equivalent call inferred from this helper
	local _ = p or guiObject.ZIndex
	local mouseEnterLeaveEvent, v, v2, _, _, v3 = MouseModule.MouseEnterLeaveEvent(guiObject)
	v2:Connect(UISounds.Click)

	return v2, nil, mouseEnterLeaveEvent, v, v3
end

local function setContent(key, content)
	local v2 = dict[key]
	if not v2 then
		v2 = Renderer({
			Position = UDim2.fromScale(0, 0),
			LayoutOrder = 1,
			ZIndex = 15,
			Text = Fusion.Value(content),
		})
		dict[key] = v2
	end

	if v then
		v.Parent = nil
	end
	v = v2
	v2.Parent = value2:get()
end

local frame = New("Frame")({
	Name = "MainFrame",
	ZIndex = 15,
	BackgroundColor3 = Color3.fromRGB(42, 57, 77),
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),

	[Children] = {
		New("UICorner")({
			Name = "UICorner",
			CornerRadius = UDim.new(0.02, 0),
		}),

		New("ScrollingFrame")({
			Name = "ScrollingFrame",
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
			ScrollBarThickness = 0,
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -30, 1, -30),

			[Ref] = value2,
		}),

		New("UIGradient")({
			Name = "UIGradient",
			Rotation = 110,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(0.5, 0.5, 0.5)),
			}),
		}),

		New("Frame")({
			Name = "Close",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 73, 73),
			ZIndex = 16,
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.055, 0.055),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			[Ref] = value,
			[Children] = {
				New("UICorner")({
					Name = "UICorner",
					CornerRadius = UDim.new(0.2, 0),
				}),

				New("Frame")({
					Name = "Fill",
					ZIndex = 16,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(49, 49, 49),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.8, 0.8),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,

					[Children] = {
						New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0.2, 0),
						}),
					},
				}),

				New("TextLabel")({
					Name = "TextLabel",
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = "X",
					ZIndex = 16,
					TextColor3 = Color3.fromRGB(255, 73, 73),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
				}),
			},
		}),
	},
})

local guiObject = value:get()

-- Functions the bytecode holds but nothing creates:
do
	local guiObject2, zIndex, parent, TweenService2 -- captured from code that is gone
	local function unused(a, b)
		local circle = Instance.new("ImageLabel")
		circle.Name = "circle"
		circle.Image = "rbxassetid://4175209485"
		circle.BackgroundTransparency = 1
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.new(0, a - guiObject2.AbsolutePosition.X, 0, b - guiObject2.AbsolutePosition.Y)
		circle.Size = UDim2.new(0, 0, 0, 0)
		circle.ZIndex = zIndex
		circle.ImageTransparency = 0.75
		circle.Parent = parent

		local v = math.max(guiObject2.AbsoluteSize.X, guiObject2.AbsoluteSize.Y) * 2.2
		local tween = TweenService2:Create(
			circle,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, v, 0, v), ImageTransparency = 1 }
		)
		tween.Completed:Connect(function()
			circle:Destroy()
		end)
		tween:Play()
	end
end

return function(p)
	pressEffectAndClickEvent(guiObject, 17):Connect(p) -- inferred equivalent call
	return frame, setContent
end