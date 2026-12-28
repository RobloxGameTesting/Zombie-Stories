local Hint = {}
Hint.__index = Hint

local Modules = script.Parent.Parent.Modules
local Promise = require(Modules.Promise)
local Tween = require(Modules.Tween)
local Fade = require(Modules.Fade)
local TweenInfo = require(Modules.TweenInfo)

function Hint.new(p: string, text: string, interval: number?, parent)
	local compClone = script.Comp:Clone()
	compClone.Name = script.Name
	compClone.Top.Title.Text = '<font face="Gotham" color="rgb(200,200,200)">Hint from </font>' .. p
	compClone.Content.Text = text
	compClone.Parent = parent
	Fade:Set(compClone, 1)
	return setmetatable({
		_object = compClone,
		interval = interval or 10,
		dismissed = false,
	}, Hint)
end

function Hint:dismiss()
	if self.dismissed then return end
	self.payload:cancel()
	self.dismissed = true
	Fade:Set(self._object, 1, TweenInfo.Linear(0.15))
	Tween.new(self._object, TweenInfo.Quint(0.3), {
		Position = UDim2.new(0, 0, 0, 0),
		AnchorPoint = Vector2.new(0, 0),
	})
	task.wait(0.3)
	self._object:Destroy()
end

function Hint:payload()
	self.payload = Promise.new(function(resolve, reject)
		if self.dismissed then reject("Object is already dismissed.") end
		local text = self._object.Top.Title.Text
		for i = self.interval, 0, -1 do
			self._object.Top.Title.Text = text .. " — dismissing in " .. i
			task.wait(1)
		end

		resolve()
	end)

	return self.payload
end

function Hint:deploy()
	self._object.Visible = true
	self._object.Position = UDim2.new(0, 0, 0, 0)
	Tween.new(self._object, TweenInfo.Quint(0.3), {
		Position = UDim2.new(0, 0, 0, -36),
		AnchorPoint = Vector2.new(0, 0),
	})
	Fade:Set(self._object, 0, TweenInfo.Linear(0.15))
	self:payload():andThen(function()
		self:dismiss()
	end):catch(function(message)
		warn(message)
	end)

	self._object.MouseButton1Click:Connect(function()
		self:dismiss()
	end)
end

return Hint