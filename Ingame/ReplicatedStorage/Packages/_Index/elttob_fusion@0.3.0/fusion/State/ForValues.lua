-- 5 of 5 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local For = require(Package.State.For)
local Value = require(Package.State.Value)
local Computed = require(Package.State.Computed)
local ForTypes = require(Package.State.For.ForTypes)

local parseError = require(Package.Logging.parseError)

local doCleanup = require(Package.Memory.doCleanup)

local SUB_OBJECT_META = {
	__index = {
		roamKeys = true,
		roamValues = false,
		invalidateInputKey = function(_) end,
		invalidateInputValue = function(self)
			self._inputValueState:set(self.inputValue)
		end,
		useOutputPair = function(self, callback)
			return self.inputKey, callback(self._outputValueState)
		end,
	},
}

local function SubObject(scope, initialKey, initialValue, processor)
	local self = {}
	self.maybeScope = scope
	self.inputKey = initialKey
	self.inputValue = initialValue
	self._inputValueState = Value(scope, initialValue)
	self._processor = processor
	self._outputValueState = Computed(scope, function(use, scope)
		local inputValue = use(self._inputValueState)
		local ok, outputValue = xpcall(self._processor, parseError, use, scope, inputValue)
		if ok then
			return outputValue
		end

		outputValue.context = `while processing value {tostring(inputValue)}`
		External.logErrorNonFatal("callbackError", outputValue)
		doCleanup(scope)
		table.clear(scope)
		return nil
	end)

	return setmetatable(self, SUB_OBJECT_META)
end

local function ForValues(scope, inputTable, processor, destructor)
	if typeof(inputTable) == "function" then
		External.logError(
			"scopeMissing",
			nil,
			"ForValues",
			"myScope:ForValues(inputTable, function(scope, use, value) ... end)"
		)
	elseif destructor ~= nil then
		External.logWarn("destructorRedundant", "ForValues")
	end
	return For(scope, inputTable, function(scope, initialKey, initialValue)
		return SubObject(scope, initialKey, initialValue, processor)
	end)
end

return ForValues