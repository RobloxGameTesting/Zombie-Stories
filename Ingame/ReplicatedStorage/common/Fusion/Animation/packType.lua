local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Oklab = require(Package.Colour.Oklab)

local function packType(list, kind: string)
	if kind == "number" then
		return list[1]
	elseif kind == "CFrame" then
		return CFrame.new(list[1], list[2], list[3]) * CFrame.fromAxisAngle(
			Vector3.new(list[4], list[5], list[6]).Unit,
			list[7]
		)
	elseif kind == "Color3" then
		return Oklab.from(Vector3.new(list[1], list[2], list[3]), false)
	elseif kind == "ColorSequenceKeypoint" then
		return ColorSequenceKeypoint.new(
			list[4],
			Oklab.from(Vector3.new(list[1], list[2], list[3]), false)
		)
	elseif kind == "DateTime" then
		return DateTime.fromUnixTimestampMillis(list[1])
	elseif kind == "NumberRange" then
		return NumberRange.new(list[1], list[2])
	elseif kind == "NumberSequenceKeypoint" then
		return NumberSequenceKeypoint.new(list[2], list[1], list[3])
	elseif kind == "PhysicalProperties" then
		return PhysicalProperties.new(list[1], list[2], list[3], list[4], list[5])
	elseif kind == "Ray" then
		return Ray.new(
			Vector3.new(list[1], list[2], list[3]),
			Vector3.new(list[4], list[5], list[6])
		)
	elseif kind == "Rect" then
		return Rect.new(list[1], list[2], list[3], list[4])
	elseif kind == "Region3" then
		local vector3 = Vector3.new(list[1], list[2], list[3])
		local vector3_2 = Vector3.new(list[4] / 2, list[5] / 2, list[6] / 2)
		return Region3.new(vector3 - vector3_2, vector3 + vector3_2)
	elseif kind == "Region3int16" then
		return Region3int16.new(
			Vector3int16.new(list[1], list[2], list[3]),
			Vector3int16.new(list[4], list[5], list[6])
		)
	elseif kind == "UDim" then
		return UDim.new(list[1], list[2])
	elseif kind == "UDim2" then
		return UDim2.new(list[1], list[2], list[3], list[4])
	elseif kind == "Vector2" then
		return Vector2.new(list[1], list[2])
	elseif kind == "Vector2int16" then
		return Vector2int16.new(list[1], list[2])
	elseif kind == "Vector3" then
		return Vector3.new(list[1], list[2], list[3])
	elseif kind == "Vector3int16" then
		return Vector3int16.new(list[1], list[2], list[3])
	end
	return nil
end

return packType