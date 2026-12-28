local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Types = require(Package.Types)
local captureDependencies = require(Package.Dependencies.captureDependencies)
local initDependency = require(Package.Dependencies.initDependency)
local useDependency = require(Package.Dependencies.useDependency)
local parseError = require(Package.Logging.parseError)
local logErrorNonFatal = require(Package.Logging.logErrorNonFatal)
local logWarn = require(Package.Logging.logWarn)
local cleanup = require(Package.Utility.cleanup)
local needsDestruction = require(Package.Utility.needsDestruction)

local class = {}

local v = { __index = class }
local v2 = { __mode = "k" }

function class:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end
	return self._outputTable
end

function class:update()
	local inputIsState = self._inputIsState
	local v = if inputIsState then self._inputTable:get(false) else self._inputTable
	local outputTable = {}

	local flag = false

	self._oldValueCache, self._valueCache = self._valueCache, self._oldValueCache
	local valueCache = self._valueCache
	local oldValueCache = self._oldValueCache
	table.clear(valueCache)

	for k in pairs(self.dependencySet) do
		k.dependentSet[self] = nil
	end
	self._oldDependencySet, self.dependencySet = self.dependencySet, self._oldDependencySet
	table.clear(self.dependencySet)

	if inputIsState then
		self._inputTable.dependentSet[self] = true
		self.dependencySet[self._inputTable] = true
	end

	for k, v3 in pairs(v) do
		local oldValue = oldValueCache[v3]
		local flag2 = oldValue == nil

		local value, valueData, meta

		if type(oldValue) == "table" and #oldValue > 0 then
			local v4 = table.remove(oldValue, #oldValue)
			value = v4.value
			valueData = v4.valueData
			meta = v4.meta

			if #oldValue <= 0 then
				oldValueCache[v3] = nil
			end
		elseif oldValue ~= nil then
			oldValueCache[v3] = nil
			flag2 = true
		end

		if valueData == nil then
			valueData = {
				dependencySet = setmetatable({}, v2),
				oldDependencySet = setmetatable({}, v2),
				dependencyValues = setmetatable({}, v2),
			}
		end

		if flag2 == false then
			for k2, dependencyValue in pairs(valueData.dependencyValues) do
				if dependencyValue ~= k2:get(false) then
					flag2 = true
					break
				end
			end
		end

		if flag2 then
			valueData.oldDependencySet, valueData.dependencySet = valueData.dependencySet, valueData.oldDependencySet
			table.clear(valueData.dependencySet)

			local success, v4, v5 = captureDependencies(
				valueData.dependencySet,
				self._processor,
				v3
			)

			if success then
				if self._destructor == nil and (needsDestruction(v4) or needsDestruction(v5)) then
					logWarn("destructorNeededForValues")
				end

				if value ~= nil then
					local success2, result = xpcall(self._destructor or cleanup, parseError, value, meta)
					if not success2 then
						logErrorNonFatal("forValuesDestructorError", result)
					end
				end

				value = v4
				meta = v5
				flag = true
			else
				valueData.oldDependencySet, valueData.dependencySet = valueData.dependencySet, valueData.oldDependencySet

				logErrorNonFatal("forValuesProcessorError", v4)
			end
		end

		local value2 = valueCache[v3]
		if value2 == nil then
			value2 = {}
			valueCache[v3] = value2
		end

		table.insert(value2, {
			value = value,
			valueData = valueData,
			meta = meta,
		})

		outputTable[k] = value

		for k2 in pairs(valueData.dependencySet) do
			valueData.dependencyValues[k2] = k2:get(false)

			self.dependencySet[k2] = true
			k2.dependentSet[self] = true
		end
	end

	for _, list in pairs(oldValueCache) do
		for _, item in ipairs(list) do
			local value = item.value
			local meta = item.meta

			local success, result = xpcall(self._destructor or cleanup, parseError, value, meta)
			if not success then
				logErrorNonFatal("forValuesDestructorError", result)
			end

			flag = true
		end

		table.clear(list)
	end

	self._outputTable = outputTable

	return flag
end

local function ForValues(inputTable, processor, destructor)
	local isFunction = inputTable.type == "State" and typeof(inputTable.get) == "function"

	local self = setmetatable({
		type = "State",
		kind = "ForValues",
		dependencySet = {},

		dependentSet = setmetatable({}, v2),
		_oldDependencySet = {},

		_processor = processor,
		_destructor = destructor,
		_inputIsState = isFunction,
		_inputTable = inputTable,
		_outputTable = {},
		_valueCache = {},
		_oldValueCache = {},
	}, v)

	initDependency(self)
	self:update()

	return self
end

return ForValues