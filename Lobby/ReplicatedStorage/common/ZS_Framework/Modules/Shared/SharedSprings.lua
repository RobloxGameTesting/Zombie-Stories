local Utils = script.Parent.Parent:WaitForChild("Utils")
local SpringUtil = require(Utils:WaitForChild("SpringUtil"))

local SharedSprings = {}

SharedSprings.YawSpring = SpringUtil.new(0)
SharedSprings.YawSpring.Target = 0
SharedSprings.YawSpring.Speed = 12
SharedSprings.YawSpring.Damper = 0.4

SharedSprings.SprintSpring = SpringUtil.new(0)
SharedSprings.SprintSpring.Target = 0
SharedSprings.SprintSpring.Speed = 10
SharedSprings.SprintSpring.Damper = 0.7

SharedSprings.BlockSpring = SpringUtil.new(0)
SharedSprings.BlockSpring.Target = 0
SharedSprings.BlockSpring.Speed = 19
SharedSprings.BlockSpring.Damper = 0.75

SharedSprings.EquipSpring = SpringUtil.new(0)
SharedSprings.EquipSpring.Target = 0
SharedSprings.EquipSpring.Speed = 12
SharedSprings.EquipSpring.Damper = 0.8

SharedSprings.TPSpring = SpringUtil.new(0)
SharedSprings.TPSpring.Target = 0
SharedSprings.TPSpring.Speed = 12
SharedSprings.TPSpring.Damper = 0.8

return SharedSprings