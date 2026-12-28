local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local AvatarProvider = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.AvatarProvider)
local BundleContents = require(ReplicatedStorage.common.ZS_Shared.Data.BundleContents)
local GiftProducts = require(ReplicatedStorage.common.ZS_Shared.Data.GiftProducts)
local PurchasePrompt = require(ReplicatedStorage.common.ZS_Shared.Util.PurchasePrompt)

local LobbyNet = require(script.Parent.Parent.LobbyNet)
local NumberFormatting = require(script.Parent.NumberFormatting)
local ShopData = require(script.Parent.Parent.FusionShop.ShopData)

local GiftingUI = {}

local vector2 = Vector2.new(960, 640)

local v = {
	Tier1 = "rbxassetid://4936288857",
	Tier2 = "rbxassetid://4936350857",
	Tier3 = "rbxassetid://4936401476",
	Tier4 = "rbxassetid://4936600166",
	Tier5 = "rbxassetid://4936666860",
}

local flag = false
local scope
local enabled
local state
local value
local scopeState
local state2
local state3
local state4
local state5
local count = 0
local flag2 = false
local v2
local options
local valuesByKey = {}

local function imageId(imageId2): string -- 2 equivalent calls inferred from this helper
	if imageId2 == nil then
		return ""
	end
	local text = tostring(imageId2)
	return if string.find(text, "^rbxassetid://") then text else "rbxassetid://" .. text
end

local function detailText(data)
	if data.ZBucksAmount then
		return NumberFormatting.Commas(data.ZBucksAmount) .. " ZBUCKS"
	end
	if data.ReviveCount then
		return string.format("%d REVIVE%s", data.ReviveCount, data.ReviveCount == 1 and "" or "S")
	end
	local description = tostring(data.Description or "Robux gift")
	return string.gsub(description, "\n", " ")
end

local function productArtwork(data)
	if data.Type == "ZBucks" then
		return v[data.Tier] or "rbxassetid://4936288857"
	end
	return imageId(data.ImageId) -- inferred equivalent call
end

local function collectGiftProducts()
	local clones = {}
	local function append(list)
		for _, item in ipairs(list) do
			if item.Giftable == false then
				continue
			end
			local clone = table.clone(item)
			local bundleContent = BundleContents.Get(clone.ProductId)
			local giftProductId = clone.GiftProductId or bundleContent and bundleContent.GiftProductId
			local promptProduct = GiftProducts.ResolvePromptProduct(clone.ProductId, giftProductId)
			if promptProduct then
				clone.PromptProductId = promptProduct
				table.insert(clones, clone)
			end
		end
	end

	append(ShopData.GetZBucksItems())
	append(ShopData.GetReviveItems())
	append(ShopData.GetBundleItems())
	append(ShopData.GetGamepassItems())
	for _, lootCrateItem in ipairs(ShopData.GetLootCrateItems()) do
		if lootCrateItem.Currency == "Robux" then
			for _, v in ipairs({
				{ productId = lootCrateItem.ProductId, name = lootCrateItem.Name },
				{ productId = lootCrateItem.MultiProductId, name = tostring(lootCrateItem.Name) .. " (5x)" },
			}) do
				if v.productId then
					local clone = table.clone(lootCrateItem)
					clone.Name = v.name
					clone.ProductId = v.productId
					clone.MultiProductId = nil
					clone.IsDeveloperProduct = true
					clone.ProductType = "DeveloperProduct"
					local promptProduct = GiftProducts.ResolvePromptProduct(clone.ProductId, nil)
					if promptProduct then
						clone.PromptProductId = promptProduct
						table.insert(clones, clone)
					end
				end
			end
		end
	end
	return clones
end

local function refreshPlayers()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= Players.LocalPlayer then
			table.insert(list, {
				userId = player.UserId,
				name = player.Name,
				displayName = player.DisplayName,
			})
		end
	end
	table.sort(list, function(a, b)
		return string.lower(a.displayName) < string.lower(b.displayName)
	end)
	value:set(list)
end

local function clearUnacknowledgedTargets() -- 1 equivalent call inferred from this helper
	for k in pairs(valuesByKey) do
		LobbyNet.clearGiftTarget(k)
	end
	table.clear(valuesByKey)
end

local function cancelOutstandingTarget() -- 4 equivalent calls inferred from this helper
	local currentState = Fusion.peek(scopeState)
	clearUnacknowledgedTargets() -- inferred equivalent call
	if currentState then
		LobbyNet.clearGiftTarget(currentState)
	end

	scopeState:set(nil)
end

local function notify(p) -- 5 equivalent calls inferred from this helper
	if options.ShowToast then
		options.ShowToast(p)
	end
end

local function close(p)
	if not flag or not Fusion.peek(enabled) then
		return
	end
	cancelOutstandingTarget() -- inferred equivalent call
	count += 1
	state:set(nil)
	state2:set({})
	state3:set({})
	state4:set(false)
	state5:set(nil)
	enabled:set(false)
	if options.OnVisibilityChanged then
		options.OnVisibilityChanged(false)
	end
	local fn = v2
	v2 = nil
	if p ~= false and fn then
		fn()
	end
end

local function chooseRecipient(p)
	count += 1
	flag2 = false
	state2:set({})
	state3:set({})
	state4:set(true)
	state5:set(nil)
	state:set(p)
	LobbyNet.requestGiftEligibility(p.userId)
end

local function beginGift(value)
	local currentState = Fusion.peek(state)
	local promptProductId = tonumber(value.PromptProductId)
	if
		not currentState
		or not Players:GetPlayerByUserId(currentState.userId)
		or not GiftProducts.IsGiftableProduct(promptProductId)
	then
		return
	end
	if Fusion.peek(state4) then
		return
	end
	local entry = Fusion.peek(state3)[promptProductId]
	if entry then
		notify(entry) -- inferred equivalent call
		return
	end
	local entry2 = Fusion.peek(state2)[promptProductId]
	if entry2 then
		notify(entry2) -- inferred equivalent call
		return
	end
	if Fusion.peek(scopeState) ~= nil then
		return
	end

	scopeState:set(promptProductId)
	valuesByKey[promptProductId] = { targetUserId = currentState.userId }
	LobbyNet.setGiftTarget(promptProductId, currentState.userId)
	task.delay(35, function()
		local value = valuesByKey[promptProductId]
		if value and value.targetUserId == currentState.userId then
			valuesByKey[promptProductId] = nil
			LobbyNet.clearGiftTarget(promptProductId)
			if Fusion.peek(scopeState) == promptProductId then
				scopeState:set(nil)
			end
			notify("The gift request timed out. Please try again.") -- inferred equivalent call
		end
	end)
end

function GiftingUI.Initialize(options2)
	if flag then
		return
	end
	flag = true
	options = options2 or {}
	scope = Fusion.scoped(Fusion, fusion_utils)
	enabled = scope:Value(false)
	state = scope:Value(nil)
	value = scope:Value({})
	scopeState = scope:Value(nil)
	state2 = scope:Value({})
	state3 = scope:Value({})
	state4 = scope:Value(false)
	state5 = scope:Value(nil)

	local giftProducts = collectGiftProducts()
	local dict = {}
	for _, giftProduct in ipairs(giftProducts) do
		local promptProductId = giftProduct.PromptProductId
		if not dict[promptProductId] then
			local value2 = scope:Value({ status = "loading" })
			dict[promptProductId] = value2
			task.spawn(function()
				local success, result = pcall(function()
					return MarketplaceService:GetProductInfoAsync(promptProductId, Enum.InfoType.Product)
				end)
				if
					success
					and type(result) == "table"
					and result.IsForSale ~= false
					and tonumber(result.PriceInRobux)
				then
					value2:set({ status = "ready", price = tonumber(result.PriceInRobux) })
				else
					value2:set({ status = "unavailable" })
				end
			end)
		end
	end

	local value2 = scope:Value(Vector2.zero)
	local scale = scope:Computed(function(use): number
		local vector = use(value2)
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(1.2, vector.X / vector2.X, vector.Y / vector2.Y)
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionGifting",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 40,
		Enabled = enabled,
		[scope.Out("AbsoluteSize")] = value2,
	})

	local textButton = scope:New("TextButton")({
		Name = "InteractionBlocker",
		Parent = screenGui,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Colors.MainBackground,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Active = true,

		ZIndex = Theme.ZIndex.Modal,
	})

	local frame = scope:New("Frame")({
		Name = "Reference",
		Parent = textButton,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 1,
		ZIndex = Theme.ZIndex.Modal + 1,
		[scope.Children] = {
			scope:New("UIScale")({ Scale = scale }),
		},
	})

	local panel = UIKit.Panel({
		scope = scope,
		Parent = frame,
		Name = "GiftingPanel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(820, 520),
		ZIndex = Theme.ZIndex.Modal + 2,
		Children = {
			scope:New("TextLabel")({
				Name = "Title",
				Position = UDim2.fromOffset(24, 18),
				Size = UDim2.new(1, -110, 0, 42),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return use(state) and "CHOOSE A GIFT" or "CHOOSE A PLAYER"
				end),
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextSize = 28,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = Theme.ZIndex.Modal + 4,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
				},
			}),
			scope:New("Frame")({
				Name = "HeaderDivider",
				Position = UDim2.fromOffset(22, 67),
				Size = UDim2.new(1, -44, 0, 1),
				BackgroundColor3 = Theme.Menu.Border,
				BorderSizePixel = 0,
				ZIndex = Theme.ZIndex.Modal + 4,
			}),
		},
	})

	local result = UIKit.CloseButton({
		scope = scope,
		Position = UDim2.new(1, -22, 0, 20),
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(42, 42),
		ZIndex = Theme.ZIndex.Modal + 7,
		OnClick = function()
			close(true)
		end,
	})
	result.Parent = panel

	UIKit.ScrollList({
		scope = scope,
		Parent = panel,
		Name = "PlayerList",
		Position = UDim2.fromOffset(22, 82),
		Size = UDim2.new(1, -44, 1, -104),
		Visible = scope:Computed(function(use)
			return use(state) == nil
		end),
		Padding = UDim.new(0, 10),
		ContentPadding = 5,
		Scale = scale,
		ZIndex = Theme.ZIndex.Modal + 3,
		Children = {
			scope:ForValues(value, function(_, scope, value)
				local flag = true

				local thumb = scope:Value(string.format(
					"rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150",
					value.userId
				))
				table.insert(scope, function()
					flag = false
				end)
				task.spawn(function()
					local headshot = AvatarProvider.GetHeadshot(value.userId)
					if flag then
						thumb:set(headshot)
					end
				end)

				return UIKit.Card({
					scope = scope,
					Name = "Player_" .. tostring(value.userId),
					Size = UDim2.new(1, -8, 0, 72),
					StrokeColor3 = Theme.Menu.Border,
					StrokeHoverColor3 = Theme.Menu.AccentCyan,
					HoverScale = 1.01,
					ZIndex = Theme.ZIndex.Modal + 4,
					OnClick = function()
						if Players:GetPlayerByUserId(value.userId) then
							chooseRecipient(value)
						end
					end,
					Children = {
						UIKit.AvatarSlot({
							scope = scope,
							Name = "Avatar",
							Position = UDim2.fromOffset(8, 8),
							Size = UDim2.fromOffset(56, 56),
							Thumb = thumb,
							BorderColor3 = Theme.Menu.AccentCyan,
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
						scope:New("TextLabel")({
							Position = UDim2.fromOffset(78, 13),
							Size = UDim2.new(1, -240, 0, 24),
							BackgroundTransparency = 1,
							Text = value.displayName,
							Font = Theme.Menu.Fonts.Header,
							TextColor3 = Theme.Menu.Text,
							TextSize = 18,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
						scope:New("TextLabel")({
							Position = UDim2.fromOffset(78, 38),
							Size = UDim2.new(1, -240, 0, 18),
							BackgroundTransparency = 1,
							Text = "@" .. value.name,
							Font = Theme.Menu.Fonts.Body,
							TextColor3 = Theme.Menu.AccentCyan,
							TextSize = 13,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
						UIKit.PriceTag({
							scope = scope,
							Name = "GiftAction",
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, -12, 0.5, 0),
							Size = UDim2.fromOffset(126, 38),
							Text = "GIFT",
							TextColor3 = Theme.Menu.Text,
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
					},
				})
			end),
		},
	})

	scope:New("TextLabel")({
		Name = "NoRecipients",
		Parent = panel,
		Position = UDim2.fromOffset(22, 78),
		Size = UDim2.new(1, -44, 1, -100),
		Visible = scope:Computed(function(use)
			return use(state) == nil and #use(value) == 0
		end),
		BackgroundTransparency = 1,
		Text = "No other players in this lobby yet.",
		Font = Theme.Menu.Fonts.Header,
		TextColor3 = Theme.Menu.TextMuted,
		TextSize = 20,
		ZIndex = Theme.ZIndex.Modal + 4,
	})

	local frame2 = scope:New("Frame")({
		Name = "ProductView",
		Parent = panel,
		Position = UDim2.fromOffset(22, 78),
		Size = UDim2.new(1, -44, 1, -100),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(state) ~= nil
		end),
		ZIndex = Theme.ZIndex.Modal + 3,
	})

	UIKit.CategoryButton({
		scope = scope,
		Parent = frame2,
		Name = "Back",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(120, 36),
		Text = "< BACK",
		GradientColor = Theme.Menu.ButtonGradient,
		ZIndex = Theme.ZIndex.Modal + 5,
		OnClick = function()
			cancelOutstandingTarget() -- inferred equivalent call
			count += 1
			state:set(nil)
			state2:set({})
			state3:set({})
			state4:set(false)
			state5:set(nil)
		end,
	})

	local thumb = scope:Value("")
	scope:Observer(state):onChange(function()
		local currentState = Fusion.peek(state)
		if not currentState then
			thumb:set("")
			return
		end
		local userId = currentState.userId
		task.spawn(function()
			local headshot = AvatarProvider.GetHeadshot(userId)
			local currentState = Fusion.peek(state)
			if currentState and currentState.userId == userId then
				thumb:set(headshot)
			end
		end)
	end)

	UIKit.Card({
		scope = scope,
		Parent = frame2,
		Name = "RecipientSummary",
		Position = UDim2.fromOffset(134, 0),
		Size = UDim2.new(1, -134, 0, 64),
		ZIndex = Theme.ZIndex.Modal + 4,
		Children = {
			UIKit.AvatarSlot({
				scope = scope,
				Position = UDim2.fromOffset(6, 6),
				Size = UDim2.fromOffset(52, 52),
				Thumb = thumb,
				BorderColor3 = Theme.Menu.Positive,
				ZIndex = Theme.ZIndex.Modal + 5,
			}),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(70, 10),
				Size = UDim2.new(1, -82, 0, 22),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state)
					return currentState and currentState.displayName or ""
				end),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Text,
				TextSize = 17,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = Theme.ZIndex.Modal + 5,
			}),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(70, 34),
				Size = UDim2.new(1, -82, 0, 18),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state)
					return currentState and "@" .. currentState.name or ""
				end),
				Font = Theme.Menu.Fonts.Body,
				TextColor3 = Theme.Menu.AccentCyan,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = Theme.ZIndex.Modal + 5,
			}),
		},
	})
	local computed = scope:Computed(function(use)
		if use(state4) or use(state5) then
			return {}
		end
		local currentState = use(state2)
		local giftProducts2 = {}
		for _, giftProduct in ipairs(giftProducts) do
			if not currentState[giftProduct.PromptProductId] then
				table.insert(giftProducts2, giftProduct)
			end
		end
		return giftProducts2
	end)

	UIKit.ScrollList({
		scope = scope,
		Parent = frame2,
		Name = "GiftProducts",
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.new(1, 0, 1, -76),
		Padding = UDim.new(0, 10),
		ContentPadding = 5,
		Scale = scale,
		ZIndex = Theme.ZIndex.Modal + 3,
		Children = {
			scope:ForValues(computed, function(_, scope, value)
				local entry = dict[value.PromptProductId]
				local interactionEnabled = scope:Computed(function(use): boolean
					local result = use(entry)
					return result.status == "ready" and use(scopeState) == nil
				end)
				local text = scope:Computed(function(use)
					local result = use(entry)
					if result.status == "loading" then
						return "LOADING..."
					elseif result.status ~= "ready" then
						return "UNAVAILABLE"
					end
					return NumberFormatting.Robux(result.price)
				end)

				return UIKit.Card({
					scope = scope,
					Name = "GiftProduct_" .. tostring(value.PromptProductId),
					Size = UDim2.new(1, -8, 0, 92),
					StrokeColor3 = Theme.Menu.Border,
					StrokeHoverColor3 = Theme.Menu.Positive,
					HoverScale = 1.01,
					InteractionEnabled = interactionEnabled,
					ZIndex = Theme.ZIndex.Modal + 4,
					OnClick = function()
						beginGift(value)
					end,
					Children = {
						scope:New("ImageLabel")({
							Position = UDim2.fromOffset(8, 8),
							Size = UDim2.fromOffset(76, 76),
							BackgroundColor3 = Theme.Menu.PanelInset,
							BackgroundTransparency = 0.15,
							Image = if value.Type == "ZBucks" then v[value.Tier] or v.Tier1 else imageId(value.ImageId), -- inferred equivalent call
							ScaleType = Enum.ScaleType.Fit,
							ZIndex = Theme.ZIndex.Modal + 5,
							[scope.Children] = {
								scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
							},
						}),
						scope:New("TextLabel")({
							Position = UDim2.fromOffset(98, 14),
							Size = UDim2.new(1, -270, 0, 27),
							BackgroundTransparency = 1,
							Text = string.upper(tostring(value.Name or "GIFT")),
							Font = Theme.Menu.Fonts.Header,
							TextColor3 = Theme.Menu.Text,
							TextSize = 18,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
						scope:New("TextLabel")({
							Position = UDim2.fromOffset(98, 45),
							Size = UDim2.new(1, -270, 0, 28),
							BackgroundTransparency = 1,
							Text = detailText(value),
							Font = Theme.Menu.Fonts.Body,
							TextColor3 = Theme.Menu.TextMuted,
							TextSize = 12,
							TextWrapped = true,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
						UIKit.PriceTag({
							scope = scope,
							Name = "RobuxPrice",
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, -12, 0.5, 0),
							Size = UDim2.fromOffset(156, 40),
							Text = text,
							BackgroundColor3 = scope:Computed(function(use)
								if use(interactionEnabled) then
									return Theme.Menu.NavigationColors.Play.Fill
								end
								return Theme.Menu.PanelInset
							end),
							GradientColor = scope:Computed(function(use)
								if use(interactionEnabled) then
									return Theme.Menu.NavigationColors.Play.Gradient
								end
								return Theme.Menu.ButtonGradient
							end),
							StrokeColor3 = scope:Computed(function(use)
								if use(interactionEnabled) then
									return Theme.Menu.NavigationColors.Play.Accent
								end
								return Theme.Menu.Border
							end),
							TextColor3 = scope:Computed(function(use)
								return if use(interactionEnabled) then Theme.Menu.Text else Theme.Menu.TextMuted
							end),
							ZIndex = Theme.ZIndex.Modal + 5,
						}),
					},
				})
			end),
		},
	})
	scope:New("TextLabel")({
		Name = "GiftProductsStatus",
		Parent = frame2,
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.new(1, 0, 1, -76),
		BackgroundTransparency = 1,
		Text = scope:Computed(function(use)
			if use(state4) then
				return "CHECKING AVAILABLE GIFTS..."
			end
			if use(state5) then
				return use(state5)
			end
			return #use(computed) == 0 and "NO GIFTS AVAILABLE FOR THIS PLAYER" or ""
		end),
		Font = Theme.Menu.Fonts.Header,
		TextColor3 = Theme.Menu.TextMuted,
		TextSize = 18,
		TextWrapped = true,
		ZIndex = Theme.ZIndex.Modal + 4,
	})

	table.insert(
		scope,
		LobbyNet.onEvent("GiftEligibility", function(userId, p, p2, value, flag)
			local currentState = Fusion.peek(state)
			if not currentState or currentState.userId ~= userId then
				return
			end
			state2:set(if type(p) == "table" then p else {})
			state3:set(if type(p2) == "table" then p2 else {})
			state4:set(false)
			state5:set(if type(value) == "string" then value else nil)
			if flag and not flag2 then
				flag2 = true
				local thisCount = count
				task.delay(0.6, function()
					local currentState = Fusion.peek(state)

					if
						count == thisCount
						and currentState
						and currentState.userId == userId
						and Fusion.peek(state5) == value
					then
						state5:set(nil)
						state4:set(true)
						LobbyNet.requestGiftEligibility(userId)
					end
				end)
			end
		end)
	)

	table.insert(
		scope,
		LobbyNet.onEvent("GiftTargetReady", function(key, targetUserId)
			local value = valuesByKey[key]
			if not value or value.targetUserId ~= targetUserId then
				return
			end
			valuesByKey[key] = nil
			local product, v = PurchasePrompt.Product(Players.LocalPlayer, key, targetUserId)
			if not product then
				LobbyNet.clearGiftTarget(key)
				scopeState:set(nil)
				warn("GiftingUI could not prompt product purchase:", v)
				notify("The Robux purchase prompt could not be opened.") -- inferred equivalent call
			end
		end)
	)

	table.insert(
		scope,
		MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, isPurchased)
			if userId ~= Players.LocalPlayer.UserId or Fusion.peek(scopeState) ~= productId then
				return
			end
			if not isPurchased then
				LobbyNet.clearGiftTarget(productId)
			end
			scopeState:set(nil)
		end)
	)

	table.insert(scope, Players.PlayerAdded:Connect(refreshPlayers))
	table.insert(
		scope,
		Players.PlayerRemoving:Connect(function(player)
			local currentState = Fusion.peek(state)
			if currentState and currentState.userId == player.UserId then
				cancelOutstandingTarget() -- inferred equivalent call
				state:set(nil)
				notify("That player left the server. Choose another recipient.") -- inferred equivalent call
			end
			task.defer(refreshPlayers)
		end)
	)

	refreshPlayers()
	return screenGui
end

function GiftingUI.Open(userId, p): boolean
	if not flag then
		return false
	end
	cancelOutstandingTarget() -- inferred equivalent call
	v2 = p
	refreshPlayers()

	local player = if typeof(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	if player and player ~= Players.LocalPlayer then
		chooseRecipient({
			userId = player.UserId,
			name = player.Name,
			displayName = player.DisplayName,
		})
	else
		count += 1
		flag2 = false
		state:set(nil)
		state2:set({})
		state3:set({})
		state4:set(false)
		state5:set(nil)
	end
	if not Fusion.peek(enabled) then
		enabled:set(true)
		if options.OnVisibilityChanged then
			options.OnVisibilityChanged(true)
		end
	end
	return true
end

function GiftingUI.Close(p)
	close(p)
end

function GiftingUI.IsOpen()
	return flag and Fusion.peek(enabled) == true
end

return GiftingUI