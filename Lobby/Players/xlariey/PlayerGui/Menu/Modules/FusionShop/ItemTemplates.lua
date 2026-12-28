local ItemTemplates = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)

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
local fn = rawget(Fusion, "peek")

local parent = script.Parent.Parent.Parent
local resources = parent:WaitForChild("Resources")

local function isMobile() -- 19 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getMobileTextSizes()
	if isMobile() then -- inferred equivalent call
		return {
			ItemTitle = 18,
			ItemDescription = 14,
			Price = 15,
			ButtonText = 16,
		}
	end
	return { ItemTitle = 22, ItemDescription = 16, Price = 18, ButtonText = 20 }
end

local items, UIStyles
local priceInRobuxesByProductId = {}
local function resolveStateValue(playerData)
	if playerData == nil then
		return nil
	end

	if fn then
		local success, result = pcall(function()
			return fn(playerData)
		end)
		if success then
			return result
		end
	end

	if type(playerData) == "table" and type(playerData.get) == "function" then
		local success, result = pcall(function()
			return playerData:get()
		end)
		if success then
			return result
		end
	end

	return playerData
end

local function loadModules()
	if not items then
		local success, result = pcall(function()
			return require(common:WaitForChild("ItemData"))
		end)
		if success then
			items = result
		else
			warn("ItemTemplates: Failed to load ItemData module:", result)
			items = { List = {}, RarityColors = { Stock = { Back = Color3.new(0.5, 0.5, 0.5) } } }
		end
	end
	if not UIStyles then
		UIStyles = require("./UIStyles")
	end
end

local function playButtonSound() -- 11 equivalent calls inferred from this helper
	if resources and resources:FindFirstChild("button") then
		resources.button:Play()
	end
end

local function createDescription(props)
	local itemData = props.ItemData
	local description = itemData.Description or ""
	local name = props.Name or "Description"
	local layoutOrder = props.LayoutOrder or 2
	local size = props.Size or UDim2.new(1, 0, 0, 70)
	local textSize = props.TextSize or getMobileTextSizes().ItemDescription

	return New("Frame")({
		Name = name .. "Container",
		LayoutOrder = layoutOrder,
		Size = size,
		BackgroundTransparency = 1,
		ZIndex = 8,

		[Children] = {
			New("TextLabel")({
				Name = name,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = description,
				TextColor3 = Color3.fromRGB(200, 200, 200),
				TextScaled = true,
				Font = Enum.Font.Gotham,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 8,

				[Children] = {
					New("UITextSizeConstraint")({ MaxTextSize = textSize }),
				},
			}),
		},
	})
end

local function getItems() -- 3 equivalent calls inferred from this helper
	loadModules()
	return items
end

function ItemTemplates.Create(key, p)
	local items = {
		StandardItem = ItemTemplates.CreateStandardItem,
		FeaturedItem = ItemTemplates.CreateFeaturedItem,
		GamepassItem = ItemTemplates.CreateGamepassItem,
		ZBucksItem = ItemTemplates.CreateZBucksItem,
		LootCrateItem = ItemTemplates.CreateLootCrateItem,
		ReviveItem = ItemTemplates.CreateReviveItem,
		BundleItem = ItemTemplates.CreateBundleItem,
	}

	return (items[key] or items.StandardItem)(p)
end

function ItemTemplates.CreateStandardItem(props)
	local itemData = props.ItemData
	local style = props.Style or {}
	if not props.IsHovered then Value(false) end
	local items = getItems() -- inferred equivalent call
	local stock = items.RarityColors[itemData.Rarity] or items.RarityColors.Stock
	loadModules()

	return New("Frame")({
		Name = "StandardItem_" .. itemData.ItemId,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = stock.Back,
		BackgroundTransparency = 0.05,
		ZIndex = 6,

		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 12) }),

			New("UIStroke")({
				Color = Computed(function()
					if itemData.Rarity and UIStyles.Colors.Rarity[itemData.Rarity] then
						return UIStyles.Colors.Rarity[itemData.Rarity]
					end
					return style.BorderColor or UIStyles.Colors.ItemBorderGray
				end),
				Thickness = 4,
				Transparency = 0.1,
			}),

			New("ViewportFrame")({
				Name = "ItemPreview",
				Size = UDim2.new(1, -20, 0.7, -10),
				Position = UDim2.new(0.5, 0, 0.35, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = UIStyles.Colors.ItemCard,
				BackgroundTransparency = 0.9,
				ZIndex = 7,

				[Children] = {
					New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
				},
			}),

			New("TextLabel")({
				Name = "ItemName",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0.7, 5),
				Size = UDim2.new(0.95, 0, 0.15, 0),
				BackgroundTransparency = 1,
				Text = string.upper(itemData.Name or "ITEM"),
				TextColor3 = Computed(function()
					if itemData.Rarity and UIStyles.Colors.Rarity[itemData.Rarity] then
						return UIStyles.Colors.Rarity[itemData.Rarity]
					end
					return UIStyles.Colors.TextPrimary
				end),
				TextScaled = true,
				Font = UIStyles.Fonts.Title,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}),

			ItemTemplates.CreatePurchaseButton(itemData, style, props),

			New("ImageLabel")({
				Name = "InsufficientFunds",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = UIStyles.Images.ButtonBack,
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				ImageTransparency = Computed(function(): number
					local canAffordItem = ItemTemplates.CanAffordItem(itemData, props.PlayerData)
					return if canAffordItem then 1 else 0.5
				end),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = UIStyles.SliceSettings.Button.SliceCenter,
				ZIndex = 9,

				[Children] = {
					New("TextLabel")({
						Name = "InsufficientText",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.new(0.8, 0, 0.3, 0),
						BackgroundTransparency = 1,
						Text = "INSUFFICIENT FUNDS!",
						TextColor3 = UIStyles.Colors.InsufficientFunds,
						TextScaled = true,
						Font = UIStyles.Fonts.Title,
						TextTransparency = Computed(function(): number
							local canAffordItem = ItemTemplates.CanAffordItem(itemData, props.PlayerData)
							return if canAffordItem then 1 else 0
						end),
						ZIndex = 10,
					}),
				},
			}),

			New("TextButton")({
				Name = "ClickDetector",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 15,

				[OnEvent("MouseButton1Click")] = function()
					if _G.MenuDebounce == true then
						return
					end

					if _G.CrateOpening == true then
						return
					end
					playButtonSound() -- inferred equivalent call
					if props.OnClick then
						props.OnClick()
					end
				end,
			}),
		},
	})
end

function ItemTemplates.CreateFeaturedItem(props)
	local itemData = props.ItemData

	local remainingTime = props.RemainingTime or itemData.RemainingTime

	local v = if remainingTime
		then (if type(remainingTime) == "number" then Value(remainingTime) else remainingTime)
		else Value(3600)

	if not props.IsHovered then Value(false) end
	local items = getItems() -- inferred equivalent call
	local stock = items.RarityColors[itemData.Rarity] or items.RarityColors.Stock

	local value = Value("01:00:00")
	local value2 = Value(false)

	Value(false)

	local value3 = Value()

	local function formatTime(seconds): string
		if seconds <= 0 then
			return "EXPIRED"
		end
		local hours = math.floor(seconds / 3600)
		local minutes = math.floor(seconds % 3600 / 60)
		return string.format("%02d:%02d:%02d", hours, minutes, seconds % 60)
	end

	local function updateTimer() -- 2 equivalent calls inferred from this helper
		local success, result = pcall(function()
			local seconds = v:get()
			value:set(formatTime(seconds))

			if seconds <= 600 and not value2:get() then
				value2:set(true)
			elseif seconds > 600 and value2:get() then
				value2:set(false)
			end
		end)
		if not success then
			warn("FusionShop: Timer update error:", result)
		end
	end

	local _thread = task.spawn(function()
		while v:get() > 0 do
			updateTimer() -- inferred equivalent call
			task.wait(1)
			local result = v:get()
			if result > 0 then
				v:set(math.max(result - 1, 0))
			end
		end

		value:set("EXPIRED")
	end)
	updateTimer() -- inferred equivalent call

	Observer(value3):onChange(function()
		local viewportFrame = value3:get()
		if viewportFrame then
			task.defer(function()
				local success, result = pcall(function()
					ItemTemplates.PopulateViewport(viewportFrame, itemData)
				end)
				if not success then
					warn("Failed to populate viewport for", itemData.Name, ":", result)
				end
			end)
		end
	end)

	return New("Frame")({
		Name = "FeaturedItem_" .. itemData.ItemId,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = stock.Back,
		BackgroundTransparency = 0.05,
		ZIndex = 6,

		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			New("UIStroke")({ Color = stock.Main, Thickness = 4, Transparency = 0.1 }),

			New("TextButton")({
				Name = "InfoArea",
				Size = UDim2.new(1, 0, 1, -50),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 10,
				Active = true,
				AutoButtonColor = false,
				[OnEvent("MouseEnter")] = function()
					if props.OnShowInfo then
						props.OnShowInfo(itemData)
					end
				end,
				[OnEvent("MouseLeave")] = function()
					if props.OnHideInfo then
						props.OnHideInfo()
					end
				end,
			}),

			New("TextButton")({
				Name = "FrameClickArea",
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 10,
				Active = true,
				AutoButtonColor = false,
				[OnEvent("MouseButton1Click")] = function()
					if _G.MenuDebounce == true then
						return
					end

					if _G.CrateOpening == true then
						return
					end
					playButtonSound() -- inferred equivalent call
					if props.OnClick then
						props.OnClick(itemData)
					end
				end,
			}),

			New("Frame")({
				Name = "TimerDisplay",
				Size = UDim2.new(0, 120, 0, 30),
				Position = UDim2.new(1, -130, 0, 10),
				BackgroundColor3 = Computed(function()
					return value2:get() and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(40, 40, 50)
				end),
				ZIndex = 15,
				[Children] = {
					New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
					New("UIStroke")({
						Color = Computed(function()
							return value2:get() and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(100, 100, 110)
						end),
						Thickness = 2,
					}),
					New("TextLabel")({
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = Computed(function()
							return value:get()
						end),
						TextColor3 = Computed(function()
							return value2:get() and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
						end),
						TextScaled = true,
						Font = Enum.Font.GothamBold,
						ZIndex = 15,
					}),
				},
			}),

			New("TextLabel")({
				Name = "ItemName",
				Size = UDim2.new(1, -20, 0, 40),
				Position = UDim2.new(0, 10, 0, 10),
				BackgroundTransparency = 1,
				Text = itemData.Name,
				TextColor3 = stock.Main,
				TextSize = getMobileTextSizes().ItemTitle,
				Font = Enum.Font.GothamBold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 15,
			}),

			New("ViewportFrame")({
				Name = "Viewport",
				Size = UDim2.new(1, -20, 1, -140),
				Position = UDim2.new(0, 10, 0, 60),
				BackgroundColor3 = Color3.fromRGB(15, 15, 20),
				BackgroundTransparency = 1,
				ZIndex = 10,
				[Ref] = value3,
				[Children] = {
					New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
				},
			}),

			New("Frame")({
				Name = "BottomInfo",
				Size = UDim2.new(1, -20, 0, 40),
				Position = UDim2.new(0, 10, 1, -50),
				BackgroundTransparency = 1,
				ZIndex = 10,
				Active = true,
				[Children] = {
					New("Frame")({
						Name = "ButtonContainer",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						ZIndex = 11,
						Active = true,
						[Children] = {
							ItemTemplates.CreatePurchaseButton(itemData, {
								Size = UDim2.new(1, 0, 1, 0),
								ZIndex = 12,
								ButtonColor = UIStyles.Colors.ZBucksGreen,
								Active = true,
							}, {
								OnClick = function()
									if props.OnClick then
										props.OnClick(itemData)
									end
								end,
								PlayerData = props.PlayerData,

								OnHover = function(flag)
									if flag and props.OnShowInfo then
										props.OnShowInfo(itemData)
									end
									if not flag and props.OnHideInfo then
										props.OnHideInfo()
									end
								end,
							}),
						},
					}),
				},
			}),
		},
	})
end

function ItemTemplates.CreateGamepassItem(props)
	local itemData = props.ItemData
	local isHovered = props.IsHovered or Value(false)

	return New("Frame")({
		Name = "GamepassItem_" .. itemData.ProductId,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(40, 40, 50),
		BackgroundTransparency = 0.1,
		ZIndex = 6,

		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 10) }),

			New("UIStroke")({
				Color = Computed(function()
					return isHovered:get() and Color3.fromRGB(144, 47, 255) or Color3.fromRGB(80, 80, 90)
				end),
				Thickness = 2,
				Transparency = 0.3,
			}),

			New("Frame")({
				Name = "LeftSection",
				Size = UDim2.new(0.4, -5, 1, -10),
				Position = UDim2.new(0, 5, 0, 5),
				BackgroundTransparency = 1,
				ZIndex = 7,

				[Children] = {
					New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),

					New("ImageLabel")({
						Name = "GamepassIcon",
						LayoutOrder = 1,
						Size = UDim2.new(0.9, 0, 0, 150),
						BackgroundTransparency = 1,
						Image = itemData.ImageId and "rbxassetid://" .. itemData.ImageId or "",
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 8,

						[Children] = {
							New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
						},
					}),
				},
			}),

			New("Frame")({
				Name = "RightSection",
				Size = UDim2.new(0.6, -5, 1, -10),
				Position = UDim2.new(0.4, 0, 0, 5),
				BackgroundTransparency = 1,
				ZIndex = 7,

				[Children] = {
					New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, if isMobile() then 8 else 15), -- inferred equivalent call
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),

					New("UIPadding")({
						PaddingTop = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
					}),

					New("TextLabel")({
						Name = "GamepassName",
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 35),
						BackgroundTransparency = 1,
						Text = itemData.Name,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = getMobileTextSizes().ItemTitle,
						Font = Enum.Font.GothamBold,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						ZIndex = 8,
					}),

					createDescription({
						ItemData = itemData,
						Name = "GamepassDescription",
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 70),
						TextSize = getMobileTextSizes().ItemDescription,
					}),

					ItemTemplates.CreatePurchaseButton(itemData, {
						LayoutOrder = 3,
						Size = UDim2.new(0.6, 0, 0, 28),
						ButtonColor = require("./UIStyles").Colors.ZBucksGreen,
					}, props),
				},
			}),

			New("TextButton")({
				Name = "ClickDetector",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 15,

				[OnEvent("MouseButton1Click")] = function()
					if _G.CrateOpening == true then
						return
					end
					playButtonSound() -- inferred equivalent call
					if props.OnClick then
						props.OnClick()
					end
				end,
			}),
		},
	})
end

function ItemTemplates.CreateZBucksItem(props)
	local itemData = props.ItemData
	if not props.IsHovered then Value(false) end

	local yOffset = if isMobile() then 714 else 476 -- inferred equivalent call

	local images = {
		Tier1 = "rbxassetid://4936288857",
		[1] = "rbxassetid://4936288857",

		Tier2 = "rbxassetid://4936350857",
		[2] = "rbxassetid://4936350857",

		Tier3 = "rbxassetid://4936401476",
		[3] = "rbxassetid://4936401476",

		Tier4 = "rbxassetid://4936600166",
		[4] = "rbxassetid://4936600166",

		Tier5 = "rbxassetid://4936666860",
		[5] = "rbxassetid://4936666860",
	}

	local image = images[itemData.Tier] or images[itemData.ProductId] or images.Tier1

	local zBucksAmount = itemData.ZBucksAmount or 0
	local bonusPercent = itemData.BonusPercent or 0
	local rounded = math.floor(zBucksAmount * (bonusPercent / 100))
	local sum = zBucksAmount + rounded

	local isTier1 = itemData.Tier == "Tier1" or itemData.Tier == 1 or itemData.ProductId == 1 or bonusPercent == 0

	return New("Frame")({
		Name = "ZBucksItem_" .. itemData.ProductId,
		Size = UDim2.new(1, 0, 0, yOffset),
		BackgroundColor3 = Color3.fromRGB(40, 50, 40),
		BackgroundTransparency = 0.1,
		ZIndex = 6,

		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 10) }),

			New("UIStroke")({
				Color = Color3.fromRGB(80, 90, 80),
				Thickness = 2,
				Transparency = 0.3,
			}),

			New("TextLabel")({
				Name = "TotalZBucksAmount",
				Size = UDim2.new(1, -16, 0, if isMobile() then 28 else 32), -- inferred equivalent call
				Position = UDim2.new(0, 8, 0, if isMobile() then 15 else 20), -- inferred equivalent call
				BackgroundTransparency = 1,
				Text = ItemTemplates.FormatNumber(sum) .. " Z$",
				TextColor3 = Color3.fromRGB(0, 255, 127),
				TextSize = getMobileTextSizes().ItemTitle,
				Font = Enum.Font.GothamBold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}),

			New("ImageLabel")({
				Name = "TierImage",
				Size = UDim2.new(0, if isMobile() then 64 else 80, 0, if isMobile() then 64 else 80), -- inferred equivalent call
				Position = UDim2.new(0.5, 0, 0, if isMobile() then 60 else 70), -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Image = image,
				ZIndex = 8,
			}),

			not isTier1 and New("TextLabel")({
				Name = "OriginalAmount",
				Size = UDim2.new(1, -16, 0, if isMobile() then 16 else 18), -- inferred equivalent call
				Position = UDim2.new(0, 8, 0, if isMobile() then 120 else 155), -- inferred equivalent call
				BackgroundTransparency = 1,
				Text = ItemTemplates.FormatNumber(zBucksAmount) .. " Z$",
				TextColor3 = Color3.fromRGB(200, 200, 200),
				TextSize = getMobileTextSizes().ItemDescription,
				Font = Enum.Font.Gotham,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}) or nil,

			bonusPercent > 0 and rounded > 0 and New("TextLabel")({
				Name = "BonusAmount",
				Size = UDim2.new(1, -16, 0, if isMobile() then 16 else 18), -- inferred equivalent call
				Position = UDim2.new(
					0,
					8,
					0,
					if isMobile() then (if not isTier1 then 135 else 120) elseif not isTier1 then 170 else 155 -- inferred equivalent call
				),
				BackgroundTransparency = 1,

				Text = "+" .. ItemTemplates.FormatNumber(rounded) .. " Z$ BONUS!",
				TextColor3 = Color3.fromRGB(255, 215, 0),
				TextSize = getMobileTextSizes().ItemDescription,
				Font = Enum.Font.GothamBold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 9,
			}) or nil,

			ItemTemplates.CreatePurchaseButton(itemData, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -10),
				Size = UDim2.new(0.8, 0, 0, if isMobile() then 28 else 32), -- inferred equivalent call
				ButtonColor = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksGreen
					or Color3.fromRGB(113, 194, 118),
			}, props),

			New("TextButton")({
				Name = "FrameClickArea",
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 10,
				Active = true,
				AutoButtonColor = false,
				[OnEvent("MouseButton1Click")] = function()
					if _G.MenuDebounce == true then
						return
					end

					if _G.CrateOpening == true then
						return
					end
					playButtonSound() -- inferred equivalent call

					if props.OnClick then
						props.OnClick(itemData)
					end
				end,
			}),
		},
	})
end

function ItemTemplates.CreateLootCrateItem(data)
	local itemData = data.ItemData
	loadModules()

	local main
	if itemData.Tier and items and items.RarityColors then
		local rarityColor = items.RarityColors[itemData.Tier]
		if rarityColor then
			main = rarityColor.Main
		end
	end

	if not data.IsHovered then Value(false) end
	local images = {
		Cyberpunk = "rbxassetid://85173607578751",
		Arcade = "rbxassetid://74786715491271",
		Primary = "rbxassetid://72839976474351",
		MythicalPrimary = "rbxassetid://79087028007940",
		Secondary = "rbxassetid://80110776180934",
		MythicalSecondary = "rbxassetid://81696562116264",
		Melee = "rbxassetid://112880363964063",
		MythicalMelee = "rbxassetid://94501769745526",
		Outfit = "rbxassetid://132639764670163",
	}
	local image = images[itemData.CrateId] or "rbxassetid://72839976474351"
	local v = itemData.Tier and itemData.Tier ~= "Outfit"
	local isLimited = itemData.IsLimited == true
	local value = Value("")
	local value2 = Value(0)

	local function getRemainingTime(): number -- 4 equivalent calls inferred from this helper
		if not itemData.EndTimestamp then
			return 0
		end

		return math.max(math.ceil(itemData.EndTimestamp - workspace:GetServerTimeNow()), 0)
	end

	local function formatLootCrateTime(remainingTime): string
		if remainingTime <= 0 then
			return "EXPIRED"
		end

		local days = math.floor(remainingTime / 86400)
		local hours = math.floor(remainingTime % 86400 / 3600)
		local minutes = math.floor(remainingTime % 3600 / 60)

		if days > 0 then
			return string.format("%dd %02dh %02dm", days, hours, minutes)
		elseif hours > 0 then
			return string.format("%02dh %02dm", hours, minutes)
		elseif minutes > 0 then
			return string.format("%02dm %02ds", minutes, remainingTime % 60)
		end

		return string.format("%02ds", remainingTime)
	end

	if itemData.EndTimestamp then
		local remainingTime = getRemainingTime() -- inferred equivalent call
		value2:set(remainingTime)
		value:set(formatLootCrateTime(remainingTime))

		task.spawn(function()
			while true do
				local remainingTime = getRemainingTime() -- inferred equivalent call
				value2:set(remainingTime)
				value:set(formatLootCrateTime(remainingTime))

				if remainingTime <= 0 then
					break
				end

				task.wait(1)
			end
		end)
	end

	local isArcade = itemData.CrateId == "Arcade" or itemData.CrateId == "Cyberpunk"
	local value3 = Value()

	if isArcade then
		task.spawn(function()
			local rotation = 0
			local flag = false
			while true do
				task.wait(1 / 60)
				if itemData.EndTimestamp and value2:get() <= 0 then
					break
				end
				local result = value3:get()
				if result then
					if not result.Parent then
						break
					end
					flag = true
					rotation = (rotation + 1.5) % 360
					result.Rotation = rotation
				elseif flag then
					break
				end
			end
		end)
	end

	return New("Frame")({
		Name = "LootCrateItem_" .. itemData.CrateId,
		Size = UDim2.new(1, 0, 1.28, 0),
		Visible = Computed(function()
			return not itemData.EndTimestamp or value2:get() > 0
		end),
		BackgroundColor3 = isArcade and Color3.fromRGB(120, 60, 180) or Color3.fromRGB(35, 35, 35),
		BackgroundTransparency = 0.05,
		ZIndex = 6,
		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 12) }),

			isArcade and New("UIGradient")({
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(128, 0, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 128)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(128, 0, 255)),
				}),
				Rotation = 45,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.18),
					NumberSequenceKeypoint.new(1, 0),
				}),
				[Ref] = value3,
			}) or nil,

			isArcade and ItemTemplates.AnimatedOutline({
				cornerRadius = UDim.new(0, 12),
				thickness = 4,
				color = Color3.fromRGB(180, 80, 255),
				gradientColors = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 80, 255)),
				}),
				speed = 1.5,
				zIndex = 10,
			}) or New("UIStroke")({
				Color = Color3.fromRGB(100, 100, 100),
				Thickness = 2,
				Transparency = 0.3,
			}),

			New("TextLabel")({
				Name = "CrateName",
				Size = UDim2.new(1, -10, 0, 50),
				Position = UDim2.new(0, 5, 0, if isMobile() then 8 else 16), -- inferred equivalent call
				BackgroundTransparency = 1,
				Text = string.upper(itemData.Name or itemData.CrateId .. " LOOTBOX"),
				TextColor3 = itemData.IsDisabled and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(255, 255, 0),
				TextSize = getMobileTextSizes().ItemTitle,
				Font = Enum.Font.SourceSansBold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}),
			v and New("TextLabel")({
				Name = "CrateTier",
				Size = UDim2.new(1, -10, 0, 24),
				Position = UDim2.new(0, 5, 0, if isMobile() then 44 else 54), -- inferred equivalent call
				BackgroundTransparency = 1,
				Text = isLimited and "LIMITED" or string.upper(itemData.Tier),
				TextColor3 = isLimited and Color3.fromRGB(255, 215, 0) or main or Color3.fromRGB(220, 220, 220),
				TextSize = getMobileTextSizes().ItemDescription,
				Font = Enum.Font.SourceSansSemibold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}) or nil,
			itemData.EndTimestamp and New("TextLabel")({
				Name = "CrateTimer",
				Size = UDim2.new(0.8, 0, 0, 20),
				Position = UDim2.new(0.5, 0, 0, if isMobile() then 4 else 4), -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Text = Computed(function()
					return value:get()
				end),
				TextColor3 = Computed(function()
					return value2:get() > 0 and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(255, 100, 100)
				end),
				TextSize = 14,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 9,
			}) or nil,

			New("ImageLabel")({
				Name = "CrateIcon",
				Size = UDim2.new(0.8, 0, 0.45, 0),
				Position = UDim2.new(0.5, 0, if isMobile() then 0.4 else 0.44, 0), -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 7,
			}),

			New("Frame")({
				Name = "ButtonContainer",
				Size = UDim2.new(1, -10, 0, 110),
				Position = UDim2.new(0.5, 0, if isMobile() then 0.64 else 0.68, 0), -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				ZIndex = 8,
				[Children] = {
					New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 16),
					}),

					New("ImageLabel")({
						Name = "BuyButton",
						LayoutOrder = 1,
						Size = UDim2.new(0.9, 0, 0, 32),
						BackgroundTransparency = 1,
						Image = "rbxassetid://2851926732",
						ImageColor3 = itemData.IsDisabled and Color3.fromRGB(80, 80, 80)
							or Color3.fromRGB(113, 194, 118),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(10, 10, 10, 10),
						ZIndex = 9,
						[Children] = {
							New("ImageLabel")({
								Name = "Fill",
								Size = UDim2.new(1, -4, 1, -4),
								Position = UDim2.new(0.5, 0, 0.5, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundTransparency = 1,
								Image = "rbxassetid://2851928361",
								ImageColor3 = Color3.fromRGB(49, 49, 49),
								ScaleType = Enum.ScaleType.Slice,
								SliceCenter = Rect.new(7, 7, 7, 7),
								ZIndex = 8,
							}),
							New("TextButton")({
								Name = "BuyClickArea",
								Size = UDim2.new(1, 0, 1, 0),
								BackgroundTransparency = 1,
								Text = ItemTemplates.FormatButtonText(itemData),
								TextColor3 = itemData.IsDisabled and Color3.fromRGB(150, 150, 150)
									or Color3.fromRGB(255, 255, 255),
								TextScaled = false,
								TextSize = getMobileTextSizes().ButtonText,
								Font = Enum.Font.SourceSansBold,
								ZIndex = 10,
								Active = not itemData.IsDisabled,
								[OnEvent("MouseButton1Click")] = function()
									if _G.MenuDebounce == true then
										return
									end

									if _G.CrateOpening == true then
										return
									end

									if itemData.IsDisabled then
										print("FusionShop: Blocked click on disabled outfit crate")
										return
									end
									if itemData.EndTimestamp and getRemainingTime() <= 0 then -- inferred equivalent call
										return
									end
									playButtonSound() -- inferred equivalent call

									if data.OnBuy then
										data.OnBuy(itemData, 1)
									end
								end,
							}),
						},
					}),

					New("ImageLabel")({
						Name = "Buy5xButton",
						LayoutOrder = 2,
						Size = UDim2.new(0.9, 0, 0, 32),
						BackgroundTransparency = 1,
						Image = "rbxassetid://2851926732",
						ImageColor3 = Color3.fromRGB(255, 150, 0),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(10, 10, 10, 10),
						ZIndex = 9,
						Visible = not itemData.IsFree and itemData.CrateId ~= "Outfit",
						[Children] = {
							New("ImageLabel")({
								Name = "Fill",
								Size = UDim2.new(1, -4, 1, -4),
								Position = UDim2.new(0.5, 0, 0.5, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundTransparency = 1,
								Image = "rbxassetid://2851928361",
								ImageColor3 = Color3.fromRGB(49, 49, 49),
								ScaleType = Enum.ScaleType.Slice,
								SliceCenter = Rect.new(7, 7, 7, 7),
								ZIndex = 8,
							}),
							New("TextButton")({
								Name = "Buy5xClickArea",
								Size = UDim2.new(1, 0, 1, 0),
								BackgroundTransparency = 1,
								Text = string.format("BUY 5X\n%s", ItemTemplates.FormatPrice(itemData, 5)),
								TextColor3 = Color3.fromRGB(255, 255, 255),
								TextScaled = true,
								TextWrapped = true,
								TextYAlignment = Enum.TextYAlignment.Center,
								Font = Enum.Font.SourceSansBold,
								ZIndex = 10,
								[OnEvent("MouseButton1Click")] = function()
									if _G.MenuDebounce == true then
										return
									end

									if _G.CrateOpening == true then
										return
									end
									if itemData.EndTimestamp and getRemainingTime() <= 0 then -- inferred equivalent call
										return
									end
									playButtonSound() -- inferred equivalent call
									if data.OnBuy then
										data.OnBuy(itemData, 5)
									end
								end,
							}),
						},
					}),
				},
			}),

			New("Frame")({
				Name = "InspectButton",
				Size = UDim2.new(0, 32, 0, 32),
				Position = UDim2.new(1, -8, 0, 8),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(40, 40, 40),
				BackgroundTransparency = 0.2,
				ZIndex = 11,

				[Children] = {
					New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					New("UIStroke")({
						Color = Color3.fromRGB(100, 100, 100),
						Thickness = 1,
						Transparency = 0.3,
					}),

					New("ImageLabel")({
						Name = "MagnifyIcon",
						Size = UDim2.new(0, 18, 0, 18),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://73669796463597",
						ImageColor3 = Color3.fromRGB(200, 200, 200),
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 12,
					}),

					New("TextButton")({
						Name = "InspectClickArea",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = "",
						ZIndex = 13,

						[OnEvent("MouseButton1Click")] = function()
							if _G.MenuDebounce == true then
								return
							end

							if _G.CrateOpening == true then
								return
							end
							playButtonSound() -- inferred equivalent call
							if data.OnInspect then
								data.OnInspect(itemData)
							end
						end,
					}),
				},
			}),

			New("TextButton")({
				Name = "ClickDetector",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 1,

				[OnEvent("MouseButton1Click")] = function() end,
			}),
		},
	})
end

function ItemTemplates.CreatePurchaseButton(itemData, props, p)
	loadModules()

	local function getButtonText()
		if itemData.IsAvailable == false and itemData.Currency ~= "Robux" then
			return "EXPIRED"
		end

		if itemData.Currency == "Robux" then
			local price = itemData.Price or itemData.RobuxPrice or ItemTemplates.GetRobuxPrice(itemData) or "???"
			if type(price) == "string" then
				local match = price:match("(%d+)")
				return match or price
			elseif type(price) == "number" then
				return tostring(price)
			end
			return tostring(price)
		end

		return ItemTemplates.FormatPrice(itemData)
	end

	local buttonText = getButtonText()
	local canAffordItem = ItemTemplates.CanAffordItem(itemData, p.PlayerData)

	return New("ImageLabel")({
		Name = "PurchaseButton",
		LayoutOrder = props.LayoutOrder or nil,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		Position = props.Position or UDim2.new(0.5, 0, 0.95, 0),
		Size = props.Size or UDim2.new(0.9, 0, 0, 40),
		BackgroundTransparency = 1,
		Image = UIStyles.Images.ButtonBack,
		ImageColor3 = Computed(function()
			if props.ButtonColor then
				return props.ButtonColor
			end

			if itemData.IsAvailable == false then
				if itemData.Currency == "Robux" then
					return UIStyles.Colors.RobuxPrice
				end
				return Color3.fromRGB(100, 100, 100)
			end

			if not canAffordItem then
				return UIStyles.Colors.InsufficientFunds
			elseif itemData.Currency == "Robux" then
				return UIStyles.Colors.RobuxPrice
			end
			return UIStyles.Colors.ZBucksGreen
		end),

		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = UIStyles.SliceSettings.Button.SliceCenter,
		ZIndex = 8,

		[Children] = {
			New("ImageLabel")({
				Name = "ButtonFill",
				Size = UDim2.new(1, -4, 1, -4),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = UIStyles.Images.ButtonFill,
				ImageColor3 = UIStyles.Colors.ButtonFill,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = UIStyles.SliceSettings.Fill.SliceCenter,
				ZIndex = 7,
			}),

			New("Frame")({
				Name = "ContentContainer",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 9,

				[Children] = {
					itemData.Currency == "Robux" and New("Frame")({
						Name = "RobuxGroup",
						Size = UDim2.new(0, 0, 1, 0),
						Position = UDim2.new(0.5, 0, 0, 0),
						AnchorPoint = Vector2.new(0.5, 0),
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.X,
						ZIndex = 9,

						[Children] = {
							New("UIListLayout")({
								SortOrder = Enum.SortOrder.LayoutOrder,
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								Padding = UDim.new(0, 5),
							}),

							New("TextLabel")({
								Name = "PriceText",
								Size = UDim2.new(0, 0, 1, 0),
								AutomaticSize = Enum.AutomaticSize.X,
								BackgroundTransparency = 1,
								Text = buttonText,
								TextColor3 = Color3.fromRGB(255, 255, 255),
								TextScaled = true,
								Font = UIStyles.Fonts.Button,
								TextXAlignment = Enum.TextXAlignment.Center,
								LayoutOrder = 1,
								ZIndex = 10,
							}),

							New("ImageLabel")({
								Name = "RobuxIcon",
								Size = UDim2.new(0, 20, 0, 20),
								BackgroundTransparency = 1,
								Image = "rbxasset://textures/ui/common/robux_small.png",
								LayoutOrder = 2,
								ZIndex = 10,
							}),
						},
					}) or New("TextLabel")({
						Name = "PriceText",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = buttonText,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						Font = UIStyles.Fonts.Button,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 10,
					}),
				},
			}),

			New("TextButton")({
				Name = "ClickArea",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 11,

				[OnEvent("MouseButton1Click")] = function()
					if _G.CrateOpening == true then
						return
					end
					playButtonSound() -- inferred equivalent call

					if itemData.IsAvailable == false then
						warn(
							"ItemTemplates: Attempted to purchase expired item:",
							itemData.Name,
							"ProductId:",
							itemData.ProductId
						)
						return
					end

					if not canAffordItem and itemData.Currency ~= "Robux" then
						local parentModule = require(script.Parent)
						if parentModule.ShowInsufficientFunds then
							local parent = script.Parent
							parentModule.ShowInsufficientFunds(parent, itemData.Currency or "ZBucks")
						end

						if
							(itemData.Currency == "ZBucks" or not itemData.Currency)
							and parentModule.ScrollToSection
						then
							parentModule.ScrollToSection("ZBucks")
						end

						return
					end

					if p.OnClick then
						p.OnClick(itemData)
					end
				end,

				[OnChange("Parent")] = function(p)
					if p and p.Parent then
						local parentModule = require(script.Parent)
						if parentModule.pressEffectAndClickEvent then
							task.defer(function()
								parentModule.pressEffectAndClickEvent(p)
							end)
						end
					end
				end,

				[OnEvent("MouseEnter")] = function() end,

				[OnEvent("MouseLeave")] = function() end,
			}),
		},
	})
end

function ItemTemplates.FormatPrice(itemData, value: number?)
	loadModules()

	value = value or 1

	if itemData.IsFree then
		if itemData.FreeCrateCount and itemData.FreeCrateCount > 0 then
			return "FREE (" .. itemData.FreeCrateCount .. ")"
		end
		return "FREE"
	end

	if value == 1 and itemData.PriceText then
		return itemData.PriceText
	end

	local price = itemData.Price

	if type(price) == "string" then
		if value == 1 then
			return price
		end
		local text = price:gsub("[^%d%.]", "")
		price = tonumber(text)
	end

	if
		(not price or price == 0)
		and itemData.CrateId
		and items
		and items.LootBoxes
		and items.LootBoxes[itemData.CrateId]
	then
		price = items.LootBoxes[itemData.CrateId].Price
	end

	local product = (price or 0) * value

	local currency = itemData.Currency or "ZBucks"
	if currency == "Robux" then
		return ItemTemplates.FormatNumber(product) .. " Robux"
	end
	return ItemTemplates.FormatNumber(product) .. " Z$"
end

function ItemTemplates.FormatButtonText(itemData, value: number?)
	value = value or 1

	if itemData.CrateId then
		return ItemTemplates.FormatPrice(itemData, value)
	end

	if itemData.ButtonText then
		return itemData.ButtonText
	elseif itemData.IsFree then
		return "CLAIM"
	end

	return ItemTemplates.FormatPrice(itemData, value)
end

function ItemTemplates.FormatNumber(value: number)
	if value >= 1_000_000 then
		return string.format("%.1fM", value / 1_000_000)
	elseif value >= 1000 then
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
		return formatNumber(value)
	end
	return tostring(value)
end

function ItemTemplates.GetRobuxPrice(itemData)
	if not itemData or not itemData.ProductId then
		return nil
	end

	if priceInRobuxesByProductId[itemData.ProductId] then
		return priceInRobuxesByProductId[itemData.ProductId]
	end

	local infoType = Enum.InfoType.GamePass
	if itemData.IsDeveloperProduct or itemData.ProductType == "DeveloperProduct" then
		infoType = Enum.InfoType.Product
	end

	local success, productInfo = pcall(
		MarketplaceService.GetProductInfo,
		MarketplaceService,
		itemData.ProductId,
		infoType
	)
	if success and productInfo and productInfo.PriceInRobux then
		priceInRobuxesByProductId[itemData.ProductId] = productInfo.PriceInRobux
		return productInfo.PriceInRobux
	end

	return nil
end

function ItemTemplates.GetCurrencyColor(key)
	loadModules()
	local dict = {
		ZBucks = UIStyles.Colors.ZBucksGreen,
		Robux = UIStyles.Colors.RobuxPrice,
		Free = UIStyles.Colors.BonusText,
	}
	return dict[key] or UIStyles.Colors.TextPrimary
end

function ItemTemplates.CanAffordItem(itemData, playerData): boolean
	local stateValue = resolveStateValue(playerData)
	if type(stateValue) ~= "table" then
		return false
	end

	if itemData.Currency == "ZBucks" then
		local zBucks = 0
		if stateValue.Progression and stateValue.Progression.ZBucks then
			zBucks = stateValue.Progression.ZBucks
		elseif stateValue.ZBucks then
			zBucks = stateValue.ZBucks
		end
		return zBucks >= (itemData.Price or 0)
	elseif itemData.Currency == "Robux" then
		return true
	elseif itemData.IsFree then
		return true
	end

	return false
end

function ItemTemplates.CreatePressEffect(button, callback)
	local mouseButton1DownConnection = button.MouseButton1Down:Connect(function()
		ButtonFeedback.Ripple(button)
	end)

	local mouseButton1ClickConnection = button.MouseButton1Click:Connect(function()
		playButtonSound() -- inferred equivalent call
		if callback then
			callback()
		end
	end)

	return function()
		mouseButton1DownConnection:Disconnect()
		mouseButton1ClickConnection:Disconnect()
	end
end

function ItemTemplates.PopulateViewport(viewportFrame, itemData)
	if not viewportFrame:IsA("ViewportFrame") then
		warn(
			"ItemTemplates: PopulateViewport called with non-ViewportFrame object:",
			viewportFrame.ClassName,
			"Name:",
			viewportFrame.Name
		)
		return
	end

	viewportFrame:ClearAllChildren()

	local parentModule = require(script.Parent)
	if parentModule.setupItemPreview and itemData.ItemId then
		local success, result = pcall(function()
			return parentModule.setupItemPreview(itemData.ItemId, viewportFrame)
		end)

		if success then return end

		warn("ItemTemplates: Failed to use setupItemPreview for", itemData.ItemId, ":", result)
	else
		warn("ItemTemplates: setupItemPreview not available, using fallback")
	end
	ItemTemplates.PopulateViewportFallback(viewportFrame, itemData)
end

function ItemTemplates.PopulateViewportFallback(parent, itemData)
	local items = getItems() -- inferred equivalent call
	if not items or not items.List then
		warn("ItemTemplates: Items.List not available for viewport population")
		return
	end

	local item = items.List[itemData.ItemId]
	if not item then
		warn("ItemTemplates: Item not found in Items.List:", itemData.ItemId)
		return
	end

	local camera = Instance.new("Camera")
	camera.FieldOfView = 70
	parent.CurrentCamera = camera

	local model
	local v

	local success, result = pcall(function()
		local WepConfig = require(common.WepConfig)

		if tonumber(itemData.ItemId) < 4000 then
			model = WepConfig:StreamViewmodel(item.Name):expect():Clone()

			for _, child in pairs(model:GetChildren()) do
				if
					child.Name ~= "KeyParts"
					and child.Name ~= "Weapon"
					and child.Name ~= "Attachments"
					and child.Name ~= "GlobalParts"
					and child.Name ~= "Animations"
				then
					child:Destroy()
				end
			end
			for _, child in pairs(model.KeyParts:GetChildren()) do
				if child.Name == "Mag2" then
					child:Destroy()
				end
			end
			model.PrimaryPart = model.KeyParts.ViewCenter
			v = model:WaitForChild("KeyParts"):WaitForChild("ViewCenter")
		else
			local outfits = ReplicatedStorage.common.SharedResources.Outfits
			model = outfits[item.Name]:Clone()
			v = model:WaitForChild("HumanoidRootPart")
		end
	end)

	if not success then
		warn("ItemTemplates: Failed to load model for", itemData.ItemId, ":", result)

		model = Instance.new("Model")
		model.Name = itemData.ItemId

		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.3, 1.5, 0.3)
		handle.BrickColor = BrickColor.new("Dark stone grey")
		handle.Material = Enum.Material.Metal
		handle.Anchored = true
		handle.Parent = model

		v = handle
		model.PrimaryPart = handle
	end

	if not model then
		warn("ItemTemplates: No model created for", itemData.ItemId)
		return
	end

	model.Parent = parent

	if v then
		local cframe = CFrame.new(1.5, 0.5, 1.5)
		camera.CFrame = v.CFrame:ToWorldSpace(cframe):ToWorldSpace(CFrame.Angles(0, math.rad(20), 0))
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, v.Position)
	else
		camera.CFrame = CFrame.lookAt(Vector3.new(3.2, 2, 3.2), Vector3.zero)
	end
end

function ItemTemplates.CreateReviveItem(props)
	local itemData = props.ItemData
	if not props.IsHovered then Value(false) end

	return New("ImageLabel")({
		Name = "ReviveItem_" .. (itemData.ProductId or itemData.ItemId),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = "rbxassetid://2851926146",
		ImageColor3 = Color3.fromRGB(216, 255, 241),
		ImageTransparency = 0.5,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(14, 14, 14, 14),
		ZIndex = 6,

		[Children] = {
			New("UIGradient")({
				Rotation = 50,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.81),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}),

			New("ImageLabel")({
				Name = "ReviveIcon",
				Size = UDim2.new(0.7, 0, 0.7, 0),
				Position = UDim2.new(0.85, 0, 0.85, 0),
				AnchorPoint = Vector2.new(1, 1),
				BackgroundTransparency = 1,
				Image = "rbxassetid://6946637852",
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ZIndex = 8,
			}),

			New("TextLabel")({
				Name = "ReviveTitle",
				Size = UDim2.new(1, -10, 0, 30),
				Position = UDim2.new(0, 5, 0, 10),
				BackgroundTransparency = 1,
				Text = "Revive Yourself!",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 18,
				Font = Enum.Font.GothamBold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 8,
			}),

			New("TextLabel")({
				Name = "ReviveCount",
				Size = UDim2.new(1, -10, 0, 25),
				Position = UDim2.new(0, 5, 0, 45),
				BackgroundTransparency = 1,
				Text = string.format(
					"+%d Revive%s",
					itemData.ReviveCount or 1,
					(itemData.ReviveCount or 1) > 1 and "s" or ""
				),
				TextColor3 = Color3.fromRGB(0, 255, 127),
				TextSize = 16,
				Font = Enum.Font.GothamSemibold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 8,
			}),

			ItemTemplates.CreatePurchaseButton(itemData, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0.95, 0),
				Size = UDim2.new(0.8, 0, 0, 35),
				ButtonColor = require("./UIStyles").Colors.ZBucksGreen,
			}, props),

			New("TextButton")({
				Name = "ClickDetector",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 15,
				[OnEvent("MouseButton1Click")] = function()
					if _G.CrateOpening == true then
						return
					end
					playButtonSound() -- inferred equivalent call
					if props.OnClick then
						props.OnClick()
					end
				end,
			}),
		},
	})
end

function ItemTemplates.CreateBundleItem(props)
	local itemData = props.ItemData
	local isHovered = props.IsHovered or Value(false)

	local isFadeSet = itemData.Special == "FadeSet"
	local isAnimatedOutline = itemData.Special == "AnimatedOutline"
	local isPurpleGradient = itemData.Special == "PurpleGradient"
	local v = isFadeSet or isAnimatedOutline or isPurpleGradient
	local value = Value()

	local value2 = Value("00:00:00")
	local value3

	local frame

	if itemData.RemainingTime then
		value3 = Value(itemData.RemainingTime)

		local function formatBundleTime(remainingTime): string
			if not remainingTime or remainingTime <= 0 then
				return ""
			end
			local days = math.floor(remainingTime / 86400)
			local hours = math.floor(remainingTime % 86400 / 3600)
			local minutes = math.floor(remainingTime % 3600 / 60)
			if days > 0 then
				return string.format("%dd %02dh %02dm", days, hours, minutes)
			elseif hours > 0 then
				return string.format("%02dh %02dm", hours, minutes)
			end
			return string.format("%02dm", minutes)
		end

		local _thread = task.spawn(function()
			while true do
				local remainingTime = itemData.EndTimestamp
					and math.max(math.ceil(itemData.EndTimestamp - workspace:GetServerTimeNow()), 0)
					or value3:get()
				value3:set(remainingTime)
				itemData.RemainingTime = remainingTime
				itemData.IsAvailable = remainingTime > 0
				if remainingTime <= 0 then
					break
				end

				value2:set(formatBundleTime(remainingTime))
				task.wait(1)
				if not itemData.EndTimestamp then
					value3:set(math.max(remainingTime - 1, 0))
				end
			end

			itemData.IsAvailable = false
			if frame and frame.Parent then
				frame:Destroy()
			end
		end)

		value2:set(formatBundleTime(itemData.RemainingTime))
	end

	if v then
		local _RunService = game:GetService("RunService")
		task.spawn(function()
			local rotation = 0
			local flag = false
			while true do
				task.wait(1 / 60)
				local result = value:get()
				if result then
					if not result.Parent then
						break
					end
					flag = true
					rotation = (rotation + 1.5) % 360
					result.Rotation = rotation
				elseif flag then
					break
				end
			end
		end)
	end

	local list = {
		New("UICorner")({ CornerRadius = UDim.new(0, 10) }),

		v and ItemTemplates.AnimatedOutline({
			cornerRadius = UDim.new(0, 10),
			thickness = 4,
			color = isAnimatedOutline and Color3.fromRGB(144, 47, 255) or Color3.fromRGB(180, 80, 255),
			gradientColors = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(
					1,
					isAnimatedOutline and Color3.fromRGB(144, 47, 255) or Color3.fromRGB(180, 80, 255)
				),
			}),
			speed = 1.5,
			zIndex = 10,
		}) or not v and New("UIStroke")({
			Color = Computed(function()
				return isHovered:get() and Color3.fromRGB(144, 47, 255) or Color3.fromRGB(80, 80, 90)
			end),
			Thickness = 2,
			Transparency = 0.3,
		}) or nil,

		New("Frame")({
			Name = "LeftSection",
			Size = UDim2.new(0.4, -5, 1, -10),
			Position = UDim2.new(0, 5, 0, 5),
			BackgroundTransparency = 1,
			ZIndex = 7,
			[Children] = {
				New("UIListLayout")({
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 10),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),

				New("ImageLabel")({
					Name = "BundleIcon",
					LayoutOrder = 1,
					Size = UDim2.new(0.9, 0, 0, 150),
					BackgroundTransparency = 1,
					Image = itemData.ImageId and "rbxassetid://" .. itemData.ImageId or "",
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 8,
					[Children] = {
						New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
					},
				}),
			},
		}),

		New("Frame")({
			Name = "RightSection",
			Size = UDim2.new(0.6, -5, 1, -10),
			Position = UDim2.new(0.4, 0, 0, 5),
			BackgroundTransparency = 1,
			ZIndex = 7,
			[Children] = {
				New("UIListLayout")({
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, if isMobile() then 8 else 15), -- inferred equivalent call
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),

				New("UIPadding")({
					PaddingTop = UDim.new(0, 10),
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
				}),

				New("TextLabel")({
					Name = "BundleName",
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 35),
					BackgroundTransparency = 1,
					Text = itemData.Name,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 18,
					Font = Enum.Font.GothamBold,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 8,
				}),

				createDescription({
					ItemData = itemData,
					Name = "BundleDescription",
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 70),
					TextSize = 16,
				}),

				itemData.RemainingTime and New("TextLabel")({
					Name = "TimerText",
					LayoutOrder = 2.5,
					Size = UDim2.new(1, 0, 0, 25),
					BackgroundTransparency = 1,
					Text = Computed(function()
						return value2:get()
					end),
					TextColor3 = Computed(function()
						return (value3 and value3:get() or 0) > 0 and Color3.fromRGB(255, 215, 0)
							or Color3.fromRGB(255, 100, 100)
					end),
					TextSize = 14,
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 12,
				}) or nil,

				ItemTemplates.CreatePurchaseButton(itemData, {
					LayoutOrder = 3,
					Size = UDim2.new(0.6, 0, 0, 28),
					ButtonColor = require("./UIStyles").Colors.ZBucksGreen,
				}, props),
			},
		}),

		New("TextButton")({
			Name = "ClickDetector",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 15,

			[OnEvent("MouseButton1Click")] = function()
				if _G.CrateOpening == true then
					return
				end
				playButtonSound() -- inferred equivalent call

				if itemData.IsAvailable == false then
					warn(
						"ItemTemplates: Attempted to purchase expired bundle:",
						itemData.Name,
						"ProductId:",
						itemData.ProductId
					)
					return
				end

				if props.OnClick then
					props.OnClick()
				end
			end,
		}),
	}

	if isFadeSet or isPurpleGradient then
		local uiStroke = New("UIStroke")({
			Color = Color3.fromRGB(128, 0, 255),
			Thickness = 4,
			Transparency = 0.3,
		})
		local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		local tween = TweenService:Create(uiStroke, tweenInfo, {
			Transparency = 0.8,
			Thickness = 6,
		})
		local uiGradient = New("UIGradient")({
			Rotation = 45,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(128, 0, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 128)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(128, 0, 255)),
			}),
		})
		table.insert(list, uiStroke)
		table.insert(list, uiGradient)
		spawn(function()
			tween:Play()
		end)
	end

	frame = New("Frame")({
		Name = "BundleItem_" .. (itemData.ProductId or itemData.Name),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(40, 40, 50),
		BackgroundTransparency = if itemData.IsAvailable == false then 0.5 else 0.1,
		ZIndex = 6,
		[Children] = list,
	})
	return frame
end

function ItemTemplates.AnimatedOutline(options)
	local _RunService = game:GetService("RunService")

	local value = Value()
	local speed = options.speed or 1.5

	task.spawn(function()
		local rotation = 0
		local flag = false
		while true do
			task.wait(1 / 60)
			local result = value:get()
			if result then
				if not result.Parent then
					break
				end
				flag = true
				rotation = (rotation + speed) % 360
				result.Rotation = rotation
			elseif flag then
				break
			end
		end
	end)

	return New("Frame")({
		Name = options.name or "AnimatedOutline",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		ZIndex = options.zIndex or 10,
		[Children] = {
			New("UICorner")({ CornerRadius = options.cornerRadius or UDim.new(0, 12) }),
			New("UIStroke")({
				Color = options.color or Color3.fromRGB(180, 80, 255),
				Thickness = options.thickness or 4,
				Transparency = options.transparency or 0.1,
				[Children] = {
					New("UIGradient")({
						Color = options.gradientColors or ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 80, 255)),
						}),
						Transparency = options.gradientTransparency or NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.3, 1),
							NumberSequenceKeypoint.new(0.45, 0),
							NumberSequenceKeypoint.new(0.55, 0),
							NumberSequenceKeypoint.new(0.7, 1),
							NumberSequenceKeypoint.new(1, 1),
						}),
						Rotation = 0,
						[Ref] = value,
					}),
				},
			}),
		},
	})
end

function ItemTemplates.FormatTime(seconds): string
	if not seconds or seconds <= 0 then
		return "EXPIRED"
	end
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	return string.format("%02d:%02d:%02d", hours, minutes, seconds % 60)
end

return ItemTemplates