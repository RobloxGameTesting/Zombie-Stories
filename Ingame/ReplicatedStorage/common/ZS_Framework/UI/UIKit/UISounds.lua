local SoundService = game:GetService("SoundService")

local function getOrCreate(name: string, soundId: string, volume: number): Instance? -- 7 equivalent calls inferred from this helper
	local sound = SoundService:FindFirstChild(name)
	if sound and sound:IsA("Sound") then
		sound.SoundId = soundId
		sound.Volume = volume
		return sound
	end

	local sound2 = Instance.new("Sound")
	sound2.Name = name
	sound2.SoundId = soundId
	sound2.Volume = volume
	sound2.Parent = SoundService
	return sound2
end

local hoverSound = getOrCreate("UIKitHover", "rbxassetid://103003970474571", 0.12) -- inferred equivalent call
local clickSound = getOrCreate("UIKitClick", "rbxassetid://129190194679291", 0.3) -- inferred equivalent call
local closeSound = getOrCreate("UIKitClose", "rbxassetid://92617871621489", 0.3) -- inferred equivalent call
local purchaseSound = getOrCreate("UIKitPurchasePrompt", "rbxassetid://117007205708961", 0.3) -- inferred equivalent call
local rewardSound = getOrCreate("UIKitReward", "rbxassetid://4612378086", 0.5) -- inferred equivalent call
local purchaseSuccessSound = getOrCreate("UIKitPurchaseSuccess", "rbxassetid://4612378086", 0.5) -- inferred equivalent call
local errorSound = getOrCreate("UIKitError", "rbxassetid://97329712338974", 0.35) -- inferred equivalent call
return {
	HoverSound = hoverSound,
	ClickSound = clickSound,
	CloseSound = closeSound,
	PurchaseSound = purchaseSound,
	RewardSound = rewardSound,
	PurchaseSuccessSound = purchaseSuccessSound,
	ErrorSound = errorSound,
	Hover = function()
		hoverSound:Play()
	end,
	Click = function()
		clickSound:Play()
	end,
	Close = function()
		closeSound:Play()
	end,
	Purchase = function()
		purchaseSound:Play()
	end,
	Reward = function()
		rewardSound:Play()
	end,
	PurchaseSuccess = function()
		purchaseSuccessSound:Play()
	end,
	Error = function()
		errorSound:Play()
	end,
}