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
	for _, index in pairs(indices) do
		corners[index + 1] = cframe * (halfSize * Vector3.new(
			math.floor(index / 4) % 2 * 2 - 1,
			math.floor(index / 2) % 2 * 2 - 1,
			2 * (index % 2) - 1
		))
	end

	return corners
end

local function getModelPointCloud(model)
	local corners = {}
	for _, instance in model:QueryDescendants("BasePart") do
		local indices = getIndices(instance) -- inferred equivalent call
		local corners2 = getCorners(instance.CFrame, instance.Size / 2, indices)
		for _, corner in pairs(corners2) do
			table.insert(corners, corner)
		end
	end
	return corners
end

local function viewProjectionEdgeHits(items, key, z, fov)
	local v, v2 = -math.huge, math.huge

	for _, item in pairs(items) do
		local z2 = z - item.Z
		local product = fov * z2

		local sum = item[key] + product
		local difference = item[key] - product

		v = math.max(v, sum, difference)
		v2 = math.min(v2, sum, difference)
	end

	return v, v2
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

	local cframe, size = model:GetBoundingBox()

	self._points = getModelPointCloud(model)
	self._modelCFrame = cframe
	self._modelSize = size
	self._modelRadius = size.Magnitude / 2
end

function ViewportModel:Calibrate()
	local viewport = {}
	local absoluteSize = self.ViewportFrame.AbsoluteSize

	viewport.aspect = absoluteSize.X / absoluteSize.Y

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

function ViewportModel:GetMinimumFitCFrame(p)
	if not self.Model then
		return CFrame.new()
	end

	local cframe = p - p.Position
	local inverse = cframe:Inverse()

	local points = self._points
	local items = { inverse * points[1] }
	local z = items[1].Z

	for i = 2, #points do
		local item = inverse * points[i]
		z = math.min(z, item.Z)
		items[i] = item
	end

	local v, v2 = viewProjectionEdgeHits(items, "X", z, self._viewport.tanxFov2)
	local v3, v4 = viewProjectionEdgeHits(items, "Y", z, self._viewport.tanyFov2)

	local max = math.max(
		(v - v2) / 2 / self._viewport.tanxFov2,
		(v3 - v4) / 2 / self._viewport.tanyFov2
	)

	return p * CFrame.new(
		(v + v2) / 2,
		(v3 + v4) / 2,
		z + max
	)
end

return ViewportModel