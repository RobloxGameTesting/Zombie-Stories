local ReplicatedStorage = game:GetService("ReplicatedStorage")
if workspace:GetAttribute("PlaceType") == "Lobby" then
	return require(ReplicatedStorage.common.fusion_utils).useSleepingSpring
end
return require(ReplicatedStorage.Packages.Fusion).Spring