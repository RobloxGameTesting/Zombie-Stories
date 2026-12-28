local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local Children = Fusion.Children

local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require("../Theme")
local AvatarProvider = require("../MarauderLoading/AvatarProvider")

local Small = Theme.Spacing.Small

local function toHex(color: Color3): string -- 1 equivalent call inferred from this helper
	return string.format(
		"#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
end

local function escapeRichText(message: string): (string, number) -- 1 equivalent call inferred from this helper
	return message:gsub("[&<>'\"]", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;",
		['"'] = "&quot;",
		["'"] = "&apos;",
	})
end

return function(props)
	local scope = props.scope
	local tooltip = Theme.ZIndex.Tooltip
	local lobbyUISpring = LobbyUISpring(scope, props.Transparency, 20, 1)
	local thumb = scope:Value(string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", props.UserId))

	task.spawn(function()
		thumb:set(AvatarProvider.GetHeadshot(props.UserId))
	end)

	local text = string.format(
		'<b><font color="%s">%s:</font></b> %s',
		toHex(Theme.Menu.Accent), -- inferred equivalent call
		escapeRichText(props.Username), -- inferred equivalent call
		escapeRichText(props.Message)
	)

	return scope:New("Frame")({
		Name = "AnnouncementToast",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = tooltip,
		[Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			scope:New("Frame")({
				Name = "Content",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 1,

				[Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						Padding = UDim.new(0, Small),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					UIKit.AvatarSlot({
						scope = scope,
						Thumb = thumb,
						CornerRadius = UDim.new(0.5, 0),
						BorderColor3 = Theme.Menu.Accent,
						BorderThickness = Theme.Stroke.Medium,
						Size = UDim2.fromOffset(40, 40),
						ImageTransparency = lobbyUISpring,
						BackgroundTransparency = lobbyUISpring,
						StrokeTransparency = lobbyUISpring,
						LayoutOrder = 1,
						ZIndex = tooltip + 1,
					}),
					scope:New("TextLabel")({
						Name = "Line",
						Size = UDim2.new(1, -(40 + Small), 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Font = Theme.Menu.Fonts.Header,
						RichText = true,
						Text = text,
						TextColor3 = Theme.Menu.Text,
						TextSize = Theme.FontSizes.Large,
						TextStrokeColor3 = Theme.Menu.HeaderStroke,
						TextStrokeTransparency = lobbyUISpring,
						TextTransparency = lobbyUISpring,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						LayoutOrder = 2,
						ZIndex = tooltip + 1,

						[Children] = {
							scope:New("UIPadding")({ PaddingTop = UDim.new(0, 12) }),
						},
					}),
				},
			}),
		},
	})
end