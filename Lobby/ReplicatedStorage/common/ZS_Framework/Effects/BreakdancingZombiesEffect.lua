local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local Bin = require(ReplicatedStorage.Packages.Bin)
local bin, fn = Bin()

local function toggleBreakdancingZombies()
	local breakdancingZombiesEnabled = GameState.Data.Variables.BreakdancingZombiesEnabled

	fn()

	if not breakdancingZombiesEnabled then
		GameState.LocalState.NPCRotation = CFrame.Angles(0, 0, 0)
		GameState.LocalState.RotationAxis = {
			X = 0,
			Y = 0,
			Z = 0,
		}
		return
	end

	bin(RunService.Heartbeat:Connect(function(dt)
		GameState.LocalState.RotationAxis.X += dt * 60
		GameState.LocalState.RotationAxis.Y += dt * 200
		GameState.LocalState.RotationAxis.Z += dt * 30

		if GameState.LocalState.RotationAxis.X > 360 then
			GameState.LocalState.RotationAxis.X -= 360
		end

		if GameState.LocalState.RotationAxis.Y > 360 then
			GameState.LocalState.RotationAxis.Y -= 360
		end

		if GameState.LocalState.RotationAxis.Z > 360 then
			GameState.LocalState.RotationAxis.Z -= 360
		end

		GameState.LocalState.NPCRotation = CFrame.Angles(
			math.rad(GameState.LocalState.RotationAxis.X),
			math.rad(GameState.LocalState.RotationAxis.Y),
			math.rad(GameState.LocalState.RotationAxis.Z)
		)
	end))
end

toggleBreakdancingZombies()
GameState.Signals.Variables.BreakdancingZombiesEnabled:Connect(toggleBreakdancingZombies)
return {}