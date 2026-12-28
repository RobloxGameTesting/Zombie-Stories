local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local HexedGrace = BaseStatus.extend("HexedGrace")

HexedGrace.DisplayName = "Tarnished Aurora"
HexedGrace.Icon = ""
HexedGrace.Description = [[
[Applies to Auric Grace Only]
-Max Stacks: 30
-For every stack,
·Headshot damage +5%
·Recoil +5%]]

HexedGrace.Color = Color3.fromRGB(255, 200, 60)
HexedGrace.DefaultPotency = 1
HexedGrace.PotencyCeiling = 30
HexedGrace.StackMode = "Stack"

local color = Color3.fromRGB(255, 200, 60)
local color2 = Color3.fromRGB(255, 240, 176)
local color3 = Color3.fromRGB(160, 64, 255)
local color4 = Color3.fromRGB(106, 31, 208)
local color5 = Color3.fromRGB(255, 90, 210)

local list = {
	{
		{ Y = 0.9, Out = 1, Back = 0.9, Lift = 0.1, Width = 0.25, Curve = 0.8 },
	},
	{
		{ Y = 0.4, Out = 1.3, Back = 1.1, Lift = 0.25, Width = 0.35, Curve = 1 },
		{ Y = 1.7, Out = 1.2, Back = 1, Lift = -0.2, Width = 0.35, Curve = 1 },
	},
	{
		{ Y = 0.1, Out = 1.8, Back = 1.5, Lift = 0.35, Width = 0.45, Curve = 1.2 },
		{ Y = 1.2, Out = 1.6, Back = 1.3, Lift = -0.3, Width = 0.45, Curve = 1.2 },
		{ Y = 2.2, Out = 1.4, Back = 1.1, Lift = 0.2, Width = 0.45, Curve = 1.2 },
	},
}

local list2 = {
	{ StartY = -0.6, EndY = 3.4, Z = 0.45 },
	{ StartY = 1.2, EndY = 3.3, Z = -0.2 },
	{ StartY = -2.2, EndY = -0.7, Z = 0.2 },
}
local width = { 0.04, 0.06, 0.08 }

local list3 = { -1.2, 0.8, 2.6 }
local list4 = { 0, 1.1, 1.4 }

local list5 = {
	{ Brightness = 0.48, Range = 5, Color = color3 },
	{ Brightness = 0.84, Range = 6, Color = color3 },
	{ Brightness = 1.32, Range = 7, Color = color },
}

local function sequence(...): ColorSequence
	local args = { ... }
	local colorSequenceKeypoints = {}
	for i, color in args do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / (#args - 1), color))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local function findAuraPart(model) -- 1 equivalent call inferred from this helper
	local keyParts = model:FindFirstChild("KeyParts")
	local handle = keyParts and keyParts:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		return handle
	end
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local function emitLossBurst(parent, p: number, p2: number)
	local tarnishedBurst = Instance.new("ParticleEmitter")
	tarnishedBurst.Name = "TarnishedBurst"
	tarnishedBurst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	tarnishedBurst.Enabled = false
	tarnishedBurst.Rate = 0
	tarnishedBurst.Color = sequence(color2, color3)
	tarnishedBurst.LightEmission = 0.6
	tarnishedBurst.Lifetime = NumberRange.new(0.3, 0.5)
	tarnishedBurst.Speed = NumberRange.new(2, 4)
	tarnishedBurst.SpreadAngle = Vector2.new(180, 180)
	tarnishedBurst.Drag = 4
	tarnishedBurst.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, p2 * 0.2),
		NumberSequenceKeypoint.new(1, 0),
	})
	tarnishedBurst.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	tarnishedBurst.Parent = parent
	tarnishedBurst:Emit(math.max(2, math.floor(math.min(p * 0.5 + 6, 20) * p2)))
	Debris:AddItem(tarnishedBurst, 1)
end

local function newAttachment(parent, cframe: CFrame, list) -- 7 equivalent calls inferred from this helper
	local attachment = Instance.new("Attachment")
	attachment.CFrame = cframe
	attachment.Parent = parent
	table.insert(list, attachment)
	return attachment
end

local function newBeam(attachment0, attachment1, parent, list) -- 3 equivalent calls inferred from this helper
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment0
	beam.Attachment1 = attachment1
	beam.Enabled = false
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Parent = parent
	table.insert(list, beam)
	return beam
end

local function addRibbons(auraPart, data, p: number, value, tarnishedGlows)
	local attachment = newAttachment( -- inferred equivalent call
		auraPart,
		CFrame.new(0, data.Y, 0) * CFrame.Angles(0, 0, math.rad(-90)),
		tarnishedGlows
	)

	local attachment2 = newAttachment( -- inferred equivalent call
		auraPart,
		CFrame.new(p * data.Out, data.Y - data.Back, data.Lift) * CFrame.Angles(0, 0, math.rad(90)),
		tarnishedGlows
	)
	local beam = newBeam(attachment, attachment2, auraPart, tarnishedGlows) -- inferred equivalent call
	beam.Segments = 24
	beam.Color = sequence(color, color3, color4)
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.6),
		NumberSequenceKeypoint.new(0.7, 0.8),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.CurveSize0 = data.Curve
	beam.CurveSize1 = -data.Curve * 0.6
	table.insert(value.Beams, { Beam = beam, Width = data.Width, Taper = 0.15 })
	local beam2 = newBeam(attachment, attachment2, auraPart, tarnishedGlows) -- inferred equivalent call
	beam2.Segments = 24
	beam2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	beam2.TextureMode = Enum.TextureMode.Wrap
	beam2.TextureLength = 0.7
	beam2.TextureSpeed = 2
	beam2.Color = sequence(color2, color)
	beam2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.25),
		NumberSequenceKeypoint.new(0.7, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam2.CurveSize0 = data.Curve * 0.8
	beam2.CurveSize1 = -data.Curve * 0.8 * 0.6
	table.insert(value.Beams, { Beam = beam2, Width = data.Width * 0.6, Taper = 0.15 })
end

local function addEdgeLines(auraPart, value, tarnishedGlows)
	for _, item in list2 do
		local attachment = newAttachment(auraPart, CFrame.new(-0.08, item.StartY, item.Z), tarnishedGlows) -- inferred equivalent call
		local attachment2 = newAttachment(auraPart, CFrame.new(-0.08, item.EndY, item.Z), tarnishedGlows) -- inferred equivalent call
		local beam = newBeam(attachment, attachment2, auraPart, tarnishedGlows) -- inferred equivalent call

		beam.Segments = 1
		beam.Color = sequence(color, color2, color)
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.1, 0.25),
			NumberSequenceKeypoint.new(0.9, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		})
		table.insert(value.Beams, { Beam = beam, Width = width, Taper = 1 })
	end
end

local function addHalo(auraPart, value, list, tarnishedGlows)
	for _, y in list3 do
		local attachment = newAttachment(auraPart, CFrame.new(-0.08, y, 0), tarnishedGlows) -- inferred equivalent call
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.Enabled = false
		particleEmitter.Rate = 1.2
		particleEmitter.Lifetime = NumberRange.new(2.4, 2.6)
		particleEmitter.Speed = NumberRange.new(0, 0)
		particleEmitter.Rotation = NumberRange.new(0, 360)
		particleEmitter.RotSpeed = NumberRange.new(-15, 15)
		particleEmitter.LightEmission = 1
		particleEmitter.LightInfluence = 0
		particleEmitter.ZOffset = -1
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 0.94),
			NumberSequenceKeypoint.new(1, 1),
		})
		particleEmitter.Parent = attachment
		table.insert(value.Emitters, { Emitter = particleEmitter, Rate = 1.2 })
		table.insert(list, particleEmitter)
	end
end

local function addSparkles(parent, value, tarnishedGlows)
	for _, emissionDirection in { Enum.NormalId.Right, Enum.NormalId.Left } do
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.Enabled = false
		particleEmitter.Rate = 16
		particleEmitter.EmissionDirection = emissionDirection
		particleEmitter.Lifetime = NumberRange.new(0.6, 1.1)
		particleEmitter.Speed = NumberRange.new(0.5, 2)
		particleEmitter.SpreadAngle = Vector2.new(25, 25)
		particleEmitter.Drag = 1.5
		particleEmitter.Rotation = NumberRange.new(0, 360)
		particleEmitter.RotSpeed = NumberRange.new(-60, 60)
		particleEmitter.LightEmission = 1
		particleEmitter.LightInfluence = 0
		particleEmitter.Color = sequence(Color3.new(1, 1, 1), color, color5)
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.3),
			NumberSequenceKeypoint.new(1, 0),
		})
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		particleEmitter.Parent = parent
		table.insert(tarnishedGlows, particleEmitter)
		table.insert(value.Emitters, { Emitter = particleEmitter, Rate = 16 })
	end
end

local function addOrbits(parent, value, list, tarnishedGlows)
	local colors = { sequence(color2, color), sequence(color, color3), sequence(color3, color4) }
	for i = 1, 3 do
		local attachment = newAttachment(parent, CFrame.new(), tarnishedGlows) -- inferred equivalent call
		local attachment1 = newAttachment(parent, CFrame.new(), tarnishedGlows) -- inferred equivalent call
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment1
		trail.Enabled = false
		trail.Color = colors[(i - 1) % #colors + 1]
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0.1),
		})
		trail.Lifetime = 0.7
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.FaceCamera = true
		trail.Parent = parent
		table.insert(tarnishedGlows, trail)
		table.insert(value.Trails, trail)
		table.insert(list, { Start = attachment, End = attachment1, Phase = (i - 1) / 3 })
	end
end

function HexedGrace.AttachAura(instance, p, p2)
	local parentModule = require(script.Parent.Parent)
	local auraPart = findAuraPart(instance) -- inferred equivalent call
	local containerFor = auraPart and parentModule.containerFor(p)
	if not auraPart or not containerFor then
		return function() end
	end

	local tarnishedGlows = {}
	local valuesByKey = ({})
	local list6 = {}
	local list7 = {}
	for i = 1, 3 do
		valuesByKey[i] = { Beams = {}, Emitters = {}, Trails = {} }
	end

	addEdgeLines(auraPart, valuesByKey[1], tarnishedGlows)
	for k, item in list do
		for _, data in item do
			addRibbons(auraPart, data, -1, valuesByKey[k], tarnishedGlows)
			addRibbons(auraPart, data, 1, valuesByKey[k], tarnishedGlows)
		end
	end
	addHalo(auraPart, valuesByKey[2], list6, tarnishedGlows)
	addSparkles(auraPart, valuesByKey[3], tarnishedGlows)
	addOrbits(auraPart, valuesByKey[3], list7, tarnishedGlows)

	local tarnishedGlow = Instance.new("PointLight")
	tarnishedGlow.Name = "TarnishedGlow"
	tarnishedGlow.Enabled = false
	tarnishedGlow.Parent = auraPart
	table.insert(tarnishedGlows, tarnishedGlow)

	local potency = parentModule.getPotency(p, HexedGrace.ClassName)
	local lastAiming = false
	local scaledPotency = 0

	local function refresh()
		scaledPotency = math.min(math.floor(potency / 10), 3)
		local v = if lastAiming then 0.2 else 1
		local v2 = if lastAiming then 0.5 else 1

		for i, value in valuesByKey do
			local enabled = i <= scaledPotency
			for _, beam in value.Beams do
				beam.Beam.Enabled = enabled
				if enabled then
					local v3 = if type(beam.Width) == "table" then beam.Width[scaledPotency] else beam.Width
					beam.Beam.Width0 = v3 * v2
					beam.Beam.Width1 = v3 * beam.Taper * v2
				end
			end
			for _, emitter in value.Emitters do
				emitter.Emitter.Enabled = enabled
				emitter.Emitter.Rate = emitter.Rate * v
			end
			for _, trail in value.Trails do
				trail.Enabled = enabled
			end
		end

		tarnishedGlow.Enabled = scaledPotency > 0
		if scaledPotency == 0 then
			return
		end
		local item = list5[scaledPotency]
		tarnishedGlow.Brightness = item.Brightness * v
		tarnishedGlow.Range = item.Range
		tarnishedGlow.Color = item.Color

		local item2 = list4[scaledPotency]
		local color6 = if scaledPotency >= 3 then sequence(color, color3) else sequence(color3, color4)
		for _, item3 in list6 do
			item3.Size = NumberSequence.new(math.max(item2, 0.01))
			item3.Color = color6
		end
	end
	refresh()

	local connections = {}
	table.insert(
		connections,
		containerFor.Changed:Connect(function(kind: string, p: string, p3)
			if p ~= HexedGrace.ClassName then
				return
			end
			local minPotency = potency
			potency = if kind == "Remove" or not p3 then 0 else p3.Potency
			refresh()
			if kind ~= "Remove" and potency < minPotency then
				emitLossBurst(auraPart, minPotency - potency, if lastAiming then 0.2 else 1)
			end
		end)
	)

	table.insert(
		connections,
		RunService.Heartbeat:Connect(function()
			if p2 then
				local aiming = p2.Aiming == true
				if aiming ~= lastAiming then
					lastAiming = aiming
					refresh()
				end
			end
			if scaledPotency < 3 then
				return
			end
			local now = os.clock()
			local v = (lastAiming and 0.5 or 1) * 0.55
			for _, item in list7 do
				local angle = now * 3 + item.Phase * math.pi * 2
				local difference = math.abs((now * 0.35 + item.Phase) % 2 - 1)
				local vector3 = Vector3.new(
					math.cos(angle) * v + -0.08,
					difference * 4.8 + -1.6,
					math.sin(angle) * v
				)

				item.Start.CFrame = CFrame.new(vector3)
				item.End.CFrame = CFrame.new(vector3 + Vector3.new(0, 0.07, 0))
			end
		end)
	)

	local done = false
	local function cleanup()
		if done then
			return
		end
		done = true
		for _, connection in connections do
			connection:Disconnect()
		end
		for _, tarnishedGlow in tarnishedGlows do
			tarnishedGlow:Destroy()
		end
	end
	instance.Destroying:Once(cleanup)
	return cleanup
end

return HexedGrace