local Players = game:GetService("Players")

local ScreenEffect = {}

local v, v2

local function intensityOf(stageAt, p: number, obscured: boolean) -- 1 equivalent call inferred from this helper
	local glitch = stageAt.Glitch
	if obscured then
		return 1
	elseif not glitch or p < glitch.From then
		return 0
	end
	local clamped = math.clamp((p - glitch.From) / (stageAt.RampTo - glitch.From), 0, 1)
	return glitch.Min + (glitch.Max - glitch.Min) * clamped
end

function ScreenEffect.update(self)
	local target = self._target
	if target:GetKind() ~= "Player" or target:GetEntity().Player ~= Players.LocalPlayer then
		return
	end

	local result = self.readAt(target:GetEntity(), self.Potency)
	local stageAt = self.stageAt(result)
	local obscured = self.locked(result, "ScrambleFrom")
	v = v or require(script.Parent.Parent.Parent.Visuals.GlitchVisuals)
	v2 = v2 or require(game.ReplicatedStorage.common.HUDService)

	v.set(self.Name, intensityOf(stageAt, result, obscured)) -- inferred equivalent call

	local healthUI = v2.Elements.HealthUI
	if healthUI and obscured ~= (self._obscured == true) then
		self._obscured = obscured
		healthUI:SetObscured(obscured)
	end
	if not self._screenCleanup then
		self._screenCleanup = true
		self:AddCleanup(function()
			v.set(self.Name, 0)
			if healthUI and self._obscured then
				healthUI:SetObscured(false)
			end
		end)
	end
end

return ScreenEffect