local TurkeyTarget = {}
TurkeyTarget.__index = TurkeyTarget

function TurkeyTarget:OnHit(p, vector3: Vector3, p2, p3: string?)
	if self.onActivate then
		self.onActivate(p, vector3, p2, p3)
	end
end

function TurkeyTarget.new()
	local self = setmetatable({}, TurkeyTarget)
	self.onActivate = nil
	return self
end

return TurkeyTarget