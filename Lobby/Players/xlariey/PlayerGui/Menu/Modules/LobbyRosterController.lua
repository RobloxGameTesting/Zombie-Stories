local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local LobbyHUDLayout = require(script.Parent.LobbyHUDLayout)
local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local enabled = LobbyMenuShell.enabled
local LobbyRosterData = require(script.Parent.LobbyRosterData)

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local OnEvent = Fusion.OnEvent
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local AvatarProvider = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.AvatarProvider)
local Icon = require(ReplicatedStorage.common.Icon)
local Settings = require(ReplicatedStorage.common.Settings)
local PlayerRoles = require(ReplicatedStorage.common.ZS_Shared.Data.PlayerRoles)

local LobbyNet = require(script.Parent.LobbyNet)
local LobbyBlockList = require(script.Parent.LobbyBlockList)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)

local options
local scope
local running = false
local interactable
local value
local state
local childRemoved = false
local scopeState
local state2
local image
local state3
local state4
local computed
local lobbyPlayerMeta
local frame
local currentTween
local completedConnection
local count = 0
local flag = false
local instance
local v
local result
local leaderboardToggleKeys = {}
local connections = {}
local connectionsByPlayer = {}
local fn
local flag2 = false

local LobbyRosterController = {}

local Width = LobbyPlayerInspectUI.RosterDock.Width
local xOffset = LobbyPlayerInspectUI.ReferenceSize.X - LobbyPlayerInspectUI.RosterDock.Width
	- LobbyPlayerInspectUI.RosterDock.RightMargin
local Top = LobbyPlayerInspectUI.RosterDock.Top

local xOffset2 = xOffset - 6
local tweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function suppressCorePlayerList() -- 3 equivalent calls inferred from this helper
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)
end

local function cancelRosterEntrance() -- 4 equivalent calls inferred from this helper
	if value then
		value:set(false)
	end
	if v then
		local instance = v
		v = nil
		instance:Cancel()
		instance:Destroy()
	end
end

local function retractRoster()
	cancelRosterEntrance() -- inferred equivalent call
	fn(false)
	if not enabled or LobbyMenuShell.lowMotion() then
		instance.Position = UDim2.fromOffset(xOffset, Top)
		interactable:set(false)
		return
	end
	value:set(true)
	interactable:set(false)
	local tween = TweenService:Create(instance, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
		Position = UDim2.fromOffset(LobbyPlayerInspectUI.ReferenceSize.X + 4, Top),
	})
	v = tween
	tween.Completed:Once(function()
		if v == tween then
			v = nil
			value:set(false)
			tween:Destroy()
		end
	end)
	tween:Play()
end

local function animateRosterIn()
	if not instance then
		return
	end
	cancelRosterEntrance() -- inferred equivalent call
	if enabled and LobbyMenuShell.lowMotion() then
		instance.Position = UDim2.fromOffset(xOffset, Top)
		return
	end
	instance.Position = UDim2.fromOffset(xOffset + (enabled and 66 or 18), Top)
	local tween = TweenService:Create(instance, tweenInfo2, {
		Position = UDim2.fromOffset(xOffset, Top),
	})
	v = tween
	tween.Completed:Once(function()
		if v ~= tween then
			return
		end
		v = nil
		tween:Destroy()
	end)
	tween:Play()
end

local function getLeaderboardToggleKeys()
	local binds = Settings.Controls and Settings.Controls.Binds
	if not binds then
		return { Enum.KeyCode.Tab }
	end
	local leaderboardToggle = binds.LeaderboardToggle or {}
	local leaderboardHold = binds.LeaderboardHold or {}
	local list = {
		leaderboardToggle.Keyboard or leaderboardHold.Keyboard or Enum.KeyCode.Tab,
		leaderboardToggle.Gamepad or leaderboardHold.Gamepad,
	}
	local result = {}
	local set = {}
	for _, item in ipairs(list) do
		if typeof(item) == "EnumItem" and item.EnumType == Enum.KeyCode and not set[item] then
			set[item] = true
			table.insert(result, item)
		end
	end
	return result
end

local function updateRosterToggleKey()
	if not result then
		return
	end
	for _, leaderboardToggleKey in ipairs(leaderboardToggleKeys) do
		result:unbindToggleKey(leaderboardToggleKey)
	end
	table.clear(leaderboardToggleKeys)
	for _, leaderboardToggleKey in ipairs(getLeaderboardToggleKeys()) do
		table.insert(leaderboardToggleKeys, leaderboardToggleKey)
		result:bindToggleKey(leaderboardToggleKey)
	end
end

local function disconnect(connection) -- 1 equivalent call inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function disconnectAll(list) -- 1 equivalent call inferred from this helper
	for _, connection in ipairs(list) do
		disconnect(connection) -- inferred equivalent call
	end

	table.clear(list)
end

local function getMeta(p)
	local child = lobbyPlayerMeta and lobbyPlayerMeta:FindFirstChild(p.Name)
	local level = child and child:FindFirstChild("Level")
	local hideLevel = child and child:FindFirstChild("HideLevel")
	return {
		level = level and level:IsA("IntValue") and level.Value or 0,
		hideLevel = hideLevel and hideLevel:IsA("BoolValue") and hideLevel.Value == true or false,
	}
end

local function refreshRowsNow()
	if not state then
		return
	end
	local currentState = peek(state3)
	local keys = {}
	for key in connectionsByPlayer do
		table.insert(keys, key)
	end
	local list = LobbyRosterData.Build(keys, LocalPlayer, currentState, getMeta)
	if (RunService:IsStudio() or game.GameId == 1970013852) and LocalPlayer:GetAttribute("LobbyUICrowded") then
		if #list > 0 then
			list[#list].isLast = false
		end
		for i = 2, 13 do
			table.insert(list, {
				userId = -100000 - i,
				name = "Preview" .. i,
				displayName = i % 2 == 0 and "LongDisplayNameExample" or "Ranger " .. i,
				order = #list + 1,
				level = i * 12,
				hideLevel = i == 3,
				device = i % 2 == 0 and "Phone" or "Desktop",
				isSquadMate = i <= 6,
				isLast = i == 13,
				preview = true,
			})
		end
	end
	local value = LobbyRosterData.Reconcile(peek(state), list)
	if value ~= peek(state) then
		state:set(value)
	end
	local currentState2 = peek(scopeState)
	if currentState2 ~= 0 then
		local snapshot
		for _, v in value do
			if v.snapshot.userId == currentState2 then
				snapshot = v.snapshot
				break
			end
		end
		if peek(state2) ~= snapshot then
			state2:set(snapshot)
		end
		if not snapshot then
			if fn then
				fn(true)
			else
				scopeState:set(0)
			end
		end
	end
end

local function refreshRows() -- 8 equivalent calls inferred from this helper
	if childRemoved then
		return
	end
	childRemoved = true
	task.defer(function()
		childRemoved = false
		refreshRowsNow()
	end)
end

local function trackMeta(child, connections)
	local function refreshOnRelevantValue(valueBase) -- 2 equivalent calls inferred from this helper
		if valueBase:IsA("ValueBase") and (valueBase.Name == "Level" or valueBase.Name == "HideLevel") then
			table.insert(connections, valueBase.Changed:Connect(refreshRows))
		end
	end
	for _, child2 in ipairs(child:GetChildren()) do
		refreshOnRelevantValue(child2) -- inferred equivalent call
	end

	table.insert(
		connections,
		child.ChildAdded:Connect(function(child)
			refreshOnRelevantValue(child) -- inferred equivalent call
			refreshRows() -- inferred equivalent call
		end)
	)

	table.insert(connections, child.ChildRemoved:Connect(refreshRows))
end

local function untrackPlayer(player) -- 2 equivalent calls inferred from this helper
	if connectionsByPlayer[player] then
		disconnectAll(connectionsByPlayer[player]) -- inferred equivalent call
		connectionsByPlayer[player] = nil
	end
end

local function trackPlayer(player)
	untrackPlayer(player) -- inferred equivalent call
	local connections = {}
	connectionsByPlayer[player] = connections
	table.insert(connections, player:GetAttributeChangedSignal("LobbyDevice"):Connect(refreshRows))
	table.insert(connections, player:GetAttributeChangedSignal("ZSRoleId"):Connect(refreshRows))
	table.insert(connections, player:GetAttributeChangedSignal("ZSVerified"):Connect(refreshRows))
	table.insert(connections, player:GetAttributeChangedSignal("ZSPremium"):Connect(refreshRows))
	if lobbyPlayerMeta then
		local child = lobbyPlayerMeta:FindFirstChild(player.Name)
		if child then
			trackMeta(child, connections)
		end
	end
end

local function setSquadSnapshot(squadSnapshot)
	local userIdSet = {}
	for _, v in ipairs(squadSnapshot and squadSnapshot.members or {}) do
		userIdSet[v.userId] = true
	end
	state3:set(userIdSet)
	refreshRows() -- inferred equivalent call
end

local function flyoutRowY(textButton) -- 1 equivalent call inferred from this helper
	local ratio = instance.AbsoluteSize.X / Width
	local sum = Top + (textButton.AbsolutePosition.Y - instance.AbsolutePosition.Y) / math.max(0.01, ratio)
	local screenGui = instance:FindFirstAncestorOfClass("ScreenGui")
	local absoluteSize = screenGui.AbsoluteSize
	return LobbyHUDLayout.flyoutY(sum, absoluteSize.X, absoluteSize.Y, 243, enabled)
end

local function clearFlyoutSelection() -- 2 equivalent calls inferred from this helper
	scopeState:set(0)
	state2:set(nil)
end

local function playFlyoutTween(size, position, callback)
	if not frame then
		if callback then
			callback()
		end
		return
	end
	if completedConnection then
		completedConnection:Disconnect()
		completedConnection = nil
	end
	if currentTween then
		local previousTween = currentTween
		currentTween = nil
		previousTween:Cancel()
		previousTween:Destroy()
	end
	count += 1
	local thisCount = count
	local tween = TweenService:Create(frame, tweenInfo, {
		Size = size,
		Position = position,
	})
	currentTween = tween
	completedConnection = tween.Completed:Connect(function(playbackState)
		if completedConnection then
			completedConnection:Disconnect()
			completedConnection = nil
		end
		if currentTween == tween then
			currentTween = nil
		end
		tween:Destroy()
		if thisCount == count and playbackState == Enum.PlaybackState.Completed and callback then
			callback()
		end
	end)
	tween:Play()
end

fn = function(p)
	if not frame or not flag or p == false then
		count += 1
		if completedConnection then
			completedConnection:Disconnect()
			completedConnection = nil
		end
		if currentTween then
			local previousTween = currentTween
			currentTween = nil
			previousTween:Cancel()
			previousTween:Destroy()
		end
		flag = false
		if frame then
			frame.Visible = false
			frame.Size = UDim2.fromOffset(0, 243)
		end
		clearFlyoutSelection() -- inferred equivalent call
		return
	end

	flag = false
	local offset = frame.Position.Y.Offset
	playFlyoutTween(UDim2.fromOffset(0, 243), UDim2.fromOffset(xOffset2, offset), function()
		frame.Visible = false
		clearFlyoutSelection() -- inferred equivalent call
	end)
end

local function selectRow(snapshot, textButton)
	if peek(scopeState) == snapshot.userId then
		fn(true)
		return
	end

	local v = flag
	scopeState:set(snapshot.userId)
	state2:set(snapshot)
	image:set("")
	local yOffset = flyoutRowY(textButton) -- inferred equivalent call
	if frame then
		frame.Visible = true
		if not v then
			frame.Position = UDim2.fromOffset(xOffset2, yOffset)
			frame.Size = UDim2.fromOffset(0, 243)
		end
		flag = true
		if v then
			playFlyoutTween(UDim2.fromOffset(198, 243), UDim2.fromOffset(xOffset2, yOffset))
		else
			count += 1
			local thisCount = count
			task.defer(function()
				RunService.RenderStepped:Wait()

				if flag and peek(scopeState) == snapshot.userId and thisCount == count then
					playFlyoutTween(UDim2.fromOffset(198, 243), UDim2.fromOffset(xOffset2, yOffset))
				end
			end)
		end
	end
	if snapshot.preview then
		return
	end
	task.spawn(function()
		local headshot = AvatarProvider.GetHeadshot(snapshot.userId)
		if peek(scopeState) == snapshot.userId then
			image:set(headshot)
		end
	end)
end

local function displayIconForRow(data) -- 8 equivalent calls inferred from this helper
	if not data or options.RoleBadges ~= true or not PlayerRoles.Config.Enabled then
		return nil
	end
	return PlayerRoles.ResolveDisplayIcon(data.roleId, data.verified, data.premium)
end

local function renderRow(scope, state)
	local dict = {}

	for _, key in {
		"userId",
		"order",
		"roleId",
		"verified",
		"premium",
		"displayName",
		"device",
		"hideLevel",
		"level",
		"isLast",
		"isSelf",
		"isSquadMate",
	} do
		dict[key] = scope:Value(state.snapshot[key])
	end
	local function update(dict2, dict3)
		for k, v in dict do
			if dict2[k] ~= dict3[k] then
				v:set(dict2[k])
			end
		end
	end
	state.update = update
	table.insert(scope, function()
		if state.update == update then
			state.update = nil
		end
	end)
	local computed = scope:Computed(function(use)
		if options.RoleBadges == true and PlayerRoles.Config.Enabled then
			return (PlayerRoles.Get(use(dict.roleId)))
		end
		return PlayerRoles.Default
	end)
	local scopeComputed = scope:Computed(function(use)
		return displayIconForRow({
			roleId = use(dict.roleId),
			verified = use(dict.verified),
			premium = use(dict.premium),
		})
	end)
	local visible = scope:Computed(function(use)
		return use(scopeComputed) ~= nil
	end)

	local computed2 = scope:Computed(function(use)
		return use(scopeState) == use(dict.userId)
	end)
	local color = scope:Computed(function(use)
		return if use(computed2) then LobbyPlayerInspectUI.Colors.Cyan else LobbyPlayerInspectUI.Colors.Device
	end)
	local value = scope:Value(false)
	local textButton

	textButton = scope:New("TextButton")({
		Name = "Player_" .. state.snapshot.userId,
		Size = UDim2.new(1, -3, 0, 24),
		LayoutOrder = dict.order,
		BackgroundColor3 = scope:Computed(function(use)
			if use(computed2) then
				return LobbyPlayerInspectUI.Colors.Amber
			end
			if use(dict.isSelf) then
				return LobbyPlayerInspectUI.Colors.Cyan
			end
			if use(dict.isSquadMate) then
				return LobbyPlayerInspectUI.Colors.Positive
			end
			if use(value) then
				return LobbyPlayerInspectUI.Colors.Text
			end
			return (use(computed).UI or PlayerRoles.Default).Primary or LobbyPlayerInspectUI.Colors.Background
		end),
		BackgroundTransparency = scope:Computed(function(use): number
			if use(computed2) then
				return 0.75
			end
			if use(value) then
				return 0.8
			end
			if use(dict.isSelf) or use(dict.isSquadMate) then
				return 0.87
			end
			return if use(computed).id ~= nil then 0.93 else 1
		end),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 34,
		[OnEvent("MouseEnter")] = function()
			value:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			value:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function(a, b)
			if textButton then
				LobbyPlayerInspectUI.Ripple(
					textButton,
					LobbyPlayerInspectUI.PointFromMouseEvent(a, b),
					LobbyPlayerInspectUI.Colors.Amber
				)
			end
		end,
		[OnEvent("Activated")] = function()
			UIKit.UISounds.Click()
			selectRow(state.snapshot, textButton)
		end,
		[scope.Children] = {
			scope:New("UICorner")({
				CornerRadius = scope:Computed(function(use)
					return if use(computed2) then UDim.new(0, 4) else UDim.new(0, 0)
				end),
			}),
			scope:New("Frame")({
				Name = "NameAndDevice",
				Position = UDim2.fromOffset(6, 0),
				Size = UDim2.fromOffset(134, 24),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 35,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 3),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					scope:New("ImageLabel")({
						Name = "RoleIcon",
						Size = UDim2.fromOffset(14, 14),
						BackgroundTransparency = 1,
						LayoutOrder = 0,
						Image = scope:Computed(function(use)
							local guiObject = use(scopeComputed)
							return guiObject and guiObject.Image or ""
						end),
						ImageColor3 = scope:Computed(function(use)
							local result = use(scopeComputed)
							if result and result.Tint == false then
								return Color3.new(1, 1, 1)
							end
							return result and result.Color or LobbyPlayerInspectUI.Colors.Muted
						end),
						Visible = visible,
						ZIndex = 35,
					}),
					scope:New("TextLabel")({
						Name = "DisplayName",
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromOffset(0, 24),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						Text = dict.displayName,
						Font = scope:Computed(function(use)
							return if use(computed2) then LobbyPlayerInspectUI.Fonts.Header else Enum.Font.GothamMedium
						end),
						TextColor3 = scope:Computed(function(use)
							if use(computed2) then
								return LobbyPlayerInspectUI.Colors.Text
							end
							return (use(computed).UI or PlayerRoles.Default).Name
						end),
						TextSize = 12,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 35,
						[scope.Children] = {
							scope:New("UISizeConstraint")({
								MaxSize = scope:Computed(function(use)
									return Vector2.new(if use(visible) then 96 else 112, 24)
								end),
							}),
						},
					}),
					LobbyPlayerInspectUI.DeviceGlyph(scope, {
						Kind = dict.device,
						Color = color,
						LayoutOrder = 2,
						Size = UDim2.fromOffset(16, 16),
						ZIndex = 35,
					}),
				},
			}),
			scope:New("TextLabel")({
				Name = "Level",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -5, 0, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return use(dict.hideLevel) and "—" or tostring(use(dict.level))
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = scope:Computed(function(use)
					if use(dict.hideLevel) then
						return LobbyPlayerInspectUI.Colors.Muted
					end
					if use(computed2) then
						return LobbyPlayerInspectUI.Colors.Amber
					end
					return LobbyPlayerInspectUI.Colors.Cyan
				end),
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 35,
			}),
			scope:New("Frame")({
				Name = "Separator",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 5, 1, 0),
				Size = UDim2.new(1, -10, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
				Visible = scope:Computed(function(use)
					return not use(dict.isLast)
				end),
				ZIndex = 35,
			}),
		},
	})
	return textButton
end

local function buildFlyout()
	local panel = LobbyPlayerInspectUI.Panel(scope, {
		Name = "PlayerFlyoutPanel",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(198, 243),
		Position = UDim2.fromScale(1, 0),
		ZIndex = 10,
		Children = {
			scope:New("Frame")({
				Name = "Shadow",
				Position = UDim2.fromOffset(4, 5),
				Size = UDim2.new(1, -4, 1, -5),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				ZIndex = 9,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
				},
			}),
			scope:New("ImageLabel")({
				Name = "Headshot",
				Size = UDim2.fromOffset(34, 34),
				Position = UDim2.fromOffset(8, 8),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Background,
				BorderSizePixel = 0,
				Image = image,
				ZIndex = 12,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = LobbyPlayerInspectUI.Colors.Border,
						Thickness = 1,
					}),
				},
			}),
			scope:New("ImageLabel")({
				Name = "RoleIcon",
				Position = scope:Computed(function(use): UDim2
					if displayIconForRow(use(state2)) then -- inferred equivalent call
						return UDim2.fromOffset(50, 10)
					end
					return UDim2.fromOffset(0, 0)
				end),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				Image = scope:Computed(function(use)
					local guiObject = displayIconForRow(use(state2)) -- inferred equivalent call
					return guiObject and guiObject.Image or ""
				end),
				ImageColor3 = scope:Computed(function(use)
					local displayIconForRow2 = displayIconForRow(use(state2)) -- inferred equivalent call
					if displayIconForRow2 and displayIconForRow2.Tint == false then
						return Color3.new(1, 1, 1)
					end
					return displayIconForRow2 and displayIconForRow2.Color or LobbyPlayerInspectUI.Colors.Muted
				end),
				Visible = scope:Computed(function(use)
					return displayIconForRow(use(state2)) ~= nil -- inferred equivalent call
				end),
				ZIndex = 12,
			}),
			scope:New("TextLabel")({
				Position = scope:Computed(function(use): UDim2
					if displayIconForRow(use(state2)) then -- inferred equivalent call
						return UDim2.fromOffset(68, 8)
					end
					return UDim2.fromOffset(50, 8)
				end),
				Size = scope:Computed(function(use): UDim2
					if displayIconForRow(use(state2)) then -- inferred equivalent call
						return UDim2.fromOffset(120, 17)
					end
					return UDim2.fromOffset(138, 17)
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state2)
					return currentState and currentState.displayName or ""
				end),
				Font = LobbyPlayerInspectUI.Fonts.Title,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 12,
			}),
			scope:New("TextLabel")({
				Position = scope:Computed(function(use): UDim2
					if displayIconForRow(use(state2)) then -- inferred equivalent call
						return UDim2.fromOffset(68, 25)
					end
					return UDim2.fromOffset(50, 25)
				end),
				Size = scope:Computed(function(use): UDim2
					if displayIconForRow(use(state2)) then -- inferred equivalent call
						return UDim2.fromOffset(120, 13)
					end
					return UDim2.fromOffset(138, 13)
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state2)
					return currentState and "@" .. currentState.name or ""
				end),
				Font = LobbyPlayerInspectUI.Fonts.Body,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextSize = 10,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 12,
			}),
			scope:New("Frame")({
				Name = "Divider",
				Position = UDim2.fromOffset(8, 47),
				Size = UDim2.new(1, -16, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				ZIndex = 12,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Invite",
				Text = "INVITE TO SQUAD",
				Style = LobbyPlayerInspectUI.ActionStyles.Invite,
				Position = UDim2.fromOffset(8, 54),
				Size = UDim2.fromOffset(182, 34),
				Height = 34,
				Disabled = scope:Computed(function(use)
					local currentState = use(state2)
					use(state4)
					return not currentState
						or currentState.preview
						or currentState.isSelf
						or LobbyBlockList.isRestricted(currentState.userId)
				end),
				OnClick = function()
					local currentState = peek(state2)
					if currentState then
						LobbyNet.squadInvite(currentState.userId)
						fn()
					end
				end,
				ZIndex = 12,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Trade",
				Text = "TRADE",
				Style = LobbyPlayerInspectUI.ActionStyles.Trade,
				Position = UDim2.fromOffset(8, 91),
				Size = UDim2.fromOffset(182, 34),
				Height = 34,
				Disabled = scope:Computed(function(use)
					local currentState = use(state2)
					use(state4)
					return not currentState
						or currentState.preview
						or currentState.isSelf
						or LobbyBlockList.isRestricted(currentState.userId)
				end),
				OnClick = function()
					local currentState = peek(state2)
					if currentState then
						LobbyNet.sendTradeRequest(currentState.name)
						fn()
					end
				end,
				ZIndex = 12,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Inventory",
				Text = "VIEW INVENTORY",
				Style = LobbyPlayerInspectUI.ActionStyles.Inventory,
				Position = UDim2.fromOffset(8, 128),
				Size = UDim2.fromOffset(182, 34),
				Height = 34,
				Disabled = scope:Computed(function(use)
					local currentState = use(state2)
					use(state4)
					return not currentState or currentState.preview or LobbyBlockList.isRestricted(currentState.userId)
				end),
				OnClick = function()
					local currentState = peek(state2)
					if currentState and options.FetchPlayerInventory then
						fn()
						options.FetchPlayerInventory(currentState.name)
					end
				end,
				ZIndex = 12,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Profile",
				Text = "VIEW PROFILE",
				Style = LobbyPlayerInspectUI.ActionStyles.Profile,
				Disabled = scope:Computed(function(use): boolean
					local currentState = use(state2)
					return not currentState or currentState.preview == true
				end),
				Position = UDim2.fromOffset(8, 165),
				Size = UDim2.fromOffset(182, 34),
				Height = 34,
				OnClick = function()
					local currentState = peek(state2)
					if currentState and not currentState.preview and options.OpenProfile then
						fn()
						options.OpenProfile(currentState.userId)
					end
				end,
				ZIndex = 12,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Gift",
				Text = "SEND GIFT",
				Style = LobbyPlayerInspectUI.ActionStyles.Friend,
				Position = UDim2.fromOffset(8, 202),
				Size = UDim2.fromOffset(182, 34),
				Height = 34,
				Visible = options.OpenGifting ~= nil,
				Disabled = scope:Computed(function(use)
					local currentState = use(state2)
					use(state4)
					return not currentState
						or currentState.preview
						or currentState.isSelf
						or LobbyBlockList.isRestricted(currentState.userId)
				end),
				OnClick = function()
					local currentState = peek(state2)
					if currentState and options.OpenGifting then
						fn()
						options.OpenGifting(currentState.userId)
					end
				end,
				ZIndex = 12,
			}),
		},
	})

	frame = scope:New("Frame")({
		Name = "PlayerFlyout",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(0, 243),
		Position = UDim2.fromOffset(xOffset2, Top + 26),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 10,
		[scope.Children] = { panel },
	})
	return frame
end

function LobbyRosterController.Init(options2)
	if running then
		return
	end
	running = true
	options = options2 or {}
	scope = Fusion.scoped(Fusion, fusion_utils)
	local value2 = scope:Value(Vector2.zero)
	local scale = scope:Computed(function(use)
		local vector = use(value2)
		return LobbyHUDLayout.rosterScale(vector.X, vector.Y)
	end)
	computed = scope:Computed(function(use): boolean
		local vector = use(value2)
		return vector.X <= 900 or vector.Y < 500
	end)
	interactable = scope:Value(false)
	value = scope:Value(false)
	state = scope:Value({})
	scopeState = scope:Value(0)
	state2 = scope:Value(nil)
	image = scope:Value("")
	state3 = scope:Value({})
	state4 = scope:Value(0)
	LobbyBlockList.Changed:Connect(function()
		state4:set(peek(state4) + 1)
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionLobbyRoster",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		DisplayOrder = 20,
		Enabled = scope:Computed(function(use)
			return use(interactable) or use(value)
		end),
		[scope.Out("AbsoluteSize")] = value2,
	})

	local frame = scope:New("Frame")({
		Name = "ReferenceBounds",
		Interactable = interactable,
		Parent = screenGui,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = scope:Computed(function(use): UDim2
			local currentScale = use(scale)
			return UDim2.fromOffset(
				LobbyPlayerInspectUI.ReferenceSize.X * currentScale,
				LobbyPlayerInspectUI.ReferenceSize.Y * currentScale
			)
		end),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})

	local frame2 = scope:New("Frame")({
		Name = "ReferenceSurface",
		Parent = frame,
		Size = UDim2.fromOffset(LobbyPlayerInspectUI.ReferenceSize.X, LobbyPlayerInspectUI.ReferenceSize.Y),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		[scope.Children] = {
			scope:New("UIScale")({ Scale = scale }),
		},
	})

	local scopeComputed = scope:Computed(function(use): number
		local len = #use(state)
		local v = if use(computed) then 4 else 5
		return math.min(v, math.max(1, len)) * 24 + 30
	end)

	instance = LobbyPlayerInspectUI.Panel(scope, {
		Name = "Roster",
		Parent = frame2,
		Position = UDim2.fromOffset(xOffset, Top),
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(Width, use(scopeComputed))
		end),
		ClipsDescendants = true,
		ZIndex = 30,
		Children = {
			scope:New("TextLabel")({
				Name = "PlayerCount",
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -48, 0, 22),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return "PLAYERS  " .. tostring(#use(state))
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 34,
			}),
			scope:New("TextLabel")({
				Name = "LevelHeading",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 0),
				Size = UDim2.fromOffset(28, 22),
				BackgroundTransparency = 1,
				Text = "LVL",
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 34,
			}),
			scope:New("Frame")({
				Name = "HeaderDivider",
				Position = UDim2.fromOffset(0, 21),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				ZIndex = 34,
			}),
			scope:New("ScrollingFrame")({
				Name = "PlayerRows",
				Position = UDim2.fromOffset(5, 26),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(Width - 10, use(scopeComputed) - 30)
				end),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarImageColor3 = LobbyPlayerInspectUI.Colors.Border,
				ScrollBarImageTransparency = 0,
				ScrollBarThickness = 4,
				VerticalScrollBarInset = Enum.ScrollBarInset.None,
				ZIndex = 34,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, 0),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					scope:ForValues(state, function(_, scope, value)
						return renderRow(scope, value)
					end),
				},
			}),
		},
	})
	table.insert(
		connections,
		instance.PlayerRows:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if flag then
				fn(false)
			end
		end)
	)

	if RunService:IsStudio() or game.GameId == 1970013852 then
		table.insert(connections, LocalPlayer:GetAttributeChangedSignal("LobbyUICrowded"):Connect(refreshRows))
	end
	local flyout = buildFlyout()
	flyout.Parent = frame2
	if enabled then
		scope:New("UIScale")({
			Parent = flyout,
			Scale = scope:Computed(function(use)
				local vector = use(value2)
				return LobbyHUDLayout.flyoutScale(vector.X, vector.Y, 243)
			end),
		})
	end
	scope:Observer(value2):onChange(function()
		if flag then
			fn(false)
		end
	end)

	lobbyPlayerMeta = workspace:FindFirstChild("LobbyPlayerMeta")
	if lobbyPlayerMeta then
		table.insert(
			connections,
			lobbyPlayerMeta.ChildAdded:Connect(function(child)
				local player = Players:FindFirstChild(child.Name)
				if player then
					trackPlayer(player)
					refreshRows() -- inferred equivalent call
				end
			end)
		)

		table.insert(connections, lobbyPlayerMeta.ChildRemoved:Connect(refreshRows))
	else
		task.spawn(function()
			local lobbyPlayerMeta2 = workspace:WaitForChild("LobbyPlayerMeta", 30)
			if lobbyPlayerMeta2 and running then
				lobbyPlayerMeta = lobbyPlayerMeta2
				table.insert(
					connections,
					lobbyPlayerMeta.ChildAdded:Connect(function(child)
						local player = Players:FindFirstChild(child.Name)
						if player then
							trackPlayer(player)
							refreshRows() -- inferred equivalent call
						end
					end)
				)

				table.insert(connections, lobbyPlayerMeta.ChildRemoved:Connect(refreshRows))
				for _, player in ipairs(Players:GetPlayers()) do
					trackPlayer(player)
				end
				refreshRows() -- inferred equivalent call
			end
		end)
	end

	for _, player in ipairs(Players:GetPlayers()) do
		trackPlayer(player)
	end
	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			trackPlayer(player)
			refreshRows() -- inferred equivalent call
		end)
	)

	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			untrackPlayer(player) -- inferred equivalent call
			refreshRows() -- inferred equivalent call
		end)
	)

	LobbyNet.onEvent("SquadUpdate", setSquadSnapshot)

	for _, duration in ipairs({ 0, 0.25, 1, 3 }) do
		task.delay(duration, suppressCorePlayerList)
	end
	task.spawn(function()
		while running do
			task.wait(2)
			suppressCorePlayerList() -- inferred equivalent call
		end
	end)

	result = Icon.new()
		:setName("LobbyPlayerRoster")
		:setImage("rbxasset://textures/ui/TopBar/leaderboardOff.png")
		:setImage("rbxasset://textures/ui/TopBar/leaderboardOn.png", "Selected")
		:setImageScale(0.58)
		:setOrder(2)
		:setCaption("PLAYER ROSTER")
		:autoDeselect(false)
		:bindEvent("selected", function()
			flag2 = false
			LobbyRosterController.Open()
		end)
		:bindEvent("deselected", function()
			flag2 = true
			LobbyRosterController.Close()
		end)
	result:setEnabled(false)
	updateRosterToggleKey()
	table.insert(
		connections,
		Settings.SettingsChanged:Connect(function(list)
			if
				type(list) ~= "table"
				or list[1] == "Controls"
					and list[2] == "Binds"
					and (list[3] == "LeaderboardToggle" or list[3] == "LeaderboardHold")
			then
				updateRosterToggleKey()
			end
		end)
	)
	refreshRows() -- inferred equivalent call
end

function LobbyRosterController.Open()
	if not interactable then
		return
	end
	if options.CanOpen and not options.CanOpen() then
		return
	end
	local currentInteractable = peek(interactable)
	if result then
		result:setEnabled(true)
	end
	suppressCorePlayerList() -- inferred equivalent call
	interactable:set(true)
	if not currentInteractable then
		animateRosterIn()
	end
	if result and not result.isSelected then
		result:select()
	end
	if options.OnDockChanged then
		options.OnDockChanged(true)
	end
end

function LobbyRosterController.Close()
	if interactable then
		cancelRosterEntrance() -- inferred equivalent call
		if instance then
			instance.Position = UDim2.fromOffset(xOffset, Top)
		end
		fn(false)
		interactable:set(false)
		if result and result.isSelected then
			result:deselect()
		end
		if options.OnDockChanged then
			options.OnDockChanged(false)
		end
	end
end

function LobbyRosterController.IsOpen()
	return running and interactable and peek(interactable) == true
end

function LobbyRosterController.SetGroupVisible(groupVisible)
	local flag = groupVisible == true and not flag2
	local currentInteractable = peek(interactable)
	if not currentInteractable then
		if flag then
			if options.CanOpen and not options.CanOpen() then
				if options.OnDockChanged then
					options.OnDockChanged(false)
				end
				return
			end
			if result then
				result:setEnabled(true)
			end
			suppressCorePlayerList() -- inferred equivalent call
			interactable:set(true)
			animateRosterIn()
		else
			cancelRosterEntrance() -- inferred equivalent call

			if instance then
				instance.Position = UDim2.fromOffset(xOffset, Top)
			end
			fn(false)
			interactable:set(false)
		end
	elseif not flag then
		retractRoster()
	end
	if options.OnDockChanged then
		options.OnDockChanged(flag)
	end
end

return LobbyRosterController