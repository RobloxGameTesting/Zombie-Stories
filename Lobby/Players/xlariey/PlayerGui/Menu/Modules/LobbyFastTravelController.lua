local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)
local LobbyNet = require(script.Parent.LobbyNet)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)
local LobbyMenuShell = require(script.Parent.LobbyMenuShell)
local LobbyFastTravelConfig = require(
	ReplicatedStorage.place:WaitForChild("Modules"):WaitForChild("LobbyFastTravelConfig")
)

local LobbyFastTravelController = {}

local flag = false
local v
local scope
local state
local scopeState
local state2
local open
local menu

local function markZoneOpen() -- 1 equivalent call inferred from this helper
	if menu then
		menu.IsOpen = true
	end
end

local function markZoneClosed() -- 1 equivalent call inferred from this helper
	if menu then
		menu.IsOpen = false
	end
end

local function setHoveredNode(id) -- 1 equivalent call inferred from this helper
	if peek(scopeState) == id then
		return
	end

	scopeState:set(id)
	UIKit.UISounds.Hover()
end

local function buildAreaLabel(node)
	local computed = scope:Computed(function(use)
		return use(scopeState) == node.id
	end)
	local sleepingSpring = fusion_utils.useSleepingSpring(
		scope,
		scope:Computed(function(use)
			return if use(computed) then 1 else 0
		end),
		24,
		0.9
	)

	return scope:New("TextLabel")({
		Name = "Label_" .. node.id,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(node.labelPosition.X, node.labelPosition.Y),
		Size = UDim2.fromScale(
			if node.name == "SHOP" then 0.075 elseif node.name == "TRAINING" then 0.115 else 0.26,
			0.09
		),
		BackgroundTransparency = 1,
		Text = node.name,

		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = scope:Computed(function(use)
			return if use(computed) then 0 else 0.16
		end),
		TextStrokeColor3 = Color3.new(0, 0, 0),
		TextStrokeTransparency = scope:Computed(function(use)
			return if use(computed) then 0.02 else 0.14
		end),
		TextWrapped = false,
		TextScaled = true,
		Font = Theme.Menu.Fonts.Button,
		TextSize = 14,
		ClipsDescendants = false,
		ZIndex = Theme.ZIndex.Modal + 4,
		[scope.Children] = {
			scope:New("UITextSizeConstraint")({ MaxTextSize = if LobbyMenuShell.enabled then 22 else 17 }),

			scope:New("ImageLabel")({
				Name = "LabelGlow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = scope:Computed(function(use): UDim2
					local currentSleepingSpring = use(sleepingSpring)
					local xScale = 1.08 + 0.18 * currentSleepingSpring
					local yScale = 1.16 + 0.2 * currentSleepingSpring
					return UDim2.fromScale(xScale, yScale)
				end),
				BackgroundTransparency = 1,
				Image = LobbyFastTravelConfig.Map.LabelGlowImage,
				ImageColor3 = scope:Computed(function(use)
					return node.labelGlowColor:Lerp(Color3.new(1, 1, 1), use(sleepingSpring))
				end),
				ImageTransparency = scope:Computed(function(use)
					return 0.3 - 0.2 * use(sleepingSpring)
				end),
				ScaleType = Enum.ScaleType.Stretch,
				Active = false,
				ZIndex = Theme.ZIndex.Modal + 3,
			}),
			scope:New("UIGradient")({ Color = node.labelGradient }),
			scope:New("UIScale")({
				Scale = scope:Computed(function(use)
					return if use(computed) then 1.08 else 1
				end),
			}),
		},
	})
end

function LobbyFastTravelController.RequestTravel(id)
	if not flag then return "Fast travel is not ready." end
	for _, node in LobbyFastTravelConfig.Nodes do
		if node.id == id then
			if v.IsInLobbyQueue and v.IsInLobbyQueue() then
				if not LobbyFastTravelController.IsOpen() then
					return "Use the map to confirm leaving the queue."
				end
				state2:set(id)
				open:set(true)
				return "Confirm travel on the map."
			end
			LobbyNet.fastTravel(id)
			if LobbyFastTravelController.IsOpen() then LobbyFastTravelController.Close() end
			return "Requested travel to " .. id
		end
	end
	return "Unknown lobby destination."
end

local function buildHitRegion(node, hitRegion, p)
	local textButton = scope:New("TextButton")({
		Name = string.format("HitRegion_%s_%d", node.id, p),
		Position = UDim2.fromScale(hitRegion.position.X, hitRegion.position.Y),
		Size = UDim2.fromScale(hitRegion.size.X, hitRegion.size.Y),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = Theme.ZIndex.Modal + 3,
		[Fusion.OnEvent("MouseEnter")] = function()
			setHoveredNode(node.id) -- inferred equivalent call
		end,
		[Fusion.OnEvent("MouseLeave")] = function()
			if peek(scopeState) == node.id then
				scopeState:set(nil)
			end
		end,
		[Fusion.OnEvent("Activated")] = function()
			UIKit.UISounds.Click()
			LobbyFastTravelController.RequestTravel(node.id)
		end,
	})

	textButton:SetAttribute("UIKitFeedback", true)
	return textButton
end

local function buildMapInputShield()
	local textButton = scope:New("TextButton")({
		Name = "MapInputShield",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = Theme.ZIndex.Modal + 2,
		[Fusion.OnEvent("Activated")] = function() end,
	})
	textButton:SetAttribute("UIKitFeedback", true)
	return textButton
end

local function buildMapPanel(parent)
	local hitRegions = {}
	local areaLabels = {}
	for _, node in ipairs(LobbyFastTravelConfig.Nodes) do
		for i, hitRegion in ipairs(node.hitRegions) do
			table.insert(hitRegions, buildHitRegion(node, hitRegion, i))
		end
		table.insert(areaLabels, buildAreaLabel(node))
	end

	return LobbyPlayerInspectUI.Panel(scope, {
		Name = "FastTravelMap",
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = if LobbyMenuShell.enabled then UDim2.new(1, -16, 1, -16) else UDim2.fromScale(0.9, 0.78),
		ZIndex = Theme.ZIndex.Modal + 1,
		Children = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = LobbyFastTravelConfig.Map.AspectRatio }),
			scope:New("UISizeConstraint")({
				MinSize = if LobbyMenuShell.enabled then Vector2.zero else Vector2.new(300, 169),
				MaxSize = if LobbyMenuShell.enabled then Vector2.new(1560, 1040) else Vector2.new(960, 540),
			}),
			scope:New("Frame")({
				Name = "MapField",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.PanelDeep,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = Theme.ZIndex.Modal + 1,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("ImageLabel")({
						Name = "MapImage",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Image = LobbyFastTravelConfig.Map.Image,
						ScaleType = Enum.ScaleType.Stretch,
						ZIndex = Theme.ZIndex.Modal + 1,
					}),
					buildMapInputShield(),
					hitRegions,
					areaLabels,
				},
			}),
			if LobbyMenuShell.enabled
				then nil
				else scope:New("TextLabel")({
					Name = "Title",
					Position = UDim2.fromOffset(20, 16),
					Size = UDim2.new(1, -96, 0, 30),
					BackgroundTransparency = 1,
					Text = "FAST TRAVEL",
					TextColor3 = LobbyPlayerInspectUI.Colors.Text,
					Font = LobbyPlayerInspectUI.Fonts.Title,
					TextSize = 24,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = Theme.ZIndex.Modal + 5,
				}),
			if LobbyMenuShell.enabled then nil else LobbyPlayerInspectUI.CloseButton(scope, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -16, 0, 16),
				Size = UDim2.fromOffset(40, 40),
				Text = "×",
				ZIndex = Theme.ZIndex.Modal + 6,
				OnClick = LobbyFastTravelController.Close,
			}),
		},
	})
end

function LobbyFastTravelController.Init(p)
	if flag then
		return
	end
	flag = true
	v = p
	menu = v.Menu.new(nil, nil, "Center")
	menu:SetCloseFunction(function()
		LobbyFastTravelController.Close()
	end)

	scope = Fusion.scoped(Fusion, fusion_utils)
	state = scope:Value(false)
	scopeState = scope:Value(nil)
	state2 = scope:Value(nil)
	open = scope:Value(false)

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionFastTravel",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = not LobbyMenuShell.enabled,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 5,
		Enabled = not LobbyMenuShell.enabled and state,
	})

	if LobbyMenuShell.enabled then
		local lobbyMenuShell = LobbyMenuShell.new(scope, screenGui, state, {
			name = "MapPanel",
			title = "FAST TRAVEL",
			exclusive = true,
			width = 1580,
			close = LobbyFastTravelController.Close,
		})
		buildMapPanel(lobbyMenuShell.body)
	else
		scope:New("TextButton")({
			Parent = screenGui,
			Name = "FastTravelScrim",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),

			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = Theme.ZIndex.Modal,
			[Fusion.OnEvent("Activated")] = LobbyFastTravelController.Close,
		})

		buildMapPanel(screenGui)
	end
	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "LeaveLobbyTravelConfirmation",
		ZIndex = Theme.ZIndex.Modal + 10,
		Open = open,
		ScrimTransparency = 1,
		Title = "LEAVE LOBBY?",
		Text = "Travelling there will remove you from your lobby. Continue?",
		Buttons = {
			{
				Text = "LEAVE",
				Color = Theme.Menu.Positive,
				OnClick = function()
					local currentState = peek(state2)
					if currentState then
						LobbyNet.fastTravel(currentState)
						LobbyFastTravelController.Close()
					end
				end,
			},
			{
				Text = "STAY",
				Color = Theme.Colors.CloseButton,
				OnClick = function()
					state2:set(nil)
				end,
			},
		},
	})
	ButtonFeedback.BindTree(screenGui)
	LobbyNet.onEvent("LobbyFastTravelDenied", function(value)
		if v.ShowToast then
			v.ShowToast(type(value) == "string" and value or "Unavailable")
		end
	end)
end

function LobbyFastTravelController.Open()
	if not state or peek(state) then
		return
	end

	v.Menu.closeByZone("Center")
	markZoneOpen() -- inferred equivalent call
	scopeState:set(nil)
	state2:set(nil)
	open:set(false)

	state:set(true)
	v.SetMainMenuVisible(false)
	if v.SetGameplayInputSuspended then
		v.SetGameplayInputSuspended("FastTravelPanel", true)
	end
end

function LobbyFastTravelController.Close()
	if not state then
		return
	end
	markZoneClosed() -- inferred equivalent call
	state2:set(nil)
	open:set(false)
	if v.SetGameplayInputSuspended then
		v.SetGameplayInputSuspended("FastTravelPanel", false)
	end
	v.SetMainMenuVisible(true)
	if not peek(state) then
		return
	end
	state:set(false)
end

function LobbyFastTravelController.IsOpen()
	return state ~= nil and peek(state)
end

return LobbyFastTravelController