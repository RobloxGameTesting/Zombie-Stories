local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")
local ScrollList = require("./ScrollList")

local vector2 = Vector2.new(404, 284)
local vector2_2 = Vector2.new(36, 36)

local function shadeGradient(scope) -- 2 equivalent calls inferred from this helper
	return scope:New("UIGradient")({
		Color = Theme.Menu.Shade,
		Rotation = Theme.Menu.ShadeRotation,
	})
end

return function(props)
	local scope = props.scope

	local selected = props.Selected or scope:Value(props.Default or props.Placeholder or "")
	local visible = scope:Value(false)

	local rowHeight = props.RowHeight or 34
	local maxVisible = props.MaxVisible or 5
	local zIndex = props.ZIndex or Theme.ZIndex.Overlay

	local function playSound() -- 2 equivalent calls inferred from this helper
		if props.ButtonSound then
			props.ButtonSound:Play()
		end
	end

	local function optionButton(scope, name: string, layoutOrder: number)
		return scope:New("TextButton")({
			Name = name,
			Size = UDim2.new(1, 0, 0, rowHeight),
			LayoutOrder = layoutOrder,
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Menu.PanelDeep,
			BackgroundTransparency = 0,
			Text = if props.DisplayName then props.DisplayName(name) else name,
			Font = Theme.Menu.Fonts.Button,
			TextColor3 = Theme.Menu.Text,
			TextScaled = true,
			ZIndex = zIndex + 2,

			[OnEvent("Activated")] = function()
				playSound() -- inferred equivalent call
				selected:set(name)
				visible:set(false)
				if props.OnChanged then
					props.OnChanged(name)
				end
			end,

			[scope.Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				shadeGradient(scope), -- inferred equivalent call
				scope:New("UIPadding")({
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6),
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 4),
				}),
			},
		})
	end

	local children = scope:ForPairs(props.Options, function(_, scope, key, value)
		return key, optionButton(scope, value, key)
	end)

	local size = scope:Computed(function(use): UDim2
		local min = math.min(math.max(#use(props.Options), 1), maxVisible)
		return UDim2.new(1, 0, 0, min * (rowHeight + 4) + 8)
	end)

	local color = scope:Computed(function(use)
		return if use(visible) then Theme.Menu.Accent else Theme.Menu.Border
	end)

	return scope:New("Frame")({
		Name = props.Name or "Dropdown",
		Size = props.Size or UDim2.new(1, 0, 0, rowHeight),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("TextButton")({
				Name = "Header",
				Size = UDim2.fromScale(1, 1),
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Menu.Panel,
				BackgroundTransparency = 0,
				Text = "",
				ZIndex = zIndex,
				[OnEvent("Activated")] = function()
					playSound() -- inferred equivalent call
					visible:set(not peek(visible))
				end,

				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = color,
						Thickness = Theme.Menu.StrokeThickness,
					}),
					shadeGradient(scope), -- inferred equivalent call
					scope:New("TextLabel")({
						Name = "Value",
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 10, 0.5, 0),
						Size = UDim2.new(1, -36, 0.7, 0),
						BackgroundTransparency = 1,
						Text = if props.DisplayName
							then scope:Computed(function(use)
								return props.DisplayName(use(selected))
							end)
							else selected,

						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = zIndex + 1,
					}),
					scope:New("ImageLabel")({
						Name = "Chevron",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -8, 0.5, 0),
						Size = UDim2.fromOffset(20, 20),
						BackgroundTransparency = 1,
						Image = "rbxassetid://3926305904",
						ImageRectOffset = vector2,
						ImageRectSize = vector2_2,
						ImageColor3 = Theme.Menu.Text,
						ZIndex = zIndex + 1,
					}),
				},
			}),

			scope:New("Frame")({
				Name = "Popup",
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.new(0, 0, 1, 4),
				Size = size,
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0,
				Visible = visible,
				ZIndex = zIndex + 1,

				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Theme.Menu.Accent,
						Thickness = Theme.Menu.StrokeThickness,
					}),
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0, 4),
						PaddingBottom = UDim.new(0, 4),
						PaddingLeft = UDim.new(0, 4),
						PaddingRight = UDim.new(0, 4),
					}),
					ScrollList({
						scope = scope,
						Size = UDim2.fromScale(1, 1),
						Padding = UDim.new(0, 4),
						ZIndex = zIndex + 2,
						Children = children,
					}),
				},
			}),
		},
	})
end