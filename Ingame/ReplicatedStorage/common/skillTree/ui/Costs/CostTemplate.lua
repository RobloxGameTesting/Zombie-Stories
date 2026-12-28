local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Children = require(Packages.Fusion).Children
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local function commaFormat(amount: number)
	local roundedAmount = tostring(math.floor(amount))
	local len = #roundedAmount
	if len <= 3 then
		return roundedAmount
	end
	local text = ""
	for i = 1, len do
		if i > 1 and (len - i + 1) % 3 == 0 then
			text ..= ","
		end
		text ..= roundedAmount:sub(i, i)
	end
	return text
end

local v = {
	SP = {
		label = "SP",
		color = Theme.Menu.AccentCyan,
		useImage = false,
		enabled = true,
	},
	ZBucks = {
		label = "Z$",
		color = Theme.Colors.ZBucksTitle,
		useImage = false,
		enabled = true,
	},
	Gems = {
		label = "GM",
		color = Color3.fromRGB(255, 80, 80),
		useImage = false,
		enabled = false,
	},
	ClassLevel = {
		label = "",
		color = Color3.fromRGB(255, 255, 255),
		useImage = true,
		image = "rbxassetid://3187426822",
		enabled = true,
	},
}

return function(props)
	local scope = props.scope

	local computed = scope:Computed(function(use)
		local costType = use(props.CostType)
		return v[costType] or v.SP
	end)

	local visible = scope:Computed(function(use)
		return not use(computed).useImage
	end)

	local scopeVisible = scope:Computed(function(use)
		return use(computed).useImage
	end)

	local text = scope:Computed(function(use)
		return use(computed).label
	end)

	local textColor = scope:Computed(function(use)
		return use(computed).color
	end)

	local image = scope:Computed(function(use)
		return use(computed).image or ""
	end)

	local scopeText = scope:Computed(function(use)
		return commaFormat(use(props.Amount))
	end)

	local visible2 = scope:Computed(function(use)
		return use(computed).enabled ~= false
	end)

	return scope:New("Frame")({
		Name = "CostTemplate",
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
		LayoutOrder = props.LayoutOrder or 0,
		Visible = visible2,
		[Children] = {
			scope:New("UIListLayout")({
				Name = "UIListLayout",
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			scope:New("TextLabel")({
				Name = "Cost",
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Font = Theme.Menu.Fonts.Header,
				LayoutOrder = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				RichText = true,
				Size = UDim2.fromScale(0, 0.5),
				Text = scopeText,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				ZIndex = 2,

				[Children] = {
					scope:New("UIStroke")({
						Name = "UIStroke",
						StrokeSizingMode = "ScaledSize",
						Thickness = 0.06,
					}),
				},
			}),

			scope:New("Frame")({
				Name = "TypeFrame",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 2,
				Size = UDim2.fromScale(0.8, 0.8),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,

				[Children] = {
					scope:New("TextLabel")({
						Name = "Label",
						AnchorPoint = Vector2.new(0.5, 0.5),
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Font = Theme.Menu.Fonts.Header,
						Position = UDim2.fromScale(0.5, 0.5),
						RichText = true,
						Size = UDim2.fromScale(0.8, 0.8),
						Text = text,
						TextColor3 = textColor,
						TextScaled = true,
						Visible = visible,
						ZIndex = 2,

						[Children] = {
							scope:New("UIStroke")({
								Name = "UIStroke",
								StrokeSizingMode = "ScaledSize",
								Thickness = 0.06,
							}),
						},
					}),

					scope:New("ImageLabel")({
						Name = "ImageLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = image,
						Position = UDim2.fromScale(0.5, 0.5),
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromScale(0.8, 0.8),
						Visible = scopeVisible,
					}),
				},
			}),
		},
	})
end