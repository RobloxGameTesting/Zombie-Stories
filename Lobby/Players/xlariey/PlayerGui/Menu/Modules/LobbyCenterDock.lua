local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ui = ReplicatedStorage.common.ZS_Framework.UI
local Theme = require(ui.Theme)
local Menu = Theme.Menu
local UIKit = require(ui.UIKit)
local Commas = require(ui.CurrencyFormat).Commas
local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)
local LobbyCenterDock = {}

function LobbyCenterDock.addIcon(scope)
	local icon = LobbyMenuShell.frame(scope, nil, "AddPlayer", UDim2.fromOffset(0, 0), UDim2.fromOffset(28, 26))
	for _, v in { { 5, 1, 10, 10 }, { 1, 13, 18, 11 }, { 17, 9, 11, 3 }, { 21, 5, 3, 11 } } do
		local guiObject = LobbyMenuShell.frame(
			scope,
			icon,
			"Shape",
			UDim2.fromOffset(v[1], v[2]),
			UDim2.fromOffset(v[3], v[4])
		)
		guiObject.BackgroundTransparency = 0
		guiObject.BackgroundColor3 = Menu.Positive
		scope:New("UICorner")({ Parent = guiObject, CornerRadius = UDim.new(0.5, 0) })
	end
	return icon
end

function LobbyCenterDock.build(scope, parent, data)
	local function computed(fn) -- 10 equivalent calls inferred from this helper
		return scope:Computed(fn)
	end
	local function position(callback, p: number): UDim2
		return UDim2.new(0.5, 0, 1, math.round(callback(data.slide) * 220) - p)
	end
	local card = UIKit.Card({
		scope = scope,
		Name = "ClassProgress",
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = computed(function(callback): UDim2 -- inferred equivalent call
			local result = callback(data.layout)
			return UDim2.fromOffset(result.xpWidth, result.xpHeight)
		end),
		Position = computed(function(callback) -- inferred equivalent call
			return position(callback, if callback(data.layout).compact then 6 else 10)
		end),
		StrokeThickness = 1,
		StrokeColor3 = Menu.Border,
		BackgroundColor3 = Menu.PanelDeep,
		ClipsDescendants = true,
	})
	local guiObject = LobbyMenuShell.frame(
		scope,
		card,
		"Progress",
		UDim2.new(),
		scope:Tween(
			computed(function(callback) -- inferred equivalent call
				return UDim2.fromScale(math.clamp(callback(data.xp) / math.max(1, callback(data.required)), 0, 1), 1)
			end),
			TweenInfo.new(0.3, Enum.EasingStyle.Quad)
		)
	)
	guiObject.BackgroundColor3 = Color3.fromRGB(19, 109, 136)
	guiObject.BackgroundTransparency = 0.15
	local guiObject2 = LobbyMenuShell.frame(
		scope,
		guiObject,
		"Highlight",
		UDim2.new(0, 0, 1, -3),
		UDim2.new(1, 0, 0, 3)
	)
	guiObject2.BackgroundColor3 = Menu.AccentCyan
	guiObject2.BackgroundTransparency = 0
	scope:New("ImageLabel")({
		Parent = card,
		Name = "ClassIcon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 7, 0.5, -8),
		ZIndex = 2,
		Image = computed(function(callback) -- inferred equivalent call
			return data.icons[callback(data.class)] or data.icons.Assault
		end),
	})
	local label = LobbyMenuShell.label(
		scope,
		card,
		"Class",
		computed(function(callback) -- inferred equivalent call
			return string.upper(callback(data.class)) .. "   LV " .. callback(data.level)
		end),
		UDim2.fromOffset(28, -1),
		UDim2.new(0.5, -28, 1, 0),
		13
	)
	local label2 = LobbyMenuShell.label(
		scope,
		card,
		"XP",
		computed(function(callback) -- inferred equivalent call
			return Commas(callback(data.xp)) .. " / " .. Commas(callback(data.required)) .. " XP"
		end),
		UDim2.new(0.5, 0, 0, -1),
		UDim2.new(0.5, -8, 1, 0),
		13,
		Menu.Text,
		Enum.TextXAlignment.Right
	)
	for _, parent2 in { label, label2 } do
		parent2.ZIndex = 3
		parent2.TextScaled = true
		parent2.TextStrokeTransparency = 0.6
		scope:New("UITextSizeConstraint")({ Parent = parent2, MaxTextSize = 14 })
	end
	local card2 = UIKit.Card({
		scope = scope,
		Parent = parent,
		Name = "SquadPreview",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = computed(function(callback) -- inferred equivalent call
			return position(callback, callback(data.layout).squadBottom)
		end),
		Size = computed(function(callback): UDim2 -- inferred equivalent call
			local len = #callback(data.rows)
			local v
			if len == 0 then
				v = 112
			else
				v = math.min(4, len) * 24 + 28 + (len > 4 and 32 or 0) + (callback(data.canInvite) and 36 or 0)
			end
			return UDim2.fromOffset(math.max(96, v), callback(data.layout).squadHeight)
		end),
		StrokeColor3 = Menu.AccentSoft,
		StrokeThickness = 2,
		BackgroundColor3 = Menu.PanelDeep,
		OnClick = data.open,
		HoverScale = 1.04,
	})
	scope:New("UIListLayout")({
		Parent = card2,
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	})
	local icon = LobbyCenterDock.addIcon(scope)
	icon.Parent = card2
	local guiObject3 = LobbyMenuShell.label(
		scope, card2, "Label", "SQUAD", UDim2.new(), UDim2.fromOffset(56, 24), 14, Menu.Positive
	)
	guiObject3.LayoutOrder = 1
	local guiObject4 = LobbyMenuShell.frame(
		scope,
		card2,
		"Portraits",
		UDim2.new(),
		computed(function(callback)
			return UDim2.fromOffset(math.min(4, #callback(data.rows)) * 24 + 4, 28)
		end)
	)
	guiObject4.LayoutOrder = 2
	local guiObject5 = LobbyMenuShell.label(
		scope,
		card2,
		"Overflow",
		computed(function(callback) -- inferred equivalent call
			return "+" .. math.max(0, #callback(data.rows) - 4)
		end),
		UDim2.new(),
		UDim2.fromOffset(28, 24),
		13,
		Menu.AccentCyan
	)
	guiObject5.LayoutOrder = 3
	local function refresh() -- 1 equivalent call inferred from this helper
		local rows = Fusion.peek(data.rows)
		icon.Visible = Fusion.peek(data.canInvite)
		guiObject3.Visible = #rows == 0
		guiObject4.Visible = #rows > 0
		guiObject5.Visible = #rows > 4
	end
	scope:Observer(data.rows):onChange(refresh)
	scope:Observer(data.canInvite):onChange(refresh)
	refresh() -- inferred equivalent call
	local computed2 = computed(function(callback) -- inferred equivalent call
		local list = callback(data.rows)
		return { table.unpack(list, 1, math.min(#list, 4)) }
	end)
	scope:Hydrate(guiObject4)({
		[scope.Children] = scope:ForPairs(computed2, function(_, scope, key, value)
			return key, UIKit.AvatarSlot({
				scope = scope,
				Name = "Member_" .. value.userId,
				Thumb = value.thumb,
				IsLeader = value.isLeader,
				Position = UDim2.fromOffset((key - 1) * 24, 0),
				Size = UDim2.fromOffset(28, 28),
				CornerRadius = UDim.new(0.5, 0),
				BorderThickness = 1,
				BorderColor3 = if value.isLeader then Menu.Accent else Menu.Border,
			})
		end),
	})
end

function LobbyCenterDock.more(scope, p, p2, close, p3, items, p4)
	local lobbyMenuShell = LobbyMenuShell.new(scope, p, p2, {
		name = "MorePanel",
		title = "MORE",
		close = close,
		width = 1080,
		zIndex = 30,
	})
	local computed = scope:Computed(function(use): boolean
		local vector = use(p3)
		return vector.X < 780 or vector.Y < 470
	end)
	local guiObject = LobbyMenuShell.frame(
		scope,
		lobbyMenuShell.body,
		"Destinations",
		UDim2.new(0.5, 0, 0.5, -16),
		UDim2.new(1, -12, 1, -42)
	)
	guiObject.AnchorPoint = Vector2.new(0.5, 0.5)
	scope:New("UISizeConstraint")({ Parent = guiObject, MaxSize = Vector2.new(960, 180) })
	scope:New("UIGridLayout")({
		Parent = guiObject,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		CellPadding = UDim2.fromOffset(10, 10),
		CellSize = scope:Computed(function(use): UDim2
			if use(computed) and use(p3).X < 620 then
				return UDim2.new(1 / 3, -8, 0.5, -6)
			end
			return UDim2.new(0.2, -9, 1, 0)
		end),
	})
	for _, item in items do
		item.Parent = guiObject
	end
	local label = LobbyMenuShell.label(
		scope,
		lobbyMenuShell.body,
		"Performance",
		p4,
		UDim2.new(0, 0, 1, -32),
		UDim2.new(1, 0, 0, 28),
		13,
		Menu.TextMuted,
		Enum.TextXAlignment.Center
	)
	label.TextScaled = true
	scope:New("UITextSizeConstraint")({ Parent = label, MaxTextSize = 14 })
	return lobbyMenuShell.root
end

function LobbyCenterDock.invite(scope, parent, data)
	local function action(text, style, xOffset, onClick)
		return UIKit.MenuAction({
			scope = scope,
			Name = text,
			Text = string.upper(text),
			Style = style,
			Position = UDim2.new(1, xOffset, 0, 41),
			Size = UDim2.fromOffset(92, 34),
			TextSize = 13,
			OnClick = onClick,
		})
	end
	local panel = LobbyPlayerInspectUI.Panel(scope, {
		Name = "SquadInvitePrompt",
		Parent = parent,
		AnchorPoint = Vector2.new(1, 0),
		ZIndex = 40,
		Size = UDim2.fromOffset(300, 80),
		Visible = data.visible,
		Position = scope:Computed(function(use): UDim2
			local scale = use(data.scale)
			local v = if use(data.docked) then 208 * scale else 12
			return UDim2.new(1, -v, 0, math.ceil(54 * scale))
		end),
		Children = {
			UIKit.AvatarSlot({
				scope = scope,
				Thumb = data.thumb,
				Position = UDim2.fromOffset(10, 12),
				Size = UDim2.fromOffset(48, 48),
				BorderThickness = 1,
			}),
			action("Decline", "Neutral", -202, data.decline),
			action("Accept", "Positive", -102, data.accept),
		},
	})
	LobbyMenuShell.label(
		scope,
		panel,
		"Inviter",
		data.name,
		UDim2.fromOffset(70, 4),
		UDim2.fromOffset(220, 20),
		15,
		Menu.AccentCyan
	)
	LobbyMenuShell.label(
		scope,
		panel,
		"Message",
		"invited you to their squad",
		UDim2.fromOffset(70, 23),
		UDim2.fromOffset(220, 16),
		12,
		Menu.TextMuted
	)
	return panel
end
return LobbyCenterDock