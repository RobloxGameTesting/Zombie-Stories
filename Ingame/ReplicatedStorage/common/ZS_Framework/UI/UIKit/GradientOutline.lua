local Fusion = require(game:GetService("ReplicatedStorage").Packages.Fusion)
local Theme = require("../Theme")

return function(data)
	local scope = data.scope

	return scope:New("UIStroke")({
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.new(1, 1, 1),
		Thickness = data.Thickness or Theme.Menu.StrokeThickness,
		Transparency = data.Transparency or 0,
		[scope.Children] = {
			scope:New("UIGradient")({
				Color = data.Color or Theme.Menu.ButtonGradient,
				Rotation = data.Rotation or 0,
			}),
		},
	})
end