local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)
local StorySelect = require(script.Parent.StorySelect)
local LobbyBrowser = require(script.Parent.LobbyBrowser)
local LobbyBrowserData = require(script.Parent.LobbyBrowserData)
local LobbyBrowserEmptyGuide = require(script.Parent.LobbyBrowserEmptyGuide)
local LobbyNet = require(script.Parent.LobbyNet)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)

local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local HostJoinController = {}
local scope, openState, value, filter, pending, text
local friendsOnly
local done = false
local currentCloseCallback, currentOpenCallback, currentSquadStartHandler
local hasCurrentPending = false
local hasCurrentPending2 = false
local currentValue = false

local v = if RunService:IsStudio() then {} else nil
local dict = {
	missing = "That lobby has closed. Choose another lobby.",
	busy = "A join is already in progress. Please try again shortly.",
	deploying = "That lobby is already deploying.",
	full = "There isn't enough room for your whole group.",
	friends_only = "You must be a friend of this lobby's host to join.",
	friendship_unavailable = "Couldn't check friendship. Please try again.",
	difficulty = "You or a squad member hasn't unlocked this difficulty.",
	squad_changed = "Your squad changed. Please try again.",
	squad_leader = "Only your squad leader can join a lobby for the group.",
	already_queued = "You or a squad member is already in a lobby.",
	room_unavailable = "That briefing room is unavailable. Please try another lobby.",
	changed = "That lobby changed. Please try again.",
}

function HostJoinController.Close()
	if openState then
		openState:set(false)
		ModifierTooltip.hide()
	end
end

function HostJoinController.Dismiss()
	hasCurrentPending2 = Fusion.peek(pending) ~= nil
	HostJoinController.Close()
	if currentCloseCallback then
		currentCloseCallback()
	end
end

local function emit(callback)
	if _G.MenuDebounce == true or Fusion.peek(pending) or currentValue then
		return
	end
	_G.MenuDebounce = true
	if callback() ~= false then
		local v = {}
		currentValue = v
		task.delay(10, function()
			if currentValue == v then
				currentValue = false
			end
		end)
		HostJoinController.Close()
	else
		text:set("Your squad leader is choosing the story")
	end
	task.delay(1, function()
		_G.MenuDebounce = false
	end)
end

function HostJoinController.Init()
	if done then
		return
	end
	done = true
	scope = Fusion.scoped(Fusion, fusion_utils)
	openState, value, filter = scope:Value(false), scope:Value("Browse"), scope:Value("Public")
	pending, text = scope:Value(nil), scope:Value("")
	local groupSize = scope:Value(1)
	local value2 = scope:Value(nil)
	local value3 = scope:Value(Vector2.new(900, 430))
	local headerHeight = scope:Computed(function(use)
		return if use(value) == "Browse" and use(value3).X < 680 then 100 else 58
	end)
	local screenGui = scope:New("ScreenGui")({
		Name = "FusionPlay",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 25,

		Enabled = not LobbyMenuShell.enabled and openState,
	})
	local lobbyMenuShell = if LobbyMenuShell.enabled
		then LobbyMenuShell.new(scope, screenGui, openState, {
			name = "PlayPanel",
			headerName = "BrowserHeader",
			headerHeight = headerHeight,
			width = 1560,
			exclusive = true,
			close = HostJoinController.Dismiss,
			footer = scope:Computed(function(use)
				return if use(text) ~= "" then 44 else 0
			end),
		})
		else nil

	local guiObject = if lobbyMenuShell
		then lobbyMenuShell.root
		else UIKit.Card({
			scope = scope,
			Name = "PlayPanel",
			Parent = screenGui,
			Size = UDim2.fromScale(0.96, 0.94),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Children = {
				scope:New("UISizeConstraint")({
					MaxSize = scope:Tween(
						scope:Computed(function(use): Vector2
							local result = use(value2)
							local y
							if use(value) == "Create" and result then
								y = use(headerHeight) + result + 8
							else
								y = 760
							end

							return Vector2.new(1360, y)
						end),
						TweenInfo.new(
							Theme.Animations.Fast,
							Theme.Animations.EasingStyle,
							Theme.Animations.EasingDirection
						)
					),
				}),
			},
		})
	value3:set(guiObject.AbsoluteSize)
	table.insert(
		scope,
		guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			value3:set(guiObject.AbsoluteSize)
		end)
	)

	local parent = if lobbyMenuShell
		then lobbyMenuShell.body
		else scope:New("Frame")({
			Name = "Body",
			Parent = guiObject,
			BackgroundTransparency = 1,
			Position = scope:Computed(function(use)
				return UDim2.fromOffset(12, use(headerHeight))
			end),
			Size = scope:Computed(function(use)
				return UDim2.new(
					1,
					-24,
					1,
					-use(headerHeight) - (use(text) ~= "" and 44 or use(value) == "Create" and 8 or 12)
				)
			end),
		})
	if LobbyUIFlags.BriefingFriendsOnly then
		friendsOnly = scope:Value(false)
	end
	local lobbyBrowserData = LobbyBrowserData(scope, workspace:WaitForChild("QueueData"))
	local lobbyBrowser = LobbyBrowser({
		scope = scope,
		Parent = parent,
		Data = lobbyBrowserData,
		Filter = filter,
		Pending = pending,
		GroupSize = groupSize,
		Fullscreen = LobbyMenuShell.enabled,
		Visible = scope:Computed(function(use)
			return use(value) == "Browse"
		end),
		OnJoin = HostJoinController.Join,
	})
	StorySelect({
		scope = scope,
		Parent = parent,
		Embedded = true,
		Fullscreen = LobbyMenuShell.enabled,
		ChapterMiddleLift = scope:Computed(function(use): number
			if
				not LobbyMenuShell.enabled
				and UserInputService.TouchEnabled
				and not UserInputService.KeyboardEnabled
				and use(value3).X >= 740
			then
				return 63
			end
			return 0
		end),
		onPreferredHeightChanged = function(p)
			value2:set(p)
		end,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.zero,
		OpenState = openState,
		FriendsOnly = friendsOnly,
		RegisterTestAction = if v
			then function(key, p)
				v[key] = p
			end
			else nil,

		Visible = scope:Computed(function(use)
			return use(value) == "Create"
		end),
		onPlay = function(p, p2, p3, p4)
			emit(function(): boolean
				if currentSquadStartHandler then
					local v, v2 = currentSquadStartHandler(p, p2, p3, p4)
					if v == true then
						return v2 ~= false
					end
				end
				LobbyNet.createPublicQueue(
					p,
					p2,
					p3,
					p4,
					friendsOnly ~= nil and Fusion.peek(friendsOnly)
				)
				return true
			end)
		end,
		onSolo = function(p, p2, p3, p4)
			emit(function(): boolean
				LobbyNet.playSolo(p, p2, p3, p4)
				return true
			end)
		end,
		onClose = HostJoinController.Dismiss,
	})

	local parent2 = if lobbyMenuShell
		then lobbyMenuShell.header
		else scope:New("Frame")({
			Name = "BrowserHeader",
			Parent = guiObject,
			BackgroundTransparency = 1,
			Size = scope:Computed(function(use)
				return UDim2.new(1, 0, 0, use(headerHeight))
			end),
		})
	local card = UIKit.Card({
		scope = scope,
		Name = "ModeToggle",
		Parent = parent2,
		Position = if lobbyMenuShell then UDim2.new(0.5, -108, 0, 7) else UDim2.fromOffset(12, 7),
		Size = UDim2.fromOffset(216, 44),
		BackgroundColor3 = Theme.Menu.PanelInset,
		StrokeColor3 = Theme.Menu.Border,
	})
	for i, text2 in ipairs({ "Browse", "Create" }) do
		local computed = scope:Computed(function(use)
			return use(value) == text2
		end)
		UIKit.MenuAction({
			scope = scope,
			Parent = card,
			Name = text2,
			Text = string.upper(text2),
			Position = UDim2.fromOffset(4 + (i - 1) * 104, 4),
			Size = UDim2.fromOffset(104, 36),
			BackgroundTransparency = scope:Computed(function(use)
				return if use(computed) then 0 else 1
			end),
			StrokeTransparency = scope:Computed(function(use)
				return if use(computed) then 0 else 1
			end),
			Style = scope:Computed(function(use)
				return use(computed) and "Selected" or "Neutral"
			end),
			OnClick = function()
				HostJoinController.SelectTab(text2)
			end,
		})
	end
	for i, text2 in ipairs({ "Public", "Friends" }) do
		UIKit.MenuAction({
			scope = scope,
			Parent = parent2,
			Name = text2,
			Text = string.upper(text2),
			Size = UDim2.fromOffset(82, 34),
			Position = scope:Computed(function(use): UDim2
				if use(value3).X < 680 then
					return UDim2.fromOffset(12 + (i - 1) * 90, 58)
				end
				return UDim2.fromOffset((lobbyMenuShell and 10 or 232) + (i - 1) * 90, 12)
			end),
			Visible = scope:Computed(function(use)
				return use(value) == "Browse"
			end),
			Style = scope:Computed(function(use)
				return use(filter) == text2 and "Filter" or "Neutral"
			end),
			OnClick = function()
				HostJoinController.SetFilter(text2)
			end,
		})
	end
	scope:New("TextLabel")({
		Name = "LobbyCount",
		Parent = parent2,
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = scope:Computed(function(use)
			return if use(value3).X < 680 then UDim2.new(1, -12, 0, 58) else UDim2.new(1, -68, 0, 12)
		end),
		Size = UDim2.fromOffset(148, 34),
		TextColor3 = Theme.Menu.TextMuted,
		Font = Theme.Menu.Fonts.Button,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = scope:Computed(function(use)
			if use(value) == "Create" then
				return ""
			end
			local count = use(lobbyBrowser.Count)
			local text = use(filter) == "Friends" and " FRIEND" or ""
			return count .. text .. (count == 1 and " LOBBY" or " LOBBIES")
		end),
	})
	if not lobbyMenuShell then
		local close = UIKit.CloseButton({
			scope = scope,
			Size = UDim2.fromOffset(44, 44),
			Position = UDim2.new(1, -12, 0, 7),
			AnchorPoint = Vector2.new(1, 0),
			OnClick = HostJoinController.Dismiss,
		})
		close.Name = "Close"
		close.Parent = parent2
	end
	LobbyBrowserEmptyGuide({
		scope = scope,
		Parent = guiObject,
		Target = card.Create,
		Fullscreen = LobbyMenuShell.enabled,
		Visible = scope:Computed(function(use)
			return use(openState)
				and use(value) == "Browse"
				and use(filter) == "Public"
				and use(lobbyBrowser.Count) == 0
		end),
	})
	scope:New("TextLabel")({
		Name = "JoinMessage",
		Parent = guiObject,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 1, -39),
		Size = UDim2.new(1, -32, 0, 30),
		Text = text,
		TextWrapped = true,
		Font = Theme.Menu.Fonts.Button,
		TextSize = 14,
		TextColor3 = Theme.Menu.Accent,
	})
	table.insert(
		scope,
		LobbyNet.onEvent("SquadUpdate", function(p)
			groupSize:set(math.max(1, #(p.members or {})))
		end)
	)

	table.insert(
		scope,
		LobbyNet.onEvent("BrowserJoinResult", function(p, flag, key)
			if Fusion.peek(pending) ~= p then
				return
			end
			pending:set(nil)
			if flag then
				HostJoinController.Close()
			else
				if hasCurrentPending and not hasCurrentPending2 then
					HostJoinController.Open()
				end
				text:set(dict[key] or "Couldn't join that lobby. Please try again.")
			end
			hasCurrentPending = false
		end)
	)

	table.insert(
		scope,
		LobbyNet.onEvent("JoinedQueue", function()
			currentValue = false
			hasCurrentPending = Fusion.peek(pending) ~= nil
			HostJoinController.Close()
		end)
	)

	local function createRejected()
		if currentValue then
			currentValue = false
			value:set("Create")
			openState:set(true)
			if currentOpenCallback then
				currentOpenCallback()
			end
		end
	end
	table.insert(scope, LobbyNet.onEvent("LobbyBriefingRoomsFull", createRejected))
	table.insert(scope, LobbyNet.onEvent("SquadError", createRejected))
	if v then
		function v.Open()
			HostJoinController.Open()
			HostJoinController.SelectTab("Create")
		end
		v.Close = HostJoinController.Close
		local playMenuTestHook = Instance.new("BindableFunction")
		playMenuTestHook.Name = "PlayMenuTestHook"
		function playMenuTestHook.OnInvoke(key, ...)
			local fn = v[key]
			assert(fn, "PlayMenuTestHook: unknown action " .. tostring(key))
			return fn(...)
		end
		playMenuTestHook.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		table.insert(scope, playMenuTestHook)
	end
end

function HostJoinController.SelectTab(kind: string)
	if kind == "Browse" or kind == "Create" then
		value:set(kind)
		text:set("")
		ModifierTooltip.hide()
	end
end
function HostJoinController.SetFilter(text2)
	if text2 == "Public" or text2 == "Friends" then
		filter:set(text2)
		text:set("")
	end
end
function HostJoinController.Join(p)
	if not HostJoinController.IsOpen() or Fusion.peek(pending) or currentValue or _G.MenuDebounce == true then
		return
	end
	pending:set(p)
	hasCurrentPending, hasCurrentPending2 = false, false
	text:set("")
	LobbyNet.joinExistingQueue(p)
	task.delay(12, function()
		if Fusion.peek(pending) == p then
			text:set("Still checking your group. You can close this window while waiting.")
		end
	end)
end

function HostJoinController.SetSquadStartHandler(squadStartHandler)
	currentSquadStartHandler = squadStartHandler
end
function HostJoinController.SetOpenCallback(openCallback)
	currentOpenCallback = openCallback
end
function HostJoinController.SetCloseCallback(closeCallback)
	currentCloseCallback = closeCallback
end
function HostJoinController.Open()
	if openState then
		hasCurrentPending2 = false
		if currentOpenCallback then
			currentOpenCallback()
		end
		value:set("Browse")
		filter:set("Public")
		text:set("")
		if friendsOnly then
			friendsOnly:set(false)
		end
		openState:set(true)
	end
end
function HostJoinController.IsOpen(): boolean
	return openState ~= nil and Fusion.peek(openState) == true
end
return HostJoinController