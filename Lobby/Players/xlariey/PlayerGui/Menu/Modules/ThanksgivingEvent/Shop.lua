local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local TooltipGate = require(ReplicatedStorage.common.ZS_Framework.UI.TooltipGate)
local LimitedBundles = require(ReplicatedStorage.common.ZS_Shared.Data.LimitedBundles)

local HalloweenEvent = script.Parent.Parent.HalloweenEvent
local Shop = require(HalloweenEvent.Shop)
local Parts = require(HalloweenEvent.Parts)
local BundleCard = require(script.Parent.Parent.LobbyShop.BundleCard)
local MarketplacePrices = require(script.Parent.Parent.LobbyShop.MarketplacePrices)
local View = require(script.Parent.View)

local Shop2 = {}
local peek = Fusion.peek

local Content = Theme.ZIndex.Content

local function getBundle(p)
	return p and LimitedBundles.GetByBundleId(p)
end

local function isItem(key): boolean
	return ItemData.List[key] ~= nil
end

function Shop2.Entries(config)
	return View.ShopEntries(config, getBundle, isItem)
end

function Shop2.Featured(config)
	return View.Featured(config, getBundle)
end

local function zbucksTile(scope, data, props)
	local dims = data.Dims
	local entry = props.Entry
	local item = ItemData.List[entry.ItemId]
	local stock = ItemData.RarityColors[item.Rarity] or ItemData.RarityColors.Stock

	local clone = table.clone(Shop.TAG.ZBucks)
	clone.Text = data.Palette.ZText
	local computed = scope:Computed(function(use)
		return math.max(0, entry.Price - (tonumber(use(data.PlayerData).ZBucks) or 0))
	end)
	local scopeComputed = scope:Computed(function(use)
		return use(data.FlashId) == entry.Id
	end)
	local look = scope:Computed(function(use)
		if not use(data.Loaded) then
			return Shop.TAG.Loading
		end
		return if use(scopeComputed) then Shop.TAG.Short else clone
	end)
	local needText = scope:Computed(function(use)
		return if use(scopeComputed) then View.NeedMoreText(use(computed)) else ""
	end)
	local hoverTooltip = Parts.HoverTooltip(scope, data, entry.ItemId)
	local function press()
		TooltipGate.Hide()
		hoverTooltip(false)
		data.OnBuy(props)
	end
	if data.Debug then
		data.Debug.Register("Tile", entry.Id, { Press = press, Hover = hoverTooltip })
	end
	local card = UIKit.Card({
		scope = scope,
		Name = "Tile",
		AnchorPoint = Parts.Centred.AnchorPoint,
		Position = Parts.Centred.Position,
		Size = Parts.Centred.Size,
		BackgroundColor3 = stock.Back,
		StrokeColor3 = stock.Main,
		StrokeHoverColor3 = Theme.Menu.AccentCyan,
		StrokeThickness = 2,
		InteractionEnabled = data.InteractionEnabled,
		ClipsDescendants = true,
		HoverScale = 1.035,
		OnHoverChanged = hoverTooltip,
		OnClick = press,
		Children = {
			Shop.itemViewport(scope, data, entry.ItemId, {
				Transparency = scope:Computed(function(use)
					return if use(data.Loaded) then 0 else 0.75
				end),
			}),
			Parts.Text(scope, {
				Name = "Name",
				Position = UDim2.fromOffset(10, 6),
				Size = UDim2.new(1, -20, 0, 26),
				Text = string.upper(item.Name),
				TextSize = dims.TileName,
				TextColor3 = stock.Main,
				Outline = 1,
				ZIndex = Content + 3,
			}),
			Shop.priceTag(scope, {
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(
						if use(scopeComputed) then dims.TilePriceNeedW else dims.TilePriceW,
						dims.TilePriceH
					)
				end),
				Look = look,
				NeedText = needText,
				NeedSize = dims.FlashSize,
				Text = View.ZPriceText(entry.Price),
				TextSize = dims.TilePriceSize,
			}),
		},
	})
	return Parts.HoverCell(scope, {
		Name = "ZBucks_" .. entry.Id,
		LayoutOrder = props.LayoutOrder,
		Card = card,
	})
end

local function robuxCell(scope, data, props)
	local dims = data.Dims
	local bundle = props.Bundle
	local function press()
		data.OnBundle(bundle)
	end
	if data.Debug then
		data.Debug.Register("Tile", props.Entry.Id, { Press = press })
	end
	local bundleCard = BundleCard.Create(scope, {
		Item = bundle,
		RewardTileSize = dims.BundleRewardTile,
		PriceText = MarketplacePrices.Observe(scope, bundle),
		Size = Parts.Centred.Size,
		Position = Parts.Centred.Position,
		AnchorPoint = Parts.Centred.AnchorPoint,
		InteractionEnabled = data.Loaded,
		UI = data.UI,
		PlayerData = function()
			return peek(data.PlayerData)
		end,
		OnActivate = press,
	})
	return Parts.HoverCell(scope, {
		Name = "Robux_" .. props.Entry.Id,
		LayoutOrder = props.LayoutOrder,
		Card = bundleCard,
	})
end

function Shop2.Build(scope, data)
	local dims = data.Dims
	local list = {
		scope:New("UIGridLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			CellPadding = UDim2.fromOffset(dims.Gap, dims.Gap),
			CellSize = UDim2.new(1 / 3, -math.ceil(dims.Gap * 2 / 3), 0, dims.TileH),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
	}
	for _, data2 in ipairs(Shop2.Entries(data.Config)) do
		local v = if data2.Currency == "Robux" then robuxCell(scope, data, data2) else zbucksTile(scope, data, data2)
		table.insert(list, v)
	end
	return {
		if not data.Compact and Shop2.Featured(data.Config) then Shop.featuredBundle(scope, data) else nil,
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

function Shop2.BuildSide(p, p2)
	if not Shop2.Featured(p2.Config) then
		return nil
	end
	return Shop.featuredBundle(p, p2)
end

return Shop2