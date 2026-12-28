local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local LimitedBundles = require(ReplicatedStorage.common.ZS_Shared.Data.LimitedBundles)
local BundleCard = require(script.Parent.Parent.LobbyShop.BundleCard)
local MarketplacePrices = require(script.Parent.Parent.LobbyShop.MarketplacePrices)
local Art = require(script.Parent.Art)
local Palette = require(script.Parent.Palette)
local Parts = require(script.Parent.Parts)
local View = require(script.Parent.View)

local Shop = {}
local peek = Fusion.peek

local Content = Theme.ZIndex.Content
local Play = Theme.Menu.NavigationColors.Play
local white = Color3.new(1, 1, 1)

local tags
local function makeTags()
	return {
		ZBucks = {
			Fill = Play.Fill,
			Gradient = Play.Gradient,
			Stroke = Theme.Colors.ZBucksGreen,
			Text = Theme.Menu.Text,
		},
		Robux = {
			Fill = Play.Fill,
			Gradient = Play.Gradient,
			Stroke = Play.Accent,
			Text = Theme.Menu.Positive,
		},
		Candy = {
			Fill = Palette.CandyButton.Fill,
			Gradient = Palette.CandyButton.Gradient,
			Stroke = Palette.CandyButton.Stroke,
			Text = Theme.Menu.Text,
		},
		Short = {
			Fill = white,
			Gradient = Palette.ButtonGradient,
			Stroke = Palette.InsufficientStroke,
			Text = Palette.Insufficient,
		},
		Loading = {
			Fill = white,
			Gradient = Palette.ButtonGradient,
			Stroke = Palette.Border,
			Text = Palette.Muted,
			Empty = true,
		},
		Off = {
			Fill = white,
			Gradient = Palette.ButtonGradient,
			Stroke = Palette.InsufficientStroke,
			Text = Palette.Muted,
		},
	}
end

local function rarityColors(rarity) -- 1 equivalent call inferred from this helper
	return ItemData.RarityColors[rarity] or ItemData.RarityColors.Stock
end

local function priceTag(scope, props)
	local look = props.Look
	local visible = scope:Computed(function(use)
		return props.NeedText ~= nil and use(props.NeedText) ~= ""
	end)
	local function textColor(callback)
		return callback(look).Text
	end
	local function lookField(key) -- 3 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return use(look)[key]
		end)
	end
	return UIKit.PriceTag({
		scope = scope,
		Name = "Price",
		AnchorPoint = props.AnchorPoint or Vector2.new(1, 1),
		Position = props.Position or UDim2.new(1, -8, 1, -8),
		Size = props.Size,
		ZIndex = Content + 4,
		BackgroundColor3 = lookField("Fill"), -- inferred equivalent call
		GradientColor = lookField("Gradient"), -- inferred equivalent call
		StrokeColor3 = lookField("Stroke"), -- inferred equivalent call
		TextColor3 = scope:Computed(textColor),
		TextSize = props.TextSize,
		Text = scope:Computed(function(use)
			return (props.Icon or use(look).Empty or use(visible)) and "" or use(props.Text)
		end),
		Children = {
			scope:New("Frame")({
				Name = "LoadingBar",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(0.6, 0, 0, 8),
				Visible = scope:Computed(function(use)
					return use(look).Empty == true
				end),
				BackgroundColor3 = Color3.fromRGB(63, 58, 101),
				BorderSizePixel = 0,
				ZIndex = Content + 5,
				[scope.Children] = { Parts.Corner(scope, 4) },
			}),
			if props.Icon
				then scope:New("Frame")({
					Name = "Row",
					Size = UDim2.fromScale(1, 1),
					Visible = scope:Computed(function(use)
						return not use(look).Empty and not use(visible)
					end),
					BackgroundTransparency = 1,
					ZIndex = Content + 5,
					[scope.Children] = {
						Parts.List(scope, { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = 5 }),
						props.Icon,
						if props.Was
							then Parts.Text(scope, {
								Name = "Was",
								LayoutOrder = 2,
								RichText = true,
								Visible = scope:Computed(function(use)
									return use(props.Was) ~= ""
								end),
								Text = scope:Computed(function(use)
									return "<s>" .. use(props.Was) .. "</s>"
								end),
								TextSize = props.WasSize,
								TextColor3 = Palette.Muted,
								ZIndex = Content + 5,
							})
							else nil,

						Parts.Text(scope, {
							Name = "Amount",
							LayoutOrder = 3,
							Text = props.Text,
							TextSize = props.TextSize,
							TextColor3 = scope:Computed(textColor),
							ZIndex = Content + 5,
						}),
					},
				})
				else nil,

			if props.NeedText then Parts.Text(scope, {
				Name = "Need",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -8, 1, 0),
				Visible = visible,
				Text = props.NeedText,
				TextSize = props.NeedSize,
				TextColor3 = scope:Computed(textColor),
				TextXAlignment = Enum.TextXAlignment.Center,
				Outline = 1,
				ZIndex = Content + 5,
			}) else nil,
		},
	})
end

local function itemViewport(scope, data, itemId, guiObject)
	local image = not ItemData.List[itemId] and Art.ItemIcon(itemId)
	if image then
		return scope:New("ImageLabel")({
			Name = "ItemIcon",
			AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
			Position = guiObject.Position or UDim2.fromScale(0, 0),
			Size = guiObject.Size or UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			ImageTransparency = guiObject.Transparency or 0,
			ZIndex = guiObject.ZIndex or Content + 1,
		})
	end
	local viewportFrame = scope:New("ViewportFrame")({
		Name = "WeaponViewmodel",
		AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
		Position = guiObject.Position or UDim2.fromScale(0, 0),
		Size = guiObject.Size or UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = guiObject.Transparency or 0,
		ZIndex = guiObject.ZIndex or Content + 1,
	})
	if itemId and ItemData.List[itemId] then
		Parts.ItemPreview(data.UI, itemId, viewportFrame)
	end
	return viewportFrame
end

local function tile(scope, data, slot, layoutOrder)
	local dims = data.Dims
	local offerInfo = View.OfferInfo(slot, ItemData.List[slot.ItemId])
	local rarityColors2 = rarityColors(offerInfo.Rarity) -- inferred equivalent call
	local computed = scope:Computed(function(use)
		return View.Offer(data.Config, slot, use(data.Row), use(data.PlayerData).ZBucks)
	end)
	local isZBucks = slot.Currency == "ZBucks"

	local look = scope:Computed(function(use)
		if not use(data.Loaded) then
			return tags.Loading
		elseif isZBucks then
			return tags.ZBucks
		end
		return if use(computed).Affordable then tags.Candy else tags.Short
	end)

	local needText = scope:Computed(function(use)
		return if use(data.FlashSlot) == slot.Slot then View.NeedMoreText(use(computed).Need) else ""
	end)
	local hoverTooltip = Parts.HoverTooltip(scope, data, slot.ItemId)
	local function press()
		data.OnBuy(slot)
	end
	if data.Debug then
		data.Debug.Register("Tile", slot.Slot, { Press = press, Hover = hoverTooltip })
	end
	local card = UIKit.Card({
		scope = scope,
		Name = "Slot_" .. slot.Slot,
		AnchorPoint = Parts.Centred.AnchorPoint,
		Position = Parts.Centred.Position,
		Size = Parts.Centred.Size,
		BackgroundColor3 = rarityColors2.Back,
		StrokeColor3 = rarityColors2.Main,
		StrokeHoverColor3 = Theme.Menu.AccentCyan,
		StrokeThickness = 2,
		InteractionEnabled = data.InteractionEnabled,
		ClipsDescendants = true,
		HoverScale = 1.035,
		OnHoverChanged = hoverTooltip,
		OnClick = press,
		Children = {
			itemViewport(scope, data, slot.ItemId, {
				Transparency = scope:Computed(function(use)
					return if use(data.Loaded) then 0 else 0.75
				end),
			}),
			Parts.Text(scope, {
				Name = "Name",
				Position = UDim2.fromOffset(10, 6),
				Size = UDim2.new(1, -20, 0, 26),
				Text = string.upper(offerInfo.Name),
				TextSize = dims.TileName,
				TextColor3 = rarityColors2.Main,
				Outline = 1,
				ZIndex = Content + 3,
			}),
			priceTag(scope, {
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(
						if use(needText) ~= "" then dims.TilePriceNeedW else dims.TilePriceW,
						dims.TilePriceH
					)
				end),
				Look = look,
				NeedText = needText,
				NeedSize = dims.FlashSize,
				Icon = if isZBucks
					then nil
					else Art.Candy(scope, {
						LayoutOrder = 1,
						Size = UDim2.fromOffset(dims.TilePriceSize + 3, dims.TilePriceSize + 3),
						ZIndex = Content + 5,
					}),
				Was = if isZBucks
					then nil
					else scope:Computed(function(use)
						return if use(computed).Discounted then View.FormatInteger(slot.Price) else ""
					end),
				WasSize = dims.WasSize,
				Text = scope:Computed(function(use)
					return View.PriceText(use(computed))
				end),
				TextSize = dims.TilePriceSize,
			}),
		},
	})
	return Parts.HoverCell(scope, { Name = "Cell_" .. slot.Slot, LayoutOrder = layoutOrder, Card = card })
end

local function featuredBundle(scope, data)
	local dims = data.Dims
	local item = LimitedBundles.GetByBundleId(data.Config.FeaturedBundleId)

	if not item or peek(data.Phase) == "Grace" then
		return nil
	end

	local priceText = MarketplacePrices.Observe(scope, item)
	local hoverSeam = if data.Debug then {} else nil
	local function press()
		data.OnBundle(item)
	end
	local bundleCard = BundleCard.Create(scope, {
		Item = item,
		RewardTileSize = dims.BundleRewardTile,
		PriceText = priceText,
		Size = Parts.Centred.Size,
		Position = Parts.Centred.Position,
		AnchorPoint = Parts.Centred.AnchorPoint,
		InteractionEnabled = data.Loaded,
		UI = data.UI,
		PlayerData = function()
			return peek(data.PlayerData)
		end,
		OnActivate = press,
		HoverSeam = hoverSeam,
	})
	if data.Debug then
		data.Debug.Register("Bundle", 1, { Hover = hoverSeam.Hover, Press = press })
	end
	return Parts.HoverCell(scope, {
		Name = "FeaturedBundleCell",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, dims.FeatH),
		Card = bundleCard,
	})
end

function Shop.Build(scope, data)
	tags = makeTags()
	local dims = data.Dims
	local list = {
		scope:New("UIGridLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			CellPadding = UDim2.fromOffset(dims.Gap, dims.Gap),
			CellSize = UDim2.new(1 / 3, -math.ceil(dims.Gap * 2 / 3), 0, dims.TileH),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
	}
	for i, slot in ipairs(data.Config.Shop.Slots) do
		if ItemData.List[slot.ItemId] then
			table.insert(list, tile(scope, data, slot, i))
		end
	end
	return {
		featuredBundle(scope, data),
		scope:New("Frame")({
			Name = "Grid",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			[scope.Children] = list,
		}),
	}
end

Shop.TAG = tags
Shop.priceTag = priceTag
Shop.itemViewport = itemViewport
Shop.featuredBundle = featuredBundle

return Shop