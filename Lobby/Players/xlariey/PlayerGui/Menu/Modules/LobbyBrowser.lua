local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local StoryData = require(ReplicatedStorage.common.StoryData)
local LobbyDifficulty = require(ReplicatedStorage.common.ZS_Shared.LobbyDifficulty)
local LobbyBrowserModel = require(script.Parent.LobbyBrowserModel)
local ModifierSelect = require(script.Parent.ModifierSelect)
local dataLoading = require(script.Parent.dataLoading)

local function label(scope, name, text, position, size, textSize, textColor, automaticSize)
	return scope:New("TextLabel")({
		Name = name,
		Text = text,
		Position = position,
		Size = size,
		AutomaticSize = automaticSize or Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		Font = Theme.Menu.Fonts.Button,
		TextSize = textSize,
		TextColor3 = textColor or Theme.Menu.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = Theme.ZIndex.Content + 2,
		[scope.Children] = scope:New("UIStroke")({
			Color = Theme.Menu.HeaderStroke,
			Transparency = 0.6,
			Thickness = 1,
		}),
	})
end

local function tag(scope, name, text, p, size, guiObject)
	return UIKit.Badge({
		scope = scope,
		Name = name,
		Text = text,
		Size = size,
		Position = guiObject.Position,
		LayoutOrder = guiObject.LayoutOrder,
		Visible = guiObject.Visible,
		BackgroundColor3 = Theme.Menu.PanelInset,
		StrokeColor3 = p,
		TextColor3 = p,
		TextSize = guiObject.TextSize or 11,
		ZIndex = Theme.ZIndex.Content + 2,
	})
end

return function(instance)
	local scope = instance.scope
	local state = scope:Value(0)
	if dataLoading.Changed then
		table.insert(
			scope,
			dataLoading.Changed:Connect(function()
				state:set(Fusion.peek(state) + 1)
			end)
		)
	end

	local computed = scope:Computed(function(use)
		use(state)
		local dict = {}
		for k, v in pairs(use(instance.Data.Queues)) do
			local storyData = StoryData[v.story]
			if storyData and storyData.Chapters and storyData.Chapters[v.chapter] then
				dict[k] = v
			end
		end
		return LobbyBrowserModel.Filter(
			dict,
			use(instance.Filter),
			use(instance.Data.Friends),
			use(instance.GroupSize),
			function(data)
				return LobbyDifficulty.CanPlay(
					StoryData,
					dataLoading.Data and dataLoading.Data.Stats,
					workspace.Values.ProServer.Value,
					data.difficulty,
					data.story,
					data.chapter
				)
			end,
			use(instance.Pending)
		)
	end)
	local scopeComputed = scope:Computed(function(use)
		local result = {}
		for order, row in ipairs(use(computed)) do
			result[row.uid] = { row = row, order = order }
		end
		return result
	end)
	local count = scope:Computed(function(use)
		return #use(computed)
	end)
	local value = scope:Value(Vector2.new(840, 350))
	local computed2 = scope:Computed(function(use)
		local result = {}
		for k in pairs(use(instance.Data.Queues)) do
			result[k] = k
		end
		return result
	end)
	local function card(scope, key, p)
		local computed = scope:Computed(function(use)
			local entry = use(scopeComputed)[key]
			return entry and entry.row or use(instance.Data.Queues)[key] or p
		end)
		local strokeColor = scope:Computed(function(use)
			return Theme.Menu.DifficultyColors[use(computed).difficulty] or Theme.Menu.Border
		end)
		local computed3 = scope:Computed(function(use)
			local result = use(computed)
			local storyData = StoryData[result.story]
			local chapter = storyData and storyData.Chapters[result.chapter]

			local tag2, name = LobbyBrowserModel.Title(
				result.story,
				result.chapter,
				chapter and chapter.Name or "Unknown chapter"
			)
			return { tag = tag2, name = name }
		end)
		local computed4 = scope:Computed(function(use)
			return use(computed).modifiers
		end)
		local value = scope:Value(Vector2.zero)
		local value2 = scope:Value(Vector2.new(156, 34))
		local value3 = scope:Value(Vector2.zero)
		local card2 = UIKit.Card({
			scope = scope,
			Name = "Lobby_" .. key,
			Shade = false,
			ClipsDescendants = true,
			StrokeColor3 = strokeColor,
			Visible = scope:Computed(function(use)
				return use(scopeComputed)[key] ~= nil
			end),
			LayoutOrder = scope:Computed(function(use)
				local entry = use(scopeComputed)[key]
				return entry and entry.order or 0
			end),
			Children = {
				scope:New("ImageLabel")({
					Name = "ChapterArt",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = scope:Computed(function(use)
						local result = use(computed)
						local storyData = StoryData[result.story]
						local chapter = storyData and storyData.Chapters[result.chapter]
						return chapter and chapter.Thumb or storyData and storyData.Thumb or ""
					end),
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = Theme.ZIndex.Content,
				}),
				scope:New("Frame")({
					Name = "ReadabilityGradient",
					Size = UDim2.fromScale(1, 1),
					BorderSizePixel = 0,
					BackgroundColor3 = Theme.Menu.PanelInset,
					ZIndex = Theme.ZIndex.Content + 1,
					[scope.Children] = {
						scope:New("UIGradient")({
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0.06),
								NumberSequenceKeypoint.new(0.55, 0.2),
								NumberSequenceKeypoint.new(1, 0.42),
							}),
						}),
					},
				}),
				label(
					scope,
					"Difficulty",
					scope:Computed(function(use)
						return string.upper(({ "Easy", "Medium", "Hard", "Nightmare" })[use(computed).difficulty] or "")
					end),
					UDim2.fromOffset(12, 9),
					UDim2.new(0.45, -12, 0, 17),
					13,
					strokeColor
				),
				label(
					scope,
					"Story",
					scope:Computed(function(use): string
						local storyData = StoryData[use(computed).story]
						return string.upper(storyData and storyData.Name or "")
					end),
					UDim2.fromOffset(12, 28),
					UDim2.new(1, -190, 0, 16),
					12,
					Theme.Menu.TextMuted
				),
				tag(
					scope,
					"ChapterTag",
					scope:Computed(function(use)
						return use(computed3).tag or ""
					end),
					strokeColor,
					UDim2.fromOffset(86, 20),
					{
						Position = UDim2.fromOffset(12, 53),
						TextSize = 11,
						Visible = scope:Computed(function(use)
							return use(computed3).tag ~= nil
						end),
					}
				),
				label(
					scope,
					"ChapterTitle",
					scope:Computed(function(use)
						return use(computed3).name
					end),
					scope:Computed(function(use)
						return UDim2.fromOffset(if use(computed3).tag then 106 else 12, 50)
					end),
					scope:Computed(function(use)
						return UDim2.new(1, if use(computed3).tag then -118 else -24, 0, 26)
					end),
					20
				),
				scope:New("Frame")({
					Name = "StatusRow",
					Position = UDim2.fromOffset(12, 82),
					Size = UDim2.new(1, -24, 0, 20),
					BackgroundTransparency = 1,
					ZIndex = Theme.ZIndex.Content + 2,
					[scope.Children] = {
						scope:New("UIListLayout")({
							FillDirection = Enum.FillDirection.Horizontal,
							Padding = UDim.new(0, 8),
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						label(
							scope,
							"Status",
							scope:Computed(function(use): string
								if use(computed).action == "DIFFICULTY" then
									return "DIFFICULTY LOCKED"
								end
								return string.upper(use(computed).status)
							end),
							UDim2.new(),
							UDim2.fromScale(0, 1),
							12,
							Theme.Menu.TextMuted,
							Enum.AutomaticSize.X
						),
						tag(
							scope,
							"FriendsOnly",
							"FRIENDS ONLY",
							Theme.Menu.AccentCyan,
							UDim2.fromOffset(96, 18),
							{
								LayoutOrder = 2,
								Visible = scope:Computed(function(use)
									return use(computed).friendsOnly == true
								end),
							}
						),
						tag(scope, "FriendBadge", "FRIEND", Theme.Menu.AccentSoft, UDim2.fromOffset(56, 18), {
							LayoutOrder = 3,
							Visible = scope:Computed(function(use)
								return use(computed).hasFriend == true
							end),
						}),
					},
				}),
				scope:New("ScrollingFrame")({
					Name = "Modifiers",
					Position = UDim2.new(1, -170, 0, 8),
					Size = UDim2.fromOffset(158, 36),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 2,
					ScrollBarImageColor3 = Theme.Menu.AccentCyan,
					ScrollingDirection = Enum.ScrollingDirection.X,
					AutomaticCanvasSize = Enum.AutomaticSize.X,
					CanvasSize = UDim2.new(),
					ZIndex = Theme.ZIndex.Content + 3,
					[scope.Out("CanvasPosition")] = value,
					[scope.Out("AbsoluteWindowSize")] = value2,
					[scope.Children] = {
						scope:New("UIPadding")({
							PaddingLeft = UDim.new(0, 2),
							PaddingTop = UDim.new(0, 2),
							PaddingRight = UDim.new(0, 2),
						}),
						scope:New("UIListLayout")({
							FillDirection = Enum.FillDirection.Horizontal,
							Padding = UDim.new(0, 5),
							SortOrder = Enum.SortOrder.LayoutOrder,
							[scope.Out("AbsoluteContentSize")] = value3,
						}),
						scope:ForPairs(computed4, function(_, scope, layoutOrder, id)
							return layoutOrder, ModifierSelect.Tile({
								scope = scope,
								Id = id,
								Size = UDim2.fromOffset(28, 28),
								LayoutOrder = layoutOrder,
								Interactive = false,
							})
						end),
					},
				}),
				scope:New("TextLabel")({
					Name = "ModifierOverflow",
					Text = "›",
					Font = Theme.Menu.Fonts.Title,
					TextSize = 24,
					Position = UDim2.new(1, -24, 0, 8),
					Size = UDim2.fromOffset(16, 30),
					BackgroundColor3 = Theme.Menu.PanelInset,
					BackgroundTransparency = 0.25,
					TextColor3 = Theme.Menu.AccentCyan,
					ZIndex = Theme.ZIndex.Content + 4,
					Active = false,
					Visible = scope:Computed(function(use)
						return use(value).X + use(value2).X < use(value3).X - 1
					end),
				}),
				scope:New("Frame")({
					Name = "Members",
					Position = UDim2.new(0, 12, 1, -35),
					Size = UDim2.new(1, -130, 0, 22),
					BackgroundTransparency = 1,
					ZIndex = Theme.ZIndex.Content + 2,
					[scope.Children] = {
						scope:New("UIListLayout")({
							FillDirection = Enum.FillDirection.Horizontal,

							Padding = UDim.new(0, 5),
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						scope:ForPairs({ 1, 2, 3, 4, 5, 6 }, function(_, scope, layoutOrder)
							return layoutOrder, UIKit.AvatarSlot({
								scope = scope,
								Size = UDim2.fromOffset(22, 22),
								BorderThickness = Theme.Stroke.Thin,
								LayoutOrder = layoutOrder,
								Thumb = scope:Computed(function(use)
									local member = use(computed).members[layoutOrder]
									return member and use(instance.Data.Portraits)[member.userId] or ""
								end),
								BorderColor3 = scope:Computed(function(use)
									local result = use(computed)
									local member = result.members[layoutOrder]
									if member and member.userId == result.hostUserId then
										return Theme.Menu.AccentSoft
									end
									return Theme.Menu.Border
								end),
								StrokeTransparency = scope:Computed(function(use)
									return if use(computed).members[layoutOrder] then 0 else 0.5
								end),
								BackgroundTransparency = scope:Computed(function(use)
									return if use(computed).members[layoutOrder] then 0 else 0.5
								end),
								ZIndex = Theme.ZIndex.Content + 2,
							})
						end),
						scope:New("TextLabel")({
							Name = "Occupancy",

							Size = UDim2.fromOffset(0, 22),
							AutomaticSize = Enum.AutomaticSize.X,
							LayoutOrder = 10,
							BackgroundTransparency = 1,
							Text = scope:Computed(function(use)
								local result = use(computed)
								return #result.members .. "/" .. result.capacity
							end),
							TextColor3 = Theme.Menu.Text,
							Font = Theme.Menu.Fonts.Button,
							TextSize = 12,
							ZIndex = Theme.ZIndex.Content + 2,
						}),
					},
				}),
				UIKit.MenuAction({
					scope = scope,
					Name = "Join",
					Position = UDim2.new(1, -12, 1, -9),
					AnchorPoint = Vector2.new(1, 1),
					Size = UDim2.fromOffset(100, 44),
					Text = scope:Computed(function(use)
						local action = use(computed).action
						return action == "DIFFICULTY" and "LOCKED" or action or "JOIN"
					end),
					Style = scope:Computed(function(use)
						return use(computed).joinable and "Positive" or "Disabled"
					end),
					Enabled = scope:Computed(function(use)
						return use(computed).joinable == true
					end),
					ZIndex = Theme.ZIndex.Content + 3,
					OnClick = function()
						instance.OnJoin(key)
					end,
				}),
			},
		})
		return card2
	end
	local frame = scope:New("Frame")({
		Name = "LobbyBrowser",
		Parent = instance.Parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = instance.Visible,
		[scope.Children] = {
			scope:New("ScrollingFrame")({
				Name = "LobbyCards",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = Theme.Menu.Border,
				[scope.Out("AbsoluteSize")] = value,
				[scope.Children] = {
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 3),
						PaddingRight = UDim.new(0, 8),
						PaddingTop = UDim.new(0, 3),
						PaddingBottom = UDim.new(0, 3),
					}),
					scope:New("UIGridLayout")({
						CellPadding = UDim2.fromOffset(10, 10),
						SortOrder = Enum.SortOrder.LayoutOrder,
						CellSize = scope:Computed(function(use): UDim2
							local x = use(value).X
							if instance.Fullscreen and x >= 720 then
								local v = if x >= 1350 then 3 else 2
								return UDim2.new(1 / v, -12, 0, math.clamp(x / v * 0.38, 164, 226))
							end
							return if x < 720 then UDim2.new(1, -12, 0, 156) else UDim2.new(0.5, -12, 0, 156)
						end),
					}),
					scope:ForPairs(computed2, function(_, scope, key)
						return key, card(scope, key, Fusion.peek(instance.Data.Queues)[key])
					end),
				},
			}),
			scope:New("Frame")({
				Name = "EmptyState",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				Visible = scope:Computed(function(use)
					return use(count) == 0
				end),
				[scope.Children] = {
					scope:New("TextLabel")({
						Name = "EmptyMessage",
						Visible = scope:Computed(function(use)
							return use(instance.Filter) == "Friends"
						end),
						Position = UDim2.fromScale(0.05, 0.25),
						Size = UDim2.fromScale(0.9, 0.5),
						BackgroundTransparency = 1,
						TextWrapped = true,
						Font = Theme.Menu.Fonts.Title,
						TextSize = 21,
						TextColor3 = Theme.Menu.TextMuted,
						Text = scope:Computed(function(use): string
							if use(instance.Filter) == "Friends" then
								return "NO FRIEND LOBBIES RIGHT NOW\nTry PUBLIC or create your own."
							end
							return "NO OPEN LOBBIES RIGHT NOW\nBE THE HOST"
						end),
					}),
				},
			}),
		},
	})
	return { Root = frame, Count = count }
end