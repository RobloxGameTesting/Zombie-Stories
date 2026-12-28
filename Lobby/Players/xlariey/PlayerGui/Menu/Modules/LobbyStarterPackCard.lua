local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local StarterPackOffer = require(ReplicatedStorage.common.ZS_Shared.Data.StarterPackOffer)

local MarketplacePrices = require(script.Parent.LobbyShop.MarketplacePrices)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)

local LobbyStarterPackCard = {}

local value

local function formatTime(seconds): string
	local seconds2 = math.max(0, math.floor(tonumber(seconds) or 0))
	return string.format("%02d:%02d:%02d", math.floor(seconds2 / 3600), math.floor(seconds2 % 3600 / 60), seconds2 % 60)
end

function LobbyStarterPackCard.Build(scope, data)
	local getData = data.GetData or function()
		return data.Data
	end
	local productId = StarterPackOffer.GetProductId()
	local v = {
		ProductId = productId,
		Currency = "Robux",
		Type = "Bundle",
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
	}
	local value2 = scope:Value(StarterPackOffer.GetRemainingSeconds(getData()))
	value = scope:Value(getData() and getData().StarterPackPurchased == true)
	local running = true
	table.insert(scope, function()
		running = false
	end)

	task.spawn(function()
		while running do
			value2:set(StarterPackOffer.GetRemainingSeconds(getData()))
			task.wait(1)
		end
	end)

	local localPlayer = Players.LocalPlayer
	local value3 = scope:Value(localPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false)
	local paidRandomItemsRestrictedChangedConnection = localPlayer:GetAttributeChangedSignal("PaidRandomItemsRestricted")
		:Connect(function()
			value3:set(localPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false)
		end)
	table.insert(scope, function()
		paidRandomItemsRestrictedChangedConnection:Disconnect()
	end)

	local visible = scope:Computed(function(use)
		return LobbyUIFlags.LobbyStarterPack == true
			and not use(value3)
			and productId ~= nil
			and (StarterPackOffer.IsStudioPreview() or not use(value))
			and use(value2) > 0
			and not (data.Hidden ~= nil and use(data.Hidden))
	end)

	LobbyStarterPackCard.Visible = visible
	local text = MarketplacePrices.Observe(scope, v) or "UNAVAILABLE"

	return scope:New("Frame")({
		Name = "StarterPackAnchor",
		LayoutOrder = 1,
		AnchorPoint = if data.InColumn then Vector2.zero else Vector2.new(0, 0.5),
		Position = if data.InColumn then UDim2.fromScale(0, 0) else UDim2.new(0, 26, 0.5, 0),
		Size = UDim2.fromOffset(180, 156),
		BackgroundTransparency = 1,
		Visible = visible,
		ZIndex = Theme.ZIndex.Content,
		[scope.Children] = {
			scope:New("UIScale")({ Scale = data.Scale or 1 }),
			UIKit.Card({
				scope = scope,
				Name = "StarterPack",
				Size = UDim2.fromScale(1, 1),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
				StrokeTransparency = 1,
				Shade = false,
				HoverScale = 1.025,
				OnClick = function()
					if type(data.OnStarterPack) == "function" then
						data.OnStarterPack()
					end
				end,
				Children = {
					scope:New("ImageLabel")({
						Name = "Artwork",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Image = "rbxassetid://" .. tostring(StarterPackOffer.ImageId),
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = Theme.ZIndex.Content + 1,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						},
					}),
					scope:New("TextLabel")({
						Name = "Title",
						Position = UDim2.fromOffset(12, 8),
						Size = UDim2.new(1, -24, 0, 26),
						BackgroundTransparency = 1,
						Text = string.upper(StarterPackOffer.Name),
						Font = Theme.Menu.Fonts.Title,
						TextColor3 = Theme.Menu.Text,
						TextSize = 17,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = Theme.ZIndex.Content + 2,
						[scope.Children] = {
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
						},
					}),
					scope:New("TextLabel")({
						Name = "Countdown",
						Position = UDim2.fromOffset(12, 32),
						Size = UDim2.new(1, -24, 0, 20),
						BackgroundTransparency = 1,
						Text = scope:Computed(function(use)
							return formatTime(use(value2))
						end),
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Accent,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = Theme.ZIndex.Content + 2,
						[scope.Children] = {
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
						},
					}),
					scope:New("TextLabel")({
						Name = "Price",
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 1, -10),
						Size = UDim2.new(1, -24, 0, 32),
						BackgroundTransparency = 1,
						Text = text,
						Font = Theme.Menu.Fonts.Title,
						TextColor3 = Theme.Menu.Positive,
						TextSize = 26,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = Theme.ZIndex.Content + 2,
						[scope.Children] = {
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 3 }),
						},
					}),
				},
			}),
		},
	})
end

function LobbyStarterPackCard.SetPurchased()
	if value then
		value:set(true)
	end
end

return LobbyStarterPackCard