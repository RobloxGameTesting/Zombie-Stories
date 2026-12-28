local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)
local FullscreenMenus = LobbyUIFlags.FullscreenMenus
local lastValue = false
local cameraHandler = require(script.Parent.cameraHandler)

local LobbyMenuAmbience = {}

local set = {}
local dict = {}
local lastValue2 = false
local lobbyMenuAmbience
local backdrop
local uiGradient
local lobbyMenuBlur
local tween
local tween2
local uiGradientTween

local function isLowTier(): boolean -- 2 equivalent calls inferred from this helper
	return workspace:GetAttribute("LobbyQualityTiers") == true
		and Players.LocalPlayer:GetAttribute("ResolvedQualityTier") == "Low"
end

local function ensureInstances()
	if lobbyMenuAmbience then
		return
	end

	lobbyMenuAmbience = Instance.new("ScreenGui")
	lobbyMenuAmbience.Name = "LobbyMenuAmbience"
	lobbyMenuAmbience.DisplayOrder = -10
	lobbyMenuAmbience.IgnoreGuiInset = true
	if FullscreenMenus then
		lobbyMenuAmbience.ScreenInsets = Enum.ScreenInsets.None
	end
	lobbyMenuAmbience.ResetOnSpawn = false
	lobbyMenuAmbience.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	lobbyMenuAmbience.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(1, 1, 1)
	backdrop.BackgroundTransparency = 1
	backdrop.BorderSizePixel = 0
	backdrop.Parent = lobbyMenuAmbience

	uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 25
	uiGradient.Offset = if lastValue then Vector2.zero else Vector2.new(0, -1)
	uiGradient.Parent = backdrop

	lobbyMenuBlur = Lighting:FindFirstChild("LobbyMenuBlur")
	if not lobbyMenuBlur or not lobbyMenuBlur:IsA("BlurEffect") then
		lobbyMenuBlur = Instance.new("BlurEffect")
		lobbyMenuBlur.Name = "LobbyMenuBlur"
		lobbyMenuBlur.Size = 0
		lobbyMenuBlur.Enabled = false
		lobbyMenuBlur.Parent = Lighting
	end
end

local function cancelTweens() -- 2 equivalent calls inferred from this helper
	if tween then
		tween:Cancel()
	end
	if tween2 then
		tween2:Cancel()
	end
	if uiGradientTween then
		uiGradientTween:Cancel()
		uiGradientTween = nil
	end
end

local function setActive(p, p2, value)
	local v = FullscreenMenus
		and (set.PlayPanel or set.ShopPanel or set.SquadPanel or set.MorePanel or set.RankingsPanel or set.FastTravelPanel) == true

	if lastValue2 == p and lastValue == v and not value then
		return
	end
	lastValue = v
	lastValue2 = p
	ensureInstances()
	cancelTweens() -- inferred equivalent call
	if not value then cameraHandler.SetMenuZoom(p, p2) end
	local lowTier = isLowTier() -- inferred equivalent call
	if p then
		lobbyMenuAmbience.Enabled = next(dict) == nil
		uiGradient.Color = ColorSequence.new(
			if lastValue then Color3.fromRGB(10, 28, 46) else Color3.fromRGB(24, 58, 40),
			Theme.Menu.PanelInset
		)
		lobbyMenuBlur.Enabled = not lowTier and next(dict) == nil
		tween = TweenService:Create(
			backdrop,
			TweenInfo.new(if lastValue then 0.25 else 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = if lastValue then 0.12 else 0.55 }
		)
		tween2 = TweenService:Create(
			lobbyMenuBlur,
			TweenInfo.new(if lastValue then 0.25 else 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = if lowTier then 0 else 18 }
		)
		tween:Play()
		tween2:Play()

		uiGradient.Offset = if lastValue then Vector2.zero else Vector2.new(0, -1)
		if not lowTier and not lastValue then
			uiGradientTween = TweenService:Create(
				uiGradient,
				TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
				{ Offset = Vector2.new(0, 1) }
			)
			uiGradientTween:Play()
		end
	else
		tween = TweenService:Create(
			backdrop,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 1 }
		)
		tween2 = TweenService:Create(
			lobbyMenuBlur,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = 0 }
		)
		tween:Play()
		tween2:Play()
		tween.Completed:Once(function()
			if not lastValue2 then
				lobbyMenuAmbience.Enabled = false
			end
		end)
		tween2.Completed:Once(function()
			if not lastValue2 then
				lobbyMenuBlur.Enabled = false
			end
		end)
	end
end

local resolvedQualityTierChangedConnection = Players.LocalPlayer
	:GetAttributeChangedSignal("ResolvedQualityTier")
	:Connect(function()
		if lastValue2 then setActive(true, nil, true) end
	end)
script.Destroying:Connect(function()
	resolvedQualityTierChangedConnection:Disconnect()
	cancelTweens() -- inferred equivalent call
end)

function LobbyMenuAmbience.Push(key)
	set[key] = true
	setActive(next(set) ~= nil)
end

function LobbyMenuAmbience.Pop(key, p)
	set[key] = nil
	setActive(next(set) ~= nil, p)
end

function LobbyMenuAmbience.SetSuppressed(key, suppressed)
	dict[key] = if suppressed then true else nil
	if not lobbyMenuBlur then
		return
	end
	if next(dict) ~= nil then
		lobbyMenuAmbience.Enabled, lobbyMenuBlur.Enabled = false, false
	elseif lastValue2 then
		lobbyMenuAmbience.Enabled = true
		lobbyMenuBlur.Enabled = not isLowTier() -- inferred equivalent call
	end
end

return LobbyMenuAmbience