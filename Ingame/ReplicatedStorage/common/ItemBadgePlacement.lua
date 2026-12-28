local ItemBadgePlacement = {}

ItemBadgePlacement.GAP = 4
ItemBadgePlacement.CORNER = 6
ItemBadgePlacement.REFERENCE_HEIGHT = 300
ItemBadgePlacement.TOUCH_FLOOR = 0.8
ItemBadgePlacement.POINTER_FLOOR = 0.55
ItemBadgePlacement.MIN_Z = 10

ItemBadgePlacement.BADGE_SIZE = 26
ItemBadgePlacement.BADGE_MIN = 12
ItemBadgePlacement.BADGE_MAX = 64

ItemBadgePlacement.NAME_LABELS = { "ItemName", "NameLabel", "Name" }

ItemBadgePlacement.OCCLUDERS = { "TimerDisplay", "Duplicates", "Mods", "Equipped", "SlotLabel" }

ItemBadgePlacement.BADGES = { "Animated", "Untradable" }
ItemBadgePlacement.LAYOUT_NAME = "BadgeRowLayout"
ItemBadgePlacement.SCALE_NAME = "BadgeRowScale"

local function intersects(p, item): boolean -- 1 equivalent call inferred from this helper
	return p.X0 < item.X1 and item.X0 < p.X1 and p.Y0 < item.Y1 and item.Y0 < p.Y1
end
ItemBadgePlacement.intersects = intersects

function ItemBadgePlacement.textRect(data, p: number, p2: number, kind: string, kind2: string)
	local x0
	if kind == "Left" then
		x0 = data.X0
	elseif kind == "Right" then
		x0 = data.X1 - p
	else
		x0 = (data.X0 + data.X1 - p) / 2
	end
	local y0
	if kind2 == "Top" then
		y0 = data.Y0
	elseif kind2 == "Bottom" then
		y0 = data.Y1 - p2
	else
		y0 = (data.Y0 + data.Y1 - p2) / 2
	end
	return { X0 = x0, Y0 = y0, X1 = x0 + p, Y1 = y0 + p2 }
end

function ItemBadgePlacement.findNameRect(_, data)
	if not data then
		return nil
	end
	local rect = data.Rect
	if data.TextBoundsX <= 0 or data.TextBoundsY <= 0 then
		return rect
	end
	local textRect = ItemBadgePlacement.textRect(rect, data.TextBoundsX, data.TextBoundsY, data.XAlign, data.YAlign)
	return {
		X0 = textRect.X0,
		Y0 = math.min(textRect.Y0, rect.Y0),
		X1 = textRect.X1,
		Y1 = math.max(textRect.Y1, rect.Y1),
	}
end

function ItemBadgePlacement.badgeOrigin(data, nameRect, items, value: number?, value2: number?)
	local gap = ItemBadgePlacement.GAP
	local corner = ItemBadgePlacement.CORNER
	local v, v2 = value or 0, value2 or 0
	local difference, difference2 = data.X1 - data.X0, data.Y1 - data.Y0
	local value3, value4 = corner, corner

	local min = 0
	if nameRect and (nameRect.Y0 + nameRect.Y1) / 2 < (data.Y0 + data.Y1) / 2 then
		value3 = math.max(nameRect.X0 - data.X0, 0)
		value4 = nameRect.Y1 - data.Y0 + gap
		min = value4
	end

	for _ = 1, 2 do
		local v3 = {
			X0 = data.X0 + value3,
			Y0 = data.Y0 + value4,
			X1 = data.X0 + value3 + v,
			Y1 = data.Y0 + value4 + v2,
		}
		local flag = false
		for _, item in items do
			if intersects(v3, item) then -- inferred equivalent call
				value4 = math.max(value4, item.Y1 - data.Y0 + gap)
				flag = true
			end
		end
		if not flag then
			break
		end
	end

	value3 = math.clamp(value3, 0, math.max(difference - v, 0))
	value4 = math.clamp(value4, min, math.max(difference2 - v2, min))
	return value3, value4
end

function ItemBadgePlacement.badgeScale(y: number, flag: boolean?): number
	local floor = if flag then ItemBadgePlacement.TOUCH_FLOOR else ItemBadgePlacement.POINTER_FLOOR
	return math.clamp(y / ItemBadgePlacement.REFERENCE_HEIGHT, floor, 1)
end

function ItemBadgePlacement.badgeZIndex(zIndex: number?, zIndex2: number?): number
	return math.max(zIndex or 0, zIndex2 or 0, ItemBadgePlacement.MIN_Z) + 1
end

local function rectOf(guiObject) -- 4 equivalent calls inferred from this helper
	local absolutePosition, absoluteSize = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	return {
		X0 = absolutePosition.X,
		Y0 = absolutePosition.Y,
		X1 = absolutePosition.X + absoluteSize.X,
		Y1 = absolutePosition.Y + absoluteSize.Y,
	}
end

local function isText(instance): boolean -- 3 equivalent calls inferred from this helper
	return instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox")
end

local function nameRecord(nameLabel) -- 1 equivalent call inferred from this helper
	return {
		Rect = rectOf(nameLabel), -- inferred equivalent call
		TextBoundsX = nameLabel.TextBounds.X,
		TextBoundsY = nameLabel.TextBounds.Y,
		XAlign = nameLabel.TextXAlignment.Name,
		YAlign = nameLabel.TextYAlignment.Name,
	}
end

function ItemBadgePlacement.findNameLabel(guiBase2d)
	for _, nameLabel in ItemBadgePlacement.NAME_LABELS do
		for _, child in guiBase2d:GetChildren() do
			if child.Name == nameLabel and isText(child) and child.Visible and child.Text ~= "" then -- inferred equivalent call
				return child
			end
		end
	end
	return nil
end

local function occluderRects(guiBase2d, guiObject)
	local result = {}
	for _, occluder in ItemBadgePlacement.OCCLUDERS do
		for _, guiObject2 in guiBase2d:GetChildren() do
			if
				guiObject2 ~= guiObject
				and guiObject2.Name == occluder
				and guiObject2:IsA("GuiObject")
				and guiObject2.Visible
			then
				if isText(guiObject2) and guiObject2.BackgroundTransparency >= 1 and guiObject2.Text ~= "" then -- inferred equivalent call
					result[#result + 1] = ItemBadgePlacement.textRect(
						rectOf(guiObject2), -- inferred equivalent call
						guiObject2.TextBounds.X,
						guiObject2.TextBounds.Y,
						guiObject2.TextXAlignment.Name,
						guiObject2.TextYAlignment.Name
					)
				else
					result[#result + 1] = rectOf(guiObject2) -- inferred equivalent call
				end
			end
		end
	end
	return result
end

function ItemBadgePlacement.isLoneBadge(isImageLabel: boolean, badgeChildren: boolean): boolean
	return isImageLabel and not badgeChildren
end

local function hasBadgeChildren(guiObject): boolean -- 1 equivalent call inferred from this helper
	for _, childName in ItemBadgePlacement.BADGES do
		if guiObject:FindFirstChild(childName) then
			return true
		end
	end
	return false
end

local function isLone(guiObject) -- 2 equivalent calls inferred from this helper
	return ItemBadgePlacement.isLoneBadge(
		guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton"),
		hasBadgeChildren(guiObject) -- inferred equivalent call
	)
end

function ItemBadgePlacement.badgeSize(
	scale: number,
	scale2: number,
	offset: number,
	offset2: number,
	aspectRatio: number?
)
	local BADGE_SIZE = ItemBadgePlacement.BADGE_SIZE
	local minOffset = math.min(offset, offset2)
	local maxOffset = math.max(offset, offset2)
	local flag = scale == 0
		and scale2 == 0
		and minOffset >= ItemBadgePlacement.BADGE_MIN
		and maxOffset <= ItemBadgePlacement.BADGE_MAX
		and maxOffset <= minOffset * 3
	if flag then
		return offset, offset2
	end
	local clampedAspectRatio = if aspectRatio and aspectRatio > 0 then math.clamp(aspectRatio, 1 / 3, 3) else 1
	return math.floor(BADGE_SIZE * clampedAspectRatio + 0.5), BADGE_SIZE
end

function ItemBadgePlacement.removesLayout(className: string): boolean
	return className ~= "UIListLayout"
end

local function visibleBadges(guiObject)
	if isLone(guiObject) then -- inferred equivalent call
		return if guiObject.Visible then { guiObject } else {}
	end
	local guiObjects = {}
	for _, childName in ItemBadgePlacement.BADGES do
		local guiObject2 = guiObject:FindFirstChild(childName)
		if guiObject2 and guiObject2:IsA("GuiObject") and guiObject2.Visible then
			guiObjects[#guiObjects + 1] = guiObject2
		end
	end
	return guiObjects
end

function ItemBadgePlacement.rowExtent(items, p: number)
	local sum, maxY = 0, 0
	for i, item in items do
		sum += item.X + (if i > 1 then p else 0)
		maxY = math.max(maxY, item.Y)
	end
	return sum, maxY
end

local function rowSize(guiObjects, p: number, scale: number)
	local items = {}
	for _, guiObject in guiObjects do
		local size = guiObject.Size
		if size.X.Scale == 0 and size.Y.Scale == 0 then
			items[#items + 1] = { X = size.X.Offset * scale, Y = size.Y.Offset * scale }
		else
			items[#items + 1] = guiObject.AbsoluteSize
		end
	end
	return ItemBadgePlacement.rowExtent(items, p)
end

local function badgesUseOffsetSize(items): boolean
	for _, item in items do
		if item.Size.X.Scale ~= 0 or item.Size.Y.Scale ~= 0 then
			return false
		end
	end
	return true
end

local function inheritedScale(guiBase2d)
	local v = 1
	local guiBase2d2 = guiBase2d
	while guiBase2d2 and guiBase2d2:IsA("GuiBase2d") do
		local uiScale = guiBase2d2:FindFirstChildOfClass("UIScale")
		if uiScale and uiScale.Scale > 0 then
			v *= uiScale.Scale
		end
		guiBase2d2 = guiBase2d2.Parent
	end
	return v
end

local function touchOnlyDevice() -- 1 equivalent call inferred from this helper
	local UserInputService = game:GetService("UserInputService")
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function ItemBadgePlacement.place(guiObject, guiBase2d, guiObject2, p)
	if not (guiObject and guiBase2d and guiObject.Parent and guiBase2d:IsA("GuiBase2d")) then
		return
	end
	local lone = isLone(guiObject) -- inferred equivalent call
	local nameLabel = ItemBadgePlacement.findNameLabel(guiBase2d)
	local offset = 0

	if not lone then
		for layoutOrder, childName in ItemBadgePlacement.BADGES do
			local guiObject3 = guiObject:FindFirstChild(childName)
			if guiObject3 and guiObject3:IsA("GuiObject") then
				if guiObject3.LayoutOrder ~= layoutOrder then
					guiObject3.LayoutOrder = layoutOrder
				end

				local size = guiObject3.Size
				local uiAspectRatioConstraint = guiObject3:FindFirstChildOfClass("UIAspectRatioConstraint")
				local xOffset, yOffset = ItemBadgePlacement.badgeSize(
					size.X.Scale,
					size.Y.Scale,
					size.X.Offset,
					size.Y.Offset,
					if uiAspectRatioConstraint then uiAspectRatioConstraint.AspectRatio else nil
				)
				local udim = UDim2.fromOffset(xOffset, yOffset)
				if size ~= udim then
					guiObject3.Size = udim
				end
				if guiObject3.AutomaticSize ~= Enum.AutomaticSize.None then
					guiObject3.AutomaticSize = Enum.AutomaticSize.None
				end
			end
		end

		for _, uiGridStyleLayout in guiObject:GetChildren() do
			if
				uiGridStyleLayout:IsA("UIGridStyleLayout")
				and ItemBadgePlacement.removesLayout(uiGridStyleLayout.ClassName)
			then
				uiGridStyleLayout:Destroy()
			end
		end

		local uiListLayout = guiObject:FindFirstChildWhichIsA("UIListLayout")
		if not uiListLayout then
			uiListLayout = Instance.new("UIListLayout")
			uiListLayout.Name = ItemBadgePlacement.LAYOUT_NAME
			uiListLayout.Padding = UDim.new(0, ItemBadgePlacement.GAP)
			uiListLayout.Parent = guiObject
		end
		if uiListLayout:IsA("UIListLayout") then
			uiListLayout.FillDirection = Enum.FillDirection.Horizontal
			uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			offset = uiListLayout.Padding.Offset
		end
		if guiObject:IsA("GuiObject") then
			guiObject.AutomaticSize = Enum.AutomaticSize.XY
			guiObject.ClipsDescendants = false

			if badgesUseOffsetSize(visibleBadges(guiObject)) and guiObject.Size ~= UDim2.fromOffset(0, 0) then
				guiObject.Size = UDim2.fromOffset(0, 0)
			end
		end
		local uiScale = guiObject:FindFirstChild(ItemBadgePlacement.SCALE_NAME)
		if not uiScale then
			uiScale = Instance.new("UIScale")
			uiScale.Name = ItemBadgePlacement.SCALE_NAME
			uiScale.Parent = guiObject
		end
		local v = if p and p.touchOnly ~= nil then p.touchOnly else touchOnlyDevice() -- inferred equivalent call
		local scale = ItemBadgePlacement.badgeScale(guiBase2d.AbsoluteSize.Y, v)
		if math.abs(uiScale.Scale - scale) > 0.001 then
			uiScale.Scale = scale
		end
	end

	local zIndex = ItemBadgePlacement.badgeZIndex(guiObject2 and guiObject2.ZIndex, nameLabel and nameLabel.ZIndex)
	if guiObject:IsA("GuiObject") and guiObject.ZIndex ~= zIndex then
		guiObject.ZIndex = zIndex
	end
	for _, guiObject3 in guiObject:GetDescendants() do
		if guiObject3:IsA("GuiObject") and guiObject3.ZIndex ~= zIndex then
			guiObject3.ZIndex = zIndex
		end
	end
	local data = rectOf(guiBase2d) -- inferred equivalent call
	local nameRect = ItemBadgePlacement.findNameRect(data, if nameLabel then nameRecord(nameLabel) else nil) -- inferred equivalent call
	local inheritedScale2 = inheritedScale(guiBase2d)
	local child = guiObject:FindFirstChild(ItemBadgePlacement.SCALE_NAME)
	local product = inheritedScale2 * (if child then child.Scale else 1)
	local value, value2 = rowSize(visibleBadges(guiObject), offset * product, product)
	local value3, value4 = ItemBadgePlacement.badgeOrigin(
		data,
		nameRect,
		occluderRects(guiBase2d, guiObject),
		value,
		value2
	)
	local udim = UDim2.fromOffset(
		math.floor(value3 / inheritedScale2 + 0.5),
		math.floor(value4 / inheritedScale2 + 0.5)
	)
	if guiObject:IsA("GuiObject") then
		if guiObject.AnchorPoint ~= Vector2.zero then
			guiObject.AnchorPoint = Vector2.zero
		end
		if guiObject.Position ~= udim then
			guiObject.Position = udim
		end
	end
end

local object = setmetatable({}, { __mode = "k" })

function ItemBadgePlacement.bind(guiObject, instance, guiObject2, callback)
	if object[guiObject] then
		object[guiObject]:Disconnect()
	end
	local connections = {}
	local debounce = false
	local functions = {}
	local function schedule()
		if debounce then
			return
		end
		debounce = true
		task.defer(function()
			debounce = false
			if object[guiObject] ~= functions or not guiObject.Parent or not instance.Parent then
				return
			end
			ItemBadgePlacement.place(guiObject, instance, guiObject2)
			if callback then
				callback()
			end
		end)
	end
	local function watch(instance, propertyName) -- 8 equivalent calls inferred from this helper
		connections[#connections + 1] = instance:GetPropertyChangedSignal(propertyName):Connect(schedule)
	end
	watch(instance, "AbsoluteSize") -- inferred equivalent call
	if guiObject:IsA("GuiObject") then
		watch(guiObject, "AbsoluteSize") -- inferred equivalent call
	end
	for _, childName in ItemBadgePlacement.BADGES do
		local guiObject3 = guiObject:FindFirstChild(childName)
		if guiObject3 and guiObject3:IsA("GuiObject") then
			watch(guiObject3, "Visible") -- inferred equivalent call
			watch(guiObject3, "AbsoluteSize") -- inferred equivalent call
		end
	end
	for _, guiObject3 in instance:GetChildren() do
		if table.find(ItemBadgePlacement.NAME_LABELS, guiObject3.Name) and isText(guiObject3) then -- inferred equivalent call
			watch(guiObject3, "TextBounds") -- inferred equivalent call
			watch(guiObject3, "Visible") -- inferred equivalent call
		elseif table.find(ItemBadgePlacement.OCCLUDERS, guiObject3.Name) and guiObject3:IsA("GuiObject") then
			watch(guiObject3, "Visible") -- inferred equivalent call
			watch(guiObject3, "AbsoluteSize") -- inferred equivalent call
		end
	end
	function functions:Disconnect()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		if object[guiObject] == functions then
			object[guiObject] = nil
		end
	end
	object[guiObject] = functions
	return functions
end

return ItemBadgePlacement