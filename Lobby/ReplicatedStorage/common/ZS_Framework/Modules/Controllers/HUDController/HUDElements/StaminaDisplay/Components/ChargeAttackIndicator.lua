local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring

local function ChargeAttackIndicator(p)
	local scope = p.scope

	local computed = scope:Computed(function(use)
		return if use(p.showReady) then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(1, 1)
	end)

	local scopeComputed = scope:Computed(function(use)
		return if use(p.showReady) then 0 else 1
	end)

	local computed2 = scope:Computed(function(use)
		return if use(p.showReady) then Color3.fromRGB(255, 137, 101) else Color3.fromRGB(255, 255, 255)
	end)

	local size = useSleepingSpring(scope, computed, 15, 0.6)

	local imageTransparency = useSleepingSpring(scope, scopeComputed, 20, 1)

	local imageColor = useSleepingSpring(scope, computed2, 20, 1)

	return scope:New("ImageLabel")({
		Name = "ChargeAttack",
		Image = "rbxassetid://14503290950",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ImageColor3 = imageColor,
		ImageTransparency = imageTransparency,
		Position = UDim2.fromScale(1.25, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		Size = size,
		ZIndex = 2,
	})
end

return ChargeAttackIndicator