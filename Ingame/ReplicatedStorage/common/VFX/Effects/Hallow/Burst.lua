local TweenService = game:GetService("TweenService")

local Burst = {}

local soundIds = { "rbxassetid://90789171931196", "rbxassetid://123908125254844" }

local color = Color3.fromRGB(255, 235, 170)

Burst.MaxDistance = 200
Burst.OutlivesTarget = true

local function createRing(data, cframe: CFrame, radius: number, imageColor: Color3)
	local host = data.NewHost(cframe, Vector3.new(radius * 2, 0.05, radius * 2))

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surfaceGui.CanvasSize = Vector2.new(256, 256)
	surfaceGui.LightInfluence = 0

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://2866648598"
	imageLabel.ImageColor3 = imageColor
	imageLabel.Parent = surfaceGui

	surfaceGui.Parent = host
	return host, imageLabel
end

local function createSparks(parent, color: Color3, radius: number)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Enabled = false
	particleEmitter.Texture = "rbxassetid://12363774508"
	particleEmitter.Color = ColorSequence.new(color)
	particleEmitter.LightEmission = 1
	particleEmitter.Lifetime = NumberRange.new(0.3, 0.6)
	particleEmitter.Speed = NumberRange.new(radius * 1.5, radius * 3)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.Drag = 5
	particleEmitter.Size = NumberSequence.new(1.2, 0)
	particleEmitter.Transparency = NumberSequence.new(0, 1)
	particleEmitter:SetAttribute("EmitCount", 24)
	particleEmitter.Parent = parent

	local particleEmitterClone = particleEmitter:Clone()
	particleEmitterClone.Speed = NumberRange.new(1, radius * 0.6)
	particleEmitterClone.Drag = 1
	particleEmitterClone.Acceleration = Vector3.new(0, 6, 0)
	particleEmitterClone.Lifetime = NumberRange.new(0.8, 1.3)
	particleEmitterClone.Size = NumberSequence.new(0.7, 0)
	particleEmitterClone:SetAttribute("EmitCount", 14)
	particleEmitterClone.Parent = parent
end

local function playSound(parent)
	for _, soundId in soundIds do
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = 0.8
		sound.RollOffMaxDistance = 120
		sound.Parent = parent
		sound:Play()
	end
end

function Burst.Play(data, p)
	local helpers = data.Helpers
	local radius = p.Radius or 8
	local color2 = p.Color or color
	local cframe = data.GetCFrame()

	local host = data.NewHost(cframe)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color2
	pointLight.Range = radius * 2
	pointLight.Brightness = 6
	pointLight.Parent = host
	TweenService:Create(pointLight, TweenInfo.new(0.3), { Brightness = 0 }):Play()

	createSparks(host, color2, radius)
	helpers.EmitAll(host)
	playSound(host)

	local sum = helpers.SnapToGround(cframe) + Vector3.new(0, 0.05, 0)
	local ring, imageLabel = createRing(data, sum, radius, color2)
	ring.Size = Vector3.new(radius * 2 * 0.15, 0.05, radius * 2 * 0.15)
	TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(radius * 2, 0.05, radius * 2),
	}):Play()
	TweenService:Create(imageLabel, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		ImageTransparency = 1,
	}):Play()

	data.Delay(math.max(0.45, helpers.GetLifetime(host), 0.3) + 1, data.Finish)
end

return Burst