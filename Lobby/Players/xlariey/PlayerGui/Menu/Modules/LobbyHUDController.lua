local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local OnEvent = Fusion.OnEvent
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local LobbyHUDLayout = require(script.Parent.LobbyHUDLayout)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)
local FadeGroup = UIKit.FadeGroup
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local AvatarProvider = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.AvatarProvider)
local MarauderLoading = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading)
local Config = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.Config)
local LevelInfo = require(ReplicatedStorage.common.LevelInfo)
local LobbyNet = require(script.Parent.LobbyNet)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)
local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local LobbyCenterDock = require(script.Parent.LobbyCenterDock)
local open
local slide
local LobbyStarterPackCard = require(script.Parent.LobbyStarterPackCard)
local LobbyEventCard = require(script.Parent.LobbyEventCard)
local BottomStack = require(ReplicatedStorage.common.HUDService.BottomStack)

local dict = {
	Assault = "Aslt",
	Medic = "Medc",
	Support = "Supt",
	Sniper = "Snpr",
}

local scope
local enabled
local state
local hidden
local currentFrame
local visible
local amount
local class
local level
local xp
local required
local scopeState
local state2
local invites
local scopeVisible
local text
local state3
local name
local value
local docked
local scale
local scopeScale
local stage
local viewport
local v
local onPlayerAdded
local count = 0
local count2 = 0
local flag = false
local options = {}
local data
local connections = {}
local instances = {}
local v2 = {}
local flag2 = false
local isMainMenuVisible = false
local set = {}
local currentBaseline
local currentState
local instance
local instance2

local LobbyHUDController = {}

local function cleanupMainMenuFade(state) -- 3 equivalent calls inferred from this helper
	if state.cleaned then
		return
	end
	state.cleaned = true
	state.alphaConnection:Disconnect()
	state.alpha:Destroy()
	if currentState == state then
		currentState = nil
	end
end

local function cancelMainMenuEntranceTweens()
	local currentState2 = currentState
	if currentBaseline then
		FadeGroup.restore(currentBaseline)
	end
	for _, instance in ipairs(instances) do
		instance:Cancel()
		instance:Destroy()
	end
	if currentState2 then
		cleanupMainMenuFade(currentState2) -- inferred equivalent call
	end

	currentBaseline = nil
	table.clear(instances)
end

local function createFadeTween(instance, value, value2, tweenInfo)
	local baseline = FadeGroup.capture(instance)
	local mainMenuFadeAlpha = Instance.new("NumberValue")
	mainMenuFadeAlpha.Name = "MainMenuFadeAlpha"
	mainMenuFadeAlpha.Value = value
	local valueChangedConnection = mainMenuFadeAlpha:GetPropertyChangedSignal("Value"):Connect(function()
		FadeGroup.apply(baseline, mainMenuFadeAlpha.Value)
	end)
	FadeGroup.apply(baseline, value)

	local tween = TweenService:Create(mainMenuFadeAlpha, tweenInfo, { Value = value2 })
	local state = {
		alpha = mainMenuFadeAlpha,
		alphaConnection = valueChangedConnection,
		baseline = baseline,
		cleaned = false,
	}
	currentBaseline = baseline
	currentState = state
	tween.Completed:Connect(function(playbackState)
		if playbackState == Enum.PlaybackState.Cancelled then
			cleanupMainMenuFade(state) -- inferred equivalent call
			return
		elseif playbackState == Enum.PlaybackState.Completed and value2 == 1 then
			FadeGroup.apply(baseline, 1)
		else
			FadeGroup.restore(baseline)
		end
		cleanupMainMenuFade(state) -- inferred equivalent call
	end)
	return tween
end

local function animateMainMenuIn(instance)
	local bottomBar = instance:FindFirstChild("BottomBar")
	local squadAnchor = instance:FindFirstChild("SquadAnchor")
	if not bottomBar or not squadAnchor then
		instance.Visible = true
		return
	end

	if not v2.BottomBar then
		v2.BottomBar = bottomBar.Position
		v2.SquadAnchor = squadAnchor.Position
	end

	cancelMainMenuEntranceTweens()
	instance.Visible = true
	bottomBar.Position = UDim2.new(v2.BottomBar.X.Scale, v2.BottomBar.X.Offset, 1, 30)
	squadAnchor.Position = UDim2.new(
		0,
		-squadAnchor.AbsoluteSize.X - 24,
		v2.SquadAnchor.Y.Scale,
		v2.SquadAnchor.Y.Offset
	)

	local fadeTween = createFadeTween(
		instance,
		1,
		0,
		TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	)
	local tween = TweenService:Create(
		bottomBar,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.03),
		{ Position = v2.BottomBar }
	)
	local squadAnchorTween = TweenService:Create(
		squadAnchor,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.06),
		{ Position = v2.SquadAnchor }
	)
	for _, v in ipairs({ fadeTween, tween, squadAnchorTween }) do
		table.insert(instances, v)
		v:Play()
	end
end

local function animateMainMenuOut(instance)
	local bottomBar = instance:FindFirstChild("BottomBar")
	local squadAnchor = instance:FindFirstChild("SquadAnchor")
	if not bottomBar or not squadAnchor then
		instance.Visible = false
		return
	end

	if not v2.BottomBar then
		v2.BottomBar = bottomBar.Position
		v2.SquadAnchor = squadAnchor.Position
	end

	cancelMainMenuEntranceTweens()
	instance.Visible = true

	local tween = TweenService:Create(bottomBar, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.new(v2.BottomBar.X.Scale, v2.BottomBar.X.Offset, 1, 30),
	})

	local squadAnchorTween = TweenService:Create(
		squadAnchor,
		TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{
			Position = UDim2.new(
				0,
				-squadAnchor.AbsoluteSize.X - 24,
				v2.SquadAnchor.Y.Scale,
				v2.SquadAnchor.Y.Offset
			),
		}
	)
	local fadeTween = createFadeTween(
		instance,
		0,
		1,
		TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	)
	fadeTween.Completed:Connect(function(playbackState)
		if playbackState == Enum.PlaybackState.Completed and state and not peek(state) then
			instance.Visible = false
		end
	end)
	for _, v in ipairs({ tween, squadAnchorTween, fadeTween }) do
		table.insert(instances, v)
		v:Play()
	end
end

local function isMainMenuSuppressed(): boolean -- 7 equivalent calls inferred from this helper
	return next(set) ~= nil
end

local list = {}

local function applyMainMenuEffective()
	local v3 = isMainMenuVisible and not isMainMenuSuppressed() -- inferred equivalent call
	if state then
		state:set(v3)
	end
	if not v3 and scopeVisible then
		scopeVisible:set(false)
	end
	if instance then
		instance:SetOccupying(v3)
	end
	local currentFrame2 = currentFrame
	if not currentFrame2 or not currentFrame2.Parent then
		local fusionLobbyHUD = LocalPlayer:FindFirstChild("PlayerGui")
			and LocalPlayer.PlayerGui:FindFirstChild("FusionLobbyHUD")
		currentFrame2 = fusionLobbyHUD and fusionLobbyHUD:FindFirstChild("MainHUD")
	end
	if currentFrame2 and LobbyMenuShell.enabled then
		currentFrame2.Interactable = v3
		if v3 then
			currentFrame2.Visible = true
		else
			task.delay(0.22, function()
				if not peek(state) then
					currentFrame2.Visible = false
				end
			end)
		end
	elseif currentFrame2 then
		if v3 then
			animateMainMenuIn(currentFrame2)
		elseif currentFrame2.Visible then
			animateMainMenuOut(currentFrame2)
		end
	end

	if v and v.SetGroupVisible then
		v.SetGroupVisible(v3)
	end
	for _, callback in ipairs(list) do
		task.spawn(callback, v3)
	end
end

local function applyMainMenuVisible(mainMenuVisible) -- 6 equivalent calls inferred from this helper
	if mainMenuVisible == true and not flag2 then
		return
	end
	isMainMenuVisible = mainMenuVisible == true
	applyMainMenuEffective()
end

local function setToast(value: string?)
	if not text then
		return
	end
	text:set(value or "")
	if instance2 then
		instance2:SetOccupying(not LobbyMenuShell.enabled and value ~= nil and value ~= "")
	end
	local now = os.clock()
	LobbyHUDController._toastToken = now
	task.delay(3, function()
		if LobbyHUDController._toastToken == now and text then
			text:set("")
			if instance2 then
				instance2:SetOccupying(false)
			end
		end
	end)
end

local function updateClassPresentation()
	local currentClass = peek(class)
	local classes = data and data.Progression and data.Progression.Classes
	local class2 = classes and classes[dict[currentClass or ""]]
	if LobbyMenuShell.enabled and class2 then
		level:set(tonumber(class2.Lvl) or 0)
		xp:set(tonumber(class2.Xp) or 0)
	end
	local currentLevel = tonumber(peek(level)) or class2 and class2.Lvl or 0
	local v = tonumber(peek(xp)) or class2 and class2.Xp or 0
	local requiredXp = LevelInfo:RequiredXp(currentLevel)
	level:set(currentLevel)
	xp:set(v)
	required:set(requiredXp)
end

function LobbyHUDController.RefreshProgress(data2)
	if not LobbyMenuShell.enabled or not class or not data2 then
		return
	end
	data = data2
	class:set(data.Loadout and data.Loadout.ActiveClass or "Assault")
	updateClassPresentation()
end

local function connectMeta() -- 1 equivalent call inferred from this helper
	task.spawn(function()
		local lobbyPlayerMeta = workspace:FindFirstChild("LobbyPlayerMeta")
			or workspace:WaitForChild("LobbyPlayerMeta", 30)
		if not lobbyPlayerMeta or not flag then
			return
		end
		local instance = lobbyPlayerMeta:FindFirstChild(LocalPlayer.Name)
			or lobbyPlayerMeta:WaitForChild(LocalPlayer.Name, 15)
		if not instance then
			return
		end
		local class2 = instance:FindFirstChild("Class") or instance:WaitForChild("Class", 10)
		local level2 = instance:FindFirstChild("Level") or instance:WaitForChild("Level", 10)
		if class2 and class2:IsA("StringValue") then
			class:set(class2.Value)
			table.insert(
				connections,
				class2.Changed:Connect(function(p)
					class:set(p)
					updateClassPresentation()
				end)
			)
		end

		if level2 and level2:IsA("IntValue") then
			level:set(level2.Value)
			table.insert(
				connections,
				level2.Changed:Connect(function(p)
					level:set(p)
					if LobbyMenuShell.enabled then
						required:set(LevelInfo:RequiredXp(p))
					else
						updateClassPresentation()
					end
				end)
			)
		end

		updateClassPresentation()
	end)
end

local function makeMemberRow(member)
	local player = Players:GetPlayerByUserId(member.userId)
	return {
		userId = member.userId,
		username = member.name or player and player.Name or "",
		device = player and player:GetAttribute("LobbyDevice"),
		name = member.displayName or member.name or tostring(member.userId),
		thumb = "",
		isLeader = member.userId == peek(scopeState),
		isSelf = member.userId == LocalPlayer.UserId,
		player = player,
	}
end

local function clearInvite() -- 3 equivalent calls inferred from this helper
	LobbyHUDController._pendingInvite = nil
	state3:set(0)
	name:set("")
	value:set("")
end

local function setSquadSnapshot(options)
	options = options or {}
	count2 += 1
	local thisCount = count2
	scopeState:set(tonumber(options.leaderUserId) or 0)
	local memberRows = {}
	for _, member in ipairs(options.members or {}) do
		table.insert(memberRows, makeMemberRow(member))
	end
	if LobbyMenuShell.enabled then
		local currentState = peek(state2)
		if #memberRows > 0 then
			clearInvite() -- inferred equivalent call
		end
		if #currentState == 0 and #memberRows > 0 and peek(scopeState) ~= LocalPlayer.UserId then
			setToast("You joined the squad")
		elseif #currentState > 0 and #memberRows == 0 then
			setToast("You left the squad")
		elseif #currentState > 0 and #memberRows ~= #currentState then
			local flag = #memberRows > #currentState
			local userIdSet = {}
			for _, v in if flag then currentState else memberRows do
				userIdSet[v.userId] = true
			end
			for _, v in if flag then memberRows else currentState do
				if not userIdSet[v.userId] then
					setToast(v.name .. (flag and " joined the squad" or " left the squad"))
					break
				end
			end
		end
	end
	state2:set(memberRows)
	task.spawn(function()
		local clone = table.clone(memberRows)
		for i, memberRow in ipairs(memberRows) do
			local headshot = AvatarProvider.GetHeadshot(memberRow.userId)
			if count2 ~= thisCount then
				return
			end

			clone[i] = table.clone(memberRow)
			clone[i].thumb = headshot
		end
		if count2 == thisCount then
			state2:set(clone)
		end
	end)
	onPlayerAdded()
	if #memberRows == 0 and not LobbyMenuShell.enabled then
		setToast("You are not in a squad")
	end
end

onPlayerAdded = function()
	count += 1
	local thisCount = count
	local list = {}
	local userIdSet = {}
	for _, v in ipairs(peek(state2)) do
		userIdSet[v.userId] = true
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and not userIdSet[player.UserId] then
			table.insert(list, {
				userId = player.UserId,
				name = player.DisplayName,
				username = player.Name,
				device = player:GetAttribute("LobbyDevice"),
				thumb = "",
				player = player,
			})
		end
	end
	invites:set(list)
	task.spawn(function()
		local clone = table.clone(list)
		for i, item in ipairs(list) do
			local headshot = AvatarProvider.GetHeadshot(item.userId)
			if count ~= thisCount then
				return
			end

			clone[i] = table.clone(item)
			clone[i].thumb = headshot
		end
		if count == thisCount then
			invites:set(clone)
		end
	end)
end

local function isSquadMember(): boolean -- 4 equivalent calls inferred from this helper
	return peek(scopeState) ~= 0 and #peek(state2) > 0
end

local function isSquadLeader(): boolean -- 1 equivalent call inferred from this helper
	return peek(scopeState) == LocalPlayer.UserId
end

local function closeMore(p)
	if not peek(visible) then
		return
	end
	visible:set(false)
	if type(options.onMoreChanged) == "function" then
		options.onMoreChanged(false)
	end
	if p ~= false then
		applyMainMenuVisible(true) -- inferred equivalent call
	end
	task.delay(0.28, function()
		if not peek(visible) then
			scopeVisible:set(false)
		end
	end)
end

local function closeSquad(p) -- 3 equivalent calls inferred from this helper
	if not open or not peek(open) then
		return
	end
	open:set(false)
	options.onSquadChanged(false)
	if p ~= false then
		applyMainMenuVisible(true) -- inferred equivalent call
	end
end

local function openSquad()
	if peek(open) or isMainMenuSuppressed() then -- inferred equivalent call
		return
	end
	applyMainMenuVisible(nil) -- inferred equivalent call
	options.onSquadChanged(true)
	closeMore(false)
	onPlayerAdded()
	open:set(true)
end

local function actionButton(scope, text, text2, layoutOrder, onClick, p, size, visible)
	local isPLAY = text2 == "PLAY"
	local v = if isPLAY then 44 else 34
	local isHovering = scope:Value(false)
	local isHeldDown = scope:Value(false)
	local backgroundColor = if p.Gradient then Color3.new(1, 1, 1) else Theme.Menu.PanelDeep
	local v3
	if text == "SquadIcon" then
		v3 = LobbyCenterDock.addIcon(scope)
	elseif string.sub(text, 1, 13) == "rbxassetid://" then
		v3 = scope:New("ImageLabel")({
			Name = "Icon",
			Size = UDim2.fromOffset(v, v),
			BackgroundTransparency = 1,
			Image = text,
			ScaleType = Enum.ScaleType.Fit,
		})
	else
		v3 = scope:New("TextLabel")({
			Name = "Icon",
			Size = UDim2.new(1, -8, 0, 34),
			BackgroundTransparency = 1,
			Text = text,
			Font = Theme.Menu.Fonts.Title,
			TextColor3 = Theme.Menu.Text,
			TextSize = 28,
		})
	end

	local v4 = LobbyMenuShell.enabled and not p.Gradient
	local children = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
		scope:New("UIGradient")({
			Color = p.Gradient or Theme.Menu.Shade,
			Rotation = 90,
		}),
		scope:New("UIListLayout")({
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		v3,
		scope:New("TextLabel")({
			Name = "Label",
			LayoutOrder = 1,
			Size = UDim2.new(1, -6, 0, if isPLAY then 24 else 20),
			BackgroundTransparency = 1,
			Text = text2,
			Font = if isPLAY then Theme.Menu.Fonts.Title else Theme.Menu.Fonts.Button,
			TextColor3 = Theme.Menu.Text,
			TextScaled = true,
			TextStrokeTransparency = if isPLAY then 0.6 else 1,
			[scope.Children] = {
				scope:New("UITextSizeConstraint")({
					MaxTextSize = if isPLAY then 18 elseif v4 then 16 else 13,
				}),
			},
		}),
	}
	local instance = UIKit.Button({
		scope = scope,
		Size = size or UDim2.new(1, -8, 1, -8),
		LayoutOrder = layoutOrder,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = 0,
		Text = "",
		isHovering = isHovering,
		isHeldDown = isHeldDown,
		OutlineEnabled = true,
		OutlineColor3 = p.Accent,
		OutlineHoverColor3 = p.Accent:Lerp(Color3.new(1, 1, 1), 0.55),
		OutlineThickness = if isPLAY then 3 else 2,
		RippleColor3 = p.Accent,
		ButtonSound = UIKit.UISounds.ClickSound,
		HoverSound = UIKit.UISounds.HoverSound,
		OnClick = onClick,
		Children = children,
		Visible = visible,
	})
	instance.Name = text2:gsub("%s", "")
	if isPLAY then
		scope:New("UIScale")({
			Parent = instance:FindFirstChildOfClass("TextButton"),
			Scale = scope:Tween(
				scope:Computed(function(use)
					return if use(isHeldDown) then 0.96 elseif use(isHovering) then 1.035 else 1
				end),
				TweenInfo.new(0.1, Enum.EasingStyle.Quad)
			),
		})
	end
	return instance
end

local function buildPlayerInfoContent(xOffset)
	local computed = scope:Computed(function(use): number
		local currentRequired = math.max(1, use(required))
		return math.clamp(use(xp) / currentRequired, 0, 1)
	end)
	return {
		scope:New("Frame")({
			Name = "ProfileDivider",
			Position = UDim2.fromOffset(xOffset, 10),
			Size = UDim2.fromOffset(1, 52),
			BackgroundColor3 = Theme.Menu.Border,
			BackgroundTransparency = 0.25,
		}),
		UIKit.AvatarSlot({
			scope = scope,
			Position = UDim2.fromOffset(xOffset + 8, 6),
			Size = UDim2.fromOffset(40, 40),
			Thumb = AvatarProvider.GetHeadshot(LocalPlayer.UserId),
			BorderColor3 = Theme.Menu.Accent,
			BorderThickness = 1,
		}),
		scope:New("TextLabel")({
			Position = UDim2.fromOffset(xOffset + 54, 6),
			Size = UDim2.fromOffset(116, 18),
			BackgroundTransparency = 1,
			Text = LocalPlayer.DisplayName,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = Theme.Menu.Fonts.Header,
			TextColor3 = Theme.Menu.Text,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		scope:New("Frame")({
			Name = "ClassInfo",
			Position = UDim2.fromOffset(xOffset + 54, 25),
			Size = UDim2.fromOffset(116, 16),
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("ImageLabel")({
					Name = "ClassIcon",
					Size = UDim2.fromOffset(14, 14),
					BackgroundTransparency = 1,
					Image = scope:Computed(function(use)
						return Config.ClassIcons[use(class)] or Config.ClassIcons.Assault
					end),
					ImageColor3 = Theme.Menu.Accent,
				}),
				scope:New("TextLabel")({
					Position = UDim2.fromOffset(18, 0),
					Size = UDim2.new(1, -18, 1, 0),
					BackgroundTransparency = 1,
					Text = scope:Computed(function(use)
						return string.upper(use(class) or "Assault") .. "  LVL " .. tostring(use(level))
					end),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.AccentCyan,
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			},
		}),
		scope:New("Frame")({
			Name = "XPBar",
			Position = UDim2.fromOffset(xOffset + 54, 47),
			Size = UDim2.fromOffset(116, 7),
			BackgroundColor3 = Theme.Menu.PanelInset,
			ClipsDescendants = true,
			[scope.Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
				scope:New("Frame")({
					Name = "Fill",
					Size = scope:Computed(function(use)
						return UDim2.new(use(computed), 0, 1, 0)
					end),
					BackgroundColor3 = Theme.Menu.Positive,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
					},
				}),
			},
		}),
	}
end

local function buildCurrency()
	local computed = scope:Computed(function(use)
		return LobbyPlayerInspectUI.RosterDock.RightMargin * use(scale)
	end)
	local scopeComputed = scope:Computed(function(use)
		return LobbyPlayerInspectUI.RosterDock.Top * use(scale)
	end)
	local computed2 = scope:Computed(function(use)
		local result = use(computed)
		if not use(docked) then
			return result
		end
		return result + (LobbyPlayerInspectUI.RosterDock.Width + LobbyPlayerInspectUI.RosterDock.Gap) * use(scale)
	end)

	local tween = scope:Tween(computed2, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))

	return UIKit.Currency({
		scope = scope,
		Name = "CurrencyArea",
		AnchorPoint = Vector2.new(1, 0),
		Position = scope:Computed(function(use)
			return UDim2.new(
				1,
				-use(tween) + (if LobbyMenuShell.enabled then use(slide) * 400 else 0),
				0,
				use(scopeComputed)
			)
		end),
		Size = UDim2.fromOffset(0, 38),
		Scale = scale,
		Amount = amount,
		ShowPlus = true,
		PaddingLeft = 10,
		PaddingRight = 5,
		StrokeColor3 = Theme.Menu.NavigationColors.Play.Accent,
		ZIndex = Theme.ZIndex.Header,
		OnClick = function()
			if options.onShopZBucks then
				options.onShopZBucks()
			end
		end,
	})
end

local function buildSquadWidget(size)
	local computed = scope:Computed(function(use)
		return if use(stage) then LocalPlayer.UserId else use(scopeState)
	end)
	local headshot = AvatarProvider.GetHeadshot(0)
	local scopeComputed = scope:Computed(function(use)
		if not use(stage) then
			return use(state2)
		end
		local result = {}
		for i = 1, 6 do
			result[i] = { userId = -100000 - i, thumb = headshot, isSelf = i == 1, isLeader = i == 1 }
		end
		return result
	end)

	local text = scope:Computed(function(use): string
		if use(computed) == 0 then
			return "SQUAD SOLO"
		elseif use(computed) == LocalPlayer.UserId then
			return "SQUAD LEADER"
		end
		return "SQUAD MEMBER"
	end)
	local panel = LobbyPlayerInspectUI.Panel(scope, {
		Name = "InvitePanel",
		Position = UDim2.new(0, 0, 0, -8),
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromOffset(260, 168),
		Visible = scopeVisible,
		ZIndex = Theme.ZIndex.Modal,
		Children = {
			scope:New("TextLabel")({
				Size = UDim2.new(1, -16, 0, 26),
				Position = UDim2.fromOffset(8, 6),
				BackgroundTransparency = 1,
				Text = "INVITE TO SQUAD",
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			scope:New("Frame")({
				Name = "HeaderDivider",
				Position = UDim2.fromOffset(8, 34),
				Size = UDim2.new(1, -16, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BorderSizePixel = 0,
			}),
			scope:New("ScrollingFrame")({
				Name = "Players",
				Position = UDim2.fromOffset(8, 40),
				Size = UDim2.new(1, -16, 0, 78),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				VerticalScrollBarInset = Enum.ScrollBarInset.None,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = LobbyPlayerInspectUI.Colors.Border,
				ScrollBarImageTransparency = 0.4,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				Visible = scope:Computed(function(use)
					return #use(invites) > 0
				end),
				[scope.Children] = {
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 2),
						PaddingRight = UDim.new(0, 2),
						PaddingTop = UDim.new(0, 2),
						PaddingBottom = UDim.new(0, 2),
					}),
					scope:New("UIListLayout")({ Padding = UDim.new(0, 4) }),
					scope:ForValues(invites, function(_, scope, value)
						return LobbyPlayerInspectUI.ActionButton(scope, {
							Name = "Invite_" .. value.userId,
							Text = value.name,
							Thumb = value.thumb,
							Style = LobbyPlayerInspectUI.ActionStyles.Invite,
							Compact = true,
							HideChevron = false,
							Height = 30,
							Size = UDim2.new(1, -8, 0, 30),
							OnClick = function()
								LobbyNet.squadInvite(value.userId)
								scopeVisible:set(false)
								setToast("Squad invite sent")
							end,
						})
					end),
				},
			}),
			scope:New("TextLabel")({
				Name = "EmptyState",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0, 68),
				Size = UDim2.new(1, -16, 0, 24),
				BackgroundTransparency = 1,
				Text = "NO PLAYERS IN SERVER",
				Font = LobbyPlayerInspectUI.Fonts.Body,
				TextColor3 = LobbyPlayerInspectUI.Colors.Muted,
				TextSize = 11,
				Visible = scope:Computed(function(use)
					return #use(invites) == 0
				end),
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "InviteFriends",
				Position = UDim2.fromOffset(8, 122),
				Size = UDim2.new(1, -16, 0, 34),
				Height = 34,
				Text = "INVITE ROBLOX FRIENDS",
				TextSize = 12,
				Style = LobbyPlayerInspectUI.ActionStyles.Friend,
				CenterText = true,
				HideChevron = true,
				OnClick = function()
					local success, result = pcall(function()
						return SocialService:CanSendGameInviteAsync(LocalPlayer)
					end)
					if success and result then
						SocialService:PromptGameInvite(LocalPlayer)
					else
						setToast("Friend invites are unavailable")
					end
				end,
			}),
		},
	})

	local visible = scope:Computed(function(use)
		return use(computed) == 0 or use(computed) == LocalPlayer.UserId
	end)
	local scrollingFrame = scope:New("ScrollingFrame")({
		Name = "SquadBody",
		Position = UDim2.fromOffset(10, 27),
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(148 - (use(visible) and 40 or 0), 46)
		end),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = LobbyPlayerInspectUI.Colors.Border,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			scope:ForValues(scopeComputed, function(_, scope, value)
				return scope:New("Frame")({
					Name = "Member_" .. value.userId,
					LayoutOrder = if value.isSelf then 1 else 2,
					Size = UDim2.fromOffset(42, 42),
					BackgroundTransparency = 1,
					[scope.Children] = {
						UIKit.AvatarSlot({
							scope = scope,
							Position = UDim2.fromOffset(2, 2),
							Size = UDim2.fromOffset(34, 34),
							Thumb = value.thumb,
							BorderColor3 = if value.isSelf then Theme.Menu.Positive else Theme.Menu.Border,
							IsLeader = value.isLeader,
						}),
						LobbyPlayerInspectUI.ActionButton(scope, {
							Name = "Kick_" .. value.userId,
							Position = UDim2.fromOffset(1, 23),
							Size = UDim2.fromOffset(38, 18),
							Text = "KICK",
							Height = 18,
							Compact = true,
							CenterText = true,
							HideChevron = true,
							TextSize = 10,
							Style = LobbyPlayerInspectUI.ActionStyles.Report,
							Visible = scope:Computed(function(use)
								return use(computed) == LocalPlayer.UserId and not value.isSelf
							end),
							OnClick = function()
								if not peek(stage) then
									LobbyNet.squadKick(value.userId)
								end
							end,
						}),
					},
				})
			end),
		},
	})

	local visible2 = scope:Computed(function(use)
		return use(computed) ~= 0 and #use(scopeComputed) > 0
	end)
	local actionButton2 = LobbyPlayerInspectUI.ActionButton(scope, {
		Name = "LeaveSquad",
		Size = UDim2.fromOffset(62, 22),
		LayoutOrder = 2,
		Height = 22,
		Compact = true,
		CenterText = true,
		HideChevron = true,
		Text = scope:Computed(function(use)
			return use(computed) == LocalPlayer.UserId and "DISBAND" or "LEAVE"
		end),
		TextSize = 11,
		Style = LobbyPlayerInspectUI.ActionStyles.Report,
		Visible = visible2,
		OnClick = function()
			if not peek(stage) and isSquadMember() then -- inferred equivalent call
				LobbyNet.squadLeave()
			end
		end,
	})
	local frame = scope:New("Frame")({
		Name = "SquadHeader",
		Position = UDim2.fromOffset(8, 3),
		Size = UDim2.fromOffset(152, 22),
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			scope:New("TextLabel")({
				Name = "Title",
				Size = UDim2.new(1, -68, 1, 0),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Text = text,
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextScaled = true,
				[scope.Children] = { scope:New("UITextSizeConstraint")({ MaxTextSize = 12 }) },
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			actionButton2,
		},
	})

	return LobbyPlayerInspectUI.Panel(scope, {
		Name = "SquadWidget",
		Size = size,
		ZIndex = Theme.ZIndex.Content,
		Children = {
			frame,
			scrollingFrame,
			UIKit.Button({
				scope = scope,
				Position = UDim2.fromOffset(141, 49),
				Size = UDim2.fromOffset(34, 34),
				Text = "+",
				TextSize = 24,
				ZIndex = 4,
				TextYAlignment = Enum.TextYAlignment.Center,

				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0,
				OutlineEnabled = true,
				OutlineColor3 = Theme.Menu.Border,
				OutlineHoverColor3 = Theme.Menu.Accent,
				OutlineThickness = 1,
				ButtonSound = UIKit.UISounds.ClickSound,
				HoverSound = UIKit.UISounds.HoverSound,
				Visible = visible,
				OnClick = function()
					if peek(stage) then
						setToast("Squad preview only")
						return
					end
					onPlayerAdded()
					scopeVisible:set(not peek(scopeVisible))
				end,
				Children = { scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }) },
			}),
			panel,
			scope:New("Frame")({
				Name = "PlayerInfo",
				ZIndex = 1,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Visible = scope:Computed(function(use)
					return use(size).X.Offset > 168
				end),
				[scope.Children] = buildPlayerInfoContent(176),
			}),
		},
	})
end

local function buildMorePanel(screenGui)
	local list = {
		{ "rbxassetid://16851789299", "LEADERBOARDS", options.onLeaderboard, Theme.Menu.MoreColors[1] },
		{ "rbxassetid://86293527859137", "QUESTS", options.onQuests, Theme.Menu.MoreColors[2] },
		{ "rbxassetid://4034148680", "WHAT'S NEW", options.onChangelog, Theme.Menu.MoreColors[3] },
		{ "rbxassetid://9405931578", "SETTINGS", options.onSettings, Theme.Menu.MoreColors[4] },
	}
	if LobbyMenuShell.enabled then
		local Settings = require(ReplicatedStorage.common.Settings)
		local result = Settings.UseLobbyStatsFooter()
		table.insert(list, { "SquadIcon", "SQUAD", openSquad, Theme.Menu.AccentSoft })
		local list2 = {}
		for i, accents in ipairs(list) do
			table.insert(list2, actionButton(scope, accents[1], accents[2], i, function()
				if accents[3] == openSquad then
					openSquad()
					return
				end
				if accents[3] and accents[3] == options.onLeaderboard then
					accents[3]()
					closeMore(false)
					return
				end
				closeMore(false)
				if accents[3] then
					accents[3]()
				else
					applyMainMenuVisible(true) -- inferred equivalent call
				end
			end, { Accent = accents[4] }, UDim2.fromScale(1, 1)))
		end

		return LobbyCenterDock.more(scope, screenGui, visible, closeMore, viewport, list2, result)
	end
	local result = {}
	for i in ipairs(list) do
		result[i] = scope:Value(false)
	end

	local sleepingSpring = fusion_utils.useSleepingSpring(
		scope,
		scope:Computed(function(use)
			return if use(visible) then 0 else 1
		end),
		30,
		1
	)
	local result2 = {}
	local frames = {}
	local computed = scope:Computed(function(use): number
		local currentViewport = use(viewport)
		return math.min(208, math.floor(currentViewport.Y * 0.7))
	end)
	local panel = LobbyPlayerInspectUI.Panel
	local currentScope = scope

	local vector2 = Vector2.new(0.5, 0.5)
	local udim = UDim2.fromScale(0.5, 0.5)
	local size = scope:Computed(function(use)
		return UDim2.new(0.9, 0, 0, use(computed))
	end)
	local visible2 = visible
	local modal = Theme.ZIndex.Modal

	local uiSizeConstraint = scope:New("UISizeConstraint")({
		MinSize = Vector2.new(320, 174),
		MaxSize = Vector2.new(880, 284),
	})
	local textLabel = scope:New("TextLabel")({
		Position = UDim2.fromOffset(20, 16),
		Size = UDim2.new(1, -80, 0, 32),
		BackgroundTransparency = 1,
		Text = "MORE",
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Text,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local result3 = LobbyPlayerInspectUI.CloseButton(scope, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(40, 40),
		Text = "×",
		TextSize = 22,
		ButtonSound = UIKit.UISounds.CloseSound,
		OnClick = closeMore,
	})
	local frame = scope:New("Frame")
	local byChildren = {
		Position = UDim2.fromOffset(18, 62),
		Size = UDim2.new(1, -36, 1, -78),
		BackgroundTransparency = 1,
	}
	local children = scope.Children
	local uiListLayout = scope:New("UIListLayout")({
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
	})

	local frames2 = {}
	for layoutOrder, accents in ipairs(list) do
		local entry = result[layoutOrder]
		local alpha = fusion_utils.useSleepingSpring(
			scope,
			scope:Computed(function(use)
				return if use(entry) then 0 else 1
			end),
			30,
			1
		)
		local frame2 = scope:New("Frame")({
			Name = accents[2]:gsub("%s", ""),
			LayoutOrder = layoutOrder,
			Size = UDim2.new(0.25, -6, 1, 0),
			BackgroundTransparency = 1,
			Position = scope:Computed(function(use)
				return if use(entry) then UDim2.fromScale(0, 0) else UDim2.fromOffset(0, 24)
			end),
			[scope.Children] = {
				actionButton(scope, accents[1], accents[2], layoutOrder, function()
					closeMore(false)
					if accents[3] then
						accents[3]()
					end
				end, { Accent = accents[4] }, UDim2.new(1, -4, 1, -4)),
			},
		})
		table.insert(frames, frame2)
		table.insert(result2, { root = frame2, alpha = alpha })
		table.insert(frames2, frame2)
	end

	local list2 = {
		uiListLayout,
		table.unpack(frames2),
	}
	byChildren[children] = list2
	local children2 = {
		uiSizeConstraint,
		textLabel,
		result3,
		frame(byChildren),
	}
	local morePanel = {
		Name = "MorePanel",
		AnchorPoint = vector2,
		Position = udim,
		Size = size,
		Visible = visible2,
		ZIndex = modal,
		Children = children2,
	}

	return panel(currentScope, morePanel), result, sleepingSpring, result2, frames
end

local function buildInvitePrompt()
	return LobbyPlayerInspectUI.Panel(scope, {
		Name = "SquadInvitePrompt",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(360, 150),
		Visible = scope:Computed(function(use)
			return use(state3) ~= 0
		end),
		ZIndex = if LobbyMenuShell.enabled then 60 else Theme.ZIndex.Tooltip,
		Children = {
			scope:New("ImageLabel")({
				Name = "InviterHeadshot",
				Position = UDim2.fromOffset(16, 16),
				Size = UDim2.fromOffset(34, 34),
				BackgroundTransparency = 1,
				Image = value,
				ScaleType = Enum.ScaleType.Crop,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = LobbyPlayerInspectUI.Colors.Border,
						Thickness = 2,
					}),
				},
			}),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(60, 14),
				Size = UDim2.new(1, -76, 0, 22),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return use(name) or "A player"
				end),
				Font = LobbyPlayerInspectUI.Fonts.Title,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 16,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(60, 36),
				Size = UDim2.new(1, -76, 0, 16),
				BackgroundTransparency = 1,
				Text = "SQUAD INVITE",
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			scope:New("Frame")({
				Name = "HeaderDivider",
				Position = UDim2.fromOffset(16, 62),
				Size = UDim2.new(1, -32, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BorderSizePixel = 0,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Accept",
				Position = UDim2.fromOffset(16, 84),
				Size = UDim2.fromOffset(158, 38),
				Text = "ACCEPT",
				TextSize = 13,
				Style = LobbyPlayerInspectUI.ActionStyles.Invite,
				CenterText = true,
				HideChevron = true,
				OnClick = function()
					LobbyHUDController.AcceptPendingInvite()
				end,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Decline",
				Position = UDim2.fromOffset(186, 84),
				Size = UDim2.fromOffset(158, 38),
				Text = "DECLINE",
				TextSize = 13,
				Style = LobbyPlayerInspectUI.ActionStyles.Report,
				CenterText = true,
				HideChevron = true,
				OnClick = function()
					state3:set(0)
					name:set("")
					value:set("")
				end,
			}),
		},
	})
end

function LobbyHUDController.Init(options2)
	if flag then
		return
	end
	flag = true
	options = options2 or {}
	data = options.Data
	scope = Fusion.scoped(Fusion, fusion_utils)
	local value2 = scope:Value(Vector2.zero)
	local viewport2 = fusion_utils.useViewport()
	viewport = scope:Computed(function(use)
		local vector = use(value2)
		return if vector.X > 0 and vector.Y > 0 then vector else use(viewport2)
	end)
	hidden = scope:Value(false)
	scale = scope:Computed(function(use)
		local currentViewport = use(viewport)
		return LobbyHUDLayout.rosterScale(currentViewport.X, currentViewport.Y)
	end)
	local value3 = scope:Value(false)
	local function updateMobilePresentation() -- 1 equivalent call inferred from this helper
		value3:set(UserInputService.TouchEnabled)
	end
	updateMobilePresentation() -- inferred equivalent call
	table.insert(scope, UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(updateMobilePresentation))
	state = scope:Value(false)
	open = scope:Value(false)
	slide = scope:Tween(
		scope:Computed(function(use)
			return if use(state) then 0 else 1
		end),
		TweenInfo.new(if LobbyMenuShell.lowMotion() then 0.06 else 0.2, Enum.EasingStyle.Quad)
	)
	local layout = scope:Computed(function(use)
		local currentViewport = use(viewport)
		return LobbyHUDLayout.measure(
			currentViewport.X,
			currentViewport.Y,
			use(value3),
			LobbyUIFlags.LobbyFastTravel,
			use(hidden),
			LobbyMenuShell.enabled
		)
	end)
	local scale2 = scope:Computed(function(use)
		return use(layout).railScale
	end)
	local position = if LobbyMenuShell.enabled
		then scope:Computed(function(use)
			return UDim2.new(0.5, 0, 1, math.round(use(slide) * 220) - use(layout).barBottom)
		end)
		else UDim2.new(0.5, 0, 1, -14)
	local udim = UDim2.new(0, 14, 1, -14)
	scopeScale = scope:Computed(function(use)
		return use(layout).squadScale or 1
	end)
	local size = scope:Computed(function(use)
		return UDim2.fromOffset(use(layout).squadWidth or 0, 78)
	end)

	local result = LobbyStarterPackCard.Build(scope, {
		Data = data,
		InColumn = true,
		Hidden = hidden,
		OnStarterPack = options.onStarterPack,
	})
	local result2 = LobbyEventCard.Build(scope, {
		Hidden = hidden,
		OnEvent = options.onEvent,
	})
	local computed = scope:Computed(function(use): number
		local sum = (use(LobbyStarterPackCard.Visible) and 1 or 0) + (use(LobbyEventCard.Visible) and 1 or 0)
		return math.max(1, sum)
	end)
	local scale3 = scope:Computed(function(use)
		local currentScale = if use(value3) then 0.5 else use(scale)
		local clampedCurrentScale = math.min(1, currentScale)
		local currentViewport = use(viewport)
		local sum = 156 * use(computed) + 8 * (use(computed) - 1)
		if currentViewport.Y <= 0 or sum <= 0 then
			return clampedCurrentScale
		end
		local y = currentViewport.Y
		if LobbyMenuShell.enabled then
			return LobbyHUDLayout.offerScale(currentViewport.X, y, use(value3), use(computed))
		end
		local difference = y - 14 - 78 * use(scopeScale)
		local ratio = math.min(2 * (difference - 8 - y / 2), y) / sum
		return math.max(0.25, math.min(clampedCurrentScale, ratio))
	end)
	local udim_2 = UDim2.fromOffset(78, 78)
	enabled = scope:Value(true)
	flag2 = false
	isMainMenuVisible = false
	visible = scope:Value(false)
	docked = scope:Value(LobbyUIFlags.PlayerRoster == true)
	amount = scope:Value(tonumber(data and data.Progression and data.Progression.ZBucks) or 0)
	local activeClass = data and data.Loadout and data.Loadout.ActiveClass or "Assault"

	local class2 = data
		and data.Progression
		and data.Progression.Classes
		and data.Progression.Classes[dict[activeClass]]
	local lvl = tonumber(class2 and class2.Lvl) or 0
	local xp2 = tonumber(class2 and class2.Xp) or 0
	class = scope:Value(activeClass)
	level = scope:Value(lvl)
	xp = scope:Value(xp2)
	required = scope:Value(LevelInfo:RequiredXp(lvl))
	scopeState = scope:Value(0)
	state2 = scope:Value({})
	stage = scope:Value(false)
	invites = scope:Value({})
	scopeVisible = scope:Value(false)
	text = scope:Value("")
	state3 = scope:Value(0)
	name = scope:Value("")
	value = scope:Value("")

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionLobbyHUD",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 4,
		[scope.Out("AbsoluteSize")] = value2,
		Enabled = enabled,
	})

	local frame = scope:New("Frame")({
		Name = "MainHUD",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[scope.Children] = {
			buildCurrency(),
			scope:New("Frame")({
				Name = "OfferColumn",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = if LobbyMenuShell.enabled
					then scope:Computed(function(use)
						return UDim2.new(0, 16 - use(slide) * 210, 0.5, 0)
					end)
					else UDim2.new(0, 26, 0.5, 0),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(180, 156 * use(computed) + 8 * (use(computed) - 1))
				end),
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Content,
				[scope.Children] = {
					scope:New("UIScale")({ Scale = scale3 }),
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8),
					}),
					result,
					result2,
				},
			}),
			scope:New("Frame")({
				Name = "BottomBar",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = position,
				Size = scope:Computed(function(use): UDim2
					local currentLayout = use(layout)
					return UDim2.fromOffset(currentLayout.railWidth, currentLayout.railHeight)
				end),
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header,
				[scope.Children] = {
					scope:New("UIScale")({ Scale = scale2 }),
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					actionButton(
						scope,
						"rbxassetid://10392248278",
						"PLAY",
						3,
						options.onPlay,
						Theme.Menu.NavigationColors.Play,
						UDim2.fromOffset(122, 92),
						scope:Computed(function(use)
							return not use(hidden)
						end)
					),
					actionButton(
						scope,
						"rbxassetid://13379765910",
						"LOADOUT",
						1,
						options.onLoadout,
						Theme.Menu.NavigationColors.Loadout,
						udim_2
					),
					actionButton(
						scope,
						"rbxassetid://13732884875",
						"SHOP",
						2,
						options.onShop,
						Theme.Menu.NavigationColors.Shop,
						udim_2
					),
					if LobbyUIFlags.LobbyFastTravel
						then actionButton(
							scope,
							"rbxassetid://14240466919",
							"MAP",
							4,
							options.onFastTravel,
							Theme.Menu.NavigationColors.Map,
							udim_2
						)
						else nil,

					actionButton(scope, "•••", "MORE", if LobbyUIFlags.LobbyFastTravel then 5 else 4, function()
						if peek(visible) then
							closeMore()
						else
							applyMainMenuVisible(nil) -- inferred equivalent call

							visible:set(true)
							if type(options.onMoreChanged) == "function" then
								options.onMoreChanged(true)
							end
						end
					end, Theme.Menu.NavigationColors.More, udim_2),
				},
			}),
			if LobbyMenuShell.enabled then nil else scope:New("Frame")({
				Name = "SquadAnchor",
				AnchorPoint = Vector2.new(0, 1),
				Position = udim,
				Size = size,
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Content,
				[scope.Children] = {
					scope:New("UIScale")({ Scale = scopeScale }),
					buildSquadWidget(size),
				},
			}),
		},
	})
	currentFrame = frame
	scope:Observer(state):onChange(function()
		if peek(state) then
			frame.Visible = true
		end
	end)
	frame.Visible = peek(state)

	local textButton
	if LobbyMenuShell.enabled then
		textButton = nil
	else
		textButton = scope:New("TextButton")({
			Name = "MoreScrim",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),

			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Visible = visible,
			ZIndex = Theme.ZIndex.Modal - 1,
			[OnEvent("Activated")] = closeMore,
		})
	end
	local morePanel, list, state4, list2, list3 = buildMorePanel(screenGui)
	local v

	if LobbyMenuShell.enabled then
		local LobbySquadPresentation = require(script.Parent.LobbySquadPresentation)
		local rows = scope:Computed(function(use)
			if use(stage) then
				return LobbySquadPresentation.preview(AvatarProvider.GetHeadshot(0), use(stage) == "member")
			end
			return use(state2)
		end)
		local canInvite = scope:Computed(function(use): boolean
			if use(stage) then
				return use(stage) ~= "member"
			end
			return use(scopeState) == 0 or use(scopeState) == LocalPlayer.UserId
		end)
		LobbyCenterDock.build(scope, frame, {
			layout = layout,
			slide = slide,
			xp = xp,
			required = required,
			class = class,
			level = level,
			icons = Config.ClassIcons,
			rows = rows,
			canInvite = canInvite,
			open = openSquad,
		})
		require(script.Parent.LobbySquadMenu)(scope, screenGui, {
			open = open,
			close = closeSquad,
			viewport = viewport,
			rows = rows,
			invites = invites,
			canInvite = canInvite,
			stage = stage,
			toast = setToast,
		})
		v = LobbyCenterDock.invite(scope, screenGui, {
			thumb = value,
			name = name,
			visible = scope:Computed(function(use)
				return use(state3) ~= 0 and use(state)
			end),
			scale = scale,
			docked = docked,
			accept = LobbyHUDController.AcceptPendingInvite,
			decline = clearInvite,
		})
		local dataLoading = require(script.Parent.dataLoading)
		table.insert(
			scope,
			dataLoading.Changed:Connect(function()
				LobbyHUDController.RefreshProgress(dataLoading.Data)
			end)
		)
	else
		v = buildInvitePrompt()
	end
	local sleepingSpring = fusion_utils.useSleepingSpring(
		scope,
		scope:Computed(function(use)
			return if use(text) == "" then 1 else 0
		end),
		30,
		1
	)
	local guiObject = LobbyPlayerInspectUI.Panel(scope, {
		Name = "Toast",
		AnchorPoint = if LobbyMenuShell.enabled then Vector2.new(0.5, 0) else Vector2.new(0.5, 1),
		Position = scope:Computed(function(use): UDim2
			if LobbyMenuShell.enabled then
				return UDim2.new(0.5, 0, 0, if use(open) and use(layout).compact then 58 else 8)
			end
			return UDim2.new(0.5, 0, 1, -use(layout).toastBottom)
		end),
		Size = UDim2.fromOffset(360, 40),
		BackgroundTransparency = sleepingSpring,
		StrokeTransparency = sleepingSpring,
		Visible = scope:Computed(function(use)
			return use(text) ~= "" or use(sleepingSpring) < 1
		end),
		ZIndex = if LobbyMenuShell.enabled then 60 else Theme.ZIndex.Tooltip,
		Children = {
			scope:New("Frame")({
				Name = "Accent",
				Position = UDim2.fromOffset(10, 10),
				Size = UDim2.fromOffset(3, 20),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Amber,
				BackgroundTransparency = sleepingSpring,
				BorderSizePixel = 0,
			}),
			scope:New("TextLabel")({
				Name = "Message",
				Position = UDim2.fromOffset(22, 0),
				Size = UDim2.fromOffset(0, 40),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Text = text,
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTransparency = sleepingSpring,
				[scope.Children] = {
					scope:New("UISizeConstraint")({ MaxSize = Vector2.new(320, 40) }),
				},
			}),
		},
	})

	if not LobbyMenuShell.enabled then
		local capture
		local captures = {}
		scope:Observer(state4):onChange(function()
			if capture then
				FadeGroup.apply(capture, peek(state4))
			end
		end)
		for i, item in ipairs(list2) do
			scope:Observer(item.alpha):onChange(function()
				local capture = captures[i]
				if capture then
					FadeGroup.apply(capture, peek(item.alpha))
				end
			end)
		end

		scope:Observer(visible):onChange(function()
			if peek(visible) then
				if capture then
					FadeGroup.restore(capture)
					for k, capture2 in pairs(captures) do
						FadeGroup.restore(capture2)
						captures[k] = nil
					end
				end
				capture = FadeGroup.capture(morePanel, function(value): boolean
					for _, item in ipairs(list3) do
						if value == item then
							return true
						end
					end
					return false
				end)
				for i, item in ipairs(list2) do
					captures[i] = FadeGroup.capture(item.root)
				end
				FadeGroup.apply(capture, peek(state4))
				for i, item in ipairs(list2) do
					FadeGroup.apply(captures[i], peek(item.alpha))
				end
				for i, item in ipairs(list) do
					task.delay((i - 1) * 0.06, function()
						if peek(visible) then
							item:set(true)
						end
					end)
				end
			else
				for _, item in ipairs(list) do
					item:set(false)
				end
			end
		end)
	end
	frame.Parent = screenGui
	if textButton then
		textButton.Parent = screenGui
	end
	morePanel.Parent = screenGui
	guiObject.Parent = screenGui
	v.Parent = screenGui

	local bottomBar = frame:WaitForChild("BottomBar")
	instance = BottomStack.Register({
		Name = "LobbyBottomBar",
		Layer = BottomStack.Layers.Rail,
		Reserve = function()
			return if LobbyMenuShell.enabled then peek(layout).toastBottom else 14 + bottomBar.AbsoluteSize.Y
		end,
		Bottom = function(): number
			return 14
		end,
		Apply = function() end,
	})
	instance2 = BottomStack.Register({
		Name = "LobbyToast",
		Layer = BottomStack.Layers.Rail,
		Reserve = function()
			return if LobbyMenuShell.enabled then 0 else peek(layout).toastBottom + guiObject.AbsoluteSize.Y
		end,
		Bottom = function()
			return if LobbyMenuShell.enabled then 0 else peek(layout).toastBottom
		end,
		Apply = function() end,
	})

	local ProximityPromptZS = require(ReplicatedStorage.common.ProximityPromptZS)
	local state5 = scope:Computed(function(use)
		return if use(state) then use(layout).toastBottom else 0
	end)
	local function applyClearance() -- 1 equivalent call inferred from this helper
		ProximityPromptZS.SetBottomClearance(peek(state5))
	end
	scope:Observer(state5):onChange(applyClearance)
	applyClearance() -- inferred equivalent call
	table.insert(scope, function()
		ProximityPromptZS.SetBottomClearance(0)
	end)

	instance:SetOccupying(peek(state))
	instance2:SetOccupying(peek(text) ~= "")
	scope:Observer(layout):onChange(function()
		instance:Invalidate()
		instance2:Invalidate()
	end)
	table.insert(
		scope,
		bottomBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			instance:Invalidate()
		end)
	)

	table.insert(
		scope,
		guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			instance2:Invalidate()
		end)
	)

	table.insert(scope, function()
		if instance then
			instance:Destroy()
			instance = nil
		end
		if instance2 then
			instance2:Destroy()
			instance2 = nil
		end
	end)
	connectMeta() -- inferred equivalent call

	if RunService:IsStudio() or game.GameId == 1970013852 then
		local function refreshStage() -- 1 equivalent call inferred from this helper
			scopeVisible:set(false)
			stage:set(LocalPlayer:GetAttribute("LobbyUICrowded") or false)
		end
		table.insert(scope, LocalPlayer:GetAttributeChangedSignal("LobbyUICrowded"):Connect(refreshStage))
		refreshStage() -- inferred equivalent call
	end
	onPlayerAdded()
	table.insert(connections, Players.PlayerAdded:Connect(onPlayerAdded))
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			if peek(state3) == player.UserId then
				clearInvite() -- inferred equivalent call
			end
			task.defer(onPlayerAdded)
		end)
	)

	LobbyNet.onEvent("UpdateZBucks", function(p)
		amount:set(tonumber(p) or 0)
	end)
	LobbyNet.onEvent("SquadUpdate", setSquadSnapshot)
	LobbyNet.onEvent("SquadInvite", function(pendingInvite, value4)
		if LobbyMenuShell.enabled and (isSquadMember() or peek(state3) == tonumber(pendingInvite)) then -- inferred equivalent call
			return
		end
		LobbyHUDController._pendingInvite = pendingInvite
		local v = tonumber(pendingInvite) or 0
		state3:set(v)
		name:set(value4 or "A player")
		value:set("")
		task.spawn(function()
			local headshot = AvatarProvider.GetHeadshot(v)
			if peek(state3) == v then
				value:set(headshot)
			end
		end)
		if not LobbyMenuShell.enabled then
			setToast((value4 or "A player") .. " invited you to a squad")
		end
	end)
	LobbyNet.onEvent("SquadError", function(value)
		setToast(value or "Squad action unavailable")
	end)
	local function updateShootingRangeSuppression() -- 1 equivalent call inferred from this helper
		if LocalPlayer:GetAttribute("InShootingRange") == true then
			LobbyHUDController.PushMainMenuSuppression("ShootingRange")
		else
			LobbyHUDController.PopMainMenuSuppression("ShootingRange")
		end
	end
	table.insert(
		scope,
		LocalPlayer:GetAttributeChangedSignal("InShootingRange"):Connect(updateShootingRangeSuppression)
	)
	updateShootingRangeSuppression() -- inferred equivalent call
end

function LobbyHUDController.Open()
	if enabled then
		enabled:set(true)
	end
end

function LobbyHUDController.Close()
	if enabled then
		closeSquad(false) -- inferred equivalent call
		closeMore()
		enabled:set(false)
	end
end

function LobbyHUDController.RevealAfterLoading()
	task.spawn(function()
		MarauderLoading.WaitUntilDismissed("Lobby")
		if not flag or not currentFrame or not currentFrame.Parent then
			return
		end
		flag2 = true
		LobbyHUDController.SetMainMenuVisible(true)
		if type(options.onInitialReveal) == "function" then
			options.onInitialReveal()
		end
	end)
end

function LobbyHUDController.SetMainMenuVisible(mainMenuVisible)
	if mainMenuVisible and LobbyMenuShell.enabled and open and (peek(open) or peek(visible)) then
		return
	end
	if not mainMenuVisible then
		closeSquad(false) -- inferred equivalent call
	end
	applyMainMenuVisible(mainMenuVisible) -- inferred equivalent call
	if mainMenuVisible ~= true and visible and peek(visible) then
		visible:set(false)
		if type(options.onMoreChanged) == "function" then
			options.onMoreChanged(false)
		end
	end
end

function LobbyHUDController.SetMainMenuSuppressed(key: string, mainMenuSuppressed: boolean)
	local mainMenuSuppressed2 = isMainMenuSuppressed() -- inferred equivalent call
	if mainMenuSuppressed then
		set[key] = true
	else
		set[key] = nil
	end
	local mainMenuSuppressed3 = isMainMenuSuppressed() -- inferred equivalent call
	if mainMenuSuppressed2 == mainMenuSuppressed3 then
		return
	end
	if mainMenuSuppressed3 then
		closeSquad(nil) -- inferred equivalent call
	end
	if mainMenuSuppressed3 and visible and peek(visible) then
		closeMore()
	end
	applyMainMenuEffective()
end

function LobbyHUDController.IsMainMenuSuppressed()
	return isMainMenuSuppressed() -- inferred equivalent call
end

function LobbyHUDController.OnMainMenuEffectiveChanged(callback)
	table.insert(list, callback)
	task.spawn(callback, isMainMenuVisible == true and not isMainMenuSuppressed()) -- inferred equivalent call
end

function LobbyHUDController.PushMainMenuSuppression(value)
	if type(value) ~= "string" then
		return
	end
	LobbyHUDController.SetMainMenuSuppressed(value, true)
end

function LobbyHUDController.PopMainMenuSuppression(value)
	if type(value) ~= "string" then
		return
	end
	LobbyHUDController.SetMainMenuSuppressed(value, false)
end

function LobbyHUDController.HideStarterPack()
	LobbyStarterPackCard.SetPurchased()
end

function LobbyHUDController.SetBriefingMode(briefingMode)
	if hidden then
		hidden:set(briefingMode == true)
	end
end

function LobbyHUDController.AttachRoster(p)
	v = p
	if v and v.SetGroupVisible then
		v.SetGroupVisible(isMainMenuVisible and not isMainMenuSuppressed()) -- inferred equivalent call
	end
end

function LobbyHUDController.SetRosterDocked(rosterDocked)
	if docked then
		docked:set(rosterDocked == true)
	end
end

function LobbyHUDController.IsMainMenuVisible()
	return isMainMenuVisible
end

function LobbyHUDController.IsSquadLeader()
	return flag and isSquadLeader() -- inferred equivalent call
end
function LobbyHUDController.IsSquadMember()
	return flag and isSquadMember() -- inferred equivalent call
end
function LobbyHUDController.ShowToast(value)
	setToast(value)
end

function LobbyHUDController.AcceptPendingInvite()
	local pendingInvite = tonumber(LobbyHUDController._pendingInvite)
	if not pendingInvite or not state3 or peek(state3) ~= pendingInvite then
		return
	end
	clearInvite() -- inferred equivalent call
	if not isSquadMember() and Players:GetPlayerByUserId(pendingInvite) then -- inferred equivalent call
		LobbyNet.squadAccept(pendingInvite)
	end
end

return LobbyHUDController