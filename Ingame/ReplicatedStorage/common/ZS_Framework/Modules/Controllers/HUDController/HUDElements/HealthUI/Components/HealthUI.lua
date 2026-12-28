local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring
local Children = Fusion.Children

local function HealthUI(data)
	local scope = data.scope

	local rotation = scope:Computed(function(use): number
		local healthPercentage = use(data.healthPercentage)
		local v = (1 - healthPercentage) * 360
		return math.max(v, 180)
	end)

	local scopeRotation = scope:Computed(function(use): number
		local healthPercentage = use(data.healthPercentage)
		local v = (1 - healthPercentage) * 360
		return math.min(v, 180)
	end)

	local visible = scope:Computed(function(use): boolean
		local healthPercentage = use(data.healthPercentage)
		local v = (1 - healthPercentage) * 360
		return v ~= 360
	end)

	local scopeVisible = scope:Computed(function(use): boolean
		local healthPercentage = use(data.healthPercentage)
		local v = (1 - healthPercentage) * 360
		return v ~= 360
	end)

	local rotation2 = scope:Computed(function(use): number
		local shieldPercentage = use(data.shieldPercentage)
		local v = (1 - shieldPercentage) * 360
		return math.max(v, 180)
	end)

	local rotation3 = scope:Computed(function(use): number
		local shieldPercentage = use(data.shieldPercentage)
		local v = (1 - shieldPercentage) * 360
		return math.min(v, 180)
	end)

	local visible2 = scope:Computed(function(use)
		local shieldPercentage = use(data.shieldPercentage)
		local v = (1 - shieldPercentage) * 360
		return v ~= 360 and use(data.shieldVisible)
	end)

	local visible3 = scope:Computed(function(use)
		local shieldPercentage = use(data.shieldPercentage)
		local v = (1 - shieldPercentage) * 360
		return v ~= 360 and use(data.shieldVisible)
	end)

	local uiGradient = scope:New("UIGradient")({
		Name = "UIGradient",
		Rotation = rotation,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})

	local uiGradient2 = scope:New("UIGradient")({
		Name = "UIGradient",
		Rotation = scopeRotation,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})

	local imageLabel = scope:New("ImageLabel")({
		Name = "ImageLabel",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://13665860902",
		ImageColor3 = data.healthColor,
		Size = UDim2.fromScale(2, 1),
		Visible = visible,
		[Children] = { uiGradient },
	})

	local imageLabel2 = scope:New("ImageLabel")({
		Name = "ImageLabel",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://13665860902",
		ImageColor3 = data.healthColor,
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(2, 1),
		Visible = scopeVisible,
		[Children] = { uiGradient2 },
	})

	local uiGradient3 = scope:New("UIGradient")({
		Name = "UIGradient",
		Rotation = rotation2,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})

	local uiGradient4 = scope:New("UIGradient")({
		Name = "UIGradient",
		Rotation = rotation3,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})

	local color = Color3.fromRGB(100, 180, 255)

	local imageColor = useSleepingSpring(
		scope,
		scope:Computed(function(use)
			return if use(data.shieldBroken) then Color3.fromRGB(255, 0, 0) else Color3.fromRGB(0, 0, 0)
		end),
		8
	)

	local visible4 = scope:Computed(function(use)
		return (use(data.shieldVisible))
	end)

	local imageLabel3 = scope:New("ImageLabel")({
		Name = "ShieldBackground",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://13665860902",
		ImageColor3 = imageColor,
		ImageTransparency = data.shieldBgTransparency,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Visible = visible4,
		ZIndex = 0,
	})

	local imageLabel4 = scope:New("ImageLabel")({
		Name = "ShieldLeft",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://13665860902",
		ImageColor3 = color,
		Size = UDim2.fromScale(2, 1),
		Visible = visible2,
		[Children] = { uiGradient3 },
	})

	local imageLabel5 = scope:New("ImageLabel")({
		Name = "ShieldRight",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://13665860902",
		ImageColor3 = color,
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(2, 1),
		Visible = visible3,
		[Children] = { uiGradient4 },
	})

	local imageLabel6 = scope:New("ImageLabel")({
		Name = "OverLine",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://13665853889",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,

		[Children] = {
			scope:New("UIGradient")({
				Name = "UIGradient",
				Transparency = data.overlineTransparency,
			}),

			scope:New("UICorner")({
				Name = "UICorner",
				CornerRadius = UDim.new(1, 0),
			}),
		},
	})

	local imageLabel7 = scope:New("ImageLabel")({
		Name = "UnderLine",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://13665853284",
		ImageColor3 = data.healthColor,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,

		[Children] = {
			scope:New("UIGradient")({
				Name = "UIGradient",
				Transparency = data.underlineTransparency,
			}),

			scope:New("UICorner")({
				Name = "UICorner",
				CornerRadius = UDim.new(1, 0),
			}),
		},
	})

	local textLabel = scope:New("TextLabel")({
		Name = "HealthLabel",
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		FontFace = Font.new(
			"rbxasset://fonts/families/SourceSansPro.json",
			Enum.FontWeight.Bold,
			Enum.FontStyle.Normal
		),
		Position = UDim2.fromScale(0.5, 0.9),
		Size = UDim2.fromScale(0.4, 0.2),
		Text = data.healthText,
		TextColor3 = data.healthColor,
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		ZIndex = 4,

		[Children] = {
			scope:New("UIStroke")({
				Name = "UIStroke",
				Thickness = 3,
				Transparency = 0.8,
			}),
		},
	})

	local size = scope:Computed(function(use): UDim2
		local shieldPercentage = use(data.shieldPercentage)
		return UDim2.new(shieldPercentage, 0, 1, 0)
	end)

	local visible5 = scope:Computed(function(_)
		return false
	end)

	local frame = scope:New("Frame")({
		Name = "ShieldBar",
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 0.5,
		Position = UDim2.new(0.5, 0, -0.05, 0),
		Size = UDim2.new(0.8, 0, 0.08, 0),
		Visible = visible5,
		ZIndex = 10,

		[Children] = {
			scope:New("UICorner")({
				Name = "UICorner",
				CornerRadius = UDim.new(0.5, 0),
			}),

			scope:New("Frame")({
				Name = "ShieldFill",
				BackgroundColor3 = Color3.fromRGB(100, 180, 255),
				Size = size,
				ZIndex = 11,

				[Children] = {
					scope:New("UICorner")({
						Name = "UICorner",
						CornerRadius = UDim.new(0.5, 0),
					}),

					scope:New("UIGradient")({
						Name = "UIGradient",
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 160, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 200, 255)),
						}),
						Rotation = 90,
					}),
				},
			}),
		},
	})

	local viewportFrame = scope:New("ViewportFrame")({
		Name = "PlayerFrame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = data.playerFrameColor,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.8),
		ZIndex = 3,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.fromRGB(140, 140, 140),
		LightDirection = Vector3.new(-1, -1, -1),

		[Children] = {
			scope:New("UICorner")({
				Name = "UICorner",
				CornerRadius = UDim.new(1, 0),
			}),
		},
	})

	local frame2 = scope:New("Frame")({
		Name = "Frame",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.fromScale(0.01, 0.99),
		Size = UDim2.fromScale(0.15, 0.15),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,

		[Children] = {
			viewportFrame,
			scope:New("Frame")({
				Name = "HealthCircle",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,

				[Children] = {
					scope:New("Frame")({
						Name = "LeftFrame",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						ClipsDescendants = true,
						Size = UDim2.fromScale(0.5, 1),
						ZIndex = 2,

						[Children] = { imageLabel },
					}),

					scope:New("Frame")({
						Name = "RightFrame",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						ClipsDescendants = true,
						Position = UDim2.fromScale(0.5, 0),
						Size = UDim2.fromScale(0.5, 1),
						ZIndex = 2,

						[Children] = { imageLabel2 },
					}),
				},
			}),

			scope:New("Frame")({
				Name = "ShieldCircle",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.05, 1.05),
				ZIndex = 1,

				[Children] = {
					imageLabel3,
					scope:New("Frame")({
						Name = "ShieldLeftFrame",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						ClipsDescendants = true,
						Size = UDim2.fromScale(0.5, 1),
						ZIndex = 1,

						[Children] = { imageLabel4 },
					}),

					scope:New("Frame")({
						Name = "ShieldRightFrame",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						ClipsDescendants = true,
						Position = UDim2.fromScale(0.5, 0),
						Size = UDim2.fromScale(0.5, 1),
						ZIndex = 1,

						[Children] = { imageLabel5 },
					}),
				},
			}),

			scope:New("Frame")({
				Name = "ECG",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				ClipsDescendants = true,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				ZIndex = 5,

				[Children] = {
					imageLabel6,
					imageLabel7,
				},
			}),

			textLabel,
			frame,
		},
	})

	local screenGui = scope:New("ScreenGui")({
		Name = "HealthUI",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		[Children] = { frame2 },
	})

	return {
		screenGui = screenGui,
		mainFrame = frame2,
		playerFrame = viewportFrame,
		healthLabel = textLabel,
		leftCircleGradient = uiGradient,
		rightCircleGradient = uiGradient2,
		leftCircleImage = imageLabel,
		rightCircleImage = imageLabel2,
		underLine = imageLabel7,
		overLine = imageLabel6,
		shieldBar = frame,
	}
end

return HealthUI