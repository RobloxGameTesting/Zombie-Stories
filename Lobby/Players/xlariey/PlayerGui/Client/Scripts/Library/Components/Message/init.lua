local Message = {}
Message.__index = Message

local Modules = script.Parent.Parent.Modules
local Promise = require(Modules.Promise)
local Tween = require(Modules.Tween)
local Fade = require(Modules.Fade)
local TweenInfo = require(Modules.TweenInfo)

function Message.new(p: string, text: string, value: number?, parent)
	local compClone = script.Comp:Clone()
	compClone.Name = script.Name
	compClone.Top.Title.Text = '<font face="Gotham" color="rgb(200,200,200)">Message from </font>' .. p
	compClone.Content.Text = text
	compClone.Top.Time.Text = value or 10
	compClone.Parent = parent
	Fade:Set(compClone, 1)
	return setmetatable({
		_object = compClone,
		interval = value or 10,
		dismissed = false,
	}, Message)
end

function Message:dismiss()
	if self.dismissed then return end
	self.payload:cancel()
	self.dismissed = true
	Fade:Set(self._object, 1, TweenInfo.Linear(0.15))
	Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0, 0, 0.6, 0) })
	task.wait(0.3)
	self._object:Destroy()
end

function Message:payload()
	self.payload = Promise.new(function(resolve, reject)
		if self.dismissed then reject("Object is already dismissed.") end
		for i = self.interval, 0, -1 do
			self._object.Top.Time.Text = i .. "s"
			task.wait(1)
		end

		resolve()
	end)

	return self.payload
end

function Message:deploy()
	self._object.Visible = true
	self._object.Position = UDim2.new(0, 0, 0.4, 0)
	Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0, 0, 0.5, 0) })
	Fade:Set(self._object, 0, TweenInfo.Linear(0.15))
	self:payload():andThen(function()
		self:dismiss()
	end):catch(function(message)
		warn(message)
	end)

	self._object.Top.Exit.Button.MouseButton1Click:Connect(function()
		self:dismiss()
	end)
end

return Message