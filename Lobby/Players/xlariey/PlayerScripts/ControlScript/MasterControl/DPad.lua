local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")

local DPad = {}

local parentModule = require(script.Parent)

while not Players.LocalPlayer do
	task.wait()
end
local LocalPlayer = Players.LocalPlayer
local dPadFrame
local currentInput
local fn

local list = {
	Vector3.xAxis,
	Vector3.new(1, 0, 1).unit,
	Vector3.zAxis,
	Vector3.new(-1, 0, 1).unit,
	Vector3.new(-1, 0, 0),
	Vector3.new(-1, 0, -1).unit,
	Vector3.new(0, 0, -1),
	Vector3.new(1, 0, -1).unit,
}

local atan2 = math.atan2
local floor = math.floor

local function createArrowLabel(name, position, size, imageRectOffset, imageRectSize) -- 7 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.Image = "rbxasset://textures/ui/DPadSheet.png"
	imageLabel.ImageRectOffset = imageRectOffset
	imageLabel.ImageRectSize = imageRectSize
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = size
	imageLabel.Position = position
	imageLabel.Parent = dPadFrame

	return imageLabel
end

local function getCenterPosition(): Vector2 -- 1 equivalent call inferred from this helper
	return Vector2.new(
		dPadFrame.AbsolutePosition.x + dPadFrame.AbsoluteSize.x / 2,
		dPadFrame.AbsolutePosition.y + dPadFrame.AbsoluteSize.y / 2
	)
end

function DPad:Enable()
	dPadFrame.Visible = true
end

function DPad:Disable()
	dPadFrame.Visible = false
	fn()
end

function DPad.Create(_, parent)
	if dPadFrame then
		dPadFrame:Destroy()
		dPadFrame = nil
	end

	local udim = UDim2.new(0, 10, 1, -230)
	dPadFrame = Instance.new("Frame")
	dPadFrame.Name = "DPadFrame"
	dPadFrame.Active = true
	dPadFrame.Visible = false
	dPadFrame.Size = UDim2.new(0, 192, 0, 192)
	dPadFrame.Position = udim
	dPadFrame.BackgroundTransparency = 1

	local udim_2 = UDim2.new(0, 23, 0, 23)
	local udim_3 = UDim2.new(0, 64, 0, 64)
	local vector2 = Vector2.new(46, 46)
	local vector2_2 = Vector2.new(128, 128)

	createArrowLabel("BackButton", UDim2.new(0.5, -32, 1, -64), udim_3, Vector2.new(0, 0), vector2_2) -- inferred equivalent call
	createArrowLabel("ForwardButton", UDim2.new(0.5, -32, 0, 0), udim_3, Vector2.new(0, 258), vector2_2) -- inferred equivalent call
	createArrowLabel("LeftButton", UDim2.new(0, 0, 0.5, -32), udim_3, Vector2.new(129, 129), vector2_2) -- inferred equivalent call
	createArrowLabel("RightButton", UDim2.new(1, -64, 0.5, -32), udim_3, Vector2.new(0, 129), vector2_2) -- inferred equivalent call
	local arrowLabel = createArrowLabel( -- inferred equivalent call
		"JumpButton",
		UDim2.new(0.5, -32, 0.5, -32),
		udim_3,
		Vector2.new(129, 0),
		vector2_2
	)
	local arrowLabel2 = createArrowLabel( -- inferred equivalent call
		"ForwardLeftButton",
		UDim2.new(0, 35, 0, 35),
		udim_2,
		Vector2.new(129, 258),
		vector2
	)
	local arrowLabel3 = createArrowLabel( -- inferred equivalent call
		"ForwardRightButton",
		UDim2.new(1, -55, 0, 35),
		udim_2,
		Vector2.new(176, 258),
		vector2
	)
	arrowLabel2.Visible = false
	arrowLabel3.Visible = false

	arrowLabel.InputBegan:connect(function(_)
		parentModule:DoJump()
	end)

	local vector3 = Vector3.zero
	local function normalizeDirection(position)
		local halfX = arrowLabel.AbsoluteSize.x / 2
		local centerPosition = getCenterPosition() -- inferred equivalent call

		local vector2 = Vector2.new(position.x - centerPosition.x, position.y - centerPosition.y)

		if vector2.magnitude > halfX then
			local v = atan2(vector2.y, vector2.x)
			local index = floor(v * 8 / (2 * math.pi) + 8.5) % 8 + 1
			vector3 = list[index]
		end

		if not arrowLabel2.Visible and vector3 == list[7] then
			arrowLabel2.Visible = true
			arrowLabel3.Visible = true
		end
	end

	dPadFrame.InputBegan:connect(function(input)
		if currentInput or input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		parentModule:AddToPlayerMovement(-vector3)

		currentInput = input
		normalizeDirection(currentInput.Position)

		parentModule:AddToPlayerMovement(vector3)
	end)

	dPadFrame.InputChanged:connect(function(input)
		if input == currentInput then
			parentModule:AddToPlayerMovement(-vector3)
			normalizeDirection(currentInput.Position)
			parentModule:AddToPlayerMovement(vector3)
			parentModule:SetIsJumping(false)
		end
	end)

	fn = function()
		currentInput = nil
		arrowLabel2.Visible = false
		arrowLabel3.Visible = false

		parentModule:AddToPlayerMovement(-vector3)
		vector3 = Vector3.zero
	end

	dPadFrame.InputEnded:connect(function(input)
		if input == currentInput then
			fn()
		end
	end)

	GuiService.MenuOpened:connect(function()
		if currentInput then
			fn()
		end
	end)

	dPadFrame.Parent = parent
end

return DPad