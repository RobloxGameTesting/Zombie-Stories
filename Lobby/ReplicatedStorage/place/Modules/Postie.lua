-- 13 of 15 functions are the same as in Postie in GameAnalytics 2.1.30 (BenSBk/postie, MIT) and take their names from there; others: 2 without a name

local httpService = game:GetService("HttpService")
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")

if not script:FindFirstChild("Sent") then
	local sent = Instance.new("RemoteEvent")
	sent.Name = "Sent"
	sent.Parent = script
end

if not script:FindFirstChild("Received") then
	local received = Instance.new("RemoteEvent")
	received.Name = "Received"
	received.Parent = script
end

local sent = script.Sent
local received = script.Received
local isServer = runService:IsServer()
local idToCallbackMap = {}
local listeners = {}

local function spawnNow(callback, ...)
	local bindable = Instance.new("BindableEvent")
	local arguments = table.pack(...)
	bindable.Event:Connect(function()
		callback(table.unpack(arguments, 1, arguments.n))
	end)
	bindable:Fire()
	bindable:Destroy()
end

local postie = {}

function postie.InvokeClient(id, player, timeout, ...)
	assert(isServer, "Postie.InvokeClient can only be called from the server")
	assert(typeof(id) == "string", "bad argument #1 to Postie.InvokeClient, expects string")
	assert(
		typeof(player) == "Instance" and player:IsA("Player"),
		"bad argument #2 to Postie.InvokeClient, expects Instance<Player>"
	)
	assert(typeof(timeout) == "number", "bad argument #3 to Postie.InvokeClient, expects number")
	local bindable = Instance.new("BindableEvent")
	local isResumed = false
	local pos = #listeners + 1

	local uuid = httpService:GenerateGUID(false)

	listeners[pos] = function(playerWhoFired, signalUuid, ...): boolean
		if playerWhoFired ~= player or signalUuid ~= uuid then return false end
		isResumed = true
		table.remove(listeners, pos)
		bindable:Fire(true, ...)
		return true
	end

	spawnNow(function()
		task.wait(timeout)
		if isResumed then return end
		table.remove(listeners, pos)
		bindable:Fire(false)
	end)

	sent:FireClient(player, id, uuid, ...)
	return bindable.Event:Wait()
end

function postie.InvokeServer(id, timeout, ...)
	assert(not isServer, "Postie.InvokeServer can only be called from the client")
	assert(typeof(id) == "string", "bad argument #1 to Postie.InvokeServer, expects string")
	assert(typeof(timeout) == "number", "bad argument #2 to Postie.InvokeServer, expects number")
	local bindable = Instance.new("BindableEvent")
	local isResumed = false
	local pos = #listeners + 1

	local uuid = httpService:GenerateGUID(false)

	listeners[pos] = function(signalUuid, ...): boolean
		if signalUuid ~= uuid then return false end
		isResumed = true
		table.remove(listeners, pos)
		bindable:Fire(true, ...)
		return true
	end

	spawnNow(function()
		task.wait(timeout)
		if isResumed then return end
		table.remove(listeners, pos)
		bindable:Fire(false)
	end)

	sent:FireServer(id, uuid, ...)
	return bindable.Event:Wait()
end

function postie.SetCallback(id, callback)
	assert(typeof(id) == "string", "bad argument #1 to Postie.SetCallback, expects string")
	idToCallbackMap[id] = callback
end

function postie.GetCallback(id)
	assert(typeof(id) == "string", "bad argument #1 to Postie.GetCallback, expects string")
	return idToCallbackMap[id]
end

if isServer then
	received.OnServerEvent:Connect(function(...)
		for _, listener in ipairs(listeners) do
			if listener(...) then return end
		end
	end)

	sent.OnServerEvent:Connect(function(player, id, uuid, ...)
		local callback = idToCallbackMap[id]
		received:FireClient(player, uuid, callback and callback(player, ...))
	end)
else
	received.OnClientEvent:Connect(function(...)
		for _, listener in ipairs(listeners) do
			if listener(...) then return end
		end
	end)

	sent.OnClientEvent:Connect(function(id, uuid, ...)
		local callback = idToCallbackMap[id]
		received:FireServer(uuid, callback and callback(...))
	end)
end

return postie