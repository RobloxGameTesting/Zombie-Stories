local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local UIElements = script.Parent.Parent.UIElements
local OpenButton = UIElements.Leaderboards.OpenButton

local redEvents = ReplicatedStorage:WaitForChild("common"):WaitForChild("RedEvents")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local GetLeaderboard = require(redEvents.General.GetLeaderboard)
local GetMyArcadeStats = require(redEvents.General.GetMyArcadeStats)
local GlobalLeaderboardConfig = require("@game/ReplicatedStorage/common/GlobalLeaderboardConfig")

local MouseModule = require(ReplicatedStorage.place.Modules.MouseModule)
local UISounds = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)

local allArcadeModes = GlobalLeaderboardConfig.GetAllArcadeModes()
table.sort(allArcadeModes)
local list = { "Easy", "Medium", "Hard", "Nightmare" }
local arcadeStats = {}
for _, allArcadeMode in ipairs(allArcadeModes) do
	arcadeStats[allArcadeMode] = GlobalLeaderboardConfig.GetArcadeStatsForMode(allArcadeMode)
	table.sort(arcadeStats[allArcadeMode])
end
table.insert(allArcadeModes, "Arcade")
arcadeStats.Arcade = GlobalLeaderboardConfig.GetArcadeProgressionStats()
table.sort(arcadeStats.Arcade)

local vector2 = Vector2.new(560, 680)
local _ = {
	Rank = 48,
	Headshot = 44,
	Stat = 96,
	Gap = 8,
	PadX = 10,
}

local colors = {
	[1] = Color3.fromRGB(112, 82, 26),
	[2] = Color3.fromRGB(67, 86, 106),
	[3] = Color3.fromRGB(99, 57, 38),
}

local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local LobbyRankingData = require(script.Parent.LobbyRankingData)

local default = "Survival"
local default2 = arcadeStats.Survival[1]
local item = list[#list]
local lobbyRankingData
local text
local scrollingFrame
local computed

local scope
local visible
local value
local scopeText
local text2
local image
local text3
local options
local selected
local scale

local done = false
local currentCloseCallback

local LeaderboardController = {}

local function prettify(default): string -- 2 equivalent calls inferred from this helper
	local text = default:gsub("(%l)(%u)", "%1 %2")
	return (text:gsub("^%l", string.upper))
end

local function computeMyRank(list): string
	for _, item in ipairs(list) do
		if item.UserId == LocalPlayer.UserId then
			return "#" .. tostring(item.Rank)
		end
	end
	return "#100+"
end

local function safeUpdate() -- 4 equivalent calls inferred from this helper
	text3:set(prettify(default2)) -- inferred equivalent call
	scrollingFrame.CanvasPosition = Vector2.zero
	lobbyRankingData(default, default2, item)
end

local function textSizeConstraint(scope, maxTextSize)
	return scope:New("UITextSizeConstraint")({ MaxTextSize = maxTextSize })
end

local function namesColumn(scope, text, text4, layoutOrder)
	return scope:New("Frame")({
		Name = "Names",
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(0, 0, 1, 0),

		[scope.Children] = {
			scope:New("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Fill }),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 1),
			}),
			scope:New("TextLabel")({
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[scope.Children] = { textSizeConstraint(scope, 16) },
			}),
			scope:New("TextLabel")({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0.4, 0),
				BackgroundTransparency = 1,
				Text = text4,
				Font = Theme.Menu.Fonts.Body,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[scope.Children] = { textSizeConstraint(scope, 12) },
			}),
		},
	})
end

local function headshot(scope, image, layoutOrder)
	return scope:New("ImageLabel")({
		Name = "Headshot",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = Theme.Menu.PanelInset,
		Image = image,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
		},
	})
end

local function statLabel(scope, text, layoutOrder, textColor)
	return scope:New("TextLabel")({
		Name = "Stat",
		LayoutOrder = layoutOrder,
		Size = UDim2.new(0, 96, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		Font = Theme.Menu.Fonts.Button,
		TextColor3 = textColor or Theme.Menu.Text,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Right,

		[scope.Children] = { textSizeConstraint(scope, 18) },
	})
end

local function renderRow(scope, player)
	local rank = player.Rank
	local flag = rank <= 3
	local isUserId = player.UserId == LocalPlayer.UserId

	return UIKit.Card({
		scope = scope,
		Name = "Record",
		Size = UDim2.new(1, 0, 0, 56),
		LayoutOrder = rank,
		BackgroundColor3 = if flag then colors[rank] else nil,

		StrokeColor3 = if isUserId then Theme.Menu.Positive else nil,

		Children = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			scope:New("TextLabel")({
				Name = "Rank",
				LayoutOrder = 1,
				Size = UDim2.new(0, 48, 1, 0),
				BackgroundTransparency = 1,
				Text = "#" .. tostring(rank),
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[scope.Children] = { textSizeConstraint(scope, 20) },
			}),
			headshot(scope, player.Thumbnail, 2),
			namesColumn(scope, player.DisplayName, "@" .. player.Username, 3),
			statLabel(scope, LobbyRankingData.format(default2, player.Value), 4),
		},
	})
end

local function buildContent()
	local frame = scope:New("Frame")({
		Name = "Filters",
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = Theme.ZIndex.Overlay,

		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			UIKit.Dropdown({
				scope = scope,
				Name = "ModeDropdown",
				Size = UDim2.new(0.5, -4, 1, 0),
				LayoutOrder = 1,
				Options = allArcadeModes,
				Default = default,
				DisplayName = prettify,
				RowHeight = 36,
				MaxVisible = if LobbyMenuShell.enabled then 4 else 6,
				OnChanged = function(key)
					default = key
					default2 = arcadeStats[key][1]
					options:set(arcadeStats[key])
					selected:set(default2)
					safeUpdate() -- inferred equivalent call
				end,
			}),
			UIKit.Dropdown({
				scope = scope,
				Name = "StatDropdown",
				Size = UDim2.new(0.5, -4, 1, 0),
				LayoutOrder = 2,
				Options = options,
				Selected = selected,
				Default = default2,
				DisplayName = prettify,
				RowHeight = 36,
				MaxVisible = if LobbyMenuShell.enabled then 4 else 6,
				OnChanged = function(p)
					default2 = p
					safeUpdate() -- inferred equivalent call
				end,
			}),
		},
	})

	local frame2 = scope:New("Frame")({
		Name = "ColumnHeader",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = 2,

		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 10 + Theme.Menu.StrokeThickness),
				PaddingRight = UDim.new(0, 10 + Theme.Menu.StrokeThickness),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			scope:New("TextLabel")({
				Name = "RankHeader",
				LayoutOrder = 1,
				Size = UDim2.new(0, 48, 1, 0),
				BackgroundTransparency = 1,
				Text = "RANK",
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[scope.Children] = { textSizeConstraint(scope, 13) },
			}),
			scope:New("Frame")({
				Name = "HeadshotSpacer",
				LayoutOrder = 2,
				Size = UDim2.new(0, 44, 1, 0),
				BackgroundTransparency = 1,
			}),
			scope:New("TextLabel")({
				Name = "PlayerHeader",
				LayoutOrder = 3,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "PLAYER",
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[scope.Children] = {
					scope:New("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Fill }),
					textSizeConstraint(scope, 13),
				},
			}),
			scope:New("TextLabel")({
				Name = "StatHeader",
				LayoutOrder = 4,
				Size = UDim2.new(0, 96, 1, 0),
				BackgroundTransparency = 1,
				Text = text3,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Right,

				[scope.Children] = { textSizeConstraint(scope, 13) },
			}),
		},
	})

	scrollingFrame = UIKit.ScrollList({
		scope = scope,
		Name = "Records",
		Size = UDim2.fromScale(1, 1),
		LayoutOrder = 3,
		Padding = UDim.new(0, 6),
		Scale = scale,
		Children = scope:ForPairs(value, function(_, scope, _, value)
			return value.UserId, renderRow(scope, value)
		end),
	})

	local card = UIKit.Card({
		scope = scope,
		Name = "MyStats",
		Size = UDim2.new(1, 0, 0, 64),
		LayoutOrder = 4,
		StrokeColor3 = Theme.Menu.Positive,

		Children = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			scope:New("TextLabel")({
				Name = "MyRank",
				LayoutOrder = 1,
				Size = UDim2.new(0, 48, 1, 0),
				BackgroundTransparency = 1,
				Text = scopeText,
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[scope.Children] = { textSizeConstraint(scope, 20) },
			}),
			headshot(scope, image, 2),
			namesColumn(scope, LocalPlayer.DisplayName, "You", 3),
			statLabel(scope, text2, 4),
		},
	})

	return scope:New("Frame")({
		Name = "LeaderboardContent",

		Position = UDim2.new(0, 0, 0, if LobbyMenuShell.enabled then 0 else 52),
		Size = UDim2.new(1, 0, 1, if LobbyMenuShell.enabled then 0 else -52),
		BackgroundTransparency = 1,

		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 10),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			frame,
			frame2,
			scope:New("Frame")({
				Name = "Results",
				LayoutOrder = 3,
				Size = scope:Computed(function(use)
					return UDim2.new(1, 0, 0, use(computed) - (LobbyMenuShell.enabled and 168 or 220))
				end),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scrollingFrame,
					scope:New("TextLabel")({
						Name = "Status",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = text,
						TextSize = 17,
						Font = Theme.Menu.Fonts.Body,
						TextColor3 = Theme.Menu.TextMuted,
						TextWrapped = true,
					}),
				},
			}),
			card,
		},
	})
end

function LeaderboardController.Init()
	if done then
		return
	end
	done = true

	scope = Fusion.scoped(Fusion, fusion_utils)

	visible = scope:Value(false)
	value = scope:Value({})
	scopeText = scope:Value("#--")
	text2 = scope:Value("--")
	image = scope:Value("")
	text = scope:Value("")
	lobbyRankingData = LobbyRankingData.new(function(resolve, p)
		GetLeaderboard:Call(resolve):After(p)
	end, function(p, p2)
		GetMyArcadeStats:Call(p):After(p2)
	end, function(list, p, p2)
		value:set(list)
		scopeText:set(if #list > 0 then computeMyRank(list) else "—")
		text2:set(p)
		text:set(p2)
	end, os.clock)
	text3 = scope:Value(prettify(default2)) -- inferred equivalent call
	options = scope:Value(arcadeStats[default])
	selected = scope:Value(default2)
	local viewport = fusion_utils.useViewport()
	local value2 = scope:Value(Vector2.new(0, 0))
	local value3 = scope:Value(Vector2.zero)
	local scopeScale = scope:Computed(function(use): number
		local vector = use(value3)
		return math.clamp(math.min(vector.Y / 320, vector.X / 760), 0.48, 1.24)
	end)
	computed = scope:Computed(function(use): number
		if LobbyMenuShell.enabled then
			return math.max(200, use(value3).Y / use(scopeScale))
		end
		local y = use(value2).Y
		return if y > 0 then math.clamp(y * 0.94, 360, vector2.Y) else vector2.Y
	end)
	scale = scope:Computed(function(use)
		if LobbyMenuShell.enabled then
			return use(scopeScale)
		end
		local vector = use(value2)
		if vector.X <= 0 or vector.Y <= 0 then
			vector = use(viewport)
		end
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(1.25, vector.X * 0.94 / vector2.X, vector.Y * 0.94 / use(computed))
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionLeaderboard",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,

		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 5,
		Enabled = not LobbyMenuShell.enabled and visible,
		[scope.Out("AbsoluteSize")] = value2,
	})

	if LobbyMenuShell.enabled then
		local lobbyMenuShell = LobbyMenuShell.new(scope, screenGui, visible, {
			name = "LeaderboardPanel",
			title = "LEADERBOARDS",
			width = 1050,
			exclusive = true,
			close = function()
				visible:set(false)
				if currentCloseCallback then
					currentCloseCallback()
				end
			end,
		})
		scope:Hydrate(lobbyMenuShell.body)({ [scope.Out("AbsoluteSize")] = value3 })
		scope:New("Frame")({
			Name = "ResultsSurface",
			Parent = lobbyMenuShell.body,
			BackgroundTransparency = 1,
			Size = scope:Computed(function(use): UDim2
				local vector = use(value3) / use(scopeScale)
				return UDim2.fromOffset(vector.X, vector.Y)
			end),
			[scope.Children] = { scope:New("UIScale")({ Scale = scopeScale }), buildContent() },
		})
	else
		local buttons = Theme.ZIndex.Buttons
		local frame = scope:New("Frame")({
			Name = "Header",
			Size = UDim2.new(1, 0, 0, 52),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
			ZIndex = buttons,
			[scope.Children] = {
				scope:New("TextLabel")({
					Name = "Title",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 14, 0.5, 0),
					Size = UDim2.new(0.65, 0, 0.46, 0),
					BackgroundTransparency = 1,
					Text = "LEADERBOARD",
					Font = Theme.Menu.Fonts.Title,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = buttons,
					[scope.Children] = {
						scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
						scope:New("UIGradient")({
							Color = Theme.Menu.Shade,
							Rotation = Theme.Menu.ShadeRotation,
						}),
						textSizeConstraint(scope, 24),
					},
				}),
				UIKit.CloseButton({
					scope = scope,
					Size = UDim2.fromOffset(44, 44),
					Position = UDim2.new(1, -10, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					ZIndex = buttons,
					OnClick = function()
						visible:set(false)
						if currentCloseCallback then
							currentCloseCallback()
						end
					end,
					Children = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					},
				}),
				scope:New("Frame")({
					Name = "AccentLine",
					BackgroundColor3 = Theme.Menu.Accent,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, 0),
					Size = UDim2.new(1, -24, 0, 2),
					ZIndex = buttons,
				}),
			},
		})

		local frame2 = scope:New("Frame")({
			Name = "ReferenceBounds",
			Parent = screenGui,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = scope:Computed(function(use)
				return UDim2.fromOffset(vector2.X, use(computed))
			end),
			BackgroundTransparency = 1,
			Visible = visible,
			[scope.Children] = {
				scope:New("UIScale")({ Scale = scale }),
			},
		})

		UIKit.Card({
			scope = scope,
			Parent = frame2,
			Name = "LeaderboardPanel",
			Size = UDim2.fromScale(1, 1),

			Children = {
				frame,
				buildContent(),
			},
		})
	end

	task.spawn(function()
		local success, result = pcall(function()
			return Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size60x60
			)
		end)
		if success and result then
			image:set(result)
		end
	end)

	local _, _, v = MouseModule.MouseEnterLeaveEvent(OpenButton)
	v:Connect(function()
		UISounds.Click()
		local flag = not Fusion.peek(visible)
		visible:set(flag)
		if flag then
			safeUpdate() -- inferred equivalent call
		end
	end)
end

function LeaderboardController.Show()
	OpenButton.Visible = true
end

function LeaderboardController.Open()
	OpenButton.Visible = true
	visible:set(true)
	safeUpdate() -- inferred equivalent call
end

function LeaderboardController.SetCloseCallback(closeCallback)
	currentCloseCallback = closeCallback
end

function LeaderboardController.Hide()
	OpenButton.Visible = false
	if visible then
		visible:set(false)
	end
end

return LeaderboardController