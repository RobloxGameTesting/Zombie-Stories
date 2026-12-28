local LocalPlayerController = require("../Controllers/LocalPlayerController")

local Resources = script:WaitForChild("Resources")

local byMaterial = {
	[Enum.Material.Concrete] = "Concrete",

	[Enum.Material.Grass] = "Grass",
	[Enum.Material.Sand] = "Grass",
	[Enum.Material.Ice] = "Grass",
	[Enum.Material.LeafyGrass] = "Grass",
	[Enum.Material.Snow] = "Grass",
	[Enum.Material.Glacier] = "Grass",

	[Enum.Material.Mud] = "Dirt",
	[Enum.Material.Fabric] = "Dirt",
	[Enum.Material.Ground] = "Dirt",

	[Enum.Material.Wood] = "Wood",
	[Enum.Material.WoodPlanks] = "Wood",

	[Enum.Material.Pebble] = "Gravel",

	[Enum.Material.Metal] = "Metal",
	[Enum.Material.CorrodedMetal] = "Metal",
	[Enum.Material.DiamondPlate] = "Metal",
	[Enum.Material.Foil] = "Metal",
}

local dict = {
	[Enum.Material.Concrete] = {
		{ 27.499095938007, 28.191199290016 },
		{ 28.191199290016, 28.841360940965 },
		{ 28.841360940965, 29.459017269974 },
		{ 29.459017269974, 30.10904514397 },
		{ 30.10904514397, 30.759077816937 },
	},
	[Enum.Material.Ground] = {
		{ 52.089024086044, 52.865063716015 },
		{ 52.865063716015, 53.59772350804 },
		{ 53.59772350804, 54.349850330061 },
		{ 54.349850330061, 55.049090898034 },
		{ 55.049090898034, 55.765139073025 },
	},
	[Enum.Material.Grass] = {
		{ 69.490977494005, 70.18383049398 },
		{ 70.18383049398, 70.883929414011 },
		{ 70.883929414011, 71.634821655975 },
		{ 71.634821655975, 72.300559200943 },
		{ 72.300559200943, 73.001347635015 },
		{ 73.001347635015, 73.833708473982 },
	},
	[Enum.Material.Pebble] = {
		{ 93.751799195995, 94.861757991969 },
		{ 94.861757991969, 96.01217642598 },
		{ 96.01217642598, 96.895755909973 },
	},
}

local dict2 = {
	[Enum.Material.SmoothPlastic] = {
		{ 17.587918779957, 18.247896654019 },
		{ 18.247896654019, 18.863809216006 },
		{ 18.863809216006, 19.463111553951 },
		{ 19.463111553951, 20.064853589997 },
		{ 20.064853589997, 20.714110644009 },
		{ 20.714110644009, 21.347603467945 },
		{ 21.347603467945, 21.979916113962 },
	},
	[Enum.Material.Plastic] = {
		{ 17.587918779957, 18.247896654019 },
		{ 18.247896654019, 18.863809216006 },
		{ 18.863809216006, 19.463111553951 },
		{ 19.463111553951, 20.064853589997 },
		{ 20.064853589997, 20.714110644009 },
		{ 20.714110644009, 21.347603467945 },
		{ 21.347603467945, 21.979916113962 },
	},
	[Enum.Material.Metal] = {
		{ 37.680434650031, 38.475547555016 },
		{ 38.475547555016, 39.257744491053 },
		{ 39.257744491053, 40.092227406016 },
		{ 40.092227406016, 40.923779830011 },
	},
}

dict2[Enum.Material.Marble] = dict2[Enum.Material.SmoothPlastic]
dict2[Enum.Material.Ice] = dict2[Enum.Material.Sand]
dict2[Enum.Material.Snow] = dict2[Enum.Material.Sand]
dict2[Enum.Material.Glacier] = dict2[Enum.Material.Sand]
dict2[Enum.Material.Foil] = dict2[Enum.Material.Metal]
dict[Enum.Material.Brick] = dict[Enum.Material.Concrete]
dict2[Enum.Material.CorrodedMetal] = dict2[Enum.Material.Metal]
dict[Enum.Material.Wood] = dict[Enum.Material.WoodPlanks]
dict2[Enum.Material.DiamondPlate] = dict2[Enum.Material.Metal]
dict[Enum.Material.Cobblestone] = dict[Enum.Material.Concrete]
dict[Enum.Material.Slate] = dict[Enum.Material.Concrete]
dict[Enum.Material.Granite] = dict[Enum.Material.Concrete]
dict2[Enum.Material.Neon] = dict2[Enum.Material.Metal]
dict2[Enum.Material.Glass] = dict2[Enum.Material.Metal]
dict2[Enum.Material.LeafyGrass] = dict[Enum.Material.Grass]
dict2[Enum.Material.Mud] = dict[Enum.Material.Grass]

local dict3 = {}

for _, child in Resources:GetChildren() do
	dict3[child.Name] = {
		child:WaitForChild("Walk"):GetChildren(),
		child:FindFirstChild("Run") and child.Run:GetChildren() or nil,
	}
end

local humanoid = LocalPlayerController.humanoid

local v
local v2 = -1

local function FootstepPlayer(player, material, flag, flag2)
	if not humanoid.Humanoid then
		return
	end
	if not material then
		material = humanoid.Humanoid.FloorMaterial
	end
	if not LocalPlayerController.States.IsDead and material ~= Enum.Material.Air or player == true then
		if player and flag and material == Enum.Material.Air then
			repeat
				task.wait()
				material = humanoid.Humanoid.FloorMaterial
			until material ~= Enum.Material.Air
		end

		local waterSensor = humanoid.WaterSensor

		local key = waterSensor and waterSensor.TouchingSurface and "Water" or byMaterial[material] or "Concrete"
		local v3 = dict3[key][1]
		if humanoid.Humanoid.WalkSpeed > 16 and dict3[key][2] then
			v3 = dict3[key][2]
		end
		local footsteps = false
		if flag2 then
			local entry = dict[material]
			if entry then
				footsteps = script.Footsteps1
			else
				entry = dict2[material]
				if entry then
					footsteps = script.Footsteps2
				end
			end
			v3 = entry or v3
		end
		if v3 and humanoid.Humanoid.MoveDirection.Magnitude > 0 or v3 and player then
			if footsteps then
				local randomValue = math.random(1, #v3)
				local yeet = footsteps:Clone()
				yeet.Name = "Yeet"
				yeet.Volume = 0.4
				yeet.Parent = humanoid.Humanoid.Parent.HumanoidRootPart
				yeet.PlaybackSpeed += math.random(3, 7) * 0.02 * v2
				v2 *= -1
				yeet:Play()
				yeet.TimePosition = math.max(v3[randomValue][1] - 0.076918916, 0)
				game.Debris:AddItem(yeet, v3[randomValue][2] - v3[randomValue][1] - 0.09)
				v = yeet
			else
				local yeet = v3[math.random(1, #v3)]:Clone()
				yeet.Name = "Yeet"
				yeet.Volume = 0.4
				yeet.Parent = humanoid.Humanoid.Parent.HumanoidRootPart
				yeet.PlaybackSpeed += math.random(3, 7) * 0.02 * v2
				v2 *= -1
				yeet:Play()
				game.Debris:AddItem(yeet, 3)
				v = yeet

				local entry = dict3.Cloth[1]
				local yeet2 = entry[math.random(1, #entry)]:Clone()
				yeet2.Name = "Yeet"
				yeet2.Volume = 0.4
				yeet2.Parent = humanoid.Humanoid.Parent.HumanoidRootPart
				yeet2.PlaybackSpeed += math.random(3, 7) * 0.02 * v2
				yeet2:Play()
				game.Debris:AddItem(yeet2, 3)
			end
		end
	end
end

LocalPlayerController.PlayerMovementUtil.ShuffleEvent:Connect(function()
	FootstepPlayer(true, nil, nil, true)
end)

humanoid.Jumped:Connect(function()
	if humanoid.HasLanded == true then
		if v then
			v:Stop()
		end
		FootstepPlayer(true, nil, nil, true)
	end
end)

humanoid.Landed:Connect(function()
	FootstepPlayer(true, nil, true)
end)

return FootstepPlayer