local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ArmModelUtil = require("@game/ReplicatedStorage/common/ZS_Framework/Modules/Classes/Viewmodel/ViewmodelUtils/ArmModelUtil")

local ShieldHitEffect = {}

local color = Color3.fromRGB(70, 150, 255)
local white = Color3.fromRGB(255, 255, 255)

local color2 = Color3.fromRGB(70, 150, 255)
local white2 = Color3.fromRGB(255, 255, 255)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local shieldHitOverlay = Instance.new("ScreenGui")
shieldHitOverlay.Name = "ShieldHitOverlay"
shieldHitOverlay.IgnoreGuiInset = true
shieldHitOverlay.ResetOnSpawn = false
shieldHitOverlay.DisplayOrder = -1
shieldHitOverlay.Parent = PlayerGui

local function makeLayer(imageColor: Color3, value: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(value, value)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://12754479702"
	imageLabel.ImageColor3 = imageColor
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = shieldHitOverlay
	return imageLabel
end

local layer = makeLayer(color, 1.25)
local layer2 = makeLayer(white, 1.45)
layer2.ZIndex = 2

local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function popLayer(layer, value: number)
	layer.Size = UDim2.fromScale(value + 0.15, value + 0.15)
	layer.ImageTransparency = 0.25
	TweenService:Create(layer, tweenInfo, {
		Size = UDim2.fromScale(value, value),
		ImageTransparency = 1,
	}):Play()
end

local function isWeldedTo(handle, partSet): boolean
	for _, child in handle:GetChildren() do
		if
			(child:IsA("JointInstance") or child:IsA("WeldConstraint"))
			and (partSet[child.Part0] or partSet[child.Part1])
		then
			return true
		end
	end

	return false
end

local function getFlashTargets()
	local flashTargets = {}
	local character = LocalPlayer.Character
	if character then
		local partSet = {}
		for _, childName in { "Left Arm", "Right Arm" } do
			local part = character:FindFirstChild(childName)

			if part and part:IsA("BasePart") and part.LocalTransparencyModifier < 1 then
				partSet[part] = true
				table.insert(flashTargets, part)
			end
		end
		for _, accessory in character:GetChildren() do
			local handle = accessory:IsA("Accessory") and accessory:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") and isWeldedTo(handle, partSet) then
				table.insert(flashTargets, accessory)
			end
		end
	end
	for _, viewmodelArm in ArmModelUtil.ViewmodelArms do
		for _, key in { "Left", "Right" } do
			local flashTarget = viewmodelArm[key]
			if flashTarget and flashTarget.Parent then
				table.insert(flashTargets, flashTarget)
			end
		end
	end
	return flashTargets
end

local shieldHitFlashesByAdornee = {}

local function flashArms()
	for _, adornee in getFlashTargets() do
		local shieldHitFlash = shieldHitFlashesByAdornee[adornee]
		if not shieldHitFlash or not shieldHitFlash.Parent then
			local shieldHitFlash2 = Instance.new("Highlight")
			shieldHitFlash2.Name = "ShieldHitFlash"
			shieldHitFlash2.Adornee = adornee
			shieldHitFlash2.DepthMode = Enum.HighlightDepthMode.Occluded
			shieldHitFlash2.FillColor = color2
			shieldHitFlash2.OutlineColor = white2
			shieldHitFlash2.Parent = adornee
			shieldHitFlashesByAdornee[adornee] = shieldHitFlash2
			shieldHitFlash = shieldHitFlash2
		end
		local shieldHitFlash2 = shieldHitFlash
		shieldHitFlash2.FillTransparency = 0.35
		shieldHitFlash2.OutlineTransparency = 0

		local tween = TweenService:Create(shieldHitFlash2, tweenInfo2, {
			FillTransparency = 1,
			OutlineTransparency = 1,
		})
		tween.Completed:Once(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed then
				shieldHitFlashesByAdornee[adornee] = nil
				shieldHitFlash2:Destroy()
			end
		end)
		tween:Play()
	end
end

function ShieldHitEffect.Play(flag: boolean)
	flashArms()
	if flag then
		popLayer(layer, 1.25)
		popLayer(layer2, 1.45)
	end
end

return ShieldHitEffect