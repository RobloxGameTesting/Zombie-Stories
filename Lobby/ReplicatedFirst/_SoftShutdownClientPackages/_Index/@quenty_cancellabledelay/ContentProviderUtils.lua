local loaded = require(script.Parent.loader).load(script)

local ContentProvider = game:GetService("ContentProvider")

local Promise = loaded("Promise")

local ContentProviderUtils = {}

function ContentProviderUtils.promisePreload(contentIdList)
	assert(type(contentIdList) == "table", "Bad contentIdList")

	return Promise.spawn(function(callback, callback2)
		local success, result = pcall(function()
			ContentProvider:PreloadAsync(contentIdList)
		end)

		if not success then
			return callback2(result)
		end

		callback()
	end)
end

return ContentProviderUtils