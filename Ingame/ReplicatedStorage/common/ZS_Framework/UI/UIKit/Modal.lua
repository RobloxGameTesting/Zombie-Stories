local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")
local UISounds = require(script.Parent.UISounds)
local TooltipGate = require(script.Parent.Parent.TooltipGate)

local color = Color3.fromRGB(74, 255, 249)

local color2 = Color3.fromRGB(255, 236, 176)

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Modal

	local open = props.Open or scope:Value(props.DefaultOpen ~= nil and props.DefaultOpen)
	local loading = props.Loading
	local buttons = props.Buttons or {}

	local lobbyUISpring = LobbyUISpring(
		scope,
		scope:Computed(function(use)
			return if use(open) then 0.5 else 1
		end),
		28,
		1
	)
	local backgroundTransparency
	if props.ScrimTransparency == nil then
		backgroundTransparency = lobbyUISpring
	else
		backgroundTransparency = props.ScrimTransparency
	end
	local scale = LobbyUISpring(
		scope,
		scope:Computed(function(use)
			local panelScale = if props.PanelScale == nil then 1 else use(props.PanelScale)
			return (use(open) and 1 or 0.92) * panelScale
		end),
		28,
		1
	)

	local visible = scope:Computed(function(use)
		local v = props.Visible == nil or use(props.Visible)
		return v and (use(open) or use(lobbyUISpring) < 0.99)
	end)

	local v = {}
	scope:Observer(visible):onBind(function()
		if peek(visible) then
			TooltipGate.Push(v)
		else
			TooltipGate.Pop(v)
		end
	end)
	table.insert(scope, function()
		TooltipGate.Pop(v)
	end)

	local scopeVisible = scope:Computed(function(use)
		return loading ~= nil and use(loading)
	end)
	local visible2 = scope:Computed(function(use)
		return #buttons > 0 and not use(scopeVisible)
	end)

	local v2 = if props.Parent and props.Parent:IsA("ScreenGui")
		then props.Parent
		else props.Parent and props.Parent:FindFirstAncestorWhichIsA("ScreenGui")
	local position = scope:Value(UDim2.fromScale(0, 0))
	local size = scope:Value(UDim2.fromScale(1, 1))
	local function updateScrimBounds()
		if not v2 or v2.IgnoreGuiInset then
			position:set(UDim2.fromScale(0, 0))
			size:set(UDim2.fromScale(1, 1))
			return
		end
		local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
		position:set(UDim2.fromOffset(-topLeftInset.X, -topLeftInset.Y))
		size:set(UDim2.new(1, topLeftInset.X + bottomRightInset.X, 1, topLeftInset.Y + bottomRightInset.Y))
	end
	updateScrimBounds()
	if v2 and not v2.IgnoreGuiInset then
		table.insert(scope, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(updateScrimBounds))
	end

	local rotation = scope:Value(0)
	if loading ~= nil then
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			if peek(open) and peek(loading) then
				rotation:set((peek(rotation) + dt * 360) % 360)
			end
		end)
		table.insert(scope, heartbeatConnection)
	end

	local function dismiss()
		if peek(open) then
			open:set(false)
		end
		if props.OnClose then
			props.OnClose()
		end
	end

	local function makeButton(button, layoutOrder: number)
		local buttonColor = button.Color or color
		local strokeColor = button.StrokeColor or buttonColor
		local backgroundColor = button.BackgroundColor or Theme.Menu.PanelInset
		local textColor = button.TextColor or buttonColor
		local disabled = button.Disabled ~= nil and button.Disabled
		local value = scope:Value(false)
		local computed = scope:Computed(function(use)
			return if use(disabled) then Theme.Transparency.High else 0
		end)
		local scale = LobbyUISpring(
			scope,
			scope:Computed(function(use)
				return if use(value) then 1.035 else 1
			end),
			30,
			1
		)

		local scopeColor = scope:Computed(function(use)
			return if use(value) then strokeColor:Lerp(Color3.new(1, 1, 1), 0.18) else strokeColor
		end)
		local scopeBackgroundColor = scope:Computed(function(use)
			return if use(value) then backgroundColor:Lerp(Color3.new(1, 1, 1), 0.1) else backgroundColor
		end)
		local scopeTextColor = scope:Computed(function(use)
			return if use(value) then textColor:Lerp(Color3.new(1, 1, 1), 0.16) else textColor
		end)
		local function activate()
			if peek(disabled) then
				return
			end
			if props.ButtonSound then
				props.ButtonSound:Play()
			end
			if button.OnClick then
				button.OnClick()
			end
			if not button.KeepOpen and peek(open) then
				open:set(false)
			end
		end
		if props.Activators then
			props.Activators[tostring(peek(button.Text))] = activate
		end
		return scope:New("TextButton")({
			Name = "Button" .. layoutOrder,
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(button.Width or 140, props.ButtonHeight or 40),
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = zIndex + 3,
			[OnEvent("MouseEnter")] = function()
				if not peek(disabled) then
					value:set(true)
					UISounds.Hover()
				end
			end,
			[OnEvent("MouseLeave")] = function()
				value:set(false)
			end,
			[OnEvent("Activated")] = activate,
			[scope.Children] = {
				scope:New("UIScale")({ Scale = scale }),
				scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				scope:New("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = scopeColor,
					Thickness = Theme.Stroke.Thin,
					Transparency = computed,
				}),
				scope:New("Frame")({
					Name = "GradientFill",
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = scopeBackgroundColor,
					BackgroundTransparency = computed,
					BorderSizePixel = 0,
					ZIndex = zIndex + 3,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						if button.GradientColor then scope:New("UIGradient")({
							Color = button.GradientColor,
							Rotation = Theme.Menu.ShadeRotation,
						}) else nil,
					},
				}),

				scope:New("TextLabel")({
					Name = "Label",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = button.Text,
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = scopeTextColor,
					TextTransparency = computed,
					TextSize = 20,
					ZIndex = zIndex + 4,
				}),
			},
		})
	end

	local buttons2 = {}
	for k, button in buttons do
		table.insert(buttons2, makeButton(button, k))
	end

	local values = {
		Name = props.Name or "Modal",
		Size = size,
		Position = position,
		BackgroundColor3 = Theme.Colors.MainBackground,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		Active = true,
		Text = "",
		AutoButtonColor = false,
		Visible = visible,
		ZIndex = zIndex,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("Frame")({
				Name = "Dialog",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = props.Size or UDim2.fromOffset(380, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Theme.Menu.Panel,
				ZIndex = zIndex + 1,

				[scope.Children] = {
					scope:New("UIScale")({ Scale = scale }),
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Theme.Menu.Border,
						Thickness = Theme.Stroke.Medium,
					}),
					scope:New("UIGradient")({
						Color = Theme.Menu.Shade,
						Rotation = Theme.Menu.ShadeRotation,
					}),
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, props.HorizontalPadding or 20),
						PaddingRight = UDim.new(0, props.HorizontalPadding or 20),
						PaddingTop = UDim.new(0, props.VerticalPadding or 18),
						PaddingBottom = UDim.new(0, props.VerticalPadding or 18),
					}),
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, props.Spacing or 14),
					}),

					if props.Title ~= nil
						then scope:New("TextLabel")({
							Name = "Title",
							LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, 24),
							BackgroundTransparency = 1,
							Text = props.Title,
							Font = Theme.Menu.Fonts.Header,
							TextColor3 = Theme.Menu.Text,
							TextSize = props.TitleTextSize or 22,
							TextWrapped = true,
							ZIndex = zIndex + 2,
							[scope.Children] = {
								scope:New("UIStroke")({
									Color = Theme.Menu.HeaderStroke,
									Thickness = Theme.Stroke.Thin,
								}),
							},
						})
						else nil,

					scope:New("TextLabel")({
						Name = "Body",
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Text = props.Text == nil and "" or props.Text,
						RichText = props.RichText ~= nil and props.RichText,
						Font = Theme.Menu.Fonts.Body,
						TextColor3 = if props.TextColor == nil then color2 else props.TextColor,
						TextSize = props.BodyTextSize or 18,
						TextWrapped = true,
						ZIndex = zIndex + 2,
					}),

					if props.Children ~= nil
						then scope:New("Frame")({
							Name = "Content",
							LayoutOrder = 3,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							ZIndex = zIndex + 2,
							[scope.Children] = props.Children,
						})
						else nil,

					scope:New("Frame")({
						Name = "Spinner",
						LayoutOrder = 4,
						Size = UDim2.fromOffset(28, 28),
						BackgroundColor3 = Theme.Menu.Accent,
						Rotation = rotation,
						Visible = scopeVisible,
						ZIndex = zIndex + 3,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
						},
					}),

					scope:New("Frame")({
						Name = "Buttons",
						LayoutOrder = 5,
						Size = UDim2.new(1, 0, 0, props.ButtonHeight or 40),
						BackgroundTransparency = 1,
						Visible = visible2,
						ZIndex = zIndex + 2,
						[scope.Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 14),
							}),
							table.unpack(buttons2),
						},
					}),
				},
			}),
		},
	}

	if props.Dismissable then
		values[OnEvent("Activated")] = dismiss
	end

	return scope:New("TextButton")(values)
end