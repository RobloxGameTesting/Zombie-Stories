local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)

local ModifierIcons = {}

local function isMobile() -- 5 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getChapterIconSize(): number -- 2 equivalent calls inferred from this helper
	if isMobile() then -- inferred equivalent call
		return 48
	end
	return 64
end

local function getItemsPerRow(x): number -- 1 equivalent call inferred from this helper
	if isMobile() then -- inferred equivalent call
		return 2
	end
	local chapterIconSize = getChapterIconSize() -- inferred equivalent call
	local rounded = math.floor(x / (chapterIconSize + 8))
	return if rounded < 1 then 1 else rounded
end

local function getGroupLabelTextSize(): number -- 1 equivalent call inferred from this helper
	if isMobile() then -- inferred equivalent call
		return 10
	end
	return 12
end

local function getQueueIconSize(value: number?, x): number
	value = value or 1
	x = x or 100
	local v = if isMobile() then 44 else 64 -- inferred equivalent call
	local rounded = math.floor(v * 0.5)

	if value <= 4 then
		return v
	end

	local v2 = math.floor(x / (v + 2))

	if v2 < 1 then v2 = 1 end

	local rounded2 = math.ceil(value / v2)

	if rounded2 > 2 then
		local clamped = math.max(0.5, 2 / rounded2)
		local rounded3 = math.floor(v * clamped)
		return math.max(rounded, rounded3)
	end

	return v
end

local function getQueueTemplateIconSize(len, x): number -- 1 equivalent call inferred from this helper
	local queueIconSize = getQueueIconSize(len, x)
	return math.floor(queueIconSize * 0.5)
end

local namesByGrouping = {}
local list = {}
local list2 = {}

local function fireSelectionChanged(p, grouping)
	for _, callback in ipairs(list) do
		task.spawn(callback, p, grouping)
	end
end

function ModifierIcons.onSelectionChanged(p)
	table.insert(list, p)
end

local function setGroupSelection(grouping, name)
	if namesByGrouping[grouping] == name then
		namesByGrouping[grouping] = nil
		fireSelectionChanged(nil, grouping)
	else
		namesByGrouping[grouping] = name
		fireSelectionChanged(name, grouping)
	end

	for _, item in ipairs(list2) do
		if item.group == grouping then
			item.refreshFn()
		end
	end
end

function ModifierIcons.getSelectionState()
	return table.clone(namesByGrouping)
end

function ModifierIcons.getSelectedModifiers()
	local nameSet = {}

	for _, name in namesByGrouping do
		nameSet[name] = true
	end

	return nameSet
end

local function makeModifierButton(name, iconSize, p)
	p = p ~= false

	local modifierData = ModifierData[name]
	if not modifierData then
		warn("Missing modifier data for", name)
		return Instance.new("Frame")
	end

	local grouping = modifierData.Grouping or modifierData.Group
	local modifierIcon = ModifierUtil.GetModifierIcon(name) or ""
	local modifierStatText = ModifierUtil.GetModifierStatText(name)

	local instance = Instance.new(p and "ImageButton" or "ImageLabel")
	instance.Name = name
	instance.BackgroundTransparency = 1
	instance.Size = UDim2.fromOffset(iconSize, iconSize)
	instance.Image = modifierIcon
	instance.ScaleType = Enum.ScaleType.Fit
	instance.ZIndex = 10
	if p then
		instance.AutoButtonColor = false
	end

	if modifierStatText and modifierStatText ~= "" then
		local stat = Instance.new("TextLabel")
		stat.Name = "Stat"
		stat.BackgroundTransparency = 1
		stat.TextColor3 = Color3.fromRGB(255, 255, 255)
		stat.Font = Enum.Font.GothamBold
		stat.TextSize = math.max(12, iconSize * 0.35)
		stat.AnchorPoint = Vector2.new(0.5, 1)
		stat.Position = UDim2.fromScale(0.5, 1)
		stat.Size = UDim2.new(1, 0, 0, math.max(18, iconSize * 0.35))
		stat.Text = modifierStatText
		stat.ZIndex = 11
		stat.Parent = instance

		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = 2
		uiStroke.Color = Color3.fromRGB(0, 0, 0)
		uiStroke.Parent = stat
	end

	local uiStroke
	if p then
		uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = 2
		uiStroke.Color = Color3.fromRGB(80, 180, 255)
		uiStroke.Enabled = false
		uiStroke.Parent = instance
	end

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = instance

	local function refreshVisual()
		local name2 = namesByGrouping[grouping]
		local enabled = name2 == name

		if p and uiStroke then
			uiStroke.Enabled = enabled
		end

		local stat = instance:FindFirstChild("Stat")

		if name2 and not enabled then
			instance.ImageColor3 = Color3.fromRGB(120, 120, 120)
			instance.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
			if stat then
				stat.TextColor3 = Color3.fromRGB(150, 150, 150)
			end
		else
			instance.ImageColor3 = Color3.fromRGB(255, 255, 255)
			instance.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
			if stat then
				stat.TextColor3 = Color3.fromRGB(255, 255, 255)
			end
		end
	end

	if p then
		instance.MouseButton1Click:Connect(function()
			setGroupSelection(grouping, name)
		end)

		table.insert(list2, {
			button = instance,
			group = grouping,
			refreshFn = refreshVisual,
		})
	end

	ModifierTooltip.bindHover(instance, function()
		return modifierData
	end)

	refreshVisual()
	return instance
end

function ModifierIcons.populateChapterFrame(parent)
	for _, guiObject in ipairs(parent:GetChildren()) do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Name ~= "UIGridLayout"
			and guiObject.Name ~= "UIListLayout"
			and guiObject.Name ~= "UIPadding"
		then
			guiObject:Destroy()
		end
	end

	for i = #list2, 1, -1 do
		local item = list2[i]
		if not item.button.Parent or item.button.Parent == parent then
			table.remove(list2, i)
		end
	end

	local uiGridLayout = parent:FindFirstChildOfClass("UIGridLayout")
	if uiGridLayout then
		uiGridLayout:Destroy()
	end

	local uiListLayout = parent:FindFirstChildOfClass("UIListLayout")
	if uiListLayout then
		uiListLayout:Destroy()
	end

	if not parent:FindFirstChild("UIPadding") then
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingLeft = UDim.new(0, 4)
		uiPadding.PaddingRight = UDim.new(0, 4)
		uiPadding.PaddingTop = UDim.new(0, 4)
		uiPadding.PaddingBottom = UDim.new(0, 4)
		uiPadding.Parent = parent
	end

	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout2.Padding = UDim.new(0, 12)
	uiListLayout2.Parent = parent

	local valuesByKey = {}
	local groupings = {}

	for k, modifierData in pairs(ModifierData) do
		if
			type(modifierData) == "table"
			and k ~= "GroupingIcons"
			and k:sub(1, 1) ~= "_"
			and ModifierUtil.IsAvailable(k)
		then
			local grouping = modifierData.Grouping or "Other"
			if not valuesByKey[grouping] then
				valuesByKey[grouping] = {}
				table.insert(groupings, grouping)
			end
			table.insert(valuesByKey[grouping], k)
		end
	end

	local layoutOrder = 1
	local yOffset = 0
	for _, name in ipairs(groupings) do
		local list = valuesByKey[name]
		if #list > 0 then
			local chapterIconSize = getChapterIconSize() -- inferred equivalent call
			local itemsPerRow = getItemsPerRow(parent.AbsoluteSize.X) -- inferred equivalent call
			local rounded = math.ceil(#list / itemsPerRow)
			local yOffset2 = 25 + rounded * (chapterIconSize + 8)

			local frame = Instance.new("Frame")
			frame.Name = name
			frame.LayoutOrder = layoutOrder
			frame.BackgroundTransparency = 1
			frame.Size = UDim2.new(1, 0, 0, yOffset2)
			frame.ZIndex = 9
			frame.Parent = parent

			local groupLabel = Instance.new("TextLabel")
			groupLabel.Name = "GroupLabel"
			groupLabel.BackgroundTransparency = 1
			groupLabel.Font = Enum.Font.GothamBold
			groupLabel.TextSize = getGroupLabelTextSize() -- inferred equivalent call
			groupLabel.TextColor3 = Color3.fromRGB(200, 200, 200)

			groupLabel.Text = name:gsub("([a-z])([A-Z])", "%1 %2")

			groupLabel.Size = UDim2.new(1, 0, 0, 20)
			groupLabel.Position = UDim2.fromOffset(0, 0)
			groupLabel.TextXAlignment = Enum.TextXAlignment.Left
			groupLabel.ZIndex = 10
			groupLabel.Parent = frame

			local modifiersContainer = Instance.new("Frame")
			modifiersContainer.Name = "ModifiersContainer"
			modifiersContainer.BackgroundTransparency = 1
			modifiersContainer.Size = UDim2.new(1, 0, 1, -25)
			modifiersContainer.Position = UDim2.fromOffset(0, 25)
			modifiersContainer.ZIndex = 9
			modifiersContainer.Parent = frame

			local uiGridLayout2 = Instance.new("UIGridLayout")
			uiGridLayout2.CellSize = UDim2.fromOffset(chapterIconSize, chapterIconSize)
			uiGridLayout2.CellPadding = UDim2.fromOffset(8, 8)
			uiGridLayout2.SortOrder = Enum.SortOrder.LayoutOrder
			if isMobile() then -- inferred equivalent call
				uiGridLayout2.FillDirectionMaxCells = 2
			end

			uiGridLayout2.Parent = modifiersContainer

			table.sort(list, function(a, b): boolean
				local modifierData = ModifierData[a]
				local modifierData2 = ModifierData[b]
				return (modifierData and modifierData.ZBucksMultiplier or 0) > (modifierData2 and modifierData2.ZBucksMultiplier or 0)
			end)

			for layoutOrder2, name2 in ipairs(list) do
				local modifierButton = makeModifierButton(name2, chapterIconSize, true)
				modifierButton.LayoutOrder = layoutOrder2
				modifierButton.Parent = modifiersContainer
			end

			yOffset = yOffset + yOffset2 + (layoutOrder > 1 and 12 or 0)
			layoutOrder += 1
		end
	end

	parent.CanvasSize = UDim2.fromOffset(0, yOffset)

	local sum = 0
	for _, value in pairs(valuesByKey) do
		sum += #value
	end
end

function ModifierIcons.attachToQueueTemplate(instance, list)
	list = list or {}

	local storyImage = instance:FindFirstChild("StoryImage")
	if not storyImage then return end
	storyImage = storyImage:FindFirstChild("Thumb")
	if not storyImage then return end

	local modifiersFrame = storyImage:FindFirstChild("ModifiersFrame")
	if not modifiersFrame then
		modifiersFrame = Instance.new("Frame")
		modifiersFrame.Name = "ModifiersFrame"
		modifiersFrame.BackgroundTransparency = 1

		modifiersFrame.Size = UDim2.new(1, 0, 1, 0)
		modifiersFrame.Position = UDim2.new(0, 0, 0, 0)
		modifiersFrame.Parent = storyImage
		modifiersFrame.ClipsDescendants = true
	end

	for _, guiObject in ipairs(modifiersFrame:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Name ~= "UIGridLayout" and guiObject.Name ~= "UIListLayout" then
			guiObject:Destroy()
		end
	end

	local uiListLayout = modifiersFrame:FindFirstChildOfClass("UIListLayout")
	if uiListLayout then uiListLayout:Destroy() end
	local uiGridLayout = modifiersFrame:FindFirstChildOfClass("UIGridLayout")
	if uiGridLayout then uiGridLayout:Destroy() end

	local x = storyImage.AbsoluteSize.X > 0 and storyImage.AbsoluteSize.X or 100
	local queueIconSize = getQueueIconSize(#list, x)
	local uiGridLayout2 = Instance.new("UIGridLayout")
	uiGridLayout2.CellSize = UDim2.fromOffset(queueIconSize, queueIconSize)
	uiGridLayout2.CellPadding = UDim2.fromOffset(2, 2)
	uiGridLayout2.FillDirection = Enum.FillDirection.Horizontal
	uiGridLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiGridLayout2.VerticalAlignment = Enum.VerticalAlignment.Bottom
	uiGridLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout2.StartCorner = Enum.StartCorner.BottomLeft

	local x2 = storyImage.AbsoluteSize.X
	if x2 > 0 then
		local rounded = math.floor(x2 / (queueIconSize + 2))
		uiGridLayout2.FillDirectionMaxCells = math.max(1, rounded)
	end

	uiGridLayout2.Parent = modifiersFrame

	for layoutOrder, name in ipairs(list) do
		local modifierButton = makeModifierButton(name, queueIconSize, false)

		local stat = modifierButton:FindFirstChild("Stat")
		if stat then
			stat.Visible = false
		end
		modifierButton.LayoutOrder = layoutOrder
		modifierButton.Parent = modifiersFrame
	end
end

function ModifierIcons.attachToQueueStoryInfo(queueFrame, list)
	list = list or {}

	local frame = queueFrame.Name == "InnerFrame" and queueFrame or queueFrame:FindFirstChild("InnerFrame")
	if not frame then
		return
	end

	local storyInfo = frame:FindFirstChild("StoryInfo")
	if not storyInfo then
		return
	end

	local thumb = storyInfo:FindFirstChild("Thumb")
	if not thumb then
		return
	end

	local modifiersFrame = thumb:FindFirstChild("ModifiersFrame")
	if not modifiersFrame then
		modifiersFrame = Instance.new("Frame")
		modifiersFrame.Name = "ModifiersFrame"
		modifiersFrame.BackgroundTransparency = 1

		modifiersFrame.Size = UDim2.new(1, 0, 1, 0)
		modifiersFrame.Position = UDim2.new(0, 0, 0, 0)
		modifiersFrame.Parent = thumb
		modifiersFrame.ClipsDescendants = true
	end

	for _, guiObject in ipairs(modifiersFrame:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Name ~= "UIGridLayout" and guiObject.Name ~= "UIListLayout" then
			guiObject:Destroy()
		end
	end

	local uiListLayout = modifiersFrame:FindFirstChildOfClass("UIListLayout")
	if uiListLayout then uiListLayout:Destroy() end
	local uiGridLayout = modifiersFrame:FindFirstChildOfClass("UIGridLayout")
	if uiGridLayout then uiGridLayout:Destroy() end

	local x = thumb.AbsoluteSize.X > 0 and thumb.AbsoluteSize.X or 100
	local queueTemplateIconSize = getQueueTemplateIconSize(#list, x) -- inferred equivalent call
	local uiGridLayout2 = Instance.new("UIGridLayout")
	uiGridLayout2.CellSize = UDim2.fromOffset(queueTemplateIconSize, queueTemplateIconSize)
	uiGridLayout2.CellPadding = UDim2.fromOffset(2, 2)
	uiGridLayout2.FillDirection = Enum.FillDirection.Horizontal
	uiGridLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiGridLayout2.VerticalAlignment = Enum.VerticalAlignment.Bottom
	uiGridLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout2.StartCorner = Enum.StartCorner.BottomLeft

	local x2 = thumb.AbsoluteSize.X
	if x2 > 0 then
		local rounded = math.floor(x2 / (queueTemplateIconSize + 2))
		uiGridLayout2.FillDirectionMaxCells = math.max(1, rounded)
	end

	uiGridLayout2.Parent = modifiersFrame

	for layoutOrder, name in ipairs(list) do
		local modifierButton = makeModifierButton(name, queueTemplateIconSize, false)

		local stat = modifierButton:FindFirstChild("Stat")
		if stat then
			stat.Visible = false
		end
		modifierButton.LayoutOrder = layoutOrder
		modifierButton.Parent = modifiersFrame
	end
end

function ModifierIcons.init()
	ModifierTooltip.init()
end

function ModifierIcons.testQueueStoryInfo()
	local uiElements = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("UIElements")
	local queueFrame = uiElements:WaitForChild("Queue"):WaitForChild("QueueFrame")
	local list = { "TripleZombies", "FastZombies" }
	ModifierIcons.attachToQueueStoryInfo(queueFrame, list)
end

function ModifierIcons.sendSelectionUpdate(_) end

function ModifierIcons.onServerModifierStates(_) end

return ModifierIcons