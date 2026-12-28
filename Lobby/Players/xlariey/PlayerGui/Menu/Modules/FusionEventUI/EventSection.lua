local EventSection = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)

local function fn(...)
	return scope:New(...)
end
local children = scope.Children
local onEvent = scope.OnEvent
local onChange = scope.OnChange
local out = scope.Out
local ref = scope.Ref
local function _(...)
	return scope:Value(...)
end
local observer = scope.Observer
local function _(p)
	return scope:Computed(p)
end
local forPairs = scope.ForPairs
local use = scope.use
local peek = scope.peek

local EventTemplates, UIStyles

local function isMobile() -- 8 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getMobileConfig()
	if isMobile() then -- inferred equivalent call
		return {
			SectionHeaderHeight = 50,
			EventTimerTextSize = 16,
		}
	end
	return { SectionHeaderHeight = 40, EventTimerTextSize = 24 }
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

local function loadModules() -- 6 equivalent calls inferred from this helper
	if not EventTemplates then
		EventTemplates = require("./EventTemplates")
	end
	if not UIStyles then
		UIStyles = require("./UIStyles")
	end
end

local function getSectionStyles()
	loadModules() -- inferred equivalent call
	return {
		Header = {
			HeaderColor = UIStyles.Colors.TextHeader,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.FrameFill,
			ItemsPerRow = 1,
			FlexibleLayout = true,
			ShowTitle = true,
			ShowDescription = true,
		},

		Shop = {
			HeaderColor = UIStyles.Colors.TextHeader,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ItemBorderGray,
			ItemsPerRow = if isMobile() then 1 else 2, -- inferred equivalent call
			ItemSize = isMobile() and UDim2.new(1, -20, 0, 250) or UDim2.new(0.48, -10, 0, 400), -- inferred equivalent call
			ShowPrices = true,
			ShowPurchaseButton = true,
		},

		LimitedBundles = {
			HeaderColor = UIStyles.Colors.TextHeader,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.GamepassBackground,
			BorderColor = UIStyles.Colors.RobuxPrice,
			ItemsPerRow = if isMobile() then 1 else 2, -- inferred equivalent call
			ItemSize = isMobile() and UDim2.new(1, -20, 0, 250) or UDim2.new(0.48, -10, 0, 220), -- inferred equivalent call
			ShowDescription = true,
		},

		Rewards = {
			HeaderColor = UIStyles.Colors.TextHeader,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.ItemCard,
			BorderColor = UIStyles.Colors.ItemBorderGray,
			ItemsPerRow = 1,
			ItemSize = UDim2.new(1, -20, 0, 120),
			ShowProgress = true,
			ShowRequirements = true,
			FlexibleLayout = true,
		},

		Content = {
			HeaderColor = UIStyles.Colors.TextHeader,
			HeaderBackground = UIStyles.Colors.HeaderBackground,
			BackgroundColor = UIStyles.Colors.FrameFill,
			ItemsPerRow = 1,
			FlexibleLayout = true,
		},
	}
end

function EventSection.CreateSectionHeader(props)
	loadModules() -- inferred equivalent call

	if not props.ShowHeader then
		return nil
	end

	getMobileSpacing()
	local content = getSectionStyles()[props.SectionType] or getSectionStyles().Content
	local mobileConfig = getMobileConfig()

	local headerHeight = props.HeaderHeight or mobileConfig.SectionHeaderHeight

	return fn("Frame")({
		Name = "SectionHeader",
		Size = UDim2.new(1, 0, 0, headerHeight),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,

		[children] = {
			fn("ImageLabel")({
				Name = "HeaderBackground",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = UIStyles.Images.FrameFill,
				ImageColor3 = content.HeaderBackground,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = UIStyles.SliceSettings.Frame.SliceCenter,
				ZIndex = UIStyles.ZIndex.Content,
			}),

			fn("TextLabel")({
				Name = "HeaderText",
				Size = UDim2.new(1, -20, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				BackgroundTransparency = 1,
				Text = props.Title or "Section",
				TextColor3 = content.HeaderColor,
				TextSize = if isMobile() then 20 else 24, -- inferred equivalent call
				Font = UIStyles.Fonts.Header,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = UIStyles.ZIndex.Content,
			}),

			props.HeaderContent and fn("Frame")({
				Name = "HeaderContentContainer",
				Size = UDim2.new(0, 200, 1, 0),
				Position = UDim2.new(1, -10, 0, 0),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				ZIndex = UIStyles.ZIndex.Content,

				[children] = { props.HeaderContent },
			}) or nil,
		},
	})
end

function EventSection.CreateSectionContent(props)
	loadModules() -- inferred equivalent call

	local content = getSectionStyles()[props.SectionType] or getSectionStyles().Content
	local mobileSpacing = getMobileSpacing()

	local itemsPerRow = content.ItemsPerRow or 1
	local itemSize = content.ItemSize or UDim2.new(1, -20, 0, 200)
	if isMobile() and itemsPerRow > 2 then -- inferred equivalent call
		itemsPerRow = 2
		itemSize = UDim2.new(0.48, -10, 0, itemSize.Y.Offset)
	end

	return fn("Frame")({
		Name = "SectionContent",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = (props.LayoutOrder or 1) + 1,
		ZIndex = UIStyles.ZIndex.Content,

		[children] = {
			fn("UIPadding")({
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 0),
				PaddingRight = UDim.new(0, 0),
			}),

			fn("UIListLayout")({
				Name = "ContentLayout",
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, mobileSpacing.Small),
			}),

			content.FlexibleLayout and props.Content or EventSection.CreateItemGrid(
				props,
				content,
				itemsPerRow,
				itemSize
			),
		},
	})
end

function EventSection.CreateItemGrid(data, content, _, cellSize)
	loadModules() -- inferred equivalent call

	local mobileSpacing = getMobileSpacing()
	local len = type(data.Items) == "table" and #data.Items or 0

	local itemGrid = fn("Frame")({
		Name = "ItemGrid",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,

		[children] = {
			fn("UIGridLayout")({
				Name = "GridLayout",
				CellSize = cellSize,
				CellPadding = UDim2.new(0, mobileSpacing.Large, 0, mobileSpacing.Large),
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = data.SectionType == "LimitedBundles"
					and len == 1
					and Enum.HorizontalAlignment.Left
					or Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}),
		},
	})

	if data.Items then
		for i, item in ipairs(data.Items) do
			local sectionItem = EventSection.CreateSectionItem(item, content, i)
			if sectionItem then
				sectionItem.Parent = itemGrid
			else
				warn("EventSection: Failed to create item for:", item.ItemId or item.Name or "Unknown item")
			end
		end
	end

	return itemGrid
end

function EventSection.CreateSectionItem(item, _, _)
	loadModules() -- inferred equivalent call

	local functions

	if item.Type == "Purchaseable" then
		functions = {
			OnClick = function(p)
				warn("EventSection: Item clicked:", p.Name, p.ItemId)
			end,

			OnHover = function(_) end,
		}
	end

	if item.Type == "Purchaseable" then
		return EventTemplates.CreatePurchaseableItem(item, functions)
	elseif item.Type == "LimitedBundle" then
		return EventTemplates.CreateLimitedBundleItem(item, functions)
	elseif item.Type == "Reward" then
		return EventTemplates.CreateRewardItem(item, functions)
	elseif item.Type == "Content" then
		return EventTemplates.CreateContentItem(item, functions)
	end

	return EventTemplates.CreateContentItem(item, functions)
end

function EventSection.CreateSection(props)
	loadModules() -- inferred equivalent call

	local mobileSpacing = getMobileSpacing()

	return fn("Frame")({
		Name = props.Name or "EventSection",
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,

		[children] = {
			fn("UIListLayout")({
				Name = "SectionLayout",
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, mobileSpacing.Small),
			}),

			props.ShowHeader and EventSection.CreateSectionHeader(props) or nil,

			EventSection.CreateSectionContent(props),
		},
	})
end

return EventSection