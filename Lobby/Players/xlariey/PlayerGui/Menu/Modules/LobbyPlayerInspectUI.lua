local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local OnEvent = Fusion.OnEvent
local peek = Fusion.peek

local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)
local PlayerRoles = require(ReplicatedStorage.common.ZS_Shared.Data.PlayerRoles)

local LobbyPlayerInspectUI = {}

LobbyPlayerInspectUI.Ripple = ButtonFeedback.Ripple
LobbyPlayerInspectUI.PointFromMouseEvent = ButtonFeedback.PointFromMouseEvent

LobbyPlayerInspectUI.ReferenceSize = Vector2.new(880, 412)
LobbyPlayerInspectUI.LinePatternImage = "rbxassetid://2294540320"
LobbyPlayerInspectUI.RosterDock = {
	Width = 180,
	RightMargin = 14,
	Top = 10,
	Gap = 10,
}

LobbyPlayerInspectUI.Colors = {
	Background = Color3.fromRGB(6, 14, 24),
	PanelTop = Color3.fromRGB(43, 71, 98),
	PanelBottom = Color3.fromRGB(10, 24, 40),
	Card = Color3.fromRGB(17, 37, 63),
	CardDeep = Color3.fromRGB(14, 33, 50),
	Border = Color3.fromRGB(70, 96, 122),
	Muted = Color3.fromRGB(200, 205, 215),
	Text = Color3.fromRGB(255, 255, 255),
	Cyan = Color3.fromRGB(143, 231, 255),
	Amber = Color3.fromRGB(255, 184, 84),
	Positive = Color3.fromRGB(152, 255, 161),
	Orange = Color3.fromRGB(255, 154, 73),
	Purple = Color3.fromRGB(183, 95, 255),
	Red = Color3.fromRGB(255, 73, 73),
	Device = Color3.fromRGB(111, 170, 190),
	Pattern = Color3.fromRGB(26, 42, 59),
}

LobbyPlayerInspectUI.Fonts = {
	Title = Enum.Font.GothamBlack,
	Header = Enum.Font.GothamBold,
	Body = Enum.Font.Gotham,
	Button = Enum.Font.GothamBold,
}

local function sequence(color, color2): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(1, color2),
	})
end

LobbyPlayerInspectUI.PanelGradient = sequence(
	LobbyPlayerInspectUI.Colors.PanelTop,
	LobbyPlayerInspectUI.Colors.PanelBottom
)

function LobbyPlayerInspectUI.ResolveRoleTheme(p)
	local playerRole = PlayerRoles.Get(p)
	local ui = playerRole.UI or PlayerRoles.Default
	return {
		Background = ui.Background,
		Pattern = ui.Pattern,
		PanelGradient = ui.PanelGradient,
		Border = ui.Border,
		Accent = ui.Primary or LobbyPlayerInspectUI.Colors.Text,
		Icon = playerRole.icon,
		Name = ui.Name,
	}
end

LobbyPlayerInspectUI.ActionStyles = {
	Invite = {
		Top = Color3.fromRGB(80, 138, 95),
		Bottom = Color3.fromRGB(35, 94, 50),
		Border = Color3.fromRGB(102, 216, 111),
		Text = LobbyPlayerInspectUI.Colors.Text,
		Icon = "+",
	},
	Trade = {
		Top = Color3.fromRGB(90, 72, 111),
		Bottom = Color3.fromRGB(45, 27, 66),
		Border = LobbyPlayerInspectUI.Colors.Purple,
		Text = LobbyPlayerInspectUI.Colors.Text,
		Icon = "⇄",
	},
	Inventory = {
		Top = Color3.fromRGB(107, 85, 70),
		Bottom = Color3.fromRGB(63, 40, 24),
		Border = LobbyPlayerInspectUI.Colors.Orange,
		Text = LobbyPlayerInspectUI.Colors.Text,
		Icon = "▤",
	},
	Profile = {
		Top = Color3.fromRGB(92, 68, 34),
		Bottom = Color3.fromRGB(48, 36, 22),
		Border = LobbyPlayerInspectUI.Colors.Amber,
		Text = LobbyPlayerInspectUI.Colors.Amber,
		Icon = "●",
	},
	Friend = {
		Top = Color3.fromRGB(39, 113, 137),
		Bottom = Color3.fromRGB(16, 54, 78),
		Border = LobbyPlayerInspectUI.Colors.Cyan,
		Accent = LobbyPlayerInspectUI.Colors.Cyan,
		Text = LobbyPlayerInspectUI.Colors.Text,
		Icon = "+",
	},
	Block = {
		Top = Color3.fromRGB(126, 68, 39),
		Bottom = Color3.fromRGB(61, 29, 22),
		Border = LobbyPlayerInspectUI.Colors.Orange,
		Text = LobbyPlayerInspectUI.Colors.Text,
		Icon = "⊘",
	},
	Report = {
		Top = Color3.fromRGB(132, 43, 53),
		Bottom = Color3.fromRGB(64, 21, 29),
		Border = LobbyPlayerInspectUI.Colors.Red,
		Text = LobbyPlayerInspectUI.Colors.Text,
		Icon = "!",
	},
}

LobbyPlayerInspectUI.CloseStyle = {
	Top = Color3.fromRGB(126, 42, 48),
	Bottom = Color3.fromRGB(62, 24, 29),
	Border = Color3.fromRGB(255, 111, 111),
	Text = LobbyPlayerInspectUI.Colors.Text,
}

function LobbyPlayerInspectUI.ReferenceScale(scope, p)
	return scope:Computed(function(use): number
		local vector = use(p)
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(
			vector.X / LobbyPlayerInspectUI.ReferenceSize.X,
			vector.Y / LobbyPlayerInspectUI.ReferenceSize.Y
		)
	end)
end

function LobbyPlayerInspectUI.Pattern(scope, props)
	props = props or {}
	return scope:New("ImageLabel")({
		Name = props.Name or "LinePattern",
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundTransparency = 1,
		Image = LobbyPlayerInspectUI.LinePatternImage,
		ImageColor3 = props.ImageColor3 or LobbyPlayerInspectUI.Colors.Pattern,
		ImageTransparency = if props.ImageTransparency == nil then 0.2 else props.ImageTransparency,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(props.TileSize or 9, props.TileSize or 9),
		ZIndex = props.ZIndex or 1,
		Visible = props.Visible == nil or props.Visible,
	})
end

function LobbyPlayerInspectUI.Panel(scope, props)
	props = props or {}
	return scope:New("Frame")({
		Name = props.Name or "InspectPanel",
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = props.BackgroundTransparency or 0,
		BorderSizePixel = 0,
		ClipsDescendants = props.ClipsDescendants or false,
		Visible = props.Visible == nil or props.Visible,
		ZIndex = props.ZIndex or 2,
		Parent = props.Parent,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = props.CornerRadius or UDim.new(0, 6) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = props.StrokeColor3 or LobbyPlayerInspectUI.Colors.Border,
				Thickness = props.StrokeThickness or 2,
				Transparency = props.StrokeTransparency or 0,
			}),
			scope:New("UIGradient")({
				Color = props.Gradient or LobbyPlayerInspectUI.PanelGradient,
				Rotation = 90,
			}),
			props.Children,
		},
	})
end

local function outlinedShape(scope, props)
	return scope:New("Frame")({
		Name = props.Name,
		Position = props.Position,
		Size = props.Size,
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = props.Visible,
		ZIndex = props.ZIndex,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = props.CornerRadius }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = props.Color,
				Thickness = props.Thickness or 1.5,
			}),
			props.Children,
		},
	})
end

function LobbyPlayerInspectUI.DeviceGlyph(scope, props)
	props = props or {}
	local kind = props.Kind or "Desktop"
	local color = props.Color or LobbyPlayerInspectUI.Colors.Device
	local zIndex = props.ZIndex or 3
	local function isKind(p) -- 4 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return use(kind) == p
		end)
	end

	return scope:New("Frame")({
		Name = props.Name or "DeviceGlyph",
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = props.Size or UDim2.fromOffset(20, 18),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		[scope.Children] = {
			outlinedShape(scope, {
				Name = "Phone",
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(9, 14),
				CornerRadius = UDim.new(0, 2),
				Color = color,
				Visible = isKind("Phone"), -- inferred equivalent call
				ZIndex = zIndex,
				Children = {
					scope:New("Frame")({
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 1, -1),
						Size = UDim2.fromOffset(3, 1),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						ZIndex = zIndex,
					}),
				},
			}),
			outlinedShape(scope, {
				Name = "Tablet",
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(15, 11),
				CornerRadius = UDim.new(0, 2),
				Color = color,
				Visible = isKind("Tablet"), -- inferred equivalent call
				ZIndex = zIndex,
			}),
			outlinedShape(scope, {
				Name = "Console",
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(17, 10),
				CornerRadius = UDim.new(0, 5),
				Color = color,
				Visible = isKind("Console"), -- inferred equivalent call
				ZIndex = zIndex,
				Children = {
					scope:New("Frame")({
						Position = UDim2.fromOffset(4, 3),
						Size = UDim2.fromOffset(1, 4),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						ZIndex = zIndex,
					}),
					scope:New("Frame")({
						Position = UDim2.fromOffset(2.5, 4.5),
						Size = UDim2.fromOffset(4, 1),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						ZIndex = zIndex,
					}),
					scope:New("Frame")({
						Position = UDim2.fromOffset(12, 4),
						Size = UDim2.fromOffset(2, 2),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						ZIndex = zIndex,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
						},
					}),
				},
			}),
			outlinedShape(scope, {
				Name = "Desktop",
				Position = UDim2.fromOffset(2, 2),
				Size = UDim2.fromOffset(16, 10),
				CornerRadius = UDim.new(0, 2),
				Color = color,
				Visible = isKind("Desktop"), -- inferred equivalent call
				ZIndex = zIndex,
				Children = {
					scope:New("Frame")({
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 1, 1),
						Size = UDim2.fromOffset(2, 3),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						ZIndex = zIndex,
					}),
					scope:New("Frame")({
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 1, 4),
						Size = UDim2.fromOffset(8, 1),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						ZIndex = zIndex,
					}),
				},
			}),
		},
	})
end

function LobbyPlayerInspectUI.ActionButton(scope, props)
	local style = props.Style or LobbyPlayerInspectUI.ActionStyles.Friend
	local disabled = props.Disabled or scope:Value(false)
	local value = scope:Value(false)
	local height = props.Height or 44
	local compact = props.Compact == true
	local iconOnly = props.IconOnly == true
	local flag = props.Thumb ~= nil and props.Thumb ~= ""
	local hoverSound = props.HoverSound or UIKit.UISounds.HoverSound
	local xOffset = if compact then 0 else 22

	local textColor = scope:Computed(function(use)
		return if use(disabled) then LobbyPlayerInspectUI.Colors.Muted else style.Accent or style.Border
	end)
	local color = scope:Computed(function(use)
		if use(disabled) then
			return sequence(Color3.fromRGB(64, 70, 76), Color3.fromRGB(38, 42, 47))
		end
		local top = style.Top
		local bottom = style.Bottom
		if use(value) then
			top = top:Lerp(Color3.new(1, 1, 1), 0.08)
			bottom = bottom:Lerp(Color3.new(1, 1, 1), 0.05)
		end
		return sequence(top, bottom)
	end)
	local textButton

	textButton = scope:New("TextButton")({
		Name = props.Name or props.Text,
		Size = props.Size or UDim2.new(1, 0, 0, height),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = props.Visible == nil or props.Visible,
		ZIndex = props.ZIndex or 4,
		[OnEvent("MouseEnter")] = function()
			if not peek(disabled) then
				value:set(true)
				hoverSound:Play()
			end
		end,
		[OnEvent("MouseLeave")] = function()
			value:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function(a, b)
			if textButton and not peek(disabled) then
				ButtonFeedback.Ripple(
					textButton,
					ButtonFeedback.PointFromMouseEvent(a, b),
					style.Accent or style.Border
				)
			end
		end,
		[OnEvent("Activated")] = function()
			if not peek(disabled) then
				(props.ButtonSound or UIKit.UISounds.ClickSound):Play()
				props.OnClick()
			end
		end,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = scope:Computed(function(use)
					return if use(disabled) then LobbyPlayerInspectUI.Colors.Border else style.Border
				end),
				Thickness = 1,
			}),
			scope:New("UIGradient")({ Color = color, Rotation = 90 }),
			if flag
				then scope:New("ImageLabel")({
					Name = "Avatar",
					AnchorPoint = if iconOnly then Vector2.new(0.5, 0.5) else Vector2.new(0, 0),
					Position = if iconOnly then UDim2.fromScale(0.5, 0.5) else UDim2.fromOffset(4, 4),
					Size =
						if iconOnly then UDim2.new(1, -12, 1, -12) else UDim2.fromOffset(24, math.max(20, height - 8)),
					BackgroundTransparency = 1,
					Image = props.Thumb,
					ImageColor3 = if iconOnly then textColor else Color3.new(1, 1, 1),
					ScaleType = if iconOnly then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
					ZIndex = (props.ZIndex or 4) + 1,
					[scope.Children] = {
						if iconOnly then scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }) else nil,
						if iconOnly then nil else scope:New("UICorner")({ CornerRadius = UDim.new(0, 4) }),
					},
				})
				else nil,

			if compact
				then nil
				else scope:New("Frame")({
					Name = "IconBlock",
					Position = UDim2.fromOffset(12, math.floor((height - 22) / 2)),
					Size = UDim2.fromOffset(xOffset, 22),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.55,
					BorderSizePixel = 0,
					ZIndex = (props.ZIndex or 4) + 1,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, 4) }),
						scope:New("TextLabel")({
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							Text = style.Icon or "",
							Font = LobbyPlayerInspectUI.Fonts.Header,
							TextColor3 = textColor,
							TextSize = 12,
							TextYAlignment = Enum.TextYAlignment.Center,
							ZIndex = (props.ZIndex or 4) + 2,
						}),
					},
				}),
			scope:New("TextLabel")({
				Name = "Label",
				Position = if props.CenterText or iconOnly
					then UDim2.fromScale(0, 0)
					elseif compact and flag then UDim2.fromOffset(34, 0)
					elseif compact then UDim2.fromOffset(8, 0)
					else UDim2.fromOffset(44, 0),
				Size = if props.CenterText or iconOnly
					then UDim2.fromScale(1, 1)
					elseif compact and flag then UDim2.new(1, -46, 1, 0)
					elseif compact then UDim2.new(1, -28, 1, 0)
					else UDim2.new(1, -70, 1, 0),
				BackgroundTransparency = 1,
				Text = props.Text,
				Font = LobbyPlayerInspectUI.Fonts.Button,
				TextColor3 = scope:Computed(function(use)
					return if use(disabled) then LobbyPlayerInspectUI.Colors.Muted else style.Text
				end),
				TextTransparency = scope:Computed(function(use)
					return if use(disabled) then 0.35 else 0
				end),
				TextSize = props.TextSize or (if compact then 11 else 13),
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment =
					if props.CenterText or iconOnly then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
				ZIndex = (props.ZIndex or 4) + 1,
			}),
			if props.HideChevron then nil else scope:New("TextLabel")({
				Name = "Chevron",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 0),
				Size = UDim2.fromOffset(12, height),
				BackgroundTransparency = 1,
				Text = "›",
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = textColor,
				TextSize = if compact then 13 else 15,
				ZIndex = (props.ZIndex or 4) + 1,
			}),
		},
	})
	return textButton
end

function LobbyPlayerInspectUI.CloseButton(scope, options)
	local clone = table.clone(options or {})
	clone.Name = clone.Name or "Close"
	clone.Size = clone.Size or UDim2.fromOffset(32, 32)
	clone.Text = clone.Text or "×"
	clone.Style = clone.Style or LobbyPlayerInspectUI.CloseStyle
	clone.Height = clone.Height or 32
	clone.Compact = true
	clone.CenterText = true
	clone.HideChevron = true
	clone.TextSize = clone.TextSize or 20
	return LobbyPlayerInspectUI.ActionButton(scope, clone)
end

return LobbyPlayerInspectUI