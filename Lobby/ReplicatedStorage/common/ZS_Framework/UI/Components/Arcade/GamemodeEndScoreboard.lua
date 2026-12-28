local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

return function(data)
	local scope = data.scope:innerScope(fusion_utils)

	local fn = scope:usePx()
	local thickness = fn(1)
	fn(2)

	local frame = scope:New("Frame")({
		Parent = data.target,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	})

	local list = {}
	local value = scope:Value(UDim2.new(0.5, 0, 1, 0))
	list[1] = value

	scope:New("Frame")({
		Parent = frame,
		Size = UDim2.new(0.5, 0, 0.1, 0),
		Position = scope:Spring(value, 30, 1),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),

		[scope.Children] = {
			scope:New("UIStroke")({
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = thickness,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Transparency = 0.75,
			}),

			scope:New("TextLabel")({
				Text = "RESULTS",
				TextScaled = true,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,

				Font = Enum.Font.GothamBold,

				[scope.Children] = {
					scope:New("UIStroke")({ Thickness = thickness }),
				},
			}),

			scope:New("UIGradient")({
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#00089c")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#00056f")),
				}),
				Rotation = 90,
			}),
		},
	})

	local computed = scope:Computed(function(use)
		return UDim.new(0, use(thickness) * 6)
	end)

	for i, player in data.Players do
		local value2 = scope:Value(UDim2.new(0.5, 0, 1, 0))
		list[i + 1] = value2

		local colorSequence
		if i == 1 then
			colorSequence = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#fbbc0d")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#f9d205")),
			})
		elseif i == 2 then
			colorSequence = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#d4d4d4")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#c3bdbd")),
			})
		elseif i == 3 then
			colorSequence = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#de8606")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#c97700")),
			})
		else
			colorSequence = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 50, 50)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 50, 50)),
			})
		end

		scope:New("Frame")({
			Parent = frame,
			Size = UDim2.new(0.5, 0, 0.08, 0),
			Position = scope:Spring(value2, 30, 1),
			AnchorPoint = Vector2.new(0.5, 0),

			[scope.Children] = {
				scope:New("UIStroke")({
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = thickness,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Transparency = 0.75,
				}),

				scope:New("UIGradient")({
					Color = colorSequence,
					Rotation = 90,
				}),
				scope:New("UIPadding")({
					PaddingTop = computed,
					PaddingBottom = computed,
					PaddingLeft = computed,
					PaddingRight = computed,
				}),
				scope:New("ImageLabel")({
					Image = player.Image,
					Size = UDim2.new(1, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					BackgroundTransparency = 0.75,
					ImageColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),

					[scope.Children] = {
						scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
						scope:New("UIStroke")({
							Color = Color3.fromRGB(0, 0, 0),
							Thickness = thickness,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Transparency = 0.5,
						}),

						scope:New("TextLabel")({
							Text = string.upper(player.Name),
							TextXAlignment = Enum.TextXAlignment.Left,
							TextScaled = true,
							TextColor3 = Color3.fromRGB(255, 255, 255),
							Position = UDim2.new(1.2, 0, 0.5, 0),
							AnchorPoint = Vector2.new(0, 0.5),
							Size = UDim2.new(5, 0, 3, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.GothamBold,

							[scope.Children] = {
								scope:New("UIStroke")({
									Thickness = thickness,
									Transparency = 0.5,
								}),
							},
						}),
					},
				}),
				scope:New("TextLabel")({
					Text = player.Score,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextScaled = true,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Size = UDim2.new(0.1, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,

					[scope.Children] = {
						scope:New("UIStroke")({
							Thickness = thickness,
							Transparency = 0.5,
						}),
					},
				}),
			},
		})
	end

	task.delay(0.01, function()
		for i, item in list do
			local v = 0
			if i > 1 then
				v = 0.02
			end

			if data.PlaySound then
				data.PlaySound("Enter")
			end

			item:set(UDim2.new(0.5, 0, 0.05 + (i - 1) * 0.1 + v, 0))
			task.wait(0.15)
		end
	end)

	local function closingScoreboard()
		for _, item in list do
			item:set(UDim2.new(0.5, 0, -0.15, 0))

			if data.PlaySound then
				data.PlaySound("Leave")
			end

			task.wait(0.15)
		end
	end

	return frame, closingScoreboard
end