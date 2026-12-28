-- 5 of 5 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local doCleanup = require(Package.Memory.doCleanup)

local For = require(Package.State.For)
local Value = require(Package.State.Value)
local Computed = require(Package.State.Computed)
local ForTypes = require(Package.State.For.ForTypes)

local parseError = require(Package.Logging.parseError)

local SUB_OBJECT_META = {
	__index = {
		roamKeys = false,
		roamValues = true,
		invalidateInputKey = function(self)
			self._inputKeyState:set(self.inputKey)
		end,
		invalidateInputValue = function(_) end,
		useOutputPair = function(self, callback)
			return callback(self._outputKeyState), self.inputValue
		end,
	},
}

local function SubObject(scope, initialKey, initialValue, processor)
	local self = {}
	self.maybeScope = scope
	self.inputKey = initialKey
	self.inputValue = initialValue
	self._inputKeyState = Value(scope, initialKey)
	self._processor = processor
	self._outputKeyState = Computed(scope, function(use, scope)
		local inputKey = use(self._inputKeyState)
		local ok, outputKey = xpcall(self._processor, parseError, use, scope, inputKey)
		if ok then
			return outputKey
		end

		outputKey.context = `while processing key {tostring(inputKey)}`
		External.logErrorNonFatal("callbackError", outputKey)
		doCleanup(scope)
		table.clear(scope)
		return nil
	end)

	return setmetatable(self, SUB_OBJECT_META)
end

local function ForKeys(scope, inputTable, processor, destructor)
	if typeof(inputTable) == "function" then
		External.logError(
			"scopeMissing",
			nil,
			"ForKeys",
			"myScope:ForKeys(inputTable, function(scope, use, key) ... end)"
		)
	elseif destructor ~= nil then
		External.logWarn("destructorRedundant", "ForKeys")
	end
	return For(scope, inputTable, function(scope, initialKey, initialValue)
		return SubObject(scope, initialKey, initialValue, processor)
	end)
end

return ForKeys