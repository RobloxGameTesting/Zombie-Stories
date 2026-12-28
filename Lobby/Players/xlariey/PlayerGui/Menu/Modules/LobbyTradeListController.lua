local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local OnChange = Fusion.OnChange
local peek = Fusion.peek
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Settings = require(ReplicatedStorage.common.Settings)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

local LobbyNet = require(script.Parent.LobbyNet)
local LobbyBlockList = require(script.Parent.LobbyBlockList)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)

local LobbyTradeListController = {}
local done = false
local scope
local fn
local options
local connections = {}
local vector2 = Vector2.new(660, 540)

local function thumbnail(player) -- 1 equivalent call inferred from this helper
	return "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId
		.. "&width=150&height=150&format=png"
end

local function connect(connection) -- 11 equivalent calls inferred from this helper
	table.insert(connections, connection)
end

local function disconnectAll() -- 1 equivalent call inferred from this helper
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end

local function legacyIcon(guiObject) -- 2 equivalent calls inferred from this helper
	if not guiObject then
		return ""
	end

	if (guiObject:IsA("ImageButton") or guiObject:IsA("ImageLabel")) and guiObject.Image ~= "" then
		return guiObject.Image
	end
	local imageLabel = guiObject:FindFirstChildWhichIsA("ImageLabel", true)
	return if imageLabel then imageLabel.Image else ""
end

function LobbyTradeListController.Init(options2)
	if done then
		return
	end
	done = true
	options = options2 or {}
end

function LobbyTradeListController.Open()
	if not done or scope then
		return
	end

	scope = Fusion.scoped(Fusion)
	connections = {}
	local scope2 = scope
	local viewport = fusion_utils.useViewport()
	local scale = scope2:Computed(function(use): number
		local currentViewport = use(viewport)
		if currentViewport.X <= 0 or currentViewport.Y <= 0 then
			return 1
		end
		return math.min(1, currentViewport.X / vector2.X, currentViewport.Y / vector2.Y)
	end)
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local state = scope2:Value("")
	local scope3
	local screenGui = scope2:New("ScreenGui")({
		Name = "FusionTradeList",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 90,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = playerGui,
	})
	local frame = scope2:New("Frame")({
		Name = "Reference",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 1,
		[scope2.Children] = {
			scope2:New("UIScale")({ Scale = scale }),
		},
	})
	local panel = LobbyPlayerInspectUI.Panel(scope2, {
		Name = "TradeListPanel",
		Parent = frame,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(620, 500),
		ZIndex = 20,
		Children = {
			LobbyPlayerInspectUI.Pattern(scope2, { ZIndex = 21, ImageTransparency = 0.55 }),
			scope2:New("TextLabel")({
				Name = "Title",
				Position = UDim2.fromOffset(20, 16),
				Size = UDim2.fromOffset(400, 32),
				BackgroundTransparency = 1,
				Text = "TRADE PLAYERS",
				Font = LobbyPlayerInspectUI.Fonts.Title,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 24,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 22,
			}),
			LobbyPlayerInspectUI.CloseButton(scope2, {
				Position = UDim2.new(1, -52, 0, 16),
				Size = UDim2.fromOffset(34, 34),
				ZIndex = 23,
				OnClick = function()
					if options.OnClose then
						options.OnClose()
					else
						LobbyTradeListController.Close()
					end
				end,
			}),
		},
	})
	local _textBox = scope2:New("TextBox")({
		Name = "Search",
		Parent = panel,
		Position = UDim2.fromOffset(20, 62),
		Size = UDim2.new(1, -40, 0, 38),
		BackgroundColor3 = LobbyPlayerInspectUI.Colors.CardDeep,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		PlaceholderText = "SEARCH NAME OR USERNAME",
		PlaceholderColor3 = LobbyPlayerInspectUI.Colors.Muted,
		Text = "",
		TextColor3 = LobbyPlayerInspectUI.Colors.Text,
		Font = LobbyPlayerInspectUI.Fonts.Body,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 22,
		[OnChange("Text")] = function(text)
			state:set(text:lower():sub(1, 20))
		end,
		[scope2.Children] = {
			scope2:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			scope2:New("UIStroke")({ Color = LobbyPlayerInspectUI.Colors.Border, Thickness = 1 }),
			scope2:New("UIPadding")({ PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
		},
	})
	local scrollList = UIKit.ScrollList({
		scope = scope2,
		Parent = panel,
		Position = UDim2.fromOffset(16, 112),
		Size = UDim2.new(1, -32, 1, -128),
		Padding = UDim.new(0, 8),
		ContentPadding = 4,
		Scale = scale,
		ZIndex = 22,
	})

	local function metadataFor(player): (boolean?, boolean?)
		local lobbyPlayerMeta = workspace:FindFirstChild("LobbyPlayerMeta")
		local child = lobbyPlayerMeta and lobbyPlayerMeta:FindFirstChild(player.Name)
		local canTrade = child and child:FindFirstChild("CanTrade")
		local inTrade = child and child:FindFirstChild("InTrade")
		return canTrade and canTrade.Value == true, inTrade and inTrade.Value == true
	end

	fn = function()
		if not scope then
			return
		end
		if scope3 then
			scope3:doCleanup()
		end
		scope3 = Fusion.scoped(Fusion)
		local currentState = peek(state)
		local layoutOrder = 0
		for _, player in ipairs(Players:GetPlayers()) do
			local flag = currentState == ""
				or player.Name:lower():sub(1, #currentState) == currentState
				or player.DisplayName:lower():sub(1, #currentState) == currentState

			if
				player ~= localPlayer
				and flag
				and not LobbyBlockList.isBlocked(player.UserId)
				and not LobbyBlockList.isRestricted(player.UserId)
			then
				layoutOrder += 1
				local success, result = metadataFor(player)
				local disabled = not success
				local text = result and "In a trade" or disabled and "Trades unavailable" or ""
				local flag2 = peek(Settings.MainMenu.TradeEnabled) == true
				local thumb = legacyIcon(options.LegacyTradeButton) -- inferred equivalent call
				local thumb2 = legacyIcon(options.LegacyInventoryButton) -- inferred equivalent call
				UIKit.Card({
					scope = scope3,
					Parent = scrollList,
					Name = player.Name,
					LayoutOrder = layoutOrder,
					Size = UDim2.new(1, -8, 0, 70),
					ZIndex = 22,
					Children = {
						UIKit.AvatarSlot({
							scope = scope3,
							Position = UDim2.fromOffset(10, 10),
							Size = UDim2.fromOffset(50, 50),
							Thumb = thumbnail(player), -- inferred equivalent call
							ZIndex = 23,
						}),
						scope3:New("TextLabel")({
							Name = "Username",
							Position = UDim2.fromOffset(70, 10),
							Size = UDim2.fromOffset(210, 22),
							BackgroundTransparency = 1,
							Text = "@" .. player.Name,
							TextTruncate = Enum.TextTruncate.AtEnd,
							Font = LobbyPlayerInspectUI.Fonts.Header,
							TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
							TextSize = 16,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = 23,
						}),
						scope3:New("TextLabel")({
							Name = "DisplayName",
							Position = UDim2.fromOffset(70, 32),
							Size = UDim2.fromOffset(210, 19),
							BackgroundTransparency = 1,
							Text = player.DisplayName,
							TextTruncate = Enum.TextTruncate.AtEnd,
							Font = LobbyPlayerInspectUI.Fonts.Body,
							TextColor3 = LobbyPlayerInspectUI.Colors.Text,
							TextSize = 14,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = 23,
						}),
						scope3:New("TextLabel")({
							Name = "Reason",
							Position = UDim2.fromOffset(70, 50),
							Size = UDim2.fromOffset(210, 15),
							BackgroundTransparency = 1,
							Text = text,
							Font = LobbyPlayerInspectUI.Fonts.Body,
							TextColor3 = LobbyPlayerInspectUI.Colors.Muted,
							TextSize = 11,
							TextXAlignment = Enum.TextXAlignment.Left,
							Visible = text ~= "",
							ZIndex = 23,
						}),
						LobbyPlayerInspectUI.ActionButton(scope3, {
							Name = "Trade",
							Text = thumb == "" and "⇄" or "",
							Style = LobbyPlayerInspectUI.ActionStyles.Trade,
							Position = UDim2.new(1, -90, 0.5, -18),
							Size = UDim2.fromOffset(36, 36),
							Height = 36,
							Compact = true,
							IconOnly = true,
							HideChevron = true,
							Visible = true,
							Thumb = thumb,
							Disabled = disabled or result or not flag2,
							ZIndex = 23,
							OnClick = function()
								if options.IsRequestActive and options.IsRequestActive() then
									return
								end
								LobbyNet.sendTradeRequest(player.Name)
							end,
						}),
						LobbyPlayerInspectUI.ActionButton(scope3, {
							Name = "Inventory",
							Text = thumb2 == "" and "▤" or "",
							Style = LobbyPlayerInspectUI.ActionStyles.Inventory,
							Position = UDim2.new(1, -48, 0.5, -18),
							Size = UDim2.fromOffset(36, 36),
							Height = 36,
							Compact = true,
							IconOnly = true,
							HideChevron = true,
							Thumb = thumb2,
							ZIndex = 23,
							OnClick = function()
								if
									options.IsRequestActive and options.IsRequestActive()
									or _G.MenuDebounce
									or options.IsShowInventoryDebounced and options.IsShowInventoryDebounced()
								then
									return
								end
								_G.MenuDebounce = true
								if options.FetchPlayerInventory then
									options.FetchPlayerInventory(player.Name)
								end
								_G.MenuDebounce = false
							end,
						}),
					},
				})
			end
		end
		if layoutOrder == 0 then
			scope3:New("TextLabel")({
				Parent = scrollList,
				Size = UDim2.new(1, -8, 0, 64),
				BackgroundTransparency = 1,
				Text = currentState == "" and "No other players available." or "No matching players.",
				Font = LobbyPlayerInspectUI.Fonts.Body,
				TextSize = 16,
				TextColor3 = LobbyPlayerInspectUI.Colors.Muted,
				ZIndex = 23,
			})
		end
	end

	connect(Players.PlayerAdded:Connect(fn)) -- inferred equivalent call
	connect(Players.PlayerRemoving:Connect(fn)) -- inferred equivalent call
	connect(Settings.SettingsChanged:Connect(function() -- inferred equivalent call
		fn()
	end))
	connect(workspace.ChildAdded:Connect(function(child) -- inferred equivalent call
		if child.Name == "LobbyPlayerMeta" then
			fn()
		end
	end))
	local lobbyPlayerMeta = workspace:FindFirstChild("LobbyPlayerMeta")
	if lobbyPlayerMeta then
		local function trackMetadataFolder(child)
			connect(child.ChildAdded:Connect(function(child) -- inferred equivalent call
				if child.Name == "CanTrade" or child.Name == "InTrade" then
					connect(child.Changed:Connect(fn)) -- inferred equivalent call
				end
				fn()
			end))
			connect(child.ChildRemoved:Connect(fn)) -- inferred equivalent call
			for _, child2 in ipairs(child:GetChildren()) do
				if child2.Name == "CanTrade" or child2.Name == "InTrade" then
					connect(child2.Changed:Connect(fn)) -- inferred equivalent call
				end
			end
		end
		connect(lobbyPlayerMeta.ChildAdded:Connect(function(child) -- inferred equivalent call
			trackMetadataFolder(child)
			fn()
		end))
		connect(lobbyPlayerMeta.ChildRemoved:Connect(fn)) -- inferred equivalent call
		for _, child in ipairs(lobbyPlayerMeta:GetChildren()) do
			trackMetadataFolder(child)
		end
	end
	connect(LobbyBlockList.Changed:Connect(fn)) -- inferred equivalent call
	scope2:Observer(state):onChange(fn)
	fn()
end

function LobbyTradeListController.Close()
	if not scope then
		return
	end

	local previousScope = scope
	scope = nil
	fn = nil
	disconnectAll() -- inferred equivalent call
	previousScope:doCleanup()
end

function LobbyTradeListController.IsOpen(): boolean
	return scope ~= nil
end

return LobbyTradeListController