local Jumping = Enum.HumanoidStateType.Jumping
local Freefall = Enum.HumanoidStateType.Freefall
local Landed = Enum.HumanoidStateType.Landed

local MasterControl = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

while not Players.LocalPlayer do
	Players.PlayerAdded:wait()
end
local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character
local humanoid

local jump = false
local vector3 = Vector3.zero

local flag = true
local flag2 = true

local clickToMoveFailStateChanged = Instance.new("BindableEvent")
clickToMoveFailStateChanged.Name = "ClickToMoveFailStateChanged"

function MasterControl:GetHumanoid()
	if character then
		if humanoid then
			return humanoid
		end
		humanoid = character:FindFirstChildOfClass("Humanoid")
		return humanoid
	end
end

local ancestryChangedConnection
local childRemovedConnection
local function characterAdded(character2)
	if ancestryChangedConnection then
		ancestryChangedConnection:disconnect()
	end

	if childRemovedConnection then
		childRemovedConnection:disconnect()
	end

	character = character2
	humanoid = character:FindFirstChildOfClass("Humanoid")
	ancestryChangedConnection = character2.AncestryChanged:connect(function()
		if character2.Parent == nil then
			character = nil
		else
			character = character2
		end
	end)

	childRemovedConnection = character2.ChildRemoved:connect(function(child)
		if child == humanoid then
			humanoid = nil
		end
	end)
end

if character then
	characterAdded(character)
end
LocalPlayer.CharacterAdded:connect(characterAdded)

local GetHumanoid = MasterControl.GetHumanoid
local Move = LocalPlayer.Move
local function callback()
	if not flag2 then return end

	local humanoid = GetHumanoid()
	if not humanoid then return end

	if flag and jump and not humanoid.PlatformStand then
		local state = humanoid:GetState()
		if state ~= Jumping and state ~= Freefall and state ~= Landed then
			humanoid.Jump = jump
		end
	end

	Move(LocalPlayer, vector3, true)
end

function MasterControl:Init()
	RunService:BindToRenderStep("MasterControlStep", Enum.RenderPriority.Input.Value, callback)
end

function MasterControl.Enable(self)
	flag2 = true
	flag = true

	if self.ControlState.Current then
		self.ControlState.Current:Enable()
	end
end

function MasterControl.Disable(self)
	if self.ControlState.Current then
		self.ControlState.Current:Disable()
	end

	callback()

	jump = false
	flag2 = false
end

function MasterControl.EnableJump(self)
	flag = true
	if flag2 and self.ControlState:IsTouchJumpModuleUsed() then
		self.TouchJumpModule:Enable()
	end
end

function MasterControl.DisableJump(self)
	flag = false
	if self.ControlState:IsTouchJumpModuleUsed() then
		self.TouchJumpModule:Disable()
	end
end

function MasterControl:AddToPlayerMovement(vector)
	vector3 = Vector3.new(vector3.X + vector.X, vector3.Y + vector.Y, vector3.Z + vector.Z)
end

function MasterControl:GetMoveVector()
	return vector3
end

function MasterControl:SetIsJumping(isJumping)
	if not flag then return end
	jump = isJumping
	local humanoid = self:GetHumanoid()
	if humanoid and not humanoid.PlatformStand then
		humanoid.Jump = jump
	end
end

function MasterControl:DoJump()
	if not flag then return end
	local humanoid = self:GetHumanoid()
	if humanoid then
		humanoid.Jump = true
	end
end

function MasterControl:GetClickToMoveFailStateChanged()
	return clickToMoveFailStateChanged
end

return MasterControl