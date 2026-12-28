local ShopSection = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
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

local ItemTemplates, UIStyles

local function isMobile() -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getMobileSpacing()
	if isMobile() then -- inferred equivalent call
		return {
			Small = 8,
			Medium = 5,
			Large = 12,
		}
	end
	return { Small = 10, Medium = 15, Large = 20 }
end

local function loadModules() -- 5 equivalent calls inferred from this helper
	if not ItemTemplates then
		ItemTemplates = require("./ItemTemplates")
	end
	if not UIStyles then
		UIStyles = require("./UIStyles")
	end
end

local function getSectionStyles()
	loadModules() -- inferred equivalent call
	return {
		Featured = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.Rarity.Unique,
			ItemsPerRow = 2,
			ItemSize = UDim2.new(0.48, -10, 0, 400),
			ShowTimer = false,
			MaxItems = 4,
			BorderThickness = 4,
		},

		Weapons = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ItemBorderGray,
			ItemsPerRow = 4,
			ItemSize = UDim2.new(0.23, -8, 0, 360),
			ShowRarity = true,
		},

		Outfits = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ItemBorderGray,
			ItemsPerRow = 3,
			ItemSize = UDim2.new(0.31, -7, 0, 400),
			ShowRarity = true,
		},

		Melee = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ItemBorderGray,
			ItemsPerRow = 4,
			ItemSize = UDim2.new(0.23, -8, 0, 160),
			ShowRarity = true,
		},

		Gamepasses = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.GamepassBackground,
			BorderColor = UIStyles.Colors.RobuxPrice,
			ItemsPerRow = 2,
			ItemSize = UDim2.new(0.48, -5, 0, 220),
			ShowDescription = true,
		},

		ZBucks = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ZBucksGreen,
			ItemsPerRow = 3,
			ItemSize = UDim2.new(0.31, -7, 0, 238),
			ShowBonus = true,
		},

		LootCrates = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ItemBorderGray,
			ItemsPerRow = 4,
			ItemSize = UDim2.new(0.235, -8, 0, 300),
			ShowProbability = true,
			HasMultipleButtons = true,
		},

		Revives = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.RobuxPrice,
			ItemsPerRow = 2,
			ItemSize = UDim2.new(0.48, -5, 0, 220),
			ShowDescription = true,
		},

		Bundles = {
			HeaderColor = UIStyles.Colors.SectionTitle,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.GamepassBackground,
			BorderColor = UIStyles.Colors.RobuxPrice,
			ItemsPerRow = 2,
			ItemSize = UDim2.new(0.48, -5, 0, 220),
			ShowDescription = true,
		},
	}
end

local function isMobile2() -- 3 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getMobileSectionStyles()
	loadModules() -- inferred equivalent call
	if isMobile2() then -- inferred equivalent call
		return {
			Featured = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.Rarity.Unique,
				ItemsPerRow = 1,
				ItemSize = UDim2.new(1, -20, 0, 250),
				ShowTimer = false,
				MaxItems = 4,
				BorderThickness = 4,
			},

			Weapons = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.ItemBorderGray,
				ItemsPerRow = 2,
				ItemSize = UDim2.new(0.48, -10, 0, 280),
				ShowRarity = true,
			},

			Outfits = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.ItemBorderGray,
				ItemsPerRow = 2,
				ItemSize = UDim2.new(0.48, -10, 0, 300),
				ShowRarity = true,
			},

			Melee = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.ItemBorderGray,
				ItemsPerRow = 2,
				ItemSize = UDim2.new(0.48, -10, 0, 140),
				ShowRarity = true,
			},

			Gamepasses = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.GamepassBackground,
				BorderColor = UIStyles.Colors.RobuxPrice,
				ItemsPerRow = 1,
				ItemSize = UDim2.new(1, -20, 0, 180),
				ShowDescription = true,
			},

			ZBucks = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.ZBucksGreen,
				ItemsPerRow = 2,
				ItemSize = UDim2.new(0.48, -10, 0, 200),
				ShowBonus = true,
			},

			LootCrates = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.ItemBorderGray,
				ItemsPerRow = 2,
				ItemSize = UDim2.new(0.48, -10, 0, 250),
				ShowProbability = true,
				HasMultipleButtons = true,
			},

			Revives = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.ItemCard,
				BorderColor = UIStyles.Colors.RobuxPrice,
				ItemsPerRow = 1,
				ItemSize = UDim2.new(1, -20, 0, 180),
				ShowDescription = true,
			},

			Bundles = {
				HeaderColor = UIStyles.Colors.SectionTitle,
				HeaderBackground = UIStyles.Colors.HeaderBackground,
				BackgroundColor = UIStyles.Colors.GamepassBackground,
				BorderColor = UIStyles.Colors.RobuxPrice,
				ItemsPerRow = 1,
				ItemSize = UDim2.new(1, -20, 0, 180),
				ShowDescription = true,
			},
		}
	end

	return getSectionStyles()
end

function ShopSection.Create(data, guiObject)
	local name = data.Name
	local mobileSectionStyles = getMobileSectionStyles()
	local weapons = mobileSectionStyles[name] or mobileSectionStyles.Weapons
	local layoutOrder = guiObject and guiObject.LayoutOrder or 1

	return New("Frame")({
		Name = name .. "Section",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ZIndex = 4,

		[Children] = {
			New("Frame")({
				Name = "SectionContent",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ZIndex = 5,

				[Children] = {
					New("UIPadding")({
						PaddingTop = UDim.new(0, getMobileSpacing().Medium),
						PaddingBottom = UDim.new(0, getMobileSpacing().Medium),
						PaddingLeft = UDim.new(0, getMobileSpacing().Medium),
						PaddingRight = UDim.new(0, getMobileSpacing().Medium),
					}),

					New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, UIStyles.Spacing.Medium),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
					}),

					ShopSection.CreateSectionHeader(data, weapons),

					name == "Revives" and ShopSection.CreateReviveCountDisplay(guiObject) or nil,

					ShopSection.CreateItemsContainer(data, weapons, guiObject),
				},
			}),
		},
	})
end

function ShopSection.CreateSectionHeader(data, weapons)
	loadModules() -- inferred equivalent call
	local textLabels = {
		New("TextLabel")({
			Name = "SectionTitle",
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			Text = string.upper(data.DisplayName or data.Name),
			TextColor3 = weapons.HeaderColor,
			TextSize = UIStyles.FontSizes.Large or 28,
			Font = UIStyles.Fonts.Header,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
			LayoutOrder = 1,
		}),
	}

	if weapons.ShowTimer and data.Timer then
		table.insert(textLabels, New("TextLabel")({
			Name = "Timer",
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Text = Computed(function()
				return data.Timer:get() or "00:00:00"
			end),
			TextColor3 = weapons.HeaderColor,
			TextSize = UIStyles.FontSizes.Medium,
			Font = UIStyles.Fonts.Header,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 5,
		}))
	end

	return New("ImageLabel")({
		Name = "SectionHeader",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Image = UIStyles.Images.FrameBack,
		ImageColor3 = weapons.HeaderBackground,
		ImageTransparency = UIStyles.Transparency.Light,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = UIStyles.SliceSettings.Frame.SliceCenter,
		ZIndex = 5,

		[Children] = {
			New("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),

			unpack(textLabels),
		},
	})
end

function ShopSection.CreateItemsContainer(data, weapons, guiObject)
	return New("Frame")({
		Name = "ItemsContainer",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,

		[Children] = {
			New("UIGridLayout")({
				CellSize = weapons.ItemSize,
				CellPadding = Computed(function(): UDim2
					if isMobile2() then -- inferred equivalent call
						if weapons.ItemsPerRow == 1 then
							return UDim2.new(0, 0, 0, 20)
						end
						return UDim2.new(0, 14, 0, 20)
					end

					if weapons.ItemsPerRow == 5 then
						return UDim2.new(0, 8, 0, 16)
					elseif weapons.ItemsPerRow == 2 then
						return UDim2.new(0, 20, 0, 20)
					end
					return UDim2.new(0, 16, 0, 16)
				end),

				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			ForPairs(data.Items, function(p, itemData)
				return p, ShopSection.CreateItemFrame(itemData, weapons, guiObject)
			end, function(_, scope)
				scope:Destroy()
			end),
		},
	})
end

function ShopSection.CreateItemFrame(itemData, style, data)
	local isHovered = Value(false)
	local templateType = ShopSection.GetTemplateType(itemData)
	loadModules() -- inferred equivalent call

	return ItemTemplates.Create(templateType, {
		ItemData = itemData,
		Style = style,
		IsHovered = isHovered,
		RemainingTime = itemData.RemainingTime,

		OnClick = function()
			if data and data.OnItemClick then
				data.OnItemClick(itemData)
			end
		end,

		OnHover = function(p)
			isHovered:set(p)
			if data and data.OnItemHover then
				data.OnItemHover(itemData, p)
			end
		end,

		OnShowInfo = function(p)
			if data and data.OnShowInfo then
				data.OnShowInfo(p)
			end
		end,

		OnHideInfo = function()
			if data and data.OnHideInfo then
				data.OnHideInfo()
			end
		end,

		OnBuy = function(a, b)
			if data and data.OnLootBoxBuy then
				data.OnLootBoxBuy(a, b)
			end
		end,

		OnInspect = function(value)
			if data and data.OnLootBoxInspect then
				data.OnLootBoxInspect(value)
			end
		end,

		PlayerData = data and data.PlayerData,
	})
end

function ShopSection.GetTemplateType(itemData): string
	if itemData.Type == "Featured" then
		return "FeaturedItem"
	elseif itemData.Type == "Gamepass" then
		return "GamepassItem"
	elseif itemData.Type == "ZBucks" then
		return "ZBucksItem"
	elseif itemData.Type == "LootCrate" then
		return "LootCrateItem"
	elseif itemData.Type == "Revive" then
		return "ReviveItem"
	elseif itemData.Type == "Bundle" then
		return "BundleItem"
	end
	return "StandardItem"
end

function ShopSection.CreateSubsection(text, p, style, data)
	return New("Frame")({
		Name = text .. "Subsection",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,

		[Children] = {
			New("UIListLayout")({
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10),
			}),

			New("TextLabel")({
				Name = "SubsectionTitle",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundTransparency = 1,
				Text = text,
				TextColor3 = Color3.fromRGB(180, 180, 180),
				TextSize = 18,
				Font = Enum.Font.GothamSemibold,
				ZIndex = 6,
			}),

			New("Frame")({
				Name = "SubsectionItems",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ZIndex = 6,

				[Children] = {
					New("UIGridLayout")({
						CellSize = style.ItemSize,
						CellPadding = Computed(function(): UDim2
							if isMobile2() then -- inferred equivalent call
								if style.ItemsPerRow == 5 then
									return UDim2.new(0, 14, 0, 20)
								end
								return UDim2.new(0, 14, 0, 20)
							end

							if style.ItemsPerRow == 5 then
								return UDim2.new(0, 8, 0, 16)
							end
							return UDim2.new(0, 16, 0, 16)
						end),

						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					ForPairs(p, function(p, itemData)
						return p, ShopSection.CreateItemFrame(itemData, style, data)
					end, function(_, scope)
						scope:Destroy()
					end),
				},
			}),
		},
	})
end

function ShopSection.CreateReviveCountDisplay(guiObject)
	loadModules() -- inferred equivalent call

	local function fn()
		if guiObject and guiObject.PlayerData then
			local playerData = guiObject.PlayerData:get()

			if playerData and playerData.SelfRevives then
				return playerData.SelfRevives
			elseif playerData and playerData.Revives then
				return playerData.Revives
			elseif playerData and playerData.CurrentRevives then
				return playerData.CurrentRevives
			elseif playerData and playerData.Stats and playerData.Stats.Revives then
				return playerData.Stats.Revives
			elseif playerData and playerData.Game and playerData.Game.Revives then
				return playerData.Game.Revives
			end
		end
		return 0
	end

	return New("Frame")({
		Name = "ReviveCountDisplay",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = Color3.fromRGB(40, 50, 40),
		BackgroundTransparency = 0.3,
		ZIndex = 6,

		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 8) }),

			New("UIStroke")({
				Color = Color3.fromRGB(0, 255, 127),
				Thickness = 2,
				Transparency = 0.5,
			}),

			New("TextLabel")({
				Name = "ReviveCountLabel",
				Size = UDim2.new(1, -20, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				BackgroundTransparency = 1,
				Text = Computed(function(): string
					local result = fn()
					if result == 1 then
						return "You have 1 revive remaining"
					end
					return string.format("You have %d revives remaining", result)
				end),

				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 18,
				Font = Enum.Font.GothamSemibold,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 7,
			}),
		},
	})
end

return ShopSection