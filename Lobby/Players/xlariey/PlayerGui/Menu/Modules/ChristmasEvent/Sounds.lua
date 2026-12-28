local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Sounds = {}

Sounds.List = {
	Toss = { Id = 137934807116399, Fallback = 92617871621489, Volume = 0.35, Speed = 0.7 },
	Bounce = { Id = 87831224341496, Fallback = 129190194679291, Volume = 0.4, Speed = 0.6 },
	Tick = { Id = 75198753684474, Fallback = 129190194679291, Volume = 0.35 },

	Pulse = { Id = 137651467944493, Fallback = 129190194679291, Volume = 0.7, Speed = 0.45 },

	Swell = { Id = 114875946712352, Volume = 0.45, Length = 2.15 },
	Riser = { Id = 129230435465622, Volume = 0.6, Length = 4.35 },

	Boom = { Id = 86128111298772, Volume = 0.8 },
	Win = { Id = 112338437561408, Fallback = 4612378086, Volume = 0.55 },
	Epic = { Id = 94207384112427, Fallback = 4612378086, Volume = 1.05, Speed = 0.9 },
	Legend = { Id = 78857858094282, Fallback = 4612378086, Volume = 0.9, Speed = 0.8 },

	Glow = { Id = 102671977872001, Volume = 0.45 },

	Skip = { Id = 5797580410, Volume = 0.5 },

	Bells = { Id = 133215396911856, Volume = 0.35 },

	Laugh = { Id = 111372706907728, Volume = 0.6 },
	Chuckle = { Id = 75231911324705, Volume = 0.6 },
	WearyLaugh = { Id = 137807780222595, Volume = 0.6 },
}

function Sounds.Create(key, value: number?): Instance?
	local item = Sounds.List[key]
	local v = if item.Id ~= 0 then item.Id else item.Fallback
	if not v then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = "Xmas" .. key
	sound.SoundId = "rbxassetid://" .. v
	sound.Volume = item.Volume or 0.4

	sound.PlaybackSpeed = (value or 1) * (item.Id == 0 and item.Speed or 1)
	sound.PlayOnRemove = false
	sound.SoundGroup = SoundService:FindFirstChild("Primary")
	sound.Parent = SoundService
	return sound
end

function Sounds.Play(p, value)
	local sounds = Sounds.Create(p, value)
	if not sounds then
		return nil
	end
	sounds.Ended:Once(function()
		sounds:Destroy()
	end)
	task.delay(12, sounds.Destroy, sounds)
	sounds:Play()
	return sounds
end

local function fade(instance, duration, volume)
	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Volume = volume })
	tween:Play()
	return tween
end

function Sounds.Hold(key, duration)
	local sounds = Sounds.Create(key)
	if sounds then
		sounds.Looped = true
		sounds.Volume = 0
		sounds:Play()
		fade(sounds, duration, Sounds.List[key].Volume)
	end
	return sounds
end

function Sounds.Fade(instance)
	fade(instance, 0.6, 0).Completed:Once(function()
		instance:Destroy()
	end)
end

function Sounds.Rise(key, p)
	local sound = Sounds.Play(key)
	if sound then
		sound.TimePosition = math.max(0, Sounds.List[key].Length - p)
	end
	return sound
end

local saintNickSounds

function Sounds.Preload()
	if saintNickSounds then
		return
	end
	saintNickSounds = Instance.new("Folder")
	saintNickSounds.Name = "SaintNickSounds"
	for name, item in Sounds.List do
		if item.Id ~= 0 then
			local sound = Instance.new("Sound")
			sound.Name = name
			sound.SoundId = "rbxassetid://" .. item.Id
			sound.Parent = saintNickSounds
		end
	end
	saintNickSounds.Parent = SoundService
	pcall(ContentProvider.PreloadAsync, ContentProvider, saintNickSounds:GetChildren())
end

local sound

function Sounds.Say(p, value)
	if sound then
		sound:Destroy()
	end
	sound = Sounds.Play(p, value)
end

return Sounds