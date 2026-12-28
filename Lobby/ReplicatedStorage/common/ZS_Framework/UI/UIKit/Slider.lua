local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")

local function defaultFormat(value: number): string
	local rounded = math.round(value)
	if math.abs(value - rounded) < 1e-9 then
		return tostring(rounded)
	end
	return string.format("%.2f", value)
end

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Content

	local min, max = props.Min, props.Max
	local clamped = math.max(max - min, 1e-9)
	local format = props.Format or defaultFormat

	local value = props.Value or scope:Value(math.clamp(props.Default or min, min, max))

	local computed = scope:Computed(function(use)
		return math.clamp((use(value) - min) / clamped, 0, 1)
	end)
	local size = scope:Computed(function(use)
		return UDim2.new(use(computed), 0, 1, 0)
	end)
	local position = scope:Computed(function(use)
		return UDim2.fromScale(use(computed), 0.5)
	end)
	local text = scope:Computed(function(use)
		return format(use(value))
	end)

	local frame

	local flag = false

	local function applyFromX(x: number, flag: boolean)
		if not frame then
			return
		end
		local x2 = math.max(frame.AbsoluteSize.X, 1)
		local clamped2 = math.clamp((x - frame.AbsolutePosition.X) / x2, 0, 1)
		local value2 = min + clamped2 * clamped
		if props.Step and props.Step > 0 then
			value2 = min + math.round((value2 - min) / props.Step) * props.Step
		end
		local clamped3 = math.clamp(value2, min, max)
		if peek(value) ~= clamped3 or flag then
			value:set(clamped3)
			if props.OnChanged then
				props.OnChanged(clamped3, flag)
			end
		end
	end

	local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
		if not flag then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			applyFromX(input.Position.X, false)
		end
	end)

	local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
		if not flag then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag = false
			applyFromX(input.Position.X, true)
		end
	end)

	table.insert(scope, inputChangedConnection)
	table.insert(scope, inputEndedConnection)

	frame = scope:New("Frame")({
		Name = "Track",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.8,
		ZIndex = zIndex + 1,

		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),

			scope:New("Frame")({
				Name = "Fill",
				Size = size,
				BackgroundColor3 = Theme.Menu.Accent,
				ZIndex = zIndex + 1,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
				},
			}),

			scope:New("Frame")({
				Name = "Thumb",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = position,
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = Theme.Menu.Text,
				ZIndex = zIndex + 2,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Theme.Menu.Border,
						Thickness = Theme.Menu.StrokeThickness,
					}),
				},
			}),

			scope:New("TextButton")({
				Name = "Hit",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 12, 0, 28),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = zIndex + 3,

				[OnEvent("InputBegan")] = function(input)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						flag = true

						if props.ButtonSound then
							props.ButtonSound:Play()
						end
						applyFromX(input.Position.X, false)
					end
				end,
			}),
		},
	})

	local hasDescription = props.Description ~= nil
	local v = props.ShowValue == nil or props.ShowValue

	return scope:New("Frame")({
		Name = props.Name or "Slider",
		Size = props.Size or UDim2.new(1, 0, 0, if hasDescription then 68 else 56),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		BackgroundColor3 = Theme.Menu.Panel,
		BackgroundTransparency = 0,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Theme.Menu.Border,
				Thickness = Theme.Menu.StrokeThickness,
			}),
			scope:New("UIGradient")({
				Color = Theme.Menu.Shade,
				Rotation = Theme.Menu.ShadeRotation,
			}),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 8),
			}),

			scope:New("TextLabel")({
				Name = "Label",
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.new(1, -64, 0, 18),
				BackgroundTransparency = 1,
				Text = props.Text or "",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = zIndex + 1,
			}),

			if v
				then scope:New("Frame")({
					Name = "ValueBox",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.new(0, 60, 0, 20),
					BackgroundColor3 = Theme.Menu.Text,
					BackgroundTransparency = 0.9,
					ZIndex = zIndex + 1,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
						scope:New("TextLabel")({
							Name = "Value",
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							Text = text,
							Font = Theme.Menu.Fonts.Button,
							TextColor3 = Theme.Menu.Text,
							TextScaled = true,
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = zIndex + 2,
							[scope.Children] = {
								scope:New("UIPadding")({
									PaddingLeft = UDim.new(0, 5),
									PaddingRight = UDim.new(0, 5),
								}),
							},
						}),
					},
				})
				else nil,

			if hasDescription
				then scope:New("TextLabel")({
					Name = "Description",
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.fromOffset(0, 20),
					Size = UDim2.new(1, -64, 0, 14),
					BackgroundTransparency = 1,
					Text = props.Description,
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = Theme.Menu.TextMuted,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = zIndex + 1,
				})
				else nil,

			frame,
		},
	})
end