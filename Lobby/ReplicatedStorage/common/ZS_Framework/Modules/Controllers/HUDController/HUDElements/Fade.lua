require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local TweenService = game:GetService("TweenService")
local fade = script:WaitForChild("Fade")
local frame = fade:WaitForChild("Frame")

fade.Parent = game.Players.LocalPlayer.PlayerGui

local Fade = {}
Fade.IsShowing = false
local tween

function Fade:Show(duration: number?)
	Fade.IsShowing = true
	Fade:TweenTransparency(0, duration)
end

function Fade:Hide(duration: number?)
	Fade.IsShowing = false
	Fade:TweenTransparency(1, duration)
end

function Fade:TweenTransparency(backgroundTransparency: number, duration: number?)
	if tween then
		tween:Cancel()
		tween = nil
	end
	if duration == 0 then
		frame.BackgroundTransparency = backgroundTransparency
		return
	end

	duration = duration or 1
	tween = TweenService:Create(
		frame,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ BackgroundTransparency = backgroundTransparency }
	)
	tween:Play()
end

function Fade:SetColor(backgroundColor: Color3)
	frame.BackgroundColor3 = backgroundColor
end

function Fade:SetDisplayOrder(displayOrder: number)
	fade.DisplayOrder = displayOrder
end

return Fade