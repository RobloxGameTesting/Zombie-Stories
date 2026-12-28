local HttpService = game:GetService("HttpService")

local list = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, "a", "b", "c", "d", "e", "f" }
local random = Random.new()

local function RandomHex(count) -- 2 equivalent calls inferred from this helper
	local text = ""
	for _ = 1, count do
		text ..= list[random:NextInteger(1, 16)]
	end
	return text
end

local function fn(): string
	return string.format("%s4%s8%s%s", RandomHex(12), RandomHex(3), RandomHex(3), RandomHex(12)) -- inferred equivalent call
end

local function GetTimestamp(): string -- 1 equivalent call inferred from this helper
	local result = os.date("!*t")
	return ("%04d-%02d-%02dT%02d:%02d:%02d"):format(
		result.year, result.month, result.day, result.hour, result.min, result.sec
	)
end

local function TrySend(state, state2, items)
	if state.enabled then
		local success, result = pcall(HttpService.JSONEncode, HttpService, state2)
		if success then
			local success2, result2 = pcall(
				HttpService.PostAsync, HttpService, state.requestUrl, result, Enum.HttpContentType.ApplicationJson,
				true, items
			)
			if success2 then
				local success3, result3 = pcall(HttpService.JSONDecode, HttpService, result2)
				if success3 then
					return true, result3
				end
				return false, result3
			end

			local match = tonumber(result2:match("^HTTP (%d+)"))
			if match then
				if match >= 400 and match < 500 then
					warn(("Raven: HTTP %d in TrySend, JSON packet:"):format(match))
					warn(result)
					warn("Headers:")
					for k, item in pairs(items) do
						warn(k .. " " .. item)
					end
					warn("Response:")
					warn(result2)
					if match == 401 then
						warn("Please check the validity of your DSN.")
					end
				elseif match == 429 then
					warn("Raven: HTTP 429 Retry-After in TrySend, disabling SDK for this server.")

					state.enabled = false
				end
			end
			return false, result2
		end

		return false, result
	end

	return false, "SDK disabled."
end

local function SendEvent(state, state2, items)
	assert(type(state2) == "table")
	local timestamp = GetTimestamp() -- inferred equivalent call
	state2.event_id = fn()
	state2.timestamp = timestamp
	state2.logger = "server"
	state2.platform = "other"
	state2.sdk = {
		name = "raven-rbxlua",
		version = "1.0",
	}

	for k, value in pairs(state.config) do
		state2[k] = value
	end

	for k, item in pairs(items) do
		if k == "tags" and type(state2[k]) == "table" then
			for k2, v in pairs(item) do
				state2[k][k2] = v
			end
		else
			state2[k] = item
		end
	end

	local items2 = {
		Authorization = state.authHeader:format(timestamp),
	}

	local v, v2 = TrySend(state, state2, items2)
	return v, v2
end

local function StringTraceToTable(text)
	local entries = {}

	for match in text:gmatch("[^\n\r]+") do
		if not match:match("^Stack Begin$") and not match:match("^Stack End$") then
			local filename, lineno, match2 = match:match("^Script '(.-)', Line (%d+)%s?%-?%s?(.*)$")
			if filename and lineno and match2 then
				entries[#entries + 1] = {
					filename = filename,
					["function"] = match2 or "nil",
					lineno = lineno,
				}
			else
				return false, "invalid traceback"
			end
		end
	end

	if #entries == 0 then
		return false, "invalid traceback"
	end

	local entries2 = {}
	for i = #entries, 1, -1 do
		entries2[i] = entries[i]
	end

	return true, entries2
end

local Raven = {}

Raven.EventLevel = {
	Fatal = "fatal",
	Error = "error",
	Warning = "warning",
	Info = "info",
	Debug = "debug",
}

Raven.ExceptionType = {
	Server = "ServerError",
	Client = "ClientError",
}

function Raven.Client(p, dsn, config)
	local self = {}

	self.DSN = dsn

	local match, match2, match3, match4, match5, match6 = dsn:match("^([^:]+)://([^:]+):([^@]+)@([^/]+)(.*/)(.+)$")

	assert(match and match:lower():match("^https?$"), "invalid DSN: protocol not valid")
	assert(match2, "invalid DSN: public key not valid")
	assert(match3, "invalid DSN: secret key not valid")
	assert(match4, "invalid DSN: host not valid")
	assert(match5, "invalid DSN: path not valid")
	assert(match6, "invalid DSN: project ID not valid")

	self.requestUrl = ("%s://%s%sapi/%d/store/"):format(match, match4, match5, match6)
	self.authHeader = ("Sentry sentry_version=%d,sentry_timestamp=%s,sentry_key=%s,sentry_secret=%s,sentry_client=%s"):format(
		"7",
		"%s",
		match2,
		match3,
		("%s/%s"):format("raven-rbxlua", "1.0")
	)

	self.config = config or {}
	self.enabled = true

	return setmetatable(self, { __index = p })
end

function Raven:SendMessage(message, level, options)
	options = options or {}

	local state = {
		level = level or self.EventLevel.Info,
		message = message,
	}

	return SendEvent(self, state, options)
end

function Raven:SendException(client, value, frames, options)
	assert(type(client) == "string", "invalid exception type")
	options = options or {}

	local state = {
		type = client,
		value = value,
	}

	local filename

	if type(frames) == "string" then
		local stringTraceToTable, frames2 = StringTraceToTable(frames)
		if stringTraceToTable then
			state.stacktrace = { frames = frames2 }
			filename = frames2[#frames2].filename
		else
			warn(("Raven: Failed to convert string traceback to stacktrace: %s"):format(frames2))
			warn(frames)
		end
	elseif type(frames) == "table" then
		state.stacktrace = { frames = frames }
		filename = frames[#frames].filename
	end

	local state2 = {
		level = Raven.EventLevel.Error,
		exception = { state },
		culprit = filename,
	}

	return SendEvent(self, state2, options)
end

local function ScrubData(name, message, message2)
	message = message:gsub(name, "<Player>")
	local stringTraceToTable
	local v
	if message2 ~= nil then
		stringTraceToTable, v = StringTraceToTable(message2)
		if stringTraceToTable then
			for _, v2 in pairs(v) do
				v2.filename = v2.filename:gsub(name, "<Player>")
			end
		end
	else
		stringTraceToTable = true
	end

	if stringTraceToTable and message ~= "" then
		return true, message, v
	end
	return false, "invalid exception"
end

local object = setmetatable({}, { __mode = "k" })

function Raven:ConnectRemoteEvent(instance)
	assert(
		typeof(instance) == "Instance" and instance.ClassName == "RemoteEvent",
		"ConnectRemoteEvent did not receive RemoteEvent instance"
	)

	instance.OnServerEvent:Connect(function(player, message, message2)
		local v = object[player] or 5

		if v > 0 then
			if type(message) == "string" and (type(message2) == "string" or message2 == nil) then
				local scrubData, value, frames = ScrubData(player.Name, message, message2)
				if scrubData then
					v -= 1
					self:SendException(Raven.ExceptionType.Client, value, frames)
				else
					warn(("Raven: Player '%s' tried to send spoofed data, their ability to report errors has been disabled."):format(player.Name))
					warn("errorMessage:")
					warn(message)
					warn("traceback:")
					warn(message2)

					v = 0
				end
			else
				warn(("Raven: Player '%s' tried to send spoofed data, their ability to report errors has been disabled."):format(player.Name))
				warn("errorMessage:")
				warn(message)
				warn("traceback:")
				warn(message2)

				v = 0
			end
		end

		object[player] = v
	end)
end

return Raven