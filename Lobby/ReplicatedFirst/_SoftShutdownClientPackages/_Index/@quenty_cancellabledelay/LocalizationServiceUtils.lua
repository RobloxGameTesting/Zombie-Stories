local loaded = require(script.Parent.loader).load(script)

local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local Promise = loaded("Promise")

local LocalizationServiceUtils = {}

function LocalizationServiceUtils.promiseTranslator(p)
	local promise = Promise.spawn(function(callback, callback2)
		local translator
		local success, result = pcall(function()
			translator = LocalizationService:GetTranslatorForPlayerAsync(p)
		end)

		if not success then
			callback2(result or "Failed to GetTranslatorForPlayerAsync")
			return
		end

		if translator then
			assert(typeof(translator) == "Instance", "Bad translator")
			callback(translator)
			return
		end

		callback2("Translator was not returned")
	end)

	local duration = 20
	if RunService:IsStudio() then
		duration = 0.5
	end

	task.delay(duration, function()
		if not promise:IsPending() then
			return
		end
		promise:Reject(
			("GetTranslatorForPlayerAsync is still pending after %f, using local table"):format(duration)
		)
	end)

	return promise:Catch(function(kind)
		if kind ~= "Publishing the game is required to use GetTranslatorForPlayerAsync API." then
			warn(("[LocalizationServiceUtils.promiseTranslator] - %s"):format(tostring(kind)))
		end

		local translator = LocalizationService:GetTranslatorForPlayer(p)
		return translator
	end)
end

return LocalizationServiceUtils