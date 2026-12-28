local EffectController = { Effects = {} }

for i, moduleScript in script.Parent.Parent.Effects:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		local module = require(moduleScript)
		EffectController.Effects[i] = module
	end
end

return EffectController