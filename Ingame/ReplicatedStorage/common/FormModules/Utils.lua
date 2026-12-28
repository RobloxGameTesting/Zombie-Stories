local DataStoreService = game:GetService("DataStoreService")

local parent = script.Parent
local Config = require(parent.Config)

local replacements = {
	["\\n"] = "\n",
	["&nbsp;"] = "",
	["&amp;"] = "&",
	["&lt;"] = "<",
	["&gt;"] = ">",
	["&quot;"] = '"',
	["&apos;"] = "'",
	["&#(%d+);"] = function(p: number): string
		return string.char(p)
	end,
}

local function sanitizeEncodedHtml(value, p)
	local text = value

	for pattern, replacement in pairs(replacements) do
		if p then
			text = string.gsub(text, p .. pattern, replacement)
		end
		text = string.gsub(text, pattern, replacement)
	end

	text = string.gsub(text, "\\u%x%x%x%x", function(text): string
		local text2 = string.sub(text, 3)
		return utf8.char("0x" .. text2)
	end)

	text = string.gsub(text, "\160", "")
	text = string.gsub(text, "\194", " ")

	return text
end

local function isValidFormId(text): boolean
	if text == nil or typeof(text) ~= "string" then
		return false
	end

	local result = string.len(text)
	if result == 0 or result > 128 then
		return false
	end

	return true
end

local function isRenderedContentEqual(text, value: string?): boolean
	text = string.gsub(text, "</?[biu]>", "")
	return (text or "") == (value or "")
end

local dict = {}
local function throttleRequest(key, key2): boolean
	local v = dict[key]
	local now = time()
	if v then
		local entry = v[key2]
		local rateLimit = Config.RateLimits[key2]

		if entry and rateLimit > now - entry then
			return true
		end
	else
		v = {}
		dict[key] = v
	end

	v[key2] = now
	return false
end

local dataStore
local function getDataStore() -- 2 equivalent calls inferred from this helper
	assert(Config.AllowMultipleResponses == false)

	if dataStore == nil then
		dataStore = DataStoreService:GetDataStore(Config.DataStoreName)
	end

	return dataStore
end

local byUserId = {}
local function hasPlayerResponded(player, key): boolean
	assert(Config.AllowMultipleResponses == false)

	local userId = player.UserId
	local v = byUserId[userId]

	if v == nil then
		local dataStore = getDataStore() -- inferred equivalent call
		v = dataStore:GetAsync(userId)
		byUserId[userId] = v
	end

	return v ~= nil and v[key] ~= nil
end

local function setPlayerFormResponse(player, key, value)
	assert(Config.AllowMultipleResponses == false)

	local userId = player.UserId
	local v = byUserId[userId]

	if v == nil then
		v = {}
		byUserId[userId] = v
	end

	v[key] = value
end

local function savePlayerFormReponses(player)
	assert(Config.AllowMultipleResponses == false)

	local userId = player.UserId
	local value = byUserId[userId]

	if value ~= nil then
		local dataStore = getDataStore() -- inferred equivalent call
		dataStore:SetAsync(userId, value, { userId })
	end
end

return {
	SanitizeEncodedHtml = sanitizeEncodedHtml,
	IsValidFormId = isValidFormId,
	IsRenderedContentEqual = isRenderedContentEqual,
	ThrottleRequest = throttleRequest,
	HasPlayerResponded = hasPlayerResponded,
	SetPlayerFormResponse = setPlayerFormResponse,
	SavePlayerFormResponses = savePlayerFormReponses,
}