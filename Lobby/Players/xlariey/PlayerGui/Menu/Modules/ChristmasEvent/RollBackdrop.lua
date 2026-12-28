local Lighting = game:GetService("Lighting")
local RollBackdrop = {}
RollBackdrop.__index = RollBackdrop

local function plate(parent, name, size) -- 4 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.Transparency, part.CastShadow = true, 1, false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Size = size
	part.Parent = parent
	return part
end

local function sheet(parent, face, className, y)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = face
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surfaceGui.CanvasSize = Vector2.new(y, y)
	surfaceGui.LightInfluence = 0
	local instance = Instance.new(className)
	instance.Size = UDim2.fromScale(1, 1)
	instance.BorderSizePixel = 0
	instance.Parent = surfaceGui
	surfaceGui.Parent = parent
	return instance
end

function RollBackdrop.new(parent, reduced)
	local self = setmetatable({ Reduced = reduced, Spin = 0, Shown = 0, Glow = 0 }, RollBackdrop)

	self.Blur = Instance.new("DepthOfFieldEffect")
	self.Blur.Name = "XmasRollBlur"
	self.Blur.NearIntensity, self.Blur.FarIntensity, self.Blur.InFocusRadius = 0, 0, 4
	self.Blur.Parent = Lighting

	self.Wall = plate(parent, "VeilWall", Vector3.new(160, 60, 0.05)) -- inferred equivalent call
	self.Floor = plate(parent, "VeilFloor", Vector3.new(160, 0.05, 40)) -- inferred equivalent call
	self.Veils = {
		sheet(self.Wall, Enum.NormalId.Front, "Frame", 16),
		sheet(self.Floor, Enum.NormalId.Top, "Frame", 16),
	}
	for _, veil in self.Veils do
		veil.BackgroundColor3, veil.BackgroundTransparency = Color3.fromRGB(4, 7, 14), 1
	end

	self.Fan = plate(parent, "Rays", Vector3.new(0.2, 0.2, 0.2)) -- inferred equivalent call
	self.Beams = {}
	local attachment = Instance.new("Attachment")
	attachment.Parent = self.Fan
	for i = 1, 12 do
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = self.Fan
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Width0 = 0.2
		beam.FaceCamera, beam.Segments = true, 1
		beam.LightEmission, beam.LightInfluence = 1, 0
		beam.Enabled = false
		beam.Parent = self.Fan
		self.Beams[i] = beam
	end

	self.Ring = plate(parent, "Ring", Vector3.new(1, 0.05, 1)) -- inferred equivalent call
	self.RingImage = sheet(self.Ring, Enum.NormalId.Top, "ImageLabel", 512)
	self.RingImage.BackgroundTransparency, self.RingImage.ImageTransparency = 1, 1
	self.RingImage.Image = "rbxassetid://2866648598"
	return self
end

function RollBackdrop:Pulse(imageColor, radius, seconds)
	self.Wave = { Time = 0, Radius = radius, Seconds = seconds }
	self.RingImage.ImageColor3 = imageColor
	for _, beam in self.Beams do
		beam.Color = ColorSequence.new(imageColor)
	end
end

function RollBackdrop:Step(dt, target, position, y, p, p2)
	self.Shown += (p - self.Shown) * (1 - math.exp(-dt * 9))
	for _, veil in self.Veils do
		veil.BackgroundTransparency = 1 - self.Shown
	end
	self.Blur.FocusDistance = (target - position).Magnitude
	self.Blur.FarIntensity = math.min(1, self.Shown * 2)
	local cframe = CFrame.lookAt(position, Vector3.new(target.X, position.Y, target.Z)) * CFrame.new(0, 0, 3)

	local vector = cframe.Rotation + Vector3.new(cframe.X, y + 0.06, cframe.Z)
	self.Wall.CFrame = vector + Vector3.new(0, 30, 0)
	self.Floor.CFrame = vector + cframe.LookVector * 20.025 - Vector3.new(0, 0.025, 0)

	local cframe2 = CFrame.lookAt(position, target) * CFrame.new(0, 0, 1.5)
	if not self.Reduced then
		self.Spin += dt * 0.35
	end
	self.Fan.CFrame = cframe2
	self.Glow += (p2 - self.Glow) * (1 - math.exp(-dt * 14))
	local enabled = self.Glow > 0.02
	local numberSequence = if enabled then NumberSequence.new(1 - 0.5 * self.Glow, 1) else nil
	local y2 = position.Y - y - 0.2
	for i, beam in self.Beams do
		beam.Enabled = enabled
		if numberSequence then
			local angle = self.Spin + 2 * math.pi * i / 12
			local y3 = math.sin(angle)

			local v = if y3 < 0 then math.min(9, y2 / -y3) else 9
			beam.Attachment1.Position = Vector3.new(math.cos(angle), y3, 0) * v
			beam.Width1 = (i % 2 == 0 and 2.6 or 1.5) * v / 9
			beam.Transparency = numberSequence
		end
	end

	local wave = self.Wave
	if wave then
		wave.Time += dt
		local clamped = math.min(1, wave.Time / wave.Seconds)
		local x = 2 * wave.Radius * ((1 - (1 - clamped) ^ 3) * 0.75 + 0.25)
		self.Ring.Size = Vector3.new(x, 0.05, x)
		self.Ring.CFrame = CFrame.new(position.X, y + 0.12, position.Z)
		self.RingImage.ImageTransparency = clamped * 0.85 * clamped + 0.15
		if clamped >= 1 then
			self.Wave = nil
		end
	end
end

function RollBackdrop:Destroy()
	self.Blur:Destroy()
end

return RollBackdrop