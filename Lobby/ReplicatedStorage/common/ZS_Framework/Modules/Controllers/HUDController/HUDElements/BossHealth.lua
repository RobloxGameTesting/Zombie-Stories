local TweenService = game:GetService("TweenService")
local bossHealth = script:WaitForChild("BossHealth")
local mainFrame = bossHealth:WaitForChild("MainFrame")
local template = mainFrame:WaitForChild("Template")
local common = game.ReplicatedStorage.common

require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local NPCRegistry = require(common:WaitForChild("NPCRegistry"))
local StatusEffect_Util = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/StatusEffect_Util")

local color = Color3.fromRGB(255, 120, 120)
local color2 = Color3.fromRGB(255, 162, 2)
local color3 = Color3.fromRGB(120, 255, 120)

local color4 = Color3.fromRGB(255, 210, 60)

bossHealth.Parent = game.Players.LocalPlayer.PlayerGui

local v = {
	VALUE_GAP = 4,
	FADE_TIME = 0.2,
	OUTLINE_COLOR = Color3.fromRGB(14, 33, 50),
}

local status = template:FindFirstChild("Status")
if status then
	status.AnchorPoint = Vector2.new(0, 1)
	status.Position = UDim2.new(0, 0, 0.65, 0)
	status.Size = UDim2.new(0.25, 0, 0.65, 0)
	for _, child in status:GetChildren() do
		if child:IsA("UIGridLayout") or child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 4)
	uiListLayout.Parent = status

	local uiSizeConstraint = Instance.new("UISizeConstraint")
	uiSizeConstraint.MinSize = Vector2.new(0, 16)
	uiSizeConstraint.Parent = status
end

function v.setValueText(instance, valueText)
	local text = string.format(valueText.BarValueFormat, math.round(valueText.Potency or 0))
	instance.Text = text

	local valueAspect = instance:FindFirstChild("ValueAspect")
	valueAspect.AspectRatio = math.max(1, #text * 0.55)
	local entryAspect = instance.Parent and instance.Parent:FindFirstChild("EntryAspect")
	if entryAspect then
		entryAspect.AspectRatio = (instance.Parent:FindFirstChildWhichIsA("ImageLabel") and 1 or 0)
			+ valueAspect.AspectRatio
			+ 0.4
	end
end

function v.buildValueLabel(object)
	local nameLabel = template:FindFirstChild("NameLabel")
	local value

	if nameLabel then
		value = nameLabel:Clone()
		for _, child in value:GetChildren() do
			if not child:IsA("UIStroke") and not child:IsA("UITextSizeConstraint") then
				child:Destroy()
			end
		end
	else
		value = Instance.new("TextLabel")
		value.BackgroundTransparency = 1
		value.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold)
	end
	value.Name = "Value"
	value.AnchorPoint = Vector2.new(0, 0)
	value.Position = UDim2.new(0, 0, 0, 0)
	value.Size = UDim2.new(1, 0, 1, 0)
	value.AutomaticSize = Enum.AutomaticSize.None
	value.LayoutOrder = 2
	value.Visible = true
	value.TextScaled = true
	value.TextXAlignment = Enum.TextXAlignment.Left
	value.TextYAlignment = Enum.TextYAlignment.Center
	value.TextColor3 = object.BarValueColor or Color3.new(1, 1, 1)

	value.TextStrokeColor3 = v.OUTLINE_COLOR
	value.TextStrokeTransparency = 0
	for _, uiStroke in value:GetChildren() do
		if uiStroke:IsA("UIStroke") then
			uiStroke.Color = v.OUTLINE_COLOR
			uiStroke.Transparency = 0
		end
	end
	local valueAspect = Instance.new("UIAspectRatioConstraint")
	valueAspect.Name = "ValueAspect"
	valueAspect.Parent = value
	return value
end

function v.buildEntry(object, p)
	local icon = tostring(object.Icon or "")
	if not object.BarValueFormat then
		local iconLabel = StatusEffect_Util.GetIconLabel(object, p)
		iconLabel.Size = UDim2.new(1, 0, 1, 0)
		return iconLabel
	end

	local frame = Instance.new("Frame")
	frame.Name = object.Name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(1, 0, 1, 0)
	local entryAspect = Instance.new("UIAspectRatioConstraint")
	entryAspect.Name = "EntryAspect"
	entryAspect.Parent = frame
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, v.VALUE_GAP)
	uiListLayout.Parent = frame

	if icon ~= "" then
		local iconLabel = StatusEffect_Util.GetIconLabel(object, p)
		iconLabel.Size = UDim2.new(1, 0, 1, 0)
		iconLabel.LayoutOrder = 1
		iconLabel.Parent = frame
	end
	local valueLabel = v.buildValueLabel(object)
	valueLabel.Parent = frame
	v.setValueText(valueLabel, object)
	object:AddCleanup(frame)

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.6
	uiScale.Parent = frame
	valueLabel.TextTransparency = 1
	valueLabel.TextStrokeTransparency = 1
	local tweenInfo = TweenInfo.new(v.FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(uiScale, tweenInfo, { Scale = 1 }):Play()
	TweenService:Create(valueLabel, tweenInfo, { TextTransparency = 0, TextStrokeTransparency = 0 }):Play()
	for _, uiStroke in valueLabel:GetChildren() do
		if uiStroke:IsA("UIStroke") then
			uiStroke.Transparency = 1
			TweenService:Create(uiStroke, tweenInfo, { Transparency = 0 }):Play()
		end
	end

	return frame
end

function v.add(parent, object)
	local child = parent:FindFirstChild(object.Name)
	if child then
		child:Destroy()
	end
	v.buildEntry(object, parent).Parent = parent
end

local object
local currentGuiObject

local function setupTooltips()
	local common = game.ReplicatedStorage.common
	local richText = common:FindFirstChild("RichText")
	local tooltipController = richText and richText:FindFirstChild("TooltipController")
	if not tooltipController or not common:FindFirstChild("statusEffectLibrary") then
		return
	end

	local tooltipOverlay = Instance.new("Frame")
	tooltipOverlay.Name = "TooltipOverlay"
	tooltipOverlay.BackgroundTransparency = 1
	tooltipOverlay.BorderSizePixel = 0
	tooltipOverlay.Active = false
	tooltipOverlay.Position = UDim2.fromOffset(8, 8)
	tooltipOverlay.Size = UDim2.new(1, -16, 1, -16)
	tooltipOverlay.ZIndex = 100
	tooltipOverlay.Parent = bossHealth

	object = require(tooltipController).new(mainFrame, {
		TooltipOverlay = tooltipOverlay,
		TooltipZIndex = 101,
	})
end

local success, result = pcall(setupTooltips)
if not success then
	object = nil
	warn("[BossHealth] Status tooltips unavailable: " .. tostring(result))
end

local function bindTooltip(guiObject, p)
	if not object or not guiObject:IsA("GuiObject") then
		return
	end

	guiObject.MouseEnter:Connect(function()
		local currentEffect = p.CurrentEffects and p.CurrentEffects[guiObject.Name]
		local display = StatusEffect_Util.GetDisplay(guiObject.Name, currentEffect and currentEffect.Potency)
		if not display or not display.Description or display.Description == "" then
			return
		end
		currentGuiObject = guiObject
		object:Show({
			Button = guiObject,
			Tooltip = display.Description,
			Title = display.Name or guiObject.Name,
			Image = if display.Icon ~= "" then display.Icon else nil,
			Color = display.Color,
		})
	end)
	guiObject.MouseLeave:Connect(function()
		if currentGuiObject == guiObject then
			currentGuiObject = nil
			object:Hide()
		end
	end)
end

local BossHealth = {}
BossHealth.IsShowing = false
local dict = {}

function BossHealth:Show()
	BossHealth.IsShowing = true
	mainFrame:TweenPosition(UDim2.new(0.5, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.5, true)
end

function BossHealth:Hide()
	BossHealth.IsShowing = false
	mainFrame:TweenPosition(UDim2.new(0.5, 0, -0.5, -36), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.5, true)
end

local values = {}

local function isGone(p, key: number): boolean -- 2 equivalent calls inferred from this helper
	return p.IsDead == true or p._Destroyed == true or NPCRegistry:GetNPC(key) ~= p
end

function BossHealth:AddBoss(key: number, text: string?)
	if values[key] or dict[key] then
		return
	end
	local v2 = { removed = false }
	dict[key] = v2
	local result = NPCRegistry:WaitForNPC(key)
	if result == nil then
		dict[key] = nil
		return
	end
	task.defer(function()
		dict[key] = nil

		if v2.removed or values[key] or result.new == nil and not result.IsCompat or isGone(result, key) then -- inferred equivalent call
			return
		end

		text = if text ~= nil then text else result.Name
		local maxHP = result.MaxHP

		local clone = template:Clone()
		local bar = clone:WaitForChild("HealthBar"):WaitForChild("Bar")
		local status = clone:WaitForChild("Status")
		clone.Name = "Boss_" .. tostring(key)
		clone.Visible = true
		clone.NameLabel.Text = text
		local connections = {}
		if result.BossBarWidthScale then
			local y = clone.Size.Y
			clone.Size = UDim2.new(result.BossBarWidthScale, 0, y.Scale, y.Offset)

			local uiSizeConstraint = Instance.new("UISizeConstraint")
			local function updateWidthLimit() -- 1 equivalent call inferred from this helper
				uiSizeConstraint.MaxSize = Vector2.new(math.floor(bossHealth.AbsoluteSize.X / 3), math.huge)
			end
			table.insert(connections, bossHealth:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateWidthLimit))
			updateWidthLimit() -- inferred equivalent call
			uiSizeConstraint.Parent = clone
		end
		clone.Parent = mainFrame

		if object then
			status.ChildAdded:Connect(function(child)
				bindTooltip(child, result)
			end)
			status.ChildRemoved:Connect(function(child)
				if object and child == currentGuiObject then
					currentGuiObject = nil
					object:Hide()
				end
			end)
		end

		if result.CurrentEffects then
			for _, currentEffect in result.CurrentEffects do
				v.add(status, currentEffect)
			end
		end

		local function updateHealth(health: number)
			local xScale = math.max(health / maxHP, 0)
			bar:TweenSize(UDim2.new(xScale, 0, 1, 0), nil, nil, 0.25, true)
			if xScale > 0.6 then
				bar.BackgroundColor3 = color3
			elseif xScale > 0.3 then
				bar.BackgroundColor3 = color2
			else
				bar.BackgroundColor3 = color
			end
		end
		local function updateStatus(kind: string, valueText)
			if kind == "Apply" then
				v.add(status, valueText)
			elseif kind == "Update" and valueText and valueText.BarValueFormat then
				local child = status:FindFirstChild(valueText.Name)
				local value = child and child:FindFirstChild("Value")
				if value then
					v.setValueText(value, valueText)
				end
			end
		end

		local function remove() -- 2 equivalent calls inferred from this helper
			if values[key] ~= remove then
				return
			end
			values[key] = nil
			for _, connection in connections do
				connection:Disconnect()
			end
			clone:Destroy()
		end
		values[key] = remove

		if result.StaggerChanged then
			local staggerLine = Instance.new("Frame")
			staggerLine.Name = "StaggerLine"
			staggerLine.AnchorPoint = Vector2.new(0, 1)
			staggerLine.Position = UDim2.fromScale(0, 1)
			staggerLine.Size = UDim2.fromScale(result.StaggerFraction or 0, 0.2)
			staggerLine.BackgroundColor3 = color4
			staggerLine.BorderSizePixel = 0
			staggerLine.ZIndex = bar.ZIndex + 1
			local uiSizeConstraint = Instance.new("UISizeConstraint")
			uiSizeConstraint.MinSize = Vector2.new(0, 3)
			uiSizeConstraint.Parent = staggerLine
			staggerLine.Parent = bar.Parent

			local staggerChangedConnection = result.StaggerChanged:Connect(function(value: number, value2: number?)
				TweenService:Create(staggerLine, TweenInfo.new(value2 or 0, Enum.EasingStyle.Linear), {
					Size = UDim2.fromScale(math.clamp(value, 0, 1), 0.2),
				}):Play()
			end)
			table.insert(connections, staggerChangedConnection)
		end

		table.insert(connections, result.HealthChanged:Connect(updateHealth))
		table.insert(connections, result.StatusUpdated:Connect(updateStatus))

		table.insert(connections, result.Died:Connect(remove))
		table.insert(connections, result.Destroyed:Connect(remove))
		table.insert(
			connections,
			NPCRegistry.NPCRemoved:Connect(function(p)
				if p == result then
					remove() -- inferred equivalent call
				end
			end)
		)

		updateHealth(result.HP)

		if isGone(result, key) then -- inferred equivalent call
			remove() -- inferred equivalent call
		end
	end)
end

function BossHealth:RemoveBoss(key: number)
	local entry = dict[key]
	if entry then
		entry.removed = true
	end
	local value = values[key]
	if value then
		value()
	end
end

return BossHealth