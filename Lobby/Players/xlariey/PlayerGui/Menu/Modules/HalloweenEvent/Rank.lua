local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Art = require(script.Parent.Art)
local Palette = require(script.Parent.Palette)
local Parts = require(script.Parent.Parts)
local RankFx = require(script.Parent.RankFx)
local View = require(script.Parent.View)

local Rank = {}

local Content = Theme.ZIndex.Content
local Play = Theme.Menu.NavigationColors.Play
local outfit = ItemData.RarityColors.Outfit
	or { Main = Color3.fromRGB(239, 255, 55), Back = Color3.fromRGB(47, 50, 10) }
local color = Color3.fromRGB(62, 142, 71)

local function nextTag(scope, dims, text, backgroundColor)
	return Parts.Chip(scope, {
		Name = "NextTag",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0),
		Height = dims.TagH,
		Pill = true,
		PadX = 7,
		BackgroundColor3 = backgroundColor or Palette.Accent,
		Text = text,
		Font = Theme.Menu.Fonts.Title,
		TextSize = dims.TagSize,
		TextColor3 = Palette.PanelInset,
		ZIndex = Content + 8,
	})
end

local function dailyCap(scope, data, row)
	local dims = data.Dims
	local computed = scope:Computed(function(use)
		return View.DailyCap(data.Config, row, use(data.Now))
	end)
	local visible = scope:Computed(function(use)
		return use(computed).Locked
	end)
	local udim = UDim2.fromOffset(dims.ChipSize + 4, dims.ChipSize + 4)
	return Parts.Inset(scope, {
		Name = "DailyCap",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, dims.ChipH),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Gradient = Palette.ButtonGradient,
		Corner = dims.ChipH,
		ZIndex = Content + 3,
		Children = {
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = scope:Computed(function(use)
					return if use(visible) then Palette.InsufficientStroke else Palette.CandyStroke
				end),
				Thickness = 1,
			}),
			Parts.List(scope, { Padding = 5 }),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 10),
			}),
			scope:New("Frame")({
				Name = "Candy",
				LayoutOrder = 1,
				Size = udim,
				Visible = scope:Computed(function(use)
					return not use(visible)
				end),
				BackgroundTransparency = 1,
				ZIndex = Content + 4,
				[scope.Children] = Art.Candy(scope, { Size = UDim2.fromScale(1, 1), ZIndex = Content + 4 }),
			}),
			Art.Lock(scope, {
				LayoutOrder = 1,
				Size = udim,
				Visible = visible,
				Color = Palette.LockedText,
				ZIndex = Content + 4,
			}),
			Parts.Text(scope, {
				Name = "Label",
				LayoutOrder = 2,
				Text = scope:Computed(function(use)
					return View.DailyCapText(use(computed))
				end),
				TextSize = dims.ChipSize,
				TextColor3 = scope:Computed(function(use)
					return if use(visible) then Palette.LockedText else Palette.HeaderText
				end),
				ZIndex = Content + 4,
			}),
		},
	})
end

local function header(scope, data, text, row)
	local dims = data.Dims
	local config = data.Config

	return scope:New("Frame")({
		Name = "Header",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, dims.Badge),
		BackgroundTransparency = 1,
		ZIndex = Content + 2,
		[scope.Children] = {
			Parts.List(scope, { Padding = dims.RankGap }),
			Parts.Inset(scope, {
				Name = "Badge",
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.Badge, dims.Badge),
				Corner = dims.Badge,
				StrokeColor3 = Palette.Accent,
				StrokeThickness = 3,
				Children = {
					scope:New("UIGradient")({
						Color = ColorSequence.new(Color3.fromRGB(46, 34, 80), Palette.PanelInset),
						Rotation = 90,
					}),
					Parts.List(scope, {
						Direction = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = 1,
					}),
					Art.Pumpkin(scope, {
						Name = "Icon",
						Size = UDim2.fromOffset(math.floor(dims.Badge * 0.36), math.floor(dims.Badge * 0.3)),
						ZIndex = Content + 3,
					}),
					Parts.Text(scope, {
						Name = "Number",
						LayoutOrder = 2,
						Text = tostring(text),
						Font = Theme.Menu.Fonts.Title,
						TextSize = dims.BadgeNum,
						TextColor3 = Color3.new(1, 1, 1),
						Outline = 2,
						ZIndex = Content + 3,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Info",
				LayoutOrder = 2,
				Size = UDim2.new(1, -(dims.Badge + dims.RankGap), 1, 0),
				BackgroundTransparency = 1,
				ZIndex = Content + 2,
				[scope.Children] = {
					Parts.List(scope, {
						Direction = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = if data.Compact then 4 else 10,
					}),
					Parts.Text(scope, {
						Name = "Title",
						LayoutOrder = 1,
						Text = string.format("ECLIPSE RANK %d / %d", text, #config.PumpkinRank.Costs),
						Font = Theme.Menu.Fonts.Title,
						TextSize = dims.RankTitle,
						Outline = 2,
					}),
					dailyCap(scope, data, row),
				},
			}),
		},
	})
end

local capBox

local function rewardFrame(scope, p, reward, layoutOrder)
	local dims = p.Dims

	local function label(text, value: number?)
		return Parts.Text(scope, {
			Name = "Label",
			LayoutOrder = 2,
			Size = UDim2.new(1, -(value or 4), 0, dims.TileFrameLabel + 2),
			Text = text,
			TextSize = dims.TileFrameLabel,
			MaxTextSize = dims.TileFrameLabel,
			MinTextSize = 1,
			TextColor3 = Palette.SecondaryText,
			TextXAlignment = Enum.TextXAlignment.Center,
			Outline = 1,
			ZIndex = Content + 5,
		})
	end
	if reward.Kind == "Charm" then
		return capBox(scope, dims, layoutOrder, {
			Name = "Charm",
			Size = UDim2.fromOffset(dims.TileCharmFrameW, dims.TileFrame),
			StrokeThickness = dims.TileFrameStroke,
			Icon = Art.Charm(scope, {
				Name = "Icon",
				Image = Art.CharmImage(reward.CharmItemId),
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.TileFrameIcon, dims.TileFrameIcon),
				ZIndex = Content + 5,
			}),
			Label = label(Art.CharmName(reward.CharmItemId) or ""),
		})
	elseif reward.Kind == "Crate" then
		local lootBox = ItemData.LootBoxes[reward.CrateId] or {}
		local rarityColor = ItemData.RarityColors[lootBox.Tier] or {}
		return capBox(scope, dims, layoutOrder, {
			Name = "Crate" .. layoutOrder,
			Size = UDim2.fromOffset(dims.TileCrateFrameW, dims.TileFrame),
			StrokeThickness = dims.TileFrameStroke,
			Stroke = rarityColor.Main,
			Icon = scope:New("ImageLabel")({
				Name = "Icon",
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.TileFrameIcon, dims.TileFrameIcon),
				BackgroundTransparency = 1,
				Image = lootBox.ImageId or "",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = Content + 5,
				[scope.Children] = {
					Parts.Text(scope, {
						Name = "Count",
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.fromScale(1, 1),
						Text = reward.Text,
						Font = Theme.Menu.Fonts.Title,
						TextSize = dims.TileFrameLabel + 1,
						TextColor3 = Color3.new(1, 1, 1),
						Outline = 1,
						ZIndex = Content + 6,
					}),
				},
			}),
			Label = label(string.upper(lootBox.Slot or "")),
		})
	elseif reward.Kind == "Discount" then
		return capBox(scope, dims, layoutOrder, {
			Name = "Discount",
			Size = UDim2.fromOffset(dims.TileDiscountFrameW, dims.TileFrame),
			StrokeThickness = dims.TileFrameStroke,
			Icon = Parts.Text(scope, {
				Name = "Percent",
				LayoutOrder = 1,
				Size = UDim2.new(1, -4, 0, dims.TileFrameIcon),
				Text = reward.Percent .. "% OFF",
				Font = Theme.Menu.Fonts.Title,
				TextSize = dims.TileFrameZ,
				MaxTextSize = dims.TileFrameZ,
				MinTextSize = 1,
				TextColor3 = Palette.Gold,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = Content + 5,
			}),
			Label = label("EVENT SHOP", 2),
		})
	end
	return capBox(scope, dims, layoutOrder, {
		Name = "ZBucks",
		Size = UDim2.fromOffset(dims.TileFrame, dims.TileFrame),
		StrokeThickness = dims.TileFrameStroke,
		Icon = Art.ZGlyph(scope, {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(dims.TileFrame - 6, dims.TileFrameIcon),
			TextSize = dims.TileFrameZ,
			ZIndex = Content + 5,
		}),
		Label = Parts.Chip(scope, {
			Name = "Amount",
			LayoutOrder = 2,
			Height = dims.TileFrameLabel + 4,
			PadX = 3,
			Text = reward.Text,
			TextSize = dims.TileFrameLabel,
			TextColor3 = Palette.ZText,
			ZIndex = Content + 5,
		}),
	})
end

local function rewardIcons(scope, data, rankTile, flag)
	local dims = data.Dims
	local list = {
		Parts.List(scope, {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = dims.TileFrameGap,
		}),
	}
	for i, reward in ipairs(rankTile.Rewards) do
		table.insert(list, rewardFrame(scope, data, reward, i))
	end
	return scope:New("CanvasGroup")({
		Name = "Rewards",
		LayoutOrder = 2,
		Position = UDim2.fromOffset(0, dims.TileFrameTop),
		Size = UDim2.new(1, 0, 1, -(dims.TileFrameTop + dims.TileFrameBottom)),
		BackgroundTransparency = 1,
		GroupTransparency = if flag then 0.45 else 0,
		ZIndex = Content + 4,
		[scope.Children] = list,
	})
end

local function rankTile(scope, data, rankTile2, contribution, justRanked)
	local dims = data.Dims
	local isReached = rankTile2.Status == "Reached"
	local isNext = rankTile2.Status == "Next"
	local textColor = if isReached or isNext then Color3.new(1, 1, 1) else Palette.Muted
	local flag = justRanked == rankTile2.Rank
	return Parts.Inset(scope, {
		Name = "Rank" .. rankTile2.Rank,
		LayoutOrder = rankTile2.Rank,
		BackgroundColor3 = if isReached then Color3.new(1, 1, 1) else Palette.PanelInset,
		Gradient = if isReached then Palette.SelectedTabFill else nil,
		ZIndex = Content + 3,
		Children = {
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = if flag then Theme.Menu.AccentCyan
					elseif isReached or isNext then Palette.Accent
					else Palette.Border,
				Thickness = if flag then 3 else 2,
			}),
			scope:New("Frame")({
				Name = "Body",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Content + 4,
				[scope.Children] = {
					Parts.Text(scope, {
						Name = "Name",
						LayoutOrder = 1,
						Position = UDim2.fromOffset(dims.TileNameX, dims.TileNameY),
						Text = "RANK " .. rankTile2.Rank,
						Font = Theme.Menu.Fonts.Title,
						TextSize = dims.TileRankName,
						TextColor3 = textColor,
						Outline = 1,
						ZIndex = Content + 4,
					}),
					rewardIcons(scope, data, rankTile2, not (isReached or isNext)),
				},
			}),

			scope:New("Frame")({
				Name = "Overlay",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Content + 7,
				[scope.Children] = {
					if isNext then nextTag(scope, dims, "NEXT") else nil,
					if isNext
						then scope:New("Frame")({
							Name = "Progress",
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.new(0.5, 0, 1, -4),
							Size = UDim2.new(1, -8, 0, 4),
							BackgroundColor3 = Palette.Track,
							BorderSizePixel = 0,
							ZIndex = Content + 7,
							[scope.Children] = {
								Parts.Corner(scope, 2),
								scope:New("Frame")({
									Name = "Fill",
									Size = UDim2.fromScale(contribution.Contributed / contribution.Cost, 1),
									BackgroundColor3 = Palette.Accent,
									BorderSizePixel = 0,
									ZIndex = Content + 8,
									[scope.Children] = { Parts.Corner(scope, 2) },
								}),
							},
						})
						else nil,

					if isReached then Art.Check(scope, {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -3, 0, 3),
						Size = UDim2.fromOffset(dims.Check, dims.Check),
						ZIndex = Content + 8,
					}) else nil,
				},
			}),
		},
	})
end

function capBox(scope, dims, layoutOrder, props)
	return Parts.Inset(scope, {
		Name = props.Name,
		LayoutOrder = layoutOrder,
		Size = props.Size or UDim2.fromOffset(dims.CapBox, dims.CapBox),
		BackgroundColor3 = if props.Gradient then Color3.new(1, 1, 1) else Palette.PanelInset,
		Gradient = props.Gradient,
		StrokeColor3 = props.Stroke or Palette.Border,
		StrokeThickness = props.StrokeThickness or 2,
		ZIndex = Content + 4,
		Children = {
			Parts.List(scope, {
				Direction = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = 2,
			}),
			props.Icon,
			props.Label,
		},
	})
end

local function outfitPreview(scope, data, size)
	local props = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
	local exclusiveOutfitItemId = data.Config.PumpkinRank.ExclusiveOutfitItemId
	local image = Art.ItemIcon(exclusiveOutfitItemId)
	if image then
		return scope:New("ImageLabel")({
			Name = "Model",
			AnchorPoint = props.AnchorPoint,
			Position = props.Position,
			Size = size,
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = Content + 5,
		})
	end
	if ItemData.List[exclusiveOutfitItemId] and data.UI.setupItemPreview then
		local viewportFrame = scope:New("ViewportFrame")({
			Name = "Model",
			AnchorPoint = props.AnchorPoint,
			Position = props.Position,
			Size = size,
			BackgroundTransparency = 1,
			ZIndex = Content + 5,
		})
		Parts.ItemPreview(data.UI, exclusiveOutfitItemId, viewportFrame)
		return viewportFrame
	end

	return nil
end

local function shimmer(scope)
	return scope:New("Frame")({
		Name = "Shimmer",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = Content + 3,
		[scope.Children] = {
			Parts.Corner(scope),
			scope:New("UIGradient")({
				Rotation = 20,
				Offset = Vector2.new(-1, 0),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.42, 1),
					NumberSequenceKeypoint.new(0.5, 0.8),
					NumberSequenceKeypoint.new(0.58, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		},
	})
end

local function capstone(scope, data, data2, justRanked, p)
	local hover = Parts.HoverTooltip(scope, data, data.Config.PumpkinRank.ExclusiveOutfitItemId)
	if data.Debug then
		data.Debug.Register("RankOutfit", 1, { Hover = hover })
	end
	local dims = data.Dims
	local config = data.Config
	local isReached = data2.Status == "Reached"
	local isNext = data2.Status == "Next"
	local rankReward = config.PumpkinRank.RankRewards[data2.Rank] or {}
	local color = if isReached then Theme.Menu.Positive elseif isNext then Palette.Accent else Palette.Muted
	local text = View.OutfitTitle(config)
	local v = if rankReward.CharmItemId then 2 else 1
	local xOffset = v * dims.CapBox + (v - 1) * dims.CapBoxGap

	local textLabel = scope:New("TextLabel")({
		Name = "Title",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, dims.CapTitle + 2),
		BackgroundTransparency = 1,
		Text = text,
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = dims.CapTitle,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = Theme.ZIndex.Content + 2,
		[scope.Children] = {
			scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
			scope:New("UITextSizeConstraint")({ MaxTextSize = dims.CapTitle, MinTextSize = 6 }),
		},
	})
	return Parts.Inset(scope, {
		Name = "Rank10",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, dims.CapH),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Gradient = if isReached then Palette.CapstoneReached else Palette.CapstoneLocked,
		GradientRotation = 20,
		ZIndex = Content + 3,
		Children = {
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = if justRanked == data2.Rank
					then Theme.Menu.AccentCyan
					elseif isReached then Palette.Gold
					else Palette.Accent,
				Thickness = 3,
			}),
			p,
			scope:New("Frame")({
				Name = "Content",
				Position = UDim2.fromOffset(dims.CapPad, dims.CapPad),
				Size = UDim2.new(1, -2 * dims.CapPad, 1, -2 * dims.CapPad),
				BackgroundTransparency = 1,
				ZIndex = Content + 4,
				[scope.Children] = {
					Parts.List(scope, { Padding = dims.CapGap }),
					Parts.Inset(scope, {
						Name = "Art",
						LayoutOrder = 1,
						Size = UDim2.new(0, dims.CapArt, 1, 0),
						BackgroundColor3 = Color3.new(1, 1, 1),
						Gradient = Palette.OutfitFrame,
						StrokeColor3 = outfit.Main,
						StrokeThickness = 2,
						ZIndex = Content + 4,
						Children = {
							Parts.HoverArea(scope, hover, Content + 7),
							outfitPreview(scope, data, UDim2.fromScale(0.8, 0.85)),
							if dims.CapChip then Parts.Chip(scope, {
								Name = "OutfitName",
								Position = UDim2.fromOffset(6, 6),
								Height = dims.ChipH,
								PadX = 6,
								Text = text,
								TextSize = dims.ChipSize,
								TextColor3 = outfit.Main,
								ZIndex = Content + 6,
							}) else nil,
						},
					}),

					scope:New("Frame")({
						Name = "Copy",
						LayoutOrder = 2,
						Size = UDim2.new(1, -(dims.CapArt + dims.CapState + xOffset + 3 * dims.CapGap), 1, 0),
						BackgroundTransparency = 1,
						ZIndex = Content + 4,
						[scope.Children] = {
							Parts.List(scope, {
								Direction = Enum.FillDirection.Vertical,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								Padding = if data.Compact then 2 else 10,
							}),
							scope:New("Frame")({
								Name = "Tags",
								LayoutOrder = 1,
								Size = UDim2.new(1, 0, 0, dims.CapTagH),
								BackgroundTransparency = 1,
								ZIndex = Content + 4,
								[scope.Children] = {
									Parts.List(scope, { Padding = 8 }),
									Parts.Inset(scope, {
										Name = "Rank10Tag",
										LayoutOrder = 1,
										Size = UDim2.fromOffset(0, dims.CapTagH),
										AutomaticSize = Enum.AutomaticSize.X,
										BackgroundColor3 = Color3.new(1, 1, 1),
										Gradient = Palette.GoldTag,
										Corner = dims.CapTagH,
										ZIndex = Content + 5,
										Children = {
											scope:New("UIPadding")({
												PaddingLeft = UDim.new(0, 10),
												PaddingRight = UDim.new(0, 10),
											}),
											Parts.Text(scope, {
												Text = "RANK 10",
												Font = Theme.Menu.Fonts.Title,
												TextSize = dims.CapTag,
												TextColor3 = Palette.PanelInset,
												Size = UDim2.fromOffset(0, dims.CapTagH),
												AutomaticSize = Enum.AutomaticSize.X,
												ZIndex = Content + 6,
											}),
										},
									}),
									Parts.Text(scope, {
										Name = "MaxRank",
										LayoutOrder = 2,
										Text = "MAX RANK",
										TextSize = dims.CapTag,
										TextColor3 = Palette.Gold,
										Outline = 1,
									}),
								},
							}),
							textLabel,
							Parts.Text(scope, {
								Name = "Sub",
								LayoutOrder = 3,
								Size = UDim2.new(1, 0, 0, dims.CapSub * 2 + 6),
								Text = rankReward.CharmItemId and "Comes with a charm and Z-Bucks."
									or "Comes with Z-Bucks.",

								Font = Theme.Menu.Fonts.Body,
								TextSize = dims.CapSub,
								TextColor3 = Palette.SecondaryText,
								TextWrapped = true,
								TextYAlignment = Enum.TextYAlignment.Top,
							}),
						},
					}),
					scope:New("Frame")({
						Name = "Boxes",
						LayoutOrder = 3,
						Size = UDim2.new(0, xOffset, 1, 0),
						BackgroundTransparency = 1,
						ZIndex = Content + 4,
						[scope.Children] = {
							Parts.List(scope, { Padding = dims.CapBoxGap }),
							if rankReward.CharmItemId
								then capBox(scope, dims, 1, {
									Name = "Charm",
									Icon = Art.Charm(scope, {
										Image = Art.CharmImage(rankReward.CharmItemId),
										LayoutOrder = 1,
										Size = UDim2.fromOffset(dims.CapBoxIcon, dims.CapBoxIcon),
										ZIndex = Content + 5,
									}),
									Label = Parts.Text(scope, {
										LayoutOrder = 2,
										Text = "CHARM",
										TextSize = dims.CapBoxLabel,
										TextColor3 = Palette.SecondaryText,
										Outline = 1,
										ZIndex = Content + 5,
									}),
								})
								else nil,

							capBox(scope, dims, 2, {
								Name = "ZBucks",
								Icon = Art.ZGlyph(scope, {
									LayoutOrder = 1,
									Size = UDim2.fromOffset(dims.CapBox - 8, dims.CapBoxIcon),
									TextSize = dims.CapBoxZ,
									ZIndex = Content + 5,
								}),

								Label = Parts.Chip(scope, {
									LayoutOrder = 2,
									Height = dims.CapBoxLabel + 4,
									PadX = 4,
									Text = data2.ZBucks or "0",
									TextSize = dims.CapBoxLabel,
									TextColor3 = Palette.ZText,
									ZIndex = Content + 5,
								}),
							}),
						},
					}),
					Parts.Inset(scope, {
						Name = "State",
						LayoutOrder = 4,
						Size = UDim2.new(0, dims.CapState, 1, 0),
						BackgroundTransparency = 0.4,
						ZIndex = Content + 4,
						Children = {
							Parts.List(scope, {
								Direction = Enum.FillDirection.Vertical,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								Padding = 6,
							}),
							if isReached
								then Art.Check(scope, {
									LayoutOrder = 1,
									Size = UDim2.fromOffset(dims.CapStateIcon, dims.CapStateIcon),
									ZIndex = Content + 5,
									Ring = if justRanked == data2.Rank
										then scope:New("UIStroke")({ Color = Theme.Menu.AccentCyan, Thickness = 3 })
										else nil,
								})
								else Art.Lock(scope, {
									LayoutOrder = 1,
									Size = UDim2.fromOffset(dims.CapStateIcon, dims.CapStateIcon),
									Color = color,
									ZIndex = Content + 5,
								}),
							Parts.Text(scope, {
								Name = "Label",
								LayoutOrder = 2,
								Text = isReached and "UNLOCKED" or isNext and "NEXT UP" or "LOCKED",
								Font = Theme.Menu.Fonts.Title,
								TextSize = dims.CapStateSize,
								TextColor3 = color,
								Outline = 1,
								ZIndex = Content + 5,
							}),
						},
					}),
				},
			}),
			if isNext then nextTag(scope, dims, "NEXT") else nil,
		},
	})
end

local function contributionRow(scope, data, props)
	local dims = data.Dims
	local list = {
		Parts.List(scope, { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = 10 }),
	}
	local buttons = if props.Max then {} else props.Buttons
	local product = #buttons * (dims.ContributeW + 10)
	local v = if dims.ShowRankLabel then dims.RankLabelSize + 5 elseif props.Max then 0 else dims.RankHintSize + 4
	local bar = Parts.Bar(scope, {
		Name = "Bar",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, dims.RankBarH),
		Corner = 6,
		Fraction = if props.Max then 1 else props.Contributed / props.Cost,
		FillColor3 = if props.Max then color else Palette.Accent,
		Text = props.Text,
		TextSize = dims.RankBarSize,
		Icon = if props.Max
			then Art.Check(scope, {
				LayoutOrder = 1,
				Plain = true,
				Size = UDim2.fromOffset(dims.RankBarSize + 4, dims.RankBarSize + 4),
				ZIndex = Content + 6,
			})
			else Art.Candy(scope, {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dims.RankBarSize + 4, dims.RankBarSize + 4),
				ZIndex = Content + 6,
			}),
	})
	table.insert(
		list,
		scope:New("Frame")({
			Name = "Progress",
			LayoutOrder = 1,
			Size = UDim2.new(1, -product, 0, dims.RankBarH + v),
			BackgroundTransparency = 1,
			ZIndex = Content + 3,
			[scope.Children] = {
				Parts.Text(scope, {
					Name = "Label",
					Visible = dims.ShowRankLabel,
					Text = props.Label,
					TextSize = dims.RankLabelSize,
					TextColor3 = Palette.Muted,
				}),

				Parts.Text(scope, {
					Name = "CapHint",
					AnchorPoint = Vector2.new(if dims.ShowRankLabel then 1 else 0, 0),
					Position = UDim2.fromScale(if dims.ShowRankLabel then 1 else 0, 0),
					Size = UDim2.new(if dims.ShowRankLabel then 0.8 else 1, 0, 0, dims.RankHintSize + 2),
					Visible = not props.Max,
					Text = View.RankBarHint,
					TextSize = dims.RankHintSize,
					MaxTextSize = dims.RankHintSize,
					MinTextSize = 1,
					TextColor3 = Palette.SecondaryText,
					TextXAlignment = if dims.ShowRankLabel then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
				}),
				bar,
			},
		})
	)

	if data.Debug then
		data.Debug.Handlers.Contribute = {}
	end
	for i, button in ipairs(buttons) do
		local kind = if button.Disabled then nil else button.Completes and "Complete" or "Partial"
		local function press()
			data.OnContribute(button.Amount)
		end
		if data.Debug then
			data.Debug.Register("Contribute", i, {
				Press = if button.Disabled then nil else press,
				Amount = button.Amount,
				Text = button.Text,
			})
		end
		table.insert(
			list,
			UIKit.CategoryButton({
				scope = scope,
				Name = "Contribute" .. i,
				LayoutOrder = 1 + i,
				Size = UDim2.fromOffset(dims.ContributeW, dims.ButtonH),
				Text = button.Text,
				TextMaxSize = dims.ButtonSize,
				Disabled = if button.Disabled
					then true
					else scope:Computed(function(use)
						return use(data.Pending) or not use(data.Loaded)
					end),
				AccentColor3 = if kind == "Complete" then Play.Accent else Palette.Accent,
				UnselectedBackgroundColor3 = Color3.new(1, 1, 1),
				UnselectedBackgroundTransparency = 0,
				UnselectedStrokeColor3 = if kind == "Complete" then Play.Accent else Palette.Accent,
				UnselectedTextColor3 = Color3.new(1, 1, 1),
				DisabledBackgroundColor3 = Color3.new(1, 1, 1),
				DisabledBackgroundTransparency = 0,
				DisabledStrokeColor3 = Palette.InsufficientStroke,
				DisabledTextColor3 = Palette.Muted,
				GradientColor = if kind == "Complete" then Play.Gradient else Palette.ButtonGradient,
				ZIndex = Content + 3,
				Children = {
					Art.Candy(scope, {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 8, 0.5, 0),
						Size = UDim2.fromOffset(dims.ButtonSize + 2, dims.ButtonSize + 2),
						ZIndex = Content + 5,
					}),
				},
				OnClick = press,
			})
		)
	end

	return scope:New("Frame")({
		Name = "Contribution",
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, dims.RankBarH + v),
		BackgroundTransparency = 1,
		ZIndex = Content + 3,
		[scope.Children] = list,
	}), bar
end

function Rank.Build(scope, data)
	local config = data.Config
	local dims = data.Dims
	local len = #config.PumpkinRank.Costs

	local min = math.min(dims.TileRankCols, len - 1)
	local rounded = math.ceil((len - 1) / min)
	local bar = RankFx.Bar(scope, data)
	local capstone2 = RankFx.Capstone(scope, data)
	return {
		scope:Computed(function(use, scope)
			local row = use(data.Row)
			local justRanked = use(data.JustRanked)
			local text = View.Rank(row, config)
			local contribution = View.Contribution(config, row)
			local list = {
				scope:New("UIGridLayout")({
					SortOrder = Enum.SortOrder.LayoutOrder,

					HorizontalAlignment =
						if rounded > 1 then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Left,
					CellPadding = UDim2.fromOffset(dims.TileRankGap, if rounded > 1 then dims.TileRankRowGap else 0),
					CellSize = UDim2.new(1 / min, -math.ceil(dims.TileRankGap * (min - 1) / min), 0, dims.TileRankH),
				}),
			}
			for i = 1, len - 1 do
				table.insert(
					list,
					rankTile(scope, data, View.RankTile(config, row, i), contribution, justRanked)
				)
			end

			local capstoneAnimated = View.CapstoneAnimated(config, row)
			local v = if capstoneAnimated then shimmer(scope) else nil
			local capstone3 = capstone(scope, data, View.RankTile(config, row, len), justRanked, v)
			local v2, bar2 = contributionRow(scope, data, contribution)
			bar(bar2, text, contribution.Contributed or 0)
			capstone2(capstone3, v, capstoneAnimated)
			return Parts.Inset(scope, {
				Name = "PumpkinRank",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Palette.Panel,
				StrokeColor3 = if justRanked then Theme.Menu.AccentSoft
					elseif text >= len then Palette.Accent
					else Palette.Border,
				StrokeThickness = 2,
				ZIndex = Content + 1,
				Children = {
					scope:New("UIGradient")({ Color = Palette.PanelShade, Rotation = 90 }),
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0, dims.RankPad),
						PaddingBottom = UDim.new(0, dims.RankPad),
						PaddingLeft = UDim.new(0, dims.RankPad),
						PaddingRight = UDim.new(0, dims.RankPad),
					}),
					Parts.List(scope, { Direction = Enum.FillDirection.Vertical, Padding = dims.RankGap }),
					header(scope, data, text, row),
					scope:New("Frame")({
						Name = "Ranks",
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, rounded * dims.TileRankH + (rounded - 1) * dims.TileRankRowGap),
						BackgroundTransparency = 1,
						ZIndex = Content + 2,
						[scope.Children] = list,
					}),
					capstone3,
					v2,
				},
			})
		end),
	}
end

return Rank