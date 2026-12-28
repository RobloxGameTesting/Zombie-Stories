local TweenService = game:GetService("TweenService")

local LoopSFX = {}

local function SoundCreator(items)
	local sound = Instance.new("Sound")
	for k, item in items do
		sound[k] = item
	end
	local text = not string.find(sound.SoundId, "rbxassetid://") and "rbxassetid://" or ""
	sound.SoundId = text .. sound.SoundId
	local primary = game:GetService("SoundService"):FindFirstChild("Primary")
	if primary and primary:FindFirstChild("GoldenHourGunfire") then
		sound.SoundGroup = primary.GoldenHourGunfire
	end
	return sound
end

function LoopSFX:Init(state)
	local config = state.Config

	state.StartSFX = SoundCreator(config.Shooting_Start)
	state.LoopSFX = SoundCreator(config.Shooting_Loop)
	state.EndSFX = SoundCreator(config.Shooting_End)
	repeat
		task.wait()
	until state.Viewmodel.Model
	local handle = state.Viewmodel.Model.KeyParts.Handle

	state.StartSFX.Parent = handle
	state.LoopSFX.Parent = handle
	state.EndSFX.Parent = handle
end

function LoopSFX:Start(state)
	if not state.LoopSFX_Playing then
		state.LoopSFX_Playing = true
		state.LoopSFX.TimePosition = state.Config.Shooting_Loop.PlaybackRegion
			and state.Config.Shooting_Loop.PlaybackRegion.Min
			or 0
		state.StartSFX.TimePosition = state.Config.Shooting_Start.PlaybackRegion.Min
		state.StartSFX.Volume = state.Config.Shooting_Start.Volume or 0.5
		state.LoopSFX.Volume = state.Config.Shooting_Loop.Volume or 0.5
		TweenService:Create(state.StartSFX, TweenInfo.new(0.01, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Volume = state.StartSFX.Volume,
		}):Play()
		TweenService:Create(state.LoopSFX, TweenInfo.new(0.01, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Volume = state.LoopSFX.Volume,
		}):Play()
		state.LoopSFX:Play()
		state.StartSFX:Play()
	end
end

function LoopSFX:Stop(state)
	if state.LoopSFX_Playing then
		state.LoopSFX_Playing = false
		TweenService:Create(state.StartSFX, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Volume = 0,
		}):Play()
		TweenService:Create(state.LoopSFX, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Volume = 0,
		}):Play()
		state.EndSFX.TimePosition = state.Config.Shooting_End.PlaybackRegion.Min
		state.EndSFX:Play()
	end
end

return LoopSFX