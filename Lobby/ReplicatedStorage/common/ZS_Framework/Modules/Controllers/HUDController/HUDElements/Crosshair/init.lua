local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local CrosshairUI = script:WaitForChild("CrosshairUI")
local HitMarkLense = script:WaitForChild("HitMarkLense")
local Hitmarker = HitMarkLense:WaitForChild("Crosshair"):WaitForChild("Hitmarker")

require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local SpriteClip = require(script:WaitForChild("SpriteClip"))
local LocalPlayerController = require(script.Parent.Parent.Parent:WaitForChild("LocalPlayerController"))
local CursorRecoilUtil = require(
	script.Parent.Parent.Parent.Parent:WaitForChild("Utils"):WaitForChild("CursorRecoilUtil")
)
local RaycastUtil = require(script.Parent.Parent.Parent.Parent:WaitForChild("Utils"):WaitForChild("RaycastUtil"))

local tween = TweenService:Create(
	CrosshairUI.Crosshair.ArmorIcon,
	TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
	{ ImageTransparency = 1 }
)
local vectors = {
	[CrosshairUI:WaitForChild("Crosshair"):WaitForChild("A")] = Vector2.new(0, -1),
	[CrosshairUI.Crosshair:WaitForChild("B")] = Vector2.new(0, 1),
	[CrosshairUI.Crosshair:WaitForChild("C")] = Vector2.new(-1, 0),
	[CrosshairUI.Crosshair:WaitForChild("D")] = Vector2.new(1, 0),
}

local color = Color3.fromRGB(255, 70, 70)

local ghostCrosshair = Instance.new("Frame")
ghostCrosshair.Name = "GhostCrosshair"
ghostCrosshair.BackgroundTransparency = 1
ghostCrosshair.Size = UDim2.fromOffset(0, 0)
ghostCrosshair.Visible = false

for instance in vectors do
	local clone = instance:Clone()
	clone.Position = UDim2.fromOffset(0, 0)
	clone.Visible = true
	clone.Frame.BackgroundTransparency = 0.7
	clone.Parent = ghostCrosshair
end

local crossOut = Instance.new("Frame")
crossOut.Name = "CrossOut"
crossOut.AnchorPoint = Vector2.new(0.5, 0.5)
crossOut.Size = UDim2.fromOffset(20, 20)
crossOut.BackgroundTransparency = 1
crossOut.Parent = ghostCrosshair

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0.5, 0)
uiCorner.Parent = crossOut
local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness = 2
uiStroke.Color = color
uiStroke.Transparency = 0.5
uiStroke.Parent = crossOut

local slash = Instance.new("Frame")
slash.Name = "Slash"
slash.AnchorPoint = Vector2.new(0.5, 0.5)
slash.Position = UDim2.fromScale(0.5, 0.5)
slash.Size = UDim2.new(0, 2, 1, 0)
slash.Rotation = 45
slash.BorderSizePixel = 0
slash.BackgroundColor3 = color
slash.BackgroundTransparency = 0.5
slash.Parent = crossOut

ghostCrosshair.Parent = CrosshairUI

local spriteClip = SpriteClip.new()
spriteClip.InheritSpriteSheet = true
spriteClip.SpriteSizePixel = Vector2.new(1024 / 3, 1024 / 3)
spriteClip.SpriteCountX = 3
spriteClip.SpriteCount = 9
spriteClip.FrameRate = 60
spriteClip.CurrentFrame = 9
spriteClip.Looped = false

CrosshairUI.Parent = game.Players.LocalPlayer.PlayerGui
HitMarkLense.Parent = game.Players.LocalPlayer.PlayerGui
spriteClip.Adornee = CrosshairUI:WaitForChild("Crosshair"):WaitForChild("SpriteLabel")

CrosshairUI.Crosshair.Visible = false
CrosshairUI.NoWeaponCursor.Visible = false

local Crosshair = {}
Crosshair.IsShowing = true
local currentType = "dot"

function Crosshair:Show()
	Crosshair.IsShowing = true
	CrosshairUI.Enabled = true
end

function Crosshair:Hide()
	Crosshair.IsShowing = false
	CrosshairUI.Enabled = false
end

function Crosshair:SetType(kind: string)
	currentType = kind
	if kind == "cross" then
		CrosshairUI.Crosshair.Visible = true
		CrosshairUI.NoWeaponCursor.Visible = false
	elseif kind == "dot" then
		CrosshairUI.Crosshair.Visible = false
		ghostCrosshair.Visible = false

		CrosshairUI.NoWeaponCursor.Visible = not LocalPlayerController.ThirdPerson
	end
end

function Crosshair:SetCrossVisible(visible: boolean)
	for guiObject, _ in vectors do
		guiObject.Visible = visible
	end
end

function Crosshair:UpdateCrosshairColor(backgroundColor: Color3)
	for k, _ in vectors do
		k.Frame.BackgroundColor3 = backgroundColor
	end
end

function Crosshair:UpdateCrosshair(data, vector)
	local visible = true
	local crosshairRecoil = CursorRecoilUtil.crosshairRecoil
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local v = crosshairRecoil.X * viewportSize.X
	local v2 = -crosshairRecoil.Y * viewportSize.Y

	local udim = UDim2.new(0.5, vector.X + v, 0.5, vector.Y + v2)

	local flag = false
	local shotObstruction, worldPoint = RaycastUtil.GetShotObstruction(crosshairRecoil)
	if shotObstruction and worldPoint then
		local currentCamera = workspace.CurrentCamera
		local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(shotObstruction)
		local viewportPoint2 = currentCamera:WorldToViewportPoint(worldPoint)
		if onScreen then
			flag = true
			v += viewportPoint.X - viewportPoint2.X
			v2 += viewportPoint.Y - viewportPoint2.Y
		end
	end

	CrosshairUI.Crosshair.Position = UDim2.new(0.5, vector.X + v, 0.5, vector.Y + v2)
	ghostCrosshair.Position = udim
	ghostCrosshair.Visible = flag and CrosshairUI.Crosshair.Visible
	if data.ReloadingTime and not data.Reloaded then
		visible = false
		CrosshairUI.Crosshair.ReloadIcon.Visible = true
		CrosshairUI.Crosshair.ReloadIcon.ImageTransparency = math.sin(os.clock() * 10) / 2.5 + 0.4
	else
		CrosshairUI.Crosshair.ReloadIcon.Visible = false
	end
	for guiObject, _ in vectors do
		guiObject.Visible = visible
	end
	local inaccuracy = data.Inaccuracy
	for k, vector_2 in vectors do
		k.Position = UDim2.new(0, vector_2.X * inaccuracy, 0, vector_2.Y * inaccuracy)
	end
end

function Crosshair:HitmarkerUpdateLense(instance)
	if instance and instance.Parent then
		spriteClip.Adornee.Parent = Hitmarker
		HitMarkLense.Enabled = true
		local position = instance.Position
		instance = instance:FindFirstAncestorWhichIsA("Part")
		local vector2 = Vector2.new(position.X.Scale, position.Y.Scale)
		local _size = instance.Size
		local cframe = instance.CFrame
			* CFrame.new(
				-(instance.Size.X / 2) + instance.Size.X * vector2.X,
				instance.Size.Y / 2 - instance.Size.Y * vector2.Y,
				0
			)
		local screenPoint = workspace.Camera:WorldToScreenPoint(cframe.p)
		Hitmarker.Position = UDim2.new(0, screenPoint.X, 0, screenPoint.Y)
	else
		spriteClip.Adornee.Parent = CrosshairUI.Crosshair
		HitMarkLense.Enabled = false
	end
end

local function playSoundRandom(instance)
	local v = instance.PlaybackSpeed * 100
	local playbackSpeed = math.random(v - 5, v + 5) / 100
	instance.PlaybackSpeed = playbackSpeed

	instance.Parent = SoundService
	instance:Play()
	task.delay(5, function()
		instance:Destroy()
	end)
end

function Crosshair:EmitHitmarker(imageColor, kind: string, p)
	imageColor = imageColor or Color3.new(1, 1, 1)
	if kind == "HitArmor" then
		tween:Cancel()
		CrosshairUI.Crosshair.ArmorIcon.Image = "rbxassetid://9021696258"
		CrosshairUI.Crosshair.ArmorIcon.ImageTransparency = -2
		CrosshairUI.Crosshair.ArmorIcon.ImageColor3 = Color3.new(1, 1, 1)
		tween:Play()

		local hitarmorClone = script.Parent.Parent.Resources.hitarmor:Clone()
		hitarmorClone.Volume = 1

		playSoundRandom(hitarmorClone)
	elseif kind == "BrokeArmor" then
		tween:Cancel()
		CrosshairUI.Crosshair.ArmorIcon.Image = "rbxassetid://9021696096"
		CrosshairUI.Crosshair.ArmorIcon.ImageColor3 = Color3.new(0, 0.65098, 1)
		CrosshairUI.Crosshair.ArmorIcon.ImageTransparency = -2
		tween:Play()

		local breakarmorClone = script.Parent.Parent.Resources.breakarmor:Clone()
		breakarmorClone.Volume = 4.5

		playSoundRandom(breakarmorClone)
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

LocalPlayerController.ThirdPersonChanged:Connect(function(_: boolean)
	Crosshair:SetType(currentType)
end)

task.defer(function()
	if LocalPlayerController.CurrentWeapon then
		Crosshair:SetType("cross")
	else
		Crosshair:SetType("dot")
	end
end)

return Crosshair