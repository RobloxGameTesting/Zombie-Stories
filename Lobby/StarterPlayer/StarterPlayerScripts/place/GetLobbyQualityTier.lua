local LocalPlayer = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")

return function()
	if workspace:GetAttribute("LobbyQualityTiers") == true then
		local resolvedQualityTier = LocalPlayer:GetAttribute("ResolvedQualityTier")
		if resolvedQualityTier then
			return resolvedQualityTier
		end
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "Low" or "High"
end