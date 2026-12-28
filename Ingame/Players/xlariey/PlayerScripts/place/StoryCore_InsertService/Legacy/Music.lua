local Music = {}

local currentSound
local flag = false
local flag2 = false

local function lerp(volume, p, t) -- 1 equivalent call inferred from this helper
	return volume * (1 - t) + p * t
end

function Music:DoMusic(soundId, volume, timePosition, duration, p, duration2, playbackSpeed)
	local sound = Instance.new("Sound")
	sound.Parent = script
	sound.SoundId = soundId
	sound.SoundGroup = game.SoundService.Primary.Music
	sound.Volume = 0
	if flag == true then
		flag2 = true
		repeat
			wait()
		until flag == false
		flag2 = false
	end
	local flag3 = false
	if currentSound then
		if duration2 and duration2 > 0 then
			local currentSound2 = currentSound

			local volume2 = currentSound2.Volume

			local v = 1 / duration2
			local startTime = tick()

			local renderSteppedConnection
			renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function(_)
				local now = tick()
				local elapsed = now - startTime
				currentSound2.Volume = lerp(volume2, 0, elapsed * v) -- inferred equivalent call

				if elapsed > duration2 or currentSound2.Volume <= 0 then
					renderSteppedConnection:Disconnect()
					currentSound2:Stop()
					currentSound2:Destroy()
					flag3 = true
				end
			end)
		else
			currentSound:Stop()
			currentSound:Destroy()
		end
	else
		flag3 = true
	end
	currentSound = sound
	if p == true and not flag3 then
		repeat
			wait()
		until flag3 == true
	end

	sound:Play()
	if soundId == "rbxassetid://11420933" then
		sound.PlaybackSpeed = 0.8
		sound.Looped = true
	end
	sound.PlaybackSpeed = playbackSpeed or 1
	sound.TimePosition = timePosition
	if duration > 0 then
		local soundVolume = sound.Volume

		local v = 1 / duration
		local startTime = tick()

		flag = true

		local function lerp2(volume, volume2, t) -- 1 equivalent call inferred from this helper
			return volume * (1 - t) + volume2 * t
		end

		local renderSteppedConnection
		renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function(_)
			local now = tick()
			local elapsed = now - startTime
			sound.Volume = lerp2(soundVolume, volume, elapsed * v) -- inferred equivalent call

			if elapsed > duration or sound.Volume >= volume or flag2 == true then
				renderSteppedConnection:Disconnect()
				flag = false
			end
		end)
	else
		sound.Volume = volume
	end
end

game.ReplicatedStorage.common.Remotes.Net.OnClientEvent:Connect(function(
	kind,
	soundId,
	volume,
	timePosition,
	duration,
	p,
	duration2,
	playbackSpeed
)
	if kind == "DoMusic" then
		Music:DoMusic(soundId, volume, timePosition, duration, p, duration2, playbackSpeed)
	end
end)

return Music