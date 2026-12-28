local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Children = require(Packages.Fusion).Children
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local BuyButton = require("./BuyButton")

return function(data)
	local scope = data.scope

	return scope:New("Frame")({
		Name = "Controls",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = Theme.ZIndex.Modal + 1,
		LayoutOrder = 5,
		Size = UDim2.fromScale(1, 0.3),

		[Children] = {
			scope:New("UISizeConstraint")({ MinSize = Vector2.new(120, 52) }),
			scope:New("UIListLayout")({
				Name = "UIListLayout",
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			scope:New("UIPadding")({
				Name = "UIPadding",
				PaddingBottom = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.1, 0),
			}),

			BuyButton({
				scope = scope,
				OnClick = data.OnBuy,
				Enabled = data.BuyEnabled,
			}),
		},
	})
end