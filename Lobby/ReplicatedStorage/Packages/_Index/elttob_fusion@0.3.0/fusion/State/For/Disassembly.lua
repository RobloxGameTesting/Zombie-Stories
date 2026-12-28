-- 5 of 5 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local depend = require(Package.Graph.depend)

local peek = require(Package.State.peek)
local castToState = require(Package.State.castToState)
local ForTypes = require(Package.State.For.ForTypes)

local doCleanup = require(Package.Memory.doCleanup)
local deriveScope = require(Package.Memory.deriveScope)
local scopePool = require(Package.Memory.scopePool)

local nameOf = require(Package.Utility.nameOf)
local nicknames = require(Package.Utility.nicknames)

local class = {}
class.type = "Graph"
class.kind = "For.Disassembly"
class.timeliness = "lazy"

local METATABLE = table.freeze({ __index = class })

local function Disassembly(scope, inputTable, constructor)
	local createdAt = os.clock()
	local self = setmetatable({
		createdAt = createdAt,
		dependencySet = {},
		dependentSet = {},
		scope = scope,
		validity = "invalid",
		_inputTable = inputTable,
		_constructor = constructor,
		_subObjects = {},
	}, METATABLE)

	local function destroy()
		self.scope = nil
		for dependency in pairs(self.dependencySet) do
			dependency.dependentSet[self] = nil
		end
		for subObject in self._subObjects do
			if subObject.maybeScope ~= nil then
				doCleanup(subObject.maybeScope)
				subObject.maybeScope = nil
			end
		end
	end
	self.oldestTask = destroy
	nicknames[self.oldestTask] = "For (internal disassembler)"
	table.insert(scope, destroy)

	return self
end

function class:populate(use, output)
	local minArrayIndex = math.huge
	local maxArrayIndex = -math.huge
	local hasHoles = false
	for subObject in self._subObjects do
		local outputKey, outputValue = subObject:useOutputPair(use)
		if outputKey == nil or outputValue == nil then
			hasHoles = true
		elseif output[outputKey] ~= nil then
			External.logErrorNonFatal("forKeyCollision", nil, tostring(outputKey))
		else
			output[outputKey] = outputValue
			if typeof(outputKey) == "number" then
				minArrayIndex = math.min(minArrayIndex, outputKey)
				maxArrayIndex = math.max(maxArrayIndex, outputKey)
			end
		end
	end
	if hasHoles and minArrayIndex < maxArrayIndex then
		local moveToIndex = minArrayIndex
		for moveFromIndex = minArrayIndex, maxArrayIndex do
			local outputValue = output[moveFromIndex]
			if outputValue == nil then
				continue
			end

			output[moveFromIndex] = nil
			output[moveToIndex] = outputValue
			moveToIndex += 1
		end
	end
end

function class:_evaluate(): boolean
	local outerScope = self.scope
	local inputState = castToState(self._inputTable)
	if inputState ~= nil then
		if inputState.scope == nil then
			External.logError(
				"useAfterDestroy",
				nil,
				`The input {nameOf(inputState, "table")}`,
				"the For object that is watching it"
			)
		end
		depend(self, inputState)
	end

	local pendingPairs = {}
	for key, value in peek(self._inputTable) do
		pendingPairs[key] = value
	end

	local newSubObjects = {}

	for subObject in self._subObjects do
		local reused = false
		local oldInputKey = subObject.inputKey
		local oldInputValue = subObject.inputValue
		local newInputKey

		if not subObject.roamKeys and pendingPairs[oldInputKey] ~= nil then
			reused = true
			newInputKey = oldInputKey
		else
			for pendingKey, pendingValue in pendingPairs do
				reused = true
				newInputKey = pendingKey
				if subObject.roamValues or pendingValue == oldInputValue then
					break
				end
			end
		end

		if reused then
			local newInputValue = pendingPairs[newInputKey]
			newSubObjects[subObject] = true
			if newInputKey ~= oldInputKey then
				subObject.inputKey = newInputKey
				subObject:invalidateInputKey()
			end
			if newInputValue ~= oldInputValue then
				subObject.inputValue = newInputValue
				subObject:invalidateInputValue()
			end
			pendingPairs[newInputKey] = nil
		elseif subObject.maybeScope ~= nil then
			doCleanup(subObject.maybeScope)
			subObject.maybeScope = nil
		end
	end

	for pendingKey, pendingValue in pendingPairs do
		local subObject = self._constructor(deriveScope(outerScope), pendingKey, pendingValue)
		if subObject.maybeScope ~= nil then
			subObject.maybeScope = scopePool.giveIfEmpty(subObject.maybeScope)
		end
		newSubObjects[subObject] = true
	end

	self._subObjects = newSubObjects

	return true
end

table.freeze(class)
return Disassembly