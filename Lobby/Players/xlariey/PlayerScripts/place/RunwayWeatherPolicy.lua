local RunwayWeatherPolicy = {
	GatePath = { "runway", "largeGate" },
	OnMargin = 2,
	OffMargin = 3,

	PreWarmDistance = 48,
	PrefillCap = 200,
	Interval = 0.25,
	Groups = { rainEmitter = true, mistEmitter = true },
	DecorName = "Halloween2026Decor",
	StateAttribute = "RunwayWeatherOn",
	PrefillAttribute = "RunwayWeatherPrefill",
	GateXAttribute = "LobbyRunwayGateX",
}
local function findGate(map) -- 2 equivalent calls inferred from this helper
	local gate = map
	for _, childName in RunwayWeatherPolicy.GatePath do
		gate = gate and gate:FindFirstChild(childName)
	end
	return gate
end

function RunwayWeatherPolicy.GateX(map)
	local gate = findGate(map) -- inferred equivalent call
	if gate and gate:IsA("Model") then
		local boundingBox = gate:GetBoundingBox()
		return boundingBox.Position.X
	elseif gate and gate:IsA("BasePart") then
		return gate.Position.X
	end
	return nil
end

function RunwayWeatherPolicy.NextOn(p, p2, p3)
	local sum = p3 + RunwayWeatherPolicy.PreWarmDistance
	if p2 == nil then
		return false
	elseif p2 < sum - RunwayWeatherPolicy.OnMargin then
		return true
	elseif p2 > sum + RunwayWeatherPolicy.OffMargin then
		return false
	end
	return p
end

function RunwayWeatherPolicy.PrefillCount(item): number
	if item.Rate <= 0 then
		return 0
	end
	local lifetime = item.Lifetime
	return math.min(RunwayWeatherPolicy.PrefillCap, math.ceil(item.Rate * (lifetime.Min + lifetime.Max) / 2))
end

function RunwayWeatherPolicy.Collect(currentChild)
	local emitters = {}
	for _, child in currentChild:GetChildren() do
		if RunwayWeatherPolicy.Groups[child.Name] then
			for _, emitter in child:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					table.insert(emitters, emitter)
				end
			end
		end
	end
	return emitters
end

function RunwayWeatherPolicy.Start(data)
	local Workspace, player = data.Workspace, data.Player
	local wait = data.Wait or task.wait
	local spawn = data.Spawn or task.spawn
	local Warn = data.Warn or warn
	local getCamera = data.GetCamera or function()
		return Workspace.CurrentCamera
	end
	local clear = data.Clear or function(object)
		pcall(function()
			object:Clear()
		end)
	end
	local emit = data.Emit or function(object, count)
		pcall(function()
			object:Emit(count)
		end)
	end
	local list = {}
	local valuesByKey = {}
	local connections = {}
	local sum = 0
	local currentChild, descendantAddedConnection, descendantRemovingConnection, lastValue
	local lastMap, gate, v
	local flag = false
	local done = false

	local function apply(p, value, flag) -- 2 equivalent calls inferred from this helper
		if p == lastValue and not value then
			return
		end
		if not p or lastValue ~= true then
			sum = 0
		end
		for _, item in list do
			item.Enabled = if p then valuesByKey[item] else false
			if not p then
				clear(item)
			elseif not flag and valuesByKey[item] and (lastValue ~= true or item == value) then
				local prefillCount = RunwayWeatherPolicy.PrefillCount(item)
				if prefillCount > 0 then
					emit(item, prefillCount)
				end
				sum += prefillCount
			end
		end
		lastValue = p
		player:SetAttribute(RunwayWeatherPolicy.StateAttribute, p)
		player:SetAttribute(RunwayWeatherPolicy.PrefillAttribute, sum)
	end

	local function update()
		if not currentChild then
			return
		end
		local map = Workspace:FindFirstChild("Map")

		if map ~= lastMap or gate and not gate:IsDescendantOf(map) then
			lastMap = map
			gate = nil
			v = nil
		end
		if v == nil then
			local attribute = Workspace:GetAttribute(RunwayWeatherPolicy.GateXAttribute)
			if map and type(attribute) == "number" then
				v = attribute
			else
				v = RunwayWeatherPolicy.GateX(map)
			end
			if v ~= nil then
				gate = findGate(map) -- inferred equivalent call
			else
				if map then
					if not flag then
						flag = true
						Warn("[RunwayWeather] Map.runway.largeGate missing; keeping authored weather")
					end
					apply(true, nil, true) -- inferred equivalent call
				else
					apply(false) -- inferred equivalent call
				end
				return
			end
		end
		local character = player.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local v2 = humanoidRootPart and humanoidRootPart.Position.X
		local camera = getCamera()
		if camera then
			v2 = if v2 then math.min(v2, camera.CFrame.Position.X) else camera.CFrame.Position.X
		end
		apply(RunwayWeatherPolicy.NextOn(lastValue, v2, v) == true)
	end

	local function safelyUpdate() -- 3 equivalent calls inferred from this helper
		local success, result = pcall(update)
		if not success then
			Warn("[RunwayWeather] " .. tostring(result))
		end
	end

	local function unbind()
		if descendantAddedConnection then
			descendantAddedConnection:Disconnect()
			descendantAddedConnection = nil
		end
		if descendantRemovingConnection then
			descendantRemovingConnection:Disconnect()
			descendantRemovingConnection = nil
		end
		currentChild, lastValue = nil, nil
		list, valuesByKey = {}, {}
	end

	local function bind(child)
		unbind()
		currentChild = child
		list = RunwayWeatherPolicy.Collect(currentChild)
		for _, item in list do
			valuesByKey[item] = item.Enabled
		end
		descendantAddedConnection = currentChild.DescendantAdded:Connect(function(emitter)
			if not emitter:IsA("ParticleEmitter") or valuesByKey[emitter] ~= nil then
				return
			end
			local parent = emitter.Parent
			while parent and parent.Parent ~= currentChild do
				parent = parent.Parent
			end
			if parent and RunwayWeatherPolicy.Groups[parent.Name] then
				valuesByKey[emitter] = emitter.Enabled
				table.insert(list, emitter)
				apply(lastValue == true, emitter, v == nil)
			end
		end)

		descendantRemovingConnection = currentChild.DescendantRemoving:Connect(function(descendant)
			if valuesByKey[descendant] == nil then
				return
			end
			valuesByKey[descendant] = nil
			local index = table.find(list, descendant)
			if index then
				table.remove(list, index)
			end
		end)
		safelyUpdate() -- inferred equivalent call
	end

	table.insert(
		connections,
		Workspace.ChildAdded:Connect(function(child)
			if child.Name == RunwayWeatherPolicy.DecorName then
				bind(child)
			end
		end)
	)

	table.insert(
		connections,
		Workspace.ChildRemoved:Connect(function(child)
			if child == currentChild then
				unbind()
			end
		end)
	)

	table.insert(
		connections,
		player.CharacterAdded:Connect(function()
			lastValue = nil
			safelyUpdate() -- inferred equivalent call
		end)
	)

	local child = Workspace:FindFirstChild(RunwayWeatherPolicy.DecorName)
	if child then
		bind(child)
	end
	spawn(function()
		while not done do
			wait(RunwayWeatherPolicy.Interval)
			if not done then
				safelyUpdate() -- inferred equivalent call
			end
		end
	end)
	return function()
		if done then
			return
		end
		done = true
		for _, connection in connections do
			connection:Disconnect()
		end
		for k, enabled in valuesByKey do
			k.Enabled = enabled
		end
		unbind()
	end
end

return RunwayWeatherPolicy