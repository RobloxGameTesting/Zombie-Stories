local ChangedSettings = {}

local parent = script.Parent.Parent
local resources = parent:WaitForChild("Resources")
local Settings = require("@game/ReplicatedStorage/common/Settings")
local MainMenuThemes = require("@game/ReplicatedStorage/common/Settings/MainMenuThemes")
local peek = require("@game/ReplicatedStorage/Packages/Fusion").peek

local function applyTheme(key) -- 2 equivalent calls inferred from this helper
	local option = MainMenuThemes.Options[key] or MainMenuThemes.Options[MainMenuThemes.Ambience]
	resources.OST.SoundId = option.SoundId
	resources.OST.ReverbSoundEffect.Enabled = option.Reverb == true
	resources.OST.PlaybackSpeed = option.PlaybackSpeed or 1
end

function ChangedSettings.ApplySavedTheme()
	applyTheme(peek(Settings.Sound.MainMenuTheme)) -- inferred equivalent call
end

function ChangedSettings.Init()
	local bindableEvent = Instance.new("BindableEvent")

	Settings.SettingsChanged:Connect(function(list, p)
		if typeof(list) == "table" and list[1] == "Sound" and list[2] == "MainMenuTheme" then
			applyTheme(p) -- inferred equivalent call
		end
	end)

	resources:WaitForChild("ChangedSettings").Event:Connect(function(a, b)
		bindableEvent:Fire(a, b)
	end)
	local ready = Instance.new("BoolValue")
	ready.Name = "Ready"
	ready.Parent = resources.ChangedSettings

	return bindableEvent.Event
end

return ChangedSettings