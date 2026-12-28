local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local assets = require(ReplicatedStorage.common.Assets.assets)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scoped = Fusion.scoped
local peek = Fusion.peek
local Children = Fusion.Children

local HUDService = require("@game/ReplicatedStorage/common/HUDService")
local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
local assets2 = require(ReplicatedStorage.common.Assets.assets)

local scope = scoped(Fusion)

local enabled = scope:Value(false)
local value = scope:Value(0)

local instance = PlayerHandler:WaitForPlayerState(Players.LocalPlayer)

local size = scope:Computed(function(use)
	return UDim2.fromScale(use(value), 1)
end)

local _screenGui = scope:New("ScreenGui")({
	Name = "SecondWindUI",
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = enabled,
	[Children] = {
		scope:New("Frame")({
			Name = "SecondWindFrame",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.55),
			Size = UDim2.fromScale(0.2, 0.1),

			[Children] = {
				scope:New("UIListLayout")({
					Name = "UIListLayout",
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),

				scope:New("Frame")({
					Name = "ProgressBar",
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.5,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					LayoutOrder = 1,
					Size = UDim2.new(0.6, 0, 0, 10),

					[Children] = {
						scope:New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0, 3),
						}),

						scope:New("Frame")({
							Name = "Fill",
							BackgroundColor3 = Color3.fromRGB(80, 159, 255),
							BorderColor3 = Color3.fromRGB(0, 0, 0),
							BorderSizePixel = 0,
							Size = size,
							[Children] = {
								scope:New("UICorner")({
									Name = "UICorner",
									CornerRadius = UDim.new(0, 3),
								}),
							},
						}),
					},
				}),

				scope:New("Frame")({
					Name = "ImageContainer",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),

					[Children] = {
						scope:New("UIAspectRatioConstraint")({ Name = "UIAspectRatioConstraint" }),

						scope:New("ImageLabel")({
							Name = "ImageLabel",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.fromRGB(0, 0, 0),
							BackgroundTransparency = 0.9,
							BorderColor3 = Color3.fromRGB(0, 0, 0),
							BorderSizePixel = 0,
							Image = assets2.Images.SkillTree.secondWind,
							ImageColor3 = Color3.fromRGB(124, 224, 255),
							Position = UDim2.fromScale(0.5, 0.5),
							ScaleType = Enum.ScaleType.Fit,
							Size = UDim2.fromScale(0.8, 0.8),

							[Children] = {
								scope:New("UICorner")({
									Name = "UICorner",
									CornerRadius = UDim.new(1, 0),
								}),
							},
						}),
					},
				}),
			},
		}),
	},
})

local SecondWindUI = {}
SecondWindUI.IsShowing = false

function SecondWindUI:Show()
	enabled:set(true)
	SecondWindUI.IsShowing = true
end

function SecondWindUI:Hide()
	enabled:set(false)
	SecondWindUI.IsShowing = false
end

local function updateUI()
	local hasSecondWind = peek(SkillTreeData.HasSecondWind)
	local isDowned = instance.IsDowned
	local secondWindUsed = instance.SecondWindUsed

	local isShowing = isDowned and hasSecondWind and not secondWindUsed
	enabled:set(isShowing)
	SecondWindUI.IsShowing = isShowing

	if isShowing then
		local secondWindDamage = instance.SecondWindDamage or 0
		local secondWindMaxDamage = instance.SecondWindMaxDamage or 100
		local clamped = math.clamp(secondWindDamage / secondWindMaxDamage, 0, 1)
		value:set(clamped)
	end
end

instance:GetPropertyChangedSignal("IsDowned"):Connect(updateUI)
instance:GetPropertyChangedSignal("SecondWindDamage"):Connect(updateUI)
instance:GetPropertyChangedSignal("SecondWindMaxDamage"):Connect(updateUI)

scope:Observer(SkillTreeData.HasSecondWind):onChange(updateUI)

updateUI()

return SecondWindUI