local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)

local GenericExitButton = require("./GenericExitButton")
local GenericButton = require("./GenericButton")
local UISounds = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)

return function(props)
	local scope = props.scope

	local fn = scope:usePx()
	local result = fn(1)

	local cornerRadius = scope:Computed(function(use): UDim
		local result2 = use(result)
		return UDim.new(0, result2 * 8)
	end)

	local width = 0

	local sound = scope:New("Sound")({
		SoundId = "rbxassetid://129190194679291",
		Volume = 0.5,
	})

	local frame
	if props.NavigationBar then
		local size = scope:Computed(function(use): UDim2
			local v = use(result) * 2 * 2
			return UDim2.new(1, -v, 0.125, -v)
		end)

		local result2 = scope:ForPairs(props.NavigationBar.List, function(_, scope, key, value)
			local computed = scope:Computed(function(use)
				return use(props.NavigationBar.Selected) == key
			end)

			return key, GenericButton({
				scope = scope,
				Size = size,
				LayoutOrder = value.LayoutOrder,
				BackgroundTransparency = 0,
				Text = "",
				TextScaled = true,
				Font = Enum.Font.GothamBold,

				BackgroundColor3 = scope:Computed(function(use): Color3
					if use(computed) then
						return Color3.fromRGB(255, 255, 255)
					end
					return Color3.fromRGB(126, 126, 126)
				end),

				OnClick = function()
					sound:Play()
					props.NavigationBar.OnClick(key)
				end,

				Children = {
					scope:New("TextLabel")({
						Text = key:upper(),
						TextColor3 = scope:Computed(function(use): Color3
							if use(computed) then
								return Color3.fromRGB(255, 255, 255)
							end
							return Color3.fromRGB(172, 172, 172)
						end),
						BackgroundTransparency = 1,

						Size = UDim2.new(0.85, 0, 0.8, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextScaled = true,
						Font = Enum.Font.GothamBold,
					}),
					scope:New("UIGradient")({
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 7, 112)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 0, 70)),
						}),
						Rotation = 90,
					}),
					scope:New("UICorner")({ CornerRadius = cornerRadius }),
					scope:New("UIStroke")({
						Color = LobbyUISpring(
							scope,
							scope:Computed(function(use): Color3
								if use(computed) then
									return Color3.fromRGB(211, 211, 211)
								end
								return Color3.fromRGB(134, 134, 134)
							end),
							30,
							1
						),
						Thickness = 2,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,

						[scope.Children] = {
							scope:New("UIGradient")({
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 7, 112)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 0, 70)),
								}),
								Rotation = 90,
							}),
						},
					}),
				},
			})
		end)

		local computed = scope:Computed(function(use)
			return UDim.new(0, use(result) * 2)
		end)

		width = props.NavigationBar.Width
		frame = scope:New("Frame")({
			Size = UDim2.new(props.NavigationBar.Width, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 1,

			[scope.Children] = {
				scope:New("UIPadding")({
					PaddingTop = computed,
					PaddingLeft = computed,
					PaddingRight = computed,
					PaddingBottom = computed,
				}),
				scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = scope:Computed(function(use): UDim
						local result3 = use(result)
						return UDim.new(0, result3 * 7.5 + use(result) * 2 * 4)
					end),
				}),
				result2,
			},
		})
	end

	return scope:New("Frame")({
		Parent = props.Parent,

		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,

		BackgroundTransparency = 1,

		[scope.Children] = {
			sound,
			scope:New("UIAspectRatioConstraint")({ AspectRatio = props.AspectRatio }),
			scope:New("UIListLayout")({}),

			scope:New("Frame")({
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				LayoutOrder = 2,

				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalFlex = Enum.UIFlexAlignment.SpaceBetween,
					}),
					scope:New("Frame")({
						Name = "TitleFrame",
						Size = scope:Computed(function(use): UDim2
							local result2 = use(result)
							return UDim2.new(1, 0, 0, result2 * 80)
						end),
						LayoutOrder = 1,

						[scope.Children] = {
							GenericExitButton({
								scope = scope,
								OnClick = props.OnClickClose,
								ButtonSound = UISounds.CloseSound,
								HoverSound = UISounds.HoverSound,
								BackgroundTransparency = 0,
								Position = scope:Computed(function(use): UDim2
									local result2 = use(result)
									return UDim2.new(1, -result2 * 7.5, 0.5, 0)
								end),
								AnchorPoint = Vector2.new(1, 0.5),
								Size = scope:Computed(function(use): UDim2
									local result2 = use(result)
									return UDim2.new(0.1, 0, 1, -result2 * 7.5 * 2)
								end),

								Children = {
									scope:New("UICorner")({ CornerRadius = cornerRadius }),
								},
							}),
							scope:New("TextLabel")({
								Text = props.Title,
								TextColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								Size = UDim2.new(0.45, 0, 0.75, 0),
								Position = UDim2.new(0.02, 0, 0.5, 0),
								AnchorPoint = Vector2.new(0, 0.5),
								TextXAlignment = Enum.TextXAlignment.Left,
								TextScaled = true,
								Font = Enum.Font.GothamBlack,
							}),
							scope:New("UIGradient")({
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 7, 112)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 0, 70)),
								}),
								Rotation = 90,
							}),
							scope:New("UICorner")({ CornerRadius = cornerRadius }),
						},
					}),
					scope:New("Frame")({
						Name = "BottomFrame",
						Size = scope:Computed(function(use): UDim2
							local result2 = use(result)
							return UDim2.new(1, 0, 1, -result2 * 90)
						end),
						LayoutOrder = 2,
						BackgroundTransparency = 1,

						[scope.Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
								HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
							}),
							frame,
							scope:New("Frame")({
								Name = "ContentFrame",
								Size = scope:Computed(function(use): UDim2
									local result2 = use(result)
									local v = 0
									if width ~= 0 then
										v = result2 * 7.5
									end

									return UDim2.new(1 - width, -v, 1, 0)
								end),
								LayoutOrder = 2,
								BackgroundTransparency = 0,

								[scope.Children] = {
									props.ContentChildren,
									scope:New("UIGradient")({
										Color = ColorSequence.new({
											ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 7, 112)),
											ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 0, 70)),
										}),
										Rotation = 90,
									}),
									scope:New("UICorner")({ CornerRadius = cornerRadius }),
								},
							}),
						},
					}),
				},
			}),
		},
	})
end