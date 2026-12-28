local Base = {}

local function changeHue(color: Color3, hsvChanges: Vector3): Color3 -- 2 equivalent calls inferred from this helper
	if hsvChanges then
		local hue, saturation, value = color:ToHSV()
		return Color3.fromHSV(
			math.clamp(hsvChanges.X ~= 0 and hsvChanges.X or hue, 0, 1),
			math.clamp(saturation + hsvChanges.Y, 0, 1),
			math.clamp(value + hsvChanges.Z, 0, 1)
		)
	end
	return color
end

local function changeColorSequenceHue(sequence, hsvChanges)
	if hsvChanges then
		local colorSequenceKeypoints = {}

		for _, keypoint in ipairs(sequence.Keypoints) do
			local color = changeHue(keypoint.Value, hsvChanges) -- inferred equivalent call
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(keypoint.Time, color))
		end

		return ColorSequence.new({ unpack(colorSequenceKeypoints) })
	end
	return sequence
end

function Base:Emit(state)
	local muzzleModuleFX = state.BarrelAttachment.MuzzleModuleFX

	if not state.MuzzleFXInitialized then
		state.MuzzleFXInitialized = true
		state.MuzzleEffects = state.MuzzleEffects or muzzleModuleFX:GetChildren()
		local hsvChanges = state.Model:GetAttribute("HSVChanges")
		for _, muzzleEffect in state.MuzzleEffects do
			if muzzleEffect:IsA("Light") then
				muzzleEffect.Parent = muzzleEffect.Parent.Parent
				muzzleEffect.Color = changeHue(muzzleEffect.Color, hsvChanges) -- inferred equivalent call
			elseif muzzleEffect:IsA("ParticleEmitter") or muzzleEffect:IsA("Beam") or muzzleEffect:IsA("Trail") then
				muzzleEffect.Color = changeColorSequenceHue(muzzleEffect.Color, hsvChanges)
			end
		end
	end

	if not state.MuzzleTimesShot then
		state.MuzzleTimesShot = 0
	end

	state.MuzzleTimesShot += 1

	local randomValue = math.random(1, 100)
	for _, beam in state.MuzzleEffects do
		if (beam.Name:sub(1, 7) == "FlashFX" or beam.Name:sub(1, 5) == "Smoke") and not beam:IsA("Beam") then
			if state.MuzzleTimesShot >= math.random(3, 6) and beam.Name:sub(1, 7) == "FlashFX" then
				state.MuzzleTimesShot = 0
			else
				beam.Enabled = true
			end
		elseif
			(beam.Name:sub(1, 7) == "FlashFX" or beam.Name:sub(1, 5) == "Smoke")
			and beam:IsA("Beam")
			and randomValue <= 25
		then
			beam.Enabled = true
		end
	end
	local muzzleEffects = state.MuzzleEffects

	task.delay(1 / 30, function()
		for _, muzzleEffect in muzzleEffects do
			if muzzleEffect.Name:sub(1, 7) == "FlashFX" or muzzleEffect.Name:sub(1, 5) == "Smoke" then
				muzzleEffect.Enabled = false
			end
		end

		local now = os.clock()

		local muzzleLastShots = state.MuzzleLastShots
		if not muzzleLastShots then
			muzzleLastShots = {}
			state.MuzzleLastShots = muzzleLastShots
		end
		muzzleLastShots[muzzleModuleFX] = now
		if not muzzleModuleFX.Parent then return end

		local trail = muzzleModuleFX.Trail

		trail.Enabled = false

		task.wait(0.3)

		if muzzleLastShots[muzzleModuleFX] == now then
			trail.Enabled = true

			task.wait(1.25)
			if muzzleLastShots[muzzleModuleFX] == now then
				trail.Enabled = false
			end
		end
	end)
end

return Base