local ItemFraming = {}

ItemFraming.VISIBLE_TRANSPARENCY = 0.95

ItemFraming.FILL = 0.78

ItemFraming.MIN_GAP = 0.25
ItemFraming.GAP_FRACTION = 0.25
ItemFraming.Debug = false

local function volumeOf(instance): number -- 1 equivalent call inferred from this helper
	local size = instance.Size
	return math.max(size.X * size.Y * size.Z, 0.0001)
end

local function worldBox(instance)
	local cframe, halfSize = instance.CFrame, instance.Size / 2
	local rightVector = cframe.RightVector
	local upVector = cframe.UpVector
	local lookVector = cframe.LookVector
	local vector3 = Vector3.new(
		math.abs(rightVector.X) * halfSize.X + math.abs(upVector.X) * halfSize.Y + math.abs(lookVector.X) * halfSize.Z,
		math.abs(rightVector.Y) * halfSize.X + math.abs(upVector.Y) * halfSize.Y + math.abs(lookVector.Y) * halfSize.Z,
		math.abs(rightVector.Z) * halfSize.X + math.abs(upVector.Z) * halfSize.Y + math.abs(lookVector.Z) * halfSize.Z
	)

	local position = cframe.Position
	return position - vector3, position + vector3
end

local function weightedMedian(items, dict)
	local list = {}
	local sum = 0
	for k in items do
		list[#list + 1] = k
		sum += dict[k]
	end
	table.sort(list, function(a, b)
		return items[a] < items[b]
	end)
	local sum2 = 0
	for _, item in list do
		sum2 += dict[item]
		if sum2 >= sum / 2 then
			return items[item]
		end
	end
	return items[list[#list]]
end

local function boxGap(vector, vector_2, vector_3, vector_4): number -- 1 equivalent call inferred from this helper
	local clamped = math.max(vector.X - vector_4.X, vector_3.X - vector_2.X, 0)
	local clamped2 = math.max(vector.Y - vector_4.Y, vector_3.Y - vector_2.Y, 0)
	local clamped3 = math.max(vector.Z - vector_4.Z, vector_3.Z - vector_2.Z, 0)
	return math.max(clamped, clamped2, clamped3)
end

function ItemFraming.filterParts(parts)
	local result = {}
	local parts2 = {}
	for _, part in parts do
		local size = part.Size
		if part.Transparency >= ItemFraming.VISIBLE_TRANSPARENCY then
			result[#result + 1] = { part, "invisible" }
		elseif size.Magnitude <= 0.001 then
			result[#result + 1] = { part, "zero size" }
		else
			parts2[#parts2 + 1] = part
		end
	end
	if #parts2 == 0 then
		return parts, {}
	end

	local dict = {}
	local dict2 = {}
	local dict3 = {}
	local items = {}
	local items2 = {}
	local items3 = {}
	for k, part in parts2 do
		dict[k], dict2[k] = worldBox(part)
		dict3[k] = volumeOf(part) -- inferred equivalent call
		local position = part.CFrame.Position
		items[k], items2[k], items3[k] = position.X, position.Y, position.Z
	end
	local vector3 = Vector3.new(
		weightedMedian(items, dict3),
		weightedMedian(items2, dict3),
		weightedMedian(items3, dict3)
	)
	local distances = {}
	for k, part in parts2 do
		distances[k] = (part.CFrame.Position - vector3).Magnitude
	end
	local clamped = math.max(weightedMedian(distances, dict3) * 2, 0.001)

	local set = {}
	local v, v2
	for k in parts2 do
		if clamped >= distances[k] then
			set[k] = true
			v = if v then v:Min(dict[k]) else dict[k]
			v2 = if v2 then v2:Max(dict2[k]) else dict2[k]
		end
	end
	if not v then
		return parts2, result
	end
	local vector = v2 - v

	local max = math.max(ItemFraming.MIN_GAP, ItemFraming.GAP_FRACTION * math.max(vector.X, vector.Y, vector.Z))

	local changed = true
	while changed do
		changed = false
		for k in parts2 do
			if not set[k] and boxGap(dict[k], dict2[k], v, v2) <= max then -- inferred equivalent call
				set[k] = true
				v = v:Min(dict[k])
				v2 = v2:Max(dict2[k])
				changed = true
			end
		end
	end

	local parts3 = {}
	for k, part in parts2 do
		if set[k] then
			parts3[#parts3 + 1] = part
		else
			result[#result + 1] = { part, "outlier" }
		end
	end
	return parts3, result
end

function ItemFraming.collectParts(instance)
	local result = {}
	local parts = {}
	for _, part in instance:GetDescendants() do
		if part:IsA("BasePart") then
			parts[#parts + 1] = part
			result[#result + 1] = {
				Name = part.Name,
				CFrame = part.CFrame,
				Size = part.Size,
				Transparency = part.Transparency,
				Part = part,
			}
		end
	end
	return result, parts
end

function ItemFraming.getFramingParts(instance)
	local parts = ItemFraming.collectParts(instance)
	local filteredParts, v = ItemFraming.filterParts(parts)
	if ItemFraming.Debug then
		for _, v2 in v do
			if v2[2] == "outlier" then
				print(("[ItemFraming] %s: dropped outlier %s"):format(instance.Name, v2[1].Part:GetFullName()))
			end
		end
	end
	local parts2 = {}
	for _, filteredPart in filteredParts do
		parts2[#parts2 + 1] = filteredPart.Part
	end
	return parts2
end

ItemFraming.MAX_OCCLUDER_SHARE = 0.4

ItemFraming.MIN_USABLE_SHARE = 0.25

ItemFraming.COLUMN_GAIN = 1.5

ItemFraming.BAND_GAP = 4

local function area(data): number -- 4 equivalent calls inferred from this helper
	return math.max(data.X1 - data.X0, 0) * math.max(data.Y1 - data.Y0, 0)
end

local function clip(occluder, data)
	return {
		X0 = math.max(occluder.X0, data.X0),
		Y0 = math.max(occluder.Y0, data.Y0),
		X1 = math.min(occluder.X1, data.X1),
		Y1 = math.min(occluder.Y1, data.Y1),
	}
end

local function freeIntervals(p, p2, list)
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	local result = {}
	local v = p
	for _, item in list do
		if v < item[1] then
			result[#result + 1] = { v, item[1] }
		end
		v = math.max(v, item[2])
	end
	if v < p2 then
		result[#result + 1] = { v, p2 }
	end
	return result
end

function ItemFraming.usableRect(data, occluders, p: number?)
	local area2 = area(data) -- inferred equivalent call
	if area2 <= 0 then
		return data
	end
	local list = {}
	local list2 = {}
	for _, occluder in occluders do
		local data2 = clip(occluder, data)
		local ratio = area(data2) / area2 -- inferred equivalent call
		if ratio > 0 and ratio <= ItemFraming.MAX_OCCLUDER_SHARE then
			local BAND_GAP = ItemFraming.BAND_GAP
			list[#list + 1] = { data2.Y0 - BAND_GAP, data2.Y1 + BAND_GAP }
			list2[#list2 + 1] = { data2.X0 - BAND_GAP, data2.X1 + BAND_GAP }
		end
	end
	if #list == 0 then
		return data
	end

	local function score(data) -- 2 equivalent calls inferred from this helper
		if not p or p <= 0 then
			return area(data) -- inferred equivalent call
		end
		return math.min(data.X1 - data.X0, (data.Y1 - data.Y0) * p)
	end
	local product = ItemFraming.MIN_USABLE_SHARE * area2
	local function pick(items)
		local foundItem
		local result = 0
		for _, item in items do
			if area(item) >= product and result < score(item) then -- inferred equivalent call
				foundItem = item
				result = score(item) -- inferred equivalent call
			end
		end
		return foundItem, result
	end
	local items = {}
	local items2 = {}
	for _, v in freeIntervals(data.Y0, data.Y1, list) do
		items[#items + 1] = { X0 = data.X0, Y0 = v[1], X1 = data.X1, Y1 = v[2] }
	end
	for _, v in freeIntervals(data.X0, data.X1, list2) do
		items2[#items2 + 1] = { X0 = v[1], Y0 = data.Y0, X1 = v[2], Y1 = data.Y1 }
	end
	local v, v2 = pick(items)
	local foundItem, v3 = pick(items2)
	if foundItem and (not v or v3 >= v2 * ItemFraming.COLUMN_GAIN) then
		v = foundItem
	end
	if not v then
		return data
	end
	return v
end

function ItemFraming.fitTarget(data, data2, p: number?)
	p = p or ItemFraming.FILL
	local difference, difference2 = data.X1 - data.X0, data.Y1 - data.Y0
	if difference <= 0 or difference2 <= 0 then
		return { HalfX = p, HalfY = p, CenterX = 0, CenterY = 0 }
	end
	return {
		HalfX = (data2.X1 - data2.X0) / difference * p,
		HalfY = (data2.Y1 - data2.Y0) / difference2 * p,
		CenterX = ((data2.X0 + data2.X1) / 2 - data.X0) / difference * 2 - 1,
		CenterY = 1 - ((data2.Y0 + data2.Y1) / 2 - data.Y0) / difference2 * 2,
	}
end

local function rectOf(guiObject) -- 5 equivalent calls inferred from this helper
	local absolutePosition, absoluteSize = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	return {
		X0 = absolutePosition.X,
		Y0 = absolutePosition.Y,
		X1 = absolutePosition.X + absoluteSize.X,
		Y1 = absolutePosition.Y + absoluteSize.Y,
	}
end

local function textRect(descendant)
	local rect = rectOf(descendant) -- inferred equivalent call
	local textBounds = descendant.TextBounds
	local textXAlignment = descendant.TextXAlignment
	local textYAlignment = descendant.TextYAlignment
	local x0
	if textXAlignment == Enum.TextXAlignment.Left then
		x0 = rect.X0
	elseif textXAlignment == Enum.TextXAlignment.Right then
		x0 = rect.X1 - textBounds.X
	else
		x0 = (rect.X0 + rect.X1 - textBounds.X) / 2
	end
	local y0
	if textYAlignment == Enum.TextYAlignment.Top then
		y0 = rect.Y0
	elseif textYAlignment == Enum.TextYAlignment.Bottom then
		y0 = rect.Y1 - textBounds.Y
	else
		y0 = (rect.Y0 + rect.Y1 - textBounds.Y) / 2
	end
	return { X0 = x0, Y0 = y0, X1 = x0 + textBounds.X, Y1 = y0 + textBounds.Y }
end

local function isShown(descendant, p): boolean
	local guiObject = descendant
	while guiObject and guiObject ~= p do
		if guiObject:IsA("GuiObject") and not guiObject.Visible then
			return false
		end
		guiObject = guiObject.Parent
	end
	return true
end

local nameSet = { ImgLabel = true, loadLabel = true }

function ItemFraming.collectOccluders(ancestor)
	local parent = ancestor.Parent
	local occluders = {}
	if not parent or not parent:IsA("GuiBase2d") then
		return occluders
	end
	for _, descendant in parent:GetDescendants() do
		if
			not descendant:IsA("GuiObject")
			or descendant == ancestor
			or descendant:IsDescendantOf(ancestor)
			or nameSet[descendant.Name]
			or not isShown(descendant, parent)
		then
			continue
		end

		local occluder
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
			if descendant.BackgroundTransparency < 1 then
				occluder = rectOf(descendant) -- inferred equivalent call
			elseif descendant.Text ~= "" and descendant.TextTransparency < 1 then
				occluder = textRect(descendant)
			end
		elseif
			(descendant:IsA("ImageLabel") or descendant:IsA("ImageButton"))
			and descendant.Image ~= ""
			and descendant.ImageTransparency < 1
		then
			occluder = rectOf(descendant) -- inferred equivalent call
		elseif descendant.BackgroundTransparency < 1 and not descendant:IsA("ViewportFrame") then
			occluder = rectOf(descendant) -- inferred equivalent call
		end
		if occluder then
			occluders[#occluders + 1] = occluder
		end
	end
	return occluders
end

function ItemFraming.getFitTarget(p, p2: number?, p3: number?)
	local data = rectOf(p) -- inferred equivalent call
	local usableRect = ItemFraming.usableRect(data, ItemFraming.collectOccluders(p), p2)
	return ItemFraming.fitTarget(data, usableRect, p3)
end

return ItemFraming