local Directional = {}

local parent = script.Parent.Parent.Parent.Parent.Parent
local localPlayerController = parent:WaitForChild("Controllers"):WaitForChild("LocalPlayerController")

local module = require(localPlayerController)
local SpringUtil = require(parent:WaitForChild("Utils"):WaitForChild("SpringUtil"))
local PlayerMovementUtil = require(
	localPlayerController:WaitForChild("LocalPlayerUtils"):WaitForChild("PlayerMovementUtil")
)
local PointRotationUtil = require(script.Parent.Parent:WaitForChild("PointRotationUtil"))

local Camera = workspace.Camera

local springUtil = SpringUtil.new(0)
springUtil.Target = 0
springUtil.Speed = 6
springUtil.Damper = 0.4

local springUtil2 = SpringUtil.new(0)
springUtil2.Target = 0
springUtil2.Speed = 6
springUtil2.Damper = 0.4

local cframe = CFrame.new(0.588401794, -0.546500206, -4.0329895)

local list = {
	springUtil2.Position / 2,
	springUtil.Position / 2,
}

function Directional:Update()
	local character = module.Character
	if not character then
		return
	end

	local humanoid = character.Humanoid
	local dot = humanoid.MoveDirection:Dot(Camera.CFrame.RightVector)
	local moveDirectionDot = humanoid.MoveDirection:Dot(Camera.CFrame.LookVector)
	if PlayerMovementUtil.MoveVector.Magnitude > 0.75 then
		if dot > 0.1 or dot < 0.1 then
			springUtil.Target = -5 * dot
		else
			springUtil.Target = 0
		end
		if moveDirectionDot > 0.1 or moveDirectionDot < 0.1 then
			springUtil2.Target = -0.5 * moveDirectionDot
		else
			springUtil2.Target = 0
		end
	else
		springUtil.Target = 0
		springUtil2.Target = 0
	end

	list[1] = springUtil2.Position / 2
	list[2] = springUtil.Position / 2

	for k, item in list do
		if item <= 0.0001 and item >= -0.0001 then
			list[k] = 0
		end
	end

	local cframe2 = CFrame.Angles(math.rad(list[1]), 0, math.rad(list[2]))

	PointRotationUtil.UpdateRotation("Directional", cframe, cframe2)
end

return Directional