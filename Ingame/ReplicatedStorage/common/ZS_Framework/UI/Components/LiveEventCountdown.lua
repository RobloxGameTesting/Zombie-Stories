local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local LiveEventCountdown = {}
LiveEventCountdown.__index = LiveEventCountdown

local function formatRemaining(timeLeft: number): string -- 1 equivalent call inferred from this helper
	timeLeft = math.max(0, math.ceil(timeLeft))
	local hours = math.floor(timeLeft / 3600)
	local minutes = math.floor(timeLeft % 3600 / 60)
	return string.format("%02d:%02d:%02d", hours, minutes, timeLeft % 60)
end

function LiveEventCountdown.new(parent, props)
	local self = setmetatable({}, LiveEventCountdown)
	self._deadline = tonumber(props and props.Deadline) or 0
	self._label = props and props.Label or "LIVE EVENT STARTS IN"
	self._message = nil
	self._adoptedTimer = props and props.TimerLabel

	if self._adoptedTimer then
		self._timerObject = self._adoptedTimer
		self._visibilityObjects = { self._adoptedTimer }
	else
		local liveEventCountdown = Instance.new("Frame")
		liveEventCountdown.Name = "LiveEventCountdown"
		liveEventCountdown.AnchorPoint = Vector2.new(0.5, 0)
		liveEventCountdown.Position = props and props.Position or UDim2.fromScale(0.5, 0.04)
		liveEventCountdown.Size = props and props.Size or UDim2.fromOffset(360, 92)
		liveEventCountdown.BackgroundColor3 = Theme.Menu.PanelDeep
		liveEventCountdown.BackgroundTransparency = 0.08
		liveEventCountdown.BorderSizePixel = 0
		liveEventCountdown.Parent = parent

		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, Theme.Menu.CornerRadius)
		uiCorner.Parent = liveEventCountdown

		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Color = Theme.Menu.Accent
		uiStroke.Thickness = Theme.Stroke.Medium
		uiStroke.Parent = liveEventCountdown

		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = Theme.Menu.Shade
		uiGradient.Rotation = Theme.Menu.ShadeRotation
		uiGradient.Parent = liveEventCountdown

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.new(1, -24, 0, 28)
		label.Position = UDim2.fromOffset(12, 10)
		label.BackgroundTransparency = 1
		label.Font = Theme.Menu.Fonts.Header
		label.Text = self._label
		label.TextColor3 = Theme.Menu.TextMuted
		label.TextScaled = true
		label.Parent = liveEventCountdown

		local timer = Instance.new("TextLabel")
		timer.Name = "Timer"
		timer.Size = UDim2.new(1, -24, 0, 42)
		timer.Position = UDim2.fromOffset(12, 40)
		timer.BackgroundTransparency = 1
		timer.Font = Theme.Menu.Fonts.Title
		timer.TextColor3 = Theme.Menu.Text
		timer.TextScaled = true
		timer.Parent = liveEventCountdown

		self._frame = liveEventCountdown
		self._labelObject = label
		self._timerObject = timer
		self._visibilityObjects = { liveEventCountdown }
	end
	self._lastSecond = nil
	self._connection = RunService.Heartbeat:Connect(function()
		if self._message then
			return
		end
		local timeLeft = math.max(0, self._deadline - Workspace:GetServerTimeNow())
		local lastSecond = math.ceil(timeLeft)
		if lastSecond ~= self._lastSecond then
			self._lastSecond = lastSecond
			self._timerObject.Text = if self._adoptedTimer
				then string.format("%s\n%s", self._label, formatRemaining(timeLeft))
				else formatRemaining(timeLeft) -- inferred equivalent call

			if not self._adoptedTimer then
				self._timerObject.TextColor3 =
					if timeLeft <= 60 then Theme.Colors.InsufficientFunds else Theme.Menu.Text
			end
		end
	end)

	return self
end

function LiveEventCountdown:SetDeadline(deadline: number)
	self._deadline = deadline
	self._message = nil
	self._lastSecond = nil
end

function LiveEventCountdown:SetLabel(label: string)
	self._label = label
	self._lastSecond = nil
	if self._labelObject then
		self._labelObject.Text = label
	end
end

function LiveEventCountdown:ShowMessage(message: string)
	self._message = message
	self._timerObject.Text = message
end

function LiveEventCountdown:SetVisible(visible: boolean)
	for _, visibilityObject in ipairs(self._visibilityObjects) do
		visibilityObject.Visible = visible
	end
end

function LiveEventCountdown:Destroy()
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	if self._frame then
		self._frame:Destroy()
		self._frame = nil
	end
end

return LiveEventCountdown