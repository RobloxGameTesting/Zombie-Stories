local RunService = game:GetService("RunService")

local SkillTreeCamera = require("./SkillTreeCamera")

local bounds, v, v2, v3 = SkillTreeCamera.getBounds()
local treeOrigin = SkillTreeCamera.getTreeOrigin()

local x = v - bounds + 100
local z = v3 - v2 + 100
local x2 = (v + bounds) / 2
local z2 = (v3 + v2) / 2

local color = Color3.fromRGB(37, 161, 255)

local SkillTreeBackground = {}
SkillTreeBackground.__index = SkillTreeBackground

function SkillTreeBackground.new()
	local self = setmetatable({}, SkillTreeBackground)

	self.circleBin = {}
	self.circleData = {}
	self.lineList = {}
	self.connections = {}
	self.running = false

	self.grid = {}
	for i = -5, 40 do
		self.grid[i] = {}
		for j = -5, 40 do
			self.grid[i][j] = {}
		end
	end

	self.backgroundPart = Instance.new("Part")
	self.backgroundPart.Name = "BackgroundPlaceholder"
	self.backgroundPart.Anchored = true
	self.backgroundPart.BottomSurface = Enum.SurfaceType.Smooth
	self.backgroundPart.TopSurface = Enum.SurfaceType.Smooth
	self.backgroundPart.CFrame = CFrame.new(x2, treeOrigin.Y - 35, z2)
	self.backgroundPart.CastShadow = false
	self.backgroundPart.Color = Color3.fromRGB(63, 75, 86)
	self.backgroundPart.Locked = true
	self.backgroundPart.Material = Enum.Material.Neon
	self.backgroundPart.Size = Vector3.new(x, 48, z)

	self.surfaceGui = Instance.new("SurfaceGui")
	self.surfaceGui.Name = "BackgroundEffect"
	self.surfaceGui.Face = Enum.NormalId.Top
	self.surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	self.surfaceGui.PixelsPerStud = 2
	self.surfaceGui.LightInfluence = 0
	self.surfaceGui.Brightness = 1
	self.surfaceGui.Parent = self.backgroundPart

	self.container = Instance.new("Frame")
	self.container.Name = "Container"
	self.container.BackgroundTransparency = 1
	self.container.Size = UDim2.fromScale(1, 1)
	self.container.Parent = self.surfaceGui

	local background = Instance.new("ImageLabel")
	background.Name = "background"
	background.AnchorPoint = Vector2.new(0.5, 0.5)
	background.BackgroundColor3 = Color3.fromRGB(4, 14, 34)
	background.BorderSizePixel = 0
	background.Image = "rbxassetid://924320031"
	background.ImageTransparency = 1
	background.Position = UDim2.fromScale(0.5, 0.5)
	background.Size = UDim2.fromScale(2.5, 2.5)
	background.ZIndex = 0
	background.Parent = self.container

	self.effectFrame = Instance.new("Frame")
	self.effectFrame.Name = "Frame"
	self.effectFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	self.effectFrame.BackgroundTransparency = 1
	self.effectFrame.Position = UDim2.fromScale(0.5, 0.5)
	self.effectFrame.Size = UDim2.fromScale(1.5, 1.5)
	self.effectFrame.ZIndex = 1
	self.effectFrame.Parent = self.container

	local crosstexture = Instance.new("ImageLabel")
	crosstexture.Name = "crosstexture"
	crosstexture.AnchorPoint = Vector2.new(0.5, 0.5)
	crosstexture.BackgroundTransparency = 1
	crosstexture.BorderSizePixel = 0
	crosstexture.Image = "rbxassetid://1826269153"
	crosstexture.ImageColor3 = Color3.fromRGB(17, 57, 118)
	crosstexture.ImageTransparency = 0.8
	crosstexture.Position = UDim2.fromScale(0.5, 0.5)
	crosstexture.ScaleType = Enum.ScaleType.Tile
	crosstexture.Size = UDim2.fromScale(2.5, 2.5)
	crosstexture.TileSize = UDim2.fromOffset(20, 20)
	crosstexture.ZIndex = 2
	crosstexture.Parent = self.container

	local fade = Instance.new("ImageLabel")
	fade.Name = "fade"
	fade.AnchorPoint = Vector2.new(0.5, 0.5)
	fade.BackgroundTransparency = 1
	fade.BorderSizePixel = 0
	fade.Image = "rbxassetid://1826269005"
	fade.ImageColor3 = Color3.fromRGB(115, 183, 255)
	fade.ImageTransparency = 0.75
	fade.Position = UDim2.fromScale(0.5, 0.5)
	fade.ScaleType = Enum.ScaleType.Fit
	fade.Size = UDim2.fromScale(1.5, 1.5)
	fade.ZIndex = 2
	fade.Parent = self.container

	self.lineTemplate = Instance.new("Frame")
	self.lineTemplate.Name = "LineTemplate"
	self.lineTemplate.AnchorPoint = Vector2.new(0.5, 0.5)
	self.lineTemplate.BackgroundColor3 = color
	self.lineTemplate.BackgroundTransparency = 0.6
	self.lineTemplate.BorderSizePixel = 0
	self.lineTemplate.Size = UDim2.fromOffset(200, 2)
	self.lineTemplate.Visible = false

	local fade2 = Instance.new("Frame")
	fade2.Name = "fade"
	fade2.AnchorPoint = Vector2.new(0.5, 0.5)
	fade2.BackgroundColor3 = color
	fade2.BackgroundTransparency = 0.8
	fade2.BorderSizePixel = 0
	fade2.Position = UDim2.fromScale(0.5, 0.5)
	fade2.Size = UDim2.new(1, 0, 0, 6)
	fade2.Parent = self.lineTemplate

	self.circleTemplate = Instance.new("ImageLabel")
	self.circleTemplate.Name = "CircleTemplate"
	self.circleTemplate.AnchorPoint = Vector2.new(0.5, 0.5)
	self.circleTemplate.BackgroundTransparency = 1
	self.circleTemplate.BorderSizePixel = 0
	self.circleTemplate.Image = "rbxassetid://357953997"
	self.circleTemplate.ImageColor3 = color
	self.circleTemplate.ImageTransparency = 0.85
	self.circleTemplate.Size = UDim2.fromOffset(6, 6)
	self.circleTemplate.Visible = false

	return self
end

function SkillTreeBackground:getLine(count: number)
	local line = self.lineList[count]
	if not line then
		line = self.lineTemplate:Clone()
		line.Parent = self.effectFrame
		self.lineList[count] = line
	end
	return line
end

function SkillTreeBackground:drawLine(lastPos: Vector2, lastPos2: Vector2, count: number, p: number)
	local line = self:getLine(count)
	local xOffset = (lastPos.X + lastPos2.X) * 0.5
	local yOffset = (lastPos.Y + lastPos2.Y) * 0.5
	local distance = (lastPos - lastPos2).Magnitude
	local radians = math.atan2(lastPos2.Y - lastPos.Y, lastPos2.X - lastPos.X)

	line.Position = UDim2.fromOffset(xOffset, yOffset)
	line.Size = UDim2.fromOffset(distance, 2)
	line.Rotation = math.deg(radians)
	line.Visible = true
	line.BackgroundTransparency = p * 0.15 + 0.6

	local fade = line:FindFirstChild("fade")
	if fade then
		fade.BackgroundTransparency = p * 0.1 + 0.8
	end
end

function SkillTreeBackground:getCircle()
	local circle

	if #self.circleBin > 0 then
		circle = self.circleBin[#self.circleBin]
		self.circleBin[#self.circleBin] = nil
	else
		circle = self.circleTemplate:Clone()
	end

	return circle
end

local function clampGrid(value: number, value2: number): (number, number) -- 3 equivalent calls inferred from this helper
	return math.clamp(value, -5, 40), math.clamp(value2, -5, 40)
end

function SkillTreeBackground:createTerminateFunctions()
	local absoluteSize = self.surfaceGui.AbsoluteSize

	function self.side1Terminate(instance)
		local position = instance.Position
		local size = instance.Size
		if
			position.X.Offset - size.X.Offset / 2 > absoluteSize.X
			or position.Y.Offset + size.Y.Offset / 2 < 0
			or position.Y.Offset - size.Y.Offset / 2 > absoluteSize.Y
		then
			instance.Parent = nil
			self.circleData[instance] = nil
			table.insert(self.circleBin, instance)
		end
	end

	function self.side2Terminate(instance)
		local position = instance.Position
		local size = instance.Size
		if
			position.Y.Offset - size.Y.Offset / 2 > absoluteSize.Y
			or position.X.Offset + size.X.Offset / 2 < 0
			or position.X.Offset - size.X.Offset / 2 > absoluteSize.X
		then
			instance.Parent = nil
			self.circleData[instance] = nil
			table.insert(self.circleBin, instance)
		end
	end

	function self.side3Terminate(instance)
		local position = instance.Position
		local size = instance.Size
		if
			position.X.Offset + size.X.Offset / 2 < 0
			or position.Y.Offset + size.Y.Offset / 2 < 0
			or position.Y.Offset - size.Y.Offset / 2 > absoluteSize.Y
		then
			instance.Parent = nil
			self.circleData[instance] = nil
			table.insert(self.circleBin, instance)
		end
	end

	function self.side4Terminate(instance)
		local position = instance.Position
		local size = instance.Size
		if
			position.Y.Offset + size.Y.Offset / 2 < 0
			or position.X.Offset + size.X.Offset / 2 < 0
			or position.X.Offset - size.X.Offset / 2 > absoluteSize.X
		then
			instance.Parent = nil
			self.circleData[instance] = nil
			table.insert(self.circleBin, instance)
		end
	end
end

function SkillTreeBackground:spawnCircle()
	local absoluteSize = self.surfaceGui.AbsoluteSize
	local randomValue = math.random(1, 4)
	local randomValue2 = math.random()
	local x = math.random() * 50 + 50
	local y = math.random() * 50 + 50
	local circle = self:getCircle()

	local v
	if randomValue == 1 then
		v = {
			Velocity = Vector2.new(x, y * (math.random(0, 1) == 0 and -1 or 1)),
			LastPos = Vector2.new(-3, absoluteSize.Y * randomValue2),
			LastTick = tick(),
			Terminate = self.side1Terminate,
			Connected = {},
			GX = -5,
			GY = math.floor(absoluteSize.Y * randomValue2 / 250),
		}
	elseif randomValue == 2 then
		v = {
			Velocity = Vector2.new(x * (math.random(0, 1) == 0 and -1 or 1), y),
			LastPos = Vector2.new(absoluteSize.X * randomValue2, -3),
			LastTick = tick(),
			Terminate = self.side2Terminate,
			Connected = {},
			GX = math.floor(absoluteSize.X * randomValue2 / 250),
			GY = -5,
		}
	elseif randomValue == 3 then
		v = {
			Velocity = Vector2.new(-x, y * (math.random(0, 1) == 0 and -1 or 1)),
			LastPos = Vector2.new(absoluteSize.X + 3, absoluteSize.Y * randomValue2),
			LastTick = tick(),
			Terminate = self.side3Terminate,
			Connected = {},
			GX = 40,
			GY = math.floor(absoluteSize.Y * randomValue2 / 250),
		}
	else
		v = {
			Velocity = Vector2.new(x * (math.random(0, 1) == 0 and -1 or 1), -y),
			LastPos = Vector2.new(absoluteSize.X * randomValue2, absoluteSize.Y + 3),
			LastTick = tick(),
			Terminate = self.side4Terminate,
			Connected = {},
			GX = math.floor(absoluteSize.X * randomValue2 / 250),
			GY = 40,
		}
	end
	v.GX, v.GY = clampGrid(v.GX, v.GY) -- inferred equivalent call

	self.circleData[circle] = v
	circle.Parent = self.effectFrame
	circle.Visible = true
end

function SkillTreeBackground:update()
	local now = tick()

	for k, v in self.circleData do
		local elapsed = now - v.LastTick
		local x = v.LastPos.X + v.Velocity.X * elapsed
		local y = v.LastPos.Y + v.Velocity.Y * elapsed

		k.Position = UDim2.fromOffset(x, y)
		v.LastTick = now
		v.LastPos = Vector2.new(x, y)

		v.Terminate(k)

		if k.Parent then
			local gx, gy = v.GX, v.GY
			local value = math.floor(x / 250)
			local gx2, gy2 = clampGrid(value, math.floor(y / 250)) -- inferred equivalent call
			if gx ~= gx2 or gy ~= gy2 then
				self.grid[gx][gy][k] = nil
				v.GX = gx2
				v.GY = gy2
			end
			self.grid[gx2][gy2][k] = true
		else
			self.grid[v.GX][v.GY][k] = nil
		end
	end

	local count = 1
	for k, connection in self.circleData do
		table.clear(connection.Connected)

		for i = -1, 1 do
			for j = -1, 1 do
				local clampedGrid, key = clampGrid(connection.GX + i, connection.GY + j) -- inferred equivalent call
				local entry = self.grid[clampedGrid][key]

				for k2 in entry do
					if k2 ~= k then
						local item = self.circleData[k2]
						if item and not item.Connected[k] then
							local lastPos = item.LastPos
							local lastPos2 = connection.LastPos
							local distance = (lastPos - lastPos2).Magnitude

							if distance <= 250 then
								connection.Connected[k2] = true
								self:drawLine(lastPos, lastPos2, count, distance / 250)
								count += 1
							end
						end
					end
				end
			end
		end
	end

	for i = count, #self.lineList do
		self.lineList[i].Visible = false
	end
end

function SkillTreeBackground:start(parent)
	if self.running then
		return
	end

	self.running = true
	self.backgroundPart.Parent = parent or workspace

	task.defer(function()
		self:createTerminateFunctions()
	end)

	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		self:update()
	end)
	table.insert(self.connections, heartbeatConnection)

	task.spawn(function()
		while self.running do
			local duration = math.random() * 0.15000000000000002 + 0.25
			task.wait(duration)
			if self.running and self.side1Terminate then
				self:spawnCircle()
			end
		end
	end)
end

function SkillTreeBackground:stop()
	self.running = false

	for _, connection in self.connections do
		connection:Disconnect()
	end
	self.connections = {}
end

function SkillTreeBackground:destroy()
	self:stop()

	for instance in self.circleData do
		instance:Destroy()
	end
	self.circleData = {}

	for _, instance in self.circleBin do
		instance:Destroy()
	end
	self.circleBin = {}

	for _, line in self.lineList do
		line:Destroy()
	end
	self.lineList = {}

	for i = -5, 40 do
		for j = -5, 40 do
			table.clear(self.grid[i][j])
		end
	end

	self.backgroundPart:Destroy()
end

return SkillTreeBackground