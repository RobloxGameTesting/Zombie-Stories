local HolsterEffects = {}
HolsterEffects.__index = HolsterEffects

function HolsterEffects.new(instance)
	local self = setmetatable({ originals = {}, enabled = nil }, HolsterEffects)
	for _, descendant in instance:GetDescendants() do
		if
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
			or descendant:IsA("Light")
			or descendant:IsA("Highlight")
			or descendant:IsA("SurfaceGui")
			or descendant:IsA("Fire")
			or descendant:IsA("Smoke")
			or descendant:IsA("Sparkles")
		then
			self.originals[descendant] = descendant.Enabled
		end
	end
	return self
end

function HolsterEffects:SetEnabled(enabled)
	if self.enabled == enabled then
		return
	end
	self.enabled = enabled
	for effect, original in self.originals do
		if effect.Parent then
			effect.Enabled = enabled and original
			if not enabled and (effect:IsA("ParticleEmitter") or effect:IsA("Trail")) then
				effect:Clear()
			end
		end
	end
end

return HolsterEffects