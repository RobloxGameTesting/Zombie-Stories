local loaded = require(script.Parent.loader).load(script)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local JsonToLocalizationTable = loaded("JsonToLocalizationTable")
local PseudoLocalize = loaded("PseudoLocalize")
local LocalizationServiceUtils = loaded("LocalizationServiceUtils")
local Promise = loaded("Promise")
local Observable = loaded("Observable")
local Maid = loaded("Maid")
local Blend = loaded("Blend")
local Rx = loaded("Rx")

local JSONTranslator = {}
JSONTranslator.ClassName = "JSONTranslator"
JSONTranslator.__index = JSONTranslator

function JSONTranslator.new(...)
	local self = setmetatable({}, JSONTranslator)

	self._localizationTable = JsonToLocalizationTable.toLocalizationTable(...)
	self._englishTranslator = self._localizationTable:GetTranslator("en")
	self._fallbacks = {}

	if RunService:IsRunning() then
		self._promiseTranslator = LocalizationServiceUtils.promiseTranslator(Players.LocalPlayer)
	else
		self._promiseTranslator = Promise.resolved(self._englishTranslator)
	end

	if RunService:IsStudio() then
		PseudoLocalize.addToLocalizationTable(self._localizationTable, nil, "en")
	end

	return self
end

function JSONTranslator:GetLocalizationTable()
	return self._localizationTable
end

function JSONTranslator:PromiseLoaded()
	return self._promiseTranslator
end

function JSONTranslator:FallbackTo(translator)
	assert(translator, "Bad translator")
	assert(translator.FormatByKey, "Bad translator")

	table.insert(self._fallbacks, translator)
end

function JSONTranslator:PromiseFormatByKey(value, p)
	assert(self ~= JSONTranslator, "Construct a new version of this class to use it")
	assert(type(value) == "string", "Key must be a string")

	return self._promiseTranslator:Then(function()
		return self:FormatByKey(value, p)
	end)
end

function JSONTranslator:ObserveFormatByKey(value, items)
	assert(self ~= JSONTranslator, "Construct a new version of this class to use it")
	assert(type(value) == "string", "Key must be a string")

	local combinedLatest

	if items then
		local propertyObservables = {}
		for k, item in pairs(items) do
			propertyObservables[k] = Blend.toPropertyObservable(item) or Rx.of(item)
		end

		combinedLatest = Rx.combineLatest(propertyObservables)
	else
		combinedLatest = nil
	end

	return Observable.new(function(resolve)
		local maid = Maid.new()

		maid:GivePromise(self._promiseTranslator:Then(function()
			if combinedLatest then
				maid:GiveTask(combinedLatest:Subscribe(function(p)
					resolve:Fire(self:FormatByKey(value, p))
				end))
			else
				resolve:Fire(self:FormatByKey(value, nil))
			end
		end))

		return maid
	end)
end

function JSONTranslator:FormatByKey(value, p)
	assert(self ~= JSONTranslator, "Construct a new version of this class to use it")
	assert(type(value) == "string", "Key must be a string")

	if not RunService:IsRunning() then
		return self:_formatByKeyTestMode(value, p)
	end

	local clientTranslatorOrError = self:_getClientTranslatorOrError()

	local formatted
	local success, result = pcall(function()
		formatted = clientTranslatorOrError:FormatByKey(value, p)
	end)

	if success and not result then
		return formatted
	end

	if result then
		warn(result)
	else
		warn("Failed to localize '" .. value .. "'")
	end

	if clientTranslatorOrError.LocaleId ~= self._englishTranslator.LocaleId then
		local success2, result2 = pcall(function()
			formatted = self._englishTranslator:FormatByKey(value, p)
		end)

		if success2 and not result2 then
			return formatted
		end
	end

	return value
end

function JSONTranslator:_getClientTranslatorOrError()
	assert(self._promiseTranslator, "ClientTranslator is not initialized")

	if self._promiseTranslator:IsFulfilled() then
		return assert(self._promiseTranslator:Wait(), "Failed to get translator")
	end
	error("Translator is not yet acquired yet")
	return nil
end

function JSONTranslator:_formatByKeyTestMode(value, p)
	local en = self._localizationTable:GetTranslator("en")
	local formatted
	local success, result = pcall(function()
		formatted = en:FormatByKey(value, p)
	end)

	if success and not result then
		return formatted
	end

	for _, fallback in pairs(self._fallbacks) do
		local fallbackFormatted = fallback:FormatByKey(value, p)
		if fallbackFormatted then
			return fallbackFormatted
		end
	end

	if result then
		warn(result)
	else
		warn("Failed to localize '" .. value .. "'")
	end

	return value
end

function JSONTranslator:Destroy()
	self._localizationTable:Destroy()
	self._localizationTable = nil
	self._englishTranslator = nil
	self._promiseTranslator = nil

	setmetatable(self, nil)
end

return JSONTranslator