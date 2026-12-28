local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local zap = require("@game/ReplicatedStorage/common/zap")

zap.RenderExplosionEvent.On(function(data)
	local explosion = Instance.new("Explosion")
	explosion.Position = data.Position
	explosion.BlastRadius = data.BlastRadius or 10
	explosion.BlastPressure = 0
	explosion.DestroyJointRadiusPercent = 0
	explosion.ExplosionType = Enum.ExplosionType.NoCraters

	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(255, 175, 100)
	pointLight.Range = data.BlastRadius * 2
	pointLight.Brightness = 5
	pointLight.Parent = explosion

	explosion.Parent = workspace

	local part = Instance.new("Part")
	part.Size = Vector3.new(0.1, 0.1, 0.1)
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
	part.Anchored = true
	part.Position = data.Position

	local sound = Instance.new("Sound")
	if data.ExplosionType == "DEAHPowerBox" then
		sound.SoundId = require(ReplicatedStorage.common.StoryData.SoundCues).PowerBoxBlast
	else
		sound.SoundId = "rbxassetid://7043920403"
	end

	sound.Volume = 2
	sound.RollOffMinDistance = 20
	sound.RollOffMaxDistance = 150
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.Parent = part

	part.Parent = workspace
	sound:Play()

	Debris:AddItem(part, 5)
	Debris:AddItem(explosion, 5)
end)

return {}