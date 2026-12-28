local VehicleController = {}

local ContextActionService = game:GetService("ContextActionService")

local Players = game:GetService("Players")

local RunService = game:GetService("RunService")

local parentModule = require(script.Parent)

while not Players.LocalPlayer do
	task.wait()
end

local LocalPlayer = Players.LocalPlayer

local currentVehicleSeat

local z = 0

local x = 0

local seatedConnection

local renderSteppedConnection

local flag = false

local flag2 = false

local flag3 = false

local flag4 = false

local function onThrottleAccel(_, userInputState, _)
	parentModule:AddToPlayerMovement(Vector3.new(0, 0, -z))

	z = if userInputState == Enum.UserInputState.End or flag2 then 0 else -1

	parentModule:AddToPlayerMovement(Vector3.new(0, 0, z))

	flag = userInputState ~= Enum.UserInputState.End

	if userInputState == Enum.UserInputState.End and flag2 then
		z = 1

		parentModule:AddToPlayerMovement(Vector3.new(0, 0, z))
	end
end

local function onThrottleDeccel(_, userInputState, _)
	parentModule:AddToPlayerMovement(Vector3.new(0, 0, -z))

	z = if userInputState == Enum.UserInputState.End or flag then 0 else 1

	parentModule:AddToPlayerMovement(Vector3.new(0, 0, z))

	flag2 = userInputState ~= Enum.UserInputState.End

	if userInputState == Enum.UserInputState.End and flag then
		z = -1

		parentModule:AddToPlayerMovement(Vector3.new(0, 0, z))
	end
end

local function onSteerRight(_, userInputState, _)
	parentModule:AddToPlayerMovement(Vector3.new(-x, 0, 0))

	x = if userInputState == Enum.UserInputState.End or flag4 then 0 else 1

	parentModule:AddToPlayerMovement(Vector3.new(x, 0, 0))

	flag3 = userInputState ~= Enum.UserInputState.End

	if userInputState == Enum.UserInputState.End and flag4 then
		x = -1

		parentModule:AddToPlayerMovement(Vector3.new(x, 0, 0))
	end
end

local function onSteerLeft(_, userInputState, _)
	parentModule:AddToPlayerMovement(Vector3.new(-x, 0, 0))

	x = if userInputState == Enum.UserInputState.End or flag3 then 0 else -1

	parentModule:AddToPlayerMovement(Vector3.new(x, 0, 0))

	flag4 = userInputState ~= Enum.UserInputState.End

	if userInputState == Enum.UserInputState.End and flag3 then
		x = 1

		parentModule:AddToPlayerMovement(Vector3.new(x, 0, 0))
	end
end

local function getHumanoid()
	local character = LocalPlayer and LocalPlayer.Character

	if character then
		for _, humanoid in pairs(character:GetChildren()) do
			if humanoid:IsA("Humanoid") then
				return humanoid
			end
		end
	end
end

local function getClosestFittingValue(x): number -- 2 equivalent calls inferred from this helper
	if x > 0.5 then
		return 1
	end
	if x < -0.5 then
		return -1
	end

	return 0
end

local function onRenderStepped()
	if currentVehicleSeat then
		local moveVector = parentModule:GetMoveVector()

		local success = pcall(function()
			game:GetService("UserInputService"):GetGamepadConnected(Enum.UserInputType.Gamepad1)

			currentVehicleSeat.ThrottleFloat = -moveVector.z

			currentVehicleSeat.SteerFloat = moveVector.x
		end)

		if success == false then
			game:GetService("UserInputService"):GetGamepadConnected(Enum.UserInputType.Gamepad1)

			currentVehicleSeat.Throttle = getClosestFittingValue(-moveVector.z) -- inferred equivalent call

			currentVehicleSeat.Steer = getClosestFittingValue(moveVector.x) -- inferred equivalent call
		end
	end
end

local function onSeated(active, vehicleSeat)
	if active then
		if vehicleSeat and vehicleSeat:IsA("VehicleSeat") then
			currentVehicleSeat = vehicleSeat

			ContextActionService:BindAction("throttleAccel", onThrottleAccel, false, Enum.KeyCode.ButtonR2)

			ContextActionService:BindAction("throttleDeccel", onThrottleDeccel, false, Enum.KeyCode.ButtonL2)

			ContextActionService:BindAction("arrowSteerRight", onSteerRight, false, Enum.KeyCode.Right)

			ContextActionService:BindAction("arrowSteerLeft", onSteerLeft, false, Enum.KeyCode.Left)

			local success = pcall(function()
				RunService:BindToRenderStep("VehicleControlStep", Enum.RenderPriority.Input.Value, onRenderStepped)
			end)

			if not success then
				if renderSteppedConnection then return end

				renderSteppedConnection = RunService.RenderStepped:connect(onRenderStepped)
			end
		end
	else
		currentVehicleSeat = nil

		ContextActionService:UnbindAction("throttleAccel")

		ContextActionService:UnbindAction("throttleDeccel")

		ContextActionService:UnbindAction("arrowSteerRight")

		ContextActionService:UnbindAction("arrowSteerLeft")

		parentModule:AddToPlayerMovement(Vector3.new(-x, 0, -z))

		z = 0

		x = 0

		local success = pcall(function() RunService:UnbindFromRenderStep("VehicleControlStep") end)

		if not success and renderSteppedConnection then
			renderSteppedConnection:disconnect()

			renderSteppedConnection = nil
		end
	end
end

local function CharacterAdded(_)
	local humanoid = getHumanoid()

	while not humanoid do
		task.wait()

		humanoid = getHumanoid()
	end

	if seatedConnection then
		seatedConnection:disconnect()

		seatedConnection = nil
	end

	seatedConnection = humanoid.Seated:connect(onSeated)
end

if LocalPlayer.Character then
	CharacterAdded(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:connect(CharacterAdded)

return VehicleController