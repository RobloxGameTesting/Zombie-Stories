local SpringUtil = require(script.Parent.Parent.Parent.Parent.Parent.Utils.SpringUtil)
local PointRotationUtil = require("../PointRotationUtil")

local springUtil = SpringUtil.new(Vector3.new())
springUtil.Target = Vector3.new()
springUtil.Speed = 13
springUtil.Damper = 0.45

local startTime
local cframe = workspace.CurrentCamera.CFrame

local cframe2 = CFrame.new()
local cframe3 = CFrame.new()
local cframe4 = CFrame.new()

local Inertia = {}

function Inertia.Update(p, flag)
	if not startTime or os.clock() - startTime >= 1 / 60 then
		local vector2 = Vector2.new()
		if cframe then
			local rx, ry = cframe:ToObjectSpace(workspace.CurrentCamera.CFrame):ToEulerAnglesXYZ()
			local rx2, ry2 = workspace.CurrentCamera.CFrame
				:ToObjectSpace(workspace.CurrentCamera.CFrame)
				:ToEulerAnglesXYZ()

			local vector2_2 = Vector2.new(
				math.deg(ry2 - ry),
				math.deg(rx2 - rx)
			)
			vector2 = vector2_2 * (flag and 0.0005 or 0.002)
		end

		springUtil.Position += Vector3.new(-vector2.X, vector2.Y, 0)
		local x = springUtil.Position.X
		if x >= 0.05 then
			springUtil.Position = Vector3.new(0.05, springUtil.Position.Y, 0)
		elseif x <= -0.05 then
			springUtil.Position = Vector3.new(-0.05, springUtil.Position.Y, 0)
		end

		local y = springUtil.Position.Y
		if y >= 0.05 then
			springUtil.Position = Vector3.new(springUtil.Position.X, 0.05, 0)
		elseif y <= -0.05 then
			springUtil.Position = Vector3.new(springUtil.Position.X, -0.05, 0)
		end

		startTime = os.clock()
		cframe = workspace.CurrentCamera.CFrame
	end

	local alpha = math.clamp(p * 10, 0, 1)

	local cframe5 = CFrame.Angles(-springUtil.Position.Y, springUtil.Position.X, 0)
	if flag then
		cframe5 = CFrame.Angles(-springUtil.Position.Y, springUtil.Position.X, springUtil.Position.X)
	end

	cframe2 = cframe2:Lerp(
		CFrame.Angles(-springUtil.Position.Y, springUtil.Position.X, springUtil.Position.X)
			* CFrame.new(-springUtil.Position.X, springUtil.Position.Y * 5, 0),
		alpha
	)
	cframe3 = cframe3:Lerp(cframe5, alpha)

	if flag then
		cframe4 = cframe4:Lerp(CFrame.new(), alpha)
	else
		cframe4 = cframe3
	end

	if flag then
		PointRotationUtil.UpdateRotation("Inertia", "Barrel", cframe3, true)
	else
		PointRotationUtil.UpdateRotation(
			"Inertia",
			nil,
			PointRotationUtil.GetRotation("Inertia"):Lerp(
				CFrame.Angles(-springUtil.Position.Y, 0, springUtil.Position.X),
				alpha
			),
			true
		)
	end

	return cframe4, cframe2
end

return Inertia