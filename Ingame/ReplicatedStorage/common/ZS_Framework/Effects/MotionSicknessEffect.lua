local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local Bin = require(ReplicatedStorage.Packages.Bin)
local bin, fn = Bin()

function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function toggleMotionSickness()
	local motionSicknessEnabled = GameState.Data.Variables.MotionSicknessEnabled
	fn()

	if motionSicknessEnabled then
		local v = 0
		local v2 = 0
		local v3 = 0

		local v4 = 1
		local v5 = 0
		local v6 = 0

		local v7 = 0
		local v8 = 1
		local v9 = 0

		local v10 = 0
		local v11 = 0
		local v12 = 1

		local lerped = 0
		local lerped2 = 0
		local lerped3 = 0

		local lerped4 = 1
		local lerped5 = 0
		local lerped6 = 0

		local lerped7 = 0
		local lerped8 = 1
		local lerped9 = 0

		local lerped10 = 0
		local lerped11 = 0
		local lerped12 = 1

		local function updateFormula(): CFrame -- 1 equivalent call inferred from this helper
			return CFrame.new(
				lerped, lerped2, lerped3, lerped4, lerped5, lerped6, lerped7, lerped8, lerped9, lerped10, lerped11,
				lerped12
			)
		end

		local duration = 0

		local elapsed = 0
		local v13 = lerped
		local v14 = lerped2
		local v15 = lerped3
		local v16 = lerped4
		local v17 = lerped5
		local v18 = lerped6
		local v19 = lerped7
		local v20 = lerped8
		local v21 = lerped9
		local v22 = lerped10
		local v23 = lerped11
		local v24 = lerped12

		bin(RunService.RenderStepped:Connect(function(dt)
			elapsed += dt
			if elapsed >= duration then
				elapsed = 0

				v13, v14, v15 = lerped, lerped2, lerped3
				v16, v17, v18 = lerped4, lerped5, lerped6
				v19, v20, v21 = lerped7, lerped8, lerped9
				v22, v23, v24 = lerped10, lerped11, lerped12

				v = math.random(-25, 25) * 0.01
				v2 = math.random(-25, 25) * 0.01
				v3 = math.random(-25, 25) * 0.01

				v4 = 1 + math.random(-25, 0) * 0.01
				v5 = math.random(-50, 50) * 0.01
				v6 = 0

				v7 = math.random(-50, 50) * 0.01
				v8 = 1 + math.random(-25, 0) * 0.01
				v9 = 0

				v10 = math.random(-50, 50) * 0.01
				v11 = math.random(-50, 50) * 0.01
				v12 = 1 + math.random(-25, 0) * 0.01

				duration = math.random(25, 5000) / 1000
			end

			local progress = math.clamp(elapsed / duration, 0, 1)

			lerped = lerp(v13, v, progress)
			lerped2 = lerp(v14, v2, progress)
			lerped3 = lerp(v15, v3, progress)

			lerped4 = lerp(v16, v4, progress)
			lerped5 = lerp(v17, v5, progress)
			lerped6 = lerp(v18, v6, progress)

			lerped7 = lerp(v19, v7, progress)
			lerped8 = lerp(v20, v8, progress)
			lerped9 = lerp(v21, v9, progress)

			lerped10 = lerp(v22, v10, progress)
			lerped11 = lerp(v23, v11, progress)
			lerped12 = lerp(v24, v12, progress)
			local result = updateFormula() -- inferred equivalent call
			local currentCamera = workspace.CurrentCamera
			currentCamera.CFrame *= result
		end))
	end
end

toggleMotionSickness()
GameState.Signals.Variables.MotionSicknessEnabled:Connect(toggleMotionSickness)
return {}