local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local OnEvent = Fusion.OnEvent
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local AvatarProvider = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.AvatarProvider)
local CharacterPreview = require(ReplicatedStorage.common.ZS_Framework.UI.CharacterPreview)
local HolsterModel = require(ReplicatedStorage.place.Modules.HolsterModel)
local Config = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading.Config)
local PlayerRoles = require(ReplicatedStorage.common.ZS_Shared.Data.PlayerRoles)

local LobbyNet = require(script.Parent.LobbyNet)
local LobbyBlockList = require(script.Parent.LobbyBlockList)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)

local bySlot = {
	primary = "PRIMARY",
	secondary = "SECONDARY",
	melee = "MELEE",
	outfit = "OUTFIT",
}
local slots = { "primary", "secondary", "melee", "outfit" }
local names = { "Assault", "Medic", "Support", "Sniper" }
local vector2 = Vector2.new(186, 132)

local options
local scope
local done = false
local enabled
local visible
local value
local image
local kind
local value2
local value3
local value4
local state
local value5
local currentVector
local scopeState
local viewportFrame
local currentFrame
local v
local currentValue = 0
local v2 = false
local instance
local lobbyDeviceChangedConnection
local zSRoleIdChangedConnection
local states = {}
local touchEnabled = false
local computed

local LobbyPlayerProfileController = {}

local function disconnect(connection) -- 6 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function teardownViewport() -- 3 equivalent calls inferred from this helper
	if instance then
		instance:Destroy()
		instance = nil
	end
end

local function cleanupItemPreviews()
	for _, state in ipairs(states) do
		if type(state.stop) == "function" then
			pcall(state.stop)
		end
		local viewport = state.viewport
		if viewport and viewport.Parent then
			viewport.CurrentCamera = nil
			viewport:ClearAllChildren()
		end
		local tile = state.tile
		if tile and tile.Parent then
			for _, childName in ipairs({ "ImgLabel", "loadLabel", "InfoBar" }) do
				local guiObject = tile:FindFirstChild(childName)
				if guiObject then
					if guiObject:IsA("GuiObject") then
						guiObject.Visible = false
					end
					guiObject:Destroy()
				end
			end
		end
	end
	table.clear(states)
end

local function itemData(key) -- 11 equivalent calls inferred from this helper
	return key and options.Items and options.Items.List and options.Items.List[key] or nil
end

local function tooltipDescription(p) -- 2 equivalent calls inferred from this helper
	if not p then
		return ""
	end
	return (string.gsub(tostring(p.Description or ""), "%s*size%s*=%s*['\"]%d+['\"]", ""))
end

local function gearTooltipHeight(currentState): number
	local itemData2 = itemData(currentState) -- inferred equivalent call
	if not itemData2 then
		return vector2.Y
	end
	local text = string.gsub(tooltipDescription(itemData2), "<br%s*/?>", "\n") -- inferred equivalent call
	text = string.gsub(text, "<[^>]->", "")

	local textSize = TextService:GetTextSize(text, 9, LobbyPlayerInspectUI.Fonts.Body, Vector2.new(168, 10000))
	local clamped = math.max(31, math.ceil(textSize.Y) + 2)
	local y = vector2.Y + clamped - 31
	return math.min(y, LobbyPlayerInspectUI.ReferenceSize.Y - 16)
end

local updateWeaponTooltipPosition

local function showWeaponInfo(id) -- 4 equivalent calls inferred from this helper
	state:set(id)
	if currentVector then
		updateWeaponTooltipPosition(currentVector)
	end
end

function updateWeaponTooltipPosition(vector)
	currentVector = vector
	if not value5 or not currentFrame then
		return
	end
	local gearTooltipHeight2 = gearTooltipHeight(peek(state))
	local absoluteSize = currentFrame.AbsoluteSize
	local ratio = absoluteSize.X / LobbyPlayerInspectUI.ReferenceSize.X
	if ratio <= 0 then
		return
	end
	local vector2_2 = Vector2.new(vector.X, vector.Y)
	local vector_2 = (vector2_2 - currentFrame.AbsolutePosition) / ratio
	local value = vector_2.X + 14

	local y = vector_2.Y - gearTooltipHeight2 - 14
	local value6 = if y >= 8 then y else vector_2.Y + 14
	if value + vector2.X > LobbyPlayerInspectUI.ReferenceSize.X - 8 then
		value = vector_2.X - vector2.X - 14
	end
	if value6 + gearTooltipHeight2 > LobbyPlayerInspectUI.ReferenceSize.Y - 8 then
		value6 = y
	end
	value5:set(
		Vector2.new(
			math.clamp(value, 8, LobbyPlayerInspectUI.ReferenceSize.X - vector2.X - 8),
			math.clamp(value6, 8, LobbyPlayerInspectUI.ReferenceSize.Y - gearTooltipHeight2 - 8)
		)
	)
end

local function mountViewport(data)
	teardownViewport() -- inferred equivalent call
	if not viewportFrame or not data then
		return
	end

	local player = Players:GetPlayerByUserId(data.userId)
	local primary = data.equipped and data.equipped.primary
	local itemData2 = itemData(primary) -- inferred equivalent call
	instance = CharacterPreview.Mount({
		ViewportFrame = viewportFrame,
		UserId = data.userId,
		AppearanceSource = player and player.Character or nil,
		WeaponId = primary,
		WeaponName = itemData2 and itemData2.Name or nil,
		Animations = options.Resources and options.Resources:FindFirstChild("Animations"),
		WorldName = "ProfileWorld",
		FieldOfView = 35,
		CameraPadding = 1.04,
		FocusOffset = 0.08,
		InitialYaw = math.pi,
		DragSensitivity = 0.012,
		RemoveHolsters = { "HolsterPrimary" },
		HolsterWeapons = {
			HolsterSecondary = data.equipped and data.equipped.secondary,
			HolsterMelee = data.equipped and data.equipped.melee,
		},
		AttachHolster = HolsterModel.Install,
	})
end
local function receiveSquad(p)
	local userIdSet = {}
	for _, v in ipairs(p and p.members or {}) do
		userIdSet[v.userId] = true
	end
	value3:set(userIdSet)
end

local function updateDeviceConnection(data)
	disconnect(lobbyDeviceChangedConnection) -- inferred equivalent call
	disconnect(zSRoleIdChangedConnection) -- inferred equivalent call
	lobbyDeviceChangedConnection = nil
	zSRoleIdChangedConnection = nil
	local player = data and Players:GetPlayerByUserId(data.userId)
	kind:set(player and player:GetAttribute("LobbyDevice") or "Desktop")
	if player then
		lobbyDeviceChangedConnection = player:GetAttributeChangedSignal("LobbyDevice"):Connect(function()
			if v == data then
				kind:set(player:GetAttribute("LobbyDevice") or "Desktop")
			end
		end)
		local function updateRole()
			if v == data then
				local clone = table.clone(data)
				clone.roleId = player:GetAttribute("ZSRoleId")
				value:set(clone)
			end
		end
		zSRoleIdChangedConnection = player:GetAttributeChangedSignal("ZSRoleId"):Connect(updateRole)
	end
end

local function refreshFriendState(data)
	value2:set(nil)
	if not data or data.userId == LocalPlayer.UserId then
		value2:set(false)
		return
	end
	task.spawn(function()
		local success, result = pcall(function()
			return LocalPlayer:IsFriendsWith(data.userId)
		end)
		if v == data then
			value2:set(success and result == true)
		end
	end)
end

local function closeProfile()
	if not enabled or not peek(enabled) then
		return
	end
	enabled:set(false)
	visible:set(false)
	teardownViewport() -- inferred equivalent call
	cleanupItemPreviews()
	disconnect(lobbyDeviceChangedConnection) -- inferred equivalent call
	disconnect(zSRoleIdChangedConnection) -- inferred equivalent call
	lobbyDeviceChangedConnection = nil
	zSRoleIdChangedConnection = nil
	currentValue = 0
	v = nil
	value:set(nil)
	image:set("")
	value4:set({})
	state:set(nil)
	if v2 and options.SetMainMenuVisible then
		options.SetMainMenuVisible(true)
	end
	v2 = false
	if options.onVisibilityChanged then
		options.onVisibilityChanged(false)
	end
end

local function receiveProfile(data)
	if type(data) ~= "table" or data.userId ~= currentValue then
		return
	end
	if data.unavailable then
		visible:set(false)
		closeProfile()
		if options.ShowToast then
			options.ShowToast("That profile is unavailable.")
		end
		return
	end

	cleanupItemPreviews()
	v = data
	value:set(data)
	local list = {}
	for _, slot in ipairs(slots) do
		table.insert(list, {
			slot = slot,
			id = data.equipped and data.equipped[slot] or nil,
		})
	end
	value4:set(list)
	visible:set(false)
	showWeaponInfo(nil) -- inferred equivalent call
	updateDeviceConnection(data)
	refreshFriendState(data)
	mountViewport(data)
end

local function formatInteger(value)
	local rounded = math.floor(tonumber(value) or 0)
	local v = tostring(rounded)
	repeat
		local replaced, count = v:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		v = replaced
	until count == 0

	return v
end

local function profileIsSelf() -- 1 equivalent call inferred from this helper
	return scope:Computed(function(use)
		local result = use(value)
		return result and result.userId == LocalPlayer.UserId or false
	end)
end

local function mappedDeviceName(currentKind): string -- 1 equivalent call inferred from this helper
	if currentKind == "Phone" then
		return "MOBILE"
	elseif currentKind == "Tablet" then
		return "TABLET"
	elseif currentKind == "Console" then
		return "CONSOLE"
	end
	return "PC"
end

local function difficultyColor(value) -- 1 equivalent call inferred from this helper
	local text = string.lower(tostring(value or ""))
	if text == "nightmare" then
		return LobbyPlayerInspectUI.Colors.Purple
	elseif text == "hard" then
		return LobbyPlayerInspectUI.Colors.Red
	elseif text == "medium" then
		return LobbyPlayerInspectUI.Colors.Amber
	elseif text == "easy" then
		return LobbyPlayerInspectUI.Colors.Positive
	end
	return LobbyPlayerInspectUI.Colors.Muted
end

local function gearTile(scope, slot, id)
	local itemData2 = itemData(id) -- inferred equivalent call
	local rarityColors = options.Items and options.Items.RarityColors
	local stock = itemData2 and rarityColors and (rarityColors[itemData2.Rarity or "Stock"] or rarityColors.Stock)
	local color = stock and stock.Main or LobbyPlayerInspectUI.Colors.Border
	local backgroundColor = stock and stock.Back or LobbyPlayerInspectUI.Colors.Background
	local stockBackgroundColor = stock and stock.Dark or LobbyPlayerInspectUI.Colors.CardDeep
	local flag = itemData2 ~= nil
	local value = scope:Value(false)

	local textButton
	local scopeColor = scope:Computed(function(use): ColorSequence
		local color2 = backgroundColor:Lerp(color, if use(value) then 0.3 else 0.16)
		local color3 = stockBackgroundColor:Lerp(backgroundColor, if use(value) then 0.3 else 0.16)
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, color2),
			ColorSequenceKeypoint.new(1, color3),
		})
	end)

	textButton = scope:New("TextButton")({
		Name = if itemData2 then "Gear" .. slot else "Empty" .. slot,
		Size = UDim2.fromOffset(71, 71),
		LayoutOrder = table.find(slots, slot) or 0,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 8,
		[OnEvent("MouseEnter")] = function()
			value:set(true)
			if flag then
				updateWeaponTooltipPosition(UserInputService:GetMouseLocation())
				showWeaponInfo(id) -- inferred equivalent call
			end
		end,
		[OnEvent("MouseLeave")] = function()
			value:set(false)
			if flag and peek(state) == id then
				showWeaponInfo(nil) -- inferred equivalent call
			end
		end,
		[OnEvent("MouseMoved")] = function(x, y)
			if flag then
				updateWeaponTooltipPosition(Vector2.new(x, y))
			end
		end,
		[OnEvent("InputBegan")] = function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				updateWeaponTooltipPosition(input.Position)
			end
		end,
		[OnEvent("MouseButton1Down")] = function(x, y)
			updateWeaponTooltipPosition(Vector2.new(x, y))
			if textButton then
				LobbyPlayerInspectUI.Ripple(textButton, LobbyPlayerInspectUI.PointFromMouseEvent(x, y), color)
			end
		end,
		[OnEvent("Activated")] = function()
			if flag and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
				showWeaponInfo(if peek(state) ~= id then id else nil) -- inferred equivalent call
			end
		end,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			scope:New("UIGradient")({ Color = scopeColor, Rotation = 90 }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = color,
				Thickness = 2,
			}),
			scope:New("Frame")({
				Name = "PreviewInset",
				Position = UDim2.fromOffset(4, 4),
				Size = UDim2.fromOffset(63, 50),
				BackgroundColor3 = stockBackgroundColor,
				BackgroundTransparency = 0.18,
				BorderSizePixel = 0,
				ZIndex = 9,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 3) }),
				},
			}),
			if itemData2
				then scope:New("ViewportFrame")({
					Name = "ViewportFrame",
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.fromOffset(63, 50),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Active = false,
					Ambient = Color3.fromRGB(190, 198, 214),
					LightColor = Color3.fromRGB(255, 238, 210),
					LightDirection = Vector3.new(-1, -1, -1),
					ZIndex = 10,
				})
				else scope:New("TextLabel")({
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.fromOffset(63, 50),
					BackgroundTransparency = 1,
					Text = "EMPTY",
					Font = LobbyPlayerInspectUI.Fonts.Header,
					TextColor3 = LobbyPlayerInspectUI.Colors.Border,
					TextSize = 8,
					ZIndex = 10,
				}),
			scope:New("TextLabel")({
				Name = "NameLabel",
				Position = UDim2.fromOffset(4, 56),
				Size = UDim2.fromOffset(63, 11),
				BackgroundTransparency = 1,
				Text = itemData2 and (itemData2.Name or bySlot[slot]) or bySlot[slot],
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = if itemData2 then color else LobbyPlayerInspectUI.Colors.Muted,
				TextSize = 7,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 10,
				[scope.Children] = {
					scope:New("UIStroke")({
						Color = Color3.new(0, 0, 0),
						Thickness = 1,
						Transparency = 0.35,
					}),
				},
			}),
		},
	})

	if itemData2 then
		local viewportFrame = textButton:FindFirstChild("ViewportFrame")
		if viewportFrame and viewportFrame:IsA("ViewportFrame") then
			local state2 = { tile = textButton, viewport = viewportFrame }
			table.insert(states, state2)
			if options.setupItemPreview then
				task.defer(function()
					if textButton.Parent and viewportFrame.Parent then
						local _, _, stop = options.setupItemPreview(id, viewportFrame)
						if type(stop) == "function" then
							state2.stop = stop
						end
					end
				end)
			end
		end
	end

	return textButton
end

local function equippedItemLevel(p, currentState): number
	if not p or not currentState then
		return 0
	end
	for _, slot in ipairs(slots) do
		if p.equipped and p.equipped[slot] == currentState then
			return math.max(0, math.floor(tonumber(p.equippedLevels and p.equippedLevels[slot]) or 0))
		end
	end
	return 0
end

local function buildGearTooltip()
	local visible = scope:Computed(function(use)
		return use(state) ~= nil
	end)
	local computed = scope:Computed(function(use)
		local itemData2 = itemData(use(state)) -- inferred equivalent call
		local rarityColors = options.Items and options.Items.RarityColors
		local stock = itemData2 and rarityColors and (rarityColors[itemData2.Rarity or "Stock"] or rarityColors.Stock)
		return stock and stock.Main or LobbyPlayerInspectUI.Colors.Cyan
	end)
	local scopeComputed = scope:Computed(function(use)
		local itemData2 = itemData(use(state)) -- inferred equivalent call
		local rarityColors = options.Items and options.Items.RarityColors
		local stock = itemData2 and rarityColors and (rarityColors[itemData2.Rarity or "Stock"] or rarityColors.Stock)
		return stock and stock.Dark or LobbyPlayerInspectUI.Colors.Background
	end)
	local color = scope:Computed(function(use): ColorSequence
		local itemData2 = itemData(use(state)) -- inferred equivalent call
		local rarityColors = options.Items and options.Items.RarityColors
		local stock = itemData2 and rarityColors and (rarityColors[itemData2.Rarity or "Stock"] or rarityColors.Stock)
		local v = stock and stock.Back or LobbyPlayerInspectUI.Colors.Card
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, v:Lerp(use(computed), 0.12)),
			ColorSequenceKeypoint.new(1, use(scopeComputed)),
		})
	end)
	local computed2 = scope:Computed(function(use)
		return gearTooltipHeight(use(state))
	end)

	local computed3 = scope:Computed(function(use)
		return use(computed2) - vector2.Y
	end)
	local function belowDescription(xOffset, p) -- 4 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return UDim2.fromOffset(xOffset, p + use(computed3))
		end)
	end
	local frames = {}
	for i, name in ipairs(names) do
		local computed4 = scope:Computed(function(use): boolean
			local itemData2 = itemData(use(state)) -- inferred equivalent call
			return itemData2 ~= nil and itemData2.ClassAccess ~= nil and itemData2.ClassAccess[name] == true
		end)
		table.insert(
			frames,
			scope:New("Frame")({
				Name = name,
				Position = belowDescription(28 + (i - 1) * 34, 65), -- inferred equivalent call
				Size = UDim2.fromOffset(28, 28),
				BackgroundColor3 = scope:Computed(function(use)
					return if use(computed4) then Color3.fromRGB(245, 245, 245) else use(scopeComputed)
				end),
				BorderSizePixel = 0,
				ZIndex = 62,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 4) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = computed,
						Thickness = 1,
					}),
					scope:New("ImageLabel")({
						Position = UDim2.fromOffset(4, 4),
						Size = UDim2.fromOffset(20, 20),
						BackgroundTransparency = 1,
						Image = Config.ClassIcons[name],
						ImageColor3 = scope:Computed(function(use)
							return if use(computed4) then use(scopeComputed) else Color3.fromRGB(245, 245, 245)
						end),
						ZIndex = 63,
					}),
				},
			})
		)
	end

	return scope:New("Frame")({
		Name = "GearTooltip",
		Position = scope:Computed(function(use): UDim2
			local vector = use(value5)
			return UDim2.fromOffset(vector.X, vector.Y)
		end),
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(vector2.X, use(computed2))
		end),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Visible = visible,
		ZIndex = 60,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			scope:New("UIGradient")({ Color = color, Rotation = 90 }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = computed,
				Thickness = 1.5,
			}),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(9, 6),
				Size = UDim2.fromOffset(168, 17),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local itemData2 = itemData(use(state)) -- inferred equivalent call
					return itemData2 and tostring(itemData2.Name or "Gear") or "Gear"
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = computed,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 61,
			}),
			scope:New("TextLabel")({
				Position = UDim2.fromOffset(9, 27),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(168, 31 + use(computed3))
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return tooltipDescription(itemData(use(state))) -- inferred equivalent call
				end),
				Font = LobbyPlayerInspectUI.Fonts.Body,
				TextColor3 = LobbyPlayerInspectUI.Colors.Muted,
				TextSize = 9,
				RichText = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 61,
			}),
			frames,
			scope:New("Frame")({
				Position = belowDescription(9, 101), -- inferred equivalent call
				Size = UDim2.fromOffset(168, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Text,
				BackgroundTransparency = 0.76,
				BorderSizePixel = 0,
				ZIndex = 61,
			}),
			scope:New("TextLabel")({
				Position = belowDescription(9, 107), -- inferred equivalent call
				Size = UDim2.fromOffset(82, 16),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state)
					local itemData2 = itemData(currentState) -- inferred equivalent call
					if itemData2 and (itemData2.Slot == "Outfit" or itemData2.Rarity == "Outfit") then
						return ""
					end
					return "LEVEL " .. formatInteger(equippedItemLevel(use(value), currentState))
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 61,
			}),
			scope:New("TextLabel")({
				Position = belowDescription(95, 107), -- inferred equivalent call
				Size = UDim2.fromOffset(82, 16),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local itemData2 = itemData(use(state)) -- inferred equivalent call
					return itemData2 and tostring(itemData2.Rarity or "Stock") or ""
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = computed,
				TextSize = 9,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 61,
			}),
		},
	})
end

local function buildPreviewColumn()
	local viewportFrame2 = scope:New("ViewportFrame")({
		Name = "CharacterViewport",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(318, 226),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Ambient = Color3.fromRGB(180, 190, 210),
		LightColor = Color3.fromRGB(255, 238, 210),
		LightDirection = Vector3.new(-1, -1, -1),
		ZIndex = 4,
	})
	viewportFrame = viewportFrame2

	return LobbyPlayerInspectUI.Panel(scope, {
		Name = "PreviewColumn",
		Position = UDim2.fromOffset(16, 66),
		Size = UDim2.fromOffset(322, 330),
		ClipsDescendants = true,
		ZIndex = 3,
		Gradient = scope:Computed(function(use)
			return use(computed).PanelGradient
		end),
		StrokeColor3 = scope:Computed(function(use)
			return use(computed).Border
		end),
		Children = {
			LobbyPlayerInspectUI.Pattern(scope, {
				Position = UDim2.fromOffset(2, 2),
				Size = UDim2.fromOffset(318, 226),
				TileSize = 9,
				ImageTransparency = 0.18,
				ZIndex = 3,
			}),
			viewportFrame2,
			scope:New("Frame")({
				Name = "GearTray",
				Position = UDim2.fromOffset(0, 228),
				Size = UDim2.fromOffset(322, 102),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Background,
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				ZIndex = 6,
				[scope.Children] = {
					scope:New("UIGradient")({
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 37, 50)),
							ColorSequenceKeypoint.new(1, LobbyPlayerInspectUI.Colors.Background),
						}),
						Rotation = 90,
					}),
					scope:New("Frame")({
						Size = UDim2.new(1, 0, 0, 1),
						BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
						BackgroundTransparency = 0.3,
						BorderSizePixel = 0,
						ZIndex = 7,
					}),
					scope:New("TextLabel")({
						Position = UDim2.fromOffset(8, 5),
						Size = UDim2.fromOffset(120, 12),
						BackgroundTransparency = 1,
						Text = "EQUIPPED",
						Font = LobbyPlayerInspectUI.Fonts.Header,
						TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
						TextSize = 8,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 8,
					}),
					scope:New("Frame")({
						Name = "GearGrid",
						Position = UDim2.fromOffset(10, 23),
						Size = UDim2.fromOffset(302, 71),
						BackgroundTransparency = 1,
						ZIndex = 8,
						[scope.Children] = {
							scope:New("UIGridLayout")({
								CellSize = UDim2.fromOffset(71, 71),
								CellPadding = UDim2.fromOffset(6, 0),
								FillDirectionMaxCells = 4,
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							scope:ForValues(value4, function(_, scope, value)
								return gearTile(scope, value.slot, value.id)
							end),
						},
					}),
				},
			}),
		},
	})
end

local function statRow(text, text2, textColor, p, visible)
	return scope:New("Frame")({
		Name = text:gsub(" ", ""),
		Position = UDim2.fromOffset(12, 10 + (p - 1) * 35),
		Size = UDim2.fromOffset(210, 28),
		BackgroundTransparency = 1,
		Visible = visible,
		ZIndex = 6,
		[scope.Children] = {
			scope:New("TextLabel")({
				Size = UDim2.fromOffset(126, 28),
				BackgroundTransparency = 1,
				Text = text,
				Font = Enum.Font.GothamMedium,
				TextColor3 = LobbyPlayerInspectUI.Colors.Muted,
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			}),
			scope:New("TextLabel")({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.fromOffset(84, 28),
				BackgroundTransparency = 1,
				Text = text2,
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = textColor or LobbyPlayerInspectUI.Colors.Text,
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 7,
			}),
		},
	})
end

local function buildCareerColumn()
	local visible = scope:Computed(function(use): boolean
		local result = use(value)
		return result ~= nil and not (result.privacy and result.privacy.hideStats)
	end)
	local scopeVisible = scope:Computed(function(use)
		local result = use(value)
		return result ~= nil and result.privacy and result.privacy.hideStats == true or false
	end)
	local function statValue(callback) -- 6 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			local result = use(value)
			if not result then
				return "—"
			end
			return callback(result.stats or {}, result)
		end)
	end
	local text = statValue(function(p): string -- inferred equivalent call
		local bestDifficulty = tostring(p.bestDifficulty or "—")
		return if bestDifficulty == "—" then bestDifficulty else string.upper(bestDifficulty)
	end)

	return scope:New("Frame")({
		Name = "CareerColumn",
		Position = UDim2.fromOffset(352, 66),
		Size = UDim2.fromOffset(236, 330),
		BackgroundTransparency = 1,
		ZIndex = 3,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "CareerHeader",
				Size = UDim2.fromOffset(236, 24),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 4,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 5) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = scope:Computed(function(use)
							return use(computed).Border
						end),
						Thickness = 2,
					}),
					scope:New("UIGradient")({
						Color = scope:Computed(function(use)
							return use(computed).PanelGradient
						end),
						Rotation = 90,
					}),
					scope:New("TextLabel")({
						Position = UDim2.fromOffset(10, 0),
						Size = UDim2.new(1, -20, 1, 0),
						BackgroundTransparency = 1,
						Text = "CAREER",
						Font = LobbyPlayerInspectUI.Fonts.Header,
						TextColor3 = LobbyPlayerInspectUI.Colors.Amber,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 5,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "CareerBody",
				Position = UDim2.fromOffset(0, 32),
				Size = UDim2.fromOffset(236, 298),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 4,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = scope:Computed(function(use)
							return use(computed).Border
						end),
						Thickness = 2,
					}),
					scope:New("UIGradient")({
						Color = scope:Computed(function(use)
							return use(computed).PanelGradient
						end),
						Rotation = 90,
					}),
					statRow(
						"Zombies killed",
						statValue(function(p) -- inferred equivalent call
							return formatInteger(p.zk)
						end),
						LobbyPlayerInspectUI.Colors.Text,
						1,
						visible
					),
					statRow(
						"Stories cleared",
						statValue(function(p) -- inferred equivalent call
							return formatInteger(p.storiesCleared)
						end),
						LobbyPlayerInspectUI.Colors.Text,
						2,
						visible
					),
					statRow(
						"Headshot kills",
						statValue(function(p) -- inferred equivalent call
							return formatInteger(p.zhk)
						end),
						LobbyPlayerInspectUI.Colors.Text,
						3,
						visible
					),
					statRow(
						"Best difficulty",
						text,
						scope:Computed(function(use)
							return difficultyColor(use(text)) -- inferred equivalent call
						end),
						4,
						visible
					),
					statRow(
						"Hours played",
						statValue(function(p) -- inferred equivalent call
							return formatInteger(p.gt) .. " h"
						end),
						LobbyPlayerInspectUI.Colors.Text,
						5,
						visible
					),
					statRow(
						"Class level",
						statValue(function(_, p) -- inferred equivalent call
							if p.privacy and p.privacy.hideLevel then
								return "—"
							end
							return formatInteger(p.classLevel)
						end),
						LobbyPlayerInspectUI.Colors.Cyan,
						6,
						visible
					),
					scope:New("Frame")({
						Name = "PrivacyMessage",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(194, 78),
						BackgroundColor3 = LobbyPlayerInspectUI.Colors.Background,
						BackgroundTransparency = 0.42,
						BorderSizePixel = 0,
						Visible = scopeVisible,
						ZIndex = 7,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
							scope:New("UIStroke")({
								ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
								Color = LobbyPlayerInspectUI.Colors.Border,
								Thickness = 1,
							}),
							scope:New("TextLabel")({
								Position = UDim2.fromOffset(12, 11),
								Size = UDim2.new(1, -24, 0, 19),
								BackgroundTransparency = 1,
								Text = "CAREER STATS HIDDEN",
								Font = LobbyPlayerInspectUI.Fonts.Header,
								TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
								TextSize = 10,
								ZIndex = 8,
							}),
							scope:New("TextLabel")({
								Position = UDim2.fromOffset(12, 34),
								Size = UDim2.new(1, -24, 0, 32),
								BackgroundTransparency = 1,
								Text = "This player keeps their career statistics private.",
								Font = LobbyPlayerInspectUI.Fonts.Body,
								TextColor3 = LobbyPlayerInspectUI.Colors.Muted,
								TextSize = 9,
								TextWrapped = true,
								ZIndex = 8,
							}),
						},
					}),
				},
			}),
		},
	})
end

local function buildActionsColumn()
	local disabled = profileIsSelf() -- inferred equivalent call
	local visible = scope:Computed(function(use)
		return not use(disabled)
	end)
	local scopeDisabled = scope:Computed(function(use)
		local result = use(value)
		use(scopeState)
		return not result
			or use(disabled)
			or LobbyBlockList.isRestricted(result.userId)
			or result.privacy and result.privacy.tradeEnabled == false
	end)
	local computed = scope:Computed(function(use)
		local result = use(value)
		use(scopeState)
		return result ~= nil and LobbyBlockList.isRestricted(result.userId)
	end)
	local text = scope:Computed(function(use)
		local result = use(value)
		use(scopeState)
		return result and LobbyBlockList.isBlocked(result.userId) and "UNBLOCK" or "BLOCK"
	end)

	return scope:New("Frame")({
		Name = "ActionsColumn",
		Position = UDim2.fromOffset(602, 66),
		Size = UDim2.fromOffset(262, 330),
		BackgroundTransparency = 1,
		ZIndex = 3,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "Stack",
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(262, 299),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 7),
					}),
					LobbyPlayerInspectUI.ActionButton(scope, {
						Name = "Inventory",
						Text = "INVENTORY",
						Style = LobbyPlayerInspectUI.ActionStyles.Inventory,
						LayoutOrder = 1,
						Size = UDim2.fromOffset(262, 44),
						Disabled = scope:Computed(function(use)
							return use(computed)
						end),
						OnClick = function()
							local v3 = v
							if v3 and options.FetchPlayerInventory then
								local v4 = v2
								v2 = false

								task.defer(options.FetchPlayerInventory, v3.name, v4, closeProfile)
							end
						end,
					}),
					LobbyPlayerInspectUI.ActionButton(scope, {
						Name = "Trade",
						Text = "TRADE",
						Style = LobbyPlayerInspectUI.ActionStyles.Trade,
						LayoutOrder = 2,
						Size = UDim2.fromOffset(262, 44),
						Visible = visible,
						Disabled = scopeDisabled,
						OnClick = function()
							if v then
								LobbyNet.sendTradeRequest(v.name)
							end
						end,
					}),
					LobbyPlayerInspectUI.ActionButton(scope, {
						Name = "Invite",
						Text = "INVITE TO SQUAD",
						Style = LobbyPlayerInspectUI.ActionStyles.Invite,
						LayoutOrder = 3,
						Size = UDim2.fromOffset(262, 44),
						Visible = visible,
						Disabled = scope:Computed(function(use)
							return use(disabled) or use(computed)
						end),
						OnClick = function()
							if v then
								LobbyNet.squadInvite(v.userId)
							end
						end,
					}),
					LobbyPlayerInspectUI.ActionButton(scope, {
						Name = "Friend",
						Text = "ADD FRIEND",
						Style = LobbyPlayerInspectUI.ActionStyles.Friend,
						LayoutOrder = 4,
						Size = UDim2.fromOffset(262, 44),
						Visible = scope:Computed(function(use)
							return not use(disabled) and use(value2) == false
						end),
						Disabled = disabled,
						OnClick = function()
							local player = v and Players:GetPlayerByUserId(v.userId)
							if player then
								pcall(StarterGui.SetCore, StarterGui, "PromptSendFriendRequest", player)
							end
						end,
					}),
					LobbyPlayerInspectUI.ActionButton(scope, {
						Name = "Gift",
						Text = "SEND GIFT",
						Style = LobbyPlayerInspectUI.ActionStyles.Friend,
						LayoutOrder = 5,
						Size = UDim2.fromOffset(262, 44),
						Visible = if options.OpenGifting then visible else false,
						Disabled = scope:Computed(function(use)
							return use(disabled) or use(computed)
						end),
						OnClick = function()
							local v3 = v
							if not v3 or not options.OpenGifting then
								return
							end

							enabled:set(false)
							if options.onVisibilityChanged then
								options.onVisibilityChanged(false)
							end
							local done = false
							local function restoreProfile() -- 1 equivalent call inferred from this helper
								if done or currentValue ~= v3.userId then
									return
								end
								done = true
								enabled:set(true)
								if options.onVisibilityChanged then
									options.onVisibilityChanged(true)
								end
							end
							if not options.OpenGifting(v3.userId, restoreProfile) then
								restoreProfile() -- inferred equivalent call
							end
						end,
					}),
					LobbyPlayerInspectUI.ActionButton(scope, {
						Name = "Block",
						Text = text,
						Style = LobbyPlayerInspectUI.ActionStyles.Block,
						LayoutOrder = 6,
						Size = UDim2.fromOffset(262, 44),
						Visible = visible,
						Disabled = disabled,
						OnClick = function()
							local v3 = v
							local player = v3 and Players:GetPlayerByUserId(v3.userId)
							if not player or not v3 then
								return
							end
							if LobbyBlockList.isBlocked(v3.userId) then
								LobbyBlockList.promptUnblock(player)
							else
								LobbyBlockList.promptBlock(player)
							end
						end,
					}),
				},
			}),
		},
	})
end

local function buildHeader()
	local xOffset = if touchEnabled then 174 else 0

	local visible = scope:Computed(function(use): boolean
		local result = use(value)
		local result2 = use(value3)
		return result ~= nil and result.userId ~= LocalPlayer.UserId and result2[result.userId] == true
	end)
	local text = scope:Computed(function(use): string
		local result = use(value)
		return string.upper(tostring(result and result.class or "ASSAULT"))
	end)
	local scopeText = scope:Computed(function(use)
		local result = use(value)
		if not result then
			return "LVL —"
		end
		local v = result.privacy and result.privacy.hideLevel and "—" or formatInteger(result.classLevel)
		return "LVL " .. v
	end)
	local text2 = scope:Computed(function(use)
		return mappedDeviceName(use(kind)) -- inferred equivalent call
	end)
	local scopeComputed = scope:Computed(function(use): number
		local textSize = TextService:GetTextSize(use(text), 10, LobbyPlayerInspectUI.Fonts.Header, Vector2.new(120, 16))
		return math.clamp(math.ceil(textSize.X) + 34, 64, 112)
	end)
	local computed2 = scope:Computed(function(use): number
		local textSize = TextService:GetTextSize(
			use(scopeText),
			10,
			LobbyPlayerInspectUI.Fonts.Header,
			Vector2.new(90, 16)
		)
		return math.clamp(math.ceil(textSize.X) + 20, 52, 82)
	end)
	local computed3 = scope:Computed(function(use): number
		local textSize = TextService:GetTextSize(use(text2), 10, LobbyPlayerInspectUI.Fonts.Header, Vector2.new(90, 16))
		return math.clamp(math.ceil(textSize.X) + 38, 58, 90)
	end)
	local computed4 = scope:Computed(function(use)
		local result = use(value)
		if options.RoleBadges ~= true or not result then
			return nil
		end
		return PlayerRoles.ResolveDisplayIcon(result.roleId, result.verified, result.premium)
	end)
	local scopeVisible = scope:Computed(function(use)
		return use(computed4) ~= nil
	end)
	local computed5 = scope:Computed(function(use)
		return xOffset + 57 + (use(scopeVisible) and 20 or 0)
	end)
	local computed6 = scope:Computed(function(use): number
		local result = use(value)
		local displayName = string.upper(tostring(result and (result.displayName or result.name) or "PLAYER"))
		local text = "@" .. tostring(result and result.name or "")
		local textSize = TextService:GetTextSize(
			displayName,
			21,
			LobbyPlayerInspectUI.Fonts.Title,
			Vector2.new(230, 24)
		)
		local textServiceTextSize = TextService:GetTextSize(text, 10, Enum.Font.GothamMedium, Vector2.new(230, 14))
		local v = if use(visible) then 118 else 0

		local v3 = 816 - use(computed5) - use(scopeComputed) - use(computed2) - use(computed3) - v - 30

		local max = math.max(60, math.min(230, v3))
		return math.clamp(math.ceil(math.max(textSize.X, textServiceTextSize.X)) + 2, 60, max)
	end)
	local computed7 = scope:Computed(function(use)
		return use(computed5) + use(computed6) + 6
	end)
	local computed8 = scope:Computed(function(use)
		return use(computed7) + use(scopeComputed) + 6
	end)
	local computed9 = scope:Computed(function(use)
		return use(computed8) + use(computed2) + 6
	end)
	local computed10 = scope:Computed(function(use)
		return use(computed9) + use(computed3) + 6
	end)

	return scope:New("Frame")({
		Name = "ProfileHeader",
		Position = UDim2.fromOffset(16, 12),
		Size = UDim2.fromOffset(848, 46),
		BackgroundTransparency = 1,
		ZIndex = 20,
		[scope.Children] = {
			scope:New("ImageLabel")({
				Name = "Headshot",
				Position = UDim2.fromOffset(xOffset, 0),
				Size = UDim2.fromOffset(46, 46),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Background,
				BorderSizePixel = 0,
				Image = image,
				ZIndex = 21,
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
				Name = "ProfileRoleIcon",
				Position = UDim2.fromOffset(xOffset + 57, 5),
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Image = scope:Computed(function(use)
					local guiObject = use(computed4)
					return guiObject and guiObject.Image or ""
				end),
				ImageColor3 = scope:Computed(function(use)
					local result = use(computed4)
					if result and result.Tint == false then
						return Color3.new(1, 1, 1)
					end
					return result and result.Color or LobbyPlayerInspectUI.Colors.Muted
				end),
				Visible = scopeVisible,
				ZIndex = 22,
			}),
			scope:New("TextLabel")({
				Name = "DisplayName",
				Position = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed5), 2)
				end),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed6), 24)
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local result = use(value)
					return result and string.upper(tostring(result.displayName or result.name)) or "PLAYER"
				end),
				Font = LobbyPlayerInspectUI.Fonts.Title,
				TextColor3 = scope:Computed(function(use)
					return use(computed).Accent
				end),
				TextSize = 21,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 21,
			}),
			scope:New("TextLabel")({
				Name = "Username",
				Position = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed5), 29)
				end),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed6), 14)
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local result = use(value)
					return result and "@" .. tostring(result.name) or ""
				end),
				Font = Enum.Font.GothamMedium,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextSize = 10,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 21,
			}),
			scope:New("Frame")({
				Name = "ClassChip",
				Position = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed7), 11)
				end),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(use(scopeComputed), 24)
				end),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Amber,
				BackgroundTransparency = 0.8,
				BorderSizePixel = 0,
				ZIndex = 21,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = LobbyPlayerInspectUI.Colors.Amber,
						Thickness = 1,
					}),
					scope:New("ImageLabel")({
						Position = UDim2.fromOffset(8, 5),
						Size = UDim2.fromOffset(14, 14),
						BackgroundTransparency = 1,
						Image = scope:Computed(function(use)
							local result = use(value)
							return Config.ClassIcons[tostring(result and result.class or "Assault")]
								or Config.ClassIcons.Assault
						end),
						ImageColor3 = LobbyPlayerInspectUI.Colors.Amber,
						ZIndex = 22,
					}),
					scope:New("TextLabel")({
						Position = UDim2.fromOffset(26, 0),
						Size = UDim2.new(1, -34, 1, 0),
						BackgroundTransparency = 1,
						Text = text,
						Font = LobbyPlayerInspectUI.Fonts.Header,
						TextColor3 = LobbyPlayerInspectUI.Colors.Amber,
						TextSize = 10,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 22,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "LevelChip",
				Position = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed8), 11)
				end),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed2), 24)
				end),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Amber,
				BackgroundTransparency = 0.8,
				BorderSizePixel = 0,
				ZIndex = 21,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = LobbyPlayerInspectUI.Colors.Amber,
						Thickness = 1,
					}),
					scope:New("TextLabel")({
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = scopeText,
						Font = LobbyPlayerInspectUI.Fonts.Header,
						TextColor3 = LobbyPlayerInspectUI.Colors.Amber,
						TextSize = 10,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 22,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "DeviceChip",
				Position = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed9), 11)
				end),
				Size = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed3), 24)
				end),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.CardDeep,
				BorderSizePixel = 0,
				ZIndex = 21,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = LobbyPlayerInspectUI.Colors.Border,
						Thickness = 1,
					}),
					scope:New("Frame")({
						Name = "CenteredContent",
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 0),
						Size = scope:Computed(function(use): UDim2
							local textSize = TextService:GetTextSize(
								use(text2),
								10,
								LobbyPlayerInspectUI.Fonts.Header,
								Vector2.new(90, 16)
							)
							return UDim2.fromOffset(math.ceil(textSize.X) + 24, 24)
						end),
						BackgroundTransparency = 1,
						ZIndex = 22,
						[scope.Children] = {
							LobbyPlayerInspectUI.DeviceGlyph(scope, {
								Kind = kind,
								Color = LobbyPlayerInspectUI.Colors.Cyan,
								Position = UDim2.fromOffset(0, 3),
								Size = UDim2.fromOffset(20, 18),
								ZIndex = 22,
							}),
							scope:New("TextLabel")({
								Position = UDim2.fromOffset(24, 0),
								Size = UDim2.new(1, -24, 1, 0),
								BackgroundTransparency = 1,
								Text = text2,
								Font = LobbyPlayerInspectUI.Fonts.Header,
								TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
								TextSize = 10,
								TextTruncate = Enum.TextTruncate.AtEnd,
								TextXAlignment = Enum.TextXAlignment.Left,
								ZIndex = 22,
							}),
						},
					}),
				},
			}),
			scope:New("Frame")({
				Name = "SquadChip",
				Position = scope:Computed(function(use)
					return UDim2.fromOffset(use(computed10), 11)
				end),
				Size = UDim2.fromOffset(112, 24),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Positive,
				BackgroundTransparency = 0.86,
				BorderSizePixel = 0,
				Visible = visible,
				ZIndex = 21,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = LobbyPlayerInspectUI.Colors.Positive,
						Thickness = 1,
					}),
					scope:New("TextLabel")({
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "IN YOUR SQUAD",
						Font = LobbyPlayerInspectUI.Fonts.Header,
						TextColor3 = LobbyPlayerInspectUI.Colors.Positive,
						TextSize = 10,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 22,
					}),
				},
			}),
			LobbyPlayerInspectUI.CloseButton(scope, {
				Position = UDim2.fromOffset(816, 7),
				OnClick = closeProfile,
				ZIndex = 23,
			}),
		},
	})
end

local function buildProfileContent()
	return scope:New("Frame")({
		Name = "PlayerProfile",
		Size = UDim2.fromOffset(880, 412),
		BackgroundTransparency = 1,
		Active = true,
		Visible = scope:Computed(function(use)
			return use(value) ~= nil and not use(visible)
		end),
		ZIndex = 2,
		[scope.Children] = {
			buildHeader(),
			buildPreviewColumn(),
			buildCareerColumn(),
			buildActionsColumn(),
			buildGearTooltip(),
		},
	})
end

function LobbyPlayerProfileController.Init(options2)
	if done then
		return
	end
	done = true
	options = options2 or {}
	scope = Fusion.scoped(Fusion, fusion_utils)
	local viewport = fusion_utils.useViewport()
	local scale = LobbyPlayerInspectUI.ReferenceScale(scope, viewport)
	touchEnabled = UserInputService.TouchEnabled

	enabled = scope:Value(false)
	visible = scope:Value(false)
	value = scope:Value(nil)
	computed = scope:Computed(function(use)
		local result = use(value)
		local roleId = if options.RoleBadges == true and result then result.roleId else nil
		return LobbyPlayerInspectUI.ResolveRoleTheme(roleId)
	end)
	image = scope:Value("")
	kind = scope:Value("Desktop")
	value2 = scope:Value(nil)
	value3 = scope:Value({})
	value4 = scope:Value({})
	state = scope:Value(nil)
	value5 = scope:Value(Vector2.new(8, 8))
	scopeState = scope:Value(0)
	LobbyBlockList.Changed:Connect(function()
		scopeState:set(peek(scopeState) + 1)
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionPlayerProfile",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ClipToDeviceSafeArea = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		DisplayOrder = 1000,
		Enabled = enabled,
	})

	scope:New("Frame")({
		Name = "OpaqueBackground",
		Parent = screenGui,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = scope:Computed(function(use)
			return use(computed).Background
		end),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 1,
		[scope.Children] = {
			LobbyPlayerInspectUI.Pattern(scope, {
				ImageColor3 = scope:Computed(function(use)
					return use(computed).Pattern
				end),
				TileSize = 12,
				ImageTransparency = 0.65,
				ZIndex = 2,
			}),
		},
	})

	local frame = scope:New("Frame")({
		Name = "ReferenceBounds",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = scope:Computed(function(use): UDim2
			local currentScale = use(scale)
			return UDim2.fromOffset(
				LobbyPlayerInspectUI.ReferenceSize.X * currentScale,
				LobbyPlayerInspectUI.ReferenceSize.Y * currentScale
			)
		end),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 3,
	})

	local frame2 = scope:New("Frame")({
		Name = "ReferenceSurface",
		Parent = frame,
		Size = UDim2.fromOffset(LobbyPlayerInspectUI.ReferenceSize.X, LobbyPlayerInspectUI.ReferenceSize.Y),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 3,
		[scope.Children] = {
			scope:New("UIScale")({ Scale = scale }),
			buildProfileContent(),
			LobbyPlayerInspectUI.Panel(scope, {
				Name = "Loading",
				Position = UDim2.fromOffset(345, 182),
				Size = UDim2.fromOffset(190, 48),
				Visible = visible,
				ZIndex = 30,
				Children = {
					scope:New("Frame")({
						Position = UDim2.fromOffset(14, 17),
						Size = UDim2.fromOffset(14, 14),
						BackgroundColor3 = LobbyPlayerInspectUI.Colors.Amber,
						BorderSizePixel = 0,
						ZIndex = 32,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
						},
					}),
					scope:New("TextLabel")({
						Position = UDim2.fromOffset(38, 0),
						Size = UDim2.new(1, -50, 1, 0),
						BackgroundTransparency = 1,
						Text = "LOADING PROFILE…",
						Font = LobbyPlayerInspectUI.Fonts.Header,
						TextColor3 = LobbyPlayerInspectUI.Colors.Text,
						TextSize = 11,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 32,
					}),
				},
			}),
		},
	})
	currentFrame = frame2

	LobbyNet.onEvent("PlayerProfile", receiveProfile)
	LobbyNet.onEvent("SquadUpdate", receiveSquad)
end

function LobbyPlayerProfileController.Open(value6, p)
	if not done or typeof(value6) ~= "number" then
		return
	end
	teardownViewport() -- inferred equivalent call
	cleanupItemPreviews()
	disconnect(lobbyDeviceChangedConnection) -- inferred equivalent call
	disconnect(zSRoleIdChangedConnection) -- inferred equivalent call
	lobbyDeviceChangedConnection = nil
	zSRoleIdChangedConnection = nil
	currentValue = value6
	v = nil
	value:set(nil)
	image:set("")
	value4:set({})
	state:set(nil)
	value2:set(nil)
	visible:set(true)
	enabled:set(true)
	if p == nil then
		v2 = options.IsMainMenuVisible and options.IsMainMenuVisible() or false
	else
		v2 = p == true
	end
	if v2 and options.SetMainMenuVisible then
		options.SetMainMenuVisible(false)
	end
	if options.onVisibilityChanged then
		options.onVisibilityChanged(true)
	end
	task.spawn(function()
		local headshot = AvatarProvider.GetHeadshot(value6)
		if currentValue == value6 and enabled and peek(enabled) then
			image:set(headshot)
		end
	end)
	LobbyNet.requestPlayerProfile(value6)
end

function LobbyPlayerProfileController.Close()
	closeProfile()
end

function LobbyPlayerProfileController.IsOpen()
	return done and enabled and peek(enabled) == true
end

return LobbyPlayerProfileController