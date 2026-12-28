local BaseEvent = {}
BaseEvent.__index = BaseEvent

function BaseEvent:OnHit(p, vector3: Vector3, p2)
	if self.onActivate then
		self.onActivate(p, vector3, p2)
	end
end

function BaseEvent.new()
	local self = setmetatable({}, BaseEvent)
	self.onActivate = nil
	return self
end

return BaseEvent