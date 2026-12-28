local ReplyBox = {}
ReplyBox.__index = ReplyBox

local Modules = script.Parent.Parent.Modules
local Promise = require(Modules.Promise)
local Tween = require(Modules.Tween)
local Fade = require(Modules.Fade)
local TweenInfo = require(Modules.TweenInfo)

local function playAudio(p, volume: number?, parent) -- 1 equivalent call inferred from this helper
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. p
	sound.Volume = volume or 1
	sound.Parent = parent
	sound.Ended:Connect(function()
		sound:Destroy()
	end)

	sound:Play()
	return sound
end

function ReplyBox.new(p: string, parent)
	local compClone = script.Comp:Clone()
	compClone.Name = script.Name
	compClone.Container.Top.Title.Text = '<font face="Gotham" color="rgb(200,200,200)">Replying to </font>' .. p
	compClone.Parent = parent
	Fade:Set(compClone, 1)
	return setmetatable({
		_object = compClone,
		onDismiss = Instance.new("BindableEvent"),
		dismissed = false,
	}, ReplyBox)
end

function ReplyBox:dismiss(p)
	if self.dismissed then return end
	self.dismissed = true
	self.onDismiss:Fire(p)
	if p == false then
		Fade:Set(self._object, 1, TweenInfo.Linear(0.15))
		Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0.5, 0, 0.9, 0) })
		task.wait(0.3)
	else
		local sound = playAudio(6696815967, 0.5, self._object) -- inferred equivalent call
		Tween.new(self._object, TweenInfo.Back(1.2), {
			Position = UDim2.new(0.5, 0, 0, -36),
			AnchorPoint = Vector2.new(0.5, 1),
		})
		sound.Ended:Wait()
	end
	self._object:Destroy()
end

function ReplyBox:deploy()
	self._object.Visible = true
	self._object.Position = UDim2.new(0.5, 0, 0.7, 0)
	Tween.new(self._object, TweenInfo.Quint(0.3), { Position = UDim2.new(0.5, 0, 0.8, 0) })
	Fade:Set(self._object, 0, TweenInfo.Linear(0.15))

	self._object.Bottom.Primary.Button.MouseButton1Click:Connect(function()
		self:dismiss(self._object.Container.Body.Content.Text)
	end)

	self._object.Bottom.Dismiss.Button.MouseButton1Click:Connect(function()
		self:dismiss(false)
	end)
end

return ReplyBox