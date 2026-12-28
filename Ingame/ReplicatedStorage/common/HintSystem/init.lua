local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local FeedLayout = require(script.FeedLayout)
local FeedQueue = require(script.FeedQueue)

local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local messageFeed = Instance.new("ScreenGui")
messageFeed.Name = "MessageFeed"
messageFeed.ResetOnSpawn = false
messageFeed.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
messageFeed.IgnoreGuiInset = true
messageFeed.DisplayOrder = 60
messageFeed.Parent = PlayerGui

local lane = Instance.new("Frame")
lane.Name = "Lane"
lane.BackgroundTransparency = 1
lane.BorderSizePixel = 0
lane.Active = false
lane.Parent = messageFeed

local bleep = Instance.new("Sound")
bleep.Name = "Bleep"
bleep.SoundId = "rbxassetid://9125938067"
bleep.Parent = messageFeed

local err = Instance.new("Sound")
err.Name = "Error"
err.SoundId = "rbxassetid://97329712338974"
err.Parent = messageFeed

local config = {
	rowFont = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
	measureFont = Enum.Font.GothamBold,

	stroke = Color3.fromRGB(14, 33, 50),
	strokeTransparency = 0.1,
	body = Color3.fromRGB(245, 245, 245),
}

local colors = {}
for k, v in FeedQueue.COLOR do
	colors[k] = Color3.fromRGB(v[1], v[2], v[3])
end

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo5 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo6 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local feedQueue = FeedQueue.new(4)

local viewsById = {}
local lane2 = FeedLayout.Lane(1920, 1080)
local lastText = ""
local heartbeatConnection
local lastTime = -math.huge
local result = {}
local v
local v2 = false
local version = -1
local flag = false

local function insetY(screenGui) -- 1 equivalent call inferred from this helper
	if screenGui and screenGui:IsA("ScreenGui") and not screenGui.IgnoreGuiInset then
		return GuiService:GetGuiInset().Y
	end
	return 0
end

local function screenRect(instance)
	local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
	local absolutePosition, absoluteSize = instance.AbsolutePosition, instance.AbsoluteSize
	return {
		x = absolutePosition.X,
		y = absolutePosition.Y + insetY(screenGui), -- inferred equivalent call
		w = absoluteSize.X,
		h = absoluteSize.Y,
	}
end

local function shown(instance): boolean
	local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
	if screenGui and not screenGui.Enabled then
		return false
	end
	local guiObject = instance
	while guiObject and guiObject:IsA("GuiObject") do
		if not guiObject.Visible then
			return false
		end
		guiObject = guiObject.Parent
	end
	return true
end

local function readAvoidRects()
	local avoidRects = {}

	for _, childName in { "AbilityUI", "StaminaUI" } do
		local child = PlayerGui:FindFirstChild(childName)
		local mainFrame = child and child:FindFirstChild("MainFrame", true)
		if mainFrame and mainFrame:IsA("GuiObject") and shown(mainFrame) then
			table.insert(avoidRects, screenRect(mainFrame))
		end
	end

	local touchGui = PlayerGui:FindFirstChild("TouchGui")
	if touchGui then
		for _, folder in touchGui:GetChildren() do
			if folder:IsA("Folder") then
				for _, guiObject in folder:GetChildren() do
					if guiObject:IsA("GuiObject") and shown(guiObject) then
						table.insert(avoidRects, screenRect(guiObject))
					end
				end
			end
		end
	end
	return avoidRects
end

local function readAnnouncements()
	local adminAnnouncements = PlayerGui:FindFirstChild("AdminAnnouncements")
	local toastContainer = adminAnnouncements and adminAnnouncements:FindFirstChild("ToastContainer")
	if not toastContainer or not toastContainer:IsA("GuiObject") or not adminAnnouncements.Enabled then
		return false, nil
	end
	if not toastContainer:FindFirstChild("AnnouncementToast") then
		return false, nil
	end
	return true, screenRect(toastContainer)
end

local function computeLane()
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1920, 1080)
	local lane = FeedLayout.Lane(vector.X, vector.Y)
	local now = os.clock()
	if now - lastTime >= 0.25 then
		lastTime = now
		local success, result2 = pcall(readAvoidRects)
		result = if success then result2 else {}
		local success2, result3, v3 = pcall(readAnnouncements)
		v2 = success2 and result3 or false
		v = if success2 then v3 else nil
	end
	local lane3 = FeedLayout.ApplyAvoid(lane, result)
	lane3 = FeedLayout.ApplyAnnouncement(lane3, v)
	return lane3
end

local vector2 = Vector2.new(math.huge, math.huge)
local function measureWidth(text: string, fontSize: number)
	return TextService:GetTextSize(text, fontSize, config.measureFont, vector2).X
end

local function measureSlots(value: string, header: string?) -- 2 equivalent calls inferred from this helper
	local v = if header and header ~= "" then FeedQueue.HeaderText(header) .. " " .. value else value
	return FeedLayout.SlotsForText(lane2, v, measureWidth)
end

local function newLabel(parent)
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.BorderSizePixel = 0
	text.Active = false
	text.Selectable = false
	text.RichText = true
	text.TextScaled = false
	text.TextWrapped = true
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.TextXAlignment = Enum.TextXAlignment.Center
	text.TextYAlignment = Enum.TextYAlignment.Center
	text.TextTransparency = 1
	text.FontFace = config.rowFont
	text.TextColor3 = config.body
	text.Parent = parent

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = config.stroke
	uiStroke.Thickness = lane2.strokeThickness
	uiStroke.Transparency = 1
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	uiStroke.Parent = text
	return text, uiStroke
end

local function applyText(view, data)
	local label = view.label
	local body = colors[data.kind] or config.body
	local textSize = if data.slots > 1 then lane2.wrapTextSize else lane2.textSize
	label.TextSize = textSize
	if data.header then
		label.Text = FeedQueue.BannerText(data, textSize, "#" .. body:ToHex())
		label.TextColor3 = config.body
	else
		label.Text = FeedQueue.DisplayText(data, textSize)
		label.TextColor3 = body
	end
	view.count = data.count
	view.revision = data.revision
end

local function rowHeight(data) -- 1 equivalent call inferred from this helper
	return FeedLayout.RowHeight(lane2, data.slots)
end

local function buildView(data, slot: number)
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.Active = false
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Size = UDim2.new(1, 0, 0, rowHeight(data))
	row.Position = UDim2.new(0.5, 0, 0, FeedLayout.SlotOffset(lane2, slot))

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.9
	uiScale.Parent = row

	local label, stroke = newLabel(row)
	label.Size = UDim2.fromScale(1, 1)

	local view = {
		frame = row,
		scale = uiScale,
		label = label,
		stroke = stroke,
		slot = slot,
		revision = -1,
		count = 0,
	}
	applyText(view, data)
	row.Parent = lane

	TweenService:Create(uiScale, tweenInfo, { Scale = 1 }):Play()
	TweenService:Create(label, tweenInfo, { TextTransparency = 0 }):Play()
	TweenService:Create(stroke, tweenInfo, { Transparency = config.strokeTransparency }):Play()
	return view
end

local function destroyView(view, tweenInfo) -- 1 equivalent call inferred from this helper
	if not tweenInfo then
		view.frame:Destroy()
		return
	end
	TweenService:Create(view.label, tweenInfo, { TextTransparency = 1 }):Play()
	TweenService:Create(view.stroke, tweenInfo, { Transparency = 1 }):Play()
	task.delay(tweenInfo.Time, function()
		view.frame:Destroy()
	end)
end

local function reconcile()
	for _, v in feedQueue:TakeExits() do
		local view = viewsById[v.id]
		if view then
			viewsById[v.id] = nil
			destroyView(view, if v.reason == "expired" or v.reason == "removed" then tweenInfo4 else tweenInfo5)
		end
	end

	local slots = feedQueue:SlotIndices()
	for _, data in feedQueue:Rows() do
		local slot = slots[data.id]
		local view = viewsById[data.id]
		if not view then
			viewsById[data.id] = buildView(data, slot)
		else
			if view.revision ~= data.revision then
				local flag = data.count > view.count
				applyText(view, data)
				if flag then
					view.scale.Scale = 1.06
					TweenService:Create(view.scale, tweenInfo6, { Scale = 1 }):Play()
				end
			end

			local yOffset = rowHeight(data) -- inferred equivalent call
			if view.frame.Size.Y.Offset ~= yOffset then
				view.frame.Size = UDim2.new(1, 0, 0, yOffset)
			end
			if view.slot ~= slot then
				local tweenInfo = if slot > view.slot then tweenInfo2 else tweenInfo3
				view.slot = slot
				TweenService:Create(view.frame, tweenInfo, {
					Position = UDim2.new(0.5, 0, 0, FeedLayout.SlotOffset(lane2, slot)),
				}):Play()
			end
		end
	end
end

local function placeLane(lane3): boolean
	local text = lane3.isPhone and "phone" or "pc"
	local flag2 = text ~= lastText
	lane2 = lane3
	lane.Position = UDim2.fromOffset(lane3.x, lane3.y)
	lane.Size = UDim2.fromOffset(lane3.w, lane3.h)
	if flag2 then
		lastText = text
		feedQueue:SetCapacity(lane3.slots, lane3.isPhone)

		for k, view in viewsById do
			destroyView(view) -- inferred equivalent call
			viewsById[k] = nil
		end
		flag = true
	end
	return flag2
end

local function step()
	local lane = computeLane()
	local placeLane2 = placeLane(lane)
	local now = os.clock()
	feedQueue:SetHeld(now, FeedLayout.ShouldHold(lane, v2))
	feedQueue:Step(now)

	if placeLane2 or flag or feedQueue.version ~= version then
		flag = false
		version = feedQueue.version
		reconcile()
	end
	if feedQueue:IsIdle() and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

local function wake() -- 3 equivalent calls inferred from this helper
	if not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(step)
	end
end

local function playSound(kind: string, options) -- 2 equivalent calls inferred from this helper
	if options and options.sound == false then
		return
	end
	if kind == "error" then
		err:Play()
	else
		bleep:Play()
	end
end

local function refreshLane() -- 2 equivalent calls inferred from this helper
	placeLane(computeLane())
end

local HintSystem = {}

function HintSystem:Show(value: string, p: number?, options)
	if type(value) ~= "string" or value == "" then
		return
	end
	refreshLane() -- inferred equivalent call
	local clone = table.clone(options or {})
	clone.slots = measureSlots(value, clone.header) -- inferred equivalent call
	local _, v = feedQueue:Push(os.clock(), value, p, clone)
	playSound(v, options) -- inferred equivalent call
	wake() -- inferred equivalent call
	step()
end

function HintSystem:ShowKeyed(value: string, value2: string, p: number?, options)
	if type(value) ~= "string" or type(value2) ~= "string" then
		return
	end
	refreshLane() -- inferred equivalent call
	local clone = table.clone(options or {})
	clone.slots = measureSlots(value2, clone.header) -- inferred equivalent call
	local result = feedQueue:PushKeyed(os.clock(), value, value2, p, clone)
	if options and options.sound == true then
		playSound(result, options) -- inferred equivalent call
	end
	wake() -- inferred equivalent call
	step()
end

function HintSystem:RemoveKeyed(p: string)
	feedQueue:RemoveKeyed(p)
	wake() -- inferred equivalent call
	step()
end

return HintSystem