local Parts = require(script.Parent.Parent.HalloweenEvent.Parts)
local Theme = require(script.Parent.Theme)
local Colors, Gradients = Theme.Colors, Theme.Gradients
local Art = {}
local udim = UDim2.fromScale(1, 1)

local masks = { EventCardArt = true, GateTile = true }

local function shape(scope, name, position, size, backgroundColor, options)
	local options2 = options or {}
	return scope:New(options2.Mask and "CanvasGroup" or "Frame")({
		Name = name,
		Position = position,
		Size = size,
		AnchorPoint = options2.AnchorPoint or Vector2.zero,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = options2.Alpha or 0,
		GroupTransparency = if options2.Mask then options2.GroupTransparency else nil,
		BorderSizePixel = 0,
		Rotation = options2.Rotation or 0,
		ZIndex = options2.Z or 1,
		[scope.Children] = {
			Parts.Corner(scope, options2.Radius or 2),
			if options2.Gradient
				then scope:New("UIGradient")({ Color = options2.Gradient, Rotation = options2.Angle or 0 })
				else nil,
			options2.Children,
		},
	})
end

local function skyline(scope, height)
	local list = {}
	local function add(...)
		table.insert(list, shape(scope, ...))
	end

	add("Tower", UDim2.fromScale(0.58, 0.22), UDim2.fromScale(0.12, 0.78), Colors.Night)
	add("Spire", UDim2.fromScale(0.63, 0.08), UDim2.fromScale(0.016, 0.16), Colors.Frost)
	for i = 0, 3 do
		for j = 0, 3 do
			add(
				"Window",
				UDim2.fromScale(j * 0.026 + 0.595, i * 0.16 + 0.32),
				UDim2.fromScale(0.012, 0.05),
				Colors.Gold
			)
		end
	end
	for i = 0, 9 do
		local xScale = if i < 6 then i * 0.09 else (i - 6) * 0.08 + 0.74
		local v = i % 4 * 0.075 + 0.22
		for j = 0, 2 do
			local product = height * v * (1 - j * 0.19)
			add(
				"Fir",
				UDim2.fromScale(xScale, 0.95 - j * v * 0.6),
				UDim2.fromOffset(product, product),
				Colors.Evergreen,
				{ Rotation = 45, AnchorPoint = Vector2.new(0.5, 0.5) }
			)
			add(
				"Snow",
				UDim2.fromScale(xScale, 0.95 - j * v * 0.6),
				UDim2.fromOffset(product * 0.72, 2),
				Colors.Frost,
				{ Rotation = -45, AnchorPoint = Vector2.new(1, 1) }
			)
		end
	end
	for i = 1, 16 do
		local xScale = (i - 0.5) / 16
		local yScale = math.abs(math.sin(xScale * math.pi * 3)) * 0.11 + 0.04
		add("Garland", UDim2.fromScale(xScale - 0.03125, yScale), UDim2.new(0.0625, 1, 0, 2), Colors.Evergreen)
		add("Bauble", UDim2.fromScale(xScale, yScale), UDim2.fromOffset(5, 6), Colors.Bulbs[(i - 1) % 4 + 1], {
			Radius = 4,
		})
	end
	return list
end

local function concept(scope, data)
	local kinds = { data.Kind or "rifle", "3A4552", "7FD3FF", "E9EEF3" }
	local kind = kinds[1]
	local color = Color3.fromHex(kinds[2])
	local color2 = Color3.fromHex(kinds[3])
	local color3 = Color3.fromHex(kinds[4])
	local list = {}
	local function piece(p, p2, p3, p4, color, rotation, radius)
		table.insert(
			list,
			shape(
				scope,
				"Detail",
				UDim2.fromScale(p / 160, p2 / 100),
				UDim2.fromScale(p3 / 160, p4 / 100),
				color,
				{ Rotation = rotation, Radius = radius }
			)
		)
	end
	if kind == "charm" then
		piece(79, 4, 2, 24, color3)
		piece(74, 25, 12, 12, color2, 0, 8)
		piece(54, 36, 52, 52, color, 0, 40)
		piece(71, 53, 18, 18, color2, 45)
	elseif kind == "outfit" then
		piece(69, 6, 22, 22, color3, 0, 15)
		piece(58, 31, 44, 36, color)
		piece(48, 32, 10, 31, color, 20)
		piece(102, 32, 10, 31, color, -20)
		piece(54, 60, 52, 6, color2)
		piece(60, 66, 17, 29, color)
		piece(83, 66, 17, 29, color)
	elseif kind == "blade" or kind == "scythe" then
		local isScythe = kind == "scythe"
		piece(10, if isScythe then 53 else 47, if isScythe then 124 else 38, 8, color2, if isScythe then -25 else 0)
		piece(48, if isScythe then 15 else 38, if isScythe then 79 else 101, 12, color, if isScythe then 8 else -8)
		piece(48, if isScythe then 19 else 48, 65, 3, color3, if isScythe then 8 else -8)
	else
		local isSmg = kind == "smg"
		piece(10, 44, 32, 15, color2, -14)
		piece(38, 37, if isSmg then 61 else 72, 18, color)
		piece(99, 41, if isSmg then 30 else 52, 6, color)
		piece(45, 53, 10, 20, color, 12)
		if kind == "shotgun" then
			piece(88, 48, 39, 9, color2)
		else
			piece(69, 53, if isSmg then 20 else 12, 22, color2, -10, if isSmg then 10 else 2)
		end
		piece(40, 43, 54, 3, color3)
	end
	return scope:New("Frame")({
		Name = "Silhouette",
		BackgroundTransparency = 1,
		Size = udim,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		[scope.Children] = { scope:New("UIAspectRatioConstraint")({ AspectRatio = 1.6 }), list },
	})
end

local function placeholder(scope, christmasSlot, data)
	local width, height = data.Width or 120, data.Height or 60
	local children = {}
	local function add(...)
		table.insert(children, shape(scope, ...))
	end
	local gradient, v
	if christmasSlot == "GateTile" then
		local isLocked = data.GateState == "Locked" or data.GateState == "Open"
		v = if isLocked then Colors.Night else Colors.Frost

		for i = -height, width + height, 14 do
			add(
				"Stripe",
				UDim2.fromOffset(i, -height),
				UDim2.fromOffset(7, height * 3),
				if isLocked then Colors.Locked else Colors.Ice,
				{ Rotation = 35, Alpha = 0.55 }
			)
		end
	elseif christmasSlot == "SnowflakeIcon" then
		table.insert(
			children,
			Parts.Text(scope, {
				Text = "❄",
				Size = udim,
				TextColor3 = data.Tint or Colors.Ice,
				MaxTextSize = math.max(height, 12),
				TextXAlignment = Enum.TextXAlignment.Center,
				Outline = 1,
			})
		)
	elseif christmasSlot == "StarTile" then
		gradient = ColorSequence.new(Colors.Gold, Colors.Wine)
		for _, v2 in { 0.92, 0.75, 0.58 } do
			add(
				"Halo",
				UDim2.fromScale(0.5, 0.5),
				UDim2.fromScale(v2, v2),
				Colors.Gold,
				{ Radius = height, Alpha = 0.86, AnchorPoint = Vector2.new(0.5, 0.5) }
			)
		end
		table.insert(
			children,
			Parts.Text(scope, {
				Text = "✦",
				Size = udim,
				MaxTextSize = height,
				TextColor3 = Colors.Gold,
				TextXAlignment = Enum.TextXAlignment.Center,
				Outline = 1,
			})
		)
	elseif christmasSlot:match("^ShopTileArt_") then
		if data.RarityColors then
			gradient = ColorSequence.new(data.RarityColors.Back, data.RarityColors.Dark)
		elseif not data.Viewport then
			gradient = Gradients.Shop
		end

		if data.Viewport then
			table.insert(children, data.Viewport)
		else
			table.insert(children, concept(scope, data))
		end
	elseif christmasSlot == "EventCardArt" then
		gradient = Gradients.Banner
		children = skyline(scope, height)
	elseif christmasSlot:match("^Branch_") then
		gradient = Gradients[christmasSlot]
	else
		return scope:New("Frame")({ Name = "Placeholder", Size = udim, BackgroundTransparency = 1 })
	end
	local state = {
		Mask = masks[christmasSlot],
		GroupTransparency = data.Transparency,
		Alpha = if v or gradient then 0 else 1,
		Children = children,
	}
	if masks[christmasSlot] and gradient then
		state.Alpha = 1
		table.insert(
			children,
			1,
			shape(scope, "Fill", UDim2.fromOffset(0, 0), udim, Colors.Snow, { Gradient = gradient, Angle = 35, Z = 0 })
		)
	elseif gradient then
		state.Gradient = gradient
		state.Angle = if christmasSlot:match("^Branch_") then 0 else 35
	end
	local placeholder2 = shape(scope, "Placeholder", UDim2.fromOffset(0, 0), udim, v or Colors.Snow, state)
	if christmasSlot:match("^Branch_") then
		placeholder2.UIGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.54),
			NumberSequenceKeypoint.new(0.55, 0.86),
			NumberSequenceKeypoint.new(1, 0.7),
		})
	end
	placeholder2.ClipsDescendants = true
	return placeholder2
end

function Art.ImageSlot(scope, christmasSlot, options)
	local options2 = options or {}
	local image = Theme.Image(christmasSlot)
	local v
	if image then
		v = scope:New("ImageLabel")({
			Name = "Image",
			Size = udim,
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = options2.Tint or Colors.Snow,
			ImageTransparency =
				if christmasSlot == "StringLights" then options2.Twinkle or 0 else options2.Transparency or 0,
			ScaleType = if christmasSlot == "StringLights" or christmasSlot == "SectionDivider"
				then Enum.ScaleType.Tile
				elseif christmasSlot == "FrameFrost" then Enum.ScaleType.Slice
				elseif christmasSlot == "EventCardArt" then Enum.ScaleType.Fit
				else Enum.ScaleType.Stretch,
			TileSize = UDim2.fromOffset(
				if christmasSlot == "SectionDivider" then 12 else 4 * (options2.Pitch or 22),
				options2.Height or 14
			),

			SliceCenter = if christmasSlot == "FrameFrost" then Rect.new(12, 12, 1344, 744) else nil,
		})
	elseif not options2.Empty then
		v = placeholder(scope, christmasSlot, options2)
	end
	local chip = Parts.Chip(scope, {
		Name = "SlotTag",
		Text = "SLOT ChristmasUI.Images." .. christmasSlot,
		Height = 14,
		TextSize = 10,
		PadX = 3,
		Position = options2.TagPosition or UDim2.fromOffset(2, 1),
		BackgroundColor3 = Colors.Slot,
		TextColor3 = Colors.SlotText,
		Visible = options2.SlotLabels or false,
		ZIndex = 30,
	})
	local frame = scope:New("Frame")({
		Name = options2.Name or christmasSlot,
		Size = options2.Size or udim,
		Position = options2.Position or UDim2.fromOffset(0, 0),
		AnchorPoint = options2.AnchorPoint or Vector2.zero,
		LayoutOrder = options2.LayoutOrder or 0,
		BackgroundTransparency = 1,
		Visible = options2.Visible == nil or options2.Visible,
		ZIndex = options2.ZIndex or 1,
		[scope.Children] = { v, chip },
	})
	frame:SetAttribute("ChristmasSlot", christmasSlot)
	frame:SetAttribute("Filled", image ~= nil)
	return frame
end

function Art.Snowflake(scope, options)
	return Art.ImageSlot(scope, "SnowflakeIcon", options)
end

return Art