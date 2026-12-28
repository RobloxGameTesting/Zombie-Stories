local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require("../../Theme")
local RewardsData = require(ReplicatedStorage.common.ZS_Shared.Data.RewardsData)
local CandyGlyph = require("./CandyGlyph")

local v
if RunService:IsClient() then
	local success, SkillTreeData = pcall(require, ReplicatedStorage.common.skillTree.SkillTreeData)
	if success then
		v = SkillTreeData
	end
end

local function getZBucksImage(amount, rewardsData) -- 1 equivalent call inferred from this helper
	if rewardsData.Tier3.Amount <= amount then
		return rewardsData.Tier3
	elseif rewardsData.Tier2.Amount <= amount then
		return rewardsData.Tier2
	end
	return rewardsData.Tier1
end

return function(instance)
	local scope = instance.scope:innerScope()

	local result = scope:ForPairs(instance.Rewards, function(_, scope, key, value)
		local rewardsData = RewardsData[key]
		if not rewardsData then
			return nil
		end
		local layoutOrder = rewardsData.LayoutOrder

		if key == "ZBucks" then
			rewardsData = getZBucksImage(value.Amount, rewardsData) -- inferred equivalent call
		end

		if value.Type then
			rewardsData = rewardsData[value.Type]
		end

		local image = rewardsData.Image
		local text = rewardsData.Text or ""
		local textRotation = rewardsData.TextRotation or 0
		local textOffset = rewardsData.TextOffset or 0

		local textLabel
		if key == "SP" and v and v.AtSPCap then
			textLabel = scope:New("TextLabel")({
				Name = "SPCapX",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Font = Theme.Menu.Fonts.Header,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				Text = "X",
				TextColor3 = Theme.Colors.CloseButton,
				TextSize = 34,
				Visible = v.AtSPCap,
				ZIndex = Theme.ZIndex.Modal,

				[scope.Children] = {
					scope:New("UIStroke")({
						Thickness = Theme.Stroke.Medium,
						Color = Theme.Menu.HeaderStroke,
					}),
				},
			})
		end

		return key, scope:New("Frame")({
			Name = "Reward_" .. key,
			Size = UDim2.new(0.33, 0, 0.85, 0),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			[scope.Children] = {
				if image == nil and rewardsData.Glyph == "Candy"
					then CandyGlyph({ scope = scope })
					else scope:New("ImageLabel")({
						Image = image,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ScaleType = Enum.ScaleType.Fit,
					}),
				textLabel,
				scope:New("TextLabel")({
					Text = text,
					TextColor3 = Theme.Menu.Text,
					BackgroundTransparency = 1,
					Font = Theme.Menu.Fonts.Header,
					TextSize = 14,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, 0, 0.4 + textOffset, 0),
					Size = UDim2.new(1, 0, 0.4, 0),
					ZIndex = Theme.ZIndex.Overlay,
					Rotation = textRotation,
					[scope.Children] = {
						scope:New("UIStroke")({
							Thickness = Theme.Stroke.Medium,
							Color = Theme.Menu.HeaderStroke,
						}),
					},
				}),
				scope:New("TextLabel")({
					Text = "+" .. value.Amount,
					TextColor3 = Theme.Menu.Accent,
					BackgroundTransparency = 1,
					Font = Theme.Menu.Fonts.Header,
					TextSize = 16,
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.fromScale(1, 1),
					Size = UDim2.new(1, 0, 0.4, 0),
					ZIndex = Theme.ZIndex.Overlay,

					[scope.Children] = {
						scope:New("UIStroke")({
							Thickness = Theme.Stroke.Medium,
							Color = Theme.Menu.HeaderStroke,
						}),
					},
				}),
			},
		})
	end)

	return UIKit.Card({
		scope = scope,
		Name = "RewardFrame",
		Size = instance.Size,
		Parent = instance.Parent,
		Shade = false,
		BackgroundColor3 = Theme.Menu.PanelInset,
		StrokeTransparency = 1,

		Children = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			result,
		},
	})
end