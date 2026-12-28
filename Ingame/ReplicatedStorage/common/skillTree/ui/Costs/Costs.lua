local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local Children = Fusion.Children
local ForPairs = Fusion.ForPairs

local CostTemplate = require("./CostTemplate")

return function(p)
	local scope = p.scope

	local result = scope:ForPairs(p.Costs or {}, function(_, scope, layoutOrder, value)
		return layoutOrder, CostTemplate({
			scope = scope,
			CostType = value.type,
			Amount = value.amount,
			LayoutOrder = layoutOrder,
		})
	end)

	return scope:New("Frame")({
		Name = "Costs",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 4,
		Size = UDim2.fromScale(1, 0.3),

		[Children] = {
			scope:New("UISizeConstraint")({ MinSize = Vector2.new(120, 34) }),
			scope:New("UIListLayout")({
				Name = "UIListLayout",
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			result,
		},
	})
end