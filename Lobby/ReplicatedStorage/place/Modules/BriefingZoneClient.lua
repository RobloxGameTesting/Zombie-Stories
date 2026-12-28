local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)
local StreamingRebuild = require(ReplicatedStorage.place.Modules:WaitForChild("StreamingRebuild"))

local net = ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

local BriefingZoneClient = {}
BriefingZoneClient.Initialized = false

local color = Color3.fromRGB(70, 255, 110)

local list = { Enum.KeyCode.E, Enum.KeyCode.ButtonX }
local high = Enum.ContextActionPriority.High.Value

local color2 = Color3.fromRGB(143, 231, 255)

local LocalPlayer = Players.LocalPlayer
local dict = {}
local connections = {}
local object = setmetatable({}, { __mode = "k" })
local fn
local lastMap

local currentBriefingZonePrompt
local currentScope
local v
local lastAcceptBound = false

local function isFriendOfHost(lobbyHostUserId: number) -- 1 equivalent call inferred from this helper
	if lobbyHostUserId == LocalPlayer.UserId then
		return true
	end
	local entry = dict[lobbyHostUserId]
	if entry ~= nil then
		return entry
	end

	dict[lobbyHostUserId] = false
	task.spawn(function()
		local success, result = pcall(function()
			return LocalPlayer:IsFriendsWith(lobbyHostUserId)
		end)
		dict[lobbyHostUserId] = success and result == true
		if success and result then
			BriefingZoneClient._paintAllDoors()
		end
	end)
	return nil
end

local function isDoorOpenToMe(instance): boolean
	local lobbyDoorState = instance:GetAttribute("LobbyDoorState")
	if lobbyDoorState == "Free" then
		return true
	end
	if lobbyDoorState ~= "Open" then
		return false
	end
	if instance:GetAttribute("LobbyFriendsOnly") ~= true then
		return true
	end
	local lobbyHostUserId = instance:GetAttribute("LobbyHostUserId")
	return typeof(lobbyHostUserId) == "number" and isFriendOfHost(lobbyHostUserId) == true -- inferred equivalent call
end
local function paintDoor(instance)
	local doorOpenToMe = isDoorOpenToMe(instance)
	for _, part in instance:GetDescendants() do
		if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
			local v = object[part]
			if not v then
				v = part.Color
				object[part] = v
			end
			part.Color = if doorOpenToMe then color else v
		end
	end
end

local function isLitDoor(model): boolean -- 2 equivalent calls inferred from this helper
	return model:IsA("Model") and model:GetAttribute("LobbyDoorState") ~= nil
end

local function rebuildDoors()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)

	local map = workspace:FindFirstChild("Map")
	if not map then
		return
	end
	for _, model in map:GetDescendants() do
		if model:IsA("Model") and model:GetAttribute("LobbyDoorId") ~= nil then
			table.insert(
				connections,
				model.AttributeChanged:Connect(function(attribute)
					if
						attribute == "LobbyDoorState"
						or attribute == "LobbyHostUserId"
						or attribute == "LobbyFriendsOnly"
					then
						paintDoor(model)
					end
				end)
			)

			if isLitDoor(model) then -- inferred equivalent call
				paintDoor(model)
			end
		end
	end
end

local function watchMap()
	local map = workspace:FindFirstChild("Map")
	if map == lastMap then
		return
	end
	if fn then
		fn()
		fn = nil
	end
	lastMap = map
	if map then
		fn = StreamingRebuild.watch(map, rebuildDoors, function(model)
			return model:IsA("Model") and model:GetAttribute("LobbyDoorId") ~= nil
		end)
	end
	rebuildDoors()
end

local function keyHintText(): string -- 1 equivalent call inferred from this helper
	local lastInputType = UserInputService:GetLastInputType()
	if string.find(lastInputType.Name, "Gamepad", 1, true) then
		return "X"
	end
	if lastInputType == Enum.UserInputType.Touch then
		return ""
	end
	return "E"
end

local function accept() -- 1 equivalent call inferred from this helper
	local v2 = v
	if not v2 or v2.locked then
		return
	end
	UIKit.UISounds.Click()
	net:FireServer("LobbyBriefingZoneAccept", v2.roomId)
end

local function setAcceptBound(acceptBound: boolean)
	if acceptBound == lastAcceptBound then
		return
	end
	lastAcceptBound = acceptBound
	if acceptBound then
		ContextActionService:BindActionAtPriority(
			"BriefingZoneAccept",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					accept() -- inferred equivalent call
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			high,
			table.unpack(list)
		)
	else
		ContextActionService:UnbindAction("BriefingZoneAccept")
	end
end

local function ensureGui() -- 1 equivalent call inferred from this helper
	if currentBriefingZonePrompt and currentBriefingZonePrompt.Parent then
		return currentBriefingZonePrompt
	end
	local briefingZonePrompt = Instance.new("ScreenGui")
	briefingZonePrompt.Name = "BriefingZonePrompt"
	briefingZonePrompt.ResetOnSpawn = false
	briefingZonePrompt.IgnoreGuiInset = true
	briefingZonePrompt.DisplayOrder = 20
	briefingZonePrompt.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	briefingZonePrompt.Parent = LocalPlayer:WaitForChild("PlayerGui")
	currentBriefingZonePrompt = briefingZonePrompt
	return briefingZonePrompt
end

local function pill(scope, text: string, color: Color3, layoutOrder: number)
	return scope:New("TextLabel")({
		Name = "Pill",
		LayoutOrder = layoutOrder,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0.15,
		Font = Theme.Fonts.Header,
		Text = text,
		TextSize = 17,
		TextColor3 = color,
		[Fusion.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			scope:New("UIPadding")({ PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = color,
				Transparency = 0.4,
				Thickness = 1,
			}),
		},
	})
end

local function buildModifierRow(scope, modifiers)
	local labels = {}
	for layoutOrder, name in modifiers do
		if layoutOrder > 8 then
			table.insert(
				labels,
				scope:New("TextLabel")({
					LayoutOrder = layoutOrder,
					Size = UDim2.fromOffset(34, 26),
					BackgroundTransparency = 1,
					Font = Theme.Fonts.Header,
					Text = "+" .. tostring(#modifiers - 8),
					TextSize = 18,
					TextColor3 = Theme.Menu.TextMuted,
				})
			)
			break
		end

		local modifierIcon = ModifierUtil.GetModifierIcon(name)
		if modifierIcon then
			table.insert(
				labels,
				scope:New("ImageLabel")({
					Name = name,
					LayoutOrder = layoutOrder,
					Size = UDim2.fromOffset(26, 26),
					BackgroundTransparency = 1,
					Image = modifierIcon,
					ScaleType = Enum.ScaleType.Fit,
				})
			)
		end
	end

	return scope:New("Frame")({
		Name = "Modifiers",
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Visible = #labels > 0,
		[Fusion.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			labels,
		},
	})
end

local function buildCard(scope, data, parent)
	local isCREATE = data.action == "CREATE"
	local flag = type(data.thumb) == "string" and data.thumb ~= ""
	local xOffset = if flag then 182 else 16
	local text = isCREATE and "CREATE LOBBY" or string.upper(data.story or "SELECT STORY")
	local text2 = isCREATE and "Pick a story once you're inside" or string.upper(data.chapter or "")

	local list = {}
	if data.difficulty then
		table.insert(list, pill(scope, string.upper(data.difficulty), data.difficultyColor or Theme.Menu.Text, 1))
	end
	if not isCREATE then
		table.insert(
			list,
			scope:New("TextLabel")({
				Name = "Count",
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				BackgroundTransparency = 1,
				Font = Theme.Fonts.Header,
				Text = string.format("%d / %d", data.count or 0, data.capacity or 0),
				TextSize = 19,
				TextColor3 = Theme.Menu.Text,
			})
		)
	end

	if data.friendsOnly then
		table.insert(list, pill(scope, "FRIENDS ONLY", color2, 3))
	end

	local v
	if data.locked then
		v = Theme.Menu.NavigationColors.Cancel
	else
		v = Theme.Menu.NavigationColors.Play
	end
	local text3 = data.locked and "" or keyHintText() -- inferred equivalent call
	local text4 = if data.locked then data.locked else isCREATE and "CREATE" or "JOIN"

	local textLabels = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
		scope:New("UIGradient")({ Color = v.Gradient, Rotation = 90 }),
		scope:New("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = v.Accent,
			Thickness = 1.5,
		}),
	}

	if text3 ~= "" then
		table.insert(
			textLabels,
			scope:New("TextLabel")({
				Name = "KeyHint",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 6, 0.5, 0),
				Size = UDim2.fromOffset(28, 28),
				BackgroundColor3 = Theme.Menu.PanelInset,
				Font = Theme.Fonts.Button,
				Text = text3,
				TextSize = 18,
				TextColor3 = Theme.Menu.Text,
				[Fusion.Children] = scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			})
		)
	end

	local imageLabels = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Radius.Medium) }),
		scope:New("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Theme.Menu.Border,
			Thickness = 2,
		}),
		scope:New("UIGradient")({ Color = Theme.Menu.Shade, Rotation = Theme.Menu.ShadeRotation }),
		scope:New("Frame")({
			Name = "Info",
			Position = UDim2.fromOffset(xOffset, 10),
			Size = UDim2.new(1, -xOffset - 12, 1, -64),
			BackgroundTransparency = 1,
			ZIndex = 2,
			[Fusion.Children] = {
				scope:New("UIListLayout")({
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 3),
				}),
				scope:New("TextLabel")({
					Name = "Title",
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					Font = Theme.Fonts.Title,
					Text = text,
					TextSize = 28,
					TextColor3 = Theme.Menu.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					[Fusion.Children] = scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1.5 }),
				}),
				scope:New("TextLabel")({
					Name = "Subtitle",
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Font = Theme.Fonts.Body,
					Text = text2,
					TextSize = 18,
					TextColor3 = Theme.Menu.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				scope:New("Frame")({
					Name = "Tags",
					LayoutOrder = 3,
					Size = UDim2.new(1, 0, 0, 22),
					BackgroundTransparency = 1,
					Visible = #list > 0,
					[Fusion.Children] = {
						scope:New("UIListLayout")({
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 8),
						}),
						list,
					},
				}),
				buildModifierRow(scope, data.modifiers or {}),
			},
		}),
		scope:New("TextButton")({
			Name = "Action",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -12, 1, -12),
			Size = UDim2.new(1, -xOffset - 12, 0, 40),
			BackgroundColor3 = v.Fill,
			AutoButtonColor = data.locked == nil,
			Font = Theme.Fonts.Button,
			Text = text4,
			TextSize = 22,
			TextColor3 = Theme.Menu.Text,
			ZIndex = 2,
			[Fusion.OnEvent("Activated")] = accept,
			[Fusion.Children] = textLabels,
		}),
	}

	if flag then
		table.insert(
			imageLabels,
			scope:New("ImageLabel")({
				Name = "Thumb",
				Size = UDim2.new(0, 168, 1, 0),
				BackgroundTransparency = 1,
				Image = data.thumb,
				ScaleType = Enum.ScaleType.Crop,
				[Fusion.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Radius.Medium) }),
					scope:New("UIGradient")({
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.7, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}),
				},
			})
		)
	end

	return scope:New("Frame")({
		Name = "Card",
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -150),
		Size = UDim2.fromOffset(460, 168),
		BackgroundColor3 = Theme.Menu.Panel,
		BackgroundTransparency = 0.08,
		[Fusion.Children] = imageLabels,
	})
end

local function clearCard() -- 1 equivalent call inferred from this helper
	if currentScope then
		currentScope:doCleanup()
		currentScope = nil
	end
end

local function showCard(data)
	local v2 = v
	v = data
	setAcceptBound(data ~= nil and data.locked == nil)
	clearCard() -- inferred equivalent call
	if not data then
		return
	end

	local scope = Fusion.scoped(Fusion)
	currentScope = scope
	local card = buildCard(scope, data, ensureGui()) -- inferred equivalent call

	if not v2 or v2.roomId ~= data.roomId then
		UIKit.UISounds.Purchase()
		local position = card.Position
		card.Position = position + UDim2.fromOffset(0, 24)
		TweenService:Create(
			card,
			TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = position }
		):Play()
	end
end

function BriefingZoneClient._paintAllDoors()
	local map = workspace:FindFirstChild("Map")
	if not map then
		return
	end
	for _, descendant in map:GetDescendants() do
		if isLitDoor(descendant) then -- inferred equivalent call
			paintDoor(descendant)
		end
	end
end

function BriefingZoneClient:Init()
	if self.Initialized then
		return
	end
	self.Initialized = true

	net.OnClientEvent:Connect(function(kind, p)
		if kind == "LobbyBriefingZone" then
			showCard(if type(p) == "table" then p else nil)
		end
	end)

	watchMap()
	workspace.ChildAdded:Connect(function(child)
		if child.Name == "Map" then
			task.defer(watchMap)
		end
	end)
end

return BriefingZoneClient