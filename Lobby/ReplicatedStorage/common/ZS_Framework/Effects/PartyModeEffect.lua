local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local Bin = require(ReplicatedStorage.Packages.Bin)
local bin, fn = Bin()

local function togglePartyMode()
	local partyModeEnabled = GameState.Data.Variables.PartyModeEnabled

	fn()

	if not partyModeEnabled then
		return
	end

	local primary = SoundService:WaitForChild("Primary")
	local music = primary:WaitForChild("Music")

	local partyModeMusicGroup = bin(Instance.new("SoundGroup"))
	partyModeMusicGroup.Name = "PartyModeMusicGroup"
	partyModeMusicGroup.Volume = music:GetAttribute("Volume") or 1
	partyModeMusicGroup.Parent = primary

	bin(music:GetAttributeChangedSignal("Volume"):Connect(function()
		partyModeMusicGroup.Volume = music:GetAttribute("Volume") or 1
	end))

	local partyModeMusic = bin(Instance.new("Sound"))
	partyModeMusic.Name = "PartyModeMusic"
	partyModeMusic.SoundId = "rbxassetid://80336684189373"
	partyModeMusic.Looped = true
	partyModeMusic.Volume = 1
	partyModeMusic.SoundGroup = partyModeMusicGroup
	partyModeMusic.Parent = SoundService
	partyModeMusic.Playing = true

	local colorCorrection = Lighting:FindFirstChild("ColorCorrection")
	if not colorCorrection then
		colorCorrection = Instance.new("ColorCorrectionEffect")
		colorCorrection.Parent = Lighting
	end

	local color = {
		R = 255,
		G = 255,
		B = 255,
	}

	local key
	local text = "Exclude"
	local v

	local clamped = 1

	local saturation = 0.25

	local function updateFormula(): CFrame -- 1 equivalent call inferred from this helper
		return CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, clamped)
	end

	bin(RunService.RenderStepped:Connect(function(dt: number)
		local currentCamera = workspace.CurrentCamera

		if not key then
			v = -1

			local keys = {}

			for key2, _ in color do
				table.insert(keys, key2)
			end

			local randomValue = math.random(1, 2)
			if randomValue == 1 then
				text = "Exclude"
			else
				text = "Include"
			end

			local randomValue2 = math.random(#keys)
			key = keys[randomValue2]
		end

		clamped = math.clamp(clamped + v * 0.4705882352941176 * dt, 0.9, 1)
		currentCamera.CFrame *= updateFormula() -- inferred equivalent call

		saturation = math.clamp(saturation + v * -1 * (900 / 255) * dt, 0.25, 1)

		if text == "Exclude" then
			for k, v2 in color do
				if k ~= key then
					color[k] = math.clamp(v2 + v * 1200 * dt, 0, 255)
				end
			end

			for k, v2 in color do
				if k ~= key then
					if v2 <= 0 then
						v = 1
					elseif v2 >= 255 then
						v = -1
						key = nil
					end
				end
			end
		else
			color[key] = math.clamp(color[key] + v * 1200 * dt, 0, 255)

			if color[key] <= 0 then
				v = 1
			elseif color[key] >= 255 then
				v = -1
				key = nil
			end
		end

		colorCorrection.TintColor = Color3.fromRGB(color.R, color.G, color.B)
		colorCorrection.Saturation = saturation
	end))
end

task.spawn(function()
	Lighting:WaitForChild("ColorCorrection", 10)

	togglePartyMode()
end)
GameState.Signals.Variables.PartyModeEnabled:Connect(togglePartyMode)
return {}