local LobbyRoomBounds = {}

local function measure(instance)
	local v, v2
	local function include(part)
		if not part:IsA("BasePart") then
			return
		end
		local cframe, size = part.CFrame, part.Size
		local midpoint = (
			cframe.XVector:Abs() * size.X
			+ cframe.YVector:Abs() * size.Y
			+ cframe.ZVector:Abs() * size.Z
		)
			* 0.5
		local difference, position = cframe.Position - midpoint, cframe.Position + midpoint
		local v3 = if v then v:Min(difference) else difference
		local v4 = if v2 then v2:Max(position) else position
		v = v3
		v2 = v4
	end
	include(instance)
	for _, descendant in instance:GetDescendants() do
		include(descendant)
	end
	return v, v2
end

function LobbyRoomBounds.Publish(instance)
	for _, child in instance:GetChildren() do
		local lobbyRoomMin, lobbyRoomMax = measure(child)
		if lobbyRoomMin then
			child:SetAttribute("LobbyRoomMin", lobbyRoomMin)
			child:SetAttribute("LobbyRoomMax", lobbyRoomMax)
		end
	end
end

function LobbyRoomBounds.Read(instance)
	local min = instance:GetAttribute("LobbyRoomMin")
	local max = instance:GetAttribute("LobbyRoomMax")
	if not min or not max then
		min, max = measure(instance)
	end
	if not min then
		return nil
	end
	local vector = max - min
	return { min = min, max = max, volume = vector.X * vector.Y * vector.Z }
end

return LobbyRoomBounds