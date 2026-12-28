local Network = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local statesByName = {}
local byName = {}

local isStudio = RunService:IsStudio()
local isServer = RunService:IsServer()

local object
local function GetParamString(...): string
	local args = table.pack(...)
	local n = math.min(10, args.n)

	for i = 1, n do
		local arg = args[i]
		local typeName = typeof(args[i])

		if typeName == "string" then
			args[i] = string.format("%q[%d]", #arg <= 18 and arg or arg:sub(1, 15) .. "...", #arg)
		elseif typeName == "Instance" then
			local success, result = pcall(function() return arg.ClassName end)
			args[i] = success and string.format("%s<%s>", typeName, result) or typeName
		else
			args[i] = typeName
		end
	end

	return table.concat(args, ", ", 1, n) .. (n < args.n and string.format(", ... (%d more)", args.n - n) or "")
end

local handlerSet = {}

local count = 0
local functions, events

if isServer then
	local communication = Instance.new("Folder", ReplicatedStorage)
	communication.Name = "Communication"
	functions = Instance.new("Folder", communication)
	functions.Name = "Functions"
	events = Instance.new("Folder", communication)
	events.Name = "Events"
else
	local communication = ReplicatedStorage:WaitForChild("Communication")
	functions = communication:WaitForChild("Functions")
	events = communication:WaitForChild("Events")
end

local bindableEvent = Instance.new("BindableEvent")

function FastSpawn(callback, ...)
	coroutine.wrap(function(...)
		bindableEvent.Event:Wait()
		callback(...)
	end)(...)

	bindableEvent:Fire()
end

function YieldThread()
	return (function(...)
		bindableEvent.Event:Wait()
		return ...
	end)(coroutine.yield())
end

function ResumeThread(thread, ...)
	coroutine.resume(thread, ...)
	bindableEvent:Fire()
end

function SafeInvokeCallback(p, ...)
	local done = false
	local thread
	local thread2
	local args

	local function finish(...)
		if not done then
			done = true
			args = table.pack(...)

			if thread2 then
				ResumeThread(thread2)
			end
		end
	end

	FastSpawn(function(...)
		thread = coroutine.running()
		finish(true, p.Callback(...))
	end, ...)

	if not done then
		local v = isServer and ...
		coroutine.wrap(function()
			while not done and coroutine.status(thread) ~= "dead" and (not isServer or v.Parent == Players) do
				wait(0.5)
			end

			finish(false)
		end)()
	end

	if not done then
		thread2 = coroutine.running()
		YieldThread()
	end

	return unpack(args)
end

function SafeInvoke(value, handler, ...)
	local thread = coroutine.running()
	local flag = false
	local list

	coroutine.wrap(function(...)
		if isServer then
			list = table.pack(pcall(function(...) return handler.Remote:InvokeClient(...) end, ...))
		else
			list = table.pack(pcall(function(...) return handler.Remote:InvokeServer(...) end, ...))
		end

		if not flag then
			flag = true
			ResumeThread(thread)
		end
	end)(...)

	if typeof(value) == "number" then
		delay(value, function()
			if not flag then
				flag = true
				ResumeThread(thread)
			end
		end)
	end

	YieldThread()

	if list and list[1] == true and list[2] == true then
		return true, unpack(list, 3)
	end

	return false
end

function SafeFireEvent(p, ...)
	local callbacks = p.Callbacks
	local count = #callbacks

	while count > 0 do
		local running = true

		FastSpawn(function(...)
			while running and count > 0 do
				local callback = callbacks[count]
				count -= 1

				callback(...)
			end
		end, ...)

		running = false
	end
end

function WaitForChild(folder, childName)
	local child = folder:FindFirstChild(childName)

	if not child then
		local thread = coroutine.running()
		local childAddedConnection

		childAddedConnection = folder.ChildAdded:Connect(function(child2)
			if child2.Name == childName then
				childAddedConnection:Disconnect()
				child = child2
				ResumeThread(thread)
			end
		end)

		YieldThread()
	end

	return child
end

function GetEventHandler(name)
	local state = statesByName[name]
	if state then
		return state
	end

	local state2 = {
		Name = name,
		Folder = events,
		Callbacks = {},
		IncomingQueueErrored = nil,
	}

	statesByName[name] = state2

	if isServer then
		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = state2.Name
		remoteEvent.Parent = state2.Folder

		state2.Remote = remoteEvent
	else
		FastSpawn(function()
			state2.Queue = {}

			local remote = WaitForChild(state2.Folder, state2.Name)
			state2.Remote = remote

			if #state2.Callbacks == 0 then
				state2.IncomingQueue = {}
			end

			remote.OnClientEvent:Connect(function(...)
				if state2.IncomingQueue then
					if #state2.IncomingQueue >= 2048 then
						if not state2.IncomingQueueErrored then
							state2.IncomingQueueErrored = true
							FastSpawn(
								error,
								string.format("Exhausted remote invocation queue for %s", remote:GetFullName()),
								-1
							)

							delay(1, function()
								state2.IncomingQueueErrored = nil
							end)
						end

						if #state2.IncomingQueue >= 8172 then
							table.remove(state2.IncomingQueue, 1)
						end
					end

					count += 1
					table.insert(state2.IncomingQueue, table.pack(count, state2, ...))
					return
				end

				SafeFireEvent(state2, ...)
			end)

			if not isStudio then
				remote.Name = ""
			end

			for _, fn in pairs(state2.Queue) do
				fn()
			end

			state2.Queue = nil
		end)
	end

	return state2
end

function GetFunctionHandler(name)
	local entry = byName[name]
	if entry then
		return entry
	end

	local v = {
		Name = name,
		Folder = functions,
		Callback = nil,
		IncomingQueueErrored = nil,
	}

	byName[name] = v

	if isServer then
		local remoteFunction = Instance.new("RemoteFunction")
		remoteFunction.Name = v.Name
		remoteFunction.Parent = v.Folder

		v.Remote = remoteFunction
	else
		FastSpawn(function()
			v.Queue = {}

			local remote = WaitForChild(v.Folder, v.Name)
			v.Remote = remote

			v.IncomingQueue = {}
			v.OnClientInvoke = function(...)
				if not v.Callback then
					if #v.IncomingQueue >= 2048 then
						if not v.IncomingQueueErrored then
							v.IncomingQueueErrored = true
							FastSpawn(
								error,
								string.format("Exhausted remote invocation queue for %s", remote:GetFullName()),
								-1
							)

							delay(1, function()
								v.IncomingQueueErrored = nil
							end)
						end

						if #v.IncomingQueue >= 8172 then
							table.remove(v.IncomingQueue, 1)
						end
					end

					count += 1
					local v2 = table.pack(count, v, coroutine.running())

					table.insert(v.IncomingQueue, v2)
					YieldThread()
				end

				return SafeInvokeCallback(v, ...)
			end

			if not isStudio then
				remote.Name = ""
			end

			for _, fn in pairs(v.Queue) do
				fn()
			end

			v.Queue = nil
		end)
	end

	return v
end

function AddToQueue(handler, callback, flag)
	if handler.Remote then
		return callback()
	end

	handler.Queue[#handler.Queue + 1] = callback

	if flag then
		delay(5, function()
			if not handler.Remote then
				warn(debug.traceback(("Infinite yield possible on '%s:WaitForChild(\"%s\")'"):format(
					handler.Folder:GetFullName(),
					handler.Name
				)))
			end
		end)
	end
end

function ExecuteDeferredHandlers()
	local previousHandlerSet = handlerSet
	local list = {}

	handlerSet = {}

	for k in pairs(previousHandlerSet) do
		local incomingQueue = k.IncomingQueue
		k.IncomingQueue = nil

		table.move(incomingQueue, 1, #incomingQueue, #list + 1, list)
	end

	table.sort(list, function(a, b) return a[1] < b[1] end)

	for _, list2 in ipairs(list) do
		local item = list2[2]

		if item.Callbacks then
			SafeFireEvent(item, unpack(list2, 3))
		else
			ResumeThread(list2[3])
		end
	end
end

local functions2 = {
	MatchParams = function(name, matchParams)
		matchParams = { unpack(matchParams) }
		local start = 1

		for k, text in pairs(matchParams) do
			local v = type(text) == "string" and string.split(text, "|") or text

			local matchParam = {}
			local str = ""

			for _, v2 in pairs(v) do
				local text2 = v2:gsub("^%s+", ""):gsub("%s+$", "")

				str ..= (#str > 0 and " or " or "") .. text2
				matchParam[text2:lower()] = true
			end

			matchParam._string = str
			matchParams[k] = matchParam
		end

		if isServer then
			start = 2
			table.insert(matchParams, 1, false)
		end

		local function MatchParams(callback, ...)
			local args = table.pack(...)

			if args.n > #matchParams then
				if isStudio then
					warn(("[Network] Invalid number of parameters to %s (%s expected, got %s)"):format(
						name,
						#matchParams - start + 1,
						args.n - start + 1
					))
				end
				return
			end

			for i = start, #matchParams do
				local typeName = typeof(args[i])
				local matchParam = matchParams[i]

				if not matchParam[typeName:lower()] and not matchParam.any then
					if isStudio then
						warn(("[Network] Invalid parameter %d to %s (%s expected, got %s)"):format(
							i - start + 1,
							name,
							matchParam._string,
							typeName
						))
					end
					return
				end
			end

			return callback(...)
		end

		return MatchParams
	end,
}

function combineFn(handler, list, ...)
	local args = { ... }

	if typeof(list) == "table" then
		local v = list
		list = list[1]

		if v.MatchParams then
			table.insert(args, (functions2.MatchParams(handler.Name, v.MatchParams)))
		end
	end

	local function NetworkHandler(...)
		if object then
			table.insert(object[...][handler.Remote].dataIn, GetParamString(select(2, ...)))
		end

		local count = 1

		local function runMiddleware(index, ...)
			if index ~= count then
				return
			end

			count += 1

			if index <= #args then
				return args[index](function(...) return runMiddleware(index + 1, ...) end, ...)
			end

			return list(...)
		end

		return runMiddleware(1, ...)
	end

	return NetworkHandler
end

function Network:BindEvents(p, items)
	if typeof(p) == "table" then
		items = p
		p = nil
	end

	for k, item in pairs(items) do
		local eventHandler = GetEventHandler(k)
		if not eventHandler then
			error(("Tried to bind callback to non-existing RemoteEvent %q"):format(k))
		end

		eventHandler.Callbacks[#eventHandler.Callbacks + 1] = combineFn(eventHandler, item, p)

		if isServer then
			eventHandler.Remote.OnServerEvent:Connect(function(...)
				SafeFireEvent(eventHandler, ...)
			end)
		elseif eventHandler.IncomingQueue then
			handlerSet[eventHandler] = true
		end
	end

	ExecuteDeferredHandlers()
end

function Network:BindFunctions(p, items)
	if typeof(p) == "table" then
		items = p
		p = nil
	end

	for k, item in pairs(items) do
		local functionHandler = GetFunctionHandler(k)
		if not functionHandler then
			error(("Tried to bind callback to non-existing RemoteFunction %q"):format(k))
		end

		if functionHandler.Callback then
			error(("Tried to bind multiple callbacks to the same RemoteFunction (%s)"):format(functionHandler.Remote:GetFullName()))
		end

		functionHandler.Callback = combineFn(functionHandler, item, p)

		if isServer then
			functionHandler.Remote.OnServerInvoke = function(...)
				return SafeInvokeCallback(functionHandler, ...)
			end
		elseif functionHandler.IncomingQueue then
			handlerSet[functionHandler] = true
		end
	end

	ExecuteDeferredHandlers()
end

if isServer then
	function HandlerFireClient(eventHandler, player, ...)
		if object then
			table.insert(object[player][eventHandler.Remote].dataOut, GetParamString(...))
		end

		return eventHandler.Remote:FireClient(player, ...)
	end

	function Network:GetPlayers()
		return Players:GetPlayers()
	end

	function Network:GetPlayerPosition(player)
		return player and player.Character and player.Character.PrimaryPart and player.Character.PrimaryPart.Position
			or nil
	end

	function Network:FireClient(player, name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		HandlerFireClient(eventHandler, player, ...)
	end

	function Network:FireAllClients(name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		for _, player in pairs(self:GetPlayers()) do
			HandlerFireClient(eventHandler, player, ...)
		end
	end

	function Network:FireOtherClients(player, name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		for _, player2 in pairs(self:GetPlayers()) do
			if player2 ~= player then
				HandlerFireClient(eventHandler, player2, ...)
			end
		end
	end

	function Network:FireOtherClientsWithinDistance(player, maxDistance, name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		local playerPosition = self:GetPlayerPosition(player)
		if not playerPosition then
			return
		end

		for _, player2 in pairs(self:GetPlayers()) do
			if player2 ~= player then
				local playerPosition2 = self:GetPlayerPosition(player2)

				if playerPosition2 and (playerPosition - playerPosition2).Magnitude <= maxDistance then
					HandlerFireClient(eventHandler, player2, ...)
				end
			end
		end
	end

	function Network:FireAllClientsWithinDistance(p, maxDistance, name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		for _, player in pairs(self:GetPlayers()) do
			local playerPosition = self:GetPlayerPosition(player)

			if playerPosition and (p - playerPosition).Magnitude <= maxDistance then
				HandlerFireClient(eventHandler, player, ...)
			end
		end
	end

	function Network:InvokeClientWithTimeout(value, seconds, name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		return SafeInvoke(value, eventHandler, seconds, ...)
	end

	function Network:InvokeClient(...)
		return self:InvokeClientWithTimeout(60, ...)
	end

	function Network.LogTraffic(p, ...)
		FastSpawn(p.LogTrafficAsync, p, ...)
	end

	function Network:LogTrafficAsync(p: number, callback)
		callback = callback or warn

		if object then return end
		callback("Logging Network Traffic...")

		object = setmetatable({}, {
			__index = function(self, key)
				self[key] = setmetatable({}, {
					__index = function(self, key)
						self[key] = { dataIn = {}, dataOut = {} }
						return self[key]
					end,
				})
				return self[key]
			end,
		})

		local startTime = os.clock()
		wait(p)
		local elapsed = os.clock() - startTime

		local object2 = object
		object = nil

		for k, v in pairs(object2) do
			local sum = 0
			local sum2 = 0

			for _, v2 in pairs(v) do
				sum += #v2.dataIn
				sum2 += #v2.dataOut
			end

			callback(string.format("Player '%s', total received/sent: %d/%d", k.Name, sum, sum2))

			for k2, v2 in pairs(v) do
				local dataIn = v2.dataIn
				if #dataIn > 0 then
					callback(string.format("   %s %s: %d (%.2f/s)", "FireServer", k2.Name, #dataIn, #dataIn / elapsed))

					local len = math.min(#dataIn, 3)
					for i = 1, len do
						local rounded = math.floor((i - 1) / math.max(1, len - 1) * (#dataIn - 1) + 1 + 0.5)
						callback(string.format("      %d: %s", rounded, dataIn[rounded]))
					end
				end

				local dataOut = v2.dataOut
				if #dataOut > 0 then
					callback(string.format("   %s %s: %d (%.2f/s)", "FireClient", k2.Name, #dataOut, #dataOut / elapsed))

					local len = math.min(#dataOut, 3)
					for i = 1, len do
						local rounded = math.floor((i - 1) / math.max(1, len - 1) * (#dataOut - 1) + 1 + 0.5)
						callback(string.format("      %d: %s", rounded, dataOut[rounded]))
					end
				end
			end
		end
	end
else
	events.ChildAdded:Connect(function(child) GetEventHandler(child.Name) end)
	for _, child in pairs(events:GetChildren()) do
		GetEventHandler(child.Name)
	end

	functions.ChildAdded:Connect(function(child) GetFunctionHandler(child.Name) end)
	for _, child in ipairs(functions:GetChildren()) do
		GetFunctionHandler(child.Name)
	end

	function Network:FireServer(name, ...)
		local eventHandler = GetEventHandler(name)
		if not eventHandler then
			error(("'%s' is not a valid RemoteEvent"):format(name))
		end

		if eventHandler.Remote then
			eventHandler.Remote:FireServer(...)
		else
			local args = table.pack(...)

			AddToQueue(eventHandler, function()
				eventHandler.Remote:FireServer(unpack(args))
			end, true)
		end
	end

	function Network:InvokeServerWithTimeout(value, name, ...)
		local functionHandler = GetFunctionHandler(name)
		if not functionHandler then
			error(("'%s' is not a valid RemoteFunction"):format(name))
		end

		if not functionHandler.Remote then
			local thread = coroutine.running()

			AddToQueue(functionHandler, function()
				ResumeThread(thread)
			end, true)

			YieldThread()
		end

		local list = table.pack(SafeInvoke(value, functionHandler, ...))
		assert(list[1] == true, "InvokeServer error")

		return unpack(list, 2)
	end

	function Network:InvokeServer(name, ...)
		return self:InvokeServerWithTimeout(nil, name, ...)
	end
end

local object2 = setmetatable({}, {
	__index = function(self, key)
		self[key] = {}
		return self[key]
	end,
	__mode = "k",
})
local object3 = setmetatable({}, {
	__index = function(self, key)
		self[key] = {}
		return self[key]
	end,
	__mode = "k",
})

local set = {
	"number", "string", "boolean", "nil",
	"Vector2", "Vector3", "CFrame",
	"Color3", "BrickColor",
	"UDim2", "UDim",
}

for _, key in ipairs(set) do
	set[key] = true
end

local function addEntry(value, player)
	local typeName = typeof(value)

	if not set[typeName] then
		error(string.format("Invalid value passed to Network:Pack (values of type %s are not supported)", typeName))
	end

	if typeName == "boolean" or typeName == "nil" or value == "" then
		return value
	elseif typeName == "string" and #value > 64 then
		return "\0" .. value
	end

	local list = object2[player]
	local item = list[value]

	if not item then
		if #list < 32 then
			local v = #list + 1
			item = { char = string.char(v), value = value, last = 0 }

			list[v] = item
			list[value] = item
		else
			for _, item2 in ipairs(list) do
				if not item or item2.last < item.last then
					item = item2
				end
			end

			list[item.value] = nil
			list[value] = item

			item.value = value
		end

		if isServer then
			Network:FireClient(player, "SetPackedValue", item.char, item.value)
		else
			Network:FireServer("SetPackedValue", item.char, item.value)
		end
	end

	item.last = os.clock()

	return item.char
end

local function getEntry(text, player) -- 2 equivalent calls inferred from this helper
	local typeName = typeof(text)
	if typeName ~= "string" or text == "" then
		return text
	end

	local byte = string.byte(text, 1)
	if byte == 0 then
		return string.sub(text, 2)
	end

	return object3[player][byte]
end

if isServer then
	function Network:Pack(value, player)
		assert(typeof(player) == "Instance" and player:IsA("Player"), "client is not a player")
		return addEntry(value, player)
	end

	function Network:Unpack(text, player)
		assert(typeof(player) == "Instance" and player:IsA("Player"), "client is not a player")
		return getEntry(text, player) -- inferred equivalent call
	end

	Network:BindEvents({
		SetPackedValue = function(player, text, value)
			if typeof(text) ~= "string" or #text ~= 1 then
				return player:Kick()
			end

			local byte = string.byte(text)
			if byte < 1 or byte > 32 then
				return player:Kick()
			end

			local typeName = typeof(value)
			if not set[typeName] or typeName == "string" and #value > 64 then
				return player:Kick()
			end

			object3[player][byte] = value
		end,
	})
else
	function Network:Pack(value)
		return addEntry(value, "Server")
	end

	function Network:Unpack(text)
		return getEntry(text, "Server") -- inferred equivalent call
	end

	Network:BindEvents({
		SetPackedValue = function(text, packedValue)
			object3.Server[string.byte(text)] = packedValue
		end,
	})
end

local dict = {
	Character = {},
	CharacterPart = {},
}

local dict2 = {}
local dict3 = {}

for k, _ in pairs(dict) do
	dict2[k] = {}
	dict3[k] = {}
end

function Network:AddReference(reference, kind, ...)
	local entry = dict[kind]
	assert(entry, "Invalid Reference Type")

	local data = {
		Type = kind,
		Reference = reference,
		Objects = { ... },
		Aliases = {},
	}

	dict2[kind][data.Reference] = data

	local v = dict3[kind]
	for _, object in ipairs(data.Objects) do
		local v2 = v[object] or {}
		v[object] = v2
		v = v2
	end

	v.__Data = data
end

function Network:AddReferenceAlias(key, key2, ...)
	local entry = dict[key2]
	assert(entry, "Invalid Reference Type")

	local data = dict2[key2][key]
	if not data then
		warn("Tried to add an alias to a non-existing reference")
		return
	end

	local args = { ... }
	data.Aliases[#data.Aliases + 1] = args

	local v = dict3[key2]
	for _, arg in ipairs(args) do
		local v2 = v[arg] or {}
		v[arg] = v2
		v = v2
	end

	v.__Data = data
end

function Network:RemoveReference(key, key2)
	local entry = dict[key2]
	assert(entry, "Invalid Reference Type")

	local entry2 = dict2[key2][key]
	if not entry2 then
		warn("Tried to remove a non-existing reference")
		return
	end

	dict2[key2][entry2.Reference] = nil

	local function rem(p, list, index) -- 2 equivalent calls inferred from this helper
		if index <= #list then
			local item = list[index]
			local entry = p[item]

			rem(entry, list, index + 1)

			if next(entry) == nil then
				p[item] = nil
			end
		elseif p.__Data == entry2 then
			p.__Data = nil
		end
	end

	local entry3 = dict3[entry2.Type]
	rem(entry3, entry2.Objects, 1) -- inferred equivalent call

	for _, alias in ipairs(entry2.Aliases) do
		rem(entry3, alias, 1) -- inferred equivalent call
	end
end

function Network:GetObject(key, key2)
	assert(dict[key2], "Invalid Reference Type")

	local entry = dict2[key2][key]
	if not entry then
		return nil
	end

	return unpack(entry.Objects)
end

function Network:GetReference(...)
	local args = { ... }

	local key = table.remove(args)
	assert(dict[key], "Invalid Reference Type")

	local v = dict3[key]
	for _, arg in ipairs(args) do
		v = v[arg]

		if not v then
			break
		end
	end

	local __data = v and v.__Data
	return __data and __data.Reference or nil
end

return Network