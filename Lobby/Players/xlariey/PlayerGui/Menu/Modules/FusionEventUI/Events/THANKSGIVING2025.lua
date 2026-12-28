local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)
local function fn(...)
	return scope:New(...)
end
local children = scope.Children

local EventSection = require("../EventSection")
local EventTemplates = require("../EventTemplates")
local UIStyles = require("../UIStyles")
local EventData = require(ReplicatedStorage.common:WaitForChild("ZS_Shared"):WaitForChild("EventData"))
local LimitedBundles = require(
	ReplicatedStorage.common:WaitForChild("ZS_Shared"):WaitForChild("Data"):WaitForChild("LimitedBundles")
)

local THANKSGIVING2025 = {}

local function getEventConfig() -- 2 equivalent calls inferred from this helper
	return EventData.GetEvent("THANKSGIVING2025")
end

local function buildHeaderSection(eventConfig)
	return EventSection.CreateSection({
		Name = "EventHeader",
		SectionType = "Header",
		LayoutOrder = 1,
		ShowHeader = true,
		Title = eventConfig.Title or "THANKSGIVING2025",
		HeaderContent = eventConfig.EndTimestamp
			and eventConfig.EndTimestamp > 0
			and EventTemplates.CreateCountdownTimer({ EndTimestamp = eventConfig.EndTimestamp })
			or nil,
		Content = fn("Frame")({
			Name = "HeaderContent",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,

			[children] = {
				fn("UIListLayout")({
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = UDim.new(0, 20),
				}),

				EventTemplates.CreateThumbnailItem({
					Name = "EventThumbnail",
					Image = eventConfig.ThumbnailImage or "rbxassetid://0",
				}, 1),

				EventTemplates.CreateContentItem({
					Name = "EventOverview",
					Title = "Event Overview",
					Text = eventConfig.Description or "",
					Height = 200,
					TextHeight = 160,
					ShowBackground = true,
				}, 2),
			},
		}),
	})
end

local function buildLimitedBundlesSection()
	local eventEntries = LimitedBundles.GetEventEntries("THANKSGIVING2025")
	if #eventEntries == 0 then
		return nil
	end

	return EventSection.CreateSection({
		Name = "LimitedBundles",
		SectionType = "LimitedBundles",
		LayoutOrder = 2,
		ShowHeader = true,
		Title = "Limited Bundles",
		Items = eventEntries,
	})
end

local function buildShopSection(eventConfig)
	local purchaseableItems = eventConfig.PurchaseableItems or {}
	if #purchaseableItems == 0 then
		return nil
	end

	return EventSection.CreateSection({
		Name = "EventShop",
		SectionType = "Shop",
		LayoutOrder = 3,
		ShowHeader = true,
		Title = "Featured",
		Items = purchaseableItems,
	})
end

local function buildRewardSection(eventConfig)
	local rewardItems = eventConfig.RewardItems or eventConfig.Rewards or {}
	if #rewardItems == 0 then
		return nil
	end

	return EventSection.CreateSection({
		Name = "EventRewards",
		SectionType = "Rewards",
		LayoutOrder = 4,
		ShowHeader = true,
		Title = "Challenge Rewards",
		Items = rewardItems,
	})
end

function THANKSGIVING2025.CreateContent()
	local eventConfig = getEventConfig() -- inferred equivalent call
	if not eventConfig then
		return fn("TextLabel")({
			Name = "MissingEventConfig",
			Size = UDim2.new(1, 0, 0, 120),
			BackgroundTransparency = 1,
			Text = "Event configuration missing for THANKSGIVING2025",
			TextColor3 = Color3.fromRGB(255, 100, 100),
			TextSize = 20,
			Font = Enum.Font.SourceSansBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
	end

	return fn("Frame")({
		Name = "Thanksgiving2025Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,

		[children] = {
			fn("UIListLayout")({
				Name = "EventLayout",
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 20),
			}),

			buildHeaderSection(eventConfig),
			buildLimitedBundlesSection(),
			buildShopSection(eventConfig),
			buildRewardSection(eventConfig),
		},
	})
end

function THANKSGIVING2025.GetEventInfo()
	local eventConfig = getEventConfig() -- inferred equivalent call
	if not eventConfig then
		return nil
	end

	return {
		Name = eventConfig.Title or "THANKSGIVING2025",
		Description = eventConfig.Description,
		IsActive = false,
	}
end

return THANKSGIVING2025