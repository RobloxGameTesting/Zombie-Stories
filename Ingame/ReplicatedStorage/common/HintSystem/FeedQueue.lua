local FeedQueue = {}
FeedQueue.__index = FeedQueue

FeedQueue.QUEUE_LIMIT = 8
FeedQueue.STEP_INTERVAL = 0.4
FeedQueue.EVICT_FADE = 0.15
FeedQueue.DURATION = {
	info = 4,
	success = 4,
	error = 5,
	important = 5,
}
FeedQueue.KINDS = { info = true, success = true, error = true, important = true }

FeedQueue.COLOR = {
	info = { 245, 245, 245 },
	success = { 112, 216, 107 },
	error = { 255, 73, 73 },
	important = { 255, 181, 62 },
}

FeedQueue.COUNT_HEX = "#FFB854"
FeedQueue.COUNT_HEX_ON_IMPORTANT = "#F5F5F5"
FeedQueue.MULTIPLY = "×"

function FeedQueue.HasRed(text: string): boolean
	for match, v, v2 in string.gmatch(text, "rgb%((%d+)%s*,%s*(%d+)%s*,%s*(%d+)%)") do
		local number = tonumber(match)
		local number2 = tonumber(v)
		local number3 = tonumber(v2)
		if number and number2 and number3 and number > 150 and number > number2 + 50 and number > number3 + 50 then
			return true
		end
	end
	for text2 in string.gmatch(text, "#(%x%x%x%x%x%x)") do
		local number = tonumber(string.sub(text2, 1, 2), 16)
		local number2 = tonumber(string.sub(text2, 3, 4), 16)
		local number3 = tonumber(string.sub(text2, 5, 6), 16)
		if number and number2 and number3 and number > 150 and number > number2 + 50 and number > number3 + 50 then
			return true
		end
	end
	return false
end

function FeedQueue.ResolveKind(text: string, kind: string?)
	if kind and FeedQueue.KINDS[kind] then
		return kind
	end
	return FeedQueue.HasRed(text) and "error" or "info"
end

function FeedQueue.DefaultDuration(kind: string)
	return FeedQueue.DURATION[kind] or 4
end

function FeedQueue.CountSuffix(p, p2: number): string
	if p.count <= 1 then
		return ""
	end
	local v = if p.kind == "important" then FeedQueue.COUNT_HEX_ON_IMPORTANT else FeedQueue.COUNT_HEX
	return string.format(
		' <font color="%s" size="%d">%s%d</font>',
		v,
		math.floor(p2 * 0.8 + 0.5),
		FeedQueue.MULTIPLY,
		p.count
	)
end

function FeedQueue.DisplayText(p, p2: number)
	return p.text .. FeedQueue.CountSuffix(p, p2)
end

function FeedQueue.HeaderText(header: string): string
	local text = string.gsub(header, "[!.:%s]+$", "")
	return string.upper(text) .. ":"
end

function FeedQueue.BannerText(p, p2: number, p3: string): string
	return string.format(
		'<font color="%s">%s</font> %s',
		p3,
		FeedQueue.HeaderText(p.header or ""),
		FeedQueue.DisplayText(p, p2)
	)
end

function FeedQueue.new(x: number)
	return setmetatable({
		capacity = math.max(1, x),
		rows = {},
		queue = {},
		held = false,
		nextAdmitAt = -math.huge,
		nextId = 0,
		version = 0,
		exits = {},
		oneLineKeyed = false,
	}, FeedQueue)
end

local function sameMessage(data, text: string, kind: string, header: string?): boolean -- 2 equivalent calls inferred from this helper
	return data.key == nil and data.text == text and data.kind == kind and data.header == header
end

function FeedQueue:_touch()
	self.version += 1
end

function FeedQueue:_exit(p, reason)
	table.insert(self.exits, { id = p.id, reason = reason })
end

function FeedQueue:TakeExits()
	local exits = self.exits
	self.exits = {}
	return exits
end

function FeedQueue:UsedSlots()
	local sum = 0
	for _, row in self.rows do
		sum += row.slots
	end
	return sum
end

function FeedQueue:_slotsFor(p: string?, slots: number?): number
	if p and self.capacity <= 2 then
		return 1
	end
	return math.clamp(slots or 1, 1, math.min(2, self.capacity))
end

function FeedQueue:Rows()
	return self.rows
end

function FeedQueue:QueueLength()
	return #self.queue
end

function FeedQueue:IsIdle(): boolean
	return #self.rows == 0 and #self.queue == 0
end

function FeedQueue:_sort()
	table.sort(self.rows, function(a, b): boolean
		local hasKey = a.key ~= nil
		if hasKey ~= (b.key ~= nil) then
			return hasKey
		end
		if hasKey then
			return a.id < b.id
		end
		return a.id > b.id
	end)
end

function FeedQueue:_trimQueue()
	while #self.queue > FeedQueue.QUEUE_LIMIT do
		local index
		for _, kind in { "info", "success" } do
			for k, v in self.queue do
				if v.key == nil and v.kind == kind then
					index = k
					break
				end
			end
			if index then
				break
			end
		end
		if not index then
			return
		end
		local v = table.remove(self.queue, index)
		self:_exit(v, "dropped")
	end
end

function FeedQueue:Push(p: number, text: string, p2: number?, options)
	local options2 = options or {}
	local kind = FeedQueue.ResolveKind(text, options2.kind)
	local header = if options2.header and options2.header ~= "" then options2.header else nil
	local duration = if p2 and p2 > 0 then p2 else FeedQueue.DefaultDuration(kind)

	for _, row in self.rows do
		if sameMessage(row, text, kind, header) then -- inferred equivalent call
			row.count += 1
			row.duration = duration
			row.expiresAt = p + duration
			row.revision += 1
			self:_touch()
			return "merged", kind
		end
	end
	for _, data in self.queue do
		if sameMessage(data, text, kind, header) then -- inferred equivalent call
			data.count += 1
			data.duration = duration
			data.remaining = nil
			data.revision += 1
			self:_touch()
			return "merged", kind
		end
	end

	self.nextId += 1
	table.insert(self.queue, {
		id = self.nextId,
		key = nil,
		text = text,
		kind = kind,
		header = header,
		count = 1,
		slots = self:_slotsFor(nil, options2.slots),
		duration = duration,
		expiresAt = nil,
		remaining = nil,
		pinned = false,
		revision = 0,
	})
	self:_trimQueue()
	self:_touch()
	return "queued", kind
end

function FeedQueue:PushKeyed(p: number, key: string, text: string, p2: number?, options)
	local options2 = options or {}
	local kind = FeedQueue.ResolveKind(text, options2.kind)
	local header = if options2.header and options2.header ~= "" then options2.header else nil
	local pinned = p2 ~= nil and p2 <= 0
	local duration = if pinned then 0 else p2 or FeedQueue.DefaultDuration(kind)

	local function update(state, flag: boolean) -- 2 equivalent calls inferred from this helper
		state.text = text
		state.kind = kind
		state.header = header
		state.slots = self:_slotsFor(key, options2.slots)
		state.pinned = pinned
		state.duration = duration
		state.remaining = nil
		state.expiresAt = if flag and not pinned then p + duration else nil
		state.revision += 1
		self:_touch()
	end

	for _, row in self.rows do
		if row.key == key then
			update(row, true) -- inferred equivalent call
			return kind
		end
	end
	for _, state in self.queue do
		if state.key == key then
			update(state, false) -- inferred equivalent call
			return kind
		end
	end

	self.nextId += 1
	local v = {
		id = self.nextId,
		key = key,
		text = text,
		kind = kind,
		header = header,
		count = 1,
		slots = self:_slotsFor(key, options2.slots),
		duration = duration,
		expiresAt = nil,
		remaining = nil,
		pinned = pinned,
		revision = 0,
	}

	local index = 1
	for i, v2 in self.queue do
		if v2.key ~= nil then
			index = i + 1
		end
	end
	table.insert(self.queue, index, v)
	self:_touch()
	return kind
end

function FeedQueue:RemoveKeyed(key: string)
	for index, row in self.rows do
		if row.key == key then
			table.remove(self.rows, index)
			self:_exit(row, "removed")
			self:_touch()
			return
		end
	end
	for index, v in self.queue do
		if v.key == key then
			table.remove(self.queue, index)
			self:_touch()
			return
		end
	end
end

function FeedQueue:_hasTransient(): boolean
	for _, row in self.rows do
		if row.key == nil then
			return true
		end
	end
	return false
end

function FeedQueue:_evictOldestTransient(): boolean
	for i = #self.rows, 1, -1 do
		local row = self.rows[i]
		if row.key == nil then
			table.remove(self.rows, i)
			self:_exit(row, "evicted")
			return true
		end
	end
	return false
end

function FeedQueue:SetCapacity(capacity: number, oneLineKeyed: boolean?)
	capacity = math.max(1, capacity)
	if oneLineKeyed ~= nil then
		self.oneLineKeyed = oneLineKeyed
	end
	if capacity == self.capacity then
		return
	end
	self.capacity = capacity
	local clampedCapacity = math.min(2, capacity)
	for _, v in { self.rows, self.queue } do
		for _, v2 in v do
			local slots = if v2.key and capacity <= 2 then 1 else math.min(v2.slots, clampedCapacity)
			if slots ~= v2.slots then
				v2.slots = slots
				v2.revision += 1
			end
		end
	end
	while self:UsedSlots() > self.capacity and self:_evictOldestTransient() do
	end

	self:_touch()
end

function FeedQueue:SetHeld(nextAdmitAt: number, held: boolean)
	if held == self.held then
		return
	end
	self.held = held
	if held and #self.rows > 0 then
		local rows = {}
		for _, row in self.rows do
			if not row.pinned and row.expiresAt then
				row.remaining = math.max(0, row.expiresAt - nextAdmitAt)
			end
			row.expiresAt = nil
			self:_exit(row, "held")
			table.insert(rows, row)
		end
		self.rows = {}

		table.sort(rows, function(a, b): boolean
			local hasKey = a.key ~= nil
			if hasKey ~= (b.key ~= nil) then
				return hasKey
			end
			return a.id < b.id
		end)
		for index, row in rows do
			table.insert(self.queue, index, row)
		end
	end
	if not held then
		self.nextAdmitAt = nextAdmitAt
	end
	self:_touch()
end

function FeedQueue:IsHeld()
	return self.held
end

function FeedQueue:Step(dt: number): boolean
	local version = self.version

	for i = #self.rows, 1, -1 do
		local row = self.rows[i]
		if row.expiresAt and row.expiresAt <= dt then
			table.remove(self.rows, i)
			self:_exit(row, "expired")
			self:_touch()
		end
	end

	for i = #self.queue, 1, -1 do
		local entry = self.queue[i]
		if entry.remaining and entry.remaining <= 0 and not entry.pinned then
			table.remove(self.queue, i)
			self:_touch()
		end
	end

	if not self.held and #self.queue > 0 and self.nextAdmitAt <= dt then
		local index = 1
		local row = self.queue[1]
		local slots = self.capacity - self:UsedSlots()
		if slots < row.slots and not self:_hasTransient() then
			if slots >= 1 then
				row.slots = slots
				row.revision += 1
			else
				index = 0
				for k, v in self.queue do
					if slots >= v.slots then
						index = k
						row = v
						break
					end
				end
			end
		end

		if index > 0 and slots >= row.slots then
			table.remove(self.queue, index)
			if row.pinned then
				row.expiresAt = nil
			else
				row.expiresAt = dt + (row.remaining or row.duration)
			end
			row.remaining = nil
			table.insert(self.rows, row)
			self:_sort()
			self.nextAdmitAt = dt + FeedQueue.STEP_INTERVAL
			self:_touch()
		elseif self:_evictOldestTransient() then
			self.nextAdmitAt = dt + FeedQueue.EVICT_FADE
			self:_touch()
		end
	end

	return self.version ~= version
end

function FeedQueue:SlotIndices()
	local sumsById = {}
	local sum = 0
	for _, row in self.rows do
		sumsById[row.id] = sum
		sum += row.slots
	end
	return sumsById
end

return FeedQueue