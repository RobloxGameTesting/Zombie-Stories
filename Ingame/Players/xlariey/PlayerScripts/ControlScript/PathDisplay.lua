local PathDisplay = {}
PathDisplay.spacing = 8
PathDisplay.image = "rbxasset://textures/Cursors/Gamepad/Pointer.png"
PathDisplay.imageSize = Vector2.new(2, 2)

local vectors = {}
local points = {}

local pathDisplayPoints = Instance.new("Model")
pathDisplayPoints.Name = "PathDisplayPoints"

local pathDisplayAdornee = Instance.new("Part")
pathDisplayAdornee.Anchored = true
pathDisplayAdornee.CanCollide = false
pathDisplayAdornee.Transparency = 1
pathDisplayAdornee.Name = "PathDisplayAdornee"
pathDisplayAdornee.CFrame = CFrame.new(0, 0, 0)
pathDisplayAdornee.Parent = pathDisplayPoints

local list = {}
local count = 30
for i = 1, count do
	local imageHandleAdornment = Instance.new("ImageHandleAdornment")
	imageHandleAdornment.Archivable = false
	imageHandleAdornment.Adornee = pathDisplayAdornee
	imageHandleAdornment.Image = PathDisplay.image
	imageHandleAdornment.Size = PathDisplay.imageSize
	list[i] = imageHandleAdornment
end

local function retrieveFromPool() -- 1 equivalent call inferred from this helper
	local item = list[1]
	if not item then
		return
	end

	list[1], list[count] = list[count], nil
	count -= 1
	return item
end

local function returnToPool(point) -- 1 equivalent call inferred from this helper
	count += 1
	list[count] = point
end

local function renderPoint(vector, _)
	if count == 0 then
		return
	end

	local ray = Ray.new(vector + Vector3.new(0, 2, 0), Vector3.new(0, -8, 0))
	local part, position, normal = workspace:FindPartOnRayWithIgnoreList(ray, {
		game.Players.LocalPlayer.Character,
		workspace.CurrentCamera,
	})
	if not part then
		return
	end

	local cframe = CFrame.new(position, position + normal)
	local result = retrieveFromPool() -- inferred equivalent call

	result.CFrame = cframe
	result.Parent = pathDisplayPoints
	return result
end

function PathDisplay.setCurrentPoints(currentPoints)
	if typeof(currentPoints) == "table" then
		vectors = currentPoints
	else
		vectors = {}
	end
end

function PathDisplay.clearRenderedPath()
	for _, point in ipairs(points) do
		point.Parent = nil
		returnToPool(point) -- inferred equivalent call
	end
	points = {}
	pathDisplayPoints.Parent = nil
end

function PathDisplay.renderPath()
	PathDisplay.clearRenderedPath()
	if not vectors or #vectors == 0 then
		return
	end

	local count = #vectors
	local vector = vectors[count]
	local sum = 0

	points[1] = renderPoint(vector, true)
	if not points[1] then
		return
	end

	while true do
		local vector_2 = vectors[count]
		local vector_3 = vectors[count - 1]

		if count < 2 then
			break
		end

		local difference = vector_3 - vector_2
		local magnitude = difference.magnitude

		if magnitude < sum then
			sum -= magnitude
			count -= 1
		else
			local unit = difference.unit
			local vector_4 = vector_2 + unit * sum
			local point = renderPoint(vector_4, false)

			if point then
				points[#points + 1] = point
			end

			sum += PathDisplay.spacing
		end
	end

	pathDisplayPoints.Parent = workspace.CurrentCamera
end

return PathDisplay