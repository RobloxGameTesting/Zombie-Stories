local HolsterPlacement = {}

HolsterPlacement.Clearance = 0.075

local vectors = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }

local function bounds(items)
	local vector3 = Vector3.new(math.huge, math.huge, math.huge)
	local v = -vector3
	for _, item in items do
		vector3 = vector3:Min(item)
		v = v:Max(item)
	end
	return vector3, v
end

function HolsterPlacement.collectCorners(instance, p)
	local worldPoints = {}
	for _, part in instance:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local localCFrame = p.CFrame:ToObjectSpace(part.CFrame)
			local halfSize = part.Size * 0.5

			for i = -1, 1, 2 do
				for j = -1, 1, 2 do
					table.insert(worldPoints, localCFrame:PointToWorldSpace(halfSize * Vector3.new(i, j, -1)))
					table.insert(worldPoints, localCFrame:PointToWorldSpace(halfSize * Vector3.new(i, j, 1)))
				end
			end
		end
	end

	return worldPoints
end

local function meleeRotation(list, cframe): CFrame
	local vector, vector_2 = bounds(list)
	local vector_3 = vector_2 - vector
	local foundIndex = 1
	for i = 2, 3 do
		if vector_3:Dot(vectors[i]) > vector_3:Dot(vectors[foundIndex]) + 0.00001 then
			foundIndex = i
		end
	end
	local foundIndex2
	for i = 1, 3 do
		if
			i ~= foundIndex
			and (not foundIndex2 or vector_3:Dot(vectors[i]) < vector_3:Dot(vectors[foundIndex2]) - 0.00001)
		then
			foundIndex2 = i
		end
	end

	local vector_4 = vectors[foundIndex]
	local dot = vector_2:Dot(vector_4)
	local v = -vector:Dot(vector_4)

	if v > dot + 0.00001 or math.abs(dot - v) <= 0.00001 and cframe:VectorToWorldSpace(vector_4).Y < 0 then
		vector_4 = -vector_4
	end
	local vector_5 = vectors[foundIndex2]
	if cframe:VectorToWorldSpace(vector_5).Z < 0 then
		vector_5 = -vector_5
	end

	return CFrame.fromMatrix(Vector3.zero, vector_4:Cross(vector_5), vector_4, vector_5):Inverse()
end

function HolsterPlacement.calculate(list, vector: Vector3, cframe: CFrame, kind: string)
	if #list == 0 then
		return nil
	end
	local rotation = cframe.Rotation
	if kind == "HolsterMelee" then
		rotation = meleeRotation(list, rotation)
	end
	local cframe2 = CFrame.new(cframe.Position) * rotation
	local v = if kind == "HolsterSecondary" then Vector3.xAxis else Vector3.zAxis
	local minDot = math.huge
	for _, item in list do
		minDot = math.min(minDot, cframe2:PointToWorldSpace(item):Dot(v))
	end
	local v2 = vector:Dot(v) * 0.5
	local clamped = math.max(0, v2 + HolsterPlacement.Clearance - minDot)
	return cframe2 + v * clamped
end

return HolsterPlacement