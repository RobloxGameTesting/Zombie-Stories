local PlayerDatabase = require("../../Data/PlayerDatabase")

local MapLoadingController = {}

local scope

function MapLoadingController.SetLoadingScreen(loadingScreen: boolean)
	if scope then
		scope:doCleanup()
	end

	if not loadingScreen then
		return
	end

	scope = PlayerDatabase.Scope:innerScope()

	scope:New("ScreenGui")({
		Name = "MapLoadingScreen",
		Parent = PlayerDatabase.PlayerGui,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 10,

		[scope.Children] = {
			scope:New("Frame")({
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),

				[scope.Children] = {
					scope:New("TextLabel")({
						Text = "LOADING MAP",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Size = UDim2.new(0.5, 0, 0.25, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Font = Enum.Font.GothamBold,
						TextScaled = true,
					}),
				},
			}),
		},
	})
end

if workspace:GetAttribute("MapLoading") then
	MapLoadingController.SetLoadingScreen(true)
end

workspace:GetAttributeChangedSignal("MapLoading"):Connect(function()
	MapLoadingController.SetLoadingScreen(workspace:GetAttribute("MapLoading"))
end)

return MapLoadingController