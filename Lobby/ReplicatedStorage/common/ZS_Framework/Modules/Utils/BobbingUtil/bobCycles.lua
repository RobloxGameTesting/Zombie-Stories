local BobCycles = {}

local Controllers = script.Parent.Parent.Parent:WaitForChild("Controllers")
local Classes = script.Parent.Parent.Parent:WaitForChild("Classes")
local Shared = script.Parent.Parent.Parent:WaitForChild("Shared")

local LocalPlayerController = require(Controllers:WaitForChild("LocalPlayerController"))
local PointRotationUtil = require(
	Classes:WaitForChild("Viewmodel"):WaitForChild("ViewmodelUtils"):WaitForChild("PointRotationUtil")
)
local bobCalculate = require(script.Parent:WaitForChild("bobCalculate"))
local SpringUtil = require(script.Parent.Parent:WaitForChild("SpringUtil"))
local FootstepUtil = require("../FootstepUtil")
local SharedSprings = require(Shared:WaitForChild("SharedSprings"))

local cframe = CFrame.new()
local cframe2 = CFrame.new()

local springUtil = SpringUtil.new(0)
springUtil.Target = 1
springUtil.Speed = 15
springUtil.Damper = 0.4

local springUtil2 = SpringUtil.new(0)
springUtil2.Target = 1
springUtil2.Speed = 15
springUtil2.Damper = 0.4

local cframe3 = CFrame.new(0.588401794, -0.546500206, -4.0329895)

PointRotationUtil.UpdateGlobalRotation("BobbingBounce", cframe3, cframe2)

local v = 0.9
local functions = {}
function functions.BobCycle(angle, p): Vector3
	angle *= 0.65
	local sin = math.sin(angle)
	if sin > v and v > 0 or sin < v and v < 0 then
		v = -v
		if not LocalPlayerController.States.Proning and not LocalPlayerController.States.Sliding then
			local v2 = LocalPlayerController.PlayerVelocity / 13 * 2

			if BobCycles.Weapon and BobCycles.Weapon.Aiming then
				v2 *= 0.2
			end

			v2 = math.min(v2, 2.5)

			cframe = CFrame.Angles(-0.01 * v2, 0, -0.02 * v2 * v) * CFrame.new(-0 * v2 * v, -0 * v2, 0)
			springUtil.Position = 0
			FootstepUtil()
		end
	end

	local lerped = Lerp(2, 5, SharedSprings.SprintSpring.Position)
	local lerped2 = Lerp(2, 14, SharedSprings.SprintSpring.Position)

	return Vector3.new(-(math.sin(angle * 2) * p) * lerped * 0.2, -(math.sin(angle) * p) * lerped2 * 0.3, 0)
end
function functions.BobCycle2(angle, p): CFrame
	angle = -angle * 0.65
	if BobCycles.Weapon and BobCycles.Weapon.Aiming then
		springUtil2.Target = 0
	else
		springUtil2.Target = 1
	end
	return CFrame.new(
		-(math.sin(angle) * p) * 0.005 * springUtil2.Position,
		-(math.sin(angle * 2) * p) * 0.005 * springUtil2.Position,
		0
	)
end

local functions2 = {}
function functions2.BobCycle(angle, p): Vector3
	angle *= 0.65
	return Vector3.new(-(math.sin(angle * 2) * p) * 2 * 0.05, -(math.sin(angle) * p) * 2 * 0.06, 0)
end
function functions2.BobCycle2(angle, p): CFrame
	angle *= 1
	return CFrame.new(-(math.sin(angle) * p) * 0.005, -(math.sin(angle * 2) * p) * 0.005, 0)
end

local function null(x): boolean -- 1 equivalent call inferred from this helper
	return x <= 0.0001 and x >= -0.0001
end

function BobCycles.Update(dt)
	local result = bobCalculate(functions)
	local result2 = bobCalculate(functions2)

	local lerpedCFrame = cframe:lerp(CFrame.new(), springUtil.Position)
	cframe2 = cframe2:Lerp(lerpedCFrame, math.min(1, dt * 15))

	if null(math.acos(CFrame.new().LookVector:Dot(cframe2.LookVector))) then -- inferred equivalent call
		cframe2 = CFrame.new()
	end

	PointRotationUtil.UpdateGlobalRotation("BobbingBounce", cframe3, cframe2)

	return result, result2
end

function Lerp(p, alpha, t)
	return p * (1 - t) + alpha * t
end

return BobCycles