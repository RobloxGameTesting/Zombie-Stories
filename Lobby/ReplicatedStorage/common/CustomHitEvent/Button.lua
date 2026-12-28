local Button = {}

Button.onActivate = nil
function Button:OnHit(p, _: Vector3, _, _: Vector3)
	if self.onActivate then
		self.onActivate(p)
	end
end

return Button