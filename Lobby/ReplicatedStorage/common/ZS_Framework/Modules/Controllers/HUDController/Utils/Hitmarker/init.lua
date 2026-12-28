local SoundService = game:GetService("SoundService")

local Hitmarker = {}

local HitMarkLense = script:WaitForChild("HitMarkLense")
local hitmarker = HitMarkLense:WaitForChild("Crosshair"):WaitForChild("Hitmarker")

HitMarkLense.Parent = game.Players.LocalPlayer.PlayerGui

local SpriteClip = require(script:WaitForChild("SpriteClip"))
local TweenService = game:GetService("TweenService")

local spriteClip = SpriteClip.new()
spriteClip.InheritSpriteSheet = true
spriteClip.SpriteSizePixel = Vector2.new(1024 / 3, 1024 / 3)
spriteClip.SpriteCountX = 3
spriteClip.SpriteCount = 9
spriteClip.FrameRate = 60
spriteClip.CurrentFrame = 9
spriteClip.Looped = false

local instance, tween

function Hitmarker:Init(p)
	instance = p
	spriteClip.Adornee = instance:WaitForChild("Crosshair"):WaitForChild("SpriteLabel")
	tween = TweenService:Create(
		instance.Crosshair.ArmorIcon,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ ImageTransparency = 1 }
	)
end

function Hitmarker:UpdateLense(instance2)
	if instance2 and instance2.Parent then
		spriteClip.Adornee.Parent = hitmarker
		HitMarkLense.Enabled = true
		local position = instance2.Position
		instance2 = instance2:FindFirstAncestorWhichIsA("Part")
		local vector2 = Vector2.new(position.X.Scale, position.Y.Scale)
		local _size = instance2.Size
		local cframe = instance2.CFrame
			* CFrame.new(
				-(instance2.Size.X / 2) + instance2.Size.X * vector2.X,
				instance2.Size.Y / 2 - instance2.Size.Y * vector2.Y,
				0
			)
		local screenPoint = workspace.Camera:WorldToScreenPoint(cframe.p)
		hitmarker.Position = UDim2.new(0, screenPoint.X, 0, screenPoint.Y)
	else
		spriteClip.Adornee.Parent = instance.Crosshair
		HitMarkLense.Enabled = false
	end
end

function Hitmarker:Emit(imageColor, kind: string, p)
	imageColor = imageColor or Color3.new(1, 1, 1)
	if kind == "HitArmor" then
		tween:Cancel()
		instance.Crosshair.ArmorIcon.Image = "rbxassetid://9021696258"
		instance.Crosshair.ArmorIcon.ImageTransparency = -2
		instance.Crosshair.ArmorIcon.ImageColor3 = Color3.new(1, 1, 1)
		tween:Play()

		local hitarmorClone = script.Parent.Parent.Resources.hitarmor:Clone()
		hitarmorClone.TimePosition = 0.08
		hitarmorClone.Parent = SoundService
		hitarmorClone:Play()
		task.delay(5, function()
			hitarmorClone:Destroy()
		end)
	elseif kind == "BrokeArmor" then
		tween:Cancel()
		instance.Crosshair.ArmorIcon.Image = "rbxassetid://9021696096"
		instance.Crosshair.ArmorIcon.ImageColor3 = Color3.new(0, 0.65098, 1)
		instance.Crosshair.ArmorIcon.ImageTransparency = -2
		tween:Play()

		local breakarmorClone = script.Parent.Parent.Resources.breakarmor:Clone()
		breakarmorClone.TimePosition = 0.08
		breakarmorClone.Parent = SoundService
		breakarmorClone:Play()
		task.delay(5, function()
			breakarmorClone:Destroy()
		end)
	elseif not p or not p.dontDoSound then
		local hitmarkerClone = script.Parent.Parent.Resources.hitmarker:Clone()
		hitmarkerClone.Parent = SoundService
		hitmarkerClone:Play()
		task.delay(5, function()
			hitmarkerClone:Destroy()
		end)
	end

	if kind ~= "HitArmor" then
		spriteClip.Adornee.Visible = true
		spriteClip.Adornee.ImageColor3 = imageColor
		spriteClip:Play()
	end
end

return Hitmarker