local LocalPlayer = game.Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local HurtOverlay = {}

local Overlay = script.Parent:WaitForChild("Overlay")
Overlay.Parent = PlayerGui

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")

HurtOverlay.MaxHP = 100

local lastSuppressed = false

local function OverlayHandler(x)
	local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	if x <= 99 then
		local tween = TweenService:Create(Overlay.HurtOverlay, tweenInfo, { ImageTransparency = x / HurtOverlay.MaxHP })
		tween:Play()
	else
		local tween = TweenService:Create(Overlay.HurtOverlay, tweenInfo, { ImageTransparency = 1 })
		tween:Play()
	end

	task.delay(8, function()
		local health = PlayerHandler:GetHealth(LocalPlayer) or 0
		if health <= x or health == 100 or health == 0 then
			local tween = TweenService:Create(
				Overlay.HurtOverlay,
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ ImageTransparency = 1 }
			)
			tween:Play()
		end
	end)
end

function HurtOverlay.SetSuppressed(suppressed: boolean)
	if lastSuppressed == suppressed then
		return
	end
	lastSuppressed = suppressed
	if suppressed then
		Overlay.HurtOverlay.ImageTransparency = 1
	else
		OverlayHandler(PlayerHandler:GetHealth(LocalPlayer) or HurtOverlay.MaxHP)
	end
end

function HurtOverlay.PulseHeal()
	local overlayClone = Overlay:Clone()
	overlayClone.HealOverlay.ImageTransparency = 0
	overlayClone.HealOverlay.Size = UDim2.new(1.2, 0, 1.2, 0)

	overlayClone.HurtOverlay:Destroy()
	overlayClone.Parent = PlayerGui

	overlayClone.HealOverlay:TweenSize(UDim2.new(1, 0, 1, 0), "Out", "Quad", 0.75, true)

	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(overlayClone.HealOverlay, tweenInfo, { ImageTransparency = 1 })
	tween:Play()

	task.wait(1.1)
	overlayClone:Destroy()
end

function HurtOverlay.Healed(p)
	if lastSuppressed then
		return
	end
	OverlayHandler(p)
	HurtOverlay.PulseHeal()
end

function HurtOverlay.DamageTaken(p, kind: string)
	if lastSuppressed then
		return
	end
	OverlayHandler(p)

	if kind ~= "Bleed" then
		local overlayClone = Overlay:Clone()
		overlayClone.HurtOverlay.ImageTransparency = 0
		overlayClone.HurtOverlay.Size = UDim2.new(1.2, 0, 1.2, 0)
		Overlay.HurtOverlay.Size = UDim2.new(1.2, 0, 1.2, 0)

		overlayClone.HealOverlay:Destroy()
		overlayClone.Parent = PlayerGui

		overlayClone.HurtOverlay:TweenSize(UDim2.new(1, 0, 1, 0), "Out", "Quad", 0.75, true)
		Overlay.HurtOverlay:TweenSize(UDim2.new(1, 0, 1, 0), "Out", "Quad", 0.75, true)

		local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(overlayClone.HurtOverlay, tweenInfo, { ImageTransparency = 1 })
		tween:Play()

		local children = overlayClone.sfx:GetChildren()
		local child = children[math.random(1, #children)]
		child:Play()

		task.wait(1.1)
		overlayClone:Destroy()
	end
end

return HurtOverlay