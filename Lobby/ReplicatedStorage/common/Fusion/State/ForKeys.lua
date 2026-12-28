local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Types = require(Package.Types)
local captureDependencies = require(Package.Dependencies.captureDependencies)
local initDependency = require(Package.Dependencies.initDependency)
local useDependency = require(Package.Dependencies.useDependency)
local parseError = require(Package.Logging.parseError)
local logErrorNonFatal = require(Package.Logging.logErrorNonFatal)
local logError = require(Package.Logging.logError)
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
	local oldInputTable = self._oldInputTable
	local outputTable = self._outputTable

	local keyOIMap = self._keyOIMap
	local keyIOMap = self._keyIOMap
	local meta = self._meta

	local flag = false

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
		local v4 = self._keyData[k]

		if v4 == nil then
			v4 = {
				dependencySet = setmetatable({}, v2),
				oldDependencySet = setmetatable({}, v2),
				dependencyValues = setmetatable({}, v2),
			}
			self._keyData[k] = v4
		end

		local flag2 = oldInputTable[k] == nil

		if flag2 == false then
			for k2, dependencyValue in pairs(v4.dependencyValues) do
				if dependencyValue ~= k2:get(false) then
					flag2 = true
					break
				end
			end
		end

		if flag2 then
			v4.oldDependencySet, v4.dependencySet = v4.dependencySet, v4.oldDependencySet
			table.clear(v4.dependencySet)

			local success, v5, v6 = captureDependencies(
				v4.dependencySet,
				self._processor,
				k
			)

			if success then
				if self._destructor == nil and (needsDestruction(v5) or needsDestruction(v6)) then
					logWarn("destructorNeededForKeys")
				end

				local entry = keyOIMap[v5]
				local entry2 = keyIOMap[k]

				if entry ~= k and v[entry] ~= nil then
					logError("forKeysKeyCollision", nil, tostring(v5), tostring(entry), tostring(v5))
				end

				if entry2 ~= v5 and keyOIMap[entry2] == k then
					local entry3 = meta[entry2]

					local success2, result = xpcall(self._destructor or cleanup, parseError, entry2, entry3)
					if not success2 then
						logErrorNonFatal("forKeysDestructorError", result)
					end

					keyOIMap[entry2] = nil
					outputTable[entry2] = nil
					meta[entry2] = nil
				end

				oldInputTable[k] = v3
				meta[v5] = v6
				keyOIMap[v5] = k
				keyIOMap[k] = v5
				outputTable[v5] = v3

				flag = true
			else
				v4.oldDependencySet, v4.dependencySet = v4.dependencySet, v4.oldDependencySet

				logErrorNonFatal("forKeysProcessorError", v5)
			end
		end

		for k2 in pairs(v4.dependencySet) do
			v4.dependencyValues[k2] = k2:get(false)

			self.dependencySet[k2] = true
			k2.dependentSet[self] = true
		end
	end

	for k, key in pairs(keyOIMap) do
		if v[key] == nil then
			local entry = meta[k]

			local success, result = xpcall(self._destructor or cleanup, parseError, k, entry)
			if not success then
				logErrorNonFatal("forKeysDestructorError", result)
			end

			oldInputTable[key] = nil
			meta[k] = nil
			keyOIMap[k] = nil
			keyIOMap[key] = nil
			outputTable[k] = nil
			self._keyData[key] = nil

			flag = true
		end
	end

	return flag
end

local function ForKeys(inputTable, processor, destructor)
	local isFunction = inputTable.type == "State" and typeof(inputTable.get) == "function"

	local self = setmetatable({
		type = "State",
		kind = "ForKeys",
		dependencySet = {},

		dependentSet = setmetatable({}, v2),
		_oldDependencySet = {},

		_processor = processor,
		_destructor = destructor,
		_inputIsState = isFunction,
		_inputTable = inputTable,
		_oldInputTable = {},
		_outputTable = {},
		_keyOIMap = {},
		_keyIOMap = {},
		_keyData = {},
		_meta = {},
	}, v)

	initDependency(self)
	self:update()

	return self
end

return ForKeys