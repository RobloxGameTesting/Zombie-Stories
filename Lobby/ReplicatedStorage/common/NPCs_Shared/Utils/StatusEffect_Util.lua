local RunService = game:GetService("RunService")

local StatusCore = require(game.ReplicatedStorage.common.StatusCore)
local statusEffectLibrary = require(game.ReplicatedStorage.common.statusEffectLibrary)

local StatusEffectUtil = {}

function StatusEffectUtil.ApplyEffect(p, p2: string, options)
	options = options or {}
	local effect = p2 or options.Effect
	if not effect then
		warn("[StatusEffect_Util] ApplyEffect called without an effect name")
		return
	end

	return StatusCore.apply(p, {
		Effect = effect,
		Potency = options.StartPotency or options.Potency,
		Duration = options.Duration,
		Source = options.Owner,
		WepID = options.wepID,
		StackMode = options.StackMode,

		DamagePerPotency = options.DamagePerPotency,
		DamagePerTick = options.DamagePerTick,
		TickRate = options.TickRate,
	})
end

function StatusEffectUtil.RemoveEffect(path, p: string)
	StatusCore.remove(path, p)
end

function StatusEffectUtil.GetStatusEffect(p: string)
	return StatusCore.getEffectClass(p)
end

function StatusEffectUtil.GetStage(name: string, potency: number?)
	local entry = statusEffectLibrary[name]
	local stages = entry and entry.Stages
	local stage
	if stages and potency then
		for _, stage2 in stages do
			if stage2.From <= potency then
				stage = stage2
			end
		end
	end
	return stage
end

function StatusEffectUtil.GetDisplay(name: string, potency: number?)
	local entry = statusEffectLibrary[name]
	local stage = StatusEffectUtil.GetStage(name, potency)
	if not entry or not stage then
		return entry
	end
	return {
		Name = stage.DisplayName or entry.Name,
		Icon = stage.Icon or entry.Icon,
		Description = stage.Description or entry.Description,
		Color = stage.Color or entry.Color,
	}
end

local function iconImage(icon) -- 2 equivalent calls inferred from this helper
	icon = tostring(icon or "")
	return if icon:match("^%d+$") then "rbxassetid://" .. icon else icon
end

local function refreshText(object, potency, timer) -- 2 equivalent calls inferred from this helper
	local timeLeft = object:TimeLeft()
	if potency then
		potency.Text = tostring(if object.CountIsTimer and timeLeft ~= math.huge then math.ceil(timeLeft) else object.Potency)
	end
	if timer then
		timer.Text = timeLeft == math.huge and "" or tostring(math.ceil(timeLeft))
	end
end

local function expiryTransparency(value: number): number -- 1 equivalent call inferred from this helper
	local remaining = 1 - math.clamp(value, 0, 1)
	if remaining <= 0 then
		return 0
	end

	local sum = remaining * 3 + remaining * 7 * remaining / 2
	local v = (1 - math.cos(sum * 2 * math.pi)) / 2

	local v2 = remaining ^ 4
	return (v2 + (1 - v2) * v) * 0.8
end

local function refreshFade(object, imageLabel, potency) -- 2 equivalent calls inferred from this helper
	local expiryTransparency2 = expiryTransparency(object:TimeLeft()) -- inferred equivalent call
	imageLabel.ImageTransparency = expiryTransparency2
	potency.TextTransparency = expiryTransparency2
	potency.TextStrokeTransparency = expiryTransparency2
end

local function createIconLabel(object, value: string?)
	value = value or "default"
	local iconLabels = object._iconLabels
	if not iconLabels then
		iconLabels = {}
		object._iconLabels = iconLabels
	end
	local iconLabel = iconLabels[value]
	if iconLabel and iconLabel.Parent then
		return iconLabel
	end

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = object.Name
	local lastStage = StatusEffectUtil.GetStage(object.Name, object.Potency)
	imageLabel.Image = iconImage(lastStage and lastStage.Icon or object.Icon) -- inferred equivalent call
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundTransparency = 1
	imageLabel.BorderSizePixel = 0
	imageLabel.Size = UDim2.fromScale(0.65, 0.65)

	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.Parent = imageLabel

	local timer = Instance.new("TextLabel")
	timer.Name = "Timer"
	timer.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
	timer.TextColor3 = Color3.fromRGB(255, 255, 255)
	timer.TextScaled = true
	timer.TextStrokeTransparency = 0
	timer.AnchorPoint = Vector2.new(0, 1)
	timer.BackgroundTransparency = 1
	timer.BorderSizePixel = 0
	timer.Position = UDim2.fromScale(0, 1.15)
	timer.Size = UDim2.fromScale(0.45, 0.45)
	timer.Visible = false
	timer.Parent = imageLabel

	local potency = Instance.new("TextLabel")
	potency.Name = "Potency"
	potency.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold)
	potency.TextColor3 = Color3.fromRGB(255, 255, 255)
	potency.TextScaled = true
	potency.TextStrokeTransparency = 0
	potency.AnchorPoint = Vector2.new(1, 1)
	potency.BackgroundTransparency = 1
	potency.BorderSizePixel = 0
	potency.Position = UDim2.fromScale(1, 1.15)
	potency.Size = UDim2.fromScale(0.5, 0.5)
	potency.Visible = object.ShowPotency ~= false and not (lastStage and lastStage.ShowPotency == false)
	potency.Parent = imageLabel
	refreshText(object, potency, timer) -- inferred equivalent call
	refreshFade(object, imageLabel, potency) -- inferred equivalent call

	local elapsed = 0
	local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		if imageLabel.Parent then
			refreshFade(object, imageLabel, potency) -- inferred equivalent call
		end
		elapsed += dt
		if elapsed >= 0.1 then
			elapsed = 0
			if imageLabel.Parent then
				refreshText(object, potency, timer) -- inferred equivalent call

				local stage = StatusEffectUtil.GetStage(object.Name, object.Potency)
				if stage ~= lastStage then
					lastStage = stage
					local display = StatusEffectUtil.GetDisplay(object.Name, object.Potency)
					imageLabel.Image = iconImage(display and display.Icon or object.Icon) -- inferred equivalent call
					potency.Visible = object.ShowPotency ~= false and not (stage and stage.ShowPotency == false)
					potency.Visible = object.ShowPotency ~= false and not (stage and stage.ShowPotency == false)

					if imageLabel.Image == "" and display and display.Color then
						imageLabel.BackgroundColor3 = display.Color
					end
				end
			end
		end
	end)
	object:AddCleanup(heartbeatConnection)
	object:AddCleanup(imageLabel)

	imageLabel.Destroying:Once(function()
		heartbeatConnection:Disconnect()
	end)

	iconLabels[value] = imageLabel
	return imageLabel
end

function StatusEffectUtil.GetIconLabel(object, value)
	return createIconLabel(object, value)
end

function StatusEffectUtil.BindIconFrame(object, parent)
	local layoutOrder = 0
	local function addIcon(data)
		if data.HideStatus then
			return
		end
		local child = parent:FindFirstChild(data.Name)
		if child then
			child:Destroy()
		end
		layoutOrder += 1
		local iconLabel = createIconLabel(data, parent)
		iconLabel.LayoutOrder = layoutOrder
		if iconLabel.Image == "" then
			local display = StatusEffectUtil.GetDisplay(data.Name, data.Potency)
			iconLabel.BackgroundColor3 = display and display.Color or Color3.fromRGB(200, 200, 200)
			iconLabel.BackgroundTransparency = 0.25
			local uiCorner = Instance.new("UICorner")
			uiCorner.CornerRadius = UDim.new(0.2, 0)
			uiCorner.Parent = iconLabel
		end
		iconLabel.Parent = parent
	end

	for _, data in object:GetAll() do
		addIcon(data)
	end

	return object.Changed:Connect(function(kind: string, _: string, data)
		if kind == "Apply" and data then
			addIcon(data)
		end
	end)
end

function StatusEffectUtil.CreateIconRow(p: number)
	local status = Instance.new("Frame")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.BorderSizePixel = 0
	status.Size = UDim2.new(1, 0, 0, p)

	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.CellSize = UDim2.fromOffset(p, p)

	uiGridLayout.CellPadding = UDim2.fromOffset(math.ceil(p / 3), 0)
	uiGridLayout.FillDirection = Enum.FillDirection.Horizontal
	uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.Parent = status

	return status
end

function StatusEffectUtil.BindModelIconFrame(instance, instance2)
	task.spawn(function()
		local NPCRegistry = require(game.ReplicatedStorage.common.NPCRegistry)
		local endTime = os.clock() + 300
		local patchUID = instance:GetAttribute("PatchUID")
		while patchUID == nil do
			if os.clock() > endTime or not instance:IsDescendantOf(game) or not instance2:IsDescendantOf(game) then
				return
			end
			task.wait(0.25)
			patchUID = instance:GetAttribute("PatchUID")
		end

		local result = NPCRegistry:WaitForNPC(patchUID, math.max(1, endTime - os.clock()))
		local containerFor = result and StatusCore.containerFor(result)
		if containerFor and instance2:IsDescendantOf(game) then
			StatusEffectUtil.BindIconFrame(containerFor, instance2)
		end
	end)
end

return StatusEffectUtil