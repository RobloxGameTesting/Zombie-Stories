local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Menu = require(ReplicatedStorage.common.ZS_Framework.UI.Theme).Menu
local AvatarProvider = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.AvatarProvider)
local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local LobbySquadPresentation = require(script.Parent.LobbySquadPresentation)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)
local LobbyBlockList = require(script.Parent.LobbyBlockList)
local LobbyNet = require(script.Parent.LobbyNet)
local LocalPlayer = Players.LocalPlayer
local peek = Fusion.peek

local function scrolling(scope, parent, name, p)
	return scope:New("ScrollingFrame")({
		Name = name,
		Parent = parent,
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 1, -48),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Menu.Border,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 6),
			}),
			scope:New("UIGridLayout")({
				SortOrder = Enum.SortOrder.LayoutOrder,
				CellPadding = UDim2.fromOffset(12, 10),
				CellSize = scope:Computed(function(use)
					return if use(p) == 2 then UDim2.new(0.5, -7, 0, 64) else UDim2.new(1, 0, 0, 64)
				end),
			}),
		},
	})
end

local function playerCard(scope, data, layoutOrder)
	local kind = scope:Value(data.device or "Desktop")
	if data.player then
		local function refreshDevice() -- 1 equivalent call inferred from this helper
			kind:set(data.player:GetAttribute("LobbyDevice") or "Desktop")
		end
		table.insert(scope, data.player:GetAttributeChangedSignal("LobbyDevice"):Connect(refreshDevice))
		refreshDevice() -- inferred equivalent call
	end
	local card = UIKit.Card({
		scope = scope,
		Name = "Player_" .. data.userId,
		LayoutOrder = layoutOrder,
		BackgroundColor3 = Menu.PanelDeep,
		StrokeThickness = 1,
		StrokeColor3 = if data.isLeader then Menu.Accent else Menu.Border,
		Children = {
			UIKit.AvatarSlot({
				scope = scope,
				Thumb = data.thumb,
				IsLeader = data.isLeader,
				BorderThickness = 1,
				Position = UDim2.fromOffset(9, 10),
				Size = UDim2.fromOffset(44, 44),
			}),
			LobbyPlayerInspectUI.DeviceGlyph(scope, { Kind = kind, Position = UDim2.new(1, -122, 0, 12) }),
		},
	})
	LobbyMenuShell.label(scope, card, "DisplayName", data.name, UDim2.fromOffset(64, 8), UDim2.new(1, -190, 0, 22), 15)
	LobbyMenuShell.label(
		scope,
		card,
		"Username",
		"@" .. data.username,
		UDim2.fromOffset(64, 31),
		UDim2.new(1, -166, 0, 21),
		12,
		Menu.TextMuted
	)
	return card
end

return function(scope, p, data)
	local function computed(fn) -- 17 equivalent calls inferred from this helper
		return scope:Computed(fn)
	end
	local visible = computed(function(callback): boolean -- inferred equivalent call
		local vector = callback(data.viewport)
		return vector.X < 800 or vector.Y < 460
	end)
	local value = scope:Value(true)
	local state = scope:Value(false)
	local value2 = scope:Value("")
	local scopeState = scope:Value({})
	local state2 = scope:Value({})
	local userIdSet = {}
	local state3 = scope:Value(0)
	table.insert(
		scope,
		LobbyBlockList.Changed:Connect(function()
			state3:set(peek(state3) + 1)
		end)
	)

	local privateServerOwnerId = workspace.Values.PrivateServerOwnerId
	local value3 = scope:Value(privateServerOwnerId.Value ~= 0)
	table.insert(
		scope,
		privateServerOwnerId.Changed:Connect(function(p)
			value3:set(p ~= 0)
		end)
	)

	local lobbyMenuShell = LobbyMenuShell.new(scope, p, data.open, {
		name = "SquadPanel",
		width = 1450,
		zIndex = 32,
		title = computed(function(callback) -- inferred equivalent call
			return callback(visible) and "" or "SQUAD"
		end),
		close = data.close,
	})
	local thumb = scope:Value(AvatarProvider.GetHeadshot(0))
	task.spawn(function()
		thumb:set(AvatarProvider.GetHeadshot(LocalPlayer.UserId))
	end)
	local v = {
		userId = LocalPlayer.UserId,
		name = LocalPlayer.DisplayName,
		username = LocalPlayer.Name,
		thumb = thumb,
		isSelf = true,
		player = LocalPlayer,
		device = LocalPlayer:GetAttribute("LobbyDevice"),
	}
	local computed2 = computed(function(callback) -- inferred equivalent call
		local result = callback(data.rows)
		return if #result == 0 then { v } else result
	end)
	local function isVip(callback) -- 3 equivalent calls inferred from this helper
		return callback(value3) and not callback(data.stage)
	end
	local state4 = computed(function(callback) -- inferred equivalent call
		local _, v = LobbySquadPresentation.capacity(#callback(computed2), isVip(callback)) -- inferred equivalent call
		return v
	end)
	local computed3 = computed(function(callback) -- inferred equivalent call
		local capacity = LobbySquadPresentation.capacity(#callback(computed2), isVip(callback)) -- inferred equivalent call
		return "YOUR SQUAD   " .. capacity
	end)
	local visible2 = computed(function(callback) -- inferred equivalent call
		return not callback(visible) or callback(value)
	end)
	local visible3 = computed(function(callback) -- inferred equivalent call
		return not callback(visible) or not callback(value)
	end)
	local guiObject = LobbyMenuShell.frame(
		scope,
		lobbyMenuShell.body,
		"SquadContent",
		UDim2.new(0.5, 0, 0.5, 0),
		UDim2.new(1, -8, 1, 0)
	)
	guiObject.AnchorPoint = Vector2.new(0.5, 0.5)
	scope:New("UISizeConstraint")({ Parent = guiObject, MaxSize = Vector2.new(1450, 640) })
	local computed4 = computed(function(callback) -- inferred equivalent call
		return if callback(visible) then 0 else math.clamp(math.floor(callback(data.viewport).X * 0.32), 332, 460)
	end)
	local frame = scope:New("Frame")({
		Name = "Members",
		Parent = guiObject,
		BackgroundTransparency = 1,
		Visible = visible3,
		Size = computed(function(callback) -- inferred equivalent call
			return if callback(visible) then UDim2.new(1, 0, 1, -52) else UDim2.new(0, callback(computed4), 1, -52)
		end),
	})
	local frame2 = scope:New("Frame")({
		Name = "InvitePlayers",
		Parent = guiObject,
		BackgroundTransparency = 1,
		Visible = visible2,
		Position = computed(function(callback) -- inferred equivalent call
			return UDim2.fromOffset(if callback(visible) then 0 else callback(computed4) + 22, 0)
		end),
		Size = computed(function(callback) -- inferred equivalent call
			return UDim2.new(1, if callback(visible) then 0 else -callback(computed4) - 22, 1, -52)
		end),
	})
	LobbyMenuShell.label(
		scope,
		frame,
		"Capacity",
		computed3,
		UDim2.fromOffset(6, 0),
		UDim2.new(1, -12, 0, 44),
		17,
		Menu.AccentCyan
	)
	local scrollingFrame = scrolling(scope, frame, "SquadRows", 1)
	local computed5 = computed(function(callback) -- inferred equivalent call
		local clone = table.clone(callback(computed2))
		if not isVip(callback) then -- inferred equivalent call
			while #clone < 6 do
				table.insert(clone, { empty = true })
			end
		end

		return clone
	end)
	scope:Hydrate(scrollingFrame)({
		[scope.Children] = scope:ForPairs(computed5, function(_, scope, layoutOrder, value)
			if value.empty then
				local card = UIKit.Card({
					scope = scope,
					Name = "EmptySlot",
					LayoutOrder = layoutOrder,
					BackgroundTransparency = 0.55,
					StrokeTransparency = 0.6,
				})
				LobbyMenuShell.label(
					scope,
					card,
					"Available",
					"OPEN SLOT",
					UDim2.fromOffset(16, 0),
					UDim2.new(1, -32, 1, 0),
					12,
					Menu.TextMuted
				)
				return layoutOrder, card
			end
			local card = playerCard(scope, value, layoutOrder)
			if value.isLeader and not value.isSelf then
				LobbyMenuShell.label(
					scope,
					card,
					"Role",
					"LEADER",
					UDim2.new(1, -96, 0, 0),
					UDim2.fromOffset(84, 64),
					13,
					Menu.Accent,
					Enum.TextXAlignment.Center
				)
			else
				local v = if value.isSelf then value.isLeader and "DISBAND" or "LEAVE" else "KICK"
				UIKit.MenuAction({
					scope = scope,
					Parent = card,
					Name = v,
					Text = v,
					Style = "Danger",
					TextSize = 12,
					Position = UDim2.new(1, -94, 0.5, -20),
					Size = UDim2.fromOffset(84, 40),
					Visible = scope:Computed(function(use)
						return #use(data.rows) > 0 and (value.isSelf or use(data.canInvite))
					end),
					OnClick = function()
						if peek(data.stage) or value.preview then
							data.toast("Squad preview only")
							return
						end
						if value.isSelf then
							LobbyNet.squadLeave()
						elseif peek(data.canInvite) then
							LobbyNet.squadKick(value.userId)
						end
					end,
				})
			end
			return layoutOrder, card
		end),
	})
	for i, text in { "Squad", "Invite" } do
		UIKit.MenuAction({
			scope = scope,
			Parent = lobbyMenuShell.header,
			Name = text .. "Tab",
			Text = string.upper(text),
			Position = UDim2.fromOffset(6 + (i - 1) * 112, 7),
			Size = UDim2.fromOffset(104, 42),
			Visible = visible,
			Style = computed(function(callback) -- inferred equivalent call
				return callback(value) == (i == 2) and "Selected" or "Neutral"
			end),
			OnClick = function()
				value:set(i == 2)
			end,
		})
	end
	local textBox = scope:New("TextBox")({
		Name = "Search",
		Parent = frame2,
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -194, 0, 38),
		BackgroundColor3 = Menu.PanelInset,
		TextColor3 = Menu.Text,
		PlaceholderText = "Invite players by name",
		PlaceholderColor3 = Menu.TextMuted,
		Font = Menu.Fonts.Header,
		TextSize = 14,
		Text = "",
		ClearTextOnFocus = false,
		[scope.Out("Text")] = value2,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			scope:New("UIStroke")({ Color = Menu.Border, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		},
	})
	for i, text in { "All", "Friends" } do
		UIKit.MenuAction({
			scope = scope,
			Parent = frame2,
			Name = text,
			Text = string.upper(text),
			TextSize = 12,
			Position = UDim2.new(1, -182 + (i - 1) * 90, 0, 4),
			Size = UDim2.fromOffset(82, 38),
			Style = computed(function(callback) -- inferred equivalent call
				return callback(state) == (i == 2) and "Selected" or "Neutral"
			end),
			OnClick = function()
				state:set(i == 2)
			end,
		})
	end

	local function lookup()
		if not peek(data.open) or not peek(state) or peek(data.stage) then
			return
		end
		for _, v in peek(data.invites) do
			local userId = v.userId
			if not userIdSet[userId] then
				userIdSet[userId] = true
				task.spawn(function()
					local success, result = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, userId)
					local clone = table.clone(peek(state2))
					clone[userId] = success and result == true
					state2:set(clone)
					if not success then
						userIdSet[userId] = nil
					end
				end)
			end
		end
	end
	local computed6 = computed(function(callback) -- inferred equivalent call
		local list = callback(data.invites)
		local v2 = callback(state2)
		if callback(data.stage) then
			list = {}
			v2 = {}
			for i = 7, 13 do
				local userId = -100000 - i
				table.insert(list, {
					userId = userId,
					name = "Ranger " .. i,
					username = "Preview" .. i,
					thumb = v.thumb,
					preview = true,
				})
				v2[userId] = i % 2 == 0
			end
		end
		return LobbySquadPresentation.candidates(list, callback(value2), callback(state), v2)
	end)
	local scrollingFrame2 = scrolling(
		scope,
		frame2,
		"Candidates",
		computed(function(callback)
			return if callback(data.viewport).X >= 1120 and not callback(visible) then 2 else 1
		end)
	)
	local function send(data2)
		if peek(data.stage) or data2.preview then
			data.toast("Squad preview only")
			return
		end

		if
			peek(scopeState)[data2.userId]
			or not peek(data.canInvite)
			or peek(state4)
			or LobbyBlockList.isRestricted(data2.userId)
			or not data2.player.Parent
		then
			return
		end
		local clone = table.clone(peek(scopeState))
		local v = {}
		clone[data2.userId] = v
		scopeState:set(clone)
		LobbyNet.squadInvite(data2.userId)
		data.toast("Invited " .. data2.name .. " to your squad")
		task.delay(8, function()
			local clone = table.clone(peek(scopeState))
			if clone[data2.userId] == v then
				clone[data2.userId] = nil
				scopeState:set(clone)
			end
		end)
	end
	scope:Hydrate(scrollingFrame2)({
		[scope.Children] = scope:ForPairs(computed6, function(_, scope, key, value)
			local card = playerCard(scope, value, key)
			local text = scope:Computed(function(use): string
				use(state3)
				if not use(data.canInvite) then
					return "LEADER ONLY"
				end
				if use(state4) then
					return "FULL"
				end
				if LobbyBlockList.isRestricted(value.userId) then
					return "UNAVAILABLE"
				end
				if use(scopeState)[value.userId] then
					return "SENT"
				end
				return "INVITE"
			end)
			local enabled = scope:Computed(function(use)
				return use(text) == "INVITE"
			end)
			UIKit.MenuAction({
				scope = scope,
				Parent = card,
				Name = "Invite",
				Text = text,
				Enabled = enabled,
				TextSize = 13,
				Style = scope:Computed(function(use)
					return use(enabled) and "Positive" or "Disabled"
				end),
				Position = UDim2.new(1, -94, 0.5, -20),
				Size = UDim2.fromOffset(84, 40),
				OnClick = function()
					send(value)
				end,
			})
			return key, card
		end),
	})
	local label = LobbyMenuShell.label(
		scope,
		frame2,
		"Empty",
		computed(function(callback) -- inferred equivalent call
			if #callback(computed6) > 0 then
				return ""
			end
			if callback(value2) ~= "" then
				return "No players match your search."
			end
			return callback(state) and "No friends in this lobby yet." or "No other players available."
		end),
		UDim2.fromOffset(0, 48),
		UDim2.new(1, 0, 1, -48),
		15,
		Menu.TextMuted,
		Enum.TextXAlignment.Center
	)
	label.TextWrapped = true
	UIKit.MenuAction({
		scope = scope,
		Parent = guiObject,
		Name = "InviteFriends",
		Text = "INVITE ROBLOX FRIENDS",
		Style = "Positive",
		Position = UDim2.new(1, -234, 1, -44),
		Size = UDim2.fromOffset(228, 42),
		OnClick = function()
			if peek(data.stage) then
				data.toast("Squad preview only")
				return
			end
			local success, result = pcall(SocialService.CanSendGameInviteAsync, SocialService, LocalPlayer)
			if
				peek(data.open)
				and (
					not success
					or not result
					or not pcall(SocialService.PromptGameInvite, SocialService, LocalPlayer)
				)
			then
				data.toast("Friend invites are unavailable")
			end
		end,
	})
	LobbyMenuShell.label(
		scope,
		guiObject,
		"Hint",
		computed(function(callback): string -- inferred equivalent call
			if callback(state4) then
				return "Squad full"
			end
			if not callback(data.canInvite) then
				return "Only the leader can invite players"
			end
			return #callback(data.rows) == 0 and "Invite a player to start a squad" or "You lead this squad"
		end),
		UDim2.new(0, 6, 1, -44),
		UDim2.new(1, -250, 0, 42),
		13,
		Menu.TextMuted
	)
	scope:Observer(data.invites):onChange(lookup)
	scope:Observer(state):onChange(function()
		scrollingFrame2.CanvasPosition = Vector2.zero
		lookup()
	end)
	scope:Observer(value2):onChange(function()
		scrollingFrame2.CanvasPosition = Vector2.zero
	end)
	scope:Observer(data.open):onChange(function()
		if textBox:IsFocused() then
			textBox:ReleaseFocus()
		end
		if peek(data.open) then
			textBox.Text = ""
			state:set(false)
			value:set(peek(data.canInvite) and not peek(state4))
			scrollingFrame2.CanvasPosition = Vector2.zero
			scrollingFrame.CanvasPosition = Vector2.zero
		end
	end)
	table.insert(
		scope,
		LobbyNet.onEvent("SquadError", function()
			scopeState:set({})
		end)
	)
end