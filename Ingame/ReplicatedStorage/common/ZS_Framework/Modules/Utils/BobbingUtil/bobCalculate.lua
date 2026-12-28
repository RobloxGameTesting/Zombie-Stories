local LocalPlayerController = require(
	script.Parent.Parent.Parent:WaitForChild("Controllers"):WaitForChild("LocalPlayerController")
)

local function BobCalculate(p)
	local v = LocalPlayerController.PlayerVelocity / 3.0001 * 0.1
	local v2 = p.BobCycle and p.BobCycle(LocalPlayerController.PlayerVelocityDT, v) or Vector3.new()
	local v3 = p.BobCycle2 and p.BobCycle2(LocalPlayerController.PlayerVelocityDT, v) or CFrame.new()
	local cframe = v2.magnitude > 0.0001 and CFrame.fromAxisAngle(v2, v2.magnitude / 15) or CFrame.new()
	local v4 = cframe * v3
	local v5 = if v == nil or tonumber(v) ~= v then 0 else math.min(1, math.max(v, 0))

	if v5 <= 0.0001 then
		v4 = CFrame.new()
	end
	return v4
end

return BobCalculate