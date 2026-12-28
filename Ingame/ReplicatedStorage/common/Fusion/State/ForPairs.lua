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

	self._oldOutputTable, self._outputTable = self._outputTable, self._oldOutputTable

	local oldOutputTable = self._oldOutputTable
	local outputTable = self._outputTable
	table.clear(outputTable)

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

		local flag2 = oldInputTable[k] ~= v3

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

			local success, v5, v6, v7 = captureDependencies(
				v4.dependencySet,
				self._processor,
				k,
				v3
			)

			if success then
				if
					self._destructor == nil
					and (needsDestruction(v5) or needsDestruction(v6) or needsDestruction(v7))
				then
					logWarn("destructorNeededForPairs")
				end

				if outputTable[v5] ~= nil then
					local foundKey, entry
					for k2, v8 in pairs(keyIOMap) do
						if v8 == v5 then
							entry = v[k2]
							if entry ~= nil then
								foundKey = k2
								break
							end
						end
					end

					if foundKey ~= nil then
						logError(
							"forPairsKeyCollision",
							nil,
							tostring(v5),
							tostring(foundKey),
							tostring(entry),
							tostring(k),
							tostring(v3)
						)
					end
				end

				local oldOutput = oldOutputTable[v5]

				if oldOutput ~= v6 then
					local entry = meta[v5]
					if oldOutput ~= nil then
						local success2, result = xpcall(self._destructor or cleanup, parseError, v5, oldOutput, entry)
						if not success2 then
							logErrorNonFatal("forPairsDestructorError", result)
						end
					end

					oldOutputTable[v5] = nil
				end

				oldInputTable[k] = v3
				keyIOMap[k] = v5
				meta[v5] = v7
				outputTable[v5] = v6

				flag = true
			else
				v4.oldDependencySet, v4.dependencySet = v4.dependencySet, v4.oldDependencySet

				logErrorNonFatal("forPairsProcessorError", v5)
			end
		else
			local entry = keyIOMap[k]

			if outputTable[entry] ~= nil then
				local foundKey, entry2
				for k2, v5 in pairs(keyIOMap) do
					if entry == v5 then
						entry2 = v[k2]

						if entry2 ~= nil then
							foundKey = k2
							break
						end
					end
				end

				if foundKey ~= nil then
					logError(
						"forPairsKeyCollision",
						nil,
						tostring(entry),
						tostring(foundKey),
						tostring(entry2),
						tostring(k),
						tostring(v3)
					)
				end
			end

			outputTable[entry] = oldOutputTable[entry]
		end

		for k2 in pairs(v4.dependencySet) do
			v4.dependencyValues[k2] = k2:get(false)

			self.dependencySet[k2] = true
			k2.dependentSet[self] = true
		end
	end

	for k, oldOutput in pairs(oldOutputTable) do
		if outputTable[k] ~= oldOutput then
			local entry = meta[k]
			if oldOutput ~= nil then
				local success, result = xpcall(self._destructor or cleanup, parseError, k, oldOutput, entry)
				if not success then
					logErrorNonFatal("forPairsDestructorError", result)
				end
			end

			if outputTable[k] == nil then
				meta[k] = nil
				self._keyData[k] = nil
			end

			flag = true
		end
	end

	for k in pairs(oldInputTable) do
		if v[k] == nil then
			oldInputTable[k] = nil
			keyIOMap[k] = nil
		end
	end

	return flag
end

local function ForPairs(inputTable, processor, destructor)
	local isFunction = inputTable.type == "State" and typeof(inputTable.get) == "function"

	local self = setmetatable({
		type = "State",
		kind = "ForPairs",
		dependencySet = {},

		dependentSet = setmetatable({}, v2),
		_oldDependencySet = {},

		_processor = processor,
		_destructor = destructor,
		_inputIsState = isFunction,
		_inputTable = inputTable,
		_oldInputTable = {},
		_outputTable = {},
		_oldOutputTable = {},
		_keyIOMap = {},
		_keyData = {},
		_meta = {},
	}, v)

	initDependency(self)
	self:update()

	return self
end

return ForPairs