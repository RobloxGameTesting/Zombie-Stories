local UIKit = require(game:GetService("ReplicatedStorage").common.ZS_Framework.UI.UIKit)
local Shop = require(script.Parent.Shop)
local Bundles = {}

function Bundles.Build(scope, data)
	local dims = data.Dims
	local children = {}
	for k, v in data.Config and data.Config.Shop.Bundles or {} do
		table.insert(children, Shop.BundleRow(scope, data, v, k))
	end
	local instance = UIKit.ScrollList({
		scope = scope,
		Name = "BundleScroll",
		Padding = UDim.new(0, dims.ShopGap),
		ContentPadding = dims.Pad,
		Scale = data.Scale,
		ZIndex = 2,
		Children = children,
	})

	local uiPadding = instance:FindFirstChildOfClass("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, dims.ShopPad)
	uiPadding.PaddingRight = UDim.new(0, dims.ShopPad)
	return { instance }
end

return Bundles