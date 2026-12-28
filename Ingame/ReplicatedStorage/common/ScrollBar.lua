local UserInputService = game:GetService("UserInputService")
local _mouse = game.Players.LocalPlayer:GetMouse()

local vector2 = Vector2.new()

local function updateMousePosition(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local position = input.Position
		vector2 = Vector2.new(position.X, position.Y)
	end
end

UserInputService.InputChanged:Connect(updateMousePosition)
UserInputService.InputBegan:Connect(updateMousePosition)

local ScrollBar = {}
ScrollBar.__index = ScrollBar

function ScrollBar.new(scrollBarFrame, scrollingFrame, moveDimension: string?, autoHide: boolean?)
	local running = false
	autoHide = autoHide or true

	local self = {
		ScrollBarFrame = scrollBarFrame,
		ScrollingFrame = scrollingFrame,
		Button = scrollBarFrame:WaitForChild("ScrollButton"),
		Connections = {},
		MoveDimension = moveDimension or "Y",
		AutoHide = autoHide,
		Visible = true,
		Hidden = false,
	}
	setmetatable(self, ScrollBar)

	local function updateSize() -- 2 equivalent calls inferred from this helper
		self:_UpdateSize()
	end
	updateSize() -- inferred equivalent call

	table.insert(self.Connections, scrollingFrame:GetPropertyChangedSignal("CanvasSize"):Connect(updateSize))
	table.insert(self.Connections, scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSize))
	table.insert(self.Connections, scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		self:_UpdatePosition()
	end))

	table.insert(self.Connections, self.Button.MouseButton1Down:Connect(function(x: number, y: number)
		vector2 = Vector2.new(x, y - 36)
		local moveDimension = self.MoveDimension
		running = true

		local ratio = (self.Button.AbsolutePosition[moveDimension] - vector2[moveDimension])
			/ scrollBarFrame.AbsoluteSize[moveDimension]
		updateSize() -- inferred equivalent call

		while running do
			local _ = 1 - self.Button.Size[moveDimension].Scale
			local t = (vector2[moveDimension] - scrollBarFrame.AbsolutePosition[moveDimension])
				/ scrollBarFrame.AbsoluteSize[moveDimension]
				+ ratio
			local entry = scrollingFrame.AbsoluteCanvasSize[moveDimension]
			if self.MoveDimension == "X" then
				scrollingFrame.CanvasPosition = Vector2.new(Lerp(0, entry, t), 0)
			else
				scrollingFrame.CanvasPosition = Vector2.new(0, Lerp(0, entry, t))
			end
			task.wait()
		end
	end))

	table.insert(self.Connections, UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			running = false
		end
	end))

	return self
end

function ScrollBar:Destroy()
	for _, connection in self.Connections do
		connection:Disconnect()
	end
	self.ScrollBarFrame:Destroy()
end

function ScrollBar:SetVisible(visible: boolean)
	self.Visible = visible
	self.ScrollBarFrame.Visible = visible and not self.Hidden
end

function ScrollBar:_UpdateSize()
	local vector = self.ScrollingFrame.AbsoluteWindowSize / self.ScrollingFrame.AbsoluteCanvasSize
	if
		self.AutoHide
		and self.ScrollingFrame.AbsoluteWindowSize[self.MoveDimension] >= self.ScrollingFrame.AbsoluteCanvasSize[self.MoveDimension]
	then
		self.Hidden = true
		self.ScrollBarFrame.Visible = false
	else
		self.Hidden = false
		self.ScrollBarFrame.Visible = self.Visible
		if self.MoveDimension == "X" then
			self.Button.Size = UDim2.fromScale(vector.X, 1)
		else
			self.Button.Size = UDim2.fromScale(1, vector.Y)
		end
	end
	self:_UpdatePosition()
end

function ScrollBar:_UpdatePosition()
	if self.MoveDimension == "X" then
		self.Button.Position = UDim2.new(
			self.ScrollingFrame.CanvasPosition.X / self.ScrollingFrame.AbsoluteCanvasSize.X,
			0,
			0.5,
			0
		)
	else
		self.Button.Position = UDim2.new(
			0.5,
			0,
			self.ScrollingFrame.CanvasPosition.Y / self.ScrollingFrame.AbsoluteCanvasSize.Y,
			0
		)
	end
end

function Lerp(a, b, t)
	return a + (b - a) * t
end

return ScrollBar