local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local peek = Fusion.peek

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(props)
	local scope = props.scope
	local text = scope:Value(props.Default)
	local hasDescription = props.Description ~= nil

	local textButtons = {}
	local keys = {}
	for key, option in props.Options do
		local v = if type(option) == "table" then option[1] else option
		local layoutOrder = if type(option) == "table" then option[2] else key
		table.insert(keys, key)

		table.insert(textButtons, scope:New("TextButton")({
			Name = v,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Size = UDim2.fromScale(0.5, 0.14),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,

			[Children] = {
				scope:New("Frame")({
					Name = "Frame",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = 0.95,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 0.8, -6),

					[Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
						scope:New("UIStroke")({
							Color = Color3.fromRGB(255, 184, 84),
							Thickness = 3,
						}),
						scope:New("TextLabel")({
							Name = "Label",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							FontFace = font,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.9, 0.8),
							Text = v,
							TextColor3 = Color3.fromRGB(255, 184, 84),
							TextScaled = true,
						}),
					},
				}),
			},
		}))
	end

	local imageButton
	imageButton = scope:New("ImageButton")({
		Name = "Dropdown",
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Image = "rbxassetid://2851928361",
		ImageColor3 = Color3.fromRGB(6, 14, 24),
		ImageTransparency = 0.2,
		Position = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Slice,
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		SliceCenter = Rect.new(7, 7, 7, 7),
		Visible = false,
		ZIndex = 2,

		[Children] = {
			scope:New("ScrollingFrame")({
				Name = "Frame",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				CanvasSize = UDim2.new(),
				ClipsDescendants = false,
				Position = UDim2.fromScale(0.5, 0.5),
				ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = false,
				Size = UDim2.new(1, -5, 1, -5),

				[Children] = {
					scope:New("UIListLayout")({
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),

					table.unpack(textButtons),
				},
			}),

			scope:New("TextButton")({
				Name = "Exit",
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(50, 17, 17),
				BackgroundTransparency = 0.5,
				LayoutOrder = 1000,
				Position = UDim2.fromScale(0.98, 0.02),
				Size = UDim2.fromScale(0.1, 0.1),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				Text = "X",
				TextColor3 = Color3.fromRGB(255, 73, 73),
				TextScaled = true,
				TextTransparency = 1,

				[OnEvent("MouseButton1Click")] = function()
					if props.ButtonSound then
						props.ButtonSound:Play()
					end
					imageButton.Visible = false
				end,

				[Children] = {
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Color3.fromRGB(255, 73, 73),
						Thickness = 3,
					}),
					scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
					scope:New("TextLabel")({
						Name = "Label",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.525, 0.5),
						Size = UDim2.fromScale(0.85, 0.8),
						Text = "X",
						TextColor3 = Color3.fromRGB(255, 73, 73),
						TextScaled = true,
					}),
				},
			}),
		},
	})

	for k, textButton in textButtons do
		local key = keys[k]
		local option = props.Options[key]
		local v = if type(option) == "table" then option[1] else option

		textButton.MouseButton1Click:Connect(function()
			if props.ButtonSound then
				props.ButtonSound:Play()
			end
			imageButton.Visible = false
			text:set(v)
			if props.OnChanged then
				props.OnChanged(key, v)
			end
		end)
	end

	local frame = imageButton:FindFirstChild("Frame")
	if frame then
		local uiListLayout = frame:FindFirstChildWhichIsA("UIListLayout")
		if uiListLayout then
			uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				local y = uiListLayout.AbsoluteContentSize.Y
				frame.CanvasSize = UDim2.new(0, 0, 0, y)
				if y > frame.AbsoluteSize.Y then
					uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
				end
			end)
		end
	end

	return scope:New("Frame")({
		Name = "Dropdown",
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		Size = if hasDescription then UDim2.fromScale(1, 0.11) else UDim2.fromScale(1, 0.08),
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

					scope:New("ImageButton")({
						Name = "Toggle",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BackgroundTransparency = 0.9,
						Image = "rbxassetid://2851928361",
						ImageColor3 = Color3.fromRGB(33, 33, 33),
						ImageTransparency = 1,
						Position = UDim2.fromScale(1, 0.5),
						ScaleType = Enum.ScaleType.Slice,
						Size = UDim2.fromScale(0.22, 1),
						SliceCenter = Rect.new(7, 7, 7, 7),

						[OnEvent("MouseButton1Click")] = function()
							if props.ButtonSound then
								props.ButtonSound:Play()
							end
							imageButton.Visible = true
							if props.OnDropdownOpened then
								props.OnDropdownOpened(imageButton)
							end
						end,

						[Children] = {
							scope:New("TextLabel")({
								Name = "Label",
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundTransparency = 1,
								FontFace = font,
								Position = UDim2.fromScale(0.05, 0.5),
								Size = UDim2.fromScale(0.78, 0.6),
								Text = text,
								TextColor3 = Color3.new(1, 1, 1),
								TextScaled = true,
							}),

							scope:New("ImageLabel")({
								Name = "keyboard_arrow_down",
								AnchorPoint = Vector2.new(1, 0.5),
								BackgroundTransparency = 1,
								Image = "rbxassetid://3926305904",
								ImageRectOffset = Vector2.new(404, 284),
								ImageRectSize = Vector2.new(36, 36),
								LayoutOrder = 19,
								Position = UDim2.fromScale(1, 0.5),
								Selectable = true,
								Size = UDim2.fromScale(0.2, 0.2),
								SizeConstraint = Enum.SizeConstraint.RelativeXX,
								ZIndex = 2,
							}),

							scope:New("UICorner")({ CornerRadius = UDim.new(0.15, 0) }),
						},
					}),

					scope:New("TextLabel")({
						Name = "Label",
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.04),
						Size = UDim2.fromScale(0.76, 0.06),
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
						Position = UDim2.fromScale(0.01, 0.96),
						Size = UDim2.fromScale(0.76, 0.05),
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
	}), imageButton, text
end