local LocalPlayer = game:GetService("Players").LocalPlayer
local WeaponEffectBudget = require(game:GetService("ReplicatedStorage").common.WeaponEffectBudget)
local GetLobbyQualityTier = require(script.Parent.GetLobbyQualityTier)
local weaponEffectBudget = WeaponEffectBudget.new()
local LobbyWeaponEffects = {
	Capture = WeaponEffectBudget.Capture,
	SetLocalPressure = WeaponEffectBudget.SetLocalPressure,
}

function LobbyWeaponEffects.Mode()
	return LocalPlayer:GetAttribute("LobbyEffectOverride") or "auto"
end

function LobbyWeaponEffects.SetDistance(self, b)
	weaponEffectBudget:SetDistance(self, b)
end

function LobbyWeaponEffects.Update()
	return weaponEffectBudget:Update(GetLobbyQualityTier(), LobbyWeaponEffects.Mode())
end

return LobbyWeaponEffects