local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring
local Children = Fusion.Children

local WheelFrame = require("../../../SharedComponents/WheelFrame")
local CanvasFrame = require("../../../SharedComponents/CanvasFrame")

local function AbilityUI(data)
	local scope = data.scope

	local computed = scope:Computed(function(use)
		if use(data.isActive) then
			return use(data.durationRemaining)
		end

		return use(data.percentage)
	end)

	local scopeComputed = scope:Computed(function(use)
		return (1 - use(computed)) * 360
	end)

	local rotation = useSleepingSpring(scope, scopeComputed, 25, 1)

	local computed2 = scope:Computed(function(use): Color3
		if use(data.isActive) then
			return Color3.fromRGB(180, 150, 255)
		end

		return Color3.fromRGB(101, 206, 255)
	end)

	local wheelColor = useSleepingSpring(scope, computed2, 15, 1)

	local computed3 = scope:Computed(function(use)
		local staminaPlacement = use(data.staminaPlacement)
		local staminaFrameSize = use(data.staminaFrameSize)
		local isMobile = use(data.isMobile)
		local customPosition = use(data.customPosition)

		if isMobile and customPosition then
			return customPosition
		end

		if staminaPlacement == "center" then
			if isMobile then
				local objectiveListSizeY = use(data.objectiveListSizeY)
				local ammoHudWidth = use(data.ammoHudWidth)
				return UDim2.new(0.99, -ammoHudWidth, -0.02, 90 + objectiveListSizeY)
			end
			return UDim2.new(1, 0, 0.86, 0)
		end

		local v = staminaFrameSize.X * 0.7
		local xOffset = -(v + 10)

		if isMobile then
			local objectiveListSizeY = use(data.objectiveListSizeY)
			local ammoHudWidth = use(data.ammoHudWidth)

			return UDim2.new(0.99, -ammoHudWidth + xOffset, -0.02, 90 + objectiveListSizeY)
		end
		return UDim2.new(1, xOffset, 0.86, 0)
	end)

	local position = useSleepingSpring(scope, computed3, 25, 1)

	local computed4 = scope:Computed(function(use): Vector2
		local staminaPlacement = use(data.staminaPlacement)
		local isMobile = use(data.isMobile)
		local customPosition = use(data.customPosition)

		if isMobile and customPosition then
			return Vector2.new(0.5, 0.5)
		end
		if staminaPlacement == "center" then
			if isMobile then
				return Vector2.new(1, 0)
			end
			return Vector2.new(1, 1)
		end

		if isMobile then
			return Vector2.new(1, 0)
		end
		return Vector2.new(1, 1)
	end)

	local anchorPoint = useSleepingSpring(scope, computed4, 25, 1)

	local computed5 = scope:Computed(function(use): UDim2
		local staminaPlacement = use(data.staminaPlacement)

		if staminaPlacement == "center" then
			return UDim2.fromScale(0.15, 0.15)
		end

		return UDim2.fromScale(0.15, 0.15)
	end)

	local size = useSleepingSpring(scope, computed5, 10, 1)

	local text = scope:Computed(function(use): string
		local isReady = use(data.isReady)
		local isActivating = use(data.isActivating)
		local isActive = use(data.isActive)

		if isReady and not isActivating and not isActive then
			return ""
		end

		if data.ammoCount then
			local ammoCount = use(data.ammoCount)
			if ammoCount > 0 then
				return string.format("%d", ammoCount)
			end
		end

		return string.format("%d", math.ceil(use(computed) * 100))
	end)

	local computed6 = scope:Computed(function(use)
		return use(data.isReady) and not use(data.isActivating) and not use(data.isActive)
	end)

	local computed7 = scope:Computed(function(use)
		return if use(computed6) then 0 else 1
	end)
	local sleepingSpring = useSleepingSpring(scope, computed7, 15, 1)

	local readyLabelText = data.readyLabelText

	local computed8 = scope:Computed(function(use)
		return (1 - use(data.activationProgress)) * 360
	end)
	local sleepingSpring2 = useSleepingSpring(scope, computed8, 30, 1)

	local computed9 = scope:Computed(function(use)
		return if use(data.isActivating) then 0 else 1
	end)
	local imageTransparency = useSleepingSpring(scope, computed9, 20, 1)

	local color = Color3.fromRGB(255, 200, 100)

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
				wheelColor = wheelColor,
			}),

			WheelFrame({
				scope = scope,
				isLeft = false,
				rotation = rotation,
				wheelColor = wheelColor,
			}),

			imageLabel,
			scope:New("Frame")({
				Name = "ActivationLeftFrame",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				ClipsDescendants = true,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(0.5, 1),
				ZIndex = 2,

				[Children] = {
					scope:New("ImageLabel")({
						Name = "ActivationLeftWheel",
						AnchorPoint = Vector2.new(0, 0),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Image = "rbxassetid://13676717187",
						ImageColor3 = color,
						ImageTransparency = imageTransparency,
						Position = UDim2.fromScale(0, 0),
						Size = UDim2.fromScale(2, 1),
						ZIndex = 2,

						[Children] = {
							scope:New("UIGradient")({
								Name = "UIGradient",
								Rotation = scope:Computed(function(use)
									return math.max(180, use(sleepingSpring2))
								end),
								Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 1),
									NumberSequenceKeypoint.new(0.5, 1),
									NumberSequenceKeypoint.new(0.501, 0),
									NumberSequenceKeypoint.new(1, 0),
								}),
							}),
						},
					}),
				},
			}),

			scope:New("Frame")({
				Name = "ActivationRightFrame",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				ClipsDescendants = true,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(0.5, 1),
				ZIndex = 2,

				[Children] = {
					scope:New("ImageLabel")({
						Name = "ActivationRightWheel",
						AnchorPoint = Vector2.new(1, 0),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Image = "rbxassetid://13676717187",
						ImageColor3 = color,
						ImageTransparency = imageTransparency,
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromScale(2, 1),
						ZIndex = 2,

						[Children] = {
							scope:New("UIGradient")({
								Name = "UIGradient",
								Rotation = scope:Computed(function(use)
									return math.min(180, use(sleepingSpring2))
								end),
								Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 1),
									NumberSequenceKeypoint.new(0.5, 1),
									NumberSequenceKeypoint.new(0.501, 0),
									NumberSequenceKeypoint.new(1, 0),
								}),
							}),
						},
					}),
				},
			}),

			scope:New("ImageLabel")({
				Name = "AbilityIcon",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = data.abilityImage,
				ImageColor3 = Color3.fromRGB(101, 206, 255),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.7, 0.7),
				ZIndex = 3,
			}),

			scope:New("TextLabel")({
				Name = "PercentageLabel",
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Position = UDim2.fromScale(0.5, 0.65),
				Size = UDim2.fromScale(0.4, 0.18),
				Text = text,
				TextColor3 = Color3.fromRGB(101, 206, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				ZIndex = 4,

				[Children] = {
					scope:New("UIStroke")({
						Name = "UIStroke",
						Thickness = 2,
						Transparency = 0.8,
					}),
				},
			}),

			scope:New("TextLabel")({
				Name = "ReadyLabel",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold),
				Position = UDim2.fromScale(0.5, 0.78),
				Size = UDim2.fromScale(0.8, 0.15),
				Text = readyLabelText,
				TextColor3 = Color3.fromRGB(150, 255, 150),
				TextScaled = true,
				TextSize = 14,
				TextTransparency = sleepingSpring,
				TextWrapped = true,
				ZIndex = 4,

				[Children] = {
					scope:New("UIStroke")({
						Name = "UIStroke",
						Thickness = 2,
						Transparency = sleepingSpring,
					}),
				},
			}),

			scope:New("TextButton")({
				Name = "TouchActivateButton",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Text = "",
				ZIndex = 10,
				Visible = data.isMobile,
				Active = data.isMobile,

				[Fusion.OnEvent("Activated")] = function()
					if data.onActivatePressed then
						data.onActivatePressed()
					end
				end,
			}),
		},
	})

	local screenGui = scope:New("ScreenGui")({
		Name = "AbilityUI",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = data.visible,

		[Children] = { frame },
	})

	return {
		screenGui = screenGui,
		blueGlowImage = imageLabel,
		mainFrame = frame,
	}
end

return AbilityUI