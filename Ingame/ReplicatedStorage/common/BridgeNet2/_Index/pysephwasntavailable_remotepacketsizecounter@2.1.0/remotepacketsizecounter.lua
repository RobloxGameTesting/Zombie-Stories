local byTypeName = {
	["nil"] = 0,
	EnumItem = 4,
	boolean = 1,
	number = 8,
	UDim = 8,
	UDim2 = 16,
	Ray = 24,
	Faces = 6,
	Axes = 6,
	BrickColor = 4,
	Color3 = 12,
	Vector2 = 8,
	Vector3 = 12,

	Instance = 4,
	Vector2int16 = 4,
	Vector3int16 = 6,
	NumberSequenceKeypoint = 12,
	ColorSequenceKeypoint = 16,
	NumberRange = 8,
	Rect = 16,
	PhysicalProperties = 20,
	Color3uint8 = 3,
}

local v = {
	[CFrame.Angles(0, 0, 0)] = true, [CFrame.Angles(0, math.pi, 0)] = true,
	[CFrame.Angles(math.rad(90), 0, 0)] = true, [CFrame.Angles(math.rad(-90), -math.pi, 0)] = true,
	[CFrame.Angles(0, math.pi, math.pi)] = true, [CFrame.Angles(0, 0, math.pi)] = true,
	[CFrame.Angles(math.rad(-90), 0, 0)] = true, [CFrame.Angles(math.rad(90), math.pi, 0)] = true,
	[CFrame.Angles(0, math.pi, math.rad(90))] = true, [CFrame.Angles(0, 0, math.rad(-90))] = true,
	[CFrame.Angles(0, math.rad(90), math.rad(90))] = true, [CFrame.Angles(0, math.rad(-90), math.rad(-90))] = true,
	[CFrame.Angles(0, 0, math.rad(90))] = true, [CFrame.Angles(0, -math.pi, math.rad(-90))] = true,
	[CFrame.Angles(0, math.rad(-90), math.rad(90))] = true, [CFrame.Angles(0, math.rad(90), math.rad(-90))] = true,
	[CFrame.Angles(math.rad(-90), math.rad(-90), 0)] = true, [CFrame.Angles(math.rad(90), math.rad(90), 0)] = true,
	[CFrame.Angles(0, math.rad(-90), 0)] = true, [CFrame.Angles(0, math.rad(90), 0)] = true,
	[CFrame.Angles(math.rad(90), math.rad(-90), 0)] = true, [CFrame.Angles(math.rad(-90), math.rad(90), 0)] = true,
	[CFrame.Angles(0, math.rad(90), math.pi)] = true, [CFrame.Angles(0, math.rad(-90), math.pi)] = true,
}

local function GetDataByteSize(value, dict)
	local typeName = typeof(value)
	if byTypeName[typeName] then
		return byTypeName[typeName]
	elseif typeName == "string" then
		return #value + 2
	elseif typeName == "table" then
		if dict[value] then
			return 0
		end
		dict[value] = true

		local sum = 0
		local sum2 = 0

		local count = 1
		local flag = true
		for k, value2 in next, value do
			if k ~= count then
				flag = false
			else
				count += 1
			end

			sum += GetDataByteSize(k, dict) + 1
			sum2 += GetDataByteSize(value2, dict) + 1
		end

		return 1 + (flag and #value + sum2 or sum + sum2)
	elseif typeName == "CFrame" then
		local found = false
		for rotation in next, v do
			if rotation == value.Rotation then
				found = true
				break
			end
		end

		if found then
			return 13
		end

		return 21
	elseif typeName == "NumberSequence" or typeName == "ColorSequence" then
		local sum = 4
		for _, keypoint in next, value.Keypoints do
			sum += GetDataByteSize(keypoint, dict)
		end

		return sum
	end
	warn("Unsupported data type: " .. typeName)
	return 0
end

local Remotepacketsizecounter = {}

Remotepacketsizecounter.RemoteOverhead = 9
Remotepacketsizecounter.TypeOverhead = 1

function Remotepacketsizecounter.GetPacketSize(p)
	local packetSize = if p.IgnoreRemoteOffset then 0 else 9
	local v = {}

	for _, packetData in ipairs(p.PacketData) do
		packetSize += GetDataByteSize(packetData, v) + 1
	end

	return packetSize
end

function Remotepacketsizecounter.GetDataByteSize(value)
	return GetDataByteSize(value, {})
end

table.freeze(Remotepacketsizecounter)
return Remotepacketsizecounter