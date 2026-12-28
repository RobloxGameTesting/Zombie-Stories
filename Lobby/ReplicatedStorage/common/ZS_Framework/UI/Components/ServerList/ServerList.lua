local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children, peek = Fusion.Children, Fusion.peek

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)

local function infoFrame(scope, text, text2, layoutOrder, size, textSize)
	return scope:New("Frame")({
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		[Children] = {
			scope:New("TextLabel")({
				Size = UDim2.new(0.44, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Text,
				TextScaled = false,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),
			scope:New("TextLabel")({
				Size = UDim2.new(0.56, 0, 1, 0),
				Position = UDim2.new(0.44, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = text2,
				Font = Theme.Menu.Fonts.Body,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = false,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
		},
	})
end

local function actionButton(scope, props)
	local colors = props.Colors
	return UIKit.Button({
		scope = scope,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Text = "",
		TextTransparency = 1,
		TextScaled = false,

		TextSize = props.TextSize,
		Font = Theme.Menu.Fonts.Button,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		Disabled = props.Disabled,
		OutlineEnabled = true,
		OutlineColor3 = colors.Accent,
		OutlineThickness = 2,
		RippleColor3 = colors.Accent,
		OnClick = props.OnClick,
		Children = {
			scope:New("UIGradient")({
				Color = colors.Gradient,
				Rotation = Theme.Menu.ShadeRotation,
			}),
			scope:New("UICorner")({
				CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
			}),
			scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = props.Text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = props.TextColor3 or Theme.Menu.Text,
				TextSize = props.TextSize,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = (props.ZIndex or Theme.ZIndex.Content) + 2,
				[Children] = {
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
					}),
				},
			}),
		},
	})
end

return function(data)
	local scope = data.scope
	local fn = scope:usePx()
	local state = scope:Value(false)
	local value = scope:Value(false)
	if data.IsLobby and data.target then
		local function resize() -- 1 equivalent call inferred from this helper
			local absoluteSize = data.target.AbsoluteSize
			value:set(absoluteSize.X < 1100 or absoluteSize.Y < 600)
		end
		resize() -- inferred equivalent call
		table.insert(scope, data.target:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize))
	end

	local result = fn(4)
	local computed = scope:Computed(function(use)
		return UDim.new(0, use(result))
	end)
	local result2 = fn(6)
	local scopeComputed = scope:Computed(function(use)
		return UDim.new(0, use(result2))
	end)
	local textSize = fn(16)
	local textSize2 = fn(26)
	local textSize3 = fn(20)
	local textSize4 = fn(12)

	local result3 = fn(80)
	local size = scope:Computed(function(use)
		return UDim2.new(1, 0, 0, use(result3))
	end)
	local scopeState = scope:Value("")

	local result4 = scope:ForPairs(data.ServerData, function(_, scope, key, value)
		return key, UIKit.Card({
			scope = scope,
			Size = size,
			StrokeColor3 = scope:Computed(function(use)
				return if use(scopeState) == value.Id then Theme.Menu.Accent else Theme.Menu.Border
			end),
			StrokeHoverColor3 = Theme.Menu.AccentCyan,
			HoverScale = 1.01,
			OnClick = function()
				if peek(scopeState) == value.Id then
					scopeState:set("")
				else
					scopeState:set(value.Id)
				end
			end,
			Children = {
				scope:New("UIPadding")({
					PaddingTop = computed,
					PaddingBottom = computed,
					PaddingLeft = scopeComputed,
					PaddingRight = computed,
				}),
				scope:New("Frame")({
					Size = UDim2.new(1, 0, 0.7, 0),
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 0, 0.4, 0),

					[Children] = {
						scope:New("UIListLayout")({
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = scopeComputed,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
						}),
						infoFrame(
							scope,
							"Map:",
							value.MapName,
							0,
							UDim2.new(0.3, 0, 0.5, 0),
							textSize4
						),
						infoFrame(
							scope,
							"Mode:",
							value.Gamemode,
							1,
							UDim2.new(0.3, 0, 0.5, 0),
							textSize4
						),
						infoFrame(
							scope,
							"Players:",
							value.Players .. "/" .. value.MaxPlayers,
							2,
							UDim2.new(0.16, 0, 0.5, 0),
							textSize4
						),
						infoFrame(
							scope,
							"Location:",
							value.Location,
							3,
							UDim2.new(0.16, 0, 0.5, 0),
							textSize4
						),
					},
				}),
				scope:New("TextLabel")({
					TextScaled = false,
					TextSize = textSize3,
					Font = Theme.Menu.Fonts.Title,
					TextColor3 = Theme.Menu.Text,
					Size = UDim2.new(1, 0, 0.4, 0),
					BackgroundTransparency = 1,
					Text = value.Name,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
			},
		})
	end)

	local text = scope:Value("Joining Server")
	local thread = task.spawn(function()
		while true do
			if peek(data.Joining) then
				for _, v in { "Joining Server", "Joining Server.", "Joining Server..", "Joining Server..." } do
					if not peek(data.Joining) then
						break
					end
					text:set(v)
					task.wait(0.25)
				end
			else
				text:set("Joining Server")
				task.wait(0.25)
			end
		end
	end)
	local disabled = scope:Value(false)

	table.insert(scope, function()
		task.cancel(thread)
	end)

	return scope:New("Frame")({
		Size = scope:Computed(function(use)
			return if use(value) then UDim2.fromScale(0.9, 0.8) else UDim2.fromScale(0.65, 0.65)
		end),
		Position = scope:Computed(function(use)
			return UDim2.fromScale(0.5, if use(value) then 0.46 else 0.5)
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = data.target,
		BackgroundTransparency = 1,

		[Children] = {
			scope:New("TextLabel")({
				Size = UDim2.new(0.4, 0, 0.1, 0),
				Text = text,
				TextScaled = false,
				TextSize = textSize2,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Text,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Visible = data.Joining,
			}),

			UIKit.Panel({
				scope = scope,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = Theme.Menu.PanelDeep,
				GradientColor = Theme.Menu.Shade,
				GradientRotation = Theme.Menu.ShadeRotation,
				StrokeColor3 = Theme.Menu.Border,
				StrokeThickness = Theme.Menu.StrokeThickness,
				CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
				Visible = scope:Computed(function(use)
					return not use(data.Joining)
				end),

				Children = {
					scope:New("Frame")({
						Name = "PrivateServerFrame",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Visible = state,
						[Children] = {
							scope:New("UIListLayout")({
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = scopeComputed,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
							}),
							scope:New("TextBox")({
								Size = UDim2.new(0.65, 0, 0.2, 0),
								BackgroundColor3 = Theme.Menu.PanelInset,

								PlaceholderText = "",
								Text = data.PrivateServerId,
								[scope.Out("Text")] = data.PrivateServerId,

								TextTransparency = 1,
								TextStrokeTransparency = 1,
								Font = Theme.Menu.Fonts.Header,
								TextScaled = false,
								TextSize = textSize,
								[Children] = {
									scope:New("UIPadding")({
										PaddingTop = scopeComputed,
										PaddingBottom = scopeComputed,
										PaddingLeft = scopeComputed,
										PaddingRight = scopeComputed,
									}),
									scope:New("UICorner")({ CornerRadius = computed }),
									scope:New("TextLabel")({
										Name = "CodeDisplay",
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = 1,
										Text = scope:Computed(function(use)
											local privateServerId = use(data.PrivateServerId)
											return privateServerId == "" and "Enter Server Code" or privateServerId
										end),
										Font = Theme.Menu.Fonts.Header,
										TextColor3 = scope:Computed(function(use)
											if use(data.PrivateServerId) == "" then
												return Theme.Menu.TextMuted
											end
											return Theme.Menu.Text
										end),
										TextStrokeTransparency = 1,
										TextSize = textSize,
										TextTruncate = Enum.TextTruncate.AtEnd,
										TextXAlignment = Enum.TextXAlignment.Center,
										TextYAlignment = Enum.TextYAlignment.Center,
									}),
								},
							}),
							scope:New("Frame")({
								Size = UDim2.new(0.65, 0, 0.2, 0),
								BackgroundTransparency = 1,
								LayoutOrder = 2,
								[Children] = {
									scope:New("UIListLayout")({
										FillDirection = Enum.FillDirection.Horizontal,
										HorizontalAlignment = Enum.HorizontalAlignment.Center,
										VerticalAlignment = Enum.VerticalAlignment.Center,
										HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
									}),
									actionButton(scope, {
										Size = UDim2.new(0.49, 0, 1, 0),
										Text = "GENERATE CODE",
										Colors = Theme.Menu.NavigationColors.Map,
										TextSize = textSize,
										Disabled = disabled,
										OnClick = function()
											disabled:set(true)
											data.OnStartPrivateServer()
										end,
									}),
									actionButton(scope, {
										Size = UDim2.new(0.49, 0, 1, 0),
										LayoutOrder = 2,
										Text = "JOIN PRIVATE SERVER",
										Colors = Theme.Menu.NavigationColors.Play,
										TextSize = textSize,
										OnClick = data.OnJoinPrivateServer,
									}),
								},
							}),
						},
					}),

					scope:New("Frame")({
						Size = UDim2.new(1, 0, 0.125, 0),
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 0, 1.14, 0),
						BackgroundTransparency = 1,
						[Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Horizontal,
								Padding = scopeComputed,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								VerticalAlignment = Enum.VerticalAlignment.Center,
							}),
							UIKit.CategoryButton({
								scope = scope,
								Size = UDim2.new(0.2, 0, 1, 0),
								Text = scope:Computed(function(use)
									return use(state) and "SERVER BROWSER" or "PRIVATE SERVERS"
								end),
								Selected = state,
								AccentColor3 = Theme.Menu.Accent,
								TextMaxSize = 16,
								OnClick = function()
									state:set(not peek(state))
								end,
							}),
						},
					}),

					scope:New("Frame")({
						Size = UDim2.new(1, 0, 0.125, 0),
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 0, 1.14, 0),
						BackgroundTransparency = 1,
						Visible = scope:Computed(function(use)
							return not use(state)
						end),
						[Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Horizontal,
								Padding = scopeComputed,
								HorizontalAlignment = Enum.HorizontalAlignment.Right,
								VerticalAlignment = Enum.VerticalAlignment.Center,
							}),
							actionButton(scope, {
								Size = UDim2.new(0.2, 0, 1, 0),
								Text = "REFRESH",
								Colors = Theme.Menu.NavigationColors.More,
								TextSize = textSize,
								Disabled = data.Refreshing,
								OnClick = data.OnRefresh,
							}),
							actionButton(scope, {
								Size = UDim2.new(0.2, 0, 1, 0),
								Text = scope:Computed(function(use)
									return use(scopeState) == "" and "START SERVER" or "JOIN"
								end),
								Colors = Theme.Menu.NavigationColors.Play,
								TextSize = textSize,
								OnClick = function()
									data.OnJoin(peek(scopeState))
								end,
							}),
						},
					}),

					UIKit.ScrollList({
						scope = scope,
						Size = UDim2.new(1, 0, 0.85, 0),
						Position = UDim2.new(0, 0, 0.15, 0),
						Visible = scope:Computed(function(use)
							return not use(state)
						end),
						Padding = scopeComputed,
						ScrollBarImageColor3 = Theme.Menu.Border,
						Children = { result4 },
					}),

					UIKit.Panel({
						scope = scope,
						Name = "Header",
						Size = UDim2.new(1, 0, 0.15, 0),
						Position = UDim2.fromScale(0, 0),
						AnchorPoint = Vector2.new(0, 0),
						BackgroundColor3 = Theme.Menu.Panel,
						GradientColor = Theme.Menu.ButtonGradient,
						GradientRotation = Theme.Menu.ShadeRotation,
						StrokeColor3 = Theme.Menu.Border,
						StrokeThickness = Theme.Menu.StrokeThickness,
						CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
						Children = {
							scope:New("UIPadding")({
								PaddingTop = scope:Computed(function(use)
									return UDim.new(0, if use(value) then 2 else 10)
								end),
								PaddingBottom = scope:Computed(function(use)
									return UDim.new(0, if use(value) then 2 else 10)
								end),
								PaddingLeft = UDim.new(0, 10),
								PaddingRight = UDim.new(0, 10),
							}),
							scope:New("TextLabel")({
								Size = UDim2.new(0.88, 0, 1, 0),
								BackgroundTransparency = 1,
								Text = scope:Computed(function(use)
									return use(state) and "Private Servers" or "Server Browser"
								end),
								Font = Theme.Menu.Fonts.Title,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextScaled = false,
								TextSize = textSize2,
								TextColor3 = Theme.Menu.Text,
								[Children] = {
									scope:New("UIStroke")({
										Color = Theme.Menu.HeaderStroke,
										Thickness = 2,
									}),
								},
							}),
							UIKit.CloseButton({
								scope = scope,
								Size = UDim2.new(0.1, 0, 1, 0),
								Position = UDim2.new(1, 0, 0.5, 0),
								AnchorPoint = Vector2.new(1, 0.5),
								OnClick = data.OnExit,
							}),
						},
					}),
				},
			}),
		},
	})
end