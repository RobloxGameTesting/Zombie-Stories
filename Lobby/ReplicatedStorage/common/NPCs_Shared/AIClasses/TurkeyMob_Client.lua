local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")

local BaseNavNPC_Client = require(npcs_Shared.AIClasses.BaseNavNPC_Client)
local NPCRegistry = require(ReplicatedStorage.common.NPCRegistry)

local TurkeyMobClient = {}
TurkeyMobClient._ClassName = script.Name
TurkeyMobClient.__index = TurkeyMobClient
setmetatable(TurkeyMobClient, BaseNavNPC_Client)

local color = Color3.fromRGB(235, 230, 220)

local colors = {
	Color3.fromRGB(122, 74, 40),
	Color3.fromRGB(196, 120, 52),
	Color3.fromRGB(240, 222, 190),
	Color3.fromRGB(176, 52, 40),
}

local playSound, poofEffect

TurkeyMobClient.Name = "Turkey"
TurkeyMobClient.HealthBarName = "Turkey"
TurkeyMobClient.RequireHumanoid = true
TurkeyMobClient.HeadOffset = CFrame.new(0, 0.14, 0)

function TurkeyMobClient.new(list)
	local baseNavNPC_Client = BaseNavNPC_Client.new(list)
	setmetatable(baseNavNPC_Client, TurkeyMobClient)
	baseNavNPC_Client.BaseModel = npcs_Shared.Resources:WaitForChild("NPCModels"):WaitForChild("TurkeyMob")

	baseNavNPC_Client.AnimationInfo.Idle = {
		Id = "rbxassetid://95071794848152",
		Priority = Enum.AnimationPriority.Core,
	}
	baseNavNPC_Client.AnimationInfo.Walk = {
		Id = "rbxassetid://128996851835451",
		Priority = Enum.AnimationPriority.Idle,
	}
	baseNavNPC_Client.AnimationInfo.Attack = {
		Id = "rbxassetid://137765681063801",
		Priority = Enum.AnimationPriority.Action,
	}

	local item = list[5]
	baseNavNPC_Client.HostUID = if typeof(item) == "number" and item ~= 0 then item else nil

	local item2 = list[6]
	if typeof(item2) == "table" then
		baseNavNPC_Client.LatchedPlayer = item2[1]
		baseNavNPC_Client.LatchOffset = item2[2]
	end
	return baseNavNPC_Client
end

function TurkeyMobClient:GenerateModel()
	BaseNavNPC_Client.GenerateModel(self)

	local humanoid = self.Model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		self.Height = humanoid.HipHeight + self.Model.HumanoidRootPart.Size.Y / 2
	end
end

function TurkeyMobClient:_GetHost()
	local npc = self.HostUID and NPCRegistry:GetNPC(self.HostUID)
	if npc and not npc._Destroyed then
		return npc
	end
	return nil
end

function TurkeyMobClient:FastThink(p: number)
	if self.IsDead or not self.HRP then
		BaseNavNPC_Client.FastThink(self, p)
		return
	end

	if self.HostUID then
		local host = self:_GetHost()
		local head = host and host.Model and host.Model:FindFirstChild("Head")
		if head then
			host.HeadshotBlocked = true
			self.MoveTo = nil
			self.Speed = 0
			self.HRP.CFrame = head.CFrame * self.HeadOffset
		end
	elseif self.LatchedPlayer then
		local character = self.LatchedPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			self.MoveTo = nil
			self.Speed = 0
			self.HRP.CFrame = humanoidRootPart.CFrame * self.LatchOffset
		end
		local now = os.clock()
		if now >= (self.NextLatchPeck or 0) then
			self.NextLatchPeck = now + 1
			self:PlayAnimation("Attack")
		end
	elseif self.LeapArc then
		local leapArc = self.LeapArc
		local elapsed = os.clock() - leapArc.StartTime
		if elapsed > leapArc.Duration + 0.5 then
			self.LeapArc = nil
		else
			local progress = math.min(elapsed / leapArc.Duration, 1)
			local position = leapArc.Start
				+ leapArc.Offset * progress
				+ Vector3.new(0, 4 * leapArc.Apex * progress * (1 - progress), 0)
			self.MoveTo = nil
			self.Speed = 0
			self.HRP.CFrame = CFrame.new(position) * (self.Rotation or self.HRP.CFrame.Rotation)
			return
		end
	end
	BaseNavNPC_Client.FastThink(self, p)
end

function TurkeyMobClient:ServerUpdate(vector3: Vector3)
	if self.HostUID or self.LatchedPlayer or self.LeapArc then
		return
	end
	BaseNavNPC_Client.ServerUpdate(self, vector3)
end

function TurkeyMobClient:Detach()
	self:_ReleaseHost()
	self.HostUID = nil
end

function TurkeyMobClient:LeapWindup(y: number, player)
	if self.IsDead or not self.HRP then
		return
	end
	self:PlayAnimation("Attack")
	playSound(self, self.AttackPrepareSound)

	local character = player and player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		self.RotateTowards = humanoidRootPart
		self.WindupToken = (self.WindupToken or 0) + 1
		local windupToken = self.WindupToken
		task.delay(y + 0.3, function()
			if self.WindupToken == windupToken then
				self.RotateTowards = nil
			end
		end)
	end
end

function TurkeyMobClient:Leap(start: Vector3, vector3: Vector3, duration: number, apex: number)
	if self.IsDead or not self.HRP then
		return
	end
	local offset = vector3 - start
	local vector3_2 = Vector3.new(offset.X, 0, offset.Z)
	self.WindupToken = (self.WindupToken or 0) + 1
	self.RotateTowards = nil
	if vector3_2.Magnitude > 0.01 then
		local cframe = CFrame.lookAt(Vector3.zero, vector3_2)
		self.Rotation = cframe
		self.AlignDirection = cframe
	end
	self.LeapArc = { Start = start, Offset = offset, Duration = duration, Apex = apex, StartTime = os.clock() }
	self:StopAnimation("Walk")
	playSound(self, self.AttackSound)
end

function TurkeyMobClient:Land()
	self.LeapArc = nil
	self.LeapFacingToken = (self.LeapFacingToken or 0) + 1
	local leapFacingToken = self.LeapFacingToken
	task.delay(1, function()
		if self.LeapFacingToken == leapFacingToken then
			self.AlignDirection = nil
		end
	end)
end

function TurkeyMobClient:Knockdown(_: Vector3)
	self.LeapArc = nil
	self.AlignDirection = nil
	self.LeapFacingToken = (self.LeapFacingToken or 0) + 1
	self:StopAnimation("Attack")
end

function TurkeyMobClient:Latch(latchedPlayer, latchOffset: CFrame)
	self.LeapArc = nil
	self.AlignDirection = nil
	self.LeapFacingToken = (self.LeapFacingToken or 0) + 1
	self.LatchedPlayer = latchedPlayer
	self.LatchOffset = latchOffset
	self.NextLatchPeck = 0
end

function TurkeyMobClient:Unlatch()
	self.LatchedPlayer = nil
end

function TurkeyMobClient:Poof()
	if self.IsDead or not self.HRP or not self.Model then
		return
	end
	self.dontRagdoll = true
	poofEffect(self.HRP.Position)
	for _, descendant in self.Model:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.Transparency = 1
		end
	end
	if self.HealthBar then
		self.HealthBar.Enabled = false
	end
end

function TurkeyMobClient:Kill(...)
	self:_ReleaseHost()
	self.LeapArc = nil
	self.LatchedPlayer = nil
	BaseNavNPC_Client.Kill(self, ...)
end

function TurkeyMobClient:_ReleaseHost()
	local host = self:_GetHost()
	if host then
		host.HeadshotBlocked = nil
	end
end

function playSound(object, sound)
	if not sound or not object.HRP then
		return
	end
	local clone = sound:Clone()
	clone.Parent = object.HRP
	clone:Play()
	Debris:AddItem(clone, 2)
end

function poofEffect(position: Vector3)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Position = position
	part.Parent = workspace.Ignore

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(color)
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 4) })
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(0.4, 0.7)
	particleEmitter.Speed = NumberRange.new(4, 8)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Drag = 6
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.RotSpeed = NumberRange.new(-90, 90)
	particleEmitter.Enabled = false
	particleEmitter.Parent = part
	particleEmitter:Emit(14)
	Debris:AddItem(part, 1)

	local tweenInfo = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _ = 1, 10 do
		local part2 = Instance.new("Part")
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Material = Enum.Material.SmoothPlastic
		part2.Color = colors[math.random(1, #colors)]
		part2.Size = Vector3.new(0.08, 0.7, 0.25)
		part2.CFrame = CFrame.new(position) * CFrame.Angles(math.random() * math.pi * 2, math.random() * math.pi * 2, 0)
		part2.Parent = workspace.Ignore

		local angle = math.random() * math.pi * 2
		local v = 3.5 * (0.5 + math.random() * 0.5)

		local position2 = position + Vector3.new(
			math.cos(angle) * v,
			1.5 * (math.random() - 0.5),
			math.sin(angle) * v
		)

		local cframe = CFrame.Angles(
			math.random() * math.pi * 2,
			math.random() * math.pi * 2,
			math.random() * math.pi * 2
		)
		TweenService:Create(part2, tweenInfo, { CFrame = CFrame.new(position2) * cframe, Transparency = 1 }):Play()
		Debris:AddItem(part2, 1.1)
	end
end

return TurkeyMobClient