local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local Theme = require("../Theme")
local Card = require("./Card")

return function(tool)
	local scope = tool.scope
	local zIndex = tool.ZIndex or Theme.ZIndex.Content

	local viewportFrame = scope:New("ViewportFrame")({
		Name = "ViewportFrame",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.04),
		Size = UDim2.fromScale(0.9, 0.62),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	})

	local card = Card({
		scope = scope,
		Name = tool.Name or "ItemTile",
		Size = tool.Size or UDim2.fromOffset(118, 132),
		Position = tool.Position,
		AnchorPoint = tool.AnchorPoint,
		LayoutOrder = tool.LayoutOrder,
		ZIndex = zIndex,
		Parent = tool.Parent,
		BackgroundColor3 = tool.BackgroundColor3,
		StrokeColor3 = tool.BorderColor3 or Theme.Menu.Border,
		StrokeThickness = tool.StrokeThickness or Theme.Menu.StrokeThickness,
		OnClick = tool.OnClick,
		InteractionEnabled = tool.InteractionEnabled,
		HoverScale = tool.HoverScale,
		HoverSheen = tool.HoverSheen,
		OnHoverChanged = tool.OnHoverChanged,
		Children = {
			viewportFrame,
			scope:New("TextLabel")({
				Name = "NameLabel",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 0.98),
				Size = UDim2.fromScale(0.92, 0.22),
				BackgroundTransparency = 1,
				Text = tool.DisplayName or "",
				Font = Theme.Menu.Fonts.Body,
				TextColor3 = tool.NameColor or Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = zIndex + 1,

				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
					scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
				},
			}),

			scope:New("TextLabel")({
				Name = "Equipped",
				Visible = tool.Equipped ~= nil and tool.Equipped,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -4, 0, 4),
				Size = UDim2.fromOffset(22, 22),
				BackgroundColor3 = Theme.Menu.Positive,
				Text = "✓",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.PanelInset,
				TextScaled = true,
				ZIndex = zIndex + 2,

				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),

			scope:New("Frame")({
				Name = "LockedFrame",
				Visible = tool.Locked ~= nil and tool.Locked,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0.35,
				ZIndex = zIndex + 3,

				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("TextLabel")({
						Name = "UnlockLevelLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.9, 0.3),
						BackgroundTransparency = 1,
						Text = tool.LockText or "LOCKED",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.TextMuted,
						TextScaled = true,
						ZIndex = zIndex + 4,

						[scope.Children] = {
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
							scope:New("UITextSizeConstraint")({ MaxTextSize = 14 }),
						},
					}),
				},
			}),
		},
	})

	if tool.RenderViewport then
		tool.RenderViewport(viewportFrame)
	end

	return card
end