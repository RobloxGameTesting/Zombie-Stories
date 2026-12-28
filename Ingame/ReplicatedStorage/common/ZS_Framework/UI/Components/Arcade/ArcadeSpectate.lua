local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

local GenericButton = require("../GenericButton")

return function(data)
	local scope = data.scope:innerScope(fusion_utils)

	local visible = data.Visible or scope:Value(true)

	local fn = scope:usePx()
	local result = fn(1)

	local cornerRadius = scope:Computed(function(use): UDim
		local result2 = use(result)
		return UDim.new(0, result2 * 6)
	end)

	local padding = scope:Computed(function(use): UDim
		local result2 = use(result)
		return UDim.new(0, result2 * 24)
	end)

	local computed = scope:Computed(function(use): UDim
		local result2 = use(result)
		return UDim.new(0, result2 * 8)
	end)

	return scope:New("Frame")({
		Parent = data.target,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,

		Visible = visible,
		[scope.Children] = {
			scope:New("Frame")({
				Size = UDim2.new(0.15, 0, 0.4, 0),
				Position = UDim2.new(0.985, 0, 0.925, 0),
				AnchorPoint = Vector2.new(1, 1),
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						Padding = padding,
					}),
					GenericButton({
						scope = scope,
						Size = UDim2.new(1, 0, 0.25, 0),
						Position = UDim2.new(0, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextScaled = true,
						Text = "SERVER BROWSER",
						OnClick = data.OnClickServerBrowser,
						BackgroundColor3 = Color3.new(0.133333, 0.215686, 0.454902),
						BackgroundTransparency = 0,
						Font = Enum.Font.GothamBold,
						LayoutOrder = 1,

						Children = {
							scope:New("UICorner")({ CornerRadius = cornerRadius }),
							scope:New("UIPadding")({
								PaddingTop = computed,
								PaddingBottom = computed,
								PaddingLeft = computed,
								PaddingRight = computed,
							}),
						},
					}),
					GenericButton({
						scope = scope,
						Size = UDim2.new(1, 0, 0.25, 0),
						Position = UDim2.new(0, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextScaled = true,
						Text = data.LobbyButtonText,
						OnClick = data.OnClickLobby,
						BackgroundColor3 = Color3.new(0.133333, 0.215686, 0.454902),
						BackgroundTransparency = 0,
						LayoutOrder = 2,
						Font = Enum.Font.GothamBold,

						Children = {
							scope:New("UICorner")({ CornerRadius = cornerRadius }),
							scope:New("UIPadding")({
								PaddingTop = computed,
								PaddingBottom = computed,
								PaddingLeft = computed,
								PaddingRight = computed,
							}),
						},
					}),
				},
			}),

			scope:New("Frame")({
				Size = UDim2.new(0.35, 0, 0.1, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0.925, 0),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("TextLabel")({
						Text = "SPECTATING",
						TextScaled = true,
						TextColor3 = Color3.new(1, 1, 1),
						Position = UDim2.new(0, 0, -0.31, 0),
						Size = UDim2.new(1, 0, 0.3, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
					}),
					scope:New("TextLabel")({
						Text = data.Spectating,
						TextScaled = true,
						TextColor3 = Color3.new(1, 1, 1),
						Size = UDim2.new(0.7, 0, 1, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BackgroundColor3 = Color3.new(0.133333, 0.215686, 0.454902),
						BackgroundTransparency = 0,
						Font = Enum.Font.GothamBold,

						[scope.Children] = {
							scope:New("UIPadding")({
								PaddingLeft = UDim.new(0.05, 0),
								PaddingRight = UDim.new(0.05, 0),
							}),
							scope:New("UICorner")({ CornerRadius = cornerRadius }),
						},
					}),
					GenericButton({
						scope = scope,
						Size = UDim2.new(0.2, 0, 1, 0),
						Position = UDim2.new(0, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextScaled = true,
						Font = Enum.Font.GothamBold,
						Text = "<",
						OnClick = data.OnClickLeft,
						BackgroundColor3 = Color3.new(0.133333, 0.215686, 0.454902),
						BackgroundTransparency = 0,

						Children = {
							scope:New("UICorner")({ CornerRadius = cornerRadius }),
						},
					}),
					GenericButton({
						scope = scope,
						Size = UDim2.new(0.2, 0, 1, 0),
						Position = UDim2.new(1, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextScaled = true,
						Font = Enum.Font.GothamBold,
						Text = ">",
						OnClick = data.OnClickRight,
						BackgroundColor3 = Color3.new(0.133333, 0.215686, 0.454902),
						BackgroundTransparency = 0,

						Children = {
							scope:New("UICorner")({ CornerRadius = cornerRadius }),
						},
					}),
				},
			}),
		},
	})
end