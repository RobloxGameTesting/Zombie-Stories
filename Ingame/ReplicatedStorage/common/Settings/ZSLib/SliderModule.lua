local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local SliderModule = {}

local class = {}
class.__index = class

local function calculateScalePosFromScreenSize(slidingBase): UDim2 -- 2 equivalent calls inferred from this helper
	local absolutePosition = slidingBase.AbsolutePosition
	local viewportSize = workspace.CurrentCamera.ViewportSize

	return UDim2.new(absolutePosition.X / viewportSize.X, 0, (absolutePosition.Y + 36) / viewportSize.Y, 0)
end

local function calculateScaleSizeFromScreenSize(slidingBase): UDim2 -- 2 equivalent calls inferred from this helper
	local absoluteSize = slidingBase.AbsoluteSize
	local viewportSize = workspace.CurrentCamera.ViewportSize

	return UDim2.new(absoluteSize.X / viewportSize.X, 0, absoluteSize.Y / viewportSize.Y, 0)
end

function SliderModule.new(slidingBase, sliderMarker, sliderButton, sliderFill, options, p)
	local self = setmetatable({}, class)
	assert(options.min, "sliderConfigurations need a min variable.")
	assert(options.max, "sliderConfigurations need a max variable.")
	assert(options.snapFactor, "sliderConfigurations need a snapFactor variable.")
	assert(
		slidingBase.AnchorPoint == Vector2.new(0.5, 0.5),
		"Set the AnchorPoint of " .. slidingBase.Name .. " to (0.5, 0.5)"
	)
	assert(sliderButton:IsDescendantOf(sliderMarker), "SliderButton needs to be a descendant of sliderMarker.")

	self.slidingBase = slidingBase
	self.sliderMarker = sliderMarker
	self.sliderButton = sliderButton
	self.sliderFill = sliderFill
	self.min = options.min
	self.max = options.max
	self.snapFactor = options.snapFactor
	local scaleSizeFromScreenSize = calculateScaleSizeFromScreenSize(slidingBase) -- inferred equivalent call
	local scalePosFromScreenSize = calculateScalePosFromScreenSize(slidingBase) -- inferred equivalent call

	slidingBase.Changed:Connect(function()
		local scaleSizeFromScreenSize = calculateScaleSizeFromScreenSize(slidingBase) -- inferred equivalent call
		local scalePosFromScreenSize = calculateScalePosFromScreenSize(slidingBase) -- inferred equivalent call

		self.firstPartPos = UDim2.new(scalePosFromScreenSize.X.Scale, 0, scalePosFromScreenSize.Y.Scale, 0)
		self.lineSize = scaleSizeFromScreenSize.X.Scale
	end)

	self.firstPartPos = UDim2.new(scalePosFromScreenSize.X.Scale, 0, scalePosFromScreenSize.Y.Scale, 0)
	self.lineSize = scaleSizeFromScreenSize.X.Scale

	if p then
		self.TargetTextLabel = p.TextBox
		self.TargetTextBox = p.TextBox

		if p.TextLabel then
			self.TargetTextLabel = p.TextLabel
		end
	end

	self.InteractionBegan = Instance.new("BindableEvent")
	self.InteractionEnded = Instance.new("BindableEvent")
	self.ValueChanged = Instance.new("BindableEvent")

	return self
end

local function decimalRound(number, p: number) -- 1 equivalent call inferred from this helper
	local v = 10 ^ p
	return math.round(number * v) / v
end

local function snap(state, p: number): number -- 4 equivalent calls inferred from this helper
	return math.clamp(math.floor(p / state.snapFactor) * state.snapFactor, 0, 1)
end

local function formatNumber(value: number): string -- 4 equivalent calls inferred from this helper
	return string.format("%.2f", value)
end

local function getText(data, p: number) -- 2 equivalent calls inferred from this helper
	local v = 1 / data.snapFactor
	local ratio = (data.max - data.min) / v

	return decimalRound(ratio * (p / data.snapFactor), 2) + data.min -- inferred equivalent call
end

function class:Activate()
	local renderSteppedConnection
	local currentValue = 0

	self.sliderButton.MouseButton1Down:Connect(function()
		self.InteractionBegan:Fire()

		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				renderSteppedConnection:Disconnect()
				self.InteractionEnded:Fire(self.CurrentValue)
				return
			end
			local x = workspace.Camera.ViewportSize.X
			local mouseLocation = UserInputService:GetMouseLocation()

			local clamped = math.clamp((mouseLocation.X - self.firstPartPos.X.Scale * x) / x, 0, self.lineSize)

			if clamped > 0 then
				if clamped < 1 then
					self.sliderMarker.Position = UDim2.new(
						snap(self, clamped / self.lineSize), -- inferred equivalent call
						0,
						self.sliderMarker.Position.Y.Scale,
						0
					)
					self.sliderFill.Size = UDim2.new(
						snap(self, clamped / self.lineSize), -- inferred equivalent call
						0,
						self.sliderFill.Size.Y.Scale,
						0
					)
					self.CurrentValue = getText(self, snap(self, clamped / self.lineSize)) -- inferred equivalent call

					if self.TargetTextLabel then
						self.TargetTextLabel.Text = formatNumber(self.CurrentValue) -- inferred equivalent call
					end

					if currentValue ~= self.CurrentValue then
						currentValue = self.CurrentValue
						self.ValueChanged:Fire(self.CurrentValue)
					end
				end
			else
				self.sliderMarker.Position = UDim2.new(0, 0, self.sliderMarker.Position.Y.Scale, 0)
				self.sliderFill.Size = UDim2.new(0, 0, self.sliderFill.Size.Y.Scale, 0)
				self.CurrentValue = getText(self, snap(self, clamped / self.lineSize)) -- inferred equivalent call

				if self.TargetTextLabel then
					self.TargetTextLabel.Text = formatNumber(self.CurrentValue) -- inferred equivalent call
				end
			end
		end)
	end)

	local function update(p: number)
		local v = tonumber(self.TargetTextBox.Text)

		if p then
			v = p
			self.TargetTextBox.Text = formatNumber(v) -- inferred equivalent call
		end

		if v then
			self.CurrentValue = math.min(math.max(self.min, v), self.max)
			self.TargetTextBox.Text = formatNumber(self.CurrentValue) -- inferred equivalent call

			local xScale = (self.CurrentValue - self.min) / (self.max - self.min)
			self.sliderMarker.Position = UDim2.new(xScale, 0, self.sliderMarker.Position.Y.Scale, 0)
			self.sliderFill.Size = UDim2.new(xScale, 0, self.sliderFill.Size.Y.Scale, 0)
		end
	end

	self.TargetTextBox.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			update()
			self.InteractionEnded:Fire(self.CurrentValue)
		end
	end)

	update()

	return update
end

return SliderModule