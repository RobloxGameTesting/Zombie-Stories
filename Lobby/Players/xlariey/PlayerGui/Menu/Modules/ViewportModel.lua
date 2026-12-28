local ItemFraming = require(script.Parent:WaitForChild("ItemFraming"))

local list = { 0, 1, 2, 3, 4, 5, 6, 7 }
local list2 = { 0, 1, 3, 4, 5, 7 }
local list3 = { 0, 1, 4, 5, 6 }

local ViewportModel = {}
ViewportModel.__index = ViewportModel
ViewportModel.ClassName = "ViewportModel"

local function getIndices(instance) -- 1 equivalent call inferred from this helper
	if instance:IsA("WedgePart") then
		return list2
	elseif instance:IsA("CornerWedgePart") then
		return list3
	end
	return list
end

local function getCorners(cframe, halfSize, indices)
	local corners = {}
	for k, index in pairs(indices) do
		corners[k] = cframe
			* (
				halfSize
				* Vector3.new(math.floor(index / 4) % 2 * 2 - 1, math.floor(index / 2) % 2 * 2 - 1, 2 * (index % 2) - 1)
			)
	end
	return corners
end

local function getModelPointCloud(framingParts)
	local corners = {}
	for _, framingPart in pairs(framingParts) do
		local indices = getIndices(framingPart) -- inferred equivalent call
		local corners2 = getCorners(framingPart.CFrame, framingPart.Size / 2, indices)
		for _, corner in pairs(corners2) do
			table.insert(corners, corner)
		end
	end
	return corners
end

local function getPartsBounds(points)
	local point, point2 = points[1], points[1]
	for i = 2, #points do
		point = point:Min(points[i])
		point2 = point2:Max(points[i])
	end
	return CFrame.new((point + point2) / 2), point2 - point
end

function ViewportModel.new(viewportFrame, camera)
	local self = setmetatable({}, ViewportModel)

	self.Model = nil
	self.ViewportFrame = viewportFrame
	self.Camera = camera

	self._points = {}
	self._modelCFrame = CFrame.new()
	self._modelSize = Vector3.new()
	self._modelRadius = 0

	self._viewport = {}

	self:Calibrate()

	return self
end

function ViewportModel:SetModel(model)
	self.Model = model

	self._points = getModelPointCloud(ItemFraming.getFramingParts(model))
	local modelCFrame, modelSize

	if #self._points > 0 then
		modelCFrame, modelSize = getPartsBounds(self._points)
	else
		modelCFrame, modelSize = model:GetBoundingBox()
	end

	self._modelCFrame = modelCFrame
	self._modelSize = modelSize
	self._modelRadius = modelSize.Magnitude / 2
end

function ViewportModel:Calibrate()
	local viewport = {}
	local absoluteSize = self.ViewportFrame.AbsoluteSize

	viewport.aspect = if absoluteSize.X > 0 and absoluteSize.Y > 0 then absoluteSize.X / absoluteSize.Y else 1

	viewport.yFov2 = math.rad(self.Camera.FieldOfView / 2)
	viewport.tanyFov2 = math.tan(viewport.yFov2)

	viewport.xFov2 = math.atan(viewport.tanyFov2 * viewport.aspect)
	viewport.tanxFov2 = math.tan(viewport.xFov2)

	viewport.cFov2 = math.atan(viewport.tanyFov2 * math.min(1, viewport.aspect))
	viewport.sincFov2 = math.sin(viewport.cFov2)

	self._viewport = viewport
end

function ViewportModel:GetFitDistance(p)
	local distance = p and (p - self._modelCFrame.Position).Magnitude or 0
	local sum = self._modelRadius + distance

	return sum / self._viewport.sincFov2
end

function ViewportModel:GetViewAspect(p)
	if #self._points == 0 then
		return nil
	end
	local rightVector, upVector = p.RightVector, p.UpVector
	local minDot, maxDot, minDot2, maxDot2 = math.huge, -math.huge, math.huge, -math.huge
	for _, point in self._points do
		local dot = point:Dot(rightVector)
		local pointDot = point:Dot(upVector)
		minDot = math.min(minDot, dot)
		maxDot = math.max(maxDot, dot)
		minDot2 = math.min(minDot2, pointDot)
		maxDot2 = math.max(maxDot2, pointDot)
	end
	return if minDot2 < maxDot2 then (maxDot - minDot) / (maxDot2 - minDot2) else nil
end

function ViewportModel:GetMinimumFitCFrame(p, value)
	if not self.Model or #self._points == 0 then
		return CFrame.new()
	end

	if type(value) ~= "table" then
		local v = value or 1
		value = { HalfX = v, HalfY = v, CenterX = 0, CenterY = 0 }
	end

	local cframe = p - p.Position
	local inverse = cframe:Inverse()

	local points = self._points
	local list = { inverse * points[1] }
	local z = list[1].Z

	for i = 2, #points do
		local product = inverse * points[i]
		z = math.min(z, product.Z)
		list[i] = product
	end

	local function axis(key, fov, p, p2)
		local product, product2 = fov * (p + p2), fov * (p - p2)
		local maxValue, minValue = -math.huge, math.huge
		for _, item in list do
			local z2 = item.Z - z
			maxValue = math.max(maxValue, item[key] + product * z2)
			minValue = math.min(minValue, item[key] + product2 * z2)
		end
		return maxValue, minValue, product, product2, (maxValue - minValue) / (product - product2)
	end
	local maxValue, minValue, v, v2, v3 = axis("X", self._viewport.tanxFov2, value.CenterX, value.HalfX)
	local maxValue2, minValue2, v4, v5, v6 = axis("Y", self._viewport.tanyFov2, value.CenterY, value.HalfY)
	local max = math.max(v3, v6)

	return p * CFrame.new(
		(maxValue - v * max + (minValue - v2 * max)) / 2,
		(maxValue2 - v4 * max + (minValue2 - v5 * max)) / 2,
		z + max
	)
end

return ViewportModel