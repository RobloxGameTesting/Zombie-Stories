local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HolsterModel = require(ReplicatedStorage.place.Modules.HolsterModel)
local HolsterBudget = require(script.Parent.HolsterBudget)
local HolsterScheduler = require(script.Parent.HolsterScheduler)
local HolsterEffects = require(script.Parent.HolsterEffects)
local HolsterCache = require(script.Parent.HolsterCache)
local LobbyWeaponEffects = require(script.Parent.LobbyWeaponEffects)

local HolsterRenderer = {}
HolsterRenderer.__index = HolsterRenderer

function HolsterRenderer.new(root, storage, load, clock)
	local self = setmetatable({
		root = root,
		storage = storage,
		load = load,
		clock = clock or os.clock,
		budget = HolsterBudget.new(),
		states = {},
		distances = {},
		models = {},
		effects = {},
		warmIds = {},
		warmRetry = {},
		warmLoading = false,
		nextWarm = 0,
		closed = false,
		hidden = false,
		generation = 0,
	}, HolsterRenderer)
	local function destroy(instance) -- 1 equivalent call inferred from this helper
		local state = self.states[instance]
		if state then
			LobbyWeaponEffects.SetDistance(state.particles, nil)
		end
		self.states[instance] = nil
		instance:Destroy()
	end
	self.destroyModel = destroy
	self.cache = HolsterCache.new(destroy, self.clock)
	local function prepare(instance)
		local state = self.states[instance]
		if state then
			return state
		end
		local preparation = HolsterModel.Prepare(instance)
		if not preparation then
			return nil
		end
		local state2 = {
			preparation = preparation,
			effects = HolsterEffects.new(instance),
			cost = #instance:GetDescendants() + 1,
		}
		state2.particles = LobbyWeaponEffects.Capture(state2.effects.originals)
		state2.effects:SetEnabled(false)
		self.states[instance] = state2
		return state2
	end
	self.prepare = prepare
	self.scheduler = HolsterScheduler.new(
		load,
		function(instance, player, p, character): boolean
			if player.Character ~= character or not character.Parent then
				return false
			end
			local result = prepare(instance)
			if not result then
				return false
			end

			if not HolsterModel.Install(instance, character, p, root, result.preparation) then
				return false
			end
			self:UpdateEffects(result, player, true)
			if self.onInstalled then
				self.onInstalled(player)
			end
			return true
		end,
		destroy,
		self.clock,
		function(key, p)
			local state = self.states[key]
			if self.closed or not state then
				destroy(key) -- inferred equivalent call
				return
			end
			LobbyWeaponEffects.SetDistance(state.particles, nil)
			LobbyWeaponEffects.SetLocalPressure(state.particles, false)
			state.effects:SetEnabled(false)
			HolsterModel.Detach(key, storage, state.preparation)
			self.cache:Put(p, key, state.cost)
		end,
		function(p)
			return self.cache:Take(p)
		end
	)
	return self
end

function HolsterRenderer:UpdateEffects(p, localKey, flag)
	local flag2 = localKey == self.localKey
	local flag3 = self.effects[localKey] == true and LobbyWeaponEffects.Mode() ~= "off"

	local enabled = not self.hidden and (flag2 or flag3 and not flag)
	LobbyWeaponEffects.SetDistance(p.particles, if enabled and not flag2 then self.distances[localKey] else nil)
	if flag2 then
		LobbyWeaponEffects.SetLocalPressure(p.particles, enabled and self.budget.severe)
	end
	p.effects:SetEnabled(enabled)
end

function HolsterRenderer:Forget(key)
	self.distances[key] = nil
	self.scheduler:Remove(key)
	self.budget:Forget(key)
	self.models[key], self.effects[key] = nil, nil
end

local function preferredSlot(desired): string -- 2 equivalent calls inferred from this helper
	if desired.HolsterPrimary then
		return "HolsterPrimary"
	end
	if desired.HolsterMelee then
		return "HolsterMelee"
	end
	return "HolsterSecondary"
end

function HolsterRenderer:Update(data, list)
	if self.closed then
		return
	end
	self.localKey = data and data.key
	self.models, self.effects = self.budget:Select(list, self.clock())
	table.clear(self.distances)
	local dict = {}
	if data then
		dict[data.key] = data
	end
	for _, item in list do
		dict[item.key] = item
		self.distances[item.key] = item.distance
	end
	for localKey in self.scheduler.players do
		if not (dict[localKey] and (localKey == self.localKey or self.models[localKey])) then
			self.scheduler:Remove(localKey)
		end
	end
	local function update(data, p: number)
		local desired = data.desired
		local preferredSlot2 = preferredSlot(desired) -- inferred equivalent call
		if p >= 0 and self.budget:SingleSkin() then
			desired = { [preferredSlot2] = desired[preferredSlot2] }
		end
		self.scheduler:Update(data.key, data.character, desired, p, preferredSlot2, (data.visibility or 0) > 0)
		for _, slot in self.scheduler.players[data.key].slots do
			local state = slot.installed and slot.model and self.states[slot.model]
			if state then
				self:UpdateEffects(state, data.key)
			end
		end
	end
	if data then
		update(data, -1)
	end
	table.sort(list, HolsterBudget.Closer)
	local warmIds = {}

	local isLow = self.budget.qualityCeiling == "Low"
	local v = if self.hidden or self.budget.severe then 0 elseif isLow then 1 else 2
	for k, item in list do
		if self.models[item.key] then
			update(item, k)
		elseif
			v > #warmIds
			and item.distance <= (if isLow then 25 else 50)
			and ((item.visibility or 0) <= 1 or item.distance <= 18)
		then
			local warmId = item.desired[preferredSlot(item.desired)] -- inferred equivalent call
			if warmId and not table.find(warmIds, warmId) then
				table.insert(warmIds, warmId)
			end
		end
	end
	self.warmIds = warmIds
	for warmId in self.warmRetry do
		if not table.find(warmIds, warmId) then
			self.warmRetry[warmId] = nil
		end
	end
	LobbyWeaponEffects.Update()
	self:Diagnostics()
end

function HolsterRenderer:SetHidden(hidden)
	self.hidden = hidden
	for k, player in self.scheduler.players do
		for _, slot in player.slots do
			local state = slot.installed and slot.model and self.states[slot.model]
			if state then
				self:UpdateEffects(state, k)
			end
		end
	end
	LobbyWeaponEffects.Update()
end

function HolsterRenderer:Diagnostics()
	local tier = HolsterBudget.Tiers[self.budget.tier]
	local selectedRemotePlayers, selectedEffectPlayers, installedWeapons = 0, 0, 0
	for _ in self.models do
		selectedRemotePlayers += 1
	end
	for _ in self.effects do
		selectedEffectPlayers += 1
	end
	for _, player in self.scheduler.players do
		for _, slot in player.slots do
			if slot.installed and slot.model then
				installedWeapons += 1
			end
		end
	end

	for attributeName, v in {
		PerformanceTier = tier.name,
		RemoteModelLimit = self.budget:ModelLimit(),
		RemoteEffectLimit = self.budget:EffectLimit(),
		MeasuredFPS = math.floor(self.budget.fps + 0.5),
		SelectedRemotePlayers = selectedRemotePlayers,
		SelectedEffectPlayers = selectedEffectPlayers,
		InstalledWeapons = installedWeapons,
		CachedWeapons = #self.cache.entries,
		CachedInstances = self.cache.instances,
		CacheHits = self.cache.hits,
		PendingWeapons = #self.scheduler.waiting + #self.scheduler.ready + self.scheduler.loading,
		LastInstallSeconds = self.scheduler.lastInstallSeconds,
	} do
		if self.root:GetAttribute(attributeName) ~= v then
			self.root:SetAttribute(attributeName, v)
		end
	end
end

function HolsterRenderer:Step()
	if self.closed then
		return
	end
	self.cache:Prune()
	if self.scheduler:Step(if self.warmLoading then 1 else 0) then
		return
	end

	if self.scheduler.loading > 0 then
		return
	end
	if self.warmReady then
		local warmReady = self.warmReady
		self.warmReady = nil
		if table.find(self.warmIds, warmReady.id) and not self.cache:Has(warmReady.id) then
			local success, result = pcall(self.prepare, warmReady.model)
			if success and result then
				HolsterModel.Detach(warmReady.model, self.storage, result.preparation)
				if not self.cache:Put(warmReady.id, warmReady.model, result.cost) then
					self.warmRetry[warmReady.id] = self.clock() + HolsterCache.Lifetime
				end
				return
			end
			self.warmRetry[warmReady.id] = self.clock() + 5
		end
		self.destroyModel(warmReady.model)
		return
	end
	if self.warmLoading or self.clock() < self.nextWarm then
		return
	end
	for _, id in self.warmIds do
		if not self.cache:Has(id) and self.clock() >= (self.warmRetry[id] or 0) then
			self.warmLoading = true
			self.nextWarm = self.clock() + 0.5
			local generation = self.generation
			local flag = false
			local function complete(model)
				if flag then
					return
				end
				flag = true
				self.warmLoading = false
				if self.closed or self.generation ~= generation then
					if model then
						self.destroyModel(model)
					end
				elseif model then
					self.warmReady = { id = id, model = model }
				else
					self.warmRetry[id] = self.clock() + 5
				end
			end
			if not pcall(self.load, id, complete, true) and not flag then
				flag = true
				self.warmLoading = false
				if not self.closed and self.generation == generation then
					self.warmRetry[id] = self.clock() + 5
				end
			end

			return
		end
	end
end

function HolsterRenderer:Clear()
	self.generation += 1
	for k in self.scheduler.players do
		self:Forget(k)
	end
	table.clear(self.scheduler.waiting)
	table.clear(self.scheduler.ready)
	self.cache:Clear()
	table.clear(self.distances)
	self.warmIds, self.warmRetry = {}, {}
	if self.warmReady then
		self.destroyModel(self.warmReady.model)
		self.warmReady = nil
	end
	self.models, self.effects = {}, {}
	self:Diagnostics()
end

function HolsterRenderer:Destroy()
	self.closed = true
	self:Clear()
	self.scheduler:Destroy()
end

return HolsterRenderer