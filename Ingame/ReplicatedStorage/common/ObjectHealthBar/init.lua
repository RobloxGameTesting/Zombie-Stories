local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(script:WaitForChild("Rules"))

local ObjectHealthBar = { TAG = "ObjectHealthBar" }
local attributeNames = { "HP", "MaxHP", "HealthBarMode", "HealthBarDistance", "HealthBarName", "HealthBarOffset" }

function ObjectHealthBar.Attach(instance, data)
	instance:SetAttribute("MaxHP", data.MaxHP)
	instance:SetAttribute("HP", data.HP or data.MaxHP)
	instance:SetAttribute("HealthBarName", data.Name)
	instance:SetAttribute("HealthBarMode", data.Mode)
	instance:SetAttribute("HealthBarDistance", data.Distance)
	instance:SetAttribute("HealthBarOffset", data.Offset)
	CollectionService:AddTag(instance, ObjectHealthBar.TAG)
end

function ObjectHealthBar.SetHP(instance, hp)
	instance:SetAttribute("HP", hp)
end

function ObjectHealthBar.Detach(instance)
	CollectionService:RemoveTag(instance, ObjectHealthBar.TAG)
	for _, attributeName in attributeNames do
		instance:SetAttribute(attributeName, nil)
	end
end

function ObjectHealthBar.SetModeAll(healthBarMode, healthBarDistance)
	local instances = CollectionService:GetTagged(ObjectHealthBar.TAG)
	for _, instance in instances do
		if healthBarDistance ~= nil then
			instance:SetAttribute("HealthBarDistance", healthBarDistance)
		end
		instance:SetAttribute("HealthBarMode", healthBarMode)
	end
	return #instances
end

local done = false
local healthBar
local states = {}
local byState = {}
local hasKey = false

local function updateVisibility(data)
	local flag = false
	if data.mode == "Proximity" then
		local character = Players.LocalPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		flag = humanoidRootPart ~= nil
			and (humanoidRootPart.Position - data.adornee.Position).Magnitude <= data.distance
	end
	data.bar.Enabled = Rules.isShown(data.mode, data.hp, data.maxHp, flag)
end

local function pollProximity()
	for k in byState do
		updateVisibility(k)
	end
	hasKey = next(byState) ~= nil
	if hasKey then
		task.delay(0.2, pollProximity)
	end
end

local function update(instance, state)
	local bar = state.bar
	if not bar or states[instance] ~= state then
		return
	end
	local hp = instance:GetAttribute("HP")
	local maxHP = instance:GetAttribute("MaxHP")
	local mode, v = Rules.normalizeMode(instance:GetAttribute("HealthBarMode"))
	if v and not state.warnedMode then
		state.warnedMode = true
		warn("ObjectHealthBar: unknown HealthBarMode on " .. instance:GetFullName() .. ", using Damaged")
	end

	if
		not Rules.isValid(0, maxHP)
		and not state.warnedMax
		and CollectionService:HasTag(instance, ObjectHealthBar.TAG)
	then
		state.warnedMax = true
		warn("ObjectHealthBar: missing or invalid MaxHP on " .. instance:GetFullName())
	end
	local healthBarDistance = instance:GetAttribute("HealthBarDistance")
	state.distance = if type(healthBarDistance) == "number" then healthBarDistance else Rules.DEFAULT_DISTANCE
	state.mode = mode
	state.hp = hp
	state.maxHp = maxHP
	bar.NameLabel.Text = Rules.resolveName(instance:GetAttribute("HealthBarName"), instance.Name)
	local healthBarOffset = instance:GetAttribute("HealthBarOffset")
	bar.StudsOffsetWorldSpace = healthBar.StudsOffsetWorldSpace
		+ Vector3.new(0, state.topOffset + (if type(healthBarOffset) == "number" then healthBarOffset else 0), 0)

	local ratio = Rules.fill(hp, maxHP)
	local healthContainerBar = bar.HealthContainer.Bar
	if ratio ~= state.ratio then
		local udim = UDim2.fromScale(ratio, healthContainerBar.Size.Y.Scale)
		if state.ratio == nil then
			healthContainerBar.Size = udim
		else
			healthContainerBar:TweenSize(udim, "Out", "Sine", 0.1, true)
		end
		state.ratio = ratio
	end
	updateVisibility(state)
	byState[state] = if mode == "Proximity" then true else nil
	if not hasKey and mode == "Proximity" then
		hasKey = true
		task.delay(0.2, pollProximity)
	end
end

local function getAdornee(part)
	if part:IsA("BasePart") then
		return part
	end
	if part.PrimaryPart then
		return part.PrimaryPart
	end
	local foundPart
	local maxValue = 0
	for _, part2 in part:GetDescendants() do
		if part2:IsA("BasePart") then
			local size = part2.Size
			local product = size.X * size.Y * size.Z
			if product > maxValue then
				foundPart = part2
				maxValue = product
			end
		end
	end
	return foundPart
end

local function place(model, state)
	if states[model] ~= state then
		return
	end
	local adornee = getAdornee(model)
	if state.adornee ~= adornee then
		if state.bar then
			state.bar:Destroy()
		end
		state.adornee = adornee
		state.bar = nil
		state.ratio = nil
		byState[state] = nil
	end
	if not adornee then
		return
	end
	local cframe, size = adornee.CFrame, adornee.Size
	if model:IsA("Model") then
		cframe, size = model:GetBoundingBox()
	end

	local sum = math.abs(cframe.RightVector.Y) * size.X
		+ math.abs(cframe.UpVector.Y) * size.Y
		+ math.abs(cframe.LookVector.Y) * size.Z
	state.topOffset = cframe.Position.Y + sum / 2 - adornee.Position.Y
	if not state.bar then
		local healthBarClone = healthBar:Clone()
		healthBarClone.Name = ObjectHealthBar.TAG
		healthBarClone.Adornee = adornee
		healthBarClone.StudsOffset += Vector3.new(0, 0.5, 0)
		healthBarClone.Status:FindFirstChildOfClass("UIGridLayout").HorizontalAlignment = Enum.HorizontalAlignment.Left
		state.bar = healthBarClone
	end
	update(model, state)
	state.bar.Parent = adornee
end

local function remove(instance) -- 2 equivalent calls inferred from this helper
	local state = states[instance]
	if state then
		states[instance], byState[state] = nil, nil
		for _, connection in state.connections do
			connection:Disconnect()
		end
		if state.bar then
			state.bar:Destroy()
		end
	end
end

local function watch(instance)
	if states[instance] or not instance:IsA("BasePart") and not instance:IsA("Model") then
		return
	end
	local state = { connections = {} }
	states[instance] = state
	local function connect(object, callback) -- 6 equivalent calls inferred from this helper
		table.insert(state.connections, object:Connect(callback))
	end
	connect(instance.Destroying, function() -- inferred equivalent call
		remove(instance) -- inferred equivalent call
	end)
	connect(instance.AncestryChanged, function() -- inferred equivalent call
		if not instance.Parent then
			remove(instance) -- inferred equivalent call
		end
	end)
	for _, attributeName in attributeNames do
		connect(instance:GetAttributeChangedSignal(attributeName), function() -- inferred equivalent call
			update(instance, state)
		end)
	end
	if instance:IsA("Model") then
		local flag = false
		local function schedule() -- 1 equivalent call inferred from this helper
			if not flag then
				flag = true
				task.defer(function()
					flag = false
					place(instance, state)
				end)
			end
		end
		local function onPart(part)
			if part:IsA("BasePart") then
				schedule() -- inferred equivalent call
			end
		end
		connect(instance.DescendantAdded, onPart) -- inferred equivalent call
		connect(instance.DescendantRemoving, onPart) -- inferred equivalent call
		connect(instance:GetPropertyChangedSignal("PrimaryPart"), schedule) -- inferred equivalent call
	end
	place(instance, state)
end

function ObjectHealthBar.GetBar(key)
	local state = states[key]
	return state and state.bar
end

function ObjectHealthBar.Start()
	if done or not RunService:IsClient() then
		return
	end
	done = true
	healthBar = ReplicatedStorage:WaitForChild("common")
		:WaitForChild("NPCs_Shared")
		:WaitForChild("Resources")
		:WaitForChild("Misc")
		:WaitForChild("HealthBar")
	CollectionService:GetInstanceAddedSignal(ObjectHealthBar.TAG):Connect(watch)
	CollectionService:GetInstanceRemovedSignal(ObjectHealthBar.TAG):Connect(remove)
	for _, instance in CollectionService:GetTagged(ObjectHealthBar.TAG) do
		watch(instance)
	end
end

return ObjectHealthBar