local Downed = {}

Downed.Stacks = false
Downed.Refreshes = false

Downed.__index = Downed

function Downed.new()
	local self = {}
	setmetatable(self, Downed)

	self.Ticks = 0
	self.MaxTicks = 30
	self.ClientData = "1"

	return self
end

function Downed:OnServerTick(object, p)
	self.Ticks += 1
	self.ClientData = string.format("%.2f", 1 - self.Ticks / self.MaxTicks)
	object:WaitForPlayerState(p)
	if self.Ticks >= self.MaxTicks then
		return "Remove"
	end
end

function Downed.Destroy(p)
	setmetatable(p, nil)
	table.clear(p)
	table.freeze(p)
end

return Downed