local RunService = game:GetService("RunService")

local BobbingUtil = {
	gunBobCF = CFrame.new(),
	cameraBobCF = CFrame.new(),
}

local bobCycles = require(script:WaitForChild("bobCycles"))

local character = Enum.RenderPriority.Character.Value

RunService:BindToRenderStep("BobbingUtil", character, function(dt)
	bobCycles.Weapon = BobbingUtil.CurrentWeapon
	BobbingUtil.gunBobCF, BobbingUtil.cameraBobCF = bobCycles.Update(dt)
end)

return BobbingUtil