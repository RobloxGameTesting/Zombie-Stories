local function unseatCharacter(instance): boolean
	if not instance then
		return false
	end

	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	if not humanoid.Sit and humanoid.SeatPart == nil then
		return false
	end

	local seatPart = humanoid.SeatPart
	local rootPart = humanoid.RootPart or instance:FindFirstChild("HumanoidRootPart")

	humanoid.Sit = false

	if seatPart and seatPart.Parent and rootPart then
		local seatWeld = seatPart:FindFirstChild("SeatWeld")
		if seatWeld and seatWeld:IsA("Weld") and (seatWeld.Part0 == rootPart or seatWeld.Part1 == rootPart) then
			seatWeld:Destroy()
		end
	end

	return true
end

return unseatCharacter