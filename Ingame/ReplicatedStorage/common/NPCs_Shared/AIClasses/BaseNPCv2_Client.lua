local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local common = game.ReplicatedStorage.common

local resources = npcs_Shared:WaitForChild("Resources")
local redEvents = game.ReplicatedStorage.common.RedEvents

local DamageHelper_Util = require(npcs_Shared:WaitForChild("Utils"):WaitForChild("DamageHelper_Util"))
local Janitor = require(ReplicatedStorage.common:WaitForChild("Janitor"))

local Hitreg_Util = require(npcs_Shared.Utils.Hitreg_Util)
local Ragdoll_Util = require(npcs_Shared.Utils.Ragdoll_Util)
local Settings = require("@game/ReplicatedStorage/common/Settings")
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek
local DamageIndicator_Util = require(npcs_Shared.Utils.DamageIndicator_Util)
local Encoder_Util = require(npcs_Shared.Utils.Encoder_Util)
local Signal = require(common.Signal)
local StatusEffect_Util = require(npcs_Shared.Utils.StatusEffect_Util)
local StatusCore = require(common.StatusCore)
local RaycastUtil = game:GetService("RunService"):IsClient()
	and require("@game/ReplicatedStorage/common/ZS_Framework/Modules/Utils/RaycastUtil")

local WeaponController

local byBaseModel = {}
local valuesByKey = {}
local childrenByNamesByBaseModel = {}
local sounds = {}
local ParryEvent = require(redEvents.Framework.ParryEvent)

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local BaseNPCv2Client = {}
BaseNPCv2Client._ClassName = script.Name
BaseNPCv2Client.__index = BaseNPCv2Client

BaseNPCv2Client.FootstepSoundId = "rbxassetid://2897232972"
BaseNPCv2Client.MakeHealthBar = true
BaseNPCv2Client.StunBarIcon = "rbxassetid://75797385943935"
BaseNPCv2Client.StunBarMaxDistance = 40
BaseNPCv2Client.StunBarMinDuration = 0.4
BaseNPCv2Client.StunFlinchFade = 0.1
BaseNPCv2Client.StunPauseFraction = 0.58
BaseNPCv2Client.DetailFolderName = "Details"
BaseNPCv2Client.AttackPrepareSound = npcs_Shared.Resources.SFX.prepare:Clone()
BaseNPCv2Client.AttackSound = npcs_Shared.Resources.SFX.miss:Clone()
BaseNPCv2Client.CanParry = true
BaseNPCv2Client.CanBlock = true
BaseNPCv2Client.CanBeStunned = true
BaseNPCv2Client.AttackWindup = 0.67

local function unpackData(p: number): (number, number)
	local bits = bit32.extract(p, 8, 8)
	local bits2 = bit32.extract(p, 0, 8)
	return bits - 128, bits2 - 128
end

function BaseNPCv2Client.new(initData)
	local self = {}

	self.AnimationInfo = {
		Crawl = { Id = "rbxassetid://134221028851811", Priority = Enum.AnimationPriority.Action4 },
		Walk = { Id = "rbxassetid://1456410875", Priority = Enum.AnimationPriority.Idle },
		Idle = { Id = "rbxassetid://1456411981", Priority = Enum.AnimationPriority.Core },
		Death = { Id = "rbxassetid://1631844886", Priority = Enum.AnimationPriority.Action },

		Stunned = { Id = "rbxassetid://4794760171", Priority = Enum.AnimationPriority.Movement },
		Attack = { Id = "rbxassetid://9205494146", Priority = Enum.AnimationPriority.Action },
		Climbing = { Id = "rbxassetid://3539184749", Priority = Enum.AnimationPriority.Action2 },
	}

	local maxHP = buffer.readi32(initData[2], 0)
	local hp = buffer.readi32(initData[2], 4)

	self.MaxHP = maxHP
	self.HP = hp
	self.ServerHP = self.HP

	local walkSpeed = buffer.readi16(initData[3], 0)

	self.InitData = initData
	self.WalkSpeed = walkSpeed
	self.RequireHumanoid = initData[4]
	self.pastPositions = {}
	self._Janitor = Janitor.new()

	self.Died = Signal.new()
	self.Destroyed = Signal.new()
	self.HealthChanged = Signal.new()
	self.MovementStateChanged = Signal.new()
	self.StatusUpdated = Signal.new()

	self.Particles = {}
	self.Neons = {}

	self.HealthChanged:Connect(function()
		if self.HealthBar then
			local size = self.HealthBar.HealthContainer.Bar.Size
			self.HealthBar.Enabled = self.HP > 0
				and (if self.AlwaysShowHealthBar then not self.IsDead else self.HP ~= self.MaxHP)
			self.HealthBar.HealthContainer.Bar:TweenSize(
				UDim2.fromScale(self.HP / self.MaxHP, size.Y.Scale),
				"Out",
				"Sine",
				0.1,
				true
			)
		end
	end)

	self.LastClimbPos = nil
	self.ClimbingSpeed = 0

	self.MovementStateChanged:Connect(function(kind, flag)
		if kind == "Climbing" then
			if flag then
				self.LastClimbPos = self.HRP.Position
				self:PlayAnimation("Climbing", 0.1, 1, 1)
			else
				self.LastClimbPos = nil
				self:StopAnimation("Climbing")
			end
		end
	end)

	self.HitSFX = npcs_Shared.Resources.SFX.hitplayer:Clone()

	setmetatable(self, BaseNPCv2Client)
	return self
end

function BaseNPCv2Client:Spawn(cframe: CFrame)
	if not self._Initialized then
		self:Init()
	end

	self.ArmorHPs = DamageHelper_Util:GetArmorHPList(self.BaseModel)
	if not self.MirroredModelAttributes then
		self.HP = self.MaxHP
		self.ServerHP = self.MaxHP
	end

	self.Model.PrimaryPart.CFrame = cframe
	self.Model.Parent = workspace.Zombies

	self.Spawned = true

	self.MovementState = { Climbing = false }

	if not self.AnimationTracks then
		self.AnimationTracks = {}

		local humanoid = self.Humanoid or self.AnimationController

		if not humanoid:FindFirstChild("Animator") then
			Instance.new("Animator").Parent = humanoid
		end

		for k, animationInfo in pairs(self.AnimationInfo) do
			local animation = Instance.new("Animation")

			if typeof(animationInfo.Id) == "string" then
				animation.AnimationId = animationInfo.Id
				self.AnimationTracks[k] = humanoid.Animator:LoadAnimation(animation)
				self.AnimationTracks[k].Priority = animationInfo.Priority
			elseif typeof(animationInfo.Id) == "table" then
				self.AnimationTracks[k] = {}
				for _, animationId in animationInfo.Id do
					local animation2 = Instance.new("Animation")
					animation2.AnimationId = animationId
					local track = humanoid.Animator:LoadAnimation(animation2)
					track.Priority = animationInfo.Priority
					table.insert(self.AnimationTracks[k], track)
				end
			end
		end
	end

	if self.AnimationTracks.Idle and self.AlwaysIdle then
		self.AnimationTracks.Idle:Play()
	end

	self:ClientActivate()
end

function BaseNPCv2Client:GenerateModel()
	if not self.BaseModel:GetAttribute("Setup") then
		repeat
			task.wait()
		until self.BaseModel:GetAttribute("Setup")
	end

	if self.Model then
		self.Model:Destroy()
	end
	if childrenByNamesByBaseModel[self.BaseModel] then
		local details = childrenByNamesByBaseModel[self.BaseModel][self.DetailFolderName]
		details.Name = "Details"
		details.Parent = self.BaseModel
		self.Model = self.BaseModel:Clone()
		details.Parent = nil
	else
		self.Model = self.BaseModel:Clone()
	end

	local v = { High = {}, Medium = {} }
	for _, descendant in self.Model:GetDescendants() do
		if descendant.Name == "LOD_HIGH" or descendant.Name == "HIGH" then
			if peek(Settings.Graphics.ZombieQuality) <= 3 then
				descendant:Destroy()
			else
				table.insert(v.High, descendant)
			end
		elseif descendant.Name == "LOD_MEDIUM" or descendant.Name == "MEDIUM" then
			if peek(Settings.Graphics.ZombieQuality) <= 2 then
				descendant:Destroy()
			else
				table.insert(v.Medium, descendant)
			end
		end
	end
	valuesByKey[self] = v

	if self.Model:FindFirstChild("Left Leg") then
		self.Height = self.Model["Left Leg"].Size.Y + self.Model.HumanoidRootPart.Size.Y / 2
	else
		self.Height = self.Model:GetExtentsSize().Y
	end

	if self.MakeHealthBar then
		if self.HealthBar then
			self.HealthBar:Destroy()
		end
		local healthBarClone = resources.Misc.HealthBar:Clone()
		healthBarClone.NameLabel.Text = self.HealthBarName or self.Name or self.Model.Name
		if self.AlwaysShowHealthBar then
			healthBarClone.Enabled = self.HP > 0 and not self.IsDead
		else
			healthBarClone.Enabled = self.HP ~= self.MaxHP
		end
		healthBarClone.StudsOffset += Vector3.new(0, 0.5, 0)
		healthBarClone.Parent = self.Model:FindFirstChild("Head", true)
		self.HealthBar = healthBarClone

		local status = healthBarClone:WaitForChild("Status")

		local uiGridLayout = status:FindFirstChildOfClass("UIGridLayout")
		if uiGridLayout then
			uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		end

		self.StatusUpdated:Connect(function(kind, p)
			if kind == "Apply" and p then
				local child = status:FindFirstChild(p.Name)
				if child then
					child:Destroy()
				end
				local iconLabel = StatusEffect_Util.GetIconLabel(p)
				iconLabel.Parent = status
			end
		end)
	end

	self.Joints = {}
	for _, motor6D in self.Model:GetDescendants() do
		if motor6D:IsA("Motor6D") then
			table.insert(self.Joints, { motor6D, motor6D.C1 })
		end
	end

	local humanoid = self.Model:FindFirstChildOfClass("Humanoid")

	if self.RequireHumanoid and humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
		self.Humanoid = humanoid
	else
		if humanoid then
			humanoid:Destroy()
		end
		self.AnimationController = Instance.new("AnimationController")
		local animator = Instance.new("Animator")
		animator.Parent = self.AnimationController
		self.AnimationController.Parent = self.Model
	end

	self.HRP = self.Model.PrimaryPart or self.Model:FindFirstChild("HumanoidRootPart")
	if not self.HRP then
		self.HRP = self.Model:FindFirstChildOfClass("BasePart")
		if self.HRP then
			warn(self._ClassName .. " is using a random part as a HRP!")
		else
			warn(self._ClassName .. " could not find a HRP to use!")
		end
	end

	self.HRP.Anchored = true
	self.HRP.CollisionGroup = "NPCCollision"
	self.HRP.CanQuery = true

	if self.FootstepSoundId then
		local sound = Instance.new("Sound")
		sound.SoundId = self.FootstepSoundId
		sound.Volume = 0.2
		sound.Looped = true
		sound.Parent = self.HRP
		self.FootstepSFX = sound
	end

	self.HitSFX.Parent = self.HRP

	for attributeName, mirroredModelAttribute in self.MirroredModelAttributes or {} do
		self.Model:SetAttribute(attributeName, mirroredModelAttribute)
	end
	self.UIDTable = DamageHelper_Util:GenUIDTable(self.Model)

	for _, descendant in self.Model:GetDescendants() do
		if descendant:IsA("ParticleEmitter") then
			table.insert(self.Particles, descendant)
		elseif descendant:IsA("BasePart") and descendant.Material == Enum.Material.Neon then
			table.insert(self.Neons, descendant)
		end
	end
end

function BaseNPCv2Client:Init()
	if self._Initialized then
		return
	end
	assert(self.BaseModel ~= nil, "NPC has no BaseModel")

	if not byBaseModel[self.BaseModel] then
		byBaseModel[self.BaseModel] = "SettingUp"

		if not self.BaseModel:GetAttribute("Setup") then
			repeat
				self.BaseModel:GetAttributeChangedSignal("Setup"):Wait()
			until self.BaseModel:GetAttribute("Setup")
		end

		local detailFolders = self.BaseModel:FindFirstChild("DetailFolders")
		if detailFolders then
			local childrenByName = {}
			for _, child in detailFolders:GetChildren() do
				childrenByName[child.Name] = child
				child.Parent = nil
			end
			childrenByNamesByBaseModel[self.BaseModel] = childrenByName
			detailFolders:Destroy()
		end

		byBaseModel[self.BaseModel] = "Finished"
	elseif byBaseModel[self.BaseModel] == "SettingUp" then
		repeat
			task.wait()
		until byBaseModel[self.BaseModel] ~= "SettingUp"
	end

	self:GenerateModel()

	local containerFor = StatusCore.containerFor(self)
	if containerFor then
		self.CurrentEffects = containerFor:GetEffectMap()
		containerFor.Changed:Connect(function(p, _, p2)
			self.StatusUpdated:Fire(p, p2)
		end)
	end

	self._Initialized = true

	if self.InitData[1] then
		self:Spawn(self.InitData[1])
	end
end

function BaseNPCv2Client:UpdateWalkSpeed(p: number, flag: boolean)
	self.WalkSpeed = p * (flag and 1 or GameState.Data.Variables.ZombieSpeed)
end

function BaseNPCv2Client:ClientActivate()
	if self.NPCThread then
		self:Deactivate()
	end
	local npcThread = {}
	self.NPCThread = npcThread
	npcThread.Break = false
end

function BaseNPCv2Client:FastThink(_: number)
	if self.IsDead then
		self.AnimationTracks.Walk:Stop()
		self.FootstepSFX:Pause()
		return
	end
	if (self.Speed or 0) > 0.1 then
		local speed = self.Speed or 0
		if self.AnimationTracks.Walk.IsPlaying == false then
			self.AnimationTracks.Walk:Play(0.1, 1, speed / self.WalkSpeed)
			self.FootstepSFX.PlaybackSpeed = 1 * (1 + speed / self.WalkSpeed)
			if self.FootstepSFX.Paused then
				self.FootstepSFX:Resume()
			else
				self.FootstepSFX:Play()
			end
		else
			self.AnimationTracks.Walk:AdjustSpeed(speed / self.WalkSpeed)
		end
		if not self.AlwaysIdle then
			self.AnimationTracks.Idle:Stop()
		end
	else
		self.FootstepSFX:Pause()
		self.AnimationTracks.Walk:Stop()

		self.AnimationTracks.Idle:Play()
	end

	if self.MovementState.Climbing then
		self.ClimbingSpeed = (self.HRP.Position - self.LastClimbPos).Magnitude
		self.AnimationTracks.Climbing:AdjustSpeed(self.ClimbingSpeed * 10)
		self.LastClimbPos = self.HRP.Position
	end
end

function BaseNPCv2Client:Deactivate()
	if self.NPCThread then
		self.NPCThread.Break = true
	end
end

function BaseNPCv2Client:Despawn()
	local count = 0
	while not self.Model and count < 5 do
		task.wait(2)
		count += 1
	end

	self:Deactivate()
	self.Model.Parent = nil
	self.Spawned = false
end

function BaseNPCv2Client:Destroy()
	if self._Destroyed then
		return
	end
	self._Destroyed = true
	StatusCore.destroyContainer(self)
	self:Despawn()
	self.Model:Destroy()
	self.Destroyed:Fire()
	local janitor = self._Janitor
	if janitor then
		janitor:Destroy()
		self._Janitor = nil
	end
	if valuesByKey[self] then
		table.clear(valuesByKey[self])
		valuesByKey[self] = nil
	end

	self.HealthChanged:DisconnectAll()
	self.MovementStateChanged:DisconnectAll()
	self.StatusUpdated:DisconnectAll()
end

BaseNPCv2Client.ApplyEffect = StatusEffect_Util.ApplyEffect
BaseNPCv2Client.RemoveEffect = StatusEffect_Util.RemoveEffect

function BaseNPCv2Client:ChangeMovementState(key: string, p)
	if not self.MovementState then
		return
	end

	self.MovementState[key] = p
	self.MovementStateChanged:Fire(key, p)
end

function BaseNPCv2Client:SyncHealthBounds(p: number, maxHP: number, items)
	self.HP = p
	self.ServerHP = p
	self.MaxHP = maxHP
	if items then
		self.MirroredModelAttributes = self.MirroredModelAttributes or {}
		for attributeName, item in items do
			local mirroredModelAttribute = if item ~= false then item else nil
			self.MirroredModelAttributes[attributeName] = mirroredModelAttribute
			self.Model:SetAttribute(attributeName, mirroredModelAttribute)
		end
	end
	self.HealthChanged:Fire(p)
end

function BaseNPCv2Client:ChangeHealth(p: number, flag: boolean?)
	local hp = self.HP

	if flag then
		self.HP = math.min(self.HP + p, self.MaxHP)
	else
		self.ServerHP = math.min(self.ServerHP + p, self.MaxHP)
		self.HP = self.ServerHP
	end
	if self.HP ~= hp then
		self.HealthChanged:Fire(self.HP)
	end
end

function BaseNPCv2Client:SetHealth(maxHP: number)
	self.MaxHP = maxHP
	self.HP = self.MaxHP
	self.ServerHP = self.MaxHP
	self.HealthChanged:Fire(self.HP)
end

function BaseNPCv2Client:ClientChangeHealth(p: number)
	self:ChangeHealth(p, true)
end

function BaseNPCv2Client:ClientShot(p)
	local _hp = self.HP
	local hitreg_Util = Hitreg_Util(self, p)
	if hitreg_Util and self.HP <= 0 then
		if p.weapon.Config.OnKill then
			task.spawn(p.weapon.Config.OnKill, p.weapon, Players.LocalPlayer, p)
		end

		self:ClientKill()
		if hitreg_Util.HitHeadshot then
			self:HeadshotEffect(true)
			local headshotClone = resources.SFX.headshot:Clone()
			headshotClone.Parent = self.HRP
			headshotClone:Play()
		end
	end

	return hitreg_Util
end

function BaseNPCv2Client:HeadshotEffect(flag: boolean)
	local head = self.Model:FindFirstChild("Head") or self.Model:FindFirstChild("UpperHead")
	if not head then
		return
	end

	if flag then
		local details = self.Model:FindFirstChild("Details")
		local child
		if details then
			local lod = details:FindFirstChild("LOD")
			if lod then
				child = lod:FindFirstChild(head.Name)
			end
		end
		self.BeforeHeadshotInfo = {
			HeadLOD = child,
			HeadTransparency = head.Transparency,
		}

		head.Transparency = 1

		if child then
			self.BackupHeadLOD = child
			child.Parent = nil
		end
	elseif self.BeforeHeadshotInfo then
		head.Transparency = self.BeforeHeadshotInfo.HeadTransparency
		if self.BeforeHeadshotInfo.HeadLOD then
			local details = self.Model:FindFirstChild("Details")
			if details then
				local lod = details:FindFirstChild("LOD")
				if lod then
					self.BeforeHeadshotInfo.HeadLOD.Parent = lod
				end
			end
		end
	end
end

function BaseNPCv2Client:FleshShot(lastShotData, damage: number?)
	lastShotData.Damage = damage or 0
	self.LastShotData = lastShotData

	local normal = lastShotData.raycastResult.Normal
	local instance = lastShotData.raycastResult.Instance

	local position = lastShotData.raycastResult.Position

	lastShotData.PredictionId = DamageIndicator_Util.Predict(instance, damage or 0)
	self:Flinch(
		position,
		lastShotData.startPos,
		lastShotData.weapon.Config.Damage / self.MaxHP,
		instance,
		normal,
		normal
	)
end

function BaseNPCv2Client:ArmorBroken(p)
	self.Model.Details.Armor[p.Name]:Destroy()
end

local byName = {
	Head = 1,
	UpperTorso = 0.9,
	LowerTorso = 0.6,
	LeftArm = 0.7,
	RightArm = 0.7,
	LeftLeg = 0.3,
	RightLeg = 0.3,
}

function BaseNPCv2Client:Flinch(
	position: Vector3?,
	startPos: Vector3,
	p: number,
	instance,
	position2: Vector3?,
	normal: Vector3?
)
	if not peek(Settings.Graphics.Flinching) or self.NoFlinch then
		return
	end
	if not position and position2 then
		if not instance or not instance.Parent then
			return
		end
		position = instance.CFrame:ToWorldSpace(CFrame.new(position2)).Position
	end

	p *= 2.5

	local v = normal and -normal.Unit or (position - startPos).Unit

	for _, joint in self.Joints do
		local joint2 = joint[1]
		local c1 = joint[2]

		if not joint2 or not joint2.Part1 then
			continue
		end

		local name = joint2.Part1.Name
		local v2 = byName[name] or 0.5

		local offset = joint2.Part1.Position - position
		local magnitude = offset.Magnitude
		local remaining = math.clamp(1 - magnitude / 5, 0, 1)

		local cross = offset:Cross(v)
		local unit = cross.Unit
		local product = p * v2 * remaining

		if unit.Magnitude ~= unit.Magnitude then
			unit = Vector3.zero
		end

		local cframe = CFrame.Angles(
			unit.X * product,
			unit.Y * product,
			unit.Z * product
		)

		joint2.C1 *= cframe

		local tween = TweenService:Create(
			joint2,
			TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ C1 = c1 }
		)
		tween:Play()
	end
end

function BaseNPCv2Client:Ragdoll()
	self.HRP.CanQuery = false

	if not self.Ragdolling and peek(Settings.Graphics.Ragdolls) then
		self.Ragdolling = true
		self.HRP.Anchored = false
		if self.Humanoid then
			self.Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		end
		Ragdoll_Util.Ragdoll(self.Model)

		for _, particle in self.Particles do
			particle.Enabled = false
		end

		for _, neon in self.Neons do
			neon.Material = Enum.Material.SmoothPlastic
		end

		if peek(Settings.Sound.RagdollSounds) then
			local connections = {}

			for _, part in pairs(self.Model:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.CanTouch = true
					local magnitude = 0
					table.insert(
						connections,
						part.Touched:Connect(function(otherPart)
							if not otherPart:IsDescendantOf(workspace.Ignore) then
								magnitude = part.Velocity.magnitude
							end
						end)
					)

					table.insert(
						connections,
						part.TouchEnded:Connect(function(otherPart)
							if not otherPart:IsDescendantOf(workspace.Ignore) then
								local difference = part.Velocity.magnitude - magnitude
								if difference > 1.5 and difference < 4.5 then
									local clone = resources.SFX.ragdoll_impact["Impact" .. math.random(1, 6)]:Clone()
									clone.Parent = part
									clone.Volume = 7
									clone:Play()
									game.Debris:AddItem(clone, 3)
								end
							end
						end)
					)
				end
			end

			task.delay(2, function()
				for _, connection in connections do
					connection:Disconnect()
				end
				table.clear(connections)
			end)
		end
	elseif not self.Ragdolling and self.AnimationTracks.Death and not self.AnimationTracks.Death.IsPlaying then
		self.AnimationTracks.Death:Play()
	end
end

function BaseNPCv2Client:UnRagdoll()
	self.HRP.CanQuery = true

	if self.Ragdolling then
		for _, particle in self.Particles do
			particle.Enabled = true
		end

		for _, neon in self.Neons do
			neon.Material = Enum.Material.Neon
		end

		self.Ragdolling = false
		self.HRP.Anchored = true
		if self.Humanoid then
			self.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		Ragdoll_Util.UnRagdoll(self.Model)
	end
end

function BaseNPCv2Client:_ReviveFromClientKill()
	local death = self.AnimationTracks and self.AnimationTracks.Death
	if death then
		death:Stop()
	end
	self:UnRagdoll()

	if self.PreKillCFrame and self.HRP then
		self.HRP.CFrame = self.PreKillCFrame
	end
	self.PreKillCFrame = nil
end

function BaseNPCv2Client:ClientKill()
	self.Model.Parent = workspace.Ignore
	if not self.Ragdolling then
		self.PreKillCFrame = self.HRP.CFrame
	end
	self:Ragdoll()
	local now = os.clock()
	self.ClientKillTimestamp = now
	task.defer(function()
		task.wait(1)
		if self.ClientKillTimestamp ~= now then
			return
		end
		task.wait(game.Players.LocalPlayer:GetNetworkPing() * 2 + 0.5)
		if self.ClientKillTimestamp == now and not self.ServerDead then
			self:HeadshotEffect(false)
			self:_ReviveFromClientKill()
			self.Model.Parent = workspace.Zombies
		end
	end)
end

function BaseNPCv2Client:Kill()
	if self.IsDead then
		return
	end
	self.IsDead = true
	self.ServerDead = true
	self.MoveTo = nil
	self.Died:Fire()
	task.defer(function()
		self:Deactivate()
		if not self.dontRagdoll then
			self:Ragdoll()
		end
		if self.LastShotData then
			local damage = self.LastShotData.Damage or 0
			local maxHP = self.MaxHP

			local instance = self.LastShotData.raycastResult.Instance

			local direction = (instance.Position - self.LastShotData.startPos).Unit
			instance.Velocity = direction * (damage / maxHP) * 250
		end

		if self._Destroyed then
			return
		end
		self.Model.Parent = workspace.Ignore

		if self.Ragdolling then
			task.wait(peek(Settings.Graphics.RagdollTimer))
		end

		self:FadeCharacter()
		task.wait(0.75)
		self:Destroy()
	end)
end

function BaseNPCv2Client:Crawl()
	self:PlayAnimation("Crawl", 0.2)
end

function BaseNPCv2Client:Uncrawl()
	self:StopAnimation("Crawl")
end

function BaseNPCv2Client:FadeCharacter()
	task.defer(function()
		for _, descendant in self.Model:GetDescendants() do
			if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
				TweenService:Create(
					descendant,
					TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Transparency = 1 }
				):Play()
			elseif descendant:IsA("Frame") or descendant:IsA("TextLabel") then
				if descendant:IsA("TextLabel") then
					TweenService:Create(
						descendant,
						TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ TextTransparency = 1, TextStrokeTransparency = 1 }
					):Play()
				end
				TweenService:Create(
					descendant,
					TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 1 }
				):Play()
			end
		end
	end)
end

function BaseNPCv2Client:MakeCharSound(soundId: string, volume: number?, key: string?, looped: boolean?)
	volume = volume or 0.5

	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume
	sound.Looped = looped
	sound.Parent = self.HRP

	if key then
		if sounds[key] then
			sounds[key]:Stop()
		end
		sounds[key] = sound
	end

	sound.Stopped:Connect(function()
		sound:Destroy()
		if sounds[key] == sound then
			sounds[key] = nil
		end
	end)

	sound:Play()

	if sound.TimeLength == 0 then
		sound:GetPropertyChangedSignal("TimeLength"):Wait()
	end
	task.delay(sound.TimeLength, function()
		sound:Destroy()
	end)
end

function BaseNPCv2Client:StopCharSound(key: string)
	assert(key ~= nil, "Must pass sound name")
	if sounds[key] then
		sounds[key]:Stop()
	end
end

function BaseNPCv2Client:PlayAnimation(key: string, p: number?, p2: number?, p3: number?)
	if self.AnimationTracks and self.AnimationTracks[key] then
		self.AnimationTracks[key]:Play(p, p2, p3)
	end
end

function BaseNPCv2Client:StopAnimation(key: string)
	if self.AnimationTracks and self.AnimationTracks[key] then
		self.AnimationTracks[key]:Stop()
	end
end

function BaseNPCv2Client:SetAnimationSpeed(key: string, speed: number)
	local animationTrack = self.AnimationTracks and self.AnimationTracks[key]
	if typeof(animationTrack) ~= "Instance" then
		return
	end
	local animationHolds = self._AnimationHolds
	if animationHolds and animationHolds[key] then
		animationHolds[key]:Disconnect()
		animationHolds[key] = nil
	end
	animationTrack:AdjustSpeed(speed)
end

function BaseNPCv2Client:HoldAnimationAt(key: string, p: string)
	local animationTrack = self.AnimationTracks and self.AnimationTracks[key]
	if typeof(animationTrack) ~= "Instance" then
		return
	end
	self._AnimationHolds = self._AnimationHolds or {}
	local animationHolds = self._AnimationHolds
	if animationHolds[key] then
		animationHolds[key]:Disconnect()
	end
	local keyframeReachedConnection
	keyframeReachedConnection = animationTrack.KeyframeReached:Connect(function(keyframeName: string)
		if keyframeName ~= p then
			return
		end
		keyframeReachedConnection:Disconnect()
		animationHolds[key] = nil
		animationTrack:AdjustSpeed(0)
	end)
	animationHolds[key] = keyframeReachedConnection
	animationTrack.Stopped:Once(function()
		if animationHolds[key] == keyframeReachedConnection then
			keyframeReachedConnection:Disconnect()
			animationHolds[key] = nil
		end
	end)
end

function BaseNPCv2Client:ClientThink(_: number) end

function BaseNPCv2Client:ServerUpdate(origin: Vector3)
	if self._Destroyed or self.IsDead or not self.HRP then
		return
	end

	local sum

	if self.GroundPositionCorrectionDisabled then
		sum = self.HRP.CFrame.Rotation + origin
	else
		local raycastResult = workspace:Raycast(
			origin,
			Vector3.new(0, -self.Height * 1.5, 0),
			RaycastUtil:GetAltRaycastParams()
		)
		if raycastResult then
			sum = self.HRP.CFrame.Rotation + raycastResult.Position + Vector3.new(0, self.Height, 0)
		else
			sum = self.HRP.CFrame.Rotation + origin
		end
	end

	self.MoveTo = sum.p

	if not self.Spawned or not self.HRP.Parent then
		if not self.HRP.Parent then
			self:GenerateModel()
		end
		self:Spawn(sum)
	end

	if self.Spawned then
		local pastPositions = self.pastPositions

		table.insert(pastPositions, sum.p)

		if #pastPositions > 2 then
			table.remove(pastPositions, 1)
		end

		if #pastPositions == 2 then
			local difference = sum.p - Vector3.new(0, sum.p.Y, 0)
			local v = (difference - (pastPositions[1] - Vector3.new(0, pastPositions[1].Y, 0))) / 0.1

			self.Speed = v.Magnitude
			self.LastSpeedCheck = os.clock() + 0.25

			local difference2 = self.HRP.Position - Vector3.new(0, self.HRP.Position.Y, 0)

			local difference3 = difference - difference2
			local unit = difference3.Unit

			if
				not self.RotateTowards
				and not self.AlignDirection
				and self.Speed > 1
				and difference3.Magnitude > 0.01
			then
				self.Rotation = CFrame.new(self.HRP.Position, self.HRP.Position + unit * 5)
					- CFrame.new(self.HRP.Position, self.HRP.Position + unit * 5).Position
			end
		end
	end
end

function BaseNPCv2Client:Rollback(hp: number)
	print("BaseNPC:Rollback called for " .. hp .. " SERVER HP " .. self.HP .. " CLIENT HP ")

	self.HP = hp
	self.IsDead = false
	self.Model.Parent = workspace.Zombies
	self:_ReviveFromClientKill()

	self.HealthChanged:Fire(self.HP)
	self:HeadshotEffect(false)
end

function BaseNPCv2Client:ReconcileDamage(p: number, key: string?, p2: number?)
	if p2 then
		DamageIndicator_Util.Confirm(p2, p)
		return
	end
	local v = key and self.UIDTable and self.UIDTable[key]
	if v then
		DamageIndicator_Util.Display(v, p)
	end
end

function BaseNPCv2Client:ServerShot() end

function BaseNPCv2Client:AttackHit()
	if self.HitSFX and not self.HitSFX.IsPlaying then
		self.HitSFX:Play()
	end
end

function BaseNPCv2Client:Stun(value, kind: string?)
	local isParry = kind == "Parry" or value == true

	if typeof(value) ~= "number" then value = self.ParriedTime or 3 end

	self.StunEndsAt = workspace:GetServerTimeNow() + value
	self:_showStunBar(value)

	if typeof(self.AnimationTracks.Attack) == "table" then
		for _, v in self.AnimationTracks.Attack do
			v:Stop()
		end
	else
		self:StopAnimation("Attack")
	end
	self:_playStunAnimation(value)
	if isParry then
		local parryClone = npcs_Shared.Resources.SFX.parry:Clone()
		parryClone.Parent = self.HRP
		parryClone:Play()
		game.Debris:AddItem(parryClone, 2)
	end
end

function BaseNPCv2Client:SyncStunEnd(stunEndsAt: number)
	self.StunEndsAt = stunEndsAt
	self:_showStunBar(stunEndsAt - workspace:GetServerTimeNow())
end

function BaseNPCv2Client:_playStunAnimation(duration: number)
	local stunned = self.AnimationTracks.Stunned
	if not stunned then
		return
	end
	self._stunAnimToken = (self._stunAnimToken or 0) + 1
	local stunAnimToken = self._stunAnimToken

	stunned:Play()
	stunned:AdjustSpeed(1)
	local length = stunned.Length
	if length <= 0 or duration <= 0 then
		return
	end

	if length > duration then
		task.delay(duration, function()
			if self._stunAnimToken == stunAnimToken and stunned.IsPlaying then
				stunned:Stop(self.StunFlinchFade)
			end
		end)
		return
	end

	local timePosition = length * self.StunPauseFraction
	local duration2 = duration - length
	if duration2 <= 0 then
		return
	end

	task.delay(timePosition, function()
		if self._stunAnimToken ~= stunAnimToken or not stunned.IsPlaying then
			return
		end
		stunned.TimePosition = timePosition
		stunned:AdjustSpeed(0)
		task.delay(duration2, function()
			if self._stunAnimToken ~= stunAnimToken or not stunned.IsPlaying then
				return
			end
			if self.IsDead then
				stunned:Stop()
			else
				stunned:AdjustSpeed(1)
			end
		end)
	end)
end

function BaseNPCv2Client:_getStunBar()
	if self.StunBar and self.StunBar.Parent then
		return self.StunBar
	end
	local model = self.Model

	local torso = model
		and (
			model:FindFirstChild("Torso")
			or model:FindFirstChild("UpperTorso")
			or self.HRP
			or model:FindFirstChild("HumanoidRootPart")
			or model.PrimaryPart
		)

	if not torso then
		return nil
	end

	local stunBar = Instance.new("BillboardGui")
	stunBar.Name = "StunBar"
	stunBar.Size = UDim2.fromScale(3, 0.4)
	stunBar.AlwaysOnTop = true
	stunBar.MaxDistance = self.StunBarMaxDistance
	stunBar.LightInfluence = 0
	stunBar.Enabled = false

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.fromScale(1, 1)
	icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
	icon.BackgroundTransparency = 1
	icon.Image = self.StunBarIcon
	icon.Parent = stunBar

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.fromScale(0.17, 0.25)
	track.Size = UDim2.fromScale(0.83, 0.5)
	track.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	track.BackgroundTransparency = 0.5
	track.BorderSizePixel = 0
	Instance.new("UICorner").Parent = track
	track.Parent = stunBar

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(255, 210, 60)
	fill.BackgroundTransparency = 0.25
	fill.BorderSizePixel = 0
	Instance.new("UICorner").Parent = fill
	fill.Parent = track

	stunBar.Parent = torso
	self.StunBar = stunBar

	self.Died:Connect(function()
		if self._stunBarTween then
			self._stunBarTween:Cancel()
		end
		stunBar.Enabled = false
	end)

	return stunBar
end

function BaseNPCv2Client:_showStunBar(duration: number)
	if self.IsDead or duration < self.StunBarMinDuration then
		return
	end
	local stunBar = self:_getStunBar()
	if not stunBar then
		return
	end

	local fill = stunBar.Track.Fill
	if self._stunBarTween then
		self._stunBarTween:Cancel()
	end
	fill.Size = UDim2.fromScale(1, 1)
	stunBar.Enabled = true

	local tween = TweenService:Create(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.fromScale(0, 1),
	})
	self._stunBarTween = tween
	tween.Completed:Once(function(playbackState)
		if playbackState == Enum.PlaybackState.Completed and self._stunBarTween == tween then
			stunBar.Enabled = false
		end
	end)
	tween:Play()
end

function BaseNPCv2Client:Attack(_, data)
	if not self.Spawned then
		return
	end
	task.defer(function()
		local attack = self.AnimationInfo.Attack
		local product = (attack and attack.Speed or 1) * GameState.Data.Variables.ZombieAttackSpeed
		local animationTracksAttack = self.AnimationTracks.Attack
		local v
		if typeof(animationTracksAttack) == "table" then
			v = animationTracksAttack[math.random(#animationTracksAttack)]
		else
			v = animationTracksAttack
		end
		if v then
			v:Play(nil, nil, product)
		end

		local attackPrepareSoundClone = self.AttackPrepareSound:Clone()
		attackPrepareSoundClone.Parent = self.HRP
		attackPrepareSoundClone.PlaybackSpeed = GameState.Data.Variables.ZombieAttackSpeed
		attackPrepareSoundClone:Play()
		game.Debris:AddItem(attackPrepareSoundClone, 2)

		task.wait(self.AttackWindup / GameState.Data.Variables.ZombieAttackSpeed)

		local attackSoundClone = self.AttackSound:Clone()
		attackSoundClone.Parent = self.HRP
		attackSoundClone:Play()
		game.Debris:AddItem(attackSoundClone, 2)

		local character = game.Players.LocalPlayer.Character
		if not character then
			return
		end

		local distance = (character.HumanoidRootPart.Position - self.HRP.Position).Magnitude

		if distance <= (self.FeedbackRange or 8) then
			if not WeaponController then
				if RunService:IsClient() then
					WeaponController = require("@game/ReplicatedStorage/common/ZS_Framework/Modules/Controllers/WeaponController")
				else
					WeaponController = nil
				end
			end

			local canParry = self.CanParry
			local canBlock = self.CanBlock
			local flag = true
			if data then
				if data.Unparriable ~= nil then canParry = not data.Unparriable end
				if data.Unblockable ~= nil then canBlock = not data.Unblockable end
				if data.DontParryStun ~= nil then flag = not data.DontParryStun end
			end

			if canParry and WeaponController.Parrying then
				ParryEvent:FireServer(self.UID)
				if flag and self.CanBeStunned then
					self:Stun()
				end
				game.Debris:AddItem(attackSoundClone, 2)
				WeaponController:Parried()
			elseif canBlock and WeaponController.Blocking then
				WeaponController:Blocked()
			end
		end
	end)
end

if RunService:IsClient() then
	DamageIndicator_Util.Init()

	Settings.SettingsChanged:Connect(function()
		for _, value in valuesByKey do
			if peek(Settings.Graphics.ZombieQuality) <= 3 then
				for _, instance in value.High do
					instance:Destroy()
				end
			end
			if peek(Settings.Graphics.ZombieQuality) <= 2 then
				for _, instance in value.Medium do
					instance:Destroy()
				end
			end
		end

		DamageIndicator_Util.Init()
	end)
end

return BaseNPCv2Client