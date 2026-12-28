local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OnEvent = require(ReplicatedStorage.Packages.Fusion).OnEvent

local Theme = require("../Theme")
local UISounds = require(script.Parent.UISounds)

local function defaultFormat(value: number)
	local rounded = math.floor(math.abs(value) + 0.5)
	local text = tostring(rounded)
	local text2 = ""
	local len = #text
	for i = 1, len do
		if i > 1 and (len - i + 1) % 3 == 0 then
			text2 ..= ","
		end
		text2 ..= text:sub(i, i)
	end
	if value < 0 then
		text2 = "-" .. text2
	end
	return text2 .. " Z$"
end

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Content
	local format = props.Format or defaultFormat
	local hasIcon = props.Icon ~= nil
	local showChrome = props.ShowChrome ~= false
	local paddingLeft = props.PaddingLeft or (if hasIcon then 6 else 12)
	local paddingRight = props.PaddingRight or (if props.ShowPlus then 5 else 10)

	local text = scope:Computed(function(use)
		return format(use(props.Amount))
	end)

	local props2 = {
		Name = props.Name or "Currency",
		Size = props.Size or UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		BackgroundColor3 = props.BackgroundColor3 or Theme.Menu.PanelInset,
		BackgroundTransparency = props.BackgroundTransparency or 0,
		BorderSizePixel = 0,
		Parent = props.Parent,

		[scope.Children] = {
			if props.Scale ~= nil then scope:New("UIScale")({ Scale = props.Scale }) else nil,
			if showChrome then scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }) else nil,
			if showChrome
				then scope:New("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = props.StrokeColor3 or Theme.Menu.Border,
					Thickness = Theme.Stroke.Thin,
				})
				else nil,

			if showChrome
				then scope:New("UIGradient")({
					Color = props.GradientColor or Theme.Menu.ButtonGradient,
					Rotation = Theme.Menu.ShadeRotation,
				})
				else nil,

			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, paddingLeft),
				PaddingRight = UDim.new(0, paddingRight),
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),

			if hasIcon
				then scope:New("ImageLabel")({
					Name = "Icon",
					LayoutOrder = 1,
					Size = UDim2.fromOffset(20, 20),
					BackgroundTransparency = 1,
					Image = props.Icon,
					ZIndex = zIndex + 1,
				})
				else nil,

			scope:New("TextLabel")({
				Name = "Amount",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, 22),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = if props.TextColor == nil then Theme.Colors.ZBucksTitle else props.TextColor,
				TextSize = 18,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = zIndex + 1,
			}),

			if props.ShowPlus then scope:New("Frame")({
				Name = "Plus",
				LayoutOrder = 3,
				Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = Theme.Menu.NavigationColors.Play.Fill,
				BorderSizePixel = 0,
				ZIndex = zIndex + 2,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
					scope:New("UIStroke")({
						Color = Theme.Menu.NavigationColors.Play.Accent,
						Thickness = Theme.Stroke.Thin,
					}),
					scope:New("UIGradient")({ Color = Theme.Menu.NavigationColors.Play.Gradient }),
					scope:New("TextLabel")({
						Name = "Label",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "+",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Positive,
						TextSize = 19,
						ZIndex = zIndex + 3,
					}),
				},
			}) else nil,
		},
	}

	if props.OnClick then
		props2.Text = ""
		props2.AutoButtonColor = false
		props2[OnEvent("Activated")] = function()
			UISounds.Click()
			props.OnClick()
		end
		return scope:New("TextButton")(props2)
	end
	return scope:New("Frame")(props2)
end