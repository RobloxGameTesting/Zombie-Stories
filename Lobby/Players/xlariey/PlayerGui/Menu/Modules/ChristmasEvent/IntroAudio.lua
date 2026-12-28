local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local IntroAudio = {}

IntroAudio.Stems = {
	Music = { Id = 92502737817129, Volume = 0.35, Music = true },
	Effects = {
		Id = 83632131448156,
		Volume = 0.65,
	},
}
local sounds

local function group(music): Instance? -- 1 equivalent call inferred from this helper
	local primary = SoundService:FindFirstChild("Primary")
	return if music and primary then primary:FindFirstChild("Music") else primary
end

local function tween(instance, duration, goal) -- 3 equivalent calls inferred from this helper
	local tween2 = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear), goal)
	tween2:Play()
	return tween2
end

function IntroAudio.Build()
	if not sounds then
		sounds = {}
		for k, stem in IntroAudio.Stems do
			if stem.Id ~= 0 then
				local sound = Instance.new("Sound")
				sound.Name = "XmasIntro" .. k
				sound.SoundId = "rbxassetid://" .. stem.Id
				sound.Volume = stem.Volume
				sound.SoundGroup = group(stem.Music) -- inferred equivalent call
				sound.Parent = SoundService
				table.insert(sounds, sound)
			end
		end
	end
	return sounds
end

function IntroAudio.Ready(): boolean
	if not sounds or #sounds ~= 2 then
		return false
	end
	for _, sound in sounds do
		if not sound.IsLoaded then
			return false
		end
	end
	return true
end

function IntroAudio.Discard()
	for _, sound in sounds or {} do
		sound:Destroy()
	end
	sounds = nil
end

function IntroAudio.Duck(p: number)
	local resources = script.Parent.Parent.Parent:FindFirstChild("Resources")
	local ost = resources and resources:FindFirstChild("OST")
	if not ost then
		return nil
	end
	local xmasIntroDuck = Instance.new("EqualizerSoundEffect")
	xmasIntroDuck.Name = "XmasIntroDuck"
	xmasIntroDuck.LowGain = 0
	xmasIntroDuck.MidGain = 0
	xmasIntroDuck.HighGain = 0
	xmasIntroDuck.Parent = ost
	tween(xmasIntroDuck, 0.4, { LowGain = p, MidGain = p, HighGain = p }) -- inferred equivalent call
	return function()
		local clamped = math.max(p, -30)
		xmasIntroDuck.LowGain = clamped
		xmasIntroDuck.MidGain = clamped
		xmasIntroDuck.HighGain = clamped
		tween(xmasIntroDuck, 1.6, { LowGain = 0, MidGain = 0, HighGain = 0 }).Completed:Once(function() -- inferred equivalent call
			xmasIntroDuck:Destroy()
		end)
	end
end

function IntroAudio.Start()
	local sounds2 = IntroAudio.Build()
	sounds = nil
	local duck = if IntroAudio.Stems.Music.Id ~= 0 then IntroAudio.Duck(-60) else nil
	local soundSet = {}
	for _, sound in sounds2 do
		sound:Play()
	end
	return {
		Sync = function(timePosition)
			for _, sound in sounds2 do
				if not soundSet[sound] and sound.IsLoaded and sound.TimePosition > 0 then
					soundSet[sound] = true
					if math.abs(sound.TimePosition - timePosition) > 0.15 then
						sound.TimePosition = timePosition
					end
				end
			end
		end,
		Stop = function()
			if duck then
				duck()
			end
			for _, sound in sounds2 do
				tween(sound, 0.35, { Volume = 0 }).Completed:Once(function() -- inferred equivalent call
					sound:Destroy()
				end)
			end
		end,
	}
end

return IntroAudio