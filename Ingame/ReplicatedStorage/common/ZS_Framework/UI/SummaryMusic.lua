local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local SummaryMusic = {}

local currentSummaryMusic

local function getMusicSoundGroup(): Instance? -- 1 equivalent call inferred from this helper
	local primary = SoundService:FindFirstChild("Primary")
	local music = primary and primary:FindFirstChild("Music")
	return if music and music:IsA("SoundGroup") then music else nil
end

function SummaryMusic.IsPlaying(): boolean
	return currentSummaryMusic ~= nil and currentSummaryMusic.Parent ~= nil
end

function SummaryMusic.Start(value: number?)
	if SummaryMusic.IsPlaying() then
		return
	end
	local summaryMusic = Instance.new("Sound")
	summaryMusic.Name = "SummaryMusic"
	summaryMusic.SoundId = "rbxassetid://82739749500726"
	summaryMusic.Looped = true
	summaryMusic.Volume = 0
	summaryMusic.SoundGroup = getMusicSoundGroup() -- inferred equivalent call
	summaryMusic.Parent = SoundService
	currentSummaryMusic = summaryMusic
	summaryMusic:Play()
	TweenService:Create(
		summaryMusic,
		TweenInfo.new(math.max(value or 2.5, 0), Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Volume = 0.4 }
	):Play()
end

function SummaryMusic.Stop(value: number?)
	local previousSummaryMusic = currentSummaryMusic
	currentSummaryMusic = nil
	if not previousSummaryMusic or not previousSummaryMusic.Parent then
		return
	end
	local tween = TweenService:Create(
		previousSummaryMusic,
		TweenInfo.new(math.max(value or 1.5, 0), Enum.EasingStyle.Linear),
		{ Volume = 0 }
	)
	tween.Completed:Once(function()
		previousSummaryMusic:Destroy()
	end)
	tween:Play()
end

return SummaryMusic