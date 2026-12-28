local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring

local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)

local LobbyTradeAlertController = {}
local done = false
local scope
local visible
local text
local scopeVisible
local disabled
local options

local function notifyBusy(): boolean? -- 2 equivalent calls inferred from this helper
	local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	return playerGui and playerGui:FindFirstChild("Notify") ~= nil
end

function LobbyTradeAlertController.Init(options2)
	if done then
		return
	end
	done = true
	options = options2 or {}
	scope = Fusion.scoped(Fusion)
	visible = scope:Value(false)
	text = scope:Value("")
	scopeVisible = scope:Value(false)
	disabled = scope:Value(notifyBusy()) -- inferred equivalent call
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local lobbyTradeNotifications = playerGui:WaitForChild("LobbyTradeNotifications")
	local viewport = require(ReplicatedStorage.common.fusion_utils).useViewport()
	local LobbyHUDLayout = require(script.Parent.LobbyHUDLayout)
	local fullscreenMenus = require(script.Parent.LobbyUIFlags).FullscreenMenus
	local tradeRequest = lobbyTradeNotifications:FindFirstChild("TradeRequest")
	local notification = tradeRequest and tradeRequest:FindFirstChild("Notification", true)
	if tradeRequest then
		tradeRequest.Visible = false
	end
	if notification and notification:IsA("Sound") then
		notification = notification:Clone()
		notification.Parent = lobbyTradeNotifications
	end
	table.insert(
		scope,
		playerGui.ChildAdded:Connect(function(child)
			if child.Name == "Notify" then
				disabled:set(true)
			end
		end)
	)

	table.insert(
		scope,
		playerGui.ChildRemoved:Connect(function(child)
			if child.Name == "Notify" then
				disabled:set(notifyBusy()) -- inferred equivalent call
			end
		end)
	)

	LobbyPlayerInspectUI.Panel(scope, {
		Name = "FusionTradeAlert",
		Parent = lobbyTradeNotifications,
		AnchorPoint = Vector2.new(1, 1),
		Position = useSleepingSpring(
			scope,
			scope:Computed(function(use): UDim2
				local currentViewport = use(viewport)
				local measured = LobbyHUDLayout.measure(
					currentViewport.X,
					currentViewport.Y,
					game:GetService("UserInputService").TouchEnabled,
					true,
					false,
					fullscreenMenus
				)
				local v = (currentViewport.X - measured.railWidth * measured.railScale) / 2
				local toastBottom = if v < 350 then measured.toastBottom else 18
				return if use(visible) then UDim2.new(1, -18, 1, -toastBottom) else UDim2.new(1, 0, 1, 124)
			end),
			26,
			1
		),
		Size = UDim2.fromOffset(320, 112),
		Visible = visible,
		ZIndex = 1110,
		Children = {
			LobbyPlayerInspectUI.Pattern(scope, { ZIndex = 1111, ImageTransparency = 0.6 }),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(16, 14),
				Size = UDim2.new(1, -32, 0, 34),
				BackgroundTransparency = 1,
				Text = text,
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 16,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 1112,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Accept",
				Text = "ACCEPT",
				Style = LobbyPlayerInspectUI.ActionStyles.Invite,
				Position = UDim2.fromOffset(16, 62),
				Size = UDim2.fromOffset(136, 34),
				Height = 34,
				Compact = true,
				HideChevron = true,
				Visible = scopeVisible,
				Disabled = disabled,
				ZIndex = 1112,
				OnClick = function()
					if options.OnAccept then
						options.OnAccept()
					end
				end,
			}),
			LobbyPlayerInspectUI.ActionButton(scope, {
				Name = "Decline",
				Text = "DECLINE",
				Style = LobbyPlayerInspectUI.CloseStyle,
				Position = UDim2.fromOffset(168, 62),
				Size = UDim2.fromOffset(136, 34),
				Height = 34,
				Compact = true,
				HideChevron = true,
				Visible = scopeVisible,
				Disabled = disabled,
				ZIndex = 1112,
				OnClick = function()
					if options.OnDecline then
						options.OnDecline()
					end
				end,
			}),
		},
	})
	LobbyTradeAlertController._notification = notification
end

function LobbyTradeAlertController.ShowRequest(p)
	if not done then
		return
	end
	text:set("Trade request from " .. tostring(p))
	scopeVisible:set(true)
	visible:set(true)
	if LobbyTradeAlertController._notification then
		LobbyTradeAlertController._notification:Play()
	end
end

function LobbyTradeAlertController.ShowWaiting(p)
	if not done then
		return
	end
	text:set("Waiting for " .. tostring(p) .. " to respond.")
	scopeVisible:set(false)
	visible:set(true)
end

function LobbyTradeAlertController.Hide()
	if visible then
		visible:set(false)
	end
end

return LobbyTradeAlertController