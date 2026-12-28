local FusionShop = {}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local common = ReplicatedStorage.common
local Fusion = require(common.Fusion)

local New = Fusion.New
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local OnChange = Fusion.OnChange
local Out = Fusion.Out
local Ref = Fusion.Ref
local Value = Fusion.Value
local Observer = Fusion.Observer
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs
local Spring = Fusion.Spring

local ItemData = require(common.ItemData)
local LevelInfo = require(common.LevelInfo)
local ButtonFeedback = require(common.ZS_Framework.UI.UIKit.ButtonFeedback)

local parent = script.Parent.Parent
local resources = parent:WaitForChild("Resources")
local close = resources:FindFirstChild("close") or resources:FindFirstChild("button")

local function playCloseSound() -- 1 equivalent call inferred from this helper
	if close then
		close:Play()
	end
end

local ShopSection, ItemTemplates, ShopData, CurrencyHandler, UIStyles

local function loadModules()
	if not UIStyles then
		UIStyles = require("@self/UIStyles")
	end
	if not ShopSection then
		ShopSection = require("@self/ShopSection")
	end
	if not ItemTemplates then
		ItemTemplates = require("@self/ItemTemplates")
	end
	if not ShopData then
		ShopData = require("@self/ShopData")
	end
	if not CurrencyHandler then
		CurrencyHandler = require("@self/CurrencyHandler")
	end
end

local function getOldShopFunctions()
	if FusionShop._oldShopFunctions then
		return FusionShop._oldShopFunctions
	end

	if _G.createPrompt and _G.promptMenu then
		return {
			createPrompt = _G.createPrompt,
			promptMenu = _G.promptMenu,
			showBoxProbability = _G.showBoxProbability,
		}
	end

	return nil
end

local function getMenuReference(key)
	if FusionShop._menuReferences and FusionShop._menuReferences[key] then
		return FusionShop._menuReferences[key]
	end

	if _G[key] then
		return _G[key]
	end

	return nil
end

local function createPurchasePrompt(player, fn, fn2): boolean -- 2 equivalent calls inferred from this helper
	local oldShopFunctions = getOldShopFunctions()
	if oldShopFunctions and oldShopFunctions.createPrompt and oldShopFunctions.promptMenu then
		oldShopFunctions.createPrompt(player, fn, fn2)
		oldShopFunctions.promptMenu:Open()
		return true
	end
	warn("FusionShop: Old shop prompt system not available")
	return false
end

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local value = Value()
local value2 = Value()

local value3 = Value(false)
local value4 = Value("Featured")
local value5 = Value("ZBucks")
local playerData = Value({})
local value6 = Value({})
local net = ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")
local sessionId

local value7 = Value(false)
local v

local function shopAnalyticsPayload(options)
	options = options or {}
	return {
		sessionId = sessionId,
		section = options.Section or value4:get(),
		currency = options.Currency or options.CurrencyType or value5:get() or "ZBucks",
		rarity = options.Rarity or "Unknown",
		itemId = options.ItemId,
	}
end

local function fireShopFunnelStep(step, options) -- 4 equivalent calls inferred from this helper
	if not sessionId then
		return
	end
	local shopAnalyticsPayload2 = shopAnalyticsPayload(options)
	shopAnalyticsPayload2.action = "Step"
	shopAnalyticsPayload2.step = step
	net:FireServer("ShopFunnel", shopAnalyticsPayload2)
end

local function fireShopAbandoned(options) -- 2 equivalent calls inferred from this helper
	if not sessionId then
		return
	end
	local shopAnalyticsPayload2 = shopAnalyticsPayload(options)
	shopAnalyticsPayload2.action = "Abandoned"
	shopAnalyticsPayload2.price = tonumber(options and options.Price) or 0
	net:FireServer("ShopFunnel", shopAnalyticsPayload2)
end

local currentOpenCallback
local currentCloseCallback

local config = {
	Position = UDim2.new(0, 0, 0, 0),
	HiddenPosition = UDim2.new(1, 0, 0, 0),
	TweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

	Sections = {
		"Featured",
		"LootCrates",
		"Bundles",
		"Revives",
		"ZBucks",
		"Gamepasses",
	},
}

local function isMobile() -- 10 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getMobileConfig()
	if isMobile() then -- inferred equivalent call
		return {
			ShopContainerSize = UDim2.new(0.99, 0, 0.82, 0),
			ShopContainerPosition = UDim2.new(0.5, 0, 0.08, 0),
			HeaderHeight = 25,
			TitleTextSize = 12,
			CurrencyTextSize = 24,
			BottomButtonHeight = 50,
			SectionPadding = 20,
			ItemPadding = 10,
		}
	end
	return {
		ShopContainerSize = UDim2.new(0.71, 0, 0.75, 0),
		ShopContainerPosition = UDim2.new(0.5, 0, 0.125, 0),
		HeaderHeight = 80,
		TitleTextSize = 36,
		CurrencyTextSize = 28,
		BottomButtonHeight = 60,
		SectionPadding = 30,
		ItemPadding = 15,
	}
end

function FusionShop.HandleItemClick(data)
	if not data then return end

	if _G.MenuDebounce == true then
		return
	end

	if _G.PromptActive == true then
		return
	end

	if _G.CrateOpening == true then
		return
	end

	if value7:get() then
		return
	end

	loadModules()
	if not CurrencyHandler then
		warn("FusionShop: CurrencyHandler not available for item click")
		return
	end

	local currency = data.Currency or data.CurrencyType or "ZBucks"
	fireShopFunnelStep(2, data) -- inferred equivalent call

	if data.Type == "Featured" then
		FusionShop.ShowPurchasePrompt(data)
		return
	end

	if currency == "Robux" then
		local function fn(_) end

		local function fn2(err)
			warn("Purchase failed:", err)
		end

		if data.Type == "Revive" or data.ReviveCount then
			CurrencyHandler.PurchaseRevive(data.ProductId or data.ItemId, fn, fn2)
		elseif data.Type == "ZBucks" or data.ZBucksAmount then
			CurrencyHandler.PurchaseZBucks(data.ProductId or data.ItemId, fn, fn2)
		elseif data.ProductType == "DeveloperProduct" or data.IsDeveloperProduct then
			CurrencyHandler.PurchaseDeveloperProduct(data.ProductId or data.ItemId, fn, fn2)
		else
			CurrencyHandler.PurchaseGamepass(data.ProductId or data.ItemId, fn, fn2)
		end
		return
	end

	local price = data.Price or 0
	local playerData = FusionShop.GetPlayerData()
	local zBucks = 0

	if playerData and playerData.Progression and playerData.Progression.ZBucks then
		zBucks = playerData.Progression.ZBucks
	end

	if zBucks >= price then
		value7:set(true)
		v = data

		if createPurchasePrompt({ -- inferred equivalent call
			Text = string.format('Buy a "%s" for %s Z$?', data.Name or "Item", ItemTemplates.FormatNumber(price)),
			LeftText = "BUY",
			RightText = "CANCEL",
			LeftColor = Color3.fromRGB(74, 255, 249),
			RightColor = Color3.fromRGB(255, 82, 82),
		}, function()
			if _G.MenuDebounce == true then return end

			local v2 = v
			if not v2 then
				warn("FusionShop: No active purchase item found!")
				return
			end

			value7:set(false)
			v = nil

			local oldShopFunctions = getOldShopFunctions()
			if oldShopFunctions and oldShopFunctions.promptMenu then
				oldShopFunctions.promptMenu:Close()
			end

			local resources = game.ReplicatedStorage:FindFirstChild("Resources")
			if resources then
				if resources:FindFirstChild("button") then
					resources.button:Play()
				end
				if resources:FindFirstChild("Buy") then
					resources.Buy:Play()
				end
			end

			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local remotes = ReplicatedStorage.common:WaitForChild("Remotes")
			local net = remotes:FindFirstChild("Net")

			if net then
				net:FireServer("PurchaseItem", v2.ItemId)
			else
				warn("FusionShop: Net remote not found")
			end
		end, function()
			if _G.MenuDebounce == true then return end

			fireShopAbandoned(v) -- inferred equivalent call

			value7:set(false)
			v = nil

			local oldShopFunctions = getOldShopFunctions()
			if oldShopFunctions and oldShopFunctions.promptMenu then
				oldShopFunctions.promptMenu:Close()
			end

			local resources = game.ReplicatedStorage:FindFirstChild("Resources")
			if resources then
				if resources:FindFirstChild("button") then
					resources.button:Play()
				end
				if resources:FindFirstChild("Buy") then
					resources.Buy:Play()
				end
			end
		end) then
			fireShopFunnelStep(3, data) -- inferred equivalent call
		end
	else
		task.wait(0.5)
		FusionShop.ScrollToSection("ZBucks")
	end
end

function FusionShop.HandleItemHover(_, flag)
	if flag then return end
end

function FusionShop.CreatePurchasePrompt(player, p, p2)
	loadModules()
	if not CurrencyHandler then
		warn("FusionShop: CurrencyHandler not available for purchase prompt")
		return nil
	end

	local currencyType = player.CurrencyType or "ZBucks"
	return CurrencyHandler.CreatePurchasePrompt(player.ItemId, currencyType, p, p2)
end

function FusionShop.ShowPurchasePrompt(data)
	loadModules()
	if not CurrencyHandler then
		warn("FusionShop: CurrencyHandler not available for purchase prompt")
		return
	end

	if (data.Currency or data.CurrencyType or "ZBucks") == "Robux" then
		local function fn(_) end

		local function fn2(err)
			warn("Purchase failed:", err)
		end

		if data.Type == "Revive" or data.ReviveCount then
			CurrencyHandler.PurchaseRevive(data.ProductId or data.ItemId, fn, fn2)
		elseif data.Type == "ZBucks" or data.ZBucksAmount then
			CurrencyHandler.PurchaseZBucks(data.ProductId or data.ItemId, fn, fn2)
		else
			CurrencyHandler.PurchaseGamepass(data.ProductId or data.ItemId, fn, fn2)
		end
		return
	end

	local price = data.Price or 0
	local playerData = FusionShop.GetPlayerData()
	local zBucks = 0

	if playerData and playerData.Progression and playerData.Progression.ZBucks then
		zBucks = playerData.Progression.ZBucks
	end

	if zBucks >= price then
		value7:set(true)
		v = data

		if createPurchasePrompt({ -- inferred equivalent call
			Text = string.format('Buy a "%s" for %s Z$?', data.Name, ItemTemplates.FormatNumber(price)),
			LeftText = "BUY",
			RightText = "CANCEL",
			LeftColor = Color3.fromRGB(74, 255, 249),
			RightColor = Color3.fromRGB(255, 82, 82),
		}, function()
			if _G.MenuDebounce == true then return end

			local v2 = v
			if not v2 then
				warn("FusionShop: No active purchase item found!")
				return
			end

			value7:set(false)
			v = nil

			local oldShopFunctions = getOldShopFunctions()
			if oldShopFunctions and oldShopFunctions.promptMenu then
				oldShopFunctions.promptMenu:Close()
			end

			local resources = game.ReplicatedStorage:FindFirstChild("Resources")
			if resources then
				if resources:FindFirstChild("button") then
					resources.button:Play()
				end
				if resources:FindFirstChild("Buy") then
					resources.Buy:Play()
				end
			end

			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local remotes = ReplicatedStorage.common:WaitForChild("Remotes")
			local net = remotes:FindFirstChild("Net")

			if net then
				net:FireServer("PurchaseItem", v2.ItemId)
			else
				warn("FusionShop: Net remote not found")
			end
		end, function()
			if _G.MenuDebounce == true then return end

			fireShopAbandoned(v) -- inferred equivalent call

			value7:set(false)
			v = nil

			local oldShopFunctions = getOldShopFunctions()
			if oldShopFunctions and oldShopFunctions.promptMenu then
				oldShopFunctions.promptMenu:Close()
			end

			local resources = game.ReplicatedStorage:FindFirstChild("Resources")
			if resources and resources:FindFirstChild("button") then
				resources.button:Play()
			end
		end) then
			fireShopFunnelStep(3, data) -- inferred equivalent call
		end
	else
		warn("FusionShop: Insufficient ZBucks for featured item. Have:", zBucks, "Need:", price)

		task.wait(0.5)
		FusionShop.ScrollToSection("ZBucks")
	end
end

function FusionShop.CreateShopUI()
	loadModules()

	getMobileConfig()

	local frame = New("Frame")({
		Name = "FusionShop",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Visible = Computed(function()
			local result = value3:get()
			return result
		end, function() end),

		[Children] = {
			FusionShop.CreateHeader(),

			New("ImageLabel")({
				Name = "ShopContainer",
				Size = getMobileConfig().ShopContainerSize,
				Position = getMobileConfig().ShopContainerPosition,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Image = UIStyles and UIStyles.Images and UIStyles.Images.FrameFill or "rbxassetid://2851927369",
				ImageColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.FrameFill or Color3.fromRGB(16, 32, 45),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = UIStyles
					and UIStyles.SliceSettings
					and UIStyles.SliceSettings.Button
					and UIStyles.SliceSettings.Button.SliceCenter
					or Rect.new(10, 10, 10, 10),
				ZIndex = 2,

				[Children] = { FusionShop.CreateMainContent() },
			}),

			FusionShop.CreateBottomButtons(),
		},
	})

	return frame
end

function FusionShop.CreateHeader()
	loadModules()

	local mobileConfig = getMobileConfig()

	return New("Frame")({
		Name = "Header",
		Size = UDim2.new(if isMobile() then 0.99 else 0.71, 0, 0, mobileConfig.HeaderHeight), -- inferred equivalent call
		Position = isMobile() and UDim2.new(0.5, 0, 0, 0) or UDim2.new(0.5, 0, 0.02, 0), -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,

		[Children] = {
			New("TextLabel")({
				Name = "Title",
				Size = UDim2.new(0, 200, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = "SHOP",
				TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.TextHeader
					or Color3.fromRGB(198, 236, 240),
				TextSize = mobileConfig.TitleTextSize,
				Font = UIStyles and UIStyles.Fonts and UIStyles.Fonts.Title or Enum.Font.SourceSansBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5,
			}),

			FusionShop.CreateCurrencyDisplay(),
		},
	})
end

function FusionShop.CreateMainContent()
	local scrollingFrame = New("ScrollingFrame")
	local dict = {
		Name = "MainContent",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.Primary or Color3.fromRGB(32, 65, 90),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 3,

		[Ref] = value,
		[OnChange("CanvasPosition")] = function()
			task.wait(0.1)
			FusionShop.UpdateSelectedSectionFromScroll()
		end,
	}
	local Children2 = Children
	local uiListLayout = New("UIListLayout")({
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, getMobileConfig().SectionPadding),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,

		[Ref] = value2,
	})

	local uiPadding = New("UIPadding")({
		PaddingTop = UDim.new(0, getMobileConfig().ItemPadding - 5),
		PaddingBottom = UDim.new(0, getMobileConfig().ItemPadding - 5),
		PaddingLeft = UDim.new(0, getMobileConfig().ItemPadding),
		PaddingRight = UDim.new(0, getMobileConfig().ItemPadding),
	})

	local sectionContents = {}
	for i, section in ipairs(config.Sections) do
		sectionContents[i] = FusionShop.CreateSectionContent(section, i)
	end

	local list = {
		uiListLayout,
		uiPadding,
		unpack(sectionContents),
	}
	dict[Children2] = list
	return scrollingFrame(dict)
end

function FusionShop.CreateSectionContent(section, layoutOrder)
	loadModules()

	local success, result = pcall(function()
		return ShopData.GetSectionData(section)
	end)

	if not success then
		warn("FusionShop: Error getting section data for", section, ":", result)
		return New("TextLabel")({
			Size = UDim2.new(1, 0, 0, 100),
			BackgroundTransparency = 1,
			Text = "Error loading section: " .. section,
			TextColor3 = Color3.fromRGB(255, 100, 100),
			TextScaled = true,
			Font = Enum.Font.Gotham,
			LayoutOrder = layoutOrder,
		})
	end

	if not result then
		return New("TextLabel")({
			Size = UDim2.new(1, 0, 0, 100),
			BackgroundTransparency = 1,
			Text = "Section not found: " .. section,
			TextColor3 = Color3.fromRGB(255, 100, 100),
			TextScaled = true,
			Font = Enum.Font.Gotham,
			LayoutOrder = layoutOrder,
		})
	end

	local success2, result2 = pcall(function()
		return ShopSection.Create(result, {
			OnItemClick = FusionShop.HandleItemClick,
			OnItemHover = FusionShop.HandleItemHover,
			OnShowInfo = FusionShop.HandleShowInfo,
			OnHideInfo = FusionShop.HandleHideInfo,
			OnLootBoxBuy = FusionShop.HandleLootBoxBuy,
			OnLootBoxInspect = FusionShop.HandleLootBoxInspect,
			PlayerData = playerData,
			LayoutOrder = layoutOrder,
		})
	end)

	if not success2 then
		warn("FusionShop: Error creating section content for", section, ":", result2)
		return New("TextLabel")({
			Size = UDim2.new(1, 0, 0, 100),
			BackgroundTransparency = 1,
			Text = "Error creating section content",
			TextColor3 = Color3.fromRGB(255, 100, 100),
			TextScaled = true,
			Font = Enum.Font.Gotham,
			LayoutOrder = layoutOrder,
		})
	end

	return result2
end

function FusionShop.ScrollToSection(err)
	if _G.CrateOpening == true then
		return
	end

	local guiObject = value:get()
	local result = value2:get()

	if not guiObject or not result then
		warn("FusionShop: Main scroll frame references not available")
		return
	end

	value4:set(err)

	task.wait(0.1)

	local foundFrame
	for _, frame in ipairs(guiObject:GetChildren()) do
		if frame:IsA("Frame") and frame.Name == err .. "Section" then
			foundFrame = frame
			break
		end
	end

	if not foundFrame then
		warn("FusionShop: Target section not found:", err)
		return
	end

	local layoutOrder = foundFrame.LayoutOrder or 0
	local sum = 0

	for _, frame in ipairs(guiObject:GetChildren()) do
		if frame:IsA("Frame") and frame.LayoutOrder and layoutOrder > frame.LayoutOrder then
			sum += frame.AbsoluteSize.Y
		end
	end

	local y = guiObject.AbsoluteSize.Y
	local y2 = result.AbsoluteContentSize.Y

	local clamped = math.max(0, y2 - y)
	local y3 = math.min(math.max(0, sum - 10), clamped)

	TweenService:Create(guiObject, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
		CanvasPosition = Vector2.new(0, y3),
	}):Play()
end

function FusionShop.CreateCurrencyDisplay()
	loadModules()

	return New("Frame")({
		Name = "CurrencyDisplay",
		Size = UDim2.new(0, 200, 1, 0),
		Position = UDim2.new(1, -220, 0, 0),
		AnchorPoint = Vector2.new(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,

		[Children] = {
			New("TextLabel")({
				Name = "ZBucksDisplay",
				Size = UDim2.new(1, if isMobile() then -16 else -30, 1, 0), -- inferred equivalent call
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = Computed(function()
					loadModules()
					local v = 0

					if CurrencyHandler and CurrencyHandler.GetCurrency then
						v = CurrencyHandler.GetCurrency("ZBucks")
					else
						local playerData = FusionShop.GetPlayerData()
						if playerData and playerData.Progression and playerData.Progression.ZBucks then
							v = playerData.Progression.ZBucks
						elseif playerData and playerData.ZBucks then
							v = playerData.ZBucks
						end
					end

					local function formatNumber(value)
						local text = tostring(value)
						local text2 = ""
						local len = #text
						for i = 1, len do
							if i > 1 and (len - i + 1) % 3 == 0 then
								text2 ..= ","
							end
							text2 ..= text:sub(i, i)
						end
						return text2
					end

					return formatNumber(v) .. " Z$"
				end),
				TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksTitle
					or Color3.fromRGB(150, 255, 134),
				TextSize = getMobileConfig().CurrencyTextSize,
				Font = UIStyles and UIStyles.Fonts and UIStyles.Fonts.Title or Enum.Font.SourceSansBold,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5,
			}),

			New("Frame")({
				Name = "PlusButton",
				Size = UDim2.new(0, if isMobile() then 14 else 28, 0, if isMobile() then 14 else 28), -- inferred equivalent call
				Position = UDim2.new(1, if isMobile() then -16 else -28, 0.5, if isMobile() then -7 else -14), -- inferred equivalent call
				BackgroundTransparency = 1,
				ZIndex = 5,

				[Children] = {
					New("UIStroke")({
						Color = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksTitle
							or Color3.fromRGB(150, 255, 134),
						Thickness = 2,
					}),

					New("UICorner")({ CornerRadius = UDim.new(0, 4) }),

					New("TextButton")({
						Name = "PlusButtonArea",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = "+",
						TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksTitle
							or Color3.fromRGB(150, 255, 134),
						TextSize = if isMobile() then 10 else 16, -- inferred equivalent call
						Font = UIStyles and UIStyles.Fonts and UIStyles.Fonts.Button or Enum.Font.SourceSansBold,
						ZIndex = 6,

						[OnEvent("MouseButton1Click")] = function()
							if _G.MenuDebounce == true then
								return
							end

							if _G.PromptActive == true then
								return
							end

							if _G.CrateOpening == true then
								return
							end

							resources.button:Play()
							FusionShop.ScrollToSection("ZBucks")
						end,
					}),
				},
			}),
		},
	})
end

function FusionShop.CreateBottomButtons()
	loadModules()

	local mobileConfig = getMobileConfig()
	local mobile = isMobile() -- inferred equivalent call
	local xOffset = if mobile then 90 else 120
	local yOffset = if mobile then 32 else 40
	local yOffset2 = if mobile then -16 else -20
	local v = if mobile then 80 else 125
	local yOffset3 = mobile and mobileConfig.BottomButtonHeight - 8 or mobileConfig.BottomButtonHeight

	return New("Frame")({
		Name = "BottomButtons",
		Size = UDim2.new(if mobile then 0.99 else 0.71, 0, 0, yOffset3),
		Position = UDim2.new(0.5, 0, if mobile then 0.89 else 0.9, 0),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,

		[Children] = {
			New("ImageLabel")({
				Name = "MainMenuButton",
				Size = UDim2.new(0, xOffset, 0, yOffset),
				Position = UDim2.new(0.5, -v, 0.5, yOffset2),
				BackgroundTransparency = 1,
				Image = "rbxassetid://2851926732",
				ImageColor3 = Color3.fromRGB(255, 73, 73),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(10, 10, 10, 10),
				ZIndex = 5,

				[Children] = {
					New("ImageLabel")({
						Name = "Fill",
						Size = UDim2.new(1, -8, 1, -8),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://2851928361",
						ImageColor3 = Color3.fromRGB(49, 49, 49),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(7, 7, 7, 7),
						ZIndex = 5,
					}),

					New("TextButton")({
						Name = "MainMenuArea",
						Size = UDim2.new(0.9, 0, 0.8, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Text = "MAIN MENU",
						TextColor3 = Color3.fromRGB(255, 73, 73),
						TextScaled = true,
						Font = Enum.Font.SourceSansBold,
						ZIndex = 6,

						[OnEvent("MouseButton1Click")] = function()
							if _G.MenuDebounce == true then
								return
							end

							if _G.PromptActive == true then
								return
							end

							if _G.CrateOpening == true then
								return
							end
							playCloseSound() -- inferred equivalent call
							FusionShop.CloseShop()
							task.wait(0.1)
							local oldShopFunctions = getOldShopFunctions()
							if oldShopFunctions and oldShopFunctions.mainMenu then
								oldShopFunctions.mainMenu:Open()
							else
								warn("FusionShop: Main menu not available")
							end
						end,
					}),
				},
			}),

			New("ImageLabel")({
				Name = "MarketButton",
				Size = UDim2.new(0, xOffset, 0, yOffset),
				Position = UDim2.new(0.5, if mobile then 8 else 5, 0.5, yOffset2),
				BackgroundTransparency = 1,
				Image = "rbxassetid://2851926732",
				ImageColor3 = Color3.fromRGB(255, 150, 3),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(10, 10, 10, 10),
				ZIndex = 5,

				[Children] = {
					New("ImageLabel")({
						Name = "Fill",
						Size = UDim2.new(1, -8, 1, -8),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://2851928361",
						ImageColor3 = Color3.fromRGB(49, 49, 49),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(7, 7, 7, 7),
						ZIndex = 5,
					}),

					New("TextButton")({
						Name = "MarketArea",
						Size = UDim2.new(0.9, 0, 0.8, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Text = "MARKET",
						TextColor3 = Color3.fromRGB(255, 150, 3),
						TextScaled = true,
						Font = Enum.Font.SourceSansBold,
						ZIndex = 6,

						[OnEvent("MouseButton1Click")] = function()
							FusionShop.OpenMarket()
						end,
					}),
				},
			}),
		},
	})
end

function FusionShop.HandleShowInfo(p)
	if FusionShop.setupItemInfo and p.ItemId then
		FusionShop.setupItemInfo(p.ItemId)

		if FusionShop.openItemInfo then
			local currentInfoCode = FusionShop.openItemInfo()

			FusionShop._currentInfoCode = currentInfoCode
		else
			warn("FusionShop: openItemInfo function not available")
		end
	else
		if not FusionShop.setupItemInfo then
			warn("FusionShop: setupItemInfo function not available")
		end
		if not p.ItemId then
			warn("FusionShop: ItemId missing from itemData")
		end
	end
end

function FusionShop.HandleHideInfo()
	if FusionShop.closeItemInfo and FusionShop._currentInfoCode then
		FusionShop.closeItemInfo(FusionShop._currentInfoCode)
		FusionShop._currentInfoCode = nil
	end
end

function FusionShop.HandleLootBoxBuy(data, p, _)
	if _G.MenuDebounce == true then
		return
	end

	if _G.PromptActive == true then
		return
	end

	if _G.CrateOpening == true then
		return
	end

	if value7:get() then
		return
	end

	local playerData = FusionShop.GetPlayerData()
	local crateId = data.CrateId or data.Name
	local price = data.Price or 0

	local flag = false
	if playerData and playerData.FreeCrates and playerData.FreeCrates[crateId] then
		flag = playerData.FreeCrates[crateId] > 0
	end

	local zBucks = 0
	if playerData and playerData.Progression and playerData.Progression.ZBucks then
		zBucks = playerData.Progression.ZBucks
	end

	if zBucks >= price * p or flag then
		local oldShopFunctions = getOldShopFunctions()
		if oldShopFunctions and oldShopFunctions.createPrompt and oldShopFunctions.promptMenu then
			local v = _G.commaFormatNumber and _G.commaFormatNumber(price * p) or tostring(price * p)
			local lootBox = ItemData.LootBoxes[crateId]
			local v2 = lootBox and lootBox.DisplayName or crateId .. " Lootbox"
			local v3 = p == 1 and v2 or string.format("%dx %s", p, v2)

			local v4 = {
				Text = flag and string.format("Open a %s for free?", v2) or string.format("Buy %s for %s Z$?", v3, v),
				LeftText = flag and "OPEN" or "BUY",
				RightText = "CANCEL",
				LeftColor = Color3.fromRGB(74, 255, 249),
				RightColor = Color3.fromRGB(255, 82, 82),
			}

			local function fn()
				if _G.MenuDebounce == true then return end
				if resources and resources:FindFirstChild("button") then
					resources.button:Play()
				end
				oldShopFunctions.promptMenu:Close()
				if oldShopFunctions.hideBoxProbability then
					oldShopFunctions.hideBoxProbability()
				end

				if
					game.ReplicatedStorage
					and game.ReplicatedStorage.common.Remotes
					and game.ReplicatedStorage.common.Remotes.Net
				then
					game.ReplicatedStorage.common.Remotes.Net:FireServer("PurchaseBox", crateId, p == 5)
				end
			end

			local function fn2()
				if _G.MenuDebounce == true then return end
				if resources and resources:FindFirstChild("button") then
					resources.button:Play()
				end
				oldShopFunctions.promptMenu:Close()
				if oldShopFunctions.hideBoxProbability then
					oldShopFunctions.hideBoxProbability()
				end
			end

			oldShopFunctions.createPrompt(v4, fn, fn2)
			if oldShopFunctions.showBoxProbability then
				oldShopFunctions.showBoxProbability(crateId)
			end
			oldShopFunctions.promptMenu:Open()

			print("FusionShop: Showed loot box prompt for", crateId, "quantity:", p, "free:", flag)
		else
			warn("FusionShop: Old shop functions not available for loot box purchase")
		end
	else
		FusionShop.ShowInsufficientFunds(nil, "ZBucks")
	end
end

function FusionShop.HandleLootBoxInspect(value)
	if _G.MenuDebounce == true then
		return
	end

	if _G.PromptActive == true then
		return
	end

	if _G.CrateOpening == true then
		return
	end

	_G.PromptActive = true

	if FusionShop.openInspect then
		local menu = Players.LocalPlayer.PlayerGui:FindFirstChild("Menu")
		if menu and menu:FindFirstChild("UIElements") then
			local casePreview = menu.UIElements:FindFirstChild("CasePreview")
			if casePreview then
				casePreview.Visible = true
			end
		end

		local success, result = pcall(function()
			FusionShop.openInspect(value.CrateId)
		end)

		if success then return end

		warn("FusionShop: Error calling openInspect:", result)

		_G.PromptActive = false
	else
		warn("FusionShop: openInspect function not available")

		local menu = Players.LocalPlayer.PlayerGui:FindFirstChild("Menu")
		if menu and menu:FindFirstChild("UIElements") then
			local casePreview = menu.UIElements:FindFirstChild("CasePreview")
			if casePreview then
				if casePreview:FindFirstChild("CrateType") then
					casePreview.CrateType.Value = value.CrateId
				end
				casePreview.Visible = true
			else
				warn("FusionShop: CasePreview UI not found")

				_G.PromptActive = false
			end
		else
			warn("FusionShop: Menu UIElements not found for inspect")

			_G.PromptActive = false
		end
	end
end

function FusionShop.ShowInsufficientFunds(parent, kind: string)
	if not parent then
		local success, result = pcall(function()
			return require(script.Parent.LobbyHUDController)
		end)
		if success and result and result.ShowToast then
			result.ShowToast(kind == "Robux" and "Not enough Robux." or "Not enough ZBucks.")
		end
		return
	end

	local insufficient = parent:FindFirstChild("Insufficient")
	if not insufficient then
		insufficient = Instance.new("ImageLabel")
		insufficient.Name = "Insufficient"
		insufficient.Size = UDim2.new(1, 0, 1, 0)
		insufficient.Position = UDim2.new(0, 0, 0, 0)
		insufficient.BackgroundTransparency = 1
		insufficient.Image = "rbxassetid://2851926732"
		insufficient.ImageColor3 = Color3.fromRGB(255, 82, 82)
		insufficient.ScaleType = Enum.ScaleType.Slice
		insufficient.SliceCenter = Rect.new(10, 10, 10, 10)
		insufficient.ImageTransparency = 1
		insufficient.ZIndex = 20
		insufficient.Parent = parent

		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "TextLabel"
		textLabel.Size = UDim2.new(1, -10, 1, -10)
		textLabel.Position = UDim2.new(0, 5, 0, 5)
		textLabel.BackgroundTransparency = 1
		textLabel.Text = kind == "Robux" and "INSUFFICIENT ROBUX" or "INSUFFICIENT Z$"
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextSize = 14
		textLabel.Font = Enum.Font.SourceSansBold
		textLabel.TextWrapped = true
		textLabel.TextXAlignment = Enum.TextXAlignment.Center
		textLabel.TextYAlignment = Enum.TextYAlignment.Center
		textLabel.TextTransparency = 1
		textLabel.ZIndex = 21
		textLabel.Parent = insufficient
	end

	local textLabel = insufficient:FindFirstChild("TextLabel")
	if not textLabel then return end

	textLabel.Text = kind == "Robux" and "INSUFFICIENT ROBUX" or "INSUFFICIENT Z$"

	local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	local tweenInfo2 = TweenInfo.new(0, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

	local tween = TweenService:Create(insufficient, tweenInfo2, { ImageTransparency = 0.5 })
	tween:Play()
	insufficient.ImageTransparency = 0.5

	local textLabelTween = TweenService:Create(textLabel, tweenInfo2, { TextTransparency = 0.2 })
	textLabelTween:Play()
	textLabel.TextTransparency = 0.2

	local insufficientTween = TweenService:Create(insufficient, tweenInfo, { ImageTransparency = 1 })
	insufficientTween:Play()

	local tween2 = TweenService:Create(textLabel, tweenInfo, { TextTransparency = 1 })
	tween2:Play()
end

function FusionShop.GetPlayerData()
	return playerData:get()
end

function FusionShop.Initialize(object, playerData2, data)
	loadModules()

	if not playerData2 then
		warn("FusionShop: No data provided to Initialize function")
		return nil
	end

	playerData:set(playerData2)

	if ShopData and ShopData.SetPlayerData then
		ShopData.SetPlayerData(playerData2)
	end

	if data then
		FusionShop.setupItemInfo = data.setupItemInfo
		FusionShop.openItemInfo = data.openItemInfo
		FusionShop.closeItemInfo = data.closeItemInfo
		FusionShop.setupItemInfoMessage = data.setupItemInfoMessage
		FusionShop.openInspect = data.openInspect
		FusionShop.setupItemPreview = data.setupItemPreview
		FusionShop.pressEffectAndClickEvent = data.pressEffectAndClickEvent

		FusionShop._oldShopFunctions = {
			createPrompt = data.createPrompt,
			promptMenu = data.promptMenu,
			showBoxProbability = data.showBoxProbability,
			hideBoxProbability = data.hideBoxProbability,
			mainMenu = data.mainMenu,
		}
	else
		warn("FusionShop: No uiReferences provided - item info and prompt functionality will not be available")
	end

	local success, result = pcall(function()
		CurrencyHandler.Init(playerData2, data)
	end)

	if not success then
		warn("FusionShop: Failed to initialize CurrencyHandler:", result)
		return nil
	end

	local menu = data and data.MainMenu
	if not menu then
		menu = PlayerGui:FindFirstChild("Menu")
		if not menu then
			warn("FusionShop: MainMenu ScreenGui not found")
			return nil
		end
	end

	local shopUI = FusionShop.CreateShopUI()
	shopUI.Parent = menu
	ButtonFeedback.BindTree(shopUI)

	if FusionShop._pendingFeaturedUpdate then
		local pendingFeaturedUpdate = FusionShop._pendingFeaturedUpdate
		FusionShop.UpdateFeatured(pendingFeaturedUpdate[1], pendingFeaturedUpdate[2], pendingFeaturedUpdate[3])
		FusionShop._pendingFeaturedUpdate = nil
	end

	if FusionShop._pendingFreeCratesUpdate then
		FusionShop.UpdateFreeCrates(FusionShop._pendingFreeCratesUpdate)
		FusionShop._pendingFreeCratesUpdate = nil
	end

	if object then
		object:AddSubMenu({
			Open = function() FusionShop.OpenShop() end,
			Close = function() FusionShop.CloseShop() end,
			IsOpen = function() return value3:get() end,
		})
	end

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		local updateZBucks = remotes:FindFirstChild("UpdateZBucks") or remotes:FindFirstChild("net")
		if updateZBucks then
			updateZBucks.OnClientEvent:Connect(function(kind, ...)
				if kind == "UpdateZBucks" then
					local zBucks = ...

					local playerData3 = playerData:get()
					if playerData3 then
						if not playerData3.Progression then
							playerData3.Progression = {}
						end
						playerData3.Progression.ZBucks = zBucks
						playerData:set(playerData3)

						if CurrencyHandler then
							CurrencyHandler.playerData = playerData3
							CurrencyHandler.UpdateCurrencyDisplay()
						end
					end
				end
			end)
		end
	end

	return shopUI
end

function FusionShop.IsPurchasePromptActive()
	return value7:get()
end

function FusionShop.ClearPurchaseLock()
	value7:set(false)
	v = nil
end

function FusionShop.OnPromptClosed()
	if value7:get() then
		FusionShop.ClearPurchaseLock()
	end
end

function FusionShop.OpenMarket(): boolean
	if _G.MenuDebounce == true or _G.PromptActive == true or _G.CrateOpening == true then
		return false
	end

	if resources:FindFirstChild("button") then
		resources.button:Play()
	end
	local oldShopFunctions = getOldShopFunctions()
	if oldShopFunctions and oldShopFunctions.mainMenu then
		oldShopFunctions.mainMenu:Close()
	end
	FusionShop.CloseShop(false, true)
	task.wait(0.1)

	local menu = PlayerGui:FindFirstChild("Menu")
	local uiElements = menu and menu:FindFirstChild("UIElements")
	local marketplace = uiElements and uiElements:FindFirstChild("Marketplace")
	if not marketplace then
		warn("FusionShop: Marketplace UI not found")
		return false
	end

	marketplace.Visible = true
	ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Marketplace"):FireServer("Subscribe")
	marketplace:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.3)
	return true
end

function FusionShop.OpenShop(section)
	loadModules()

	value3:set(true)
	if currentOpenCallback then
		currentOpenCallback()
	end

	local section2 = "Featured"
	if section and table.find(config.Sections, section) then
		section2 = section
	elseif section then
		warn("FusionShop: OpenShop requested non-rendered section, defaulting to Featured:", section)
	end

	value4:set(section2)
	sessionId = HttpService:GenerateGUID(false)
	fireShopFunnelStep(1, { -- inferred equivalent call
		Section = section2,
		Currency = "ZBucks",
		Rarity = "Unknown",
	})

	task.wait(0.2)
	FusionShop.ScrollToSection(section2)
end

function FusionShop.CloseShop(a, b)
	if value7:get() then
		FusionShop.ClearPurchaseLock()
	end

	value3:set(false)
	if currentCloseCallback then
		currentCloseCallback(a, b)
	end
end

function FusionShop.UpdatePlayerData(playerData2)
	playerData:set(playerData2)

	if ShopData and ShopData.SetPlayerData then
		ShopData.SetPlayerData(playerData2)
	end

	if CurrencyHandler then
		CurrencyHandler.playerData = playerData2
		CurrencyHandler.UpdateCurrencyDisplay()
	end
end

function FusionShop.SetSelectedSection(section)
	if table.find(config.Sections, section) then
		value4:set(section)
	end
end

function FusionShop.IsOpen()
	return value3:get()
end

function FusionShop.GetCurrencyHandler()
	loadModules()
	return CurrencyHandler
end

function FusionShop.GetShopData()
	loadModules()
	return ShopData
end

function FusionShop.PurchaseItem(player, kind: string, p, callback)
	loadModules()
	if CurrencyHandler then
		if kind == "ZBucks" or kind == CurrencyHandler.CURRENCY_TYPES.ZBUCKS then
			CurrencyHandler.PurchaseWithZBucks(player, p, callback)
		elseif kind == "Robux" or kind == CurrencyHandler.CURRENCY_TYPES.ROBUX then
			CurrencyHandler.PurchaseGamepass(player, p, callback)
		end
	else
		warn("FusionShop: CurrencyHandler not available")
		if callback then callback("CurrencyHandler not available") end
	end
end

function FusionShop.SetOpenCallback(openCallback)
	currentOpenCallback = openCallback
end

function FusionShop.SetCloseCallback(closeCallback)
	currentCloseCallback = closeCallback
end

function FusionShop.UpdateSelectedSectionFromScroll()
	local scrollingFrame = value:get()
	if not scrollingFrame then return end

	local y = scrollingFrame.CanvasPosition.Y
	local y2 = y + scrollingFrame.AbsoluteSize.Y / 2

	local section = config.Sections[1]
	local minValue = math.huge

	for _, frame in ipairs(scrollingFrame:GetChildren()) do
		if frame:IsA("Frame") and frame.Name:find("Section$") then
			local y3 = frame.AbsolutePosition.Y - scrollingFrame.AbsolutePosition.Y + frame.AbsoluteSize.Y / 2
			local difference = math.abs(y2 - y3)

			if difference < minValue then
				minValue = difference
				local nameSection = frame.Name:gsub("Section$", "")
				if table.find(config.Sections, nameSection) then
					section = nameSection
				end
			end
		end
	end

	if value4:get() ~= section then
		value4:set(section)
	end
end

function FusionShop.UpdateZBucks(zBucks)
	local playerData2 = playerData:get()
	if playerData2 then
		if not playerData2.Progression then
			playerData2.Progression = {}
		end
		playerData2.Progression.ZBucks = zBucks
		playerData:set(playerData2)

		if CurrencyHandler then
			CurrencyHandler.playerData = playerData2
			CurrencyHandler.UpdateCurrencyDisplay()
		end
	else
		playerData:set({
			Progression = { ZBucks = zBucks },
		})
	end
end

function FusionShop.GetOutfitsLeft()
	loadModules()
	if not ShopData then
		warn("FusionShop: ShopData not available for outfit calculation")
		return 0
	end

	local playerData = FusionShop.GetPlayerData()
	if playerData then
		ShopData.SetPlayerData(playerData)
	end

	local success, result = pcall(function()
		local lootCrateItems = ShopData.GetLootCrateItems()
		for _, lootCrateItem in ipairs(lootCrateItems) do
			if lootCrateItem.CrateId == "Outfit" and lootCrateItem.OutfitsLeft then
				return lootCrateItem.OutfitsLeft()
			end
		end
		return 0
	end)

	if success then
		return result
	end
	warn("FusionShop: Error calculating outfits left:", result)
	return 0
end

function FusionShop.UpdateFeatured(p, p2, p3)
	if ShopData and ShopData.UpdateFeaturedItems then
		ShopData.UpdateFeaturedItems(p, p2, p3)
	else
		FusionShop._pendingFeaturedUpdate = { p, p2, p3 }
	end

	if value4 and value4:get() == "Featured" then
		FusionShop.SetSelectedSection("Featured")
	end
end

function FusionShop.UpdateFreeCrates(pendingFreeCratesUpdate)
	value6:set(pendingFreeCratesUpdate)

	if ShopData and ShopData.UpdateFreeCrates then
		ShopData.UpdateFreeCrates(pendingFreeCratesUpdate)
	else
		FusionShop._pendingFreeCratesUpdate = pendingFreeCratesUpdate
	end

	local playerDataValue = playerData:get()
	if playerDataValue then
		playerDataValue.FreeCrates = pendingFreeCratesUpdate
		playerData:set(playerDataValue)
	end

	FusionShop._updateLootCrateUI(pendingFreeCratesUpdate)

	print("FusionShop: Updated free crates data:", pendingFreeCratesUpdate)
end

function FusionShop.UpdateInventory(inventory)
	print("DEBUG: FusionShop.UpdateInventory called with inventory size:", #inventory)

	local playerData2 = playerData:get()
	if playerData2 then
		playerData2.Inventory = inventory
		playerData:set(playerData2)
		print("DEBUG: Updated FusionShop player data")
	end

	if ShopData and ShopData.ClearCache then
		ShopData.ClearCache("LootCrates")
		print("DEBUG: Cleared LootCrates cache")
	end

	if ShopData and ShopData.SetPlayerData then
		ShopData.SetPlayerData(playerData2)
		print("DEBUG: Updated ShopData player data")
	end

	if value4 and value4:get() == "LootCrates" then
		FusionShop.SetSelectedSection("LootCrates")
		print("DEBUG: Refreshed LootCrates section view")
	end

	print("FusionShop: Updated inventory data and cleared loot crate cache for outfit count recalculation")
end

function FusionShop._updateLootCrateUI(freeCrateCounts)
	local instance = value:get()
	if not instance then
		print("FusionShop: No scroll frame found for UI update")
		return
	end

	loadModules()

	local function updateCrateElements(instance, value: number?)
		value = value or 0
		if value > 10 then return end

		for _, child in pairs(instance:GetChildren()) do
			if child.Name and string.match(child.Name, "LootCrateItem_(.+)") then
				local crateId = string.match(child.Name, "LootCrateItem_(.+)")
				local freeCrateCount = freeCrateCounts[crateId] or 0
				local isFree = freeCrateCount > 0
				local lootBox = ItemData and ItemData.LootBoxes and ItemData.LootBoxes[crateId]
				local v = {
					CrateId = crateId,
					Price = lootBox and lootBox.Price or 0,
					Currency = "ZBucks",
					IsFree = isFree,
					FreeCrateCount = freeCrateCount,
				}

				print("FusionShop: Found crate UI element:", crateId, "hasFree:", isFree, "count:", freeCrateCount)

				local crateName = child:FindFirstChild("CrateName")
				if crateName and crateName:IsA("TextLabel") and crateId == "Outfit" then
					local outfitsLeft = FusionShop.GetOutfitsLeft()
					local text = "OUTFIT CRATE [" .. outfitsLeft .. " LEFT]"
					crateName.Text = text
					print("FusionShop: Updated", crateId, "title to:", text)
				end

				local buttonContainer = child:FindFirstChild("ButtonContainer")
				if buttonContainer then
					local buyButton = buttonContainer:FindFirstChild("BuyButton")
					if buyButton then
						local buyClickArea = buyButton:FindFirstChild("BuyClickArea")
						if buyClickArea and buyClickArea:IsA("TextButton") then
							if isFree then
								buyClickArea.Text = "CLAIM"
								print("FusionShop: Updated", crateId, "button to CLAIM")
							else
								local text = ItemTemplates.FormatPrice(v, 1)
								buyClickArea.Text = text
								print("FusionShop: Updated", crateId, "button to", text)
							end
						end
					end

					local buy5xButton = buttonContainer:FindFirstChild("Buy5xButton")
					if buy5xButton then
						if crateId == "Outfit" then
							buy5xButton.Visible = false
						else
							buy5xButton.Visible = not isFree
						end
						print("FusionShop: Updated", crateId, "5x button visibility to", buy5xButton.Visible)
						if buy5xButton.Visible then
							local buy5xClickArea = buy5xButton:FindFirstChild("Buy5xClickArea")
							if buy5xClickArea and buy5xClickArea:IsA("TextButton") then
								buy5xClickArea.Text = string.format("BUY 5X\n%s", ItemTemplates.FormatPrice(v, 5))
							end
						end
					end
				end
			end

			updateCrateElements(child, value + 1)
		end
	end

	updateCrateElements(instance)
	print("FusionShop: Completed loot crate UI update")
end

return FusionShop