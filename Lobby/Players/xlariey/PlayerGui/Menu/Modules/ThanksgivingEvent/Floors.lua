local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)

local HalloweenEvent = script.Parent.Parent.HalloweenEvent
local Art = require(HalloweenEvent.Art)
local Parts = require(HalloweenEvent.Parts)
local Challenges = require(HalloweenEvent.Challenges)
local ClaimFx = require(HalloweenEvent.ClaimFx)
local View = require(script.Parent.View)

local Floors = {}

local Content = Theme.ZIndex.Content
local Rules = View.Rules

local function padding(scope, offset)
	return scope:New("UIPadding")({
		PaddingTop = UDim.new(0, offset),
		PaddingBottom = UDim.new(0, offset),
		PaddingLeft = UDim.new(0, offset),
		PaddingRight = UDim.new(0, offset),
	})
end

local function frame(scope, data, reward, text, rewardW, yOffset, flag)
	local dims = data.Dims
	local v = {
		Dims = {
			RewardW = rewardW,
			RewardName = if flag then 0 else dims.RewardName,
			RewardNameLines = if flag then 1 else dims.RewardNameLines,
			RewardIcon = if flag then dims.SmallRewardIcon else math.min(dims.RewardIcon, yOffset - 30),
			RewardZ = if flag then dims.SmallRewardZ else dims.RewardZ,
			RewardAmount = if flag then dims.SmallRewardAmount else dims.RewardAmount,
		},

		Palette = data.Palette,

		UI = if flag then { setupItemPreview = data.UI.setupItemPreview } else data.UI,
		TooltipClosers = if flag then nil else data.TooltipClosers,
		Debug = if flag then nil else data.Debug,
	}
	local instance = Challenges.rewardBox(scope, v, reward, text)
	instance.Size = UDim2.fromOffset(rewardW, yOffset)
	if flag then
		local itemName = instance:FindFirstChild("ItemName")
		if itemName then
			itemName.Visible = false
		end
	end
	return instance
end

local function overlay(scope, data, name, visible, zIndex)
	return Parts.Inset(scope, {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		Visible = visible,
		BackgroundColor3 = data.Palette.PanelInset,
		BackgroundTransparency = 0.34,
		ZIndex = zIndex,
	})
end

local function floorRow(scope, data, data2, visible)
	local dims = data.Dims
	local palette = data.Palette
	local config = data.Config
	local guiObjects = {
		Parts.List(scope, { Padding = 6 }),
	}
	local v = if #data2.Rewards > 1 then dims.SmallFrameBoss else dims.SmallFrame
	for layoutOrder, reward in ipairs(data2.Rewards) do
		local guiObject = frame(scope, data, reward, "Row" .. data2.Floor .. "_" .. layoutOrder, v, v, true)
		guiObject.LayoutOrder = layoutOrder
		table.insert(guiObjects, guiObject)
	end
	local row = if data2.Boss then config.Art and config.Art.BossRow else config.Art and config.Art.Row
	local function select()
		data.OnSelect(data2.Floor)
	end
	if data.Debug then
		data.Debug.Register("Row", data2.Floor, { Press = select })
	end
	local card = UIKit.Card({
		scope = scope,
		Name = "Row",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = palette.Panel,
		StrokeColor3 = if data2.Current or data2.Boss then palette.Accent else palette.Border,
		StrokeHoverColor3 = palette.AccentCyan,
		StrokeThickness = 2,
		ClipsDescendants = true,
		HoverScale = 1,
		OnClick = select,
		Children = {
			if row
				then scope:New("ImageLabel")({
					Name = "Art",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = row,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = Content + 1,
				})
				else nil,

			scope:New("Frame")({
				Name = "Content",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Content + 2,
				[scope.Children] = {
					padding(scope, dims.RowPad),
					Parts.Inset(scope, {
						Name = "Number",
						Size = UDim2.new(0, dims.NumberW, 1, 0),
						BackgroundColor3 = palette.PanelInset,
						BackgroundTransparency = 0.15,
						ZIndex = Content + 2,
						Children = {
							Parts.List(scope, {
								Direction = Enum.FillDirection.Vertical,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								Padding = 0,
							}),
							if dims.FloorKicker > 0
								then Parts.Text(scope, {
									Name = "Kicker",
									LayoutOrder = 1,
									Text = "FLOOR",
									Font = Theme.Menu.Fonts.Title,
									TextSize = dims.FloorKicker,
									TextColor3 = palette.Muted,
									ZIndex = Content + 3,
								})
								else nil,

							Parts.Text(scope, {
								Name = "FloorNumber",
								LayoutOrder = 2,
								Text = tostring(data2.Floor),
								Font = Theme.Menu.Fonts.Title,
								TextSize = dims.NumberSize,
								TextColor3 = if data2.Current then palette.Accent else palette.HeaderText,
								Outline = 1,
								ZIndex = Content + 3,
							}),
						},
					}),
					scope:New("Frame")({
						Name = "Rewards",
						Position = UDim2.fromOffset(dims.NumberW + 8, 0),
						Size = UDim2.new(1, -(dims.NumberW + 8), 1, 0),
						BackgroundTransparency = 1,
						ZIndex = Content + 2,
						[scope.Children] = guiObjects,
					}),
					Parts.Chip(scope, {
						Name = "Count",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.fromScale(1, 0.5),
						Height = math.max(20, math.floor(dims.RowH * 0.4)),
						Text = data2.CountText,
						TextSize = dims.CountSize,
						BackgroundColor3 = palette.PanelInset,
						TextColor3 = if data2.Claimed then palette.Positive else palette.HeaderText,
						StrokeColor3 = palette.Border,
						ZIndex = Content + 4,
					}),
				},
			}),
			overlay(scope, data, "Overlay", data2.Claimed or data2.Locked, Content + 6),
			Art.Check(scope, {
				Name = "Check",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(dims.RowCheck, dims.RowCheck),
				Visible = data2.Claimed,
				ZIndex = Content + 7,
			}),
			scope:New("Frame")({
				Name = "LockHolder",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(dims.RowCheck, dims.RowCheck),
				BackgroundTransparency = 1,
				Visible = data2.Locked,
				ZIndex = Content + 7,
				[scope.Children] = {
					Art.Lock(scope, { Name = "Lock", Size = UDim2.fromScale(1, 1), ZIndex = Content + 7 }),
				},
			}),
		},
	})
	return scope:New("Frame")({
		Name = "Floor_" .. data2.Floor,
		LayoutOrder = #config.Floors - data2.Floor + 1,
		Size = UDim2.new(1, -2 * dims.SelectRing, 0, dims.RowH),
		BackgroundTransparency = 1,
		ZIndex = Content + 1,
		[scope.Children] = {
			card,
			scope:New("Frame")({
				Name = "SelectRing",
				Position = UDim2.fromOffset(-dims.SelectRing, -dims.SelectRing),
				Size = UDim2.new(1, 2 * dims.SelectRing, 1, 2 * dims.SelectRing),
				BackgroundTransparency = 1,
				Visible = visible,
				ZIndex = Content + 8,
				[scope.Children] = {
					Parts.Corner(scope, Theme.Menu.CornerRadius + dims.SelectRing),
					Parts.Stroke(scope, palette.Accent, dims.SelectRing),
				},
			}),
		},
	})
end

local function challengeRow(scope, data, data2, isLocked, yOffset)
	local dims = data.Dims
	local palette = data.Palette
	local textColor = if isLocked then palette.Muted else palette.HeaderText
	return scope:New("Frame")({
		Name = "Challenge_" .. data2.Index,
		LayoutOrder = data2.Index,
		Size = UDim2.new(1, 0, 0, yOffset),
		BackgroundTransparency = 1,
		ZIndex = Content + 2,
		[scope.Children] = {
			Parts.Inset(scope, {
				Name = "Back",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = palette.PanelInset,
				BackgroundTransparency = if isLocked then 0.6 else 0.3,
				StrokeColor3 = if data2.Done and not isLocked then palette.AccentSoft else palette.Border,
				StrokeThickness = 1,
				ZIndex = Content + 2,
				Children = {
					padding(scope, 6),
					Parts.List(scope, { Padding = 8 }),
					if data2.Done and not isLocked
						then Art.Check(scope, {
							Name = "Index",
							LayoutOrder = 1,
							Size = UDim2.fromOffset(dims.IndexSize, dims.IndexSize),
							ZIndex = Content + 3,
						})
						else Parts.Chip(scope, {
							Name = "Index",
							LayoutOrder = 1,
							Height = dims.IndexSize,
							Pill = true,
							PadX = math.floor(dims.IndexSize / 3),
							Text = tostring(data2.Index),
							TextSize = dims.ChallengeBarSize,
							BackgroundColor3 = palette.PanelDeep,
							TextColor3 = textColor,
							StrokeColor3 = palette.Border,
							ZIndex = Content + 3,
						}),
					Parts.Text(scope, {
						Name = "Text",
						LayoutOrder = 2,
						Size = UDim2.new(1, -(dims.IndexSize + dims.ChallengeBarW + 16 + 12), 1, 0),
						Text = data2.Text,
						TextSize = dims.ChallengeText,
						TextColor3 = textColor,
						Outline = 1,
						ZIndex = Content + 3,
					}),
					Parts.Bar(scope, {
						Name = "Progress",
						LayoutOrder = 3,
						Size = UDim2.fromOffset(dims.ChallengeBarW, dims.ChallengeBarH),
						Fraction = data2.Current / data2.Required,
						FillColor3 = if data2.Done then palette.Positive else palette.Accent,
						Text = data2.CountText,
						TextSize = dims.ChallengeBarSize,
						TrackColor3 = palette.PanelInset,
						BorderColor3 = palette.Border,
						ZIndex = Content + 3,
					}),
				},
			}),
		},
	})
end

local function floorPanel(scope, data, selected, row)
	local dims = data.Dims
	local palette = data.Palette
	local config = data.Config
	local boss = config.Floors[selected].Boss == true
	local list = View.Challenges(row, config, selected)
	local isLocked = Rules.ButtonState(row, config, selected) == "Locked"
	local doneCount = Rules.DoneCount(row, config, selected)
	local text = View.StatusPill(row, config, selected)
	local banner = if boss then config.Art and config.Art.BossBanner else config.Art and config.Art.Banner
	local yOffset = if boss then dims.ChallengeRowBossH else dims.ChallengeRowH
	local children = {}
	for _, item in ipairs(list) do
		table.insert(children, challengeRow(scope, data, item, isLocked, yOffset))
	end
	local yOffset2 = dims.BarLabel + 4 + dims.BarH
	return {
		padding(scope, dims.PanelPad),
		Parts.Inset(scope, {
			Name = "Banner",
			Size = UDim2.new(1, 0, 0, dims.BannerH),
			BackgroundColor3 = palette.PanelDeep,
			StrokeColor3 = if boss then palette.Accent else palette.Border,
			StrokeThickness = 1,
			ZIndex = Content + 2,
			Children = {
				if banner
					then scope:New("ImageLabel")({
						Name = "Art",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Image = banner,
						ScaleType = Enum.ScaleType.Crop,
						ZIndex = Content + 2,
					})
					else nil,

				padding(scope, dims.PanelPad),
				Parts.List(scope, { Padding = 12 }),
				Parts.Text(scope, {
					Name = "Title",
					LayoutOrder = 1,
					Text = View.FloorTitle(selected),
					Font = Theme.Menu.Fonts.Title,
					TextSize = dims.BannerTitle,
					TextColor3 = palette.HeaderText,
					Outline = 2,
					ZIndex = Content + 3,
				}),
				if text then Parts.Chip(scope, {
					Name = "Status",
					LayoutOrder = 2,
					Height = dims.ChipH,
					Pill = true,
					Text = text,
					TextSize = dims.PillTextSize,
					BackgroundColor3 = palette.PanelInset,
					TextColor3 = if text == "COMPLETED"
						then palette.Positive
						elseif text == "LOCKED" then palette.Muted
						else palette.Accent,
					StrokeColor3 = if text == "COMPLETED"
						then palette.AccentSoft
						elseif text == "LOCKED" then palette.Border
						else palette.Accent,
					ZIndex = Content + 3,
				}) else nil,
			},
		}),

		scope:New("Frame")({
			Name = "ChallengeBar",
			Position = UDim2.fromOffset(0, dims.BannerH + 8),
			Size = UDim2.new(1, 0, 0, yOffset2),
			BackgroundTransparency = 1,
			ZIndex = Content + 2,
			[scope.Children] = {
				Parts.Text(scope, {
					Name = "Label",
					Text = "CHALLENGES",
					Font = Theme.Menu.Fonts.Title,
					TextSize = dims.BarLabel,
					TextColor3 = palette.Muted,
					ZIndex = Content + 3,
				}),
				Parts.Bar(scope, {
					Name = "Progress",
					Position = UDim2.fromOffset(0, dims.BarLabel + 4),
					Size = UDim2.new(1, 0, 0, dims.BarH),
					Fraction = doneCount / #list,
					FillColor3 = if doneCount == #list then palette.Positive else palette.Accent,
					Text = View.CountText(doneCount, #list),
					TextSize = dims.BarSize,
					TrackColor3 = palette.PanelInset,
					BorderColor3 = palette.Border,
					ZIndex = Content + 3,
				}),
			},
		}),
		UIKit.ScrollList({
			scope = scope,
			Name = "Challenges",
			Position = UDim2.fromOffset(0, dims.BannerH + 8 + yOffset2 + 8),
			Size = UDim2.new(1, 0, 1, -(dims.BannerH + 8 + yOffset2 + 8)),
			Padding = UDim.new(0, 6),
			ContentPadding = 2,
			Scale = data.Scale,
			ScrollBarThickness = dims.ScrollW,
			ScrollBarImageColor3 = palette.ScrollThumb,

			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = Content + 2,
			Children = children,
		}),
	}
end

local function claimCard(scope, data, id, row, claiming, loaded)
	local dims = data.Dims
	local palette = data.Palette
	local config = data.Config
	local claim = View.Claim(row, config, id, false, loaded)
	local reward = claim.Rewards[1]
	local state = { Kind = "Floor", Id = id, Reward = reward }

	local shouldAnimate = ClaimFx.ShouldAnimate(state, claiming)
	local isFloor = type(claiming) == "table" and claiming.Id == id and claiming.Kind == "Floor"
	local state2 = not loaded and "Loading" or shouldAnimate and "Claim" or claim.State
	local isClaimed = state2 == "Claimed"
	local isLocked = state2 == "Locked"
	state.Button = {
		State = state2,
		Text = Rules.ButtonText(state2),
		Palette = if isClaimed then palette.ClaimedButton else palette.DisabledButton,
	}
	local flag = #claim.Rewards > 1
	local xOffset, yOffset

	if flag then
		local rewardBossCols = dims.RewardBossCols
		local rounded = math.ceil(#claim.Rewards / rewardBossCols)
		xOffset = rewardBossCols * dims.RewardBossW + (rewardBossCols - 1) * dims.RewardGap
		yOffset = rounded * dims.RewardBossH + (rounded - 1) * dims.RewardGap
	else
		xOffset = dims.RewardW
		yOffset = dims.RewardH
	end
	local list = {}
	if flag then
		table.insert(
			list,
			scope:New("UIGridLayout")({
				SortOrder = Enum.SortOrder.LayoutOrder,
				CellSize = UDim2.fromOffset(dims.RewardBossW, dims.RewardBossH),
				CellPadding = UDim2.fromOffset(dims.RewardGap, dims.RewardGap),
			})
		)
	end

	for layoutOrder, reward2 in ipairs(claim.Rewards) do
		local guiObject = frame(
			scope,
			data,
			reward2,
			"Floor" .. id .. "_" .. layoutOrder,
			if flag then dims.RewardBossW else dims.RewardW,
			if flag then dims.RewardBossH else dims.RewardH,
			false
		)
		guiObject.LayoutOrder = layoutOrder
		table.insert(list, guiObject)
	end
	local clone = table.clone(dims)
	clone.ClaimW = if flag then dims.ClaimBossW else dims.ClaimW
	local instance = Challenges.claimButton(scope, {
		Dims = clone,
		Pending = data.Pending,
		Loaded = data.Loaded,
		OnClaim = data.OnClaim,
		Debug = data.Debug,
		Palette = palette,
	}, state, isFloor)
	local claim2 = instance:FindFirstChild("Claim")
	if claim2 and state2 ~= "Claim" then
		claim2.Active = false
		claim2.Interactable = false
		claim2.Selectable = false
	end
	if claim2 and (isLocked or isClaimed) then
		local guiObject
		if isLocked then
			guiObject = Art.Lock(scope, {
				Name = "Lock",
				Size = UDim2.fromOffset(dims.ButtonIcon, dims.ButtonIcon),
				ZIndex = Content + 6,
			})
		else
			guiObject = Art.Check(scope, {
				Name = "Check",
				Size = UDim2.fromOffset(dims.ButtonIcon, dims.ButtonIcon),
				ZIndex = Content + 6,
			})
		end
		guiObject.AnchorPoint = Vector2.new(0, 0.5)
		guiObject.Position = UDim2.new(0, 8, 0.5, 0)
		guiObject.Parent = claim2
	end
	local frame2 = scope:New("Frame")({
		Name = "ClaimRow",
		Position = UDim2.fromOffset(0, dims.TaskH + 8),
		Size = UDim2.new(1, 0, 0, math.max(yOffset, dims.ButtonH)),
		BackgroundTransparency = 1,
		ZIndex = Content + 2,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "Row",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Content + 2,
				[scope.Children] = {
					Parts.List(scope, { Padding = 12 }),
					scope:New("Frame")({
						Name = "RewardSlot",
						LayoutOrder = 1,
						Size = UDim2.fromOffset(xOffset, yOffset),
						BackgroundTransparency = 1,
						ZIndex = Content + 2,
						[scope.Children] = list,
					}),
					instance,
				},
			}),

			Parts.Inset(scope, {
				Name = "ClaimedOverlay",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(xOffset, yOffset),
				Visible = isClaimed,
				BackgroundColor3 = palette.PanelInset,
				BackgroundTransparency = 0.3,
				StrokeColor3 = palette.AccentSoft,
				StrokeThickness = 2,
				ZIndex = Content + 6,
			}),
			Art.Check(scope, {
				Name = "Check",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, xOffset / 2, 0.5, 0),
				Size = UDim2.fromOffset(dims.CheckSize, dims.CheckSize),
				Visible = isClaimed,
				ZIndex = Content + 7,
				Ring = scope:New("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.new(0, 0, 0),
					Thickness = 3,
				}),
			}),
			Parts.Inset(scope, {
				Name = "LockOverlay",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(xOffset, yOffset),
				Visible = isLocked,
				BackgroundColor3 = palette.PanelInset,
				BackgroundTransparency = 0.34,
				ZIndex = Content + 6,
				Children = {
					Art.Lock(scope, {
						Name = "Lock",
						Size = UDim2.fromOffset(dims.CheckSize, dims.CheckSize),
						ZIndex = Content + 7,
					}),
					scope:New("UIListLayout")({
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Fx",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Content + 5,
			}),
		},
	})
	if data.ClaimFx then
		data.ClaimFx.mount(frame2, state)
	end
	return {
		padding(scope, dims.ClaimPad),
		scope:New("Frame")({
			Name = "TaskBlock",
			Size = UDim2.new(1, 0, 0, dims.TaskH),
			BackgroundTransparency = 1,
			ZIndex = Content + 2,
			[scope.Children] = {
				Parts.List(scope, {
					Direction = Enum.FillDirection.Vertical,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = 2,
				}),
				Parts.Text(scope, {
					Name = "Kicker",
					LayoutOrder = 1,
					Text = claim.Kicker,
					Font = Theme.Menu.Fonts.Title,
					TextSize = dims.KickerSize,
					TextColor3 = palette.Accent,
					ZIndex = Content + 3,
				}),
				Parts.Text(scope, {
					Name = "Task",
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, dims.TaskSize + 4),
					Text = claim.Task,
					Font = Theme.Menu.Fonts.Button,
					TextSize = dims.TaskSize,
					TextColor3 = palette.HeaderText,
					ZIndex = Content + 3,
				}),
			},
		}),
		frame2,
	}
end

function Floors.Build(scope, state)
	local dims = state.Dims
	local config = state.Config
	local scrollingFrame = UIKit.ScrollList({
		scope = scope,
		Name = "FloorList",
		Size = UDim2.fromScale(1, 1),
		Padding = UDim.new(0, dims.RowGap),
		ContentPadding = dims.ListPad,
		Scale = state.Scale,
		ScrollBarThickness = dims.ScrollW,
		ScrollBarImageColor3 = state.Palette.ScrollThumb,
		ZIndex = Content + 1,
		Children = {
			scope:Computed(function(use, scope)
				local row = use(state.PlayerData).Row
				local selected = use(state.Selected)
				local result = {}
				for _, data in ipairs(View.FloorRows(row, config)) do
					table.insert(result, floorRow(scope, state, data, data.Floor == selected))
				end
				return result
			end),
		},
	})

	function state.ScrollToCurrent()
		local min = math.min(Rules.Current(Fusion.peek(state.PlayerData).Row, config), #config.Floors)
		local difference = #config.Floors - min
		local v = if state.Compact then 1 else 3
		local y = math.max(0, difference - v) * (dims.RowH + dims.RowGap)
		task.defer(function()
			if scrollingFrame.Parent then
				scrollingFrame.CanvasPosition = Vector2.new(0, y)
			end
		end)
	end
	local computed = scope:Computed(function(use)
		return if config.Floors[use(state.Selected)].Boss then dims.PanelBoss else dims.Panel
	end)
	local scopeComputed = scope:Computed(function(use)
		return if config.Floors[use(state.Selected)].Boss then dims.ClaimBoss else dims.Claim
	end)
	local region = state.Region("FloorPanel", computed, {
		scope:Computed(function(use, scope)
			return floorPanel(scope, state, use(state.Selected), use(state.PlayerData).Row)
		end),
	})
	local region2 = state.Region("ClaimCard", scopeComputed, {
		scope:Computed(function(use, scope)
			return claimCard(
				scope,
				state,
				use(state.Selected),
				use(state.PlayerData).Row,
				use(state.Claiming),
				use(state.Loaded)
			)
		end),
	})
	return {
		state.Region("FloorListRegion", dims.List, { scrollingFrame }),
		region,
		region2,
	}
end

return Floors