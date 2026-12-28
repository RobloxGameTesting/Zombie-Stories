local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring
local BundleContents = require(ReplicatedStorage.common.ZS_Shared.Data.BundleContents)
local StarterPackOffer = require(ReplicatedStorage.common.ZS_Shared.Data.StarterPackOffer)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local NumberFormatting = require(script.Parent.NumberFormatting)
local BannerArt = require(script.Parent.BannerArt)

local BundleCard = {}

local function formatTime(currentState, timerSeconds): string
	currentState = math.max(0, math.floor(tonumber(currentState) or 0))
	local days = math.floor(currentState / 86400)
	local hours = math.floor(currentState % 86400 / 3600)
	local minutes = math.floor(currentState % 3600 / 60)
	if timerSeconds then
		return string.format("%02d:%02d:%02d", math.floor(currentState / 3600), minutes, currentState % 60)
	end
	if days > 0 then
		return string.format("%dd %02dh", days, hours)
	end
	return string.format("%02d:%02d", hours, minutes)
end

local function isLowTier(): boolean -- 3 equivalent calls inferred from this helper
	return workspace:GetAttribute("LobbyQualityTiers") == true
		and Players.LocalPlayer:GetAttribute("ResolvedQualityTier") == "Low"
end

local function itemTooltip(scope, ui, itemId, tapReveal) -- 1 equivalent call inferred from this helper
	local itemInfo
	local function closeTooltip() -- 3 equivalent calls inferred from this helper
		if itemInfo and ui.closeItemInfo then
			ui.closeItemInfo(itemInfo)
		end
		itemInfo = nil
	end
	table.insert(scope, closeTooltip)
	return function(a, b)
		if not b and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			if not tapReveal then
				closeTooltip() -- inferred equivalent call
			end
			return
		end
		if a and ui.setupItemInfo and ui.openItemInfo then
			closeTooltip() -- inferred equivalent call
			ui.setupItemInfo(itemId)
			itemInfo = ui.openItemInfo()
		else
			closeTooltip() -- inferred equivalent call
		end
	end
end

function BundleCard.Create(scope, props)
	local item = props.Item

	local v = if item.ProductId == nil and item.Rewards then item else BundleContents.Get(item.ProductId)
	local starterPackRewards = item.StarterPackRewards == true
	local rewardTileSize = props.RewardTileSize or Vector2.new(70, 76)
	if v then
		item.GiftProductId = v.GiftProductId
	end
	local state = scope:Value(false)
	local scopeState = scope:Value(tonumber(item.RemainingTime) or 0)
	if item.RemainingTime then
		local running = true
		table.insert(scope, function()
			running = false
		end)
		task.spawn(function()
			while running and Fusion.peek(scopeState) > 0 do
				task.wait(1)
				if running then
					local clamped = math.max(0, Fusion.peek(scopeState) - 1)
					scopeState:set(clamped)
					if clamped == 0 and props.OnExpired then
						props.OnExpired()
					end
				end
			end
		end)
	end
	local sleepingSpring = useSleepingSpring(
		scope,
		scope:Computed(function(use)
			return if use(state) then 1 else 0
		end),
		28,
		1
	)
	local priceText = props.PriceText or item.PriceText or NumberFormatting.Robux(item.RobuxPrice or item.Price)
	local scope2
	local frame

	local function cleanupContents()
		if scope2 then
			for _, guiObject in ipairs(frame:GetDescendants()) do
				if guiObject.Name == "loadLabel" and guiObject:IsA("GuiObject") then
					guiObject.Visible = false
				end
			end
			scope2:doCleanup()
			scope2 = nil
		end
	end

	local function zbucksTile(scope, zBucks, layoutOrder)
		return UIKit.Card({
			scope = scope,
			Name = "ZBucksReward",
			Size = UDim2.fromOffset(rewardTileSize.X, rewardTileSize.Y),
			LayoutOrder = layoutOrder,
			ZIndex = Theme.ZIndex.Header,
			StrokeColor3 = Theme.Colors.ZBucksGreen,
			Children = {
				scope:New("TextLabel")({
					Size = UDim2.fromScale(1, 0.58),
					BackgroundTransparency = 1,
					Text = "Z$",
					Font = Theme.Menu.Fonts.Title,
					TextColor3 = Theme.Colors.ZBucksTitle,
					TextScaled = true,
				}),
				scope:New("TextLabel")({
					Position = UDim2.fromScale(0, 0.58),
					Size = UDim2.fromScale(1, 0.34),
					BackgroundTransparency = 1,
					Text = NumberFormatting.ZBucks(zBucks),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = math.round(13 * rewardTileSize.Y / 76) }),
					},
				}),
			},
		})
	end

	local function starterPackCrateTile(scope, crateReward, layoutOrder)
		return UIKit.Card({
			scope = scope,
			Name = "StarterPack_" .. crateReward.Name,
			Size = UDim2.fromOffset(rewardTileSize.X, rewardTileSize.Y),
			LayoutOrder = layoutOrder,
			ZIndex = Theme.ZIndex.Header,
			InteractionEnabled = false,
			StrokeColor3 = Theme.Menu.Border,
			Children = {
				scope:New("ImageLabel")({
					Name = "CrateArtwork",
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.new(1, -8, 1, -24),
					BackgroundTransparency = 1,
					Image = crateReward.ImageId,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = Theme.ZIndex.Header + 1,
				}),
				scope:New("TextLabel")({
					Name = "CrateName",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -4),
					Size = UDim2.new(1, -6, 0, 17),
					BackgroundTransparency = 1,
					Text = crateReward.Name,
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Text,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = Theme.ZIndex.Header + 2,
					[scope.Children] = {
						scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
					},
				}),
			},
		})
	end

	local charmItemId = v and v.Rewards and v.Rewards.CharmItemId
	local function charmTile(scope, layoutOrder)
		local exclusive = ItemData.RarityColors.Exclusive or ItemData.RarityColors.Stock
		local Charm = require(ReplicatedStorage.common.SharedResources.Attachments.AttachmentProperties.Charm)
		for k, v in Charm do
			if v.ID == charmItemId then
				return UIKit.ItemTile({
					scope = scope,
					Name = "CharmReward",
					Size = UDim2.fromOffset(rewardTileSize.X, rewardTileSize.Y),
					LayoutOrder = layoutOrder,
					ZIndex = Theme.ZIndex.Header,
					DisplayName = v.Alias,
					NameColor = props.RewardNameColor or exclusive.Main,
					BackgroundColor3 = exclusive.Back,
					BorderColor3 = exclusive.Main,
					StrokeThickness = 1,
					InteractionEnabled = false,
					RenderViewport = function(p)
						require(script.Parent.Parent.CharmPreview).Paint(p, k)
					end,
				})
			end
		end
		return nil
	end

	local function mountContents()
		if scope2 or not v and not starterPackRewards or isLowTier() and not props.TapReveal then -- inferred equivalent call
			return
		end
		scope2 = Fusion.scoped(Fusion)
		local list = {
			scope2:New("UIGridLayout")({
				CellSize = UDim2.fromOffset(rewardTileSize.X, rewardTileSize.Y),
				CellPadding = UDim2.fromOffset(12, 12),
				FillDirectionMaxCells = 5,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			scope2:New("UIPadding")({
				PaddingTop = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
		}
		local layoutOrder = 0
		if starterPackRewards then
			for _, crateReward in ipairs(StarterPackOffer.CrateRewards) do
				layoutOrder += 1
				table.insert(list, starterPackCrateTile(scope2, crateReward, layoutOrder))
			end
			layoutOrder += 1
			table.insert(list, zbucksTile(scope2, StarterPackOffer.ZBucks, layoutOrder))
		else
			for _, v2 in ipairs(v.Rewards and v.Rewards.Items or {}) do
				layoutOrder += 1
				local itemId = tostring(v2.ItemId)
				local item2 = ItemData.List[itemId]
				local stock = ItemData.RarityColors[item2 and item2.Rarity or "Stock"] or ItemData.RarityColors.Stock
				local onHoverChanged = itemTooltip(scope2, props.UI, itemId, props.TapReveal) -- inferred equivalent call
				local itemTile = UIKit.ItemTile({
					scope = scope2,
					Name = "Reward_" .. itemId,
					Size = UDim2.fromOffset(rewardTileSize.X, rewardTileSize.Y),
					LayoutOrder = layoutOrder,
					ZIndex = Theme.ZIndex.Header,
					DisplayName = item2 and item2.Name or itemId,
					NameColor = props.RewardNameColor or stock.Main,
					BackgroundColor3 = stock.Back,
					BorderColor3 = stock.Main,
					StrokeThickness = 1,
					InteractionEnabled = props.InteractionEnabled,
					HoverScale = 1.08,
					OnHoverChanged = onHoverChanged,
					OnClick = if props.TapReveal
						then function()
							if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
								onHoverChanged(true, true)
							else
								props.OnActivate(item)
							end
						end
						else nil,

					RenderViewport = function(p)
						if props.UI.setupItemPreview then
							props.UI.setupItemPreview(itemId, p, v2.Tradable == true)
						end
					end,
				})
				table.insert(list, itemTile)
			end
		end
		if charmItemId then
			layoutOrder += 1
			table.insert(list, charmTile(scope2, layoutOrder))
		end
		if v and v.Rewards and (tonumber(v.Rewards.ZBucks) or 0) > 0 then
			layoutOrder += 1
			table.insert(list, zbucksTile(scope2, v.Rewards.ZBucks, layoutOrder))
		end
		scope2:New("Frame")({
			Name = "ContentsGrid",
			Parent = frame,
			Position = UDim2.fromOffset(10, 62),
			Size = UDim2.new(1, -20, 1, -116),
			BackgroundTransparency = 1,
			ZIndex = Theme.ZIndex.Header,
			[scope2.Children] = list,
		})
	end

	scope:Observer(state):onChange(function()
		if Fusion.peek(state) then
			mountContents()
		else
			cleanupContents()
		end
	end)
	table.insert(scope, cleanupContents)

	frame = scope:New("Frame")({
		Name = "RevealedFace",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "RevealBackdrop",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = scope:Computed(function(use)
					return 1 - use(sleepingSpring) * 0.97
				end),
				BorderSizePixel = 0,
				ZIndex = 3,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("UIGradient")({
						Color = Theme.Menu.ButtonGradient,
						Rotation = Theme.Menu.ShadeRotation,
					}),
				},
			}),
		},
	})

	local bannerArt = item.BannerArt
	local value = scope:Value(Vector2.zero)

	local computed = if bannerArt
		then scope:Computed(function(use)
			return BannerArt.Layout(use(value), bannerArt)
		end)
		else nil

	local imageLabel = scope:New("ImageLabel")({
		Name = "Artwork",
		Size = if computed
			then scope:Computed(function(use)
				return use(computed).Size
			end)
			else UDim2.fromScale(1, 1),
		Position = if computed
			then scope:Computed(function(use)
				return use(computed).Position
			end)
			else nil,

		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = if item.ImageId then "rbxassetid://" .. tostring(item.ImageId):gsub("rbxassetid://", "") else "",
		ImageTransparency = sleepingSpring,
		ScaleType = if bannerArt then Enum.ScaleType.Stretch else Enum.ScaleType.Crop,
		ZIndex = 2,
		[scope.Children] = {
			if bannerArt then scope:New("UIGradient")({
				Name = "SideFade",
				Enabled = scope:Computed(function(use)
					return use(computed).Faded
				end),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(BannerArt.FadeEdge, 0),
					NumberSequenceKeypoint.new(1 - BannerArt.FadeEdge, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}) else scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
		},
	})
	local frame2 = scope:New("Frame")({
		Name = "RestingFace",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		[scope.Children] = {
			if bannerArt then scope:New("Frame")({
				Name = "ArtworkClip",
				Size = UDim2.fromScale(1, 1),

				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = sleepingSpring,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 2,
				[scope.Out("AbsoluteSize")] = value,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					imageLabel,
				},
			}) else imageLabel,
		},
	})

	local function onHover(p)
		if props.TapReveal and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			return
		elseif
			isLowTier() and not props.TapReveal -- inferred equivalent call
			or UserInputService:GetLastInputType() == Enum.UserInputType.Touch
		then
			state:set(false)
			return
		end
		state:set(p)
	end
	table.insert(scope, Players.LocalPlayer:GetAttributeChangedSignal("ResolvedQualityTier"):Connect(function()
		if isLowTier() then -- inferred equivalent call
			state:set(false)
		end
	end))
	local function press()
		if props.InteractionEnabled ~= nil and not Fusion.peek(props.InteractionEnabled) then
			return false
		end

		if
			props.TapReveal
			and UserInputService:GetLastInputType() == Enum.UserInputType.Touch
			and not Fusion.peek(state)
		then
			if props.OnReveal then
				props.OnReveal()
			end
			state:set(true)
			return false
		end
		return props.OnActivate(item)
	end
	if props.HoverSeam then
		function props.HoverSeam.Reveal(p)
			state:set(p)
		end
		props.HoverSeam.Press = press
		props.HoverSeam.Hover = onHover
	end

	local card = UIKit.Card({
		scope = scope,
		Name = "Bundle_" .. tostring(item.ProductId or item.BundleId),
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ClipsDescendants = true,
		StrokeColor3 = if item.Special then Theme.Menu.Accent else Theme.Menu.Border,
		StrokeHoverColor3 = Theme.Menu.Positive,
		InteractionEnabled = props.InteractionEnabled,
		OnClick = press,
		HoverScale = 1.035,
		OnHoverChanged = onHover,
		Children = {
			frame2,
			frame,
			scope:New("TextLabel")({
				Name = "Name",
				Position = UDim2.fromOffset(14, 10),
				Size = UDim2.new(1, if item.RemainingTime then -136 else -64, 0, 46),
				BackgroundTransparency = 1,
				Text = string.upper(item.Name or "BUNDLE"),
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextSize = 23,

				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 7,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
				},
			}),
			if item.RemainingTime
				then scope:New("TextLabel")({
					Name = "Timer",
					Position = UDim2.new(1, -12, 0, 12),
					AnchorPoint = Vector2.new(1, 0),
					Size = UDim2.fromOffset(108, 24),
					BackgroundColor3 = Theme.Menu.PanelInset,
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					Text = scope:Computed(function(use)
						return formatTime(use(scopeState), item.TimerSeconds == true)
					end),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Accent,
					TextSize = 13,
					ZIndex = 7,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					},
				})
				else nil,

			UIKit.PriceTag({
				scope = scope,
				Name = "Price",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -12, 1, -12),
				Size = UDim2.fromOffset(132, 34),
				Text = priceText,
				TextColor3 = Theme.Menu.Positive,
				ZIndex = 8,
			}),
		},
	})
	return card
end

return BundleCard