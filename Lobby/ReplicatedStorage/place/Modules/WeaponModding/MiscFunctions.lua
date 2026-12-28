local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = game:GetService("TweenService")
local common = ReplicatedStorage.common

local WepConfig = require(common:WaitForChild("WepConfig"))
local Signal = require(common:WaitForChild("Signal"))

local MiscFunctions = {}

function MiscFunctions.onClick(parent, x, y)
	local circle = Instance.new("ImageLabel")
	circle.Name = "circle"
	circle.Image = "rbxassetid://4175209485"
	circle.BackgroundTransparency = 1
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.new(0, x - parent.AbsolutePosition.X, 0, y - parent.AbsolutePosition.Y - 36)
	circle.Size = UDim2.new(0, 0, 0, 0)
	circle.ZIndex = parent.ZIndex
	circle.ImageTransparency = 0.75
	circle.Parent = parent

	local v = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
	local tween = TweenService:Create(circle, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, v, 0, v),
		ImageTransparency = 1,
	})
	tween.Completed:Connect(function()
		circle:Destroy()
	end)
	tween:Play()
end

function MiscFunctions.clickEvent(parent, zIndex, flag)
	zIndex = zIndex or parent.ZIndex
	parent.ClipsDescendants = true

	if not flag then
		local _mouseButton1DownConnection = parent.MouseButton1Down:Connect(function(x, y)
			local circle = Instance.new("ImageLabel")
			circle.Name = "circle"
			circle.Image = "rbxassetid://4175209485"
			circle.BackgroundTransparency = 1
			circle.AnchorPoint = Vector2.new(0.5, 0.5)
			circle.Position = UDim2.new(0, x - parent.AbsolutePosition.X, 0, y - parent.AbsolutePosition.Y - 36)
			circle.Size = UDim2.new(0, 0, 0, 0)
			circle.ZIndex = zIndex
			circle.ImageTransparency = 0.75
			circle.Parent = parent

			local v = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
			local tween = TweenService:Create(
				circle,
				TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = UDim2.new(0, v, 0, v), ImageTransparency = 1 }
			)
			tween.Completed:Connect(function()
				circle:Destroy()
			end)
			tween:Play()
		end)
	end

	local signal = Signal.new()
	local mouseEnter = parent.MouseEnter
	local mouseLeave = parent.MouseLeave
	local bindableEvent = Instance.new("BindableEvent")
	parent.MouseButton1Click:Connect(function()
		signal:Fire()
	end)

	return signal, mouseEnter, mouseLeave, bindableEvent
end

function MiscFunctions.drawLine(p, p2, parent, guiObject)
	local vector = p2 - p

	if not guiObject then
		guiObject = Instance.new("Frame", parent)
		guiObject.Name = "Line"
	end
	guiObject.AnchorPoint = Vector2.new(0.5, 0.5)
	guiObject.BackgroundColor3 = Color3.fromRGB(255, 145, 35)
	guiObject.BorderSizePixel = 0
	guiObject.ZIndex = -1
	guiObject.Rotation = math.atan2(vector.Y, vector.X) * (180 / math.pi)
	guiObject.Position = UDim2.fromOffset((p2 + p).X / 2, (p2 + p).Y / 2)
	guiObject.Size = UDim2.fromOffset((vector.X ^ 2 + vector.Y ^ 2) ^ 0.5, 1)

	return guiObject
end

function MiscFunctions.moddingFuncs()
	local currentCamera = workspace.CurrentCamera

	local function getModel(p)
		local clone = WepConfig:StreamViewmodel(p):expect():Clone()

		if not clone.PrimaryPart then
			clone.PrimaryPart = clone:WaitForChild("HumanoidRootPart")
		end

		local keyParts = clone:WaitForChild("KeyParts", 5)
		local v = keyParts and keyParts:WaitForChild("ViewCenter", 5) or keyParts and keyParts:WaitForChild("Handle", 5)
		if v then
			local cframe = v.CFrame
			clone.PrimaryPart.PivotOffset = clone.PrimaryPart.CFrame:ToObjectSpace(cframe)
		end

		return clone
	end

	local function calcGunRotationAxisAngle(data, _, _)
		local rotation = currentCamera.CFrame.Rotation

		local v = math.atan2(-data.Y, data.X)
		return (rotation * CFrame.Angles(0, 0, v + math.pi / 2)).RightVector, data.Magnitude * 0.015
	end

	local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	local function updateFOV(dt)
		local tween = TweenService:Create(currentCamera, tweenInfo, { FieldOfView = 20 + 80 * dt })
		tween:Play()
	end

	return getModel, calcGunRotationAxisAngle, updateFOV
end

return MiscFunctions