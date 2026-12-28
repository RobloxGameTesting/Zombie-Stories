local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require("../../Theme")
local QuestFrame = require("./QuestFrame")

local function defaultCategory(currentQuestCategories) -- 1 equivalent call inferred from this helper
	local foundKey = ""
	local layoutOrder = math.huge
	for k, currentQuestCategory in currentQuestCategories do
		if layoutOrder > currentQuestCategory.LayoutOrder then
			layoutOrder = currentQuestCategory.LayoutOrder
			foundKey = k
		end
	end
	return foundKey
end

return function(data)
	local scope = data.scope
	local questCategories = data.QuestCategories
	local value = scope:Value(defaultCategory(Fusion.peek(questCategories))) -- inferred equivalent call
	local referenceSize = data.ReferenceSize or Vector2.new(1152, 640)
	local accentColor3 = data.AccentColor3 or Theme.Menu.Accent
	local value2 = scope:Value(Vector2.new(0, 0))
	local scale = scope:Computed(function(use): number
		local vector = use(value2)
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(1, vector.X * 0.9 / referenceSize.X, vector.Y * 0.9 / referenceSize.Y)
	end)

	local computed = scope:Computed(function(use)
		local currentQuestCategories = use(questCategories)
		return currentQuestCategories[use(value)] or {}
	end)
	local scopeComputed = scope:Computed(function(use)
		return use(computed).List or {}
	end)
	local computed2 = scope:Computed(function(use)
		local count = 0
		for _ in use(scopeComputed) do
			count += 1
		end
		return count
	end)
	local state = scope:Computed(function(use)
		return use(computed).NextReset or 0
	end)
	local value3 = scope:Value(0)

	local function updateResetTimer() -- 3 equivalent calls inferred from this helper
		local timeLeft = math.max(0, Fusion.peek(state) - os.time())
		value3:set(timeLeft)
	end

	updateResetTimer() -- inferred equivalent call

	local lastTime = os.time()
	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		local now = os.time()
		if now ~= lastTime then
			lastTime = now
			updateResetTimer() -- inferred equivalent call
		end
	end)
	table.insert(scope, heartbeatConnection)

	local result = scope:ForPairs(scopeComputed, function(use, scope, questKey, value)
		return questKey, QuestFrame({
			Quest = use(value),
			QuestKey = questKey,
			scope = scope,
		})
	end)
	local result2 = scope:ForPairs(questCategories, function(use, scope, key, value4)
		local guiObject = use(value4)

		return key, UIKit.CategoryButton({
			scope = scope,
			Text = key:upper(),
			Size = UDim2.new(1, 0, 0, 44),
			LayoutOrder = guiObject.LayoutOrder,
			AccentColor3 = accentColor3,
			Selected = scope:Computed(function(use)
				return use(value) == key
			end),
			OnClick = function()
				value:set(key)
				updateResetTimer() -- inferred equivalent call
			end,
		})
	end)

	local title = data.Title or scope:Computed(function(use)
		return (use(value) .. " QUESTS"):upper()
	end)
	local text = scope:Computed(function(use): string
		local seconds = use(value3)
		local days = math.floor(seconds / 86400)
		local hours = math.floor(seconds % 86400 / 3600)
		local minutes = math.floor(seconds % 3600 / 60)
		local remainder = seconds % 60
		if days > 0 then
			return string.format("RESETS IN %dd %02d:%02d:%02d", days, hours, minutes, remainder)
		end
		return string.format("RESETS IN %02d:%02d:%02d", hours, minutes, remainder)
	end)

	local frame = scope:New("Frame")({
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		ZIndex = Theme.ZIndex.Buttons,

		[scope.Children] = {
			scope:New("TextLabel")({
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 14, 0.5, 0),
				Size = UDim2.new(0.56, 0, 0.46, 0),
				BackgroundTransparency = 1,
				Text = title,
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = Theme.ZIndex.Buttons,

				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = Theme.Stroke.Medium }),
					scope:New("UIGradient")({
						Color = Theme.Menu.Shade,
						Rotation = Theme.Menu.ShadeRotation,
					}),
				},
			}),
			scope:New("TextLabel")({
				Name = "Timer",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -56, 0.5, 0),
				Size = UDim2.new(0.36, 0, 0, 22),
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.TextMuted,
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = Theme.ZIndex.Buttons,
			}),
			UIKit.CloseButton({
				scope = scope,
				Size = UDim2.fromOffset(36, 36),
				Position = UDim2.new(1, -10, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				ZIndex = Theme.ZIndex.Buttons,
				OnClick = data.OnClickClose,
				Children = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
			scope:New("Frame")({
				Name = "AccentLine",
				BackgroundColor3 = accentColor3,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 0),
				Size = UDim2.new(1, -24, 0, 2),
				ZIndex = Theme.ZIndex.Buttons,
			}),
		},
	})

	return scope:New("Frame")({
		Name = "QuestsRoot",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use): boolean
			local vector = use(value2)
			return vector.X > 0 and vector.Y > 0
		end),
		Parent = data.Parent,
		[scope.Out("AbsoluteSize")] = value2,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "ReferenceBounds",
				Size = UDim2.fromOffset(referenceSize.X, referenceSize.Y),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("UIScale")({ Scale = scale }),
					UIKit.Card({
						scope = scope,
						Name = "QuestsPanel",
						Size = UDim2.fromScale(1, 1),

						Children = {
							frame,
							scope:New("Frame")({
								Name = "Body",
								Position = UDim2.fromOffset(0, 52),
								Size = UDim2.new(1, 0, 1, -52),
								BackgroundTransparency = 1,

								[scope.Children] = {
									scope:New("UIPadding")({
										PaddingTop = UDim.new(0, 6),
										PaddingBottom = UDim.new(0, 10),
										PaddingLeft = UDim.new(0, 10),
										PaddingRight = UDim.new(0, 10),
									}),
									scope:New("UIListLayout")({
										FillDirection = Enum.FillDirection.Horizontal,
										Padding = UDim.new(0, 10),
										SortOrder = Enum.SortOrder.LayoutOrder,
									}),
									scope:New("Frame")({
										Name = "Rail",
										Size = UDim2.new(0, 248, 1, 0),
										LayoutOrder = 1,
										BackgroundTransparency = 1,

										[scope.Children] = {
											scope:New("UIListLayout")({
												Padding = UDim.new(0, 8),
												SortOrder = Enum.SortOrder.LayoutOrder,
											}),
											result2,
										},
									}),
									scope:New("Frame")({
										Name = "QuestListContainer",
										Size = UDim2.new(1, -258, 1, 0),
										LayoutOrder = 2,
										BackgroundTransparency = 1,

										[scope.Children] = {
											UIKit.ScrollList({
												scope = scope,
												Name = "QuestList",
												Size = UDim2.fromScale(1, 1),
												Padding = UDim.new(0, 8),
												ContentPadding = Theme.Menu.StrokeThickness,
												Scale = scale,
												Visible = scope:Computed(function(use)
													return use(computed2) > 0
												end),
												Children = { result },
											}),
											scope:New("TextLabel")({
												Name = "EmptyState",
												Size = UDim2.fromScale(1, 1),
												BackgroundTransparency = 1,
												Text = "NO QUESTS AVAILABLE",
												Font = Theme.Menu.Fonts.Header,
												TextColor3 = Theme.Menu.TextMuted,
												TextSize = 18,
												Visible = scope:Computed(function(use)
													return use(computed2) == 0
												end),
											}),
										},
									}),
								},
							}),
						},
					}),
				},
			}),
		},
	})
end