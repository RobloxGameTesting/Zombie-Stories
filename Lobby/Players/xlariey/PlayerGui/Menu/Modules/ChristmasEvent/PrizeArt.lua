local Package = script.Parent.Parent
local Parts = require(Package.HalloweenEvent.Parts)
local CharmPreview = require(Package.CharmPreview)
local Theme = require(script.Parent.Theme)
local Colors = Theme.Colors

return function(scope, p, data, p2)
	if data.ZBucks then
		return scope:New("Frame")({
			Name = "Preview",
			Position = p2.Position,
			Size = p2.Size,
			BackgroundTransparency = 1,
			ZIndex = 3,
			[scope.Children] = {
				Parts.Text(scope, {
					Name = "Amount",
					Size = UDim2.fromScale(1, 1),
					Text = data.Name,
					MaxTextSize = if p.Compact then 20 else 34,
					TextColor3 = Colors.ZText,
					TextXAlignment = Enum.TextXAlignment.Center,
					Outline = 2,
				}),
			},
		})
	end
	local viewportFrame = scope:New("ViewportFrame")({
		Name = "WeaponViewmodel",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(185, 185, 185),
	})
	if data.ItemId then
		Parts.ItemPreview(p.UI, data.ItemId, viewportFrame)
	elseif data.CharmModel then
		CharmPreview.Paint(viewportFrame, data.CharmModel)
	end
	return scope:New("Frame")({
		Name = "Preview",
		Position = p2.Position,
		Size = p2.Size,
		BackgroundTransparency = 1,
		ZIndex = 2,
		[scope.Children] = { viewportFrame },
	})
end