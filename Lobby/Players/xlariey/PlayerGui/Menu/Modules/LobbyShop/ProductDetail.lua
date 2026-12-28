local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local BundleContents = require(ReplicatedStorage.common.ZS_Shared.Data.BundleContents)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local NumberFormatting = require(script.Parent.NumberFormatting)

local ProductDetail = {}

local byTier = {
	Tier1 = "rbxassetid://4936288857",
	Tier2 = "rbxassetid://4936350857",
	Tier3 = "rbxassetid://4936401476",
	Tier4 = "rbxassetid://4936600166",
	Tier5 = "rbxassetid://4936666860",
}

local function detailText(data, dynamicPriceText): string
	local v = dynamicPriceText or data.PriceText
	if v then
		v = NumberFormatting.NormalizeZBucksText(v)
	else
		local robuxPrice = data.RobuxPrice or data.Price or ""
		if data.Currency == "ZBucks" then
			v = NumberFormatting.ZBucks(robuxPrice)
		elseif type(robuxPrice) == "string" then
			v = NumberFormatting.NormalizeRobuxText(robuxPrice)
		else
			v = NumberFormatting.Robux(robuxPrice)
		end
	end
	local text = if data.ZBucksAmount then "\n" .. NumberFormatting.ZBucks(data.ZBucksAmount) else ""
	return string.format("%s%s\n%s", v, text, tostring(data.Description or ""))
end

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

function ProductDetail.Create(scope, data)
	local open = scope:Value(false)
	local state = scope:Value({})
	local title = scope:Computed(function(use): string
		local entry = use(state)[1]
		return string.upper(tostring(entry and entry.Name or "ITEM DETAILS"))
	end)
	local text = scope:Computed(function(use)
		local data = use(state)[1]
		return if data then detailText(data, data.DynamicPriceText and use(data.DynamicPriceText)) else ""
	end)
	local scopeText = scope:Computed(function(use)
		local entry = use(state)[1]
		return entry and entry.IsFree and "OPEN" or "BUY"
	end)

	local children = scope:ForValues(state, function(_, scope, value)
		local bundleContent = BundleContents.Get(value.ProductId)

		local frame = scope:New("Frame")({
			Name = "ProductDetailContent",
			Size = UDim2.new(1, 0, 0, if bundleContent then 144 else 120),
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 8),
				}),
			},
		})

		local item = value.ItemId and ItemData.List[tostring(value.ItemId)]
		if item then
			local frame2 = scope:New("Frame")({
				Name = "ItemPreviewHolder",
				Size = UDim2.new(1, 0, 0, if bundleContent then 64 else 120),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = Theme.ZIndex.Modal + 3,
				Parent = frame,
				[scope.Children] = {
					scope:New("UIAspectRatioConstraint")({
						AspectRatio = 1,
						DominantAxis = Enum.DominantAxis.Height,
					}),
				},
			})
			local viewportFrame = scope:New("ViewportFrame")({
				Name = "ItemPreview",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0.15,
				ZIndex = Theme.ZIndex.Modal + 3,
				Parent = frame2,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }),
					scope:New("UIGradient")({ Color = Theme.Menu.Shade, Rotation = Theme.Menu.ShadeRotation }),
				},
			})
			if data.UI.setupItemPreview then
				data.UI.setupItemPreview(tostring(value.ItemId), viewportFrame)
			end
		else
			local image
			if value.Type == "ZBucks" then
				image = byTier[value.Tier] or "rbxassetid://4936288857"
			elseif value.ImageId then
				image = "rbxassetid://" .. tostring(value.ImageId):gsub("rbxassetid://", "")
			else
				image = ""
			end

			local _imageLabel = scope:New("ImageLabel")({
				Name = "ProductArtwork",
				Size = UDim2.new(1, 0, 0, if bundleContent then 64 else 120),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0.15,
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = Theme.ZIndex.Modal + 3,
				Parent = frame,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }),
					scope:New("UIAspectRatioConstraint")({
						AspectRatio = 1,
						DominantAxis = Enum.DominantAxis.Height,
					}),
				},
			})
		end

		if bundleContent then
			local list = {
				scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}),
			}
			for layoutOrder, v in ipairs(bundleContent.Rewards and bundleContent.Rewards.Items or {}) do
				local itemId = tostring(v.ItemId)
				local item2 = ItemData.List[itemId]
				local stock = ItemData.RarityColors[item2 and item2.Rarity or "Stock"] or ItemData.RarityColors.Stock
				table.insert(
					list,
					UIKit.ItemTile({
						scope = scope,
						Name = "DetailReward_" .. itemId,
						Size = UDim2.fromOffset(62, 68),
						LayoutOrder = layoutOrder,
						DisplayName = item2 and item2.Name or itemId,
						NameColor = stock.Main,
						BackgroundColor3 = stock.Back,
						BorderColor3 = stock.Main,
						StrokeThickness = 1,
						HoverScale = 1.08,
						OnHoverChanged = itemTooltip(scope, data.UI, itemId), -- inferred equivalent call
						RenderViewport = function(p)
							if data.UI.setupItemPreview then
								data.UI.setupItemPreview(itemId, p, v.Tradable == true)
							end
						end,
					})
				)
			end

			if bundleContent.Rewards and (tonumber(bundleContent.Rewards.ZBucks) or 0) > 0 then
				table.insert(
					list,
					scope:New("TextLabel")({
						Name = "ZBucksReward",
						Size = UDim2.fromOffset(62, 68),
						LayoutOrder = #list,
						BackgroundColor3 = Theme.Menu.NavigationColors.Play.Fill,
						Text = NumberFormatting.Commas(bundleContent.Rewards.ZBucks) .. "\nZ$",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Colors.ZBucksTitle,
						TextSize = 17,
						ZIndex = Theme.ZIndex.Modal + 3,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }),
							scope:New("UIGradient")({ Color = Theme.Menu.NavigationColors.Play.Gradient }),
						},
					})
				)
			end

			scope:New("ScrollingFrame")({
				Name = "BundleContents",
				Size = UDim2.new(1, 0, 0, 72),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				CanvasSize = UDim2.fromScale(0, 0),
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ZIndex = Theme.ZIndex.Modal + 3,
				Parent = frame,
				[scope.Children] = list,
			})
		end

		return frame
	end)

	UIKit.Modal({
		scope = scope,
		Parent = data.Parent,
		Name = "MobileProductDetail",
		PanelScale = data.PanelScale,
		Open = open,
		ScrimTransparency = 1,
		Title = title,
		Text = text,
		Size = UDim2.fromOffset(520, 0),
		HorizontalPadding = 14,
		VerticalPadding = 8,
		Spacing = 6,
		TitleTextSize = 19,
		BodyTextSize = 15,
		ButtonHeight = 34,
		Children = children,
		Buttons = {
			{
				Text = scopeText,
				Color = Theme.Menu.Positive,
				TextColor = Theme.Menu.Positive,
				StrokeColor = Theme.Menu.NavigationColors.Play.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Play.Fill,
				GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
				OnClick = function()
					local entry = Fusion.peek(state)[1]
					if entry then
						data.OnPurchase(entry)
					end
				end,
			},
			{
				Text = "BACK",
				Color = Theme.Colors.CloseButton,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Cancel.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Cancel.Fill,
				GradientColor = Theme.Menu.NavigationColors.Cancel.Gradient,
			},
		},
	})

	local functions = {}
	function functions.Open(p)
		state:set({ p })
		open:set(true)
	end
	function functions.Close()
		open:set(false)
	end
	return functions
end

return ProductDetail