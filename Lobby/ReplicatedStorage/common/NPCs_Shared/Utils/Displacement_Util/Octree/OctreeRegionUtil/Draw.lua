local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TextService = game:GetService("TextService")

local Terrain = Workspace.Terrain

local red = Color3.new(1, 0, 0)

local Draw = {}
Draw._defaultColor = red

function Draw.setColor(defaultColor)
	Draw._defaultColor = defaultColor
end

function Draw.resetColor()
	Draw._defaultColor = red
end

function Draw.setRandomColor()
	Draw.setColor(Color3.fromHSV(math.random(), 0.5 + 0.5 * math.random(), 1))
end

function Draw.ray(ray, color, parent, value: number?, value2: number?)
	assert(typeof(ray) == "Ray", "Bad typeof(ray) for Ray")

	color = color or Draw._defaultColor
	parent = parent or Draw.getDefaultParent()
	value = value or 0.2
	value2 = value2 or 0.2

	local sum = ray.Origin + ray.Direction / 2

	local debugRay = Instance.new("Part")
	debugRay.Material = Enum.Material.ForceField
	debugRay.Anchored = true
	debugRay.Archivable = false
	debugRay.CanCollide = false
	debugRay.CanQuery = false
	debugRay.CanTouch = false
	debugRay.CastShadow = false
	debugRay.CFrame = CFrame.new(sum, ray.Origin + ray.Direction) * CFrame.Angles(math.rad(90), 0, 0)
	debugRay.Color = color
	debugRay.Name = "DebugRay"
	debugRay.Shape = Enum.PartType.Cylinder
	debugRay.Size = Vector3.new(value2, ray.Direction.Magnitude, value2)
	debugRay.TopSurface = Enum.SurfaceType.Smooth
	debugRay.Transparency = 0.5

	local rotatedPart = Instance.new("Part")
	rotatedPart.Name = "RotatedPart"
	rotatedPart.Anchored = true
	rotatedPart.Archivable = false
	rotatedPart.CanCollide = false
	rotatedPart.CanQuery = false
	rotatedPart.CanTouch = false
	rotatedPart.CastShadow = false
	rotatedPart.CFrame = CFrame.new(ray.Origin, ray.Origin + ray.Direction)
	rotatedPart.Transparency = 1
	rotatedPart.Size = Vector3.one
	rotatedPart.Parent = debugRay

	local drawRayLineHandleAdornment = Instance.new("LineHandleAdornment")
	drawRayLineHandleAdornment.Name = "DrawRayLineHandleAdornment"
	drawRayLineHandleAdornment.Length = ray.Direction.Magnitude
	drawRayLineHandleAdornment.Thickness = 5 * value2
	drawRayLineHandleAdornment.ZIndex = 3
	drawRayLineHandleAdornment.Color3 = color
	drawRayLineHandleAdornment.AlwaysOnTop = true
	drawRayLineHandleAdornment.Transparency = 0
	drawRayLineHandleAdornment.Adornee = rotatedPart
	drawRayLineHandleAdornment.Parent = rotatedPart

	local drawRayMesh = Instance.new("SpecialMesh")
	drawRayMesh.Name = "DrawRayMesh"
	drawRayMesh.Scale = Vector3.yAxis + Vector3.new(value, 0, value) / value2
	drawRayMesh.Parent = debugRay

	debugRay.Parent = parent

	return debugRay
end

function Draw.updateRay(part, p, color)
	color = color or part.Color

	local x = part.Size.x
	local sum = p.Origin + p.Direction / 2

	part.CFrame = CFrame.new(sum, p.Origin + p.Direction) * CFrame.Angles(math.rad(90), 0, 0)
	part.Size = Vector3.new(x, p.Direction.Magnitude, x)
	part.Color = color

	local rotatedPart = part:FindFirstChild("RotatedPart")
	if rotatedPart then
		rotatedPart.CFrame = CFrame.new(p.Origin, p.Origin + p.Direction)
	end

	local drawRayLineHandleAdornment = rotatedPart and rotatedPart:FindFirstChild("DrawRayLineHandleAdornment")
	if drawRayLineHandleAdornment then
		drawRayLineHandleAdornment.Length = p.Direction.Magnitude
		drawRayLineHandleAdornment.Thickness = 5 * x
		drawRayLineHandleAdornment.Color3 = color
	end
end

function Draw.text(worldPosition, text, backgroundColor)
	if typeof(worldPosition) == "Vector3" then
		local debugTextAttachment = Instance.new("Attachment")
		debugTextAttachment.WorldPosition = worldPosition
		debugTextAttachment.Parent = Terrain
		debugTextAttachment.Name = "DebugTextAttachment"

		Draw._textOnAdornee(debugTextAttachment, text, backgroundColor)

		return debugTextAttachment
	elseif typeof(worldPosition) == "Instance" then
		return Draw._textOnAdornee(worldPosition, text, backgroundColor)
	end
	error("Bad adornee")
end

function Draw._textOnAdornee(adornee, text, backgroundColor)
	local debugBillboardGui = Instance.new("BillboardGui")
	debugBillboardGui.Name = "DebugBillboardGui"
	debugBillboardGui.SizeOffset = Vector2.new(0, 0.5)
	debugBillboardGui.ExtentsOffset = Vector3.yAxis
	debugBillboardGui.AlwaysOnTop = true
	debugBillboardGui.Adornee = adornee
	debugBillboardGui.StudsOffset = Vector3.new(0, 0, 0.01)

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.new(1, 0, 1, 0)
	background.Position = UDim2.new(0.5, 0, 1, 0)
	background.AnchorPoint = Vector2.new(0.5, 1)
	background.BackgroundTransparency = 0.3
	background.BorderSizePixel = 0
	background.BackgroundColor3 = backgroundColor or Draw._defaultColor
	background.Parent = debugBillboardGui

	local textLabel = Instance.new("TextLabel")
	textLabel.Text = tostring(text)
	textLabel.TextScaled = true
	textLabel.TextSize = 32
	textLabel.BackgroundTransparency = 1
	textLabel.BorderSizePixel = 0
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.Parent = background

	if tonumber(text) then
		textLabel.Font = Enum.Font.Code
	else
		textLabel.Font = Enum.Font.GothamMedium
	end

	local textSize = TextService:GetTextSize(
		textLabel.Text,
		textLabel.TextSize,
		textLabel.Font,
		Vector2.new(1024, 1_000_000)
	)
	local ratio = textSize.y / textLabel.TextSize

	local halfTextSize = textLabel.TextSize * 0.5
	local y = textSize.y + 2 * halfTextSize
	local x = textSize.x + 2 * halfTextSize
	local aspectRatio = x / y

	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = aspectRatio
	uiAspectRatioConstraint.Parent = background

	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingBottom = UDim.new(halfTextSize / y, 0)
	uiPadding.PaddingTop = UDim.new(halfTextSize / y, 0)
	uiPadding.PaddingLeft = UDim.new(halfTextSize / x, 0)
	uiPadding.PaddingRight = UDim.new(halfTextSize / x, 0)
	uiPadding.Parent = background

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(halfTextSize / y / 2, 0)
	uiCorner.Parent = background

	local yScale = ratio * 2 * 2 * 0.5

	debugBillboardGui.Size = UDim2.new(yScale * aspectRatio, 0, yScale, 0)
	debugBillboardGui.Parent = adornee

	return debugBillboardGui
end

function Draw.sphere(position, radius, color, parent)
	return Draw.point(position, color, parent, radius * 2)
end

function Draw.point(position, color, parent, value: number?)
	if typeof(position) == "CFrame" then
		position = position.Position
	end

	assert(typeof(position) == "Vector3", "Bad position")

	color = color or Draw._defaultColor
	parent = parent or Draw.getDefaultParent()
	value = value or 1

	local debugPoint = Instance.new("Part")
	debugPoint.Material = Enum.Material.ForceField
	debugPoint.Anchored = true
	debugPoint.Archivable = false
	debugPoint.BottomSurface = Enum.SurfaceType.Smooth
	debugPoint.CanCollide = false
	debugPoint.CanQuery = false
	debugPoint.CanTouch = false
	debugPoint.CastShadow = false
	debugPoint.CFrame = CFrame.new(position)
	debugPoint.Color = color
	debugPoint.Name = "DebugPoint"
	debugPoint.Shape = Enum.PartType.Ball
	debugPoint.Size = Vector3.new(value, value, value)
	debugPoint.TopSurface = Enum.SurfaceType.Smooth
	debugPoint.Transparency = 0.5

	local sphereHandleAdornment = Instance.new("SphereHandleAdornment")
	sphereHandleAdornment.Archivable = false
	sphereHandleAdornment.Radius = value / 4
	sphereHandleAdornment.Color3 = color
	sphereHandleAdornment.AlwaysOnTop = true
	sphereHandleAdornment.Adornee = debugPoint
	sphereHandleAdornment.ZIndex = 2
	sphereHandleAdornment.Parent = debugPoint

	debugPoint.Parent = parent

	return debugPoint
end

function Draw.labelledPoint(p, text, color, parent)
	if typeof(p) == "CFrame" then
		p = p.Position
	end

	local debugPoint = Draw.point(p, color, parent)

	Draw.text(debugPoint, text, color)

	return debugPoint
end

function Draw.cframe(data)
	local debugCFrame = Instance.new("Model")
	debugCFrame.Name = "DebugCFrame"

	local position = data.Position
	Draw.point(position, nil, debugCFrame, 0.1)

	local xVector = Draw.ray(Ray.new(position, data.XVector), Color3.new(0.75, 0.25, 0.25), debugCFrame, 0.1)
	xVector.Name = "XVector"

	local yVector = Draw.ray(Ray.new(position, data.YVector), Color3.new(0.25, 0.75, 0.25), debugCFrame, 0.1)
	yVector.Name = "YVector"

	local zVector = Draw.ray(Ray.new(position, data.ZVector), Color3.new(0.25, 0.25, 0.75), debugCFrame, 0.1)
	zVector.Name = "ZVector"

	debugCFrame.Parent = Draw.getDefaultParent()

	return debugCFrame
end

function Draw.part(part, cframe, color, transparency)
	assert(typeof(part) == "Instance" and part:IsA("BasePart"), "Bad template")

	local clone = part:Clone()
	for _, mesh in pairs(clone:GetChildren()) do
		if mesh:IsA("Mesh") then
			Draw._sanitize(mesh)
			mesh:ClearAllChildren()
		else
			mesh:Destroy()
		end
	end

	clone.Color = color or Draw._defaultColor
	clone.Material = Enum.Material.ForceField
	clone.Transparency = transparency or 0.75
	clone.Name = "Debug" .. part.Name
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = false
	clone.Archivable = false

	if cframe then
		clone.CFrame = cframe
	end

	Draw._sanitize(clone)

	clone.Parent = Draw.getDefaultParent()

	return clone
end

function Draw._sanitize(instance)
	for attributeName, _ in pairs(instance:GetAttributes()) do
		instance:SetAttribute(attributeName, nil)
	end

	for _, tag in pairs(CollectionService:GetTags(instance)) do
		CollectionService:RemoveTag(instance, tag)
	end
end

function Draw.box(cframe, size, color)
	assert(typeof(size) == "Vector3", "Bad size")

	color = color or Draw._defaultColor
	cframe = typeof(cframe) == "Vector3" and CFrame.new(cframe) or cframe

	local debugPart = Instance.new("Part")
	debugPart.Color = color
	debugPart.Material = Enum.Material.ForceField
	debugPart.Name = "DebugPart"
	debugPart.Anchored = true
	debugPart.CanCollide = false
	debugPart.CanQuery = false
	debugPart.CanTouch = false
	debugPart.CastShadow = false
	debugPart.Archivable = false
	debugPart.BottomSurface = Enum.SurfaceType.Smooth
	debugPart.TopSurface = Enum.SurfaceType.Smooth
	debugPart.Transparency = 0.75
	debugPart.Size = size
	debugPart.CFrame = cframe

	local boxHandleAdornment = Instance.new("BoxHandleAdornment")
	boxHandleAdornment.Adornee = debugPart
	boxHandleAdornment.Size = size
	boxHandleAdornment.Color3 = color
	boxHandleAdornment.AlwaysOnTop = true
	boxHandleAdornment.Transparency = 0.75
	boxHandleAdornment.ZIndex = 1
	boxHandleAdornment.Parent = debugPart

	debugPart.Parent = Draw.getDefaultParent()

	return debugPart
end

function Draw.region3(instance, color)
	return Draw.box(instance.CFrame, instance.Size, color)
end

function Draw.terrainCell(p, color)
	local worldToCell = Terrain:WorldToCell(p)
	local position = Terrain:CellCenterToWorld(worldToCell.x, worldToCell.y, worldToCell.z)

	local debugTerrainCell = Draw.box(CFrame.new(position), Vector3.new(4, 4, 4), color)
	debugTerrainCell.Name = "DebugTerrainCell"

	return debugTerrainCell
end

function Draw.screenPointLine(p, p2, parent, backgroundColor)
	local difference = p2 - p
	local vector = p + difference / 2

	local debugScreenLine = Instance.new("Frame")
	debugScreenLine.Name = "DebugScreenLine"
	debugScreenLine.Size = UDim2.fromScale(math.abs(difference.x), math.abs(difference.y))

	debugScreenLine.BackgroundTransparency = 1
	debugScreenLine.Position = UDim2.fromScale(vector.x, vector.y)
	debugScreenLine.AnchorPoint = Vector2.new(0.5, 0.5)
	debugScreenLine.BorderSizePixel = 0
	debugScreenLine.ZIndex = 10000
	debugScreenLine.Parent = parent

	local magnitude = difference.magnitude
	if magnitude == 0 then
		return debugScreenLine
	end

	local ratio = difference.y / difference.x
	if ratio > 0 then
		for i = 0, 25 do
			Draw.screenPoint(Vector2.new(i / 25, i / 25), debugScreenLine, backgroundColor, 3)
		end
	else
		for i = 0, 25 do
			Draw.screenPoint(Vector2.new(i / 25, 1 - i / 25), debugScreenLine, backgroundColor, 3)
		end
	end

	return debugScreenLine
end

function Draw.screenPoint(vector, parent, backgroundColor, p: number)
	local debugScreenPoint = Instance.new("Frame")
	debugScreenPoint.Name = "DebugScreenPoint"
	debugScreenPoint.Size = UDim2.new(0, p, 0, p)
	debugScreenPoint.BackgroundColor3 = backgroundColor or Color3.new(1, 0.1, 0.1)
	debugScreenPoint.BackgroundTransparency = 0.5
	debugScreenPoint.Position = UDim2.fromScale(vector.x, vector.y)
	debugScreenPoint.AnchorPoint = Vector2.new(0.5, 0.5)
	debugScreenPoint.BorderSizePixel = 0
	debugScreenPoint.ZIndex = 20000

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = debugScreenPoint

	debugScreenPoint.Parent = parent
	return debugScreenPoint
end

function Draw.vector(origin, direction, color, parent, value)
	return Draw.ray(Ray.new(origin, direction), color, parent, value)
end

function Draw.ring(p: Vector3, p2, p3, color, parent)
	local cframe = CFrame.new(p, p + p2)

	local worldPoints = {}
	for i = 0, 2 * math.pi, math.rad(22.5) do
		local x = math.cos(i) * p3
		local y = math.sin(i) * p3
		local worldPoint = cframe:pointToWorldSpace(Vector3.new(x, y, 0))
		table.insert(worldPoints, worldPoint)
	end

	local debugRing = Instance.new("Folder")
	debugRing.Name = "DebugRing"

	for i = 1, #worldPoints do
		local worldPoint = worldPoints[i]
		local worldPoint2 = worldPoints[i % #worldPoints + 1]
		local ray = Ray.new(worldPoint, worldPoint2 - worldPoint)
		Draw.ray(ray, color, debugRing)
	end

	debugRing.Parent = parent or Draw.getDefaultParent()

	return debugRing
end

function Draw.getDefaultParent()
	if not RunService:IsRunning() then
		return Workspace.CurrentCamera
	end

	if RunService:IsServer() then
		return Workspace
	end
	return Workspace.CurrentCamera
end

return Draw