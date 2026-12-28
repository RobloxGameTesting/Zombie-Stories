local Burst = {}

local color = Color3.fromRGB(255, 210, 60)

Burst.MaxDistance = 150
Burst.OutlivesTarget = true

local function createEmitter(emitCount: number, size: number, max: number)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Enabled = false
	particleEmitter.Texture = "rbxassetid://12363774508"
	particleEmitter.LightEmission = 1
	particleEmitter.Lifetime = NumberRange.new(0.21, 0.35)
	particleEmitter.Speed = NumberRange.new(max * 0.5, max)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.Drag = 4
	particleEmitter.Size = NumberSequence.new(size, 0)
	particleEmitter.Transparency = NumberSequence.new(0, 1)
	particleEmitter:SetAttribute("EmitCount", emitCount)
	return particleEmitter
end

function Burst.Play(data, options)
	local helpers = data.Helpers
	local host = data.NewHost(data.GetCFrame())

	local emitter = createEmitter(options.Count or 12, options.Size or 1.5, options.Speed or 18)
	emitter.Parent = host

	helpers.Tint(host, options.Color or color)
	helpers.EmitAll(host)
	data.Delay(helpers.GetLifetime(host), data.Finish)
end

return Burst