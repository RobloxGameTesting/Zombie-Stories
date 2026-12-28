local TextService = game:GetService("TextService")

local Graph = {}

local v = {
	Name = "Dark",

	Background = Color3.fromRGB(35, 35, 40),
	LightBackground = Color3.fromRGB(45, 45, 50),
	Text = Color3.fromRGB(220, 220, 230),
}

local colors = {
	DMG = Color3.new(1, 0, 0),
	["HS DMG"] = Color3.new(1, 0.682353, 0),
}

local function getKeyColor(text)
	if colors[text] then
		return colors[text]
	end

	local seed = 0
	for i = 1, #text do
		seed += text:byte(i)
	end
	local random = Random.new(seed)
	local hue = random:NextInteger(0, 50) / 50

	return Color3.fromHSV(hue, 0.63, 0.84)
end

function Graph.new(frame)
	if not frame then error("Must give graph a frame") end
	local v2 = { Frame = frame, Resolution = 75 }

	local running = false

	local zIndex = v2.Frame.ZIndex

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.BackgroundColor3 = v.Background
	background.Size = UDim2.new(1, 0, 1, 0)
	background.ZIndex = zIndex + 1
	background.Parent = v2.Frame

	local markerBackground = Instance.new("Frame")
	markerBackground.Name = "MarkerBackground"
	markerBackground.Size = UDim2.new(0.1, 0, 1, 0)
	markerBackground.BackgroundColor3 = v.LightBackground
	markerBackground.BorderSizePixel = 0
	markerBackground.ZIndex = zIndex + 2
	markerBackground.Parent = v2.Frame

	local markers = Instance.new("Frame")
	markers.Name = "Markers"
	markers.Size = UDim2.new(0.1, 0, 0.85, 0)
	markers.Position = UDim2.new(0, 0, 0.15, 0)
	markers.BackgroundTransparency = 1
	markers.BorderSizePixel = 0
	markers.ZIndex = zIndex + 2
	markers.Parent = v2.Frame

	local graphingFrame = Instance.new("Frame")
	graphingFrame.Name = "GraphingFrame"
	graphingFrame.Size = UDim2.new(0.9, 0, 0.85, 0)
	graphingFrame.Position = UDim2.new(0.1, 0, 0.15, 0)
	graphingFrame.BackgroundTransparency = 1
	graphingFrame.ZIndex = zIndex + 2
	graphingFrame.Parent = v2.Frame

	local keyNames = Instance.new("Frame")
	keyNames.Name = "KeyNames"
	keyNames.Size = UDim2.new(1, 0, 0.1, 0)
	keyNames.Position = UDim2.new(0, 0, 0, 0)
	keyNames.BackgroundColor3 = v.LightBackground
	keyNames.BorderSizePixel = 0
	keyNames.ZIndex = zIndex + 2
	keyNames.Parent = v2.Frame

	v2.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local absoluteSize = v2.Frame.AbsoluteSize
		wait(0.04)
		if absoluteSize == v2.Frame.AbsoluteSize then
			v2.Render()
		end
	end)

	function v2.Theme(data)
		wait()

		v = {
			Name = data.Name or "Dark",

			Background = data.Background or Color3.fromRGB(46, 46, 46),
			LightBackground = data.LightBackground or Color3.fromRGB(70, 70, 70),
			Text = data.Text or Color3.fromRGB(220, 220, 230),
		}

		background.BackgroundColor3 = v.Background
		markerBackground.BackgroundColor3 = v.LightBackground
		keyNames.BackgroundColor3 = v.LightBackground

		v2.Render()
	end

	function v2.Render()
		if not v2.Frame or not v2.Data or not v2.Resolution then
			return
		end
		while running do
			wait(0.1)
		end
		running = true

		markers:ClearAllChildren()
		graphingFrame:ClearAllChildren()
		keyNames:ClearAllChildren()

		zIndex = v2.Frame.ZIndex

		background.ZIndex = zIndex + 1
		markerBackground.ZIndex = zIndex + 2
		markers.ZIndex = zIndex + 2
		graphingFrame.ZIndex = zIndex + 2
		keyNames.ZIndex = zIndex + 2

		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0.01, 0)
		uiListLayout.Parent = keyNames

		local v3, minValue = -math.huge, math.huge

		for _, data in pairs(v2.Data) do
			local len = #data

			for i = 1, len, math.ceil(len / v2.Resolution) do
				local entry = data[i]
				if not entry then
					continue
				end
				minValue = math.min(minValue, entry)
				v3 = math.max(v3, entry)
			end
		end

		if v2.BaselineZero then
			minValue = 0
			v3 *= 1.75
		end

		local difference = v3 - minValue

		for i = 0, 1, 0.2 do
			local textLabel = Instance.new("TextLabel")
			textLabel.Name = i
			textLabel.Size = UDim2.new(1, 0, 0.08, 0)
			textLabel.AnchorPoint = Vector2.new(0, 0.5)
			textLabel.Position = UDim2.new(0, 0, 0.9 - i * 0.9, 0)
			textLabel.Text = string.format("%.2f  ", minValue + difference * i)
			textLabel.TextXAlignment = Enum.TextXAlignment.Right

			textLabel.TextColor3 = v.Text
			textLabel.Font = Enum.Font.SourceSans
			textLabel.BackgroundTransparency = 1
			textLabel.TextSize = v2.Frame.AbsoluteSize.X * 0.03
			textLabel.ZIndex = zIndex + 3
			textLabel.Parent = markers
		end

		local keyColors = {}
		for text, data in pairs(v2.Data) do
			keyColors[text] = getKeyColor(text)

			local textSize = v2.Frame.AbsoluteSize.Y * 0.08
			local textServiceTextSize = TextService:GetTextSize(
				text,
				textSize,
				Enum.Font.SourceSansSemibold,
				keyNames.AbsoluteSize
			)
			local textLabel = Instance.new("TextLabel")
			textLabel.Text = text
			textLabel.TextColor3 = keyColors[text]
			textLabel.Font = Enum.Font.SourceSansSemibold
			textLabel.BackgroundTransparency = 1
			textLabel.TextSize = textSize
			textLabel.Size = UDim2.new(0, textServiceTextSize.X + textSize, 1, 0)
			textLabel.ZIndex = zIndex + 3
			textLabel.Parent = keyNames

			local len = #data
			local foundImageLabel

			local step = math.ceil(len / v2.Resolution)

			for i = 1, len + step, step do
				local currentIndex = i

				if i > len then
					currentIndex = len
				end

				local entry = data[currentIndex]
				if not entry then
					continue
				end
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.Name = text .. currentIndex
				imageLabel.Position = UDim2.new(
					currentIndex / len * 0.9 + 0.05,
					0,
					0.9 - (entry - minValue) / difference * 0.9,
					0
				)
				imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				imageLabel.SizeConstraint = Enum.SizeConstraint.RelativeXX
				imageLabel.Size = UDim2.new(
					math.clamp(0.5 / v2.Resolution, 0.003, 0.016),
					0,
					math.clamp(0.5 / v2.Resolution, 0.003, 0.016),
					0
				)

				imageLabel.ImageColor3 = keyColors[text]
				imageLabel.BorderSizePixel = 0
				imageLabel.BackgroundTransparency = 1
				imageLabel.Image = "rbxassetid://200182847"
				imageLabel.ZIndex = zIndex + 5

				local textLabel2 = Instance.new("TextLabel")
				textLabel2.Visible = false
				textLabel2.Text = `Damage: {string.format("%.1f", entry)}\nDistance: {currentIndex - 1}`
				textLabel2.BackgroundColor3 = v.LightBackground
				textLabel2.TextColor3 = v.Text
				textLabel2.Font = Enum.Font.Code
				textLabel2.TextSize = v2.Frame.AbsoluteSize.X * 0.025
				textLabel2.TextXAlignment = Enum.TextXAlignment.Left
				textLabel2.TextYAlignment = Enum.TextYAlignment.Center
				textLabel2.BorderSizePixel = 0
				textLabel2.AnchorPoint = Vector2.new(0, 0.5)

				local xOffset = math.max(12, math.floor(textLabel2.TextSize * 0.4))
				local clamped = math.max(6, math.floor(textLabel2.TextSize * 0.3))
				local textSize2 = TextService:GetTextSize(
					textLabel2.Text,
					textLabel2.TextSize,
					textLabel2.Font,
					Vector2.new(10000, 10000)
				)
				textLabel2.Size = UDim2.new(0, textSize2.X + xOffset, 0, textSize2.Y + clamped)
				textLabel2.Position = UDim2.new(1, xOffset, 0.5, 0)
				textLabel2.Parent = imageLabel
				textLabel2.ZIndex = zIndex + 10

				local function updateLabelPosition()
					if not textLabel2.Parent then
						return
					end

					local absolutePosition = v2.Frame.AbsolutePosition
					local absoluteSize = v2.Frame.AbsoluteSize

					local absolutePosition2 = imageLabel.AbsolutePosition
					local imageLabelAbsoluteSize = imageLabel.AbsoluteSize
					local vector2 = Vector2.new(
						absolutePosition2.X + imageLabelAbsoluteSize.X * 0.5,
						absolutePosition2.Y + imageLabelAbsoluteSize.Y * 0.5
					)

					local textLabelAbsoluteSize = textLabel2.AbsoluteSize

					local x = absolutePosition.X + absoluteSize.X - vector2.X
					local flag = x >= textLabelAbsoluteSize.X + xOffset
					local x2 = if flag then 0 else 1
					local xScale = if flag then 1 else 0
					local xOffset2 = flag and xOffset or -xOffset

					local y = absolutePosition.Y
					local y2 = absolutePosition.Y + absoluteSize.Y

					local min = y - (vector2.Y - textLabelAbsoluteSize.Y * 0.5)
					local max = y2 - (vector2.Y + textLabelAbsoluteSize.Y * 0.5)

					local yOffset = if min > max then (min + max) * 0.5 else math.clamp(0, min, max)

					textLabel2.AnchorPoint = Vector2.new(x2, 0.5)
					textLabel2.Position = UDim2.new(xScale, xOffset2, 0.5, yOffset)
				end

				imageLabel.MouseEnter:Connect(function()
					textLabel2.Visible = true
					updateLabelPosition()
				end)
				imageLabel.MouseLeave:Connect(function()
					textLabel2.Visible = false
				end)
				textLabel2:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateLabelPosition)
				imageLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
					if textLabel2.Visible then
						updateLabelPosition()
					end
				end)

				if foundImageLabel then
					local frame = Instance.new("Frame")
					frame.Name = text .. currentIndex .. "-" .. currentIndex - 1
					frame.BackgroundColor3 = keyColors[text]
					frame.BorderSizePixel = 0
					frame.SizeConstraint = Enum.SizeConstraint.RelativeXX
					frame.AnchorPoint = Vector2.new(0.5, 0.5)
					frame.ZIndex = zIndex + 4

					local absoluteSize = graphingFrame.AbsoluteSize
					local x = imageLabel.Position.X.Scale * absoluteSize.X
					local y = imageLabel.Position.Y.Scale * absoluteSize.Y
					local x2 = foundImageLabel.Position.X.Scale * absoluteSize.X
					local y2 = foundImageLabel.Position.Y.Scale * absoluteSize.Y

					local distance = (Vector2.new(x, y) - Vector2.new(x2, y2)).Magnitude

					frame.Size = UDim2.new(0, distance, math.clamp(0.2 / v2.Resolution, 0.002, 0.0035), 0)
					frame.Position = UDim2.new(0, (x + x2) / 2, 0, (y + y2) / 2)
					frame.Rotation = math.atan2(y2 - y, x2 - x) * (180 / math.pi)

					frame.Parent = graphingFrame
				end

				foundImageLabel = imageLabel
				imageLabel.Parent = graphingFrame
			end
		end

		running = false
	end

	return setmetatable({}, {
		__index = function(self, key)
			return v2[key]
		end,
		__newindex = function(self, key, value)
			if key == "Data" and type(value) == "table" then
				v2.Data = value
				v2.Render()
			elseif key == "Resolution" and type(value) == "number" then
				v2.Resolution = math.clamp(value, 3, 500)
				v2.Render()
			elseif key == "BaselineZero" and type(value) == "boolean" then
				v2.BaselineZero = value
				v2.Render()
			end
		end,
	})
end

return Graph