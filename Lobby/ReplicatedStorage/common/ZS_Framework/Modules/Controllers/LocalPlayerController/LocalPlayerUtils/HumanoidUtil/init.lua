local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = game.Players.LocalPlayer
local character = LocalPlayer.Character
local humanoid = character and character:WaitForChild("Humanoid", 5)

local children = script:WaitForChild("Animations"):GetChildren()

local bindableEvent = Instance.new("BindableEvent")
local bindableEvent2 = Instance.new("BindableEvent")
local bindableEvent3 = Instance.new("BindableEvent")

local GameState = require("@game/ReplicatedStorage/common/ZS_Shared/Data/GameState")
local Settings = require("@game/ReplicatedStorage/common/Settings")
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek

local HumanoidUtil = {}
HumanoidUtil.HasLanded = true
HumanoidUtil.Climbing = false
HumanoidUtil.GetOff = false
HumanoidUtil.Jumped = bindableEvent.Event
HumanoidUtil.Landed = bindableEvent2.Event
HumanoidUtil.Respawned = bindableEvent3.Event
HumanoidUtil.JumpPower = 30
HumanoidUtil.Animations = {}

function HumanoidUtil:hpUpdated(_: number) end

local function getAppliedJumpPower() -- 3 equivalent calls inferred from this helper
	return if GameState.Data.Variables.JumpingEnabled then HumanoidUtil.JumpPower else 0
end

function HumanoidUtil:SetJumpPower(jumpPower: number)
	self.JumpPower = jumpPower
	if self.Humanoid then
		self.Humanoid.JumpPower = getAppliedJumpPower() -- inferred equivalent call
	end
end

local function ConEvents(character)
	if not humanoid then
		humanoid = character:WaitForChild("Humanoid")
	end
	local currentHumanoid = humanoid

	task.defer(function()
		if currentHumanoid.Parent ~= character then
			return
		end

		local childName = currentHumanoid.RigType == Enum.HumanoidRigType.R6 and "Left Leg" or "LeftFoot"
		local part = character:FindFirstChild(childName) or character:FindFirstChild("HumanoidRootPart")
		if not part then
			part = character:WaitForChild(childName, 5) or character:FindFirstChild("HumanoidRootPart")
			if currentHumanoid.Parent ~= character then
				return
			end
		end
		if not part or not part:IsA("BasePart") then
			warn("[HumanoidUtil] Cannot attach BuoyancySensor; character has no suitable body part")
			return
		end

		local buoyancySensor = Instance.new("BuoyancySensor")
		buoyancySensor.Parent = part
		HumanoidUtil.WaterSensor = buoyancySensor
	end)

	for _, animation in pairs(children) do
		HumanoidUtil.Animations[animation.Name] = humanoid:WaitForChild("Animator"):LoadAnimation(animation)
	end
	humanoid.Jumping:Connect(function()
		if HumanoidUtil.HasLanded then
			bindableEvent:Fire()
		end
		HumanoidUtil.HasLanded = false
	end)
	humanoid.Running:Connect(function()
		if HumanoidUtil.Climbing == true then
			HumanoidUtil.Climbing = false
		end
	end)

	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Freefall then
			HumanoidUtil.HasLanded = false
		elseif newState == Enum.HumanoidStateType.Landed then
			if not HumanoidUtil.HasLanded then
				bindableEvent2:Fire()
			end
			HumanoidUtil.HasLanded = true
		end
	end)

	humanoid.Climbing:Connect(function()
		HumanoidUtil.Climbing = true
	end)

	humanoid.Seated:Connect(function(active)
		if active == true then
			HumanoidUtil.HasLanded = false
		else
			HumanoidUtil.GetOff = true
		end
	end)

	humanoid.Died:Connect(function()
		HumanoidUtil.Alive = false
		HumanoidUtil.WaterSensor = nil
		character = LocalPlayer.CharacterAdded:Wait()
		humanoid = character:WaitForChild("Humanoid")
		bindableEvent3:Fire(humanoid)
		ConEvents()
	end)

	humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	HumanoidUtil.Humanoid = humanoid
	humanoid.UseJumpPower = true
	humanoid.JumpPower = getAppliedJumpPower() -- inferred equivalent call
	humanoid.AutoJumpEnabled = peek(Settings.Controls.AutoJump) or false
end

if character then
	print("HumanoidUtil Char")
	ConEvents(character)
else
	task.defer(function()
		if character then
			return
		end
		local localPlayerCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		task.wait()

		character = localPlayerCharacter
		if humanoid then
			return
		end

		humanoid = character:WaitForChild("Humanoid")
		ConEvents(character)

		print("HumanoidUtil defer")
	end)
end
LocalPlayer.CharacterAdded:Connect(function(character)
	print("HumanoidUtil Add")
	ConEvents(character)
end)
LocalPlayer.CharacterRemoving:Connect(function()
	print("HumanoidUtil Remove")
	HumanoidUtil.Humanoid = nil
	humanoid = nil
end)

GameState.Signals.Variables.JumpingEnabled:Connect(function()
	if humanoid then
		humanoid.JumpPower = getAppliedJumpPower() -- inferred equivalent call
	end
end)

Settings.SettingsChanged:Connect(function()
	if humanoid then
		humanoid.AutoJumpEnabled = peek(Settings.Controls.AutoJump) or false
	end
end)

return HumanoidUtil