local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Oklab = require(Package.Colour.Oklab)

local function unpackType(cframe, kind: string)
	if kind == "number" then
		return { cframe }
	elseif kind == "CFrame" then
		local axis, angle = cframe:ToAxisAngle()
		return { cframe.X, cframe.Y, cframe.Z, axis.X, axis.Y, axis.Z, angle }
	elseif kind == "Color3" then
		local vector = Oklab.to(cframe)
		return { vector.X, vector.Y, vector.Z }
	elseif kind == "ColorSequenceKeypoint" then
		local vector = Oklab.to(cframe.Value)
		return { vector.X, vector.Y, vector.Z, cframe.Time }
	elseif kind == "DateTime" then
		return { cframe.UnixTimestampMillis }
	elseif kind == "NumberRange" then
		return { cframe.Min, cframe.Max }
	elseif kind == "NumberSequenceKeypoint" then
		return { cframe.Value, cframe.Time, cframe.Envelope }
	elseif kind == "PhysicalProperties" then
		return { cframe.Density, cframe.Friction, cframe.Elasticity, cframe.FrictionWeight, cframe.ElasticityWeight }
	elseif kind == "Ray" then
		return {
			cframe.Origin.X,
			cframe.Origin.Y,
			cframe.Origin.Z,
			cframe.Direction.X,
			cframe.Direction.Y,
			cframe.Direction.Z,
		}
	elseif kind == "Rect" then
		return { cframe.Min.X, cframe.Min.Y, cframe.Max.X, cframe.Max.Y }
	elseif kind == "Region3" then
		return {
			cframe.CFrame.X, cframe.CFrame.Y, cframe.CFrame.Z,
			cframe.Size.X, cframe.Size.Y, cframe.Size.Z,
		}
	elseif kind == "Region3int16" then
		return { cframe.Min.X, cframe.Min.Y, cframe.Min.Z, cframe.Max.X, cframe.Max.Y, cframe.Max.Z }
	elseif kind == "UDim" then
		return { cframe.Scale, cframe.Offset }
	elseif kind == "UDim2" then
		return { cframe.X.Scale, cframe.X.Offset, cframe.Y.Scale, cframe.Y.Offset }
	elseif kind == "Vector2" then
		return { cframe.X, cframe.Y }
	elseif kind == "Vector2int16" then
		return { cframe.X, cframe.Y }
	elseif kind == "Vector3" then
		return { cframe.X, cframe.Y, cframe.Z }
	elseif kind == "Vector3int16" then
		return { cframe.X, cframe.Y, cframe.Z }
	end
	return {}
end

return unpackType