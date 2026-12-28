local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ItemData = require(ReplicatedStorage.common.ItemData)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local Package = script.Parent.Parent.Parent
local Parts = require(Package.HalloweenEvent.Parts)
local Palette = require(Package.HalloweenEvent.Palette)
local LimitedBundles = require(ReplicatedStorage.common.ZS_Shared.Data.LimitedBundles)
local MarketplacePrices = require(Package.LobbyShop.MarketplacePrices)
local BundleCard = require(Package.LobbyShop.BundleCard)
local ShopView = require(script.Parent.Parent.ShopView)
local View = require(script.Parent.Parent.View)
local Shop = {}

local function touch(): boolean -- 2 equivalent calls inferred from this helper
	return UserInputService:GetLastInputType() == Enum.UserInputType.Touch
end

local function clearTooltips(gui, p) -- 4 equivalent calls inferred from this helper
	for k in gui.TooltipClosers do
		if k ~= p then
			k()
		end
	end
	gui.Selected:set(nil)
end

local function tile(scope, gui, slot)
	local dims, slot2 = gui.Dims, slot.Slot
	local item = ItemData.List[slot.ItemId]
	local stock = ItemData.RarityColors[item.Rarity] or ItemData.RarityColors.Stock
	local state = scope:Computed(function(use)
		return ShopView.Offer(gui.Config, slot, use(gui.Row), use(gui.Loaded), use(gui.PendingSlot))
	end)
	local value = scope:Value(false)
	local hoverTooltip = Parts.HoverTooltip(scope, gui, slot.ItemId)
	local function hover(p)
		if not touch() then -- inferred equivalent call
			value:set(p)
			hoverTooltip(p)
		end
	end
	local function press()
		if not Fusion.peek(gui.Loaded) or Fusion.peek(gui.Pending) then
			return
		elseif touch() and Fusion.peek(gui.Selected) ~= slot2 then -- inferred equivalent call
			clearTooltips(gui) -- inferred equivalent call
			gui.Selected:set(slot2)
			hoverTooltip(true, true)
			return
		end
		clearTooltips(gui) -- inferred equivalent call
		gui.Buy(slot)
	end
	local yOffset = if gui.Compact then 18 else 26
	local viewportFrame = scope:New("ViewportFrame")({
		Name = "WeaponViewmodel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -(gui.Compact and 70 or 120), 1, 0),
		BackgroundTransparency = 1,
		ImageTransparency = scope:Computed(function(use)
			return if use(state).Look == "Loading" then 0.7 else 0
		end),
	})
	local text = "ShopTileArt_" .. slot.ItemId
	if not gui.ChristmasUI.Image(text) then
		Parts.ItemPreview(gui.UI, slot.ItemId, viewportFrame)
	end
	local scopeState = scope:Computed(function(use)
		local currentState = use(state)
		if currentState.Look == "Short" and use(gui.FlashSlot) == slot2 then
			return (ShopView.NeedMoreText(currentState.Need))
		end
		return ""
	end)
	local card = UIKit.Card({
		scope = scope,
		Name = "Slot_" .. slot2,
		AnchorPoint = Parts.Centred.AnchorPoint,
		Position = Parts.Centred.Position,
		Size = Parts.Centred.Size,
		BackgroundColor3 = stock.Back,
		StrokeThickness = 2,
		ClipsDescendants = true,
		StrokeColor3 = scope:Computed(function(use)
			return if use(value) or use(gui.Selected) == slot2 then Theme.Menu.AccentCyan else stock.Main
		end),
		StrokeHoverColor3 = Theme.Menu.AccentCyan,
		HoverScale = 1.035,
		OnHoverChanged = hover,
		OnClick = press,
		Children = {
			gui.Helpers.ImageSlot(scope, text, {
				Viewport = viewportFrame,
				SlotLabels = gui.SlotLabels,
				Position = UDim2.fromOffset(0, if gui.Compact then 16 else 22),
				Size = UDim2.new(1, 0, 0, dims.TileH - (gui.Compact and 50 or 70)),
			}),
			gui.Helpers.ImageSlot(scope, "Ornament", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 4),
				Size = UDim2.fromOffset(dims.Ornament.X, dims.Ornament.Y),
				Tint = stock.Main,
				ZIndex = 3,
				SlotLabels = gui.SlotLabels,
			}),
			Parts.Text(scope, {
				Name = "ItemName",
				Text = string.upper(item.Name),
				Position = UDim2.fromOffset(10, 6),
				Size = UDim2.new(1, -10 - dims.NameInset, 0, yOffset),
				MaxTextSize = if gui.Compact then 12 else 17,
				TextColor3 = stock.Main,
				Outline = 1,
				Font = Enum.Font.GothamBold,
			}),
			Parts.Chip(scope, {
				Name = "Owned",
				Visible = scope:Computed(function(use)
					return use(state).Owned > 0
				end),
				Text = scope:Computed(function(use)
					return ShopView.OwnedText(use(state).Owned)
				end),
				Position = UDim2.fromOffset(10, yOffset + 7),
				Height = if gui.Compact then 20 else 26,
				TextSize = if gui.Compact then 10 else 13,
				BackgroundColor3 = Palette.PanelInset,
				TextColor3 = Palette.Gold,
				StrokeColor3 = Palette.GoldTag.Keypoints[2].Value,
			}),
			scope:Computed(function(use, scope)
				local currentState = use(state)
				local currentState2 = use(scopeState)
				local tilePriceW = if currentState2 == "" then dims.TilePriceW elseif gui.Compact then 150 else 210
				return gui.Helpers.PriceTag(scope, currentState.Look, currentState.Price, {
					Name = "Price",
					AnchorPoint = Vector2.one,
					Position = UDim2.new(1, -8, 1, -8),
					Size = UDim2.fromOffset(tilePriceW, dims.TilePriceH),
					SlotLabels = gui.SlotLabels,
					Text = if currentState.Look == "Short"
						then (if currentState2 ~= "" then currentState2 else View.FormatInteger(currentState.Price))
						else nil,

					ShortIcon = currentState.Look == "Short" and currentState2 == "",
					TextSize = if gui.Compact then 12 else 15,
				})
			end),
		},
	})
	if gui.Debug then
		gui.Debug.Register("Tile", slot2, {
			Press = press,
			Hover = hover,
			Read = function()
				return {
					Name = item.Name,
					Look = Fusion.peek(state).Look,
					NeedText = Fusion.peek(scopeState),
					PriceText = card.Price.Label.Text,
					Bar = card.Price:FindFirstChild("Bar") ~= nil,
					Owned = card.Owned.Visible,
					OwnedText = card.Owned.Text,
					Stroke = card.UIStroke.Color,
					AbsolutePosition = card.AbsolutePosition,
					AbsoluteSize = card.AbsoluteSize,
					PricePosition = card.Price.AbsolutePosition,
					PriceSize = card.Price.AbsoluteSize,
				}
			end,
		})
	end
	return Parts.HoverCell(scope, { Name = "Cell_" .. slot2, LayoutOrder = slot2, Card = card })
end

function Shop.BundleRow(scope, gui, bundle, p: number)
	local dims = gui.Dims
	local item = LimitedBundles.GetByBundleId(bundle)
	item.Type = "LimitedBundle"
	if item.EndTimestamp then
		item.RemainingTime = math.max(0, item.EndTimestamp - workspace:GetServerTimeNow())
	end
	local priceText = ShopView.Bundle(item).PriceText or MarketplacePrices.Observe(scope, item)
	local hoverSeam = {}
	local function close()
		hoverSeam.Reveal(false)
	end
	local bundleCard = BundleCard.Create(scope, {
		Item = item,
		RewardTileSize = dims.BundleRewardTile,
		RewardNameColor = Color3.new(1, 1, 1),
		PriceText = priceText,
		Size = Parts.Centred.Size,
		Position = Parts.Centred.Position,
		AnchorPoint = Parts.Centred.AnchorPoint,
		InteractionEnabled = gui.Loaded,
		UI = gui.UI,
		TapReveal = true,
		OnReveal = function()
			clearTooltips(gui) -- inferred equivalent call
		end,
		OnActivate = function(): boolean
			clearTooltips(gui, close) -- inferred equivalent call
			if not ShopView.IsPurchasable(item) then
				return false
			end
			gui.Shop.HandleItemClick(item)
			return true
		end,
		HoverSeam = hoverSeam,
	})
	gui.TooltipClosers[close] = true
	table.insert(scope, function()
		gui.TooltipClosers[close] = nil
	end)
	if gui.Debug then
		gui.Debug.Register("Bundle", p, {
			Press = hoverSeam.Press,
			Hover = hoverSeam.Hover,
			Read = function()
				local contentsGrid = bundleCard.RevealedFace:FindFirstChild("ContentsGrid")
				local rewards = 0
				if contentsGrid then
					for _, child in contentsGrid:GetChildren() do
						if child.Name:match("^Reward_") then
							rewards += 1
						end
					end
				end
				return {
					Name = bundleCard:FindFirstChild("Name").Text,
					PriceText = bundleCard.Price.Label.Text,
					Timer = if bundleCard:FindFirstChild("Timer") then bundleCard.Timer.Text else nil,
					Artwork = { Image = bundleCard.RestingFace:FindFirstChild("Artwork", true).Image },
					Revealed = contentsGrid ~= nil,
					Rewards = rewards,
					AbsolutePosition = bundleCard.AbsolutePosition,
					AbsoluteSize = bundleCard.AbsoluteSize,
					PricePosition = bundleCard.Price.AbsolutePosition,
					PriceSize = bundleCard.Price.AbsoluteSize,
				}
			end,
		})
	end
	return Parts.HoverCell(scope, {
		Name = "BundleCell_" .. p,
		LayoutOrder = p + 2,
		Size = UDim2.new(1, 0, 0, dims.BundleH),
		Card = bundleCard,
	})
end

function Shop.Build(scope, gui)
	local dims = gui.Dims
	local shop = gui.Config and gui.Config.Shop or { Slots = {}, Bundles = {} }
	local children = {}
	if gui.ChristmasUI.Image("ShopBanner") then
		table.insert(
			children,
			gui.Helpers.ImageSlot(scope, "ShopBanner", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, dims.BannerH),
				Width = dims.PageW - dims.ShopPad * 2,
				Height = dims.BannerH,
				SlotLabels = gui.SlotLabels,
				Transparency = scope:Computed(function(use)
					return if use(gui.Loaded) then 0 else 0.55
				end),
			})
		)
	end

	local function section(p, layoutOrder)
		local labelWidth = if gui.Compact then 100 else 145
		local child = gui.Helpers.SectionLabel(scope, p, {
			SlotLabels = gui.SlotLabels,
			LabelWidth = labelWidth,
			DividerWidth = dims.PageW - 2 * dims.ShopPad - labelWidth - 8,
			TextSize = if gui.Compact then 13 else 18,
		})
		child.LayoutOrder = layoutOrder
		table.insert(children, child)
	end
	section("BUNDLES", 2)
	for k, bundle in shop.Bundles do
		table.insert(children, Shop.BundleRow(scope, gui, bundle, k))
	end
	section("EVENT ITEMS", 7)
	local list = {
		scope:New("UIGridLayout")({
			CellPadding = UDim2.fromOffset(dims.ShopGap, dims.ShopGap),
			CellSize = UDim2.new(1 / 3, -math.ceil(2 * dims.ShopGap / 3), 0, dims.TileH),
			FillDirectionMaxCells = 3,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for _, slot in shop.Slots do
		table.insert(list, tile(scope, gui, slot))
	end
	table.insert(
		children,
		scope:New("Frame")({
			Name = "Grid",
			LayoutOrder = 8,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 2 * dims.TileH + dims.ShopGap),
			[scope.Children] = list,
		})
	)

	local instance = UIKit.ScrollList({
		scope = scope,
		Name = "ShopScroll",
		Padding = UDim.new(0, dims.Pad),
		ContentPadding = dims.Pad,
		Scale = gui.Scale,
		ZIndex = 2,
		Children = children,
	})
	local uiPadding = instance:FindFirstChildOfClass("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, dims.ShopPad)
	uiPadding.PaddingRight = UDim.new(0, dims.ShopPad)
	return {
		gui.Helpers.ImageSlot(scope, "ShopBackground", {
			Width = dims.PageW,
			Height = dims.PageH,
			SlotLabels = gui.SlotLabels,
		}),
		instance,
	}
end
return Shop