local fusion = require("./types/fusion")
local useviewport = require(script.Parent["use-viewport"])

local vector2 = Vector2.new(1600, 900)

local function usePx(scope, vector: Vector2?, value: number?, value2: number?)
	vector = vector or vector2
	value = value or 0.5
	value2 = value2 or 0.5

	local result = useviewport(scope)

	local computed = scope:Computed(function(use): number
		local vector_2 = use(result)
		local v = math.log(vector_2.X / vector.X, 2)
		local v2 = math.log(vector_2.Y / vector.Y, 2)
		local sum = v + (v2 - v) * value2
		return math.max(2 ^ sum, value)
	end)

	local self = ({})
	setmetatable(self, {
		__call = function(self, p: number)
			return scope:Computed(function(use)
				return p * use(computed)
			end)
		end,
	})

	function self:even(p: number)
		return scope:Computed(function(use)
			return math.round(p * use(computed) * 0.5) * 2
		end)
	end

	function self:scale(p: number)
		return scope:Computed(function(use)
			return p * use(computed)
		end)
	end

	function self:floor(p: number)
		return scope:Computed(function(use)
			return math.floor(p * use(computed))
		end)
	end

	function self:ceil(p: number)
		return scope:Computed(function(use)
			return math.ceil(p * use(computed))
		end)
	end

	return self
end

return usePx