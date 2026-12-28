local WorldToGui = {
	_DESCRIPTION = [[
		WorldPositionToGuiPosition by orange451
		
		This script can take a part and a world position, and output Surface Gui data.
		Useful for clippable bulletholes.
		
		Usage:
			WorldPositionToGuiPosition( Part, WorldPosition )
		
		Returns:
			- Surface
			- Width of surface
			- Height of surface
			- Relative X Position WorldPosition
			- Relative Y Position WorldPosition
	]],
	_LICENSE = [[
		MIT LICENSE

		Copyright (c) 2017 Andrew Hamilton

		Permission is hereby granted, free of charge, to any person obtaining a
		copy of this software and associated documentation files (the
		"Software"), to deal in the Software without restriction, including
		without limitation the rights to use, copy, modify, merge, publish,
		distribute, sublicense, and/or sell copies of the Software, and to
		permit persons to whom the Software is furnished to do so, subject to
		the following conditions:

		The above copyright notice and this permission notice shall be included
		in all copies or substantial portions of the Software.

		THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
		OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
		MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
		IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
		CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
		TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
		SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
	]],
}

local dict = {
	[Enum.NormalId.Right] = {
		Vector3.new(0.5, 0.5, 0.5),
		Vector3.new(0.5, 0.5, -0.5),
		Vector3.new(0.5, -0.5, -0.5),
	},
	[Enum.NormalId.Left] = {
		Vector3.new(-0.5, 0.5, -0.5),
		Vector3.new(-0.5, 0.5, 0.5),
		Vector3.new(-0.5, -0.5, 0.5),
	},
	[Enum.NormalId.Front] = {
		Vector3.new(0.5, 0.5, -0.5),
		Vector3.new(-0.5, 0.5, -0.5),
		Vector3.new(-0.5, -0.5, -0.5),
	},
	[Enum.NormalId.Back] = {
		Vector3.new(-0.5, 0.5, 0.5),
		Vector3.new(0.5, 0.5, 0.5),
		Vector3.new(0.5, -0.5, 0.5),
	},
	[Enum.NormalId.Top] = {
		Vector3.new(-0.5, 0.5, 0.5),
		Vector3.new(-0.5, 0.5, -0.5),
		Vector3.new(0.5, 0.5, -0.5),
	},
	[Enum.NormalId.Bottom] = {
		Vector3.new(0.5, -0.5, 0.5),
		Vector3.new(0.5, -0.5, -0.5),
		Vector3.new(-0.5, -0.5, -0.5),
	},
}

function WorldToGui:GetSurfaceClosestToPoint(instance, p)
	local vector = instance.CFrame:pointToObjectSpace(p) / instance.Size
	local x = vector.X
	local y = vector.Y
	local z = vector.Z
	local v = math.abs(x)
	local v2 = math.abs(y)
	local v3 = math.abs(z)

	if v2 < v3 and v < v3 then
		if z > 0 then
			return Enum.NormalId.Back
		end
		return Enum.NormalId.Front
	end
	if v2 > v3 and v < v2 then
		if y > 0 then
			return Enum.NormalId.Top
		end
		return Enum.NormalId.Bottom
	end
	if v > v3 and v > v2 then
		if x > 0 then
			return Enum.NormalId.Right
		end
		return Enum.NormalId.Left
	end

	return nil
end

function WorldToGui:NearestPointOnLine(p, p2, p3)
	local unit = p2.unit
	local dot = (p3 - p):Dot(unit)
	return p + unit * dot
end

function WorldToGui:WorldPositionToGuiPosition(instance, p)
	local surfaceClosestToPoint = self:GetSurfaceClosestToPoint(instance, p)
	if surfaceClosestToPoint == nil then
		return nil, nil, nil, nil, nil
	end

	local entry = dict[surfaceClosestToPoint]
	if entry == nil then
		return nil, nil, nil, nil, nil
	end

	local p2 = (instance.CFrame * CFrame.new(entry[1] * instance.Size)).p
	local p3 = (instance.CFrame * CFrame.new(entry[2] * instance.Size)).p
	local p4 = (instance.CFrame * CFrame.new(entry[3] * instance.Size)).p
	local nearestPointOnLine = self:NearestPointOnLine(p2, p3 - p2, p)
	local nearestPointOnLine2 = self:NearestPointOnLine(p3, p4 - p3, p)

	local distance = (p3 - p2).Magnitude
	local distance2 = (p4 - p3).Magnitude
	local ratio = (nearestPointOnLine - p2).Magnitude / distance
	local ratio2 = (nearestPointOnLine2 - p3).Magnitude / distance2

	return surfaceClosestToPoint, distance, distance2, ratio, ratio2
end

return WorldToGui