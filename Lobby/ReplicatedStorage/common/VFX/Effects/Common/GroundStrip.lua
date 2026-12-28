local TweenService = game:GetService("TweenService")

local GroundStrip = {}

local color = Color3.fromRGB(255, 60, 60)

function GroundStrip.Play(data, options)
	local length = options.Length or 15
	local width = options.Width or 5
	local color2 = options.Color or color
	local duration = data.TimeLeft(0.75)

	local cframe = data.GetCFrame() * CFrame.new(0, 0, -length / 2)
	local sum = data.Helpers.SnapToGround(cframe) + Vector3.new(0, 0.05, 0)
	local host = data.NewHost(sum, Vector3.new(width, 0.05, length))

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surfaceGui.CanvasSize = Vector2.new(width, length) * 16
	surfaceGui.LightInfluence = 0

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color2
	frame.BackgroundTransparency = 0.75
	frame.BorderSizePixel = 0
	frame.Parent = surfaceGui

	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0, 1)
	frame2.Position = UDim2.fromScale(0, 1)
	frame2.Size = UDim2.fromScale(1, 0)
	frame2.BackgroundColor3 = color2
	frame2.BackgroundTransparency = 0.45
	frame2.BorderSizePixel = 0
	frame2.Parent = surfaceGui

	surfaceGui.Parent = host

	TweenService:Create(frame2, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.fromScale(1, 1),
	}):Play()

	data.Delay(duration, function()
		local tweenInfo = TweenInfo.new(0.15)
		TweenService:Create(frame, tweenInfo, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(frame2, tweenInfo, { BackgroundTransparency = 1 }):Play()
		data.Delay(0.15, data.Finish)
	end)
end

return GroundStrip