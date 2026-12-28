local loaded = require(script.Parent.loader).load(script)

local Players = game:GetService("Players")

local Promise = loaded("Promise")

local PlayerThumbnailUtils = {}

function PlayerThumbnailUtils.promiseUserThumbnail(userId, thumbnailType, thumbnailSize)
	assert(type(userId) == "number", "Bad userId")
	thumbnailType = thumbnailType or Enum.ThumbnailType.HeadShot
	thumbnailSize = thumbnailSize or Enum.ThumbnailSize.Size100x100

	local promise
	promise = Promise.spawn(function(callback, callback2)
		local count = 0
		repeat
			count += 1
			local thumbnail, isReady
			local success, result = pcall(function()
				thumbnail, isReady = Players:GetUserThumbnailAsync(userId, thumbnailType, thumbnailSize)
			end)

			if not success then
				return callback2(result)
			end

			if isReady then
				return callback(thumbnail)
			end
			task.wait(0.05)
		until count >= 5 or not promise:IsPending()
		callback2()
	end)

	return promise
end

function PlayerThumbnailUtils.promiseUserName(userId)
	assert(type(userId) == "number", "Bad userId")

	local promise
	promise = Promise.spawn(function(callback, callback2)
		local count = 0
		repeat
			count += 1
			local name
			local success, result = pcall(function()
				name = Players:GetNameFromUserIdAsync(userId)
			end)

			if not success then
				return callback2(result)
			end

			if type(name) == "string" then
				return callback(name)
			end
			task.wait(0.05)
		until count >= 5 or not promise:IsPending()
		callback2()
	end)

	return promise
end

return PlayerThumbnailUtils