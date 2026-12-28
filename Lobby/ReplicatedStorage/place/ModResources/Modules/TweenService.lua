local TweenService = {}
local TweenService2 = game:GetService("TweenService")
local Spring = require("./Spring")

function TweenService:Tween(instance, duration, key, key2, goal)
	local tween = TweenService2:Create(
		instance,
		TweenInfo.new(duration, Enum.EasingStyle[key].Value, Enum.EasingDirection[key2].Value),
		goal
	)
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
end

function TweenService:TweenAsync(instance, duration, key, key2, goal)
	TweenService2:Create(
		instance,
		TweenInfo.new(duration, Enum.EasingStyle[key].Value, Enum.EasingDirection[key2].Value),
		goal
	):Play()
end

function TweenService:Spring(p, duration, p2, p3)
	Spring.Target(p, duration, p2, p3)
	task.wait(duration)
	Spring.Stop(p)
end

function TweenService:SpringAsync(key, duration, p, options)
	Spring.Target(key, duration, p, options)
	task.delay(duration, function() Spring.Stop(key) end)
end

return TweenService