local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local RockModule = {}

local isServer = RunService:IsServer()

local list = { "Player", "NPC", "NPCRagdoll", "NPCCollision" }
local childNames = { "Ignore", "Zombies" }

local random = Random.new()

local function getDebrisFolder() -- 4 equivalent calls inferred from this helper
	local ignore = workspace:FindFirstChild("Ignore") or workspace
	local rockDebris = ignore:FindFirstChild("RockDebris")
	if not rockDebris then
		rockDebris = Instance.new("Folder")
		rockDebris.Name = "RockDebris"
		rockDebris.Parent = ignore
	end
	return rockDebris
end

local function ensureCollisionGroup(): boolean
	if PhysicsService:IsCollisionGroupRegistered("RockDebris") then
		return true
	end
	if not isServer then
		return false
	end
	PhysicsService:RegisterCollisionGroup("RockDebris")
	for _, item in list do
		if PhysicsService:IsCollisionGroupRegistered(item) then
			PhysicsService:CollisionGroupSetCollidable("RockDebris", item, false)
		end
	end
	return true
end

local function removePlayerCollision(part) -- 2 equivalent calls inferred from this helper
	if ensureCollisionGroup() then
		part.CollisionGroup = "RockDebris"
	elseif part.Anchored then
		part.CanCollide = false
	end
end

local function newFloorCastParams(): RaycastParams
	local rockModuleIgnores = CollectionService:GetTagged("RockModuleIgnore")
	for _, childName in childNames do
		local child = workspace:FindFirstChild(childName)
		if child then
			table.insert(rockModuleIgnores, child)
		end
	end
	table.insert(rockModuleIgnores, getDebrisFolder()) -- inferred equivalent call
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(rockModuleIgnores, player.Character)
		end
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = rockModuleIgnores
	raycastParams.IgnoreWater = true
	return raycastParams
end

local function castToVisibleFloor(origin: Vector3, direction: Vector3, raycastParams): RaycastResult?
	for _ = 1, 8 do
		local raycastResult = workspace:Raycast(origin, direction, raycastParams)
		if not raycastResult or raycastResult.Instance:IsA("Terrain") or raycastResult.Instance.Transparency < 1 then
			return raycastResult
		end
		raycastParams:AddToFilter(raycastResult.Instance)
	end
	return nil
end

local function copyFloorLook(state, raycastResult: RaycastResult) -- 2 equivalent calls inferred from this helper
	local instance = raycastResult.Instance
	if instance:IsA("Terrain") then
		state.Material = raycastResult.Material
		local success, materialColor = pcall(instance.GetMaterialColor, instance, raycastResult.Material)
		if success then
			state.Color = materialColor
		end
		return
	end
	state.Color = instance.Color
	state.Material = instance.Material
	state.Transparency = instance.Transparency
end

local function shrinkAway(part)
	TweenService:Create(part, TweenInfo.new(0.75, Enum.EasingStyle.Linear), {
		Size = Vector3.new(0.1, 0.1, 0.1),
		Transparency = 1,
	}):Play()
end

local function raiseRock(
	position: Vector3,
	target: Vector3,
	raycastResult: RaycastResult,
	floorCastParams,
	flag: boolean,
	data
)
	local scale = data and data.Scale or 1
	local sinkTime = data and data.SinkTime or 4
	local duration = if data and data.HoldTime then data.HoldTime else random:NextNumber(6.5, 9.5)

	local lifetime = if data and data.HoldTime then duration + sinkTime + 0.5 else 30

	local position2 = position - Vector3.new(0, 5 * scale, 0)
	local groundSlam = Instance.new("Part")
	groundSlam.Name = "GroundSlam"
	groundSlam.Size = Vector3.new(math.random(3, 5), math.random(2, 3), math.random(2, 4)) * scale
	groundSlam.CFrame = CFrame.lookAt(position2, target)
	groundSlam.Anchored = true

	local raycastResult2 = castToVisibleFloor(
		position2 + Vector3.new(0, 7, 0),
		Vector3.new(0, -1000, 0),
		floorCastParams
	)
	copyFloorLook(groundSlam, raycastResult2 or raycastResult) -- inferred equivalent call
	if not flag then
		removePlayerCollision(groundSlam) -- inferred equivalent call
	end
	groundSlam.Parent = getDebrisFolder() -- inferred equivalent call
	Debris:AddItem(groundSlam, lifetime)

	local position3 = position2 + Vector3.new(0, 4.5 * scale, 0)
	TweenService:Create(groundSlam, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		Position = position3,
	}):Play()

	task.delay(duration, function()
		if not groundSlam.Parent then
			return
		end
		TweenService:Create(groundSlam, TweenInfo.new(sinkTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Position = position3 - Vector3.new(0, 5 * scale, 0),
			Size = Vector3.one * scale,
		}):Play()
	end)
end

function RockModule.Crater(cframe: CFrame, value: number?, value2: number?, value3: number?, flag: boolean?, data)
	local v = value or 7
	local v2 = flag ~= nil and flag

	local floorCastParams = newFloorCastParams()
	local raycastResult = castToVisibleFloor(cframe.Position, cframe.UpVector * -1000, floorCastParams)
	if not raycastResult then
		return
	end

	local cframe2 = CFrame.new(raycastResult.Position)
	local randomValue = math.random(value2 or 7, value3 or 10)
	for i = 1, randomValue do
		local ry = math.rad((i - 1) * 360 / randomValue)
		local position = (cframe2 * CFrame.Angles(0, ry, 0) * CFrame.new(0, 0, -v)).Position
		raiseRock(position, raycastResult.Position, raycastResult, floorCastParams, v2, data)
	end
end

function RockModule.Trail(vector3: Vector3, vector3_2: Vector3, data)
	local difference = vector3_2 - vector3
	local magnitude = difference.Magnitude
	if magnitude < 0.1 then
		return
	end
	local spacing = data and data.Spacing or 2.5
	local v = (data and data.Width or 5) / 2
	local duration = data and data.Duration or 0
	local unit = difference.Unit
	local cross = unit:Cross(Vector3.yAxis)
	local crossUnit = cross.Unit

	local floorCastParams = newFloorCastParams()
	local count = math.max(1, math.floor(magnitude / spacing))
	for i = 1, count do
		task.delay(duration * (i - 1) / count, function()
			local sum = vector3 + unit * (i * spacing)
			for _, v2 in { -1, 1 } do
				local origin = sum + crossUnit * (v * v2) + Vector3.new(0, 3, 0)

				local raycastResult = castToVisibleFloor(origin, Vector3.new(0, -15, 0), floorCastParams)
				if raycastResult then
					raiseRock(
						raycastResult.Position,
						raycastResult.Position - crossUnit * v2,
						raycastResult,
						floorCastParams,
						false,
						data
					)
				end
			end
		end)
	end
end

function RockModule.Explosion(cframe: CFrame, value: number?, value2: number?, value3: number?, flag: boolean?)
	local min = value2 or 0.5
	local max = value3 or 2.5

	local raycastResult = castToVisibleFloor(cframe.Position, cframe.UpVector * -100, newFloorCastParams())
	if not raycastResult then
		return
	end
	local debrisFolder = getDebrisFolder() -- inferred equivalent call
	for _ = 1, value or 7 do
		local number = random:NextNumber(min, max)

		local explosionPart = Instance.new("Part")
		explosionPart.Name = "ExplosionPart"
		if random:NextInteger(1, 5) == 1 then
			explosionPart.Size = Vector3.new(number * 2, 0.15, number * 2)
		else
			explosionPart.Size = Vector3.new(number, number, number)
		end
		explosionPart.CFrame = CFrame.new(cframe.Position) * CFrame.Angles(
			random:NextNumber(0, 2 * math.pi),
			random:NextNumber(0, 2 * math.pi),
			random:NextNumber(0, 2 * math.pi)
		)
		copyFloorLook(explosionPart, raycastResult) -- inferred equivalent call

		if not flag then
			removePlayerCollision(explosionPart) -- inferred equivalent call
		end

		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.new(
			random:NextNumber(-32, 32),
			22,
			random:NextNumber(-32, 32)
		)

		bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyVelocity.P = 5000
		bodyVelocity.Parent = explosionPart

		explosionPart.Parent = debrisFolder
		Debris:AddItem(bodyVelocity, 0.25)
		Debris:AddItem(explosionPart, 4.5)

		task.delay(4, function()
			if explosionPart.Parent then
				shrinkAway(explosionPart)
			end
		end)
	end
end

function RockModule.CraterRows(
	cframe: CFrame,
	value: number?,
	value2: number?,
	value3: number?,
	value4: number?,
	value5: number?,
	flag: boolean?
)
	local v = value or 7
	local v2 = value4 or 7
	local v3 = value5 or 10

	for i = 1, value2 or 3 do
		RockModule.Crater(cframe, v, v2 * i, v3 * i, flag)
		v += value3 or 4
	end
end

function RockModule.ClearDebris(flag: boolean?)
	for _, part in getDebrisFolder():GetChildren() do -- inferred equivalent call
		if flag and part:IsA("BasePart") then
			shrinkAway(part)
			Debris:AddItem(part, 1)
		else
			part:Destroy()
		end
	end
end

if isServer then
	ensureCollisionGroup()
end

return RockModule