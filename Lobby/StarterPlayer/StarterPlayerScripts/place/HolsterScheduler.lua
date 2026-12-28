local HolsterScheduler = {}
HolsterScheduler.__index = HolsterScheduler

function HolsterScheduler.new(load, install, destroy, clock, release, takeCached)
	return setmetatable({
		load = load,
		install = install,
		destroy = destroy,
		release = release,
		takeCached = takeCached,
		clock = clock or os.clock,
		players = {},
		waiting = {},
		ready = {},
		loading = 0,
		serial = 0,
		lastInstallSeconds = 0,
		closed = false,
	}, HolsterScheduler)
end

function HolsterScheduler:_current(p): boolean
	local player = self.players[p.player]
	return player ~= nil and player.slots[p.slot] == p
end

function HolsterScheduler:_discard(state, flag)
	if state.model then
		if flag and state.installed and self.release then
			self.release(state.model, state.id)
		else
			self.destroy(state.model)
		end
		state.model = nil
	end
end

function HolsterScheduler:Remove(key)
	local player = self.players[key]
	self.players[key] = nil
	if player then
		for _, slot in player.slots do
			self:_discard(slot, true)
		end
	end
end

function HolsterScheduler:Update(player, context, items, priority, p, flag)
	if self.closed then
		return
	end
	local player2 = self.players[player]
	if player2 and player2.context ~= context then
		self:Remove(player)
		player2 = nil
	end
	if not player2 then
		player2 = { context = context, slots = {} }
		self.players[player] = player2
	end
	player2.priority = priority or 0
	for k, slot in player2.slots do
		if items[k] ~= slot.id then
			player2.slots[k] = nil
			self:_discard(slot)
		end
	end
	for slot, id in items do
		local slot2 = player2.slots[slot]
		if not slot2 then
			self.serial += 1
			slot2 = {
				player = player,
				context = context,
				slot = slot,
				id = id,
				serial = self.serial,
				selectedAt = self.clock(),
			}
			player2.slots[slot] = slot2
		end

		if player2.priority < 0 then
			slot2.layer = -1
		elseif flag then
			slot2.layer = 2
		elseif p and slot ~= p then
			slot2.layer = 1
		else
			slot2.layer = 0
		end

		if not slot2.model and not slot2.pending and self.clock() >= (slot2.retryAt or 0) then
			slot2.pending = true
			table.insert(self.waiting, slot2)
		end
	end
end

function HolsterScheduler:_install(state)
	local success, result = pcall(self.install, state.model, state.player, state.slot, state.context)
	state.pending = false
	if success and result then
		state.installed = true
		self.lastInstallSeconds = self.clock() - state.selectedAt
	else
		self:_discard(state)
		state.retryAt = self.clock() + 5
	end
end

function HolsterScheduler:_start(state)
	self.loading += 1
	local done = false
	local function complete(model) -- 1 equivalent call inferred from this helper
		if done then
			return
		end
		done = true
		self.loading -= 1
		if not self:_current(state) then
			if model then
				self.destroy(model)
			end
		elseif model then
			state.model = model
			table.insert(self.ready, state)
		else
			state.pending = false
			state.retryAt = self.clock() + 5
		end
	end
	local success = pcall(self.load, state.id, complete)
	if not success then
		complete() -- inferred equivalent call
	end
end

function HolsterScheduler:Step(value: number?): boolean
	if self.closed or #self.waiting == 0 and #self.ready == 0 then
		return false
	end
	local function order(p, state): boolean -- 1 equivalent call inferred from this helper
		if p.layer ~= state.layer then
			return p.layer < state.layer
		end
		local priority = self.players[p.player].priority
		local priority2 = self.players[state.player].priority
		return priority < priority2 or priority == priority2 and p.serial < state.serial
	end
	local function prune(list)
		for i = #list, 1, -1 do
			if not self:_current(list[i]) then
				table.remove(list, i)
			end
		end
		table.sort(list, order)
	end
	prune(self.ready)
	prune(self.waiting)
	local entry = self.ready[1]
	local flag = self.loading + (value or 0) < 4
	for index, state in self.waiting do
		if entry and order(entry, state) then -- inferred equivalent call
			break
		end

		local model = self.takeCached and self.takeCached(state.id)
		if model or flag then
			table.remove(self.waiting, index)
			if model then
				state.model = model
				self:_install(state)
			else
				self:_start(state)
			end
			return true
		end
	end
	if entry then
		self:_install(table.remove(self.ready, 1))
		return true
	end
	return false
end

function HolsterScheduler:Destroy()
	self.closed = true
	for k in self.players do
		self:Remove(k)
	end
	table.clear(self.waiting)
	table.clear(self.ready)
end

return HolsterScheduler