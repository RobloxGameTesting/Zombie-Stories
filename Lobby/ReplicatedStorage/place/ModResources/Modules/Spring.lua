local RunService = game:GetService("RunService")

local typeof = typeof
local unpack = unpack
local sin = math.sin
local cos = math.cos
local exp = math.exp
local floor = math.floor
local min = math.min

local springType = {}
springType.__index = springType

function springType.new(p, p2, p3, typedat)
	local g = typedat.toIntermediate(p3)
	return setmetatable({
		d = p,
		f = p2,
		g = g,
		p = g,
		v = g * 0,
		typedat = typedat,
	}, springType)
end

function springType:setGoal(goal)
	self.g = self.typedat.toIntermediate(goal)
end

function springType:setSpringParams(p, p2)
	self.d = p
	self.f = p2
end

function springType:canSleep(): boolean
	local norm = self.v:norm()
	local norm2 = (self.p - self.g):norm()
	return norm < 1e-12 and norm2 < 1e-10
end

function springType:step(dt)
	local d = self.d
	local v = self.f * 6.2831853071796
	local g = self.g
	local p = self.p
	local v2 = self.v

	local difference = p - g
	local v3 = exp(-d * v * dt)
	local sum, v4

	if d == 1 then
		sum = (difference * (1 + v * dt) + v2 * dt) * v3 + g
		v4 = (v2 * (1 - v * dt) - difference * (v * v * dt)) * v3
	elseif d < 1 then
		local v5 = (1 - d * d) ^ 0.5

		local cos2 = cos(dt * v * v5)
		local sin2 = sin(dt * v * v5)

		local ratio = sin2 / (v * v5)
		local ratio2 = sin2 / v5

		sum = (difference * (cos2 + ratio2 * d) + v2 * ratio) * v3 + g
		v4 = (v2 * (cos2 - ratio2 * d) - difference * (ratio2 * v)) * v3
	else
		local v5 = (d * d - 1) ^ 0.5

		local product = -v * (d - v5)
		local product2 = -v * (d + v5)

		local ratio = (v2 - difference * product) / (2 * v * v5)
		local product3 = (difference - ratio) * exp(product * dt)
		local product4 = ratio * exp(product2 * dt)

		sum = product3 + product4 + g
		v4 = product3 * product + product4 * product2
	end

	self.p = sum
	self.v = v4

	return self.typedat.fromIntermediate(sum)
end

local class = {}
class.__index = class

function class.new(...)
	return setmetatable({ ... }, class)
end

function class.__add(a, b)
	local self = setmetatable({ unpack(a) }, class)
	for i = 1, #self do
		self[i] += b[i]
	end
	return self
end

function class.__sub(a, b)
	local self = setmetatable({ unpack(a) }, class)
	for i = 1, #self do
		self[i] -= b[i]
	end
	return self
end

function class.__mul(a, b)
	local self = setmetatable({ unpack(a) }, class)
	for i = 1, #self do
		self[i] *= b
	end
	return self
end

function class.__div(a, b)
	local self = setmetatable({ unpack(a) }, class)
	for i = 1, #self do
		self[i] /= b
	end
	return self
end

function class:norm()
	local sum = 0
	for _, item in next, self do
		sum += item * item
	end
	return sum
end

local dict = {
	number = {
		springType = springType,
		toIntermediate = function(p)
			return class.new(p)
		end,
		fromIntermediate = function(list)
			return list[1]
		end,
	},

	NumberRange = {
		springType = springType,
		toIntermediate = function(value)
			return class.new(value.Min, value.Max)
		end,
		fromIntermediate = function(list): NumberRange
			return NumberRange.new(list[1], list[2])
		end,
	},

	UDim = {
		springType = springType,
		toIntermediate = function(value)
			return class.new(value.Scale, value.Offset)
		end,
		fromIntermediate = function(list): UDim
			return UDim.new(list[1], list[2])
		end,
	},

	UDim2 = {
		springType = springType,
		toIntermediate = function(vector)
			local x = vector.X
			local y = vector.Y
			return class.new(x.Scale, x.Offset, y.Scale, y.Offset)
		end,
		fromIntermediate = function(list): UDim2
			return UDim2.new(list[1], floor(list[2] + 0.5), list[3], floor(list[4] + 0.5))
		end,
	},

	Vector2 = {
		springType = springType,
		toIntermediate = function(vector)
			return class.new(vector.X, vector.Y)
		end,
		fromIntermediate = function(list): Vector2
			return Vector2.new(list[1], list[2])
		end,
	},

	Vector3 = {
		springType = springType,
		toIntermediate = function(vector)
			return class.new(vector.X, vector.Y, vector.Z)
		end,
		fromIntermediate = function(list): Vector3
			return Vector3.new(list[1], list[2], list[3])
		end,
	},

	Color3 = {
		springType = springType,
		toIntermediate = function(data)
			local r, g, b = data.r, data.g, data.b

			local v = r < 0.0404482362771076 and r / 12.92 or 0.87941546140213 * (r + 0.055) ^ 2.4
			local v2 = g < 0.0404482362771076 and g / 12.92 or 0.87941546140213 * (g + 0.055) ^ 2.4
			local v3 = b < 0.0404482362771076 and b / 12.92 or 0.87941546140213 * (b + 0.055) ^ 2.4

			local difference = 0.9257063972951867 * v - 0.8333736323779866 * v2 - 0.09209820666085898 * v3
			local sum = 0.2125862307855956 * v + 0.7151703037034108 * v2 + 0.0722004986433362 * v3
			local sum2 = 3.6590806972265884 * v + 11.442689580057424 * v2 + 4.114991502426484 * v3

			local v4 = sum > 0.008856451679035631 and 116 * sum ^ (1 / 3) - 16 or 903.296296296296 * sum
			local v5, v6

			if sum2 > 1e-15 then
				v5 = v4 * difference / sum2
				v6 = v4 * (9 * sum / sum2 - 0.46832)
			else
				v5 = -0.19783 * v4
				v6 = -0.46832 * v4
			end

			return class.new(v4, v5, v6)
		end,
		fromIntermediate = function(list): Color3
			local item = list[1]
			if item < 0.0197955 then
				return Color3.new()
			end
			local v = list[2] / item + 0.19783
			local v2 = list[3] / item + 0.46832

			local v3 = (item + 16) / 116
			local v4 = v3 > 6 / 29 and v3 * v3 * v3 or 108 / 841 * v3 - 0.01771290335807126
			local ratio = v4 * v / v2
			local product = v4 * ((3 - 0.75 * v) / v2 - 5)

			local v5 = 7.2914074 * ratio - 1.537208 * v4 - 0.4986286 * product
			local v6 = -2.180094 * ratio + 1.8757561 * v4 + 0.0415175 * product
			local v7 = 0.1253477 * ratio - 0.2040211 * v4 + 1.0569959 * product

			if v5 < 0 and v5 < v6 and v5 < v7 then
				v6 -= v5
				v7 -= v5
				v5 = 0
			elseif v6 < 0 and v6 < v7 then
				v5 -= v6
				v7 -= v6
				v6 = 0
			elseif v7 < 0 then
				v5 -= v7
				v6 -= v7
				v7 = 0
			end

			return Color3.new(
				min(v5 < 0.0031306684425 and 12.92 * v5 or 1.055 * v5 ^ (5 / 12) - 0.055, 1),
				min(v6 < 0.0031306684425 and 12.92 * v6 or 1.055 * v6 ^ (5 / 12) - 0.055, 1),
				min(v7 < 0.0031306684425 and 12.92 * v7 or 1.055 * v7 ^ (5 / 12) - 0.055, 1)
			)
		end,
	},
}

local valuesByKey = {}

RunService.RenderStepped:Connect(function(dt)
	for k, value in next, valuesByKey do
		for k2, v in next, value do
			k[k2] = v:step(dt)

			if v:canSleep() then
				value[k2] = nil
			end
		end

		if not next(value) then
			valuesByKey[k] = nil
		end
	end
end)

local Spring = {}
function Spring.target(dict2, p, p2, goals)
	local value = valuesByKey[dict2]

	if not value then
		value = {}
		valuesByKey[dict2] = value
	end

	for k, goal in next, goals do
		local v = value[k]
		if not v then
			local entry = dict[typeof(goal)]
			v = entry.springType.new(p, p2, dict2[k], entry)
			value[k] = v
		end

		v:setSpringParams(p, p2)
		v:setGoal(goal)
	end
end

function Spring.stop(key, key2)
	if key2 then
		local value = valuesByKey[key]
		if value then
			value[key2] = nil
		end
	else
		valuesByKey[key] = nil
	end
end

Spring.Target = Spring.target
Spring.Stop = Spring.stop

return Spring