local SoundService = game:GetService("SoundService")

local soundHolder = Instance.new("Folder")
soundHolder.Name = "SoundHolder"
soundHolder.Parent = workspace.Ignore

local SoundUtil = {}

SoundUtil.SoundCache = {}

function SoundUtil:CreateSound(sound)
	if not sound then return end
	local sound2 = Instance.new("Sound")
	local text = sound
	if typeof(sound) == "table" then
		text = sound.SoundId or ""
		sound2.Volume = math.min(sound.Volume, 0.75)
		sound2.PlaybackRegionsEnabled = sound.PlaybackStart ~= nil
		if sound2.PlaybackRegionsEnabled then
			sound2.PlaybackRegion = NumberRange.new(sound.PlaybackStart, 999999)
		end
	end
	local text2 = not string.find(text, "rbxassetid://") and "rbxassetid://" or ""
	sound2.SoundId = text2 .. text
	sound2.Parent = soundHolder

	for _, child in script.Effects:GetChildren() do
		child:Clone().Parent = sound2
	end

	return { Sound = sound2 }
end

function SoundUtil:CreateSoundGroup(sound)
	local v = {
		SFX = {},
		SoundIndex = 1,
	}

	local key = typeof(sound) == "table" and sound.SoundId or sound

	for _ = 1, 15 do
		local sound2 = self:CreateSound(sound)
		table.insert(v.SFX, sound2)
	end

	self.SoundCache[key] = v
end

function SoundUtil:PlaySound(sound, position: Vector3?, flag: boolean?)
	if not sound then return end

	local key = typeof(sound) == "table" and sound.SoundId or sound
	if not self.SoundCache[key] then
		self:CreateSoundGroup(sound)
	end
	local sound2 = self.SoundCache[key]

	local entry = sound2.SFX[sound2.SoundIndex]
	local primary = SoundService:FindFirstChild("Primary")
	if primary and primary:FindFirstChild("GoldenHourGunfire") then
		entry.Sound.SoundGroup = if flag then primary.GoldenHourGunfire else nil
	end

	entry.Sound.Pitch = 1 + math.random(-100, 100) * 0.001

	sound2.SoundIndex = sound2.SoundIndex % #sound2.SFX + 1

	if position then
		local attachment = Instance.new("Attachment")
		attachment.Position = position
		attachment.Parent = workspace.Terrain
		entry.Sound.Parent = attachment
		entry.Sound:Play()
		task.delay(5, function()
			if entry.Sound.Parent == attachment then
				entry.Sound.Parent = soundHolder
			end
			attachment:Destroy()
		end)
	else
		entry.Sound.Parent = soundHolder
		SoundService:PlayLocalSound(entry.Sound)
	end
end

return SoundUtil