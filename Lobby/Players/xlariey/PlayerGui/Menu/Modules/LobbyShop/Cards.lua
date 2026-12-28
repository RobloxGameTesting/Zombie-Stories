local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local NumberFormatting = require(script.Parent.NumberFormatting)

local Cards = {}

local byTier = {
	Tier1 = "rbxassetid://4936288857",
	Tier2 = "rbxassetid://4936350857",
	Tier3 = "rbxassetid://4936401476",
	Tier4 = "rbxassetid://4936600166",
	Tier5 = "rbxassetid://4936666860",
}

local function formatTime(currentState): string
	currentState = math.max(0, math.floor(tonumber(currentState) or 0))
	local hours = math.floor(currentState / 3600)
	local minutes = math.floor(currentState % 3600 / 60)
	return string.format("%02d:%02d:%02d", hours, minutes, currentState % 60)
end

local function priceText(data)
	if data.IsFree then
		return data.PriceText or "FREE"
	end
	if data.PriceText then
		return NumberFormatting.NormalizeZBucksText(data.PriceText)
	end
	if data.Type == "ZBucks" then
		return NumberFormatting.Robux(data.Price or data.RobuxPrice)
	end
	if type(data.Price) == "string" then
		return NumberFormatting.NormalizeRobuxText(data.Price)
	end
	if data.Currency == "Robux" and data.Price then
		return NumberFormatting.Robux(data.Price)
	end
	if data.Currency == "ZBucks" and data.Price then
		return NumberFormatting.ZBucks(data.Price)
	end
	return tostring(data.Price or "BUY")
end

function Cards.Create(scope, props)
	local item = props.Item
	local zIndex = props.ZIndex or Theme.ZIndex.Content
	local state = scope:Value(tonumber(item.RemainingTime) or 0)
	if item.RemainingTime then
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
	if item.Type == "Shortcut" then
		return UIKit.Card({
			scope = scope,
			Name = "Shortcut_" .. item.TargetPage,
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			LayoutOrder = props.LayoutOrder,
			StrokeColor3 = Theme.Menu.AccentCyan,
			HoverScale = 1.025,
			HoverSheen = true,
			OnClick = function()
				props.OnShortcut(item.TargetPage)
			end,
			Children = {
				scope:New("TextLabel")({
					Size = UDim2.new(1, -24, 1, -20),
					Position = UDim2.fromOffset(12, 10),
					BackgroundTransparency = 1,
					Text = item.Name,
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.AccentCyan,
					TextScaled = true,
					[scope.Children] = { scope:New("UITextSizeConstraint")({ MaxTextSize = 18 }) },
				}),
			},
		})
	end

	local priceText2 = props.PriceText
		or item.ButtonText and NumberFormatting.NormalizeZBucksText(item.ButtonText)
		or priceText(item)
	local isRobux = item.Currency == "Robux"
		or item.Type == "ZBucks"
		or item.Type == "Revive"
		or item.ProductType == "DeveloperProduct"
		or item.IsDeveloperProduct
	local v = if item.Type == "ZBucks" then byTier[item.Tier] or "rbxassetid://4936288857" else nil

	local image
	if v then
		image = v
	elseif item.ImageId then
		image = "rbxassetid://" .. tostring(item.ImageId):gsub("rbxassetid://", "")
	else
		image = ""
	end

	return UIKit.Card({
		scope = scope,
		Name = item.Name or item.ItemId or "ProductCard",
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ClipsDescendants = true,
		StrokeColor3 = if item.HomeHero then Theme.Menu.Accent else Theme.Menu.Border,
		StrokeHoverColor3 = if isRobux then Theme.Menu.Positive else Theme.Menu.AccentCyan,
		InteractionEnabled = props.InteractionEnabled,
		OnClick = function()
			props.OnActivate(item)
		end,
		HoverScale = 1.035,
		Children = {
			scope:New("ImageLabel")({
				Name = "Artwork",
				AnchorPoint = if v then Vector2.new(1, 0.5) else Vector2.new(0, 0),
				Position = if v then UDim2.fromScale(0.98, 0.5) else UDim2.fromScale(0, 0),
				Size = if v then UDim2.new(0.48, 0, 0.88, 0) else UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = image,
				ScaleType = if v then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
				ZIndex = zIndex,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
			if not v
				then scope:New("Frame")({
					Name = "ReadabilityShade",
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.54,
					BorderSizePixel = 0,
					ZIndex = zIndex + 1,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						scope:New("UIGradient")({
							Rotation = 90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0.15),
								NumberSequenceKeypoint.new(0.62, 0.48),
								NumberSequenceKeypoint.new(1, 0.08),
							}),
						}),
					},
				})
				else nil,

			if item.RemainingTime
				then scope:New("TextLabel")({
					Name = "Timer",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -12, 0, 12),
					Size = UDim2.fromOffset(112, 26),
					BackgroundColor3 = Theme.Menu.PanelInset,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					Text = scope:Computed(function(use)
						return formatTime(use(state))
					end),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Accent,
					TextSize = 12,
					ZIndex = zIndex + 4,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					},
				})
				else nil,

			scope:New("TextLabel")({
				Name = "Name",
				Position = UDim2.fromOffset(14, 12),
				Size = UDim2.new(0.7, -14, 0, 52),
				BackgroundTransparency = 1,
				Text = string.upper(tostring(item.Name or "ITEM")),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Text,
				TextSize = 23,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = zIndex + 4,
				[scope.Children] = { scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }) },
			}),
			scope:New("TextLabel")({
				Name = "Description",
				Position = UDim2.fromOffset(15, 66),
				Size = UDim2.new(if v then 0.52 else 0.72, -15, 0, 44),
				BackgroundTransparency = 1,
				Text = item.ZBucksAmount and NumberFormatting.ZBucks(item.ZBucksAmount)
					or tostring(item.Description or ""),
				Font = if item.ZBucksAmount then Theme.Menu.Fonts.Button else Theme.Menu.Fonts.Body,
				TextColor3 = if item.ZBucksAmount then Theme.Colors.ZBucksTitle else Theme.Menu.TextMuted,
				TextSize = if item.ZBucksAmount then 17 else 13,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = zIndex + 4,
			}),
			UIKit.PriceTag({
				scope = scope,
				Name = "Price",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -12, 1, -12),
				Size = UDim2.fromOffset(156, 38),
				TextSize = 16,
				Text = priceText2,
				TextColor3 = if isRobux then Theme.Menu.Positive else Theme.Colors.ZBucksTitle,
				StrokeColor3 = if isRobux then Theme.Menu.NavigationColors.Play.Accent else Theme.Colors.ZBucksGreen,
				ZIndex = zIndex + 5,
			}),
		},
	})
end

return Cards