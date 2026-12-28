local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local isServer = RunService:IsServer()

local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local RetiredVengeance = BaseStatus.extend("RetiredVengeance")

RetiredVengeance.DisplayName = "Retired Vengeance"
RetiredVengeance.Icon = ""
RetiredVengeance.Description = [[
Apply the Following to the TTI TR-1:
-Overall Recoil -90%
-Reload Speed +25%.]]

RetiredVengeance.Color = Color3.fromRGB(225, 30, 40)
RetiredVengeance.DefaultDuration = 15
RetiredVengeance.ShowPotency = false
RetiredVengeance.HideStatus = true

local Color = RetiredVengeance.Color

local color = Color3.fromRGB(255, 185, 185)

local tweenInfo = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local fn

local function getFocusTint()
	for _, colorCorrectionEffect in Lighting:GetChildren() do
		if colorCorrectionEffect:IsA("ColorCorrectionEffect") and colorCorrectionEffect:GetAttribute("FocusTint") then
			return colorCorrectionEffect
		end
	end
	return nil
end

function RetiredVengeance:OnApply()
	if isServer then
		return
	end
	local target = self._target
	if target:GetKind() ~= "Player" or target:GetEntity().Player ~= Players.LocalPlayer then
		return
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	if fn then
		fn()
	end

	local retiredVengeanceGui = Instance.new("ScreenGui")
	retiredVengeanceGui.Name = "RetiredVengeanceGui"
	retiredVengeanceGui.IgnoreGuiInset = true
	retiredVengeanceGui.ResetOnSpawn = false
	retiredVengeanceGui.DisplayOrder = -1

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(1.35, 1.35)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://12754479702"
	imageLabel.ImageColor3 = Color
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = retiredVengeanceGui
	retiredVengeanceGui.Parent = playerGui

	local retiredVengeanceTint = Instance.new("ColorCorrectionEffect")
	retiredVengeanceTint.Name = "RetiredVengeanceTint"
	local focusTint = getFocusTint()
	if focusTint and focusTint.Enabled then
		retiredVengeanceTint.TintColor = focusTint.TintColor
		retiredVengeanceTint.Brightness = focusTint.Brightness
		retiredVengeanceTint.Contrast = focusTint.Contrast
		retiredVengeanceTint.Saturation = focusTint.Saturation
		focusTint.Enabled = false
	end
	retiredVengeanceTint.Parent = Lighting

	local tween = TweenService:Create(imageLabel, tweenInfo, { ImageTransparency = 0.2, Size = UDim2.fromScale(1, 1) })
	local tween2 = TweenService:Create(retiredVengeanceTint, tweenInfo, { TintColor = color })
	local imageLabelTween = TweenService:Create(imageLabel, tweenInfo2, { ImageTransparency = 0.55 })
	tween.Completed:Connect(function(playbackState)
		if playbackState == Enum.PlaybackState.Completed then
			imageLabelTween:Play()
		end
	end)
	tween:Play()
	tween2:Play()

	self:AddCleanup(function()
		tween:Cancel()
		tween2:Cancel()
		imageLabelTween:Cancel()

		local imageTransparency = imageLabel.ImageTransparency
		local scale = imageLabel.Size.X.Scale
		local tintColor = retiredVengeanceTint.TintColor
		local focusTint = getFocusTint()
		local elapsed = 0
		local renderSteppedConnection

		local function finish() -- 1 equivalent call inferred from this helper
			if not renderSteppedConnection.Connected then
				return
			end
			renderSteppedConnection:Disconnect()
			fn = nil
			if focusTint then
				focusTint.Enabled = true
			end
			retiredVengeanceGui:Destroy()
			retiredVengeanceTint:Destroy()
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
			elapsed += dt
			local value = TweenService:GetValue(
				math.min(elapsed / 1, 1),
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)
			local sum = scale + (1.35 - scale) * value
			imageLabel.ImageTransparency = imageTransparency + (1 - imageTransparency) * value
			imageLabel.Size = UDim2.fromScale(sum, sum)

			retiredVengeanceTint.TintColor = tintColor:Lerp(
				if focusTint then focusTint.TintColor else Color3.new(1, 1, 1),
				value
			)
			if elapsed >= 1 then
				finish() -- inferred equivalent call
			end
		end)
		fn = finish
	end)
end

return RetiredVengeance