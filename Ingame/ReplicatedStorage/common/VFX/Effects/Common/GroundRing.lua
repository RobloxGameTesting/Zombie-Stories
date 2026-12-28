local TweenService = game:GetService("TweenService")

local GroundRing = {}

local color = Color3.fromRGB(255, 60, 60)

local function createRing(data, cframe: CFrame, p: number, imageColor: Color3, imageTransparency: number)
	local host = data.NewHost(cframe, Vector3.new(p * 2, 0.05, p * 2))

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surfaceGui.CanvasSize = Vector2.new(256, 256)
	surfaceGui.LightInfluence = 0

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://2866648598"
	imageLabel.ImageColor3 = imageColor
	imageLabel.ImageTransparency = imageTransparency
	imageLabel.Parent = surfaceGui

	surfaceGui.Parent = host
	return host, imageLabel
end

function GroundRing.Play(data, p)
	local radius = p.Radius or 8
	local color2 = p.Color or color
	local duration = data.TimeLeft(1)
	local sum = data.Helpers.SnapToGround(data.GetCFrame()) + Vector3.new(0, 0.05, 0)

	local _, imageLabel = createRing(data, sum, radius, color2, 0)
	local ring, imageLabel2 = createRing(data, sum, radius * 2, color2, 0.4)

	TweenService:Create(ring, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = Vector3.new(radius * 2, 0.05, radius * 2),
	}):Play()

	data.Delay(duration, function()
		local tweenInfo = TweenInfo.new(0.15)
		TweenService:Create(imageLabel, tweenInfo, { ImageTransparency = 1 }):Play()
		TweenService:Create(imageLabel2, tweenInfo, { ImageTransparency = 1 }):Play()
		data.Delay(0.15, data.Finish)
	end)
end

return GroundRing