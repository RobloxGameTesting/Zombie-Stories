local modResources = game:GetService("ReplicatedStorage").place:WaitForChild("ModResources")
local TweenService = require(modResources.common:WaitForChild("TweenService"))

local rippleTwo = game:GetService("ServerScriptService").place:WaitForChild("Resources"):WaitForChild("RippleTwo")
	or game:GetService("ServerScriptService").place:WaitForChild("Resources"):WaitForChild("RippleOne")

local RippleService = {}

function RippleService.ButtonAnimationClassic(parent)
	parent.MouseButton1Down:Connect(function(x, y)
		local rippleTwoClone = rippleTwo:Clone()
		rippleTwoClone.Parent = parent
		rippleTwoClone.Position = UDim2.new(0, x - parent.AbsolutePosition.X, 0, y - parent.AbsolutePosition.Y - 36)
		rippleTwoClone.Visible = true

		TweenService:TweenAsync(rippleTwoClone, 0.4, "Quint", "Out", { Size = UDim2.new(3, 0, 3, 0) })
		coroutine.wrap(function()
			task.wait(0.1)
			TweenService:Tween(rippleTwoClone, 1, "Quint", "Out", { ImageTransparency = 1 })

			rippleTwoClone.ImageTransparency = 1
			rippleTwoClone:Destroy()
		end)()
	end)
end

function RippleService.ButtonAnimation(button)
	button.MouseButton1Down:Connect(function(x, y)
		local rippleTwoClone = rippleTwo:Clone()
		rippleTwoClone.ZIndex = button.ZIndex + 1
		rippleTwoClone.Parent = button:FindFirstChild("RippleFrame") and button.RippleFrame or button
		rippleTwoClone.Position = UDim2.new(0, x - button.AbsolutePosition.X, 0, y - button.AbsolutePosition.Y - 36)
		rippleTwoClone.Visible = true

		TweenService:SpringAsync(rippleTwoClone, 0.4, 1.5, { Size = UDim2.new(3, 0, 3, 0) })
		task.defer(function()
			task.wait(0.1)
			TweenService:Spring(rippleTwoClone, 0.2, 1.5, { ImageTransparency = 1 })
			rippleTwoClone.ImageTransparency = 1
			rippleTwoClone:Destroy()
		end)
	end)
end

function RippleService.TextBoxAnimation(p, _)
	p.Focused:Connect(function() end)
end

return RippleService