local SpringUtil = require("../../../Utils/SpringUtil")

local newCFrame = CFrame.new

local springUtil = SpringUtil.new(0)
springUtil.Target = 0
springUtil.Speed = 24
springUtil.Damper = 0.8

local function Lerp(p, alpha, t) -- 1 equivalent call inferred from this helper
	return p * (1 - t) + alpha * t
end

local v = {
	Inspect = true,
	ReloadEmpty = true,
	Reload = true,
	LoadStart = true,
	LoadLoop = true,
	Equip = true,
	LoadStop = true,
	LoadIdle = true,
}

local function checkAnimations(p): boolean
	for k, _ in v do
		if p.Viewmodel.Animations[k] and p.Viewmodel.Animations[k].IsPlaying then
			return false
		end
	end
	return true
end

local oglArmWeld

return function(state, p)
	local cframe = state.LeftWeld.Part0.CFrame:Inverse() * p.Config.LeftArmGrip.CFrame
	local flag = false

	if state.OGLArmWeld ~= oglArmWeld then
		oglArmWeld = state.OGLArmWeld
		state.OGLArmWeld_BaseTransform = nil
		state.OGLArmWeld_OldTransform = nil
		springUtil.Position = 0
		springUtil.Target = 0
	end

	local v = not p.Reloading and checkAnimations(p)
	if v then
		if state.OGLArmWeld_OldTransform and state.OGLArmWeld.Transform == state.OGLArmWeld_OldTransform then
			state.OGLArmWeld_BaseTransform = state.OGLArmWeld.Transform
		end
		state.OGLArmWeld_OldTransform = state.OGLArmWeld.Transform
	end
	if state.OGLArmWeld_BaseTransform and v then
		local flag2 = (state.OGLArmWeld_BaseTransform.p - state.OGLArmWeld.Transform.Position).Magnitude <= 0.17

		local lookVector = state.OGLArmWeld_BaseTransform.LookVector
		local transformLookVector = state.OGLArmWeld.Transform.LookVector
		local v2 = math.deg(math.acos(lookVector:Dot(transformLookVector)))

		local flag3 = v2 == v2 and v2 <= 0.04

		if flag2 or flag3 then
			flag = true
		end
	end

	springUtil.Target = if flag then 1 else 0

	if state.MoveCF then
		state.LeftWeld.C1 = newCFrame():Lerp(newCFrame(0, 1, 0), Lerp(1, 0, springUtil.Position)) -- inferred equivalent call
	end

	state.LeftWeld.C0 = newCFrame():Lerp(cframe, springUtil.Position)

	return state.LeftWeld.C0
end