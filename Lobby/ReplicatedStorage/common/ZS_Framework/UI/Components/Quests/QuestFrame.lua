local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require("../../Theme")
local RewardFrame = require("./RewardFrame")
local QuestUIComputed = require("./QuestUIComputed")
local ModifierIconRow = require("./ModifierIconRow")

return function(data)
	local scope = data.scope:innerScope()
	local strokeColor, fillColor, backgroundColor, textColor = QuestUIComputed({
		scope = scope,
		Quest = data.Quest,
	})
	local backgroundTransparency = scope:Computed(function(use)
		return if use(data.Quest.IsCompleted) then 0.25 else 0
	end)

	local layoutOrder

	if data.Quest.IsCompleted then
		layoutOrder = 1000
	else
		local goal = data.Quest.Progress.Goal
		local v = if goal > 0 then data.Quest.Progress.Current / goal * 100 else 0
		layoutOrder = -v
	end
	if data.Quest.IsBonus then
		layoutOrder += 1
	end

	local props = data.Quest.Props
	local modifiers = if props then props.Modifiers else nil
	local isClient = modifiers ~= nil and RunService:IsClient()

	local text = scope:Computed(function(use): string
		if use(data.Quest.IsCompleted) then
			return "COMPLETED"
		end
		return "BONUS"
	end)
	local scopeBackgroundColor = scope:Computed(function(use)
		return if use(data.Quest.IsCompleted) then Theme.Menu.Positive else Theme.Menu.Accent
	end)

	return UIKit.Card({
		scope = scope,
		Name = "QuestFrame",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder,
		Parent = data.Parent,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = backgroundTransparency,
		StrokeColor3 = strokeColor,
		StrokeThickness = Theme.Stroke.Medium,

		Children = {
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0, Theme.Spacing.Small),
				PaddingBottom = UDim.new(0, Theme.Spacing.Small),
				PaddingLeft = UDim.new(0, Theme.Spacing.Small),
				PaddingRight = UDim.new(0, Theme.Spacing.Small),
			}),
			scope:New("Frame")({
				Name = "Info",
				Size = UDim2.new(0.58, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					}),
					scope:New("TextLabel")({
						Name = "Title",
						LayoutOrder = 1,
						Text = data.Quest.Title,
						TextColor3 = textColor,
						BackgroundTransparency = 1,
						Font = Theme.Menu.Fonts.Header,
						TextSize = 18,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						Size = UDim2.new(1, 0, 0, 24),
					}),
					if isClient
						then ModifierIconRow({
							scope = scope,
							Modifiers = modifiers,
							LayoutOrder = 2,
							Size = UDim2.new(1, 0, 0, 32),
						})
						else scope:New("TextLabel")({
							Name = "Description",
							LayoutOrder = 2,
							Text = data.Quest.Description,
							TextColor3 = Theme.Menu.TextMuted,
							BackgroundTransparency = 1,
							Font = Theme.Menu.Fonts.Body,
							TextSize = 14,
							TextWrapped = true,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,

							Size = UDim2.new(1, 0, 0, 32),
							AutomaticSize = Enum.AutomaticSize.Y,
						}),
					UIKit.ProgressBar({
						scope = scope,
						Name = "ProgressFrame",
						LayoutOrder = 3,
						Size = UDim2.new(1, 0, 0, 24),
						Value = data.Quest.Progress.Current,
						Max = data.Quest.Progress.Goal,
						FillColor3 = fillColor,
						Text = data.Quest.Progress.Current .. " / " .. data.Quest.Progress.Goal,
					}),
				},
			}),
			UIKit.Badge({
				scope = scope,
				Name = "QuestState",
				Visible = scope:Computed(function(use)
					return use(data.Quest.IsCompleted) or use(data.Quest.IsBonus or false)
				end),
				Size = UDim2.fromOffset(96, 20),
				Position = UDim2.new(0.58, -2, 0, 0),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = scopeBackgroundColor,
				ZIndex = Theme.ZIndex.Overlay,
				Text = text,
			}),
			scope:New("Frame")({
				Name = "RewardFrame",
				Size = UDim2.new(0.37, 0, 1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,

				[scope.Children] = {
					RewardFrame({
						Size = UDim2.fromScale(1, 1),
						Rewards = data.Quest.Rewards,
						scope = scope,
					}),
				},
			}),
		},
	})
end