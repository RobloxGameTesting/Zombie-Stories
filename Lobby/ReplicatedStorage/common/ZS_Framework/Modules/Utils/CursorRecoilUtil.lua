local CursorRecoilUtil = {}

CursorRecoilUtil.crosshairRecoil = Vector3.zero
CursorRecoilUtil.crosshairRecoilGoal = Vector3.zero

local lastTime = 0

function CursorRecoilUtil:OnShoot(p)
	if not p.Aiming then
		return
	end
	local cursorHorizontalRecoil = p.Config.CursorHorizontalRecoil or 0.03
	local cursorVerticalRecoil = p.Config.CursorVerticalRecoil or 0.03
	self.crosshairRecoilGoal = Vector3.new(
		self.crosshairRecoilGoal.X + (math.random() - 0.5) * cursorHorizontalRecoil,
		self.crosshairRecoilGoal.Y + math.random() * cursorVerticalRecoil,
		0
	)

	lastTime = workspace:GetServerTimeNow()
end

function CursorRecoilUtil:Update(p, p2)
	if not (workspace:GetServerTimeNow() - lastTime < 0.15 and p2) then
		self.crosshairRecoilGoal = self.crosshairRecoilGoal:Lerp(Vector3.zero, math.clamp(p * 30, 0, 1))
	end

	self.crosshairRecoilGoal = Vector3.new(
		math.clamp(self.crosshairRecoilGoal.X, -0, 0),
		math.clamp(self.crosshairRecoilGoal.Y, 0, 0),
		0
	)

	self.crosshairRecoil = self.crosshairRecoil:Lerp(self.crosshairRecoilGoal, math.clamp(p * 30, 0, 1))
end

function CursorRecoilUtil:Reset()
	self.crosshairRecoil = Vector3.zero
	self.crosshairRecoilGoal = Vector3.zero
end

return CursorRecoilUtil