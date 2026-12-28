local function absDist(value) -- 2 equivalent calls inferred from this helper
	return type(value) == "number" and math.abs(value) or value.magnitude
end

local Spring = {}
local v = { __index = Spring }

function Spring.new(position, velocity, target, stiffness, damping, precision)
	local self = {}

	self.position = position
	self.velocity = velocity
	self.target = target
	self.stiffness = stiffness
	self.damping = damping
	self.precision = precision

	return setmetatable(self, v)
end

function Spring:update(dt)
	local difference = self.position - self.target
	local product = -self.stiffness * difference
	local product2 = -self.damping * self.velocity

	local sum = product + product2
	local velocity = self.velocity + sum * dt
	local position = self.position + velocity

	if absDist(velocity) < self.precision and absDist(self.target - position) < self.precision then -- inferred equivalent call
		self.position = self.target
		self.velocity -= self.velocity
		return
	end

	self.position = position
	self.velocity = velocity
end

return Spring