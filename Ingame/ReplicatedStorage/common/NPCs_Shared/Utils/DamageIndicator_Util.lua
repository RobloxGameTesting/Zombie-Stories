local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")

local PartCache = require(ReplicatedStorage.common.PartCache)
local Settings = require("@game/ReplicatedStorage/common/Settings")
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek

local partCache

local udim = UDim2.fromScale(5, 1.5)

local ratio = udim.X.Scale / udim.Y.Scale

local DamageIndicatorUtil = {}
local v = 0
local displays = {}

local function initializeCache()
	if peek(Settings.Graphics.DisplayDamageIndicators) and not partCache then
		local damagePart = npcs_Shared.Resources.Misc.DamagePart

		local billboardGui = damagePart:FindFirstChildWhichIsA("BillboardGui", true)
		billboardGui.Size = udim
		billboardGui.DistanceLowerLimit = 10
		billboardGui.DistanceUpperLimit = 30
		billboardGui.MaxDistance = 250

		local damageText = billboardGui:FindFirstChild("DamageText", true)
		damageText.AnchorPoint = Vector2.new(0.5, 0.5)
		damageText.Position = UDim2.fromScale(0.5, 0.5)

		if not damageText:FindFirstChild("StatusIcon") then
			local statusIcon = Instance.new("ImageLabel")
			statusIcon.Name = "StatusIcon"
			statusIcon.BackgroundTransparency = 1
			statusIcon.ImageTransparency = 1
			statusIcon.AnchorPoint = Vector2.new(1, 0.5)
			statusIcon.Size = UDim2.fromScale(0, 0.9)
			statusIcon.Visible = false
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
			uiAspectRatioConstraint.Parent = statusIcon
			statusIcon.Parent = damageText
		end

		partCache = PartCache.new(damagePart, 100, workspace.Ignore)
	end
end

function DamageIndicatorUtil.Init()
	initializeCache()
end

function DamageIndicatorUtil.Display(data, p: number, p2)
	if not partCache or not peek(Settings.Graphics.DisplayDamageIndicators) then
		return
	end

	local position = data.Position

	local start = string.find(data.Name, "Head")

	local part = partCache:GetPart()
	local damageText = part:FindFirstChild("DamageText", true)
	local state = { Label = damageText, Active = true }

	damageText.Text = string.format("%.2f", p)

	damageText.TextTransparency = 1
	damageText.TextStrokeTransparency = 1

	local v = 0.5
	if p2 then
		damageText.TextColor3 = p2.Color or Color3.fromRGB(255, 255, 255)
	elseif start then
		v = 0.62
		damageText.TextColor3 = Color3.fromRGB(255, 71, 71)
	else
		damageText.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	local statusIcon = damageText:FindFirstChild("StatusIcon")
	local icon = p2 and p2.Icon
	local visible = icon ~= nil and icon ~= ""
	statusIcon.Visible = visible
	statusIcon.ImageTransparency = 1
	if visible then
		statusIcon.Image = icon
		local v2 = #damageText.Text * 0.5 / ratio / 2
		statusIcon.Position = UDim2.fromScale(0.5 - v2 - 0.02, 0.5)
	end
	local v2 = v * 1.4
	damageText.Size = UDim2.fromScale(v2, v2)
	part.Position = position

	local rightVector = workspace.CurrentCamera.CFrame.RightVector
	local sign = if math.random() < 0.5 then -1 else 1
	local sum = math.max(data.Size.X, data.Size.Z) / 2 + 1 + math.random() * 0.8
	local vector3 = Vector3.new(0, 0.8 + math.random() * 0.8, 0)

	local position2 = position + rightVector * (sign * sum) + vector3

	TweenService:Create(
		part,
		TweenInfo.new(0.78, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Position = position2 }
	):Play()

	TweenService:Create(
		damageText,
		TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.08),
		{ Size = UDim2.fromScale(v, v) }
	):Play()

	local tween = TweenService:Create(
		damageText,
		TweenInfo.new(0.08),
		{ TextTransparency = 0, TextStrokeTransparency = 0 }
	)
	tween:Play()
	if visible then
		TweenService:Create(statusIcon, TweenInfo.new(0.08), { ImageTransparency = 0 }):Play()
	end
	tween.Completed:Connect(function(_)
		task.wait(0.45)
		local tween = TweenService:Create(
			damageText,
			TweenInfo.new(0.25),
			{ TextTransparency = 1, TextStrokeTransparency = 1 }
		)
		tween:Play()
		if visible then
			TweenService:Create(statusIcon, TweenInfo.new(0.25), { ImageTransparency = 1 }):Play()
		end
		tween.Completed:Wait()

		state.Active = false
		partCache:ReturnPart(part)
	end)
	return state
end

function DamageIndicatorUtil.Predict(data, p: number)
	v = v % 2147483647 + 1
	local v2 = v
	local display = DamageIndicatorUtil.Display(data, p)
	if display then
		displays[v2] = display
		task.delay(4, function()
			if displays[v2] == display then
				displays[v2] = nil
			end
		end)
	end
	return v2
end

function DamageIndicatorUtil.Confirm(key: number, p: number)
	local display = displays[key]
	displays[key] = nil

	if display and display.Active then
		display.Label.Text = string.format("%.2f", p)
	end
end

return DamageIndicatorUtil