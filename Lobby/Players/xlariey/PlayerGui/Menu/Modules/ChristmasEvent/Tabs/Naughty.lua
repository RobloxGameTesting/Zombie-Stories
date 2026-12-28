local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ItemData = require(ReplicatedStorage.common.ItemData)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local Package = script.Parent.Parent
local Parts = require(Package.Parent.HalloweenEvent.Parts)
local LobbyPromptModal = require(Package.Parent.LobbyPromptModal)
local RollView = require(Package.RollView)
local Colors = require(Package.Theme).Colors
local peek = Fusion.peek
local Naughty = {}

local config = {
	Desktop = {
		Heading = { X = 384, Y = 0, W = 560, H = 40, Text = 28 },
		Tile = { X = 384, Y = 48, W = 560, H = 380 },
		Luck = { X = 384, Y = 442, W = 560, H = 128 },
		Give = { X = 384, Y = 586, W = 560, H = 80, Text = 34 },
		Name = 32,
		Label = 18,
		Value = 48,
	},
	Phone = {
		Heading = { X = 400, Y = 0, W = 340, H = 24, Text = 17 },
		Tile = { X = 46, Y = 2, W = 340, H = 238 },
		Luck = { X = 400, Y = 34, W = 340, H = 120 },
		Give = { X = 400, Y = 180, W = 340, H = 60, Text = 22 },
		Name = 18,
		Label = 13,
		Value = 34,
	},
}
local dict = {
	Ready = "GIVE",
	None = "GIVE",
	Equipped = "UNEQUIP IT FIRST",
	Busy = "GIVING",
	Loading = "LOADING",
}

local function place(data): (UDim2, UDim2) -- 4 equivalent calls inferred from this helper
	return UDim2.fromOffset(data.X, data.Y), UDim2.fromOffset(data.W, data.H)
end

local function centred(scope, name, guiObject, text)
	local position, size = place(guiObject) -- inferred equivalent call
	return Parts.Text(scope, {
		Name = name,
		Position = position,
		Size = size,
		Text = text,
		Font = Theme.Menu.Fonts.Title,
		MaxTextSize = guiObject.Text,
		TextColor3 = Theme.Menu.Accent,
		TextXAlignment = Enum.TextXAlignment.Center,
		Outline = 1,
	})
end

local function tile(scope, data, p, wanted)
	local item = ItemData.List[wanted.ItemId]
	local stock = ItemData.RarityColors[item.Rarity] or ItemData.RarityColors.Stock
	local hoverTooltip = Parts.HoverTooltip(scope, data, wanted.ItemId)
	local position, size = place(p.Tile) -- inferred equivalent call
	local viewportFrame = scope:New("ViewportFrame")({
		Name = "WeaponViewmodel",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	Parts.ItemPreview(data.UI, wanted.ItemId, viewportFrame)
	return UIKit.Card({
		scope = scope,
		Name = "WantedSkin",
		Position = position,
		Size = size,
		BackgroundColor3 = stock.Back,
		StrokeColor3 = stock.Main,
		StrokeThickness = 3,
		ClipsDescendants = true,
		OnHoverChanged = hoverTooltip and function(p)
			if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
				hoverTooltip(p)
			end
		end,
		Children = {
			scope:New("Frame")({
				Name = "Preview",
				Position = UDim2.fromOffset(12, 12),
				Size = UDim2.new(1, -24, 1, -(p.Name + 32)),
				BackgroundTransparency = 1,
				ZIndex = 2,
				[scope.Children] = { viewportFrame },
			}),
			Parts.Text(scope, {
				Name = "ItemName",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 12, 1, -10),
				Size = UDim2.new(1, -24, 0, p.Name + 4),
				Text = string.upper(item.Name),
				TextXAlignment = Enum.TextXAlignment.Center,
				MaxTextSize = p.Name,
				TextColor3 = stock.Main,
				Outline = 2,
				ZIndex = 6,
			}),
		},
	})
end

local function luckPanel(scope, data, props, wanted)
	local rollControl = data.RollControl
	local computed = scope:Computed(function(use)
		return rollControl.Roll.Luck(use(rollControl.Effective))
	end)
	local scopeComputed = scope:Computed(function(use)
		return rollControl.Roll.Luck(use(rollControl.Effective) + wanted.Points) - use(computed)
	end)
	local position, size = place(props.Luck) -- inferred equivalent call
	local yOffset = if data.Compact then 6 else 10
	local yOffset2 = props.Label + 4
	local function text(name, xScale, xScale2, yOffset, yOffset3, text2, maxTextSize, textColor)
		return Parts.Text(scope, {
			Name = name,
			Position = UDim2.new(xScale, 8, 0, yOffset),
			Size = UDim2.new(xScale2, -16, 0, yOffset3),
			Text = text2,
			MaxTextSize = maxTextSize,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Center,
			Outline = if maxTextSize == props.Value then 2 else nil,
		})
	end
	local function luckText(computed) -- 2 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return RollView.LuckText(use(computed))
		end)
	end
	local yOffset3 = props.Luck.H - yOffset * 2 - yOffset2 * 2
	return Parts.Inset(scope, {
		Name = "Luck",
		Position = position,
		Size = size,
		StrokeColor3 = Colors.Ice,
		StrokeThickness = 1,
		Children = {
			text("NowLabel", 0, 0.5, yOffset, yOffset2, "YOUR LUCK", props.Label, Colors.Snow),
			text("Now", 0, 0.5, yOffset + yOffset2, yOffset3, luckText(computed), props.Value, Colors.Gold), -- inferred equivalent call
			text("GainLabel", 0.5, 0.5, yOffset, yOffset2, "THIS SKIN ADDS", props.Label, Colors.Snow),
			text("Gain", 0.5, 0.5, yOffset + yOffset2, yOffset3, luckText(scopeComputed), props.Value, Colors.ZText), -- inferred equivalent call
			text(
				"Meaning",
				0,
				1,
				props.Luck.H - yOffset - yOffset2,
				yOffset2,
				"Luck raises the odds of every outfit and skin",
				props.Label,
				Theme.Menu.TextMuted
			),
		},
	})
end

local function giveButton(scope, data, gui, wanted, state)
	local rollControl = data.RollControl
	local enabled = scope:Computed(function(use)
		return use(state).State == "Ready" and use(data.Loaded) and not use(data.Pending)
	end)
	local text = scope:Computed(function(use)
		return dict[use(rollControl.TurningIn) and "Busy" or use(state).State]
	end)
	local function press(): boolean
		if not peek(enabled) then
			return false
		end
		LobbyPromptModal.Show({
			Name = "NaughtyGivePrompt",
			Title = "GIVE SKIN",
			Text = RollView.GiveText(ItemData.List[wanted.ItemId].Name, peek(state)),
			LeftText = "GIVE",
			RightText = "KEEP IT",
			OnLeft = function()
				rollControl.TurnIn(wanted)
			end,
		})
		return true
	end
	if data.Debug then
		data.Debug.Register("Skin", "Wanted", {
			Press = press,
			Read = function()
				local currentState = peek(state)
				return {
					ItemId = wanted.ItemId,
					Owned = currentState.Owned,
					State = currentState.State,
					Button = peek(text),
					Enabled = peek(enabled),
					Luck = rollControl.Roll.Luck(peek(rollControl.Effective)),
				}
			end,
		})
	end
	local position, size = place(gui.Give) -- inferred equivalent call
	return UIKit.MenuAction({
		scope = scope,
		Name = "Give",
		Position = position,
		Size = size,
		TextSize = gui.Give.Text,
		Text = text,
		Style = scope:Computed(function(use)
			return use(enabled) and "Positive" or "Neutral"
		end),
		Enabled = enabled,
		OnClick = press,
	})
end

function Naughty.Build(scope, data)
	local rollControl = data.RollControl
	local v = if data.Compact then config.Phone else config.Desktop
	return scope:Computed(function(use, scope)
		if use(rollControl.Restricted) then
			return Parts.Text(scope, {
				Name = "Unavailable",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(0.8, 0, 0, if data.Compact then 60 else 90),
				Text = "The Naughty List isn't available on your account.\nYour rolls use the standard odds.",
				TextXAlignment = Enum.TextXAlignment.Center,
				MaxTextSize = if data.Compact then 15 else 24,
				TextColor3 = Theme.Menu.Text,
				Outline = 1,
			})
		end
		if not use(data.Loaded) then
			return centred(scope, "Loading", v.Tile, "LOADING")
		end
		local wanted = use(rollControl.Wanted)
		local state = scope:Computed(function(use)
			use(data.InventoryVersion)
			return RollView.Copy(data.Data, wanted.ItemId)
		end)
		return {
			centred(scope, "Heading", v.Heading, "SAINT NICK WANTS"),
			tile(scope, data, v, wanted),
			luckPanel(scope, data, v, wanted),
			giveButton(scope, data, v, wanted, state),
		}
	end)
end

return Naughty