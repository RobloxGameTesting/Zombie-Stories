local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Art = require(script.Parent.Art)
local ClaimFx = require(script.Parent.ClaimFx)
local Palette = require(script.Parent.Palette)
local Parts = require(script.Parent.Parts)
local View = require(script.Parent.View)

local Challenges = {}

local Content = Theme.ZIndex.Content
local Play = Theme.Menu.NavigationColors.Play

local function sectionHeader(scope, dims, text, text2, textColor, layoutOrder, p)
	if p and p.RowStyle then
		local inset
		if text2 then
			inset = Parts.Inset(scope, {
				Name = "Reset",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, dims.ChipH),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = p.Palette.PanelInset,
				Corner = 6,
				Children = {
					Parts.List(scope, { Padding = 5 }),
					scope:New("UIPadding")({ PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
					p.RowStyle.TimerIcon(scope, dims.ChipIcon, textColor),
					Parts.Text(scope, {
						Name = "Label",
						LayoutOrder = 2,
						Text = text2,
						TextSize = dims.ChipSize,
						TextColor3 = textColor,
					}),
				},
			})
		end

		return Parts.Inset(scope, {
			Name = "Header_" .. text,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, dims.SectionH),
			BackgroundTransparency = 1,
			Children = {
				Parts.List(scope, { Padding = dims.Gap }),
				Parts.Text(scope, {
					Name = "Title",
					LayoutOrder = 1,
					Text = text,
					TextSize = dims.SectionSize,
					Font = Theme.Menu.Fonts.Title,
					TextColor3 = Theme.Menu.Accent,
					Outline = 1,
				}),
				inset,
				p.RowStyle.Divider(scope),
			},
		})
	end
	return scope:New("Frame")({
		Name = "Header_" .. text,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, dims.SectionH),
		BackgroundTransparency = 1,
		ZIndex = Content + 1,
		[scope.Children] = {
			Parts.Text(scope, {
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Text = text,
				TextSize = dims.SectionSize,
				Outline = 1,
			}),
			Parts.Chip(scope, {
				Name = "Meta",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				Height = dims.ChipH,
				Text = text2,
				TextSize = dims.ChipSize,
				TextColor3 = textColor,
			}),
		},
	})
end

local function rewardBox(scope, data, reward, id)
	local dims = data.Dims
	if reward.Kind == "Item" then
		local hover = Parts.HoverTooltip(scope, data, reward.ItemId)
		if data.Debug then
			data.Debug.Register("RewardHover", id, { Hover = hover })
		end
		local item = ItemData.List[reward.ItemId]
		local stock = ItemData.RarityColors[item and item.Rarity] or ItemData.RarityColors.Stock
		local text = string.upper(item and item.Name or tostring(reward.ItemId))
		if item and item.Rarity == "Outfit" then
			text = "SKIN: " .. text
		end

		local rewardNameLines = dims.RewardNameLines or 1
		local yOffset = rewardNameLines * (dims.RewardName + 2)
		local image = Art.ItemIcon(reward.ItemId)
		local result = scope:New(image and "ImageLabel" or "ViewportFrame")({
			Name = image and "ItemIcon" or "Model",
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -(yOffset + 6)),
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = if image then Enum.ScaleType.Fit else nil,
			ZIndex = Content + 3,
		})
		if item and not image then
			Parts.ItemPreview(data.UI, reward.ItemId, result)
		end
		return Parts.Inset(scope, {
			Name = "Reward",
			Size = UDim2.new(0, dims.RewardW, 1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Gradient = ColorSequence.new(stock.Back, stock.Dark or stock.Back),
			StrokeColor3 = stock.Main,
			StrokeThickness = 3,
			ZIndex = Content + 2,
			Children = {
				Parts.HoverArea(scope, hover, Content + 5),
				result,
				Parts.Text(scope, {
					Name = "ItemName",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -3),
					Size = UDim2.new(1, -6, 0, yOffset),
					Text = text,
					TextSize = dims.RewardName,
					TextWrapped = rewardNameLines > 1,
					MaxTextSize = if rewardNameLines > 1 then dims.RewardName else nil,
					TextColor3 = stock.Main,
					TextXAlignment = Enum.TextXAlignment.Center,
					Outline = 1,
					ZIndex = Content + 4,
				}),
			},
		})
	end
	local isZBucks = reward.Kind == "ZBucks"
	local palette = data.Palette or Palette
	local art = data.Art or Art
	local children = {
		Parts.List(scope, {
			Direction = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = 2,
		}),
		if isZBucks
			then art.ZGlyph(scope, {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.RewardW - 8, dims.RewardIcon),
				TextSize = dims.RewardZ,
				ZIndex = Content + 3,
			})
			else (art.Snowflake or art.Candy)(scope, {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.RewardIcon, dims.RewardIcon),
				Height = dims.RewardIcon,
				SlotLabels = data.SlotLabels,
				ZIndex = Content + 3,
			}),
		Parts.Text(scope, {
			Name = "Amount",
			LayoutOrder = 2,
			Text = reward.Text,
			TextSize = dims.RewardAmount,
			TextColor3 = if isZBucks then palette.ZText else palette.Ice or palette.Accent,
			Outline = 1,
			OutlineColor = if isZBucks then palette.ZStroke else nil,
			ZIndex = Content + 3,
		}),
	}
	return Parts.Inset(scope, {
		Name = "Reward",
		Size = UDim2.new(0, dims.RewardW, 1, 0),
		StrokeColor3 = palette.Border,
		BackgroundColor3 = if data.Palette then palette.PanelInset else nil,
		StrokeThickness = 2,
		ZIndex = Content + 2,
		Children = children,
	})
end

local function statusLabel(scope, data, gui, locked)
	local dims = data.Dims
	local color = if locked then data.Palette.Locked else Theme.Menu.Positive
	local v = dims.ClaimSize + 4
	return Parts.Inset(scope, {
		Name = "Status",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = if locked then 0 else 1,
		BackgroundColor3 = data.Palette.PanelInset,
		StrokeColor3 = if locked then data.Palette.Border else nil,
		StrokeThickness = 1,
		ZIndex = Content + 2,
		Children = {
			Parts.List(scope, { Padding = 6, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
			if locked
				then scope:New("ImageLabel")({
					Name = "Lock",
					Image = data.RowStyle.LockImage,
					Size = UDim2.fromOffset(v, v),
					BackgroundTransparency = 1,
					ImageColor3 = color,
					ScaleType = Enum.ScaleType.Fit,
				})
				else Art.Check(scope, { Plain = true, Size = UDim2.fromOffset(v, v) }),
			Parts.Text(scope, {
				Name = "Label",
				LayoutOrder = 2,
				Text = if locked then gui.Button.Text else "CLAIMED",
				TextSize = dims.ClaimSize,
				TextColor3 = color,
			}),

			if gui.Reward.CrateText then Parts.Text(scope, {
				Name = "Crates",
				LayoutOrder = 3,
				Text = gui.Reward.CrateText,
				TextSize = dims.RewardName,
				TextColor3 = Palette.Accent,
				Outline = 1,
				ZIndex = Content + 3,
			}) else nil,
		},
	})
end

local function claimButton(scope, data, gui, shouldAnimate)
	local dims = data.Dims
	local palette = gui.Button.Palette or data.Palette or Palette
	local flag = gui.Button.State == "Claim" and not shouldAnimate
	local function press()
		if flag then
			return data.OnClaim(gui)
		end
	end
	if data.Debug then
		data.Debug.Register("Claim", gui.Id, { Press = if flag then press else nil })
	end
	return scope:New("Frame")({
		Name = "ClaimSlot",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(dims.ClaimW, dims.ButtonH),
		BackgroundTransparency = 1,
		ZIndex = Content + 3,
		[scope.Children] = {
			if data.RowStyle and (gui.Claimed or gui.Locked or shouldAnimate)
				then statusLabel(scope, data, gui, gui.Locked)
				else nil,

			if data.RowStyle and (gui.Locked or gui.Claimed) and not shouldAnimate then nil else UIKit.CategoryButton({
				scope = scope,
				Name = "Claim",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Text = shouldAnimate and "CLAIMING" or gui.Button.Text,
				TextMaxSize = dims.ClaimSize,
				Disabled = not flag or scope:Computed(function(use)
					return use(data.Pending)
						or not use(data.Loaded)
						or data.RowStyle ~= nil and use(data.Claiming) ~= nil
				end),

				AccentColor3 = Play.Accent,
				UnselectedBackgroundColor3 = Color3.new(1, 1, 1),
				UnselectedBackgroundTransparency = 0,
				UnselectedStrokeColor3 = Play.Accent,
				UnselectedTextColor3 = Color3.new(1, 1, 1),
				DisabledBackgroundColor3 = Color3.new(1, 1, 1),
				DisabledBackgroundTransparency = 0,
				DisabledStrokeColor3 = palette.InsufficientStroke,
				DisabledTextColor3 = palette.Muted,
				GradientColor = if flag then Play.Gradient else palette.ButtonGradient,
				ZIndex = Content + 3,
				OnClick = press,
				Children = { scope:New("UIScale")({ Name = "Squash" }) },
			}),
		},
	})
end

local function scopePill(scope, dims, scope2, scale)
	local textColor = if scope2 == "No Mercy" then Palette.Accent else Palette.SecondaryText
	local texts = {}
	for layoutOrder, text in string.split(scope2, " ") do
		table.insert(
			texts,
			Parts.Text(scope, {
				Name = "Word" .. layoutOrder,
				LayoutOrder = layoutOrder,
				Text = text,
				Font = Theme.Menu.Fonts.Title,
				TextSize = dims.ChipSize,
				TextColor3 = textColor,
				ZIndex = Content + 4,
			})
		)
	end

	local function gap(currentScale): UDim -- 1 equivalent call inferred from this helper
		return UDim.new(0, math.max(math.round(dims.ChipSize / 4), math.ceil(2 / math.max(currentScale, 0.01))))
	end
	return Parts.Chip(scope, {
		Name = "Scope",
		LayoutOrder = 2,
		Height = dims.RowTitle + 4,
		Pill = true,
		PadX = dims.RowPad,
		Text = "",
		Font = Theme.Menu.Fonts.Title,
		TextSize = dims.ChipSize,
		TextColor3 = textColor,
		StrokeColor3 = if scope2 == "No Mercy" then Palette.Accent else Palette.Secondary,
		StrokeThickness = if scale
			then scope:Computed(function(use)
				return 1 / math.max(use(scale), 0.01)
			end)
			else 1,

		ZIndex = Content + 3,
		Children = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = if scale
					then scope:Computed(function(use)
						return gap(use(scale))
					end)
					else gap(1), -- inferred equivalent call
			}),

			texts,
		},
	})
end

local function progressLine(scope, data, data2)
	local dims = data.Dims
	return scope:New("Frame")({
		Name = "ProgressLine",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, dims.BarSize + 4),
		BackgroundTransparency = 1,
		[scope.Children] = {
			Parts.List(scope, { Padding = 10 }),
			UIKit.ProgressBar({
				scope = scope,
				Name = "Progress",
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.BarW, dims.BarH),
				Value = data2.Current,
				Max = data2.Goal,
				FillColor3 = data.Palette.Accent,
				CompleteColor3 = Play.Accent,
			}),
			Parts.Text(scope, {
				Name = "Count",
				LayoutOrder = 2,
				Text = View.FormatInteger(data2.Current) .. " / " .. View.FormatInteger(data2.Goal),
				TextSize = dims.BarSize,
				TextColor3 = if data2.Locked then data.Palette.Locked else Theme.Menu.Text,
			}),
		},
	})
end

local function row(scope, data, data2, layoutOrder, claiming)
	local dims = data.Dims
	local palette = data.Palette or Palette
	local columnGap = dims.ColumnGap or 14
	local flag = data2.Current >= data2.Goal

	local shouldAnimate = ClaimFx.ShouldAnimate(data2, claiming)
	local v = data2.Claimed and not shouldAnimate
	local strokeColor
	if data2.Locked then
		strokeColor = palette.Border
	elseif v then
		strokeColor = Theme.Menu.AccentSoft
	elseif flag then
		strokeColor = palette.Accent
	else
		strokeColor = palette.Border
	end
	if v and data.Debug then
		data.Debug.Register("Claim", data2.Id, nil)
		data.Debug.Log("ClaimSkipped", { Id = data2.Id, Static = true })
	end

	local visible = v and not data.RowStyle
	local rewardBox2 = rewardBox(scope, data, data2.Reward, data2.Id)
	local frame = scope:New("Frame")({
		Name = "Goal_" .. data2.Id,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, dims.RowH),
		BackgroundTransparency = 1,
		ZIndex = Content + 1,
		[scope.Children] = {
			Parts.Inset(scope, {
				Name = "Row",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = if data2.Locked then palette.PanelInset else palette.Panel,
				StrokeColor3 = strokeColor,
				StrokeThickness = 2,
				ZIndex = Content + 1,
				Children = {
					scope:New("UIGradient")({ Color = palette.PanelShade, Rotation = 90 }),
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0, dims.RowPad),
						PaddingBottom = UDim.new(0, dims.RowPad),
						PaddingLeft = UDim.new(0, dims.RowPad),
						PaddingRight = UDim.new(0, dims.RowPad),
					}),
					Parts.List(scope, { Padding = columnGap }),

					scope:New(data2.Locked and "CanvasGroup" or "Frame")({
						GroupTransparency = if data2.Locked then 0.45 else nil,
						Name = "RewardSlot",
						LayoutOrder = 1,
						Size = UDim2.new(0, dims.RewardW, 1, 0),
						BackgroundTransparency = 1,
						ZIndex = Content + 2,
						[scope.Children] = { rewardBox2 },
					}),
					scope:New("Frame")({
						Name = "Middle",
						LayoutOrder = 2,
						Size = UDim2.new(1, -(dims.RewardW + dims.ClaimW + 2 * columnGap), 1, 0),
						BackgroundTransparency = 1,
						ZIndex = Content + 2,
						[scope.Children] = {
							Parts.List(scope, {
								Direction = Enum.FillDirection.Vertical,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								Padding = 6,
							}),
							scope:New("Frame")({
								Name = "TitleRow",
								LayoutOrder = 1,
								Size = UDim2.new(1, 0, 0, math.max(dims.RowTitle + 4, dims.ChipH)),
								BackgroundTransparency = 1,
								ZIndex = Content + 2,
								[scope.Children] = {
									Parts.List(scope, { Padding = dims.RowPad }),

									Parts.Text(scope, {
										Name = "Title",
										LayoutOrder = 1,
										Size = UDim2.fromScale(0, 1),
										AutomaticSize = Enum.AutomaticSize.X,
										Text = data2.Title,
										TextColor3 = if data2.Locked
											then palette.Locked
											elseif data.RowStyle then Theme.Menu.Text
											else nil,

										TextSize = dims.RowTitle,
										Outline = 1,
										Children = {
											scope:New("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Shrink }),
										},
									}),
									if data2.Scope then scopePill(scope, dims, data2.Scope, data.Scale) else nil,
								},
							}),
							if data.RowStyle then progressLine(scope, data, data2) else Parts.Bar(scope, {
								Name = "Progress",
								LayoutOrder = 2,
								Size = UDim2.new(1, 0, 0, dims.BarH),
								Fraction = data2.Current / data2.Goal,
								FillColor3 = if flag then Theme.Menu.Positive else palette.Accent,
								Text = View.FormatInteger(data2.Current) .. " / " .. View.FormatInteger(data2.Goal),
								TextSize = dims.BarSize,
							}),
						},
					}),
					if visible then nil else claimButton(scope, data, data2, shouldAnimate),
				},
			}),

			if data.RowStyle
				then nil
				else Parts.Inset(scope, {
					Name = "ClaimedOverlay",
					Size = UDim2.fromScale(1, 1),
					Visible = visible,
					BackgroundColor3 = Palette.PanelInset,
					BackgroundTransparency = 0.3,
					StrokeColor3 = Theme.Menu.AccentSoft,
					StrokeThickness = 2,
					ZIndex = Content + 6,
				}),
			Art.Check(scope, {
				Name = "Check",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = if data.RowStyle
					then UDim2.new(0, dims.RowPad + dims.RewardW / 2, 0.5, 0)
					else UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(dims.CheckSize, dims.CheckSize),
				Visible = visible,
				ZIndex = Content + 7,
				Ring = scope:New("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.new(0, 0, 0),
					Thickness = 3,
				}),
			}),
			scope:New("Frame")({
				Name = "Fx",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Content + 5,
			}),
		},
	})
	if data.Debug and data.RowStyle then
		frame:SetAttribute("Fraction", data2.Current / data2.Goal)
		frame:SetAttribute("Locked", data2.Locked == true)
		frame:SetAttribute("Section", data2.Kind == "Daily" and "DAILY" or "EVENT")
	end
	if data.ClaimFx then
		data.ClaimFx.mount(frame, data2)
	end
	return frame
end

local function emptyState(scope, dims, layoutOrder, p)
	if p and p.RowStyle then
		return Parts.Inset(scope, {
			Name = "Empty",
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, dims.EmptyH),
			StrokeColor3 = p.Palette.Border,
			BackgroundColor3 = p.Palette.PanelInset,
			Children = {
				Parts.List(scope, { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = 12 }),
				Art.Check(scope, { Plain = true, Size = UDim2.fromOffset(dims.SectionH, dims.SectionH) }),
				Parts.Text(scope, {
					Name = "Label",
					LayoutOrder = 2,
					Text = "ALL DAILY GOALS CLAIMED",
					TextColor3 = Theme.Menu.Positive,
					Font = Theme.Menu.Fonts.Title,
					TextSize = dims.EmptySize,
					Outline = 1,
				}),
			},
		})
	end
	return Parts.Inset(scope, {
		Name = "Empty",
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, dims.EmptyH),
		BackgroundTransparency = 0.15,
		ZIndex = Content + 1,
		Children = {
			Parts.Text(scope, {
				Size = UDim2.new(1, -32, 1, 0),
				Position = UDim2.fromOffset(16, 0),
				Text = "No candy goals are active today. Check back after the reset.",
				Font = Theme.Menu.Fonts.Title,
				TextSize = dims.EmptySize,
				TextColor3 = Palette.Muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextWrapped = true,
			}),
		},
	})
end

local function endedNotice(scope, dims)
	return Parts.Inset(scope, {
		Name = "EndedNotice",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, dims.EmptyH),
		BackgroundTransparency = 0.15,
		ZIndex = Content + 1,
		Children = {
			Parts.Text(scope, {
				Size = UDim2.new(1, -32, 1, 0),
				Position = UDim2.fromOffset(16, 0),
				Text = "The event has ended and goals no longer progress. Claim what you've earned before the shop closes.",
				Font = Theme.Menu.Fonts.Title,
				TextSize = dims.EmptySize,
				TextColor3 = Palette.Muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextWrapped = true,
			}),
		},
	})
end

function Challenges.Build(scope, data)
	local dims = data.Dims
	local config = data.Config

	local computed = scope:Computed(function(use)
		return math.floor(use(data.Now) / config.SecondsPerDay)
	end)
	local text = scope:Computed(function(use)
		return "◷ " .. View.FormatDuration(View.DailyResetIn(config, use(data.Now)))
	end)

	local flag = #config.PumpkinRank.Costs == 0 and config.Drops.DailyCap > 0
	local scopeComputed = scope:Computed(function(use)
		return View.DailyCap(config, use(data.Row), use(data.Now))
	end)
	local scopeText = scope:Computed(function(use): string
		local result = use(scopeComputed)
		return string.format(
			"DAILY: %s / %s %s",
			View.FormatInteger(result.Count),
			View.FormatInteger(result.Cap),
			string.upper(config.CurrencyName or "COINS")
		)
	end)
	local textColor = scope:Computed(function(use)
		return if use(scopeComputed).Locked then Palette.LockedText else Palette.Accent
	end)
	return {
		scope:Computed(function(use, scope)
			local playerData = use(data.PlayerData)
			local result = use(computed)
			local isGrace = use(data.Phase) == "Grace"
			local list = View.TrailRows(config, playerData)
			local list2 = View.DailyRows(config, playerData, result * config.SecondsPerDay)
			local claiming = use(data.Claiming)
			local claimedCount = View.ClaimedCount(list)

			local v = 0
			for _, item in ipairs(list) do
				if item.Claimed and ClaimFx.ShouldAnimate(item, claiming) then
					v = 1
				end
			end
			local scopeComputed = scope:Computed(function(use)
				return if use(data.ClaimLanded) then claimedCount else claimedCount - v
			end)
			local instances = {
				scope:New("Frame")({
					Name = "Trail",
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					[scope.Children] = {
						Parts.List(scope, { Direction = Enum.FillDirection.Vertical, Padding = dims.SectionGap }),
						sectionHeader(
							scope,
							dims,
							config.Window and config.Window.TrailTitle or "CANDY TRAIL",
							scope:Computed(function(use)
								return string.format("%d / %d CLAIMED", use(scopeComputed), #list)
							end),
							scope:Computed(function(use)
								return if use(scopeComputed) > 0 then Theme.Menu.Positive else Palette.Accent
							end),
							0
						),
					},
				}),
			}
			local instance = instances[1]
			for i, item in ipairs(list) do
				row(scope, data, item, i, claiming).Parent = instance
			end

			if #list == 0 then
				table.remove(instances, 1)
				instance:Destroy()
			end

			if isGrace then
				table.insert(instances, 1, endedNotice(scope, dims))
				return instances
			end
			local frame = scope:New("Frame")({
				Name = "Daily",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				[scope.Children] = {
					Parts.List(scope, { Direction = Enum.FillDirection.Vertical, Padding = dims.SectionGap }),
					sectionHeader(scope, dims, "DAILY GOALS", text, Palette.Accent, -1),
					if flag then Parts.Chip(scope, {
						Name = "DailyCap",
						LayoutOrder = 0,
						Height = dims.ChipH,
						Text = scopeText,
						TextSize = dims.ChipSize,
						TextColor3 = textColor,
					}) else nil,
				},
			})

			table.insert(instances, frame)
			for i, item in ipairs(list2) do
				row(scope, data, item, i, claiming).Parent = frame
			end
			if #list2 == 0 then
				emptyState(scope, dims, 1).Parent = frame
			end
			return instances
		end),
	}
end

Challenges.rewardBox = rewardBox
Challenges.claimButton = claimButton
Challenges.SectionHeader = sectionHeader
Challenges.RewardBox = rewardBox
Challenges.ClaimButton = claimButton
Challenges.Row = row
Challenges.EmptyState = emptyState
return Challenges