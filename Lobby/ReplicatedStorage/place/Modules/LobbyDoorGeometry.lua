local LobbyDoorGeometry = {}

local function normalizeName(name: string): (string, number) -- 4 equivalent calls inferred from this helper
	local lowerName = string.lower(name)
	return lowerName:gsub("[^%w]", "")
end

local function isUnderBriefingRoom(p): boolean
	local parent = p.Parent
	while parent do
		if parent:IsA("Model") and string.find(normalizeName(parent.Name), "briefingroom", 1, true) then -- inferred equivalent call
			return true
		end

		parent = parent.Parent
	end
	return false
end

function LobbyDoorGeometry.shouldAutoDiscover(p): boolean
	local name = normalizeName(p.Name) -- inferred equivalent call
	if string.find(name, "fake", 1, true) then
		return false
	end

	if string.find(name, "largegate", 1, true) ~= nil or string.find(name, "doubledoors", 1, true) ~= nil then
		return true
	end

	if string.find(name, "singlewindowdoor", 1, true) then
		return not isUnderBriefingRoom(p)
	end

	return false
end

local function getModelPivot(model)
	local success, pivot = pcall(model.GetPivot, model)
	if success and typeof(pivot) == "CFrame" then
		return pivot
	end

	local primaryPart = model.PrimaryPart
	if not primaryPart then
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				primaryPart = part
				break
			end
		end
	end

	if primaryPart then
		return primaryPart.CFrame
	end

	return CFrame.new()
end

local function getModelBoundingBox(model) -- 5 equivalent calls inferred from this helper
	local success, boundingBox, v = pcall(model.GetBoundingBox, model)
	if success and typeof(boundingBox) == "CFrame" and typeof(v) == "Vector3" then
		return boundingBox, v
	end

	local modelPivot = getModelPivot(model)
	return modelPivot, Vector3.new(6, 6, 6)
end

local function getHalfExtentAlongAxis(modelBoundingBox: CFrame, vector: Vector3, vector3: Vector3): number
	local unit = vector3.Magnitude > 0 and vector3.Unit or Vector3.xAxis
	local halfX = vector.X * 0.5
	local halfY = vector.Y * 0.5
	local halfZ = vector.Z * 0.5

	return math.abs(unit:Dot(modelBoundingBox.RightVector)) * halfX
		+ math.abs(unit:Dot(modelBoundingBox.UpVector)) * halfY
		+ math.abs(unit:Dot(modelBoundingBox.LookVector)) * halfZ
end

local function findFirstDescendantModel(instance, callback)
	for _, model in ipairs(instance:GetDescendants()) do
		if model:IsA("Model") and model ~= instance and callback(model) then
			return model
		end
	end
	return nil
end

local function findModelByNamePattern(model, patterns) -- 5 equivalent calls inferred from this helper
	return findFirstDescendantModel(model, function(p): boolean
		local name = normalizeName(p.Name) -- inferred equivalent call
		for _, pattern in ipairs(patterns) do
			if string.find(name, pattern, 1, true) then
				return true
			end
		end
		return false
	end)
end

local function findTopBottomChildModels(model)
	local models = {}
	for _, model2 in ipairs(model:GetChildren()) do
		if model2:IsA("Model") then
			table.insert(models, model2)
		end
	end

	if #models < 2 then
		table.clear(models)
		for _, model2 in ipairs(model:GetDescendants()) do
			if model2:IsA("Model") and model2 ~= model then
				table.insert(models, model2)
			end
		end
	end

	if #models < 2 then
		return nil, nil
	end

	table.sort(models, function(a, b)
		return getModelPivot(a).Position.Y < getModelPivot(b).Position.Y
	end)

	return models[#models], models[1]
end

local function findDoorLeaf(model)
	local model2 = findModelByNamePattern(model, { "door" }) -- inferred equivalent call
	if model2 then
		return model2
	end

	return findFirstDescendantModel(model, function()
		return true
	end)
end

local function getAttrNumber(model, attributeName: string, p: number) -- 14 equivalent calls inferred from this helper
	local attribute = model:GetAttribute(attributeName)
	if typeof(attribute) == "number" then
		return attribute
	end
	return p
end

local function warnMissing(callback, model, ...)
	if callback then
		callback(model:GetFullName(), ...)
	end
end

local function buildLargeGateDoor(model, callback)
	local model2 = findModelByNamePattern(model, { "upperdoor", "upper" }) -- inferred equivalent call
	local model3 = findModelByNamePattern(model, { "lowerdoor", "lower" }) -- inferred equivalent call
	if not model2 or not model3 then
		local topBottomChildModels, v = findTopBottomChildModels(model)
		model2 = model2 or topBottomChildModels
		model3 = model3 or v
	end

	if not model2 or not model3 then
		warnMissing(callback, model, "Skipping largeGate without upper/lower parts", model:GetFullName())
		return nil
	end
	local modelBoundingBox, v = getModelBoundingBox(model2) -- inferred equivalent call
	local modelBoundingBox2, v2 = getModelBoundingBox(model3) -- inferred equivalent call
	local attrNumber = getAttrNumber(model, "AutoDoorSlideDistance", math.max(v.Y, v2.Y, 6)) -- inferred equivalent call
	local attrNumber2 = getAttrNumber(model, "AutoDoorTweenTime", 1.5) -- inferred equivalent call
	return {
		Id = model:GetFullName(),
		Type = "largegate",
		Model = model,
		Radius = getAttrNumber(model, "AutoDoorRadius", 12), -- inferred equivalent call
		CloseDelay = getAttrNumber(model, "AutoDoorCloseDelay", 0.75), -- inferred equivalent call
		TweenTime = attrNumber2,
		Open = false,
		CloseTask = nil,
		Movers = {
			{
				Model = model2,
				Closed = modelBoundingBox,
				Open = modelBoundingBox + modelBoundingBox.UpVector * attrNumber,
			},
			{
				Model = model3,
				Closed = modelBoundingBox2,
				Open = modelBoundingBox2 - modelBoundingBox2.UpVector * attrNumber,
			},
		},
		OpenSoundId = "rbxassetid://110428049010781",
		CloseSoundId = "rbxassetid://76567106762000",
	}
end

local function buildDoubleDoors(model, callback)
	local model2 = findModelByNamePattern(model, { "leftdoor", "doorleft", "left" }) -- inferred equivalent call
	local model3 = findModelByNamePattern(model, { "rightdoor", "doorright", "right" }) -- inferred equivalent call
	if not model2 or not model3 then
		warnMissing(callback, model, "Skipping doubleDoors without left/right parts", model:GetFullName())
		return nil
	end
	local modelBoundingBox, vector = getModelBoundingBox(model2) -- inferred equivalent call
	local modelBoundingBox2, vector_2 = getModelBoundingBox(model3) -- inferred equivalent call
	local offset = modelBoundingBox2.Position - modelBoundingBox.Position
	if offset.Magnitude < 0.001 then
		offset = getModelPivot(model).RightVector
	end
	offset = offset.Unit

	local halfExtentAlongAxis = getHalfExtentAlongAxis(modelBoundingBox, vector, offset)
	local halfExtentAlongAxis2 = getHalfExtentAlongAxis(modelBoundingBox2, vector_2, offset)
	local maxScaledHalfExtentAlongAxis = math.max(halfExtentAlongAxis * 2, halfExtentAlongAxis2 * 2)
	local attrNumber = getAttrNumber( -- inferred equivalent call
		model,
		"AutoDoorSlideDistance",
		maxScaledHalfExtentAlongAxis > 0.05 and maxScaledHalfExtentAlongAxis or 6
	)
	local attrNumber2 = getAttrNumber(model, "AutoDoorTweenTime", 1.25) -- inferred equivalent call
	return {
		Id = model:GetFullName(),
		Type = "doubledoors",
		Model = model,
		Radius = getAttrNumber(model, "AutoDoorRadius", 12), -- inferred equivalent call
		CloseDelay = getAttrNumber(model, "AutoDoorCloseDelay", 0.75), -- inferred equivalent call
		TweenTime = attrNumber2,
		OpenTweenTime = getAttrNumber(model, "AutoDoorOpenTweenTime", 1.25), -- inferred equivalent call
		CloseTweenTime = attrNumber2,
		Open = false,
		CloseTask = nil,
		Movers = {
			{
				Model = model2,
				Closed = modelBoundingBox,
				Open = modelBoundingBox - offset * attrNumber,
			},
			{
				Model = model3,
				Closed = modelBoundingBox2,
				Open = modelBoundingBox2 + offset * attrNumber,
			},
		},
		OpenSoundId = "rbxassetid://120593972038273",
		CloseSoundId = "rbxassetid://97990188684793",
	}
end

local function buildSingleWindowDoor(model, callback)
	local doorLeaf = findDoorLeaf(model)
	if not doorLeaf then
		warnMissing(callback, model, "Skipping singleWindowDoor without child door model", model:GetFullName())
		return nil
	end

	local modelPivot = getModelPivot(doorLeaf)
	local modelBoundingBox, vector = getModelBoundingBox(doorLeaf) -- inferred equivalent call
	local modelBoundingBoxVector = vector.Z > vector.X and modelBoundingBox.LookVector or modelBoundingBox.RightVector
	local attrNumber = getAttrNumber( -- inferred equivalent call
		model,
		"AutoDoorSlideDistance",
		getHalfExtentAlongAxis(modelBoundingBox, vector, modelBoundingBoxVector) * 2
	)
	local attrNumber2 = getAttrNumber(model, "AutoDoorSlideSign", -1) -- inferred equivalent call

	return {
		Id = model:GetFullName(),
		Type = "singlewindowdoor",
		Model = model,
		Radius = getAttrNumber(model, "AutoDoorRadius", 12), -- inferred equivalent call
		CloseDelay = getAttrNumber(model, "AutoDoorCloseDelay", 0.75), -- inferred equivalent call
		TweenTime = getAttrNumber(model, "AutoDoorTweenTime", 0.45), -- inferred equivalent call
		Open = false,
		CloseTask = nil,
		Movers = {
			{
				Model = doorLeaf,
				Closed = modelPivot,
				Open = modelPivot + modelBoundingBoxVector * (attrNumber2 * attrNumber),
			},
		},
		OpenSoundId = "rbxassetid://103078327187339",
		CloseSoundId = "rbxassetid://80748848783665",
	}
end

function LobbyDoorGeometry.buildDoorRecord(model, callback)
	local name = normalizeName(model.Name) -- inferred equivalent call
	if string.find(name, "fake", 1, true) then
		return nil
	end

	if string.find(name, "largegate", 1, true) then
		return buildLargeGateDoor(model, callback)
	elseif string.find(name, "doubledoors", 1, true) then
		return buildDoubleDoors(model, callback)
	elseif string.find(name, "singlewindowdoor", 1, true) then
		return buildSingleWindowDoor(model, callback)
	end
	return nil
end

return LobbyDoorGeometry