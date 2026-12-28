local redEvents = game.ReplicatedStorage.common.RedEvents
local EggTouched = require(redEvents.Events.EggTouched)
local StarterGui = game:GetService("StarterGui")
local EggData = require("@game/ReplicatedStorage/common/Events/Easter2025/EggData")

local function makeThumbUrl(imageId): string -- 1 equivalent call inferred from this helper
	local match = tonumber(imageId:match("%d+"))
	if not match then return "" end

	return ("rbxthumb://type=Asset&id=%d&w=150&h=150"):format(match)
end

local function eggTouchRegistered(key: string)
	local eggConfig = EggData.EggConfigs[key]
	local thumbUrl = makeThumbUrl(eggConfig.ImageId) -- inferred equivalent call

	if key == "Master" then
		key = "the Master Egg"
	end

	local sound = Instance.new("Sound")
	sound.Parent = game.Workspace
	sound.SoundId = "rbxassetid://1211938342"
	sound.Volume = 1
	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
	print("Client: Egg touched for chapter " .. key .. ". Complete the chapter to claim your badge!")
	StarterGui:SetCore("SendNotification", {
		Title = "Egg Collected!",
		Text = "Please complete the chapter to claim your badge and skin for " .. key,
		Icon = thumbUrl,
		Duration = 10,
	})
end

EggTouched:SetClientListener(function(p)
	eggTouchRegistered(p)
end)

return {}