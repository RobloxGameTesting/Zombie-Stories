local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local parentModule = require(script.Parent)

local Thumbstick = {}

while not Players.LocalPlayer do
	task.wait()
end
local LocalPlayer = Players.LocalPlayer

local thumbstickFrame
local currentInput
local fn
local touchMovedConnection
local touchEndedConnection
local vector3 = Vector3.zero

function Thumbstick:Enable()
	thumbstickFrame.Visible = true
end

function Thumbstick:Disable()
	thumbstickFrame.Visible = false
	fn()
end

function Thumbstick.Create(_, parent)
	if thumbstickFrame then
		thumbstickFrame:Destroy()
		thumbstickFrame = nil
		if touchMovedConnection then
			touchMovedConnection:disconnect()
			touchMovedConnection = nil
		end
		if touchEndedConnection then
			touchEndedConnection:disconnect()
			touchEndedConnection = nil
		end
	end

	local min = math.min(parent.AbsoluteSize.x, parent.AbsoluteSize.y)
	local flag = min <= 500
	local v = if flag then 70 else 120
	local udim = flag and UDim2.new(0, v / 2 - 10, 1, -v - 20) or UDim2.new(0, v / 2, 1, -v * 1.75)

	thumbstickFrame = Instance.new("Frame")
	thumbstickFrame.Name = "ThumbstickFrame"
	thumbstickFrame.Active = true
	thumbstickFrame.Visible = false
	thumbstickFrame.Size = UDim2.new(0, v, 0, v)
	thumbstickFrame.Position = udim
	thumbstickFrame.BackgroundTransparency = 1

	local outerImage = Instance.new("ImageLabel")
	outerImage.Name = "OuterImage"
	outerImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
	outerImage.ImageRectOffset = Vector2.new()
	outerImage.ImageRectSize = Vector2.new(220, 220)
	outerImage.BackgroundTransparency = 1
	outerImage.Size = UDim2.new(0, v, 0, v)
	outerImage.Position = UDim2.new(0, 0, 0, 0)
	outerImage.Parent = thumbstickFrame

	local stickImage = Instance.new("ImageLabel")
	stickImage.Name = "StickImage"
	stickImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
	stickImage.ImageRectOffset = Vector2.new(220, 0)
	stickImage.ImageRectSize = Vector2.new(111, 111)
	stickImage.BackgroundTransparency = 1
	stickImage.Size = UDim2.new(0, v / 2, 0, v / 2)
	stickImage.Position = UDim2.new(0, v / 2 - v / 4, 0, v / 2 - v / 4)
	stickImage.ZIndex = 2
	stickImage.Parent = thumbstickFrame

	local vector2

	local function doMove(x) -- 1 equivalent call inferred from this helper
		parentModule:AddToPlayerMovement(-vector3)

		vector3 = x / (v / 2)

		local magnitude = vector3.magnitude
		if magnitude < 0.05 then
			vector3 = Vector3.new()
		else
			vector3 = vector3.unit * ((magnitude - 0.05) / 0.95)

			vector3 = Vector3.new(vector3.x, 0, vector3.y)
		end

		parentModule:AddToPlayerMovement(vector3)
	end

	local uiScale = thumbstickFrame:FindFirstChild("UIScale") or { Scale = 1 }

	local function moveStick(position)
		local vector2_2 = Vector2.new(position.x - vector2.x, position.y - vector2.y)
		local magnitude = vector2_2.magnitude
		local halfX = thumbstickFrame.AbsoluteSize.x / 2

		magnitude = math.min(magnitude, halfX)
		vector2_2 = vector2_2.unit * magnitude

		stickImage.Position = UDim2.new(
			0,
			(vector2_2.x + stickImage.AbsoluteSize.x / 2) / uiScale.Scale,
			0,
			(vector2_2.y + stickImage.AbsoluteSize.y / 2) / uiScale.Scale
		)
	end

	thumbstickFrame.InputBegan:connect(function(input)
		if
			currentInput
			or input.UserInputType ~= Enum.UserInputType.Touch
			or input.UserInputState ~= Enum.UserInputState.Begin
		then
			return
		end

		currentInput = input
		thumbstickFrame.Position = UDim2.new(
			0,
			input.Position.x - thumbstickFrame.Size.X.Offset / 2,
			0,
			input.Position.y - thumbstickFrame.Size.Y.Offset / 2
		)
		vector2 = Vector2.new(
			thumbstickFrame.AbsolutePosition.x + thumbstickFrame.AbsoluteSize.x / 2,
			thumbstickFrame.AbsolutePosition.y + thumbstickFrame.AbsoluteSize.y / 2
		)
		local _ = Vector2.new(input.Position.x - vector2.x, input.Position.y - vector2.y)
	end)

	touchMovedConnection = UserInputService.TouchMoved:connect(function(p, _)
		if p == currentInput then
			vector2 = Vector2.new(
				thumbstickFrame.AbsolutePosition.x + thumbstickFrame.AbsoluteSize.x / 2,
				thumbstickFrame.AbsolutePosition.y + thumbstickFrame.AbsoluteSize.y / 2
			)
			local vector2_2 = Vector2.new(p.Position.x - vector2.x, p.Position.y - vector2.y)
			doMove(vector2_2) -- inferred equivalent call

			moveStick(p.Position)
		end
	end)

	local modifiedPosition = thumbstickFrame:FindFirstChild("ModifiedPosition")

	thumbstickFrame.ChildAdded:Connect(function(child)
		if child.Name == "ModifiedPosition" then
			modifiedPosition = child
		elseif child.Name == "UIScale" then
			uiScale = child
		end
	end)

	fn = function()
		thumbstickFrame.Position = modifiedPosition and modifiedPosition.Position or udim
		stickImage.Position = UDim2.new(
			0,
			thumbstickFrame.Size.X.Offset / 2 - v / 4,
			0,
			thumbstickFrame.Size.Y.Offset / 2 - v / 4
		)
		currentInput = nil

		parentModule:AddToPlayerMovement(-vector3)
		vector3 = Vector3.zero
		parentModule:SetIsJumping(false)
	end

	touchEndedConnection = UserInputService.TouchEnded:connect(function(otherPart, _)
		if otherPart == currentInput then
			fn()
		end
	end)

	GuiService.MenuOpened:connect(function()
		if currentInput then
			fn()
		end
	end)

	thumbstickFrame.Parent = parent
end

return Thumbstick