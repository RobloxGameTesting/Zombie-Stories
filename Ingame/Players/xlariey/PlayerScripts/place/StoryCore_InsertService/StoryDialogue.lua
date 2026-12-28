local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = game.Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Menu = require(ReplicatedStorage.common.ZS_Framework.UI.Theme).Menu
local DialoguePortrait = require(ReplicatedStorage.common.DialogueSystem.DialoguePortrait)
local StoryAudio = require(ReplicatedStorage.common.DialogueSystem.StoryAudio)
local Dialogue = require(ReplicatedStorage.common.RichText.Dialogue)
local DialogueView = require(ReplicatedStorage.common.RichText.DialogueView)
local BottomStack = require(ReplicatedStorage.common.HUDService.BottomStack)

local StoryDialogue = {}
local scope = Fusion.scoped(Fusion)
local screenGui = scope:New("ScreenGui")({
	Name = "Dialogue",
	ResetOnSpawn = false,
	DisplayOrder = 6,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	Parent = PlayerGui,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	AutoLocalize = false,
})
local frame = scope:New("Frame")({
	Name = "DialogueBanner",
	Parent = screenGui,
	AnchorPoint = Vector2.new(0.5, 1),
	Visible = false,
	BackgroundTransparency = 1,
})
local function card(name) -- 2 equivalent calls inferred from this helper
	return UIKit.Card({
		scope = scope,
		Name = name,
		Parent = frame,
		BackgroundColor3 = Menu.PanelDeep,
		StrokeColor3 = Menu.Border,
		StrokeThickness = 2,
		ClipsDescendants = true,
	})
end

local parent = card("PortraitPanel") -- inferred equivalent call
local parent2 = card("TextPanel") -- inferred equivalent call
local imageLabel = scope:New("ImageLabel")({
	Name = "Photo",
	Parent = parent,
	Position = UDim2.fromOffset(7, 7),
	Size = UDim2.new(1, -14, 1, -14),
	BackgroundColor3 = Menu.PanelInset,
	BorderSizePixel = 0,
	ScaleType = Enum.ScaleType.Crop,
})
local textLabel = scope:New("TextLabel")({
	Parent = parent,
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "?",
	TextSize = 42,
	TextColor3 = Menu.Accent,
	Font = Menu.Fonts.Title,
	ZIndex = 2,
})
local textLabel2 = scope:New("TextLabel")({
	Name = "Speaker",
	Parent = parent2,
	Position = UDim2.fromOffset(16, 6),
	Size = UDim2.new(1, -32, 0, 24),
	Font = Menu.Fonts.Title,
	TextColor3 = Menu.Accent,
	Text = "",
	BackgroundTransparency = 1,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
})
local frame2 = scope:New("Frame")({
	Name = "Body",
	Parent = parent2,
	BackgroundTransparency = 1,
	ZIndex = 2,
})
local dialogueView = DialogueView.new(frame2)
local currentState, scope2, lastText, v, tween
local flag = false
local flag2 = false
local v2 = false
local lastValue = 0
local yOffset = 0
local v3 = 0
local clamped = 16
local v4 = 3
local function edge() -- 2 equivalent calls inferred from this helper
	return PlayerGui:GetAttribute("RooftopDialogueBottom")
end
local function layout(flag3)
	local previousValue, previousClamped, previousValue2 = v3, clamped, v4
	local absoluteSize = screenGui.AbsoluteSize
	local flag4 = absoluteSize.Y < 540 or absoluteSize.X < 720
	local edge2 = edge() -- inferred equivalent call
	local touchEnabled = game:GetService("UserInputService").TouchEnabled
	local v = flag4 and touchEnabled
	clamped = if v then 15 elseif flag4 then 16 else math.clamp(math.round(absoluteSize.Y / 45), 19, 22)
	v4 = if v then 2 elseif absoluteSize.X < 500 then 4 else 3
	yOffset = math.ceil(clamped * 1.22) * v4 + clamped + (v and 19 or 24)
	local xOffset = math.min(800, math.floor(absoluteSize.X * (flag4 and 0.92 or 0.72)))
	if touchEnabled and not edge2 then
		local v5 = if flag4 then 185 else 290
		xOffset = math.min(800, math.max(0, absoluteSize.X - 16), math.max(360, absoluteSize.X - v5 * 2))
	end
	local v5 = if xOffset < 400 then math.min(64, math.floor(xOffset * 0.2)) else yOffset
	local xOffset2 = v5 + 8
	v3 = math.max(1, xOffset - xOffset2 - 32)
	frame.Size = UDim2.fromOffset(xOffset, yOffset)
	parent.Size = UDim2.fromOffset(v5, v5)
	parent2.Position, parent2.Size = UDim2.fromOffset(xOffset2, 0), UDim2.fromOffset(xOffset - xOffset2, yOffset)
	textLabel2.TextSize = clamped + 1
	frame2.Position, frame2.Size = UDim2.fromOffset(14, clamped + 14), UDim2.fromOffset(v3 + 4, yOffset - clamped - 14)
	if currentState and (previousValue ~= v3 or previousClamped ~= clamped or previousValue2 ~= v4) then
		dialogueView:layout(currentState.doc, clamped, v4, v3)
		dialogueView:show(currentState.visible or 0, currentState.elapsed or 0)
	end
	local v6 = if edge2 then edge2 - UDim.new(0, 8) else UDim.new(1, -lastValue - 14)
	local udim = UDim2.new(UDim.new(0.5, 0), v6)
	if tween then
		tween:Cancel()
	end
	if flag3 and not edge2 and not GuiService.ReducedMotionEnabled then
		frame.Position = udim + UDim2.fromOffset(0, 18)
		tween = TweenService:Create(frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Position = udim })
		tween:Play()
	else
		frame.Position = udim
	end
	frame.Visible = flag and (not flag2 or edge2 ~= nil)
end
local result = BottomStack.Register({
	Name = "StoryDialogue",
	Layer = BottomStack.Layers.Dialogue,
	Bottom = function(): number
		return 14
	end,
	Reserve = function()
		return yOffset + 14
	end,
	Apply = function(p)
		if lastValue ~= p then
			lastValue = p
			layout(false)
		end
	end,
})
screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	layout(false)
	result:Invalidate()
end)
PlayerGui:GetAttributeChangedSignal("RooftopDialogueBottom"):Connect(function()
	if flag2 and not edge() then -- inferred equivalent call
		StoryDialogue:Close()
	else
		layout(false)
	end
end)
layout(false)
task.spawn(function()
	local success, result = pcall(function()
		return game:GetService("LocalizationService"):GetTranslatorForPlayerAsync(LocalPlayer)
	end)
	if success then
		v = result
	end
end)

local function cancel(p) -- 3 equivalent calls inferred from this helper
	if currentState then
		if currentState.connection then
			currentState.connection:Disconnect()
		end
		currentState = nil
	end
	StoryAudio.stop(p)
	dialogueView:clear()
end

function StoryDialogue:Set(text, text2)
	textLabel2.Text = text2 or ""
	text = tostring(text or "")
	if lastText == text then
		return
	end
	lastText = text
	if scope2 then
		scope2:doCleanup()
		scope2 = nil
	end
	local childName = text:match("^rig:(.+)$")
	imageLabel.Image = childName and "" or text
	textLabel.Visible = imageLabel.Image == ""
	if childName then
		local chapter = ReplicatedStorage:FindFirstChild("chapter")
		local dialoguePortraits = chapter and chapter:FindFirstChild("DialoguePortraits")
		scope2 = Fusion.scoped(Fusion)
		if DialoguePortrait.create(
			scope2,
			parent,
			dialoguePortraits and dialoguePortraits:FindFirstChild(childName),
			true,
			3
		) then
			textLabel.Visible = false
			local currentCamera = parent.NpcPortrait.CurrentCamera
			if not GuiService.ReducedMotionEnabled then
				local tween = TweenService:Create(currentCamera, TweenInfo.new(0.35), { FieldOfView = 26 })
				tween:Play()
			end
		end
	end
end

function StoryDialogue:Open(displayOrder, p)
	StoryAudio.focus(true)
	local flag3 = not flag
	if not flag3 then
		cancel(false) -- inferred equivalent call
	end
	flag, flag2 = true, p == true
	screenGui.DisplayOrder = displayOrder or 6
	layout(flag3)
	result:SetOccupying(true)
end

function StoryDialogue:Close(flag3)
	cancel(not flag3) -- inferred equivalent call
	StoryAudio.focus(v2)
	flag, flag2 = false, false
	frame.Visible = false
	result:SetOccupying(false)
	if scope2 then
		scope2:doCleanup()
		scope2 = nil
		lastText = nil
	end
end

function StoryDialogue:Talk(kind: string, options)
	if not flag then
		return
	end
	cancel(false) -- inferred equivalent call
	options = options or {}
	local v5 = kind
	if v then
		local success, result = pcall(v.Translate, v, frame2, kind)
		if success and result and result ~= "" then
			v5 = result
		end
	end
	local doc = Dialogue.document(v5, options.Spans)
	local voice = options.Voice
	local duration = options.Duration or doc.Duration
	local start = options.Start or workspace:GetServerTimeNow()
	local marks = if voice and v5 == kind then voice.Marks else nil
	local state = { doc = doc, visible = 0, elapsed = 0 }
	currentState = state
	dialogueView:layout(doc, clamped, v4, v3)
	local prepare = StoryAudio.prepare
	local voice2 = voice
	local success, result = pcall(prepare, voice2, options.Upcoming)
	if not success then
		warn("Story voice preload failed:", result)
		voice = nil
		marks = nil
	end
	local duration2 = 0
	if voice and voice.AssetId > 0 then
		local minDuration = math.min(duration, voice.Duration)

		duration2 = minDuration - math.min(0.3, minDuration / 2)
	end
	local maxVisible = 0
	local v6 = false
	local function update()
		if currentState ~= state then
			return
		end
		local elapsed = workspace:GetServerTimeNow() - start
		if elapsed < 0 or not frame.Visible then
			return
		end
		if not v6 and duration2 > elapsed then
			local success, result = pcall(StoryAudio.start, voice, elapsed, options.Origin)
			if not success then
				warn("Story voice unavailable:", result)
				StoryAudio.stop(false)
				duration2, marks = 0, nil
			end
			v6 = success and result
		end
		local elapsed2 = if v6 then StoryAudio.position(voice, elapsed) else elapsed
		local visible = math.max(maxVisible, Dialogue.visible(doc, elapsed2, duration, marks))
		state.visible = visible
		state.elapsed = elapsed2
		dialogueView:show(visible, elapsed2)

		if
			visible > maxVisible
			and kind ~= "…"
			and not doc.Units[visible]:match("%s")
			and not v6
			and math.min(0.22, duration2) <= elapsed
			and elapsed2 < duration
		then
			StoryAudio.click()
		end
		maxVisible = visible
		local duration3 = if v6 then voice.Duration else duration2
		if visible == #doc.Units and elapsed >= duration3 then
			state.connection:Disconnect()
		end
	end
	state.connection = RunService.RenderStepped:Connect(update)
	update()
end

function StoryDialogue:Timeline(p, data, list)
	if data then
		screenGui.Enabled = true
		self:Open(nil, true)
		self:Set(data.Photo, data.Name)
		self:Talk(data.Text, data)
	elseif v2 or p then
		local v = p and list and #list > 0
		self:Close(v)
		if v then
			local success, result = pcall(StoryAudio.prepare, nil, list)
			if not success then
				warn("Story voice preload failed:", result)
			end
		end
	end

	v2 = p
	StoryAudio.focus(p or flag)
end

ReplicatedStorage.common.Remotes.Net.OnClientEvent:Connect(function(kind, kind2, p, p2)
	if kind ~= "Dialogue" or v2 then
		return
	end
	if kind2 == "Open" then
		StoryDialogue:Open(p, p2)
	elseif kind2 == "Set" then
		StoryDialogue:Set(p, p2)
	elseif kind2 == "Talk" then
		StoryDialogue:Talk(p, p2)
	elseif kind2 == "Preload" then
		StoryAudio.prepare(nil, p)
	elseif kind2 == "Close" then
		StoryDialogue:Close(true)
	end
end)
return StoryDialogue