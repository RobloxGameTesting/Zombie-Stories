local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require("../Theme")
local GradientFade = require("../Components/GradientFade")

return function(props)
	local scope = props.scope
	local backgroundColor = scope:Computed(function(use)
		local value = use(props.Value)
		local max = use(props.Max)
		if max > 0 and max <= value then
			return use(props.CompleteColor3 or Theme.Menu.Positive)
		end
		return use(props.FillColor3 or Theme.Menu.Accent)
	end)
	local cornerRadius = props.CornerRadius or UDim.new(0, 4)
	local zIndex = props.ZIndex or Theme.ZIndex.Content

	return scope:New("Frame")({
		Name = props.Name or "ProgressBar",
		Size = props.Size or UDim2.new(1, 0, 0, 24),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		Parent = props.Parent,
		BackgroundColor3 = props.TrackColor3 or Theme.Menu.PanelInset,
		BorderSizePixel = 0,
		ClipsDescendants = true,

		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = cornerRadius }),
			scope:New("UIStroke")({
				Thickness = Theme.Stroke.Thin,
				Color = Theme.Menu.Border,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			scope:New("Frame")({
				Name = "Fill",
				Size = UDim2.fromScale(1, 1),

				Visible = scope:Computed(function(use)
					return use(props.Value) > 0 and use(props.Max) > 0
				end),
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				ZIndex = zIndex,
				[scope.Children] = {
					GradientFade({
						Rotation = 0,
						MinTransparency = 0,
						MaxTransparency = 1,
						CurrentValue = props.Value,
						MaxValue = props.Max,
						scope = scope,
					}),
					scope:New("UICorner")({ CornerRadius = cornerRadius }),
				},
			}),
			if props.Text ~= nil then scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = props.Text,
				TextSize = 13,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = props.TextColor3 or Theme.Menu.Text,
				ZIndex = Theme.ZIndex.Overlay,
				[scope.Children] = {
					scope:New("UIStroke")({
						Thickness = Theme.Stroke.Thin,
						Color = Theme.Menu.HeaderStroke,
					}),
				},
			}) else nil,
		},
	})
end