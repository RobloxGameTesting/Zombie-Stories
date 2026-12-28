local Tween = {}
local TweenService = game:GetService("TweenService")

function Tween.new(instance, tweenInfo, goal)
	local tween = TweenService:Create(instance, tweenInfo, goal)
	tween.Completed:Connect(function()
		tween:Destroy()
	end)

	tween:Play()
	return tween
end

return Tween