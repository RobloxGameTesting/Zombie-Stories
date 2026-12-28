local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring
local Children = Fusion.Children

local WheelFrame = require("../../../SharedComponents/WheelFrame")
local CanvasFrame = require("../../../SharedComponents/CanvasFrame")
local ChargeAttackIndicator = require("./ChargeAttackIndicator")

local function StaminaUI(data)
	local scope = data.scope

	local computed = scope:Computed(function(use)
		return (1 - use(data.percentage)) * 360
	end)

	local rotation = useSleepingSpring(scope, computed, 25, 1)

	local scopeComputed = scope:Computed(function(use): UDim2
		local placement = use(data.placement)
		local isMobile = use(data.isMobile)
		local customPosition = use(data.customPosition)
		local dynamicStaminaEnabled = use(data.dynamicStaminaEnabled)

		if isMobile and customPosition then
			return UDim2.fromScale(0.15, 0.15)
		end

		if isMobile and not dynamicStaminaEnabled then
			return UDim2.fromScale(0.15, 0.15)
		end
		if placement == "center" then
			return UDim2.fromScale(0.1, 0.1)
		end
		return UDim2.fromScale(0.15, 0.15)
	end)

	local size = useSleepingSpring(scope, scopeComputed, 10, 1)

	local computed2 = scope:Computed(function(use): Vector2
		local placement = use(data.placement)
		local isMobile = use(data.isMobile)
		local customPosition = use(data.customPosition)
		local dynamicStaminaEnabled = use(data.dynamicStaminaEnabled)

		if isMobile and customPosition then
			return Vector2.new(0.5, 0.5)
		end

		if isMobile and not dynamicStaminaEnabled then
			return Vector2.new(1, 0)
		end
		if placement == "center" then
			return Vector2.new(0, 0)
		elseif isMobile then
			return Vector2.new(1, 0)
		end
		return Vector2.new(1, 1)
	end)

	local anchorPoint = useSleepingSpring(scope, computed2, 8, 1)

	local computed3 = scope:Computed(function(use)
		local placement = use(data.placement)
		local isMobile = use(data.isMobile)
		local customPosition = use(data.customPosition)
		local dynamicStaminaEnabled = use(data.dynamicStaminaEnabled)

		if isMobile and customPosition then
			if not dynamicStaminaEnabled then
				return customPosition
			end

			if placement == "center" then
				return UDim2.new(0.5, 0, 0.5, 0)
			end
			return customPosition
		end

		if isMobile and not dynamicStaminaEnabled then
			local objectiveListSizeY = use(data.objectiveListSizeY)
			local ammoHudWidth = use(data.ammoHudWidth)
			return UDim2.new(0.99, -ammoHudWidth, -0.02, 90 + objectiveListSizeY)
		end

		if placement == "center" then
			return UDim2.new(0.5, 0, 0.5, 0)
		elseif isMobile then
			local objectiveListSizeY = use(data.objectiveListSizeY)
			local ammoHudWidth = use(data.ammoHudWidth)
			return UDim2.new(0.99, -ammoHudWidth, -0.02, 90 + objectiveListSizeY)
		end

		return UDim2.new(1, 0, 0.86, 0)
	end)

	local position = useSleepingSpring(scope, computed3, 8, 1)

	local visible = scope:Computed(function(use)
		return use(data.decreaseStartTheta) < 180
	end)

	local scopeVisible = scope:Computed(function(use)
		return use(rotation) >= 180
	end)

	local scopeRotation = scope:Computed(function(use): number
		local decreaseStartTheta = use(data.decreaseStartTheta)
		return math.min(decreaseStartTheta, 270)
	end)

	local rotation2 = scope:Computed(function(use): number
		local decreaseStartTheta = use(data.decreaseStartTheta)
		return math.max(decreaseStartTheta, 179)
	end)

	local gradientRotation = scope:Computed(function(use): number
		local decreaseStartTheta = use(data.decreaseStartTheta)
		local currentRotation = use(rotation)
		local min = math.min(currentRotation - decreaseStartTheta, 180 - decreaseStartTheta)
		local v = if currentRotation > 180 and decreaseStartTheta > 170 then 90 else 0
		return math.max(min, v)
	end)

	local scopeGradientRotation = scope:Computed(function(use): number
		local decreaseStartTheta = use(data.decreaseStartTheta)
		local currentRotation = use(rotation)
		local difference = currentRotation - math.max(decreaseStartTheta, 179)
		local v = if decreaseStartTheta >= 340 then 45 else 0
		return math.max(difference, v)
	end)

	local visible2 = scope:Computed(function(use)
		return use(data.requiredFlashActive)
	end)

	local computed4 = scope:Computed(function(use)
		local requiredAmount = use(data.requiredAmount)
		return (1 - requiredAmount / 100) * 360
	end)

	local visible3 = scope:Computed(function(use)
		return use(computed4) < 180
	end)

	local visible4 = scope:Computed(function(_)
		return true
	end)

	local rotation3 = scope:Computed(function(use): number
		local result = use(computed4)
		return math.min(result, 270)
	end)

	local rotation4 = scope:Computed(function(use): number
		local result = use(computed4)
		return math.max(result, 179)
	end)

	local gradientRotation2 = scope:Computed(function(use): number
		local result = use(computed4)

		local min = math.min(360 - result, 180 - result)
		local v = if result > 170 then 90 else 0
		return math.max(min, v)
	end)

	local gradientRotation3 = scope:Computed(function(use): number
		local result = use(computed4)

		local v = 360 - math.max(result, 179)
		local v2 = if result >= 340 then 45 else 0
		return math.max(v, v2)
	end)

	local groupTransparency = useSleepingSpring(scope, data.decreaseLeftTransparency, 12, 1)
	local groupTransparency2 = useSleepingSpring(scope, data.decreaseRightTransparency, 12, 1)

	local visible5 = scope:Computed(function(use)
		local isDecreasing = use(data.isDecreasing)
		local currentGroupTransparency = use(groupTransparency)
		local currentGroupTransparency2 = use(groupTransparency2)

		return isDecreasing or currentGroupTransparency < 0.99 or currentGroupTransparency2 < 0.99
	end)

	local groupTransparency3 = useSleepingSpring(scope, data.requiredLeftTransparency, 8, 1)
	local groupTransparency4 = useSleepingSpring(scope, data.requiredRightTransparency, 8, 1)

	local imageLabel = scope:New("ImageLabel")({
		Name = "BlueGlowImage",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://12799025064",
		ImageTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	})

	local frame = scope:New("Frame")({
		Name = "MainFrame",
		AnchorPoint = anchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = position,
		Size = size,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,

		[Children] = {
			scope:New("UIScale")({
				Name = "UIScale",
				Scale = data.uiScale,
			}),

			scope:New("ImageLabel")({
				Name = "MarkerImage",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid://12799024330",
				ImageColor3 = Color3.fromRGB(9, 39, 65),
				ImageTransparency = 0.5,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 3,
			}),

			scope:New("ImageLabel")({
				Name = "WheelBackImage",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid://13676717187",
				ImageColor3 = Color3.fromRGB(9, 39, 65),
				ImageTransparency = 0.7,
				Position = UDim2.fromOffset(1, 0),
				Size = UDim2.new(1, -1, 1, 0),
				ZIndex = 0,
			}),

			WheelFrame({
				scope = scope,
				isLeft = true,
				rotation = rotation,
			}),

			WheelFrame({
				scope = scope,
				isLeft = false,
				rotation = rotation,
			}),

			imageLabel,
			scope:New("Frame")({
				Name = "DecreaseFrame",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				Visible = visible5,
				[Children] = {
					CanvasFrame({
						scope = scope,
						isLeft = true,
						visible = scopeVisible,
						groupTransparency = groupTransparency,
						groupColor3 = nil,
						rotation = rotation2,
						gradientRotation = scopeGradientRotation,
					}),
					CanvasFrame({
						scope = scope,
						isLeft = false,
						visible = visible,
						groupTransparency = groupTransparency2,
						groupColor3 = nil,
						rotation = scopeRotation,
						gradientRotation = gradientRotation,
					}),
				},
			}),

			scope:New("Frame")({
				Name = "RequiredFrame",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				Visible = visible2,
				ZIndex = 3,

				[Children] = {
					CanvasFrame({
						scope = scope,
						isLeft = true,
						visible = visible4,
						groupTransparency = groupTransparency3,
						groupColor3 = Color3.fromRGB(255, 106, 106),
						rotation = rotation4,
						gradientRotation = gradientRotation3,
					}),
					CanvasFrame({
						scope = scope,
						isLeft = false,
						visible = visible3,
						groupTransparency = groupTransparency4,
						groupColor3 = Color3.fromRGB(255, 106, 106),
						rotation = rotation3,
						gradientRotation = gradientRotation2,
					}),
				},
			}),

			scope:New("TextLabel")({
				Name = "StaminaLabel",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.4, 0.23),
				Text = data.staminaText,
				TextColor3 = Color3.fromRGB(101, 206, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,

				[Children] = {
					scope:New("UIStroke")({
						Name = "UIStroke",
						Thickness = 3,
						Transparency = 0.8,
					}),
				},
			}),

			ChargeAttackIndicator({
				scope = scope,
				showReady = data.showChargeReady,
			}),
		},
	})

	local screenGui = scope:New("ScreenGui")({
		Name = "StaminaUI",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		[Children] = { frame },
	})

	return {
		screenGui = screenGui,
		blueGlowImage = imageLabel,
		mainFrame = frame,
	}
end

return StaminaUI