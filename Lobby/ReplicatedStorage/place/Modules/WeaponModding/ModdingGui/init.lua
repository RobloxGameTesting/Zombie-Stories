local ReplicatedStorage = game:GetService("ReplicatedStorage")
local sharedResources = ReplicatedStorage.common:WaitForChild("SharedResources")
local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local Sounds = script:WaitForChild("Sounds")
local Attachments = script:WaitForChild("Attachments")
local WeaponStats = Attachments:WaitForChild("WeaponStats")
local Exit = Attachments.Exit

local ProsCons = Attachments.ProsCons
local TextTemplate = ProsCons.Pros.List.TextTemplate
TextTemplate.Parent = nil

local prosClone = ProsCons.Pros:Clone()

local PurchaseMod = Attachments.PurchaseMod

local Nodes = Attachments:WaitForChild("Nodes")
local Template = Nodes:WaitForChild("Template")
Template.Parent = nil
Template.Visible = true

local attachments = Attachments.Attachments
local ScrollingFrame = attachments.ScrollingFrame
local Scrollbar = attachments.Scrollbar
local template = ScrollingFrame.Template
template.Parent = nil

local Progression = Attachments.Progression
local LevelLabel = Progression.LevelLabel
local FillSliceFrame = Progression.XPBarFrame.FillSliceFrame
local LowerXPLabel = Progression.XPBarFrame.LowerXPLabel
local UpperXPLabel = FillSliceFrame.UpperXPLabel

local WeaponModding = script.Parent.WeaponModding
local CurrentCamera = workspace.CurrentCamera
local common = game.ReplicatedStorage.common
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local dataRemote = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("DataRemote")
local place = game.ReplicatedStorage:FindFirstChild("place")
local redEvents = place and place:FindFirstChild("RedEvents")

local MiscFunctions = require(script.Parent:WaitForChild("MiscFunctions"))
local GuiTransparency = require(script:WaitForChild("GuiTransparency"))
local AttachmentSystem = require(sharedResources.Attachments:WaitForChild("AttachmentSystem"))
local AttachmentsRoot = require(sharedResources.Attachments.AttachmentSystem.AttachmentsRoot)
local AttachmentEntitlements = require(sharedResources.Attachments:WaitForChild("AttachmentEntitlements"))
local weaponStatsUI = require(script:WaitForChild("WeaponStatsUI"))(WeaponStats)
local WepConfig = require(ReplicatedStorage.common:WaitForChild("WepConfig"))
local ScrollBar = require(common.ScrollBar)
local ItemData = require(common.ItemData)
local LevelInfo = require(common:WaitForChild("LevelInfo"))
local Signal = require(common.Signal)
local DamageFalloffUtil = require(
	common:WaitForChild("NPCs_Shared"):WaitForChild("Utils"):WaitForChild("DamageFalloffUtil")
)
local PassiveInfo = require(script.Parent:WaitForChild("PassiveInfo"))
local AttachmentText = require(common:WaitForChild("RichText"):WaitForChild("AttachmentText"))

local drawLine = MiscFunctions.drawLine
local clickEvent = MiscFunctions.clickEvent

local valuesByKey = {}
local fn

local function awaitDress(object, p: string, instance)
	local success, result = object:timeout(10):await()
	if not success then
		warn("[WeaponModding] DressWeapon timed out or failed (" .. p .. "):\n" .. tostring(result))
	end
	if success and result and instance then
		fn(instance, result)
	end
	return success
end

local ModificationEvent = redEvents
	and redEvents:FindFirstChild("ModificationEvent")
	and require(redEvents.ModificationEvent)
local v
local v2 = false
local v3 = {}
local flag = false
local fn2

local fn3
local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local v4 = {}

local clones = {}
local list = {}
local scrollBars = {}
local clonesByName = {}
local list2 = {}
local v5

local dict = {}
local valuesByKey2 = {}
local dict2 = {}
local set = {}

local v6 = {}

local v7
local text
local v8
local imageButton

local copy

local isPassivesMode = false
local passiveInfos = {}
local connections = {}

local udim = UDim2.fromScale(0.99, 0.1)
local udim_2 = UDim2.fromScale(0.36, 0.54)

local color = Color3.fromRGB(143, 231, 255)

local flag2 = false
local v9

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("8f8f8f")),
	ColorSequenceKeypoint.new(0.4, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(1, Color3.fromHex("98ffa1")),
})
local colorSequence2 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("8f8f8f")),
	ColorSequenceKeypoint.new(0.4, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(1, Color3.fromHex("8fe7ff")),
})
local colorSequence3 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.53, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(1, Color3.new()),
})

local ModdingGui = {}

local clickEvent2 = clickEvent(Exit)
local signal = Signal.new()
clickEvent2:Connect(function()
	removePreviewAttachments()
	closePurchaseModPrompt()
	signal:Fire()
end)
ModdingGui.ExitPressed = signal

ModdingGui.OptionGroupChanged = Signal.new()

function ModdingGui.init() end

function ModdingGui.exitMod()
	Attachments.Parent = script
end

fn = function(instance, p)
	local globalParts = instance:FindFirstChild("GlobalParts")
	local partsByNodeID = {}
	for _, childName in { "BasePoints", "CustomPoints" } do
		local globalPart = globalParts and globalParts:FindFirstChild(childName)
		for _, part in if globalPart then globalPart:GetChildren() else {} do
			if part:IsA("BasePart") and p.RootMounts[part.Name] then
				local nodeID = v4:GetNodeIDFromName(part.Name)
				if nodeID then partsByNodeID[nodeID] = part end
			end
		end
	end
	for k, value in valuesByKey do
		if not partsByNodeID[k] then
			value.Destroy()
		end
	end
	for k, part in partsByNodeID do
		local value = valuesByKey[k]
		if not value then
			MakeGui(part, instance, k, v4, false)
			value = valuesByKey[k]
		end
		if value then
			value.SetPart(part)
			value.Refresh()
		end
	end
end

local function clearModdingFrames()
	for _, clone in clones do
		clone:Destroy()
	end
	for _, instance in list do
		instance:Destroy()
	end
	for _, scrollBar in scrollBars do
		scrollBar:Destroy()
	end
	table.clear(clones)
	table.clear(list)
	table.clear(scrollBars)
	table.clear(clonesByName)
	table.clear(valuesByKey)
	table.clear(list2)
end

local function clearPassivesUi()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, passiveInfo in passiveInfos do
		passiveInfo:Destroy()
	end
	table.clear(passiveInfos)
	WeaponStats.Visible = true
	Progression.Visible = true
end

function ModdingGui.isPassivesMode()
	return isPassivesMode
end

function ModdingGui.loadGui(p: string, instance, p2, options, flag3: boolean?, items)
	clearPassivesUi()
	isPassivesMode = false

	v3 = options or {}
	v2 = flag3 or false
	flag = false

	if v2 then
		v = {
			Progression = {
				ZBucks = 999999,
				Weapons = {},
			},
		}
	else
		local success = false
		local count = 0
		while not success and count < 3 do
			count += 1
			success = pcall(function()
				v = dataRemote:InvokeServer("GetData")
			end)
			if not success then
				task.wait(0.2)
			end
		end
		if not success or not v then
			v = {
				Progression = {
					ZBucks = 999999,
					Weapons = {},
				},
			}
			v2 = true
		end
	end

	text = p

	local itemId = ItemData:GetItemIdFromName(text)

	valuesByKey2 = {}
	dict2 = {}

	copy = deepCopy(WepConfig:GetWeaponConfig(p))

	weaponStatsUI:SetBaseStats(copy)
	weaponStatsUI:UpdateDisplay()

	local weapon = v.Progression.Weapons[itemId]
	local v10, v11 = 0, 0
	if weapon then
		v10 = weapon[1]
		v11 = weapon[2]
	end
	local requiredXp = LevelInfo:RequiredXp(v10)
	local text2 = ("%d/%d XP"):format(v11, requiredXp)
	LevelLabel.Text = "LEVEL " .. v10
	FillSliceFrame.Size = UDim2.new(v11 / requiredXp, 0, 1, 0)
	LowerXPLabel.Text = text2
	UpperXPLabel.Text = text2

	if p2 then
		v4 = p2
	else
		v4 = AttachmentsRoot.new(copy)
	end

	clearModdingFrames()

	v8 = nil
	v7 = nil
	dict = {}

	local globalParts = instance:FindFirstChild("GlobalParts")
	if globalParts then
		local basePoints = globalParts:FindFirstChild("BasePoints")
		if basePoints then
			local children = basePoints:GetChildren()

			for _, child in children do
				local nodeID = v4:GetNodeIDFromName(child.Name)
				MakeGui(child, instance, nodeID, v4, false)
			end

			if #children > 0 and instance.Parent then
				local item = list2[1]
				copy = deepCopy(WepConfig:GetWeaponConfig(instance.Name))

				awaitDress(
					AttachmentSystem.DressWeapon(
						instance.Name,
						v4,
						copy.AttachmentNodeData,
						instance,
						item,
						nil,
						next(valuesByKey2) ~= nil
					),
					"loadGui populate",
					instance
				)
				weaponStatsUI:UpdateStats(copy)
				weaponStatsUI:UpdateDisplay()
			end
		end
	end

	for k in v3 do
		local clone = clonesByName[k]
		if clone then clone.Visible = false end
	end

	v5 = items
	if items then
		fn2(instance)
		for k, item in items do
			fn3(k, item.members, instance)
		end
	end

	local displayName = v4:GetDisplayName(p)
	Attachments.Header.TextLabel.Text = string.upper(displayName) .. " ATTACHMENTS"

	setMode("Nodes")

	Attachments.Parent = PlayerGui
end

local function setPassiveCardName(imageButton, text: string)
	local textLine1 = imageButton:WaitForChild("TextLine1")
	local textLine2 = imageButton:WaitForChild("TextLine2")
	local product = CurrentCamera.ViewportSize.Y * attachments.Size.Y.Scale
	local product2 = product * template.Size.X.Scale * imageButton.Size.X.Scale
	local product3 = product * template.Size.Y.Scale * imageButton.Size.Y.Scale
	local rounded = math.floor(product2 * textLine1.Size.X.Scale)
	local y = math.floor(product3 * textLine1.Size.Y.Scale)

	local function getTextWidth(text: string) -- 2 equivalent calls inferred from this helper
		return TextService:GetTextSize(text, y, textLine1.Font, Vector2.new(math.huge, y)).X
	end

	local parts = string.split(trim(text), " ")
	if #parts > 1 and getTextWidth(text) > rounded then -- inferred equivalent call
		local clone = table.clone(parts)
		local count = #parts
		while getTextWidth(wordsToSentence(clone)) > rounded and count ~= 1 do -- inferred equivalent call
			table.remove(clone, count)
			count -= 1
		end
		for _ = 1, count do
			table.remove(parts, 1)
		end
		textLine1.Text = wordsToSentence(clone)
		textLine2.Text = wordsToSentence(parts)
	else
		textLine1.Text = ""
		textLine2.Text = text
	end
end

local function setPassiveCardIcon(imageButton, passiveCardIcon)
	local imageLabel = imageButton:WaitForChild("ImageLabel")
	local icon = passiveCardIcon.Icon or PassiveInfo.PLACEHOLDER_ICON
	if icon ~= "" then
		imageLabel.Image = icon
		imageLabel:WaitForChild("DropShadow").Image = icon
		return
	end
	imageLabel:WaitForChild("DropShadow").Image = ""
	local glyph = Instance.new("TextLabel")
	glyph.Name = "Glyph"
	glyph.BackgroundTransparency = 1
	glyph.Size = UDim2.fromScale(1, 1)
	glyph.Font = imageButton:WaitForChild("TextLine2").Font
	glyph.Text = PassiveInfo.GLYPH
	glyph.TextColor3 = color
	glyph.TextScaled = true
	glyph.ZIndex = imageLabel.ZIndex + 1
	glyph.Parent = imageLabel
end

function ModdingGui.loadPassives(text2: string, _, items)
	clearPassivesUi()
	clearModdingFrames()
	closePurchaseModPrompt()
	isPassivesMode = true
	v3 = {}
	valuesByKey2 = {}
	v8 = nil
	v7 = nil
	imageButton = nil
	text = text2
	local weaponConfig = WepConfig:GetWeaponConfig(text2)

	Nodes.Visible = false
	ProsCons.Visible = false
	WeaponStats.Visible = false
	Progression.Visible = false
	Attachments.Header.TextLabel.Text = string.upper(text2) .. " PASSIVES"

	local viewportSize = CurrentCamera.ViewportSize
	local textSize = math.clamp(math.round(math.min(viewportSize.X / 1280, viewportSize.Y / 720) * 14), 14, 100)
	local scaledTextSize = textSize / 14
	local yOffset = math.round(scaledTextSize * 24)
	local xOffset = math.round(scaledTextSize * 6)

	local passiveInfo = prosClone:Clone()
	passiveInfo.Name = "PassiveInfo"
	passiveInfo.AnchorPoint = Vector2.new(1, 0)
	passiveInfo.Position, passiveInfo.Size = udim, udim_2
	passiveInfo.ClipsDescendants, passiveInfo.Visible = true, true
	local list3 = passiveInfo:FindFirstChild("List")
	if list3 then
		list3:Destroy()
	end
	local header = passiveInfo:WaitForChild("Header")
	header.Size = UDim2.new(1, 0, 0, yOffset)
	header.Frame.BackgroundColor3 = color
	local textLabel = header:WaitForChild("TextLabel")
	local atEnd = Enum.TextTruncate.AtEnd
	textLabel.TextSize = textSize
	textLabel.TextTruncate = atEnd

	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.BackgroundTransparency, body.BorderSizePixel = 1, 0
	body.Position = UDim2.fromOffset(xOffset, yOffset + xOffset)
	body.Size = UDim2.new(1, -xOffset * 2, 1, -yOffset - xOffset * 2)
	body.CanvasSize, body.AutomaticCanvasSize = UDim2.fromOffset(0, 0), Enum.AutomaticSize.Y
	body.ScrollingDirection, body.ScrollBarThickness = Enum.ScrollingDirection.Y, 4
	body.ScrollBarImageColor3 = Color3.fromRGB(140, 140, 140)
	body.ClipsDescendants, body.Active = true, true
	body.ZIndex = passiveInfo.ZIndex + 1
	body.Parent = passiveInfo
	passiveInfo.Parent = Attachments
	table.insert(passiveInfos, passiveInfo)

	local function showPassive(item)
		textLabel.Text = string.upper(item.Name)
		body.CanvasPosition = Vector2.zero
		local description = body:FindFirstChild("Description")
		if description then
			description:Destroy()
		end
		local textTemplateDescription = TextTemplate:Clone()
		textTemplateDescription.Name, textTemplateDescription.Visible = "Description", true
		textTemplateDescription.AnchorPoint, textTemplateDescription.Position = Vector2.zero, UDim2.fromOffset(0, 0)
		textTemplateDescription.TextSize, textTemplateDescription.RichText = textSize, true
		textTemplateDescription.Size, textTemplateDescription.ZIndex = UDim2.new(1, -xOffset * 2, 0, textSize + 4), body.ZIndex
		textTemplateDescription.Parent = body
		AttachmentText(textTemplateDescription, item.Description, "", weaponConfig)
		local attachmentRichText = textTemplateDescription:FindFirstChild("AttachmentRichText")
		if attachmentRichText then
			attachmentRichText.Position, attachmentRichText.Size = UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0)
		end
	end

	local passives = ScrollingFrame:Clone()
	passives.Name, passives.Visible = "Passives", true
	local none = passives:FindFirstChild("NONE")
	if none then
		none:Destroy()
	end
	passives.Parent = attachments
	table.insert(list, passives)
	local scrollbarClone = Scrollbar:Clone()
	local scrollBar = ScrollBar.new(scrollbarClone, passives, "X")
	table.insert(scrollBars, scrollBar)
	scrollbarClone.Parent = attachments
	scrollBar:SetVisible(true)

	local uiListLayout = passives:WaitForChild("UIListLayout")
	local function updateCanvasSize() -- 1 equivalent call inferred from this helper
		passives.CanvasSize = UDim2.new(
			0,
			uiListLayout.AbsoluteContentSize.X - CurrentCamera.ViewportSize.Y * 0.01,
			0,
			0
		)
	end
	table.insert(connections, uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvasSize))

	local imageButtonsByLayoutOrder = {}
	local function selectPassive(key: number)
		local imageButton2 = imageButtonsByLayoutOrder[key]
		if imageButton == imageButton2 then
			return
		end
		if imageButton then
			setAttachmentButtonSelected(imageButton, false)
		end
		imageButton = imageButton2
		setAttachmentButtonSelected(imageButton2, true)
		Sounds.Att:GetChildren()[math.random(1, 3)]:Play()
		showPassive(items[key])
	end

	for layoutOrder, item in items do
		local clone = template:Clone()
		clone.Name = item.Name
		clone.LayoutOrder = layoutOrder
		clone.Visible = true
		local cloneImageButton = clone:WaitForChild("ImageButton")
		setPassiveCardIcon(cloneImageButton, item)
		setPassiveCardName(cloneImageButton, string.upper(item.Name))
		setSelectionFrameAppearance(cloneImageButton, "equip")
		cloneImageButton.SelectionFrame.SliceBottom.TextLabel.Text = ""
		clone.Parent = passives
		imageButtonsByLayoutOrder[layoutOrder] = cloneImageButton
		table.insert(connections, clickEvent(cloneImageButton):Connect(function()
			selectPassive(layoutOrder)
		end))
	end
	updateCanvasSize() -- inferred equivalent call

	attachments.Visible = true
	Attachments.Parent = PlayerGui
	selectPassive(1)
end

function ModdingGui.getAttached()
	local serialized = v4:Serialize()
	local itemId = ItemData:GetItemIdFromName(text)
	return serialized, itemId
end

function setMode(mode: string)
	weaponStatsUI:UpdatePlacement(mode)
	attachments.Visible = mode ~= "Nodes"
	ProsCons.Visible = mode ~= "Nodes" and not flag
	Nodes.Visible = mode == "Nodes"
	if mode == "Attachments" and v8 then
		Attachments.Header.TextLabel.Text = string.upper(v8.Name)
	else
		Attachments.Header.TextLabel.Text = string.upper(text) .. " ATTACHMENTS"
	end
end

function setAttachmentButtonSelected(instance, visible: boolean)
	if visible then
		if instance.Parent.Name ~= "NONE" and instance.LockedFrame.Visible then
			instance.UIGradient.Color = colorSequence2
			instance.LockedFrame.LinePattern.TileSize = UDim2.new(0.1, 0, 0.0852, 0)
		else
			instance.UIGradient.Color = colorSequence
		end

		if instance.Parent.Name ~= "NONE" then
			instance.TextLine1.Position = UDim2.new(0.5, 0, 0.682, 0)
			instance.TextLine2.Position = UDim2.new(0.5, 0, 0.792, 0)
			instance.TextLine1.Size = UDim2.new(0.86, 0, 0.1278, 0)
			instance.TextLine2.Size = UDim2.new(0.86, 0, 0.1278, 0)
			instance.ImageLabel.Position = UDim2.new(0.5, 0, 0.0852, 0)

			instance.LockedFrame.LockLabel.Position = UDim2.new(0.5, 0, 0.0852, 0)
			instance.LockedFrame.LockLabel.Size = UDim2.new(0.17, 0, 0.145, 0)
			instance.LockedFrame.LevelLabel.Position = UDim2.new(0.5, 0, 0.426, 0)
			instance.LockedFrame.PriceLabel.Position = UDim2.new(0.5, 0, 0.6816, 0)
		else
			instance.ImageLabel.Position = UDim2.new(0.5, 0, 0.426, 0)
		end

		instance.Size = UDim2.new(0.947, 0, 1, 0)
	else
		if instance.Parent.Name ~= "NONE" and instance.LockedFrame.Visible then
			instance.LockedFrame.LinePattern.TileSize = UDim2.new(0.1, 0, 0.1, 0)
		end
		instance.UIGradient.Color = colorSequence3

		if instance.Parent.Name ~= "NONE" then
			instance.TextLine1.Position = UDim2.new(0.5, 0, 0.8, 0)
			instance.TextLine2.Position = UDim2.new(0.5, 0, 0.93, 0)
			instance.TextLine1.Size = UDim2.new(0.86, 0, 0.15, 0)
			instance.TextLine2.Size = UDim2.new(0.86, 0, 0.15, 0)
			instance.ImageLabel.Position = UDim2.new(0.5, 0, 0.1, 0)

			instance.LockedFrame.LockLabel.Position = UDim2.new(0.5, 0, 0.1, 0)
			instance.LockedFrame.LockLabel.Size = UDim2.new(0.17, 0, 0.17, 0)
			instance.LockedFrame.LevelLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
			instance.LockedFrame.PriceLabel.Position = UDim2.new(0.5, 0, 0.8, 0)
		else
			instance.ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		end

		instance.Size = UDim2.new(0.947, 0, 0.852, 0)
	end
	instance.SelectionFrame.Visible = visible
end

function setSelectionFrameAppearance(imageButton, selectionFrameAppearance: string)
	local selectionFrame = imageButton:WaitForChild("SelectionFrame")
	local color, text
	if selectionFrameAppearance == "equip" then
		color = Color3.fromRGB(152, 255, 161)
		text = "EQUIP"
	elseif selectionFrameAppearance == "unlock" then
		color = Color3.fromRGB(143, 231, 255)
		text = "UNLOCK"
	end
	selectionFrame:WaitForChild("SliceTop"):WaitForChild("Frame").BackgroundColor3 = color
	selectionFrame:WaitForChild("SliceBottom"):WaitForChild("Frame").BackgroundColor3 = color
	selectionFrame:WaitForChild("SliceBottom"):WaitForChild("TextLabel").Text = text
end

local prosConsLayout
function setProsCons(originalProperty)
	if not prosConsLayout then
		prosConsLayout = require(script.ProsConsLayout).new(ProsCons, TextTemplate, Attachments)
	end

	prosConsLayout:SetData(originalProperty, copy)
end

function MakeGui(instance, model, key, parent, flag)
	local attachmentNodeData = v4:GetAttachmentNodeData()
	local itemId = ItemData:GetItemIdFromName(text)

	if not key or not attachmentNodeData or not attachmentNodeData[key] then
		return
	end

	local clone = Template:Clone()
	table.insert(clones, clone)

	clone.Name = instance.Name
	local frame = clone:WaitForChild("Frame")

	local topLabel = frame:WaitForChild("TopLabel")
	local bottomLabel = frame:WaitForChild("BottomLabel")
	local imageLabel = frame:WaitForChild("ImageLabel")
	local point = frame:WaitForChild("Point")

	local scrollingFrameClone = ScrollingFrame:Clone()
	table.insert(list, scrollingFrameClone)
	scrollingFrameClone.Parent = attachments

	local scrollbarClone = Scrollbar:Clone()
	local scrollBar = ScrollBar.new(scrollbarClone, scrollingFrameClone, "X")
	table.insert(scrollBars, scrollBar)
	scrollbarClone.Parent = attachments

	topLabel.Text = instance.Name
	bottomLabel.Text = "NONE"

	local node = parent:GetNodes()[key]
	local connectedAttachment = node and node.ConnectedAttachment
	if connectedAttachment then
		local attachmentIndex = connectedAttachment:GetAttachmentIndex()
		local potentialAttachment = attachmentNodeData[key]
			and attachmentNodeData[key].PotentialAttachments[attachmentIndex]
		if potentialAttachment then
			bottomLabel.Text = string.upper(potentialAttachment.Alias or potentialAttachment.Name)
			if potentialAttachment.Image then
				imageLabel.Image = potentialAttachment.Image
			else
				imageLabel.Image = "rbxassetid://4923293939"
			end
		end
	end

	local v10
	if parent == v4 then
		v10 = {
			SetPart = function(part) instance = part end,
			Refresh = function()
				local node = v4:GetNodes()[key]
				local connectedAttachment = node and node.ConnectedAttachment
				local attachmentData = connectedAttachment and connectedAttachment:GetAttachmentData()
				if attachmentData then
					bottomLabel.Text = string.upper(attachmentData.Alias or attachmentData.Name)
				else
					bottomLabel.Text = "NONE"
				end

				if attachmentData and attachmentData.Image then
					imageLabel.Image = attachmentData.Image
				else
					imageLabel.Image = "rbxassetid://4923293939"
				end
				clone.Visible = not v3[clone.Name]
			end,
		}
		valuesByKey[key] = v10
	end

	clonesByName[instance.Name] = clone

	local originalProperties = {}

	for _, potentialAttachment in attachmentNodeData[key].PotentialAttachments or {} do
		table.insert(originalProperties, potentialAttachment)
	end
	originalProperties[0] = { Name = "NONE" }

	local function destroyNodePartTree(part)
		for _, nodePart in part.NodeParts do
			nodePart:Destroy()
		end
		dict[part.Object.Parent][part.Object:GetNodeID()] = nil

		local entry = dict[part.Object]
		if entry then
			for _, v in entry do
				destroyNodePartTree(v)
			end
		end
	end

	local function AttachAttachment(object, instance2, moduleScript, p)
		local _attachmentNodeData = object:GetAttachmentNodeData()

		local nodeID = object:GetNodeID()
		if nodeID == key and object.Parent == parent then
			local attachmentIndex = object:GetAttachmentIndex()
			local potentialAttachment = attachmentNodeData[nodeID].PotentialAttachments[attachmentIndex]
			local alias = string.upper(potentialAttachment.Alias or potentialAttachment.Name)
			local image = if potentialAttachment.Image then potentialAttachment.Image else "rbxassetid://4923293939"
			bottomLabel.Text = alias
			imageLabel.Image = image
		end

		v6 = p

		local v = dict[object.Parent]
		if v then
			local entry = v[object:GetNodeID()]

			if entry and entry.Object ~= object then
				destroyNodePartTree(entry)
			end
		else
			v = {}
			dict[object.Parent] = v
		end

		if instance2 then
			local nodeParts = instance2:FindFirstChild("NodeParts")

			if nodeParts then
				local v11 = v[object:GetNodeID()]
				if not v11 then
					v11 = {
						Object = object,
						NodeParts = {},
					}
					v[object:GetNodeID()] = v11
				end

				for _, part1 in nodeParts:GetChildren() do
					if not v11.NodeParts[part1.Name] then
						local part0 = instance

						local expansionWeld = Instance.new("Weld")
						expansionWeld.Name = "ExpansionWeld"
						expansionWeld.Part0 = part0
						expansionWeld.Part1 = part1
						expansionWeld.C0 = CFrame.new()
						expansionWeld.C1 = part1.CFrame:toObjectSpace(part0.CFrame)
						expansionWeld.Parent = part1

						part1.Parent = model.KeyParts

						part1.Name = part1:GetAttribute("NodeName") or part1.Name

						v11.NodeParts[part1.Name] = part1
						local nodeID2 = object:GetNodeIDFromName(part1.Name)

						MakeGui(part1, model, nodeID2, object, false)
					end
				end
			end
		end

		local object2
		if moduleScript then
			object2 = require(moduleScript).new(instance2, copy, { Model = model })
			if object2.SettingChanges then
				for k, settingChange in object2.SettingChanges do
					if k == "Damage" and copy.DamageDropoff and not object2.SettingChanges.DamageDropoff then
						copy.DamageDropoff = DamageFalloffUtil.RescaleDropoff(
							copy.DamageDropoff,
							copy.Damage,
							settingChange
						)
					end
					copy[k] = settingChange
				end
			end
		end

		return object2
	end

	table.insert(list2, AttachAttachment)

	local function selectAttachment(p, data, flag)
		local alias = string.upper(data.Alias or data.Name)

		Sounds.Att:GetChildren()[math.random(1, 3)]:Play()

		if flag then
			local value = valuesByKey2[parent]
			if not value then
				value = {}
				valuesByKey2[parent] = value
			end

			if not value[key] then
				local node = parent:GetNodes()[key]
				local attachmentIndex = 0
				if node and node.ConnectedAttachment then
					attachmentIndex = node.ConnectedAttachment:GetAttachmentIndex()
				end
				local v = {
					OriginalAttachmentIndex = attachmentIndex,
					OriginalProperties = originalProperties[attachmentIndex],
					SelectFunction = selectAttachment,
				}
				value[key] = v
			end
		else
			local value = valuesByKey2[parent]
			if value then
				value[key] = nil
				if not next(value) then valuesByKey2[parent] = nil end
			end
		end

		parent:SetNodeAttachment(key, p)

		if not parent:GetNodes()[key].ConnectedAttachment then
			local entry = dict[parent]
			if entry and entry[key] then
				destroyNodePartTree(entry[key])
			end
		end

		copy = deepCopy(WepConfig:GetWeaponConfig(model.Name))

		if model.Parent then
			model.Attachments:ClearAllChildren()
			awaitDress(
				AttachmentSystem.DressWeapon(
					model.Name,
					v4,
					copy.AttachmentNodeData,
					model,
					AttachAttachment,
					nil,
					next(valuesByKey2) ~= nil
				),
				"selectAttachment",
				model
			)

			weaponStatsUI:UpdateStats(copy)
			weaponStatsUI:UpdateDisplay()
			if prosConsLayout then
				prosConsLayout:RefreshStats(data, copy)
			end

			local image = if data.Image then data.Image else "rbxassetid://4923293939"
			bottomLabel.Text = alias
			imageLabel.Image = image
		end
	end

	local function removePreview()
		local value = valuesByKey2[parent]
		if value then
			local entry = value[key]
			if entry then
				selectAttachment(entry.OriginalAttachmentIndex, entry.OriginalProperties)
			end
		end
	end

	local connections = {}

	local weapon = v.Progression.Weapons[itemId]
	local deserializedUnlockedAttachments = if weapon then deserializeUnlockedAttachments(weapon[3]) else {}
	local absoluteSize = Attachments.AbsoluteSize

	for k, originalProperty in originalProperties do
		local unlockLevel = originalProperty.UnlockLevel or 999
		local alias = string.upper(originalProperty.Alias or originalProperty.Name)

		local flag3 = false
		local v11
		local hasEntitlement = AttachmentEntitlements.HasEntitlement(v, originalProperty)

		if not AttachmentEntitlements.IsEntitlementGated(originalProperty) or hasEntitlement or v2 then
			local guiObject

			if alias == "NONE" then
				flag3 = true
				guiObject = scrollingFrameClone:WaitForChild("NONE")
			elseif v2 then
				flag3 = true
				guiObject = template:Clone()
				guiObject.LayoutOrder = unlockLevel
			else
				if hasEntitlement or table.find(deserializedUnlockedAttachments, originalProperty.ID) then
					flag3 = true
				end
				guiObject = template:Clone()
				guiObject.LayoutOrder = unlockLevel
			end

			local imageButton2 = guiObject:WaitForChild("ImageButton")

			if alias ~= "NONE" then
				local imageButtonImageLabel = imageButton2:WaitForChild("ImageLabel")
				if originalProperty.Image then
					imageButtonImageLabel.Image = originalProperty.Image
					imageButtonImageLabel:WaitForChild("DropShadow").Image = originalProperty.Image
				end

				local textLine1 = imageButton2:WaitForChild("TextLine1")
				local textLine2 = imageButton2:WaitForChild("TextLine2")

				local product = absoluteSize.Y * attachments.Size.Y.Scale
				local product2 = product * template.Size.X.Scale * imageButton2.Size.X.Scale
				local product3 = product * template.Size.Y.Scale * imageButton2.Size.Y.Scale
				local rounded = math.floor(product2 * textLine1.Size.X.Scale)
				local y = math.floor(product3 * textLine1.Size.Y.Scale)

				local function getTextWidth(text) -- 2 equivalent calls inferred from this helper
					return TextService:GetTextSize(text, y, textLine1.Font, Vector2.new(math.huge, y)).X
				end

				local parts = string.split(trim(alias), " ")
				if #parts > 1 and getTextWidth(alias) > rounded then -- inferred equivalent call
					local clone2 = table.clone(parts)
					local count = #parts
					while getTextWidth(wordsToSentence(clone2)) > rounded and count ~= 1 do -- inferred equivalent call
						table.remove(clone2, count)
						count -= 1
					end
					for _ = 1, count do
						table.remove(parts, 1)
					end
					textLine1.Text = wordsToSentence(clone2)
					textLine2.Text = wordsToSentence(parts)
				else
					textLine1.Text = ""
					textLine2.Text = alias
				end

				if flag3 then
					setSelectionFrameAppearance(imageButton2, "equip")
				else
					imageButton2:WaitForChild("LockedFrame").Visible = true

					local v12 = 0
					if weapon then
						v12 = weapon[1]
					end
					if originalProperty.FixedPrice then
						v11 = originalProperty.FixedPrice
					else
						v11 = LevelInfo:AttachmentUnlockCost(v12, unlockLevel)
					end
					local levelLabel = imageButton2.LockedFrame:WaitForChild("LevelLabel")
					local priceLabel = imageButton2.LockedFrame:WaitForChild("PriceLabel")

					if originalProperty.PurchaseOnly then
						levelLabel.Text = "LEVEL N/A"
					else
						levelLabel.Text = "LEVEL " .. unlockLevel
					end

					if v12 < unlockLevel then
						levelLabel.TextColor3 = Color3.fromRGB(255, 92, 92)
					else
						levelLabel.TextColor3 = Color3.new(1, 1, 1)
					end

					if v11 == 0 then
						priceLabel.Text = "FREE"
					else
						priceLabel.Text = v11 .. " Z$"
					end
					local function updatePriceColor()
						if v11 > v.Progression.ZBucks then
							priceLabel.TextColor3 = Color3.fromRGB(255, 92, 92)
						else
							imageButton2.LockedFrame.PriceLabel.TextColor3 = Color3.new(1, 1, 1)
						end
					end
					set[updatePriceColor] = true
					imageButton2.Destroying:Connect(function()
						set[updatePriceColor] = nil
					end)

					setSelectionFrameAppearance(imageButton2, "unlock")
				end
			end

			guiObject.Visible = true
			guiObject.Name = originalProperty.Name
			guiObject.Parent = scrollingFrameClone

			local clickEvent3, v12, v13 = clickEvent(imageButton2)
			connections[#connections + 1] = clickEvent3:Connect(function()
				if imageButton == imageButton2 then
					if flag3 then
						setMode("Nodes")
						Sounds.close:Play()
						v8 = nil
						v7 = nil
						ModdingGui.HoveringOver = nil
						closePurchaseModPrompt()
					elseif v11 and v.Progression.ZBucks >= v11 then
						if v9 and v9.ModID == originalProperty.ID then
							closePurchaseModPrompt()
						else
							openPurchaseModPrompt(
								itemId,
								originalProperty.ID,
								alias,
								v11
							)
						end
					end
				else
					if imageButton then
						setAttachmentButtonSelected(imageButton, false)
					end
					imageButton = imageButton2
					setAttachmentButtonSelected(imageButton2, true)
					setProsCons(originalProperty)
					selectAttachment(k, originalProperty, not flag3)
				end
			end)
			connections[#connections + 1] = v12:Connect(function()
				v7 = originalProperty
			end)
			connections[#connections + 1] = v13:Connect(function()
				if v7 == originalProperty then
					local node = parent:GetNodes()[key]
					if node and node.ConnectedAttachment and node.ConnectedAttachment:GetAttachmentIndex() ~= 0 then
						v7 = node.ConnectedAttachment:GetAttachmentData()
					end
				end
			end)

			if alias ~= "NONE" then
				local function unlockMod()
					if not flag3 then
						flag3 = true
						imageButton2:WaitForChild("LockedFrame").Visible = false
						setSelectionFrameAppearance(imageButton2, "equip")
						if imageButton == imageButton2 then
							setAttachmentButtonSelected(imageButton2, true)
							selectAttachment(k, originalProperty, false)
						end
					end
				end

				if not dict2[originalProperty.ID] then
					dict2[originalProperty.ID] = {}
				end
				dict2[originalProperty.ID][imageButton2] = unlockMod
				imageButton2.Destroying:Connect(function()
					dict2[originalProperty.ID][imageButton2] = nil
				end)
			end
		end
	end

	local function updateCanvasSize() -- 1 equivalent call inferred from this helper
		scrollingFrameClone.CanvasSize = UDim2.new(
			0,
			scrollingFrameClone.UIListLayout.AbsoluteContentSize.X - Attachments.AbsoluteSize.Y * 0.01,
			0,
			0
		)
	end
	scrollingFrameClone:WaitForChild("UIListLayout")
		:GetPropertyChangedSignal("AbsoluteContentSize")
		:Connect(updateCanvasSize)
	updateCanvasSize() -- inferred equivalent call

	if flag then
		copy = deepCopy(WepConfig:GetWeaponConfig(model.Name))

		awaitDress(
			AttachmentSystem.DressWeapon(
				model.Name,
				v4,
				copy.AttachmentNodeData,
				model,
				AttachAttachment,
				nil,
				next(valuesByKey2) ~= nil
			),
			"MakeGui runDress",
			model
		)
		weaponStatsUI:UpdateStats(copy)
		weaponStatsUI:UpdateDisplay()
	end

	local guiObject
	local renderStepped, renderStepped2

	local renderStepped3

	local squareClone = script.Square:Clone()
	squareClone.Parent = Attachments

	GuiTransparency:SetTransparency(squareClone, 1, tweenInfo)

	connections[#connections + 1] = RunService.RenderStepped:Connect(function()
		if not instance.Parent then return end
		local position = instance.Position
		local screenPoint = CurrentCamera:WorldToScreenPoint(position)

		guiObject = drawLine(point.AbsolutePosition, Vector2.new(screenPoint.X, screenPoint.Y), Attachments, guiObject)
		squareClone.Position = UDim2.new(0, screenPoint.X, 0, screenPoint.Y)

		if not renderStepped3 then
			renderStepped3 = true
			GuiTransparency:SetTransparency(
				guiObject,
				1,
				TweenInfo.new(0.001, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
			)
			guiObject.BackgroundTransparency = 1
		end

		if ModdingGui.HoveringOver ~= clone and not renderStepped then
			renderStepped = true
			renderStepped2 = false
			GuiTransparency:SetTransparency(guiObject, 1, tweenInfo)
			GuiTransparency:SetTransparency(squareClone, 1, tweenInfo)
		elseif renderStepped and not renderStepped2 and ModdingGui.HoveringOver == clone then
			renderStepped = false
			renderStepped2 = true
			GuiTransparency:Revert(squareClone, tweenInfo)
			GuiTransparency:Revert(guiObject, tweenInfo)
		end

		if v8 ~= nil and v8 == clone then
			guiObject.BackgroundTransparency = 1
		end

		local node = parent:GetNodes()[key]
		local connectedAttachment
		if node then
			connectedAttachment = node.ConnectedAttachment
		end
		if ModdingGui.HoveringOver == clone then
			if v6[connectedAttachment] then
				v6[connectedAttachment].Enabled = true
			end
		elseif v6[connectedAttachment] then
			v6[connectedAttachment].Enabled = false
		end
	end)

	local clickEvent3, v11, v12 = clickEvent(clone)
	connections[#connections + 1] = clickEvent3:Connect(function()
		Sounds.click:Play()
		for _, guiObject in list do
			guiObject.Visible = false
		end
		for _, scrollBar2 in scrollBars do
			scrollBar2:SetVisible(false)
		end

		local attachment = parent:GetAttachmentFromNodeName(instance.Name)

		local attachmentData
		if attachment and attachment:GetAttachmentIndex() ~= 0 then
			attachmentData = attachment:GetAttachmentData() or { Name = "NONE" }
		else
			attachmentData = { Name = "NONE" }
		end

		scrollingFrameClone.Visible = v8 ~= clone
		scrollBar:SetVisible(scrollingFrameClone.Visible)

		local child = scrollingFrameClone:FindFirstChild(attachmentData.Name)
		if child then
			imageButton = child.ImageButton
			setAttachmentButtonSelected(imageButton, true)
		end

		if scrollingFrameClone.Visible then
			ModdingGui.HoveringOver = clone
			Sounds.open:Play()
			v8 = clone
			v7 = attachmentData
		else
			Sounds.close:Play()
			v8 = nil
			v7 = nil
		end

		setMode(scrollingFrameClone.Visible and "Attachments" or "Nodes")
	end)
	connections[#connections + 1] = v11:Connect(function()
		if v8 then return end
		ModdingGui.HoveringOver = clone
	end)
	connections[#connections + 1] = v12:Connect(function()
		if v8 then return end
		if ModdingGui.HoveringOver == clone then
			ModdingGui.HoveringOver = nil
		end
	end)

	clone.Parent = Nodes
	Nodes.CanvasSize = UDim2.new(0, 0, 0, Nodes.UIListLayout.AbsoluteContentSize.Y)

	local done = false
	local function CleanUp()
		if done then return end
		done = true
		if v10 and valuesByKey[key] == v10 then
			valuesByKey[key] = nil
		end
		if clonesByName[clone.Name] == clone then
			clonesByName[clone.Name] = nil
		end
		local index = table.find(list2, AttachAttachment)
		if index then table.remove(list2, index) end
		if v8 == clone then
			v8 = nil
			setMode("Nodes")
		end
		if ModdingGui.HoveringOver == clone then ModdingGui.HoveringOver = nil end
		if scrollbarClone then scrollbarClone:Destroy() end

		if clone then
			clone:Destroy()
		end
		if scrollingFrameClone then
			scrollingFrameClone:Destroy()
		end
		if guiObject then
			guiObject:Destroy()
		end
		if squareClone then
			squareClone:Destroy()
		end
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	connections[#connections + 1] = model.Destroying:Connect(function()
		CleanUp()
	end)

	connections[#connections + 1] = clone.Destroying:Connect(CleanUp)
	if v10 then
		v10.Destroy = CleanUp
	else
		connections[#connections + 1] = instance.Destroying:Connect(CleanUp)
	end

	local expansionWeld = not v10 and instance:FindFirstChild("ExpansionWeld")

	if expansionWeld then
		connections[#connections + 1] = expansionWeld.Part0.Destroying:Connect(function()
			CleanUp()
			instance:Destroy()
		end)
		connections[#connections + 1] = expansionWeld.Part1.Destroying:Connect(function()
			CleanUp()
		end)
		connections[#connections + 1] = expansionWeld.Destroying:Connect(function()
			CleanUp()
			instance:Destroy()
		end)
	end
end

local cframesByName = {}

fn2 = function(model)
	cframesByName = {}
	local globalParts = model:FindFirstChild("GlobalParts")
	local basePoints = globalParts and globalParts:FindFirstChild("BasePoints")
	local weapon = model:FindFirstChild("Weapon")
	local handle = model:FindFirstChild("Handle") or model.PrimaryPart
	if not basePoints or not weapon or not handle then return end

	local vectors = {}
	for _, model2 in weapon:GetChildren() do
		if model2:IsA("Model") then
			local basePart = model2:FindFirstChildWhichIsA("BasePart", true)
			if not basePart or not basePart:GetAttribute("OptionGroupHidden") then
				for text, attribute in model2:GetAttributes() do
					if string.sub(text, 1, 13) == "NodeOverride_" then
						local text2 = string.gsub(string.sub(text, 14), "_", " ")
						local parts = string.split(tostring(attribute), ",")
						if #parts == 3 then
							vectors[text2] = Vector3.new(
								tonumber(parts[1]) or 0,
								tonumber(parts[2]) or 0,
								tonumber(parts[3]) or 0
							)
						end
					end
				end
			end
		end
	end

	for _, part in basePoints:GetChildren() do
		if part:IsA("BasePart") then
			local localCFrame = handle.CFrame:ToObjectSpace(part.CFrame)
			local vector = vectors[part.Name]
			if vector then
				cframesByName[part.Name] = CFrame.new(localCFrame.Position - vector) * localCFrame.Rotation
			else
				cframesByName[part.Name] = localCFrame
			end
		end
	end
end

local function fn4(model)
	if not next(cframesByName) then return end

	local globalParts = model:FindFirstChild("GlobalParts")
	local basePoints = globalParts and globalParts:FindFirstChild("BasePoints")
	local weapon = model:FindFirstChild("Weapon")
	local handle = model:FindFirstChild("Handle") or model.PrimaryPart
	if not basePoints or not weapon or not handle then return end

	local keyParts = model:FindFirstChild("KeyParts")

	local function moveBasePoint(part1, cframe)
		local part0
		for _, jointInstance in part1:GetJoints() do
			if jointInstance:IsA("JointInstance") and keyParts then
				local part
				if jointInstance.Part0 == part1 then
					part = jointInstance.Part1
				elseif jointInstance.Part1 == part1 then
					part = jointInstance.Part0
				end
				if part and part:IsDescendantOf(keyParts) then
					part0 = part
					jointInstance:Destroy()
					break
				end
			end
		end
		part1.CFrame = cframe
		if part0 then
			local weld = Instance.new("Weld")
			weld.Part0 = part0
			weld.Part1 = part1
			weld.C0 = CFrame.new()
			weld.C1 = part1.CFrame:toObjectSpace(part0.CFrame)
			weld.Parent = part0
		end
	end

	local vectors = {}
	for _, model2 in weapon:GetChildren() do
		if model2:IsA("Model") then
			local basePart = model2:FindFirstChildWhichIsA("BasePart", true)
			if not basePart or not basePart:GetAttribute("OptionGroupHidden") then
				for text, attribute in model2:GetAttributes() do
					if string.sub(text, 1, 13) == "NodeOverride_" then
						local text2 = string.gsub(string.sub(text, 14), "_", " ")
						local parts = string.split(tostring(attribute), ",")
						if #parts == 3 then
							vectors[text2] = Vector3.new(
								tonumber(parts[1]) or 0,
								tonumber(parts[2]) or 0,
								tonumber(parts[3]) or 0
							)
						end
					end
				end
			end
		end
	end

	for childName, cframe in cframesByName do
		local part = basePoints:FindFirstChild(childName)
		if not part or not part:IsA("BasePart") then
			continue
		end
		local vector = vectors[childName]
		local cframe2 = cframe
		if vector then
			cframe2 = CFrame.new(cframe.Position + vector) * cframe.Rotation
			print("[NodeOverride] Override for node:", childName, "offset:", vector)
		end

		local cframe3 = handle.CFrame * cframe2
		moveBasePoint(part, cframe3)

		if vector then
			for _, jointInstance in part:GetJoints() do
				if jointInstance:IsA("JointInstance") then
					local part2
					if jointInstance.Part0 == part then
						part2 = jointInstance.Part1
					elseif jointInstance.Part1 == part then
						part2 = jointInstance.Part0
					end
					if part2 and (not keyParts or not part2:IsDescendantOf(keyParts)) then
						local partModel = part2:FindFirstAncestorOfClass("Model")
						if partModel and partModel.PrimaryPart then
							print("[NodeOverride] Re-welding attachment:", partModel.Name, "to node:", childName)
							jointInstance:Destroy()
							partModel:PivotTo(part.CFrame)
							local weld = Instance.new("Weld")
							weld.Part0 = partModel.PrimaryPart
							weld.Part1 = part
							weld.Parent = partModel
						end
					end
				end
			end
		end
	end
end

local function fn5(lockedNodeSet, instance)
	local v = v3
	v3 = lockedNodeSet

	for k in v do
		if not lockedNodeSet[k] then
			local clone = clonesByName[k]
			if clone then clone.Visible = true end
		end
	end

	local flag = false
	for k in lockedNodeSet do
		if v[k] then
			continue
		end
		local clone = clonesByName[k]
		if clone then
			clone.Visible = false

			if v8 == clone then
				v8 = nil
				setMode("Nodes")
			end
		end

		local nodeID = v4:GetNodeIDFromName(k)
		if not nodeID then
			continue
		end
		local node = v4:GetNodes()[nodeID]
		if not node or not node.ConnectedAttachment then
			continue
		end
		v4:SetNodeAttachment(nodeID, 0)
		flag = true

		if not clone then
			continue
		end
		local bottomLabel = clone:FindFirstChild("Frame") and clone.Frame:FindFirstChild("BottomLabel")
		if bottomLabel then bottomLabel.Text = "NONE" end
		local imageLabel = clone:FindFirstChild("Frame") and clone.Frame:FindFirstChild("ImageLabel")
		if imageLabel then imageLabel.Image = "" end
	end

	if flag and instance and instance.Parent then
		copy = deepCopy(WepConfig:GetWeaponConfig(instance.Name))
		instance.Attachments:ClearAllChildren()
		awaitDress(
			AttachmentSystem.DressWeapon(
				instance.Name,
				v4,
				copy.AttachmentNodeData,
				instance,
				function(...)
					for _, item in list2 do
						item(...)
					end
				end,
				nil,
				next(valuesByKey2) ~= nil
			),
			"needsRedress",
			instance
		)
		weaponStatsUI:UpdateStats(copy)
		weaponStatsUI:UpdateDisplay()
	end
end

fn3 = function(optionGroup: string, members, parent)
	local clone = Template:Clone()
	table.insert(clones, clone)
	clone.Name = optionGroup
	clone.LayoutOrder = 1000

	local frame = clone:WaitForChild("Frame")
	local topLabel = frame:WaitForChild("TopLabel")
	local bottomLabel = frame:WaitForChild("BottomLabel")
	local imageLabel = frame:WaitForChild("ImageLabel")
	local point = frame:WaitForChild("Point")

	local name
	for _, member in members do
		if member.isActive then
			name = member.name
			break
		end
	end
	if not name and #members > 0 then
		name = members[1].name
		members[1].isActive = true
	end

	topLabel.Text = optionGroup
	bottomLabel.Text = if name then string.upper(name) else ""
	imageLabel.Image = ""

	local function findMemberModel(name)
		local weapon = parent:FindFirstChild("Weapon")
		if not weapon then return nil end
		for _, model in weapon:GetChildren() do
			if model:IsA("Model") and model:GetAttribute("OptionGroup") == optionGroup and model.Name == name then
				return model
			end
		end
		return nil
	end

	local memberModel = if name then findMemberModel(name) else nil

	local highlightClone = sharedResources.Attachments.AttachmentSystem.Highlight:Clone()
	highlightClone.Enabled = false
	if memberModel then
		highlightClone.Adornee = memberModel
	end
	highlightClone.Parent = parent

	local guiObject, renderStepped, renderStepped2
	local renderStepped3

	local squareClone = script.Square:Clone()
	squareClone.Parent = Attachments

	GuiTransparency:SetTransparency(squareClone, 1, tweenInfo)

	local scrollingFrameClone = ScrollingFrame:Clone()
	table.insert(list, scrollingFrameClone)

	local none = scrollingFrameClone:FindFirstChild("NONE")
	if none then none:Destroy() end
	scrollingFrameClone.Parent = attachments

	local scrollbarClone = Scrollbar:Clone()
	local scrollBar = ScrollBar.new(scrollbarClone, scrollingFrameClone, "X")
	table.insert(scrollBars, scrollBar)
	scrollbarClone.Parent = attachments

	local connections = {}

	for layoutOrder, member in members do
		local templateClone = template:Clone()
		templateClone.LayoutOrder = layoutOrder
		templateClone.Visible = true
		templateClone.Name = member.name

		local cloneImageButton = templateClone:WaitForChild("ImageButton")
		local textLine1 = cloneImageButton:WaitForChild("TextLine1")
		local textLine2 = cloneImageButton:WaitForChild("TextLine2")
		local imageButtonImageLabel = cloneImageButton:WaitForChild("ImageLabel")

		textLine1.Text = ""
		textLine2.Text = string.upper(member.name)
		imageButtonImageLabel.Visible = false

		cloneImageButton:WaitForChild("LockedFrame").Visible = false
		setSelectionFrameAppearance(cloneImageButton, "equip")

		templateClone.Parent = scrollingFrameClone

		local clickEvent3 = clickEvent(cloneImageButton)
		connections[#connections + 1] = clickEvent3:Connect(function()
			if imageButton == cloneImageButton then
				setMode("Nodes")
				Sounds.close:Play()
				v8 = nil
				flag = false
				return
			end

			if imageButton then
				setAttachmentButtonSelected(imageButton, false)
			end
			imageButton = cloneImageButton
			setAttachmentButtonSelected(cloneImageButton, true)

			Sounds.Att:GetChildren()[math.random(1, 3)]:Play()

			local weapon = parent:FindFirstChild("Weapon")
			if weapon then
				for _, model in weapon:GetChildren() do
					if model:IsA("Model") and model:GetAttribute("OptionGroup") == optionGroup then
						local flag3 = model.Name == member.name
						for _, descendant in model:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								if flag3 then
									descendant:SetAttribute("OptionGroupHidden", nil)
									local origTransparency = descendant:GetAttribute("OrigTransparency")
									descendant.Transparency = if origTransparency ~= nil then origTransparency else 0
								elseif not descendant:GetAttribute("OptionGroupHidden") then
									descendant:SetAttribute("OptionGroupHidden", true)
									if descendant:GetAttribute("OrigTransparency") == nil then
										descendant:SetAttribute("OrigTransparency", descendant.Transparency)
									end
									descendant.Transparency = 1
								end
							elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
								if flag3 then
									descendant:SetAttribute("OptionGroupHidden", nil)
									local origEnabled = descendant:GetAttribute("OrigEnabled")
									descendant.Enabled = origEnabled == nil or origEnabled
								elseif not descendant:GetAttribute("OptionGroupHidden") then
									descendant:SetAttribute("OptionGroupHidden", true)
									descendant:SetAttribute("OrigEnabled", descendant.Enabled)
									descendant.Enabled = false
								end
							end
						end
					end
				end
			end

			fn4(parent)

			bottomLabel.Text = string.upper(member.name)
			memberModel = findMemberModel(member.name)
			highlightClone.Adornee = memberModel

			for _, member2 in members do
				member2.isActive = member2.id == member.id
			end

			ModdingGui.OptionGroupChanged:Fire(optionGroup, member.id, member.name)

			if v5 then
				local lockedNodeSet = {}
				for _, v in v5 do
					for _, member2 in v.members do
						if member2.isActive and member2.lockedNodes then
							for _, lockedNode in member2.lockedNodes do
								lockedNodeSet[lockedNode] = true
							end
						end
					end
				end
				fn5(lockedNodeSet, parent)
			end
		end)
	end

	local function updateCanvasSize() -- 1 equivalent call inferred from this helper
		scrollingFrameClone.CanvasSize = UDim2.new(
			0,
			scrollingFrameClone.UIListLayout.AbsoluteContentSize.X - Attachments.AbsoluteSize.Y * 0.01,
			0,
			0
		)
	end
	scrollingFrameClone:WaitForChild("UIListLayout")
		:GetPropertyChangedSignal("AbsoluteContentSize")
		:Connect(updateCanvasSize)
	updateCanvasSize() -- inferred equivalent call

	connections[#connections + 1] = RunService.RenderStepped:Connect(function()
		if not memberModel then return end
		local boundingBox = memberModel:GetBoundingBox()
		local position = boundingBox.Position
		local screenPoint = CurrentCamera:WorldToScreenPoint(position)

		guiObject = drawLine(point.AbsolutePosition, Vector2.new(screenPoint.X, screenPoint.Y), Attachments, guiObject)
		squareClone.Position = UDim2.new(0, screenPoint.X, 0, screenPoint.Y)

		if not renderStepped3 then
			renderStepped3 = true
			GuiTransparency:SetTransparency(
				guiObject,
				1,
				TweenInfo.new(0.001, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
			)
			guiObject.BackgroundTransparency = 1
		end

		if ModdingGui.HoveringOver ~= clone and not renderStepped then
			renderStepped = true
			renderStepped2 = false
			GuiTransparency:SetTransparency(guiObject, 1, tweenInfo)
			GuiTransparency:SetTransparency(squareClone, 1, tweenInfo)
		elseif renderStepped and not renderStepped2 and ModdingGui.HoveringOver == clone then
			renderStepped = false
			renderStepped2 = true
			GuiTransparency:Revert(squareClone, tweenInfo)
			GuiTransparency:Revert(guiObject, tweenInfo)
		end

		if v8 ~= nil and v8 == clone then
			guiObject.BackgroundTransparency = 1
		end

		if ModdingGui.HoveringOver == clone then
			highlightClone.Enabled = true
		else
			highlightClone.Enabled = false
		end
	end)

	local clickEvent3, v, v10 = clickEvent(clone)
	connections[#connections + 1] = clickEvent3:Connect(function()
		Sounds.click:Play()
		for _, guiObject in list do
			guiObject.Visible = false
		end
		for _, scrollBar2 in scrollBars do
			scrollBar2:SetVisible(false)
		end

		scrollingFrameClone.Visible = v8 ~= clone
		scrollBar:SetVisible(scrollingFrameClone.Visible)

		if scrollingFrameClone.Visible then
			for _, member in members do
				if member.isActive then
					local child = scrollingFrameClone:FindFirstChild(member.name)
					if not child then
						break
					end
					imageButton = child:FindFirstChild("ImageButton")
					if not imageButton then
						break
					end
					setAttachmentButtonSelected(imageButton, true)
					break
				end
			end
		end

		if scrollingFrameClone.Visible then
			ModdingGui.HoveringOver = clone
			Sounds.open:Play()
			v8 = clone
			flag = true
		else
			Sounds.close:Play()
			v8 = nil
			flag = false
		end

		setMode(scrollingFrameClone.Visible and "Attachments" or "Nodes")
	end)
	connections[#connections + 1] = v:Connect(function()
		if v8 then return end
		ModdingGui.HoveringOver = clone
	end)
	connections[#connections + 1] = v10:Connect(function()
		if v8 then return end
		if ModdingGui.HoveringOver == clone then
			ModdingGui.HoveringOver = nil
		end
	end)

	clone.Parent = Nodes
	Nodes.CanvasSize = UDim2.new(0, 0, 0, Nodes.UIListLayout.AbsoluteContentSize.Y)

	local function CleanUp()
		if clone then clone:Destroy() end
		if scrollingFrameClone then scrollingFrameClone:Destroy() end
		if guiObject then guiObject:Destroy() end
		if squareClone then squareClone:Destroy() end
		if highlightClone then highlightClone:Destroy() end
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	connections[#connections + 1] = parent.Destroying:Connect(CleanUp)
end

function removePreviewAttachments()
	for _, value in valuesByKey2 do
		for _, v in value do
			v.SelectFunction(v.OriginalAttachmentIndex, v.OriginalProperties)
		end
	end
end

function deepCopy(weaponConfig)
	local result = {}
	for k, item in pairs(weaponConfig) do
		if type(item) == "table" then
			item = deepCopy(item)
		end
		result[k] = item
	end
	return result
end

function wordsToSentence(list)
	local text = ""
	for i, item in list do
		text ..= item
		if i < #list then
			text ..= " "
		end
	end
	return text
end

function trim(text: string): string
	local text2 = text:gsub("^%s+", "", 1):gsub("%s+$", "", 1)
	return text2
end

function updatePlayerData(player)
	v = player
	for k in set do
		k()
	end
end

function openPurchaseModPrompt(weaponID: string, modID: string, text: string, p: number)
	if flag2 then
		closePurchaseModPrompt()
	end

	flag2 = true
	PurchaseMod.NameLabel.Text = text
	PurchaseMod.BalanceLabel.Text = ("YOUR BALANCE: %d Z$"):format(v.Progression.ZBucks)
	PurchaseMod.InfoLabel.Text = ("UNLOCK FOR %d Z$"):format(p)

	v9 = {
		WeaponID = weaponID,
		ModID = modID,
	}

	PurchaseMod.Visible = true
end

local clickEvent3 = clickEvent(PurchaseMod.UnlockButton)
clickEvent3:Connect(function()
	if v9 and ModificationEvent then
		ModificationEvent:FireServer({
			Type = "PurchaseMod",
			WeaponID = v9.WeaponID,
			ModID = v9.ModID,
		})
		closePurchaseModPrompt()
	end
end)

function closePurchaseModPrompt()
	v9 = nil
	PurchaseMod.Visible = false
	flag2 = false
end

function deserializeUnlockedAttachments(text: string?)
	if text then
		return string.split(text, ",")
	end
	return {}
end

local clickEvent4 = clickEvent(PurchaseMod.CancelButton)
clickEvent4:Connect(closePurchaseModPrompt)

if ModificationEvent then
	ModificationEvent:SetClientListener(function(data)
		if data.Type and data.Type == "ModUnlocked" then
			v.Progression = data.NewProgression
			updatePlayerData(v)
			local itemId = ItemData:GetItemIdFromName(text)
			if data.WeaponID == itemId and dict2[data.ModID] then
				for _, fn6 in dict2[data.ModID] do
					fn6()
				end
			end
		end
	end)
end

ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net").OnClientEvent:Connect(function(kind, p)
	if kind == "UpdateZBucks" and v and v.Progression then
		v.Progression.ZBucks = tonumber(p) or 0
		updatePlayerData(v)
	end
end)

return ModdingGui