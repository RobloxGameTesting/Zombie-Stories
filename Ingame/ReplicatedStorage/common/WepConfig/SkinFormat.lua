local HttpService = game:GetService("HttpService")

local SkinFormat = {}

function SkinFormat.classify(instance)
	if instance:IsA("Model") and instance:GetAttribute("SkinSDKVersion") then
		return {
			type = "skinsdk_model",
			baseWeapon = instance:GetAttribute("BaseWeapon"),
			instance = instance,
		}
	end

	if instance:IsA("ModuleScript") then
		if instance:GetAttribute("Skin") then
			return {
				type = "diff",
				baseWeapon = instance:GetAttribute("BaseWeapon"),
				instance = instance,
			}
		end

		return { type = "stock", instance = instance }
	end

	if instance:IsA("Configuration") then
		return {
			type = "configuration",
			baseWeapon = instance:GetAttribute("BaseWeapon"),
			instance = instance,
		}
	end

	if instance:IsA("Model") then
		return {
			type = "derived_model",
			baseWeapon = instance:GetAttribute("BaseWeapon"),
			instance = instance,
		}
	end

	return { type = "stock", instance = instance }
end

function SkinFormat.getBaseWeapon(moduleScript)
	local baseWeapon = moduleScript:GetAttribute("BaseWeapon")
	if baseWeapon then
		return baseWeapon
	end

	if moduleScript:IsA("ModuleScript") and not moduleScript:GetAttribute("Skin") then
		local success, result = pcall(require, moduleScript)
		if success and type(result) == "string" then
			local success2, result2 = pcall(HttpService.JSONDecode, HttpService, result)
			if success2 and type(result2) == "table" then
				local attributes = result2.Attributes or result2.a
				if attributes then
					return attributes.BaseWeapon
				end
			end
		end
	end

	return nil
end

function SkinFormat.stampAttributes(_) end

return SkinFormat