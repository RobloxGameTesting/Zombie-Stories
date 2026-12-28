local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Children = require(ReplicatedStorage.Packages.Fusion).Children

local SliderModule = require(script.Parent.Parent.SliderModule)

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(props)
	local scope = props.scope
	local hasDescription = props.Description ~= nil

	local imageLabel = scope:New("ImageLabel")({
		Name = "Fill",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://2851928361",
		ImageColor3 = Color3.fromRGB(255, 184, 84),
		Position = UDim2.fromScale(0, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.fromScale(0.3, 0.75),
		SliceCenter = Rect.new(7, 7, 7, 7),
		SliceScale = 2,
	})

	local textButton = scope:New("TextButton")({
		Name = "Button",
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextColor3 = Color3.new(),
		TextSize = 14,
		TextTransparency = 1,
		ZIndex = 50,
	})

	local imageLabel2 = scope:New("ImageLabel")({
		Name = "Slide",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://4175209485",
		Position = UDim2.fromScale(0.3, 0.5),
		Size = UDim2.fromScale(0.016, 0.016),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		SliceCenter = Rect.new(7, 7, 7, 7),
		ZIndex = 3,
		[Children] = { textButton },
	})

	local frame = scope:New("Frame")({
		Name = "Back",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.8,
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromScale(1, 0.75),
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
		},
	})

	local imageLabel3 = scope:New("ImageLabel")({
		Name = "SlidingBase",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://2851928361",
		ImageColor3 = Color3.fromRGB(33, 33, 33),
		ImageTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.fromScale(1, 1),
		SliceCenter = Rect.new(7, 7, 7, 7),
		[Children] = { imageLabel, imageLabel2, frame },
	})

	local imageLabel4 = scope:New("ImageLabel")({
		Name = "Slide",
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Image = "rbxassetid://2851928361",
		ImageColor3 = Color3.fromRGB(33, 33, 33),
		ImageTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.85),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.fromScale(0.97, 0.01),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		SliceCenter = Rect.new(7, 7, 7, 7),
		[Children] = { imageLabel3 },
	})

	local textBox = scope:New("TextBox")({
		Name = "Label",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		FontFace = font,
		PlaceholderColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 0.7),
		Text = "1",
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
	})

	local imageLabel5 = scope:New("ImageLabel")({
		Name = "TextBox",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.9,
		Image = "rbxassetid://2851928361",
		ImageColor3 = Color3.fromRGB(33, 33, 33),
		ImageTransparency = 1,
		Position = UDim2.fromScale(1, 0),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.fromScale(0.16, 0.6),
		SliceCenter = Rect.new(7, 7, 7, 7),
		[Children] = {
			textBox,
			scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
		},
	})

	local frame2 = scope:New("Frame")({
		Name = "NumberSlider",
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		Size = if hasDescription then UDim2.fromScale(1, 0.14) else UDim2.fromScale(1, 0.11),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		Visible = props.Visible == nil or props.Visible,

		[Children] = {
			scope:New("Frame")({
				Name = "Frame",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = 0.8,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.99, 0.85),

				[Children] = {
					scope:New("UICorner")({}),

					imageLabel4,
					imageLabel5,
					scope:New("TextLabel")({
						Name = "Label",
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.04),
						Size = UDim2.fromScale(0.82, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = props.Text,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					if hasDescription then scope:New("TextLabel")({
						Name = "DescriptionLabel",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.75),
						Size = UDim2.fromScale(0.82, 0.05),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = props.Description,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextTransparency = 0.5,
						TextXAlignment = Enum.TextXAlignment.Left,
					}) else nil,
				},
			}),
		},
	})

	local sliderModule = SliderModule.new(imageLabel3, imageLabel2, textButton, imageLabel, {
		min = props.Min,
		max = props.Max,
		snapFactor = props.SnapFactor,
	}, { TextBox = textBox })

	local fn = sliderModule:Activate()
	fn(props.Default)

	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not textBox:IsFocused() and props.OnChanged then
			props.OnChanged(tonumber(textBox.Text))
		end
	end)

	sliderModule.InteractionEnded.Event:Connect(function(p)
		if props.OnChanged then
			props.OnChanged(p, true)
		end
	end)

	return frame2, fn
end