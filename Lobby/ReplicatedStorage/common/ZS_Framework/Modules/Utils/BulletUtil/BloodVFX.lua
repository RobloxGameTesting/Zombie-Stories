return function()
	local bloodVFX = Instance.new("Attachment")
	bloodVFX.Name = "BloodVFX"

	local dots = Instance.new("ParticleEmitter")
	dots.Name = "Dots"
	dots.Acceleration = Vector3.new(0, -25, 0)
	dots.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 15, 15)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 15)),
	})
	dots.Drag = 1
	dots.EmissionDirection = Enum.NormalId.Front
	dots.Enabled = false
	dots.Lifetime = NumberRange.new(0.5, 1.5)
	dots.LightEmission = 0.2
	dots.LightInfluence = 1
	dots.Rate = 30
	dots.RotSpeed = NumberRange.new(-100, 100)
	dots.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5, 0.125),
		NumberSequenceKeypoint.new(1, 0),
	})
	dots.Speed = NumberRange.new(8, 16)
	dots.SpreadAngle = Vector2.new(360, 360)
	dots.Squash = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.502, 0.0932, 0.298),
		NumberSequenceKeypoint.new(1, 0),
	})
	dots.Texture = "rbxassetid://13632303835"
	dots.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(1, 0.6),
	})
	dots.VelocityInheritance = 1
	dots.ZOffset = 5
	dots.Parent = bloodVFX

	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Acceleration = Vector3.new(0, -50, 0)
	smoke.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(111, 111, 111)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(111, 111, 111)),
	})
	smoke.EmissionDirection = Enum.NormalId.Front
	smoke.Enabled = false
	smoke.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	smoke.Lifetime = NumberRange.new(0.4, 1)
	smoke.LightInfluence = 1
	smoke.Rate = 10
	smoke.RotSpeed = NumberRange.new(-40, 270)
	smoke.Rotation = NumberRange.new(-360, 360)
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.31, 2.5, 0.807),
		NumberSequenceKeypoint.new(1, 4.66),
	})
	smoke.Speed = NumberRange.new(15, 20)
	smoke.SpreadAngle = Vector2.new(360, 360)
	smoke.Texture = "rbxassetid://15265619203"
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.75, 0.1),
		NumberSequenceKeypoint.new(0.0556, 0.789, 0.1),
		NumberSequenceKeypoint.new(0.111, 0.824, 0.1),
		NumberSequenceKeypoint.new(0.167, 0.855, 0.1),
		NumberSequenceKeypoint.new(0.222, 0.882, 0.1),
		NumberSequenceKeypoint.new(0.278, 0.906, 0.1),
		NumberSequenceKeypoint.new(0.333, 0.926, 0.1),
		NumberSequenceKeypoint.new(0.389, 0.943, 0.1),
		NumberSequenceKeypoint.new(0.444, 0.957, 0.1),
		NumberSequenceKeypoint.new(0.5, 0.969, 0.1),
		NumberSequenceKeypoint.new(0.556, 0.978, 0.1),
		NumberSequenceKeypoint.new(0.611, 0.985, 0.1),
		NumberSequenceKeypoint.new(0.667, 0.991, 0.1),
		NumberSequenceKeypoint.new(0.722, 0.995, 0.1),
		NumberSequenceKeypoint.new(0.778, 0.997, 0.1),
		NumberSequenceKeypoint.new(0.833, 0.999, 0.1),
		NumberSequenceKeypoint.new(0.889, 1, 0.1),
		NumberSequenceKeypoint.new(0.944, 1, 0.1),
		NumberSequenceKeypoint.new(1, 1, 0.1),
	})
	smoke.VelocityInheritance = 1
	smoke.ZOffset = 5
	smoke.Parent = bloodVFX

	bloodVFX:AddTag("_BloodVFX")
	return bloodVFX
end