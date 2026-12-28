local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = game.Players.LocalPlayer
local character = LocalPlayer.Character
local humanoid
local Utils = script.Parent.Parent.Parent.Parent:WaitForChild("Utils")
local newVector3 = Vector3.new
local bindableEvent = Instance.new("BindableEvent")

if character then
	humanoid = character:WaitForChild("Humanoid")
end
LocalPlayer.CharacterAdded:Connect(function(character2)
	character = character2
	humanoid = character2:WaitForChild("Humanoid")
end)
LocalPlayer.CharacterRemoving:Connect(function()
	character = nil
	humanoid = nil
end)

local function isSeated() -- 1 equivalent call inferred from this helper
	return humanoid ~= nil and (humanoid.Sit or humanoid.SeatPart ~= nil)
end

local parentModule

local flag = false

local moveVector = newVector3()

local lastTime = 0

local flag2 = false

local _ = {
	{
		KeyCode = Enum.KeyCode.W,
		Direction = -Vector3.zAxis,
	},
	{
		KeyCode = Enum.KeyCode.A,
		Direction = -Vector3.xAxis,
	},
	{
		KeyCode = Enum.KeyCode.S,
		Direction = Vector3.zAxis,
	},
	{
		KeyCode = Enum.KeyCode.D,
		Direction = Vector3.xAxis,
	},
}

local MasterControl = require(
	LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ControlScript"):WaitForChild("MasterControl")
)
local SpringUtil = require(Utils:WaitForChild("SpringUtil"))

local PlayerMovementUtil = {}

PlayerMovementUtil.Direction = SpringUtil.new(newVector3())
PlayerMovementUtil.Direction.Speed = 16

PlayerMovementUtil.MoveVector = Vector3.new()

PlayerMovementUtil.ShuffleEvent = bindableEvent.Event

PlayerMovementUtil.Diving = false

function PlayerMovementUtil:Init()
	parentModule = require(script.Parent.Parent)

	RunService:BindToRenderStep("movement", Enum.RenderPriority.Input.Value, function()
		PlayerMovementUtil:Update()
	end)
end

function PlayerMovementUtil:Update()
	PlayerMovementUtil.Direction.Target = MasterControl:GetMoveVector()
		+ (if parentModule.AutoRun then -Vector3.zAxis else Vector3.new())
	if isSeated() then -- inferred equivalent call
		PlayerMovementUtil.Direction.Target = newVector3()
		PlayerMovementUtil.MoveVector = newVector3()
		moveVector = newVector3()
		LocalPlayer:Move(newVector3(), true)
		return
	end

	local hasLanded = parentModule.humanoid.HasLanded == true
	if not hasLanded and PlayerMovementUtil.MoveVector.Magnitude <= 0 then
		moveVector = newVector3()
	end

	if PlayerMovementUtil.Direction.Target.Magnitude <= 0.01 and flag then
		flag = false
		bindableEvent:Fire()
	elseif PlayerMovementUtil.Direction.Target.Magnitude > 0.01 and not flag then
		flag = true
	end

	if character then
		if parentModule:CanMove() then
			if PlayerMovementUtil.Direction.Position.Magnitude > 0.001 and not PlayerMovementUtil.Diving then
				LocalPlayer:Move(PlayerMovementUtil.Direction.Position, true)
				moveVector = PlayerMovementUtil.Direction.Position
				PlayerMovementUtil.MoveVector = moveVector
			elseif PlayerMovementUtil.Diving then
				PlayerMovementUtil.MoveVector = moveVector
			end
		else
			PlayerMovementUtil.Direction.Target = newVector3()
			PlayerMovementUtil.MoveVector = newVector3()
			moveVector = newVector3()
			LocalPlayer:Move(newVector3(), true)
		end
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if
		not gameProcessed
		and input.UserInputType == Enum.UserInputType.Keyboard
		and humanoid
		and input.KeyCode == Enum.KeyCode.Space
	then
		flag2 = true
		if os.clock() - lastTime >= 1.4 then
			humanoid.Jump = true
			lastTime = os.clock()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, _)
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Space then
		flag2 = false
	end
end)

return PlayerMovementUtil