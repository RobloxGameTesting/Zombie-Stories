local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local isServer = RunService:IsServer()

local DamageOverTimeStatus = require(script.Parent.Parent.Classes.DamageOverTimeStatus)

local Burn = DamageOverTimeStatus.extend("Burn")

Burn.Icon = "rbxassetid://100977356535196"
Burn.Description = "Take 1 damage per Potency every 0.5s.\nAfter 1.5s without gaining Potency, lose 1/3 Potency (rounded down) and take 2 damage per Potency remaining."

Burn.Color = Color3.fromRGB(255, 100, 65)
Burn.Tags = { Ailment = true }
Burn.TickRate = 0.5
Burn.SimulateDamageNumbers = true
Burn.DamagePerPotency = 1
Burn.DecayInterval = 1.5
Burn.DefaultDuration = Burn.DecayInterval
Burn.DefaultPotency = 1
Burn.PotencyCeiling = 99
Burn.ShowPotency = true
Burn.ShowTimer = true
Burn.DecayStep = 3
Burn.BurstDamagePerPotency = 2

function Burn:StackMode(mode): boolean
	local potency = mode.Potency or self.Potency
	if potency > self.Potency then
		self.Potency = potency
		return true
	end
	return false
end

function Burn:_extendDecay(p)
	local extendDecay = p.ExtendDecay
	if not extendDecay then
		return
	end
	local sum = math.max(self._TimeRemaining or 0, self.DecayInterval) + extendDecay
	self:Refresh(math.min(sum, p.DecayCap or math.huge))
end

function Burn:Reapply(p)
	DamageOverTimeStatus.Reapply(self, p)
	self:_extendDecay(p)
end

function Burn:_decay(): boolean
	local rounded = math.floor(self.Potency / self.DecayStep)
	if rounded <= 0 or self._target:IsDead() then
		return true
	end

	self:DealDamage((self.Potency - rounded) * self.BurstDamagePerPotency, { shares = self._shares })
	if self._target:IsDead() then
		return true
	end

	self:Refresh(self.DecayInterval)

	local result = rawget(self._target:GetEntity(), "__statusContainer")
	if result then
		result:AddPotency(self.Name, -rounded)
	else
		self:AddPotency(-rounded)
	end
	return false
end

local catch = Instance.new("Sound")
catch.Name = "Catch"
catch.SoundId = "rbxassetid://4841638029"

local burnLoop = Instance.new("Sound")
burnLoop.Name = "BurnLoop"
burnLoop.Looped = true
burnLoop.SoundId = "rbxassetid://158853971"

local burnEnd = Instance.new("Sound")
burnEnd.Name = "BurnEnd"
burnEnd.PlaybackSpeed = 1.2
burnEnd.SoundId = "rbxassetid://7102029389"
burnEnd.Volume = 0.25

local colors = { Color3.fromRGB(255, 85, 0), Color3.fromRGB(255, 0, 0) }
local colors2 = { Color3.fromRGB(130, 40, 10), Color3.fromRGB(45, 40, 40) }

local function getVisualScale(attachment): number -- 2 equivalent calls inferred from this helper
	local model = attachment:FindFirstAncestorWhichIsA("Model")

	local size = if model then model:GetExtentsSize() else attachment.Size
	local v = if model then Vector3.new(4, 5, 2) else Vector3.new(2, 2, 1)
	return math.clamp(math.sqrt(size.Magnitude / v.Magnitude), 0.3, 1.75)
end

local function createFireVFX(x: number)
	local fireParticle = Instance.new("ParticleEmitter")
	fireParticle.Name = "FireParticle"
	fireParticle.Color = ColorSequence.new(colors[1], colors[2])
	fireParticle.Lifetime = NumberRange.new(0.5)
	fireParticle.LightEmission = 0.75
	fireParticle.Rate = 25
	fireParticle.RotSpeed = NumberRange.new(-360)
	fireParticle.Rotation = NumberRange.new(100_000)
	fireParticle.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, x * 2.44, x * 0.5),
		NumberSequenceKeypoint.new(0.557, x * 0.75, x * 0.75),
		NumberSequenceKeypoint.new(0.841, x * 0.385, x * 0.385),
		NumberSequenceKeypoint.new(1, 0),
	})
	fireParticle.Speed = NumberRange.new(x * 11)

	fireParticle.ZOffset = x * 2
	fireParticle.SpreadAngle = Vector2.new(4, 4)
	fireParticle.Texture = "rbxasset://textures/particles/explosion01_implosion_main.dds"
	return fireParticle
end

local function emitBurstVFX(parent, visualScale: number, potencyDifference: number)
	local fireBurst = createFireVFX(visualScale * 1.5)
	fireBurst.Name = "FireBurst"
	fireBurst.Enabled = false
	fireBurst.Rate = 0
	fireBurst.Speed = NumberRange.new(visualScale * 20)
	fireBurst.SpreadAngle = Vector2.new(60, 60)
	fireBurst.Parent = parent
	fireBurst:Emit(potencyDifference * 5 + 10)
	Debris:AddItem(fireBurst, 2)
end

function Burn:UpdateFireVFX()
	local fireEmitter = self._fireEmitter
	if not fireEmitter or not fireEmitter.Parent then
		return
	end

	local fireCooling = if self.Potency < self.DecayStep then 1 - math.clamp(self:TimeLeft(), 0, 1) else 0
	fireEmitter.Rate = self._fireBaseRate * (1 - fireCooling * 0.75)
	if fireCooling == self._fireCooling then
		return
	end
	self._fireCooling = fireCooling
	fireEmitter.Color = ColorSequence.new(
		colors[1]:Lerp(colors2[1], fireCooling),
		colors[2]:Lerp(colors2[2], fireCooling)
	)
	fireEmitter.LightEmission = (1 - fireCooling) * 0.75
end

function Burn:Update(p: number)
	local result = DamageOverTimeStatus.Update(self, p)
	self:UpdateFireVFX()

	return result and isServer and self:_decay()
end

function Burn:OnReapply()
	if isServer then
		return
	end
	self:UpdateFireVFX()

	local potencyDifference = self._lastPotency - self.Potency
	self._lastPotency = self.Potency
	local attachment = self._target:GetAttachment()
	if potencyDifference > 0 and attachment then
		emitBurstVFX(attachment, getVisualScale(attachment), potencyDifference) -- inferred equivalent call
	end
end

function Burn:OnApply(p)
	if isServer then
		self:_extendDecay(p)
		return
	end

	self._lastPotency = self.Potency
	local attachment = self._target:GetAttachment()
	if not attachment then
		return
	end

	local fireVFX = createFireVFX(getVisualScale(attachment)) -- inferred equivalent call
	self._fireEmitter = fireVFX
	self._fireBaseRate = fireVFX.Rate
	fireVFX.Parent = attachment
	self:UpdateFireVFX()

	local catchClone = catch:Clone()
	catchClone.Parent = attachment
	catchClone:Play()
	Debris:AddItem(catchClone, 5)

	local burnLoopClone = burnLoop:Clone()
	burnLoopClone.Parent = attachment
	burnLoopClone:Play()

	self:AddCleanup(function()
		self._fireEmitter = nil
		self._fireBaseRate = nil
		self._fireCooling = nil
		fireVFX.Enabled = false
		Debris:AddItem(fireVFX, 5)
		burnLoopClone:Destroy()

		if attachment.Parent then
			local burnEndClone = burnEnd:Clone()
			burnEndClone.Parent = attachment
			burnEndClone:Play()
			Debris:AddItem(burnEndClone, 3)
		end
	end)
end

return Burn