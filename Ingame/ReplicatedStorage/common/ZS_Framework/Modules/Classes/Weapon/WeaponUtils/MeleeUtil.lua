local ReplicatedStorage = game:GetService("ReplicatedStorage")

local common = ReplicatedStorage.common
local redEvents = ReplicatedStorage.common.RedEvents

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
local MeleeTiming = require(script.Parent.Parent.Parent.Parent.Utils.MeleeTiming)

local MeleeSwing = require(redEvents.Framework.FrameworkEvents).MeleeSwing

local function round(number, value: number?): number? -- 3 equivalent calls inferred from this helper
	return tonumber(string.format("%." .. (value or 0) .. "f", number))
end
function roundVector(vector, value)
	return round(vector.X, value), round(vector.Y, value), round(vector.Z, value) -- inferred equivalent call
end

local MeleeUtil = {}

function MeleeUtil.Shoot(self)
	if self.SwingCombo then
		self.SwingCombo += 1
	else
		self.SwingCombo = 1
	end

	if self.PreviouslyPlayed then
		self.Viewmodel:StopAnimation(self.PreviouslyPlayed)
	end

	local config = self.Config

	local meleeSwingSpeedMult = Fusion.peek(SkillTreeData.MeleeSwingSpeedMult) or 1
	local animationScale = MeleeTiming.GetAnimationScale(config, false, meleeSwingSpeedMult)

	local counterSwing = self.CounterUntil ~= nil and os.clock() < self.CounterUntil
	self.CounterUntil = nil
	self.CounterSwing = counterSwing

	if
		counterSwing
		or self.DoCharging
			and self.PrimaryAttackStart
			and os.clock() >= self.PrimaryAttackStart + (self.Config.ChargeTime or 9999)
	then
		local animationScale2 = MeleeTiming.GetAnimationScale(config, true, meleeSwingSpeedMult)
		local previouslyPlayed = "HeavySwing"
		if self.PreviouslyPlayed == "Swing1" then
			previouslyPlayed = "HeavySwing2"
		end
		self.PreviouslyPlayed = previouslyPlayed
		self.Viewmodel:PlayAnimation(previouslyPlayed, 0, 1, animationScale2)
		self.DoingHeavy = true
		if config.OnHeavySwing then
			local success, result = pcall(config.OnHeavySwing, self, counterSwing)
			if not success then
				warn("[MeleeUtil] OnHeavySwing: " .. tostring(result))
			end
		end
	elseif self.SwingCombo and self.Viewmodel.Animations["Swing" .. self.SwingCombo] then
		self.Viewmodel:StopAnimation("HeavySwing")
		self.Viewmodel:StopAnimation("HeavySwing2")
		self.Viewmodel:StopAnimation("Swing1")
		self.Viewmodel:StopAnimation("Swing2")

		self.Viewmodel:PlayAnimation("Swing" .. self.SwingCombo, 0.1, 1, animationScale)
		self.PreviouslyPlayed = "Swing" .. self.SwingCombo
	else
		self.SwingCombo = 1
		self.Viewmodel:PlayAnimation("Swing1", nil, nil, animationScale)
		self.PreviouslyPlayed = "Swing1"
	end

	MeleeSwing:FireServer({
		self.Slot,
		self.DoingHeavy,
		game.Players.LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, 1.5, 0),
	})
end

function MeleeUtil.NewMelee(p)
	p.Config.FireMode = { "Melee" }
	p.Config.AmmoPerShot = 0
	p.Config.Ammo = 0
end

return MeleeUtil