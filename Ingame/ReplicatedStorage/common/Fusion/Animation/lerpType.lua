local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Oklab = require(Package.Colour.Oklab)

local function lerpType(value, value2, alpha: number)
	local typeName = typeof(value)

	if typeof(value2) == typeName then
		if typeName == "number" then
			return (value2 - value) * alpha + value
		elseif typeName == "CFrame" then
			return value:Lerp(value2, alpha)
		elseif typeName == "Color3" then
			local result = Oklab.to(value)
			local result2 = Oklab.to(value2)
			return Oklab.from(result:Lerp(result2, alpha), false)
		elseif typeName == "ColorSequenceKeypoint" then
			local result = Oklab.to(value.Value)
			local result2 = Oklab.to(value2.Value)
			return ColorSequenceKeypoint.new(
				(value2.Time - value.Time) * alpha + value.Time,
				Oklab.from(result:Lerp(result2, alpha), false)
			)
		elseif typeName == "DateTime" then
			return DateTime.fromUnixTimestampMillis(
				(value2.UnixTimestampMillis - value.UnixTimestampMillis) * alpha + value.UnixTimestampMillis
			)
		elseif typeName == "NumberRange" then
			return NumberRange.new(
				(value2.Min - value.Min) * alpha + value.Min,
				(value2.Max - value.Max) * alpha + value.Max
			)
		elseif typeName == "NumberSequenceKeypoint" then
			return NumberSequenceKeypoint.new(
				(value2.Time - value.Time) * alpha + value.Time,
				(value2.Value - value.Value) * alpha + value.Value,
				(value2.Envelope - value.Envelope) * alpha + value.Envelope
			)
		elseif typeName == "PhysicalProperties" then
			return PhysicalProperties.new(
				(value2.Density - value.Density) * alpha + value.Density,
				(value2.Friction - value.Friction) * alpha + value.Friction,
				(value2.Elasticity - value.Elasticity) * alpha + value.Elasticity,
				(value2.FrictionWeight - value.FrictionWeight) * alpha + value.FrictionWeight,
				(value2.ElasticityWeight - value.ElasticityWeight) * alpha + value.ElasticityWeight
			)
		elseif typeName == "Ray" then
			return Ray.new(
				value.Origin:Lerp(value2.Origin, alpha),
				value.Direction:Lerp(value2.Direction, alpha)
			)
		elseif typeName == "Rect" then
			return Rect.new(
				value.Min:Lerp(value2.Min, alpha),
				value.Max:Lerp(value2.Max, alpha)
			)
		elseif typeName == "Region3" then
			local lerped = value.CFrame.Position:Lerp(value2.CFrame.Position, alpha)
			local v = value.Size:Lerp(value2.Size, alpha) / 2
			return Region3.new(lerped - v, lerped + v)
		elseif typeName == "Region3int16" then
			return Region3int16.new(
				Vector3int16.new(
					(value2.Min.X - value.Min.X) * alpha + value.Min.X,
					(value2.Min.Y - value.Min.Y) * alpha + value.Min.Y,
					(value2.Min.Z - value.Min.Z) * alpha + value.Min.Z
				),
				Vector3int16.new(
					(value2.Max.X - value.Max.X) * alpha + value.Max.X,
					(value2.Max.Y - value.Max.Y) * alpha + value.Max.Y,
					(value2.Max.Z - value.Max.Z) * alpha + value.Max.Z
				)
			)
		elseif typeName == "UDim" then
			return UDim.new(
				(value2.Scale - value.Scale) * alpha + value.Scale,
				(value2.Offset - value.Offset) * alpha + value.Offset
			)
		elseif typeName == "UDim2" then
			return value:Lerp(value2, alpha)
		elseif typeName == "Vector2" then
			return value:Lerp(value2, alpha)
		elseif typeName == "Vector2int16" then
			return Vector2int16.new(
				(value2.X - value.X) * alpha + value.X,
				(value2.Y - value.Y) * alpha + value.Y
			)
		elseif typeName == "Vector3" then
			return value:Lerp(value2, alpha)
		elseif typeName == "Vector3int16" then
			return Vector3int16.new(
				(value2.X - value.X) * alpha + value.X,
				(value2.Y - value.Y) * alpha + value.Y,
				(value2.Z - value.Z) * alpha + value.Z
			)
		end
	end

	if alpha < 0.5 then
		return value
	end
	return value2
end

return lerpType