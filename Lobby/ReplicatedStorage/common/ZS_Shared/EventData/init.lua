local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")
local EventSchedule = require(script.Parent.Util.EventSchedule)
local PlaceIds = require(script.Parent.Data.PlaceIds)

local EventData = {}

local valuesByKey = {}
local dict = {}

local function shallowCopy(list) -- 1 equivalent call inferred from this helper
	local result = {}
	for i, item in ipairs(list) do
		result[i] = item
	end
	return result
end

local function registerEventModule(moduleScript)
	if not moduleScript or not moduleScript:IsA("ModuleScript") then
		return
	end

	local success, result = pcall(require, moduleScript)
	if not success then
		warn(
			string.format(
				"[EventData] Failed to require event module %s: %s",
				moduleScript:GetFullName(),
				tostring(result)
			)
		)
		return
	end

	if type(result) ~= "table" then
		warn(string.format("[EventData] Event module %s did not return a table", moduleScript:GetFullName()))
		return
	end

	local id = result.Id or result.id or moduleScript.Name
	if not id then
		warn(string.format("[EventData] Event module %s is missing an Id field", moduleScript:GetFullName()))
		return
	end

	result.Id = id
	valuesByKey[id] = result

	local dataStoreKey = result.DataStoreKey or result.datastoreKey or id
	result.DataStoreKey = dataStoreKey
	dict[dataStoreKey] = result
end

for _, child in ipairs(script:GetChildren()) do
	registerEventModule(child)
end

local list
local forcedActives = {}

function EventData.GetEvent(key: string?)
	if not key then
		return nil
	end
	return valuesByKey[key]
end

function EventData.GetEventByDataStoreKey(key: string?)
	if not key then
		return nil
	end
	return dict[key]
end

function EventData.GetRegisteredEventIds()
	local registeredEventIds = {}
	for registeredEventId in pairs(valuesByKey) do
		table.insert(registeredEventIds, registeredEventId)
	end
	table.sort(registeredEventIds)
	return registeredEventIds
end

function EventData.SetActiveEventIds(options)
	list = shallowCopy(options or {}) -- inferred equivalent call
end

local function scheduled(ids)
	local dict = {}
	local dict2 = {}
	local isStudio = RunService:IsStudio() or PlaceIds.IsTestUniverse

	for k in pairs(valuesByKey) do
		dict2[k] = ReplicatedStorage:GetAttribute("EventDisabled_" .. k) == true
		if isStudio then
			local attribute = ReplicatedStorage:GetAttribute("EventForced_" .. k)
			dict[k] = if type(attribute) == "boolean" then attribute else forcedActives[k]
		end
	end
	if list then
		local result = {}
		for _, item in ipairs(list) do
			if not dict2[item] then
				table.insert(result, item)
			end
		end
		return result
	end
	return ids(valuesByKey, workspace:GetServerTimeNow(), dict, dict2)
end

function EventData.GetActiveEventIds()
	return scheduled(EventSchedule.ComputeActiveIds)
end

function EventData.GetShopOpenEventIds()
	return scheduled(EventSchedule.ComputeShopOpenIds)
end

function EventData.GetActiveEvents()
	local events = {}
	for _, activeEventId in ipairs(EventData.GetActiveEventIds()) do
		local event = EventData.GetEvent(activeEventId)
		if event then
			table.insert(events, event)
		else
			warn(string.format("[EventData] Active event %s has no registered configuration", tostring(activeEventId)))
		end
	end
	return events
end

local function createDefaultRewardState(event)
	local defaultRewardState = {}
	if not event or type(event.Rewards) ~= "table" then
		return defaultRewardState
	end

	for _, reward in ipairs(event.Rewards) do
		local rewardId = reward.RewardId or reward.Id
		if rewardId then
			defaultRewardState[rewardId] = {
				rewarded = false,
				count = 0,
			}
		end
	end

	return defaultRewardState
end

function EventData.BuildDefaultAwardsForEvent(p: string)
	local event = EventData.GetEvent(p)
	if not event then
		return {}
	end
	return createDefaultRewardState(event)
end

function EventData.BuildDefaultAwardsForActiveEvents()
	local defaultRewardStatesByDataStoreKey = {}
	for _, activeEvent in ipairs(EventData.GetActiveEvents()) do
		defaultRewardStatesByDataStoreKey[activeEvent.DataStoreKey] = createDefaultRewardState(activeEvent)
	end
	return defaultRewardStatesByDataStoreKey
end

function EventData.EnsureEventDataForEvent(self, id: string)
	if type(self) ~= "table" then
		return nil
	end

	local event = EventData.GetEvent(id)
	if not event then
		return nil
	end

	self.Stats = self.Stats or {}
	self.Stats.UniqueAwards = self.Stats.UniqueAwards or {}
	local uniqueAwards = self.Stats.UniqueAwards
	local dataStoreKey = event.DataStoreKey
	local uniqueAward = uniqueAwards[dataStoreKey]
	if type(uniqueAward) ~= "table" then
		uniqueAward = {}
		uniqueAwards[dataStoreKey] = uniqueAward
	end

	for k, v in pairs(createDefaultRewardState(event)) do
		local entry = uniqueAward[k]
		if type(entry) ~= "table" then
			uniqueAward[k] = {
				rewarded = v.rewarded,
				count = v.count,
			}
		else
			if entry.count == nil then
				entry.count = v.count
			end
			if entry.rewarded == nil then
				entry.rewarded = v.rewarded
			end
		end
	end

	return uniqueAward
end

function EventData.EnsureEventDataTables(self)
	if type(self) ~= "table" then
		return
	end

	self.Stats = self.Stats or {}
	self.Stats.UniqueAwards = self.Stats.UniqueAwards or {}

	for _, activeEvent in ipairs(EventData.GetActiveEvents()) do
		EventData.EnsureEventDataForEvent(self, activeEvent.Id)
	end
end

function EventData.RegisterEventModule(moduleScript)
	registerEventModule(moduleScript)
end

function EventData.SetForcedActive(key: string, forcedActive: boolean?)
	assert(RunService:IsServer(), "SetForcedActive is server-only")
	assert(valuesByKey[key], "Unknown event")
	assert(forcedActive == nil or type(forcedActive) == "boolean", "Expected boolean or nil")
	if RunService:IsStudio() or PlaceIds.IsTestUniverse then
		forcedActives[key] = forcedActive
		ReplicatedStorage:SetAttribute("EventForced_" .. key, forcedActive)
	end
end

return EventData