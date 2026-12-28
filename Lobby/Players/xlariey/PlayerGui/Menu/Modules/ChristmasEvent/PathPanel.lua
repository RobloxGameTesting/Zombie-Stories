local common = game:GetService("ReplicatedStorage").common
local UIKit = require(common.ZS_Framework.UI.UIKit)
local ItemData = require(common.ItemData)
local Parts = require(script.Parent.Parent.HalloweenEvent.Parts)
local View = require(script.Parent.View)
local PathView = require(script.Parent.PathView)
local PathTile = require(script.Parent.PathTile)
local Colors = require(script.Parent.Theme).Colors
local PathPanel = {}

local function label(
	scope,
	parent,
	name,
	text,
	xOffset,
	yOffset,
	xOffset2,
	yOffset2,
	maxTextSize,
	textColor,
	textWrapped
)
	local text2 = Parts.Text(scope, {
		Name = name,
		Text = text,
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(xOffset2, yOffset2),
		MaxTextSize = maxTextSize,
		TextColor3 = textColor or Colors.Snow,
		Outline = 1,
		TextWrapped = textWrapped,
	})
	text2.Parent = parent
	return text2
end

local function overview(scope, data, parent, xOffset, yOffset, owned)
	local value, max = PathView.Counts(data.Config.RewardPath, owned)
	local compact = data.Compact
	label(
		scope,
		parent,
		"Title",
		"REWARD PATH",
		0,
		0,
		xOffset,
		if compact then 16 else 23,
		if compact then 12 else 16,
		Colors.Gold
	)
	label(
		scope,
		parent,
		"Count",
		value .. " / " .. max,
		0,
		if compact then 16 else 30,
		xOffset,
		if compact then 26 else 54,
		if compact then 22 else 44
	)
	local yOffset2 = if compact then 45 else 94
	UIKit.ProgressBar({
		scope = scope,
		Position = UDim2.fromOffset(0, yOffset2),
		Size = UDim2.fromOffset(xOffset, if compact then 8 else 12),
		Value = value,
		Max = max,
		FillColor3 = Colors.Gold,
		CompleteColor3 = Colors.Ice,
	}).Parent = parent

	local yOffset3 = yOffset2 + (compact and 11 or 24)
	local yOffset4 = if compact then 25 else 46
	label(
		scope,
		parent,
		"Help",
		"Unlock any tile that touches one you already own. No skipping.",
		0,
		yOffset3,
		xOffset,
		yOffset4,
		if compact then 10 else 14,
		nil,
		true
	)
	label(
		scope,
		parent,
		"Routes",
		"Paths join up, so a missed reward can be reached from the other side.",
		0,
		yOffset3 + yOffset4,
		xOffset,
		yOffset4,
		if compact then 10 else 14,
		nil,
		true
	)
	local list = {
		{ compact and "NEXT" or "NEXT: touches a tile you own", Colors.Gold, Colors.Night },
		{ "UNLOCKED", Colors.Gold, Colors.TileOwned },
		{ "LOCKED", Colors.LinkLocked, Colors.TileLocked },
		{ "ZBUCKS TILE", Colors.ZStroke, Colors.Night, "Z$" },
		{ compact and "SNOW GATE" or "SNOW GATE: costs Snowflakes", Colors.Snow, Colors.Locked },
	}

	local yOffset5 = if compact then 17 else 27

	for i, item in list do
		local yOffset6 = yOffset - (#list - i + 1) * yOffset5
		local v = if compact then 12 else 18
		UIKit.Card({
			scope = scope,
			Name = "Swatch",
			Position = UDim2.fromOffset(1, yOffset6 + 2),
			Size = UDim2.fromOffset(v, v),
			StrokeColor3 = item[2],
			BackgroundColor3 = item[3],
			Children = {
				if item[4] then Parts.Text(scope, {
					Text = item[4],
					Size = UDim2.fromScale(1, 1),
					MaxTextSize = 9,
					TextColor3 = Colors.ZText,
				}) else nil,
			},
		}).Parent = parent

		label(scope, parent, "Legend", item[1], v + 8, yOffset6, xOffset - v - 8, yOffset5, if compact then 10 else 13)
	end
end

local function detail(scope, data, parent, width, yOffset, data2, data3, p: number)
	local compact, dims = data.Compact, data.Dims
	local height = if compact then 18 else 28
	local chip = Parts.Chip(scope, {
		Name = "Coordinate",
		Text = data3.Id,
		Height = height,
		PadX = if compact then 4 else 9,
		TextSize = if compact then 11 else 15,
		TextColor3 = Colors.Gold,
		StrokeColor3 = Colors.Gold,
	})
	chip.Parent = parent
	local xOffset = if compact then 40 else 55
	local text = label(
		scope,
		parent,
		"State",
		data2.State,
		width - xOffset,
		0,
		xOffset,
		height,
		if compact then 10 else 12,
		if data2.State == "NEXT" then Colors.Gold elseif data2.State == "OWNED" then Colors.ZText else Colors.Grey
	)
	text.TextXAlignment = Enum.TextXAlignment.Right
	local sum = height + (compact and 4 or 10)
	local side = if compact then (if data2.Challenges then 40 else 62) else 150
	local art

	if data3.Kind == "gate" then
		art = data.Helpers.GateTile(
			scope,
			data2.Status == "GATE OPEN" and "Open" or data2.Status and "Locked" or p > 0 and "Short" or "Affordable",
			{
				Side = side,
				Width = width,
				SlotLabels = data.SlotLabels,
			}
		)
		local v = if compact then 5 else 6
		PathTile.Art(scope, data, data3, data2.Reward, {
			Large = not compact,
			Position = UDim2.fromOffset(v, v),
			Size = UDim2.new(1, v * -2, 1, v * -2),
		}).Parent = art
		local v2 = if compact then 14 else 26
		local lockBadge = art.Glyph
		lockBadge.Name = "LockBadge"
		lockBadge.AnchorPoint = Vector2.zero
		lockBadge.Position = UDim2.fromOffset(v + 2, v + 2)
		lockBadge.Size = UDim2.fromOffset(v2, v2)
		lockBadge.ZIndex = 9
		lockBadge.Visible = data2.Status ~= "GATE OPEN"
	else
		art = PathTile.Art(scope, data, data3, data2.Reward, {})
	end
	art.Name = "Art"
	art.Size = UDim2.fromOffset(width - 6, side - 4)
	art.Position = UDim2.fromOffset(3, sum + 2)
	art.Parent = parent
	local v = sum + side + (compact and 2 or 8)
	local yOffset2 = if compact then 18 else 36
	label(scope, parent, "Title", string.upper(data2.Name), 0, v, width, yOffset2, if compact then 13 else 24)
	v += yOffset2
	local yOffset3 = if compact then 14 else 23
	label(scope, parent, "Base", data2.Reward.Base, 0, v, width, yOffset3, if compact then 10 else 14)
	local rarity = data2.Reward.Rarity
	label(
		scope,
		parent,
		"Rarity",
		if rarity then string.upper(rarity) else "",
		0,
		v + yOffset3,
		width / 2,
		yOffset3,
		if compact then 10 else 13,
		rarity and ItemData.RarityColors[rarity].Main
	)
	if data2.Reward.Tradeable then
		label(
			scope,
			parent,
			"Tradeable",
			"TRADEABLE",
			width / 2,
			v + yOffset3,
			width / 2,
			yOffset3,
			if compact then 9 else 12,
			Colors.ZText
		).TextXAlignment = Enum.TextXAlignment.Right
	end
	if data2.Status then
		local parent2 = UIKit.Card({
			scope = scope,
			Name = "StatusRow",
			Position = UDim2.fromOffset(0, yOffset - dims.ActionH),
			Size = UDim2.fromOffset(width, dims.ActionH),
			StrokeColor3 = if data2.Status == "LOCKED" then Colors.Locked else Colors.ZStroke,
		})
		parent2.Parent = parent
		scope:New("ImageLabel")({
			Name = "Glyph",
			Parent = parent2,
			Position = UDim2.new(0.5, -52, 0.5, -9),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Image = View.GateStyle(data2.Status == "LOCKED" and "Locked" or "Open").Image,
		})
		label(
			scope,
			parent2,
			"Status",
			data2.Status,
			width / 2 - 28,
			0,
			width / 2 + 28,
			dims.ActionH,
			if compact then 12 else 15
		)
		if data2.Hint then
			label(
				scope,
				parent,
				"Hint",
				data2.Hint,
				0,
				yOffset - dims.ActionH - yOffset3 - 4,
				width,
				yOffset3,
				if compact then 10 else 13,
				Colors.Grey
			)
		end
		return
	end

	local v2 = if compact then 4 else 8
	local yOffset4 = yOffset - dims.ActionH - (if data2.Challenges then dims.ActionH + v2 else 0)
	local priceTag = data.Helpers.PriceTag(
		scope,
		p > 0 and "Short" or data3.Currency == "ZBucks" and "ZBucks" or "Snowflake",
		if p > 0 then p else data3.Cost,
		{
			Name = "Unlock",
			Size = UDim2.fromOffset(width, dims.ActionH),
			Position = UDim2.fromOffset(0, yOffset4),
			SlotLabels = data.SlotLabels,
		}
	)
	priceTag.Parent = parent
	if p == 0 then
		priceTag.Label.Text = data2.Action .. "   " .. priceTag.Label.Text
	else
		local v3
		if data3.Currency == "Snowflakes" then
			v3 = data.Helpers.ImageSlot(scope, "SnowflakeIcon", {
				Position = UDim2.new(0, 8, 0.5, -8),
				Size = UDim2.fromOffset(16, 16),
				SlotLabels = data.SlotLabels,
				ZIndex = 7,
				Tint = Colors.Short,
			})
		else
			v3 = Parts.Text(scope, {
				Name = "Currency",
				Text = "Z$",
				Position = UDim2.fromOffset(6, 0),
				Size = UDim2.fromOffset(22, dims.ActionH),
				TextColor3 = Colors.Short,
				MaxTextSize = 13,
				ZIndex = 7,
			})
		end
		v3.Parent = priceTag
		priceTag.Label.Position = UDim2.fromOffset(20, 0)
		priceTag.Label.Size = UDim2.new(1, -20, 1, 0)
	end
	PathTile.Hit(scope, priceTag, "Press", function()
		data.Path.Press("Unlock")
	end)
	if data2.Challenges then
		UIKit.CategoryButton({
			scope = scope,
			Name = "Challenges",
			Position = UDim2.fromOffset(0, yOffset - dims.ActionH),
			Size = UDim2.fromOffset(width, dims.ActionH),
			Text = "GO TO CHALLENGES",
			TextMaxSize = if compact then 12 else 15,
			Selected = false,
			UnselectedStrokeColor3 = Colors.Gold,
			UnselectedStrokeThickness = 2,
			OnClick = function()
				data.Path.Press("Challenges")
			end,
		}).Parent = parent
	end
end

function PathPanel.Build(scope, data)
	local dims = data.Dims
	local xOffset = dims.PageW - dims.PathW - dims.Pad
	return data.Helpers.FrostedFrame(scope, {
		Name = "DetailPanel",
		Position = UDim2.fromOffset(dims.PathW + dims.Pad, 0),
		Size = UDim2.fromOffset(xOffset, dims.PageH),
		SlotLabels = data.SlotLabels,
		Children = {
			scope:Computed(function(use, scope)
				local xOffset2 = xOffset - 2 * dims.PanelPad
				local yOffset = dims.PageH - 2 * dims.PanelPad
				local panel, data2, v = data.Path.Panel(use)
				local frame = scope:New("Frame")({
					Name = panel and "Detail" or "Overview",
					Position = UDim2.fromOffset(dims.PanelPad, dims.PanelPad),
					Size = UDim2.fromOffset(xOffset2, yOffset),
					BackgroundTransparency = 1,
					ZIndex = 3,
				})
				if panel then
					detail(scope, data, frame, xOffset2, yOffset, panel, data2, v)
				else
					overview(scope, data, frame, xOffset2, yOffset, use(data.Path.Owned))
				end
				return frame
			end),
		},
	})
end
return PathPanel