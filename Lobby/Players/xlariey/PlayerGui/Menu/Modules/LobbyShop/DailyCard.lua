local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local NumberFormatting = require(script.Parent.NumberFormatting)

local DailyCard = {}

local function formatTime(currentState): string
	currentState = math.max(0, math.floor(tonumber(currentState) or 0))
	return string.format(
		"%02d:%02d:%02d",
		math.floor(currentState / 3600),
		math.floor(currentState % 3600 / 60),
		currentState % 60
	)
end

DailyCard.FormatTime = formatTime

local function itemTooltip(scope, ui, itemId) -- 1 equivalent call inferred from this helper
	local itemInfo
	local function closeTooltip() -- 3 equivalent calls inferred from this helper
		if itemInfo and ui.closeItemInfo then
			ui.closeItemInfo(itemInfo)
		end
		itemInfo = nil
	end
	table.insert(scope, closeTooltip)
	return function(flag)
		if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			closeTooltip() -- inferred equivalent call
		elseif flag and ui.setupItemInfo and ui.openItemInfo then
			closeTooltip() -- inferred equivalent call
			ui.setupItemInfo(itemId)
			itemInfo = ui.openItemInfo()
		else
			closeTooltip() -- inferred equivalent call
		end
	end
end

function DailyCard.Create(scope, props)
	local item = props.Item
	local item2 = ItemData.List[tostring(item.ItemId)]
	local stock = ItemData.RarityColors[item.Rarity or item2 and item2.Rarity or "Stock"] or ItemData.RarityColors.Stock
	local hasRemainingTime = props.ShowTimer ~= false and item.RemainingTime ~= nil
	local state
	if hasRemainingTime then
		state = scope:Value(tonumber(item.RemainingTime) or 0)
		local running = true
		table.insert(scope, function()
			running = false
		end)
		task.spawn(function()
			while running and Fusion.peek(state) > 0 do
				task.wait(1)
				if running then
					state:set(math.max(0, Fusion.peek(state) - 1))
				end
			end
		end)
	end

	local viewportFrame = scope:New("ViewportFrame")({
		Name = "WeaponViewmodel",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = Theme.ZIndex.Content + 1,
	})

	local card = UIKit.Card({
		scope = scope,
		Name = "Daily_" .. tostring(item.ItemId),
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		BackgroundColor3 = stock.Back,
		StrokeColor3 = stock.Main,
		StrokeHoverColor3 = Theme.Menu.AccentCyan,
		InteractionEnabled = props.InteractionEnabled,
		ClipsDescendants = true,
		OnClick = function()
			props.OnActivate(item)
		end,
		HoverScale = 1.035,
		OnHoverChanged = itemTooltip(scope, props.UI, tostring(item.ItemId)), -- inferred equivalent call
		Children = {
			viewportFrame,
			scope:New("TextLabel")({
				Name = "Name",
				Position = UDim2.fromOffset(10, 7),
				Size = UDim2.new(0.66, -10, 0, 28),
				BackgroundTransparency = 1,
				Text = string.upper(tostring(item.Name or item2 and item2.Name or "DAILY WEAPON")),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = stock.Main,
				TextSize = 18,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = Theme.ZIndex.Content + 3,
				[scope.Children] = { scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }) },
			}),
			if hasRemainingTime
				then scope:New("TextLabel")({
					Name = "Timer",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 8),
					Size = UDim2.fromOffset(120, 26),
					BackgroundColor3 = Theme.Menu.PanelInset,
					Text = scope:Computed(function(use)
						return formatTime(use(state))
					end),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Accent,
					TextSize = 13,
					ZIndex = Theme.ZIndex.Content + 3,
					[scope.Children] = { scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }) },
				})
				else nil,

			UIKit.PriceTag({
				scope = scope,
				Name = "Price",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -8, 1, -8),
				Size = UDim2.fromOffset(150, 36),
				Text = NumberFormatting.ZBucks(item.Price or 0),
				TextColor3 = Theme.Colors.ZBucksTitle,
				StrokeColor3 = Theme.Colors.ZBucksGreen,
				TextSize = 15,
				ZIndex = Theme.ZIndex.Content + 3,
			}),
		},
	})

	if props.UI.setupItemPreview then
		props.UI.setupItemPreview(tostring(item.ItemId), viewportFrame)
	end
	return card
end

return DailyCard