local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false, 0)

local BannerNotificationModule = {}

function BannerNotificationModule:Notify(p, text, image, duration)
	if RunService:IsClient() then
		local bannerNotification = game.Players.LocalPlayer.PlayerGui:WaitForChild("BannerNotification")

		local activeNotifications = bannerNotification.ActiveNotifications
		local canvas = bannerNotification.Canvas

		bannerNotification.Enabled = true

		canvas.Background.Size = UDim2.fromScale(0.18, 0.6)
		canvas.Background.ImageTransparency = 1
		canvas.Background.Scale.Scale = 0

		canvas.Content.GroupTransparency = 1

		local canvasClone = canvas:Clone()
		canvasClone.Name = p
		canvasClone.Parent = activeNotifications

		canvasClone.Content.Header.Text = p
		canvasClone.Content.Message.Text = text
		canvasClone.Content.Icon.Image = image

		canvasClone.Visible = true

		canvasClone.Background.Image = "rbxassetid://11983017276"

		TweenService:Create(canvasClone.Background, tweenInfo, { ImageTransparency = 0.3 }):Play()
		TweenService:Create(canvasClone.Background.Scale, tweenInfo, { Scale = 1.2 }):Play()

		task.wait(0.3)

		canvasClone.Background.Image = "rbxassetid://11942813307"

		TweenService:Create(canvasClone.Background, tweenInfo, { Size = UDim2.fromScale(1, 0.6) }):Play()
		TweenService:Create(canvasClone.Background.Scale, tweenInfo, { Scale = 1 }):Play()

		task.wait(0.1)

		TweenService:Create(canvasClone.Content, tweenInfo, { GroupTransparency = 0 }):Play()
		task.wait(duration)

		TweenService:Create(canvasClone.Content, tweenInfo, { GroupTransparency = 1 }):Play()

		task.wait(0.3)

		canvasClone.Background.Image = "rbxassetid://11983017276"

		TweenService:Create(canvasClone.Background, tweenInfo, { Size = UDim2.fromScale(0.18, 0.6) }):Play()
		TweenService:Create(canvasClone.Background.Scale, tweenInfo, { Scale = 1.2 }):Play()

		task.wait(0.3)

		TweenService:Create(canvasClone.Background, tweenInfo, { ImageTransparency = 1 }):Play()
		TweenService:Create(canvasClone.Background.Scale, tweenInfo, { Scale = 0 }):Play()

		task.wait(0.3)

		canvasClone:Destroy()
	end
end

function BannerNotificationModule:NumberOfActiveNotifications()
	if RunService:IsClient() then
		local bannerNotification = game.Players.LocalPlayer.PlayerGui:WaitForChild("BannerNotification")
		local activeNotifications = bannerNotification.ActiveNotifications

		for _, child in pairs(activeNotifications:GetChildren()) do
			return #child - 1
		end
	end
end

return BannerNotificationModule