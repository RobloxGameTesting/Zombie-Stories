local FeedLayout = {}

FeedLayout.PC_MIN_HEIGHT = 600
FeedLayout.MIN_WIDTH = 160
FeedLayout.AVOID_MARGIN = 8

FeedLayout.ANNOUNCE_MARGIN = 8

local v = {
	width = 760,
	topScale = 0.2963,
	slots = 4,
	slotHeight = 28,
	gap = 4,
	textSize = 24,
	wrapTextSize = 22,
	strokeThickness = 2.5,
}

local v2 = {
	width = 210,
	leftScale = 0.355,
	topScale = 0.29,
	slots = 2,
	slotHeight = 16,
	gap = 2,
	textSize = 14,
	wrapTextSize = 13,
	strokeThickness = 1.5,
}

local function round(x: number): number -- 3 equivalent calls inferred from this helper
	return math.floor(x + 0.5)
end

function FeedLayout.IsPhone(_: number, p: number): boolean
	return p < FeedLayout.PC_MIN_HEIGHT
end

function FeedLayout.Capacity(a: number, b: number)
	return if FeedLayout.IsPhone(a, b) then v2.slots else v.slots
end

function FeedLayout.RowHeight(data, p: number)
	return p * data.slotHeight + (p - 1) * data.gap
end

function FeedLayout.SlotOffset(data, p: number)
	return p * (data.slotHeight + data.gap)
end

function FeedLayout.SlotRect(data, p: number, p2: number)
	return {
		x = data.x,
		y = data.y + FeedLayout.SlotOffset(data, p),
		w = data.w,
		h = FeedLayout.RowHeight(data, p2),
	}
end

function FeedLayout.Lane(p: number, p2: number)
	local isPhone = FeedLayout.IsPhone(p, p2)
	local v3 = if isPhone then v2 else v
	local h = v3.slots * v3.slotHeight + (v3.slots - 1) * v3.gap
	local x, y, w

	if isPhone then
		w = math.min(v2.width, p)
		x = round(v2.leftScale * p) -- inferred equivalent call
		y = math.floor(v2.topScale * p2 + 1)
	else
		w = math.min(v.width, p)
		x = round(p / 2 - w / 2) -- inferred equivalent call
		y = round(v.topScale * p2) -- inferred equivalent call
	end
	x = math.clamp(x, 0, math.max(0, p - w))
	y = math.clamp(y, 0, math.max(0, p2 - h))
	return {
		x = x,
		y = y,
		w = w,
		h = h,
		isPhone = isPhone,
		slots = v3.slots,
		slotHeight = v3.slotHeight,
		gap = v3.gap,
		textSize = v3.textSize,
		wrapTextSize = v3.wrapTextSize,
		strokeThickness = v3.strokeThickness,
	}
end

function FeedLayout.Intersects(p, item): boolean
	return p.x < item.x + item.w and item.x < p.x + p.w and p.y < item.y + item.h and item.y < p.y + p.h
end

local function copy(p) -- 2 equivalent calls inferred from this helper
	return table.clone(p)
end

function FeedLayout.ApplyAvoid(p, items)
	local copy2 = copy(p) -- inferred equivalent call
	local x = p.x + p.w
	for _, item in items do
		if item.w <= 0 or item.h <= 0 then
			continue
		end
		if not FeedLayout.Intersects(p, item) then
			continue
		end
		if item.x <= p.x then
			continue
		end

		x = math.min(x, item.x - FeedLayout.AVOID_MARGIN)
	end
	copy2.w = math.max(FeedLayout.MIN_WIDTH, math.min(p.w, x - p.x))
	return copy2
end

function FeedLayout.ApplyAnnouncement(data, data2)
	if data.isPhone or not data2 or data2.h <= 0 then
		return data
	end
	local y = data2.y + data2.h
	local flag = data2.x < data.x + data.w and data.x < data2.x + data2.w
	if not flag or y <= data.y - FeedLayout.ANNOUNCE_MARGIN then
		return data
	end
	local copy2 = copy(data) -- inferred equivalent call
	copy2.y = math.ceil(y + FeedLayout.ANNOUNCE_MARGIN)
	return copy2
end

function FeedLayout.ShouldHold(p, flag: boolean)
	return p.isPhone and flag
end

FeedLayout.WRAP_SLACK = 4
function FeedLayout.SlotsForText(p, text: string, callback): number
	local text2 = string.gsub(text, "<[^>]*>", "")
	local success, result = pcall(callback, text2, p.textSize)
	if success and type(result) == "number" and result > p.w - FeedLayout.WRAP_SLACK then
		return 2
	end
	return 1
end

return FeedLayout