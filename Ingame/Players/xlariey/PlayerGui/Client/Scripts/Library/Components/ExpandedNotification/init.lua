local ExpandedNotification = {}
ExpandedNotification.__index = ExpandedNotification

local Modules = script.Parent.Parent.Modules
local ReplyBox = require("./ReplyBox")
local Promise = require(Modules.Promise)
local Tween = require(Modules.Tween)
local Fade = require(Modules.Fade)
local TweenInfo = require(Modules.TweenInfo)

function ExpandedNotification.new(p: string, text: string, parent)
	local compClone = script.Comp:Clone()
	compClone.Name = script.Name
	compClone.Container.Top.Title.Text = '<font face="Gotham" color="rgb(200,200,200)">Message from </font>' .. p
	compClone.Container.Body.Content.Text = text
	compClone.Parent = parent
	Fade:Set(compClone, 1)
	return setmetatable({
		_object = compClone,
		_args = { p, text },
		onDismiss = Instance.new("BindableEvent"),
		dismissed = false,
	}, ExpandedNotification)
end

function ExpandedNotification:dismiss(p)
	if self.dismissed then return end
	if self._object.Bottom.Primary.Content.Text ~= "Reply" or not p then
		self.dismissed = true
		self.onDismiss:Fire(p)
		Fade:Set(self._object, 1, TweenInfo.Linear(0.15))
		Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0.5, 0, 0.6, 0) })
		task.wait(0.3)
		self._object:Destroy()
	elseif self._object.Bottom.Primary.Content.Text == "Reply" then
		local replyBox = ReplyBox.new(self._args[1], self._object.Parent)
		replyBox:deploy()
		Tween.new(self._object, TweenInfo.Quint(0.3), {
			Position = UDim2.new(0.5, 0, 0.1, -36),
			AnchorPoint = Vector2.new(0.5, 0),
		})
		Fade:Set(self._object.Bottom, 1, TweenInfo.Linear(0.15))

		self.onDismiss:Fire(replyBox.onDismiss.Event:Wait())
		Fade:Set(self._object, 1, TweenInfo.Linear(0.15))
		Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0.5, 0, 0, -36) })
		task.wait(0.3)
		self._object:Destroy()
	end
end

function ExpandedNotification:deploy()
	self._object.Visible = true
	self._object.Position = UDim2.new(0.5, 0, 0.4, 0)
	Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0.5, 0, 0.5, 0) })
	Fade:Set(self._object, 0, TweenInfo.Linear(0.15))

	self._object.Bottom.Primary.Button.MouseButton1Click:Connect(function()
		self:dismiss(true)
	end)

	self._object.Bottom.Dismiss.Button.MouseButton1Click:Connect(function()
		self:dismiss(false)
	end)
end

return ExpandedNotification