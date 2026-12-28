local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")

local TouchJump = {}

local parentModule = require(script.Parent)

while not Players.LocalPlayer do
	task.wait()
end
local LocalPlayer = Players.LocalPlayer
local humanoid = parentModule:GetHumanoid()
local jumpButton
local fn
local characterAddedConnection
local stateEnabledChangedConnection
local changedConnection
local flag = false
local jumpPower = 0
local v = true

local function disableButton() -- 2 equivalent calls inferred from this helper
	if jumpButton then
		jumpButton.Visible = false
	end
	if fn then
		fn()
	end
end

local function enableButton() -- 2 equivalent calls inferred from this helper
	if not jumpButton then
		return
	end
	if humanoid and flag and flag and humanoid.JumpPower > 0 then
		jumpButton.Visible = true
	end
end

local function updateEnabled() -- 3 equivalent calls inferred from this helper
	if jumpPower > 0 and v then
		enableButton() -- inferred equivalent call
	else
		disableButton() -- inferred equivalent call
	end
end

local function humanoidChanged(kind: string)
	if kind == "JumpPower" then
		jumpPower = humanoid.JumpPower
		updateEnabled() -- inferred equivalent call
	elseif kind == "Parent" and not humanoid.Parent then
		changedConnection:disconnect()
	end
end

local function humandoidStateEnabledChanged(humanoidStateType, p)
	if humanoidStateType == Enum.HumanoidStateType.Jumping then
		v = p
		updateEnabled() -- inferred equivalent call
	end
end

local function characterAdded(character)
	if changedConnection then
		changedConnection:disconnect()
	end

	humanoid = nil
	repeat
		humanoid = parentModule:GetHumanoid()
		task.wait()
	until humanoid and humanoid.Parent == character
	changedConnection = humanoid.Changed:connect(humanoidChanged)
	stateEnabledChangedConnection = humanoid.StateEnabledChanged:connect(humandoidStateEnabledChanged)
	jumpPower = humanoid.JumpPower
	v = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping)
	updateEnabled() -- inferred equivalent call
end

local function setupCharacterAddedFunction() -- 1 equivalent call inferred from this helper
	characterAddedConnection = LocalPlayer.CharacterAdded:connect(characterAdded)
	if LocalPlayer.Character then
		characterAdded(LocalPlayer.Character)
	end
end

function TouchJump:Enable()
	flag = true
	enableButton() -- inferred equivalent call
end

function TouchJump:Disable()
	flag = false
	disableButton() -- inferred equivalent call
end

function TouchJump.Create(_, parent)
	if jumpButton then
		jumpButton:Destroy()
		jumpButton = nil
	end

	local min = math.min(parent.AbsoluteSize.x, parent.AbsoluteSize.y)
	local flag = min <= 500
	local v = if flag then 70 else 120
	jumpButton = Instance.new("ImageButton")
	jumpButton.Name = "JumpButton"
	jumpButton.Visible = false
	jumpButton.BackgroundTransparency = 1
	jumpButton.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
	jumpButton.ImageRectOffset = Vector2.new(1, 146)
	jumpButton.ImageRectSize = Vector2.new(144, 144)
	jumpButton.Size = UDim2.new(0, v, 0, v)

	jumpButton.Position = flag and UDim2.new(1, -(v * 1.5 - 10), 1, -v - 20)
		or UDim2.new(1, -(v * 1.5 - 10), 1, -v * 1.75)

	local currentInput
	jumpButton.InputBegan:connect(function(input)
		if
			currentInput
			or input.UserInputType ~= Enum.UserInputType.Touch
			or input.UserInputState ~= Enum.UserInputState.Begin
		then
			return
		end

		currentInput = input
		jumpButton.ImageRectOffset = Vector2.new(146, 146)
		parentModule:SetIsJumping(true)
	end)

	fn = function()
		currentInput = nil
		parentModule:SetIsJumping(false)
		jumpButton.ImageRectOffset = Vector2.new(1, 146)
	end

	jumpButton.InputEnded:connect(function(input)
		if input == currentInput then
			fn()
		end
	end)

	GuiService.MenuOpened:connect(function()
		if currentInput then
			fn()
		end
	end)

	if not characterAddedConnection then
		setupCharacterAddedFunction() -- inferred equivalent call
	end

	jumpButton.Parent = parent
end

return TouchJump