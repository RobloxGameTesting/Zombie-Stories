local TweenService = game:GetService("TweenService")
local common = game.ReplicatedStorage.common
local modules = game.ReplicatedStorage.place.Modules
local MouseModule = require(modules.MouseModule)
local Fusion = require(common:WaitForChild("Fusion"))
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

local function pressEffectAndClickEvent(frame, p, _) -- 1 equivalent call inferred from this helper
	local _ = p or frame.ZIndex
	local mouseEnterLeaveEvent, v, v2, _, _, v3 = MouseModule.MouseEnterLeaveEvent(frame)
	v2:Connect(UISounds.Click)

	return v2, nil, mouseEnterLeaveEvent, v, v3
end

local value = Value()

local frame = New("Frame")({
	Name = "OpenChangelog",
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Color3.fromRGB(40, 59, 77),
	Position = UDim2.new(0, 156, 0.5, -42),
	Size = UDim2.fromOffset(120, 34),
	ZIndex = 5,

	[Children] = {
		New("TextLabel")({
			Name = "TextLabel",
			ZIndex = 5,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = "What's New?",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.95),
		}),

		New("UICorner")({
			Name = "UICorner",
			CornerRadius = UDim.new(0.15, 0),
		}),

		New("UIGradient")({
			Name = "UIGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(147, 147, 147)),
			}),
			Rotation = 100,
		}),

		New("Frame")({
			Name = "SecondOutline",
			ZIndex = 5,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),

			[Children] = {
				New("UICorner")({ Name = "UICorner" }),

				New("UIStroke")({
					Name = "UIStroke",
					Color = Color3.fromRGB(101, 255, 250),
					Thickness = 2,

					[Children] = {
						New("UIGradient")({
							Name = "UIGradient",
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.3, 1),
								NumberSequenceKeypoint.new(0.45, 0),
								NumberSequenceKeypoint.new(0.55, 0),
								NumberSequenceKeypoint.new(0.7, 1),
								NumberSequenceKeypoint.new(1, 1),
							}),
							[Ref] = value,
						}),
					},
				}),
			},
		}),
	},
})

local result = value:get()
local rotation = 0
game:GetService("RunService").RenderStepped:Connect(function(dt)
	if frame.Visible and frame.Parent then
		rotation = (rotation + dt * 100) % 360
		result.Rotation = rotation
	end
end)

-- Functions the bytecode holds but nothing creates:
do
	local guiObject, zIndex, parent, TweenService2 -- captured from code that is gone
	local function unused(a, b)
		local circle = Instance.new("ImageLabel")
		circle.Name = "circle"
		circle.Image = "rbxassetid://4175209485"
		circle.BackgroundTransparency = 1
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.new(0, a - guiObject.AbsolutePosition.X, 0, b - guiObject.AbsolutePosition.Y)
		circle.Size = UDim2.new(0, 0, 0, 0)
		circle.ZIndex = zIndex
		circle.ImageTransparency = 0.75
		circle.Parent = parent

		local v = math.max(guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y) * 2.2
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
	pressEffectAndClickEvent(frame, 5):Connect(p) -- inferred equivalent call
	return frame
end