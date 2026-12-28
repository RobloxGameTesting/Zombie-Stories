local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local DailyShopRotation = require(ReplicatedStorage.common.DailyShopRotation)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local LobbyNet = require(script.Parent.LobbyNet)
local dailyShopRotation = require(script.Parent.LobbyUIFlags).DailyShopRotation == true

local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local LobbyHUDLayout = require(script.Parent.LobbyHUDLayout)
local TweenService = game:GetService("TweenService")
local fillDirectionMaxCells
local ShopPages = require(script.ShopPages)
local Cards = require(script.Cards)
local BundleCard = require(script.BundleCard)
local CrateCard = require(script.CrateCard)
local DailyCard = require(script.DailyCard)
local GiftingUI = require(script.GiftingUI)
local MarketplacePrices = require(script.MarketplacePrices)
local NumberFormatting = require(script.NumberFormatting)
local ProductDetail = require(script.ProductDetail)
local ShopData = require(script.Parent.FusionShop.ShopData)
local CurrencyHandler = require(script.Parent.FusionShop.CurrencyHandler)

local LobbyShop = {}

local vector2 = Vector2.new(1280, 720)

local LocalPlayer = Players.LocalPlayer
local flag = false
local scope
local screenGui
local instance
local selectedPage
local state
local visible
local amount
local value
local open
local text
local richText
local scopeOpen
local scopeText
local text2
local text3
local text4
local text5
local scopeState
local value2
local value3
local insufficientFlash
local value4
local insufficientAlpha
local value5
local state2
local state3
local interactionEnabled
local playerData
local ui
local productDetail
local currentData
local currentOpenCallback
local currentCloseCallback
local scopes = {}
local flag2 = false
local running = false
local displayOrder
local enabled
local onExpired
local scale
local random = Random.new()

local endTime = 0
local count = 0

local function cleanupPageScopes()
	for _, scope in ipairs(scopes) do
		scope:doCleanup()
	end
	table.clear(scopes)
	if instance then
		for _, child in ipairs(instance:GetChildren()) do
			child:Destroy()
		end
	end
end

local function isBundle(item) -- 1 equivalent call inferred from this helper
	return item and (item.Type == "Bundle" or item.Type == "LimitedBundle")
end

local function onPurchaseError(player, kind: string) -- 1 equivalent call inferred from this helper
	warn("LobbyShop purchase failed:", player)
	if kind == "PromptFailed" and ui and ui.ShowToast then
		ui.ShowToast("This purchase couldn't be started. Please try again in a minute.")
	end
end

local function promptDeveloperProduct(currentData, productId)
	if currentData.Type == "ZBucks" then
		CurrencyHandler.PurchaseZBucks(productId, nil, onPurchaseError)
	elseif currentData.Type == "Revive" then
		CurrencyHandler.PurchaseRevive(productId, nil, onPurchaseError)
	else
		CurrencyHandler.PurchaseDeveloperProduct(productId, nil, onPurchaseError)
	end
end

local function hideLegacyLootBoxOverlays() -- 10 equivalent calls inferred from this helper
	local casePreview = ui and ui.CasePreview
	if casePreview and casePreview:IsA("GuiObject") then
		casePreview.Visible = false
	end
	if value5 then
		value5:set(false)
	end
	_G.PromptActive = false
	if ui and ui.hideBoxProbability then
		ui.hideBoxProbability()
	end
end

local function openZBucksPage(text)
	currentData = nil
	open:set(false)
	scopeOpen:set(false)
	hideLegacyLootBoxOverlays() -- inferred equivalent call
	visible:set(false)
	selectedPage:set("ZBucks")
	if text and ui and ui.ShowToast then
		ui.ShowToast(text)
	end
end

local function canAfford(x): boolean -- 5 equivalent calls inferred from this helper
	if x <= 0 then
		return true
	end
	return x <= (tonumber(Fusion.peek(amount)) or 0)
end

local count2 = 0
local function flashInsufficient(p, p2)
	if not insufficientAlpha then
		return
	end
	count2 += 1
	local thisCount = count2
	insufficientFlash:set(if p then tostring(p) else nil)
	value4:set(p2)
	UIKit.UISounds.Error()

	task.spawn(function()
		local sum = 0
		while sum < 1.5 do
			sum += RunService.Heartbeat:Wait()
			if count2 ~= thisCount then
				return
			end
			local clamped = math.min(sum / 1.5, 1)

			local sin = math.abs(math.sin(clamped * math.pi * 3))
			insufficientAlpha:set(1 - sin)
		end
		if count2 == thisCount then
			insufficientAlpha:set(1)
			insufficientFlash:set(nil)
			value4:set(nil)
		end
	end)
end

local function ensureAffordable(price): boolean -- 4 equivalent calls inferred from this helper
	if canAfford(price) then -- inferred equivalent call
		return true
	end
	local currentAmount = tonumber(Fusion.peek(amount)) or 0
	openZBucksPage(string.format("You need %s more.", NumberFormatting.ZBucks(price - currentAmount)))
	return false
end

local function menuInteractionsBlocked(): boolean -- 2 equivalent calls inferred from this helper
	return _G.MenuDebounce == true or _G.PromptActive == true or _G.CrateOpening == true
end

local function shopInputBlocked() -- 4 equivalent calls inferred from this helper
	return menuInteractionsBlocked() or Fusion.peek(state2) == true or Fusion.peek(state3) == true -- inferred equivalent call
end

local function executeCratePurchase(currentState, name)
	local currentData2 = currentData

	if
		currentData2
		and currentData2.Type == "LootCrate"
		and currentData2.Currency ~= "Robux"
		and not currentData2.IsFree
		and name
		and not menuInteractionsBlocked() -- inferred equivalent call
		and not canAfford((tonumber(currentData2.Price) or 0) * currentState) -- inferred equivalent call
	then
		flashInsufficient(nil, name)
		return
	end

	currentData = nil
	scopeOpen:set(false)
	if not currentData2 or currentData2.Type ~= "LootCrate" then
		return
	elseif shopInputBlocked() then -- inferred equivalent call
		return
	end
	if currentData2.Currency == "Robux" then
		LobbyShop.SetCrateOverlayActive(true)
		CurrencyHandler.PurchaseDeveloperProduct(
			currentState == 5 and currentData2.MultiProductId or currentData2.ProductId,
			nil,
			function(a, b)
				onPurchaseError(a, b) -- inferred equivalent call
				LobbyShop.SetCrateOverlayActive(false)
			end
		)
	else
		if not canAfford(if currentData2.IsFree then 0 else (tonumber(currentData2.Price) or 0) * currentState) then -- inferred equivalent call
			flashInsufficient(currentData2.CrateId, nil)
			return
		end
		LobbyShop.SetCrateOverlayActive(true)
		LobbyNet.Net:FireServer("PurchaseBox", currentData2.CrateId, currentState)
	end
end

local function showCrateContents(p)
	if shopInputBlocked() then -- inferred equivalent call
		return
	end
	local casePreview = ui and ui.CasePreview
	if not casePreview or not casePreview:IsA("GuiObject") or not ui.openInspect then
		return
	end
	hideLegacyLootBoxOverlays() -- inferred equivalent call

	_G.PromptActive = true
	value5:set(true)
	casePreview.Visible = true
	local success, result = pcall(ui.openInspect, p.CrateId, nil, nil, nil, function()
		value5:set(false)
	end)
	if not success then
		warn("LobbyShop could not open loot box contents:", result)
		casePreview.Visible = false
		value5:set(false)
		_G.PromptActive = false
	end
end

local function elevateLegacyOverlays() -- 1 equivalent call inferred from this helper
	local legacyMenuGui = ui and ui.LegacyMenuGui
	if legacyMenuGui and legacyMenuGui:IsA("ScreenGui") then
		displayOrder = displayOrder or legacyMenuGui.DisplayOrder
		if enabled == nil then
			enabled = legacyMenuGui.Enabled
		end
		legacyMenuGui.DisplayOrder = 25
		legacyMenuGui.Enabled = true
	end
end

local function restoreLegacyOverlays()
	hideLegacyLootBoxOverlays() -- inferred equivalent call
	local itemInfo = ui and ui.ItemInfo
	if itemInfo then
		local innerFrame = itemInfo:FindFirstChild("InnerFrame")
		if innerFrame and innerFrame:IsA("GuiObject") then
			innerFrame.Position = UDim2.new(0, 0, -1, 0)
		end
	end
	local legacyMenuGui = ui and ui.LegacyMenuGui
	if legacyMenuGui and legacyMenuGui:IsA("ScreenGui") and displayOrder ~= nil then
		legacyMenuGui.DisplayOrder = displayOrder
		legacyMenuGui.Enabled = enabled == true
	end
	displayOrder = nil
	enabled = nil
end

local function executePurchase()
	local currentData2 = currentData
	currentData = nil
	if not currentData2 then
		return
	end
	if _G.MenuDebounce == true or _G.PromptActive == true or _G.CrateOpening == true then
		return
	end

	if currentData2.Type == "HW26Candy" then
		if currentData2.Submit then
			currentData2.Submit()
		elseif currentData2.BuyRemote then
			LobbyNet.Net:FireServer(currentData2.BuyRemote, currentData2.Slot)
		else
			LobbyNet.Net:FireServer("EventBuy", currentData2.EventId or "HALLOWEEN2026", currentData2.Slot)
		end
		if currentData2.OnSubmitted then
			currentData2.OnSubmitted()
		end
	elseif currentData2.Type == "TG26ZBucks" then
		if not ensureAffordable(tonumber(currentData2.Price) or 0) then -- inferred equivalent call
			return
		end
		LobbyNet.Net:FireServer("TG26Buy", currentData2.Slot)
		if currentData2.OnSubmitted then
			currentData2.OnSubmitted()
		end
	elseif currentData2.Currency == "ZBucks" and currentData2.ItemId then
		if not ensureAffordable(tonumber(currentData2.Price) or 0) then -- inferred equivalent call
			return
		end
		CurrencyHandler.PurchaseWithZBucks(tostring(currentData2.ItemId))
	elseif currentData2.Type == "ZBucks" or currentData2.Type == "Revive" then
		promptDeveloperProduct(currentData2, currentData2.ProductId)
	elseif currentData2.ProductType == "DeveloperProduct" or currentData2.IsDeveloperProduct then
		CurrencyHandler.PurchaseDeveloperProduct(currentData2.ProductId, nil, onPurchaseError)
	else
		CurrencyHandler.PurchaseGamepass(currentData2.ProductId)
	end
end

local function requestPurchase(data)
	if shopInputBlocked() then -- inferred equivalent call
		return
	end
	hideLegacyLootBoxOverlays() -- inferred equivalent call
	currentData = data
	if data.Type == "LootCrate" then
		local price = tonumber(data.Price) or 0
		text4:set("BUY 1X")
		text5:set("BUY 5X")
		scopeState:set(5)
		if data.Currency == "Robux" then
			scopeText:set(string.format('How many "%s" would you like?', data.Name or "loot box"))
			text2:set("LOADING...")
			text3:set("LOADING...")
			MarketplacePrices.Resolve(data.ProductId, function(p)
				if currentData == data then
					text2:set(p)
				end
			end)
			if data.MultiProductId then
				MarketplacePrices.Resolve(data.MultiProductId, function(p)
					if currentData == data then
						text3:set(p)
					end
				end)
			end
			value2:set(data.MultiProductId ~= nil)
			value3:set(true)
		else
			local freeCrateCount = tonumber(data.FreeCrateCount) or 0
			if freeCrateCount > 0 then
				local clampedFreeCrateCount = math.min(freeCrateCount, 5)
				scopeText:set(
					if freeCrateCount == 1 then string.format(
						'You own 1 "%s". How many would you like to open?',
						data.Name or "loot box"
					) else string.format(
						'You own %d "%s". How many would you like to open?',
						freeCrateCount,
						data.Name or "loot box"
					)
				)
				text4:set("OPEN 1X")
				text5:set("OPEN (" .. clampedFreeCrateCount .. ")")
				scopeState:set(clampedFreeCrateCount)
				text2:set("FREE")
				text3:set("FREE")
				value2:set(clampedFreeCrateCount >= 2 and data.CrateId ~= "Outfit")
				value3:set(true)
			elseif not canAfford(price) then -- inferred equivalent call
				flashInsufficient(data.CrateId, nil)
				return
			else
				scopeText:set(string.format('How many "%s" would you like?', data.Name or "loot box"))
				text2:set(NumberFormatting.ZBucks(price))
				text3:set(NumberFormatting.ZBucks(price * 5))
				value2:set(data.CrateId ~= "Outfit")
				local currentAmount = tonumber(Fusion.peek(amount)) or 0
				value3:set(currentAmount >= price * 5)
			end
		end
		scopeOpen:set(true)
		return
	elseif data.Type == "HW26Candy" then
		local price = tonumber(data.Price) or 0
		if data.Currency == "ZBucks" then
			if not canAfford(price) then -- inferred equivalent call
				currentData = nil
				if data.OnInsufficient then
					data.OnInsufficient(price - (tonumber(Fusion.peek(amount)) or 0))
				end
				ensureAffordable(price) -- inferred equivalent call
				return
			end
		elseif price - (tonumber(data.Balance) or 0) > 0 then
			currentData = nil
			if data.OnInsufficient then
				data.OnInsufficient(price - (tonumber(data.Balance) or 0))
			end
			return
		end

		richText:set(data.ConfirmText ~= nil)
		text:set(data.ConfirmText or string.format('Purchase "%s"?', data.Name or "this item"))
	else
		if data.Currency == "ZBucks" and not ensureAffordable(tonumber(data.Price) or 0) then -- inferred equivalent call
			return
		end
		richText:set(false)
		local text6 = string.format('Purchase "%s"?', data.Name or "this item")
		text:set(text6)

		if
			data.Currency == "Robux"
			and (data.Type == "LimitedBundle" or data.Type == "Bundle" and data.IsDeveloperProduct == true)
		then
			text:set(text6 .. "\nLOADING...")
			MarketplacePrices.Resolve(data.ProductId, function(p)
				if currentData == data then
					text:set(text6 .. "\n" .. p)
				end
			end)
		end
	end
	open:set(true)
end

local function activateProduct(data)
	if shopInputBlocked() then -- inferred equivalent call
		return
	end
	if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
		productDetail.Open(data)
	else
		requestPurchase(data)
	end
end

local function createDailyTimerHeader(scope, pageItem)
	local now = workspace:GetServerTimeNow()
	local resetsAt = tonumber(pageItem[1] and pageItem[1].ResetsAt)
	if not resetsAt then
		local remainingTime = tonumber(pageItem[1] and pageItem[1].RemainingTime)
		if remainingTime then
			resetsAt = now + remainingTime
		else
			local _, v = DailyShopRotation.GetPeriodBounds(now)
			resetsAt = v
		end
	end

	local value = scope:Value(math.max(0, resetsAt - now))
	local running = true
	table.insert(scope, function()
		running = false
	end)
	task.spawn(function()
		while running do
			local timeLeft = math.max(0, resetsAt - workspace:GetServerTimeNow())
			value:set(timeLeft)
			if timeLeft <= 0 then
				local now = workspace:GetServerTimeNow()
				if now < endTime then
					task.wait(math.max(1, endTime - now))
				else
					endTime = now + 30
					task.wait(random:NextNumber(0.2, 1.5))
					if running then
						ShopData.ClearCache("Featured")
						onExpired()
					end
					return
				end
			else
				task.wait(1)
			end
		end
	end)

	return scope:New("TextLabel")({
		Name = "DailyCountdown",
		Size = UDim2.new(1, -8, 0, 34),
		LayoutOrder = 0,
		BackgroundTransparency = 1,
		Text = scope:Computed(function(use)
			return "REFRESHES IN " .. DailyCard.FormatTime(use(value))
		end),
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Text,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = Theme.ZIndex.Content + 1,
	})
end

local function createReviveCountHeader(scope)
	return scope:New("TextLabel")({
		Name = "ReviveCount",
		Size = UDim2.new(1, -8, 0, 34),
		LayoutOrder = 0,
		BackgroundTransparency = 1,
		Text = scope:Computed(function(use)
			local result = use(value)
			local text = result == 1 and "" or "S"
			return "YOU HAVE " .. result .. " REVIVE" .. text
		end),
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Text,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = Theme.ZIndex.Content + 1,
	})
end

local function animatePage(scope, page, instance)
	local currentSelectedPage = Fusion.peek(selectedPage)
	local currentTween
	local function cancel() -- 2 equivalent calls inferred from this helper
		if currentTween then
			currentTween:Cancel()
			currentTween = nil
		end
	end
	table.insert(scope, cancel)
	local function settle() -- 3 equivalent calls inferred from this helper
		cancel() -- inferred equivalent call
		currentSelectedPage = Fusion.peek(selectedPage)
		instance.Visible = currentSelectedPage == page
		instance.Interactable = instance.Visible
		instance.Position = UDim2.new()
	end
	settle() -- inferred equivalent call
	scope:Observer(state):onChange(settle)
	scope:Observer(selectedPage):onChange(function()
		local currentSelectedPage2 = Fusion.peek(selectedPage)
		if not Fusion.peek(state) or LobbyMenuShell.lowMotion() then
			settle() -- inferred equivalent call
			return
		end
		local xScale
		if table.find(ShopPages.Order, currentSelectedPage2) > table.find(ShopPages.Order, currentSelectedPage) then
			xScale = 1
		else
			xScale = -1
		end
		local flag = currentSelectedPage == page
		currentSelectedPage = currentSelectedPage2
		if not flag and currentSelectedPage2 ~= page then
			settle() -- inferred equivalent call
			return
		end
		cancel() -- inferred equivalent call
		instance.Interactable = not flag
		if not instance.Visible then
			instance.Position = UDim2.fromScale(xScale, 0)
		end
		instance.Visible = true
		local tween = TweenService:Create(
			instance,
			TweenInfo.new(0.27, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
			{ Position = UDim2.fromScale(if flag then -xScale else 0, 0) }
		)
		currentTween = tween
		tween.Completed:Once(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed and currentTween == tween then
				currentTween = nil
				instance.Visible = Fusion.peek(selectedPage) == page
			end
		end)
		tween:Play()
	end)
end

local function buildPage(page, pageItem)
	local scope = Fusion.scoped(Fusion, fusion_utils)
	table.insert(scopes, scope)
	local entry = ShopPages.Registry[page]
	local children = {}
	if page == "Daily" and dailyShopRotation then
		table.insert(children, createDailyTimerHeader(scope, pageItem))
	end
	if page == "Revives" then
		table.insert(children, createReviveCountHeader(scope))
	end
	if #pageItem == 0 then
		table.insert(
			children,
			scope:New("TextLabel")({
				Name = "EmptyPage",
				LayoutOrder = 1,
				Size = UDim2.new(1, -8, 0, 160),
				BackgroundTransparency = 1,
				Text = "No items available in this section right now.",
				Font = Theme.Menu.Fonts.Header,
				TextSize = 22,
				TextColor3 = Theme.Menu.TextMuted,
			})
		)
	end

	local cardHeight = entry.CardHeight
	local index = 1
	local layoutOrder = 0
	while index <= #pageItem do
		layoutOrder += 1
		local frame = scope:New("Frame")({
			Name = "Row" .. layoutOrder,
			Size = if LobbyMenuShell.enabled
				then scope:Computed(function(use): UDim2
					local rounded = math.ceil(#pageItem / use(fillDirectionMaxCells))
					return UDim2.new(1, -8, 0, rounded * (cardHeight + 24 + 8) - 8)
				end)
				else UDim2.new(1, -8, 0, cardHeight + 24),
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			[scope.Children] = {
				if LobbyMenuShell.enabled then scope:New("UIGridLayout")({
					FillDirectionMaxCells = fillDirectionMaxCells,
					CellSize = UDim2.fromOffset(
						544,
						cardHeight + 24
					),
					CellPadding = UDim2.fromOffset(16, 8),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}) else scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 40),
				}),
			},
		})
		for i = 1, if LobbyMenuShell.enabled then #pageItem else 2 do
			local item = pageItem[index]
			if not item then
				break
			end
			item.DynamicPriceText = MarketplacePrices.Observe(scope, item)
			local frame2 = scope:New("Frame")({
				Name = "CardSlot" .. index,
				Size = UDim2.fromOffset(544, cardHeight + 24),
				LayoutOrder = i,
				BackgroundTransparency = 1,
				ClipsDescendants = false,
				Parent = frame,
			})
			local v = {
				Item = item,
				PriceText = item.DynamicPriceText,
				Size = UDim2.fromOffset(520, cardHeight),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				LayoutOrder = index,
				Order = index,
				Page = page,
				ShowTimer = not dailyShopRotation,
				SelectedPage = selectedPage,
				InteractionEnabled = interactionEnabled,
				OnPurchase = requestPurchase,
				OnActivate = activateProduct,
				InsufficientFlash = insufficientFlash,
				InsufficientAlpha = insufficientAlpha,
				OnExpired = onExpired,
				UI = ui,
				OnShortcut = function(selectedSection)
					LobbyShop.SetSelectedSection(selectedSection)
				end,
			}
			local v2

			if item.Type == "LootCrate" then
				v.OnInspect = showCrateContents
				v2 = CrateCard.Create(scope, v)
			elseif isBundle(item) then -- inferred equivalent call
				function v.PlayerData()
					return playerData
				end
				v2 = BundleCard.Create(scope, v)
			elseif page == "Daily" then
				v2 = DailyCard.Create(scope, v)
			else
				v2 = Cards.Create(scope, v)
			end
			v2.Parent = frame2
			index += 1
		end
		table.insert(children, frame)
	end

	local scrollList = UIKit.ScrollList({
		scope = scope,
		Parent = instance,
		Name = page .. "Page",
		Size = UDim2.fromScale(1, 1),
		Visible = not LobbyMenuShell.enabled and scope:Computed(function(use)
			return use(selectedPage) == page
		end),
		Padding = UDim.new(0, 8),
		ContentPadding = 16,
		Scale = scale,
		Children = children,
	})
	if LobbyMenuShell.enabled then
		animatePage(scope, page, scrollList)
	end
end

local function collectPageItems()
	local pageItems = {}
	for _, v in ipairs(ShopPages.Order) do
		pageItems[v] = ShopPages.GetItems(v, ShopData)
	end
	return pageItems
end

onExpired = function()
	if not instance then
		return
	end
	if flag2 then
		running = true
		return
	end

	flag2 = true
	repeat
		running = false
		local success, result = pcall(function()
			local pageItems = collectPageItems()
			cleanupPageScopes()
			for _, page in ipairs(ShopPages.Order) do
				buildPage(page, pageItems[page])
			end
		end)
		if not success then
			warn("LobbyShop failed to rebuild shop pages:", result)
		end
	until not running
	flag2 = false
end

function LobbyShop.Initialize(object, options, options2)
	if flag then
		LobbyShop.UpdatePlayerData(options)
		return screenGui
	end
	flag = true
	playerData = options or {}
	ui = options2 or {}
	if ui.LegacyShop and ui.LegacyShop:IsA("GuiObject") then
		ui.LegacyShop.Visible = false
	end
	ShopData.SetPlayerData(playerData)
	CurrencyHandler.Init(playerData, ui)

	scope = Fusion.scoped(Fusion, fusion_utils)
	state = scope:Value(false)
	selectedPage = scope:Value("Home")
	visible = scope:Value(false)
	amount = scope:Value(tonumber(playerData.Progression and playerData.Progression.ZBucks) or 0)
	value = scope:Value(tonumber(playerData.SelfRevives) or 0)
	open = scope:Value(false)
	text = scope:Value("")
	richText = scope:Value(false)
	scopeOpen = scope:Value(false)
	scopeText = scope:Value("")
	text2 = scope:Value("")
	text3 = scope:Value("")
	text4 = scope:Value("BUY 1X")
	text5 = scope:Value("BUY 5X")
	scopeState = scope:Value(5)
	value2 = scope:Value(true)
	value3 = scope:Value(true)
	insufficientFlash = scope:Value(nil)
	value4 = scope:Value(nil)
	insufficientAlpha = scope:Value(1)
	value5 = scope:Value(false)
	state2 = scope:Value(false)
	state3 = scope:Value(false)
	interactionEnabled = scope:Computed(function(use)
		return not use(open) and not use(scopeOpen) and not use(value5) and not use(state2) and not use(state3)
	end)

	local scopeVisible = scope:Computed(function(use)
		return use(state) and not use(state3)
	end)
	local viewport = fusion_utils.useViewport()
	local value6 = scope:Value(Vector2.new(0, 0))
	local computed = scope:Computed(function(use)
		local vector = use(value6)
		local count, scale, header = LobbyHUDLayout.shop(math.min(vector.X, 2000), vector.Y)
		return { count = count, scale = scale, header = header }
	end)
	fillDirectionMaxCells = scope:Computed(function(use)
		return use(computed).count
	end)
	scale = scope:Computed(function(use)
		if LobbyMenuShell.enabled then
			return use(computed).scale
		end
		local vector = use(value6)
		if vector.X <= 0 or vector.Y <= 0 then
			vector = use(viewport)
		end
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(1.2, vector.X / vector2.X, vector.Y / vector2.Y)
	end)
	screenGui = scope:New("ScreenGui")({
		Name = "FusionShopV2",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 15,
		Enabled = true,
		[scope.Out("AbsoluteSize")] = value6,
	})
	scope:New("TextButton")({
		Name = "ShopInputShield",
		Parent = screenGui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Visible = scope:Computed(function(use)
			return use(value5) or (use(state2) or use(state3)) and use(state)
		end),
		ZIndex = Theme.ZIndex.Modal + 100,
	})
	local headerHeight = scope:Computed(function(use)
		return use(computed).header
	end)
	local scopeComputed = scope:Computed(function(use)
		return use(headerHeight) < 100
	end)
	local value7 = scope:Value(Vector2.zero)
	local computed2 = scope:Computed(function(use)
		return if use(scopeComputed) then use(value7).X + 78 else 0
	end)
	local lobbyMenuShell = if LobbyMenuShell.enabled
		then LobbyMenuShell.new(scope, screenGui, scopeVisible, {
			name = "ShopPanel",
			title = scope:Computed(function(use)
				return use(scopeComputed) and "" or "SHOP"
			end),
			width = 1980,
			headerHeight = headerHeight,
			close = function()
				LobbyShop.CloseShop()
			end,
			instantHide = function()
				return Fusion.peek(state3)
			end,
		})
		else nil

	local parent
	if lobbyMenuShell then
		parent = lobbyMenuShell.body
	else
		parent = scope:New("Frame")({
			Parent = screenGui,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(vector2.X, vector2.Y),
			Visible = scopeVisible,
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("UIScale")({ Scale = scale }),
			},
		})
	end

	local parent2
	if lobbyMenuShell then
		parent2 = lobbyMenuShell.body
	else
		parent2 = scope:New("Frame")({
			Parent = parent,
			Name = "ShopPanel",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
		})
	end

	local currency = UIKit.Currency({
		scope = scope,
		Parent = if lobbyMenuShell then lobbyMenuShell.header else screenGui,
		Name = "TopCenterZBucks",
		AnchorPoint = if lobbyMenuShell then Vector2.new(1, 0) else Vector2.new(0.5, 0),
		Position = scope:Computed(function(use): UDim2
			if lobbyMenuShell then
				return UDim2.new(1, -70, 0, 10)
			end
			return UDim2.new(0.5, 0, 0, 10 * use(scale))
		end),
		Size = UDim2.fromOffset(0, 38),
		Scale = if lobbyMenuShell then 1 else scale,
		ZIndex = Theme.ZIndex.Header + 4,
		Visible = scopeVisible,
		Amount = amount,
		ShowPlus = true,
		PaddingLeft = 10,
		PaddingRight = 5,
		StrokeColor3 = Theme.Menu.NavigationColors.Play.Accent,
		OnClick = function()
			hideLegacyLootBoxOverlays() -- inferred equivalent call
			visible:set(false)
			selectedPage:set("ZBucks")
		end,
	})
	if lobbyMenuShell then
		scope:Hydrate(currency)({ [scope.Out("AbsoluteSize")] = value7 })
	else
		local result = UIKit.CloseButton({
			scope = scope,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromOffset(1240, 80),
			Size = UDim2.fromOffset(44, 44),
			ZIndex = Theme.ZIndex.Header + 6,
			TextSize = 22,
			OnClick = function()
				LobbyShop.CloseShop()
			end,
		})
		result.Parent = parent
	end

	local frame = scope:New("Frame")({
		Parent = if lobbyMenuShell then lobbyMenuShell.header else parent2,
		Name = "Categories",
		AnchorPoint = if lobbyMenuShell then Vector2.new(0.5, 0) else Vector2.zero,
		Position = if lobbyMenuShell
			then scope:Computed(function(use): UDim2
				local result = use(computed2)
				return UDim2.new(0.5, -result / 2, 0, if use(scopeComputed) then 8 else 58)
			end)
			else UDim2.fromOffset(40, 60),
		Size = if lobbyMenuShell
			then scope:Computed(function(use): UDim2
				local result = use(computed2)
				return UDim2.new(1, -12 - result, 0, 42)
			end)
			else UDim2.fromOffset(1140, 42),
		BackgroundTransparency = 1,
		[scope.Children] = {
			if lobbyMenuShell then scope:New("UISizeConstraint")({ MaxSize = Vector2.new(1320, 42) }) else nil,
			scope:New("UIListLayout")({
				HorizontalAlignment =
					if lobbyMenuShell then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Left,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
		},
	})
	for layoutOrder, v in ipairs(ShopPages.Order) do
		if ShopPages.Registry[v].Secondary then
			continue
		end
		UIKit.CategoryButton({
			scope = scope,
			Parent = frame,
			Name = v .. "Tab",
			Size = if lobbyMenuShell then UDim2.new(1 / 7, -8, 0, 40) else UDim2.fromOffset(156, 40),
			LayoutOrder = layoutOrder,
			Text = ShopPages.Registry[v].Title,
			SelectedBackgroundColor3 = Color3.new(1, 1, 1),
			SelectedTextColor3 = Theme.Menu.Accent,
			UnselectedBackgroundColor3 = Color3.fromRGB(175, 192, 210),
			Visible = scope:Computed(function(use)
				return not use(visible)
			end),
			Selected = scope:Computed(function(use)
				return use(selectedPage) == v
			end),
			GradientColor = Theme.Menu.ButtonGradient,
			OnClick = function()
				hideLegacyLootBoxOverlays() -- inferred equivalent call
				selectedPage:set(v)
			end,
		})
	end
	UIKit.CategoryButton({
		scope = scope,
		Parent = frame,
		Name = "MoreTab",
		Size = if lobbyMenuShell then UDim2.new(1 / 7, -8, 0, 40) else UDim2.fromOffset(156, 40),
		LayoutOrder = #ShopPages.Order + 1,
		Text = "MORE",
		Visible = scope:Computed(function(use)
			return not use(visible)
		end),
		AccentColor3 = Theme.Menu.NavigationColors.More.Accent,
		GradientColor = Theme.Menu.NavigationColors.More.Gradient,
		OnClick = function()
			visible:set(true)
		end,
	})
	UIKit.CategoryButton({
		scope = scope,
		Parent = frame,
		Name = "BackTab",
		Size = if lobbyMenuShell then UDim2.new(0.25, -8, 0, 40) else UDim2.fromOffset(193, 40),
		LayoutOrder = 1,
		Text = "< BACK",
		Visible = visible,
		GradientColor = Theme.Menu.ButtonGradient,
		OnClick = function()
			visible:set(false)
			if ShopPages.Registry[Fusion.peek(selectedPage)].Secondary then
				selectedPage:set("Home")
			end
		end,
	})
	UIKit.CategoryButton({
		scope = scope,
		Parent = frame,
		Name = "GiftingTab",
		Size = if lobbyMenuShell then UDim2.new(0.25, -8, 0, 40) else UDim2.fromOffset(193, 40),
		LayoutOrder = 2,
		Text = "GIFTING",
		Visible = visible,
		AccentColor3 = Theme.Menu.NavigationColors.Play.Accent,
		GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
		OnClick = function()
			LobbyShop.OpenGifting()
		end,
	})
	UIKit.CategoryButton({
		scope = scope,
		Parent = frame,
		Name = "RevivesTab",
		Size = if lobbyMenuShell then UDim2.new(0.25, -8, 0, 40) else UDim2.fromOffset(193, 40),
		LayoutOrder = 3,
		Text = "REVIVES",
		SelectedBackgroundColor3 = Color3.new(1, 1, 1),
		SelectedTextColor3 = Theme.Menu.Accent,
		UnselectedBackgroundColor3 = Color3.fromRGB(175, 192, 210),
		Visible = visible,
		Selected = scope:Computed(function(use)
			return use(selectedPage) == "Revives"
		end),
		GradientColor = Theme.Menu.ButtonGradient,
		OnClick = function()
			hideLegacyLootBoxOverlays() -- inferred equivalent call
			selectedPage:set("Revives")
		end,
	})
	UIKit.CategoryButton({
		scope = scope,
		Parent = frame,
		Name = "MarketTab",
		Size = if lobbyMenuShell then UDim2.new(0.25, -8, 0, 40) else UDim2.fromOffset(193, 40),
		LayoutOrder = 4,
		Text = "MARKET",
		Visible = visible,
		GradientColor = Theme.Menu.ButtonGradient,
		OnClick = function()
			hideLegacyLootBoxOverlays() -- inferred equivalent call

			require(script.Parent.marketplace).SetExitHandler(nil)
			LobbyShop.OpenMarket()
		end,
	})

	if lobbyMenuShell then
		local body = lobbyMenuShell.body
		body.ClipsDescendants = true
		local frame2 = LobbyMenuShell.frame(
			scope,
			body,
			"ProductCanvas",
			UDim2.new(),
			scope:Computed(function(use): UDim2
				local v = 1 / use(scale)
				return UDim2.fromScale(v, v)
			end)
		)
		scope:New("UIScale")({ Parent = frame2, Scale = scale })
		instance = LobbyMenuShell.frame(scope, frame2, "PageHost", UDim2.new(), UDim2.fromScale(1, 1))
	else
		instance = scope:New("Frame")({
			Parent = parent2,
			Name = "PageHost",
			Position = UDim2.fromOffset(40, 112),
			Size = UDim2.fromOffset(1200, 598),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
		})
	end
	GiftingUI.Initialize({
		ShowToast = ui.ShowToast,
		OnVisibilityChanged = ui.OnGiftingVisibilityChanged,
	})

	local function dialogScale(a, b) -- 3 equivalent calls inferred from this helper
		return scope:Computed(function(use): number
			local vector = use(value6)
			if vector.X <= 0 or vector.Y <= 0 then
				return 1
			end
			return math.clamp(math.min((vector.X - 24) / a, (vector.Y - 24) / b), 0.4, 1)
		end)
	end
	productDetail = ProductDetail.Create(scope, {
		PanelScale = dialogScale(520, 360), -- inferred equivalent call
		Parent = screenGui,
		UI = ui,
		OnPurchase = requestPurchase,
	})

	local v = if RunService:IsStudio() then {} else nil
	LobbyShop.DebugPrompt = v and {
		Buttons = v,
		Open = open,
		Text = text,
		Screen = screenGui,
	}
	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "PurchaseConfirmation",
		PanelScale = dialogScale(380, 250), -- inferred equivalent call
		Open = open,
		Activators = v,
		ScrimTransparency = 1,
		Title = "CONFIRM PURCHASE",
		Text = text,
		RichText = richText,
		Buttons = {
			{
				Text = "CONFIRM",
				Color = Theme.Menu.Positive,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Play.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Play.Fill,
				GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
				OnClick = executePurchase,
			},
			{
				Text = "CANCEL",
				Color = Theme.Colors.CloseButton,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Cancel.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Cancel.Fill,
				GradientColor = Theme.Menu.NavigationColors.Cancel.Gradient,
				OnClick = function()
					currentData = nil
				end,
			},
		},
	})
	local function crateChoice(name, layoutOrder, text, text6, p, state, p2)
		local function flashTransparency(x) -- 2 equivalent calls inferred from this helper
			return scope:Computed(function(use)
				local currentInsufficientAlpha = if use(value4) == name then use(insufficientAlpha) else 1
				return x + (1 - x) * currentInsufficientAlpha
			end)
		end
		local function flashStroke(zBucksGreen) -- 2 equivalent calls inferred from this helper
			return scope:Computed(function(use)
				local currentInsufficientAlpha = if use(value4) == name then use(insufficientAlpha) else 1
				return zBucksGreen:Lerp(Theme.Colors.CloseButton, 1 - currentInsufficientAlpha)
			end)
		end

		local textTransparency = fusion_utils.useSleepingSpring(
			scope,
			scope:Computed(function(use)
				return if use(value4) == name then 1 else 0
			end),
			14,
			1
		)
		local textColor = if p2 == true
			then Theme.Colors.ZBucksTitle
			else scope:Computed(function(use)
				return if use(p2) then Theme.Colors.ZBucksTitle else Theme.Colors.CloseButton
			end)
		return scope:New("Frame")({
			Name = name,
			Size = UDim2.fromOffset(156, 70),
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			Visible = p == nil or p,
			[scope.Children] = {
				scope:New("TextLabel")({
					Name = "Price",
					Size = UDim2.new(1, 0, 0, 22),
					BackgroundTransparency = 1,
					Text = text6,
					Font = Theme.Menu.Fonts.Header,
					TextColor3 = textColor,
					TextSize = 15,
					ZIndex = Theme.ZIndex.Modal + 4,
				}),
				UIKit.CategoryButton({
					scope = scope,
					Name = "Buy",
					Position = UDim2.fromOffset(0, 28),
					Size = UDim2.fromOffset(156, 40),
					Text = text,
					AccentColor3 = Theme.Colors.ZBucksGreen,
					SelectedStrokeColor3 = flashStroke(Theme.Colors.ZBucksGreen), -- inferred equivalent call
					UnselectedStrokeColor3 = flashStroke(Theme.Colors.ZBucksGreen), -- inferred equivalent call
					UnselectedBackgroundColor3 = Theme.Menu.NavigationColors.Play.Fill,
					UnselectedBackgroundTransparency = 0,
					GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
					ZIndex = Theme.ZIndex.Modal + 4,
					TextTransparency = textTransparency,
					OnClick = function()
						executeCratePurchase(Fusion.peek(state), name)
					end,
				}),
				scope:New("Frame")({
					Name = "Insufficient",
					Active = false,
					Position = UDim2.fromOffset(0, 28),
					Size = UDim2.fromOffset(156, 40),
					BackgroundColor3 = Theme.Colors.CloseButton,
					BackgroundTransparency = flashTransparency(0.25), -- inferred equivalent call
					BorderSizePixel = 0,
					ZIndex = Theme.ZIndex.Modal + 6,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
						scope:New("TextLabel")({
							Name = "Label",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.new(1, -10, 1, -10),
							BackgroundTransparency = 1,
							Text = "NOT ENOUGH Z$",
							Font = Theme.Menu.Fonts.Header,
							TextColor3 = Theme.Menu.Text,
							TextSize = 16,
							TextTransparency = flashTransparency(0), -- inferred equivalent call
							ZIndex = Theme.ZIndex.Modal + 7,
						}),
					},
				}),
			},
		})
	end

	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "CrateQuantityConfirmation",
		PanelScale = dialogScale(430, 280), -- inferred equivalent call
		Open = scopeOpen,
		ScrimTransparency = 1,
		Title = "CHOOSE LOOT BOX QUANTITY",
		Text = scopeText,
		Dismissable = true,
		Size = UDim2.fromOffset(430, 0),
		Children = {
			scope:New("Frame")({
				Name = "QuantityChoices",
				Size = UDim2.new(1, 0, 0, 70),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 14),
					}),
					crateChoice("Single", 1, text4, text2, nil, scope:Value(1), true),
					crateChoice(
						"Multi",
						2,
						text5,
						text3,
						value2,
						scopeState,
						value3
					),
				},
			}),
		},
		Buttons = {
			{
				Text = "CANCEL",
				Color = Theme.Colors.CloseButton,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Cancel.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Cancel.Fill,
				GradientColor = Theme.Menu.NavigationColors.Cancel.Gradient,
				OnClick = function()
					currentData = nil
				end,
			},
		},
		OnClose = function()
			currentData = nil
		end,
	})
	onExpired()
	LocalPlayer:GetAttributeChangedSignal("PaidRandomItemsRestricted"):Connect(function()
		ShopData.ClearCache("LootCrates")
		onExpired()
	end)
	if object then
		object:AddSubMenu({
			Open = LobbyShop.OpenShop,
			Close = LobbyShop.CloseShop,
			IsOpen = LobbyShop.IsOpen,
		})
	end
	return screenGui
end

LobbyShop.Init = LobbyShop.Initialize

function LobbyShop.OpenShop(p)
	if not flag then
		return
	end
	if GiftingUI.IsOpen() then
		GiftingUI.Close(false)
	end
	local currentState = Fusion.peek(state)
	if ui.LegacyShop and ui.LegacyShop:IsA("GuiObject") then
		ui.LegacyShop.Visible = false
	end
	local resolved = ShopPages.Resolve(p)
	selectedPage:set(resolved)
	visible:set(ShopPages.Registry[resolved].Secondary == true)
	elevateLegacyOverlays() -- inferred equivalent call
	state:set(true)
	if not currentState and currentOpenCallback then
		currentOpenCallback()
	end
end

function LobbyShop.OpenGifting(p, callback)
	if not flag then
		return false
	end
	local currentState = Fusion.peek(state)
	if currentState then
		productDetail.Close()
		hideLegacyLootBoxOverlays() -- inferred equivalent call
		state:set(false)
	end
	local result = GiftingUI.Open(p, function()
		if currentState then
			state:set(true)
		elseif callback then
			callback()
		end
	end)
	if not result and currentState then
		state:set(true)
	end
	return result
end

LobbyShop.OpenForGift = LobbyShop.OpenGifting

function LobbyShop.CloseShop(a, b)
	if not flag then
		return
	end
	if GiftingUI.IsOpen() then
		GiftingUI.Close(false)
	end
	open:set(false)
	scopeOpen:set(false)
	productDetail.Close()
	currentData = nil
	restoreLegacyOverlays()
	state:set(false)
	if currentCloseCallback then
		currentCloseCallback(a, b)
	end
end

function LobbyShop.IsOpen()
	return flag and (Fusion.peek(state) or GiftingUI.IsOpen()) or false
end

function LobbyShop.OpenMarket(): boolean
	LobbyShop.CloseShop(false, true)
	local menu = LocalPlayer.PlayerGui:FindFirstChild("Menu")
	local uiElements = menu and menu:FindFirstChild("UIElements")
	local marketplace = uiElements and uiElements:FindFirstChild("Marketplace")
	if not marketplace then
		return false
	end
	marketplace.Visible = true
	ReplicatedStorage.common.Remotes.Marketplace:FireServer("Subscribe")
	marketplace:TweenPosition(UDim2.fromScale(0, 0), "Out", "Quad", 0.3)
	return true
end

function LobbyShop.UpdatePlayerData(options)
	playerData = options or playerData
	ShopData.SetPlayerData(playerData)
	CurrencyHandler.playerData = playerData
	if flag then
		amount:set(tonumber(playerData.Progression and playerData.Progression.ZBucks) or 0)
		value:set(tonumber(playerData.SelfRevives) or 0)
	end
end

function LobbyShop.NotifyStarterPackPurchased()
	playerData.StarterPackPurchased = true
	ShopData.SetPlayerData(playerData)
	if flag then
		onExpired()
	end
end

function LobbyShop.UpdateZBucks(zBucks)
	playerData.Progression = playerData.Progression or {}
	playerData.Progression.ZBucks = zBucks
	CurrencyHandler.playerData = playerData
	if flag then
		amount:set(tonumber(zBucks) or 0)
	end
end

function LobbyShop.UpdateInventory(inventory)
	playerData.Inventory = inventory
	ShopData.SetPlayerData(playerData)
	if flag then
		onExpired()
	end
end

function LobbyShop.UpdateFeatured(p, p2, p3)
	ShopData.UpdateFeaturedItems(p, p2, p3)

	if flag and not dailyShopRotation then
		onExpired()
	end
end

function LobbyShop.UpdateFreeCrates(freeCrates)
	playerData.FreeCrates = freeCrates
	ShopData.UpdateFreeCrates(freeCrates)
	if flag then
		onExpired()
	end
end

function LobbyShop.SetOpenCallback(openCallback)
	currentOpenCallback = openCallback
end

function LobbyShop.SetCloseCallback(closeCallback)
	currentCloseCallback = closeCallback
end

function LobbyShop.GetPlayerData()
	return playerData
end

function LobbyShop.GetCurrencyHandler()
	return CurrencyHandler
end

function LobbyShop.GetShopData()
	return ShopData
end

function LobbyShop.SetSelectedSection(selectedSection)
	local resolved = ShopPages.Resolve(selectedSection)
	selectedPage:set(resolved)
	visible:set(ShopPages.Registry[resolved].Secondary == true)
end

LobbyShop.ScrollToSection = LobbyShop.SetSelectedSection

function LobbyShop.HandleItemClick(data)
	requestPurchase(data)
end

function LobbyShop.HandleLootBoxInspect(value)
	showCrateContents(value)
end

function LobbyShop.PurchaseItem(player, kind: string, p, p2)
	if kind == "ZBucks" then
		CurrencyHandler.PurchaseWithZBucks(player, p, p2)
	else
		CurrencyHandler.PurchaseGamepass(player, p, p2)
	end
end

function LobbyShop.GetOutfitsLeft()
	for _, lootCrateItem in ipairs(ShopData.GetLootCrateItems()) do
		if lootCrateItem.CrateId == "Outfit" and lootCrateItem.OutfitsLeft then
			return lootCrateItem.OutfitsLeft()
		end
	end
	return 0
end

function LobbyShop.IsPurchasePromptActive()
	return flag and (Fusion.peek(open) or Fusion.peek(scopeOpen)) or false
end

function LobbyShop.ClearPurchaseLock()
	currentData = nil
	if flag then
		open:set(false)
		scopeOpen:set(false)
	end
end

function LobbyShop.SetCrateOverlayActive(a, b)
	if not flag then
		return
	end

	count += 1
	local thisCount = count
	if a then
		LobbyShop.ClearPurchaseLock()
		productDetail.Close()
		state2:set(true)
		if not b then
			task.delay(10, function()
				if count == thisCount then
					state2:set(false)
				end
			end)
		end
	else
		task.delay(0.2, function()
			if count == thisCount then
				state2:set(false)
			end
		end)
	end
end

function LobbyShop.SetCrateRollActive(crateRollActive)
	if not flag then
		return
	end
	if crateRollActive then
		LobbyShop.ClearPurchaseLock()
		productDetail.Close()
		hideLegacyLootBoxOverlays() -- inferred equivalent call
	end
	state3:set(crateRollActive == true)
end

LobbyShop.OnPromptClosed = LobbyShop.ClearPurchaseLock
function LobbyShop.UpdateSelectedSectionFromScroll() end

return LobbyShop