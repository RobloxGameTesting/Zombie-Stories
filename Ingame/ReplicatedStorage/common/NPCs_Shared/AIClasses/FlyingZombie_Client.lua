local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")

local BaseNPCv2_Client = require(npcs_Shared.AIClasses.BaseNPCv2_Client)

local FlyingZombieClient = {}
FlyingZombieClient._ClassName = script.Name
FlyingZombieClient.__index = FlyingZombieClient
setmetatable(FlyingZombieClient, BaseNPCv2_Client)

FlyingZombieClient.GroundPositionCorrectionDisabled = true
FlyingZombieClient.AlwaysIdle = true
FlyingZombieClient.GlowColor = Color3.fromRGB(255, 120, 40)

FlyingZombieClient.ThrustSound = {
	SoundId = "rbxassetid://82061425977808",
	Volume = 0.5,
	RollOffMode = Enum.RollOffMode.InverseTapered,
	RollOffMinDistance = 25,
	RollOffMaxDistance = 100,
	PlaybackSpeedMin = 0.92,
	PlaybackSpeedMax = 1.08,
	MaxPlaying = 5,
	UpdateInterval = 0.25,
	DistortionLevel = 0.15,
}

local stateSet = {}
local heartbeatConnection
local elapsed = 0

local function isFlying(flyer): boolean -- 1 equivalent call inferred from this helper
	local model = flyer.Model
	return not flyer.IsDead
		and not flyer._Destroyed
		and not flyer.Ragdolling
		and model ~= nil
		and model.Parent ~= nil
		and model.Parent ~= workspace:FindFirstChild("Ignore")
		and flyer.HRP ~= nil
end

local function updateThrust(dt: number)
	elapsed += dt
	local thrustSound = FlyingZombieClient.ThrustSound
	if elapsed < thrustSound.UpdateInterval then
		return
	end
	elapsed = 0

	local currentCamera = workspace.CurrentCamera
	local position = if currentCamera then currentCamera.CFrame.Position else Vector3.zero
	local list = {}
	for flyer in stateSet do
		local thrustSFX = flyer.ThrustSFX
		if thrustSFX and thrustSFX.Parent then
			if isFlying(flyer) then -- inferred equivalent call
				table.insert(list, { Flyer = flyer, Distance = (flyer.HRP.Position - position).Magnitude })
			elseif thrustSFX.Playing then
				thrustSFX.Playing = false
			end
		end
	end
	table.sort(list, function(a, b)
		return a.Distance < b.Distance
	end)
	for i, item in list do
		local thrustSFX = item.Flyer.ThrustSFX
		local playing = i <= thrustSound.MaxPlaying and item.Distance <= thrustSound.RollOffMaxDistance
		if thrustSFX.Playing ~= playing then
			thrustSFX.Playing = playing
		end
	end
end

local function removeThrust(p) -- 2 equivalent calls inferred from this helper
	stateSet[p] = nil
	local thrustSFX = p.ThrustSFX
	p.ThrustSFX = nil
	if thrustSFX then
		thrustSFX:Destroy()
	end
	if next(stateSet) == nil and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

local function addThrust(state, parent)
	local thrustSound = FlyingZombieClient.ThrustSound
	local thrustSFX = state.ThrustSFX
	if thrustSFX then
		thrustSFX:Destroy()
	end
	local thrusterLoop = Instance.new("Sound")
	thrusterLoop.Name = "ThrusterLoop"
	thrusterLoop.SoundId = thrustSound.SoundId
	thrusterLoop.Volume = thrustSound.Volume
	thrusterLoop.Looped = true
	thrusterLoop.RollOffMode = thrustSound.RollOffMode
	thrusterLoop.RollOffMinDistance = thrustSound.RollOffMinDistance
	thrusterLoop.RollOffMaxDistance = thrustSound.RollOffMaxDistance
	thrusterLoop.PlaybackSpeed = thrustSound.PlaybackSpeedMin
		+ math.random() * (thrustSound.PlaybackSpeedMax - thrustSound.PlaybackSpeedMin)
	thrusterLoop.TimePosition = math.random() * 20
	if thrustSound.DistortionLevel > 0 then
		local distortionSoundEffect = Instance.new("DistortionSoundEffect")
		distortionSoundEffect.Level = thrustSound.DistortionLevel
		distortionSoundEffect.Parent = thrusterLoop
	end
	thrusterLoop.Parent = parent
	state.ThrustSFX = thrusterLoop
	stateSet[state] = true
	if not heartbeatConnection then
		elapsed = math.huge
		heartbeatConnection = RunService.Heartbeat:Connect(updateThrust)
	end
end

function FlyingZombieClient.new(p)
	local baseNPCv2_Client = BaseNPCv2_Client.new(p)
	setmetatable(baseNPCv2_Client, FlyingZombieClient)
	return baseNPCv2_Client
end

function FlyingZombieClient:GenerateModel()
	BaseNPCv2_Client.GenerateModel(self)
	local hrp = self.HRP
	if not hrp then
		return
	end

	local flightGlow = Instance.new("PointLight")
	flightGlow.Name = "FlightGlow"
	flightGlow.Color = self.GlowColor
	flightGlow.Brightness = 1.5
	flightGlow.Range = 10
	flightGlow.Shadows = false
	flightGlow.Parent = hrp
	self.FlightGlow = flightGlow

	local thruster = Instance.new("Attachment")
	thruster.Name = "Thruster"
	thruster.Position = Vector3.new(0, -2.6, 0.3)
	thruster.Parent = hrp

	local thrusterPlume = Instance.new("ParticleEmitter")
	thrusterPlume.Name = "ThrusterPlume"
	thrusterPlume.Color = ColorSequence.new(self.GlowColor, Color3.fromRGB(255, 220, 120))
	thrusterPlume.LightEmission = 1
	thrusterPlume.Lifetime = NumberRange.new(0.15, 0.3)
	thrusterPlume.Rate = 30
	thrusterPlume.Speed = NumberRange.new(8, 12)
	thrusterPlume.SpreadAngle = Vector2.new(12, 12)
	thrusterPlume.EmissionDirection = Enum.NormalId.Bottom
	thrusterPlume.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(1, 0),
	})
	thrusterPlume.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	thrusterPlume.Parent = thruster

	table.insert(self.Particles, thrusterPlume)

	addThrust(self, thruster)
end

function FlyingZombieClient.Kill(p, ...)
	removeThrust(p) -- inferred equivalent call
	return BaseNPCv2_Client.Kill(p, ...)
end

function FlyingZombieClient.Destroy(p, ...)
	removeThrust(p) -- inferred equivalent call
	return BaseNPCv2_Client.Destroy(p, ...)
end

function FlyingZombieClient:FastThink(_: number)
	local animationTracks = self.AnimationTracks
	if not animationTracks then
		return
	end
	if self.FootstepSFX and self.FootstepSFX.Playing then
		self.FootstepSFX:Pause()
	end
	if animationTracks.Walk and animationTracks.Walk.IsPlaying then
		animationTracks.Walk:Stop()
	end
	if self.IsDead then
		if self.FlightGlow then
			self.FlightGlow.Enabled = false
		end
		return
	end
	if animationTracks.Idle and not animationTracks.Idle.IsPlaying then
		animationTracks.Idle:Play()
	end
end

function FlyingZombieClient:SetFlightTarget(player)
	local character = player and player.Character
	self.RotateTowards = character and character.PrimaryPart or nil
end

return FlyingZombieClient