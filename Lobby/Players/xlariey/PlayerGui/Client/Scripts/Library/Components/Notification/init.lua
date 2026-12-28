local Notification = {}
Notification.__index = Notification
Notification.stopDismissing = false

local Modules = script.Parent.Parent.Modules
local Promise = require(Modules.Promise)
local Tween = require(Modules.Tween)
local Fade = require(Modules.Fade)
local TweenInfo = require(Modules.TweenInfo)

function Notification.new(text: string, text2: string, parent)
	local compClone = script.Comp:Clone()
	compClone.Name = script.Name
	compClone.Container.Top.Title.Text = text
	compClone.Container.UISizeConstraint.MaxSize = Vector2.new(math.huge, 120)
	compClone.Container.Body.Content.Text = text2
	compClone.Parent = parent
	Fade:Set(compClone, 1)
	return setmetatable({
		_object = compClone,
		onDismiss = Instance.new("BindableEvent"),
		dismissed = false,
	}, Notification)
end

function Notification:dismiss(p)
	if self.dismissed or Notification.stopDismissing then return end
	self.dismissed = true
	self.onDismiss:Fire(p)
	Fade:Set(self._object.Container, 1, TweenInfo.Linear(0.15))
	Tween.new(self._object.Container, TweenInfo.Quint(0.3), { Position = UDim2.new(1, 0, 0, 0) })
	task.wait(0.3)
	self._object:Destroy()
end

function Notification:deploy()
	self._object.Visible = true
	self._object.Container.Position = UDim2.new(1, 0, 0, 0)

	Tween.new(self._object.Container, TweenInfo.Quint(0.3), { Position = UDim2.new(0, 0, 0, 0) })
	Fade:Set(self._object.Container, 0, TweenInfo.Linear(0.15))

	self._object.Container.MouseButton1Click:Connect(function()
		self:dismiss(true)
	end)

	self._object.Container.Top.Exit.Button.MouseButton1Click:Connect(function()
		self:dismiss(false)
	end)
end

return Notification