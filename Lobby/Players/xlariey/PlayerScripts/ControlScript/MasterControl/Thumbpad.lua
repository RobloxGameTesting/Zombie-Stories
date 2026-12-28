local Players = game:GetService("Players")

local UserInputService = game:GetService("UserInputService")

local GuiService = game:GetService("GuiService")

local Thumbpad = {}

local parentModule = require(script.Parent)

while not Players.LocalPlayer do
	task.wait()
end

local LocalPlayer = Players.LocalPlayer

local thumbpadFrame

local currentInput

local fn

local touchMovedConnection

local touchEndedConnection

local vector = Vector3.zero

local function createArrowLabel(name, parent, position, size, imageRectOffset, imageRectSize) -- 4 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")

	imageLabel.Name = name

	imageLabel.Image = "rbxasset://textures/ui/DPadSheet.png"

	imageLabel.ImageRectOffset = imageRectOffset

	imageLabel.ImageRectSize = imageRectSize

	imageLabel.BackgroundTransparency = 1

	imageLabel.ImageColor3 = Color3.new(190 / 255, 190 / 255, 190 / 255)

	imageLabel.Size = size

	imageLabel.Position = position

	imageLabel.Parent = parent

	return imageLabel
end

function Thumbpad:Enable()
	thumbpadFrame.Visible = true
end

function Thumbpad:Disable()
	thumbpadFrame.Visible = false

	fn()
end

function Thumbpad.Create(_, parent)
	if thumbpadFrame then
		thumbpadFrame:Destroy()

		thumbpadFrame = nil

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
	local udim = flag and UDim2.new(0, v * 1.25, 1, -v - 20) or UDim2.new(0, v / 2 - 10, 1, -v * 1.75 - 10)

	thumbpadFrame = Instance.new("Frame")

	thumbpadFrame.Name = "ThumbpadFrame"

	thumbpadFrame.Visible = false

	thumbpadFrame.Active = true

	thumbpadFrame.Size = UDim2.new(0, v + 20, 0, v + 20)

	thumbpadFrame.Position = udim

	thumbpadFrame.BackgroundTransparency = 1

	local outerImage = Instance.new("ImageLabel")

	outerImage.Name = "OuterImage"

	outerImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"

	outerImage.ImageRectOffset = Vector2.new(0, 0)

	outerImage.ImageRectSize = Vector2.new(220, 220)

	outerImage.BackgroundTransparency = 1

	outerImage.Size = UDim2.new(0, v, 0, v)

	outerImage.Position = UDim2.new(0, 10, 0, 10)

	outerImage.Parent = thumbpadFrame

	local udim_2 = flag and UDim2.new(0, 32, 0, 32) or UDim2.new(0, 64, 0, 64)

	local udim_3 = UDim2.new(0, udim_2.X.Offset * 2, 0, udim_2.Y.Offset * 2)

	local vector2 = Vector2.new(110, 110)
	local v2 = if flag then -4 else -9
	local v3 = if flag then -28 else -55
	local arrowLabel = createArrowLabel( -- inferred equivalent call
		"DownArrow",
		outerImage,
		UDim2.new(0.5, -udim_2.X.Offset / 2, 1, v3),
		udim_2,
		Vector2.new(8, 8),
		vector2
	)

	local arrowLabel2 = createArrowLabel( -- inferred equivalent call
		"UpArrow",
		outerImage,
		UDim2.new(0.5, -udim_2.X.Offset / 2, 0, v2),
		udim_2,
		Vector2.new(8, 266),
		vector2
	)

	local arrowLabel3 = createArrowLabel( -- inferred equivalent call
		"LeftArrow",
		outerImage,
		UDim2.new(0, v2, 0.5, -udim_2.Y.Offset / 2),
		udim_2,
		Vector2.new(137, 137),
		vector2
	)

	local arrowLabel4 = createArrowLabel( -- inferred equivalent call
		"RightArrow",
		outerImage,
		UDim2.new(1, v3, 0.5, -udim_2.Y.Offset / 2),
		udim_2,
		Vector2.new(8, 137),
		vector2
	)

	local function doTween(arrowLabel, udim, udim_4) -- 16 equivalent calls inferred from this helper
		arrowLabel:TweenSizeAndPosition(udim, udim_4, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0.15, true)
	end

	local vector2_2

	local flag2 = false
	local flag3 = false
	local flag4 = false
	local flag5 = false

	local function doMove(position)
		parentModule:AddToPlayerMovement(-vector)

		local difference = Vector2.new(position.x, position.y) - vector2_2

		vector = difference / (v / 2)

		local magnitude = vector.magnitude

		if magnitude < 0.1 then
			vector = Vector3.zero
		else
			vector = vector.unit * ((magnitude - 0.1) / 0.9)

			if vector.magnitude == 0 then
				vector = Vector3.zero
			else
				vector = Vector3.new(vector.x, 0, vector.y).unit
			end
		end

		parentModule:AddToPlayerMovement(vector)

		local dot = vector:Dot(Vector3.new(0, 0, -1))

		local vectorDot = vector:Dot(Vector3.xAxis)

		if dot > 0.5 then
			if not flag4 then
				flag4, flag5 = true, false

				doTween(arrowLabel2, udim_3, UDim2.new(0.5, -udim_2.X.Offset, 0, v2 - udim_2.Y.Offset * 1.5)) -- inferred equivalent call

				doTween(arrowLabel, udim_2, UDim2.new(0.5, -udim_2.X.Offset / 2, 1, v3)) -- inferred equivalent call
			end
		elseif dot < -0.5 then
			if not flag5 then
				flag5, flag4 = true, false

				doTween(arrowLabel, udim_3, UDim2.new(0.5, -udim_2.X.Offset, 1, v3 + udim_2.Y.Offset / 2)) -- inferred equivalent call

				doTween(arrowLabel2, udim_2, UDim2.new(0.5, -udim_2.X.Offset / 2, 0, v2)) -- inferred equivalent call
			end
		else
			flag4, flag5 = false, false

			doTween(arrowLabel, udim_2, UDim2.new(0.5, -udim_2.X.Offset / 2, 1, v3)) -- inferred equivalent call

			doTween(arrowLabel2, udim_2, UDim2.new(0.5, -udim_2.X.Offset / 2, 0, v2)) -- inferred equivalent call
		end

		if vectorDot > 0.5 then
			if not flag2 then
				flag2, flag3 = true, false

				doTween(arrowLabel4, udim_3, UDim2.new(1, v3 + udim_2.X.Offset / 2, 0.5, -udim_2.Y.Offset)) -- inferred equivalent call

				doTween(arrowLabel3, udim_2, UDim2.new(0, v2, 0.5, -udim_2.Y.Offset / 2)) -- inferred equivalent call
			end
		elseif vectorDot < -0.5 then
			if not flag3 then
				flag3, flag2 = true, false

				doTween(arrowLabel3, udim_3, UDim2.new(0, v2 - udim_2.X.Offset * 1.5, 0.5, -udim_2.Y.Offset)) -- inferred equivalent call

				doTween(arrowLabel4, udim_2, UDim2.new(1, v3, 0.5, -udim_2.Y.Offset / 2)) -- inferred equivalent call
			end
		else
			flag2, flag3 = false, false

			doTween(arrowLabel3, udim_2, UDim2.new(0, v2, 0.5, -udim_2.Y.Offset / 2)) -- inferred equivalent call

			doTween(arrowLabel4, udim_2, UDim2.new(1, v3, 0.5, -udim_2.Y.Offset / 2)) -- inferred equivalent call
		end
	end

	thumbpadFrame.InputBegan:connect(function(input)
		if
			currentInput
			or input.UserInputType ~= Enum.UserInputType.Touch
			or input.UserInputState ~= Enum.UserInputState.Begin
		then
			return
		end

		thumbpadFrame.Position = UDim2.new(
			0,
			input.Position.x - thumbpadFrame.AbsoluteSize.x / 2,
			0,
			input.Position.y - thumbpadFrame.Size.Y.Offset / 2
		)

		vector2_2 = Vector2.new(
			thumbpadFrame.AbsolutePosition.x + thumbpadFrame.AbsoluteSize.x / 2,
			thumbpadFrame.AbsolutePosition.y + thumbpadFrame.AbsoluteSize.y / 2
		)

		doMove(input.Position)

		currentInput = input
	end)

	touchMovedConnection = UserInputService.TouchMoved:connect(function(p, _)
		if p == currentInput then
			doMove(currentInput.Position)
		end
	end)

	fn = function()
		parentModule:AddToPlayerMovement(-vector)

		vector = Vector3.zero

		parentModule:SetIsJumping(false)

		thumbpadFrame.Position = udim

		currentInput = nil

		flag4, flag5, flag3, flag2 = false, false, false, false

		doTween(arrowLabel, udim_2, UDim2.new(0.5, -udim_2.X.Offset / 2, 1, v3)) -- inferred equivalent call

		doTween(arrowLabel2, udim_2, UDim2.new(0.5, -udim_2.X.Offset / 2, 0, v2)) -- inferred equivalent call

		doTween(arrowLabel3, udim_2, UDim2.new(0, v2, 0.5, -udim_2.Y.Offset / 2)) -- inferred equivalent call

		doTween(arrowLabel4, udim_2, UDim2.new(1, v3, 0.5, -udim_2.Y.Offset / 2)) -- inferred equivalent call
	end

	touchEndedConnection = UserInputService.TouchEnded:connect(function(otherPart)
		if otherPart == currentInput then
			fn()
		end
	end)

	GuiService.MenuOpened:connect(function()
		if currentInput then
			fn()
		end
	end)

	thumbpadFrame.Parent = parent
end

return Thumbpad