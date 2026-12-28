local AnnouncementScopes = {}

AnnouncementScopes.Names = { "all", "lobby", "arcade", "story" }

local dict = {
	lobby = "Lobby",
	arcade = "Arcade",
	story = "Story",
}

function AnnouncementScopes.GetPlaceType()
	local placeType = workspace:GetAttribute("PlaceType")
	if type(placeType) == "string" and placeType ~= "" then
		return placeType
	end

	if workspace:GetAttribute("IsArcade") then
		return "Arcade"
	end

	local values = workspace:FindFirstChild("Values")
	local isLobby = values and values:FindFirstChild("IsLobby")
	if isLobby and isLobby:IsA("BoolValue") and isLobby.Value then
		return "Lobby"
	end

	return "Story"
end

function AnnouncementScopes.Matches(key: string?): boolean
	if key == nil or key == "all" then
		return true
	end

	local entry = dict[key]
	return entry ~= nil and AnnouncementScopes.GetPlaceType() == entry
end

return AnnouncementScopes